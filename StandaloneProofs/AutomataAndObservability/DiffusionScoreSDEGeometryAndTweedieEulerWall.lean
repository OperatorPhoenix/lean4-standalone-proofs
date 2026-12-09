import Mathlib

/-!
# Diffusion Score-SDE Geometry, Tweedie–Fisher Score-Euler Fold Wall, Behavioral Motifs, Space–Time Holonomy & Commitment Kinematics

Self-contained, `0 sorry` Lean 4 formalization (`import Mathlib` only, standard axioms
`[Classical.choice, Quot.sound, propext]`) synthesizing six interconnected theorem families across
score-based generative modeling, dynamical behavioral quotients, causal-cone locality bounds,
hybrid trajectory commitment kinematics, and finite-carrier behavioral minimization:

1. **Diffusion & Flow-Matching Score Geometry (`Part 1`):**
   - Exact finite-mixture Vincent Denoising Score-Matching (DSM) and Lipman Conditional
     Flow-Matching (CFM) Pythagorean optimality identities (`dsm_pythagorean_identity`,
     `dsm_unique_minimizer`, `dsm_gaussian_conditional_score_minimizer`,
     `cfm_pythagorean_and_unique_minimizer`).
   - Genuine directional-calculus Tweedie identity wired to softmax posterior weights
     (`posteriorWeights_eq_bayes_ratio`, `hasDerivAt_log_gaussianMixtureDensity`,
     `tweedie_formula_softmax_posterior`), convex-hull enclosure (`tweedie_posterior_mem_convexHull`),
     prior-invariant total-variation sensitivity (`tweedie_posterior_tv_stability_prior_invariant`),
     and exact variational ELBO identity (`tweedie_posterior_elbo_identity`).
   - Variance-Preserving SDE / Ornstein–Uhlenbeck semigroup laws and exact Log-Sobolev exponential
     contraction `e^{-2t}` of isotropic Gaussian KL (`vp_sde_unit_variance_preservation`,
     `ou_semigroup_and_stationary`, `gaussKL_nonneg_and_eq_zero_iff`,
     `ou_gaussKL_exponential_contraction`).
   - Heterogeneous and uniform `K`-step discrete Euler ODE bi-Lipschitz invertibility and
     zero-collision quantized latent separation (`eulerStep_bijective_and_bilipschitz`,
     `eulerFlow_heterogeneous_invertibility_and_quantized_separation`,
     `eulerFlow_uniform_Kstep_zero_collision`).

2. **Tweedie–Fisher Covariance, Sinkhorn Quadratic Barycenter & Score-Euler Fold Wall (`Part 2`):**
   - Exact identity between row-normalized quadratic-cost entropic OT Gibbs plans and Tweedie
     softmax posteriors (`sinkhorn_quadratic_rowNormalize_eq_posteriorWeights`,
     `sinkhorn_quadratic_barycenter_eq_posteriorMean`).
   - Ray-linearization and exact Fisher directional derivative of Tweedie's posterior mean
     (`tweedie_posteriorMean_hasDerivAt_fisher`), global monotonicity, Popoviciu comonotonicity and
     Lipschitz ceilings (`tweedie_posteriorMean_monotone`, `tweedie_posteriorMean_comonotone_upper`,
     `tweedie_posteriorMean_lipschitz`, `tweedie_mixtureScore_lipschitz`).
   - Zarantonello / Richardson contraction bijectivity on complete real inner-product spaces
     (`stronglyMonotone_lipschitz_bijective`), giving global forward Score-Euler bijectivity for
     all `0 ≤ η < σ²` independent of prototype diameter (`tweedie_forward_euler_bijective`),
     unconditional reverse Score-Euler bijectivity for `Δ_c ≤ 2σ`
     (`tweedie_reverse_euler_bijective_unconditional`), and bounded reverse bijectivity for
     `0 ≤ τ < 4σ⁴ / (Δ_c² - 4σ²)` (`tweedie_reverse_euler_bijective_bounded`).
   - Sharp symmetric 2-mode fold-wall witness at `σ_crit = Δ_c / 2` proving that for every
     `τ > 4σ⁴ / ((2a)² - 4σ²)`, three distinct points collapse to `0`
     (`symmetricTwoMode_reverse_euler_fold_wall_witness`,
     `symmetricTwoMode_reverse_euler_not_injective`).

3. **Behavioral Attractors, Multi-Turn Context-Edit Hodge Curl & Motif Grain-Lifting (`Part 3`):**
   - Exact 4-cycle and `n`-cycle discrete Hodge holonomy floors for non-commuting context-edit
     operators (`turnOrderCochain_exact_iff_commute`, `turnOrderCochain_harmonic_energy_floor`,
     `turnOrderCochain_linf_floor`, `no_bag_of_turns_additive_model`,
     `multiTurn_cycle_obstruction_general`).
   - Contractive behavioral basins, exponential snap-back, transient-vs-persistent affine drift,
     and two-basin separatrix flips (`exponential_basin_snapback`, `basin_tendsto_attractor`,
     `two_basin_separatrix_flip`, `transient_vs_persistent_1d_motif`,
     `monotone_separatrix_dichotomy`).
   - Dynamically lumpable motif quotients, micro-to-macro decision-region equivalence lifting, and
     rank-`r` `W_down` LoRA orthogonal-firewall invariance lifting
     (`micro_preservation_lifts_to_macro_sameDynamicDecisionRegion`,
     `lora_firewall_lifts_to_motif_crystal`).

4. **Space–Time–Holonomy Law of Reasoning (`Part 4`):**
   - Continuous 3-weight real bilinear recurrent cell computing exact arbitrary-length parity
     (`recurrent_bilinear_gate_parity`, `recurrent_bilinear_sign_eq_walsh_parity`).
   - Depth-2 linear-width Hamming-step parity collapse vs. the Depth-1 unbounded-weight
     Minsky–Papert threshold-degree wall (`depth2_hamming_steps_compute_parity`,
     `depth1_wall_vs_depth2_linear_width_collapse`).
   - Causal-cone minimum thinking-time lower bounds for global parity and spanning-tree Tseitin
     `H¹(G; ZMod 2)` consistency (`causal_cone_parity_blindness`,
     `causal_cone_tseitin_complete_indistinguishability`).

5. **Commitment Kinematics & Training-Axis Hybrid Calculus (`Part 5`):**
   - Residual-zero three-term hybrid trajectory decomposition, counterfactual-twin identity, and
     pure Term-2 earliest-divergence localization (`three_term_decomposition`,
     `first_divergence_is_pure_term2`, `factored_term2E_eq`, `factored_term2E_zero_off_support`).
   - Row-shift gauge invariance of signed margins and direction-free exceedances, exact adjacent-
     bracket characterization of earliest durable onset `τ_commit`, 3-way status trichotomy
     `{realized, flicker, rightCensored}`, monotone no-flicker law, and smooth-crossing refusal
     (`isTauCommit_iff_durable_and_pred_lt`, `monotone_no_flicker`,
     `certifyCommitment_constant_config_refuses`, `certifyCommitment_diverged_twin_is_term2Event`).
   - Discrete window constancy and total-variation / Lipschitz clearance no-flip certificates
     (`noEventOnWindow_iff_no_adjacent_flip`, `no_threshold_flip_of_total_variation`,
     `no_basin_flip_of_total_variation`, `divergence_exceeds_envelope_implies_event`,
     `no_basin_flip_of_lipschitz_clearance`).

6. **Unbounded Stabilization Delay & Sharp Moore Finite-Carrier Bound (`Part 6`):**
   - General one-step horizon stabilization fixed-point theorem
     (`depthRelation_stabilizes_of_step`, `futureEquivalent_iff_depthRelation_of_step`).
   - Unbounded stabilization delay across finite deterministic systems and impossibility of a
     universal finite horizon (`unbounded_crystallization_delay`, `no_universal_finite_horizon`).
   - Exact finite-carrier stabilization bound `N - c₀`, unconditional `N - 1` bound, split-
     observation `N - 2` Moore bound, and exact tightness witnesses for both bounds
     (`finite_carrier_stabilization_exact`, `finite_carrier_moore_bound`,
     `finite_carrier_moore_bound_of_obs_split`, `moore_bound_tight`, `general_bound_tight`).

## Prior Art & Attribution

- **Diffusion, Empirical Bayes & Flow Matching:**
  - Herbert Robbins (1956), *"An Empirical Bayes Approach to Statistics"*, *Proceedings of the Third
    Berkeley Symposium on Mathematical Statistics and Probability* Vol. 1, pp. 157–163 — Empirical
    Bayes / Tweedie's formula connecting optimal Gaussian denoising to the score function.
  - Pascal Vincent (2011), *"A Connection Between Score Matching and Denoising Autoencoders"*,
    *Neural Computation* 23(7), pp. 1661–1674 — denoising score-matching Pythagorean equivalence.
  - Yang Song, Jascha Sohl-Dickstein, Diederik P. Kingma, Abhishek Kumar, Stefano Ermon, and
    Ben Poole (ICLR 2021), *"Score-Based Generative Modeling through Stochastic Differential
    Equations"* — VP-SDE / Ornstein–Uhlenbeck diffusion and probability-flow ODE sampling.
  - Yaron Lipman, Ricky T. Q. Chen, Heli Ben-Hamu, Maximilian Nickel, and Matt Le (ICLR 2023),
    *"Flow Matching for Generative Modeling"* — conditional flow-matching velocity regression.
  - Marco Cuturi (NeurIPS 2013) and Gabriel Peyré & Marco Cuturi (2019), *Computational Optimal
    Transport* — entropic optimal transport Gibbs plans and Sinkhorn scaling.
  - Eduardo H. Zarantonello (1960) — strongly monotone Lipschitz operator bijectivity via
    Hilbert-space contraction; Jens Behrmann, Will Grathwohl, Ricky T. Q. Chen, David Duvenaud,
    and Jörn-Henrik Jacobsen (ICML 2019), *"Invertible Residual Networks"*.
- **Behavioral Minimization & Moore Bounds:**
  - Edward F. Moore (1956), *"Gedanken-experiments on sequential machines"*, *Automata Studies*,
    pp. 129–153 — state distinguishability bound `N - 1` / `N - 2` for deterministic machines.
  - John Myhill (1957) and Anil Nerode (1958), *"Linear automaton transformations"*, *Proc. AMS*
    9(4), pp. 541–544 — canonical minimal behavioral quotient.
  - Jan J. M. M. Rutten (2000), *"Universal coalgebra: a theory of systems"*, *Theoretical
    Computer Science* 249(1), pp. 3–80 — bisimulation quotients and coalgebraic reflection.
- **Causal Abstraction, Lumpability, Discrete Hodge & LoRA Subspace Invariance:**
  - Atticus Geiger, Hanson Lu, Thomas F. Icard, and Christopher Potts (NeurIPS 2021) and
    Atticus Geiger et al. (JMLR 2025, 26), *"Causal Abstraction: A Theoretical Foundation for
    Mechanistic Interpretability"* — interchange-faithful causal abstraction alignment.
  - Aaron Mueller et al. (ICML 2025), *"MIB: A Mechanistic Interpretability Benchmark"*.
  - John G. Kemeny and J. Laurie Snell (1960), *Finite Markov Chains* — strong lumpability.
  - Beno Eckmann (1944) and Lek-Heng Lim (2020), *"Hodge Laplacians on Graphs"*, *SIAM Review*
    62(3) — combinatorial Hodge decomposition and harmonic energy floors.
  - Edward J. Hu et al. (ICLR 2022), *"LoRA: Low-Rank Adaptation of Large Language Models"*.
- **Threshold Complexity, Tseitin Cohomology & Chain-of-Thought Expressivity:**
  - Marvin Minsky and Seymour Papert (1969), *Perceptrons*, MIT Press — unbounded-weight
    threshold-degree lower bound (`deg ≥ n`) for `n`-bit parity.
  - Grigori S. Tseitin (1968), *"On the complexity of derivation in propositional calculus"*, and
    Eli Ben-Sasson & Avi Wigderson (JACM 2001) — Tseitin graph-parity contradictions.
  - Miles Turpin et al. (NeurIPS 2023), Tamera Lanham et al. (2023), and William Merrill &
    Ashish Sabharwal (ICLR 2024), *"The Expressive Power of Transformers with Chain of Thought"*.

## Scope & Non-Claims

- **Diffusion & Score-Euler Geometry:** Applies to finite isotropic Gaussian mixtures
  (`c_j ∈ E`, `π_j > 0`, `σ > 0`) in real inner-product / Hilbert spaces and explicit single-step
  or finite-step Euler maps. Does not formalize continuous-time Itô stochastic differential
  equation existence/uniqueness, infinite-dimensional score approximation error, or higher-order
  multi-step ODE solvers (Heun / DPM-Solver).
- **Behavioral Minimization & Causal Abstraction:** Applies to deterministic typed transition
  systems with declared generator rosters and observation maps, and exact (zero-error)
  interchange-faithful causal abstractions. Does not prove algorithmic partition-refinement time
  complexity (e.g., `O(n log n)` Hopcroft minimization), probabilistic bisimulation, or graded
  approximate interchange accuracy (`IIA < 1`).
- **Space–Time Locality & Reasoning Bounds:** Applies to exact Boolean hypercube parity,
  explicit finite-graph `ZMod 2` Tseitin systems with a spanning tree, and deterministic finite-
  horizon causal cones. Establishes worst-case information-theoretic / algebraic separation walls
  and does not certify semantic correctness or average-case learning complexity.
- **Commitment Kinematics:** Applies to discrete-time additive-group / seminormed trajectories
  and finite exceedance knot schedules; guarantees exact algebraic identities and sufficient
  zero-flip clearance certificates conditional on caller-supplied Lipschitz or total-variation
  bounds, without asserting empirical training-run convergence or stochastic generalization.
-/

set_option autoImplicit false

namespace StandaloneProofs.AutomataAndObservability.DiffusionScoreSDEGeometryAndTweedieEulerWall

open scoped BigOperators
open Finset Filter Topology Matrix

/-! ## Part 0: Self-Contained Primitives -/

/-! ### Section 0A: Probability Vectors, Softmax Jacobian, Fisher Information, KL & Sinkhorn -/

section AnalyticPrimitives

noncomputable section

variable {ι : Type*} [Fintype ι]

/-- A probability vector on `ι`: nonnegative entries summing to `1`. -/
def IsProbVec (p : ι → ℝ) : Prop :=
  (∀ i, 0 ≤ p i) ∧ ∑ i, p i = 1

/-- A strictly positive probability vector on `ι` (interior of the probability simplex). -/
def IsStrictProbVec (p : ι → ℝ) : Prop :=
  (∀ i, 0 < p i) ∧ ∑ i, p i = 1

theorem IsStrictProbVec.toProbVec {p : ι → ℝ} (hp : IsStrictProbVec p) : IsProbVec p :=
  ⟨fun i => le_of_lt (hp.1 i), hp.2⟩

/-- Weighted expectation `E_p[u] = ∑_i p_i u_i`. -/
def mean (p u : ι → ℝ) : ℝ :=
  ∑ i, p i * u i

theorem mean_shift (p d : ι → ℝ) (c : ℝ) (hp : ∑ i, p i = 1) :
    mean p (fun i => d i - c) = mean p d - c := by
  simp only [mean, mul_sub, sum_sub_distrib, ← sum_mul, hp, one_mul]

theorem centered_mean (p d : ι → ℝ) (hp : ∑ i, p i = 1) :
    mean p (fun i => d i - mean p d) = 0 := by
  rw [mean_shift p d _ hp, sub_self]

/-- Covariance `Cov_p(u, v) = ∑_i p_i (u_i - E_p[u]) (v_i - E_p[v])`. -/
def probCov (p u v : ι → ℝ) : ℝ :=
  ∑ i, p i * (u i - mean p u) * (v i - mean p v)

/-- Variance `Var_p(v) = ∑_i p_i (v_i - E_p[v])²`. -/
def probVar (p v : ι → ℝ) : ℝ :=
  ∑ i, p i * (v i - mean p v) ^ 2

theorem probCov_self (p v : ι → ℝ) : probCov p v v = probVar p v := by
  unfold probCov probVar
  refine Finset.sum_congr rfl fun i _ => by ring

/-- Oscillation (spread) of a function on a nonempty finite type: `osc v = max v - min v`. -/
def osc [Nonempty ι] (v : ι → ℝ) : ℝ :=
  univ.sup' univ_nonempty v - univ.inf' univ_nonempty v

/-- Total variation distance `d_TV(p, q) = (1/2) ∑_j |p_j - q_j|`. -/
def tvDist (p q : ι → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ j, |p j - q j|

/-- Vector softmax `softmaxVec z i = exp(z i) / ∑_j exp(z j)`. -/
def softmaxVec (z : ι → ℝ) (i : ι) : ℝ :=
  Real.exp (z i) / ∑ j, Real.exp (z j)

theorem softmaxVec_denom_pos [Nonempty ι] (z : ι → ℝ) : 0 < ∑ j, Real.exp (z j) := by
  obtain ⟨i₀⟩ := ‹Nonempty ι›
  exact Finset.sum_pos' (fun j _ => (Real.exp_pos (z j)).le)
    ⟨i₀, Finset.mem_univ i₀, Real.exp_pos (z i₀)⟩

theorem softmaxVec_pos [Nonempty ι] (z : ι → ℝ) (i : ι) : 0 < softmaxVec z i :=
  div_pos (Real.exp_pos (z i)) (softmaxVec_denom_pos z)

theorem softmaxVec_sum_one [Nonempty ι] (z : ι → ℝ) : ∑ i, softmaxVec z i = 1 := by
  unfold softmaxVec
  rw [← Finset.sum_div]
  exact div_self (ne_of_gt (softmaxVec_denom_pos z))

theorem softmaxVec_isStrictProbVec [Nonempty ι] (z : ι → ℝ) : IsStrictProbVec (softmaxVec z) :=
  ⟨softmaxVec_pos z, softmaxVec_sum_one z⟩

theorem softmaxVec_isProbVec [Nonempty ι] (z : ι → ℝ) : IsProbVec (softmaxVec z) :=
  (softmaxVec_isStrictProbVec z).toProbVec

theorem softmaxVec_shift (z : ι → ℝ) (c : ℝ) :
    softmaxVec (fun i => z i + c) = softmaxVec z := by
  ext i
  unfold softmaxVec
  have hsum : (∑ j, Real.exp (z j + c)) = (∑ j, Real.exp (z j)) * Real.exp c := by
    rw [Finset.sum_mul]
    exact Finset.sum_congr rfl fun j _ => Real.exp_add (z j) c
  rw [Real.exp_add, hsum, mul_div_mul_right _ _ (Real.exp_ne_zero c)]

/-- The softmax Jacobian linear operator `J_p = Diag(p) - p pᵀ`:
`(J_p v)_i = p_i (v_i - ∑_j p_j v_j)`. -/
def softmaxJacobian (p : ι → ℝ) : (ι → ℝ) →ₗ[ℝ] (ι → ℝ) where
  toFun v i := p i * (v i - mean p v)
  map_add' u v := by
    ext i
    simp only [Pi.add_apply, mean, mul_add, Finset.sum_add_distrib]
    ring
  map_smul' c v := by
    ext i
    simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, mean]
    have hsum : (∑ j, p j * (c * v j)) = c * ∑ j, p j * v j := by
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun j _ => by ring
    rw [hsum]
    ring

theorem softmaxJacobian_apply (p v : ι → ℝ) (i : ι) :
    softmaxJacobian p v i = p i * (v i - mean p v) := rfl

theorem softmaxJacobian_eq_diag_sub_outer (p v : ι → ℝ) (i : ι) :
    softmaxJacobian p v i = p i * v i - p i * (∑ j, p j * v j) := by
  unfold softmaxJacobian mean
  simp only [LinearMap.coe_mk, AddHom.coe_mk]
  ring

theorem softmaxJacobian_bilinear_eq_cov {p : ι → ℝ} (hsum : ∑ i, p i = 1) (u v : ι → ℝ) :
    ∑ i, u i * softmaxJacobian p v i = probCov p u v := by
  have hzero : ∑ i, p i * (v i - mean p v) = 0 := centered_mean p v hsum
  unfold probCov
  have hsub :
      (∑ i, u i * softmaxJacobian p v i) - ∑ i, p i * (u i - mean p u) * (v i - mean p v) =
        mean p u * ∑ i, p i * (v i - mean p v) := by
    rw [← Finset.sum_sub_distrib, Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [softmaxJacobian_apply]
    ring
  rw [hzero, mul_zero] at hsub
  linarith

theorem softmaxJacobian_quad_eq_var {p : ι → ℝ} (hsum : ∑ i, p i = 1) (v : ι → ℝ) :
    ∑ i, v i * softmaxJacobian p v i = probVar p v := by
  rw [softmaxJacobian_bilinear_eq_cov hsum v v, probCov_self]

theorem softmaxJacobian_psd {p : ι → ℝ} (hp : IsProbVec p) (v : ι → ℝ) :
    0 ≤ ∑ i, v i * softmaxJacobian p v i := by
  rw [softmaxJacobian_quad_eq_var hp.2 v]
  exact Finset.sum_nonneg fun i _ => mul_nonneg (hp.1 i) (sq_nonneg _)

theorem probVar_eq_sub_sq {p : ι → ℝ} (hsum : ∑ i, p i = 1) (v : ι → ℝ) (c : ℝ) :
    probVar p v = (∑ i, p i * (v i - c) ^ 2) - (mean p v - c) ^ 2 := by
  unfold probVar
  have hexp :
      ∑ i, p i * (v i - c) ^ 2 =
        (∑ i, p i * (v i - mean p v) ^ 2) +
          2 * (mean p v - c) * (∑ i, p i * (v i - mean p v)) +
          (mean p v - c) ^ 2 * (∑ i, p i) := by
    rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => by ring
  have hcm : ∑ i, p i * (v i - mean p v) = 0 := centered_mean p v hsum
  rw [hexp, hcm, hsum]
  ring

theorem popoviciu_var_le {p : ι → ℝ} (hp : IsProbVec p) (v : ι → ℝ) {m M : ℝ}
    (hlo : ∀ i, m ≤ v i) (hhi : ∀ i, v i ≤ M) :
    probVar p v ≤ (1 / 4 : ℝ) * (M - m) ^ 2 := by
  let c : ℝ := (M + m) / 2
  rw [probVar_eq_sub_sq hp.2 v c]
  have hterm : ∀ i, p i * (v i - c) ^ 2 ≤ p i * ((1 / 4 : ℝ) * (M - m) ^ 2) := by
    intro i
    have hsq : (v i - c) ^ 2 ≤ (1 / 4 : ℝ) * (M - m) ^ 2 := by
      have h1 : 0 ≤ v i - m := sub_nonneg.mpr (hlo i)
      have h2 : 0 ≤ M - v i := sub_nonneg.mpr (hhi i)
      have hid : (1 / 4 : ℝ) * (M - m) ^ 2 - (v i - c) ^ 2 = (v i - m) * (M - v i) := by
        dsimp [c]
        ring
      nlinarith
    exact mul_le_mul_of_nonneg_left hsq (hp.1 i)
  have hsum_le : ∑ i, p i * (v i - c) ^ 2 ≤ (1 / 4 : ℝ) * (M - m) ^ 2 := by
    calc
      ∑ i, p i * (v i - c) ^ 2 ≤ ∑ i, p i * ((1 / 4 : ℝ) * (M - m) ^ 2) :=
        Finset.sum_le_sum fun i _ => hterm i
      _ = (∑ i, p i) * ((1 / 4 : ℝ) * (M - m) ^ 2) := (Finset.sum_mul _ _ _).symm
      _ = (1 / 4 : ℝ) * (M - m) ^ 2 := by rw [hp.2, one_mul]
  linarith [sq_nonneg (mean p v - c)]

theorem softmaxJacobian_l1_sq_le_var {p : ι → ℝ} (hp : IsProbVec p) (v : ι → ℝ) :
    (∑ i, |softmaxJacobian p v i|) ^ 2 ≤ probVar p v := by
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset ι)
    (fun i => Real.sqrt (p i)) (fun i => Real.sqrt (p i) * |v i - mean p v|)
  have hlhs :
      (∑ i, Real.sqrt (p i) * (Real.sqrt (p i) * |v i - mean p v|)) =
        ∑ i, |softmaxJacobian p v i| := by
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [softmaxJacobian_apply, abs_mul, abs_of_nonneg (hp.1 i), ← mul_assoc,
      Real.mul_self_sqrt (hp.1 i)]
  have hrhs1 : (∑ i, Real.sqrt (p i) ^ 2) = 1 := by
    calc
      ∑ i, Real.sqrt (p i) ^ 2 = ∑ i, p i :=
        Finset.sum_congr rfl fun i _ => Real.sq_sqrt (hp.1 i)
      _ = 1 := hp.2
  have hrhs2 : (∑ i, (Real.sqrt (p i) * |v i - mean p v|) ^ 2) = probVar p v := by
    unfold probVar
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [mul_pow, Real.sq_sqrt (hp.1 i), sq_abs]
  rw [hlhs, hrhs1, hrhs2, one_mul] at hcs
  exact hcs

theorem softmaxJacobian_l1_le_half_span {p : ι → ℝ} (hp : IsProbVec p) (v : ι → ℝ) {m M : ℝ}
    (hmM : m ≤ M) (hlo : ∀ i, m ≤ v i) (hhi : ∀ i, v i ≤ M) :
    ∑ i, |softmaxJacobian p v i| ≤ (1 / 2 : ℝ) * (M - m) := by
  have hsq : (∑ i, |softmaxJacobian p v i|) ^ 2 ≤ ((1 / 2 : ℝ) * (M - m)) ^ 2 := by
    calc
      (∑ i, |softmaxJacobian p v i|) ^ 2 ≤ probVar p v := softmaxJacobian_l1_sq_le_var hp v
      _ ≤ (1 / 4 : ℝ) * (M - m) ^ 2 := popoviciu_var_le hp v hlo hhi
      _ = ((1 / 2 : ℝ) * (M - m)) ^ 2 := by ring
  have hnn1 : 0 ≤ ∑ i, |softmaxJacobian p v i| := Finset.sum_nonneg fun i _ => abs_nonneg _
  have hnn2 : 0 ≤ (1 / 2 : ℝ) * (M - m) := by linarith
  nlinarith [sq_nonneg ((1 / 2 : ℝ) * (M - m) - ∑ i, |softmaxJacobian p v i|)]

theorem hasDerivAt_softmaxVec_path [Nonempty ι] (z v : ι → ℝ) (i : ι) (t : ℝ) :
    HasDerivAt (fun s : ℝ => softmaxVec (fun j => z j + s * v j) i)
      (softmaxJacobian (softmaxVec (fun j => z j + t * v j)) v i) t := by
  have hexp : ∀ j : ι,
      HasDerivAt (fun s : ℝ => Real.exp (z j + s * v j))
        (Real.exp (z j + t * v j) * v j) t := by
    intro j
    have hlin : HasDerivAt (fun s : ℝ => z j + s * v j) (v j) t := by
      have h1 : HasDerivAt (fun s : ℝ => s * v j) (1 * v j) t :=
        (hasDerivAt_id t).mul_const (v j)
      simpa using h1.const_add (z j)
    exact hlin.exp
  have hden :
      HasDerivAt (fun s : ℝ => ∑ j : ι, Real.exp (z j + s * v j))
        (∑ j : ι, Real.exp (z j + t * v j) * v j) t :=
    HasDerivAt.fun_sum fun j _ => hexp j
  have hZne : (∑ j : ι, Real.exp (z j + t * v j)) ≠ 0 :=
    ne_of_gt (softmaxVec_denom_pos (fun j => z j + t * v j))
  have hq : HasDerivAt (fun s : ℝ => softmaxVec (fun j => z j + s * v j) i)
      ((Real.exp (z i + t * v i) * v i * ∑ j, Real.exp (z j + t * v j) -
          Real.exp (z i + t * v i) * ∑ j, Real.exp (z j + t * v j) * v j) /
        (∑ j, Real.exp (z j + t * v j)) ^ 2) t :=
    (hexp i).div hden hZne
  refine hq.congr_deriv ?_
  rw [softmaxJacobian_eq_diag_sub_outer]
  unfold softmaxVec
  set Z := ∑ j : ι, Real.exp (z j + t * v j)
  have hsum_div :
      (∑ j : ι, Real.exp (z j + t * v j) / Z * v j) =
        (∑ j : ι, Real.exp (z j + t * v j) * v j) / Z := by
    rw [Finset.sum_div]
    exact Finset.sum_congr rfl fun j _ => by ring
  rw [hsum_div]
  field_simp [hZne]

theorem softmax_l1_le_half_span [Nonempty ι] (z z' : ι → ℝ) {m M : ℝ}
    (hlo : ∀ i, m ≤ z' i - z i) (hhi : ∀ i, z' i - z i ≤ M) :
    ∑ i, |softmaxVec z' i - softmaxVec z i| ≤ (1 / 2 : ℝ) * (M - m) := by
  obtain ⟨i₀⟩ := ‹Nonempty ι›
  have hmM : m ≤ M := (hlo i₀).trans (hhi i₀)
  let s : ι → ℝ := fun i => if softmaxVec z i ≤ softmaxVec z' i then 1 else -1
  let v : ι → ℝ := fun i => z' i - z i
  let g : ℝ → ℝ := fun t => ∑ i, s i * softmaxVec (fun j => z j + t * v j) i
  let g' : ℝ → ℝ := fun t => ∑ i, s i * softmaxJacobian (softmaxVec (fun j => z j + t * v j)) v i
  have hderiv : ∀ t : ℝ, HasDerivAt g (g' t) t := fun t =>
    HasDerivAt.fun_sum fun i _ => (hasDerivAt_softmaxVec_path z v i t).const_mul (s i)
  obtain ⟨c, _, hc⟩ := exists_hasDerivAt_eq_slope g g' (by norm_num : (0 : ℝ) < 1)
    (fun t _ => (hderiv t).continuousAt.continuousWithinAt) (fun t _ => hderiv t)
  have hgap : g 1 - g 0 = ∑ i, |softmaxVec z' i - softmaxVec z i| := by
    have hz0 : (fun j => z j + (0 : ℝ) * v j) = z := by ext j; ring
    have hz1 : (fun j => z j + (1 : ℝ) * v j) = z' := by ext j; dsimp [v]; ring
    simp only [g, hz0, hz1, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    dsimp [s]
    split_ifs with hle
    · rw [abs_of_nonneg (sub_nonneg.mpr hle)]; ring
    · rw [abs_of_neg (sub_neg.mpr (lt_of_not_ge hle))]; ring
  have hslope : ∑ i, |softmaxVec z' i - softmaxVec z i| = g' c := by
    simpa [hgap] using hc.symm
  rw [hslope]
  have hle_abs : g' c ≤ ∑ i, |softmaxJacobian (softmaxVec (fun j => z j + c * v j)) v i| := by
    refine Finset.sum_le_sum fun i _ => ?_
    have hsabs : |s i| = 1 := by dsimp [s]; split_ifs <;> norm_num
    simpa [abs_mul, hsabs] using le_abs_self (s i * softmaxJacobian (softmaxVec (fun j => z j + c * v j)) v i)
  exact hle_abs.trans (softmaxJacobian_l1_le_half_span
    (softmaxVec_isProbVec (fun j => z j + c * v j)) v hmM hlo hhi)

theorem softmax_l1_le_half_osc [Nonempty ι] (z z' : ι → ℝ) :
    ∑ i, |softmaxVec z' i - softmaxVec z i| ≤ (1 / 2 : ℝ) * osc (fun i => z' i - z i) :=
  softmax_l1_le_half_span z z'
    (fun i => Finset.inf'_le (fun j => z' j - z j) (Finset.mem_univ i))
    (fun i => Finset.le_sup' (fun j => z' j - z j) (Finset.mem_univ i))

/-- Categorical softmax directional score function `s_{p, v}(i) = v_i - E_p[v]`. -/
def softmaxScore (p v : ι → ℝ) (i : ι) : ℝ :=
  v i - mean p v

/-- Softmax Fisher information bilinear form `I_p(u, v) = E_p[s_{p, u} · s_{p, v}]`. -/
def fisherBilinear (p u v : ι → ℝ) : ℝ :=
  ∑ i : ι, p i * softmaxScore p u i * softmaxScore p v i

/-- Softmax Fisher information quadratic form `vᵀ F(p) v = E_p[s_{p, v}²]`. -/
def fisherQuadForm (p v : ι → ℝ) : ℝ :=
  ∑ i : ι, p i * (softmaxScore p v i) ^ 2

theorem fisherBilinear_eq_softmaxJacobian {p : ι → ℝ} (hsum : ∑ i : ι, p i = 1) (u v : ι → ℝ) :
    fisherBilinear p u v = ∑ i : ι, u i * softmaxJacobian p v i ∧
      fisherBilinear p u v = probCov p u v := by
  have hcov : fisherBilinear p u v = probCov p u v := rfl
  exact ⟨hcov.trans (softmaxJacobian_bilinear_eq_cov hsum u v).symm, hcov⟩

theorem fisherQuadForm_eq_softmaxJacobian_quad {p : ι → ℝ} (hsum : ∑ i : ι, p i = 1) (v : ι → ℝ) :
    fisherQuadForm p v = ∑ i : ι, v i * softmaxJacobian p v i ∧
      fisherQuadForm p v = probVar p v := by
  have hvar : fisherQuadForm p v = probVar p v := rfl
  exact ⟨hvar.trans (softmaxJacobian_quad_eq_var hsum v).symm, hvar⟩

theorem fisherQuadForm_psd {p : ι → ℝ} (hp : IsProbVec p) (v : ι → ℝ) :
    0 ≤ fisherQuadForm p v := by
  rw [(fisherQuadForm_eq_softmaxJacobian_quad hp.2 v).1]
  exact softmaxJacobian_psd hp v

theorem fisherQuadForm_popoviciu_le {p : ι → ℝ} (hp : IsProbVec p) (v : ι → ℝ) {m M : ℝ}
    (hlo : ∀ i, m ≤ v i) (hhi : ∀ i, v i ≤ M) :
    fisherQuadForm p v ≤ (1 / 4 : ℝ) * (M - m) ^ 2 := by
  rw [(fisherQuadForm_eq_softmaxJacobian_quad hp.2 v).2]
  exact popoviciu_var_le hp v hlo hhi

/-- Kullback–Leibler divergence `D_KL(p ‖ q) = ∑_i p_i log (p_i / q_i)` (with `0 log 0 = 0`). -/
def klDiv (p q : ι → ℝ) : ℝ :=
  ∑ i : ι, p i * Real.log (p i / q i)

/-- Partition function `Z(q, β, r) = ∑_i q_i exp(β r_i)` for a tilted reference prior `q`. -/
def tiltedPartition (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) : ℝ :=
  ∑ i : ι, q i * Real.exp (β * r i)

/-- Exponentially tilted policy `π*(i) = q_i exp(β r_i) / ∑_j q_j exp(β r_j)`. -/
def tiltedSoftmax (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) (i : ι) : ℝ :=
  q i * Real.exp (β * r i) / tiltedPartition q β r

/-- KL-regularized free energy `β⁻¹ log (∑_i q_i exp(β r_i))`. -/
def tiltedFreeEnergy (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) : ℝ :=
  β⁻¹ * Real.log (tiltedPartition q β r)

theorem klDiv_self (p : ι → ℝ) : klDiv p p = 0 :=
  Finset.sum_eq_zero fun i _ => by
    by_cases h : p i = 0
    · simp [h]
    · rw [div_self h, Real.log_one, mul_zero]

omit [Fintype ι] in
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
          rw [show (q i * P) / (p i * Q) = (P / Q) / (p i / q i) by field_simp [hq_pos.ne', hpi_pos.ne', hQ.ne'],
            Real.log_div (div_pos hP_pos hQ).ne' (div_pos hpi_pos hq_pos).ne'] at hlog
          have hmul := mul_le_mul_of_nonneg_left hlog hpi_pos.le
          rw [show p i * ((P / Q) / (p i / q i) - 1) = (P / Q) * q i - p i by
            field_simp [hpi_pos.ne', hq_pos.ne', hQ.ne']] at hmul
          linarith
    have hsum := Finset.sum_le_sum hterm
    have hlhs : ∑ i ∈ S, (p i - (P / Q) * q i) = 0 := by
      rw [Finset.sum_sub_distrib, ← Finset.mul_sum]; change P - (P / Q) * Q = 0; field_simp [hQ.ne']; ring
    rw [hlhs, Finset.sum_sub_distrib, ← Finset.sum_mul] at hsum; linarith

theorem klDiv_nonneg {p q : ι → ℝ} (hp : IsProbVec p) (hq : IsStrictProbVec q) :
    0 ≤ klDiv p q := by
  have h := log_sum_inequality Finset.univ p q (fun i _ => hp.1 i) (fun i _ => hq.1 i) (by rw [hq.2]; norm_num)
  rwa [hp.2, hq.2, div_one, Real.log_one, mul_zero] at h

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

theorem rlhf_kl_variational_identity [Nonempty ι] {p q : ι → ℝ} (hp : IsProbVec p)
    (hq : ∀ i, 0 < q i) (r : ι → ℝ) {β : ℝ} (hβ : 0 < β) :
    (∑ i : ι, p i * r i) - β⁻¹ * klDiv p q =
      tiltedFreeEnergy q β r - β⁻¹ * klDiv p (tiltedSoftmax q β r) := by
  unfold klDiv tiltedFreeEnergy
  have hZ_pos := tiltedPartition_pos hq β r
  have hterm : ∀ i : ι, p i * Real.log (p i / tiltedSoftmax q β r i) =
      p i * Real.log (p i / q i) - β * (p i * r i) + p i * Real.log (tiltedPartition q β r) := fun i => by
    rcases eq_or_lt_of_le (hp.1 i) with h0 | hpos
    · rw [← h0]; simp
    · have hratio : p i / tiltedSoftmax q β r i = (p i / q i) * tiltedPartition q β r / Real.exp (β * r i) := by
        unfold tiltedSoftmax; field_simp [(hq i).ne', hZ_pos.ne', (Real.exp_pos (β * r i)).ne']
      rw [hratio, Real.log_div (mul_pos (div_pos hpos (hq i)) hZ_pos).ne' (Real.exp_pos _).ne',
        Real.log_mul (div_pos hpos (hq i)).ne' hZ_pos.ne', Real.log_exp]; ring
  rw [Finset.sum_congr rfl fun i _ => hterm i, Finset.sum_add_distrib, Finset.sum_sub_distrib,
    ← Finset.mul_sum, ← Finset.sum_mul, hp.2, one_mul]
  field_simp [hβ.ne']; ring

/-- Entropic Optimal Transport Gibbs plan `π*_{ij} = u_i exp(-C_{ij} / ε) v_j`. -/
def gibbsPlan {I J : Type*} (C : I → J → ℝ) (ε : ℝ) (u : I → ℝ) (v : J → ℝ) (i : I) (j : J) : ℝ :=
  u i * Real.exp (-C i j / ε) * v j

/-- Row sum `r_i(π) = ∑_j π_{ij}`. -/
def rowSum {I J : Type*} [Fintype J] (π : I → J → ℝ) (i : I) : ℝ :=
  ∑ j : J, π i j

/-- Sinkhorn row-normalization projection onto target row marginal `p`. -/
def rowNormalize {I J : Type*} [Fintype J] (π : I → J → ℝ) (p : I → ℝ) (i : I) (j : J) : ℝ :=
  π i j * (p i / rowSum π i)

end

end AnalyticPrimitives

/-! ### Section 0B: Residual Block Bi-Lipschitz Invertibility & Quantization Primitives -/

section ResidualInvertibilityPrimitives

variable {E : Type*} [NormedAddCommGroup E]

/-- Residual block `B(x) = x + f(x)`. -/
def resBlock (f : E → E) (x : E) : E :=
  x + f x

theorem resBlock_bilipschitz {f : E → E} {L : ℝ}
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) (x y : E) :
    (1 - L) * ‖x - y‖ ≤ ‖resBlock f x - resBlock f y‖ ∧
      ‖resBlock f x - resBlock f y‖ ≤ (1 + L) * ‖x - y‖ := by
  have hdiff : resBlock f x - resBlock f y = (x - y) + (f x - f y) := by
    unfold resBlock
    abel
  rw [hdiff]
  have hf := hLip x y
  constructor
  · have htri : ‖x - y‖ - ‖f x - f y‖ ≤ ‖(x - y) + (f x - f y)‖ := by
      have h := norm_sub_norm_le (x - y) (-(f x - f y))
      rw [sub_neg_eq_add, norm_neg] at h
      exact h
    linarith
  · have htri : ‖(x - y) + (f x - f y)‖ ≤ ‖x - y‖ + ‖f x - f y‖ := norm_add_le _ _
    linarith

theorem resBlock_injective {f : E → E} {L : ℝ} (hL1 : L < 1)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) :
    Function.Injective (resBlock f) := by
  intro x y hxy
  have hlo := (resBlock_bilipschitz hLip x y).1
  rw [hxy, sub_self, norm_zero] at hlo
  have hpos : 0 < 1 - L := sub_pos.mpr hL1
  have hnorm0 : ‖x - y‖ ≤ 0 := nonpos_of_mul_nonpos_right hlo hpos
  exact sub_eq_zero.mp (norm_eq_zero.mp (le_antisymm hnorm0 (norm_nonneg _)))

theorem resBlock_bijective_of_complete [CompleteSpace E] {f : E → E} {L : ℝ}
    (hL0 : 0 ≤ L) (hL1 : L < 1)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) :
    Function.Bijective (resBlock f) := by
  refine ⟨resBlock_injective hL1 hLip, ?_⟩
  intro y
  let g : E → E := fun x => y - f x
  have hLip_g : LipschitzWith ⟨L, hL0⟩ g := by
    refine LipschitzWith.of_dist_le_mul fun a b => ?_
    rw [dist_eq_norm, dist_eq_norm]
    show ‖(y - f a) - (y - f b)‖ ≤ L * ‖a - b‖
    have hsub : (y - f a) - (y - f b) = -(f a - f b) := by abel
    rw [hsub, norm_neg]
    exact hLip a b
  have hContr : ContractingWith ⟨L, hL0⟩ g := ⟨hL1, hLip_g⟩
  obtain ⟨x, hx_fix, _, _⟩ := hContr.exists_fixedPoint y (edist_ne_top y (g y))
  refine ⟨x, ?_⟩
  have hgx : y - f x = x := hx_fix
  unfold resBlock
  exact (sub_eq_iff_eq_add.mp hgx).symm

/-- Sequential composition of a list of residual blocks `[f₁, …, f_d]`. -/
def evalResStack : List (E → E) → E → E
  | [], x => x
  | f :: fs, x => evalResStack fs (resBlock f x)

/-- Lower bi-Lipschitz product `∏_ℓ (1 - L_ℓ)` across a heterogeneous stack. -/
def prodLower (Ls : List ℝ) : ℝ :=
  (Ls.map (fun L => 1 - L)).prod

/-- Upper bi-Lipschitz product `∏_ℓ (1 + L_ℓ)` across a heterogeneous stack. -/
def prodUpper (Ls : List ℝ) : ℝ :=
  (Ls.map (fun L => 1 + L)).prod

theorem prodLower_nonneg : ∀ {Ls : List ℝ}, (∀ L ∈ Ls, L ≤ 1) → 0 ≤ prodLower Ls
  | [], _ => by simp [prodLower]
  | L :: Ls, h => by
    simp only [prodLower, List.map_cons, List.prod_cons]
    have h1 : 0 ≤ 1 - L := sub_nonneg.mpr (h L (List.mem_cons_self ..))
    have h2 : 0 ≤ prodLower Ls := prodLower_nonneg (fun a ha => h a (List.mem_cons_of_mem L ha))
    exact mul_nonneg h1 h2

theorem prodLower_pos : ∀ {Ls : List ℝ}, (∀ L ∈ Ls, L < 1) → 0 < prodLower Ls
  | [], _ => by simp [prodLower]
  | L :: Ls, h => by
    simp only [prodLower, List.map_cons, List.prod_cons]
    have h1 : 0 < 1 - L := sub_pos.mpr (h L (List.mem_cons_self ..))
    have h2 : 0 < prodLower Ls := prodLower_pos (fun a ha => h a (List.mem_cons_of_mem L ha))
    exact mul_pos h1 h2

theorem prodUpper_nonneg : ∀ {Ls : List ℝ}, (∀ L ∈ Ls, 0 ≤ L) → 0 ≤ prodUpper Ls
  | [], _ => by simp [prodUpper]
  | L :: Ls, h => by
    simp only [prodUpper, List.map_cons, List.prod_cons]
    have h1 : 0 ≤ 1 + L := by linarith [h L (List.mem_cons_self ..)]
    have h2 : 0 ≤ prodUpper Ls := prodUpper_nonneg (fun a ha => h a (List.mem_cons_of_mem L ha))
    exact mul_nonneg h1 h2

theorem resBlock_iterate_bilipschitz {f : E → E} {L : ℝ}
    (hL0 : 0 ≤ L) (hL1 : L ≤ 1)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) (d : ℕ) (x y : E) :
    (1 - L) ^ d * ‖x - y‖ ≤ ‖(resBlock f)^[d] x - (resBlock f)^[d] y‖ ∧
      ‖(resBlock f)^[d] x - (resBlock f)^[d] y‖ ≤ (1 + L) ^ d * ‖x - y‖ := by
  induction d with
  | zero => simp
  | succ k ih =>
    rw [Function.iterate_succ_apply', Function.iterate_succ_apply']
    obtain ⟨hlo, hhi⟩ := resBlock_bilipschitz hLip ((resBlock f)^[k] x) ((resBlock f)^[k] y)
    have h1L : 0 ≤ 1 - L := sub_nonneg.mpr hL1
    have h1Lp : 0 ≤ 1 + L := by linarith
    constructor
    · calc (1 - L) ^ (k + 1) * ‖x - y‖
          = (1 - L) * ((1 - L) ^ k * ‖x - y‖) := by rw [pow_succ', mul_assoc]
        _ ≤ (1 - L) * ‖(resBlock f)^[k] x - (resBlock f)^[k] y‖ :=
            mul_le_mul_of_nonneg_left ih.1 h1L
        _ ≤ ‖resBlock f ((resBlock f)^[k] x) - resBlock f ((resBlock f)^[k] y)‖ := hlo
    · calc ‖resBlock f ((resBlock f)^[k] x) - resBlock f ((resBlock f)^[k] y)‖
          ≤ (1 + L) * ‖(resBlock f)^[k] x - (resBlock f)^[k] y‖ := hhi
        _ ≤ (1 + L) * ((1 + L) ^ k * ‖x - y‖) :=
            mul_le_mul_of_nonneg_left ih.2 h1Lp
        _ = (1 + L) ^ (k + 1) * ‖x - y‖ := by rw [pow_succ', mul_assoc]

theorem evalResStack_heterogeneous_bilipschitz :
    ∀ (blocks : List ((E → E) × ℝ)),
      (∀ p ∈ blocks, 0 ≤ p.2 ∧ p.2 ≤ 1 ∧ ∀ x y : E, ‖p.1 x - p.1 y‖ ≤ p.2 * ‖x - y‖) →
      ∀ x y : E,
        prodLower (blocks.map Prod.snd) * ‖x - y‖ ≤
          ‖evalResStack (blocks.map Prod.fst) x - evalResStack (blocks.map Prod.fst) y‖ ∧
        ‖evalResStack (blocks.map Prod.fst) x - evalResStack (blocks.map Prod.fst) y‖ ≤
          prodUpper (blocks.map Prod.snd) * ‖x - y‖
  | [], _, x, y => by simp [evalResStack, prodLower, prodUpper]
  | (f, L) :: rest, hblocks, x, y => by
    have hhead := hblocks (f, L) (List.mem_cons_self ..)
    have hrest : ∀ p ∈ rest, 0 ≤ p.2 ∧ p.2 ≤ 1 ∧ ∀ a b : E, ‖p.1 a - p.1 b‖ ≤ p.2 * ‖a - b‖ :=
      fun p hp => hblocks p (List.mem_cons_of_mem (f, L) hp)
    obtain ⟨hstep_lo, hstep_hi⟩ := resBlock_bilipschitz hhead.2.2 x y
    obtain ⟨hih_lo, hih_hi⟩ :=
      evalResStack_heterogeneous_bilipschitz rest hrest (resBlock f x) (resBlock f y)
    have hlo_nn : 0 ≤ prodLower (rest.map Prod.snd) :=
      prodLower_nonneg (by
        intro a ha
        rcases List.mem_map.mp ha with ⟨p, hp, rfl⟩
        exact (hrest p hp).2.1)
    have hhi_nn : 0 ≤ prodUpper (rest.map Prod.snd) :=
      prodUpper_nonneg (by
        intro a ha
        rcases List.mem_map.mp ha with ⟨p, hp, rfl⟩
        exact (hrest p hp).1)
    simp only [List.map_cons, evalResStack, prodLower, prodUpper, List.prod_cons]
    constructor
    · calc (1 - L) * prodLower (rest.map Prod.snd) * ‖x - y‖
          = prodLower (rest.map Prod.snd) * ((1 - L) * ‖x - y‖) := by ring
        _ ≤ prodLower (rest.map Prod.snd) * ‖resBlock f x - resBlock f y‖ :=
            mul_le_mul_of_nonneg_left hstep_lo hlo_nn
        _ ≤ ‖evalResStack (rest.map Prod.fst) (resBlock f x) -
              evalResStack (rest.map Prod.fst) (resBlock f y)‖ := hih_lo
    · calc ‖evalResStack (rest.map Prod.fst) (resBlock f x) -
              evalResStack (rest.map Prod.fst) (resBlock f y)‖
          ≤ prodUpper (rest.map Prod.snd) * ‖resBlock f x - resBlock f y‖ := hih_hi
        _ ≤ prodUpper (rest.map Prod.snd) * ((1 + L) * ‖x - y‖) :=
            mul_le_mul_of_nonneg_left hstep_hi hhi_nn
        _ = (1 + L) * prodUpper (rest.map Prod.snd) * ‖x - y‖ := by ring

theorem evalResStack_heterogeneous_bijective [CompleteSpace E] :
    ∀ (blocks : List ((E → E) × ℝ)),
      (∀ p ∈ blocks, 0 ≤ p.2 ∧ p.2 < 1 ∧ ∀ x y : E, ‖p.1 x - p.1 y‖ ≤ p.2 * ‖x - y‖) →
      Function.Bijective (evalResStack (blocks.map Prod.fst))
  | [], _ => Function.bijective_id
  | (f, L) :: rest, hblocks => by
    have hhead := hblocks (f, L) (List.mem_cons_self ..)
    have hrest : ∀ p ∈ rest, 0 ≤ p.2 ∧ p.2 < 1 ∧ ∀ a b : E, ‖p.1 a - p.1 b‖ ≤ p.2 * ‖a - b‖ :=
      fun p hp => hblocks p (List.mem_cons_of_mem (f, L) hp)
    have hf := resBlock_bijective_of_complete hhead.1 hhead.2.1 hhead.2.2
    have hfs := evalResStack_heterogeneous_bijective rest hrest
    exact hfs.comp hf

/-- Coordinatewise uniform `Δ`-quantizer on `EuclideanSpace ℝ (Fin n)`:
every coordinate rounds within half-step `|q(z)_j - z_j| ≤ Δ / 2`. -/
def IsCoordQuantizer {n : ℕ} (Δ : ℝ)
    (q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)) : Prop :=
  ∀ z : EuclideanSpace ℝ (Fin n), ∀ j : Fin n, |q z j - z j| ≤ Δ / 2

theorem coord_quantizer_l2_error_le {n : ℕ} {Δ : ℝ} (hΔ : 0 ≤ Δ)
    {q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)} (hq : IsCoordQuantizer Δ q)
    (z : EuclideanSpace ℝ (Fin n)) :
    ‖q z - z‖ ≤ (Δ / 2) * Real.sqrt (n : ℝ) := by
  have hsq : ‖q z - z‖ ^ 2 ≤ ((Δ / 2) * Real.sqrt (n : ℝ)) ^ 2 := by
    rw [EuclideanSpace.norm_sq_eq, mul_pow, Real.sq_sqrt (Nat.cast_nonneg n)]
    calc ∑ j : Fin n, ‖(q z - z) j‖ ^ 2
        = ∑ j : Fin n, |q z j - z j| ^ 2 := by
          refine Finset.sum_congr rfl fun j _ => ?_
          simp [Real.norm_eq_abs]
      _ ≤ ∑ _j : Fin n, (Δ / 2) ^ 2 :=
          Finset.sum_le_sum fun j _ => pow_le_pow_left₀ (abs_nonneg _) (hq z j) 2
      _ = (n : ℝ) * (Δ / 2) ^ 2 := by
          simp [Finset.sum_const, nsmul_eq_mul]
      _ = (Δ / 2) ^ 2 * (n : ℝ) := by ring
  have hrhs : 0 ≤ (Δ / 2) * Real.sqrt (n : ℝ) := by positivity
  nlinarith [norm_nonneg (q z - z), sq_nonneg ((Δ / 2) * Real.sqrt (n : ℝ) - ‖q z - z‖)]

theorem quantized_separation_lower_bound {n : ℕ} {Δ : ℝ} (hΔ : 0 ≤ Δ)
    {q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)} (hq : IsCoordQuantizer Δ q)
    (z₁ z₂ : EuclideanSpace ℝ (Fin n)) :
    ‖z₁ - z₂‖ - Δ * Real.sqrt (n : ℝ) ≤ ‖q z₁ - q z₂‖ := by
  have hsplit : z₁ - z₂ = (z₁ - q z₁) + (q z₁ - q z₂) + (q z₂ - z₂) := by abel
  have htri : ‖z₁ - z₂‖ ≤ ‖z₁ - q z₁‖ + ‖q z₁ - q z₂‖ + ‖q z₂ - z₂‖ := by
    rw [hsplit]
    exact le_trans (norm_add_le _ _) (add_le_add (norm_add_le _ _) le_rfl)
  have he1 : ‖z₁ - q z₁‖ ≤ (Δ / 2) * Real.sqrt (n : ℝ) := by
    rw [norm_sub_rev]
    exact coord_quantizer_l2_error_le hΔ hq z₁
  have he2 : ‖q z₂ - z₂‖ ≤ (Δ / 2) * Real.sqrt (n : ℝ) :=
    coord_quantizer_l2_error_le hΔ hq z₂
  linarith

theorem quantized_resStack_separation_lower_bound {n : ℕ} {Δ : ℝ} (hΔ : 0 ≤ Δ)
    (blocks : List ((EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)) × ℝ))
    (hblocks : ∀ p ∈ blocks, 0 ≤ p.2 ∧ p.2 ≤ 1 ∧
      ∀ a b : EuclideanSpace ℝ (Fin n), ‖p.1 a - p.1 b‖ ≤ p.2 * ‖a - b‖)
    {q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)} (hq : IsCoordQuantizer Δ q)
    (x y : EuclideanSpace ℝ (Fin n)) :
    prodLower (blocks.map Prod.snd) * ‖x - y‖ - Δ * Real.sqrt (n : ℝ) ≤
      ‖q (evalResStack (blocks.map Prod.fst) x) - q (evalResStack (blocks.map Prod.fst) y)‖ := by
  have hlo := (evalResStack_heterogeneous_bilipschitz blocks hblocks x y).1
  have hqsep := quantized_separation_lower_bound hΔ hq
    (evalResStack (blocks.map Prod.fst) x) (evalResStack (blocks.map Prod.fst) y)
  linarith

theorem quantized_resStack_zero_collision {n : ℕ} {Δ : ℝ} (hΔ : 0 ≤ Δ)
    (blocks : List ((EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)) × ℝ))
    (hblocks : ∀ p ∈ blocks, 0 ≤ p.2 ∧ p.2 < 1 ∧
      ∀ a b : EuclideanSpace ℝ (Fin n), ‖p.1 a - p.1 b‖ ≤ p.2 * ‖a - b‖)
    {q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)} (hq : IsCoordQuantizer Δ q)
    {x y : EuclideanSpace ℝ (Fin n)}
    (hsep : Δ * Real.sqrt (n : ℝ) / prodLower (blocks.map Prod.snd) < ‖x - y‖) :
    q (evalResStack (blocks.map Prod.fst) x) ≠ q (evalResStack (blocks.map Prod.fst) y) := by
  have hle : ∀ p ∈ blocks, 0 ≤ p.2 ∧ p.2 ≤ 1 ∧
      ∀ a b : EuclideanSpace ℝ (Fin n), ‖p.1 a - p.1 b‖ ≤ p.2 * ‖a - b‖ :=
    fun p hp => ⟨(hblocks p hp).1, (hblocks p hp).2.1.le, (hblocks p hp).2.2⟩
  have hpos : 0 < prodLower (blocks.map Prod.snd) :=
    prodLower_pos (by
      intro a ha
      rcases List.mem_map.mp ha with ⟨p, hp, rfl⟩
      exact (hblocks p hp).2.1)
  have hmul : Δ * Real.sqrt (n : ℝ) < prodLower (blocks.map Prod.snd) * ‖x - y‖ := by
    have := (div_lt_iff₀ hpos).mp hsep
    linarith
  have hlb := quantized_resStack_separation_lower_bound hΔ blocks hle hq x y
  intro heq
  rw [heq, sub_self, norm_zero] at hlb
  linarith

theorem quantized_resBlock_iterate_zero_collision {n : ℕ} {Δ L : ℝ} (d : ℕ)
    (hΔ : 0 ≤ Δ) (hL0 : 0 ≤ L) (hL1 : L < 1)
    {f q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)}
    (hLip : ∀ a b : EuclideanSpace ℝ (Fin n), ‖f a - f b‖ ≤ L * ‖a - b‖)
    (hq : IsCoordQuantizer Δ q)
    {x y : EuclideanSpace ℝ (Fin n)}
    (hsep : Δ * Real.sqrt (n : ℝ) / (1 - L) ^ d < ‖x - y‖) :
    q ((resBlock f)^[d] x) ≠ q ((resBlock f)^[d] y) := by
  have hpos : 0 < (1 - L) ^ d := pow_pos (sub_pos.mpr hL1) d
  have hmul : Δ * Real.sqrt (n : ℝ) < (1 - L) ^ d * ‖x - y‖ := by
    have := (div_lt_iff₀ hpos).mp hsep
    linarith
  have hlo := (resBlock_iterate_bilipschitz hL0 hL1.le hLip d x y).1
  have hqsep := quantized_separation_lower_bound hΔ hq ((resBlock f)^[d] x) ((resBlock f)^[d] y)
  intro heq
  rw [heq, sub_self, norm_zero] at hqsep
  linarith

end ResidualInvertibilityPrimitives

/-! ### Section 0C: Discrete Graph Coboundary, LoRA Bilinear Firewall, Walsh–Fourier & Tseitin -/

section CombinatorialAndAlgebraicPrimitives

/-- Directed multigraph with vertex type `V`, edge type `E`, and incidence maps `src`, `tgt`. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

/-- Discrete 0-to-1 coboundary (graph gradient): `(d₀ φ)(e) = φ(tgt e) - φ(src e)`. -/
def d0 {V E : Type*} (G : DirGraph V E) (φ : V → ℝ) (e : E) : ℝ :=
  φ (G.tgt e) - φ (G.src e)

/-- A 1-cochain `ω : E → ℝ` is exact if it is the coboundary of some 0-cochain `φ : V → ℝ`. -/
def IsExact {V E : Type*} (G : DirGraph V E) (ω : E → ℝ) : Prop :=
  ∃ φ : V → ℝ, ω = d0 G φ

/-- Cyclic successor `i ↦ (i + 1) mod n` on `Fin n` (`0 < n`). -/
def cycNext {n : ℕ} (hn : 0 < n) (i : Fin n) : Fin n :=
  ⟨(i.val + 1) % n, Nat.mod_lt _ hn⟩

private lemma cycNext_val {n : ℕ} (hn : 0 < n) (x : Fin n) :
    (cycNext hn x).val = if x.val + 1 < n then x.val + 1 else 0 := by
  dsimp only [cycNext]
  split_ifs with hlt
  · exact Nat.mod_eq_of_lt hlt
  · have heq : x.val + 1 = n := by omega
    rw [heq, Nat.mod_self]

/-- Directed `n`-cycle graph `C_n`. -/
def cycleGraph (n : ℕ) (hn : 0 < n) : DirGraph (Fin n) (Fin n) where
  src := id
  tgt := cycNext hn

private lemma cycNext_bijective {n : ℕ} (hn : 0 < n) : Function.Bijective (cycNext hn) := by
  refine Finite.injective_iff_bijective.mp ?_
  intro a b hab
  have hval : (cycNext hn a).val = (cycNext hn b).val := congrArg Fin.val hab
  rw [cycNext_val, cycNext_val] at hval
  apply Fin.ext
  split_ifs at hval <;> omega

/-- Every coboundary `d₀ φ` on the `n`-cycle sums to `0`. -/
theorem cycle_d0_sum_zero {n : ℕ} (hn : 0 < n) (φ : Fin n → ℝ) :
    ∑ e : Fin n, d0 (cycleGraph n hn) φ e = 0 := by
  unfold d0 cycleGraph
  simp only [id_eq]
  rw [Finset.sum_sub_distrib]
  let hbij := Equiv.ofBijective (cycNext hn) (cycNext_bijective hn)
  have hsum : (∑ e : Fin n, φ (cycNext hn e)) = ∑ e : Fin n, φ e := by
    simpa [hbij] using Equiv.sum_comp hbij φ
  rw [hsum, sub_self]

/-- Exact `H¹(C_n; ℝ) ≅ ℝ` criterion: a 1-cochain on `C_n` is exact iff its cycle sum vanishes. -/
theorem cycle_h1_exact_iff_sum_zero {n : ℕ} (hn : 0 < n) (ω : Fin n → ℝ) :
    IsExact (cycleGraph n hn) ω ↔ ∑ e : Fin n, ω e = 0 := by
  constructor
  · rintro ⟨φ, rfl⟩; exact cycle_d0_sum_zero hn φ
  · intro hsum0
    let φ : Fin n → ℝ := fun v => ∑ j : Fin v.val, ω ⟨j.val, by omega⟩
    have hsum_cast : ∀ (m₁ m₂ : ℕ) (_hm : m₁ = m₂) (_hm₁ : m₁ ≤ n) (_hm₂ : m₂ ≤ n),
        (∑ j : Fin m₁, ω ⟨j.val, by omega⟩) = ∑ j : Fin m₂, ω ⟨j.val, by omega⟩ := by
      rintro m₁ _ rfl _ _; rfl
    refine ⟨φ, funext fun e => ?_⟩
    dsimp only [d0, cycleGraph, id, cycNext, φ]
    by_cases hlt : e.val + 1 < n
    · rw [hsum_cast _ (e.val + 1) (Nat.mod_eq_of_lt hlt) (Nat.mod_lt _ hn).le hlt.le,
        Fin.sum_univ_castSucc]
      simp only [Fin.val_castSucc, Fin.val_last, Fin.eta]; ring
    · have heq : e.val + 1 = n := by omega
      have hmod_lt : (e.val + 1) % n < n := Nat.mod_lt _ hn
      have h0 : (∑ j : Fin ((e.val + 1) % n), ω ⟨j.val, by omega⟩) = 0 := by
        rw [hsum_cast _ 0 (by rw [heq, Nat.mod_self]) hmod_lt.le (Nat.zero_le n)]; simp
      have hfull : (∑ j : Fin n, ω j) = (∑ j : Fin e.val, ω ⟨j.val, by omega⟩) + ω e := by
        have hcast' : (∑ j : Fin n, ω j) = ∑ j : Fin (e.val + 1), ω ⟨j.val, by omega⟩ := by
          simpa only [Fin.eta] using hsum_cast n (e.val + 1) heq.symm le_rfl (by omega)
        rw [hcast', Fin.sum_univ_castSucc]; simp only [Fin.val_castSucc, Fin.val_last, Fin.eta]
      rw [h0]; linarith

/-- Sharp `H¹(C_n)` irreducible `L²` harmonic energy floor. -/
theorem cycle_h1_harmonic_energy_floor {n : ℕ} (hn : 0 < n) (ω φ : Fin n → ℝ) :
    ((∑ e : Fin n, ω e) ^ 2) / (n : ℝ) ≤
      ∑ e : Fin n, (ω e - d0 (cycleGraph n hn) φ e) ^ 2 := by
  have hsum_eq : ∑ e : Fin n, (ω e - d0 (cycleGraph n hn) φ e) = ∑ e : Fin n, ω e := by
    rw [Finset.sum_sub_distrib, cycle_d0_sum_zero hn φ, sub_zero]
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (Fin n))
    (fun _ => (1 : ℝ)) (fun e => ω e - d0 (cycleGraph n hn) φ e)
  simp only [one_mul, one_pow, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
    nsmul_eq_mul, mul_one, hsum_eq] at hcs
  have hn_pos : (0 : ℝ) < (n : ℝ) := by exact_mod_cast hn
  rw [div_le_iff₀ hn_pos]; linarith

/-- Exact `H¹(C_n)` uniform-harmonic projection achieving the minimum `L²` energy. -/
theorem cycle_h1_harmonic_projection {n : ℕ} (hn : 0 < n) (ω : Fin n → ℝ) :
    ∃ φ : Fin n → ℝ,
      (∀ e : Fin n, ω e = d0 (cycleGraph n hn) φ e + (∑ j : Fin n, ω j) / (n : ℝ)) ∧
      (∑ e : Fin n, (ω e - d0 (cycleGraph n hn) φ e) ^ 2) =
        ((∑ e : Fin n, ω e) ^ 2) / (n : ℝ) := by
  let hbar : ℝ := (∑ e : Fin n, ω e) / (n : ℝ)
  have hn_pos : (0 : ℝ) < (n : ℝ) := by exact_mod_cast hn
  have hrem0 : ∑ e : Fin n, (ω e - hbar) = 0 := by
    rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    show (∑ e : Fin n, ω e) - (n : ℝ) * ((∑ e : Fin n, ω e) / (n : ℝ)) = 0
    rw [mul_div_cancel₀ _ hn_pos.ne', sub_self]
  obtain ⟨φ, hφ⟩ := (cycle_h1_exact_iff_sum_zero hn (fun e => ω e - hbar)).mpr hrem0
  refine ⟨φ, fun e => by linarith [congrFun hφ e], ?_⟩
  rw [Finset.sum_congr rfl (fun e _ => by rw [show ω e - d0 (cycleGraph n hn) φ e = hbar by
      linarith [congrFun hφ e]]),
    Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  show (n : ℝ) * (((∑ e : Fin n, ω e) / (n : ℝ)) ^ 2) = ((∑ e : Fin n, ω e) ^ 2) / (n : ℝ)
  field_simp [hn_pos.ne']

/-- Gated activation `z ↦ z * ψ z`. -/
def gatedAct (ψ : ℝ → ℝ) (z : ℝ) : ℝ :=
  z * ψ z

/-- Bias-free matrix GLU block `x ↦ W_d ((W_g x) ⊙ ψ(W_g x) ⊙ (W_u x))`. -/
def gluMatrix {m n p : ℕ} (ψ : ℝ → ℝ) (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) : Fin p → ℝ :=
  Wd.mulVec fun i => gatedAct ψ (Wg.mulVec x i) * Wu.mulVec x i

/-- Rank-`≤ r` scaled LoRA weight update `ΔW = scale • (B * A)`. -/
def loraDelta {p r n : ℕ} (scale : ℝ) (B : Matrix (Fin p) (Fin r) ℝ)
    (A : Matrix (Fin r) (Fin n) ℝ) : Matrix (Fin p) (Fin n) ℝ :=
  scale • (B * A)

/-- Zero-overhead merged weight matrix `W' = W + scale • (B * A)`. -/
def loraMerged {p r n : ℕ} (W : Matrix (Fin p) (Fin n) ℝ) (scale : ℝ)
    (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) : Matrix (Fin p) (Fin n) ℝ :=
  W + loraDelta scale B A

/-- Symmetric bilinear interaction matrix `H_v ∈ ℝ^{n × n}` associated to `(W_g, W_u, W_d)` and
readout direction `v ∈ ℝ^p`:
`(H_v)_{ab} = (1/2) ∑_i (vᵀ W_d)_i ((W_g)_{ia} (W_u)_{ib} + (W_u)_{ia} (W_g)_{ib})`. -/
noncomputable def symBilinearMatrix {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  Matrix.of fun a b =>
    (1 / 2 : ℝ) * ∑ i : Fin m,
      (∑ r : Fin p, v r * Wd r i) * (Wg i a * Wu i b + Wu i a * Wg i b)

theorem dotProduct_mulVec_eq_transpose {p r : ℕ}
    (B : Matrix (Fin p) (Fin r) ℝ) (v : Fin p → ℝ) (y : Fin r → ℝ) :
    dotProduct v (B.mulVec y) = dotProduct (Bᵀ.mulVec v) y := by
  simp only [dotProduct, Matrix.mulVec, Matrix.transpose_apply]
  calc
    ∑ i : Fin p, v i * ∑ j : Fin r, B i j * y j
      = ∑ i : Fin p, ∑ j : Fin r, v i * (B i j * y j) :=
        Finset.sum_congr rfl fun i _ => Finset.mul_sum _ _ _
    _ = ∑ j : Fin r, ∑ i : Fin p, B i j * v i * y j := by
        rw [Finset.sum_comm]
        refine Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun i _ => by ring
    _ = ∑ j : Fin r, (∑ i : Fin p, B i j * v i) * y j :=
        Finset.sum_congr rfl fun j _ => (Finset.sum_mul _ _ _).symm

theorem loraDelta_mulVec {p r n : ℕ} (scale : ℝ) (B : Matrix (Fin p) (Fin r) ℝ)
    (A : Matrix (Fin r) (Fin n) ℝ) (x : Fin n → ℝ) :
    (loraDelta scale B A).mulVec x = scale • B.mulVec (A.mulVec x) := by
  unfold loraDelta
  have h1 : (scale • (B * A)).mulVec x = scale • (B * A).mulVec x := by
    funext i
    simp [Matrix.mulVec, dotProduct, Finset.mul_sum, mul_assoc]
  rw [h1, Matrix.mulVec_mulVec]

theorem loraDelta_orth_readout_zero {p r n : ℕ} (W : Matrix (Fin p) (Fin n) ℝ) (scale : ℝ)
    (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) {v : Fin p → ℝ}
    (hker : Bᵀ.mulVec v = 0) (x : Fin n → ℝ) :
    dotProduct v ((loraDelta scale B A).mulVec x) = 0 ∧
      dotProduct v ((loraMerged W scale B A).mulVec x) = dotProduct v (W.mulVec x) := by
  have h0 : dotProduct v ((loraDelta scale B A).mulVec x) = 0 := by
    rw [loraDelta_mulVec, dotProduct_smul, dotProduct_mulVec_eq_transpose, hker, zero_dotProduct,
      smul_zero]
  refine ⟨h0, ?_⟩
  unfold loraMerged
  rw [Matrix.add_mulVec, dotProduct_add, h0, add_zero]

theorem symBilinearMatrix_add_Wd {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd ΔWd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) :
    symBilinearMatrix Wg Wu (Wd + ΔWd) v =
      symBilinearMatrix Wg Wu Wd v + symBilinearMatrix Wg Wu ΔWd v := by
  ext a b
  simp only [symBilinearMatrix, Matrix.of_apply, Matrix.add_apply]
  rw [← mul_add, ← Finset.sum_add_distrib]
  congr 1
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [← add_mul, ← Finset.sum_add_distrib]
  congr 1
  refine Finset.sum_congr rfl fun r _ => by ring

theorem symBilinearMatrix_loraWd_shift {m n p r : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (scale : ℝ)
    (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin m) ℝ) (v : Fin p → ℝ) :
    symBilinearMatrix Wg Wu (loraMerged Wd scale B A) v =
      symBilinearMatrix Wg Wu Wd v + scale • symBilinearMatrix Wg Wu A (Bᵀ.mulVec v) := by
  unfold loraMerged
  rw [symBilinearMatrix_add_Wd]
  congr 1
  ext a b
  simp only [symBilinearMatrix, loraDelta, Matrix.of_apply, Matrix.smul_apply, smul_eq_mul,
    Matrix.mul_apply, Matrix.mulVec, dotProduct, Matrix.transpose_apply]
  have hcoeff : ∀ i : Fin m,
      ∑ r' : Fin p, v r' * (scale * ∑ k : Fin r, B r' k * A k i) =
        scale * ∑ k : Fin r, (∑ r' : Fin p, B r' k * v r') * A k i := by
    intro i
    calc
      ∑ r' : Fin p, v r' * (scale * ∑ k : Fin r, B r' k * A k i)
        = ∑ r' : Fin p, ∑ k : Fin r, scale * (B r' k * v r' * A k i) := by
          refine Finset.sum_congr rfl fun r' _ => ?_
          rw [← mul_assoc, Finset.mul_sum]
          refine Finset.sum_congr rfl fun k _ => by ring
      _ = ∑ k : Fin r, ∑ r' : Fin p, scale * (B r' k * v r' * A k i) := Finset.sum_comm
      _ = scale * ∑ k : Fin r, ∑ r' : Fin p, (B r' k * v r') * A k i := by
          rw [Finset.mul_sum]
          refine Finset.sum_congr rfl fun k _ => (Finset.mul_sum _ _ _).symm
      _ = scale * ∑ k : Fin r, (∑ r' : Fin p, B r' k * v r') * A k i := by
          congr 1
          refine Finset.sum_congr rfl fun k _ => (Finset.sum_mul _ _ _).symm
  simp_rw [hcoeff]
  calc
    (1 / 2 : ℝ) * ∑ i : Fin m,
        (scale * ∑ k : Fin r, (∑ r' : Fin p, B r' k * v r') * A k i) *
          (Wg i a * Wu i b + Wu i a * Wg i b)
      = (1 / 2 : ℝ) * (scale * ∑ i : Fin m,
          (∑ k : Fin r, (∑ r' : Fin p, B r' k * v r') * A k i) *
            (Wg i a * Wu i b + Wu i a * Wg i b)) := by
        congr 1
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun i _ => by ring
    _ = scale * ((1 / 2 : ℝ) * ∑ i : Fin m,
          (∑ k : Fin r, (∑ r' : Fin p, B r' k * v r') * A k i) *
            (Wg i a * Wu i b + Wu i a * Wg i b)) := by ring

/-- Orthogonal LoRA firewall (`v ∈ ker(Bᵀ)`): preserves both the symmetric bilinear interaction
matrix and every GLU readout along `v`. -/
theorem symBilinearMatrix_loraWd_firewall {m n p r : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (scale : ℝ)
    (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin m) ℝ)
    {v : Fin p → ℝ} (hker : Bᵀ.mulVec v = 0) :
    symBilinearMatrix Wg Wu (loraMerged Wd scale B A) v = symBilinearMatrix Wg Wu Wd v ∧
      (∀ (ψ : ℝ → ℝ) (x : Fin n → ℝ),
        dotProduct v (gluMatrix ψ Wg Wu (loraMerged Wd scale B A) x) =
          dotProduct v (gluMatrix ψ Wg Wu Wd x)) := by
  have hzero : symBilinearMatrix Wg Wu A (0 : Fin r → ℝ) = 0 := by
    ext a b
    simp [symBilinearMatrix]
  have hmat : symBilinearMatrix Wg Wu (loraMerged Wd scale B A) v =
      symBilinearMatrix Wg Wu Wd v := by
    rw [symBilinearMatrix_loraWd_shift, hker, hzero, smul_zero, add_zero]
  refine ⟨hmat, fun ψ x => ?_⟩
  unfold gluMatrix
  exact (loraDelta_orth_readout_zero Wd scale B A hker _).2

/-- The `n`-bit Boolean hypercube `{0, 1}^n` of cardinality `2^n`. -/
abbrev BoolCube (n : ℕ) : Type := Fin n → Fin 2

theorem card_boolCube (n : ℕ) : Fintype.card (BoolCube n) = 2 ^ n := by
  simp [BoolCube]

/-- Bit-flip involution at coordinate `i₀ : Fin n` on `BoolCube n`. -/
def flipCoord {n : ℕ} (i₀ : Fin n) (x : BoolCube n) : BoolCube n :=
  Function.update x i₀ ⟨1 - (x i₀).val, by omega⟩

/-- Walsh–Fourier character `χ_S(x) = ∏_{i ∈ S} (-1)^{x_i}` on `BoolCube n`. -/
def walshChar {n : ℕ} (S : Finset (Fin n)) (x : BoolCube n) : ℝ :=
  ∏ i ∈ S, (-1 : ℝ) ^ (x i).val

theorem walshChar_sq {n : ℕ} (S : Finset (Fin n)) (x : BoolCube n) :
    (walshChar S x) ^ 2 = 1 := by
  simp only [walshChar, ← Finset.prod_pow]
  refine Finset.prod_eq_one fun i _ => ?_
  rw [← pow_mul, mul_comm, pow_mul, neg_one_sq, one_pow]

private lemma neg_one_pow_flip {b : ℕ} (hb : b < 2) :
    (-1 : ℝ) ^ (1 - b) = -((-1 : ℝ) ^ b) := by
  have hcases : b = 0 ∨ b = 1 := by omega
  rcases hcases with rfl | rfl <;> norm_num

private lemma walshChar_flip_mem {n : ℕ} {S : Finset (Fin n)} {i₀ : Fin n}
    (hi : i₀ ∈ S) (x : BoolCube n) :
    walshChar S (flipCoord i₀ x) = -walshChar S x := by
  unfold walshChar
  rw [← Finset.mul_prod_erase S _ hi, ← Finset.mul_prod_erase S _ hi]
  have herase :
      (∏ i ∈ S.erase i₀, (-1 : ℝ) ^ (flipCoord i₀ x i).val) =
      ∏ i ∈ S.erase i₀, (-1 : ℝ) ^ (x i).val := by
    refine Finset.prod_congr rfl fun i hi_er => ?_
    have hne : i ≠ i₀ := Finset.ne_of_mem_erase hi_er
    simp [flipCoord, hne]
  rw [herase]
  simp only [flipCoord, Function.update_self]
  rw [neg_one_pow_flip (x i₀).isLt, neg_mul]

private lemma walshChar_flip_not_mem {n : ℕ} {S : Finset (Fin n)} {i₀ : Fin n}
    (hi : i₀ ∉ S) (x : BoolCube n) :
    walshChar S (flipCoord i₀ x) = walshChar S x := by
  unfold walshChar
  refine Finset.prod_congr rfl fun i hiS => ?_
  have hne : i ≠ i₀ := fun hEq => hi (hEq ▸ hiS)
  simp [flipCoord, hne]

private lemma flipCoord_involutive {n : ℕ} (i₀ : Fin n) :
    Function.Involutive (flipCoord i₀) := by
  intro x
  funext i
  by_cases hi : i = i₀
  · subst hi
    simp only [flipCoord, Function.update_self]
    ext
    dsimp
    omega
  · simp [flipCoord, hi]

theorem walshChar_orthogonality {n : ℕ} (S T : Finset (Fin n)) :
    (∑ x : BoolCube n, walshChar S x * walshChar T x) =
      if S = T then (2 : ℝ) ^ n else 0 := by
  by_cases hST : S = T
  · subst hST
    rw [if_pos rfl]
    have h1 : (∑ x : BoolCube n, walshChar S x * walshChar S x) =
        ∑ _x : BoolCube n, (1 : ℝ) := by
      refine Finset.sum_congr rfl fun x _ => ?_
      rw [← sq, walshChar_sq]
    rw [h1, Finset.sum_const, Finset.card_univ, card_boolCube]
    simp
  · rw [if_neg hST]
    have hex : ∃ i₀ : Fin n, (i₀ ∈ S ∧ i₀ ∉ T) ∨ (i₀ ∉ S ∧ i₀ ∈ T) := by
      by_contra hall
      apply hST
      ext i
      constructor
      · intro hiS
        exact by_contra fun hiT => hall ⟨i, Or.inl ⟨hiS, hiT⟩⟩
      · intro hiT
        exact by_contra fun hiS => hall ⟨i, Or.inr ⟨hiS, hiT⟩⟩
    rcases hex with ⟨i₀, hdiff⟩
    have hprod_neg : ∀ x : BoolCube n,
        walshChar S (flipCoord i₀ x) * walshChar T (flipCoord i₀ x) =
          -(walshChar S x * walshChar T x) := by
      intro x
      rcases hdiff with ⟨hiS, hiT⟩ | ⟨hiS, hiT⟩
      · rw [walshChar_flip_mem hiS, walshChar_flip_not_mem hiT, neg_mul]
      · rw [walshChar_flip_not_mem hiS, walshChar_flip_mem hiT, mul_neg]
    set Sum := ∑ x : BoolCube n, walshChar S x * walshChar T x
    let perm : Equiv.Perm (BoolCube n) := (flipCoord_involutive i₀).toPerm
    have hperm : (∑ x : BoolCube n, walshChar S (perm x) * walshChar T (perm x)) = Sum :=
      Equiv.sum_comp perm (fun x => walshChar S x * walshChar T x)
    have hneg : (∑ x : BoolCube n, walshChar S (perm x) * walshChar T (perm x)) = -Sum := by
      change (∑ x : BoolCube n, walshChar S (flipCoord i₀ x) * walshChar T (flipCoord i₀ x)) = -Sum
      have hc :
          (∑ x : BoolCube n, walshChar S (flipCoord i₀ x) * walshChar T (flipCoord i₀ x)) =
          ∑ x : BoolCube n, -(walshChar S x * walshChar T x) :=
        Finset.sum_congr rfl fun x _ => hprod_neg x
      rw [hc, Finset.sum_neg_distrib]
    linarith

theorem low_degree_orthogonal_to_parity {n : ℕ} (c : Finset (Fin n) → ℝ)
    (hdeg : ∀ S : Finset (Fin n), S.card = n → c S = 0) :
    (∑ x : BoolCube n,
        walshChar Finset.univ x * (∑ S : Finset (Fin n), c S * walshChar S x)) = 0 := by
  have hswap :
      (∑ x : BoolCube n, walshChar Finset.univ x * (∑ S : Finset (Fin n), c S * walshChar S x)) =
      ∑ S : Finset (Fin n), c S * (∑ x : BoolCube n, walshChar Finset.univ x * walshChar S x) := by
    trans (∑ x : BoolCube n, ∑ S : Finset (Fin n), c S * (walshChar Finset.univ x * walshChar S x))
    · refine Finset.sum_congr rfl fun x _ => ?_
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun S _ => by ring
    · rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun S _ => (Finset.mul_sum _ _ _).symm
  rw [hswap]
  refine Finset.sum_eq_zero fun S _ => ?_
  rw [walshChar_orthogonality]
  by_cases hS : (Finset.univ : Finset (Fin n)) = S
  · subst hS
    have hc0 : c Finset.univ = 0 := hdeg Finset.univ (by simp)
    rw [hc0, zero_mul]
  · rw [if_neg hS, mul_zero]

theorem minsky_papert_parity_unbounded_weight_degree_wall {n : ℕ}
    (c : Finset (Fin n) → ℝ)
    (hdeg : ∀ S : Finset (Fin n), S.card = n → c S = 0) :
    ¬ (∀ x : BoolCube n,
        0 < walshChar Finset.univ x * (∑ S : Finset (Fin n), c S * walshChar S x)) := by
  intro hall
  have hne : (Finset.univ : Finset (BoolCube n)).Nonempty :=
    ⟨fun _ => 0, Finset.mem_univ _⟩
  have hpos : 0 < ∑ x ∈ (Finset.univ : Finset (BoolCube n)),
      walshChar Finset.univ x * (∑ S : Finset (Fin n), c S * walshChar S x) :=
    Finset.sum_pos (fun x _ => hall x) hne
  rw [low_degree_orthogonal_to_parity c hdeg] at hpos
  exact lt_irrefl 0 hpos

/-- `GF(2)` incident edge-parity sum at vertex `v` for endpoints `ep0, ep1 : E → V`. -/
def tseitinNodeParity {V E : Type*} [Fintype E] [DecidableEq V]
    (ep0 ep1 : E → V) (x : E → ZMod 2) (v : V) : ZMod 2 :=
  (∑ e : E, if ep0 e = v then x e else 0) + (∑ e : E, if ep1 e = v then x e else 0)

private lemma zmod2_add_self (z : ZMod 2) : z + z = 0 := by
  fin_cases z <;> decide

theorem tseitin_coboundary_sum_zero {V E : Type*} [Fintype V] [Fintype E] [DecidableEq V]
    (ep0 ep1 : E → V) (x : E → ZMod 2) :
    (∑ v : V, tseitinNodeParity ep0 ep1 x v) = 0 := by
  unfold tseitinNodeParity
  rw [Finset.sum_add_distrib]
  have h0 : (∑ v : V, ∑ e : E, if ep0 e = v then x e else 0) = ∑ e : E, x e := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun e _ => ?_
    rw [Finset.sum_ite_eq]
    simp
  have h1 : (∑ v : V, ∑ e : E, if ep1 e = v then x e else 0) = ∑ e : E, x e := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun e _ => ?_
    rw [Finset.sum_ite_eq]
    simp
  rw [h0, h1, ← Finset.sum_add_distrib]
  exact Finset.sum_eq_zero fun e _ => zmod2_add_self (x e)

theorem tseitin_odd_charge_unsat {V E : Type*} [Fintype V] [Fintype E] [DecidableEq V]
    (ep0 ep1 : E → V) (q : V → ZMod 2)
    (hodd : ∑ v : V, q v = 1) (x : E → ZMod 2) :
    ¬ (∀ v : V, tseitinNodeParity ep0 ep1 x v = q v) := by
  intro hall
  have hsum : (∑ v : V, tseitinNodeParity ep0 ep1 x v) = ∑ v : V, q v :=
    Finset.sum_congr rfl fun v _ => hall v
  rw [tseitin_coboundary_sum_zero, hodd] at hsum
  exact zero_ne_one hsum

theorem tseitinNodeParity_add {V E : Type*} [Fintype E] [DecidableEq V]
    (ep0 ep1 : E → V) (x y : E → ZMod 2) (v : V) :
    tseitinNodeParity ep0 ep1 (fun e => x e + y e) v =
      tseitinNodeParity ep0 ep1 x v + tseitinNodeParity ep0 ep1 y v := by
  unfold tseitinNodeParity
  have h0 : (∑ e : E, if ep0 e = v then x e + y e else 0) =
      (∑ e : E, if ep0 e = v then x e else 0) + (∑ e : E, if ep0 e = v then y e else 0) := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun e _ => by split_ifs <;> simp
  have h1 : (∑ e : E, if ep1 e = v then x e + y e else 0) =
      (∑ e : E, if ep1 e = v then x e else 0) + (∑ e : E, if ep1 e = v then y e else 0) := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun e _ => by split_ifs <;> simp
  rw [h0, h1]
  abel

private lemma tseitinNodeParity_single_edge {V E : Type*} [Fintype E] [DecidableEq V] [DecidableEq E]
    (ep0 ep1 : E → V) (e₀ : E) (δ : ZMod 2) (v : V) :
    tseitinNodeParity ep0 ep1 (fun e => if e = e₀ then δ else 0) v =
      (if ep0 e₀ = v then δ else 0) + (if ep1 e₀ = v then δ else 0) := by
  unfold tseitinNodeParity
  have h0 : (∑ e : E, if ep0 e = v then (if e = e₀ then δ else 0) else 0) =
      if ep0 e₀ = v then δ else 0 := by
    have hswap : (∑ e : E, if ep0 e = v then (if e = e₀ then δ else 0) else 0) =
        ∑ e : E, if e = e₀ then (if ep0 e₀ = v then δ else 0) else 0 := by
      refine Finset.sum_congr rfl fun e _ => ?_
      by_cases he : e = e₀
      · subst he; simp
      · simp [he]
    rw [hswap, Finset.sum_ite_eq']
    simp
  have h1 : (∑ e : E, if ep1 e = v then (if e = e₀ then δ else 0) else 0) =
      if ep1 e₀ = v then δ else 0 := by
    have hswap : (∑ e : E, if ep1 e = v then (if e = e₀ then δ else 0) else 0) =
        ∑ e : E, if e = e₀ then (if ep1 e₀ = v then δ else 0) else 0 := by
      refine Finset.sum_congr rfl fun e _ => ?_
      by_cases he : e = e₀
      · subst he; simp
      · simp [he]
    rw [hswap, Finset.sum_ite_eq']
    simp
  rw [h0, h1]

private lemma peel_one_vertex {V E : Type*} [Fintype E] [DecidableEq V] [DecidableEq E]
    (ep0 ep1 : E → V) (depth : V → ℕ) (pEdge : V → E)
    {u : V} (hchild_u : (ep0 (pEdge u) = u ∧ depth (ep1 (pEdge u)) < depth u) ∨
                        (ep1 (pEdge u) = u ∧ depth (ep0 (pEdge u)) < depth u))
    (S : Finset V) (hu_not : u ∉ S)
    (hS_ge : ∀ w ∈ S, depth u ≤ depth w)
    (q : V → ZMod 2)
    {x : E → ZMod 2} (hx : ∀ w ∈ S, tseitinNodeParity ep0 ep1 x w = q w) :
    ∃ x' : E → ZMod 2, ∀ w ∈ insert u S, tseitinNodeParity ep0 ep1 x' w = q w := by
  let δ : ZMod 2 := q u - tseitinNodeParity ep0 ep1 x u
  let bump : E → ZMod 2 := fun e => if e = pEdge u then δ else 0
  refine ⟨fun e => x e + bump e, ?_⟩
  intro w hw
  rw [tseitinNodeParity_add, tseitinNodeParity_single_edge]
  rcases Finset.mem_insert.mp hw with rfl | hwS
  · rcases hchild_u with ⟨h0, hlt1⟩ | ⟨h1, hlt0⟩
    · have hne1 : ep1 (pEdge w) ≠ w := fun hEq => by
        rw [hEq] at hlt1
        exact lt_irrefl _ hlt1
      rw [if_pos h0, if_neg hne1, add_zero]
      dsimp [δ]
      abel
    · have hne0 : ep0 (pEdge w) ≠ w := fun hEq => by
        rw [hEq] at hlt0
        exact lt_irrefl _ hlt0
      rw [if_neg hne0, if_pos h1, zero_add]
      dsimp [δ]
      abel
  · have hwu : u ≠ w := fun hEq => hu_not (hEq ▸ hwS)
    have hdw : depth u ≤ depth w := hS_ge w hwS
    rcases hchild_u with ⟨h0, hlt1⟩ | ⟨h1, hlt0⟩
    · have hne0 : ep0 (pEdge u) ≠ w := by rw [h0]; exact hwu
      have hne1 : ep1 (pEdge u) ≠ w := fun hEq => by rw [hEq] at hlt1; omega
      rw [if_neg hne0, if_neg hne1, add_zero, add_zero, hx w hwS]
    · have hne1 : ep1 (pEdge u) ≠ w := by rw [h1]; exact hwu
      have hne0 : ep0 (pEdge u) ≠ w := fun hEq => by rw [hEq] at hlt0; omega
      rw [if_neg hne0, if_neg hne1, add_zero, add_zero, hx w hwS]

theorem tseitin_spanning_tree_delete_root_satisfiable {V E : Type*}
    [Fintype V] [Fintype E] [DecidableEq V] [DecidableEq E]
    (ep0 ep1 : E → V) (root : V) (depth : V → ℕ) (pEdge : V → E)
    (_hroot : depth root = 0)
    (_hpos : ∀ v : V, v ≠ root → 0 < depth v)
    (hchild : ∀ v : V, v ≠ root →
      (ep0 (pEdge v) = v ∧ depth (ep1 (pEdge v)) < depth v) ∨
      (ep1 (pEdge v) = v ∧ depth (ep0 (pEdge v)) < depth v))
    (_hinj : ∀ u w : V, u ≠ root → w ≠ root → pEdge u = pEdge w → u = w)
    (q : V → ZMod 2) :
    ∃ x : E → ZMod 2, ∀ v : V, v ≠ root → tseitinNodeParity ep0 ep1 x v = q v := by
  suffices hbuild : ∀ (k : ℕ) (S : Finset V),
      S ⊆ Finset.univ.erase root →
      (∀ w ∈ S, ∀ r ∈ (Finset.univ.erase root) \ S, depth r ≤ depth w) →
      (∃ x : E → ZMod 2, ∀ w ∈ S, tseitinNodeParity ep0 ep1 x w = q w) →
      ((Finset.univ.erase root) \ S).card = k →
      ∃ x_final : E → ZMod 2, ∀ v ∈ Finset.univ.erase root, tseitinNodeParity ep0 ep1 x_final v = q v by
    obtain ⟨xf, hxf⟩ := hbuild ((Finset.univ.erase root) \ ∅).card ∅
      (Finset.empty_subset _) (fun _ hw => False.elim (Finset.notMem_empty _ hw))
      ⟨fun _ => 0, fun _ hw => False.elim (Finset.notMem_empty _ hw)⟩ rfl
    exact ⟨xf, fun v hv => hxf v (Finset.mem_erase.mpr ⟨hv, Finset.mem_univ v⟩)⟩
  intro k
  induction k with
  | zero =>
    intro S _ _ ⟨x, hx⟩ hcard0
    have hrem_empty : (Finset.univ.erase root) \ S = ∅ := Finset.card_eq_zero.mp hcard0
    have hS_all : Finset.univ.erase root ⊆ S := Finset.sdiff_eq_empty_iff_subset.mp hrem_empty
    exact ⟨x, fun v hv => hx v (hS_all hv)⟩
  | succ k ih =>
    intro S hsub hup ⟨x, hx⟩ hcard_succ
    set Rem := (Finset.univ.erase root) \ S
    have hRem_ne : Rem.Nonempty := Finset.card_pos.mp (by omega)
    obtain ⟨d_max, hd_mem, hd_eq⟩ : ∃ y ∈ Rem.image depth, y = (Rem.image depth).max' (hRem_ne.image depth) :=
      ⟨_, Finset.max'_mem _ _, rfl⟩
    rcases Finset.mem_image.mp hd_mem with ⟨u, hu_Rem, rfl⟩
    have hu_max : ∀ r ∈ Rem, depth r ≤ depth u := fun r hr => by
      have hm := Finset.le_max' (Rem.image depth) (depth r) (Finset.mem_image_of_mem depth hr)
      omega
    have hu_er : u ∈ Finset.univ.erase root := (Finset.mem_sdiff.mp hu_Rem).1
    have hu_not_S : u ∉ S := (Finset.mem_sdiff.mp hu_Rem).2
    have hu_ne_root : u ≠ root := Finset.ne_of_mem_erase hu_er
    have hS_ge_u : ∀ w ∈ S, depth u ≤ depth w := fun w hw => hup w hw u hu_Rem
    obtain ⟨x', hx'⟩ := peel_one_vertex ep0 ep1 depth pEdge (hchild u hu_ne_root) S hu_not_S hS_ge_u q hx
    have hsub' : insert u S ⊆ Finset.univ.erase root := Finset.insert_subset hu_er hsub
    have hup' : ∀ w ∈ insert u S, ∀ r ∈ (Finset.univ.erase root) \ insert u S, depth r ≤ depth w := by
      intro w hw r hr
      have hr_Rem : r ∈ Rem := by
        simp only [Rem, Finset.mem_sdiff] at hr ⊢
        exact ⟨hr.1, fun hrS => hr.2 (Finset.mem_insert_of_mem hrS)⟩
      rcases Finset.mem_insert.mp hw with rfl | hwS
      · exact hu_max r hr_Rem
      · exact hup w hwS r hr_Rem
    have hrem_erase : (Finset.univ.erase root) \ insert u S = Rem.erase u := by
      ext v
      simp only [Rem, Finset.mem_sdiff, Finset.mem_insert, Finset.mem_erase, not_or]
      tauto
    have hcard_k : ((Finset.univ.erase root) \ insert u S).card = k := by
      rw [hrem_erase]
      have h1 := Finset.card_erase_add_one hu_Rem
      omega
    exact ih (insert u S) hsub' hup' ⟨x', hx'⟩ hcard_k

end CombinatorialAndAlgebraicPrimitives

/-! ### Section 0D: Deterministic Transition Systems, Behavioral Quotients & Causal Abstractions -/

section DeterministicTransitionPrimitives

universe uDoctrine uObservation uState uState' uState'' uIndex

/-- Ambient typed outcome doctrine with live branches, nonlive dispositions, and optional
structural exclusion. -/
structure OutcomeDoctrine where
  Color : Type uDoctrine
  Generator : Color → Type uDoctrine
  LiveTag : {c : Color} → Generator c → Type uDoctrine
  target : {c : Color} → (a : Generator c) → LiveTag a → Color
  LiveLabel : {c : Color} → (a : Generator c) → LiveTag a → Type uDoctrine
  NonliveTag : {c : Color} → Generator c → Type uDoctrine
  NonlivePayload : {c : Color} → (a : Generator c) → NonliveTag a → Type uDoctrine
  hasExclusion : {c : Color} → Generator c → Bool

namespace OutcomeDoctrine

inductive Outcome (D : OutcomeDoctrine.{uDoctrine}) (X : D.Color → Type uState)
    {c : D.Color} (a : D.Generator c) : Type (max uDoctrine uState) where
  | live (tag : D.LiveTag a) (label : D.LiveLabel a tag) (next : X (D.target a tag))
  | nonlive (tag : D.NonliveTag a) (payload : D.NonlivePayload a tag)
  | excluded (witness : D.hasExclusion a = true)

namespace Outcome

variable {D : OutcomeDoctrine.{uDoctrine}} {X : D.Color → Type uState}
  {Y : D.Color → Type uState'} {c : D.Color} {a : D.Generator c}

def map (f : (d : D.Color) → X d → Y d) : D.Outcome X a → D.Outcome Y a
  | .live tag label next => .live tag label (f _ next)
  | .nonlive tag payload => .nonlive tag payload
  | .excluded witness => .excluded witness

@[simp] theorem map_live (f : (d : D.Color) → X d → Y d) (tag : D.LiveTag a)
    (label : D.LiveLabel a tag) (next : X (D.target a tag)) :
    map f (.live tag label next) = .live tag label (f _ next) := rfl

@[simp] theorem map_nonlive (f : (d : D.Color) → X d → Y d) (tag : D.NonliveTag a)
    (payload : D.NonlivePayload a tag) :
    map f (.nonlive tag payload) = .nonlive tag payload := rfl

@[simp] theorem map_excluded (f : (d : D.Color) → X d → Y d) (witness : D.hasExclusion a = true) :
    map f (.excluded witness) = .excluded witness := rfl

@[simp] theorem map_id (u : D.Outcome X a) : map (fun _ x => x) u = u := by
  cases u <;> rfl

@[simp] theorem map_comp {Z : D.Color → Type uState''} (f : (d : D.Color) → X d → Y d)
    (g : (d : D.Color) → Y d → Z d) (u : D.Outcome X a) :
    map (fun d x => g d (f d x)) u = map g (map f u) := by
  cases u <;> rfl

inductive Rel (R : (d : D.Color) → X d → Y d → Prop) :
    D.Outcome X a → D.Outcome Y a → Prop where
  | live (tag : D.LiveTag a) (label : D.LiveLabel a tag)
      {x : X (D.target a tag)} {y : Y (D.target a tag)} (related : R _ x y) :
      Rel R (.live tag label x) (.live tag label y)
  | nonlive (tag : D.NonliveTag a) (payload : D.NonlivePayload a tag) :
      Rel R (.nonlive tag payload) (.nonlive tag payload)
  | excluded (left right : D.hasExclusion a = true) :
      Rel R (.excluded left) (.excluded right)

theorem Rel.mono {R S : (d : D.Color) → X d → Y d → Prop}
    (h : ∀ d x y, R d x y → S d x y) {u : D.Outcome X a} {v : D.Outcome Y a} :
    Rel R u v → Rel S u v
  | .live tag label related => .live tag label (h _ _ _ related)
  | .nonlive tag payload => .nonlive tag payload
  | .excluded left right => .excluded left right

theorem rel_kernel_iff_map_eq (f : (d : D.Color) → X d → Y d) (u v : D.Outcome X a) :
    Rel (fun d x y => f d x = f d y) u v ↔ map f u = map f v := by
  constructor
  · intro huv
    cases huv with
    | live tag label related =>
        exact congrArg (fun next => (.live tag label next : D.Outcome Y a)) related
    | nonlive _ _ => rfl
    | excluded _ _ => rfl
  · intro h
    cases u <;> cases v <;> simp only [map_live, map_nonlive, map_excluded] at h
    · injection h with hTag hLabel hNext; subst hTag; subst hLabel
      exact .live _ _ (eq_of_heq hNext)
    · cases h
    · cases h
    · cases h
    · injection h with hTag hPayload; subst hTag; subst hPayload
      exact .nonlive _ _
    · cases h
    · cases h
    · cases h
    · exact .excluded _ _

end Outcome
end OutcomeDoctrine

/-- Admitted generator roster inside an ambient outcome doctrine. -/
structure GeneratorRoster (D : OutcomeDoctrine.{uDoctrine}) where
  Admitted : {c : D.Color} → D.Generator c → Prop

namespace GeneratorRoster

abbrev Generator {D : OutcomeDoctrine.{uDoctrine}} (G : GeneratorRoster D) (c : D.Color) :=
  {a : D.Generator c // G.Admitted a}

end GeneratorRoster

/-- Distinguished observation names and value types per color. -/
structure ObservationDoctrine (D : OutcomeDoctrine.{uDoctrine}) where
  Name : D.Color → Type uObservation
  Value : {c : D.Color} → Name c → Type uObservation

/-- Typed deterministic transition system over an outcome doctrine, generator roster, and
observation doctrine. -/
structure DeterministicSystem (D : OutcomeDoctrine.{uDoctrine}) (G : GeneratorRoster D)
    (O : ObservationDoctrine.{uDoctrine, uObservation} D) where
  State : D.Color → Type uState
  observe : {c : D.Color} → (i : O.Name c) → State c → O.Value i
  evaluate : {c : D.Color} → (a : G.Generator c) → State c → D.Outcome State a.1

namespace DeterministicSystem

section SystemCore

variable {D : OutcomeDoctrine.{uDoctrine}} {G : GeneratorRoster D}
  {O : ObservationDoctrine.{uDoctrine, uDoctrine} D}

/-- Deterministic-system morphism preserving observations and commuting with every evaluator. -/
structure Hom (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (Y : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O) where
  toState : (c : D.Color) → X.State c → Y.State c
  observe_naturality : ∀ {c : D.Color} (i : O.Name c) (x : X.State c),
    Y.observe i (toState c x) = X.observe i x
  evaluate_naturality : ∀ {c : D.Color} (a : G.Generator c) (x : X.State c),
    OutcomeDoctrine.Outcome.map toState (X.evaluate a x) = Y.evaluate a (toState c x)

theorem Hom.ext {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    {Y : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O}
    {f g : Hom X Y} (h : ∀ c x, f.toState c x = g.toState c x) : f = g := by
  cases f with | mk f _ _ =>
  cases g with | mk g _ _ =>
  have hfg : f = g := funext fun c => funext (h c)
  cases hfg; rfl

def Hom.id (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O) : Hom X X where
  toState := fun _ x => x
  observe_naturality := fun _ _ => rfl
  evaluate_naturality := fun a x => OutcomeDoctrine.Outcome.map_id (X.evaluate a x)

def Hom.comp {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    {Y : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O}
    {Z : DeterministicSystem.{uDoctrine, uDoctrine, uState''} D G O}
    (g : Hom Y Z) (f : Hom X Y) : Hom X Z where
  toState := fun c x => g.toState c (f.toState c x)
  observe_naturality := fun i x => (g.observe_naturality i _).trans (f.observe_naturality i x)
  evaluate_naturality := fun a x => by
    rw [OutcomeDoctrine.Outcome.map_comp, f.evaluate_naturality, g.evaluate_naturality]

/-- An isomorphism between two deterministic systems over the same doctrine. -/
structure HomIso
    (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (Y : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O) where
  toHom : Hom X Y
  invHom : Hom Y X
  left_inv : Hom.comp invHom toHom = Hom.id X
  right_inv : Hom.comp toHom invHom = Hom.id Y

def homIsoRefl (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O) : HomIso X X where
  toHom := Hom.id X
  invHom := Hom.id X
  left_inv := Hom.ext fun _ _ => rfl
  right_inv := Hom.ext fun _ _ => rfl

def homIsoSymm
    {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    {Y : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O}
    (e : HomIso X Y) : HomIso Y X where
  toHom := e.invHom
  invHom := e.toHom
  left_inv := e.right_inv
  right_inv := e.left_inv

def homIsoTrans
    {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    {Y : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O}
    {Z : DeterministicSystem.{uDoctrine, uDoctrine, uState''} D G O}
    (e₁ : HomIso X Y) (e₂ : HomIso Y Z) : HomIso X Z where
  toHom := Hom.comp e₂.toHom e₁.toHom
  invHom := Hom.comp e₁.invHom e₂.invHom
  left_inv := Hom.ext fun c x => by
    have h2 := congrArg (fun k : Hom Y Y => k.toState c (e₁.toHom.toState c x)) e₂.left_inv
    change e₂.invHom.toState c (e₂.toHom.toState c (e₁.toHom.toState c x)) =
      e₁.toHom.toState c x at h2
    change e₁.invHom.toState c (e₂.invHom.toState c (e₂.toHom.toState c (e₁.toHom.toState c x))) = x
    rw [h2]
    exact congrArg (fun k : Hom X X => k.toState c x) e₁.left_inv
  right_inv := Hom.ext fun c z => by
    have h1 := congrArg (fun k : Hom Y Y => k.toState c (e₂.invHom.toState c z)) e₁.right_inv
    change e₁.toHom.toState c (e₁.invHom.toState c (e₂.invHom.toState c z)) =
      e₂.invHom.toState c z at h1
    change e₂.toHom.toState c (e₁.toHom.toState c (e₁.invHom.toState c (e₂.invHom.toState c z))) = z
    rw [h1]
    exact congrArg (fun k : Hom Z Z => k.toState c z) e₂.right_inv

abbrev PresentObservation (O : ObservationDoctrine.{uDoctrine, uDoctrine} D)
    (c : D.Color) : Type uDoctrine :=
  (i : O.Name c) → O.Value (c := c) i

def presentSignature (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O) {c : D.Color}
    (x : X.State c) : PresentObservation O c :=
  fun i => X.observe i x

def Horizon (D : OutcomeDoctrine.{uDoctrine}) (G : GeneratorRoster D)
    (O : ObservationDoctrine.{uDoctrine, uDoctrine} D) : Nat → D.Color → Type uDoctrine
  | 0, c => PresentObservation O c
  | Nat.succ n, c =>
      Prod (PresentObservation O c) ((a : G.Generator c) → D.Outcome (Horizon D G O n) a.1)

def depthSignature (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O) :
    (n : Nat) → (c : D.Color) → X.State c → Horizon D G O n c
  | 0, _, x => presentSignature X x
  | Nat.succ n, _, x =>
      (presentSignature X x, fun a => OutcomeDoctrine.Outcome.map (depthSignature X n) (X.evaluate a x))

def CompleteFiniteFuture (D : OutcomeDoctrine.{uDoctrine}) (G : GeneratorRoster D)
    (O : ObservationDoctrine.{uDoctrine, uDoctrine} D) (c : D.Color) : Type uDoctrine :=
  (n : Nat) → Horizon D G O n c

def completeSignature (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (c : D.Color) (x : X.State c) : CompleteFiniteFuture D G O c :=
  fun n => depthSignature X n c x

abbrev RelationFamily (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O) :=
  (c : D.Color) → X.State c → X.State c → Prop

def PresentEquivalent (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (c : D.Color) (x y : X.State c) : Prop :=
  ∀ i : O.Name c, X.observe i x = X.observe i y

def FutureStep (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (R : RelationFamily X) : RelationFamily X :=
  fun c x y =>
    PresentEquivalent X c x y ∧
      ∀ a : G.Generator c, OutcomeDoctrine.Outcome.Rel R (X.evaluate a x) (X.evaluate a y)

def DepthRelation (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O) :
    Nat → RelationFamily X
  | 0 => PresentEquivalent X
  | Nat.succ n => FutureStep X (DepthRelation X n)

def FutureEquivalent (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O) :
    RelationFamily X :=
  fun c x y => ∀ n, DepthRelation X n c x y

theorem futureStep_mono {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    {R S : RelationFamily X} (h : ∀ c x y, R c x y → S c x y) :
    ∀ c x y, FutureStep X R c x y → FutureStep X S c x y :=
  fun _ _ _ hxy => ⟨hxy.1, fun a => OutcomeDoctrine.Outcome.Rel.mono h (hxy.2 a)⟩

private theorem outcomeRel_iff_map_eq_gen
    {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    {Y : D.Color → Type uDoctrine}
    (R : (c : D.Color) → X.State c → X.State c → Prop) (f : (c : D.Color) → X.State c → Y c)
    (hR : ∀ c x y, R c x y ↔ f c x = f c y) {c : D.Color} {a : D.Generator c}
    (u v : D.Outcome X.State a) :
    OutcomeDoctrine.Outcome.Rel R u v ↔
      OutcomeDoctrine.Outcome.map f u = OutcomeDoctrine.Outcome.map f v :=
  ⟨fun huv => (OutcomeDoctrine.Outcome.rel_kernel_iff_map_eq f u v).1
      (OutcomeDoctrine.Outcome.Rel.mono (fun d x y hxy => (hR d x y).1 hxy) huv),
   fun huv => OutcomeDoctrine.Outcome.Rel.mono (fun d x y hxy => (hR d x y).2 hxy)
      ((OutcomeDoctrine.Outcome.rel_kernel_iff_map_eq f u v).2 huv)⟩

theorem finiteDepthKernel {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    (n : Nat) (c : D.Color) (x y : X.State c) :
    DepthRelation X n c x y ↔ depthSignature X n c x = depthSignature X n c y := by
  induction n generalizing c x y with
  | zero => exact ⟨fun h => funext h, fun h i => congrFun h i⟩
  | succ n ih =>
      constructor
      · intro h
        exact Prod.ext (funext h.1) (funext fun a =>
          (outcomeRel_iff_map_eq_gen _ (depthSignature X n) ih _ _).1 (h.2 a))
      · intro h
        exact ⟨fun i => congrFun (congrArg Prod.fst h) i, fun a =>
          (outcomeRel_iff_map_eq_gen _ (depthSignature X n) ih _ _).2
            (congrFun (congrArg Prod.snd h) a)⟩

theorem depthRelation_refl {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    (n : Nat) (c : D.Color) (x : X.State c) : DepthRelation X n c x x :=
  (finiteDepthKernel n c x x).2 rfl

theorem depthRelation_symm {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    (n : Nat) {c : D.Color} {x y : X.State c}
    (h : DepthRelation X n c x y) : DepthRelation X n c y x :=
  (finiteDepthKernel n c y x).2 ((finiteDepthKernel n c x y).1 h).symm

theorem depthRelation_trans {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    (n : Nat) {c : D.Color} {x y z : X.State c}
    (hxy : DepthRelation X n c x y) (hyz : DepthRelation X n c y z) :
    DepthRelation X n c x z :=
  (finiteDepthKernel n c x z).2
    (((finiteDepthKernel n c x y).1 hxy).trans ((finiteDepthKernel n c y z).1 hyz))

theorem depthRelation_succ_implies {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    (n : Nat) {c : D.Color} {x y : X.State c}
    (h : DepthRelation X (Nat.succ n) c x y) : DepthRelation X n c x y := by
  induction n generalizing c x y with
  | zero => exact h.1
  | succ n ih => exact ⟨h.1, fun a => OutcomeDoctrine.Outcome.Rel.mono (fun _ _ _ => ih) (h.2 a)⟩

theorem futureEquivalent_refl {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    (c : D.Color) (x : X.State c) : FutureEquivalent X c x x :=
  fun n => depthRelation_refl n c x

theorem futureEquivalent_symm {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    {c : D.Color} {x y : X.State c}
    (h : FutureEquivalent X c x y) : FutureEquivalent X c y x :=
  fun n => depthRelation_symm n (h n)

theorem futureEquivalent_trans {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    {c : D.Color} {x y z : X.State c}
    (hxy : FutureEquivalent X c x y) (hyz : FutureEquivalent X c y z) :
    FutureEquivalent X c x z :=
  fun n => depthRelation_trans n (hxy n) (hyz n)

theorem outcomeRel_forall_iff {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    {ι : Type uIndex} (i0 : ι)
    (R : ι → (c : D.Color) → X.State c → X.State c → Prop) {c : D.Color} {a : D.Generator c}
    (u v : D.Outcome X.State a) :
    OutcomeDoctrine.Outcome.Rel (fun d x y => ∀ i, R i d x y) u v ↔
      ∀ i, OutcomeDoctrine.Outcome.Rel (R i) u v := by
  refine ⟨fun huv i => OutcomeDoctrine.Outcome.Rel.mono (fun _ _ _ hxy => hxy i) huv, fun h => ?_⟩
  cases h0 : h i0 with
  | live tag label _ => exact .live tag label fun i => by cases h i with | live _ _ hi => exact hi
  | nonlive tag payload => exact .nonlive tag payload
  | excluded left right => exact .excluded left right

theorem futureEquivalent_iff_step {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔ FutureStep X (FutureEquivalent X) c x y := by
  refine ⟨fun h => ⟨h 0, fun a =>
    (outcomeRel_forall_iff 0 (fun n => DepthRelation X n) (X.evaluate a x) (X.evaluate a y)).2
      fun n => (h (Nat.succ n)).2 a⟩, fun h n => ?_⟩
  cases n with
  | zero => exact h.1
  | succ n => exact ⟨h.1, fun a => OutcomeDoctrine.Outcome.Rel.mono (fun _ _ _ huv => huv n) (h.2 a)⟩

theorem futureEquivalent_iff_completeSignature_eq
    {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔ completeSignature X c x = completeSignature X c y :=
  ⟨fun h => funext fun n => (finiteDepthKernel n c x y).1 (h n),
   fun h n => (finiteDepthKernel n c x y).2 (congrFun h n)⟩

/-- Setoid of complete-future equivalence classes. -/
def futureSetoid (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (c : D.Color) : Setoid (X.State c) where
  r := FutureEquivalent X c
  iseqv := ⟨futureEquivalent_refl c, fun h => futureEquivalent_symm h,
    fun hxy hyz => futureEquivalent_trans hxy hyz⟩

/-- Minimal behavioral quotient state space `X_c / FutureEquivalent`. -/
def CrystalState (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (c : D.Color) : Type uState :=
  Quotient (futureSetoid X c)

/-- Canonical quotient projection onto behavioral equivalence classes. -/
def crystalQuotient (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (c : D.Color) : X.State c → CrystalState X c :=
  Quotient.mk (futureSetoid X c)

theorem crystalQuotient_surjective (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (c : D.Color) : Function.Surjective (crystalQuotient X c) := fun q =>
  Quotient.inductionOn q fun x => ⟨x, rfl⟩

theorem crystalQuotient_eq_iff (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (c : D.Color) (x y : X.State c) :
    crystalQuotient X c x = crystalQuotient X c y ↔ FutureEquivalent X c x y :=
  ⟨Quotient.exact, fun hxy => Quotient.sound hxy⟩

def crystalObserve (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    {c : D.Color} (i : O.Name c) : CrystalState X c → O.Value i :=
  Quotient.lift (X.observe i) (fun _ _ hxy => hxy 0 i)

def crystalEvaluate (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    {c : D.Color} (a : G.Generator c) : CrystalState X c → D.Outcome (CrystalState X) a.1 :=
  Quotient.lift
    (fun x => OutcomeDoctrine.Outcome.map (crystalQuotient X) (X.evaluate a x))
    (fun x y hxy => by
      apply (OutcomeDoctrine.Outcome.rel_kernel_iff_map_eq (crystalQuotient X)
        (X.evaluate a x) (X.evaluate a y)).1
      exact OutcomeDoctrine.Outcome.Rel.mono (fun _ _ _ huv => Quotient.sound huv)
        (((futureEquivalent_iff_step c x y).1 hxy).2 a))

/-- Minimal deterministic system carried by the complete-future behavioral quotient. -/
def crystalSystem (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O) :
    DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O where
  State := CrystalState X
  observe := crystalObserve X
  evaluate := crystalEvaluate X

def crystalProjection (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O) :
    Hom X (crystalSystem X) where
  toState := crystalQuotient X
  observe_naturality := fun _ _ => rfl
  evaluate_naturality := fun _ _ => rfl

theorem depthSignature_naturality
    {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    {Y : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O}
    (f : Hom X Y) (n : Nat) (c : D.Color) (x : X.State c) :
    depthSignature Y n c (f.toState c x) = depthSignature X n c x := by
  induction n generalizing c with
  | zero =>
      funext i
      exact f.observe_naturality i x
  | succ n ih =>
      apply Prod.ext
      · funext i
        exact f.observe_naturality i x
      · funext a
        change OutcomeDoctrine.Outcome.map (depthSignature Y n) (Y.evaluate a (f.toState c x)) =
          OutcomeDoctrine.Outcome.map (depthSignature X n) (X.evaluate a x)
        rw [← f.evaluate_naturality a x, OutcomeDoctrine.Outcome.map_comp]
        cases X.evaluate a x with
        | live tag label next =>
            simp only [OutcomeDoctrine.Outcome.map_live]
            rw [ih]
        | nonlive tag payload =>
            simp only [OutcomeDoctrine.Outcome.map_nonlive]
        | excluded witness =>
            simp only [OutcomeDoctrine.Outcome.map_excluded]

theorem completeSignature_naturality
    {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    {Y : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O}
    (f : Hom X Y) (c : D.Color) (x : X.State c) :
    completeSignature Y c (f.toState c x) = completeSignature X c x :=
  funext fun n => depthSignature_naturality f n c x

/-- A system is future-separated when equality coincides with complete-future equivalence. -/
def FutureSeparated (Y : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O) : Prop :=
  ∀ c (y y' : Y.State c), FutureEquivalent Y c y y' → y = y'

def crystalSignatureInclusion (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (c : D.Color) : CrystalState X c → CompleteFiniteFuture D G O c :=
  Quotient.lift (completeSignature X c)
    (fun x y hxy => (futureEquivalent_iff_completeSignature_eq c x y).1 hxy)

theorem crystalSignatureInclusion_injective
    (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O) (c : D.Color) :
    Function.Injective (crystalSignatureInclusion X c) := by
  intro q q' h
  revert h
  refine Quotient.inductionOn q fun x => Quotient.inductionOn q' fun y hxy => ?_
  exact Quotient.sound ((futureEquivalent_iff_completeSignature_eq c x y).2 hxy)

def RealizedCompleteSignature (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (c : D.Color) : Type uDoctrine :=
  {s : CompleteFiniteFuture D G O c // ∃ x : X.State c, completeSignature X c x = s}

def crystalToRealizedSignature (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (c : D.Color) : CrystalState X c → RealizedCompleteSignature X c :=
  fun q => ⟨crystalSignatureInclusion X c q,
    Quotient.inductionOn q fun x => ⟨x, rfl⟩⟩

theorem crystalToRealizedSignature_bijective
    (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O) (c : D.Color) :
    Function.Bijective (crystalToRealizedSignature X c) :=
  ⟨fun _ _ h => crystalSignatureInclusion_injective X c (congrArg Subtype.val h),
   fun s => by
     rcases s.property with ⟨x, hx⟩
     exact ⟨crystalQuotient X c x, Subtype.ext hx⟩⟩

noncomputable def crystalSignatureEquiv
    (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O) (c : D.Color) :
    CrystalState X c ≃ RealizedCompleteSignature X c :=
  Equiv.ofBijective (crystalToRealizedSignature X c) (crystalToRealizedSignature_bijective X c)

/-- **Dynamical Decision-Region Equivalence (`SameDynamicDecisionRegion`):**
two deterministic systems over the same doctrine have the same dynamical decision-region structure
when their minimal behavioral quotients (`crystalSystem`) are isomorphic. -/
def SameDynamicDecisionRegion
    (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (Y : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O) : Prop :=
  Nonempty (HomIso (crystalSystem X) (crystalSystem Y))

theorem sameDynamicDecisionRegion_refl
    (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O) :
    SameDynamicDecisionRegion X X :=
  ⟨homIsoRefl (crystalSystem X)⟩

theorem sameDynamicDecisionRegion_symm
    {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    {Y : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O}
    (h : SameDynamicDecisionRegion X Y) : SameDynamicDecisionRegion Y X :=
  h.elim fun e => ⟨homIsoSymm e⟩

theorem sameDynamicDecisionRegion_trans
    {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    {Y : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O}
    {Z : DeterministicSystem.{uDoctrine, uDoctrine, uState''} D G O}
    (h₁ : SameDynamicDecisionRegion X Y) (h₂ : SameDynamicDecisionRegion Y Z) :
    SameDynamicDecisionRegion X Z :=
  h₁.elim fun e₁ => h₂.elim fun e₂ => ⟨homIsoTrans e₁ e₂⟩

/-- Exact interchange-faithful causal abstraction alignment `τ : X → Y`. -/
structure CausalAbstraction
    (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (Y : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O) where
  align : (c : D.Color) → X.State c → Y.State c
  obs_faithful : ∀ {c : D.Color} (i : O.Name c) (x : X.State c),
    Y.observe i (align c x) = X.observe i x
  interchange_commute : ∀ {c : D.Color} (a : G.Generator c) (x : X.State c),
    OutcomeDoctrine.Outcome.map align (X.evaluate a x) = Y.evaluate a (align c x)

/-- Surjective interchange-faithful causal abstraction `τ : X ↠ Y`. -/
structure SurjectiveCausalAbstraction
    (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (Y : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O)
    extends CausalAbstraction X Y where
  surjective : ∀ c : D.Color, Function.Surjective (align c)

def causalAbstractionToHom
    {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    {Y : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O}
    (τ : CausalAbstraction X Y) : Hom X Y where
  toState := τ.align
  observe_naturality := fun i x => τ.obs_faithful i x
  evaluate_naturality := fun a x => τ.interchange_commute a x

private theorem completeSignature_crystal_eq
    (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (c : D.Color) (q : CrystalState X c) :
    completeSignature (crystalSystem X) c q = crystalSignatureInclusion X c q :=
  Quotient.inductionOn q fun x => completeSignature_naturality (crystalProjection X) c x

private theorem completeSignature_eq_obs_and_eval
    {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    {Y : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O}
    {c : D.Color} {x : X.State c} {y : Y.State c}
    (hsig : completeSignature X c x = completeSignature Y c y) :
    (∀ i : O.Name c, X.observe i x = Y.observe i y) ∧
    (∀ a : G.Generator c,
      OutcomeDoctrine.Outcome.map (completeSignature X) (X.evaluate a x) =
        OutcomeDoctrine.Outcome.map (completeSignature Y) (Y.evaluate a y)) := by
  refine ⟨fun i => congrFun (congrFun hsig 0) i, fun a => ?_⟩
  have hstep : ∀ n : ℕ,
      OutcomeDoctrine.Outcome.map (depthSignature X n) (X.evaluate a x) =
        OutcomeDoctrine.Outcome.map (depthSignature Y n) (Y.evaluate a y) :=
    fun n => congrFun (congrArg Prod.snd (congrFun hsig (n + 1))) a
  have h0 := hstep 0
  cases hx : X.evaluate a x <;> cases hy : Y.evaluate a y
  · rw [hx, hy] at h0
    simp only [OutcomeDoctrine.Outcome.map_live] at h0 ⊢
    injection h0 with htag hlbl _
    subst htag; cases hlbl; congr 1
    funext n
    have hn := hstep n; rw [hx, hy] at hn
    simp only [OutcomeDoctrine.Outcome.map_live] at hn; injection hn
  · rw [hx, hy] at h0; simp at h0
  · rw [hx, hy] at h0; simp at h0
  · rw [hx, hy] at h0; simp at h0
  · rw [hx, hy] at h0
    simp only [OutcomeDoctrine.Outcome.map_nonlive] at h0 ⊢
    injection h0 with htag hpay; subst htag; cases hpay; rfl
  · rw [hx, hy] at h0; simp at h0
  · rw [hx, hy] at h0; simp at h0
  · rw [hx, hy] at h0; simp at h0
  · rfl

private def homOfCrystalSigEq
    {A : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    {B : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O}
    (f : (c : D.Color) → CrystalState A c → CrystalState B c)
    (hsig : ∀ (c : D.Color) (q : CrystalState A c),
      completeSignature (crystalSystem B) c (f c q) = completeSignature (crystalSystem A) c q) :
    Hom (crystalSystem A) (crystalSystem B) where
  toState := f
  observe_naturality := fun {_} i q => (completeSignature_eq_obs_and_eval (hsig _ q)).1 i
  evaluate_naturality := fun {c} a q => by
    have hev := (completeSignature_eq_obs_and_eval (hsig c q)).2 a
    have hinj : ∀ d : D.Color, Function.Injective (completeSignature (crystalSystem B) d) :=
      fun d _ _ h12 => by
        rw [completeSignature_crystal_eq B d, completeSignature_crystal_eq B d] at h12
        exact crystalSignatureInclusion_injective B d h12
    cases hx : (crystalSystem A).evaluate a q <;> cases hy : (crystalSystem B).evaluate a (f c q)
    · rw [hx, hy] at hev
      simp only [OutcomeDoctrine.Outcome.map_live] at hev ⊢
      injection hev with htag hlbl hnext
      cases htag; cases hlbl; congr 1
      exact hinj _ ((hsig _ _).trans (eq_of_heq hnext).symm)
    · rw [hx, hy] at hev; simp at hev
    · rw [hx, hy] at hev; simp at hev
    · rw [hx, hy] at hev; simp at hev
    · rw [hx, hy] at hev
      simp only [OutcomeDoctrine.Outcome.map_nonlive] at hev ⊢
      injection hev with htag hpay; subst htag; cases hpay; rfl
    · rw [hx, hy] at hev; simp at hev
    · rw [hx, hy] at hev; simp at hev
    · rw [hx, hy] at hev; simp at hev
    · rfl

private noncomputable def crystalIsoOfSignatureRangeEq
    (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (Y : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O)
    (hRange : ∀ c : D.Color,
      Set.range (completeSignature X c) = Set.range (completeSignature Y c)) :
    HomIso (crystalSystem X) (crystalSystem Y) := by
  have hiff : ∀ (c : D.Color) (s : CompleteFiniteFuture D G O c),
      (∃ x : X.State c, completeSignature X c x = s) ↔
        (∃ y : Y.State c, completeSignature Y c y = s) :=
    fun c s => show s ∈ Set.range (completeSignature X c) ↔ s ∈ Set.range (completeSignature Y c)
      by rw [hRange c]
  let eqv : (c : D.Color) → CrystalState X c ≃ CrystalState Y c := fun c =>
    (crystalSignatureEquiv X c).trans
      ((Equiv.subtypeEquivRight (hiff c)).trans (crystalSignatureEquiv Y c).symm)
  have hsig_fwd : ∀ (c : D.Color) (q : CrystalState X c),
      completeSignature (crystalSystem Y) c (eqv c q) = completeSignature (crystalSystem X) c q := by
    intro c q
    rw [completeSignature_crystal_eq Y c, completeSignature_crystal_eq X c]
    have hback := (crystalSignatureEquiv Y c).apply_symm_apply
      ⟨crystalSignatureInclusion X c q, (hiff c _).mp (crystalToRealizedSignature X c q).2⟩
    exact congrArg Subtype.val hback
  have hsig_bwd : ∀ (c : D.Color) (q : CrystalState Y c),
      completeSignature (crystalSystem X) c ((eqv c).symm q) =
        completeSignature (crystalSystem Y) c q := fun c q => by
    have h := hsig_fwd c ((eqv c).symm q)
    rw [(eqv c).apply_symm_apply] at h; exact h.symm
  exact {
    toHom := homOfCrystalSigEq (fun c => eqv c) hsig_fwd
    invHom := homOfCrystalSigEq (fun c => (eqv c).symm) hsig_bwd
    left_inv := Hom.ext fun c q => (eqv c).symm_apply_apply q
    right_inv := Hom.ext fun c q => (eqv c).apply_symm_apply q
  }

private theorem signature_mem_range_of_crystalHom
    {A : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    {B : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O}
    (f : Hom (crystalSystem A) (crystalSystem B)) (c : D.Color) (a : A.State c) :
    completeSignature A c a ∈ Set.range (completeSignature B c) := by
  obtain ⟨b, hb⟩ := crystalQuotient_surjective B c (f.toState c (crystalQuotient A c a))
  refine ⟨b, ?_⟩
  have h1 : completeSignature (crystalSystem A) c (crystalQuotient A c a) =
      completeSignature A c a := completeSignature_naturality (crystalProjection A) c a
  have h2 := completeSignature_naturality f c (crystalQuotient A c a)
  have h3 : completeSignature (crystalSystem B) c (crystalQuotient B c b) =
      completeSignature B c b := completeSignature_naturality (crystalProjection B) c b
  rw [← h3, hb, h2, h1]

theorem signature_range_iff_crystal_iso
    (X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O)
    (Y : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O) :
    SameDynamicDecisionRegion X Y ↔
      ∀ c : D.Color, Set.range (completeSignature X c) = Set.range (completeSignature Y c) :=
  ⟨fun ⟨e⟩ c => Set.ext fun _ =>
    ⟨fun ⟨x, hx⟩ => hx ▸ signature_mem_range_of_crystalHom e.toHom c x,
     fun ⟨y, hy⟩ => hy ▸ signature_mem_range_of_crystalHom e.invHom c y⟩,
   fun hRange => ⟨crystalIsoOfSignatureRangeEq X Y hRange⟩⟩

theorem surjective_causalAbstraction_sameDynamicDecisionRegion
    {X : DeterministicSystem.{uDoctrine, uDoctrine, uState} D G O}
    {Y : DeterministicSystem.{uDoctrine, uDoctrine, uState'} D G O}
    (τ : SurjectiveCausalAbstraction X Y) :
    SameDynamicDecisionRegion X Y ∧
    ∀ c : D.Color, Set.range (completeSignature X c) = Set.range (completeSignature Y c) := by
  have hRange : ∀ c : D.Color,
      Set.range (completeSignature X c) = Set.range (completeSignature Y c) := fun c => Set.ext fun _ =>
    ⟨fun ⟨x, hx⟩ => ⟨τ.align c x,
        hx ▸ completeSignature_naturality (causalAbstractionToHom τ.toCausalAbstraction) c x⟩,
     fun ⟨y, hy⟩ => by
        obtain ⟨x, rfl⟩ := τ.surjective c y
        exact ⟨x, hy ▸ (completeSignature_naturality
          (causalAbstractionToHom τ.toCausalAbstraction) c x).symm⟩⟩
  exact ⟨(signature_range_iff_crystal_iso X Y).mpr hRange, hRange⟩

end SystemCore

end DeterministicSystem

/-- Single-color outcome doctrine whose primitive generators are additive residual writes `δ : V`. -/
def residualDoctrine (V : Type) : OutcomeDoctrine.{0} where
  Color := Unit
  Generator := fun _ => V
  LiveTag := fun _ => Unit
  target := fun _ _ => ()
  LiveLabel := fun _ _ => Unit
  NonliveTag := fun _ => PEmpty
  NonlivePayload := fun _ t => PEmpty.elim t
  hasExclusion := fun _ => false

/-- All residual writes `δ : V` are admitted generators. -/
def allWritesRoster (V : Type) : GeneratorRoster (residualDoctrine V) where
  Admitted := fun _ => True

/-- Single Boolean threshold observation. -/
def signObservation (V : Type) : ObservationDoctrine.{0, 0} (residualDoctrine V) where
  Name := fun _ => Unit
  Value := fun _ => Bool

end DeterministicTransitionPrimitives

/-! ## Part 1: Diffusion & Flow-Matching Score Geometry -/

/-! ### Section 1.1: Exact Vincent DSM & Conditional Flow-Matching Pythagorean Identities -/

section DenoisingScoreMatching

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- **Exact Vincent Denoising Score-Matching (DSM) Pythagorean Identity (Vincent 2011):**
For any finite posterior weight distribution `(s, w)` (`∑_{i ∈ s} w_i = 1`), conditional score
targets `t : ι → E`, and marginal Bayes score `sStar = ∑_{i ∈ s} w_i • t_i`:
`∑ w_i ‖sPred - t_i‖² = ‖sPred - sStar‖² + ∑ w_i ‖sStar - t_i‖²` for every `sPred : E`. -/
theorem dsm_pythagorean_identity {ι : Type*} (s : Finset ι) (w : ι → ℝ)
    (hw : ∑ i ∈ s, w i = 1) (t : ι → E) (sPred : E) :
    let sStar := ∑ i ∈ s, w i • t i
    ∑ i ∈ s, w i * ‖sPred - t i‖ ^ 2 =
      ‖sPred - sStar‖ ^ 2 + ∑ i ∈ s, w i * ‖sStar - t i‖ ^ 2 := by
  intro sStar
  have hzero_sum : ∑ i ∈ s, w i • (sStar - t i) = 0 := by
    simp_rw [smul_sub]
    rw [Finset.sum_sub_distrib, ← Finset.sum_smul, hw, one_smul]
    exact sub_self sStar
  have hcross : ∑ i ∈ s, w i * inner ℝ (sPred - sStar) (sStar - t i) = 0 := by
    have h1 : ∑ i ∈ s, w i * inner ℝ (sPred - sStar) (sStar - t i) =
        inner ℝ (sPred - sStar) (∑ i ∈ s, w i • (sStar - t i)) := by
      rw [inner_sum]
      refine Finset.sum_congr rfl fun i _ => (real_inner_smul_right _ _ _).symm
    rw [h1, hzero_sum, inner_zero_right]
  have hterm : ∀ i : ι,
      w i * ‖sPred - t i‖ ^ 2 =
        w i * ‖sPred - sStar‖ ^ 2 + 2 * (w i * inner ℝ (sPred - sStar) (sStar - t i)) +
          w i * ‖sStar - t i‖ ^ 2 := by
    intro i
    have hsplit : sPred - t i = (sPred - sStar) + (sStar - t i) := by abel
    rw [hsplit, norm_add_sq_real]
    ring
  calc
    ∑ i ∈ s, w i * ‖sPred - t i‖ ^ 2
        = ∑ i ∈ s, (w i * ‖sPred - sStar‖ ^ 2 +
            2 * (w i * inner ℝ (sPred - sStar) (sStar - t i)) +
            w i * ‖sStar - t i‖ ^ 2) :=
          Finset.sum_congr rfl fun i _ => hterm i
    _ = (∑ i ∈ s, w i * ‖sPred - sStar‖ ^ 2) +
          2 * (∑ i ∈ s, w i * inner ℝ (sPred - sStar) (sStar - t i)) +
          (∑ i ∈ s, w i * ‖sStar - t i‖ ^ 2) := by
          rw [Finset.sum_add_distrib, Finset.sum_add_distrib, ← Finset.mul_sum]
    _ = (∑ i ∈ s, w i) * ‖sPred - sStar‖ ^ 2 + 0 + ∑ i ∈ s, w i * ‖sStar - t i‖ ^ 2 := by
          rw [← Finset.sum_mul, hcross, mul_zero]
    _ = ‖sPred - sStar‖ ^ 2 + ∑ i ∈ s, w i * ‖sStar - t i‖ ^ 2 := by
          rw [hw, one_mul, add_zero]

/-- **Unique Global Minimality of the Marginal Bayes Score `sStar`:**
Under `∑_{i ∈ s} w_i = 1`, `sStar = ∑ w_i • t_i` strictly and uniquely minimizes the DSM
objective over all `sPred : E`. -/
theorem dsm_unique_minimizer {ι : Type*} (s : Finset ι) (w : ι → ℝ)
    (hw : ∑ i ∈ s, w i = 1) (t : ι → E) :
    let sStar := ∑ i ∈ s, w i • t i
    (∀ sPred : E, ∑ i ∈ s, w i * ‖sStar - t i‖ ^ 2 ≤ ∑ i ∈ s, w i * ‖sPred - t i‖ ^ 2) ∧
    (∀ sPred : E, ∑ i ∈ s, w i * ‖sPred - t i‖ ^ 2 = ∑ i ∈ s, w i * ‖sStar - t i‖ ^ 2 ↔
      sPred = sStar) := by
  intro sStar
  refine ⟨fun sPred => ?_, fun sPred => ?_⟩
  · rw [dsm_pythagorean_identity s w hw t sPred]
    linarith [sq_nonneg ‖sPred - sStar‖]
  · rw [dsm_pythagorean_identity s w hw t sPred, add_eq_right, sq_eq_zero_iff, norm_eq_zero,
      sub_eq_zero]

/-- **Gaussian Conditional Score Specialization (`t_i = -(x - c_i) / σ²`):**
The unique DSM minimizer at `x` equals `(1 / σ²) • ((∑ w_i • c_i) - x)`. -/
theorem dsm_gaussian_conditional_score_minimizer {ι : Type*} (s : Finset ι) (w : ι → ℝ)
    (hw : ∑ i ∈ s, w i = 1) (c : ι → E) (σ : ℝ) (x : E) :
    ∑ i ∈ s, w i • ((-(1 / σ ^ 2)) • (x - c i)) =
      (1 / σ ^ 2) • ((∑ i ∈ s, w i • c i) - x) := by
  have hrew : ∀ i : ι, w i • ((-(1 / σ ^ 2)) • (x - c i)) =
      (1 / σ ^ 2) • (w i • c i - w i • x) := by
    intro i
    rw [smul_smul, smul_sub, smul_sub, smul_smul, smul_smul]
    have hneg : (w i * -(1 / σ ^ 2)) • x - (w i * -(1 / σ ^ 2)) • c i =
        (1 / σ ^ 2 * w i) • c i - (1 / σ ^ 2 * w i) • x := by
      rw [show w i * -(1 / σ ^ 2) = -(1 / σ ^ 2 * w i) by ring, neg_smul, neg_smul]
      abel
    exact hneg
  calc
    ∑ i ∈ s, w i • ((-(1 / σ ^ 2)) • (x - c i))
        = ∑ i ∈ s, (1 / σ ^ 2) • (w i • c i - w i • x) :=
          Finset.sum_congr rfl fun i _ => hrew i
    _ = (1 / σ ^ 2) • ∑ i ∈ s, (w i • c i - w i • x) := (Finset.smul_sum).symm
    _ = (1 / σ ^ 2) • ((∑ i ∈ s, w i • c i) - (∑ i ∈ s, w i) • x) := by
          rw [Finset.sum_sub_distrib, ← Finset.sum_smul]
    _ = (1 / σ ^ 2) • ((∑ i ∈ s, w i • c i) - x) := by
          rw [hw, one_smul]

/-- **Exact Lipman Conditional Flow-Matching (CFM) Pythagorean Identity & Uniqueness:**
For conditional velocity fields `u_i : E` and posterior weights `∑ w_i = 1`, the marginal velocity
`uStar = ∑ w_i • u_i` satisfies `∑ w_i ‖v - u_i‖² = ‖v - uStar‖² + ∑ w_i ‖uStar - u_i‖²` and is
the unique global minimizer of the CFM objective. -/
theorem cfm_pythagorean_and_unique_minimizer {ι : Type*} (s : Finset ι) (w : ι → ℝ)
    (hw : ∑ i ∈ s, w i = 1) (u : ι → E) :
    let uStar := ∑ i ∈ s, w i • u i
    (∀ v : E, ∑ i ∈ s, w i * ‖v - u i‖ ^ 2 =
      ‖v - uStar‖ ^ 2 + ∑ i ∈ s, w i * ‖uStar - u i‖ ^ 2) ∧
    (∀ v : E, ∑ i ∈ s, w i * ‖uStar - u i‖ ^ 2 ≤ ∑ i ∈ s, w i * ‖v - u i‖ ^ 2) ∧
    (∀ v : E, ∑ i ∈ s, w i * ‖v - u i‖ ^ 2 = ∑ i ∈ s, w i * ‖uStar - u i‖ ^ 2 ↔ v = uStar) :=
  ⟨dsm_pythagorean_identity s w hw u, (dsm_unique_minimizer s w hw u).1,
    (dsm_unique_minimizer s w hw u).2⟩

end DenoisingScoreMatching

/-! ### Section 1.2: Exact Tweedie's Formula & Softmax Posterior Geometry -/

section TweedieSoftmax

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Logit vector of a finite isotropic Gaussian mixture `p_σ(x) = ∑ π_i N(x; c_i, σ² I)`:
`L_i(x) = -‖x - c_i‖² / (2 σ²) + log π_i`. -/
noncomputable def gaussianMixtureLogit {K : ℕ} (c : Fin K → E) (π : Fin K → ℝ) (σ : ℝ) (x : E) :
    Fin K → ℝ :=
  fun i => -(‖x - c i‖ ^ 2 / (2 * σ ^ 2)) + Real.log (π i)

/-- Unnormalized isotropic Gaussian mixture density `Z_σ(x) = ∑ π_i exp(-‖x - c_i‖² / (2 σ²))`. -/
noncomputable def gaussianMixtureDensity {K : ℕ} (c : Fin K → E) (π : Fin K → ℝ) (σ : ℝ)
    (x : E) : ℝ :=
  ∑ i : Fin K, π i * Real.exp (-(‖x - c i‖ ^ 2 / (2 * σ ^ 2)))

/-- Exact Bayes posterior weights `w_i(x) = softmaxVec (gaussianMixtureLogit c π σ x)`. -/
noncomputable def posteriorWeights {K : ℕ} (c : Fin K → E) (π : Fin K → ℝ) (σ : ℝ) (x : E) :
    Fin K → ℝ :=
  softmaxVec (gaussianMixtureLogit c π σ x)

/-- Exact Bayes posterior mean `𝔼[x₀ | x] = ∑ w_i(x) • c_i`. -/
noncomputable def posteriorMean {K : ℕ} (c : Fin K → E) (π : Fin K → ℝ) (σ : ℝ) (x : E) : E :=
  ∑ i : Fin K, posteriorWeights c π σ x i • c i

/-- Exact marginal Gaussian-mixture score `s_σ(x) = (1 / σ²) • (𝔼[x₀ | x] - x)`. -/
noncomputable def mixtureScore {K : ℕ} (c : Fin K → E) (π : Fin K → ℝ) (σ : ℝ) (x : E) : E :=
  (1 / σ ^ 2) • (posteriorMean c π σ x - x)

omit [InnerProductSpace ℝ E] in
theorem gaussianMixtureDensity_pos {K : ℕ} [NeZero K] (c : Fin K → E) (π : Fin K → ℝ)
    (hπ : ∀ i, 0 < π i) (σ : ℝ) (x : E) :
    0 < gaussianMixtureDensity c π σ x :=
  Finset.sum_pos (fun i _ => mul_pos (hπ i) (Real.exp_pos _)) Finset.univ_nonempty

omit [InnerProductSpace ℝ E] in
/-- **Bayes Posterior = `softmaxVec` Identification:**
`posteriorWeights c π σ x i = π_i exp(-‖x - c_i‖² / (2σ²)) / gaussianMixtureDensity c π σ x`. -/
theorem posteriorWeights_eq_bayes_ratio {K : ℕ} (c : Fin K → E) (π : Fin K → ℝ)
    (hπ : ∀ i, 0 < π i) (σ : ℝ) (x : E) (i : Fin K) :
    posteriorWeights c π σ x i =
      π i * Real.exp (-(‖x - c i‖ ^ 2 / (2 * σ ^ 2))) / gaussianMixtureDensity c π σ x := by
  unfold posteriorWeights softmaxVec gaussianMixtureLogit gaussianMixtureDensity
  have hexp : ∀ j : Fin K,
      Real.exp (-(‖x - c j‖ ^ 2 / (2 * σ ^ 2)) + Real.log (π j)) =
        π j * Real.exp (-(‖x - c j‖ ^ 2 / (2 * σ ^ 2))) := by
    intro j
    rw [Real.exp_add, Real.exp_log (hπ j), mul_comm]
  rw [hexp i]
  congr 1
  exact Finset.sum_congr rfl fun j _ => hexp j

/-- **Directional Calculus Gradient of `log p_σ(x)`:**
For every `x, v : E` and `σ > 0`, the directional derivative of `t ↦ log p_σ(x + t • v)` at
`t = 0` equals `⟨mixtureScore c π σ x, v⟩ = ⟨(1/σ²)(𝔼[x₀ | x] - x), v⟩`. -/
theorem hasDerivAt_log_gaussianMixtureDensity {K : ℕ} [NeZero K] (c : Fin K → E) (π : Fin K → ℝ)
    (hπ : ∀ i, 0 < π i) {σ : ℝ} (hσ : 0 < σ) (x v : E) :
    HasDerivAt (fun t : ℝ => Real.log (gaussianMixtureDensity c π σ (x + t • v)))
      (inner ℝ (mixtureScore c π σ x) v) 0 := by
  have hσ2 : σ ^ 2 ≠ 0 := pow_ne_zero 2 hσ.ne'
  have hterm_deriv : ∀ i : Fin K,
      HasDerivAt (fun t : ℝ => π i * Real.exp (-(‖(x + t • v) - c i‖ ^ 2 / (2 * σ ^ 2))))
        (π i * (Real.exp (-(‖x - c i‖ ^ 2 / (2 * σ ^ 2))) *
          (-(inner ℝ (x - c i) v / σ ^ 2)))) 0 := by
    intro i
    have hquad_eq : (fun t : ℝ => ‖(x + t • v) - c i‖ ^ 2) =
        fun t : ℝ => ‖x - c i‖ ^ 2 + (2 * inner ℝ (x - c i) v) * t + ‖v‖ ^ 2 * t ^ 2 := by
      funext t
      have hsplit : (x + t • v) - c i = (x - c i) + t • v := by abel
      rw [hsplit, norm_add_sq_real, real_inner_smul_right, norm_smul, Real.norm_eq_abs,
        mul_pow, sq_abs]
      ring
    have hq_deriv : HasDerivAt (fun t : ℝ => ‖(x + t • v) - c i‖ ^ 2)
        (2 * inner ℝ (x - c i) v) 0 := by
      rw [hquad_eq]
      have h1 : HasDerivAt (fun _ : ℝ => ‖x - c i‖ ^ 2) 0 0 := hasDerivAt_const 0 _
      have h2 : HasDerivAt (fun t : ℝ => (2 * inner ℝ (x - c i) v) * t)
          (2 * inner ℝ (x - c i) v * 1) 0 := (hasDerivAt_id' (0 : ℝ)).const_mul _
      have h3 : HasDerivAt (fun t : ℝ => ‖v‖ ^ 2 * t ^ 2)
          (‖v‖ ^ 2 * ((2 : ℕ) * (0 : ℝ) ^ (2 - 1))) 0 :=
        (hasDerivAt_pow 2 (0 : ℝ)).const_mul _
      have h123 := (h1.fun_add h2).fun_add h3
      have hval : 0 + 2 * inner ℝ (x - c i) v * 1 + ‖v‖ ^ 2 * ((2 : ℕ) * (0 : ℝ) ^ (2 - 1)) =
          2 * inner ℝ (x - c i) v := by norm_num
      rw [hval] at h123
      exact h123
    have hexp_arg : HasDerivAt (fun t : ℝ => -(‖(x + t • v) - c i‖ ^ 2 / (2 * σ ^ 2)))
        (-(inner ℝ (x - c i) v / σ ^ 2)) 0 := by
      have hdiv := (hq_deriv.div_const (2 * σ ^ 2)).neg
      have hval : -(2 * inner ℝ (x - c i) v / (2 * σ ^ 2)) = -(inner ℝ (x - c i) v / σ ^ 2) := by
        field_simp [hσ2]
      rw [hval] at hdiv
      exact hdiv
    have hbase : -(‖(x + (0 : ℝ) • v) - c i‖ ^ 2 / (2 * σ ^ 2)) =
        -(‖x - c i‖ ^ 2 / (2 * σ ^ 2)) := by simp
    have hexp := hexp_arg.exp.const_mul (π i)
    rw [hbase] at hexp
    exact hexp
  have hsum_deriv : HasDerivAt (fun t : ℝ => gaussianMixtureDensity c π σ (x + t • v))
      (∑ i : Fin K, π i * (Real.exp (-(‖x - c i‖ ^ 2 / (2 * σ ^ 2))) *
        (-(inner ℝ (x - c i) v / σ ^ 2)))) 0 := by
    unfold gaussianMixtureDensity
    simpa using HasDerivAt.fun_sum (u := Finset.univ) fun i _ => hterm_deriv i
  have hden_pos : 0 < gaussianMixtureDensity c π σ x := gaussianMixtureDensity_pos c π hπ σ x
  have hden_at0 : gaussianMixtureDensity c π σ (x + (0 : ℝ) • v) =
      gaussianMixtureDensity c π σ x := by simp
  have hlog := hsum_deriv.log (by rw [hden_at0]; exact hden_pos.ne')
  rw [hden_at0] at hlog
  convert hlog using 1
  have hw_sum : ∑ i : Fin K, posteriorWeights c π σ x i = 1 :=
    (softmaxVec_isProbVec (gaussianMixtureLogit c π σ x)).2
  unfold mixtureScore posteriorMean
  rw [real_inner_smul_left, inner_sub_left, sum_inner]
  have h1 : (∑ i : Fin K, inner ℝ (posteriorWeights c π σ x i • c i) v) - inner ℝ x v =
      ∑ i : Fin K, posteriorWeights c π σ x i * (inner ℝ (c i) v - inner ℝ x v) := by
    simp_rw [real_inner_smul_left, mul_sub, Finset.sum_sub_distrib, ← Finset.sum_mul, hw_sum,
      one_mul]
  rw [h1, Finset.mul_sum, Finset.sum_div]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [posteriorWeights_eq_bayes_ratio c π hπ σ x i, inner_sub_left]
  field_simp [hσ2, hden_pos.ne']
  ring

/-- **Exact Tweedie's Formula (Tweedie / Robbins 1956):**
1. Algebraic form: `𝔼[x₀ | x] = x + σ² • mixtureScore c π σ x`;
2. Calculus form: for every direction `v : E`,
   `⟨𝔼[x₀ | x], v⟩ = ⟨x, v⟩ + σ² * deriv (fun t => log p_σ(x + t • v)) 0`. -/
theorem tweedie_formula_softmax_posterior {K : ℕ} [NeZero K] (c : Fin K → E) (π : Fin K → ℝ)
    (hπ : ∀ i, 0 < π i) {σ : ℝ} (hσ : 0 < σ) (x : E) :
    posteriorMean c π σ x = x + (σ ^ 2) • mixtureScore c π σ x ∧
    ∀ v : E, inner ℝ (posteriorMean c π σ x) v =
      inner ℝ x v +
        σ ^ 2 * deriv (fun t : ℝ => Real.log (gaussianMixtureDensity c π σ (x + t • v))) 0 := by
  have hσ2 : σ ^ 2 ≠ 0 := pow_ne_zero 2 hσ.ne'
  have halg : posteriorMean c π σ x = x + (σ ^ 2) • mixtureScore c π σ x := by
    unfold mixtureScore
    rw [smul_smul, mul_one_div_cancel hσ2, one_smul]
    abel
  refine ⟨halg, fun v => ?_⟩
  rw [(hasDerivAt_log_gaussianMixtureDensity c π hπ hσ x v).deriv]
  conv_lhs => rw [halg]
  rw [inner_add_left, real_inner_smul_left]

/-- **Convex-Hull Enclosure of Tweedie's Bayes-Optimal Denoiser:**
The Bayes posterior mean `posteriorMean c π σ x` lies inside `convexHull ℝ (Set.range c)`. -/
theorem tweedie_posterior_mem_convexHull {K : ℕ} [NeZero K] (c : Fin K → E) (π : Fin K → ℝ)
    (σ : ℝ) (x : E) :
    posteriorMean c π σ x ∈ convexHull ℝ (Set.range c) := by
  have hprob := softmaxVec_isProbVec (gaussianMixtureLogit c π σ x)
  exact (convex_convexHull ℝ (Set.range c)).sum_mem
    (fun i _ => hprob.1 i) hprob.2
    (fun i _ => subset_convexHull ℝ (Set.range c) ⟨i, rfl⟩)

/-- **Prior-Invariant Total-Variation Sensitivity of Tweedie's Softmax Posterior:**
`tvDist (posteriorWeights c π σ x) (posteriorWeights c π σ y) ≤ (1 / (4 σ²)) * osc_i ⟨y - x, c_i⟩`,
independent of the prior weights `π`. -/
theorem tweedie_posterior_tv_stability_prior_invariant {K : ℕ} [NeZero K] (c : Fin K → E)
    (π : Fin K → ℝ) {σ : ℝ} (hσ : 0 < σ) (x y : E) :
    tvDist (posteriorWeights c π σ x) (posteriorWeights c π σ y) ≤
      (1 / (4 * σ ^ 2)) * osc (fun i : Fin K => inner ℝ (y - x) (c i)) := by
  have hσ2_pos : 0 < σ ^ 2 := pow_pos hσ 2
  have htv : tvDist (posteriorWeights c π σ x) (posteriorWeights c π σ y) =
      (1 / 2 : ℝ) * ∑ i : Fin K, |posteriorWeights c π σ y i - posteriorWeights c π σ x i| := by
    unfold tvDist
    congr 1
    refine Finset.sum_congr rfl fun i _ => abs_sub_comm _ _
  have hl1 := softmax_l1_le_half_osc (gaussianMixtureLogit c π σ x) (gaussianMixtureLogit c π σ y)
  have hdiff_eq : (fun i : Fin K => gaussianMixtureLogit c π σ y i - gaussianMixtureLogit c π σ x i) =
      fun i : Fin K => ((‖x‖ ^ 2 - ‖y‖ ^ 2) / (2 * σ ^ 2)) +
        (1 / σ ^ 2) * inner ℝ (y - x) (c i) := by
    funext i
    unfold gaussianMixtureLogit
    rw [norm_sub_sq_real x (c i), norm_sub_sq_real y (c i), inner_sub_left]
    field_simp [hσ2_pos.ne']
    ring
  have hosc_eq : osc (fun i : Fin K => gaussianMixtureLogit c π σ y i - gaussianMixtureLogit c π σ x i) =
      (1 / σ ^ 2) * osc (fun i : Fin K => inner ℝ (y - x) (c i)) := by
    rw [hdiff_eq]
    unfold osc
    have hsup : Finset.univ.sup' Finset.univ_nonempty
          (fun i : Fin K => (‖x‖ ^ 2 - ‖y‖ ^ 2) / (2 * σ ^ 2) +
            (1 / σ ^ 2) * inner ℝ (y - x) (c i)) =
        (‖x‖ ^ 2 - ‖y‖ ^ 2) / (2 * σ ^ 2) +
          (1 / σ ^ 2) * Finset.univ.sup' Finset.univ_nonempty
            (fun i : Fin K => inner ℝ (y - x) (c i)) := by
      apply le_antisymm
      · refine Finset.sup'_le _ _ fun i _ => ?_
        have hle := Finset.le_sup' (fun j : Fin K => inner ℝ (y - x) (c j)) (Finset.mem_univ i)
        have hmul := mul_le_mul_of_nonneg_left hle (div_nonneg zero_le_one hσ2_pos.le)
        linarith
      · obtain ⟨i0, _, hi0⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty
          (fun i : Fin K => inner ℝ (y - x) (c i))
        rw [hi0]
        exact Finset.le_sup' (fun j : Fin K => (‖x‖ ^ 2 - ‖y‖ ^ 2) / (2 * σ ^ 2) +
          (1 / σ ^ 2) * inner ℝ (y - x) (c j)) (Finset.mem_univ i0)
    have hinf : Finset.univ.inf' Finset.univ_nonempty
          (fun i : Fin K => (‖x‖ ^ 2 - ‖y‖ ^ 2) / (2 * σ ^ 2) +
            (1 / σ ^ 2) * inner ℝ (y - x) (c i)) =
        (‖x‖ ^ 2 - ‖y‖ ^ 2) / (2 * σ ^ 2) +
          (1 / σ ^ 2) * Finset.univ.inf' Finset.univ_nonempty
            (fun i : Fin K => inner ℝ (y - x) (c i)) := by
      apply le_antisymm
      · obtain ⟨i0, _, hi0⟩ := Finset.exists_mem_eq_inf' Finset.univ_nonempty
          (fun i : Fin K => inner ℝ (y - x) (c i))
        rw [hi0]
        exact Finset.inf'_le (fun j : Fin K => (‖x‖ ^ 2 - ‖y‖ ^ 2) / (2 * σ ^ 2) +
          (1 / σ ^ 2) * inner ℝ (y - x) (c j)) (Finset.mem_univ i0)
      · refine Finset.le_inf' _ _ fun i _ => ?_
        have hle := Finset.inf'_le (fun j : Fin K => inner ℝ (y - x) (c j)) (Finset.mem_univ i)
        have hmul := mul_le_mul_of_nonneg_left hle (div_nonneg zero_le_one hσ2_pos.le)
        linarith
    rw [hsup, hinf]
    ring
  rw [htv]
  change (1 / 2 : ℝ) * ∑ i : Fin K, |softmaxVec (gaussianMixtureLogit c π σ y) i -
      softmaxVec (gaussianMixtureLogit c π σ x) i| ≤ _
  rw [hosc_eq] at hl1
  have hscaled : (1 / 2 : ℝ) * ((1 / 2 : ℝ) * ((1 / σ ^ 2) *
        osc (fun i : Fin K => inner ℝ (y - x) (c i)))) =
      (1 / (4 * σ ^ 2)) * osc (fun i : Fin K => inner ℝ (y - x) (c i)) := by ring
  linarith

omit [InnerProductSpace ℝ E] in
/-- **Exact Variational ELBO Identity for Tweedie's Softmax Posterior:**
For any variational posterior `q` (`IsProbVec q`) and positive prior `π > 0`, Tweedie's softmax
posterior uniquely maximizes the ELBO over the simplex. -/
theorem tweedie_posterior_elbo_identity {K : ℕ} [NeZero K] (c : Fin K → E) (π : Fin K → ℝ)
    (hπ : ∀ i, 0 < π i) (σ : ℝ) (x : E) {q : Fin K → ℝ} (hq : IsProbVec q) :
    let logLik : Fin K → ℝ := fun i => -(‖x - c i‖ ^ 2 / (2 * σ ^ 2))
    posteriorWeights c π σ x = tiltedSoftmax π 1 logLik ∧
    (∑ i : Fin K, q i * logLik i) - klDiv q π =
      Real.log (gaussianMixtureDensity c π σ x) - klDiv q (posteriorWeights c π σ x) ∧
    (∑ i : Fin K, q i * logLik i) - klDiv q π ≤ Real.log (gaussianMixtureDensity c π σ x) ∧
    ((∑ i : Fin K, q i * logLik i) - klDiv q π = Real.log (gaussianMixtureDensity c π σ x) ↔
      q = posteriorWeights c π σ x) := by
  intro logLik
  have hpart : tiltedPartition π 1 logLik = gaussianMixtureDensity c π σ x := by
    unfold tiltedPartition gaussianMixtureDensity logLik
    refine Finset.sum_congr rfl fun i _ => by rw [one_mul]
  have hpost : posteriorWeights c π σ x = tiltedSoftmax π 1 logLik := by
    funext i
    rw [posteriorWeights_eq_bayes_ratio c π hπ σ x i, ← hpart]
    unfold tiltedSoftmax logLik
    rw [one_mul]
  have hvar := rlhf_kl_variational_identity hq hπ logLik zero_lt_one
  have hfe : tiltedFreeEnergy π 1 logLik = Real.log (gaussianMixtureDensity c π σ x) := by
    unfold tiltedFreeEnergy
    rw [hpart, inv_one, one_mul]
  rw [inv_one, one_mul, one_mul, hfe, ← hpost] at hvar
  have hstrict : IsStrictProbVec (posteriorWeights c π σ x) := by
    rw [hpost]
    exact tiltedSoftmax_isStrictProbVec hπ 1 logLik
  have hkl_nn : 0 ≤ klDiv q (posteriorWeights c π σ x) := klDiv_nonneg hq hstrict
  refine ⟨hpost, hvar, by linarith, ?_⟩
  rw [hvar, sub_eq_self]
  exact klDiv_eq_zero_iff hq hstrict

end TweedieSoftmax

/-! ### Section 1.3: VP-SDE Variance Preservation & Exact Isotropic Gaussian KL / OU Contraction -/

section VPSDEAndOUContraction

/-- VP-SDE / Ornstein–Uhlenbeck signal decay scale `α(t) = exp(-t)`. -/
noncomputable def vpAlpha (t : ℝ) : ℝ := Real.exp (-t)

/-- VP-SDE / Ornstein–Uhlenbeck injected noise variance `σ²(t) = 1 - exp(-2 t)`. -/
noncomputable def vpVar (t : ℝ) : ℝ := 1 - Real.exp (-(2 * t))

/-- Exact closed-form KL divergence between isotropic Gaussian `N(μ, v I_d)` (`v = σ² > 0`) and
standard Gaussian `N(0, I_d)`: `D_KL = (1/2) (‖μ‖² + d (v - 1 - log v))`. -/
noncomputable def gaussKL (d : ℕ) (μ : EuclideanSpace ℝ (Fin d)) (v : ℝ) : ℝ :=
  (1 / 2 : ℝ) * (‖μ‖ ^ 2 + (d : ℝ) * (v - 1 - Real.log v))

/-- Ornstein–Uhlenbeck mean flow `μ_t = exp(-t) • μ`. -/
noncomputable def ouMean {d : ℕ} (t : ℝ) (μ : EuclideanSpace ℝ (Fin d)) :
    EuclideanSpace ℝ (Fin d) :=
  Real.exp (-t) • μ

/-- Ornstein–Uhlenbeck variance flow `v_t = exp(-2 t) v + (1 - exp(-2 t))`. -/
noncomputable def ouVar (t v : ℝ) : ℝ :=
  Real.exp (-(2 * t)) * v + (1 - Real.exp (-(2 * t)))

/-- **VP-SDE Exact Unit-Variance Preservation:**
`α(t)² + σ²(t) = 1` for all `t : ℝ`, and `0 ≤ σ²(t) < 1` for all `t ≥ 0`. -/
theorem vp_sde_unit_variance_preservation (t : ℝ) :
    (vpAlpha t) ^ 2 + vpVar t = 1 ∧ (0 ≤ t → 0 ≤ vpVar t ∧ vpVar t < 1) := by
  unfold vpAlpha vpVar
  have hsq : Real.exp (-t) ^ 2 = Real.exp (-(2 * t)) := by
    rw [sq, ← Real.exp_add]
    congr 1
    ring
  refine ⟨by linarith, fun ht => ?_⟩
  have hpos : 0 < Real.exp (-(2 * t)) := Real.exp_pos _
  have hle1 : Real.exp (-(2 * t)) ≤ 1 := Real.exp_le_one_iff.mpr (by linarith)
  exact ⟨by linarith, by linarith⟩

/-- **Ornstein–Uhlenbeck Semigroup & Stationary `N(0, I)` Fixed Point:**
`(ouMean, ouVar)` satisfies the exact Markov semigroup law `(s + t) = s ∘ t`, preserves positivity
`v > 0` for `t ≥ 0`, and fixes standard normal `(0, 1)` identically. -/
theorem ou_semigroup_and_stationary {d : ℕ} (s t : ℝ) (μ : EuclideanSpace ℝ (Fin d)) (v : ℝ) :
    ouMean (s + t) μ = ouMean s (ouMean t μ) ∧
    ouVar (s + t) v = ouVar s (ouVar t v) ∧
    ouMean t (0 : EuclideanSpace ℝ (Fin d)) = 0 ∧
    ouVar t 1 = 1 ∧
    (0 ≤ t → 0 < v → 0 < ouVar t v) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · unfold ouMean
    rw [smul_smul, ← Real.exp_add]
    congr 2
    ring
  · unfold ouVar
    have hexp : Real.exp (-(2 * (s + t))) = Real.exp (-(2 * s)) * Real.exp (-(2 * t)) := by
      rw [← Real.exp_add]
      congr 1
      ring
    rw [hexp]
    ring
  · simp [ouMean]
  · unfold ouVar
    ring
  · intro ht hv
    unfold ouVar
    have hpos : 0 < Real.exp (-(2 * t)) := Real.exp_pos _
    have hle1 : Real.exp (-(2 * t)) ≤ 1 := Real.exp_le_one_iff.mpr (by linarith)
    nlinarith

/-- **Exact Nonnegativity & Zero-Characterization of Isotropic Gaussian KL:**
For every `d > 0`, `μ ∈ ℝᵈ`, and `v > 0`:
`0 ≤ gaussKL d μ v`, and `gaussKL d μ v = 0 ↔ μ = 0 ∧ v = 1`. -/
theorem gaussKL_nonneg_and_eq_zero_iff {d : ℕ} (hd : 0 < d) (μ : EuclideanSpace ℝ (Fin d))
    {v : ℝ} (hv : 0 < v) :
    0 ≤ gaussKL d μ v ∧ (gaussKL d μ v = 0 ↔ μ = 0 ∧ v = 1) := by
  have hd_pos : (0 : ℝ) < (d : ℝ) := Nat.cast_pos.mpr hd
  have hlog : Real.log v ≤ v - 1 := Real.log_le_sub_one_of_pos hv
  have hv_nn : 0 ≤ v - 1 - Real.log v := by linarith
  have hnn : 0 ≤ gaussKL d μ v := by
    unfold gaussKL
    nlinarith [sq_nonneg ‖μ‖]
  refine ⟨hnn, ?_⟩
  constructor
  · intro h0
    unfold gaussKL at h0
    have hμ0 : ‖μ‖ ^ 2 = 0 := by nlinarith [sq_nonneg ‖μ‖]
    have hμ : μ = 0 := norm_eq_zero.mp (sq_eq_zero_iff.mp hμ0)
    have hv0 : v - 1 - Real.log v = 0 := by nlinarith [sq_nonneg ‖μ‖]
    have hv1 : v = 1 := by
      by_contra hne
      have hlt : Real.log v < v - 1 := by
        have hexp_eq : Real.exp (Real.log v) = v := Real.exp_log hv
        have hlt_exp : Real.log v + 1 < Real.exp (Real.log v) := by
          by_contra hge
          push Not at hge
          have hlog_eq : Real.log v = 0 := by
            by_contra hne0
            exact not_lt_of_ge hge (Real.add_one_lt_exp hne0)
          have hv_eq : v = 1 := by
            rw [← Real.exp_log hv, hlog_eq, Real.exp_zero]
          exact hne hv_eq
        linarith
      linarith
    exact ⟨hμ, hv1⟩
  · rintro ⟨rfl, rfl⟩
    simp [gaussKL]

/-- **Exact Log-Sobolev Exponential Contraction of Isotropic Gaussian KL Along the OU / VP-SDE Flow:**
For every `d : ℕ`, `μ ∈ ℝᵈ`, `v > 0`, and `t ≥ 0`:
1. `gaussKL d (ouMean t μ) (ouVar t v) ≤ Real.exp (-(2 * t)) * gaussKL d μ v`;
2. `Filter.Tendsto (fun t => gaussKL d (ouMean t μ) (ouVar t v)) atTop (nhds 0)`. -/
theorem ou_gaussKL_exponential_contraction {d : ℕ} (μ : EuclideanSpace ℝ (Fin d)) {v : ℝ}
    (hv : 0 < v) :
    (∀ t : ℝ, 0 ≤ t →
      gaussKL d (ouMean t μ) (ouVar t v) ≤ Real.exp (-(2 * t)) * gaussKL d μ v) ∧
    Tendsto (fun t : ℝ => gaussKL d (ouMean t μ) (ouVar t v)) atTop (nhds 0) := by
  have hcontract : ∀ t : ℝ, 0 ≤ t →
      gaussKL d (ouMean t μ) (ouVar t v) ≤ Real.exp (-(2 * t)) * gaussKL d μ v := by
    intro t ht
    set α : ℝ := Real.exp (-(2 * t))
    have hα_pos : 0 < α := Real.exp_pos _
    have hα_le1 : α ≤ 1 := Real.exp_le_one_iff.mpr (by linarith)
    set u : ℝ := α * v + (1 - α)
    have hu_pos : 0 < u := by nlinarith
    have hlog1 : Real.log (v / u) ≤ v / u - 1 := Real.log_le_sub_one_of_pos (div_pos hv hu_pos)
    have hlog2 : Real.log (1 / u) ≤ 1 / u - 1 := Real.log_le_sub_one_of_pos (div_pos one_pos hu_pos)
    rw [Real.log_div hv.ne' hu_pos.ne'] at hlog1
    rw [Real.log_div one_ne_zero hu_pos.ne', Real.log_one, zero_sub] at hlog2
    have hm1 := mul_le_mul_of_nonneg_left hlog1 hα_pos.le
    have hm2 := mul_le_mul_of_nonneg_left hlog2 (by linarith : 0 ≤ 1 - α)
    have hsum_rhs : α * (v / u - 1) + (1 - α) * (1 / u - 1) = 0 := by
      field_simp [hu_pos.ne']
      dsimp only [u]
      ring
    have hconc : α * Real.log v ≤ Real.log u := by linarith
    have hvar_le : ouVar t v - 1 - Real.log (ouVar t v) ≤ α * (v - 1 - Real.log v) := by
      unfold ouVar
      change u - 1 - Real.log u ≤ α * (v - 1 - Real.log v)
      have hu_sub : u - 1 = α * (v - 1) := by dsimp only [u]; ring
      linarith
    have hmean_sq : ‖ouMean t μ‖ ^ 2 = α * ‖μ‖ ^ 2 := by
      unfold ouMean
      rw [norm_smul, Real.norm_eq_abs, abs_of_pos (Real.exp_pos _), mul_pow, sq, ← Real.exp_add]
      have hexp : -t + -t = -(2 * t) := by ring
      rw [hexp]
    unfold gaussKL
    rw [hmean_sq]
    have hd_nn : (0 : ℝ) ≤ (d : ℝ) := Nat.cast_nonneg d
    nlinarith
  refine ⟨hcontract, ?_⟩
  have hexp0 : Tendsto (fun t : ℝ => Real.exp (-(2 * t)) * gaussKL d μ v) atTop (nhds 0) := by
    have h1 : Tendsto (fun t : ℝ => Real.exp (-(2 * t))) atTop (nhds 0) :=
      Real.tendsto_exp_atBot.comp
        (tendsto_neg_atTop_atBot.comp (Tendsto.const_mul_atTop (by norm_num : (0 : ℝ) < 2) tendsto_id))
    simpa only [zero_mul] using h1.mul_const (gaussKL d μ v)
  have hge0 : ∀ᶠ t : ℝ in atTop, 0 ≤ gaussKL d (ouMean t μ) (ouVar t v) := by
    filter_upwards [eventually_ge_atTop (0 : ℝ)] with t ht
    have hv_t : 0 < ouVar t v := (ou_semigroup_and_stationary 0 t μ v).2.2.2.2 ht hv
    have hlog := Real.log_le_sub_one_of_pos hv_t
    unfold gaussKL
    have hd_nn : (0 : ℝ) ≤ (d : ℝ) := Nat.cast_nonneg d
    nlinarith [sq_nonneg ‖ouMean t μ‖]
  have hle : ∀ᶠ t : ℝ in atTop,
      gaussKL d (ouMean t μ) (ouVar t v) ≤ Real.exp (-(2 * t)) * gaussKL d μ v := by
    filter_upwards [eventually_ge_atTop (0 : ℝ)] with t ht
    exact hcontract t ht
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hexp0 hge0 hle

end VPSDEAndOUContraction

/-! ### Section 1.4: Discrete Flow-Matching / DDIM Euler Step Bi-Lipschitz Invertibility -/

section EulerODEInvertibility

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- One discrete Flow-Matching / DDIM probability-flow ODE Euler step: `x ↦ x + dt • v(x)`. -/
def eulerStep (v : E → E) (dt : ℝ) (x : E) : E :=
  x + dt • v x

/-- **Global Bi-Lipschitz Invertibility of a Single Flow-Matching / DDIM Euler Step:**
Whenever `v` is `L`-Lipschitz (`0 ≤ L`) on a complete space `E` and `|dt| * L < 1`, the Euler
step `x ↦ x + dt • v(x)` is globally bijective with exact bi-Lipschitz envelope
`(1 - |dt| L) ‖x - y‖ ≤ ‖eulerStep v dt x - eulerStep v dt y‖ ≤ (1 + |dt| L) ‖x - y‖`. -/
theorem eulerStep_bijective_and_bilipschitz [CompleteSpace E] {v : E → E} {dt L : ℝ}
    (hL0 : 0 ≤ L) (hstep : |dt| * L < 1)
    (hLip : ∀ x y : E, ‖v x - v y‖ ≤ L * ‖x - y‖) :
    Function.Bijective (eulerStep v dt) ∧
    ∀ x y : E, (1 - |dt| * L) * ‖x - y‖ ≤ ‖eulerStep v dt x - eulerStep v dt y‖ ∧
      ‖eulerStep v dt x - eulerStep v dt y‖ ≤ (1 + |dt| * L) * ‖x - y‖ := by
  have hLip_f : ∀ x y : E, ‖dt • v x - dt • v y‖ ≤ (|dt| * L) * ‖x - y‖ := by
    intro x y
    rw [← smul_sub, norm_smul, Real.norm_eq_abs, mul_assoc]
    exact mul_le_mul_of_nonneg_left (hLip x y) (abs_nonneg dt)
  have hM0 : 0 ≤ |dt| * L := mul_nonneg (abs_nonneg dt) hL0
  have heq : eulerStep v dt = resBlock (fun x => dt • v x) := rfl
  rw [heq]
  exact ⟨resBlock_bijective_of_complete hM0 hstep hLip_f,
    fun x y => resBlock_bilipschitz hLip_f x y⟩

/-- **Heterogeneous `K`-Step Flow-Matching / DDIM Sampling Bijectivity & Zero-Collision Quantized
Latent Separation:**
For any heterogeneous `K`-step ODE schedule `sched` satisfying `0 ≤ L_k` and `|dt_k| * L_k < 1`:
1. the full `K`-step sampling map is globally bijective with exact product bi-Lipschitz envelope
   `∏ (1 - |dt_k| L_k)` to `∏ (1 + |dt_k| L_k)`;
2. under any coordinatewise `Δ`-quantizer `q`, distinct latent codes separated by
   `Δ √d / ∏ (1 - |dt_k| L_k) < ‖z₁ - z₂‖` never collide after quantized ODE sampling. -/
theorem eulerFlow_heterogeneous_invertibility_and_quantized_separation {d : ℕ} {Δ : ℝ}
    (hΔ : 0 ≤ Δ)
    (sched : List ((EuclideanSpace ℝ (Fin d) → EuclideanSpace ℝ (Fin d)) × ℝ × ℝ))
    (hsched : ∀ s ∈ sched, 0 ≤ s.2.2 ∧ |s.2.1| * s.2.2 < 1 ∧
      ∀ x y, ‖s.1 x - s.1 y‖ ≤ s.2.2 * ‖x - y‖)
    {q : EuclideanSpace ℝ (Fin d) → EuclideanSpace ℝ (Fin d)} (hq : IsCoordQuantizer Δ q) :
    let blocks := sched.map fun s => ((fun x => s.2.1 • s.1 x), |s.2.1| * s.2.2)
    let flow := evalResStack (blocks.map Prod.fst)
    Function.Bijective flow ∧
    (∀ x y, prodLower (blocks.map Prod.snd) * ‖x - y‖ ≤ ‖flow x - flow y‖ ∧
      ‖flow x - flow y‖ ≤ prodUpper (blocks.map Prod.snd) * ‖x - y‖) ∧
    (∀ x y, Δ * Real.sqrt (d : ℝ) / prodLower (blocks.map Prod.snd) < ‖x - y‖ →
      q (flow x) ≠ q (flow y)) := by
  intro blocks flow
  have hblocks : ∀ p ∈ blocks, 0 ≤ p.2 ∧ p.2 < 1 ∧
      ∀ a b : EuclideanSpace ℝ (Fin d), ‖p.1 a - p.1 b‖ ≤ p.2 * ‖a - b‖ := by
    intro p hp
    rcases List.mem_map.mp hp with ⟨s, hs, rfl⟩
    obtain ⟨hL0, hlt, hLip⟩ := hsched s hs
    refine ⟨mul_nonneg (abs_nonneg _) hL0, hlt, fun a b => ?_⟩
    rw [← smul_sub, norm_smul, Real.norm_eq_abs, mul_assoc]
    exact mul_le_mul_of_nonneg_left (hLip a b) (abs_nonneg _)
  have hblocks_le : ∀ p ∈ blocks, 0 ≤ p.2 ∧ p.2 ≤ 1 ∧
      ∀ a b : EuclideanSpace ℝ (Fin d), ‖p.1 a - p.1 b‖ ≤ p.2 * ‖a - b‖ :=
    fun p hp => ⟨(hblocks p hp).1, (hblocks p hp).2.1.le, (hblocks p hp).2.2⟩
  exact ⟨evalResStack_heterogeneous_bijective blocks hblocks,
    fun x y => evalResStack_heterogeneous_bilipschitz blocks hblocks_le x y,
    fun _ _ hsep => quantized_resStack_zero_collision hΔ blocks hblocks hq hsep⟩

/-- **Uniform `K`-Step Euler Flow Bijectivity & Zero-Collision Quantized Separation:**
Specialization to `K` autonomous ODE steps `x ↦ x + dt • v(x)` with `|dt| * L < 1`:
`Δ √d / (1 - |dt| L)^K < ‖z₁ - z₂‖ → q ((eulerStep v dt)^[K] z₁) ≠ q ((eulerStep v dt)^[K] z₂)`. -/
theorem eulerFlow_uniform_Kstep_zero_collision {d : ℕ}
    {v : EuclideanSpace ℝ (Fin d) → EuclideanSpace ℝ (Fin d)} {dt L Δ : ℝ}
    (hΔ : 0 ≤ Δ) (hL0 : 0 ≤ L) (hstep : |dt| * L < 1)
    (hLip : ∀ x y, ‖v x - v y‖ ≤ L * ‖x - y‖)
    {q : EuclideanSpace ℝ (Fin d) → EuclideanSpace ℝ (Fin d)} (hq : IsCoordQuantizer Δ q)
    (K : ℕ) :
    Function.Bijective (eulerStep v dt) ∧
    ∀ x y, Δ * Real.sqrt (d : ℝ) / (1 - |dt| * L) ^ K < ‖x - y‖ →
      q ((eulerStep v dt)^[K] x) ≠ q ((eulerStep v dt)^[K] y) := by
  have hLip_f : ∀ x y, ‖dt • v x - dt • v y‖ ≤ (|dt| * L) * ‖x - y‖ := by
    intro x y
    rw [← smul_sub, norm_smul, Real.norm_eq_abs, mul_assoc]
    exact mul_le_mul_of_nonneg_left (hLip x y) (abs_nonneg dt)
  have hM0 : 0 ≤ |dt| * L := mul_nonneg (abs_nonneg dt) hL0
  have heq : eulerStep v dt = resBlock (fun x => dt • v x) := rfl
  rw [heq]
  exact ⟨resBlock_bijective_of_complete hM0 hstep hLip_f,
    fun _ _ hsep => quantized_resBlock_iterate_zero_collision K hΔ hM0 hstep hLip_f hq hsep⟩

end EulerODEInvertibility

/-! ## Part 2: Tweedie–Fisher Covariance, Sinkhorn Barycenter & Score-Euler Fold Wall -/

noncomputable section

/-! ### Section 2.1: Sinkhorn Quadratic Barycenter = Tweedie Softmax Posterior -/

section SinkhornTweedieBridge

/-- **Sinkhorn Quadratic Row-Normalization = Tweedie Bayes Posterior Weights:**
For any positive row scaling `u > 0`, positive prior `π > 0`, and `σ ≠ 0`, row-normalizing the
quadratic-cost entropic OT Gibbs plan `C_{ij} = ‖x_i - c_j‖² / 2` at temperature `ε = σ²` yields
`posteriorWeights c π σ (x i)` identically — completely independent of the row potential `u`. -/
theorem sinkhorn_quadratic_rowNormalize_eq_posteriorWeights
    {I E : Type*} [NormedAddCommGroup E] {K : ℕ} [NeZero K]
    (x : I → E) (c : Fin K → E) (u : I → ℝ) (π : Fin K → ℝ) {σ : ℝ}
    (hu : ∀ i, 0 < u i) (hπ : ∀ j, 0 < π j) (hσ : σ ≠ 0) (i : I) :
    rowNormalize (gibbsPlan (fun i' j => ‖x i' - c j‖ ^ 2 / 2) (σ ^ 2) u π) (fun _ => 1) i =
      posteriorWeights c π σ (x i) := by
  have hσ2 : σ ^ 2 ≠ 0 := pow_ne_zero 2 hσ
  funext j
  unfold rowNormalize rowSum gibbsPlan posteriorWeights softmaxVec gaussianMixtureLogit
  have hexp_eq : ∀ k : Fin K,
      Real.exp (-(‖x i - c k‖ ^ 2 / 2) / σ ^ 2) * π k =
        Real.exp (-(‖x i - c k‖ ^ 2 / (2 * σ ^ 2)) + Real.log (π k)) := by
    intro k
    rw [Real.exp_add, Real.exp_log (hπ k)]
    congr 2
    field_simp [hσ2]
  have hsum_eq :
      (∑ k : Fin K, u i * Real.exp (-(‖x i - c k‖ ^ 2 / 2) / σ ^ 2) * π k) =
        u i * ∑ k : Fin K, Real.exp (-(‖x i - c k‖ ^ 2 / (2 * σ ^ 2)) + Real.log (π k)) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [mul_assoc, hexp_eq k]
  have hZ_pos :
      0 < ∑ k : Fin K, Real.exp (-(‖x i - c k‖ ^ 2 / (2 * σ ^ 2)) + Real.log (π k)) :=
    Finset.sum_pos (fun k _ => Real.exp_pos _) Finset.univ_nonempty
  have hnum : u i * Real.exp (-(‖x i - c j‖ ^ 2 / 2) / σ ^ 2) * π j =
      u i * Real.exp (-(‖x i - c j‖ ^ 2 / (2 * σ ^ 2)) + Real.log (π j)) := by
    rw [mul_assoc, hexp_eq j]
  dsimp only
  rw [hsum_eq, hnum]
  field_simp [(hu i).ne', hZ_pos.ne']

/-- **Sinkhorn Quadratic Entropic Barycenter = Tweedie Posterior Mean:**
Averaging the support prototypes `c_j` against the row-normalized quadratic Gibbs plan equals
`posteriorMean c π σ (x i)` identically. -/
theorem sinkhorn_quadratic_barycenter_eq_posteriorMean
    {I E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] {K : ℕ} [NeZero K]
    (x : I → E) (c : Fin K → E) (u : I → ℝ) (π : Fin K → ℝ) {σ : ℝ}
    (hu : ∀ i, 0 < u i) (hπ : ∀ j, 0 < π j) (hσ : σ ≠ 0) (i : I) :
    ∑ j : Fin K,
      rowNormalize (gibbsPlan (fun i' j => ‖x i' - c j‖ ^ 2 / 2) (σ ^ 2) u π) (fun _ => 1) i j •
        c j =
      posteriorMean c π σ (x i) := by
  rw [sinkhorn_quadratic_rowNormalize_eq_posteriorWeights x c u π hu hπ hσ i]
  rfl

end SinkhornTweedieBridge

/-! ### Section 2.2: Tweedie–Fisher Directional Derivative, Comonotonicity & Lipschitz Laws -/

section TweedieFisherCalculus

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- **Ray-Linearization of Tweedie Softmax Posterior Weights:**
Along any ray `x + t • v`, the quadratic `‖x + t v‖²` term in `gaussianMixtureLogit` is
prototype-independent and cancels via `softmaxVec_shift`, leaving an exact linear logit path
with slope `(1 / σ²) * ⟨v, c_i⟩`. -/
theorem posteriorWeights_add_smul_eq_softmax_linear {K : ℕ} (c : Fin K → E) (π : Fin K → ℝ)
    {σ : ℝ} (hσ : σ ≠ 0) (x v : E) (t : ℝ) :
    posteriorWeights c π σ (x + t • v) =
      softmaxVec (fun i : Fin K =>
        gaussianMixtureLogit c π σ x i + t * ((1 / σ ^ 2) * inner ℝ v (c i))) := by
  have hσ2 : σ ^ 2 ≠ 0 := pow_ne_zero 2 hσ
  unfold posteriorWeights
  let shift : ℝ := (2 * t * inner ℝ x v + t ^ 2 * ‖v‖ ^ 2) / (2 * σ ^ 2)
  have hlogit :
      (fun i : Fin K => gaussianMixtureLogit c π σ x i + t * ((1 / σ ^ 2) * inner ℝ v (c i))) =
        (fun i : Fin K => gaussianMixtureLogit c π σ (x + t • v) i + shift) := by
    funext i
    unfold gaussianMixtureLogit
    have hsplit : (x + t • v) - c i = (x - c i) + t • v := by abel
    rw [hsplit, norm_add_sq_real, real_inner_smul_right, inner_sub_left, norm_smul,
      Real.norm_eq_abs, mul_pow, sq_abs, real_inner_comm (c i) v]
    dsimp only [shift]
    field_simp [hσ2]
    ring
  rw [hlogit, softmaxVec_shift]

private lemma softmaxJacobian_const_mul {ι : Type*} [Fintype ι] (p v : ι → ℝ) (α : ℝ) (i : ι) :
    softmaxJacobian p (fun j => α * v j) i = α * softmaxJacobian p v i := by
  have h : (fun j => α * v j) = α • v := rfl
  rw [h, map_smul, Pi.smul_apply, smul_eq_mul]

/-- Directional derivative of `t ↦ ⟨u, posteriorMean c π σ (x + t • v)⟩` at any point `t₀ : ℝ`. -/
theorem tweedie_posteriorMean_hasDerivAt_fisher_at {K : ℕ} [NeZero K]
    (c : Fin K → E) (π : Fin K → ℝ) {σ : ℝ} (hσ : 0 < σ) (x u v : E) (t₀ : ℝ) :
    HasDerivAt (fun t : ℝ => inner ℝ u (posteriorMean c π σ (x + t • v)))
      ((1 / σ ^ 2) * fisherBilinear (posteriorWeights c π σ (x + t₀ • v))
        (fun i => inner ℝ u (c i)) (fun i => inner ℝ v (c i))) t₀ := by
  let z : Fin K → ℝ := gaussianMixtureLogit c π σ x
  let d : Fin K → ℝ := fun i => (1 / σ ^ 2) * inner ℝ v (c i)
  have hfun : (fun t : ℝ => inner ℝ u (posteriorMean c π σ (x + t • v))) =
      fun t : ℝ => ∑ i : Fin K, inner ℝ u (c i) * softmaxVec (fun j => z j + t * d j) i := by
    funext t
    unfold posteriorMean
    rw [inner_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [real_inner_smul_right, posteriorWeights_add_smul_eq_softmax_linear c π hσ.ne' x v t,
      mul_comm]
  rw [hfun]
  have hderiv :
      HasDerivAt (fun t : ℝ => ∑ i : Fin K, inner ℝ u (c i) * softmaxVec (fun j => z j + t * d j) i)
        (∑ i : Fin K, inner ℝ u (c i) *
          softmaxJacobian (softmaxVec (fun j => z j + t₀ * d j)) d i) t₀ :=
    HasDerivAt.fun_sum fun i _ =>
      (hasDerivAt_softmaxVec_path z d i t₀).const_mul (inner ℝ u (c i))
  refine hderiv.congr_deriv ?_
  have hw_eq : softmaxVec (fun j => z j + t₀ * d j) = posteriorWeights c π σ (x + t₀ • v) :=
    (posteriorWeights_add_smul_eq_softmax_linear c π hσ.ne' x v t₀).symm
  rw [hw_eq]
  have hsum1 : ∑ i : Fin K, posteriorWeights c π σ (x + t₀ • v) i = 1 :=
    (softmaxVec_isProbVec _).2
  calc
    ∑ i : Fin K, inner ℝ u (c i) *
        softmaxJacobian (posteriorWeights c π σ (x + t₀ • v)) d i
        = ∑ i : Fin K, inner ℝ u (c i) *
            ((1 / σ ^ 2) * softmaxJacobian (posteriorWeights c π σ (x + t₀ • v))
              (fun j => inner ℝ v (c j)) i) := by
          refine Finset.sum_congr rfl fun i _ => ?_
          rw [softmaxJacobian_const_mul]
    _ = (1 / σ ^ 2) * ∑ i : Fin K, inner ℝ u (c i) *
          softmaxJacobian (posteriorWeights c π σ (x + t₀ • v))
            (fun j => inner ℝ v (c j)) i := by
          rw [Finset.mul_sum]
          refine Finset.sum_congr rfl fun i _ => by ring
    _ = (1 / σ ^ 2) * fisherBilinear (posteriorWeights c π σ (x + t₀ • v))
          (fun i => inner ℝ u (c i)) (fun i => inner ℝ v (c i)) := by
          rw [(fisherBilinear_eq_softmaxJacobian hsum1
            (fun i => inner ℝ u (c i)) (fun i => inner ℝ v (c i))).1]

/-- **Exact Tweedie–Fisher Directional Derivative Identity:**
`d/dt|_{t=0} ⟨u, posteriorMean c π σ (x + t • v)⟩ = (1/σ²) * fisherBilinear w(x) ⟨u, c⟩ ⟨v, c⟩`. -/
theorem tweedie_posteriorMean_hasDerivAt_fisher {K : ℕ} [NeZero K]
    (c : Fin K → E) (π : Fin K → ℝ) {σ : ℝ} (hσ : 0 < σ) (x u v : E) :
    HasDerivAt (fun t : ℝ => inner ℝ u (posteriorMean c π σ (x + t • v)))
      ((1 / σ ^ 2) * fisherBilinear (posteriorWeights c π σ x)
        (fun i => inner ℝ u (c i)) (fun i => inner ℝ v (c i))) 0 := by
  simpa only [zero_smul, add_zero] using tweedie_posteriorMean_hasDerivAt_fisher_at c π hσ x u v 0

private lemma fisherQuadForm_inner_le_popoviciu {K : ℕ} [NeZero K]
    {p : Fin K → ℝ} (hp : IsProbVec p) (c : Fin K → E) {Δ_c : ℝ}
    (hdiam : ∀ i j : Fin K, ‖c i - c j‖ ≤ Δ_c) (v : E) :
    fisherQuadForm p (fun i => inner ℝ v (c i)) ≤ (Δ_c ^ 2 / 4) * ‖v‖ ^ 2 := by
  obtain ⟨i_min, _, hi_min⟩ :=
    Finset.exists_min_image Finset.univ (fun i : Fin K => inner ℝ v (c i)) Finset.univ_nonempty
  obtain ⟨i_max, _, hi_max⟩ :=
    Finset.exists_max_image Finset.univ (fun i : Fin K => inner ℝ v (c i)) Finset.univ_nonempty
  have hpop := fisherQuadForm_popoviciu_le hp (fun i => inner ℝ v (c i))
    (m := inner ℝ v (c i_min)) (M := inner ℝ v (c i_max))
    (fun i => hi_min i (Finset.mem_univ i))
    (fun i => hi_max i (Finset.mem_univ i))
  have hspan_nn : 0 ≤ inner ℝ v (c i_max) - inner ℝ v (c i_min) :=
    sub_nonneg.mpr (hi_min i_max (Finset.mem_univ i_max))
  have hspan_le : inner ℝ v (c i_max) - inner ℝ v (c i_min) ≤ Δ_c * ‖v‖ := by
    rw [← inner_sub_right]
    calc
      inner ℝ v (c i_max - c i_min) ≤ ‖v‖ * ‖c i_max - c i_min‖ := real_inner_le_norm _ _
      _ ≤ ‖v‖ * Δ_c := mul_le_mul_of_nonneg_left (hdiam i_max i_min) (norm_nonneg v)
      _ = Δ_c * ‖v‖ := mul_comm _ _
  have hsq_le : (inner ℝ v (c i_max) - inner ℝ v (c i_min)) ^ 2 ≤ (Δ_c * ‖v‖) ^ 2 :=
    pow_le_pow_left₀ hspan_nn hspan_le 2
  calc
    fisherQuadForm p (fun i => inner ℝ v (c i))
        ≤ (1 / 4 : ℝ) * (inner ℝ v (c i_max) - inner ℝ v (c i_min)) ^ 2 := hpop
    _ ≤ (1 / 4 : ℝ) * (Δ_c * ‖v‖) ^ 2 := by linarith
    _ = (Δ_c ^ 2 / 4) * ‖v‖ ^ 2 := by ring

private lemma fisherBilinear_sq_le_quad {ι : Type*} [Fintype ι]
    {p : ι → ℝ} (hp : IsProbVec p) (a b : ι → ℝ) :
    (fisherBilinear p a b) ^ 2 ≤ fisherQuadForm p a * fisherQuadForm p b := by
  have hrew : fisherBilinear p a b =
      ∑ i : ι, (Real.sqrt (p i) * softmaxScore p a i) *
        (Real.sqrt (p i) * softmaxScore p b i) := by
    unfold fisherBilinear
    refine Finset.sum_congr rfl fun i _ => ?_
    have hsq : Real.sqrt (p i) * Real.sqrt (p i) = p i := Real.mul_self_sqrt (hp.1 i)
    calc
      p i * softmaxScore p a i * softmaxScore p b i
          = (Real.sqrt (p i) * Real.sqrt (p i)) * softmaxScore p a i * softmaxScore p b i := by
            rw [hsq]
      _ = (Real.sqrt (p i) * softmaxScore p a i) * (Real.sqrt (p i) * softmaxScore p b i) := by
            ring
  have hqa : ∑ i : ι, (Real.sqrt (p i) * softmaxScore p a i) ^ 2 = fisherQuadForm p a := by
    unfold fisherQuadForm
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [mul_pow, Real.sq_sqrt (hp.1 i)]
  have hqb : ∑ i : ι, (Real.sqrt (p i) * softmaxScore p b i) ^ 2 = fisherQuadForm p b := by
    unfold fisherQuadForm
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [mul_pow, Real.sq_sqrt (hp.1 i)]
  rw [hrew, ← hqa, ← hqb]
  exact Finset.sum_mul_sq_le_sq_mul_sq Finset.univ _ _

private lemma fisherBilinear_inner_le_popoviciu {K : ℕ} [NeZero K]
    {p : Fin K → ℝ} (hp : IsProbVec p) (c : Fin K → E) {Δ_c : ℝ}
    (hdiam : ∀ i j : Fin K, ‖c i - c j‖ ≤ Δ_c) (u v : E) :
    fisherBilinear p (fun i => inner ℝ u (c i)) (fun i => inner ℝ v (c i)) ≤
      (Δ_c ^ 2 / 4) * ‖u‖ * ‖v‖ := by
  have hcs := fisherBilinear_sq_le_quad hp (fun i => inner ℝ u (c i)) (fun i => inner ℝ v (c i))
  have hqu := fisherQuadForm_inner_le_popoviciu hp c hdiam u
  have hqv := fisherQuadForm_inner_le_popoviciu hp c hdiam v
  have hqv_nn : 0 ≤ fisherQuadForm p (fun i => inner ℝ v (c i)) := fisherQuadForm_psd hp _
  have hrhs_nn : 0 ≤ (Δ_c ^ 2 / 4) * ‖u‖ * ‖v‖ := by positivity
  have hprod : fisherQuadForm p (fun i => inner ℝ u (c i)) *
      fisherQuadForm p (fun i => inner ℝ v (c i)) ≤
      ((Δ_c ^ 2 / 4) * ‖u‖ * ‖v‖) ^ 2 := by
    calc
      fisherQuadForm p (fun i => inner ℝ u (c i)) *
          fisherQuadForm p (fun i => inner ℝ v (c i))
          ≤ ((Δ_c ^ 2 / 4) * ‖u‖ ^ 2) * ((Δ_c ^ 2 / 4) * ‖v‖ ^ 2) :=
            mul_le_mul hqu hqv hqv_nn (by positivity)
      _ = ((Δ_c ^ 2 / 4) * ‖u‖ * ‖v‖) ^ 2 := by ring
  have hsq : (fisherBilinear p (fun i => inner ℝ u (c i)) (fun i => inner ℝ v (c i))) ^ 2 ≤
      ((Δ_c ^ 2 / 4) * ‖u‖ * ‖v‖) ^ 2 := hcs.trans hprod
  nlinarith [sq_nonneg ((Δ_c ^ 2 / 4) * ‖u‖ * ‖v‖ -
    fisherBilinear p (fun i => inner ℝ u (c i)) (fun i => inner ℝ v (c i)))]

/-- **Global Monotonicity of Tweedie's Posterior Mean Denoiser:**
For every `x, y : E` and `σ > 0`, `0 ≤ ⟨x - y, posteriorMean c π σ x - posteriorMean c π σ y⟩`. -/
theorem tweedie_posteriorMean_monotone {K : ℕ} [NeZero K]
    (c : Fin K → E) (π : Fin K → ℝ) {σ : ℝ} (hσ : 0 < σ) (x y : E) :
    0 ≤ inner ℝ (x - y) (posteriorMean c π σ x - posteriorMean c π σ y) := by
  let v : E := x - y
  let f : ℝ → ℝ := fun t => inner ℝ v (posteriorMean c π σ (y + t • v))
  let f' : ℝ → ℝ := fun t =>
    (1 / σ ^ 2) * fisherBilinear (posteriorWeights c π σ (y + t • v))
      (fun i => inner ℝ v (c i)) (fun i => inner ℝ v (c i))
  have hderiv : ∀ t : ℝ, HasDerivAt f (f' t) t := fun t =>
    tweedie_posteriorMean_hasDerivAt_fisher_at c π hσ y v v t
  obtain ⟨ξ, _, hξ⟩ := exists_hasDerivAt_eq_slope f f' zero_lt_one
    (fun t _ => (hderiv t).continuousAt.continuousWithinAt)
    (fun t _ => hderiv t)
  have hgap : f 1 - f 0 = inner ℝ (x - y) (posteriorMean c π σ x - posteriorMean c π σ y) := by
    dsimp only [f, v]
    rw [one_smul, zero_smul, add_zero, add_sub_cancel, ← inner_sub_right]
  have hslope : inner ℝ (x - y) (posteriorMean c π σ x - posteriorMean c π σ y) = f' ξ := by
    simpa [hgap] using hξ.symm
  rw [hslope]
  have hquad : fisherBilinear (posteriorWeights c π σ (y + ξ • v))
      (fun i => inner ℝ v (c i)) (fun i => inner ℝ v (c i)) =
      fisherQuadForm (posteriorWeights c π σ (y + ξ • v)) (fun i => inner ℝ v (c i)) := by
    unfold fisherBilinear fisherQuadForm
    refine Finset.sum_congr rfl fun i _ => by ring
  dsimp only [f']
  rw [hquad]
  exact mul_nonneg (div_nonneg zero_le_one (sq_nonneg σ))
    (fisherQuadForm_psd (softmaxVec_isProbVec _) _)

/-- **Popoviciu Comonotonicity Upper Bound for Tweedie's Posterior Mean Denoiser:**
Whenever all mixture prototypes lie within diameter `Δ_c` (`‖c_i - c_j‖ ≤ Δ_c`),
`⟨x - y, posteriorMean c π σ x - posteriorMean c π σ y⟩ ≤ (Δ_c² / (4 σ²)) * ‖x - y‖²`. -/
theorem tweedie_posteriorMean_comonotone_upper {K : ℕ} [NeZero K]
    (c : Fin K → E) (π : Fin K → ℝ) {σ Δ_c : ℝ} (hσ : 0 < σ) (_hΔ0 : 0 ≤ Δ_c)
    (hdiam : ∀ i j : Fin K, ‖c i - c j‖ ≤ Δ_c) (x y : E) :
    inner ℝ (x - y) (posteriorMean c π σ x - posteriorMean c π σ y) ≤
      (Δ_c ^ 2 / (4 * σ ^ 2)) * ‖x - y‖ ^ 2 := by
  let v : E := x - y
  let f : ℝ → ℝ := fun t => inner ℝ v (posteriorMean c π σ (y + t • v))
  let f' : ℝ → ℝ := fun t =>
    (1 / σ ^ 2) * fisherBilinear (posteriorWeights c π σ (y + t • v))
      (fun i => inner ℝ v (c i)) (fun i => inner ℝ v (c i))
  have hderiv : ∀ t : ℝ, HasDerivAt f (f' t) t := fun t =>
    tweedie_posteriorMean_hasDerivAt_fisher_at c π hσ y v v t
  obtain ⟨ξ, _, hξ⟩ := exists_hasDerivAt_eq_slope f f' zero_lt_one
    (fun t _ => (hderiv t).continuousAt.continuousWithinAt)
    (fun t _ => hderiv t)
  have hgap : f 1 - f 0 = inner ℝ (x - y) (posteriorMean c π σ x - posteriorMean c π σ y) := by
    dsimp only [f, v]
    rw [one_smul, zero_smul, add_zero, add_sub_cancel, ← inner_sub_right]
  have hslope : inner ℝ (x - y) (posteriorMean c π σ x - posteriorMean c π σ y) = f' ξ := by
    simpa [hgap] using hξ.symm
  rw [hslope]
  have hquad : fisherBilinear (posteriorWeights c π σ (y + ξ • v))
      (fun i => inner ℝ v (c i)) (fun i => inner ℝ v (c i)) =
      fisherQuadForm (posteriorWeights c π σ (y + ξ • v)) (fun i => inner ℝ v (c i)) := by
    unfold fisherBilinear fisherQuadForm
    refine Finset.sum_congr rfl fun i _ => by ring
  dsimp only [f']
  rw [hquad]
  have hpop := fisherQuadForm_inner_le_popoviciu
    (softmaxVec_isProbVec (gaussianMixtureLogit c π σ (y + ξ • v))) c hdiam v
  have hmul := mul_le_mul_of_nonneg_left hpop (div_nonneg zero_le_one (sq_nonneg σ))
  calc
    (1 / σ ^ 2) * fisherQuadForm (posteriorWeights c π σ (y + ξ • v)) (fun i => inner ℝ v (c i))
        ≤ (1 / σ ^ 2) * ((Δ_c ^ 2 / 4) * ‖v‖ ^ 2) := hmul
    _ = (Δ_c ^ 2 / (4 * σ ^ 2)) * ‖x - y‖ ^ 2 := by dsimp only [v]; ring

/-- **Global Lipschitz Ceiling for Tweedie's Posterior Mean Denoiser:**
`‖posteriorMean c π σ x - posteriorMean c π σ y‖ ≤ (Δ_c² / (4 σ²)) * ‖x - y‖`. -/
theorem tweedie_posteriorMean_lipschitz {K : ℕ} [NeZero K]
    (c : Fin K → E) (π : Fin K → ℝ) {σ Δ_c : ℝ} (hσ : 0 < σ) (hΔ0 : 0 ≤ Δ_c)
    (hdiam : ∀ i j : Fin K, ‖c i - c j‖ ≤ Δ_c) (x y : E) :
    ‖posteriorMean c π σ x - posteriorMean c π σ y‖ ≤ (Δ_c ^ 2 / (4 * σ ^ 2)) * ‖x - y‖ := by
  let u : E := posteriorMean c π σ x - posteriorMean c π σ y
  let v : E := x - y
  by_cases hu : u = 0
  · change ‖u‖ ≤ (Δ_c ^ 2 / (4 * σ ^ 2)) * ‖v‖
    rw [hu, norm_zero]
    positivity
  · have hu_pos : 0 < ‖u‖ := norm_pos_iff.mpr hu
    let f : ℝ → ℝ := fun t => inner ℝ u (posteriorMean c π σ (y + t • v))
    let f' : ℝ → ℝ := fun t =>
      (1 / σ ^ 2) * fisherBilinear (posteriorWeights c π σ (y + t • v))
        (fun i => inner ℝ u (c i)) (fun i => inner ℝ v (c i))
    have hderiv : ∀ t : ℝ, HasDerivAt f (f' t) t := fun t =>
      tweedie_posteriorMean_hasDerivAt_fisher_at c π hσ y u v t
    obtain ⟨ξ, _, hξ⟩ := exists_hasDerivAt_eq_slope f f' zero_lt_one
      (fun t _ => (hderiv t).continuousAt.continuousWithinAt)
      (fun t _ => hderiv t)
    have hgap : f 1 - f 0 = ‖u‖ ^ 2 := by
      dsimp only [f, v]
      rw [one_smul, zero_smul, add_zero, add_sub_cancel, ← inner_sub_right]
      exact real_inner_self_eq_norm_sq u
    have hslope : ‖u‖ ^ 2 = f' ξ := by simpa [hgap] using hξ.symm
    have _ := hΔ0
    have hfb := fisherBilinear_inner_le_popoviciu
      (softmaxVec_isProbVec (gaussianMixtureLogit c π σ (y + ξ • v))) c hdiam u v
    have hle_sq : ‖u‖ ^ 2 ≤ ((Δ_c ^ 2 / (4 * σ ^ 2)) * ‖v‖) * ‖u‖ := by
      rw [hslope]
      dsimp only [f']
      have hmul := mul_le_mul_of_nonneg_left hfb (div_nonneg zero_le_one (sq_nonneg σ))
      calc
        (1 / σ ^ 2) * fisherBilinear (posteriorWeights c π σ (y + ξ • v))
            (fun i => inner ℝ u (c i)) (fun i => inner ℝ v (c i))
            ≤ (1 / σ ^ 2) * ((Δ_c ^ 2 / 4) * ‖u‖ * ‖v‖) := hmul
        _ = ((Δ_c ^ 2 / (4 * σ ^ 2)) * ‖v‖) * ‖u‖ := by ring
    change ‖u‖ ≤ (Δ_c ^ 2 / (4 * σ ^ 2)) * ‖v‖
    nlinarith

/-- **Exact Sharp Lipschitz Law for the Marginal Gaussian-Mixture Score:**
`‖mixtureScore c π σ x - mixtureScore c π σ y‖ ≤ (max 1 (Δ_c² / (4 σ²) - 1) / σ²) * ‖x - y‖`. -/
theorem tweedie_mixtureScore_lipschitz {K : ℕ} [NeZero K]
    (c : Fin K → E) (π : Fin K → ℝ) {σ Δ_c : ℝ} (hσ : 0 < σ) (_hΔ0 : 0 ≤ Δ_c)
    (hdiam : ∀ i j : Fin K, ‖c i - c j‖ ≤ Δ_c) (x y : E) :
    ‖mixtureScore c π σ x - mixtureScore c π σ y‖ ≤
      (max 1 (Δ_c ^ 2 / (4 * σ ^ 2) - 1) / σ ^ 2) * ‖x - y‖ := by
  let u : E := mixtureScore c π σ x - mixtureScore c π σ y
  let v : E := x - y
  let C : ℝ := max 1 (Δ_c ^ 2 / (4 * σ ^ 2) - 1)
  have hC1 : 1 ≤ C := le_max_left _ _
  have hC_hi : Δ_c ^ 2 / (4 * σ ^ 2) - 1 ≤ C := le_max_right _ _
  have hC0 : 0 ≤ C := by linarith
  by_cases hu : u = 0
  · change ‖u‖ ≤ (C / σ ^ 2) * ‖v‖
    rw [hu, norm_zero]
    positivity
  · by_cases hv : v = 0
    · have hxy : x = y := sub_eq_zero.mp hv
      subst hxy
      simp [u] at hu
    · have hu_pos : 0 < ‖u‖ := norm_pos_iff.mpr hu
      have hv_pos : 0 < ‖v‖ := norm_pos_iff.mpr hv
      let g : ℝ → ℝ := fun t => inner ℝ u (mixtureScore c π σ (y + t • v))
      let g' : ℝ → ℝ := fun t =>
        (1 / σ ^ 2) *
          ((1 / σ ^ 2) * fisherBilinear (posteriorWeights c π σ (y + t • v))
            (fun i => inner ℝ u (c i)) (fun i => inner ℝ v (c i)) - inner ℝ u v)
      have hderiv : ∀ t : ℝ, HasDerivAt g (g' t) t := by
        intro t
        have hfun : g = fun s : ℝ =>
            (1 / σ ^ 2) *
              (inner ℝ u (posteriorMean c π σ (y + s • v)) - (inner ℝ u y + s * inner ℝ u v)) := by
          funext s
          dsimp only [g]
          unfold mixtureScore
          rw [real_inner_smul_right, inner_sub_right, inner_add_right, real_inner_smul_right]
        rw [hfun]
        have hd1 := tweedie_posteriorMean_hasDerivAt_fisher_at c π hσ y u v t
        have hd2 : HasDerivAt (fun s : ℝ => inner ℝ u y + s * inner ℝ u v) (inner ℝ u v) t := by
          simpa only [one_mul] using ((hasDerivAt_id' t).mul_const (inner ℝ u v)).const_add (inner ℝ u y)
        exact (hd1.sub hd2).const_mul (1 / σ ^ 2)
      obtain ⟨ξ, _, hξ⟩ := exists_hasDerivAt_eq_slope g g' zero_lt_one
        (fun t _ => (hderiv t).continuousAt.continuousWithinAt)
        (fun t _ => hderiv t)
      have hgap : g 1 - g 0 = ‖u‖ ^ 2 := by
        dsimp only [g, v]
        rw [one_smul, zero_smul, add_zero, add_sub_cancel, ← inner_sub_right]
        exact real_inner_self_eq_norm_sq u
      have hslope : ‖u‖ ^ 2 = g' ξ := by simpa [hgap] using hξ.symm
      set p := posteriorWeights c π σ (y + ξ • v)
      have hp : IsProbVec p := softmaxVec_isProbVec _
      let B : E → E → ℝ := fun a b =>
        (1 / σ ^ 2) * fisherBilinear p (fun i => inner ℝ a (c i)) (fun i => inner ℝ b (c i)) -
          inner ℝ a b
      have hB_diag : ∀ z : E, |B z z| ≤ C * ‖z‖ ^ 2 := by
        intro z
        have hquad : fisherBilinear p (fun i => inner ℝ z (c i)) (fun i => inner ℝ z (c i)) =
            fisherQuadForm p (fun i => inner ℝ z (c i)) := by
          unfold fisherBilinear fisherQuadForm
          refine Finset.sum_congr rfl fun i _ => by ring
        have hq_nn : 0 ≤ fisherQuadForm p (fun i => inner ℝ z (c i)) := fisherQuadForm_psd hp _
        have hq_hi := fisherQuadForm_inner_le_popoviciu hp c hdiam z
        have hscaled_nn : 0 ≤ (1 / σ ^ 2) * fisherQuadForm p (fun i => inner ℝ z (c i)) :=
          mul_nonneg (div_nonneg zero_le_one (sq_nonneg σ)) hq_nn
        have hscaled_hi : (1 / σ ^ 2) * fisherQuadForm p (fun i => inner ℝ z (c i)) ≤
            (Δ_c ^ 2 / (4 * σ ^ 2)) * ‖z‖ ^ 2 := by
          calc
            (1 / σ ^ 2) * fisherQuadForm p (fun i => inner ℝ z (c i))
                ≤ (1 / σ ^ 2) * ((Δ_c ^ 2 / 4) * ‖z‖ ^ 2) :=
                  mul_le_mul_of_nonneg_left hq_hi (div_nonneg zero_le_one (sq_nonneg σ))
            _ = (Δ_c ^ 2 / (4 * σ ^ 2)) * ‖z‖ ^ 2 := by ring
        have hBz : B z z = (1 / σ ^ 2) * fisherQuadForm p (fun i => inner ℝ z (c i)) - ‖z‖ ^ 2 := by
          dsimp only [B]
          rw [hquad, real_inner_self_eq_norm_sq]
        rw [hBz, abs_le]
        constructor
        · nlinarith [sq_nonneg ‖z‖]
        · nlinarith [sq_nonneg ‖z‖]
      let u' : E := ‖u‖⁻¹ • u
      let v' : E := ‖v‖⁻¹ • v
      have hu'_norm : ‖u'‖ = 1 := by
        dsimp only [u']
        rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hu_pos), inv_mul_cancel₀ hu_pos.ne']
      have hv'_norm : ‖v'‖ = 1 := by
        dsimp only [v']
        rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hv_pos), inv_mul_cancel₀ hv_pos.ne']
      have hpol : B u' v' = (B (u' + v') (u' + v') - B (u' - v') (u' - v')) / 4 := by
        have hfb_pol :
            fisherBilinear p (fun i => inner ℝ (u' + v') (c i)) (fun i => inner ℝ (u' + v') (c i)) -
              fisherBilinear p (fun i => inner ℝ (u' - v') (c i)) (fun i => inner ℝ (u' - v') (c i)) =
            4 * fisherBilinear p (fun i => inner ℝ u' (c i)) (fun i => inner ℝ v' (c i)) := by
          unfold fisherBilinear softmaxScore mean
          rw [← Finset.sum_sub_distrib, Finset.mul_sum]
          refine Finset.sum_congr rfl fun i _ => ?_
          have hadd : ∀ j : Fin K, inner ℝ (u' + v') (c j) = inner ℝ u' (c j) + inner ℝ v' (c j) :=
            fun j => inner_add_left _ _ _
          have hsub : ∀ j : Fin K, inner ℝ (u' - v') (c j) = inner ℝ u' (c j) - inner ℝ v' (c j) :=
            fun j => inner_sub_left _ _ _
          simp_rw [hadd, hsub, mul_add, mul_sub, Finset.sum_add_distrib, Finset.sum_sub_distrib]
          ring
        have hinner_pol : inner ℝ (u' + v') (u' + v') - inner ℝ (u' - v') (u' - v') =
            4 * inner ℝ u' v' := by
          rw [real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq,
            norm_add_sq_real, norm_sub_sq_real]
          ring
        dsimp only [B]
        linear_combination (-(1 / (4 * σ ^ 2))) * hfb_pol + (1 / 4 : ℝ) * hinner_pol
      have hBu'v' : B u' v' ≤ C := by
        have h1 := (abs_le.mp (hB_diag (u' + v'))).2
        have h2 := (abs_le.mp (hB_diag (u' - v'))).1
        have hpar : ‖u' + v'‖ ^ 2 + ‖u' - v'‖ ^ 2 = 4 := by
          rw [norm_add_sq_real, norm_sub_sq_real, hu'_norm, hv'_norm]
          ring
        rw [hpol]
        nlinarith [h1, h2, hpar]
      have hBuv_scale : B u v = (‖u‖ * ‖v‖) * B u' v' := by
        have hfb_scale :
            fisherBilinear p (fun i => inner ℝ u' (c i)) (fun i => inner ℝ v' (c i)) =
              (‖u‖⁻¹ * ‖v‖⁻¹) *
                fisherBilinear p (fun i => inner ℝ u (c i)) (fun i => inner ℝ v (c i)) := by
          unfold fisherBilinear softmaxScore mean
          rw [Finset.mul_sum]
          refine Finset.sum_congr rfl fun i _ => ?_
          have hsu : ∀ j : Fin K, inner ℝ u' (c j) = ‖u‖⁻¹ * inner ℝ u (c j) :=
            fun j => real_inner_smul_left _ _ _
          have hsv : ∀ j : Fin K, inner ℝ v' (c j) = ‖v‖⁻¹ * inner ℝ v (c j) :=
            fun j => real_inner_smul_left _ _ _
          simp_rw [hsu, hsv]
          have hm1 : ∑ j : Fin K, p j * (‖u‖⁻¹ * inner ℝ u (c j)) =
              ‖u‖⁻¹ * ∑ j : Fin K, p j * inner ℝ u (c j) := by
            rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun j _ => by ring
          have hm2 : ∑ j : Fin K, p j * (‖v‖⁻¹ * inner ℝ v (c j)) =
              ‖v‖⁻¹ * ∑ j : Fin K, p j * inner ℝ v (c j) := by
            rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun j _ => by ring
          rw [hm1, hm2]
          ring
        have hinner_scale : inner ℝ u' v' = (‖u‖⁻¹ * ‖v‖⁻¹) * inner ℝ u v := by
          dsimp only [u', v']
          rw [real_inner_smul_left, real_inner_smul_right]
          ring
        dsimp only [B]
        rw [hfb_scale, hinner_scale]
        field_simp [hu_pos.ne', hv_pos.ne']
      have hBuv_le : B u v ≤ C * ‖u‖ * ‖v‖ := by
        rw [hBuv_scale]
        have hmul := mul_le_mul_of_nonneg_left hBu'v' (mul_nonneg hu_pos.le hv_pos.le)
        linarith
      have hle_sq : ‖u‖ ^ 2 ≤ ((C / σ ^ 2) * ‖v‖) * ‖u‖ := by
        rw [hslope]
        change (1 / σ ^ 2) * B u v ≤ ((C / σ ^ 2) * ‖v‖) * ‖u‖
        have hmul := mul_le_mul_of_nonneg_left hBuv_le (div_nonneg zero_le_one (sq_nonneg σ))
        calc
          (1 / σ ^ 2) * B u v ≤ (1 / σ ^ 2) * (C * ‖u‖ * ‖v‖) := hmul
          _ = ((C / σ ^ 2) * ‖v‖) * ‖u‖ := by ring
      change ‖u‖ ≤ (C / σ ^ 2) * ‖v‖
      nlinarith

end TweedieFisherCalculus

/-! ### Section 2.3: Strongly Monotone Richardson Contraction & Score-Euler Bijectivity Laws -/

section ScoreEulerBijectivity

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- **Lower Bi-Lipschitz Expansion of Strongly Monotone Maps:**
Any `m`-strongly monotone map `F : E → E` (`m * ‖x - y‖² ≤ ⟨x - y, F x - F y⟩`) satisfies
`m * ‖x - y‖ ≤ ‖F x - F y‖` globally. -/
theorem stronglyMonotone_lipschitz_lower_bound {F : E → E} {m : ℝ}
    (hmono : ∀ x y : E, m * ‖x - y‖ ^ 2 ≤ inner ℝ (x - y) (F x - F y)) (x y : E) :
    m * ‖x - y‖ ≤ ‖F x - F y‖ := by
  by_cases hxy : x = y
  · subst hxy
    simp
  · have hpos : 0 < ‖x - y‖ := norm_pos_iff.mpr (sub_ne_zero.mpr hxy)
    have h1 := hmono x y
    have h2 : inner ℝ (x - y) (F x - F y) ≤ ‖x - y‖ * ‖F x - F y‖ := real_inner_le_norm _ _
    nlinarith

/-- **Zarantonello / Richardson Contraction Bijectivity on Arbitrary Hilbert Spaces:**
Every `m`-strongly monotone, `M`-Lipschitz operator `F : E → E` (`0 < m ≤ M`) on a complete real
inner-product space `[CompleteSpace E]` is globally bijective via the damped Richardson contraction
`T_γ(x) = x - (m / M²) • (F x - y)` with modulus `√(1 - m² / M²) < 1`. -/
theorem stronglyMonotone_lipschitz_bijective [CompleteSpace E] {F : E → E} {m M : ℝ}
    (hm : 0 < m) (hmM : m ≤ M)
    (hmono : ∀ x y : E, m * ‖x - y‖ ^ 2 ≤ inner ℝ (x - y) (F x - F y))
    (hLip : ∀ x y : E, ‖F x - F y‖ ≤ M * ‖x - y‖) :
    Function.Bijective F := by
  have hM : 0 < M := lt_of_lt_of_le hm hmM
  constructor
  · intro x y hxy
    have hlo := stronglyMonotone_lipschitz_lower_bound hmono x y
    rw [hxy, sub_self, norm_zero] at hlo
    have hnorm0 : ‖x - y‖ ≤ 0 := nonpos_of_mul_nonpos_right hlo hm
    exact sub_eq_zero.mp (norm_eq_zero.mp (le_antisymm hnorm0 (norm_nonneg _)))
  · intro y
    let γ : ℝ := m / M ^ 2
    have hγ_pos : 0 < γ := div_pos hm (pow_pos hM 2)
    let q : ℝ := 1 - m ^ 2 / M ^ 2
    have hq_nn : 0 ≤ q := by
      dsimp only [q]
      have hle : m ^ 2 ≤ M ^ 2 := pow_le_pow_left₀ hm.le hmM 2
      have hdiv : m ^ 2 / M ^ 2 ≤ 1 := (div_le_one (pow_pos hM 2)).mpr hle
      linarith
    have hq_lt1 : q < 1 := by
      dsimp only [q]
      have hpos : 0 < m ^ 2 / M ^ 2 := div_pos (pow_pos hm 2) (pow_pos hM 2)
      linarith
    let r : ℝ := Real.sqrt q
    have hr_nn : 0 ≤ r := Real.sqrt_nonneg q
    have hr_lt1 : r < 1 := by
      have hsq : r ^ 2 < 1 ^ 2 := by rw [Real.sq_sqrt hq_nn, one_pow]; exact hq_lt1
      nlinarith
    let T : E → E := fun x => x - γ • (F x - y)
    have hLip_T : LipschitzWith ⟨r, hr_nn⟩ T := by
      refine LipschitzWith.of_dist_le_mul fun a b => ?_
      rw [dist_eq_norm, dist_eq_norm]
      show ‖T a - T b‖ ≤ r * ‖a - b‖
      have hdiff : T a - T b = (a - b) - γ • (F a - F b) := by
        dsimp only [T]
        rw [smul_sub, smul_sub, smul_sub]
        abel
      have hsq_le : ‖T a - T b‖ ^ 2 ≤ (r * ‖a - b‖) ^ 2 := by
        rw [hdiff, norm_sub_sq_real, real_inner_smul_right, norm_smul, Real.norm_eq_abs,
          abs_of_pos hγ_pos, mul_pow, mul_pow, Real.sq_sqrt hq_nn]
        have hm1 := hmono a b
        have hL1 := hLip a b
        have hL2 : ‖F a - F b‖ ^ 2 ≤ (M * ‖a - b‖) ^ 2 :=
          pow_le_pow_left₀ (norm_nonneg _) hL1 2
        have hquad : 1 - 2 * γ * m + γ ^ 2 * M ^ 2 = q := by
          dsimp only [γ, q]
          field_simp [hM.ne']
          ring
        have h1 : 2 * (γ * inner ℝ (a - b) (F a - F b)) ≥ 2 * γ * m * ‖a - b‖ ^ 2 := by
          nlinarith
        have h2 : γ ^ 2 * ‖F a - F b‖ ^ 2 ≤ γ ^ 2 * M ^ 2 * ‖a - b‖ ^ 2 := by
          have := mul_le_mul_of_nonneg_left hL2 (sq_nonneg γ)
          linarith [show γ ^ 2 * (M * ‖a - b‖) ^ 2 = γ ^ 2 * M ^ 2 * ‖a - b‖ ^ 2 by ring]
        nlinarith [hquad]
      have hrhs_nn : 0 ≤ r * ‖a - b‖ := mul_nonneg hr_nn (norm_nonneg _)
      nlinarith [norm_nonneg (T a - T b), sq_nonneg (r * ‖a - b‖ - ‖T a - T b‖)]
    have hContr : ContractingWith ⟨r, hr_nn⟩ T := ⟨hr_lt1, hLip_T⟩
    obtain ⟨x, hx_fix, _, _⟩ := hContr.exists_fixedPoint y (edist_ne_top y (T y))
    refine ⟨x, ?_⟩
    have hTx : x - γ • (F x - y) = x := hx_fix
    have hsmul0 : γ • (F x - y) = 0 := sub_eq_zero.mp (by
      have := congrArg (fun z => x - z) hTx
      simpa using this)
    exact sub_eq_zero.mp ((smul_eq_zero.mp hsmul0).resolve_left hγ_pos.ne')

private lemma eulerStep_mixtureScore_eq_convex {K : ℕ} (c : Fin K → E) (π : Fin K → ℝ)
    (σ dt : ℝ) (x : E) :
    eulerStep (mixtureScore c π σ) dt x =
      (1 - dt / σ ^ 2) • x + (dt / σ ^ 2) • posteriorMean c π σ x := by
  unfold eulerStep mixtureScore
  rw [smul_smul, smul_sub, sub_smul, one_smul]
  have hdt : dt * (1 / σ ^ 2) = dt / σ ^ 2 := by ring
  rw [hdt]
  abel

/-- **Forward Score-Euler Lower Bi-Lipschitz Expansion (`0 ≤ η < σ²`):**
For any finite Gaussian mixture (regardless of prototype diameter `Δ_c`), forward Score-Euler
`x ↦ x + η • s_σ(x)` expands distances by at least `(1 - η / σ²) ‖x - y‖`. -/
theorem tweedie_forward_euler_lower_bilipschitz {K : ℕ} [NeZero K]
    (c : Fin K → E) (π : Fin K → ℝ) {σ η : ℝ} (hσ : 0 < σ) (hη0 : 0 ≤ η) (hη1 : η < σ ^ 2)
    (x y : E) :
    (1 - η / σ ^ 2) * ‖x - y‖ ≤
      ‖eulerStep (mixtureScore c π σ) η x - eulerStep (mixtureScore c π σ) η y‖ := by
  have hmono : ∀ a b : E, (1 - η / σ ^ 2) * ‖a - b‖ ^ 2 ≤
      inner ℝ (a - b) (eulerStep (mixtureScore c π σ) η a - eulerStep (mixtureScore c π σ) η b) := by
    intro a b
    have hdiff : eulerStep (mixtureScore c π σ) η a - eulerStep (mixtureScore c π σ) η b =
        (1 - η / σ ^ 2) • (a - b) + (η / σ ^ 2) • (posteriorMean c π σ a - posteriorMean c π σ b) := by
      rw [eulerStep_mixtureScore_eq_convex, eulerStep_mixtureScore_eq_convex, smul_sub, smul_sub]
      abel
    rw [hdiff, inner_add_right, real_inner_smul_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq]
    have hpm := tweedie_posteriorMean_monotone c π hσ a b
    have hα : 0 ≤ η / σ ^ 2 := div_nonneg hη0 (sq_nonneg σ)
    nlinarith
  have _ := hη1
  exact stronglyMonotone_lipschitz_lower_bound hmono x y

/-- **Global Bijectivity of Forward Score-Euler (`0 ≤ η < σ²`, Independent of `Δ_c`):**
Even when `Δ_c ≫ 2 σ`, monotonicity of `posteriorMean` guarantees `eulerStep (mixtureScore c π σ) η`
is globally bijective on every Hilbert space `[CompleteSpace E]` for all `0 ≤ η < σ²`. -/
theorem tweedie_forward_euler_bijective [CompleteSpace E] {K : ℕ} [NeZero K]
    (c : Fin K → E) (π : Fin K → ℝ) {σ Δ_c η : ℝ} (hσ : 0 < σ) (hΔ0 : 0 ≤ Δ_c)
    (hdiam : ∀ i j : Fin K, ‖c i - c j‖ ≤ Δ_c) (hη0 : 0 ≤ η) (hη1 : η < σ ^ 2) :
    Function.Bijective (eulerStep (mixtureScore c π σ) η) := by
  have hσ2_pos : 0 < σ ^ 2 := pow_pos hσ 2
  set α : ℝ := η / σ ^ 2
  have hα0 : 0 ≤ α := div_nonneg hη0 hσ2_pos.le
  have hα1 : α < 1 := (div_lt_one hσ2_pos).mpr hη1
  set L_D : ℝ := Δ_c ^ 2 / (4 * σ ^ 2)
  have hLD0 : 0 ≤ L_D := by positivity
  let m : ℝ := 1 - α
  let M : ℝ := (1 - α) + α * L_D
  have hm : 0 < m := sub_pos.mpr hα1
  have hmM : m ≤ M := by dsimp only [m, M]; nlinarith
  have hmono : ∀ a b : E, m * ‖a - b‖ ^ 2 ≤
      inner ℝ (a - b) (eulerStep (mixtureScore c π σ) η a - eulerStep (mixtureScore c π σ) η b) := by
    intro a b
    have hdiff : eulerStep (mixtureScore c π σ) η a - eulerStep (mixtureScore c π σ) η b =
        (1 - α) • (a - b) + α • (posteriorMean c π σ a - posteriorMean c π σ b) := by
      rw [eulerStep_mixtureScore_eq_convex, eulerStep_mixtureScore_eq_convex, smul_sub, smul_sub]
      abel
    rw [hdiff, inner_add_right, real_inner_smul_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq]
    have hpm := tweedie_posteriorMean_monotone c π hσ a b
    dsimp only [m]
    nlinarith
  have hLip : ∀ a b : E,
      ‖eulerStep (mixtureScore c π σ) η a - eulerStep (mixtureScore c π σ) η b‖ ≤ M * ‖a - b‖ := by
    intro a b
    have hdiff : eulerStep (mixtureScore c π σ) η a - eulerStep (mixtureScore c π σ) η b =
        (1 - α) • (a - b) + α • (posteriorMean c π σ a - posteriorMean c π σ b) := by
      rw [eulerStep_mixtureScore_eq_convex, eulerStep_mixtureScore_eq_convex, smul_sub, smul_sub]
      abel
    rw [hdiff]
    have hpm := tweedie_posteriorMean_lipschitz c π hσ hΔ0 hdiam a b
    calc
      ‖(1 - α) • (a - b) + α • (posteriorMean c π σ a - posteriorMean c π σ b)‖
          ≤ ‖(1 - α) • (a - b)‖ + ‖α • (posteriorMean c π σ a - posteriorMean c π σ b)‖ :=
            norm_add_le _ _
      _ = (1 - α) * ‖a - b‖ + α * ‖posteriorMean c π σ a - posteriorMean c π σ b‖ := by
            rw [norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
              abs_of_pos hm, abs_of_nonneg hα0]
      _ ≤ (1 - α) * ‖a - b‖ + α * (L_D * ‖a - b‖) := by
            linarith [mul_le_mul_of_nonneg_left hpm hα0]
      _ = M * ‖a - b‖ := by dsimp only [M]; ring
  exact stronglyMonotone_lipschitz_bijective hm hmM hmono hLip

/-- **Reverse Score-Euler Lower Bi-Lipschitz Bound (`τ ≥ 0`):**
`(1 + (τ / σ²) * (1 - Δ_c² / (4 σ²))) * ‖x - y‖ ≤ ‖F_{-τ}(x) - F_{-τ}(y)‖`. -/
theorem tweedie_reverse_euler_lower_bilipschitz {K : ℕ} [NeZero K]
    (c : Fin K → E) (π : Fin K → ℝ) {σ Δ_c τ : ℝ} (hσ : 0 < σ) (hΔ0 : 0 ≤ Δ_c)
    (hdiam : ∀ i j : Fin K, ‖c i - c j‖ ≤ Δ_c) (hτ0 : 0 ≤ τ) (x y : E) :
    (1 + (τ / σ ^ 2) * (1 - Δ_c ^ 2 / (4 * σ ^ 2))) * ‖x - y‖ ≤
      ‖eulerStep (mixtureScore c π σ) (-τ) x - eulerStep (mixtureScore c π σ) (-τ) y‖ := by
  have hmono : ∀ a b : E,
      (1 + (τ / σ ^ 2) * (1 - Δ_c ^ 2 / (4 * σ ^ 2))) * ‖a - b‖ ^ 2 ≤
        inner ℝ (a - b)
          (eulerStep (mixtureScore c π σ) (-τ) a - eulerStep (mixtureScore c π σ) (-τ) b) := by
    intro a b
    have hdiff : eulerStep (mixtureScore c π σ) (-τ) a - eulerStep (mixtureScore c π σ) (-τ) b =
        (1 + τ / σ ^ 2) • (a - b) -
          (τ / σ ^ 2) • (posteriorMean c π σ a - posteriorMean c π σ b) := by
      rw [eulerStep_mixtureScore_eq_convex, eulerStep_mixtureScore_eq_convex,
        neg_div, sub_neg_eq_add, neg_smul, neg_smul, smul_sub, smul_sub]
      abel
    rw [hdiff, inner_sub_right, real_inner_smul_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq]
    have hup := tweedie_posteriorMean_comonotone_upper c π hσ hΔ0 hdiam a b
    have hβ : 0 ≤ τ / σ ^ 2 := div_nonneg hτ0 (sq_nonneg σ)
    have hmul := mul_le_mul_of_nonneg_left hup hβ
    linarith
  exact stronglyMonotone_lipschitz_lower_bound hmono x y

private lemma tweedie_reverse_euler_bijective_of_margin [CompleteSpace E] {K : ℕ} [NeZero K]
    (c : Fin K → E) (π : Fin K → ℝ) {σ Δ_c τ : ℝ} (hσ : 0 < σ) (hΔ0 : 0 ≤ Δ_c)
    (hdiam : ∀ i j : Fin K, ‖c i - c j‖ ≤ Δ_c) (hτ0 : 0 ≤ τ)
    (hmargin : 0 < 1 + (τ / σ ^ 2) * (1 - Δ_c ^ 2 / (4 * σ ^ 2))) :
    Function.Bijective (eulerStep (mixtureScore c π σ) (-τ)) := by
  set β : ℝ := τ / σ ^ 2
  set L_D : ℝ := Δ_c ^ 2 / (4 * σ ^ 2)
  have hβ0 : 0 ≤ β := div_nonneg hτ0 (sq_nonneg σ)
  have hLD0 : 0 ≤ L_D := by positivity
  let m : ℝ := 1 + β * (1 - L_D)
  let M : ℝ := (1 + β) + β * L_D
  have hm : 0 < m := hmargin
  have hmM : m ≤ M := by dsimp only [m, M]; nlinarith
  have hmono : ∀ a b : E, m * ‖a - b‖ ^ 2 ≤
      inner ℝ (a - b)
        (eulerStep (mixtureScore c π σ) (-τ) a - eulerStep (mixtureScore c π σ) (-τ) b) := by
    intro a b
    have hdiff : eulerStep (mixtureScore c π σ) (-τ) a - eulerStep (mixtureScore c π σ) (-τ) b =
        (1 + β) • (a - b) - β • (posteriorMean c π σ a - posteriorMean c π σ b) := by
      rw [eulerStep_mixtureScore_eq_convex, eulerStep_mixtureScore_eq_convex,
        neg_div, sub_neg_eq_add, neg_smul, neg_smul, smul_sub, smul_sub]
      abel
    rw [hdiff, inner_sub_right, real_inner_smul_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq]
    have hup := tweedie_posteriorMean_comonotone_upper c π hσ hΔ0 hdiam a b
    have hmul := mul_le_mul_of_nonneg_left hup hβ0
    dsimp only [m]
    linarith
  have hLip : ∀ a b : E,
      ‖eulerStep (mixtureScore c π σ) (-τ) a - eulerStep (mixtureScore c π σ) (-τ) b‖ ≤
        M * ‖a - b‖ := by
    intro a b
    have hdiff : eulerStep (mixtureScore c π σ) (-τ) a - eulerStep (mixtureScore c π σ) (-τ) b =
        (1 + β) • (a - b) - β • (posteriorMean c π σ a - posteriorMean c π σ b) := by
      rw [eulerStep_mixtureScore_eq_convex, eulerStep_mixtureScore_eq_convex,
        neg_div, sub_neg_eq_add, neg_smul, neg_smul, smul_sub, smul_sub]
      abel
    rw [hdiff]
    have hpm := tweedie_posteriorMean_lipschitz c π hσ hΔ0 hdiam a b
    calc
      ‖(1 + β) • (a - b) - β • (posteriorMean c π σ a - posteriorMean c π σ b)‖
          ≤ ‖(1 + β) • (a - b)‖ + ‖β • (posteriorMean c π σ a - posteriorMean c π σ b)‖ :=
            norm_sub_le _ _
      _ = (1 + β) * ‖a - b‖ + β * ‖posteriorMean c π σ a - posteriorMean c π σ b‖ := by
            rw [norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
              abs_of_pos (by linarith), abs_of_nonneg hβ0]
      _ ≤ (1 + β) * ‖a - b‖ + β * (L_D * ‖a - b‖) := by
            linarith [mul_le_mul_of_nonneg_left hpm hβ0]
      _ = M * ‖a - b‖ := by dsimp only [M]; ring
  exact stronglyMonotone_lipschitz_bijective hm hmM hmono hLip

/-- **Unconditional Reverse Score-Euler Bijectivity Below the Critical Phase Boundary (`Δ_c ≤ 2 σ`):**
Whenever `Δ_c ≤ 2 σ`, the reverse Score-Euler step `eulerStep (mixtureScore c π σ) (-τ)` is
globally bijective for every step size `τ ≥ 0`. -/
theorem tweedie_reverse_euler_bijective_unconditional [CompleteSpace E] {K : ℕ} [NeZero K]
    (c : Fin K → E) (π : Fin K → ℝ) {σ Δ_c τ : ℝ} (hσ : 0 < σ) (hΔ0 : 0 ≤ Δ_c)
    (hdiam : ∀ i j : Fin K, ‖c i - c j‖ ≤ Δ_c) (hcrit : Δ_c ≤ 2 * σ) (hτ0 : 0 ≤ τ) :
    Function.Bijective (eulerStep (mixtureScore c π σ) (-τ)) := by
  have hsq : Δ_c ^ 2 ≤ 4 * σ ^ 2 := by nlinarith
  have hLD_le1 : Δ_c ^ 2 / (4 * σ ^ 2) ≤ 1 := (div_le_one (by positivity)).mpr hsq
  have hmargin : 0 < 1 + (τ / σ ^ 2) * (1 - Δ_c ^ 2 / (4 * σ ^ 2)) := by
    have hβ : 0 ≤ τ / σ ^ 2 := div_nonneg hτ0 (sq_nonneg σ)
    nlinarith
  exact tweedie_reverse_euler_bijective_of_margin c π hσ hΔ0 hdiam hτ0 hmargin

/-- **Bounded Reverse Score-Euler Bijectivity Above the Critical Phase Boundary (`2 σ < Δ_c`):**
Whenever `2 σ < Δ_c`, the reverse Score-Euler step `eulerStep (mixtureScore c π σ) (-τ)` remains
globally bijective for all `0 ≤ τ < 4 σ⁴ / (Δ_c² - 4 σ²)`. -/
theorem tweedie_reverse_euler_bijective_bounded [CompleteSpace E] {K : ℕ} [NeZero K]
    (c : Fin K → E) (π : Fin K → ℝ) {σ Δ_c τ : ℝ} (hσ : 0 < σ) (hΔ0 : 0 ≤ Δ_c)
    (hdiam : ∀ i j : Fin K, ‖c i - c j‖ ≤ Δ_c) (hcrit : 2 * σ < Δ_c) (hτ0 : 0 ≤ τ)
    (hτ_lt : τ < 4 * σ ^ 4 / (Δ_c ^ 2 - 4 * σ ^ 2)) :
    Function.Bijective (eulerStep (mixtureScore c π σ) (-τ)) := by
  have hden_pos : 0 < Δ_c ^ 2 - 4 * σ ^ 2 := by nlinarith
  have hmul : τ * (Δ_c ^ 2 - 4 * σ ^ 2) < 4 * σ ^ 4 := (lt_div_iff₀ hden_pos).mp hτ_lt
  have hσ4_pos : 0 < 4 * σ ^ 4 := by positivity
  have hmargin : 0 < 1 + (τ / σ ^ 2) * (1 - Δ_c ^ 2 / (4 * σ ^ 2)) := by
    have hid : 1 + (τ / σ ^ 2) * (1 - Δ_c ^ 2 / (4 * σ ^ 2)) =
        (4 * σ ^ 4 - τ * (Δ_c ^ 2 - 4 * σ ^ 2)) / (4 * σ ^ 4) := by
      field_simp [hσ.ne']
      ring
    rw [hid]
    exact div_pos (sub_pos.mpr hmul) hσ4_pos
  exact tweedie_reverse_euler_bijective_of_margin c π hσ hΔ0 hdiam hτ0 hmargin

end ScoreEulerBijectivity

/-! ### Section 2.4: Sharp 2-Mode Symmetric Fold Wall at `σ_crit = Δ_c / 2` -/

section SymmetricTwoModeFoldWall

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- **Exact Closed Form for the Symmetric 2-Mode Tweedie Posterior Mean:**
For prototypes `c₂ = ![-(a • e), a • e]` (`‖e‖ = 1`) and uniform prior `π₂ = ![1/2, 1/2]`,
`posteriorMean c₂ π₂ σ (t • e) = (a * Real.tanh (a * t / σ²)) • e`. -/
theorem symmetricTwoMode_posteriorMean_eq_tanh {σ a : ℝ} {e : E} (hσ : 0 < σ) (he : ‖e‖ = 1)
    (t : ℝ) :
    posteriorMean (![-(a • e), a • e] : Fin 2 → E) ![(1 / 2 : ℝ), (1 / 2 : ℝ)] σ (t • e) =
      (a * Real.tanh (a * t / σ ^ 2)) • e := by
  have hσ2 : σ ^ 2 ≠ 0 := pow_ne_zero 2 hσ.ne'
  let c2 : Fin 2 → E := ![-(a • e), a • e]
  let π2 : Fin 2 → ℝ := ![(1 / 2 : ℝ), (1 / 2 : ℝ)]
  have hshift :
      posteriorWeights c2 π2 σ (t • e) = softmaxVec ![-(a * t / σ ^ 2), a * t / σ ^ 2] := by
    unfold posteriorWeights
    let sh : ℝ := (t ^ 2 + a ^ 2) / (2 * σ ^ 2) - Real.log (1 / 2 : ℝ)
    have harg : (fun i : Fin 2 => gaussianMixtureLogit c2 π2 σ (t • e) i + sh) =
        ![-(a * t / σ ^ 2), a * t / σ ^ 2] := by
      funext i
      fin_cases i
      · simp only [Fin.zero_eta, Fin.isValue, Matrix.cons_val_zero, gaussianMixtureLogit, c2, π2]
        have hvec : t • e - -(a • e) = (t + a) • e := by rw [sub_neg_eq_add, add_smul]
        rw [hvec, norm_smul, Real.norm_eq_abs, he, mul_one, sq_abs]
        dsimp only [sh]
        field_simp [hσ2]
        ring
      · simp only [Fin.mk_one, Fin.isValue, Matrix.cons_val_one, Matrix.cons_val_fin_one,
          gaussianMixtureLogit, c2, π2]
        have hvec : t • e - a • e = (t - a) • e := by rw [sub_smul]
        rw [hvec, norm_smul, Real.norm_eq_abs, he, mul_one, sq_abs]
        dsimp only [sh]
        field_simp [hσ2]
        ring
    rw [← harg, softmaxVec_shift]
  change ∑ i : Fin 2, posteriorWeights c2 π2 σ (t • e) i • c2 i = _
  rw [hshift, Fin.sum_univ_two]
  simp only [c2, Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one,
    smul_neg, smul_smul]
  have hcomb :
      -((softmaxVec ![-(a * t / σ ^ 2), a * t / σ ^ 2] 0 * a) • e) +
          (softmaxVec ![-(a * t / σ ^ 2), a * t / σ ^ 2] 1 * a) • e =
        (a * (softmaxVec ![-(a * t / σ ^ 2), a * t / σ ^ 2] 1 -
          softmaxVec ![-(a * t / σ ^ 2), a * t / σ ^ 2] 0)) • e := by
    rw [← neg_smul, ← add_smul]
    congr 1
    ring
  rw [hcomb]
  congr 2
  unfold softmaxVec
  simp only [Fin.sum_univ_two, Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one,
    Matrix.cons_val_fin_one]
  rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq,
    div_div_div_cancel_right₀ two_ne_zero]
  have hden : Real.exp (-(a * t / σ ^ 2)) + Real.exp (a * t / σ ^ 2) ≠ 0 := by positivity
  have hden' : Real.exp (a * t / σ ^ 2) + Real.exp (-(a * t / σ ^ 2)) ≠ 0 := by positivity
  field_simp [hden, hden']
  ring

private lemma hasDerivAt_tanh_zero : HasDerivAt Real.tanh 1 0 := by
  have h : HasDerivAt (fun x : ℝ => Real.sinh x / Real.cosh x)
      ((Real.cosh 0 * Real.cosh 0 - Real.sinh 0 * Real.sinh 0) / Real.cosh 0 ^ 2) 0 :=
    (Real.hasDerivAt_sinh 0).div (Real.hasDerivAt_cosh 0) (by simp)
  have h1 : HasDerivAt (fun x : ℝ => Real.sinh x / Real.cosh x) 1 0 := by simpa using h
  exact h1.congr_of_eventuallyEq (Filter.Eventually.of_forall Real.tanh_eq_sinh_div_cosh)

/-- **Popoviciu Ceiling Attainment at the Origin (`(a / σ)²`):**
The symmetric 2-mode mixture attains the exact Popoviciu denoiser slope ceiling
`Δ_c² / (4 σ²) = (2a)² / (4 σ²) = (a / σ)²` along `e` at `x = 0`. -/
theorem symmetricTwoMode_posteriorMean_hasDerivAt_zero {σ a : ℝ} {e : E}
    (hσ : 0 < σ) (he : ‖e‖ = 1) :
    HasDerivAt
      (fun t : ℝ => inner ℝ e
        (posteriorMean (![-(a • e), a • e] : Fin 2 → E) ![(1 / 2 : ℝ), (1 / 2 : ℝ)] σ (t • e)))
      ((a / σ) ^ 2) 0 := by
  have hfun : (fun t : ℝ => inner ℝ e
        (posteriorMean (![-(a • e), a • e] : Fin 2 → E) ![(1 / 2 : ℝ), (1 / 2 : ℝ)] σ (t • e))) =
      fun t : ℝ => a * Real.tanh (a * t / σ ^ 2) := by
    funext t
    rw [symmetricTwoMode_posteriorMean_eq_tanh hσ he t, real_inner_smul_right,
      real_inner_self_eq_norm_sq, he, one_pow, mul_one]
  rw [hfun]
  have hlin : HasDerivAt (fun t : ℝ => a * t / σ ^ 2) (a / σ ^ 2) 0 := by
    have h1 := ((hasDerivAt_id' (0 : ℝ)).const_mul a).div_const (σ ^ 2)
    simpa [mul_one] using h1
  have ht0 : HasDerivAt Real.tanh 1 (a * 0 / σ ^ 2) := by
    simpa [mul_zero, zero_div] using hasDerivAt_tanh_zero
  have hcomp := (ht0.comp (0 : ℝ) hlin).const_mul a
  refine hcomp.congr_deriv ?_
  field_simp [hσ.ne']

/-- **Origin Fixed Point of the Symmetric 2-Mode Reverse Score-Euler Step:** -/
theorem symmetricTwoMode_reverse_euler_zero_fixed {σ a τ : ℝ} {e : E}
    (hσ : 0 < σ) (he : ‖e‖ = 1) :
    eulerStep (mixtureScore (![-(a • e), a • e] : Fin 2 → E) ![(1 / 2 : ℝ), (1 / 2 : ℝ)] σ) (-τ) 0 =
      0 := by
  have h0 := symmetricTwoMode_posteriorMean_eq_tanh (a := a) hσ he 0
  simp only [zero_smul, mul_zero, zero_div, Real.tanh_zero] at h0
  rw [eulerStep_mixtureScore_eq_convex, h0, smul_zero, smul_zero, add_zero]

/-- **Exact 3-to-1 Reverse Score-Euler Fold-Wall Witness Beyond `τ_crit = 4 σ⁴ / ((2a)² - 4σ²)`:**
Whenever `σ < a` (`Δ_c = 2a > 2σ`) and `τ > 4 σ⁴ / ((2a)² - 4σ²)`, there exists `t_pos > 0` such
that three distinct points `t_pos • e`, `-(t_pos • e)`, and `0` all collapse to `0` under the
reverse Score-Euler map `eulerStep (mixtureScore c₂ π₂ σ) (-τ)`. -/
theorem symmetricTwoMode_reverse_euler_fold_wall_witness {σ a τ : ℝ} {e : E}
    (hσ : 0 < σ) (he : ‖e‖ = 1) (ha : σ < a)
    (hτ : 4 * σ ^ 4 / ((2 * a) ^ 2 - 4 * σ ^ 2) < τ) :
    ∃ t_pos : ℝ, 0 < t_pos ∧
      eulerStep (mixtureScore (![-(a • e), a • e] : Fin 2 → E) ![(1 / 2 : ℝ), (1 / 2 : ℝ)] σ)
        (-τ) (t_pos • e) = 0 ∧
      eulerStep (mixtureScore (![-(a • e), a • e] : Fin 2 → E) ![(1 / 2 : ℝ), (1 / 2 : ℝ)] σ)
        (-τ) (-(t_pos • e)) = 0 ∧
      eulerStep (mixtureScore (![-(a • e), a • e] : Fin 2 → E) ![(1 / 2 : ℝ), (1 / 2 : ℝ)] σ)
        (-τ) 0 = 0 := by
  have ha_pos : 0 < a := lt_trans hσ ha
  have hden_pos : 0 < (2 * a) ^ 2 - 4 * σ ^ 2 := by nlinarith
  have hτ_pos : 0 < τ := lt_trans (div_pos (by positivity) hden_pos) hτ
  let φ : ℝ → ℝ := fun t => (1 + τ / σ ^ 2) * t - (τ * a / σ ^ 2) * Real.tanh (a * t / σ ^ 2)
  have heuler_ray : ∀ t : ℝ,
      eulerStep (mixtureScore (![-(a • e), a • e] : Fin 2 → E) ![(1 / 2 : ℝ), (1 / 2 : ℝ)] σ)
        (-τ) (t • e) = φ t • e := by
    intro t
    rw [eulerStep_mixtureScore_eq_convex, symmetricTwoMode_posteriorMean_eq_tanh hσ he t,
      neg_div, sub_neg_eq_add, smul_smul, smul_smul, ← add_smul]
    congr 1
    dsimp only [φ]
    ring
  have hφ_zero : φ 0 = 0 := by simp [φ]
  have hφ_neg : ∀ t : ℝ, φ (-t) = -φ t := by
    intro t
    dsimp only [φ]
    have htanh_neg : Real.tanh (a * (-t) / σ ^ 2) = -Real.tanh (a * t / σ ^ 2) := by
      have harg : a * (-t) / σ ^ 2 = -(a * t / σ ^ 2) := by ring
      rw [harg, Real.tanh_eq_sinh_div_cosh, Real.tanh_eq_sinh_div_cosh,
        Real.sinh_neg, Real.cosh_neg, neg_div]
    rw [htanh_neg]
    ring
  have hφ_deriv0 : HasDerivAt φ (1 + τ / σ ^ 2 - τ * a ^ 2 / σ ^ 4) 0 := by
    have hd1 : HasDerivAt (fun t : ℝ => (1 + τ / σ ^ 2) * t) (1 + τ / σ ^ 2) 0 := by
      simpa [mul_one] using (hasDerivAt_id' (0 : ℝ)).const_mul (1 + τ / σ ^ 2)
    have hlin : HasDerivAt (fun t : ℝ => a * t / σ ^ 2) (a / σ ^ 2) 0 := by
      simpa [mul_one] using ((hasDerivAt_id' (0 : ℝ)).const_mul a).div_const (σ ^ 2)
    have ht0 : HasDerivAt Real.tanh 1 (a * 0 / σ ^ 2) := by
      simpa [mul_zero, zero_div] using hasDerivAt_tanh_zero
    have hd2 := (ht0.comp (0 : ℝ) hlin).const_mul (τ * a / σ ^ 2)
    refine (hd1.sub hd2).congr_deriv ?_
    field_simp [hσ.ne']
  have hφ'_neg : 1 + τ / σ ^ 2 - τ * a ^ 2 / σ ^ 4 < 0 := by
    have hmul : 4 * σ ^ 4 < τ * ((2 * a) ^ 2 - 4 * σ ^ 2) := (div_lt_iff₀ hden_pos).mp hτ
    have hid : 1 + τ / σ ^ 2 - τ * a ^ 2 / σ ^ 4 =
        (4 * σ ^ 4 - τ * ((2 * a) ^ 2 - 4 * σ ^ 2)) / (4 * σ ^ 4) := by
      field_simp [hσ.ne']
      ring
    rw [hid]
    exact div_neg_of_neg_of_pos (by linarith) (by positivity)
  have hev : ∀ᶠ t : ℝ in nhdsWithin 0 (Set.Ioi 0),
      t⁻¹ • (φ (0 + t) - φ 0) < 0 :=
    hφ_deriv0.tendsto_slope_zero_right.eventually (Iio_mem_nhds hφ'_neg)
  haveI : (nhdsWithin (0 : ℝ) (Set.Ioi 0)).NeBot := nhdsWithin_Ioi_neBot le_rfl
  obtain ⟨t₁, ht₁_neg, ht₁_pos⟩ := (hev.and self_mem_nhdsWithin).exists
  have hφ_t₁ : φ t₁ < 0 := by
    simp only [zero_add, hφ_zero, sub_zero, smul_eq_mul] at ht₁_neg
    have hmul := mul_lt_mul_of_pos_left ht₁_neg ht₁_pos
    rwa [mul_zero, ← mul_assoc, mul_inv_cancel₀ ht₁_pos.ne', one_mul] at hmul
  let t₂ : ℝ := max (t₁ + 1) (τ * a / σ ^ 2 + 1)
  have ht₁_le_t₂ : t₁ ≤ t₂ := le_trans (by linarith) (le_max_left _ _)
  have ht₂_gt : τ * a / σ ^ 2 < t₂ := lt_of_lt_of_le (by linarith) (le_max_right _ _)
  have htanh_le1 : ∀ z : ℝ, Real.tanh z ≤ 1 := fun z => by
    rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq,
      div_div_div_cancel_right₀ two_ne_zero, div_le_one (by positivity)]
    linarith [Real.exp_pos (-z)]
  have hφ_t₂ : 0 < φ t₂ := by
    dsimp only [φ]
    have hc_pos : 0 < τ * a / σ ^ 2 := div_pos (mul_pos hτ_pos ha_pos) (pow_pos hσ 2)
    have h1 : (τ * a / σ ^ 2) * Real.tanh (a * t₂ / σ ^ 2) ≤ τ * a / σ ^ 2 := by
      nlinarith [htanh_le1 (a * t₂ / σ ^ 2)]
    have h2 : t₂ ≤ (1 + τ / σ ^ 2) * t₂ := by
      have ht₂_pos : 0 < t₂ := lt_trans hc_pos ht₂_gt
      have hβ : 0 ≤ τ / σ ^ 2 := div_nonneg hτ_pos.le (sq_nonneg σ)
      nlinarith
    linarith
  have hcont_tanh : Continuous Real.tanh := by
    have heq : Real.tanh = fun z : ℝ => Real.sinh z / Real.cosh z :=
      funext Real.tanh_eq_sinh_div_cosh
    rw [heq]
    exact Real.continuous_sinh.div Real.continuous_cosh (fun z => (Real.cosh_pos z).ne')
  have hcont_φ : Continuous φ :=
    (continuous_const.mul continuous_id).sub
      (continuous_const.mul (hcont_tanh.comp ((continuous_const.mul continuous_id).div_const _)))
  have hmem : (0 : ℝ) ∈ Set.Icc (φ t₁) (φ t₂) := ⟨hφ_t₁.le, hφ_t₂.le⟩
  obtain ⟨t_pos, ht_mem, hφ_root⟩ :=
    intermediate_value_Icc ht₁_le_t₂ hcont_φ.continuousOn hmem
  have ht_pos_gt : 0 < t_pos := lt_of_lt_of_le ht₁_pos ht_mem.1
  refine ⟨t_pos, ht_pos_gt, ?_, ?_, symmetricTwoMode_reverse_euler_zero_fixed hσ he⟩
  · rw [heuler_ray t_pos, hφ_root, zero_smul]
  · rw [show -(t_pos • e) = (-t_pos) • e by rw [neg_smul],
      heuler_ray (-t_pos), hφ_neg, hφ_root, neg_zero, zero_smul]

/-- **Sharp Failure of Injectivity Beyond the Reverse Score-Euler Fold Wall:**
For `σ < a` and `τ > 4 σ⁴ / ((2a)² - 4σ²)`, the reverse Score-Euler map is not injective. -/
theorem symmetricTwoMode_reverse_euler_not_injective {σ a τ : ℝ} {e : E}
    (hσ : 0 < σ) (he : ‖e‖ = 1) (ha : σ < a)
    (hτ : 4 * σ ^ 4 / ((2 * a) ^ 2 - 4 * σ ^ 2) < τ) :
    ¬ Function.Injective
      (eulerStep (mixtureScore (![-(a • e), a • e] : Fin 2 → E) ![(1 / 2 : ℝ), (1 / 2 : ℝ)] σ) (-τ)) := by
  intro hinj
  obtain ⟨t_pos, ht_pos, h1, _, h0⟩ :=
    symmetricTwoMode_reverse_euler_fold_wall_witness hσ he ha hτ
  have heq : t_pos • e = 0 := hinj (h1.trans h0.symm)
  have hnorm : ‖t_pos • e‖ = 0 := by rw [heq, norm_zero]
  rw [norm_smul, Real.norm_eq_abs, abs_of_pos ht_pos, he, mul_one] at hnorm
  exact ht_pos.ne' hnorm

end SymmetricTwoModeFoldWall

end

/-! ## Part 3: Behavioral Attractors, Multi-Turn Context-Edit Hodge Curl & Motif Grain-Lifting -/

noncomputable section

/-! ### Section 3.1: Multi-Turn Context-Edit Non-Commutativity & Macro 2-Face Hodge Curl -/

section MultiTurnHodgeCurl

/-- Order-dependence commutator `P(E_b(E_a(s))) - P(E_a(E_b(s)))` of two context-edit operators
`E_a, E_b` measured by pattern-probability readout `P : S → ℝ` at state `s`. -/
def editCommutator {S : Type*} (P : S → ℝ) (Ea Eb : S → S) (s : S) : ℝ :=
  P (Eb (Ea s)) - P (Ea (Eb s))

/-- The 4-edge behavioral state-square 1-cochain on `cycleGraph 4` tracking incremental readout
shifts around `s → E_a(s) → E_b(E_a(s)) || E_a(E_b(s)) → E_b(s) → s`. -/
def turnOrderCochain {S : Type*} (P : S → ℝ) (Ea Eb : S → S) (s : S) : Fin 4 → ℝ :=
  ![P (Ea s) - P s, P (Eb (Ea s)) - P (Ea s), P (Eb s) - P (Ea (Eb s)), P s - P (Eb s)]

/-- **Exact 4-Cycle Holonomy Identity:**
the cycle sum of `turnOrderCochain` equals `editCommutator P Ea Eb s` identically. -/
theorem turnOrderCochain_sum_eq_commutator {S : Type*} (P : S → ℝ) (Ea Eb : S → S) (s : S) :
    ∑ e : Fin 4, turnOrderCochain P Ea Eb s e = editCommutator P Ea Eb s := by
  rw [Fin.sum_univ_four]
  simp [turnOrderCochain, editCommutator]
  ring

/-- **Exactness-iff-Commutativity Theorem:**
`turnOrderCochain P Ea Eb s` is an exact coboundary on `cycleGraph 4` iff the context edits
commute on readout `P` (`P(E_b(E_a(s))) = P(E_a(E_b(s)))`). -/
theorem turnOrderCochain_exact_iff_commute {S : Type*} (P : S → ℝ) (Ea Eb : S → S) (s : S) :
    IsExact (cycleGraph 4 (by omega)) (turnOrderCochain P Ea Eb s) ↔
      P (Eb (Ea s)) = P (Ea (Eb s)) := by
  rw [cycle_h1_exact_iff_sum_zero (by omega), turnOrderCochain_sum_eq_commutator]
  unfold editCommutator
  exact sub_eq_zero

/-- **Irreducible Macro 2-Face `L²` Hodge Energy Floor:**
for every 0-cochain potential `φ : Fin 4 → ℝ`,
`(editCommutator P Ea Eb s)² / 4 ≤ ∑ e, (turnOrderCochain P Ea Eb s e - d0 φ e)²`,
attained exactly by the uniform harmonic projection. -/
theorem turnOrderCochain_harmonic_energy_floor {S : Type*} (P : S → ℝ) (Ea Eb : S → S) (s : S) :
    (∀ φ : Fin 4 → ℝ,
      (editCommutator P Ea Eb s) ^ 2 / 4 ≤
        ∑ e : Fin 4, (turnOrderCochain P Ea Eb s e - d0 (cycleGraph 4 (by omega)) φ e) ^ 2) ∧
      ∃ φ : Fin 4 → ℝ,
        ∑ e : Fin 4, (turnOrderCochain P Ea Eb s e - d0 (cycleGraph 4 (by omega)) φ e) ^ 2 =
          (editCommutator P Ea Eb s) ^ 2 / 4 := by
  constructor
  · intro φ
    have h := cycle_h1_harmonic_energy_floor (by omega : 0 < 4) (turnOrderCochain P Ea Eb s) φ
    rw [turnOrderCochain_sum_eq_commutator] at h
    norm_num at h
    exact h
  · obtain ⟨φ, _, heq⟩ := cycle_h1_harmonic_projection (by omega : 0 < 4) (turnOrderCochain P Ea Eb s)
    rw [turnOrderCochain_sum_eq_commutator] at heq
    norm_num at heq
    exact ⟨φ, heq⟩

/-- **Strict Positivity of Macro Hodge Obstruction Under Order-Dependence:** -/
theorem turnOrderCochain_harmonic_energy_pos {S : Type*} (P : S → ℝ) (Ea Eb : S → S) (s : S)
    (hnc : P (Eb (Ea s)) ≠ P (Ea (Eb s))) (φ : Fin 4 → ℝ) :
    0 < ∑ e : Fin 4, (turnOrderCochain P Ea Eb s e - d0 (cycleGraph 4 (by omega)) φ e) ^ 2 := by
  have hfl := (turnOrderCochain_harmonic_energy_floor P Ea Eb s).1 φ
  have hcomm_ne : editCommutator P Ea Eb s ≠ 0 := sub_ne_zero.mpr hnc
  have hpos : 0 < (editCommutator P Ea Eb s) ^ 2 / 4 := by positivity
  linarith

/-- **Worst-Edge `L∞` Macro Hodge Floor (`|comm| / 4`):**
for every 0-cochain potential `φ`, some edge of the state square has residual at least
`|editCommutator P Ea Eb s| / 4`. -/
theorem turnOrderCochain_linf_floor {S : Type*} (P : S → ℝ) (Ea Eb : S → S) (s : S)
    (φ : Fin 4 → ℝ) :
    ∃ e : Fin 4,
      |editCommutator P Ea Eb s| / 4 ≤
        |turnOrderCochain P Ea Eb s e - d0 (cycleGraph 4 (by omega)) φ e| := by
  by_contra hall
  have hlt : ∀ e : Fin 4,
      |turnOrderCochain P Ea Eb s e - d0 (cycleGraph 4 (by omega)) φ e| <
        |editCommutator P Ea Eb s| / 4 := fun e =>
    lt_of_not_ge fun hge => hall ⟨e, hge⟩
  have hsum : ∑ e : Fin 4, (turnOrderCochain P Ea Eb s e - d0 (cycleGraph 4 (by omega)) φ e) =
      editCommutator P Ea Eb s := by
    rw [Finset.sum_sub_distrib, turnOrderCochain_sum_eq_commutator,
      cycle_d0_sum_zero (by omega : 0 < 4) φ, sub_zero]
  have habs_le : |editCommutator P Ea Eb s| ≤
      ∑ e : Fin 4, |turnOrderCochain P Ea Eb s e - d0 (cycleGraph 4 (by omega)) φ e| := by
    rw [← hsum]
    exact Finset.abs_sum_le_sum_abs _ _
  have hstrict :
      ∑ e : Fin 4, |turnOrderCochain P Ea Eb s e - d0 (cycleGraph 4 (by omega)) φ e| <
        ∑ _ : Fin 4, |editCommutator P Ea Eb s| / 4 :=
    Finset.sum_lt_sum_of_nonempty Finset.univ_nonempty fun e _ => hlt e
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] at hstrict
  linarith

/-- **No Order-Independent / Bag-of-Turns Additive Model:**
if `P(E_b(E_a(s))) ≠ P(E_a(E_b(s)))`, then every order-independent surrogate `M : S → ℝ`
(`M(E_b(E_a(s))) = M(E_a(E_b(s)))`) incurs worst-case error at least `|editCommutator P Ea Eb s| / 2`. -/
theorem no_bag_of_turns_additive_model {S : Type*} (P M : S → ℝ) (Ea Eb : S → S) (s : S)
    (hcommM : M (Eb (Ea s)) = M (Ea (Eb s))) :
    |editCommutator P Ea Eb s| / 2 ≤
      max |P (Eb (Ea s)) - M (Eb (Ea s))| |P (Ea (Eb s)) - M (Ea (Eb s))| := by
  have htri : |editCommutator P Ea Eb s| ≤
      |P (Eb (Ea s)) - M (Eb (Ea s))| + |P (Ea (Eb s)) - M (Ea (Eb s))| := by
    unfold editCommutator
    have hrew : P (Eb (Ea s)) - P (Ea (Eb s)) =
        (P (Eb (Ea s)) - M (Eb (Ea s))) - (P (Ea (Eb s)) - M (Ea (Eb s))) := by
      rw [hcommM]; ring
    rw [hrew]
    exact abs_sub _ _
  have h1 := le_max_left |P (Eb (Ea s)) - M (Eb (Ea s))| |P (Ea (Eb s)) - M (Ea (Eb s))|
  have h2 := le_max_right |P (Eb (Ea s)) - M (Eb (Ea s))| |P (Ea (Eb s)) - M (Ea (Eb s))|
  linarith

/-- **General `n`-Turn Loop Holonomy Obstruction:**
any `n`-step cyclic edit sequence (`n ≥ 1`) with nonzero path holonomy `R = ∑ e : Fin n, ω e`
cannot be exact and pays irreducible `L²` floor `R² / n` and `L∞` floor `|R| / n`. -/
theorem multiTurn_cycle_obstruction_general {n : ℕ} (hn : 0 < n) (ω : Fin n → ℝ)
    (hR : ∑ e : Fin n, ω e ≠ 0) :
    ¬ IsExact (cycleGraph n hn) ω ∧
      (∀ φ : Fin n → ℝ,
        0 < (∑ e : Fin n, ω e) ^ 2 / (n : ℝ) ∧
        (∑ e : Fin n, ω e) ^ 2 / (n : ℝ) ≤
          ∑ e : Fin n, (ω e - d0 (cycleGraph n hn) φ e) ^ 2 ∧
        ∃ e : Fin n, |∑ j : Fin n, ω j| / (n : ℝ) ≤ |ω e - d0 (cycleGraph n hn) φ e|) := by
  have hn_pos : (0 : ℝ) < (n : ℝ) := by exact_mod_cast hn
  refine ⟨mt (cycle_h1_exact_iff_sum_zero hn ω).mp hR, fun φ => ?_⟩
  refine ⟨by positivity, cycle_h1_harmonic_energy_floor hn ω φ, ?_⟩
  by_contra hall
  have hlt : ∀ e : Fin n, |ω e - d0 (cycleGraph n hn) φ e| < |∑ j : Fin n, ω j| / (n : ℝ) :=
    fun e => lt_of_not_ge fun hge => hall ⟨e, hge⟩
  have hsum : ∑ e : Fin n, (ω e - d0 (cycleGraph n hn) φ e) = ∑ j : Fin n, ω j := by
    rw [Finset.sum_sub_distrib, cycle_d0_sum_zero hn φ, sub_zero]
  have habs_le : |∑ j : Fin n, ω j| ≤ ∑ e : Fin n, |ω e - d0 (cycleGraph n hn) φ e| := by
    rw [← hsum]
    exact Finset.abs_sum_le_sum_abs _ _
  have hne : (Finset.univ : Finset (Fin n)).Nonempty := ⟨⟨0, hn⟩, Finset.mem_univ _⟩
  have hstrict : ∑ e : Fin n, |ω e - d0 (cycleGraph n hn) φ e| <
      ∑ _ : Fin n, |∑ j : Fin n, ω j| / (n : ℝ) :=
    Finset.sum_lt_sum_of_nonempty hne fun e _ => hlt e
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] at hstrict
  rw [mul_div_cancel₀ _ hn_pos.ne'] at hstrict
  linarith

end MultiTurnHodgeCurl

/-! ### Section 3.2: Behavioral Basin Attractors, Contractive Snap-Back Law & Separatrix Flip -/

section BehavioralBasinAttractors

/-- A contractive behavioral basin around fixed-point motif `x₀` of radius `r > 0` and contraction
rate `0 ≤ ρ < 1` on a pseudometric space `(X, dist)`. -/
structure IsContractiveBasin {X : Type*} [PseudoMetricSpace X] (F : X → X) (x₀ : X) (r ρ : ℝ) :
    Prop where
  fix : F x₀ = x₀
  r_pos : 0 < r
  rho_nonneg : 0 ≤ ρ
  rho_lt_one : ρ < 1
  contr : ∀ x : X, dist x x₀ ≤ r → dist (F x) x₀ ≤ ρ * dist x x₀

/-- **Basin Self-Invariance:** every trajectory initialized inside `dist x x₀ ≤ r` stays inside. -/
theorem basin_self_invariant {X : Type*} [PseudoMetricSpace X] {F : X → X} {x₀ : X} {r ρ : ℝ}
    (hb : IsContractiveBasin F x₀ r ρ) {x : X} (hx : dist x x₀ ≤ r) (t : ℕ) :
    dist (F^[t] x) x₀ ≤ r := by
  induction t with
  | zero => simpa using hx
  | succ t ih =>
    rw [Function.iterate_succ_apply']
    have h1 := hb.contr (F^[t] x) ih
    have h2 : ρ * dist (F^[t] x) x₀ ≤ 1 * dist (F^[t] x) x₀ :=
      mul_le_mul_of_nonneg_right hb.rho_lt_one.le dist_nonneg
    linarith

/-- **Exact Exponential Basin Snap-Back Law:** `dist (F^[t] x) x₀ ≤ ρ ^ t * dist x x₀`. -/
theorem exponential_basin_snapback {X : Type*} [PseudoMetricSpace X] {F : X → X} {x₀ : X}
    {r ρ : ℝ} (hb : IsContractiveBasin F x₀ r ρ) {x : X} (hx : dist x x₀ ≤ r) (t : ℕ) :
    dist (F^[t] x) x₀ ≤ ρ ^ t * dist x x₀ := by
  induction t with
  | zero => simp
  | succ t ih =>
    rw [Function.iterate_succ_apply', pow_succ']
    have hstay := basin_self_invariant hb hx t
    have hstep := hb.contr (F^[t] x) hstay
    have hmul := mul_le_mul_of_nonneg_left ih hb.rho_nonneg
    linarith

/-- **Asymptotic Basin Snap-Back Convergence (`F^[t] x → x₀`):** -/
theorem basin_tendsto_attractor {X : Type*} [PseudoMetricSpace X] {F : X → X} {x₀ : X} {r ρ : ℝ}
    (hb : IsContractiveBasin F x₀ r ρ) {x : X} (hx : dist x x₀ ≤ r) :
    Filter.Tendsto (fun t : ℕ => F^[t] x) Filter.atTop (nhds x₀) := by
  rw [tendsto_iff_dist_tendsto_zero]
  refine squeeze_zero (fun _ => dist_nonneg) (exponential_basin_snapback hb hx) ?_
  have hpow : Filter.Tendsto (fun t : ℕ => ρ ^ t) Filter.atTop (nhds 0) :=
    tendsto_pow_atTop_nhds_zero_of_lt_one hb.rho_nonneg hb.rho_lt_one
  simpa using hpow.mul_const (dist x x₀)

/-- **Uniqueness of the Attractor Fixed Point Inside Its Basin:** -/
theorem basin_unique_fixed_point {X : Type*} [MetricSpace X] {F : X → X} {x₀ : X} {r ρ : ℝ}
    (hb : IsContractiveBasin F x₀ r ρ) {y : X} (hy : dist y x₀ ≤ r) (hfix : F y = y) :
    y = x₀ := by
  have hstep := hb.contr y hy
  rw [hfix] at hstep
  have hle : (1 - ρ) * dist y x₀ ≤ 0 := by linarith
  have h1ρ : 0 < 1 - ρ := sub_pos.mpr hb.rho_lt_one
  have hd0 : dist y x₀ ≤ 0 := nonpos_of_mul_nonpos_right hle h1ρ
  exact dist_le_zero.mp hd0

/-- **Two-Basin Separatrix Crossing Permanently Flips the Asymptotic Attractor:**
if `F` has two contractive basins around distinct attractors `x₀ ≠ x₁`, then trajectories in each
basin converge to their respective attractors and stay separated by at least `dist x₀ x₁ / 2`
after a finite horizon `T`. -/
theorem two_basin_separatrix_flip {X : Type*} [MetricSpace X] {F : X → X}
    {x₀ x₁ : X} {r₀ r₁ ρ₀ ρ₁ : ℝ} (hne : x₀ ≠ x₁)
    (hb₀ : IsContractiveBasin F x₀ r₀ ρ₀) (hb₁ : IsContractiveBasin F x₁ r₁ ρ₁)
    {x x' : X} (hx : dist x x₀ ≤ r₀) (hx' : dist x' x₁ ≤ r₁) :
    Filter.Tendsto (fun t : ℕ => F^[t] x) Filter.atTop (nhds x₀) ∧
      Filter.Tendsto (fun t : ℕ => F^[t] x') Filter.atTop (nhds x₁) ∧
      ∃ T : ℕ, ∀ t ≥ T, dist x₀ x₁ / 2 ≤ dist (F^[t] x) (F^[t] x') := by
  have ht₀ := basin_tendsto_attractor hb₀ hx
  have ht₁ := basin_tendsto_attractor hb₁ hx'
  refine ⟨ht₀, ht₁, ?_⟩
  have hd_pos : 0 < dist x₀ x₁ := dist_pos.mpr hne
  have hε : 0 < dist x₀ x₁ / 4 := by linarith
  have h0_ev := (Metric.tendsto_atTop.mp ht₀) (dist x₀ x₁ / 4) hε
  have h1_ev := (Metric.tendsto_atTop.mp ht₁) (dist x₀ x₁ / 4) hε
  obtain ⟨T₀, hT₀⟩ := h0_ev
  obtain ⟨T₁, hT₁⟩ := h1_ev
  refine ⟨max T₀ T₁, fun t ht => ?_⟩
  have h0t : dist (F^[t] x) x₀ < dist x₀ x₁ / 4 := hT₀ t (le_trans (le_max_left _ _) ht)
  have h1t : dist (F^[t] x') x₁ < dist x₀ x₁ / 4 := hT₁ t (le_trans (le_max_right _ _) ht)
  have htri1 : dist x₀ x₁ ≤ dist x₀ (F^[t] x) + dist (F^[t] x) x₁ := dist_triangle _ _ _
  have htri2 : dist (F^[t] x) x₁ ≤ dist (F^[t] x) (F^[t] x') + dist (F^[t] x') x₁ :=
    dist_triangle _ _ _
  rw [dist_comm x₀ (F^[t] x)] at htri1
  linarith

/-- 1-D affine autoregressive motif self-conditioning dynamics `p_{t+1} = (1 - γ) p* + γ p_t + η`. -/
def affineMotifStep (pStar γ η : ℝ) (p : ℝ) : ℝ :=
  (1 - γ) * pStar + γ * p + η

/-- **Exact Closed-Form Trajectory of 1-D Motif Dynamics (Transient Nudge vs. Persistent Shift):** -/
theorem transient_vs_persistent_1d_motif (pStar γ η p₀ : ℝ) (hγ0 : 0 ≤ γ) (hγ1 : γ < 1) :
    let pInf := pStar + η / (1 - γ)
    (∀ t : ℕ, (affineMotifStep pStar γ η)^[t] p₀ - pInf = γ ^ t * (p₀ - pInf)) ∧
      Filter.Tendsto (fun t : ℕ => (affineMotifStep pStar γ η)^[t] p₀) Filter.atTop (nhds pInf) ∧
      Filter.Tendsto (fun t : ℕ => (affineMotifStep pStar γ 0)^[t] p₀) Filter.atTop (nhds pStar) := by
  intro pInf
  have h1γ : 1 - γ ≠ 0 := (sub_pos.mpr hγ1).ne'
  have hiter : ∀ t : ℕ, (affineMotifStep pStar γ η)^[t] p₀ - pInf = γ ^ t * (p₀ - pInf) := by
    intro t
    induction t with
    | zero => simp
    | succ t ih =>
      rw [Function.iterate_succ_apply', pow_succ']
      change (1 - γ) * pStar + γ * (affineMotifStep pStar γ η)^[t] p₀ + η - pInf =
        γ * γ ^ t * (p₀ - pInf)
      have hstep :
          (1 - γ) * pStar + γ * (affineMotifStep pStar γ η)^[t] p₀ + η - pInf =
            γ * ((affineMotifStep pStar γ η)^[t] p₀ - pInf) := by
        dsimp only [pInf]
        field_simp [h1γ]
        ring
      rw [hstep, ih, mul_assoc]
  have htend : Filter.Tendsto (fun t : ℕ => (affineMotifStep pStar γ η)^[t] p₀)
      Filter.atTop (nhds pInf) := by
    rw [tendsto_iff_dist_tendsto_zero]
    have hdist : ∀ t : ℕ, dist ((affineMotifStep pStar γ η)^[t] p₀) pInf =
        γ ^ t * |p₀ - pInf| := fun t => by
      rw [Real.dist_eq, hiter t, abs_mul, abs_pow, abs_of_nonneg hγ0]
    simp_rw [hdist]
    have hpow := tendsto_pow_atTop_nhds_zero_of_lt_one hγ0 hγ1
    simpa using hpow.mul_const |p₀ - pInf|
  have htend0 : Filter.Tendsto (fun t : ℕ => (affineMotifStep pStar γ 0)^[t] p₀)
      Filter.atTop (nhds pStar) := by
    have hiter0 : ∀ t : ℕ, (affineMotifStep pStar γ 0)^[t] p₀ - pStar = γ ^ t * (p₀ - pStar) := by
      intro t
      induction t with
      | zero => simp
      | succ t ih =>
        rw [Function.iterate_succ_apply', pow_succ']
        change (1 - γ) * pStar + γ * (affineMotifStep pStar γ 0)^[t] p₀ + 0 - pStar =
          γ * γ ^ t * (p₀ - pStar)
        have hstep : (1 - γ) * pStar + γ * (affineMotifStep pStar γ 0)^[t] p₀ + 0 - pStar =
            γ * ((affineMotifStep pStar γ 0)^[t] p₀ - pStar) := by ring
        rw [hstep, ih, mul_assoc]
    rw [tendsto_iff_dist_tendsto_zero]
    have hdist : ∀ t : ℕ, dist ((affineMotifStep pStar γ 0)^[t] p₀) pStar =
        γ ^ t * |p₀ - pStar| := fun t => by
      rw [Real.dist_eq, hiter0 t, abs_mul, abs_pow, abs_of_nonneg hγ0]
    simp_rw [hdist]
    have hpow := tendsto_pow_atTop_nhds_zero_of_lt_one hγ0 hγ1
    simpa using hpow.mul_const |p₀ - pStar|
  exact ⟨hiter, htend, htend0⟩

/-- Concrete 1-D two-basin separatrix map splitting `ℝ` sharply at `s*` between `p₀ < s* < p₁`. -/
def separatrixMotifMap (p₀ sStar p₁ ρ : ℝ) (p : ℝ) : ℝ :=
  if p ≤ sStar then p₀ + ρ * (p - p₀) else p₁ + ρ * (p - p₁)

/-- **Sharp 1-D Separatrix Basin Dichotomy:** -/
theorem monotone_separatrix_dichotomy {p₀ sStar p₁ ρ : ℝ}
    (h0 : p₀ < sStar) (h1 : sStar < p₁) (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1) :
    (∀ p : ℝ, p ≤ sStar →
      Filter.Tendsto (fun t : ℕ => (separatrixMotifMap p₀ sStar p₁ ρ)^[t] p)
        Filter.atTop (nhds p₀)) ∧
    (∀ p : ℝ, sStar < p →
      Filter.Tendsto (fun t : ℕ => (separatrixMotifMap p₀ sStar p₁ ρ)^[t] p)
        Filter.atTop (nhds p₁)) := by
  constructor
  · intro p hp
    have hstay : ∀ t : ℕ, (separatrixMotifMap p₀ sStar p₁ ρ)^[t] p ≤ sStar ∧
        (separatrixMotifMap p₀ sStar p₁ ρ)^[t] p - p₀ = ρ ^ t * (p - p₀) := by
      intro t
      induction t with
      | zero => exact ⟨hp, by simp⟩
      | succ t ih =>
        rw [Function.iterate_succ_apply', separatrixMotifMap, if_pos ih.1]
        refine ⟨by nlinarith, ?_⟩
        rw [pow_succ', ih.2]; ring
    rw [tendsto_iff_dist_tendsto_zero]
    have hdist : ∀ t : ℕ, dist ((separatrixMotifMap p₀ sStar p₁ ρ)^[t] p) p₀ =
        ρ ^ t * |p - p₀| := fun t => by
      rw [Real.dist_eq, (hstay t).2, abs_mul, abs_pow, abs_of_nonneg hρ0]
    simp_rw [hdist]
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one hρ0 hρ1).mul_const |p - p₀|
  · intro p hp
    have hstay : ∀ t : ℕ, sStar < (separatrixMotifMap p₀ sStar p₁ ρ)^[t] p ∧
        (separatrixMotifMap p₀ sStar p₁ ρ)^[t] p - p₁ = ρ ^ t * (p - p₁) := by
      intro t
      induction t with
      | zero => exact ⟨hp, by simp⟩
      | succ t ih =>
        rw [Function.iterate_succ_apply', separatrixMotifMap, if_neg (not_le.mpr ih.1)]
        refine ⟨by nlinarith, ?_⟩
        rw [pow_succ', ih.2]; ring
    rw [tendsto_iff_dist_tendsto_zero]
    have hdist : ∀ t : ℕ, dist ((separatrixMotifMap p₀ sStar p₁ ρ)^[t] p) p₁ =
        ρ ^ t * |p - p₁| := fun t => by
      rw [Real.dist_eq, (hstay t).2, abs_mul, abs_pow, abs_of_nonneg hρ0]
    simp_rw [hdist]
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one hρ0 hρ1).mul_const |p - p₁|

end BehavioralBasinAttractors

/-! ### Section 3.3: Motif Equivalence Crystal & Micro-to-Macro Firewall Lifting -/

section MotifCrystalAndFirewallLifting

open DeterministicSystem

universe uSem uS uS' uM

/-- A colorwise surjective map `π : X.State → M` is **dynamically lumpable** onto motif readout
`obsM` and motif transition operator `evalM` when both immediate observations and every admitted
intervention transition factor cleanly through `π`. -/
structure IsDynamicallyLumpable
    {D : OutcomeDoctrine.{uSem}} {G : GeneratorRoster D} {O : ObservationDoctrine.{uSem, uSem} D}
    (X : DeterministicSystem.{uSem, uSem, uS} D G O)
    (M : D.Color → Type uM)
    (π : ∀ c : D.Color, X.State c → M c)
    (obsM : ∀ {c : D.Color} (i : O.Name c), M c → O.Value i)
    (evalM : ∀ {c : D.Color} (a : G.Generator c), M c → D.Outcome M a.1) : Prop where
  surjective : ∀ c : D.Color, Function.Surjective (π c)
  obs_factors : ∀ {c : D.Color} (i : O.Name c) (x : X.State c), X.observe i x = obsM i (π c x)
  eval_factors : ∀ {c : D.Color} (a : G.Generator c) (x : X.State c),
    OutcomeDoctrine.Outcome.map π (X.evaluate a x) = evalM a (π c x)

/-- The macro motif `DeterministicSystem` induced by motif readout `obsM` and transition `evalM`. -/
def motifSystem
    {D : OutcomeDoctrine.{uSem}} {G : GeneratorRoster D} {O : ObservationDoctrine.{uSem, uSem} D}
    (M : D.Color → Type uM)
    (obsM : ∀ {c : D.Color} (i : O.Name c), M c → O.Value i)
    (evalM : ∀ {c : D.Color} (a : G.Generator c), M c → D.Outcome M a.1) :
    DeterministicSystem.{uSem, uSem, uM} D G O where
  State := M
  observe := fun i m => obsM i m
  evaluate := fun a m => evalM a m

/-- Every dynamically lumpable motif quotient `π : X ↠ M` defines a `SurjectiveCausalAbstraction`
from `X` onto `motifSystem M obsM evalM`. -/
def motifCausalAbstraction
    {D : OutcomeDoctrine.{uSem}} {G : GeneratorRoster D} {O : ObservationDoctrine.{uSem, uSem} D}
    {X : DeterministicSystem.{uSem, uSem, uS} D G O}
    {M : D.Color → Type uM} {π : ∀ c : D.Color, X.State c → M c}
    {obsM : ∀ {c : D.Color} (i : O.Name c), M c → O.Value i}
    {evalM : ∀ {c : D.Color} (a : G.Generator c), M c → D.Outcome M a.1}
    (hlump : IsDynamicallyLumpable X M π obsM evalM) :
    SurjectiveCausalAbstraction X (motifSystem M obsM evalM) where
  align := π
  obs_faithful := fun i x => (hlump.obs_factors i x).symm
  interchange_commute := fun a x => hlump.eval_factors a x
  surjective := hlump.surjective

/-- **Dynamical Lumpability Certifies Macro Motif `SameDynamicDecisionRegion`:**
for every dynamically lumpable motif quotient `π : X ↠ M`, `X` and `motifSystem M obsM evalM`
have canonically isomorphic minimal behavioral quotients and identical complete-signature ranges. -/
theorem lumpable_motif_sameDynamicDecisionRegion
    {D : OutcomeDoctrine.{uSem}} {G : GeneratorRoster D} {O : ObservationDoctrine.{uSem, uSem} D}
    {X : DeterministicSystem.{uSem, uSem, uS} D G O}
    {M : D.Color → Type uM} {π : ∀ c : D.Color, X.State c → M c}
    {obsM : ∀ {c : D.Color} (i : O.Name c), M c → O.Value i}
    {evalM : ∀ {c : D.Color} (a : G.Generator c), M c → D.Outcome M a.1}
    (hlump : IsDynamicallyLumpable X M π obsM evalM) :
    SameDynamicDecisionRegion X (motifSystem M obsM evalM) ∧
      ∀ c : D.Color,
        Set.range (completeSignature X c) =
          Set.range (completeSignature (motifSystem M obsM evalM) c) :=
  surjective_causalAbstraction_sameDynamicDecisionRegion (motifCausalAbstraction hlump)

/-- **Micro-to-Macro Preservation Lifting Theorem (`SameDynamicDecisionRegion` Lifting):**
if a base system `X` and an adapted system `Y` both factor via dynamically lumpable quotients onto
the same macro motif transition graph `M`, then `SameDynamicDecisionRegion X Y` holds and their
complete intervention signature ranges coincide identically. -/
theorem micro_preservation_lifts_to_macro_sameDynamicDecisionRegion
    {D : OutcomeDoctrine.{uSem}} {G : GeneratorRoster D} {O : ObservationDoctrine.{uSem, uSem} D}
    {X : DeterministicSystem.{uSem, uSem, uS} D G O}
    {Y : DeterministicSystem.{uSem, uSem, uS'} D G O}
    {M : D.Color → Type uM}
    {πX : ∀ c : D.Color, X.State c → M c} {πY : ∀ c : D.Color, Y.State c → M c}
    {obsM : ∀ {c : D.Color} (i : O.Name c), M c → O.Value i}
    {evalM : ∀ {c : D.Color} (a : G.Generator c), M c → D.Outcome M a.1}
    (hlX : IsDynamicallyLumpable X M πX obsM evalM)
    (hlY : IsDynamicallyLumpable Y M πY obsM evalM) :
    SameDynamicDecisionRegion X Y ∧
      ∀ c : D.Color, Set.range (completeSignature X c) = Set.range (completeSignature Y c) := by
  have hXM := lumpable_motif_sameDynamicDecisionRegion hlX
  have hYM := lumpable_motif_sameDynamicDecisionRegion hlY
  refine ⟨sameDynamicDecisionRegion_trans hXM.1 (sameDynamicDecisionRegion_symm hYM.1), fun c => ?_⟩
  exact (hXM.2 c).trans (hYM.2 c).symm

/-- Concrete single-color GLU readout deterministic system on `Fin n → ℝ` under additive residual
context edits `x ↦ x + δ` and binary threshold observation `τ < v ⬝ᵥ gluMatrix ψ Wg Wu Wd x`. -/
def gluReadoutSystem {m n p : ℕ} (ψ : ℝ → ℝ)
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (v : Fin p → ℝ) (τ : ℝ) :
    DeterministicSystem (residualDoctrine (Fin n → ℝ))
      (allWritesRoster (Fin n → ℝ)) (signObservation (Fin n → ℝ)) where
  State := fun _ => Fin n → ℝ
  observe := fun _ x =>
    @decide (τ < dotProduct v (gluMatrix ψ Wg Wu Wd x)) (Classical.propDecidable _)
  evaluate := fun {_} a x =>
    let δ : Fin n → ℝ := a.1
    OutcomeDoctrine.Outcome.live () () (x + δ)

/-- **Orthogonal LoRA Firewall Lifts to Macro Motif Behavioral Equivalence:**
for any rank-`r` `W_down` LoRA `(scale, B, A)` satisfying `Bᵀ *ᵥ v = 0`:
1. The symmetric bilinear interaction matrix `symBilinearMatrix` is identically preserved;
2. Every dynamically lumpable motif quotient `π` of the base GLU system remains dynamically
   lumpable onto the exact same macro motif system `M` after LoRA merging;
3. The base and LoRA-merged systems satisfy `SameDynamicDecisionRegion baseSys adaptedSys` and
   realize identical complete multi-turn intervention signature ranges. -/
theorem lora_firewall_lifts_to_motif_crystal {m n p r : ℕ}
    (ψ : ℝ → ℝ) (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (scale : ℝ) (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin m) ℝ)
    {v : Fin p → ℝ} (hker : Bᵀ.mulVec v = 0) (τ : ℝ)
    {M : (residualDoctrine (Fin n → ℝ)).Color → Type}
    {π : ∀ c, (gluReadoutSystem ψ Wg Wu Wd v τ).State c → M c}
    {obsM : ∀ {c} (i : (signObservation (Fin n → ℝ)).Name c),
      M c → (signObservation (Fin n → ℝ)).Value i}
    {evalM : ∀ {c} (a : (allWritesRoster (Fin n → ℝ)).Generator c),
      M c → (residualDoctrine (Fin n → ℝ)).Outcome M a.1}
    (hlump : IsDynamicallyLumpable (gluReadoutSystem ψ Wg Wu Wd v τ) M π obsM evalM) :
    let baseSys := gluReadoutSystem ψ Wg Wu Wd v τ
    let adaptedSys := gluReadoutSystem ψ Wg Wu (loraMerged Wd scale B A) v τ
    symBilinearMatrix Wg Wu (loraMerged Wd scale B A) v = symBilinearMatrix Wg Wu Wd v ∧
      IsDynamicallyLumpable adaptedSys M π obsM evalM ∧
      SameDynamicDecisionRegion baseSys adaptedSys ∧
      (∀ c, Set.range (completeSignature baseSys c) = Set.range (completeSignature adaptedSys c)) := by
  intro baseSys adaptedSys
  have hfw := symBilinearMatrix_loraWd_firewall Wg Wu Wd scale B A hker
  have hlump_adapted : IsDynamicallyLumpable adaptedSys M π obsM evalM := {
    surjective := hlump.surjective
    obs_factors := fun {c} i x => by
      have hread : dotProduct v (gluMatrix ψ Wg Wu (loraMerged Wd scale B A) x) =
          dotProduct v (gluMatrix ψ Wg Wu Wd x) := hfw.2 ψ x
      have hobs_eq : adaptedSys.observe i x = baseSys.observe i x := by
        dsimp only [adaptedSys, baseSys, gluReadoutSystem]
        simp only [hread]
      rw [hobs_eq]
      exact hlump.obs_factors i x
    eval_factors := fun {c} a x => hlump.eval_factors a x
  }
  have hlift := micro_preservation_lifts_to_macro_sameDynamicDecisionRegion hlump hlump_adapted
  exact ⟨hfw.1, hlump_adapted, hlift.1, hlift.2⟩

end MotifCrystalAndFirewallLifting

end

/-! ## Part 4: Space–Time–Holonomy Law of Reasoning -/

/-! ### Section 4.1: Continuous `O(1)`-Weight Bilinear Recurrent Parity Gate -/

section RecurrentBilinearGate

/-- Fixed 3-weight real bilinear recurrent transition `s' = s * (1 - 2 b) + b`. -/
def bilinearParityCell (s : ℝ) (b : ZMod 2) : ℝ :=
  s * (1 - 2 * (b.val : ℝ)) + (b.val : ℝ)

/-- Explicit bit cast `Fin 2 → ZMod 2`. -/
def fin2ToZMod2 (b : Fin 2) : ZMod 2 :=
  (b.val : ZMod 2)

private lemma bilinearParityCell_step_int (acc b : ZMod 2) :
    (if acc = 0 then (0 : ℤ) else 1) * (1 - 2 * (b.val : ℤ)) + (b.val : ℤ) =
      if acc + b = 0 then (0 : ℤ) else 1 := by
  fin_cases acc <;> fin_cases b <;> decide

private lemma bilinearParityCell_step_invariant (acc b : ZMod 2) :
    bilinearParityCell (if acc = 0 then 0 else 1) b =
      if acc + b = 0 then 0 else 1 := by
  unfold bilinearParityCell
  have h := congrArg (Int.cast (R := ℝ)) (bilinearParityCell_step_int acc b)
  push_cast at h
  simpa [apply_ite (Int.cast (R := ℝ))] using h

private lemma foldl_bilinearParityCell_aux (xs : List (ZMod 2)) (acc : ZMod 2) :
    xs.foldl bilinearParityCell (if acc = 0 then 0 else 1) =
      if acc + xs.sum = 0 then 0 else 1 := by
  induction xs generalizing acc with
  | nil => simp
  | cons b rest ih =>
    simp only [List.foldl_cons, List.sum_cons]
    rw [bilinearParityCell_step_invariant acc b, ih (acc + b), add_assoc]
    split_ifs <;> rfl

/-- **Continuous `O(1)`-Parameter Recurrent Parity Theorem:**
iterating the fixed real bilinear cell `bilinearParityCell` from state `0` over any length-`n`
bitstream `xs : List (ZMod 2)` outputs `0` iff `xs.sum = 0` and `1` iff `xs.sum = 1`. -/
theorem recurrent_bilinear_gate_parity (xs : List (ZMod 2)) :
    xs.foldl bilinearParityCell 0 = if xs.sum = 0 then 0 else 1 := by
  simpa using foldl_bilinearParityCell_aux xs 0

private lemma neg_one_pow_fin2_eq_zmod2 (b : Fin 2) :
    (-1 : ℤ) ^ b.val = if fin2ToZMod2 b = 0 then (1 : ℤ) else -1 := by
  fin_cases b <;> decide

private lemma zmod2_sign_mul (p q : ZMod 2) :
    (if p = 0 then (1 : ℤ) else -1) * (if q = 0 then (1 : ℤ) else -1) =
      if p + q = 0 then (1 : ℤ) else -1 := by
  fin_cases p <;> fin_cases q <;> decide

/-- Affine readout `1 - 2 * s_final` of the 3-weight recurrent cell equals `PARITY_n = walshChar univ`
identically for every `n : ℕ` and every `x : BoolCube n`. -/
theorem recurrent_bilinear_sign_eq_walsh_parity {n : ℕ} (x : BoolCube n) :
    let stream : List (ZMod 2) := (List.finRange n).map (fun i => fin2ToZMod2 (x i))
    1 - 2 * (stream.foldl bilinearParityCell 0) = walshChar Finset.univ x := by
  intro stream
  rw [recurrent_bilinear_gate_parity stream]
  have hsum_eq : stream.sum = ∑ i : Fin n, fin2ToZMod2 (x i) := by
    dsimp [stream]
    exact (Fin.sum_univ_def (fun i => fin2ToZMod2 (x i))).symm
  rw [hsum_eq]
  unfold walshChar
  have hprod : (∏ i : Fin n, (-1 : ℝ) ^ (x i).val) =
      (-1 : ℝ) ^ (∑ i : Fin n, (x i).val) := by
    induction (Finset.univ : Finset (Fin n)) using Finset.induction_on with
    | empty => simp
    | @insert a s ha ih => rw [Finset.prod_insert ha, Finset.sum_insert ha, pow_add, ih]
  rw [hprod]
  have hite : ∀ S : Finset (Fin n),
      (-1 : ℝ) ^ (∑ i ∈ S, (x i).val) =
        if (∑ i ∈ S, fin2ToZMod2 (x i)) = 0 then 1 else -1 := by
    intro S
    induction S using Finset.induction_on with
    | empty => simp
    | @insert a s ha ih =>
      rw [Finset.sum_insert ha, Finset.sum_insert ha, pow_add, ih]
      have h1 := congrArg (Int.cast (R := ℝ)) (neg_one_pow_fin2_eq_zmod2 (x a))
      push_cast at h1
      have h2 := congrArg (Int.cast (R := ℝ))
        (zmod2_sign_mul (fin2ToZMod2 (x a)) (∑ i ∈ s, fin2ToZMod2 (x i)))
      push_cast at h2
      rw [h1, h2]
  rw [hite Finset.univ]
  by_cases hz : (∑ i : Fin n, fin2ToZMod2 (x i)) = 0
  · simp [hz]
  · simp [hz]; norm_num

end RecurrentBilinearGate

/-! ### Section 4.2: Depth-2 Parallel Width-`n` Threshold Collapse vs. Depth-1 Wall -/

section Depth2ThresholdCollapse

/-- **Alternating Hamming-Step Telescoping Law:**
for every `n : ℕ` and `w ≤ n`,
`1 + 2 * ∑_{j=0}^{n-1} (-1)^{j+1} 𝕀[j + 1 ≤ w] = (-1)^w`. -/
theorem depth2_hamming_steps_compute_parity (n w : ℕ) (hw : w ≤ n) :
    (1 : ℝ) + 2 * (∑ j ∈ Finset.range n, (-1 : ℝ) ^ (j + 1) * (if j + 1 ≤ w then (1 : ℝ) else 0)) =
      (-1 : ℝ) ^ w := by
  induction n generalizing w with
  | zero =>
    have hw0 : w = 0 := by omega
    subst hw0; simp
  | succ n ih =>
    rw [Finset.sum_range_succ]
    rcases Nat.of_le_succ hw with hle | rfl
    · have hnot : ¬ (n + 1 ≤ w) := by omega
      rw [if_neg hnot, mul_zero, add_zero]
      exact ih w hle
    · have hprev :
          (∑ j ∈ Finset.range n, (-1 : ℝ) ^ (j + 1) * (if j + 1 ≤ n + 1 then (1 : ℝ) else 0)) =
          ∑ j ∈ Finset.range n, (-1 : ℝ) ^ (j + 1) * (if j + 1 ≤ n then (1 : ℝ) else 0) := by
        refine Finset.sum_congr rfl fun j hj => ?_
        have hjn : j < n := Finset.mem_range.mp hj
        have h1 : j + 1 ≤ n + 1 := by omega
        have h2 : j + 1 ≤ n := by omega
        rw [if_pos h1, if_pos h2]
      rw [hprev, if_pos le_rfl, mul_one, mul_add]
      have hbase := ih n le_rfl
      rw [pow_succ]
      linarith

/-- **Depth-2 Linear-Width Threshold Realization vs. Depth-1 Unbounded-Weight Impossibility:**
on `BoolCube n` (`n ≥ 1`):
1. No real linear combination of Walsh characters of degree `< n` can sign-represent
   `walshChar Finset.univ`;
2. `n` linear threshold step gates `𝕀[∑_i x_i ≥ j + 1]` combined with alternating weights
   `2 (-1)^{j+1}` reproduce `walshChar Finset.univ x` identically on all `2^n` inputs. -/
theorem depth1_wall_vs_depth2_linear_width_collapse {n : ℕ} (_hn : 1 ≤ n) :
    (¬ ∃ c : Finset (Fin n) → ℝ,
        c Finset.univ = 0 ∧
        ∀ x : BoolCube n,
          0 < walshChar Finset.univ x * (∑ S : Finset (Fin n), c S * walshChar S x)) ∧
    (∀ x : BoolCube n,
      (1 : ℝ) + 2 * (∑ j ∈ Finset.range n,
        (-1 : ℝ) ^ (j + 1) * (if j + 1 ≤ ∑ i : Fin n, (x i).val then (1 : ℝ) else 0)) =
      walshChar Finset.univ x) := by
  refine ⟨?_, fun x => ?_⟩
  · rintro ⟨c, hc0, hsign⟩
    refine minsky_papert_parity_unbounded_weight_degree_wall c ?_ hsign
    intro S hcard
    have hSu : S = Finset.univ := Finset.eq_univ_of_card S (by simpa using hcard)
    subst hSu
    exact hc0
  · have hw_le : (∑ i : Fin n, (x i).val) ≤ n := by
      calc (∑ i : Fin n, (x i).val)
          ≤ ∑ _i : Fin n, 1 := Finset.sum_le_sum fun i _ => Nat.le_of_lt_succ (x i).isLt
        _ = n := by simp
    rw [depth2_hamming_steps_compute_parity n _ hw_le]
    unfold walshChar
    symm
    induction (Finset.univ : Finset (Fin n)) using Finset.induction_on with
    | empty => simp
    | @insert a s ha ih => rw [Finset.prod_insert ha, Finset.sum_insert ha, pow_add, ih]

end Depth2ThresholdCollapse

/-! ### Section 4.3: Causal-Cone Minimum Thinking-Time Lower Bounds -/

section CausalConeStepBounds

/-- `T`-step causal receptive cone `B_N(v₀, T)` of a local message-passing / recurrent step
with 1-step dependency neighborhood `N : V → Finset V`. -/
def causalCone {V : Type*} [DecidableEq V] (N : V → Finset V) : ℕ → V → Finset V
  | 0, v₀ => {v₀}
  | t + 1, v₀ => (causalCone N t v₀).biUnion N

/-- **Causal-Cone Parity Blindness:**
if a computation `F` depends only on coordinates inside `cone : Finset (Fin n)` and at least one
coordinate `u ∉ cone` lies outside `cone`, then flipping `u` leaves `F` unchanged while inverting
global `ZMod 2` parity. -/
theorem causal_cone_parity_blindness {n : ℕ}
    (cone : Finset (Fin n)) (u : Fin n) (hu : u ∉ cone)
    (F : (Fin n → ZMod 2) → ℝ)
    (hloc : ∀ x y : Fin n → ZMod 2, (∀ i ∈ cone, x i = y i) → F x = F y)
    (x : Fin n → ZMod 2) :
    ∃ y : Fin n → ZMod 2, F x = F y ∧ (∑ i : Fin n, x i) ≠ (∑ i : Fin n, y i) := by
  let y : Fin n → ZMod 2 := Function.update x u (x u + 1)
  refine ⟨y, hloc x y (fun i hi => ?_), ?_⟩
  · have hne : i ≠ u := fun hEq => hu (hEq ▸ hi)
    simp [y, hne]
  · intro hsum_eq
    have hx_split := (Finset.add_sum_erase Finset.univ x (Finset.mem_univ u)).symm
    have hy_split := (Finset.add_sum_erase Finset.univ y (Finset.mem_univ u)).symm
    have her_eq : (∑ i ∈ Finset.univ.erase u, y i) = ∑ i ∈ Finset.univ.erase u, x i := by
      refine Finset.sum_congr rfl fun i hi => ?_
      simp [y, Finset.ne_of_mem_erase hi]
    rw [hx_split, hy_split, her_eq] at hsum_eq
    simp only [y, Function.update_self] at hsum_eq
    have h10 : (1 : ZMod 2) = 0 := by
      have h := add_right_cancel hsum_eq
      exact add_left_cancel (a := x u) (by simpa [add_zero] using h.symm)
    exact (by decide : (1 : ZMod 2) ≠ 0) h10

/-- **Complete Causal-Cone Tseitin `H¹` Indistinguishability:**
Let `(ep0, ep1)` be any finite graph admitting a `root`-directed spanning tree `(depth, pEdge)`.
If a verifier's causal cone `cone : Finset V` omits `root ∉ cone`, then for every local charge
observation `q_obs : V → ZMod 2`, there exist both a globally satisfiable Tseitin charge vector
`q_sat` and a globally unsatisfiable Tseitin charge vector `q_unsat` agreeing identically with
`q_obs` on `cone`. -/
theorem causal_cone_tseitin_complete_indistinguishability {V E : Type*}
    [Fintype V] [Fintype E] [DecidableEq V] [DecidableEq E]
    (ep0 ep1 : E → V) (root : V) (depth : V → ℕ) (pEdge : V → E)
    (hroot : depth root = 0)
    (hpos : ∀ v : V, v ≠ root → 0 < depth v)
    (hchild : ∀ v : V, v ≠ root →
      (ep0 (pEdge v) = v ∧ depth (ep1 (pEdge v)) < depth v) ∨
      (ep1 (pEdge v) = v ∧ depth (ep0 (pEdge v)) < depth v))
    (hinj : ∀ u w : V, u ≠ root → w ≠ root → pEdge u = pEdge w → u = w)
    (cone : Finset V) (hmiss : root ∉ cone) (q_obs : V → ZMod 2) :
    ∃ q_sat q_unsat : V → ZMod 2,
      (∀ v ∈ cone, q_sat v = q_obs v ∧ q_unsat v = q_obs v) ∧
      (∃ x : E → ZMod 2, ∀ v : V, tseitinNodeParity ep0 ep1 x v = q_sat v) ∧
      ¬ (∃ x : E → ZMod 2, ∀ v : V, tseitinNodeParity ep0 ep1 x v = q_unsat v) := by
  obtain ⟨x_sol, hx_nonroot⟩ :=
    tseitin_spanning_tree_delete_root_satisfiable ep0 ep1 root depth pEdge
      hroot hpos hchild hinj q_obs
  let q_sat : V → ZMod 2 := fun v => tseitinNodeParity ep0 ep1 x_sol v
  let q_unsat : V → ZMod 2 := Function.update q_sat root (q_sat root + 1)
  refine ⟨q_sat, q_unsat, ?_, ⟨x_sol, fun _ => rfl⟩, ?_⟩
  · intro v hv_cone
    have hne : v ≠ root := fun hEq => hmiss (hEq ▸ hv_cone)
    have hsat_v : q_sat v = q_obs v := hx_nonroot v hne
    have hunsat_v : q_unsat v = q_sat v := by simp [q_unsat, hne]
    exact ⟨hsat_v, hunsat_v.trans hsat_v⟩
  · rintro ⟨x, hx⟩
    refine tseitin_odd_charge_unsat ep0 ep1 q_unsat ?_ x hx
    have hsum_sat : (∑ v : V, q_sat v) = 0 := tseitin_coboundary_sum_zero ep0 ep1 x_sol
    have hsat_split := (Finset.add_sum_erase Finset.univ q_sat (Finset.mem_univ root)).symm
    have hunsat_split := (Finset.add_sum_erase Finset.univ q_unsat (Finset.mem_univ root)).symm
    have her_eq : (∑ v ∈ Finset.univ.erase root, q_unsat v) =
        ∑ v ∈ Finset.univ.erase root, q_sat v := by
      refine Finset.sum_congr rfl fun v hv => ?_
      simp [q_unsat, Finset.ne_of_mem_erase hv]
    rw [hunsat_split, her_eq]
    simp only [q_unsat, Function.update_self]
    rw [hsat_split] at hsum_sat
    linear_combination hsum_sat

end CausalConeStepBounds

/-! ## Part 5: Commitment Kinematics & Training-Axis Hybrid Calculus -/

/-! ### Section 5.1: Exact Three-Term Hybrid Decomposition -/

section ThreeTermDecomposition

variable {Z B : Type*} [AddCommGroup Z]

/-- **Term 1:** persistent update-rule / data difference within the primed configuration. -/
def term1 (F F' : ℕ → B → Z → Z) (b' : ℕ → B) (z' : ℕ → Z) (t : ℕ) : Z :=
  F' t (b' t) (z' t) - F t (b' t) (z' t)

/-- **Term 2:** discrete configuration-change event value evaluated at the primed state. -/
def term2 (F : ℕ → B → Z → Z) (b b' : ℕ → B) (z' : ℕ → Z) (t : ℕ) : Z :=
  F t (b' t) (z' t) - F t (b t) (z' t)

/-- **Term 3:** smooth state propagation within the base configuration. -/
def term3 (F : ℕ → B → Z → Z) (b : ℕ → B) (z z' : ℕ → Z) (t : ℕ) : Z :=
  F t (b t) (z' t) - F t (b t) (z t)

/-- **Exact Three-Term Hybrid Identity:**
`z'_{t+1} - z_{t+1} = term1 + term2 + term3` with zero algebraic residual. -/
theorem three_term_decomposition
    (F F' : ℕ → B → Z → Z) (b b' : ℕ → B) (z z' : ℕ → Z) (t : ℕ)
    (hz : z (t + 1) = F t (b t) (z t))
    (hz' : z' (t + 1) = F' t (b' t) (z' t)) :
    z' (t + 1) - z (t + 1) =
      term1 F F' b' z' t + term2 F b b' z' t + term3 F b z z' t := by
  rw [hz, hz']
  unfold term1 term2 term3
  abel

/-- Residual-zero form of the three-term hybrid identity. -/
theorem three_term_residual_zero
    (F F' : ℕ → B → Z → Z) (b b' : ℕ → B) (z z' : ℕ → Z) (t : ℕ)
    (hz : z (t + 1) = F t (b t) (z t))
    (hz' : z' (t + 1) = F' t (b' t) (z' t)) :
    (z' (t + 1) - z (t + 1)) -
      (term1 F F' b' z' t + term2 F b b' z' t + term3 F b z z' t) = 0 := by
  rw [three_term_decomposition F F' b b' z z' t hz hz', sub_self]

/-- Under a shared update rule (`F' = F`), Term 1 vanishes identically. -/
@[simp] theorem term1_eq_zero_same_recipe
    (F : ℕ → B → Z → Z) (b' : ℕ → B) (z' : ℕ → Z) (t : ℕ) :
    term1 F F b' z' t = 0 :=
  sub_self _

/-- Under a shared update rule (`F' = F`), the trajectory difference is exact `term2 + term3`. -/
theorem two_term_decomposition_same_recipe
    (F : ℕ → B → Z → Z) (b b' : ℕ → B) (z z' : ℕ → Z) (t : ℕ)
    (hz : z (t + 1) = F t (b t) (z t))
    (hz' : z' (t + 1) = F t (b' t) (z' t)) :
    z' (t + 1) - z (t + 1) = term2 F b b' z' t + term3 F b z z' t := by
  have h := three_term_decomposition F F b b' z z' t hz hz'
  simpa using h

/-- Whenever the configuration labels agree at step `t`, Term 2 vanishes identically. -/
theorem term2_eq_zero_of_same_config
    (F : ℕ → B → Z → Z) (b b' : ℕ → B) (z' : ℕ → Z) (t : ℕ)
    (hb : b' t = b t) :
    term2 F b b' z' t = 0 := by
  unfold term2
  rw [hb, sub_self]

/-- Whenever the states agree at step `t`, Term 3 vanishes identically. -/
theorem term3_eq_zero_of_same_state
    (F : ℕ → B → Z → Z) (b : ℕ → B) (z z' : ℕ → Z) (t : ℕ)
    (hz : z' t = z t) :
    term3 F b z z' t = 0 := by
  unfold term3
  rw [hz, sub_self]

omit [AddCommGroup Z] in
/-- **Counterfactual Twin Identity:** under a shared recipe and shared initialization, matching
configuration schedules across `[0, T)` force identical trajectories across `[0, T]`. -/
theorem trajectory_eq_of_same_init_and_configs
    (F : ℕ → B → Z → Z) (b b' : ℕ → B) (z z' : ℕ → Z) (T : ℕ)
    (hz : ∀ t < T, z (t + 1) = F t (b t) (z t))
    (hz' : ∀ t < T, z' (t + 1) = F t (b' t) (z' t))
    (h0 : z' 0 = z 0)
    (hcfg : ∀ t < T, b' t = b t) :
    ∀ t ≤ T, z' t = z t := by
  intro t
  induction t with
  | zero =>
      intro _
      exact h0
  | succ t ih =>
      intro ht
      have hlt : t < T := Nat.lt_of_succ_le ht
      rw [hz' t hlt, hz t hlt, hcfg t hlt, ih (Nat.le_of_lt hlt)]

/-- **Exact Event-Localization Principle (`first_divergence_is_pure_term2`):**
Under a shared recipe (`F' = F`) and shared initialization (`z' 0 = z 0`), if two trajectories
differ at step `T`, then at the earliest divergence step `t < T`:
1. the trajectories agree through step `t`;
2. a configuration switch occurred at `t` (`b' t ≠ b t`);
3. Term 3 vanishes (`term3 = 0`); and
4. the entire divergence equals the nonzero configuration-event value `term2 F b b' z' t`. -/
theorem first_divergence_is_pure_term2
    (F : ℕ → B → Z → Z) (b b' : ℕ → B) (z z' : ℕ → Z) (T : ℕ)
    (hz : ∀ t < T, z (t + 1) = F t (b t) (z t))
    (hz' : ∀ t < T, z' (t + 1) = F t (b' t) (z' t))
    (h0 : z' 0 = z 0)
    (hne : z' T ≠ z T) :
    ∃ t < T,
      (∀ s ≤ t, z' s = z s) ∧
      b' t ≠ b t ∧
      term3 F b z z' t = 0 ∧
      z' (t + 1) - z (t + 1) = term2 F b b' z' t ∧
      term2 F b b' z' t ≠ 0 := by
  classical
  have hex : ∃ s, s ≤ T ∧ z' s ≠ z s := ⟨T, le_rfl, hne⟩
  let s₀ := Nat.find hex
  have hs₀ : s₀ ≤ T ∧ z' s₀ ≠ z s₀ := Nat.find_spec hex
  have hs₀_pos : 0 < s₀ := by
    by_contra hzero
    have : s₀ = 0 := Nat.eq_zero_of_not_pos hzero
    rw [this] at hs₀
    exact hs₀.2 h0
  let t := s₀ - 1
  have ht_succ : t + 1 = s₀ := Nat.sub_add_cancel hs₀_pos
  have ht_lt : t < T := by omega
  have hagree : ∀ s ≤ t, z' s = z s := by
    intro s hs
    have hslt : s < s₀ := by omega
    by_contra hdiff
    exact Nat.find_min hex hslt ⟨by omega, hdiff⟩
  have hzt : z' t = z t := hagree t le_rfl
  have ht3 : term3 F b z z' t = 0 := term3_eq_zero_of_same_state F b z z' t hzt
  have hdecomp : z' (t + 1) - z (t + 1) = term2 F b b' z' t := by
    rw [two_term_decomposition_same_recipe F b b' z z' t (hz t ht_lt) (hz' t ht_lt), ht3,
      add_zero]
  have ht2_ne : term2 F b b' z' t ≠ 0 := by
    rw [← hdecomp, ht_succ]
    exact sub_ne_zero.mpr hs₀.2
  have hb_ne : b' t ≠ b t := by
    intro hbeq
    exact ht2_ne (term2_eq_zero_of_same_config F b b' z' t hbeq)
  exact ⟨t, ht_lt, hagree, hb_ne, ht3, hdecomp, ht2_ne⟩

end ThreeTermDecomposition

/-! ### Section 5.2: Per-Row Term-2 Support Localization for Factored Bilinear Trainers -/

section FactoredRowSupport

/-- One factored `E`-matrix gradient step `E ← E - η (G Uᵀ)` where
`G = invV * (P(E, U) - target)`. -/
def factoredStepE {V d : ℕ}
    (P : (Fin V → Fin d → ℝ) → (Fin d → Fin V → ℝ) → Fin V → Fin V → ℝ)
    (η invV : ℝ) (target : Fin V → Fin V → ℝ)
    (E : Fin V → Fin d → ℝ) (U : Fin d → Fin V → ℝ) :
    Fin V → Fin d → ℝ :=
  fun r j => E r j - η * ∑ k : Fin V, (invV * (P E U r k - target r k)) * U j k

/-- **Exact Term-2 Cancellation Identity on Factored `E`-Updates:**
the nonlinear probability matrix `P(E, U)` cancels identically in `term2`. -/
theorem factored_term2E_eq {V d : ℕ}
    (P : (Fin V → Fin d → ℝ) → (Fin d → Fin V → ℝ) → Fin V → Fin V → ℝ)
    (η invV : ℝ) (target target' : Fin V → Fin V → ℝ)
    (E : Fin V → Fin d → ℝ) (U : Fin d → Fin V → ℝ)
    (r : Fin V) (j : Fin d) :
    factoredStepE P η invV target' E U r j - factoredStepE P η invV target E U r j =
      η * invV * ∑ k : Fin V, (target' r k - target r k) * U j k := by
  unfold factoredStepE
  have hdiff :
      (∑ k : Fin V, (invV * (P E U r k - target r k)) * U j k) -
        (∑ k : Fin V, (invV * (P E U r k - target' r k)) * U j k) =
      invV * ∑ k : Fin V, (target' r k - target r k) * U j k := by
    rw [← Finset.sum_sub_distrib, Finset.mul_sum]
    refine Finset.sum_congr rfl ?_
    intro k _
    ring
  calc
    (E r j - η * ∑ k : Fin V, (invV * (P E U r k - target' r k)) * U j k) -
        (E r j - η * ∑ k : Fin V, (invV * (P E U r k - target r k)) * U j k)
      = η * ((∑ k : Fin V, (invV * (P E U r k - target r k)) * U j k) -
          (∑ k : Fin V, (invV * (P E U r k - target' r k)) * U j k)) := by ring
    _ = η * (invV * ∑ k : Fin V, (target' r k - target r k) * U j k) := by rw [hdiff]
    _ = η * invV * ∑ k : Fin V, (target' r k - target r k) * U j k := by ring

/-- **Row-Support Localization:**
any row `r` whose target distribution is unchanged has identically zero Term-2 update on `E`. -/
theorem factored_term2E_zero_off_support {V d : ℕ}
    (P : (Fin V → Fin d → ℝ) → (Fin d → Fin V → ℝ) → Fin V → Fin V → ℝ)
    (η invV : ℝ) (target target' : Fin V → Fin V → ℝ)
    (E : Fin V → Fin d → ℝ) (U : Fin d → Fin V → ℝ)
    (r : Fin V) (hrow : ∀ k : Fin V, target' r k = target r k) (j : Fin d) :
    factoredStepE P η invV target' E U r j - factoredStepE P η invV target E U r j = 0 := by
  rw [factored_term2E_eq]
  have hsum : (∑ k : Fin V, (target' r k - target r k) * U j k) = 0 := by
    apply Finset.sum_eq_zero
    intro k _
    rw [hrow k, sub_self, zero_mul]
  rw [hsum, mul_zero]

end FactoredRowSupport

/-! ### Section 5.3: Margin Gauge Invariance & Direction-Free Exceedance -/

section MarginAndExceedance

/-- Signed logit margin `m_{xab} = Z[x, a] - Z[x, b]`. -/
def margin {V : ℕ} (Z : Fin V → Fin V → ℝ) (x a b : Fin V) : ℝ :=
  Z x a - Z x b

/-- Per-row additive gauge shift `(rowShift Z κ)[r, k] = Z[r, k] + κ[r]`. -/
def rowShift {V : ℕ} (Z : Fin V → Fin V → ℝ) (κ : Fin V → ℝ) : Fin V → Fin V → ℝ :=
  fun r k => Z r k + κ r

/-- Signed margins are invariant under arbitrary per-row additive shifts. -/
theorem margin_gauge_invariant {V : ℕ} (Z : Fin V → Fin V → ℝ) (κ : Fin V → ℝ)
    (x a b : Fin V) :
    margin (rowShift Z κ) x a b = margin Z x a b := by
  unfold margin rowShift
  ring

/-- Equal keys produce identically zero signed margin. -/
@[simp] theorem margin_same_key_zero {V : ℕ} (Z : Fin V → Fin V → ℝ) (x a : Fin V) :
    margin Z x a a = 0 :=
  sub_self _

/-- Direction-free exceedance `exc = |m| / band`. -/
noncomputable def exceedance (m band : ℝ) : ℝ :=
  |m| / band

theorem exceedance_nonneg (m : ℝ) {band : ℝ} (hb : 0 < band) :
    0 ≤ exceedance m band :=
  div_nonneg (abs_nonneg m) (le_of_lt hb)

theorem exceedance_ge_one_iff (m : ℝ) {band : ℝ} (hb : 0 < band) :
    1 ≤ exceedance m band ↔ band ≤ |m| := by
  unfold exceedance
  rw [one_le_div hb]

theorem exceedance_ge_half_iff (m : ℝ) {band : ℝ} (hb : 0 < band) :
    (1 / 2 : ℝ) ≤ exceedance m band ↔ band / 2 ≤ |m| := by
  unfold exceedance
  rw [div_le_div_iff₀ (by norm_num : (0 : ℝ) < 2) hb]
  constructor <;> intro h <;> linarith

/-- Direction-free exceedance is invariant under per-row additive gauge shifts. -/
theorem exceedance_gauge_invariant {V : ℕ} (Z : Fin V → Fin V → ℝ) (κ : Fin V → ℝ)
    (x a b : Fin V) (band : ℝ) :
    exceedance (margin (rowShift Z κ) x a b) band = exceedance (margin Z x a b) band := by
  rw [margin_gauge_invariant]

end MarginAndExceedance

/-! ### Section 5.4: Exact `tau_commit` Onset Characterization & Status Trichotomy -/

section TauCommit

/-- Durability predicate on a finite knot schedule `Fin (n + 1)`: `exc` remains `≥ θ` from knot `i`
through the end of the schedule. -/
def IsDurableFrom {n : ℕ} (exc : Fin (n + 1) → ℝ) (θ : ℝ) (i : Fin (n + 1)) : Prop :=
  ∀ j : Fin (n + 1), i ≤ j → θ ≤ exc j

/-- Exact specification of `τ_commit`: the earliest knot from which `exc` stays durably `≥ θ`. -/
def IsTauCommit {n : ℕ} (exc : Fin (n + 1) → ℝ) (θ : ℝ) (τ : Fin (n + 1)) : Prop :=
  IsDurableFrom exc θ τ ∧ ∀ i : Fin (n + 1), IsDurableFrom exc θ i → τ ≤ i

/-- **Endpoint Criterion for Durability:**
on `Fin (n + 1)`, a durable crossing exists iff `θ ≤ exc (Fin.last n)`. -/
theorem exists_durable_iff_last {n : ℕ} (exc : Fin (n + 1) → ℝ) (θ : ℝ) :
    (∃ i : Fin (n + 1), IsDurableFrom exc θ i) ↔ θ ≤ exc (Fin.last n) := by
  constructor
  · rintro ⟨i, hi⟩
    exact hi (Fin.last n) (Fin.le_last i)
  · intro hlast
    refine ⟨Fin.last n, ?_⟩
    intro j hj
    have heq : j = Fin.last n := le_antisymm (Fin.le_last j) hj
    simpa [heq] using hlast

/-- Uniqueness of `τ_commit`. -/
theorem isTauCommit_unique {n : ℕ} {exc : Fin (n + 1) → ℝ} {θ : ℝ} {τ₁ τ₂ : Fin (n + 1)}
    (h1 : IsTauCommit exc θ τ₁) (h2 : IsTauCommit exc θ τ₂) :
    τ₁ = τ₂ :=
  le_antisymm (h1.2 τ₂ h2.1) (h2.2 τ₁ h1.1)

/-- **Sharp Adjacent-Bracket Onset Characterization:**
a knot `τ` is `τ_commit` iff `exc` is durably `≥ θ` from `τ` onward and, whenever `τ > 0`, the
immediately preceding knot satisfies `exc (τ - 1) < θ`. -/
theorem isTauCommit_iff_durable_and_pred_lt {n : ℕ} (exc : Fin (n + 1) → ℝ) (θ : ℝ)
    (τ : Fin (n + 1)) :
    IsTauCommit exc θ τ ↔
      IsDurableFrom exc θ τ ∧ ∀ h : 0 < τ.val, exc ⟨τ.val - 1, by omega⟩ < θ := by
  constructor
  · rintro ⟨hdur, hmin⟩
    refine ⟨hdur, ?_⟩
    intro hpos
    let p : Fin (n + 1) := ⟨τ.val - 1, by omega⟩
    by_contra hge
    push Not at hge
    have hpdur : IsDurableFrom exc θ p := by
      intro j hj
      by_cases hjp : j = p
      · simpa [hjp] using hge
      · have hτj : τ ≤ j := by
          change τ.val ≤ j.val
          have hpj : p.val ≤ j.val := hj
          have hne : j.val ≠ p.val := fun hval => hjp (Fin.ext hval)
          change τ.val - 1 ≤ j.val at hpj
          change j.val ≠ τ.val - 1 at hne
          omega
        exact hdur j hτj
    have hτle : τ ≤ p := hmin p hpdur
    change τ.val ≤ τ.val - 1 at hτle
    omega
  · rintro ⟨hdur, hpred⟩
    refine ⟨hdur, ?_⟩
    intro i hidur
    by_contra hnot
    have hilt : i.val < τ.val := Nat.lt_of_not_ge hnot
    have hpos : 0 < τ.val := by omega
    have hile : i ≤ ⟨τ.val - 1, by omega⟩ := by
      change i.val ≤ τ.val - 1
      omega
    have hge : θ ≤ exc ⟨τ.val - 1, by omega⟩ := hidur ⟨τ.val - 1, by omega⟩ hile
    exact not_lt_of_ge hge (hpred hpos)

/-- `τ_commit = 0` iff `exc` is `≥ θ` at every knot of the schedule. -/
theorem isTauCommit_zero_iff {n : ℕ} (exc : Fin (n + 1) → ℝ) (θ : ℝ) :
    IsTauCommit exc θ 0 ↔ ∀ j : Fin (n + 1), θ ≤ exc j := by
  rw [isTauCommit_iff_durable_and_pred_lt]
  constructor
  · rintro ⟨hdur, _⟩ j
    exact hdur j (Fin.zero_le j)
  · intro hall
    refine ⟨fun j _ => hall j, fun h => by simp at h⟩

/-- Whenever `θ ≤ exc (Fin.last n)`, there exists a unique `τ_commit : Fin (n + 1)`. -/
theorem exists_unique_tauCommit_of_last {n : ℕ} (exc : Fin (n + 1) → ℝ) (θ : ℝ)
    (hlast : θ ≤ exc (Fin.last n)) :
    ∃! τ : Fin (n + 1), IsTauCommit exc θ τ := by
  classical
  let S : Finset (Fin (n + 1)) := Finset.univ.filter (fun i => IsDurableFrom exc θ i)
  have hne : S.Nonempty := by
    refine ⟨Fin.last n, Finset.mem_filter.mpr ⟨Finset.mem_univ _, ?_⟩⟩
    intro j hj
    have heq : j = Fin.last n := le_antisymm (Fin.le_last j) hj
    simpa [heq] using hlast
  let τ := S.min' hne
  have hτ_mem : τ ∈ S := Finset.min'_mem S hne
  have hτ_spec : IsTauCommit exc θ τ := by
    refine ⟨(Finset.mem_filter.mp hτ_mem).2, ?_⟩
    intro i hi
    exact Finset.min'_le S i (Finset.mem_filter.mpr ⟨Finset.mem_univ i, hi⟩)
  exact ⟨τ, hτ_spec, fun τ' hτ' => isTauCommit_unique hτ' hτ_spec⟩

/-- The three exhaustive commitment statuses on a finite knot schedule. -/
inductive CommitmentStatus (n : ℕ) where
  | realized (τ : Fin (n + 1))
  | flicker
  | rightCensored
  deriving DecidableEq

/-- Canonical classification of a finite exceedance schedule into `realized τ`, `flicker`, or
`rightCensored`. -/
noncomputable def classifyCommitment {n : ℕ} (exc : Fin (n + 1) → ℝ) (θ : ℝ) :
    CommitmentStatus n := by
  classical
  exact
    if hlast : θ ≤ exc (Fin.last n) then
      .realized (Classical.choose (exists_unique_tauCommit_of_last exc θ hlast))
    else if _ : ∃ i : Fin (n + 1), θ ≤ exc i then
      .flicker
    else
      .rightCensored

theorem classifyCommitment_eq_realized_iff {n : ℕ} (exc : Fin (n + 1) → ℝ) (θ : ℝ)
    (τ : Fin (n + 1)) :
    classifyCommitment exc θ = .realized τ ↔ IsTauCommit exc θ τ := by
  classical
  unfold classifyCommitment
  split_ifs with hlast hcross
  · constructor
    · intro h
      injection h with hEq
      subst hEq
      exact (Classical.choose_spec (exists_unique_tauCommit_of_last exc θ hlast)).1
    · intro hτ
      congr 1
      exact isTauCommit_unique
        (Classical.choose_spec (exists_unique_tauCommit_of_last exc θ hlast)).1 hτ
  · constructor
    · intro h; cases h
    · intro hτ
      exact absurd (hτ.1 (Fin.last n) (Fin.le_last τ)) hlast
  · constructor
    · intro h; cases h
    · intro hτ
      exact absurd (hτ.1 (Fin.last n) (Fin.le_last τ)) hlast

theorem classifyCommitment_eq_flicker_iff {n : ℕ} (exc : Fin (n + 1) → ℝ) (θ : ℝ) :
    classifyCommitment exc θ = .flicker ↔
      exc (Fin.last n) < θ ∧ ∃ i : Fin (n + 1), θ ≤ exc i := by
  classical
  unfold classifyCommitment
  split_ifs with hlast hcross
  · constructor
    · intro h; cases h
    · rintro ⟨hlt, _⟩; exact absurd hlast (not_le_of_gt hlt)
  · exact ⟨fun _ => ⟨lt_of_not_ge hlast, hcross⟩, fun _ => rfl⟩
  · constructor
    · intro h; cases h
    · rintro ⟨_, hex⟩; exact absurd hex hcross

theorem classifyCommitment_eq_rightCensored_iff {n : ℕ} (exc : Fin (n + 1) → ℝ) (θ : ℝ) :
    classifyCommitment exc θ = .rightCensored ↔ ∀ i : Fin (n + 1), exc i < θ := by
  classical
  unfold classifyCommitment
  split_ifs with hlast hcross
  · constructor
    · intro h; cases h
    · intro hall; exact absurd hlast (not_le_of_gt (hall (Fin.last n)))
  · constructor
    · intro h; cases h
    · intro hall
      rcases hcross with ⟨i, hi⟩
      exact absurd hi (not_le_of_gt (hall i))
  · constructor
    · intro _ i
      by_contra hge
      push Not at hge
      exact hcross ⟨i, hge⟩
    · intro _; rfl

/-- **Monotone Durability:** a monotone exceedance trajectory can never `flicker`. -/
theorem monotone_no_flicker {n : ℕ} {exc : Fin (n + 1) → ℝ} (hmono : Monotone exc) (θ : ℝ) :
    classifyCommitment exc θ ≠ .flicker := by
  intro hf
  rw [classifyCommitment_eq_flicker_iff] at hf
  rcases hf with ⟨hlt, i, hi⟩
  exact not_lt_of_ge (le_trans hi (hmono (Fin.le_last i))) hlt

/-- On a monotone exceedance trajectory, `τ_commit` coincides with the first crossing knot. -/
theorem monotone_isTauCommit_iff_first_crossing {n : ℕ} {exc : Fin (n + 1) → ℝ}
    (hmono : Monotone exc) (θ : ℝ) (τ : Fin (n + 1)) :
    IsTauCommit exc θ τ ↔ θ ≤ exc τ ∧ ∀ i < τ, exc i < θ := by
  rw [isTauCommit_iff_durable_and_pred_lt]
  constructor
  · rintro ⟨hdur, hpred⟩
    refine ⟨hdur τ le_rfl, ?_⟩
    intro i hilt
    have hpos : 0 < τ.val := by
      have : i.val < τ.val := hilt
      omega
    have hile : i ≤ ⟨τ.val - 1, by omega⟩ := by
      change i.val ≤ τ.val - 1
      have : i.val < τ.val := hilt
      omega
    exact lt_of_le_of_lt (hmono hile) (hpred hpos)
  · rintro ⟨hτ, hlt⟩
    refine ⟨fun j hj => le_trans hτ (hmono hj), ?_⟩
    intro hpos
    exact hlt ⟨τ.val - 1, by omega⟩ (by change τ.val - 1 < τ.val; omega)

/-- Commitment certificate distinguishing discrete Term-2 events from smooth crossings. -/
inductive CommitmentCertificate where
  | term2Event
  | smoothCrossing
  | noEventToCertify
  deriving DecidableEq

/-- Commitment certificate given the knot schedule `knot : Fin (n + 1) → ℕ` and an exact
Term-2 support predicate `term2Active : ℕ → Prop`. -/
noncomputable def certifyCommitment {n : ℕ} (exc : Fin (n + 1) → ℝ) (θ : ℝ)
    (knot : Fin (n + 1) → ℕ) (term2Active : ℕ → Prop) : CommitmentCertificate := by
  classical
  exact
    match classifyCommitment exc θ with
    | .realized τ =>
        if ∃ t ≤ knot τ, term2Active t then .term2Event else .smoothCrossing
    | .flicker => .noEventToCertify
    | .rightCensored => .noEventToCertify

theorem certifyCommitment_eq_term2Event_iff {n : ℕ} (exc : Fin (n + 1) → ℝ) (θ : ℝ)
    (knot : Fin (n + 1) → ℕ) (term2Active : ℕ → Prop) :
    certifyCommitment exc θ knot term2Active = .term2Event ↔
      ∃ τ : Fin (n + 1), IsTauCommit exc θ τ ∧ ∃ t ≤ knot τ, term2Active t := by
  classical
  unfold certifyCommitment
  cases h : classifyCommitment exc θ with
  | realized τ =>
      have hτ : IsTauCommit exc θ τ := (classifyCommitment_eq_realized_iff exc θ τ).mp h
      dsimp only
      split_ifs with hact
      · exact ⟨fun _ => ⟨τ, hτ, hact⟩, fun _ => rfl⟩
      · constructor
        · intro heq; cases heq
        · rintro ⟨τ', hτ', hex⟩
          have heq : τ' = τ := isTauCommit_unique hτ' hτ
          subst heq
          exact absurd hex hact
  | flicker =>
      constructor
      · intro heq; cases heq
      · rintro ⟨τ, hτ, _⟩
        rw [(classifyCommitment_eq_realized_iff exc θ τ).mpr hτ] at h
        cases h
  | rightCensored =>
      constructor
      · intro heq; cases heq
      · rintro ⟨τ, hτ, _⟩
        rw [(classifyCommitment_eq_realized_iff exc θ τ).mpr hτ] at h
        cases h

theorem certifyCommitment_eq_noEventToCertify_iff {n : ℕ} (exc : Fin (n + 1) → ℝ) (θ : ℝ)
    (knot : Fin (n + 1) → ℕ) (term2Active : ℕ → Prop) :
    certifyCommitment exc θ knot term2Active = .noEventToCertify ↔ exc (Fin.last n) < θ := by
  classical
  unfold certifyCommitment
  cases h : classifyCommitment exc θ with
  | realized τ =>
      have hτ := (classifyCommitment_eq_realized_iff exc θ τ).mp h
      have hlast : θ ≤ exc (Fin.last n) := hτ.1 (Fin.last n) (Fin.le_last τ)
      dsimp only
      split_ifs <;> constructor <;> intro heq
      · cases heq
      · exact absurd hlast (not_le_of_gt heq)
      · cases heq
      · exact absurd hlast (not_le_of_gt heq)
  | flicker =>
      have hf := (classifyCommitment_eq_flicker_iff exc θ).mp h
      exact ⟨fun _ => hf.1, fun _ => rfl⟩
  | rightCensored =>
      have hrc := (classifyCommitment_eq_rightCensored_iff exc θ).mp h
      exact ⟨fun _ => hrc (Fin.last n), fun _ => rfl⟩

/-- **Smooth-Crossing Refusal Theorem:**
if a trajectory has a constant configuration (`b' t = b t` through `knot τ`), then Term 2 vanishes
through `knot τ`, so any realized crossing is certified `smoothCrossing`. -/
theorem certifyCommitment_constant_config_refuses
    {Z B : Type*} [AddCommGroup Z] {n : ℕ}
    (F : ℕ → B → Z → Z) (b b' : ℕ → B) (z' : ℕ → Z)
    (exc : Fin (n + 1) → ℝ) (θ : ℝ) (knot : Fin (n + 1) → ℕ)
    {τ : Fin (n + 1)} (hτ : IsTauCommit exc θ τ)
    (hcfg : ∀ t ≤ knot τ, b' t = b t) :
    certifyCommitment exc θ knot (fun t => term2 F b b' z' t ≠ 0) = .smoothCrossing := by
  classical
  unfold certifyCommitment
  rw [(classifyCommitment_eq_realized_iff exc θ τ).mpr hτ]
  have hno : ¬ ∃ t ≤ knot τ, term2 F b b' z' t ≠ 0 := by
    rintro ⟨t, ht, hne⟩
    exact hne (term2_eq_zero_of_same_config F b b' z' t (hcfg t ht))
  simp [hno]

/-- **Counterfactual-Twin Positive Certification:**
if a trajectory `z'` shares recipe and initialization with its counterfactual twin `z`, reaches a
realized crossing at `τ`, and has diverged from `z` by `knot τ`, then `first_divergence_is_pure_term2`
supplies an exact Term-2 onset `t < knot τ`, certifying `term2Event`. -/
theorem certifyCommitment_diverged_twin_is_term2Event
    {Z B : Type*} [AddCommGroup Z] {n : ℕ}
    (F : ℕ → B → Z → Z) (b b' : ℕ → B) (z z' : ℕ → Z)
    (exc : Fin (n + 1) → ℝ) (θ : ℝ) (knot : Fin (n + 1) → ℕ)
    {τ : Fin (n + 1)} (hτ : IsTauCommit exc θ τ)
    (hz : ∀ t < knot τ, z (t + 1) = F t (b t) (z t))
    (hz' : ∀ t < knot τ, z' (t + 1) = F t (b' t) (z' t))
    (h0 : z' 0 = z 0)
    (hne : z' (knot τ) ≠ z (knot τ)) :
    certifyCommitment exc θ knot (fun t => term2 F b b' z' t ≠ 0) = .term2Event := by
  rw [certifyCommitment_eq_term2Event_iff]
  rcases first_divergence_is_pure_term2 F b b' z z' (knot τ) hz hz' h0 hne with
    ⟨t, ht_lt, _, _, _, _, ht2_ne⟩
  exact ⟨τ, hτ, t, Nat.le_of_lt ht_lt, ht2_ne⟩

end TauCommit

/-! ### Section 5.5: The No-Event Certificate (Discrete Window & Algebraic Zero-Flip Guarantees) -/

section NoEventCertificate

/-- Binary threshold label `decide (θ ≤ exc t)`. -/
noncomputable def b2Label (exc : ℕ → ℝ) (θ : ℝ) (t : ℕ) : Bool :=
  letI := Classical.propDecidable (θ ≤ exc t)
  decide (θ ≤ exc t)

/-- Constancy predicate on the half-open window `[lo, hi)`. -/
def NoEventOnWindow (exc : ℕ → ℝ) (θ : ℝ) (lo hi : ℕ) : Prop :=
  ∀ i j, lo ≤ i → i < hi → lo ≤ j → j < hi → b2Label exc θ i = b2Label exc θ j

/-- **Discrete Window Connectivity:**
`b2Label` is constant on `[lo, hi)` iff there are zero adjacent flips `(t, t + 1)` inside `[lo, hi)`. -/
theorem noEventOnWindow_iff_no_adjacent_flip (exc : ℕ → ℝ) (θ : ℝ) (lo hi : ℕ) :
    NoEventOnWindow exc θ lo hi ↔
      ∀ t, lo ≤ t → t + 1 < hi → b2Label exc θ t = b2Label exc θ (t + 1) := by
  constructor
  · intro h t hlo hlt
    exact h t (t + 1) hlo (by omega) (by omega) hlt
  · intro hadj
    have hle_eq : ∀ i j, lo ≤ i → i ≤ j → j < hi → b2Label exc θ i = b2Label exc θ j := by
      intro i j hlo hij hjhi
      obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hij
      induction d with
      | zero => rfl
      | succ d ih =>
          have h1 := ih (by omega) (by omega)
          have h2 := hadj (i + d) (by omega) (by omega)
          exact h1.trans h2
    intro i j hloi hihi hloj hjhi
    rcases le_total i j with hij | hji
    · exact hle_eq i j hloi hij hjhi
    · exact (hle_eq j i hloj hji hihi).symm

/-- Exact telescope upper bound: displacement from `0` to `t` is bounded by total variation. -/
theorem abs_sub_le_sum_steps (f : ℕ → ℝ) (t : ℕ) :
    |f t - f 0| ≤ ∑ s ∈ Finset.range t, |f (s + 1) - f s| := by
  induction t with
  | zero => simp
  | succ t ih =>
      rw [Finset.sum_range_succ]
      calc
        |f (t + 1) - f 0| = |(f (t + 1) - f t) + (f t - f 0)| := by ring_nf
        _ ≤ |f (t + 1) - f t| + |f t - f 0| := abs_add_le _ _
        _ ≤ |f (t + 1) - f t| + ∑ s ∈ Finset.range t, |f (s + 1) - f s| := by linarith
        _ = (∑ s ∈ Finset.range t, |f (s + 1) - f s|) + |f (t + 1) - f t| := add_comm _ _

theorem abs_sub_le_sum_steps_of_le (f : ℕ → ℝ) {t T : ℕ} (ht : t ≤ T) :
    |f t - f 0| ≤ ∑ s ∈ Finset.range T, |f (s + 1) - f s| := by
  refine le_trans (abs_sub_le_sum_steps f t) ?_
  exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.range_mono ht)
    (fun _ _ _ => abs_nonneg _)

/-- **Algebraic Zero-Threshold-Flip Certificate:**
if the cumulative step variation over `[0, T)` is strictly less than `|exc 0 - θ|`, then `exc`
never crosses `θ` across `[0, T]`, certifying `NoEventOnWindow` on `[0, T + 1)`. -/
theorem no_threshold_flip_of_total_variation (exc : ℕ → ℝ) (θ : ℝ) (T : ℕ)
    (hbudget : (∑ s ∈ Finset.range T, |exc (s + 1) - exc s|) < |exc 0 - θ|) :
    (∀ t ≤ T, (θ ≤ exc t ↔ θ ≤ exc 0)) ∧ NoEventOnWindow exc θ 0 (T + 1) := by
  have hiff : ∀ t ≤ T, (θ ≤ exc t ↔ θ ≤ exc 0) := by
    intro t ht
    have hdisp : |exc t - exc 0| < |exc 0 - θ| :=
      lt_of_le_of_lt (abs_sub_le_sum_steps_of_le exc ht) hbudget
    rcases le_or_gt θ (exc 0) with hge | hlt
    · have habs : |exc 0 - θ| = exc 0 - θ := abs_of_nonneg (by linarith)
      rw [habs, abs_lt] at hdisp
      have hgt : θ < exc t := by linarith
      exact ⟨fun _ => hge, fun _ => le_of_lt hgt⟩
    · have habs : |exc 0 - θ| = θ - exc 0 := by
        rw [abs_of_neg (by linarith)]
        ring
      rw [habs, abs_lt] at hdisp
      have htlt : exc t < θ := by linarith
      exact ⟨fun h => absurd h (not_le_of_gt htlt), fun h => absurd h (not_le_of_gt hlt)⟩
  refine ⟨hiff, ?_⟩
  intro i j _ hi _ hj
  classical
  have hi' : i ≤ T := by omega
  have hj' : j ≤ T := by omega
  unfold b2Label
  simp only [decide_eq_decide]
  exact (hiff i hi').trans (hiff j hj').symm

/-- **Algebraic Zero-Basin-Flip Certificate:**
if a signed margin trajectory has total variation strictly below `|m 0|`, then `0 < m 0 * m t`
for every `t ≤ T`. -/
theorem no_basin_flip_of_total_variation (m : ℕ → ℝ) (T : ℕ)
    (hbudget : (∑ s ∈ Finset.range T, |m (s + 1) - m s|) < |m 0|) :
    ∀ t ≤ T, 0 < m 0 * m t := by
  intro t ht
  have hdisp : |m t - m 0| < |m 0| :=
    lt_of_le_of_lt (abs_sub_le_sum_steps_of_le m ht) hbudget
  rcases lt_trichotomy (m 0) 0 with hneg | hzero | hpos
  · have habs : |m 0| = -(m 0) := abs_of_neg hneg
    rw [habs, abs_lt] at hdisp
    have hmt : m t < 0 := by linarith
    exact mul_pos_of_neg_of_neg hneg hmt
  · rw [hzero, abs_zero] at hdisp
    exact absurd hdisp (not_lt_of_ge (abs_nonneg _))
  · have habs : |m 0| = m 0 := abs_of_pos hpos
    rw [habs, abs_lt] at hdisp
    have hmt : 0 < m t := by linarith
    exact mul_pos hpos hmt

/-- Uniform per-step bound corollary for zero basin flips. -/
theorem no_basin_flip_of_step_bound (m : ℕ → ℝ) (M : ℝ) (T : ℕ)
    (hstep : ∀ s < T, |m (s + 1) - m s| ≤ M)
    (hbudget : (T : ℝ) * M < |m 0|) :
    ∀ t ≤ T, 0 < m 0 * m t := by
  apply no_basin_flip_of_total_variation m T
  have hsum : (∑ s ∈ Finset.range T, |m (s + 1) - m s|) ≤ (T : ℝ) * M := by
    calc
      (∑ s ∈ Finset.range T, |m (s + 1) - m s|)
        ≤ ∑ _s ∈ Finset.range T, M :=
          Finset.sum_le_sum (fun s hs => hstep s (Finset.mem_range.mp hs))
      _ = (T : ℝ) * M := by simp
  exact lt_of_le_of_lt hsum hbudget

section LipschitzEnvelope

variable {Z B : Type*} [SeminormedAddCommGroup Z]

/-- **Lipschitz Term-3 Propagation Envelope (Zero-Term-2 Form):** -/
theorem norm_sub_le_pow_of_term2_zero
    (F : ℕ → B → Z → Z) (b b' : ℕ → B) (z z' : ℕ → Z) (L : ℝ) (T : ℕ)
    (hL : 0 ≤ L)
    (hz : ∀ t < T, z (t + 1) = F t (b t) (z t))
    (hz' : ∀ t < T, z' (t + 1) = F t (b' t) (z' t))
    (ht2 : ∀ t < T, term2 F b b' z' t = 0)
    (hFlip : ∀ t < T, ∀ u v : Z, ‖F t (b t) u - F t (b t) v‖ ≤ L * ‖u - v‖) :
    ∀ t ≤ T, ‖z' t - z t‖ ≤ L ^ t * ‖z' 0 - z 0‖ := by
  intro t
  induction t with
  | zero =>
      intro _
      simp
  | succ t ih =>
      intro ht
      have hlt : t < T := Nat.lt_of_succ_le ht
      have hdecomp := two_term_decomposition_same_recipe F b b' z z' t (hz t hlt) (hz' t hlt)
      rw [ht2 t hlt, zero_add] at hdecomp
      rw [hdecomp]
      unfold term3
      calc
        ‖F t (b t) (z' t) - F t (b t) (z t)‖
          ≤ L * ‖z' t - z t‖ := hFlip t hlt (z' t) (z t)
        _ ≤ L * (L ^ t * ‖z' 0 - z 0‖) :=
            mul_le_mul_of_nonneg_left (ih (Nat.le_of_lt hlt)) hL
        _ = L ^ (t + 1) * ‖z' 0 - z 0‖ := by rw [pow_succ']; ring

/-- **Lipschitz Term-3 Propagation Envelope (Constant-Config Form):** -/
theorem norm_sub_le_pow_of_constant_config
    (F : ℕ → B → Z → Z) (b b' : ℕ → B) (z z' : ℕ → Z) (L : ℝ) (T : ℕ)
    (hL : 0 ≤ L)
    (hz : ∀ t < T, z (t + 1) = F t (b t) (z t))
    (hz' : ∀ t < T, z' (t + 1) = F t (b' t) (z' t))
    (hcfg : ∀ t < T, b' t = b t)
    (hFlip : ∀ t < T, ∀ u v : Z, ‖F t (b t) u - F t (b t) v‖ ≤ L * ‖u - v‖) :
    ∀ t ≤ T, ‖z' t - z t‖ ≤ L ^ t * ‖z' 0 - z 0‖ :=
  norm_sub_le_pow_of_term2_zero F b b' z z' L T hL hz hz'
    (fun t ht => term2_eq_zero_of_same_config F b b' z' t (hcfg t ht)) hFlip

/-- **Across-Init Divergence Discriminator:**
if observed divergence `‖z' T - z T‖` strictly exceeds `L^T * ‖z' 0 - z 0‖`, then a discrete
configuration-change event (`b' t ≠ b t ∧ term2 ≠ 0`) occurred at some `t < T`. -/
theorem divergence_exceeds_envelope_implies_event
    (F : ℕ → B → Z → Z) (b b' : ℕ → B) (z z' : ℕ → Z) (L : ℝ) (T : ℕ)
    (hL : 0 ≤ L)
    (hz : ∀ t < T, z (t + 1) = F t (b t) (z t))
    (hz' : ∀ t < T, z' (t + 1) = F t (b' t) (z' t))
    (hFlip : ∀ t < T, ∀ u v : Z, ‖F t (b t) u - F t (b t) v‖ ≤ L * ‖u - v‖)
    (hexceed : L ^ T * ‖z' 0 - z 0‖ < ‖z' T - z T‖) :
    ∃ t < T, b' t ≠ b t ∧ term2 F b b' z' t ≠ 0 := by
  by_contra hno
  push Not at hno
  have ht2 : ∀ t < T, term2 F b b' z' t = 0 := by
    intro t ht
    by_cases hb : b' t = b t
    · exact term2_eq_zero_of_same_config F b b' z' t hb
    · exact hno t ht hb
  have hle := norm_sub_le_pow_of_term2_zero F b b' z z' L T hL hz hz' ht2 hFlip T le_rfl
  exact not_lt_of_ge hle hexceed

/-- **Joint Hybrid + Lipschitz No-Basin-Flip Certificate:** -/
theorem no_basin_flip_of_lipschitz_clearance
    (F : ℕ → B → Z → Z) (b b' : ℕ → B) (z z' : ℕ → Z)
    (m : Z → ℝ) (L K θ : ℝ) (T : ℕ)
    (hL : 0 ≤ L) (hK : 0 ≤ K)
    (hz : ∀ t < T, z (t + 1) = F t (b t) (z t))
    (hz' : ∀ t < T, z' (t + 1) = F t (b' t) (z' t))
    (hcfg : ∀ t < T, b' t = b t)
    (hFlip : ∀ t < T, ∀ u v : Z, ‖F t (b t) u - F t (b t) v‖ ≤ L * ‖u - v‖)
    (hmlip : ∀ u v : Z, |m u - m v| ≤ K * ‖u - v‖)
    (hclear : ∀ t ≤ T, K * L ^ t * ‖z' 0 - z 0‖ < |m (z t) - θ|) :
    ∀ t ≤ T, (θ ≤ m (z' t) ↔ θ ≤ m (z t)) := by
  intro t ht
  have hnorm := norm_sub_le_pow_of_constant_config F b b' z z' L T hL hz hz' hcfg hFlip t ht
  have hmdiff : |m (z' t) - m (z t)| < |m (z t) - θ| := by
    calc
      |m (z' t) - m (z t)|
        ≤ K * ‖z' t - z t‖ := hmlip (z' t) (z t)
      _ ≤ K * (L ^ t * ‖z' 0 - z 0‖) := mul_le_mul_of_nonneg_left hnorm hK
      _ = K * L ^ t * ‖z' 0 - z 0‖ := by ring
      _ < |m (z t) - θ| := hclear t ht
  rcases le_or_gt θ (m (z t)) with hge | hlt
  · have habs : |m (z t) - θ| = m (z t) - θ := abs_of_nonneg (by linarith)
    rw [habs, abs_lt] at hmdiff
    exact ⟨fun _ => hge, fun _ => by linarith⟩
  · have habs : |m (z t) - θ| = θ - m (z t) := by
      rw [abs_of_neg (by linarith)]
      ring
    rw [habs, abs_lt] at hmdiff
    have hlt' : m (z' t) < θ := by linarith
    exact ⟨fun h => absurd h (not_le_of_gt hlt'), fun h => absurd h (not_le_of_gt hlt)⟩

/-- Corollary: `NoEventOnWindow` transfers under Lipschitz clearance. -/
theorem no_event_window_of_lipschitz_clearance
    (F : ℕ → B → Z → Z) (b b' : ℕ → B) (z z' : ℕ → Z)
    (m : Z → ℝ) (L K θ : ℝ) (T : ℕ)
    (hL : 0 ≤ L) (hK : 0 ≤ K)
    (hz : ∀ t < T, z (t + 1) = F t (b t) (z t))
    (hz' : ∀ t < T, z' (t + 1) = F t (b' t) (z' t))
    (hcfg : ∀ t < T, b' t = b t)
    (hFlip : ∀ t < T, ∀ u v : Z, ‖F t (b t) u - F t (b t) v‖ ≤ L * ‖u - v‖)
    (hmlip : ∀ u v : Z, |m u - m v| ≤ K * ‖u - v‖)
    (hclear : ∀ t ≤ T, K * L ^ t * ‖z' 0 - z 0‖ < |m (z t) - θ|)
    (hbase : NoEventOnWindow (fun t => m (z t)) θ 0 (T + 1)) :
    NoEventOnWindow (fun t => m (z' t)) θ 0 (T + 1) := by
  have hiff := no_basin_flip_of_lipschitz_clearance F b b' z z' m L K θ T hL hK hz hz' hcfg hFlip
    hmlip hclear
  intro i j _ hi _ hj
  classical
  have hi' : i ≤ T := by omega
  have hj' : j ≤ T := by omega
  have hbase_ij := hbase i j (Nat.zero_le i) hi (Nat.zero_le j) hj
  unfold b2Label at hbase_ij ⊢
  simp only [decide_eq_decide] at hbase_ij ⊢
  exact (hiff i hi').trans (hbase_ij.trans (hiff j hj').symm)

end LipschitzEnvelope

end NoEventCertificate

/-! ## Part 6: Unbounded Stabilization Delay & Sharp Moore Finite-Carrier Bound -/

/-! ### Section 6.1: General Stabilization Lemma (Arbitrary Systems) -/

section GeneralStabilization

open DeterministicSystem

universe uSemantic uStateDelay

variable
    {D : OutcomeDoctrine.{uSemantic}}
    {G : GeneratorRoster D}
    {O : ObservationDoctrine.{uSemantic, uSemantic} D}

/-- Monotonicity of the finite-depth relation tower: deeper horizons refine shallower ones. -/
theorem depthRelation_le_of_le
    (X : DeterministicSystem.{uSemantic, uSemantic, uStateDelay} D G O)
    {m n : ℕ} (hmn : m ≤ n)
    {c : D.Color} {x y : X.State c}
    (h : DepthRelation X n c x y) :
    DepthRelation X m c x y := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hmn
  clear hmn
  induction d with
  | zero => simpa using h
  | succ d ih =>
      exact ih (depthRelation_succ_implies (m + d) h)

/-- If one refinement step from depth `n` to `n + 1` produces no new separations, then every
horizon `m ≥ n` coincides with depth `n`. -/
theorem depthRelation_stabilizes_of_step
    (X : DeterministicSystem.{uSemantic, uSemantic, uStateDelay} D G O)
    (n : ℕ)
    (hstep : ∀ c (x y : X.State c),
      DepthRelation X n c x y → DepthRelation X (n + 1) c x y) :
    ∀ m, n ≤ m → ∀ c (x y : X.State c),
      DepthRelation X m c x y ↔ DepthRelation X n c x y := by
  intro m hnm
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hnm
  clear hnm
  induction d with
  | zero =>
      intro c x y
      simp
  | succ d ih =>
      intro c x y
      constructor
      · intro h
        exact depthRelation_le_of_le X (Nat.le_add_right n (d + 1)) h
      · intro hn
        have hstep_n : DepthRelation X (n + 1) c x y := hstep c x y hn
        exact futureStep_mono (fun d' u v huv => (ih d' u v).mpr huv) c x y hstep_n

/-- **Stabilization Fixed-Point Theorem:** once `DepthRelation X n → DepthRelation X (n + 1)`,
depth `n` already captures complete `FutureEquivalent X`. -/
theorem futureEquivalent_iff_depthRelation_of_step
    (X : DeterministicSystem.{uSemantic, uSemantic, uStateDelay} D G O)
    (n : ℕ)
    (hstep : ∀ c (x y : X.State c),
      DepthRelation X n c x y → DepthRelation X (n + 1) c x y)
    (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔ DepthRelation X n c x y := by
  constructor
  · intro hfe
    exact hfe n
  · intro hn m
    by_cases hnm : n ≤ m
    · exact (depthRelation_stabilizes_of_step X n hstep m hnm c x y).mpr hn
    · exact depthRelation_le_of_le X (Nat.le_of_lt (Nat.lt_of_not_ge hnm)) hn

/-- Contrapositively: if depth `n` has not yet stabilized, then every earlier step `j ≤ n`
strictly refines `DepthRelation X j`. -/
theorem strict_refinement_before_stabilization
    (X : DeterministicSystem.{uSemantic, uSemantic, uStateDelay} D G O)
    (n : ℕ)
    (hnot : ¬ ∀ c (x y : X.State c),
      DepthRelation X n c x y → DepthRelation X (n + 1) c x y) :
    ∀ j ≤ n, ∃ (c : D.Color) (x y : X.State c),
      DepthRelation X j c x y ∧ ¬ DepthRelation X (j + 1) c x y := by
  intro j hjn
  by_contra hall
  push Not at hall
  apply hnot
  intro c x y hn
  have hj : DepthRelation X j c x y := depthRelation_le_of_le X hjn hn
  exact (depthRelation_stabilizes_of_step X j hall (n + 1) (Nat.le_succ_of_le hjn) c x y).mpr hj

end GeneralStabilization

/-! ### Section 6.2: Unbounded Behavioral Stabilization Delay (Explicit Finite-State Witnesses) -/

section UnboundedDelay

open DeterministicSystem

/-- Single-color, single-generator pure-live outcome doctrine (deterministic Moore machines). -/
def delayDoctrine : OutcomeDoctrine.{0} where
  Color := Unit
  Generator := fun _ => Unit
  LiveTag := fun _ => Unit
  target := fun _ _ => ()
  LiveLabel := fun _ _ => Unit
  NonliveTag := fun _ => PEmpty
  NonlivePayload := fun _ t => PEmpty.elim t
  hasExclusion := fun _ => false

/-- All generators are admitted. -/
def delayRoster : GeneratorRoster delayDoctrine where
  Admitted := fun _ => True

/-- Single Boolean present observation per state. -/
def delayObservation : ObservationDoctrine.{0, 0} delayDoctrine where
  Name := fun _ => Unit
  Value := fun _ => Bool

/-- Saturating countdown step `s ↦ s - 1` on `Fin m`. -/
def countdownStep {m : ℕ} (s : Fin m) : Fin m :=
  ⟨s.val - 1, Nat.lt_of_le_of_lt (Nat.sub_le _ _) s.isLt⟩

/-- Explicit `(k + 3)`-state finite deterministic system whose stabilization delay is `k + 1`. -/
def delaySystem (k : ℕ) :
    DeterministicSystem.{0, 0, 0} delayDoctrine delayRoster delayObservation where
  State := fun _ => Fin (k + 3)
  observe := fun _ s => decide (s.val = 0)
  evaluate := fun _ s => OutcomeDoctrine.Outcome.live () () (countdownStep s)

instance : Unique delayDoctrine.Color := inferInstanceAs (Unique Unit)

instance (k : ℕ) (c : delayDoctrine.Color) : Fintype ((delaySystem k).State c) :=
  inferInstanceAs (Fintype (Fin (k + 3)))

/-- Exact closed-form characterization of `DepthRelation (delaySystem k) n`. -/
theorem delaySystem_depthRelation_iff (k n : ℕ) (x y : Fin (k + 3)) :
    DepthRelation (delaySystem k) n () x y ↔
      ∀ m ≤ n, decide (x.val ≤ m) = decide (y.val ≤ m) := by
  induction n generalizing x y with
  | zero =>
      constructor
      · intro h m hm
        have hm0 : m = 0 := Nat.eq_zero_of_le_zero hm
        subst hm0
        have h0 : decide (x.val = 0) = decide (y.val = 0) := h ()
        simpa [Nat.le_zero] using h0
      · intro h _
        have h0 : decide (x.val ≤ 0) = decide (y.val ≤ 0) := h 0 le_rfl
        change decide (x.val = 0) = decide (y.val = 0)
        simpa [Nat.le_zero] using h0
  | succ n ih =>
      constructor
      · intro h m hm
        cases m with
        | zero =>
            have h0 : decide (x.val = 0) = decide (y.val = 0) := h.1 ()
            simpa [Nat.le_zero] using h0
        | succ m =>
            have hstep := h.2 ⟨(), trivial⟩
            cases hstep with
            | live _ _ hrel =>
                have hsub := (ih (countdownStep x) (countdownStep y)).mp hrel m
                  (Nat.le_of_succ_le_succ hm)
                simpa [countdownStep, Nat.sub_le_iff_le_add] using hsub
      · intro h
        refine ⟨?_, ?_⟩
        · intro _
          have h0 : decide (x.val ≤ 0) = decide (y.val ≤ 0) := h 0 (Nat.zero_le _)
          change decide (x.val = 0) = decide (y.val = 0)
          simpa [Nat.le_zero] using h0
        · intro a
          rcases a with ⟨u, hu⟩
          cases u
          have hrel : DepthRelation (delaySystem k) n () (countdownStep x) (countdownStep y) := by
            apply (ih (countdownStep x) (countdownStep y)).mpr
            intro m hm
            have hm' : m + 1 ≤ n + 1 := Nat.succ_le_succ hm
            simpa [countdownStep, Nat.sub_le_iff_le_add] using h (m + 1) hm'
          exact OutcomeDoctrine.Outcome.Rel.live (D := delayDoctrine) (a := ()) () () hrel

theorem delaySystem_depth_k (k : ℕ) :
    DepthRelation (delaySystem k) k () ⟨k + 1, by omega⟩ ⟨k + 2, by omega⟩ := by
  rw [delaySystem_depthRelation_iff]
  intro m hm
  have h1 : ¬ (k + 1 ≤ m) := by omega
  have h2 : ¬ (k + 2 ≤ m) := by omega
  simp [h1, h2]

theorem delaySystem_not_depth_succ (k : ℕ) :
    ¬ DepthRelation (delaySystem k) (k + 1) () ⟨k + 1, by omega⟩ ⟨k + 2, by omega⟩ := by
  rw [delaySystem_depthRelation_iff]
  intro h
  have hbad := h (k + 1) le_rfl
  have h2 : ¬ (k + 2 ≤ k + 1) := by omega
  simp [h2] at hbad

theorem delaySystem_not_futureEquivalent (k : ℕ) :
    ¬ FutureEquivalent (delaySystem k) () ⟨k + 1, by omega⟩ ⟨k + 2, by omega⟩ :=
  fun hfe => delaySystem_not_depth_succ k (hfe (k + 1))

theorem delaySystem_futureEquivalent_iff_eq (k : ℕ) (x y : Fin (k + 3)) :
    FutureEquivalent (delaySystem k) () x y ↔ x = y := by
  constructor
  · intro hfe
    apply Fin.ext
    have hx := (delaySystem_depthRelation_iff k x.val x y).mp (hfe x.val) x.val le_rfl
    have hy := (delaySystem_depthRelation_iff k y.val x y).mp (hfe y.val) y.val le_rfl
    have hxy : y.val ≤ x.val := by
      have : decide (y.val ≤ x.val) = true := by simpa using hx.symm
      exact of_decide_eq_true this
    have hyx : x.val ≤ y.val := by
      have : decide (x.val ≤ y.val) = true := by simpa using hy
      exact of_decide_eq_true this
    omega
  · rintro rfl
    exact futureEquivalent_refl (X := delaySystem k) () x

theorem delaySystem_futureSeparated (k : ℕ) :
    FutureSeparated (delaySystem k) := by
  intro c x y hfe
  cases c
  exact (delaySystem_futureEquivalent_iff_eq k x y).mp hfe

def delaySystem_crystalEquiv (k : ℕ) :
    CrystalState (delaySystem k) () ≃ Fin (k + 3) where
  toFun := Quotient.lift id (fun x y hfe => (delaySystem_futureEquivalent_iff_eq k x y).mp hfe)
  invFun := crystalQuotient (delaySystem k) ()
  left_inv q := Quotient.inductionOn q (fun _ => rfl)
  right_inv _ := rfl

/-- **Unbounded Behavioral Stabilization Delay Theorem:**
for every `k : ℕ`, there exists a finite-state `DeterministicSystem` and two states `x, y`
agreeing through horizon `k` yet separating at horizon `k + 1`. -/
theorem unbounded_crystallization_delay (k : ℕ) :
    ∃ (X : DeterministicSystem.{0, 0, 0} delayDoctrine delayRoster delayObservation),
      Nonempty (Fintype (X.State ())) ∧
        ∃ x y : X.State (),
          DepthRelation X k () x y ∧
          ¬ DepthRelation X (k + 1) () x y ∧
          ¬ FutureEquivalent X () x y :=
  ⟨delaySystem k, ⟨inferInstance⟩,
    ⟨k + 1, by omega⟩, ⟨k + 2, by omega⟩,
    delaySystem_depth_k k, delaySystem_not_depth_succ k, delaySystem_not_futureEquivalent k⟩

/-- **No Universal Finite Horizon Theorem:**
no fixed finite horizon `H : ℕ` certifies future equivalence across all finite-state deterministic
systems. -/
theorem no_universal_finite_horizon :
    ¬ ∃ H : ℕ,
      ∀ (X : DeterministicSystem.{0, 0, 0} delayDoctrine delayRoster delayObservation),
        Nonempty (Fintype (X.State ())) →
        ∀ x y : X.State (), DepthRelation X H () x y → FutureEquivalent X () x y := by
  rintro ⟨H, hH⟩
  exact delaySystem_not_futureEquivalent H
    (hH (delaySystem H) ⟨inferInstance⟩ ⟨H + 1, by omega⟩ ⟨H + 2, by omega⟩
      (delaySystem_depth_k H))

/-- Single-color, single-generator doctrine with one `live` tag and one `nonlive` tag. -/
def tightDoctrine : OutcomeDoctrine.{0} where
  Color := Unit
  Generator := fun _ => Unit
  LiveTag := fun _ => Unit
  target := fun _ _ => ()
  LiveLabel := fun _ _ => Unit
  NonliveTag := fun _ => Unit
  NonlivePayload := fun _ _ => Unit
  hasExclusion := fun _ => false

def tightRoster : GeneratorRoster tightDoctrine where
  Admitted := fun _ => True

def tightObservation : ObservationDoctrine.{0, 0} tightDoctrine where
  Name := fun _ => PEmpty
  Value := fun i => PEmpty.elim i

/-- Explicit `(k + 2)`-state deterministic system whose present observations are trivial (`c₀ = 1`),
witnessing tightness of the general `N - 1` bound. -/
def tightDelaySystem (k : ℕ) :
    DeterministicSystem.{0, 0, 0} tightDoctrine tightRoster tightObservation where
  State := fun _ => Fin (k + 2)
  observe := fun i _ => PEmpty.elim i
  evaluate := fun _ s =>
    if s.val = 0 then
      OutcomeDoctrine.Outcome.nonlive () ()
    else
      OutcomeDoctrine.Outcome.live () () (countdownStep s)

instance : Unique tightDoctrine.Color := inferInstanceAs (Unique Unit)

instance (k : ℕ) (c : tightDoctrine.Color) : Fintype ((tightDelaySystem k).State c) :=
  inferInstanceAs (Fintype (Fin (k + 2)))

theorem tightDelaySystem_depthRelation_iff (k n : ℕ) (x y : Fin (k + 2)) :
    DepthRelation (tightDelaySystem k) n () x y ↔
      ∀ m < n, decide (x.val ≤ m) = decide (y.val ≤ m) := by
  induction n generalizing x y with
  | zero =>
      constructor
      · intro _ m hm
        exact absurd hm (Nat.not_lt_zero m)
      · intro _ i
        exact PEmpty.elim i
  | succ n ih =>
      constructor
      · intro h m hm
        have hstep := h.2 ⟨(), trivial⟩
        by_cases hx : x.val = 0
        · by_cases hy : y.val = 0
          · simp [hx, hy]
          · simp [tightDelaySystem, hx, hy] at hstep
            cases hstep
        · by_cases hy : y.val = 0
          · simp [tightDelaySystem, hx, hy] at hstep
            cases hstep
          · cases m with
            | zero =>
                have hx' : ¬ (x.val ≤ 0) := by omega
                have hy' : ¬ (y.val ≤ 0) := by omega
                simp [hx', hy']
            | succ m =>
                simp [tightDelaySystem, hx, hy] at hstep
                cases hstep with
                | live _ _ hrel =>
                    have hsub := (ih (countdownStep x) (countdownStep y)).mp hrel m
                      (Nat.lt_of_succ_lt_succ hm)
                    simpa [countdownStep, Nat.sub_le_iff_le_add] using hsub
      · intro h
        refine ⟨fun i => PEmpty.elim i, ?_⟩
        intro a
        rcases a with ⟨u, hu⟩
        cases u
        have h0 : decide (x.val ≤ 0) = decide (y.val ≤ 0) := h 0 (Nat.zero_lt_succ n)
        by_cases hx : x.val = 0
        · have hy : y.val = 0 := by
            have : decide (y.val ≤ 0) = true := by simpa [hx] using h0.symm
            exact Nat.eq_zero_of_le_zero (of_decide_eq_true this)
          change OutcomeDoctrine.Outcome.Rel (DepthRelation (tightDelaySystem k) n)
            (if x.val = 0 then OutcomeDoctrine.Outcome.nonlive () ()
              else OutcomeDoctrine.Outcome.live () () (countdownStep x))
            (if y.val = 0 then OutcomeDoctrine.Outcome.nonlive () ()
              else OutcomeDoctrine.Outcome.live () () (countdownStep y))
          simp only [hx, hy, ↓reduceIte]
          exact OutcomeDoctrine.Outcome.Rel.nonlive (D := tightDoctrine) (a := ()) () ()
        · have hy : y.val ≠ 0 := by
            intro hy0
            have hxeq : x.val = 0 := by
              have : decide (x.val ≤ 0) = true := by simpa [hy0] using h0
              exact Nat.eq_zero_of_le_zero (of_decide_eq_true this)
            exact hx hxeq
          have hrel : DepthRelation (tightDelaySystem k) n () (countdownStep x) (countdownStep y) := by
            apply (ih (countdownStep x) (countdownStep y)).mpr
            intro m hm
            have hm' : m + 1 < n + 1 := Nat.succ_lt_succ hm
            simpa [countdownStep, Nat.sub_le_iff_le_add] using h (m + 1) hm'
          change OutcomeDoctrine.Outcome.Rel (DepthRelation (tightDelaySystem k) n)
            (if x.val = 0 then OutcomeDoctrine.Outcome.nonlive () ()
              else OutcomeDoctrine.Outcome.live () () (countdownStep x))
            (if y.val = 0 then OutcomeDoctrine.Outcome.nonlive () ()
              else OutcomeDoctrine.Outcome.live () () (countdownStep y))
          simp only [hx, hy, ↓reduceIte]
          exact OutcomeDoctrine.Outcome.Rel.live (D := tightDoctrine) (a := ()) () () hrel

theorem tightDelaySystem_depth_k_and_not_succ (k : ℕ) :
    DepthRelation (tightDelaySystem k) k () ⟨k, by omega⟩ ⟨k + 1, by omega⟩ ∧
    ¬ DepthRelation (tightDelaySystem k) (k + 1) () ⟨k, by omega⟩ ⟨k + 1, by omega⟩ := by
  constructor
  · rw [tightDelaySystem_depthRelation_iff]
    intro m hm
    have h1 : ¬ (k ≤ m) := by omega
    have h2 : ¬ (k + 1 ≤ m) := by omega
    simp [h1, h2]
  · rw [tightDelaySystem_depthRelation_iff]
    intro h
    have hbad := h k (Nat.lt_succ_self k)
    have h2 : ¬ (k + 1 ≤ k) := by omega
    simp [h2] at hbad

end UnboundedDelay

/-! ### Section 6.3: Equivalence-Class Counting & Sharp Moore/Hopcroft Upper Bound -/

section EquivalenceClassCount

open scoped Classical in
/-- Equivalence class of `x` under `R` as a `Finset α`. -/
noncomputable def eqClass {α : Type*} [Fintype α] (R : α → α → Prop) (x : α) : Finset α :=
  Finset.univ.filter (fun y => R x y)

open scoped Classical in
/-- The finite set of all equivalence classes of `R` on `α`. -/
noncomputable def eqClasses {α : Type*} [Fintype α] (R : α → α → Prop) : Finset (Finset α) :=
  Finset.univ.image (eqClass R)

/-- Exact count of equivalence classes of `R` on `α`. -/
noncomputable def numClasses {α : Type*} [Fintype α] (R : α → α → Prop) : ℕ :=
  (eqClasses R).card

section ClassLemmas

variable {α : Type*} [Fintype α]

theorem mem_eqClass_iff (R : α → α → Prop) (x y : α) :
    y ∈ eqClass R x ↔ R x y := by
  classical
  simp [eqClass]

theorem eqClass_eq_of_rel {R : α → α → Prop} (hR : Equivalence R) {x y : α} (hxy : R x y) :
    eqClass R x = eqClass R y := by
  ext z
  simp only [mem_eqClass_iff]
  exact ⟨fun hxz => hR.trans (hR.symm hxy) hxz, fun hyz => hR.trans hxy hyz⟩

theorem eqClass_ne_of_not_rel {R : α → α → Prop} (hR : Equivalence R) {x y : α} (hxy : ¬ R x y) :
    eqClass R x ≠ eqClass R y := by
  intro heq
  have hy : y ∈ eqClass R y := (mem_eqClass_iff R y y).mpr (hR.refl y)
  rw [← heq, mem_eqClass_iff] at hy
  exact hxy hy

theorem numClasses_le_card (R : α → α → Prop) : numClasses R ≤ Fintype.card α := by
  classical
  unfold numClasses eqClasses
  calc
    (Finset.univ.image (eqClass R)).card ≤ (Finset.univ : Finset α).card := Finset.card_image_le
    _ = Fintype.card α := Finset.card_univ

theorem one_le_numClasses (R : α → α → Prop) (x : α) : 1 ≤ numClasses R := by
  classical
  unfold numClasses eqClasses
  exact Finset.card_pos.mpr ⟨eqClass R x, Finset.mem_image_of_mem _ (Finset.mem_univ x)⟩

theorem two_le_numClasses_of_not_rel {R : α → α → Prop} (hR : Equivalence R)
    {x y : α} (hxy : ¬ R x y) :
    2 ≤ numClasses R := by
  classical
  unfold numClasses eqClasses
  have hne : eqClass R x ≠ eqClass R y := eqClass_ne_of_not_rel hR hxy
  have hsub : ({eqClass R x, eqClass R y} : Finset (Finset α)) ⊆ Finset.univ.image (eqClass R) := by
    intro C hC
    simp only [Finset.mem_insert, Finset.mem_singleton] at hC
    rcases hC with rfl | rfl <;> exact Finset.mem_image_of_mem _ (Finset.mem_univ _)
  have hcard : ({eqClass R x, eqClass R y} : Finset (Finset α)).card = 2 :=
    Finset.card_pair hne
  exact hcard ▸ Finset.card_le_card hsub

/-- **Strict Partition Refinement Lemma:**
if equivalence relation `S` strictly refines `R` on a finite carrier `α`, then `S` has strictly
more equivalence classes than `R`. -/
theorem numClasses_lt_of_strict_refinement
    {R S : α → α → Prop}
    (hR : Equivalence R) (hS : Equivalence S)
    (hle : ∀ u v, S u v → R u v)
    {x y : α} (hRxy : R x y) (hSxy : ¬ S x y) :
    numClasses R < numClasses S := by
  classical
  let coarsen : Finset α → Finset α :=
    fun C => Finset.univ.filter (fun z => ∃ w ∈ C, R w z)
  have hcoarsen : ∀ u : α, coarsen (eqClass S u) = eqClass R u := by
    intro u
    ext z
    simp only [coarsen, Finset.mem_filter, Finset.mem_univ, true_and, mem_eqClass_iff]
    constructor
    · rintro ⟨w, huw, hwz⟩
      exact hR.trans (hle u w huw) hwz
    · intro huz
      exact ⟨u, hS.refl u, huz⟩
  have hmem_y : eqClass S y ∈ eqClasses S := by
    unfold eqClasses
    exact Finset.mem_image_of_mem _ (Finset.mem_univ y)
  have hne_xy : eqClass S x ≠ eqClass S y := eqClass_ne_of_not_rel hS hSxy
  have himg_eq : ((eqClasses S).erase (eqClass S y)).image coarsen = eqClasses R := by
    ext C
    simp only [Finset.mem_image, eqClasses, Finset.mem_erase, Finset.mem_univ, true_and]
    constructor
    · rintro ⟨D, ⟨_, ⟨u, rfl⟩⟩, rfl⟩
      exact ⟨u, (hcoarsen u).symm⟩
    · rintro ⟨u, rfl⟩
      by_cases hu : eqClass S u = eqClass S y
      · refine ⟨eqClass S x, ⟨hne_xy, ⟨x, rfl⟩⟩, ?_⟩
        have huy : S u y := by
          have hy : y ∈ eqClass S y := (mem_eqClass_iff S y y).mpr (hS.refl y)
          rw [← hu, mem_eqClass_iff] at hy
          exact hy
        rw [hcoarsen x]
        exact eqClass_eq_of_rel hR (hR.trans hRxy (hR.symm (hle u y huy)))
      · refine ⟨eqClass S u, ⟨hu, ⟨u, rfl⟩⟩, hcoarsen u⟩
  have hle_erase : numClasses R ≤ ((eqClasses S).erase (eqClass S y)).card := by
    rw [numClasses, ← himg_eq]
    exact Finset.card_image_le
  have herase_lt : ((eqClasses S).erase (eqClass S y)).card < numClasses S :=
    Finset.card_erase_lt_of_mem hmem_y
  exact Nat.lt_of_le_of_lt hle_erase herase_lt

end ClassLemmas

end EquivalenceClassCount

section MooreUpperBound

open DeterministicSystem

universe uSemanticM uStateM

variable
    {D : OutcomeDoctrine.{uSemanticM}}
    {G : GeneratorRoster D}
    {O : ObservationDoctrine.{uSemanticM, uSemanticM} D}

/-- Combined depth-`n` equivalence relation on `Σ c : D.Color, X.State c`. -/
def TotalDepthRel (X : DeterministicSystem.{uSemanticM, uSemanticM, uStateM} D G O) (n : ℕ)
    (p q : Σ c : D.Color, X.State c) : Prop :=
  ∃ h : p.1 = q.1, DepthRelation X n q.1 (h ▸ p.2) q.2

theorem totalDepthRel_mk_iff (X : DeterministicSystem.{uSemanticM, uSemanticM, uStateM} D G O)
    (n : ℕ) (c : D.Color) (x y : X.State c) :
    TotalDepthRel X n ⟨c, x⟩ ⟨c, y⟩ ↔ DepthRelation X n c x y := by
  constructor
  · rintro ⟨h, hrel⟩
    simpa using hrel
  · intro hrel
    exact ⟨rfl, hrel⟩

theorem totalDepthRel_equivalence (X : DeterministicSystem.{uSemanticM, uSemanticM, uStateM} D G O)
    (n : ℕ) : Equivalence (TotalDepthRel X n) where
  refl p := ⟨rfl, depthRelation_refl n p.1 p.2⟩
  symm := by
    rintro ⟨c₁, x₁⟩ ⟨c₂, x₂⟩ ⟨h, hrel⟩
    cases h
    exact ⟨rfl, depthRelation_symm n hrel⟩
  trans := by
    rintro ⟨c₁, x₁⟩ ⟨c₂, x₂⟩ ⟨c₃, x₃⟩ ⟨h12, hr12⟩ ⟨h23, hr23⟩
    cases h12
    cases h23
    exact ⟨rfl, depthRelation_trans n hr12 hr23⟩

theorem totalDepthRel_succ_implies (X : DeterministicSystem.{uSemanticM, uSemanticM, uStateM} D G O)
    (n : ℕ) (p q : Σ c : D.Color, X.State c) (h : TotalDepthRel X (n + 1) p q) :
    TotalDepthRel X n p q := by
  rcases h with ⟨hEq, hrel⟩
  exact ⟨hEq, depthRelation_succ_implies n hrel⟩

theorem numClasses_totalDepthRel_ge_of_not_stabilized
    (X : DeterministicSystem.{uSemanticM, uSemanticM, uStateM} D G O)
    [Fintype (Σ c : D.Color, X.State c)]
    (n : ℕ)
    (hnot : ¬ ∀ c (x y : X.State c),
      DepthRelation X n c x y → DepthRelation X (n + 1) c x y) :
    ∀ j ≤ n + 1,
      numClasses (TotalDepthRel X 0) + j ≤ numClasses (TotalDepthRel X j) := by
  intro j
  induction j with
  | zero =>
      intro _
      simp
  | succ j ih =>
      intro hj
      have hjn : j ≤ n := Nat.le_of_succ_le_succ hj
      have hih : numClasses (TotalDepthRel X 0) + j ≤ numClasses (TotalDepthRel X j) :=
        ih (Nat.le_succ_of_le hjn)
      rcases strict_refinement_before_stabilization X n hnot j hjn with
        ⟨c, x, y, hDj, hNotDsucc⟩
      have hlt : numClasses (TotalDepthRel X j) < numClasses (TotalDepthRel X (j + 1)) :=
        numClasses_lt_of_strict_refinement
          (totalDepthRel_equivalence X j)
          (totalDepthRel_equivalence X (j + 1))
          (totalDepthRel_succ_implies X j)
          ((totalDepthRel_mk_iff X j c x y).mpr hDj)
          (fun h => hNotDsucc ((totalDepthRel_mk_iff X (j + 1) c x y).mp h))
      omega

/-- **Exact Finite-Carrier Stabilization Depth (`N - c₀`):** -/
theorem finite_carrier_step_stabilizes_exact
    (X : DeterministicSystem.{uSemanticM, uSemanticM, uStateM} D G O)
    [Fintype (Σ c : D.Color, X.State c)] :
    let N := Fintype.card (Σ c : D.Color, X.State c)
    let c₀ := numClasses (TotalDepthRel X 0)
    ∀ c (x y : X.State c),
      DepthRelation X (N - c₀) c x y → DepthRelation X (N - c₀ + 1) c x y := by
  intro N c₀
  by_contra hnot
  have hge := numClasses_totalDepthRel_ge_of_not_stabilized X (N - c₀) hnot (N - c₀ + 1) le_rfl
  have hle : numClasses (TotalDepthRel X (N - c₀ + 1)) ≤ N :=
    numClasses_le_card (TotalDepthRel X (N - c₀ + 1))
  have hc0_le : c₀ ≤ N := numClasses_le_card (TotalDepthRel X 0)
  omega

/-- **Sharp Exact Finite-Carrier Stabilization Theorem (`N - c₀`):** -/
theorem finite_carrier_stabilization_exact
    (X : DeterministicSystem.{uSemanticM, uSemanticM, uStateM} D G O)
    [Fintype (Σ c : D.Color, X.State c)]
    (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔
      DepthRelation X
        (Fintype.card (Σ c : D.Color, X.State c) - numClasses (TotalDepthRel X 0)) c x y :=
  futureEquivalent_iff_depthRelation_of_step X
    (Fintype.card (Σ c : D.Color, X.State c) - numClasses (TotalDepthRel X 0))
    (finite_carrier_step_stabilizes_exact X) c x y

/-- **General Finite-Carrier Moore/Hopcroft Upper Bound (`N - 1`):** -/
theorem finite_carrier_moore_bound
    (X : DeterministicSystem.{uSemanticM, uSemanticM, uStateM} D G O)
    [Fintype (Σ c : D.Color, X.State c)]
    (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔
      DepthRelation X (Fintype.card (Σ c : D.Color, X.State c) - 1) c x y := by
  have hc0 : 1 ≤ numClasses (TotalDepthRel X 0) :=
    one_le_numClasses (TotalDepthRel X 0) ⟨c, x⟩
  have hle :
      Fintype.card (Σ c : D.Color, X.State c) - numClasses (TotalDepthRel X 0) ≤
        Fintype.card (Σ c : D.Color, X.State c) - 1 :=
    Nat.sub_le_sub_left hc0 _
  constructor
  · intro hfe
    exact hfe _
  · intro hN1
    exact (finite_carrier_stabilization_exact X c x y).mpr
      (depthRelation_le_of_le X hle hN1)

/-- **Classic Moore Split-Observation Upper Bound (`N - 2`):** -/
theorem finite_carrier_moore_bound_of_obs_split
    (X : DeterministicSystem.{uSemanticM, uSemanticM, uStateM} D G O)
    [Fintype (Σ c : D.Color, X.State c)]
    (hsplit : ∃ (c₀ : D.Color) (u v : X.State c₀), ¬ PresentEquivalent X c₀ u v)
    (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔
      DepthRelation X (Fintype.card (Σ c : D.Color, X.State c) - 2) c x y := by
  rcases hsplit with ⟨c₀, u, v, hne⟩
  have hc0 : 2 ≤ numClasses (TotalDepthRel X 0) :=
    two_le_numClasses_of_not_rel (totalDepthRel_equivalence X 0)
      (fun h => hne ((totalDepthRel_mk_iff X 0 c₀ u v).mp h))
  have hle :
      Fintype.card (Σ c : D.Color, X.State c) - numClasses (TotalDepthRel X 0) ≤
        Fintype.card (Σ c : D.Color, X.State c) - 2 :=
    Nat.sub_le_sub_left hc0 _
  constructor
  · intro hfe
    exact hfe _
  · intro hN2
    exact (finite_carrier_stabilization_exact X c x y).mpr
      (depthRelation_le_of_le X hle hN2)

theorem single_color_moore_bound
    [Unique D.Color]
    (X : DeterministicSystem.{uSemanticM, uSemanticM, uStateM} D G O)
    [Fintype (X.State default)]
    (x y : X.State default) :
    FutureEquivalent X default x y ↔
      DepthRelation X (Fintype.card (X.State default) - 1) default x y := by
  letI : Fintype D.Color := Fintype.ofSubsingleton default
  letI : ∀ c : D.Color, Fintype (X.State c) := fun c =>
    (Unique.eq_default c).symm ▸ (inferInstance : Fintype (X.State default))
  have hcard : Fintype.card (Σ c : D.Color, X.State c) = Fintype.card (X.State default) := by
    rw [Fintype.card_sigma, Fintype.sum_unique]
  simpa [hcard] using finite_carrier_moore_bound X default x y

theorem single_color_moore_bound_of_obs_split
    [Unique D.Color]
    (X : DeterministicSystem.{uSemanticM, uSemanticM, uStateM} D G O)
    [Fintype (X.State default)]
    (hsplit : ∃ u v : X.State default, ¬ PresentEquivalent X default u v)
    (x y : X.State default) :
    FutureEquivalent X default x y ↔
      DepthRelation X (Fintype.card (X.State default) - 2) default x y := by
  letI : Fintype D.Color := Fintype.ofSubsingleton default
  letI : ∀ c : D.Color, Fintype (X.State c) := fun c =>
    (Unique.eq_default c).symm ▸ (inferInstance : Fintype (X.State default))
  have hcard : Fintype.card (Σ c : D.Color, X.State c) = Fintype.card (X.State default) := by
    rw [Fintype.card_sigma, Fintype.sum_unique]
  rcases hsplit with ⟨u, v, hne⟩
  simpa [hcard] using finite_carrier_moore_bound_of_obs_split X ⟨default, u, v, hne⟩ default x y

/-- Terminal behavioral quotient stabilization at finite horizon `N - 1`. -/
theorem crystalQuotient_eq_iff_depthRelation_moore
    (X : DeterministicSystem.{uSemanticM, uSemanticM, uStateM} D G O)
    [Fintype (Σ c : D.Color, X.State c)]
    (c : D.Color) (x y : X.State c) :
    crystalQuotient X c x = crystalQuotient X c y ↔
      DepthRelation X (Fintype.card (Σ c : D.Color, X.State c) - 1) c x y :=
  (crystalQuotient_eq_iff X c x y).trans (finite_carrier_moore_bound X c x y)

end MooreUpperBound

/-! ### Section 6.4: Exact Tightness of Both Bounds (`N - 2` and `N - 1`) -/

section Tightness

open DeterministicSystem

/-- **Tightness of the `N - 2` Moore Bound:**
for every `k : ℕ`, `delaySystem k` has `N = k + 3` states with split present observations;
horizon `N - 2 = k + 1` certifies future equivalence, while `N - 3 = k` strictly fails. -/
theorem moore_bound_tight (k : ℕ) :
    Fintype.card ((delaySystem k).State ()) = k + 3 ∧
      (∀ x y : (delaySystem k).State (),
        FutureEquivalent (delaySystem k) () x y ↔
          DepthRelation (delaySystem k) (Fintype.card ((delaySystem k).State ()) - 2) () x y) ∧
      (∃ x y : (delaySystem k).State (),
        DepthRelation (delaySystem k) (Fintype.card ((delaySystem k).State ()) - 3) () x y ∧
          ¬ FutureEquivalent (delaySystem k) () x y) := by
  have hcard : Fintype.card ((delaySystem k).State ()) = k + 3 := Fintype.card_fin (k + 3)
  refine ⟨hcard, ?_, ?_⟩
  · intro x y
    apply single_color_moore_bound_of_obs_split (delaySystem k)
    refine ⟨⟨0, by omega⟩, ⟨1, by omega⟩, ?_⟩
    intro h
    have h0 := h ()
    simp [delaySystem] at h0
  · refine ⟨⟨k + 1, by omega⟩, ⟨k + 2, by omega⟩, ?_, delaySystem_not_futureEquivalent k⟩
    rw [hcard]
    exact delaySystem_depth_k k

/-- **Tightness of the General `N - 1` `DeterministicSystem` Bound:**
for every `k : ℕ`, `tightDelaySystem k` has `N = k + 2` states; horizon `N - 1 = k + 1` certifies
future equivalence, while `N - 2 = k` strictly fails. -/
theorem general_bound_tight (k : ℕ) :
    Fintype.card ((tightDelaySystem k).State ()) = k + 2 ∧
      (∀ x y : (tightDelaySystem k).State (),
        FutureEquivalent (tightDelaySystem k) () x y ↔
          DepthRelation (tightDelaySystem k) (Fintype.card ((tightDelaySystem k).State ()) - 1) () x y) ∧
      (∃ x y : (tightDelaySystem k).State (),
        DepthRelation (tightDelaySystem k) (Fintype.card ((tightDelaySystem k).State ()) - 2) () x y ∧
          ¬ FutureEquivalent (tightDelaySystem k) () x y) := by
  have hcard : Fintype.card ((tightDelaySystem k).State ()) = k + 2 := Fintype.card_fin (k + 2)
  refine ⟨hcard, ?_, ?_⟩
  · intro x y
    exact single_color_moore_bound (tightDelaySystem k) x y
  · rcases tightDelaySystem_depth_k_and_not_succ k with ⟨hk, hnot⟩
    refine ⟨⟨k, by omega⟩, ⟨k + 1, by omega⟩, ?_, fun hfe => hnot (hfe (k + 1))⟩
    rw [hcard]
    exact hk

end Tightness

end StandaloneProofs.AutomataAndObservability.DiffusionScoreSDEGeometryAndTweedieEulerWall
