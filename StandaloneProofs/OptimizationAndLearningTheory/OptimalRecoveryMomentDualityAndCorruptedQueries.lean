import Mathlib

/-!
# Optimal Recovery, Finite Moment-Matching Minimax Duality & Corrupted-Query Complexity

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
unifying Micchelli–Rivlin optimal recovery on centrally symmetric convex signal classes, finite
moment-matching minimax duality with and without observation noise, simultaneous vector recovery
and Helly variance obstructions, robust multiclass separation, marginal-window identifiability,
Ulam–Rényi adaptive corrupted-query capacity, unreliable coordinate-sum query complexity with
rechecks, sparse adversarial readout errors, and finite-horizon sequential mechanism audits:

1. **Section 1 — Shared Primitives:**
   - Discrete probability distributions `IsProbDist`, total variation `tvDist`, scalar midpoint
     bound `scalar_midpoint_bound`, Hahn–Banach coordinate-budget separation
     `feasible_iff_all_payoffs`, Möbius–Harsanyi inversion `mobiusSynergy` /
     `mobius_harsanyi_inversion` / `mobius_harsanyi_unique`, and finite incidence double-counting
     `incidence_sum_eq_card_weighted_sum`.
2. **Section 2 — Scalar Optimal Recovery on Centrally Symmetric Convex Classes:**
   - `achievable_iff_zero_data`, `zero_radius_isLeast`, `compact_zero_radius_attained`: exact
     Micchelli–Rivlin / Bakhvalov zero-observation radius characterization for worst-case scalar
     recovery under componentwise bounded measurement noise.
   - `bounded_adaptive_zero_path`: adaptive measurement schedules cannot beat the fixed
     zero-transcript schedule on centrally symmetric convex classes.
   - `box_weight_sum_radius` & `corners_not_convex` / `corners_zero_fiber` /
     `corners_global_radius`: exact box radius `min R ε + S` and nonconvex counterexample.
3. **Section 3 — Finite Moment-Matching Duality (Exact & Noisy):**
   - `attained_moment_matching_duality`, `minimax_expectation_decoder`,
     `matched_sensor_tables_iff`, `sharp_shared_sensor_tables`: exact attainment of uniform
     approximation vs. indistinguishable-law duality on finite spaces and sensor-table subspaces.
   - `attained_indistinguishable_noisy_laws` & `simplex_noisy_affine_minimax`: extension to
     coordinatewise observation tolerances `ε_j`, proving affine estimators achieve the exact
     minimax risk over all nonlinear decoders.
4. **Section 4 — Noisy Linear Readout Recovery, Vector Enclosing Balls & Multiclass Separation:**
   - `ambiguity_iff_dual_budget`, `decoder_iff_dual_budget`, `sign_decoder_iff_strict_dual`:
     Hahn–Banach dual budget `‖q - g ∘ A‖ + ‖g‖ ≤ r` on normed spaces.
   - `variance_center`, `decoder_iff_variance`, `decoder_iff_small_variances`: Jung/Helly
     minimax enclosing-ball characterization of simultaneous vector recovery via mixtures of
     at most `dim(V) + 1` targets.
   - `decoder_iff_distances`, `decoder_iff_pairwise_dual`: exact metric and pairwise unit-dual
     linear contrast separation of noisy compact convex class regions.
5. **Section 5 — Marginal-Window Intervention Kernel & Payoff Ambiguity:**
   - `moment_invert_pair`, `moment_marginal`, `marginal_null_iff_moment_null`,
     `invisible_subspace_expansion`, `proper_marginal_mutual_singularity`.
   - `payoff_pairing`, `payoff_identifiability`, `proper_marginal_payoff_gap`,
     `sharp_payoff_ambiguity`: exact characterization of payoff identifiability from marginal
     windows via vanishing higher-order Möbius–Harsanyi dividends.
6. **Section 6 — Ulam–Rényi Adaptive Decision Capacity with Corrupted Binary Replies:**
   - `errors_bijective`, `transcript_shell_card`, `transcript_ball_card`, `adaptive_packing`,
     `adaptive_list_capacity`, `two_hypothesis_confusion`, `first_answer_parity_obstruction`.
   - `five_rounds_insufficient`, `six_rounds_suffice`, `five_class_minimum`: exact proof that
     identifying 5 hypotheses with 1 arbitrary lie requires at least 6 adaptive binary rounds
     (where the naive Berlekamp volume bound yields only `30 ≤ 32`).
7. **Section 7 — Corrupted Coordinate-Sum Query Complexity & Conditional Recheck Value:**
   - Single-outlier (`fixed_iff_three`, `causal_query_lower_one`, `causal_query_upper_one`) and
     general `k`-outlier (`fixed_iff_repetitions`, `causal_query_lower`, `causal_query_upper`)
     exact query counts: `(2k + 1)m` nonadaptive vs. `(k + 1)m + k` adaptive.
   - `largest_disagreement_recheck`, `ordinary_noise_floor`, `sharp_query_lower`: noisy
     coordinate recheck attaining the exact ordinary-noise floor `∑ e_i` in `2m + 1` queries.
   - `initial_radius`, `rechecked_radius`, `singleton_radius`, `full_oracle_floor`: exact
     conditional value of one recheck vs. a full ordinary oracle vector.
8. **Section 8 — Sparse Adversarial Readout Errors & Sequential Mechanism Audits:**
   - `decoder_iff_erasure`, `bounded_linear_decoder_eq_zero`, `repeated_reading_threshold`:
     exact `2k`-erasure equivalence for `k` arbitrary readout outliers and collapse of all
     uniformly bounded linear decoders.
   - `attained_value`, `achievable_iff_backward`, `fixed_coverage`, `paired_power_budget`:
     backward-induction minimax rate characterization for adaptive finite-horizon mechanism
     audits and `k / |I|` power limits for nonadaptive audits.

## Prior Art & Attribution
- **Provenance Badge:** `Mechanization of Classical Theorem` + `Exact Sharpness & Unified Framework`.
- **Verified Literature Citations:**
  - **N. S. Bakhvalov**, "On the optimality of linear methods for operator approximation in
    convex classes of functions," *USSR Comput. Math. Math. Phys.* 11(4):244–249, 1971.
  - **Charles A. Micchelli, Theodore J. Rivlin & Shmuel Winograd**, "The recovery of functions
    from a finite number of data," *Numerische Mathematik* 26:191–200, 1976; and **Charles A.
    Micchelli & Theodore J. Rivlin**, "A Survey of Optimal Recovery," in *Optimal Estimation in
    Approximation Theory* (Plenum, 1977), pp. 1–54.
  - **Joseph F. Traub & Henryk Woźniakowski**, *A General Theory of Optimal Algorithms*
    (Academic Press, 1980) (Information-Based Complexity: radius of information and adaptive vs.
    nonadaptive optimality).
  - **Mahdi Ettehad & Simon Foucart**, "Instances of computational optimal recovery: dealing with
    observation errors," *SIAM/ASA Journal on Uncertainty Quantification* 9(4):1438–1456, 2021;
    and **Simon Foucart**, *Mathematical Pictures at a Data Science Exhibition* (Cambridge
    University Press, 2022).
  - **Yihong Wu & Pengkun Yang**, "Optimal estimation of Gaussian mixtures via denoised method of
    moments," *Annals of Statistics* 48(4), 2020 / "Chebyshev polynomials, moment matching, and
    optimal estimation of the unseen," *Annals of Statistics* 47(2), 2019 (moment-matching
    minimax duality).
  - **Alfréd Rényi**, "On a problem of information theory," *MTA Mat. Kut. Int. Közl.* 6:505–516,
    1961; **Stanisław M. Ulam**, *Adventures of a Mathematician* (1976); **Elwyn R. Berlekamp**,
    "Block coding for the binary symmetric channel with noiseless, delayless feedback," in *Error
    Correcting Codes* (Wiley, 1968); and **Andrzej Pelc**, "Searching games with errors—fifty
    years of coping with liars," *Theoretical Computer Science* 270(1–2):71–109, 2002.
  - **Akiko Takeda, Hiroyuki Mitsugi & Takafumi Kanamori**, "A unified classification model based
    on robust optimization," *ICML 2012* / *Neural Computation* 25(3), 2013.
- **Exact Contribution Beyond Literature:**
  - Mechanizes the full suite of optimal-recovery, noisy moment-matching, Helly variance,
    marginal-window Möbius ambiguity, Ulam–Rényi parity obstruction (`five_class_minimum`),
    exact `(k + 1)m + k` vs. `(2k + 1)m` corrupted coordinate-sum complexity, and conditional
    recheck vs. full-oracle floor theorems in one self-contained `0 sorry` Lean 4 development.

## Scope & Non-Claims
- Optimal recovery on signal classes (`achievable_iff_zero_data`, `bounded_adaptive_zero_path`)
  requires convexity and central symmetry (`∀ x ∈ K, -x ∈ K`); the nonconvex `corners` witness
  explicitly demonstrates failure without convexity.
- Moment-matching duality (`attained_moment_matching_duality`, `simplex_noisy_affine_minimax`),
  marginal-window identifiability, Ulam–Rényi capacity, and sequential audits operate on finite
  discrete index spaces (`[Fintype ...]`); infinite-dimensional continuous-measure extensions are
  not treated in this file.
- Corrupted-query bounds assume deterministic worst-case adversaries (at most `k` arbitrary
  corruptions); stochastic/i.i.d. noise channel models are outside this file's scope.
-/

set_option autoImplicit false

namespace StandaloneProofs.OptimizationAndLearningTheory.OptimalRecoveryMomentDualityAndCorruptedQueries

open scoped BigOperators Pointwise
open Finset

/-! ## Section 1: Shared Primitives -/

section SharedPrimitives

/-- A finite discrete probability distribution on `α`. -/
def IsProbDist {α : Type*} [Fintype α] (p : α → ℝ) : Prop :=
  (∀ a : α, 0 ≤ p a) ∧ (∑ a : α, p a) = 1

/-- Total variation distance `TV(p, q) = (1 / 2) ∑_a |p a - q a|` on a finite space `α`. -/
noncomputable def tvDist {α : Type*} [Fintype α] (p q : α → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ a : α, |p a - q a|

theorem tvDist_le_one {α : Type*} [Fintype α] {p q : α → ℝ}
    (hp : IsProbDist p) (hq : IsProbDist q) : tvDist p q ≤ 1 := by
  unfold tvDist
  have hsum : ∑ a : α, |p a - q a| ≤ (∑ a : α, p a) + (∑ a : α, q a) := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_le_sum fun a _ => abs_le.mpr ⟨by linarith [hp.1 a, hq.1 a], by linarith [hp.1 a, hq.1 a]⟩
  rw [hp.2, hq.2] at hsum; linarith

/-- The midpoint encloses every scalar in a supplied interval with half its width. -/
theorem scalar_midpoint_bound (lo hi x : ℝ) (hlo : lo ≤ x) (hhi : x ≤ hi) :
    |x - (lo + hi) / 2| ≤ (hi - lo) / 2 := by
  exact abs_le.mpr ⟨by linarith, by linarith⟩

/-- Each scalar answer lies within the noise budget for the query chosen from precisely
its earlier answers. The history length supplies the query index to the policy. -/
def Admissible {V D : Type*} [AddCommGroup V] [Module ℝ V] {m : ℕ}
    (probe : D → V →ₗ[ℝ] ℝ) (next : List ℝ → D) (ε : ℝ)
    (x : V) (s : Fin m → ℝ) : Prop :=
  ∀ i : Fin m, |s i - probe (next ((List.ofFn s).take i.val)) x| ≤ ε

/-- Harsanyi dividend (Möbius synergy) of a set function `f : Finset ι → ℝ` on `T`:
`Δ_f(T) = ∑_{U ⊆ T} (-1)^(|T| - |U|) f(U)`. -/
def mobiusSynergy {ι : Type*} [DecidableEq ι] (f : Finset ι → ℝ) (T : Finset ι) : ℝ :=
  ∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * f U

private lemma sum_powerset_insert {ι : Type*} [DecidableEq ι] {x : ι} {s : Finset ι}
    (hx : x ∉ s) (g : Finset ι → ℝ) :
    ∑ U ∈ (insert x s).powerset, g U =
      (∑ U ∈ s.powerset, g U) + ∑ U ∈ s.powerset, g (insert x U) := by
  rw [Finset.powerset_insert, Finset.sum_union, Finset.sum_image]
  · intro U hU V hV hEq
    have hxU : x ∉ U := fun h => hx (Finset.mem_powerset.mp hU h)
    have hxV : x ∉ V := fun h => hx (Finset.mem_powerset.mp hV h)
    simpa [Finset.erase_insert hxU, Finset.erase_insert hxV] using congrArg (·.erase x) hEq
  · refine Finset.disjoint_left.mpr fun T hTs hTimg => ?_
    rcases Finset.mem_image.mp hTimg with ⟨U, _, rfl⟩
    exact hx (Finset.mem_powerset.mp hTs (Finset.mem_insert_self x U))

private theorem sum_powerset_neg_one_pow {ι : Type*} [DecidableEq ι] (A : Finset ι) :
    ∑ V ∈ A.powerset, (-1 : ℝ) ^ V.card = if A = ∅ then 1 else 0 := by
  induction A using Finset.induction_on with
  | empty => simp
  | insert x s hx _ =>
    rw [sum_powerset_insert hx, if_neg (Finset.insert_ne_empty x s)]
    have hneg : ∑ U ∈ s.powerset, (-1 : ℝ) ^ (insert x U).card =
        - ∑ U ∈ s.powerset, (-1 : ℝ) ^ U.card := by
      rw [← Finset.sum_neg_distrib]
      refine Finset.sum_congr rfl fun U hU => ?_
      rw [Finset.card_insert_of_notMem (fun h => hx (Finset.mem_powerset.mp hU h)), pow_succ]; ring
    rw [hneg]; ring

/-- Exact Möbius–Harsanyi inversion on `Finset ι`. -/
theorem mobius_harsanyi_inversion {ι : Type*} [DecidableEq ι] (f : Finset ι → ℝ) (S : Finset ι) :
    ∑ T ∈ S.powerset, mobiusSynergy f T = f S := by
  unfold mobiusSynergy
  have hinner : ∀ T ∈ S.powerset,
      ∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * f U =
        ∑ U ∈ S.powerset, if U ⊆ T then (-1 : ℝ) ^ (T.card - U.card) * f U else 0 := fun T hT => by
    rw [← Finset.sum_filter]
    refine Finset.sum_congr (by
      ext U; simp only [Finset.mem_powerset, Finset.mem_filter]
      exact ⟨fun hUT => ⟨hUT.trans (Finset.mem_powerset.mp hT), hUT⟩, And.right⟩) fun _ _ => rfl
  rw [Finset.sum_congr rfl hinner, Finset.sum_comm]
  have hcoef : ∀ U ∈ S.powerset,
      ∑ T ∈ S.powerset, (if U ⊆ T then (-1 : ℝ) ^ (T.card - U.card) * f U else 0) =
        if U = S then f S else 0 := fun U hU => by
    have hUS : U ⊆ S := Finset.mem_powerset.mp hU
    rw [← Finset.sum_filter, ← Finset.sum_mul]
    have hbij : ∑ T ∈ S.powerset.filter (fun T => U ⊆ T), (-1 : ℝ) ^ (T.card - U.card) =
        ∑ V ∈ (S \ U).powerset, (-1 : ℝ) ^ V.card := by
      refine Finset.sum_bij (fun T _ => T \ U)
        (fun T hT => Finset.mem_powerset.mpr
          (Finset.sdiff_subset_sdiff (Finset.mem_powerset.mp (Finset.mem_filter.mp hT).1) Subset.rfl))
        (fun T₁ hT₁ T₂ hT₂ hEq => by
          rw [← Finset.sdiff_union_of_subset (Finset.mem_filter.mp hT₁).2, hEq,
            Finset.sdiff_union_of_subset (Finset.mem_filter.mp hT₂).2])
        (fun V hV => ⟨V ∪ U, Finset.mem_filter.mpr ⟨Finset.mem_powerset.mpr
            (Finset.union_subset ((Finset.mem_powerset.mp hV).trans Finset.sdiff_subset) hUS),
            Finset.subset_union_right⟩,
          Finset.union_sdiff_cancel_right
            (Finset.disjoint_of_subset_left (Finset.mem_powerset.mp hV) Finset.sdiff_disjoint)⟩)
        (fun T hT => by
          have := Finset.card_sdiff_add_card_eq_card (Finset.mem_filter.mp hT).2
          rw [show T.card - U.card = (T \ U).card by omega])
    rw [hbij, sum_powerset_neg_one_pow]
    have hiff : S \ U = ∅ ↔ U = S := by
      rw [Finset.sdiff_eq_empty_iff_subset]
      exact ⟨fun h => Finset.Subset.antisymm hUS h, fun h => h ▸ Subset.rfl⟩
    by_cases hEq : U = S <;> simp [hiff, hEq]
  rw [Finset.sum_congr rfl hcoef, Finset.sum_ite_eq']; simp

/-- Uniqueness of the Möbius–Harsanyi synergy decomposition on `Finset ι`. -/
theorem mobius_harsanyi_unique {ι : Type*} [DecidableEq ι] (f g : Finset ι → ℝ)
    (hrec : ∀ S : Finset ι, ∑ T ∈ S.powerset, g T = f S) (T : Finset ι) :
    g T = mobiusSynergy f T := by
  symm; unfold mobiusSynergy
  have hsub_f : ∀ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * f U =
      ∑ W ∈ T.powerset, if W ⊆ U then (-1 : ℝ) ^ (T.card - U.card) * g W else 0 := fun U hU => by
    rw [← hrec U, Finset.mul_sum, ← Finset.sum_filter]
    refine Finset.sum_congr (by
      ext W; simp only [Finset.mem_powerset, Finset.mem_filter]
      exact ⟨fun hWU => ⟨hWU.trans (Finset.mem_powerset.mp hU), hWU⟩, And.right⟩) fun _ _ => rfl
  rw [Finset.sum_congr rfl hsub_f, Finset.sum_comm]
  have hcoef : ∀ W ∈ T.powerset,
      ∑ U ∈ T.powerset, (if W ⊆ U then (-1 : ℝ) ^ (T.card - U.card) * g W else 0) =
        if W = T then g T else 0 := fun W hW => by
    have hWT : W ⊆ T := Finset.mem_powerset.mp hW
    rw [← Finset.sum_filter, ← Finset.sum_mul]
    have hbij : ∑ U ∈ T.powerset.filter (fun U => W ⊆ U), (-1 : ℝ) ^ (T.card - U.card) =
        ∑ V ∈ (T \ W).powerset, (-1 : ℝ) ^ V.card := by
      refine Finset.sum_bij (fun U _ => T \ U)
        (fun U hU => Finset.mem_powerset.mpr (Finset.sdiff_subset_sdiff Subset.rfl (Finset.mem_filter.mp hU).2))
        (fun U₁ hU₁ U₂ hU₂ hEq => by
          rw [← Finset.sdiff_sdiff_eq_self (Finset.mem_powerset.mp (Finset.mem_filter.mp hU₁).1), hEq,
            Finset.sdiff_sdiff_eq_self (Finset.mem_powerset.mp (Finset.mem_filter.mp hU₂).1)])
        (fun V hV => ⟨T \ V, Finset.mem_filter.mpr ⟨Finset.mem_powerset.mpr Finset.sdiff_subset,
            fun x hx => Finset.mem_sdiff.mpr
              ⟨hWT hx, fun hxV => (Finset.mem_sdiff.mp (Finset.mem_powerset.mp hV hxV)).2 hx⟩⟩,
          Finset.sdiff_sdiff_eq_self ((Finset.mem_powerset.mp hV).trans Finset.sdiff_subset)⟩)
        (fun U hU => by
          have := Finset.card_sdiff_add_card_eq_card (Finset.mem_powerset.mp (Finset.mem_filter.mp hU).1)
          rw [show T.card - U.card = (T \ U).card by omega])
    rw [hbij, sum_powerset_neg_one_pow]
    have hiff : T \ W = ∅ ↔ W = T := by
      rw [Finset.sdiff_eq_empty_iff_subset]
      exact ⟨fun h => Finset.Subset.antisymm hWT h, fun h => h ▸ Subset.rfl⟩
    by_cases hEq : W = T <;> simp [hiff, hEq]
  rw [Finset.sum_congr rfl hcoef, Finset.sum_ite_eq']; simp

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

/-- Double-counting incidence identity: summing weighted membership across elements equals
summing cardinality-weighted masses across sets. -/
theorem incidence_sum_eq_card_weighted_sum {E P : Type*} [Fintype E] [DecidableEq E] [Fintype P]
    (S : P → Finset E) (w : P → ℝ) :
    (∑ e : E, ∑ p : P, if e ∈ S p then w p else 0) =
      ∑ p : P, ((S p).card : ℝ) * w p := by
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun p _ => ?_
  rw [Finset.sum_ite_mem, Finset.univ_inter, Finset.sum_const, nsmul_eq_mul]

end SharedPrimitives

/-! ## Section 2: Scalar Optimal Recovery on Centrally Symmetric Convex Classes -/

section BoundedAdaptiveRecovery

noncomputable section

variable {V D : Type*} [AddCommGroup V] [Module ℝ V] {m : ℕ}

/-- A reported observation and a true signal are consistent at every coordinate. -/
def FitsLinear (A : V →ₗ[ℝ] (Fin m → ℝ)) (ε : ℝ) (x : V) (s : Fin m → ℝ) : Prop :=
  ∀ i, |s i - A x i| ≤ ε

/-- Uniform worst-case scalar recovery with a fixed measurement map. -/
def Achievable (K : Set V) (A : V →ₗ[ℝ] (Fin m → ℝ)) (L : V →ₗ[ℝ] ℝ) (ε B : ℝ) : Prop :=
  ∃ d : (Fin m → ℝ) → ℝ, ∀ x ∈ K, ∀ s, FitsLinear A ε x s → |d s - L x| ≤ B

private theorem opposite_targets {a t B : ℝ} (hp : |a - t| ≤ B) (hm : |a - -t| ≤ B) :
    |t| ≤ B := by
  rw [abs_le] at hp hm ⊢
  constructor <;> linarith

private theorem center_bound {S : Set ℝ} {B : ℝ} (hdiam : ∀ a ∈ S, ∀ b ∈ S, a - b ≤ 2 * B)
    {x : ℝ} (hx : x ∈ S) : |(sInf S + sSup S) / 2 - x| ≤ B := by
  have hnb : S.Nonempty := ⟨x, hx⟩
  have hbelow : BddBelow S := ⟨x - 2 * B, fun a ha => by linarith [hdiam x hx a ha]⟩
  have habove : BddAbove S := ⟨x + 2 * B, fun a ha => by linarith [hdiam a ha x hx]⟩
  have hwidth : sSup S ≤ sInf S + 2 * B := by
    refine csSup_le hnb fun a ha => ?_
    have hb : a - 2 * B ≤ sInf S := le_csInf hnb fun b hb => by linarith [hdiam a ha b hb]
    linarith
  rw [abs_sub_comm]
  exact (scalar_midpoint_bound _ _ _ (csInf_le hbelow hx) (le_csSup habove hx)).trans (by linarith)

/-- **Micchelli–Rivlin Zero-Data Optimal Recovery Radius:**
The exact budget is controlled by the target values compatible with a zero observation.
The universal equivalence holds even when the best bound is infinite. -/
theorem achievable_iff_zero_data (K : Set V) (hc : Convex ℝ K) (hs : ∀ x ∈ K, -x ∈ K)
    (A : V →ₗ[ℝ] (Fin m → ℝ)) (L : V →ₗ[ℝ] ℝ) (ε B : ℝ) :
    Achievable K A L ε B ↔ ∀ z ∈ K, (∀ i, |A z i| ≤ ε) → |L z| ≤ B := by
  constructor
  · rintro ⟨d, good⟩ z hz hf
    apply opposite_targets (a := d 0)
    · exact good z hz 0 fun i => by simpa using hf i
    · rw [← map_neg]
      exact good (-z) (hs z hz) 0 fun i => by simpa using hf i
  · intro hzero
    let fiber := fun s : Fin m → ℝ => {t : ℝ | ∃ x ∈ K, FitsLinear A ε x s ∧ L x = t}
    refine ⟨fun s => (sInf (fiber s) + sSup (fiber s)) / 2, fun x hx s hfit => ?_⟩
    apply center_bound (S := fiber s) _ (show L x ∈ fiber s from ⟨x, hx, hfit, rfl⟩)
    rintro _ ⟨u, hu, fu, rfl⟩ _ ⟨v, hv, fv, rfl⟩
    let z := (1 / 2 : ℝ) • u + (1 / 2 : ℝ) • (-v)
    have hz : z ∈ K := hc hu (hs v hv) (by norm_num) (by norm_num) (by norm_num)
    have hfits (i : Fin m) : |A z i| ≤ ε := by
      have hu' := abs_le.mp (fu i)
      have hv' := abs_le.mp (fv i)
      simp only [z, map_add, map_smul, map_neg, Pi.add_apply, Pi.smul_apply, Pi.neg_apply,
        smul_eq_mul]
      rw [abs_le]
      constructor <;> linarith
    have hb := le_trans (le_abs_self (L z)) (hzero z hz hfits)
    simp only [z, map_add, map_smul, map_neg, smul_eq_mul] at hb
    linarith

/-- If zero is in the class and its compatible target values are bounded, their supremum
is an attained minimax error budget. A worst-case signal need not attain the supremum. -/
theorem zero_radius_isLeast (K : Set V) (hc : Convex ℝ K) (hs : ∀ x ∈ K, -x ∈ K)
    (h0 : (0 : V) ∈ K) (A : V →ₗ[ℝ] (Fin m → ℝ)) (L : V →ₗ[ℝ] ℝ) {ε : ℝ} (he : 0 ≤ ε)
    (hb : BddAbove ((fun z => |L z|) '' {z ∈ K | ∀ i, |A z i| ≤ ε})) :
    IsLeast {B | Achievable K A L ε B} (sSup ((fun z => |L z|) '' {z ∈ K | ∀ i, |A z i| ≤ ε})) := by
  have hnon : ((fun z => |L z|) '' {z ∈ K | ∀ i, |A z i| ≤ ε}).Nonempty :=
    ⟨_, 0, ⟨h0, by simpa using fun _ : Fin m => he⟩, rfl⟩
  constructor
  · exact (achievable_iff_zero_data K hc hs A L _ _).mpr fun z hz hf =>
      le_csSup hb ⟨z, ⟨hz, hf⟩, rfl⟩
  · intro B hB
    apply csSup_le hnon
    rintro _ ⟨z, ⟨hz, hf⟩, rfl⟩
    exact (achievable_iff_zero_data K hc hs A L _ B).mp hB z hz hf

/-- On a compact model with continuous measurements and target, a genuine signal realizes the
sharp budget. Its negative gives a second signal with the identical zero observation. -/
theorem compact_zero_radius_attained {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (K : Set E) (hcompact : IsCompact K) (hc : Convex ℝ K) (hs : ∀ x ∈ K, -x ∈ K)
    (h0 : (0 : E) ∈ K) (A : E →ₗ[ℝ] (Fin m → ℝ)) (L : E →ₗ[ℝ] ℝ)
    (hA : Continuous A) (hL : Continuous L) {ε : ℝ} (he : 0 ≤ ε) :
    ∃ z ∈ K, (∀ i, |A z i| ≤ ε) ∧ IsLeast {B | Achievable K A L ε B} |L z| := by
  let Z := K ∩ {z : E | ∀ i, |A z i| ≤ ε}
  have hzclosed : IsClosed {z : E | ∀ i, |A z i| ≤ ε} := by
    rw [Set.setOf_forall]
    exact isClosed_iInter fun i => isClosed_le (((continuous_apply i).comp hA).abs) continuous_const
  have hzcompact : IsCompact Z := hcompact.inter_right hzclosed
  have hzero : (0 : E) ∈ Z := ⟨h0, fun i => by simpa using he⟩
  obtain ⟨z, hz, hm⟩ := hzcompact.exists_isMaxOn ⟨0, hzero⟩ hL.abs.continuousOn
  refine ⟨z, hz.1, hz.2, ?_, ?_⟩
  · exact (achievable_iff_zero_data K hc hs A L _ _).mpr fun w hw hf =>
      hm (show w ∈ Z from ⟨hw, hf⟩)
  · exact fun B hB => (achievable_iff_zero_data K hc hs A L _ B).mp hB z hz.1 hz.2

/-- The fixed schedule followed on zero answers matches any uniform bounded-class adaptive
guarantee. Its decoder may depend on the class through compatible scalar interval endpoints. -/
theorem bounded_adaptive_zero_path (K : Set V) (hc : Convex ℝ K) (hs : ∀ x ∈ K, -x ∈ K)
    (probe : D → V →ₗ[ℝ] ℝ) (next : List ℝ → D) (L : V →ₗ[ℝ] ℝ)
    (d : (Fin m → ℝ) → ℝ) (ε B : ℝ)
    (good : ∀ x ∈ K, ∀ s, Admissible probe next ε x s → |d s - L x| ≤ B) :
    Achievable K (LinearMap.pi fun i : Fin m => probe (next (List.replicate i.val 0))) L ε B := by
  apply (achievable_iff_zero_data K hc hs _ _ _ _).mpr
  intro z hz hf
  have fitZero (x : V) (h : ∀ i : Fin m, |probe (next (List.replicate i.val 0)) x| ≤ ε) :
      Admissible probe next ε x (0 : Fin m → ℝ) := by
    intro i
    have hp : (List.ofFn (0 : Fin m → ℝ)).take i.val = List.replicate i.val 0 := by
      change (List.ofFn fun _ : Fin m => (0 : ℝ)).take i.val = _
      simp [List.ofFn_const]
    simpa only [hp, Pi.zero_apply, zero_sub, abs_neg] using h i
  apply opposite_targets (good z hz 0 (fitZero z hf))
  rw [← map_neg]
  exact good (-z) (hs z hz) 0 (fitZero _ (fun i => by simpa using hf i))

/-- With weights bounded by a rectangle, one noisy read of the first weight predicts the
sum of both weights to exactly the bounded first-coordinate error plus the unseen radius. -/
theorem box_weight_sum_radius (R S ε B : ℝ) (hR : 0 ≤ R) (hS : 0 ≤ S) (he : 0 ≤ ε) :
    (∃ d : ℝ → ℝ, ∀ a b y : ℝ, |a| ≤ R → |b| ≤ S → |y - a| ≤ ε → |d y - (a + b)| ≤ B) ↔
      min R ε + S ≤ B := by
  let r := min R ε
  have hr : 0 ≤ r := le_min hR he
  have habs : |r| ≤ R := (abs_of_nonneg hr).le.trans (min_le_left _ _)
  have hnoise : |r| ≤ ε := (abs_of_nonneg hr).le.trans (min_le_right _ _)
  constructor
  · rintro ⟨d, hd⟩
    have hp := hd r S 0 habs (abs_of_nonneg hS).le (by simpa using hnoise)
    have hm := hd (-r) (-S) 0 (by simpa using habs) (by rw [abs_neg, abs_of_nonneg hS])
      (by simpa using hnoise)
    rw [abs_le] at hp hm
    change r + S ≤ B
    linarith
  · intro hb
    by_cases h : R ≤ ε
    · rw [min_eq_left h] at hb
      refine ⟨fun _ => 0, fun a b _ ha hbb _ => ?_⟩
      simpa only [zero_sub, abs_neg] using (abs_add_le a b).trans ((add_le_add ha hbb).trans hb)
    · rw [min_eq_right (le_of_not_ge h)] at hb
      refine ⟨id, fun a b y _ hbb hya => ?_⟩
      change |y - (a + b)| ≤ B
      rw [show y - (a + b) = (y - a) + -b by ring]
      exact (abs_add_le _ _).trans ((add_le_add hya ((abs_neg b).le.trans hbb)).trans hb)

/-- The origin and the four square corners form a bounded symmetric, nonconvex signal class. -/
def corners (w : ℝ × ℝ) : Prop := (w.1 = 0 ∧ w.2 = 0) ∨ (|w.1| = 1 ∧ |w.2| = 1)

theorem corners_symmetric (w : ℝ × ℝ) : corners (-w) ↔ corners w := by simp [corners]

theorem corners_not_convex : ¬ Convex ℝ {w | corners w} := by
  intro hc
  have hp : ((1, 1) : ℝ × ℝ) ∈ {w | corners w} := by norm_num [corners]
  have hm : ((-1, 1) : ℝ × ℝ) ∈ {w | corners w} := by norm_num [corners]
  have h := hc hp hm (a := (1 / 2 : ℝ)) (b := 1 / 2) (by norm_num) (by norm_num) (by norm_num)
  norm_num [corners, smul_eq_mul] at h

/-- Measuring the first coordinate exactly collapses the zero fiber to the origin. -/
theorem corners_zero_fiber (w : ℝ × ℝ) (hw : corners w) (hz : w.1 = 0) : w.2 = 0 := by
  simpa [corners, hz] using hw

/-- The same class still has global error one, forced by the target values at observation one. -/
theorem corners_global_radius (B : ℝ) :
    (∃ d : ℝ → ℝ, ∀ w : ℝ × ℝ, corners w → |d w.1 - w.2| ≤ B) ↔ 1 ≤ B := by
  constructor
  · rintro ⟨d, hd⟩
    have hp := hd (1, 1) (by norm_num [corners])
    have hm := hd (1, -1) (by norm_num [corners])
    simpa using opposite_targets hp hm
  · intro hb
    refine ⟨fun _ => 0, fun w hw => ?_⟩
    rcases hw with ⟨_, h⟩ | ⟨_, h⟩
    · simp [h, le_trans zero_le_one hb]
    · simpa [h] using hb

end

end BoundedAdaptiveRecovery

/-! ## Section 3: Finite Moment-Matching Duality (Exact & Noisy) -/

section MomentMatchingDuality

variable {X : Type*} [Fintype X] [Nonempty X]

/-- The expectation of a finite payoff table under a real vector of cell masses. -/
def mean (p g : X → ℝ) := ∑ x, p x * g x

omit [Nonempty X] in
private theorem mean_readout_bound {p : X → ℝ} (hp : IsProbDist p) (g w : X → ℝ) :
    |mean p g - mean p w| ≤ ‖g - w‖ := by
  have he : mean p g - mean p w = ∑ x, p x * (g - w) x := by
    simp only [mean, Pi.sub_apply, mul_sub, Finset.sum_sub_distrib]
  rw [he]
  calc
    _ ≤ ∑ x, |p x * (g - w) x| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ x, p x * ‖g - w‖ := Finset.sum_le_sum fun x _ => by
      rw [abs_mul, abs_of_nonneg (hp.1 _)]
      exact mul_le_mul_of_nonneg_left (norm_le_pi_norm (g - w) x) (hp.1 _)
    _ = _ := by rw [← Finset.sum_mul, hp.2, one_mul]

omit [Nonempty X] in
private theorem coordinates (L : (X → ℝ) →L[ℝ] ℝ) :
    ∃ a : X → ℝ, ∀ f : X → ℝ, L f = mean a f := by
  classical
  let b (x : X) : X → ℝ := Pi.single x 1
  refine ⟨fun x => L (b x), fun f => ?_⟩
  have expand : f = ∑ x, f x • b x := by
    ext x
    simp [b, Finset.sum_apply, Pi.single_apply]
  conv_lhs => rw [expand]
  simp [mean, map_sum, mul_comm]

private theorem probability_difference (L : (X → ℝ) →L[ℝ] ℝ)
    (hbound : ∀ v : X → ℝ, ‖v‖ ≤ 1 → L v ≤ 1) (hconst : L (fun _ => 1) = 0) :
    ∃ p q : X → ℝ, IsProbDist p ∧ IsProbDist q ∧ ∀ v, mean p v - mean q v = 2 * L v := by
  classical
  obtain ⟨a, ha⟩ := coordinates L
  have hmass : ∑ x, a x = 0 := by simpa [ha, mean] using hconst
  let s (x : X) : ℝ := if 0 ≤ a x then 1 else -1
  have hs : ‖s‖ ≤ 1 := (pi_norm_le_iff_of_nonneg zero_le_one).2 fun x => by
    simp only [s]
    split <;> norm_num
  have habs (x : X) : a x * s x = |a x| := by
    by_cases h : 0 ≤ a x
    · simp [s, h, abs_of_nonneg h]
    · simp [s, h, abs_of_nonpos (le_of_not_ge h)]
  let m := ∑ x, |a x|
  have hm : m ≤ 1 := by simpa [ha, mean, habs, m] using hbound s hs
  let base (x : X) : ℝ := if x = Classical.choice (inferInstance : Nonempty X) then 1 - m else 0
  have hb : ∑ x, base x = 1 - m := by simp [base]
  have hpos (x : X) : 0 ≤ base x := by dsimp [base]; split <;> linarith
  let p (x : X) := |a x| + a x + base x
  let q (x : X) := |a x| - a x + base x
  have hp : IsProbDist p := ⟨fun x => by dsimp [p]; linarith [neg_abs_le (a x), hpos x],
    by simp only [p, Finset.sum_add_distrib, hmass, hb]; dsimp [m]; ring⟩
  have hq : IsProbDist q := ⟨fun x => by dsimp [q]; linarith [le_abs_self (a x), hpos x],
    by simp only [q, Finset.sum_add_distrib, Finset.sum_sub_distrib, hmass, hb]; dsimp [m]; ring⟩
  refine ⟨p, q, hp, hq, fun v => ?_⟩
  rw [ha]
  unfold mean
  rw [← Finset.sum_sub_distrib, Finset.mul_sum]
  exact Finset.sum_congr rfl fun x _ => by dsimp only [p, q]; ring

/-- An observable payoff and two normalized probability laws attain both sides of the
moment-matching and uniform-approximation duality on any finite outcome space. -/
theorem attained_moment_matching_duality (W : Submodule ℝ (X → ℝ))
    (h1 : (fun _ : X => (1 : ℝ)) ∈ W) (g : X → ℝ) :
    ∃ w ∈ W, (∀ v ∈ W, ‖g - w‖ ≤ ‖g - v‖) ∧ IsGreatest {r : ℝ | ∃ p q : X → ℝ,
      IsProbDist p ∧ IsProbDist q ∧ (∀ v ∈ W, mean p v = mean q v) ∧ r = mean p g - mean q g}
      (2 * ‖g - w‖) := by
  classical
  letI hclosed : IsClosed (W : Set (X → ℝ)) := W.closed_of_finiteDimensional
  obtain ⟨w, hw, hd⟩ := hclosed.exists_infDist_eq_dist ⟨0, W.zero_mem⟩ g
  rw [dist_eq_norm] at hd
  have hmin (v) (hv : v ∈ W) : ‖g - w‖ ≤ ‖g - v‖ := by
    simpa [← hd, dist_eq_norm] using Metric.infDist_le_dist_of_mem (x := g) hv
  obtain ⟨F, hF, hFg⟩ := exists_dual_vector'' ℝ (W.mkQ g)
  let L := F.comp W.mkQL
  have hnull (v) (hv : v ∈ W) : L v = 0 := by
    change F (Submodule.Quotient.mk v) = 0
    rw [(Submodule.Quotient.mk_eq_zero W).mpr hv, map_zero]
  have hbound (v) (hv : ‖v‖ ≤ 1) : L v ≤ 1 := by
    apply (le_abs_self _).trans
    exact (F.unit_le_opNorm _ ((Submodule.Quotient.norm_mk_le W v).trans hv)).trans hF
  obtain ⟨p, q, hp, hq, hgap⟩ := probability_difference L hbound (hnull _ h1)
  have hval : L g = ‖g - w‖ := by
    change F (W.mkQ g) = _
    rw [hFg, ← hd]
    exact QuotientAddGroup.norm_mk (S := W.toAddSubgroup) g
  refine ⟨w, hw, hmin, ⟨⟨p, q, hp, hq, ?_, by rw [hgap, hval]⟩, ?_⟩⟩
  · intro v hv
    apply sub_eq_zero.mp
    rw [hgap, hnull v hv, mul_zero]
  · rintro r ⟨p', q', hp', hq', agree, rfl⟩
    have pbound := (abs_le.mp (mean_readout_bound hp' g w)).2
    have qbound := (abs_le.mp (mean_readout_bound hq' g w)).1
    linarith [agree w hw]

/-- For every deterministic decoder of the full observed moment record, an observable linear
payoff does at least as well in worst-case absolute error over all probability laws. -/
theorem minimax_expectation_decoder (W : Submodule ℝ (X → ℝ))
    (h1 : (fun _ : X => (1 : ℝ)) ∈ W) (g : X → ℝ) (r : ℝ) :
    (∃ D : (W → ℝ) → ℝ, ∀ p : X → ℝ, IsProbDist p →
      |mean p g - D (fun v => mean p (v : X → ℝ))| ≤ r) ↔
      ∃ w ∈ W, ‖g - w‖ ≤ r := by
  constructor
  · rintro ⟨D, hD⟩
    obtain ⟨w, hw, _, hi⟩ := attained_moment_matching_duality W h1 g
    obtain ⟨p, q, hp, hq, hmatch, hgap⟩ := hi.1
    have heq : (fun v : W => mean p (v : X → ℝ)) = fun v : W => mean q (v : X → ℝ) :=
      funext fun v => hmatch v v.2
    have hhi := (abs_le.mp (hD p hp)).2
    have hlo := (abs_le.mp (hD q hq)).1
    rw [heq] at hhi
    exact ⟨w, hw, by linarith⟩
  · rintro ⟨w, hw, he⟩
    exact ⟨fun r => r ⟨w, hw⟩, fun p hp => (mean_readout_bound hp g w).trans he⟩

section SensorTables

variable {J : Type*} {Y : J → Type*} [∀ j, DecidableEq (Y j)]

/-- The additive observable space for separate sensor tables on a common finite latent space. -/
def sensorSpace (obs : ∀ j, X → Y j) : Submodule ℝ (X → ℝ) :=
  Submodule.span ℝ (insert (fun _ : X => (1 : ℝ))
    {v : X → ℝ | ∃ (j : J) (y : Y j), v = fun x => if obs j x = y then 1 else 0})

omit [Nonempty X] in
private theorem mean_indicator (p : X → ℝ) (obs : ∀ j, X → Y j) (j : J) (y : Y j) :
    mean p (fun x => if obs j x = y then 1 else 0) =
      ∑ x ∈ Finset.univ.filter (fun x => obs j x = y), p x := by
  classical
  simp only [mean, Finset.sum_filter]
  exact Finset.sum_congr rfl fun x _ => by by_cases h : obs j x = y <;> simp [h]

omit [Nonempty X] in
/-- Exact equality of every cell of every sensor is equivalent to matching the observable space. -/
theorem matched_sensor_tables_iff (obs : ∀ j, X → Y j) {p q : X → ℝ}
    (hp : IsProbDist p) (hq : IsProbDist q) :
    (∀ v ∈ sensorSpace obs, mean p v = mean q v) ↔ ∀ (j : J) (y : Y j),
      (∑ x ∈ Finset.univ.filter (fun x => obs j x = y), p x) =
        ∑ x ∈ Finset.univ.filter (fun x => obs j x = y), q x := by
  constructor
  · intro h j y
    rw [← mean_indicator p obs, ← mean_indicator q obs]
    exact h _ (Submodule.subset_span (Set.mem_insert_of_mem _ ⟨j, y, rfl⟩))
  · intro h v hv
    induction hv using Submodule.span_induction with
    | mem v hv =>
      rcases Set.mem_insert_iff.mp hv with rfl | ⟨j, y, rfl⟩
      · simp [mean, hp.2, hq.2]
      · simpa only [mean_indicator] using h j y
    | zero => simp [mean]
    | add u v _ _ hu hv =>
      simp only [mean, Pi.add_apply, mul_add, Finset.sum_add_distrib] at *
      rw [hu, hv]
    | smul c v _ hv =>
      change (∑ x, p x * (c * v x)) = ∑ x, q x * (c * v x)
      simp_rw [mul_left_comm (b := c), ← Finset.mul_sum]
      rw [show (∑ x, p x * v x) = ∑ x, q x * v x from hv]

/-- Among all pairs of common latent laws with identical separate sensor tables, the exact
worst payoff gap is twice the best uniform approximation error by observable payoffs. -/
theorem sharp_shared_sensor_tables (obs : ∀ j, X → Y j) (g : X → ℝ) :
    ∃ w ∈ sensorSpace obs, (∀ v ∈ sensorSpace obs, ‖g - w‖ ≤ ‖g - v‖) ∧
      IsGreatest {r : ℝ | ∃ p q : X → ℝ, IsProbDist p ∧ IsProbDist q ∧
        (∀ (j : J) (y : Y j), (∑ x ∈ Finset.univ.filter (fun x => obs j x = y), p x) =
          ∑ x ∈ Finset.univ.filter (fun x => obs j x = y), q x) ∧
        r = mean p g - mean q g} (2 * ‖g - w‖) := by
  obtain ⟨w, hw, hm, hi⟩ := attained_moment_matching_duality (sensorSpace obs)
    (Submodule.subset_span (Set.mem_insert _ _)) g
  refine ⟨w, hw, hm, ?_, ?_⟩
  · obtain ⟨p, q, hp, hq, hmatch, hgap⟩ := hi.1
    exact ⟨p, q, hp, hq, (matched_sensor_tables_iff obs hp hq).mp hmatch, hgap⟩
  · rintro r ⟨p, q, hp, hq, hmatch, hgap⟩
    exact hi.2 ⟨p, q, hp, hq, (matched_sensor_tables_iff obs hp hq).mpr hmatch, hgap⟩

end SensorTables

section NoisyMomentMatching
open scoped Classical

variable {J : Type*} [Fintype J]

/-- The uniform approximation error of an affine predictor plus its worst error amplification. -/
noncomputable def risk (A : J → X → ℝ) (g : X → ℝ) (ε : J → ℝ) (b : ℝ) (a : J → ℝ) :=
  ‖fun x => g x - (b + ∑ j, a j * A j x)‖ + ∑ j, ε j * |a j|

/-- A real-valued record is within every coordinate's declared tolerance. -/
def consistent (A : J → X → ℝ) (ε : J → ℝ) (p : X → ℝ) (y : J → ℝ) :=
  ∀ j, |y j - mean p (A j)| ≤ ε j

private def affineSpace {Z : Type*} (A : J → Z → ℝ) : Submodule ℝ (Z → ℝ) where
  carrier := {v | ∃ b : ℝ, ∃ a : J → ℝ, ∀ x, v x = b + ∑ j, a j * A j x}
  zero_mem' := ⟨0, 0, by simp⟩
  add_mem' := by
    rintro u v ⟨b, a, hu⟩ ⟨c, d, hv⟩
    refine ⟨b + c, a + d, fun x => ?_⟩
    simp only [Pi.add_apply, hu, hv, add_mul, Finset.sum_add_distrib]
    ring
  smul_mem' := by
    rintro c u ⟨b, a, hu⟩
    refine ⟨c * b, c • a, fun x => ?_⟩
    simp only [Pi.smul_apply, smul_eq_mul, hu, mul_add, Finset.mul_sum, mul_assoc]

private theorem feature_mem {Z : Type*} (A : J → Z → ℝ) (j : J) : A j ∈ affineSpace A := by
  classical
  exact ⟨0, Pi.single j 1, fun x => by simp [Pi.single_apply]⟩

private theorem abs_mean_le {Z : Type*} [Fintype Z] {p : Z → ℝ} (hp : IsProbDist p)
    (v : Z → ℝ) (c : ℝ) (hc : ∀ x, |v x| ≤ c) : |mean p v| ≤ c := by
  calc
    _ ≤ ∑ x, |p x * v x| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ x, p x * c := Finset.sum_le_sum fun x _ => by
      rw [abs_mul, abs_of_nonneg (hp.1 x)]
      exact mul_le_mul_of_nonneg_left (hc x) (hp.1 x)
    _ = c := by rw [← Finset.sum_mul, hp.2, one_mul]

omit [Nonempty X] in
private theorem affine_error (A : J → X → ℝ) (g : X → ℝ) (ε : J → ℝ)
    {p : X → ℝ} (hp : IsProbDist p) {y : J → ℝ} (hy : consistent A ε p y)
    (b : ℝ) (a : J → ℝ) : |mean p g - (b + ∑ j, a j * y j)| ≤ risk A g ε b a := by
  let v (x : X) := g x - (b + ∑ j, a j * A j x)
  have hv : |mean p v| ≤ ‖v‖ := abs_mean_le hp v ‖v‖ (fun x => norm_le_pi_norm v x)
  have herr : |∑ j, a j * (mean p (A j) - y j)| ≤ ∑ j, ε j * |a j| := by
    apply (Finset.abs_sum_le_sum_abs _ _).trans
    refine Finset.sum_le_sum fun j _ => ?_
    rw [abs_mul, abs_sub_comm, mul_comm (ε j)]
    exact mul_le_mul_of_nonneg_left (hy j) (abs_nonneg _)
  have hmean : mean p v = mean p g - b - ∑ j, a j * mean p (A j) := by
    have hm : (∑ x, ∑ j, p x * (a j * A j x)) = ∑ j, a j * mean p (A j) := by
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [mean, Finset.mul_sum]
      exact Finset.sum_congr rfl fun x _ => by ring
    change (∑ x, p x * (g x - (b + ∑ j, a j * A j x))) = _
    simp only [mul_sub, mul_add, Finset.mul_sum, Finset.sum_sub_distrib, Finset.sum_add_distrib,
      ← Finset.sum_mul, hp.2, one_mul, hm]
    dsimp only [mean]
    ring
  have he : mean p g - (b + ∑ j, a j * y j) =
      mean p v + ∑ j, a j * (mean p (A j) - y j) := by
    rw [hmean]
    simp only [mul_sub, Finset.sum_sub_distrib]
    ring
  rw [he]
  exact (abs_add_le _ _).trans (add_le_add hv herr)

private def bitSign (s : Bool) : ℝ := if s then 1 else -1

private def lifted (A : J → X → ℝ) (ε : J → ℝ) (j : J) (z : X × (J → Bool)) :=
  A j z.1 + ε j * bitSign (z.2 j)

private theorem corner_bound (A : J → X → ℝ) (g : X → ℝ) (ε : J → ℝ)
    (w : X × (J → Bool) → ℝ) (b : ℝ) (a : J → ℝ)
    (hw : ∀ z, w z = b + ∑ j, a j * lifted A ε j z) :
    risk A g ε b a ≤ ‖(fun z : X × (J → Bool) => g z.1) - w‖ := by
  classical
  let cost := ∑ j, ε j * |a j|
  let v (x : X) := g x - (b + ∑ j, a j * A j x)
  let liftedError := (fun z : X × (J → Bool) => g z.1) - w
  let s (j : J) := decide (0 ≤ a j)
  have hpos (j : J) : a j * (ε j * bitSign (s j)) = ε j * |a j| := by
    by_cases h : 0 ≤ a j
    · simp [s, bitSign, h, abs_of_nonneg, mul_comm]
    · simp [s, bitSign, h, abs_of_nonpos (le_of_not_ge h), mul_comm]
  have hneg (j : J) : a j * (ε j * bitSign (!(s j))) = -(ε j * |a j|) := by
    by_cases h : 0 ≤ a j
    · simp [s, bitSign, h, abs_of_nonneg, mul_comm]
    · simp [s, bitSign, h, abs_of_nonpos (le_of_not_ge h), mul_comm]
  have h₁ (x : X) : liftedError (x, s) = v x - cost := by
    simp only [liftedError, Pi.sub_apply, hw, lifted, mul_add, Finset.sum_add_distrib, hpos, v, cost]
    ring
  have h₂ (x : X) : liftedError (x, fun j => !(s j)) = v x + cost := by
    simp only [liftedError, Pi.sub_apply, hw, lifted, mul_add, Finset.sum_add_distrib, hneg,
      Finset.sum_neg_distrib, v, cost]
    ring
  change ‖v‖ + cost ≤ ‖liftedError‖
  apply (le_sub_iff_add_le).mp
  apply (pi_norm_le_iff_of_nonempty v).mpr
  intro x
  have hp := norm_le_pi_norm liftedError (x, s)
  have hn := norm_le_pi_norm liftedError (x, fun j => !(s j))
  rw [Real.norm_eq_abs, h₁] at hp
  rw [Real.norm_eq_abs, h₂] at hn
  exact abs_le.mpr ⟨by linarith [(abs_le.mp hp).1], by linarith [(abs_le.mp hn).2]⟩

private noncomputable def project (P : X × (J → Bool) → ℝ) (x : X) := ∑ s, P (x, s)

omit [Nonempty X] in
private theorem project_prob {P : X × (J → Bool) → ℝ} (hP : IsProbDist P) :
    IsProbDist (project P) := ⟨fun x => Finset.sum_nonneg fun s _ => hP.1 (x, s),
      by simpa [project, Fintype.sum_prod_type] using hP.2⟩

omit [Nonempty X] in
private theorem project_mean (P : X × (J → Bool) → ℝ) (g : X → ℝ) :
    mean (project P) g = mean P (fun z => g z.1) := by
  simp [mean, project, Fintype.sum_prod_type, Finset.sum_mul]

omit [Nonempty X] in
private theorem lifted_consistent (A : J → X → ℝ) (ε : J → ℝ) (hε : ∀ j, 0 ≤ ε j)
    {P : X × (J → Bool) → ℝ} (hP : IsProbDist P) :
    consistent A ε (project P) (fun j => mean P (lifted A ε j)) := by
  intro j
  rw [project_mean]
  have heq : mean P (lifted A ε j) - mean P (fun z => A j z.1) =
      mean P (fun z => ε j * bitSign (z.2 j)) := by
    simp [lifted, mean, mul_add, Finset.sum_add_distrib]
  rw [heq]
  apply abs_mean_le hP
  intro x
  cases h : x.2 j <;> simp [bitSign, abs_of_nonneg (hε j)]

/-- Two normalized latent laws share an admissible noisy record and attain twice the risk
of one affine estimator. No feasible pair has a larger payoff gap. -/
theorem attained_indistinguishable_noisy_laws (A : J → X → ℝ) (g : X → ℝ)
    (ε : J → ℝ) (hε : ∀ j, 0 ≤ ε j) :
    ∃ (b : ℝ) (a : J → ℝ), IsGreatest {r : ℝ | ∃ (p q : X → ℝ) (y : J → ℝ),
      IsProbDist p ∧ IsProbDist q ∧ consistent A ε p y ∧ consistent A ε q y ∧
      r = mean p g - mean q g} (2 * risk A g ε b a) := by
  let u (z : X × (J → Bool)) := g z.1
  let W := affineSpace (lifted A ε)
  have h1 : (fun _ : X × (J → Bool) => (1 : ℝ)) ∈ W := ⟨1, 0, by simp⟩
  obtain ⟨w, hw, _, hi⟩ := attained_moment_matching_duality W h1 u
  obtain ⟨b, a, hw⟩ := hw
  have hcost := corner_bound A g ε w b a hw
  obtain ⟨P, Q, hP, hQ, hmatch, hgap⟩ := hi.1
  let y (j : J) := mean P (lifted A ε j)
  have hyP : consistent A ε (project P) y := lifted_consistent A ε hε hP
  have heq : y = fun j => mean Q (lifted A ε j) :=
    funext fun j => hmatch _ (feature_mem _ j)
  have hyQ : consistent A ε (project Q) y := heq ▸ lifted_consistent A ε hε hQ
  have hupper (p q : X → ℝ) (Y : J → ℝ) (hp : IsProbDist p) (hq : IsProbDist q)
      (hYp : consistent A ε p Y) (hYq : consistent A ε q Y) :
      mean p g - mean q g ≤ 2 * risk A g ε b a := by
    linarith [(abs_le.mp (affine_error A g ε hp hYp b a)).2,
      (abs_le.mp (affine_error A g ε hq hYq b a)).1]
  refine ⟨b, a, ⟨⟨project P, project Q, y, project_prob hP, project_prob hQ, hyP, hyQ, ?_⟩, ?_⟩⟩
  · have hup := hupper _ _ y (project_prob hP) (project_prob hQ) hyP hyQ
    rw [project_mean, project_mean] at hup ⊢
    change 2 * ‖(fun z : X × (J → Bool) => g z.1) - w‖ = _ at hgap
    linarith
  · rintro r ⟨p, q, Y, hp, hq, hYp, hYq, rfl⟩
    exact hupper p q Y hp hq hYp hYq

/-- A nonlinear decoder meets a scalar risk threshold on every genuine probability law and
every admissible noisy record exactly when explicit affine coefficients meet the threshold. -/
theorem simplex_noisy_affine_minimax (A : J → X → ℝ) (g : X → ℝ)
    (ε : J → ℝ) (hε : ∀ j, 0 ≤ ε j) (r : ℝ) :
    (∃ D : (J → ℝ) → ℝ, ∀ p : X → ℝ, IsProbDist p → ∀ y : J → ℝ,
      consistent A ε p y → |mean p g - D y| ≤ r) ↔ ∃ b a, risk A g ε b a ≤ r := by
  constructor
  · rintro ⟨D, hD⟩
    obtain ⟨b, a, hi⟩ := attained_indistinguishable_noisy_laws A g ε hε
    obtain ⟨p, q, y, hp, hq, hYp, hYq, hgap⟩ := hi.1
    exact ⟨b, a, by linarith [(abs_le.mp (hD p hp y hYp)).2, (abs_le.mp (hD q hq y hYq)).1]⟩
  · rintro ⟨b, a, h⟩
    exact ⟨fun y => b + ∑ j, a j * y j, fun _ hp _ hy => (affine_error A g ε hp hy b a).trans h⟩

end NoisyMomentMatching

end MomentMatchingDuality

/-! ## Section 4: Noisy Readout Recovery, Vector Enclosing Balls & Multiclass Separation -/

section NoisyReadoutRecovery

variable {X Y : Type*} [NormedAddCommGroup X] [NormedSpace ℝ X]
  [NormedAddCommGroup Y] [NormedSpace ℝ Y]

private theorem opNorm_le_of_positive_reads (f : X →L[ℝ] ℝ) (r : ℝ)
    (h : ∀ x : X, ‖x‖ ≤ 1 → f x ≤ r) : ‖f‖ ≤ r := by
  have hr : 0 ≤ r := by simpa using h 0 (by simp)
  apply ContinuousLinearMap.opNorm_le_of_unit_norm hr
  intro x hx
  rw [Real.norm_eq_abs, abs_le]
  have hneg := h (-x) (by simpa only [norm_neg] using hx.le)
  rw [map_neg] at hneg
  exact ⟨by linarith, h x hx.le⟩

private theorem split_norm_bound (F : (X × Y) →L[ℝ] ℝ)
    (f : X →L[ℝ] ℝ) (g : Y →L[ℝ] ℝ)
    (hs : ∀ x y, F (x, y) = f x + g y) : ‖f‖ + ‖g‖ ≤ ‖F‖ := by
  have point (x : X) (hx : ‖x‖ ≤ 1) (y : Y) (hy : ‖y‖ ≤ 1) :
      f x + g y ≤ ‖F‖ := by
    rw [← hs]
    exact (le_abs_self _).trans (F.unit_le_opNorm (x, y) (max_le hx hy))
  have outer := opNorm_le_of_positive_reads f (‖F‖ - ‖g‖) (by
    intro x hx
    have i := opNorm_le_of_positive_reads g (‖F‖ - f x) (by
      intro y hy
      linarith [point x hx y hy])
    linarith)
  linarith

private theorem linear_read_error (A : X →L[ℝ] Y) (q : X →L[ℝ] ℝ) (g : Y →L[ℝ] ℝ)
    {x : X} (hx : ‖x‖ ≤ 1) {e : Y} (he : ‖e‖ ≤ 1) :
    |q x - g (A x + e)| ≤ ‖q - g.comp A‖ + ‖g‖ := by
  have h₁ := (q - g.comp A).unit_le_opNorm x hx
  have h₂ := g.unit_le_opNorm e he
  calc
    |q x - g (A x + e)| = |(q - g.comp A) x - g e| := by simp; ring_nf
    _ ≤ |(q - g.comp A) x| + |g e| := abs_sub _ _
    _ ≤ _ := add_le_add h₁ h₂

/-- The central ambiguity set gives a necessary and sufficient test for the existence
of a linear reconstruction certificate with the specified residual-plus-noise budget. -/
theorem ambiguity_iff_dual_budget (A : X →L[ℝ] Y) (q : X →L[ℝ] ℝ) (r : ℝ) (hr : 0 ≤ r) :
    (∀ x : X, ‖x‖ ≤ 1 → ‖A x‖ ≤ 1 → |q x| ≤ r) ↔
      ∃ g : Y →L[ℝ] ℝ, ‖q - g.comp A‖ + ‖g‖ ≤ r := by
  constructor
  · intro h
    let S := A.toLinearMap.graph
    let f : S →L[ℝ] ℝ := q.comp ((ContinuousLinearMap.fst ℝ X Y).comp S.subtypeL)
    have hf : ‖f‖ ≤ r := by
      apply ContinuousLinearMap.opNorm_le_of_unit_norm hr
      intro z hz
      have hmax : max ‖z.val.1‖ ‖z.val.2‖ ≤ 1 := hz.le
      have hgraph : z.val.2 = A z.val.1 := z.property
      exact h z.val.1 (le_max_left _ _ |>.trans hmax) (hgraph ▸ (le_max_right _ _ |>.trans hmax))
    obtain ⟨F, hext, hnorm⟩ := exists_extension_norm_eq S f
    let g := F.comp (ContinuousLinearMap.inr ℝ X Y)
    let b := F.comp (ContinuousLinearMap.inl ℝ X Y)
    have hs (x : X) (y : Y) : F (x, y) = b x + g y := by
      change F (x, y) = F (x, 0) + F (0, y)
      rw [← map_add]
      simp
    have hres : q - g.comp A = b := by
      ext x
      have hg : F (x, A x) = q x := hext ⟨(x, A x), rfl⟩
      simp only [sub_apply, ContinuousLinearMap.comp_apply]
      linarith [hs x (A x)]
    exact ⟨g, hres ▸ ((split_norm_bound F b g hs).trans (hnorm.trans_le hf))⟩
  · rintro ⟨g, hg⟩ x hx ha
    have hb := linear_read_error A q g hx (e := -A x) (by simpa only [norm_neg] using ha)
    simpa using hb.trans hg

/-- Allowing arbitrary nonlinear decoders gives precisely the same attainable budgets. -/
theorem decoder_iff_dual_budget (A : X →L[ℝ] Y) (q : X →L[ℝ] ℝ) (r : ℝ) (hr : 0 ≤ r) :
    (∃ d : Y → ℝ, ∀ x : X, ‖x‖ ≤ 1 → ∀ e : Y, ‖e‖ ≤ 1 → |q x - d (A x + e)| ≤ r) ↔
      ∃ g : Y →L[ℝ] ℝ, ‖q - g.comp A‖ + ‖g‖ ≤ r := by
  constructor
  · rintro ⟨d, hd⟩
    apply (ambiguity_iff_dual_budget A q r hr).mp
    intro x hx ha
    have hpos := hd x hx (-A x) (by simpa using ha)
    have hneg := hd (-x) (by simpa using hx) (A x) ha
    simp only [map_neg, add_neg_cancel, neg_add_cancel, abs_le] at hpos hneg
    exact abs_le.mpr ⟨by linarith, by linarith⟩
  · rintro ⟨g, hg⟩
    exact ⟨g, fun _ hx _ he => (linear_read_error A q g hx he).trans hg⟩

/-- For a finite-dimensional signal the worst central ambiguity is attained. Thus a
classifier for both closed, opposite margins exists exactly for a strict dual budget.
It may be taken to be a zero-threshold linear classifier on the observed data. -/
theorem sign_decoder_iff_strict_dual [FiniteDimensional ℝ X]
    (A : X →L[ℝ] Y) (q : X →L[ℝ] ℝ) (m : ℝ) :
    (∃ d : Y → Bool, ∀ x : X, ‖x‖ ≤ 1 → ∀ e : Y, ‖e‖ ≤ 1 →
      (m ≤ q x → d (A x + e) = true) ∧ (q x ≤ -m → d (A x + e) = false)) ↔
      ∃ g : Y →L[ℝ] ℝ, ‖q - g.comp A‖ + ‖g‖ < m := by
  classical
  constructor
  · rintro ⟨d, hd⟩
    let C := Metric.closedBall (0 : X) 1 ∩ A ⁻¹' Metric.closedBall (0 : Y) 1
    have hmem (x : X) : x ∈ C ↔ ‖x‖ ≤ 1 ∧ ‖A x‖ ≤ 1 := by simp [C]
    have hc : IsCompact C := (isCompact_closedBall (0 : X) 1).inter_right
      (Metric.isClosed_closedBall.preimage A.continuous)
    obtain ⟨z, hz, hmax⟩ := hc.exists_isMaxOn
      (show C.Nonempty from ⟨0, (hmem 0).mpr (by simp)⟩) q.continuous.abs.continuousOn
    have hz' := (hmem z).mp hz
    obtain ⟨g, hg⟩ := (ambiguity_iff_dual_budget A q |q z| (abs_nonneg _)).mp
      (fun x hx ha => hmax ((hmem x).mpr ⟨hx, ha⟩))
    refine ⟨g, hg.trans_lt ?_⟩
    have hp := hd z hz'.1 (-A z) (by simpa using hz'.2)
    have hn := hd (-z) (by simpa using hz'.1) (A z) hz'.2
    simp only [map_neg, add_neg_cancel, neg_add_cancel] at hp hn
    by_contra bad
    have hbad := le_of_not_gt bad
    rcases le_total 0 (q z) with pos | neg
    · rw [abs_of_nonneg pos] at hbad
      simpa [hp.1 hbad] using hn.2 (by linarith)
    · rw [abs_of_nonpos neg] at hbad
      simpa [hn.1 hbad] using hp.2 (by linarith)
  · rintro ⟨g, hg⟩
    refine ⟨fun y => decide (0 < g y), fun x hx e he => ?_⟩
    have er := abs_lt.mp ((linear_read_error A q g hx he).trans_lt hg)
    constructor
    · intro h
      apply decide_eq_true
      linarith
    · intro h
      apply decide_eq_false
      linarith

end NoisyReadoutRecovery

section VectorReadoutRadius

open Set Metric

variable {I V : Type*} [Fintype I] [NormedAddCommGroup V] [InnerProductSpace ℝ V]

private noncomputable def meanMap {E : Type*} [AddCommGroup E] [Module ℝ E] (v : I → E) :
    (I → ℝ) →ₗ[ℝ] E := ∑ i, (LinearMap.proj i).smulRight (v i)

private theorem mean_eval {E : Type*} [AddCommGroup E] [Module ℝ E] (v : I → E) (p : I → ℝ) :
    meanMap v p = ∑ i, p i • v i := by
  simp [meanMap, LinearMap.sum_apply]

private theorem mean_point {E : Type*} [AddCommGroup E] [Module ℝ E] [DecidableEq I]
    (v : I → E) (i : I) : meanMap v (Pi.single i 1) = v i := by
  simp [mean_eval, Pi.single_apply, ite_smul]

private noncomputable def variance (v : I → V) (p : I → ℝ) : ℝ :=
  meanMap (fun i => ‖v i‖ ^ 2) p - ‖meanMap v p‖ ^ 2

private theorem recenter (v : I → V) (p : I → ℝ) (hp : p ∈ stdSimplex ℝ I) (z : V) :
    variance v p + ‖z - meanMap v p‖ ^ 2 = meanMap (fun i => ‖v i - z‖ ^ 2) p := by
  classical
  have hinner : inner ℝ (meanMap v p) z = ∑ i, p i * inner ℝ (v i) z := by
    simp [mean_eval, sum_inner, real_inner_smul_left]
  rw [variance, norm_sub_sq_real, real_inner_comm (meanMap v p) z, hinner]
  simp only [mean_eval]
  simp only [smul_eq_mul, norm_sub_sq_real]
  have hsum : (∑ i, p i * (‖v i‖ ^ 2 - 2 * inner ℝ (v i) z + ‖z‖ ^ 2)) =
      ∑ i, (p i * ‖v i‖ ^ 2 - 2 * (p i * inner ℝ (v i) z) + p i * ‖z‖ ^ 2) := by
    apply sum_congr rfl
    intro i _
    ring
  rw [hsum, sum_add_distrib, sum_sub_distrib, ← mul_sum, ← sum_mul, hp.2, one_mul]
  ring

/-- A probability mixture simultaneously certifies an enclosing ball at its own mean
and the exact mean squared error at every candidate center. -/
theorem variance_center [Nonempty I] (v : I → V) : ∃ p ∈ stdSimplex ℝ I,
    let c := ∑ i, p i • v i
    let R := (∑ i, p i * ‖v i‖ ^ 2) - ‖c‖ ^ 2
    (∀ i, ‖v i - c‖ ^ 2 ≤ R) ∧ (∀ z : V, R + ‖z - c‖ ^ 2 = ∑ i, p i * ‖v i - z‖ ^ 2) := by
  classical
  have hc : Continuous (variance v) :=
    (meanMap (fun i => ‖v i‖ ^ 2)).continuous_of_finiteDimensional.sub
      ((meanMap v).continuous_of_finiteDimensional.norm.pow 2)
  obtain ⟨p, hp, hopt⟩ := (isCompact_stdSimplex ℝ I).exists_isMaxOn
    (show (stdSimplex ℝ I).Nonempty from ⟨_, single_mem_stdSimplex _ (Classical.arbitrary I)⟩)
    hc.continuousOn
  let c := meanMap v p
  let R := variance v p
  let D (i : I) := ‖v i - c‖ ^ 2
  have hbase : meanMap D p = R := by
    simpa [D, c, R] using (recenter v p hp c).symm
  have hR : 0 ≤ R := by
    rw [← hbase, mean_eval]
    exact sum_nonneg fun i _ => mul_nonneg (hp.1 i) (sq_nonneg _)
  have hcover (i : I) : D i ≤ R := by
    by_contra! hgap
    have hD : 0 < D i := hR.trans_lt hgap
    let t := (D i - R) / (2 * D i)
    have ht : 0 < t := div_pos (sub_pos.mpr hgap) (by positivity)
    have htle : t ≤ 1 := by
      apply (div_le_iff₀ (by positivity : 0 < 2 * D i)).mpr
      linarith
    have htD : 2 * t * D i = D i - R := by
      dsimp [t]
      field_simp
    let u := (1 - t) • p + t • Pi.single i 1
    have hu : u ∈ stdSimplex ℝ I := convex_stdSimplex ℝ I hp (single_mem_stdSimplex _ i)
      (sub_nonneg.mpr htle) ht.le (by ring)
    have hmax := hopt hu
    have hmean : meanMap v u - c = t • (v i - c) := by
      rw [show meanMap v u = (1 - t) • c + t • v i by
        dsimp only [u, c]
        rw [map_add, map_smul, map_smul, mean_point]]
      rw [sub_smul, one_smul, smul_sub]
      abel
    have hmoment : meanMap D u = (1 - t) * R + t * D i := by
      simp only [u, map_add, map_smul, mean_point, hbase, smul_eq_mul]
    have shift := recenter v u hu c
    rw [norm_sub_rev c, hmean, norm_smul, Real.norm_eq_abs, abs_of_pos ht] at shift
    change variance v u + (t * ‖v i - c‖) ^ 2 = meanMap D u at shift
    rw [mul_pow, hmoment, ← show D i = ‖v i - c‖ ^ 2 from rfl] at shift
    change variance v u ≤ R at hmax
    have hpositive : 0 < t * (D i - R - t * D i) := mul_pos ht (by linarith)
    nlinarith
  refine ⟨p, hp, ?_, ?_⟩
  · simpa [D, R, c, variance, mean_eval, smul_eq_mul] using hcover
  · intro z
    simpa [variance, mean_eval, smul_eq_mul] using recenter v p hp z

/-- Uniform vector recovery is possible exactly when every within-observation mixture
has variance bounded by the squared error budget. -/
theorem decoder_iff_variance {Y : Type*} (J : Y → Type*) [∀ y, Fintype (J y)]
    [∀ y, Nonempty (J y)] (v : (y : Y) → J y → V) (R : ℝ) :
    (∃ d : Y → V, ∀ y i, ‖v y i - d y‖ ^ 2 ≤ R) ↔
    ∀ y (p : J y → ℝ), p ∈ stdSimplex ℝ (J y) →
      (∑ i, p i * ‖v y i‖ ^ 2) - ‖∑ i, p i • v y i‖ ^ 2 ≤ R := by
  constructor
  · rintro ⟨d, hd⟩ y p hp
    have ha := recenter (v y) p hp (d y)
    have hb : meanMap (fun i => ‖v y i - d y‖ ^ 2) p ≤ R := by
      rw [mean_eval]
      calc
        _ ≤ ∑ i, p i * R := sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (hd y i) (hp.1 i)
        _ = R := by rw [← sum_mul, hp.2, one_mul]
    have hvar : variance (v y) p ≤ R := by linarith [sq_nonneg (‖d y - meanMap (v y) p‖)]
    simpa [variance, mean_eval, smul_eq_mul] using hvar
  · intro h
    choose p hp hs using fun y => variance_center (v y)
    exact ⟨fun y => ∑ i, p y i • v y i, fun y i => ((hs y).1 i).trans (h y (p y) (hp y))⟩

/-- Arbitrarily many targets at an observation can be handled by a single decoder
exactly when every mixture of at most `dim(V) + 1` of them has small variance (Helly reduction). -/
theorem decoder_iff_small_variances {Y : Type*} [FiniteDimensional ℝ V]
    (J : Y → Type*) (v : (y : Y) → J y → V) (R : ℝ) (hR : 0 ≤ R) :
    (∃ d : Y → V, ∀ y i, ‖v y i - d y‖ ^ 2 ≤ R) ↔
    ∀ y (S : Finset (J y)), S.card ≤ Module.finrank ℝ V + 1 → ∀ p : S → ℝ,
      p ∈ stdSimplex ℝ S → (∑ i, p i * ‖v y i‖ ^ 2) - ‖∑ i, p i • v y i‖ ^ 2 ≤ R := by
  classical
  constructor
  · rintro ⟨d, hd⟩ y S _ p hp
    cases isEmpty_or_nonempty S with
    | inl h =>
      have impossible := hp.2
      simp at impossible
    | inr h =>
      have hloc := (decoder_iff_variance (fun _ : Unit => S)
        (fun _ i => v y i) R).mp ⟨fun _ => d y, fun _ i => hd y i⟩
      exact hloc () p hp
  · intro tests
    have centers (y : Y) : ∃ z : V, ∀ i, ‖v y i - z‖ ^ 2 ≤ R := by
      let B (i : J y) := closedBall (v y i) (Real.sqrt R)
      have mem (z : V) (i : J y) : z ∈ B i ↔ ‖v y i - z‖ ^ 2 ≤ R := by
        rw [show B i = closedBall (v y i) (Real.sqrt R) from rfl, mem_closedBall,
          dist_comm, dist_eq_norm, Real.le_sqrt (norm_nonneg _) hR]
      have finite (S : Finset (J y)) (hS : S.card ≤ Module.finrank ℝ V + 1) :
          (⋂ i ∈ S, B i).Nonempty := by
        cases isEmpty_or_nonempty S with
        | inl h =>
          exact ⟨0, mem_iInter.mpr fun i => mem_iInter.mpr fun hi => isEmptyElim (⟨i, hi⟩ : S)⟩
        | inr h =>
          obtain ⟨d, hd⟩ := (decoder_iff_variance (fun _ : Unit => S)
            (fun _ i => v y i) R).mpr (fun _ => tests y S hS)
          exact ⟨d (), mem_iInter.mpr fun i => mem_iInter.mpr fun hi =>
            (mem _ i).mpr (hd () ⟨i, hi⟩)⟩
      obtain ⟨z, hz⟩ := Convex.helly_theorem_compact' (𝕜 := ℝ)
        (fun i => convex_closedBall (v y i) (Real.sqrt R))
        (fun i => isCompact_closedBall (v y i) (Real.sqrt R)) finite
      exact ⟨z, fun i => (mem z i).mp (mem_iInter.mp hz i)⟩
    exact ⟨fun y => (centers y).choose, fun y => (centers y).choose_spec⟩

end VectorReadoutRadius

section RobustMulticlassSeparation

open Metric Set

variable {I Y : Type*} [Nonempty I] [NormedAddCommGroup Y] [NormedSpace ℝ Y]

/-- No class convexity or finiteness is needed for the exact metric separation test. -/
theorem decoder_iff_distances (C : I → Set Y) (ρ : I → ℝ) (hρ : ∀ i, 0 ≤ ρ i) :
    (∃ d : Y → I, ∀ i, ∀ x ∈ C i, ∀ e : Y, ‖e‖ ≤ ρ i → d (x + e) = i) ↔
      ∀ i j, i ≠ j → ∀ x ∈ C i, ∀ z ∈ C j, ρ i + ρ j < dist x z := by
  classical
  constructor
  · rintro ⟨d, hd⟩ i j hij x hx z hz
    apply (disjoint_closedBall_closedBall_iff (hρ i) (hρ j)).mp
    apply Set.disjoint_left.mpr
    intro y hy hy'
    have h₁ := hd i x hx (y - x) (mem_closedBall_iff_norm.mp hy)
    have h₂ := hd j z hz (y - z) (mem_closedBall_iff_norm.mp hy')
    simp only [add_sub_cancel] at h₁ h₂
    exact hij (h₁.symm.trans h₂)
  · intro hdist
    let possible (y : Y) (i : I) := ∃ x ∈ C i, y ∈ closedBall x (ρ i)
    let d (y : Y) := if h : ∃ i, possible y i then h.choose else Classical.choice inferInstance
    refine ⟨d, ?_⟩
    intro i x hx e he
    have here : x + e ∈ closedBall x (ρ i) := by simpa [dist_eq_norm] using he
    have hex : ∃ j, possible (x + e) j := ⟨i, x, hx, here⟩
    dsimp [d]
    rw [dif_pos hex]
    by_contra hij
    obtain ⟨z, hz, hz'⟩ := hex.choose_spec
    exact Set.disjoint_left.mp ((disjoint_closedBall_closedBall_iff (hρ _) (hρ _)).mpr
      (hdist _ _ hij z hz x hx)) hz' here

private theorem radius_mul_norm_le (f : Y →L[ℝ] ℝ) {r u : ℝ} (hr : 0 ≤ r)
    (h : ∀ y ∈ closedBall (0 : Y) r, f y < u) : r * ‖f‖ ≤ u := by
  have hu : 0 ≤ u := le_of_lt (by simpa using h 0 (by simpa using hr))
  have hb : ‖r • f‖ ≤ u := by
    apply ContinuousLinearMap.opNorm_le_of_unit_norm hu
    intro y hy
    have ball : r • y ∈ closedBall (0 : Y) r := by simp [norm_smul, abs_of_nonneg hr, hy]
    have ball' : -(r • y) ∈ closedBall (0 : Y) r := by simpa using ball
    have p := (h _ ball).le
    have n := (h _ ball').le
    simp only [map_neg, map_smul, smul_eq_mul] at p n
    change |r * f y| ≤ u
    exact abs_le.mpr ⟨by linarith, p⟩
  simpa [norm_smul, abs_of_nonneg hr] using hb

/-- An unrestricted decoder exists exactly when a separate norm-bounded linear contrast
certifies each pair. The gap is uniform over the two entire class regions. -/
theorem decoder_iff_pairwise_dual (C : I → Set Y) (hC : ∀ i, Convex ℝ (C i))
    (hc : ∀ i, IsCompact (C i)) (hn : ∀ i, (C i).Nonempty)
    (ρ : I → ℝ) (hρ : ∀ i, 0 ≤ ρ i) :
    (∃ d : Y → I, ∀ i, ∀ y ∈ C i, ∀ e : Y, ‖e‖ ≤ ρ i → d (y + e) = i) ↔
      ∀ i j, i ≠ j → ∃ (f : Y →L[ℝ] ℝ) (b : ℝ), ‖f‖ ≤ 1 ∧ ρ i + ρ j < b ∧
        ∀ x ∈ C i, ∀ z ∈ C j, b ≤ f (z - x) := by
  rw [decoder_iff_distances C ρ hρ]
  constructor
  · intro h i j hij
    let r := ρ i + ρ j
    have hr : 0 ≤ r := add_nonneg (hρ i) (hρ j)
    have hdis : Disjoint (closedBall (0 : Y) r) (C j - C i) := by
      apply Set.disjoint_left.mpr
      rintro w hw ⟨z, hz, x, hx, rfl⟩
      have hlt := h i j hij x hx z hz
      rw [dist_comm, dist_eq_norm] at hlt
      exact hlt.not_ge (by simpa using hw)
    obtain ⟨f, u, v, hball, huv, hdiff⟩ := geometric_hahn_banach_closed_compact
      (convex_closedBall (0 : Y) r) Metric.isClosed_closedBall ((hC j).sub (hC i))
      (by
        change IsCompact (Set.image2 (· - ·) (C j) (C i))
        rw [← Set.image_prod]
        exact ((hc j).prod (hc i)).image (continuous_fst.sub continuous_snd)) hdis
    have hb := radius_mul_norm_le f hr hball
    have hf : 0 < ‖f‖ := by
      apply norm_pos_iff.mpr
      intro hf
      obtain ⟨x, hx⟩ := hn i
      obtain ⟨z, hz⟩ := hn j
      have hpos := hdiff (z - x) ⟨z, hz, x, hx, rfl⟩
      simp [hf] at hb hpos
      linarith
    refine ⟨‖f‖⁻¹ • f, v / ‖f‖, ?_, (lt_div_iff₀ hf).mpr (hb.trans_lt huv), ?_⟩
    · simp [norm_smul, hf.ne']
    · intro x hx z hz
      have hzx := (hdiff (z - x) ⟨z, hz, x, hx, rfl⟩).le
      change v / ‖f‖ ≤ ‖f‖⁻¹ * f (z - x)
      rw [← div_eq_inv_mul]
      exact div_le_div_of_nonneg_right hzx hf.le
  · intro h i j hij x hx z hz
    obtain ⟨f, b, hf, hgap, hl⟩ := h i j hij
    have hb := (hl x hx z hz).trans (le_abs_self _)
    have ht := (f.le_opNorm (z - x)).trans (mul_le_mul_of_nonneg_right hf (norm_nonneg _))
    rw [one_mul, Real.norm_eq_abs] at ht
    exact hgap.trans_le (by simpa [dist_comm x z, dist_eq_norm] using hb.trans ht)

end RobustMulticlassSeparation

/-! ## Section 5: Marginal-Window Intervention Kernel & Payoff Ambiguity -/

section MarginalInterventionKernel

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- Signed mass of binary outcomes whose active set contains all of `t`. -/
def moment (f : Finset ι → ℝ) (t : Finset ι) : ℝ :=
  ∑ y ∈ Finset.univ.filter (fun y : Finset ι => t ⊆ y), f y

/-- Project onto the coordinates in `s` and sum the signed mass of each resulting cell. -/
def marginal (f : Finset ι → ℝ) (s a : Finset ι) : ℝ :=
  ∑ y ∈ Finset.univ.filter (fun y : Finset ι => y ∩ s = a), f y

/-- Upper Möbius inversion recovers the joint cell at `x` from upper moments. -/
def invert (c : Finset ι → ℝ) (x : Finset ι) : ℝ :=
  ∑ t ∈ Finset.univ.filter (fun t : Finset ι => x ⊆ t), (-1 : ℝ) ^ (t.card - x.card) * c t

private theorem sum_complements (x : Finset ι) (f : Finset ι → ℝ) :
    (∑ u ∈ xᶜ.powerset, f uᶜ) = ∑ t ∈ Finset.univ.filter (fun t : Finset ι => x ⊆ t), f t := by
  refine Finset.sum_bij' (fun u _ => uᶜ) (fun t _ => tᶜ) ?_ ?_ ?_ ?_ ?_
  · intro u hu
    exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, Finset.subset_compl_comm.mp (Finset.mem_powerset.mp hu)⟩
  · intro t ht
    exact Finset.mem_powerset.mpr (Finset.compl_subset_compl.mpr (Finset.mem_filter.mp ht).2)
  · simp
  · simp
  · simp

private theorem lower_of_upper (c : Finset ι → ℝ) (x : Finset ι) :
    mobiusSynergy (fun t : Finset ι => c tᶜ) xᶜ = invert c x := by
  unfold mobiusSynergy invert
  rw [← sum_complements]
  refine Finset.sum_congr rfl fun t ht => ?_
  have ht' : t.card ≤ xᶜ.card := Finset.card_le_card (Finset.mem_powerset.mp ht)
  have hx := Finset.card_le_univ x
  have hy := Finset.card_le_univ t
  rw [Finset.card_compl] at ht' ⊢
  rw [Finset.card_compl]
  congr 2
  omega

/-- The two transforms are inverses in both directions for signed cell masses. -/
theorem moment_invert_pair (f : Finset ι → ℝ) : invert (moment f) = f ∧ moment (invert f) = f := by
  constructor
  · funext x
    rw [← lower_of_upper]
    symm
    have hrec (s : Finset ι) : (∑ t ∈ s.powerset, f tᶜ) = moment f sᶜ := by
      simpa [moment] using sum_complements sᶜ f
    simpa only [compl_compl] using mobius_harsanyi_unique _ _ hrec xᶜ
  · funext x
    unfold moment
    rw [← sum_complements]
    have h := mobius_harsanyi_inversion (fun t : Finset ι => f tᶜ) xᶜ
    simpa only [← lower_of_upper, compl_compl] using h

/-- A marginal retains each upper moment supported inside its observed coordinates. -/
theorem moment_marginal (f : Finset ι → ℝ) (s t : Finset ι) :
    moment (marginal f s) t = if t ⊆ s then moment f t else 0 := by
  classical
  unfold moment marginal
  simp only [Finset.sum_filter]
  have hd (a : Finset ι) : (if t ⊆ a then ∑ y : Finset ι, (if y ∩ s = a then f y else 0) else 0) =
      ∑ y : Finset ι, (if t ⊆ a then (if y ∩ s = a then f y else 0) else 0) := by
    by_cases h : t ⊆ a <;> simp [h]
  simp_rw [hd]
  rw [Finset.sum_comm]
  have hinner (y : Finset ι) : (∑ a : Finset ι,
      if t ⊆ a then (if y ∩ s = a then f y else 0) else 0) =
      if t ⊆ y ∩ s then f y else 0 := by
    rw [Finset.sum_eq_single (y ∩ s)]
    · simp
    · intro a _ hne
      simp [Ne.symm hne]
    · simp
  simp_rw [hinner, Finset.subset_inter_iff]
  by_cases h : t ⊆ s <;> simp [h]

/-- All marginal windows vanish exactly when every moment in their downward closure vanishes. -/
theorem marginal_null_iff_moment_null (M : Finset (Finset ι)) (f : Finset ι → ℝ) :
    (∀ s ∈ M, ∀ a, marginal f s a = 0) ↔
      ∀ t : Finset ι, (∃ s ∈ M, t ⊆ s) → moment f t = 0 := by
  constructor
  · rintro h t ⟨s, hs, ht⟩
    have hz : marginal f s = 0 := funext (h s hs)
    simpa [ht, hz, moment] using (moment_marginal f s t).symm
  · intro h s hs a
    have hz : moment (marginal f s) = 0 := by
      funext t
      rw [moment_marginal]
      by_cases ht : t ⊆ s
      · simp [ht, h t ⟨s, hs, ht⟩]
      · simp [ht]
    have he := congrFun (moment_invert_pair (marginal f s)).1 a
    simpa [hz, invert] using he.symm

/-- The entire invisible space consists of inverse transforms with arbitrary coefficients on
unobserved index sets and vanishing coefficients on the observed downward closure. -/
theorem invisible_subspace_expansion (M : Finset (Finset ι)) (f : Finset ι → ℝ) :
    (∀ s ∈ M, ∀ a, marginal f s a = 0) ↔ ∃ c : Finset ι → ℝ,
      (∀ t, (∃ s ∈ M, t ⊆ s) → c t = 0) ∧ ∀ x, f x = invert c x := by
  rw [marginal_null_iff_moment_null]
  constructor
  · exact fun h => ⟨moment f, h, fun x => congrFun (moment_invert_pair f).1.symm x⟩
  · rintro ⟨c, hc, he⟩
    rw [funext he, (moment_invert_pair c).2]
    exact hc

/-- For every nonempty finite binary system, two valid joint laws can differ maximally while
every proper marginal window has exactly the same law. -/
theorem proper_marginal_mutual_singularity [Nonempty ι] :
    ∃ p q : Finset ι → ℝ, IsProbDist p ∧ IsProbDist q ∧ tvDist p q = 1 ∧
      ∀ s : Finset ι, s ≠ Finset.univ → ∀ a, marginal p s a = marginal q s a := by
  classical
  let c (t : Finset ι) : ℝ := if t = Finset.univ then 1 else 0
  let f := invert c
  have hm : moment f = c := (moment_invert_pair c).2
  have hsum : ∑ y, f y = 0 := by
    have hEmpty : (∅ : Finset ι) ≠ Finset.univ := Ne.symm Finset.univ_nonempty.ne_empty
    simpa [moment, c, hEmpty] using congrFun hm ∅
  have hunit : f Finset.univ = 1 := by simp [f, invert, c]
  let pos (y : Finset ι) := max (f y) 0
  let neg (y : Finset ι) := max (-f y) 0
  have hraw (y : Finset ι) : pos y - neg y = f y := by
    by_cases h : 0 ≤ f y
    · simp [pos, neg, max_eq_left h, max_eq_right (neg_nonpos.mpr h)]
    · simp [pos, neg, max_eq_right (le_of_not_ge h), max_eq_left (neg_nonneg.mpr (le_of_not_ge h))]
  have habs (y : Finset ι) : |f y| = pos y + neg y := by
    by_cases h : 0 ≤ f y
    · simp [abs_of_nonneg h, pos, neg, max_eq_left h, max_eq_right (neg_nonpos.mpr h)]
    · have h' := le_of_not_ge h
      simp [abs_of_nonpos h', pos, neg, max_eq_right h', max_eq_left (neg_nonneg.mpr h')]
  let mass := ∑ y, pos y
  have heq : ∑ y, neg y = mass := by
    have hh : ∑ y, (pos y - neg y) = 0 := by simpa only [hraw] using hsum
    rw [Finset.sum_sub_distrib] at hh
    dsimp only [mass]
    linarith
  have hpos : 0 < mass := by
    have hs : pos Finset.univ ≤ mass :=
      Finset.single_le_sum (fun y _ => le_max_right (f y) 0) (Finset.mem_univ _)
    simpa [pos, hunit] using (lt_of_lt_of_le (by simp [pos, hunit] : 0 < pos Finset.univ) hs)
  let p (y : Finset ι) := pos y / mass
  let q (y : Finset ι) := neg y / mass
  have hp : IsProbDist p := ⟨fun y => div_nonneg (le_max_right _ _) hpos.le,
    by simp [p, ← Finset.sum_div, mass, hpos.ne']⟩
  have hq : IsProbDist q := ⟨fun y => div_nonneg (le_max_right _ _) hpos.le,
    by simp [q, ← Finset.sum_div, heq, hpos.ne']⟩
  have hnorm (y : Finset ι) : p y - q y = f y / mass := by rw [← hraw y, sub_div]
  refine ⟨p, q, hp, hq, ?_, ?_⟩
  · simp only [tvDist, hnorm, abs_div, abs_of_pos hpos, habs, ← Finset.sum_div, Finset.sum_add_distrib, heq]
    change (1 / 2 : ℝ) * ((mass + mass) / mass) = 1
    field_simp; ring
  · intro s hs a
    have invisible : marginal f s a = 0 := by
      apply ((marginal_null_iff_moment_null {s} f).2 ?_) s (by simp) a
      rintro t ⟨u, hu, htu⟩
      have hus : u = s := by simpa using hu
      have ht : t ≠ Finset.univ := by
        rintro rfl
        exact hs ((Finset.univ_subset_iff.mp htu) ▸ hus.symm)
      simpa [c, ht] using congrFun hm t
    apply sub_eq_zero.mp
    unfold marginal
    rw [← Finset.sum_sub_distrib]
    simp only [hnorm, ← Finset.sum_div]
    change marginal f s a / mass = 0
    rw [invisible, zero_div]

/-- Pairing a signed law with a readout pairs each upper moment with the corresponding
Möbius–Harsanyi dividend of the readout. -/
theorem payoff_pairing (f g : Finset ι → ℝ) :
    ∑ x, f x * g x = ∑ t, moment f t * mobiusSynergy g t := by
  classical
  have h (x : Finset ι) : x.powerset = Finset.univ.filter (fun t : Finset ι => t ⊆ x) := by
    ext t
    simp
  conv_lhs => enter [2, x, 2]; rw [← mobius_harsanyi_inversion g x, h]
  simp only [Finset.sum_filter, Finset.mul_sum, moment, Finset.sum_mul]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun t _ => Finset.sum_congr rfl fun x _ => by
    by_cases hx : t ⊆ x <;> simp [hx]

private def unitMoment (k t : Finset ι) : ℝ := if t = k then 1 else 0

private theorem invert_unit (k x : Finset ι) :
    invert (unitMoment k) x = if x ⊆ k then (-1 : ℝ) ^ (k.card - x.card) else 0 := by
  classical
  unfold invert
  by_cases h : x ⊆ k
  · rw [Finset.sum_eq_single k]
    · simp [unitMoment, h]
    · intro t _ ht
      simp [unitMoment, ht]
    · simp [h]
  · rw [if_neg h]
    refine Finset.sum_eq_zero fun t ht => ?_
    have hne : t ≠ k := fun he => h (he ▸ (Finset.mem_filter.mp ht).2)
    simp [unitMoment, hne]

private theorem marginal_sub (p q : Finset ι → ℝ) (s a : Finset ι) :
    marginal (fun x => p x - q x) s a = marginal p s a - marginal q s a := by
  simp only [marginal, Finset.sum_sub_distrib]

omit [DecidableEq ι] in
private theorem payoff_sub (p q g : Finset ι → ℝ) :
    (∑ x, p x * g x) - (∑ x, q x * g x) = ∑ x, (p x - q x) * g x := by
  simp only [sub_mul, Finset.sum_sub_distrib]

/-- A payoff expectation is identified on every probability fiber of the observed marginals
exactly when every nonconstant interaction absent from all windows has zero coefficient. -/
theorem payoff_identifiability (M : Finset (Finset ι)) (g : Finset ι → ℝ) :
    (∀ p q : Finset ι → ℝ, IsProbDist p → IsProbDist q →
      (∀ s ∈ M, ∀ a, marginal p s a = marginal q s a) →
        (∑ x, p x * g x) = ∑ x, q x * g x) ↔
      ∀ k : Finset ι, k.Nonempty → (∀ s ∈ M, ¬ k ⊆ s) → mobiusSynergy g k = 0 := by
  classical
  constructor
  · intro hold k hk missing
    let f := invert (unitMoment k)
    have hm : moment f = unitMoment k := (moment_invert_pair _).2
    have hsum : ∑ y, f y = 0 := by
      simpa [moment, unitMoment, Ne.symm hk.ne_empty] using congrFun hm ∅
    have hinvis := (marginal_null_iff_moment_null M f).2 (by
      rintro t ⟨s, hs, ht⟩
      have hne : t ≠ k := fun he => missing s hs (he ▸ ht)
      simp [hm, unitMoment, hne])
    let N : ℝ := Fintype.card (Finset ι)
    have hN : 0 < N := by dsimp [N]; positivity
    let p (x : Finset ι) := (1 + f x) / N
    let q (_ : Finset ι) := 1 / N
    have hp : IsProbDist p := by
      constructor
      · intro x
        apply div_nonneg _ hN.le
        have hx : |f x| ≤ 1 := by
          dsimp only [f]
          rw [invert_unit]
          split <;> simp
        linarith [(abs_le.mp hx).1]
      · simp [p, ← Finset.sum_div, Finset.sum_add_distrib, hsum, N]
    have hq : IsProbDist q := ⟨fun _ => div_nonneg zero_le_one hN.le,
      by simp [q, N]⟩
    have hd (x : Finset ι) : p x - q x = f x / N := by dsimp [p, q]; ring
    have heq := hold p q hp hq (by
      intro s hs a
      apply sub_eq_zero.mp
      rw [← marginal_sub]
      unfold marginal
      simp only [hd, ← Finset.sum_div]
      change marginal f s a / N = 0
      rw [hinvis s hs a, zero_div])
    have hzero := sub_eq_zero.mpr heq
    rw [payoff_sub] at hzero
    simp only [hd, div_mul_eq_mul_div, ← Finset.sum_div] at hzero
    rw [payoff_pairing, hm] at hzero
    have hone : (∑ t, unitMoment k t * mobiusSynergy g t) = mobiusSynergy g k := by
      rw [Finset.sum_eq_single k]
      · simp [unitMoment]
      · intro t _ ht
        simp [unitMoment, ht]
      · simp
    rw [hone] at hzero
    exact (div_eq_zero_iff.mp hzero).resolve_right hN.ne'
  · intro vanish p q hp hq hdata
    apply sub_eq_zero.mp
    rw [payoff_sub, payoff_pairing]
    have hvisible := (marginal_null_iff_moment_null M (fun x => p x - q x)).1
      (by intro s hs a; rw [marginal_sub, hdata s hs, sub_self])
    refine Finset.sum_eq_zero fun t _ => ?_
    by_cases hobs : ∃ s ∈ M, t ⊆ s
    · simp [hvisible t hobs]
    · by_cases hempty : t = ∅
      · subst t
        simp [moment, Finset.sum_sub_distrib, hp.2, hq.2]
      · push Not at hobs
        simp [vanish t (Finset.nonempty_iff_ne_empty.mpr hempty) hobs]

/-- Two joint laws agreeing on every proper window differ along a single alternating
direction. Their payoff gap is the size of this direction times the top dividend. -/
theorem proper_marginal_payoff_gap [Nonempty ι] (p q g : Finset ι → ℝ)
    (hdata : ∀ s : Finset ι, s ≠ Finset.univ → ∀ a, marginal p s a = marginal q s a) :
    |(∑ x, p x * g x) - (∑ x, q x * g x)| =
      tvDist p q * (|mobiusSynergy g Finset.univ| / (2 : ℝ) ^ (Fintype.card ι - 1)) := by
  classical
  let f (x : Finset ι) := p x - q x
  let c := moment f Finset.univ
  have hproper (s : Finset ι) (hs : s ≠ Finset.univ) : moment f s = 0 := by
    apply (marginal_null_iff_moment_null {s} f).1 ?_ s ⟨s, by simp, Finset.Subset.rfl⟩
    intro t ht a
    obtain rfl : t = s := by simpa using ht
    simpa only [f, marginal_sub, sub_eq_zero] using hdata t hs a
  have hcell (x : Finset ι) : f x = (-1 : ℝ) ^ (Fintype.card ι - x.card) * c := by
    rw [← congrFun (moment_invert_pair f).1 x]
    unfold invert
    rw [Finset.sum_eq_single Finset.univ]
    · simp [c]
    · intro t _ ht
      simp [hproper t ht]
    · simp
  have htv : tvDist p q = ((2 : ℝ) ^ (Fintype.card ι - 1)) * |c| := by
    unfold tvDist
    change 1 / 2 * (∑ x, |f x|) = _
    simp only [hcell, abs_mul, abs_pow, abs_neg, abs_one, one_pow, one_mul, Finset.sum_const,
      Finset.card_univ, Fintype.card_finset, nsmul_eq_mul, Nat.cast_pow, Nat.cast_ofNat]
    have hn : Fintype.card ι - 1 + 1 = Fintype.card ι := by have := Fintype.card_pos (α := ι); omega
    conv_lhs => rw [← hn, pow_succ]
    ring
  have hgap : (∑ x, p x * g x) - (∑ x, q x * g x) = c * mobiusSynergy g Finset.univ := by
    rw [payoff_sub, payoff_pairing, Finset.sum_eq_single Finset.univ]
    · intro t _ ht
      change moment f t * _ = 0
      rw [hproper t ht, zero_mul]
    · simp
  rw [hgap, abs_mul, htv]
  field_simp

/-- The largest absolute expected payoff difference compatible with equal proper marginals
is attained by a pair at total variation one. -/
theorem sharp_payoff_ambiguity [Nonempty ι] (g : Finset ι → ℝ) :
    IsGreatest {r : ℝ | ∃ p q : Finset ι → ℝ, IsProbDist p ∧ IsProbDist q ∧
      (∀ s : Finset ι, s ≠ Finset.univ → ∀ a, marginal p s a = marginal q s a) ∧
      r = |(∑ x, p x * g x) - (∑ x, q x * g x)|}
      (|mobiusSynergy g Finset.univ| / (2 : ℝ) ^ (Fintype.card ι - 1)) := by
  constructor
  · obtain ⟨p, q, hp, hq, htv, hdata⟩ := proper_marginal_mutual_singularity (ι := ι)
    exact ⟨p, q, hp, hq, hdata, by rw [proper_marginal_payoff_gap p q g hdata, htv, one_mul]⟩
  · rintro r ⟨p, q, hp, hq, hdata, rfl⟩
    rw [proper_marginal_payoff_gap p q g hdata]
    exact mul_le_of_le_one_left (by positivity) (tvDist_le_one hp hq)

end MarginalInterventionKernel

/-! ## Section 6: Ulam–Rényi Adaptive Decision Capacity with Corrupted Binary Replies -/

section AdaptiveDecisionCapacity

abbrev Transcript (n : ℕ) := Fin n → Bool
abbrev AnswerRule (n : ℕ) := (i : Fin n) → Transcript i.val → Bool

def prior {n : ℕ} (y : Transcript n) (i : Fin n) : Transcript i.val :=
  fun j => y ⟨j.val, Nat.lt_trans j.isLt i.isLt⟩

/-- The recorded errors are measured against the questions actually asked. -/
def errors {n : ℕ} (ask : AnswerRule n) (y : Transcript n) : Finset (Fin n) :=
  Finset.univ.filter fun i => y i ≠ ask i (prior y i)

/-- For a fixed hypothesis each subset of error positions occurs on exactly one branch. -/
theorem errors_bijective {n : ℕ} (ask : AnswerRule n) : Function.Bijective (errors ask) := by
  apply (Fintype.bijective_iff_injective_and_card _).mpr
  refine ⟨?_, by simp [Transcript]⟩
  intro y z he
  funext i
  induction i using WellFoundedLT.induction with
  | ind i ih =>
    have hp : prior y i = prior z i := funext fun j =>
      ih ⟨j.val, Nat.lt_trans j.isLt i.isLt⟩ j.isLt
    have eqv : i ∈ errors ask y ↔ i ∈ errors ask z := he ▸ Iff.rfl
    simp only [errors, Finset.mem_filter, Finset.mem_univ, true_and, hp] at eqv
    cases hy : y i <;> cases hz : z i <;> cases ha : ask i (prior z i) <;> simp_all

theorem transcript_shell_card {n : ℕ} (ask : AnswerRule n) (k : ℕ) :
    (Finset.univ.filter fun y => (errors ask y).card = k).card = n.choose k := by
  calc
    _ = (Finset.univ.filter fun s : Finset (Fin n) => s.card = k).card :=
      Finset.card_bijective (errors ask) (errors_bijective ask) (fun y => by simp)
    _ = _ := by simp

/-- Number of error masks of size at most `e`, including the uncorrupted branch. -/
def volume (n e : ℕ) := ∑ k ∈ Finset.range (e + 1), n.choose k

theorem transcript_ball_card {n : ℕ} (ask : AnswerRule n) (e : ℕ) :
    (Finset.univ.filter fun y => (errors ask y).card ≤ e).card = volume n e := by
  have hf := Finset.sum_card_fiberwise_eq_card_filter
    (Finset.univ : Finset (Transcript n)) (Finset.range (e + 1)) (fun y => (errors ask y).card)
  simpa only [Finset.mem_range, Nat.lt_succ_iff, transcript_shell_card, volume] using hf.symm

/-- Berlekamp's necessary volume inequality for any deterministic adaptive experiment. -/
theorem adaptive_packing {n e : ℕ} {H : Type*} [Fintype H] (ask : H → AnswerRule n)
    (decode : Transcript n → H) (ok : ∀ h y, (errors (ask h) y).card ≤ e → decode y = h) :
    Fintype.card H * volume n e ≤ 2 ^ n := by
  classical
  have one (h : H) : volume n e ≤ (Finset.univ.filter fun y => decode y = h).card := by
    rw [← transcript_ball_card (ask h)]
    exact Finset.card_le_card fun y hy => Finset.mem_filter.mpr
      ⟨Finset.mem_univ _, ok h y (Finset.mem_filter.mp hy).2⟩
  have total := Finset.sum_le_sum (s := Finset.univ) (fun h _ => one h)
  rw [Finset.sum_card_fiberwise_eq_card_filter
    (Finset.univ : Finset (Transcript n)) (Finset.univ : Finset H) decode] at total
  simpa [Transcript] using total

/-- Count admissible transcript–hypothesis pairs in both orders. The decoder may return
a list, and different hypotheses may admit different numbers of incorrect replies. -/
theorem adaptive_list_capacity {n L : ℕ} {H : Type*} [Fintype H] [DecidableEq H]
    (ask : H → AnswerRule n) (err : H → ℕ) (dec : Transcript n → Finset H)
    (size : ∀ y, (dec y).card ≤ L)
    (ok : ∀ h y, (errors (ask h) y).card ≤ err h → h ∈ dec y) :
    (∑ h, volume n (err h)) ≤ L * 2 ^ n := by
  classical
  calc
    _ = ∑ h, ∑ y : Transcript n, if (errors (ask h) y).card ≤ err h then 1 else 0 := by
      simp [transcript_ball_card]
    _ ≤ ∑ h, ∑ y : Transcript n, if h ∈ dec y then 1 else 0 := by
      apply Finset.sum_le_sum
      intro h _
      apply Finset.sum_le_sum
      intro y _
      split_ifs with hcost hmem hmem <;> simp_all
    _ = ∑ y : Transcript n, (dec y).card := by rw [Finset.sum_comm]; simp
    _ ≤ ∑ _y : Transcript n, L := Finset.sum_le_sum fun y _ => size y
    _ = _ := by simp [Transcript, Nat.mul_comm]

/-- Every pair of causal response rules shares a compatible transcript when the
sum of the two error budgets covers all rounds. -/
theorem two_hypothesis_confusion {n a b : ℕ} (f g : AnswerRule n) (h : n ≤ a + b) :
    ∃ y, (errors f y).card ≤ a ∧ (errors g y).card ≤ b := by
  obtain ⟨s, _, hs⟩ := Finset.exists_subset_card_eq
    (s := (Finset.univ : Finset (Fin n))) (n := min b n) (by simp)
  let mixed : AnswerRule n := fun i p => if i ∈ s then f i p else g i p
  obtain ⟨y, hy⟩ := (errors_bijective mixed).2 ∅
  have truth (i : Fin n) : y i = mixed i (prior y i) := by
    by_contra hn
    have hi : i ∈ errors mixed y := Finset.mem_filter.mpr ⟨Finset.mem_univ _, hn⟩
    simp [hy] at hi
  have outside : errors f y ⊆ sᶜ := by
    intro i hi
    apply Finset.mem_compl.mpr
    intro hin
    exact (Finset.mem_filter.mp hi).2 (by simpa [mixed, hin] using truth i)
  have inside : errors g y ⊆ s := by
    intro i hi
    by_contra hout
    exact (Finset.mem_filter.mp hi).2 (by simpa [mixed, hout] using truth i)
  have ho := Finset.card_le_card outside
  have hi := Finset.card_le_card inside
  rw [Finset.card_compl, Fintype.card_fin, hs] at ho
  rw [hs] at hi
  exact ⟨y, by omega, by omega⟩

private def firstAns {n : ℕ} (ask : AnswerRule (n + 1)) := ask 0 Fin.elim0

private def afterFirst {n : ℕ} (ask : AnswerRule (n + 1)) (b : Bool) : AnswerRule n :=
  fun i p => ask i.succ (Fin.cons b p)

private theorem cost_sum {n : ℕ} (ask : AnswerRule n) (y : Transcript n) :
    (errors ask y).card = ∑ i, if y i ≠ ask i (prior y i) then (1 : ℕ) else 0 :=
  (Finset.sum_boole (R := ℕ) (fun i => y i ≠ ask i (prior y i)) Finset.univ).symm

private theorem cost_cons {n : ℕ} (ask : AnswerRule (n + 1)) (b : Bool) (y : Transcript n) :
    (errors ask (Fin.cons b y)).card =
      (if b = firstAns ask then 0 else 1) + (errors (afterFirst ask b) y).card := by
  have hp (i : Fin n) : prior (Fin.cons b y) i.succ = Fin.cons b (prior y i) := by
    funext j
    refine Fin.cases ?_ (fun k => ?_) j <;> rfl
  have h0 : prior (Fin.cons b y) (0 : Fin (n + 1)) = Fin.elim0 := funext fun i => Fin.elim0 i
  rw [cost_sum, cost_sum, Fin.sum_univ_succ]
  simp only [Fin.cons_zero, Fin.cons_succ, h0, hp, firstAns, afterFirst, ne_eq, ite_not]
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  by_cases h : y i = ask i.succ (Fin.cons b (prior y i)) <;> simp [h]

private theorem volume_step (n e : ℕ) : volume n (e + 1) = volume n e + n.choose (e + 1) :=
  Finset.sum_range_succ _ _

private theorem volume_pascal (n e : ℕ) :
    volume (n + 1) (e + 1) = volume n (e + 1) + volume n e := by
  induction e with
  | zero => simp [volume, Finset.sum_range_succ]; omega
  | succ e ih =>
    have p := volume_step (n + 1) (e + 1)
    rw [Nat.choose_succ_succ] at p
    have v := volume_step n e
    have w := volume_step n (e + 1)
    simp only [Nat.succ_eq_add_one] at *
    omega

/-- An odd number of hypotheses cannot split its first truthful responses equally.
Charging the larger branch strengthens the volume bound, even with arbitrary later questions. -/
theorem first_answer_parity_obstruction {n e : ℕ} {H : Type*} [Fintype H]
    (ask : H → AnswerRule (n + 1)) (dec : Transcript (n + 1) → H)
    (ok : ∀ h y, (errors (ask h) y).card ≤ e → dec y = h) :
    Fintype.card H * volume (n + 1) e + Fintype.card H % 2 * n.choose e ≤ 2 ^ (n + 1) := by
  classical
  cases e with
  | zero =>
    have base := adaptive_packing ask dec ok
    simp [volume, pow_succ] at base ⊢
    omega
  | succ e =>
    let count (b : Bool) := (Finset.univ.filter fun h : H => firstAns (ask h) = b).card
    let m := Fintype.card H
    let v := volume n e
    let c := n.choose (e + 1)
    have branch (b : Bool) : m * v + count b * c ≤ 2 ^ n := by
      let budget (h : H) := if firstAns (ask h) = b then e + 1 else e
      have law := adaptive_list_capacity (L := 1) (fun h => afterFirst (ask h) b) budget
        (fun y => {dec (Fin.cons b y)}) (by simp) (by
          intro h y hy
          apply Finset.mem_singleton.mpr
          apply Eq.symm
          apply ok
          rw [cost_cons]
          by_cases hb : firstAns (ask h) = b
          · simpa [budget, hb, eq_comm] using hy
          · have hh : (errors (afterFirst (ask h) b) y).card ≤ e := by
              simpa [budget, hb] using hy
            simp [Ne.symm hb]; omega)
      have val (h : H) : volume n (budget h) = v + (if firstAns (ask h) = b then 1 else 0) * c := by
        by_cases hb : firstAns (ask h) = b <;> simp [budget, hb, v, c, volume_step]
      simp_rw [val] at law
      rw [Finset.sum_add_distrib, ← Finset.sum_mul] at law
      simpa [count, m] using law
    have splitCount : count true + count false = m := by
      simpa [count, m] using Finset.card_filter_add_card_filter_not
        (s := (Finset.univ : Finset H)) (fun h => firstAns (ask h) = true)
    have roundUp : m + m % 2 ≤ 2 * max (count true) (count false) := by omega
    have big : m * v + max (count true) (count false) * c ≤ 2 ^ n := by
      rcases le_total (count true) (count false) with h | h
      · simpa [max_eq_right h] using branch false
      · simpa [max_eq_left h] using branch true
    calc
      _ = 2 * (m * v) + (m + m % 2) * c := by
        change m * volume (n + 1) (e + 1) + m % 2 * c = _
        rw [volume_pascal, volume_step]
        dsimp only [v, c]
        ring
      _ ≤ 2 * (m * v) + (2 * max (count true) (count false)) * c :=
        Nat.add_le_add_left (Nat.mul_le_mul_right c roundUp) _
      _ = 2 * (m * v + max (count true) (count false) * c) := by ring
      _ ≤ 2 ^ (n + 1) := by rw [pow_succ]; omega

/-- Five possible diagnoses cannot be identified by five arbitrary adaptive yes/no
questions if one answer can be wrong. The simple volume bound gives only `30 ≤ 32`. -/
theorem five_rounds_insufficient (ask : Fin 5 → AnswerRule 5) (dec : Transcript 5 → Fin 5) :
    ¬ (∀ h y, (errors (ask h) y).card ≤ 1 → dec y = h) := by
  intro ok
  have h := first_answer_parity_obstruction (n := 4) ask dec ok
  exact (by decide : ¬ (5 * volume 5 1 + 5 % 2 * Nat.choose 4 1 ≤ 2 ^ 5)) (by simpa using h)

private def codeword (h : Fin 5) (i : Fin 6) : Bool :=
  (![0, 56, 38, 21, 11] h : ℕ).testBit i.val

private def hammingDist {n : ℕ} (u v : Transcript n) :=
  (Finset.univ.filter fun i => u i ≠ v i).card

private theorem hammingDist_triangle {n : ℕ} (x y z : Transcript n) :
    hammingDist x z ≤ hammingDist y x + hammingDist y z := by
  apply le_trans (Finset.card_le_card (t :=
    (Finset.univ.filter fun i => y i ≠ x i) ∪ (Finset.univ.filter fun i => y i ≠ z i)) ?_)
    (Finset.card_union_le ..)
  intro i hi
  have ne := (Finset.mem_filter.mp hi).2
  simpa using (show y i ≠ x i ∨ y i ≠ z i from by by_contra! h; exact ne (h.1.symm.trans h.2))

private theorem codeword_separated :
    ∀ h h' : Fin 5, h ≠ h' → 2 < hammingDist (codeword h) (codeword h') := by decide

/-- Six nonadaptive questions suffice. The five six-bit words have pairwise distance `≥ 3`. -/
theorem six_rounds_suffice :
    ∃ (ask : Fin 5 → Transcript 6) (dec : Transcript 6 → Fin 5),
      ∀ h y, (Finset.univ.filter fun i => y i ≠ ask h i).card ≤ 1 → dec y = h := by
  classical
  let dec (y : Transcript 6) : Fin 5 :=
    if h : ∃ i, hammingDist y (codeword i) ≤ 1 then Classical.choose h else 0
  refine ⟨codeword, dec, fun h y hy => ?_⟩
  have hex : ∃ i, hammingDist y (codeword i) ≤ 1 := ⟨h, hy⟩
  have hnear : hammingDist y (codeword (dec y)) ≤ 1 := by
    simpa [dec, hex] using Classical.choose_spec hex
  by_contra hwrong
  have far := codeword_separated _ _ hwrong
  have tri := hammingDist_triangle (codeword (dec y)) y (codeword h)
  change hammingDist y (codeword h) ≤ 1 at hy
  omega

/-- Exact minimum number of binary rounds for five hypotheses and one arbitrary lie.
The lower bound includes every history-dependent question policy. -/
theorem five_class_minimum :
    IsLeast {n : ℕ | ∃ (ask : Fin 5 → AnswerRule n) (dec : Transcript n → Fin 5),
      ∀ h y, (errors (ask h) y).card ≤ 1 → dec y = h} 6 := by
  constructor
  · obtain ⟨q, dec, ok⟩ := six_rounds_suffice
    exact ⟨fun h i _ => q h i, dec, ok⟩
  · rintro n ⟨ask, dec, ok⟩
    by_contra! hn
    have hp := adaptive_packing ask dec ok
    have casesN : n = 0 ∨ n = 1 ∨ n = 2 ∨ n = 3 ∨ n = 4 ∨ n = 5 := by omega
    rcases casesN with rfl | rfl | rfl | rfl | rfl | rfl
    all_goals first
      | exact five_rounds_insufficient ask dec ok
      | norm_num [volume, Finset.sum_range_succ] at hp

end AdaptiveDecisionCapacity

/-! ## Section 7: Corrupted Coordinate-Sum Query Complexity & Conditional Recheck Value -/

section CorruptedCoordinateQueries

variable {m n : ℕ}

/-- The chosen row depends only on reports strictly before the current round. -/
def Causal (Q : Fin n → (Fin n → ℝ) → Fin m) : Prop :=
  ∀ t y z, (∀ s < t, y s = z s) → Q t y = Q t z

/-- Every response outside at most `k` exceptional positions is truthful. -/
def FitsOutliers (k : ℕ) (a : Fin n → Fin m) (x : Fin m → ℝ) (y : Fin n → ℝ) : Prop :=
  ∃ S : Finset (Fin n), S.card ≤ k ∧ ∀ t ∉ S, y t = x (a t)

/-- Exact sum recovery under at most `k` arbitrary coordinate corruptions. -/
def CorrectOutliers (k : ℕ) (Q : Fin n → (Fin n → ℝ) → Fin m) (d : (Fin n → ℝ) → ℝ) : Prop :=
  ∀ x : Fin m → ℝ, (∀ i, |x i| ≤ 1) → ∀ y : Fin n → ℝ,
    FitsOutliers k (fun t => Q t y) x y → d y = ∑ i, x i

private def impulse (j i : Fin m) : ℝ := if i = j then 1 else 0

private theorem impulse_unit (j i : Fin m) : |impulse j i| ≤ 1 := by
  by_cases h : i = j <;> simp [impulse, h]

private theorem impulse_sum (j : Fin m) : ∑ i, impulse j i = 1 := by simp [impulse]

/-- A fixed schedule succeeds with at most `k` arbitrary corruptions exactly when it includes
at least `2k + 1` copies of each coordinate. -/
theorem fixed_iff_repetitions (k : ℕ) (a : Fin n → Fin m) :
    (∃ d : (Fin n → ℝ) → ℝ, CorrectOutliers k (fun t _ => a t) d) ↔
    ∀ j, 2 * k + 1 ≤ (univ.filter (fun t => a t = j)).card := by
  classical
  constructor
  · rintro ⟨d, hd⟩ j
    by_contra! small
    let U := univ.filter (fun t => a t = j)
    obtain ⟨S, hSU, hsize⟩ := Finset.exists_subset_card_eq (s := U) (min_le_right k U.card)
    let T := U \ S
    have hS : S.card ≤ k := hsize.trans_le (min_le_left ..)
    have hT : T.card ≤ k := by
      rw [show T.card = U.card - S.card from card_sdiff_of_subset hSU, hsize]
      change U.card < 2 * k + 1 at small
      omega
    let y (t : Fin n) : ℝ := if t ∈ S then 1 else 0
    have fit0 : FitsOutliers k a 0 y := ⟨S, hS, fun t ht => by simp [y, ht]⟩
    have fitj : FitsOutliers k a (impulse j) y := by
      refine ⟨T, hT, ?_⟩
      intro t ht
      by_cases hs : t ∈ S
      · have hj : a t = j := (mem_filter.mp (hSU hs)).2
        simp [y, hs, impulse, hj]
      · have hj : a t ≠ j := fun eq => ht (mem_sdiff.mpr ⟨mem_filter.mpr ⟨mem_univ _, eq⟩, hs⟩)
        simp [y, hs, impulse, hj]
    have h0 := hd 0 (by simp) y fit0
    have h1 := hd (impulse j) (impulse_unit j) y fitj
    simp only [Pi.zero_apply, sum_const_zero] at h0
    rw [impulse_sum] at h1
    linarith
  · intro mult
    let d (y : Fin n → ℝ) : ℝ := if h : ∃ x, FitsOutliers k a x y then ∑ i, h.choose i else 0
    refine ⟨d, ?_⟩
    intro x _ y hx
    have he : ∃ z, FitsOutliers k a z y := ⟨x, hx⟩
    rw [show d y = ∑ i, he.choose i by simp [d, he]]
    obtain ⟨S, hS, hs⟩ := hx
    obtain ⟨T, hT, ht⟩ := he.choose_spec
    apply sum_congr rfl
    intro j _
    have exists_t : ∃ t, a t = j ∧ t ∉ S ∪ T := by
      by_contra! hall
      have hsub : univ.filter (fun t => a t = j) ⊆ S ∪ T :=
        fun t hm => hall t (mem_filter.mp hm).2
      have hle := card_le_card hsub
      have hun := card_union_le S T
      have hj := mult j
      omega
    obtain ⟨t, rfl, hu⟩ := exists_t
    exact (ht t (fun hm => hu (mem_union_right _ hm))).symm.trans
      (hs t (fun hm => hu (mem_union_left _ hm)))

/-- Specialization to a single corrupted report: a fixed schedule succeeds iff every row appears
at least three times. -/
theorem fixed_iff_three (a : Fin n → Fin m) :
    (∃ d : (Fin n → ℝ) → ℝ, CorrectOutliers 1 (fun t _ => a t) d) ↔
    ∀ j, 3 ≤ (univ.filter (fun t => a t = j)).card :=
  fixed_iff_repetitions 1 a

private theorem transcript_exists {D : Type*} [Nonempty D] (F : Fin n → (Fin n → D) → D)
    (history : ∀ t y z, (∀ s < t, y s = z s) → F t y = F t z) :
    ∃ y, ∀ t, y t = F t y := by
  classical
  have partial_fit (l : ℕ) : ∃ y, ∀ t : Fin n, t.val < l → y t = F t y := by
    induction l with
    | zero => exact ⟨fun _ => Classical.arbitrary D, fun _ h => (Nat.not_lt_zero _ h).elim⟩
    | succ l ih =>
      obtain ⟨y, hy⟩ := ih
      by_cases hl : l < n
      · let t : Fin n := ⟨l, hl⟩
        let z := Function.update y t (F t y)
        have unchanged (s : Fin n) (hs : s < t) : z s = y s :=
          Function.update_of_ne hs.ne _ _
        have same (s : Fin n) (hs : s ≤ t) : F s z = F s y :=
          history s z y (fun u hu => unchanged u (hu.trans_le hs))
        refine ⟨z, ?_⟩
        intro s hs
        have hst : s ≤ t := Nat.le_of_lt_succ hs
        rw [same s hst]
        rcases hst.lt_or_eq with lt | rfl
        · exact (unchanged s lt).trans (hy s lt)
        · exact Function.update_self ..
      · exact ⟨y, fun t _ => hy t (by have h := t.isLt; omega)⟩
  obtain ⟨y, hy⟩ := partial_fit n
  exact ⟨y, fun t => hy t t.isLt⟩

/-- **Adaptive Query Lower Bound (`k` Arbitrary Corruptions):**
Any causal query policy tolerating `k` arbitrary coordinate corruptions requires at least
`(k + 1) * m + k` queries. -/
theorem causal_query_lower (k : ℕ) (hm : 0 < m) (Q : Fin n → (Fin n → ℝ) → Fin m)
    (hc : Causal Q) (d : (Fin n → ℝ) → ℝ) (good : CorrectOutliers k Q d) :
    (k + 1) * m + k ≤ n := by
  classical
  by_contra! hn
  let early := (univ : Finset (Fin (n - k))).map (Fin.castLEEmb (Nat.sub_le n k))
  have memEarly (t : Fin n) : t ∈ early ↔ t.val < n - k := by
    constructor
    · intro ht
      obtain ⟨s, _, rfl⟩ := mem_map.mp ht
      exact s.isLt
    · exact fun ht => mem_map.mpr ⟨⟨t.val, ht⟩, mem_univ _, rfl⟩
  have size : early.card = n - k := by simp [early]
  have tail_size : (univ \ early).card ≤ k := by
    rw [card_sdiff_of_subset (subset_univ _), card_univ, Fintype.card_fin, size]
    omega
  let a (t : Fin n) := Q t 0
  have few : early.card < (univ : Finset (Fin m)).card * (k + 1) := by
    rw [size, card_univ, Fintype.card_fin, Nat.mul_comm]
    have hpos : 0 < (k + 1) * m := Nat.mul_pos (by omega) hm
    omega
  obtain ⟨j, _, hcount⟩ := Finset.exists_card_fiber_lt_of_card_lt_mul (f := a) few
  let F (t : Fin n) (y : Fin n → ℝ) := if t ∈ early then 0 else impulse j (Q t y)
  obtain ⟨y, hy⟩ := transcript_exists F (fun t u v hh => by simp only [F, hc t u v hh])
  have before (t : Fin n) (ht : t ∈ early) : y t = 0 := by simpa [F, ht] using hy t
  have after (t : Fin n) (ht : t ∉ early) : y t = impulse j (Q t y) := by
    simpa [F, ht] using hy t
  have row (t : Fin n) (ht : t ∈ early) : Q t y = a t := by
    apply hc
    intro s hs
    exact before s ((memEarly s).mpr (lt_trans hs ((memEarly t).mp ht)))
  have fit0 : FitsOutliers k (fun t => Q t y) 0 y := by
    refine ⟨univ \ early, tail_size, ?_⟩
    intro t ht
    exact before t (by simpa using ht)
  have fitj : FitsOutliers k (fun t => Q t y) (impulse j) y := by
    refine ⟨early.filter (fun t => a t = j), by omega, ?_⟩
    intro t ht
    change y t = impulse j (Q t y)
    by_cases he : t ∈ early
    · have hne : a t ≠ j := fun eq => ht (mem_filter.mpr ⟨he, eq⟩)
      simp only [before t he, row t he, impulse, if_neg hne]
    · exact after t he
  have h0 := good 0 (by simp) y fit0
  have h1 := good (impulse j) (impulse_unit j) y fitj
  simp only [Pi.zero_apply, sum_const_zero] at h0
  rw [impulse_sum] at h1
  linarith

/-- Specialization of `causal_query_lower` to `k = 1`: at least `2m + 1` queries are needed. -/
theorem causal_query_lower_one (hm : 0 < m) (Q : Fin n → (Fin n → ℝ) → Fin m) (hc : Causal Q)
    (d : (Fin n → ℝ) → ℝ) (good : CorrectOutliers 1 Q d) : 2 * m + 1 ≤ n :=
  causal_query_lower 1 hm Q hc d good

private noncomputable def ballots (P : Finset (Fin n)) (y : Fin n → ℝ) (a : Fin n → Fin m)
    (j : Fin m) (u : ℝ) : Finset (Fin n) := by
  classical
  exact P.filter fun s => a s = j ∧ y s = u

private def ready (k : ℕ) (P : Finset (Fin n)) (y : Fin n → ℝ)
    (a : Fin n → Fin m) (j : Fin m) : Prop := ∃ u, k < (ballots P y a j u).card

private noncomputable def selectUnfinished (hm : 0 < m) (done : Fin m → Prop) : Fin m := by
  classical
  exact if h : ∃ j, ¬ done j then h.choose else ⟨0, hm⟩

private theorem selectUnfinished_spec (hm : 0 < m) (done : Fin m → Prop) (h : ∃ j, ¬ done j) :
    ¬ done (selectUnfinished hm done) := by
  classical
  simpa [selectUnfinished, h] using h.choose_spec

private theorem ready_congr {P : Finset (Fin n)} {y z : Fin n → ℝ} {a b : Fin n → Fin m}
    (hy : ∀ t ∈ P, y t = z t) (ha : ∀ t ∈ P, a t = b t) (k : ℕ) :
    ready k P y a = ready k P z b := by
  classical
  have hb (j : Fin m) (u : ℝ) : ballots P y a j u = ballots P z b j u := by
    apply filter_congr
    intro t ht
    rw [hy t ht, ha t ht]
  funext j
  simp only [ready, hb]

/-- **Adaptive Query Upper Bound (`k` Arbitrary Corruptions):**
Accept a reported value after `k + 1` matching reports and choose an unfinished coordinate
whenever one remains. At most `k` reports can fail to advance a true value's count, attaining
the exact `(k + 1) * m + k` lower bound. -/
theorem causal_query_upper (m k : ℕ) (hm : 0 < m) : let n := (k + 1) * m + k
    ∃ (Q : Fin n → (Fin n → ℝ) → Fin m) (d : (Fin n → ℝ) → ℝ), Causal Q ∧ CorrectOutliers k Q d := by
  classical
  let n := (k + 1) * m + k
  letI : Nonempty (Fin m) := ⟨⟨0, hm⟩⟩
  let P (t : Fin n) := univ.filter (fun s => s < t)
  have earlier {s t : Fin n} : s ∈ P t ↔ s < t := by simp [P]
  let step (y : Fin n → ℝ) (t : Fin n) (a : Fin n → Fin m) := selectUnfinished hm (ready k (P t) y a)
  have sequence (y : Fin n → ℝ) : ∃ a, ∀ t, a t = step y t a :=
    transcript_exists (step y) (fun t a b h => congrArg (selectUnfinished hm)
      (ready_congr (fun _ _ => rfl) (fun s hs => h s (earlier.mp hs)) k))
  let Q (t : Fin n) (y : Fin n → ℝ) := (sequence y).choose t
  have rule (t : Fin n) (y : Fin n → ℝ) :
      Q t y = selectUnfinished hm (ready k (P t) y (fun s => Q s y)) :=
    (sequence y).choose_spec t
  let d (y : Fin n → ℝ) := ∑ j : Fin m,
    if h : ready k univ y (fun s => Q s y) j then h.choose else 0
  refine ⟨Q, d, ?_, ?_⟩
  · have stable (l : ℕ) : ∀ t : Fin n, t.val = l → ∀ y z : Fin n → ℝ,
        (∀ s < t, y s = z s) → Q t y = Q t z := by
      induction l using Nat.strong_induction_on with
      | h l ih =>
        intro t ht y z hy
        rw [rule t y, rule t z]
        apply congrArg (selectUnfinished hm)
        apply ready_congr (fun s hs => hy s (earlier.mp hs))
        intro s hs
        have hst := earlier.mp hs
        exact ih s.val (ht ▸ hst) s rfl y z (fun u hu => hy u (hu.trans hst))
    exact fun t => stable t.val t rfl
  · intro x _ y hy
    obtain ⟨S, hS, hs⟩ := hy
    let a (t : Fin n) := Q t y
    have allReady (j : Fin m) : ready k univ y a j := by
      by_contra unfinished
      have available (t : Fin n) : ¬ ready k (P t) y a j := by
        rintro ⟨u, hu⟩
        exact unfinished ⟨u, hu.trans_le (card_le_card (filter_subset_filter _ (subset_univ _)))⟩
      have chose (t : Fin n) : ¬ ready k (P t) y a (a t) := by
        change ¬ ready k (P t) y a (Q t y)
        rw [rule]
        exact selectUnfinished_spec hm _ ⟨j, available t⟩
      let T (i : Fin m) := ballots univ y a i (x i)
      have bound (i : Fin m) : (T i).card ≤ k + 1 := by
        by_contra! large
        have ne : (T i).Nonempty := card_pos.mp (by omega)
        let t := (T i).max' ne
        have ht := max'_mem (T i) ne
        have ai : a t = i := (mem_filter.mp ht).2.1
        have subset : (T i).erase t ⊆ ballots (P t) y a i (x i) := by
          intro s hs'
          obtain ⟨neq, hsT⟩ := mem_erase.mp hs'
          have hst := lt_of_le_of_ne (le_max' (T i) s hsT) neq
          exact mem_filter.mpr ⟨earlier.mpr hst, (mem_filter.mp hsT).2⟩
        have hle := card_le_card subset
        rw [card_erase_of_mem ht] at hle
        exact (chose t) (ai ▸ (show ready k (P t) y a i from ⟨x i, by omega⟩))
      have strict : (T j).card < k + 1 := by
        by_contra! hge
        exact unfinished ⟨x j, by change k < (T j).card; omega⟩
      let trueReads := univ.filter (fun t => y t = x (a t))
      have count : trueReads.card = ∑ i, (T i).card := by
        rw [card_eq_sum_card_fiberwise (t := univ) (f := a) (fun _ _ => mem_univ _)]
        apply sum_congr rfl
        intro i _
        apply congrArg Finset.card
        ext t
        simp only [trueReads, T, ballots, mem_filter, mem_univ, true_and]
        constructor
        · rintro ⟨h, e⟩
          exact ⟨e, e ▸ h⟩
        · rintro ⟨e, h⟩
          exact ⟨e ▸ h, e⟩
      have total : trueReads.card < (k + 1) * m := by
        rw [count]
        calc
          _ < ∑ _ : Fin m, (k + 1) := sum_lt_sum (fun i _ => bound i) ⟨j, mem_univ _, strict⟩
          _ = _ := by simp [Nat.mul_comm]
      have cover : (univ : Finset (Fin n)) ⊆ S ∪ trueReads := by
        intro t _
        by_cases ht : t ∈ S
        · exact mem_union_left _ ht
        · exact mem_union_right _ (mem_filter.mpr ⟨mem_univ _, hs t ht⟩)
      have coverCount := (card_le_card cover).trans (card_union_le S trueReads)
      rw [card_univ, Fintype.card_fin] at coverCount
      change (k + 1) * m + k ≤ S.card + trueReads.card at coverCount
      omega
    apply sum_congr rfl
    intro j _
    have rj := allReady j
    rw [dif_pos rj]
    have many := rj.choose_spec
    by_contra wrong
    have subset : ballots univ y a j rj.choose ⊆ S := by
      intro t ht
      by_contra hbad
      obtain ⟨aj, report⟩ := (mem_filter.mp ht).2
      have truth : y t = x (a t) := hs t hbad
      exact wrong (report.symm.trans (truth.trans (congrArg x aj)))
    have upper := (card_le_card subset).trans hS
    exact many.not_ge upper

/-- Explicit two-pass plus single-dispute recheck attaining `2m + 1` for `k = 1`. -/
theorem causal_query_upper_one (m : ℕ) (hm : 0 < m) : let n := 2 * m + 1
    ∃ (Q : Fin n → (Fin n → ℝ) → Fin m) (d : (Fin n → ℝ) → ℝ), Causal Q ∧ CorrectOutliers 1 Q d :=
  causal_query_upper m 1 hm

section NoisyCoordinateRecheck

abbrev Slot (m : ℕ) := (Fin m ⊕ Fin m) ⊕ Unit

private abbrev leftSlot (i : Fin m) : Slot m := Sum.inl (Sum.inl i)
private abbrev rightSlot (i : Fin m) : Slot m := Sum.inl (Sum.inr i)
private abbrev lastSlot : Slot m := Sum.inr ()

/-- Two full passes and one extra reading of the chosen coordinate, with coordinatewise
ordinary errors and one shared exceptional position. -/
def FitsPair (a b : Fin m → ℝ) (j : Fin m) (e : Fin m → ℝ) (c : ℝ) (x : Fin m → ℝ) : Prop :=
  ∃ S : Finset (Slot m), S.card ≤ 1 ∧
    (∀ i, leftSlot i ∉ S → |a i - x i| ≤ e i) ∧
    (∀ i, rightSlot i ∉ S → |b i - x i| ≤ e i) ∧
    (lastSlot ∉ S → |c - x j| ≤ e j)

private theorem common_read {a x z e : ℝ} (hx : |a - x| ≤ e) (hz : |a - z| ≤ e) :
    x - z ≤ 2 * e := by rw [abs_le] at hx hz; linarith

private theorem independent_reads {a b x z e : ℝ}
    (hx : |a - x| ≤ e ∨ |b - x| ≤ e) (hz : |a - z| ≤ e ∨ |b - z| ≤ e) :
    x - z ≤ 2 * e + |a - b| := by
  rcases hx with hx | hx <;> rcases hz with hz | hz <;> rw [abs_le] at hx hz <;>
    linarith [le_abs_self (a - b), neg_le_abs (a - b), abs_nonneg (a - b)]

private theorem common_pair {a b x z e : ℝ} (hax : |a - x| ≤ e) (hbx : |b - x| ≤ e)
    (haz : |a - z| ≤ e) (hbz : |b - z| ≤ e) : x - z ≤ 2 * e - |a - b| := by
  rw [abs_le] at hax hbx haz hbz
  rcases le_total a b with h | h
  · rw [abs_of_nonpos (sub_nonpos.mpr h)]
    linarith
  · rw [abs_of_nonneg (sub_nonneg.mpr h)]
    linarith

private theorem spread (a b : Fin m → ℝ) (j : Fin m) (big : ∀ i, |a i - b i| ≤ |a j - b j|)
    (e : Fin m → ℝ) (c : ℝ) (x z : Fin m → ℝ)
    (hx : FitsPair a b j e c x) (hz : FitsPair a b j e c z) :
    (∑ i, x i) - (∑ i, z i) ≤ 2 * ∑ i, e i := by
  classical
  obtain ⟨S, hS, ax, bx, cx⟩ := hx
  obtain ⟨T, hT, az, bz, cz⟩ := hz
  let U := S ∪ T
  have sl (u : Slot m) (h : u ∉ U) : u ∉ S := fun mem => h (mem_union_left _ mem)
  have tl (u : Slot m) (h : u ∉ U) : u ∉ T := fun mem => h (mem_union_right _ mem)
  have fromLeft (i : Fin m) (h : leftSlot i ∉ U) : x i - z i ≤ 2 * e i :=
    common_read (ax i (sl _ h)) (az i (tl _ h))
  have fromRight (i : Fin m) (h : rightSlot i ∉ U) : x i - z i ≤ 2 * e i :=
    common_read (bx i (sl _ h)) (bz i (tl _ h))
  rw [← sum_sub_distrib, mul_sum]
  by_cases hole : ∃ i, leftSlot i ∈ U ∧ rightSlot i ∈ U
  · obtain ⟨i, li, ri⟩ := hole
    have Ueq : U = {leftSlot i, rightSlot i} := by
      refine (eq_of_subset_of_card_le (insert_subset li (singleton_subset_iff.mpr ri)) ?_).symm
      have hu := card_union_le S T
      have ne : leftSlot i ≠ rightSlot i := by simp
      rw [card_pair ne]
      change (S ∪ T).card ≤ 2
      omega
    have outL (v : Fin m) (different : v ≠ i) : leftSlot v ∉ U := by simp [Ueq, different]
    have outR (v : Fin m) (different : v ≠ i) : rightSlot v ∉ U := by simp [Ueq, different]
    have outC : (lastSlot : Slot m) ∉ U := by simp [Ueq]
    by_cases hij : i = j
    · subst j
      apply sum_le_sum
      intro t _
      by_cases eq : t = i
      · subst t
        exact common_read (cx (sl _ outC)) (cz (tl _ outC))
      · exact fromLeft t (outL t eq)
    · have oneGood (A : Finset (Slot m)) (hA : A.card ≤ 1) :
          leftSlot i ∉ A ∨ rightSlot i ∉ A := by
        by_contra! both
        have eq := card_le_one_iff.mp hA both.1 both.2
        simp at eq
      have wide : x i - z i ≤ 2 * e i + |a i - b i| :=
        independent_reads ((oneGood S hS).imp (ax i) (bx i)) ((oneGood T hT).imp (az i) (bz i))
      have thin : x j - z j ≤ 2 * e j - |a j - b j| := common_pair
        (ax j (sl _ (outL j (Ne.symm hij)))) (bx j (sl _ (outR j (Ne.symm hij))))
        (az j (tl _ (outL j (Ne.symm hij)))) (bz j (tl _ (outR j (Ne.symm hij))))
      have each (v : Fin m) : x v - z v ≤
          2 * e v + (if v = i then |a i - b i| else 0) - (if v = j then |a j - b j| else 0) := by
        by_cases hvi : v = i
        · subst v
          simpa [hij] using wide
        by_cases hvj : v = j
        · subst v
          simpa [hvi] using thin
        · simpa [hvi, hvj] using fromLeft v (outL v hvi)
      have total := sum_le_sum (s := univ) (fun v _ => each v)
      simp only [sum_sub_distrib, sum_add_distrib, sum_ite_eq', mem_univ, if_true] at total
      rw [sum_sub_distrib]
      linarith [big i]
  · apply sum_le_sum
    intro i _
    by_cases h : leftSlot i ∈ U
    · exact fromRight i (fun hm => hole ⟨i, h, hm⟩)
    · exact fromLeft i h

/-- Recheck the coordinate with greatest absolute disagreement and decode the sum to within
the sum of the ordinary error budgets, on arbitrary real signals. -/
theorem largest_disagreement_recheck (a b : Fin m → ℝ) (j : Fin m)
    (big : ∀ i, |a i - b i| ≤ |a j - b j|) (e : Fin m → ℝ) (_he : ∀ i, 0 ≤ e i) :
    ∃ d : ℝ → ℝ, ∀ c (x : Fin m → ℝ), FitsPair a b j e c x →
      |d c - ∑ i, x i| ≤ ∑ i, e i := by
  let B := ∑ i, e i
  let L (c : ℝ) : Set ℝ := {u | ∃ x, FitsPair a b j e c x ∧ u = (∑ i, x i) - B}
  refine ⟨fun c => sSup (L c), ?_⟩
  intro c x hx
  have hm : (∑ i, x i) - B ∈ L c := ⟨x, hx, rfl⟩
  have hub : ∀ u ∈ L c, u ≤ (∑ i, x i) + B := by
    rintro u ⟨z, hz, rfl⟩
    have h := spread a b j big e c z x hz hx
    change (∑ i, z i) - (∑ i, x i) ≤ 2 * B at h
    linarith
  have lo := le_csSup (show BddAbove (L c) from ⟨_, hub⟩) hm
  have hi := csSup_le (show (L c).Nonempty from ⟨_, hm⟩) hub
  change |sSup (L c) - ∑ i, x i| ≤ B
  exact abs_le.mpr ⟨by linarith, by linarith⟩

/-- Uniform correctness for arbitrary sequential query choices, ordinary error `ε`, and one outlier. -/
def CorrectNoisyRecheck (ε B : ℝ) (Q : Fin n → (Fin n → ℝ) → Fin m) (d : (Fin n → ℝ) → ℝ) : Prop :=
  ∀ x : Fin m → ℝ, (∀ i, |x i| ≤ 1) → ∀ y : Fin n → ℝ,
    (∃ S : Finset (Fin n), S.card ≤ 1 ∧ ∀ t ∉ S, |y t - x (Q t y)| ≤ ε) →
    |d y - ∑ i, x i| ≤ B

/-- Opposite constant signals meet at the zero transcript, even without exceptional reports. -/
theorem ordinary_noise_floor (ε B : ℝ) (he : 0 ≤ ε) (h1 : ε ≤ 1)
    (Q : Fin n → (Fin n → ℝ) → Fin m) (d : (Fin n → ℝ) → ℝ) (h : CorrectNoisyRecheck ε B Q d) :
    (m : ℝ) * ε ≤ B := by
  have hp := h (fun _ => ε) (fun _ => (abs_of_nonneg he).trans_le h1) 0
    ⟨∅, by simp, fun _ _ => by simp [abs_of_nonneg he]⟩
  have hm := h (fun _ => -ε) (fun _ => by simpa [abs_of_nonneg he] using h1) 0
    ⟨∅, by simp, fun _ _ => by simp [abs_of_nonneg he]⟩
  simp only [sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul, mul_neg, sub_neg_eq_add,
    abs_le] at hp hm
  linarith

/-- At every ordinary error strictly below the unit-cube radius, attaining the ordinary-noise
floor requires at least `2m + 1` queries, including for policies allowed full causal choice. -/
theorem sharp_query_lower (hm : 0 < m) (ε : ℝ) (he : 0 ≤ ε) (h1 : ε < 1)
    (Q : Fin n → (Fin n → ℝ) → Fin m) (hc : Causal Q) (d : (Fin n → ℝ) → ℝ)
    (good : CorrectNoisyRecheck ε ((m : ℝ) * ε) Q d) : 2 * m + 1 ≤ n := by
  classical
  by_contra! hn
  let early := (univ : Finset (Fin (n - 1))).map (Fin.castLEEmb (Nat.sub_le n 1))
  have memEarly (t : Fin n) : t ∈ early ↔ t.val < n - 1 := by
    constructor
    · intro ht
      obtain ⟨s, _, rfl⟩ := mem_map.mp ht
      exact s.isLt
    · exact fun ht => mem_map.mpr ⟨⟨t.val, ht⟩, mem_univ _, rfl⟩
  have size : early.card = n - 1 := by simp [early]
  have tailSize : (univ \ early).card ≤ 1 := by
    rw [card_sdiff_of_subset (subset_univ _), card_univ, Fintype.card_fin, size]
    omega
  let a (t : Fin n) := Q t 0
  have few : early.card < (univ : Finset (Fin m)).card * 2 := by
    rw [size, card_univ, Fintype.card_fin]
    omega
  obtain ⟨j, _, hcount⟩ := Finset.exists_card_fiber_lt_of_card_lt_mul (f := a) few
  let high (i : Fin m) : ℝ := ε + if i = j then 1 - ε else 0
  have inCube (i : Fin m) : |high i| ≤ 1 := by
    by_cases eq : i = j <;> simp [high, eq, abs_of_nonneg he, h1.le]
  let y (t : Fin n) : ℝ := if t ∈ early then 0 else if a t = j then 1 else 0
  have row (t : Fin n) : Q t y = a t := by
    apply hc
    intro s hs
    have hs' : s.val < n - 1 := by
      have lt := t.isLt
      change s.val < t.val at hs
      omega
    simp [y, (memEarly s).mpr hs']
  have low := good (fun _ => -ε) (fun _ => by simp [abs_of_nonneg he, h1.le]) y
    ⟨univ \ early, tailSize, fun t ht => by
      have hin : t ∈ early := by simpa using ht
      simp [y, hin, abs_of_nonneg he]⟩
  have up := good high inCube y
    ⟨early.filter (fun t => a t = j), by omega, fun t ht => by
      rw [row]
      by_cases hin : t ∈ early
      · have neq : a t ≠ j := fun eq => ht (mem_filter.mpr ⟨hin, eq⟩)
        simp [y, high, hin, neq, abs_of_nonneg he]
      · by_cases eq : a t = j
        · simp [y, high, hin, eq, he]
        · simp [y, high, hin, eq, abs_of_nonneg he]⟩
  have hsum : (∑ i, high i) = (m : ℝ) * ε + (1 - ε) := by
    simp [high, sum_add_distrib, nsmul_eq_mul]
  rw [hsum, abs_le] at up
  simp only [sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul, mul_neg, sub_neg_eq_add, abs_le] at low
  linarith

/-- The two observations of each coordinate share one exceptional position in total. -/
def FitsInitial (a b e x : Fin m → ℝ) : Prop :=
  ∃ S : Finset (Fin m ⊕ Fin m), S.card ≤ 1 ∧
    (∀ i, Sum.inl i ∉ S → |a i - x i| ≤ e i) ∧
    (∀ i, Sum.inr i ∉ S → |b i - x i| ≤ e i)

private theorem center_iff {X : Type*} (P : X → Prop) (f : X → ℝ) (r : ℝ) :
    (∃ d, ∀ x, P x → |d - f x| ≤ r) ↔ ∀ x z, P x → P z → f x - f z ≤ 2 * r := by
  constructor
  · rintro ⟨d, hd⟩ x z hx hz
    have A := abs_le.mp (hd x hx)
    have B := abs_le.mp (hd z hz)
    linarith
  · intro h
    let L : Set ℝ := {u | ∃ x, P x ∧ u = f x - r}
    refine ⟨sSup L, fun x hx => ?_⟩
    have mem : f x - r ∈ L := ⟨x, hx, rfl⟩
    have ub : ∀ u ∈ L, u ≤ f x + r := by
      rintro u ⟨z, hz, rfl⟩
      linarith [h z x hz hx]
    have lo := le_csSup (show BddAbove L from ⟨_, ub⟩) mem
    have hi := csSup_le (show L.Nonempty from ⟨_, mem⟩) ub
    exact abs_le.mpr ⟨by linarith, by linarith⟩

private theorem sum_exception {K : Type*} [DecidableEq K] (S : Finset K) (hS : S.card ≤ 1)
    (l : Fin m → K) (inj : Function.Injective l) (v H : Fin m → ℝ) (D : ℝ) (hD : 0 ≤ D)
    (ordinary : ∀ i, l i ∉ S → v i ≤ H i) (exceptional : ∀ i, l i ∈ S → v i ≤ H i + D) :
    ∑ i, v i ≤ (∑ i, H i) + D := by
  classical
  by_cases h : ∃ i, l i ∈ S
  · obtain ⟨j, hj⟩ := h
    have bound (i : Fin m) : v i ≤ H i + (if i = j then D else 0) := by
      by_cases eq : i = j
      · subst i
        simpa using exceptional j hj
      · have out : l i ∉ S := fun hm => eq (inj (card_le_one_iff.mp hS hm hj))
        simpa [eq] using ordinary i out
    simpa [sum_add_distrib] using (sum_le_sum (s := univ) fun i _ => bound i)
  · have base := sum_le_sum (s := univ) (fun i _ => ordinary i (fun hm => h ⟨i, hm⟩))
    linarith

private theorem ceiling {K : Type*} [DecidableEq K] (S : Finset K) (hS : S.card ≤ 1)
    (l t : Fin m → K) (inj : Function.Injective l) (distinct : ∀ i, l i ≠ t i)
    (a b e x : Fin m → ℝ) (A : ∀ i, l i ∉ S → |a i - x i| ≤ e i)
    (B : ∀ i, t i ∉ S → |b i - x i| ≤ e i) (D : ℝ) (hD : 0 ≤ D)
    (hg : ∀ i, l i ∈ S → b i - a i ≤ D) :
    ∑ i, x i ≤ (∑ i, (a i + e i)) + D := by
  apply sum_exception S hS l inj x _ D hD
  · intro i hi
    linarith [(abs_le.mp (A i hi)).1]
  · intro i hi
    have out : t i ∉ S := fun hm => distinct i (card_le_one_iff.mp hS hi hm)
    linarith [(abs_le.mp (B i out)).1, hg i hi]

private theorem negative_floor {K : Type*} [DecidableEq K] (S : Finset K) (hS : S.card ≤ 1)
    (l t : Fin m → K) (inj : Function.Injective t) (distinct : ∀ i, l i ≠ t i)
    (a b e x : Fin m → ℝ) (A : ∀ i, l i ∉ S → |a i - x i| ≤ e i)
    (B : ∀ i, t i ∉ S → |b i - x i| ≤ e i) (D : ℝ) (hD : 0 ≤ D)
    (hg : ∀ i, t i ∈ S → b i - a i ≤ D) :
    -(∑ i, x i) ≤ (∑ i, (e i - b i)) + D := by
  rw [← sum_neg_distrib]
  apply sum_exception S hS t inj _ _ D hD
  · intro i hi
    linarith [(abs_le.mp (B i hi)).2]
  · intro i hi
    have out : l i ∉ S := fun hm => distinct i (card_le_one_iff.mp hS hm hi)
    linarith [(abs_le.mp (A i out)).2, hg i hi]

private theorem widths (a b e : Fin m → ℝ) :
    (∑ i, (a i + e i)) + (∑ i, (e i - b i)) = ∑ i, (2 * e i - (b i - a i)) := by
  rw [← sum_add_distrib]
  apply sum_congr rfl
  intro i _
  ring

private def highVec (a b e : Fin m → ℝ) (p i : Fin m) : ℝ :=
  (a i + e i) + if i = p then b p - a p else 0

private def lowVec (a b e : Fin m → ℝ) (p i : Fin m) : ℝ :=
  (b i - e i) - if i = p then b p - a p else 0

private theorem witness_gap (a b e : Fin m → ℝ) (p q : Fin m) :
    (∑ i, highVec a b e q i) - (∑ i, lowVec a b e p i) =
      (∑ i, (2 * e i - (b i - a i))) + (b p - a p) + (b q - a q) := by
  simp only [highVec, lowVec, sum_add_distrib, sum_sub_distrib, sum_ite_eq', mem_univ, if_true, ← mul_sum]
  ring

private theorem witness_reads (a b e : Fin m → ℝ) (ordered : ∀ i, a i ≤ b i)
    (overlap : ∀ i, b i - a i ≤ 2 * e i) (p i : Fin m) :
    (i ≠ p → |a i - highVec a b e p i| ≤ e i) ∧ |b i - highVec a b e p i| ≤ e i ∧
    |a i - lowVec a b e p i| ≤ e i ∧ (i ≠ p → |b i - lowVec a b e p i| ≤ e i) := by
  have he : 0 ≤ e i := by linarith [ordered i, overlap i]
  by_cases eq : i = p
  · subst p
    simp [highVec, lowVec, abs_le, he]
    all_goals repeat' apply And.intro
    all_goals linarith [ordered i, overlap i]
  · simp [highVec, lowVec, eq, abs_le, he]
    all_goals repeat' apply And.intro
    all_goals linarith [ordered i, overlap i]

private theorem initial_high (a b e : Fin m → ℝ) (ordered : ∀ i, a i ≤ b i)
    (overlap : ∀ i, b i - a i ≤ 2 * e i) (p : Fin m) : FitsInitial a b e (highVec a b e p) :=
  ⟨{Sum.inl p}, by simp, fun i hi => (witness_reads a b e ordered overlap p i).1 (by simpa using hi),
    fun i _ => (witness_reads a b e ordered overlap p i).2.1⟩

private theorem initial_low (a b e : Fin m → ℝ) (ordered : ∀ i, a i ≤ b i)
    (overlap : ∀ i, b i - a i ≤ 2 * e i) (p : Fin m) : FitsInitial a b e (lowVec a b e p) :=
  ⟨{Sum.inr p}, by simp, fun i _ => (witness_reads a b e ordered overlap p i).2.2.1,
    fun i hi => (witness_reads a b e ordered overlap p i).2.2.2 (by simpa using hi)⟩

/-- Exact conditional minimax radius before any third observation. -/
theorem initial_radius (a b e : Fin m → ℝ) (ordered : ∀ i, a i ≤ b i)
    (overlap : ∀ i, b i - a i ≤ 2 * e i) (p : Fin m) (hp : ∀ i, b i - a i ≤ b p - a p) (r : ℝ) :
    (∃ d : ℝ, ∀ x, FitsInitial a b e x → |d - ∑ i, x i| ≤ r) ↔
      (∑ i, (2 * e i - (b i - a i))) + 2 * (b p - a p) ≤ 2 * r := by
  rw [center_iff]
  constructor
  · intro h
    have both := h _ _ (initial_high a b e ordered overlap p) (initial_low a b e ordered overlap p)
    change (∑ i, highVec a b e p i) - (∑ i, lowVec a b e p i) ≤ 2 * r at both
    rw [witness_gap] at both
    linarith
  · rintro h x z ⟨S, hS, A, B⟩ ⟨T, hT, C, D⟩
    have up := ceiling S hS Sum.inl Sum.inr (fun _ _ h => Sum.inl.inj h) (fun _ => by simp)
      a b e x A B _ (sub_nonneg.mpr (ordered p)) (fun i _ => hp i)
    have lo := negative_floor T hT Sum.inl Sum.inr (fun _ _ h => Sum.inr.inj h) (fun _ => by simp)
      a b e z C D _ (sub_nonneg.mpr (ordered p)) (fun i _ => hp i)
    linarith [widths a b e]

private theorem upper_spread (a b e : Fin m → ℝ) (ordered : ∀ i, a i ≤ b i)
    (j p q : Fin m) (hp : ∀ i, b i - a i ≤ b p - a p)
    (hq : ∀ i, i ≠ j → b i - a i ≤ b q - a q) (c : ℝ) (x z : Fin m → ℝ)
    (hx : FitsPair a b j e c x) (hz : FitsPair a b j e c z) :
    (∑ i, x i) - (∑ i, z i) ≤
      (∑ i, (2 * e i - (b i - a i))) + (b p - a p) + (b q - a q) := by
  classical
  obtain ⟨S, hS, A, B, C⟩ := hx
  obtain ⟨T, hT, E, F, G⟩ := hz
  have ax := ceiling S hS leftSlot rightSlot (fun _ _ h => by simpa [leftSlot] using h)
    (fun _ => by simp [leftSlot, rightSlot]) a b e x A B
  have az := negative_floor T hT leftSlot rightSlot (fun _ _ h => by simpa [rightSlot] using h)
    (fun _ => by simp [leftSlot, rightSlot]) a b e z E F
  have P := sub_nonneg.mpr (ordered p)
  have Q := sub_nonneg.mpr (ordered q)
  by_cases sl : leftSlot j ∈ S
  · by_cases tr : rightSlot j ∈ T
    · have coS : (lastSlot : Slot m) ∉ S := fun h => by
        have E := card_le_one_iff.mp hS sl h
        simp [leftSlot, lastSlot] at E
      have coT : (lastSlot : Slot m) ∉ T := fun h => by
        have E := card_le_one_iff.mp hT tr h
        simp [rightSlot, lastSlot] at E
      have atJ : x j - z j ≤ 2 * e j := by
        linarith [(abs_le.mp (C coS)).1, (abs_le.mp (G coT)).2]
      have bound (i : Fin m) : x i - z i ≤
          (2 * e i - (b i - a i)) + (if i = j then b j - a j else 0) := by
        by_cases ij : i = j
        · subst i
          simpa using atJ
        · have hL : leftSlot i ∉ S := fun h => ij (by simpa [leftSlot] using card_le_one_iff.mp hS h sl)
          have hR : rightSlot i ∉ T := fun h => ij (by simpa [rightSlot] using card_le_one_iff.mp hT h tr)
          rw [if_neg ij, add_zero]
          linarith [(abs_le.mp (A i hL)).1, (abs_le.mp (F i hR)).2]
      have total := sum_le_sum (s := univ) (fun i _ => bound i)
      simp only [sum_add_distrib, sum_ite_eq', mem_univ, if_true] at total
      rw [sum_sub_distrib] at total
      linarith [hp j]
    · have up := ax _ P (fun i _ => hp i)
      have lo := az _ Q (fun i hi => hq i (fun eq => tr (eq ▸ hi)))
      linarith [widths a b e]
  · have up := ax _ Q (fun i hi => hq i (fun eq => sl (eq ▸ hi)))
    have lo := az _ P (fun i _ => hp i)
    linarith [widths a b e]

/-- For a fixed choice of rechecked row, the worst possible third report adds the largest
disagreement overall and the largest disagreement outside that row to the baseline width. -/
theorem rechecked_radius (a b e : Fin m → ℝ) (ordered : ∀ i, a i ≤ b i)
    (overlap : ∀ i, b i - a i ≤ 2 * e i) (j p q : Fin m) (different : q ≠ j)
    (hp : ∀ i, b i - a i ≤ b p - a p) (hq : ∀ i, i ≠ j → b i - a i ≤ b q - a q) (r : ℝ) :
    (∃ d : ℝ → ℝ, ∀ c x, FitsPair a b j e c x → |d c - ∑ i, x i| ≤ r) ↔
      (∑ i, (2 * e i - (b i - a i))) + (b p - a p) + (b q - a q) ≤ 2 * r := by
  constructor
  · rintro ⟨d, hd⟩
    have hh : FitsPair a b j e (a j) (highVec a b e q) :=
      ⟨{leftSlot q}, by simp,
        fun i hi => (witness_reads a b e ordered overlap q i).1 (by simpa [leftSlot] using hi),
        fun i _ => (witness_reads a b e ordered overlap q i).2.1,
        fun _ => (witness_reads a b e ordered overlap q j).1 (Ne.symm different)⟩
    have hl : FitsPair a b j e (a j) (lowVec a b e p) :=
      ⟨{rightSlot p}, by simp, fun i _ => (witness_reads a b e ordered overlap p i).2.2.1,
        fun i hi => (witness_reads a b e ordered overlap p i).2.2.2 (by simpa [rightSlot] using hi),
        fun _ => (witness_reads a b e ordered overlap p j).2.2.1⟩
    have both := (center_iff (FitsPair a b j e (a j)) (fun x => ∑ i, x i) r).mp
      ⟨d (a j), hd (a j)⟩ _ _ hh hl
    simpa only [witness_gap] using both
  · intro h
    have centers (c : ℝ) : ∃ d, ∀ x, FitsPair a b j e c x → |d - ∑ i, x i| ≤ r :=
      (center_iff _ _ r).mpr (fun x z hx hz =>
        (upper_spread a b e ordered j p q hp hq c x z hx hz).trans h)
    exact ⟨fun c => (centers c).choose, fun c => (centers c).choose_spec⟩

/-- A single coordinate has exact radius `e` after the third observation, even if its
two initial ordinary intervals were disjoint. -/
theorem singleton_radius (a b e r : ℝ) (he : 0 ≤ e) :
    (∃ d : ℝ → ℝ, ∀ c x : ℝ,
      ((|a - x| ≤ e ∧ |b - x| ≤ e) ∨ (|a - x| ≤ e ∧ |c - x| ≤ e) ∨ (|b - x| ≤ e ∧ |c - x| ≤ e)) →
        |d c - x| ≤ r) ↔ e ≤ r := by
  constructor
  · rintro ⟨d, hd⟩
    have low : |a - (a - e)| ≤ e := by rw [show a - (a - e) = e by ring, abs_of_nonneg he]
    have high : |a - (a + e)| ≤ e := by simp [abs_of_nonneg he]
    have L := abs_le.mp (hd a (a - e) (Or.inr (Or.inl ⟨low, low⟩)))
    have H := abs_le.mp (hd a (a + e) (Or.inr (Or.inl ⟨high, high⟩)))
    linarith
  · intro hr
    refine ⟨fun c => max (min a b) (min (max a b) c), ?_⟩
    intro c x good
    apply le_trans _ hr
    rcases good with ⟨A, B⟩ | ⟨A, B⟩ | ⟨A, B⟩ <;>
      rw [abs_le] at A B ⊢ <;> simp only [min_def, max_def] <;> split_ifs <;>
      constructor <;> linarith

/-- Even a full additional vector of ordinary reports can be shared by two explanations
separated by the two largest distinct-row extensions. Replaying that vector answers
any further coordinate queries on both explanations. -/
theorem full_oracle_floor (a b e : Fin m → ℝ) (ordered : ∀ i, a i ≤ b i)
    (overlap : ∀ i, b i - a i ≤ 2 * e i) (p q : Fin m) (different : p ≠ q)
    (d : (Fin m → ℝ) → ℝ) (r : ℝ) (good : ∀ v x : Fin m → ℝ, FitsInitial a b e x →
      (∀ i, |v i - x i| ≤ e i) → |d v - ∑ i, x i| ≤ r) :
    (∑ i, (2 * e i - (b i - a i))) + (b p - a p) + (b q - a q) ≤ 2 * r := by
  let v (i : Fin m) : ℝ := if i = q then b i else a i
  have upper (i : Fin m) : |v i - highVec a b e q i| ≤ e i := by
    by_cases hi : i = q
    · simpa only [v, if_pos hi] using (witness_reads a b e ordered overlap q i).2.1
    · simpa only [v, if_neg hi] using (witness_reads a b e ordered overlap q i).1 hi
  have lower (i : Fin m) : |v i - lowVec a b e p i| ≤ e i := by
    by_cases hi : i = q
    · simpa only [v, if_pos hi] using
        (witness_reads a b e ordered overlap p i).2.2.2 (hi ▸ Ne.symm different)
    · simpa only [v, if_neg hi] using (witness_reads a b e ordered overlap p i).2.2.1
  have U := abs_le.mp (good v _ (initial_high a b e ordered overlap q) upper)
  have L := abs_le.mp (good v _ (initial_low a b e ordered overlap p) lower)
  linarith [witness_gap a b e p q]

end NoisyCoordinateRecheck

end CorruptedCoordinateQueries

/-! ## Section 8: Sparse Adversarial Readout Errors & Sequential Mechanism Audits -/

section SparseReadoutErrors

variable {I X : Type*} [NormedAddCommGroup X] [NormedSpace ℝ X]

/-- Ordinary coordinate errors are bounded outside a single unknown set of size at most `k`. -/
def FitsSparse (A : I → X →L[ℝ] ℝ) (ε : I → ℝ) (k : ℕ) (x : X) (y : I → ℝ) : Prop :=
  ∃ S : Finset I, S.card ≤ k ∧ ∀ i ∉ S, |y i - A i x| ≤ ε i

private theorem decoder_of_spread {V W : Type*} (H : V → W → Prop)
    (q : V → ℝ) (r : ℝ) (hs : ∀ x z y, H x y → H z y → q x - q z ≤ 2 * r) :
    ∃ d : W → ℝ, ∀ x y, H x y → |q x - d y| ≤ r := by
  let L (y : W) : Set ℝ := {u | ∃ x, H x y ∧ u = q x - r}
  refine ⟨fun y => sSup (L y), ?_⟩
  intro x y hx
  have hmem : q x - r ∈ L y := ⟨x, hx, rfl⟩
  have hup : ∀ s ∈ L y, s ≤ q x + r := by
    rintro s ⟨z, hz, rfl⟩
    linarith [hs z x y hz hx]
  have hlo := le_csSup (show BddAbove (L y) from ⟨_, hup⟩) hmem
  have hhi := csSup_le (show (L y).Nonempty from ⟨_, hmem⟩) hup
  exact abs_le.mpr ⟨by linarith, by linarith⟩

/-- Two explanations of one observation can jointly lose at most `2k` coordinates. -/
theorem decoder_iff_erasure (A : I → X →L[ℝ] ℝ) (q : X →L[ℝ] ℝ)
    (ε : I → ℝ) (hε : ∀ i, 0 ≤ ε i) (k : ℕ) (r : ℝ) (_hr : 0 ≤ r) :
    (∃ d : (I → ℝ) → ℝ, ∀ x : X, ‖x‖ ≤ 1 → ∀ y : I → ℝ,
      FitsSparse A ε k x y → |q x - d y| ≤ r) ↔
    ∀ x : X, ‖x‖ ≤ 1 → ∀ U : Finset I, U.card ≤ 2 * k →
      (∀ i ∉ U, |A i x| ≤ ε i) → |q x| ≤ r := by
  classical
  constructor
  · rintro ⟨d, hd⟩ x hx U hU hsmall
    obtain ⟨S, hSU, hcard⟩ := Finset.exists_subset_card_eq (s := U) (min_le_right k U.card)
    let T := U \ S
    have hcS : S.card ≤ k := hcard.trans_le (min_le_left ..)
    have hcT : T.card ≤ k := by
      rw [show T.card = U.card - S.card from card_sdiff_of_subset hSU, hcard]
      omega
    let y (i : I) := if i ∈ S then -(A i x) else if i ∈ T then A i x else 0
    have hp : FitsSparse A ε k x y := by
      refine ⟨S, hcS, ?_⟩
      intro i his
      by_cases hit : i ∈ T
      · simpa [y, his, hit] using hε i
      · have hiu : i ∉ U := fun hi => hit (mem_sdiff.mpr ⟨hi, his⟩)
        simpa [y, his, hit] using hsmall i hiu
    have hm : FitsSparse A ε k (-x) y := by
      refine ⟨T, hcT, ?_⟩
      intro i hit
      by_cases his : i ∈ S
      · simpa [y, his] using hε i
      · have hiu : i ∉ U := fun hi => hit (mem_sdiff.mpr ⟨hi, his⟩)
        simpa [y, his, hit] using hsmall i hiu
    have hpos := abs_le.mp (hd x hx y hp)
    have hneg := abs_le.mp (hd (-x) (by simpa using hx) y hm)
    rw [map_neg] at hneg
    exact abs_le.mpr ⟨by linarith, by linarith⟩
  · intro h
    have spread (x z : X) (y : I → ℝ) (hx : ‖x‖ ≤ 1 ∧ FitsSparse A ε k x y)
        (hz : ‖z‖ ≤ 1 ∧ FitsSparse A ε k z y) : q x - q z ≤ 2 * r := by
      obtain ⟨hxn, S, hcS, hs⟩ := hx
      obtain ⟨hzn, T, hcT, ht⟩ := hz
      let w := (1 / 2 : ℝ) • (x - z)
      have hwn : ‖w‖ ≤ 1 := by
        rw [show ‖w‖ = ‖(1 / 2 : ℝ)‖ * ‖x - z‖ from norm_smul ..]
        norm_num
        linarith [norm_sub_le x z]
      have hu : (S ∪ T).card ≤ 2 * k := by
        have hle := card_union_le S T
        omega
      have hw := h w hwn (S ∪ T) hu (by
        intro i hi
        obtain ⟨his, hit⟩ := not_or.mp (fun hm => hi (mem_union.mpr hm))
        have h1 := abs_le.mp (hs i his)
        have h2 := abs_le.mp (ht i hit)
        simp only [w, map_smul, map_sub, smul_eq_mul]
        exact abs_le.mpr ⟨by linarith, by linarith⟩)
      simp only [w, map_smul, map_sub, smul_eq_mul] at hw
      linarith [(abs_le.mp hw).2]
    obtain ⟨d, hd⟩ := decoder_of_spread (fun x y => ‖x‖ ≤ 1 ∧ FitsSparse A ε k x y) q r spread
    exact ⟨d, fun x hx y hy => hd x y ⟨hx, hy⟩⟩

/-- A single unbounded coordinate forces every uniformly bounded linear decoder to vanish. -/
theorem bounded_linear_decoder_eq_zero [Fintype I] (A : I → X →L[ℝ] ℝ) (q : X →L[ℝ] ℝ)
    (ε : I → ℝ) (hε : ∀ i, 0 ≤ ε i) (k : ℕ) (hk : 0 < k) (r : ℝ)
    (g : (I → ℝ) →L[ℝ] ℝ)
    (h : ∀ x : X, ‖x‖ ≤ 1 → ∀ y : I → ℝ, FitsSparse A ε k x y → |q x - g y| ≤ r) :
    g = 0 := by
  classical
  have hb (i : I) (s : ℝ) : |s * g (Pi.single i 1)| ≤ r := by
    have hf : FitsSparse A ε k 0 (s • Pi.single i 1) := by
      refine ⟨{i}, by simpa only [card_singleton] using (show 1 ≤ k by omega), ?_⟩
      intro j hj
      have hji : j ≠ i := by simpa using hj
      simpa [Pi.single_eq_of_ne hji] using hε j
    simpa using h 0 (by simp) _ hf
  have hrow (i : I) : g (Pi.single i 1) = 0 := by
    by_contra hn
    have hh := hb i ((|r| + 1) / g (Pi.single i 1))
    rw [div_mul_cancel₀ _ hn, abs_of_nonneg (by positivity)] at hh
    linarith [le_abs_self r]
  ext y
  have hsum : ∑ i, y i • Pi.single i (1 : ℝ) = y := by
    funext j
    simp [Finset.sum_apply, Pi.single_apply]
  calc
    g y = g (∑ i, y i • Pi.single i 1) := congrArg g hsum.symm
    _ = 0 := by simp [map_sum, hrow]

/-- Exact threshold for any number of repeated readings at positive gain. -/
theorem repeated_reading_threshold (n k : ℕ) (a ε r : ℝ) (ha : 0 < a) (he : 0 ≤ ε)
    (hr : 0 ≤ r) :
    (∃ d : (Fin n → ℝ) → ℝ, ∀ x : ℝ, |x| ≤ 1 → ∀ y : Fin n → ℝ,
      (∃ S : Finset (Fin n), S.card ≤ k ∧ ∀ i ∉ S, |y i - a * x| ≤ ε) → |x - d y| ≤ r) ↔
    (if n ≤ 2 * k then 1 else min 1 (ε / a)) ≤ r := by
  classical
  let A (_ : Fin n) := a • ContinuousLinearMap.id ℝ ℝ
  have eqv := decoder_iff_erasure A (ContinuousLinearMap.id ℝ ℝ) (fun _ => ε) (fun _ => he) k r hr
  simp only [A, FitsSparse, smul_apply, ContinuousLinearMap.id_apply,
    smul_eq_mul, Real.norm_eq_abs] at eqv
  rw [eqv]
  by_cases hn : n ≤ 2 * k
  · rw [if_pos hn]
    constructor
    · intro h
      have h1 := h 1 (by norm_num) univ (by simpa using hn) (by simp)
      simpa using h1
    · exact fun h x hx _ _ _ => hx.trans h
  · rw [if_neg hn]
    constructor
    · intro h
      let t := min 1 (ε / a)
      have ht : 0 ≤ t := le_min zero_le_one (div_nonneg he ha.le)
      have htn : |t| ≤ 1 := by rw [abs_of_nonneg ht]; exact min_le_left ..
      have hate : a * t ≤ ε := by
        rw [mul_comm]
        exact (le_div_iff₀ ha).mp (min_le_right ..)
      have hsmall := h t htn ∅ (by simp) (fun _ _ => by
        rwa [abs_of_nonneg (mul_nonneg ha.le ht)])
      exact (abs_of_nonneg ht ▸ hsmall : t ≤ r)
    · intro h x hx U hu hU
      have hne : ∃ i : Fin n, i ∉ U := by
        by_contra! hall
        have huniv : U = univ := eq_univ_of_forall hall
        rw [huniv, card_univ, Fintype.card_fin] at hu
        omega
      obtain ⟨i, hi⟩ := hne
      have bound := hU i hi
      rw [abs_mul, abs_of_pos ha, mul_comm] at bound
      exact (le_min hx ((le_div_iff₀ ha).mpr bound)).trans h

end SparseReadoutErrors

section SequentialMechanismAudit

/-- Finite-horizon adaptive audit decision tree with actions `A` and observations `O`. -/
def AuditPlan (A O : Type) : ℕ → Type
  | 0 => Bool
  | n + 1 => A × (O → AuditPlan A O n)

variable {A O H X : Type} [Fintype A] [Nonempty A] [Fintype O] [Fintype H]

instance auditPlanNonempty (n : ℕ) : Nonempty (AuditPlan A O n) := by
  induction n with
  | zero => exact ⟨false⟩
  | succ n ih => exact ⟨Classical.choice ‹Nonempty A›, fun _ => Classical.choice ih⟩

noncomputable instance auditPlanFintype (n : ℕ) : Fintype (AuditPlan A O n) := by
  classical
  induction n with
  | zero => exact inferInstanceAs (Fintype Bool)
  | succ n ih =>
    letI := ih
    exact inferInstanceAs (Fintype (A × (O → AuditPlan A O n)))

variable (K : H → X → A → O → ℝ) (next : X → A → O → X)

/-- Detection rate of an adaptive audit plan under mechanism `h` starting from state `x`. -/
noncomputable def auditRate : (n : ℕ) → AuditPlan A O n → X → H → ℝ
  | 0, p, _, _ => if (show Bool from p) = true then 1 else 0
  | n + 1, p, x, h => ∑ o, K h x p.1 o * auditRate n (p.2 o) (next x p.1 o) h

/-- Backward-induction optimal weighted detection value over `n` adaptive rounds. -/
noncomputable def auditValue : ℕ → X → (H → ℝ) → ℝ
  | 0, _, w => max 0 (∑ h, w h)
  | n + 1, x, w => Finset.univ.sup' Finset.univ_nonempty fun a =>
      ∑ o, auditValue n (next x a o) (fun h => w h * K h x a o)

omit [Fintype A] [Nonempty A] in
private theorem expand_score (n : ℕ) (x : X) (w : H → ℝ) (a : A) (g : O → AuditPlan A O n) :
    (∑ h, w h * auditRate K next (n + 1) (a, g) x h) =
    ∑ o, ∑ h, (w h * K h x a o) * auditRate K next n (g o) (next x a o) h := by
  simp only [auditRate, Finset.mul_sum, mul_assoc]
  exact Finset.sum_comm

/-- Backward induction attains the maximum weighted detection score over all finite-horizon
adaptive plans. -/
theorem attained_value (n : ℕ) (x : X) (w : H → ℝ) :
    IsGreatest {v : ℝ | ∃ p : AuditPlan A O n, v = ∑ h, w h * auditRate K next n p x h}
      (auditValue K next n x w) := by
  classical
  induction n generalizing x w with
  | zero =>
    constructor
    · by_cases pos : 0 ≤ ∑ h, w h
      · exact ⟨true, by simp [auditValue, auditRate, max_eq_right pos]⟩
      · exact ⟨false, by simp [auditValue, auditRate, max_eq_left (le_of_not_ge pos)]⟩
    · rintro _ ⟨p, rfl⟩
      change Bool at p
      cases p <;> simp [auditRate, auditValue]
  | succ n ih =>
    let q (a : A) (o : O) := auditValue K next n (next x a o) (fun h => w h * K h x a o)
    obtain ⟨a, _, ha⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty (fun a => ∑ o, q a o)
    constructor
    · choose g hg using fun o => (ih (next x a o) (fun h => w h * K h x a o)).1
      refine ⟨(a, g), ?_⟩
      rw [expand_score]
      exact ha.trans (Finset.sum_congr rfl fun o _ => hg o)
    · rintro _ ⟨⟨b, g⟩, rfl⟩
      rw [expand_score]
      exact le_trans (Finset.sum_le_sum fun o _ =>
        (ih (next x b o) (fun h => w h * K h x b o)).2 ⟨g o, rfl⟩)
        (Finset.le_sup' (fun a => ∑ o, q a o) (Finset.mem_univ b))

/-- One randomized adaptive instrument meets every mechanism's rate box if and
only if every signed payoff satisfies the same finite-horizon backward bound. -/
theorem achievable_iff_backward (n : ℕ) (x : X) (b e : H → ℝ) (he : ∀ h, 0 ≤ e h) :
    (∃ μ : AuditPlan A O n → ℝ, IsProbDist μ ∧
      ∀ h, |b h - ∑ p, μ p * auditRate K next n p x h| ≤ e h) ↔
    ∀ w : H → ℝ, (∑ h, w h * b h) ≤ auditValue K next n x w + ∑ h, |w h| * e h := by
  rw [feasible_iff_all_payoffs (fun p h => auditRate K next n p x h) b e he]
  apply forall_congr'
  intro w
  have best := attained_value K next n x w
  constructor
  · rintro ⟨p, hp⟩
    exact hp.trans (add_le_add (best.2 ⟨p, rfl⟩) le_rfl)
  · intro hw
    obtain ⟨p, hp⟩ := best.1
    exact ⟨p, by rwa [← hp]⟩

end SequentialMechanismAudit

section FixedAuditCoverage

variable {P I : Type*} [Fintype P] [Fintype I] [Nonempty I] [DecidableEq I]

/-- Under any probability distribution over audits inspecting at most `k` items each,
some item is inspected with probability at most `k / |I|`. -/
theorem fixed_coverage (μ : P → ℝ) (hn : ∀ p, 0 ≤ μ p) (hm : ∑ p, μ p = 1)
    (S : P → Finset I) (k : ℕ) (hk : ∀ p, (S p).card ≤ k) :
    ∃ i : I, (∑ p, if i ∈ S p then μ p else 0) * Fintype.card I ≤ k := by
  let cover (i : I) := ∑ p, if i ∈ S p then μ p else 0
  obtain ⟨i, _, least⟩ := Finset.exists_min_image Finset.univ cover Finset.univ_nonempty
  refine ⟨i, ?_⟩
  calc
    cover i * Fintype.card I = ∑ _ : I, cover i := by simp [mul_comm]
    _ ≤ ∑ j, cover j := Finset.sum_le_sum fun j hj => least j hj
    _ = ∑ p, ((S p).card : ℝ) * μ p := incidence_sum_eq_card_weighted_sum S μ
    _ ≤ ∑ p, (k : ℝ) * μ p :=
      Finset.sum_le_sum fun p _ => mul_le_mul_of_nonneg_right (by exact_mod_cast hk p) (hn p)
    _ = k := by rw [← Finset.mul_sum, hm, mul_one]

/-- Some alternative gains at most `k / |I|` in detection probability relative to
its paired null, including every source-index-dependent false-alarm rate. -/
theorem paired_power_budget (μ : P → ℝ) (hn : ∀ p, 0 ≤ μ p) (hm : ∑ p, μ p = 1)
    (S : P → Finset I) (k : ℕ) (hk : ∀ p, (S p).card ≤ k)
    (null alt : I → P → ℝ) (hnull : ∀ i p, 0 ≤ null i p) (halt : ∀ i p, alt i p ≤ 1)
    (coupled : ∀ i p, i ∉ S p → alt i p = null i p) :
    ∃ i : I, ((∑ p, μ p * alt i p) - ∑ p, μ p * null i p) * Fintype.card I ≤ k := by
  obtain ⟨i, budget⟩ := fixed_coverage μ hn hm S k hk
  refine ⟨i, le_trans (mul_le_mul_of_nonneg_right ?_ (by positivity)) budget⟩
  rw [← Finset.sum_sub_distrib]
  refine Finset.sum_le_sum fun p _ => ?_
  by_cases h : i ∈ S p
  · rw [if_pos h, ← mul_sub]
    simpa using mul_le_mul_of_nonneg_left (by linarith [hnull i p, halt i p] : alt i p - null i p ≤ 1) (hn p)
  · simp [h, coupled i p h]

end FixedAuditCoverage

end StandaloneProofs.OptimizationAndLearningTheory.OptimalRecoveryMomentDualityAndCorruptedQueries
