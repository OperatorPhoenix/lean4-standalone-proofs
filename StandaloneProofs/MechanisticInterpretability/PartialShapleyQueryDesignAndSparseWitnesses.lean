import Mathlib

/-!
# Partial-Observation Shapley Query Design, Closure Budgets, Marked Order Filters & Sparse Carathéodory Witnesses

A self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
of optimal coalition query design for pairwise Shapley gaps, intersection-closed intervention families,
monotone order-filter extremal envelopes, and Carathéodory-sparse extreme-point Shapley witnesses:

## Contents

1. **Section 1 — Self-Contained Möbius–Harsanyi, Shapley & Polyhedral Duality Backbone:**
   - Boolean Möbius transform `mobiusSynergy`, inversion (`mobius_harsanyi_inversion`), uniqueness
     (`mobius_harsanyi_unique`), linearity (`mobiusSynergy_linear`), `shapleyValue`, linearity
     (`shapley_linear`), permutation and swap symmetry (`shapley_symmetry_perm`,
     `shapley_symmetry_swap`), contrast expansion (`contrastCoeff`, `shapley_contrast_expansion`),
     single-cell signed-mass support (`signed_mass_support`), Fourier–Motzkin finite affine Farkas
     alternative (`affine_farkas`), and strong polyhedral-error duality (`signed_fiber_dual`,
     `signed_polyhedral_weak_duality`, `signed_polyhedral_error_dual`).
2. **Section 2 — Exact Coalition Query Roster for Pairwise Shapley Gaps:**
   - Single-coalition spike indicator `spike`, exact factorial pairwise Shapley gap weight
     (`point_game_ranking_weight`), missed-row strict sign ambiguity
     (`missed_pivotal_row_ambiguity`), exact `2^(n - 1)` pivotal roster characterization
     (`positive_budget_exact_ranking_roster`, `pairwise_roster_count`), interior-slack
     identifiability (`slack_completion_identifiability`), and adaptive transcript lower bound
     (`adaptive_sign_transcript_must_query`).
3. **Section 3 — Optimal Query Design on Bounded Payoff Boxes:**
   - Box uncertainty `inBox`, midpoint estimator `middle`, exact attained conditional score image
     (`conditional_error_bound`, `conditional_score_image`), adaptive center-transcript lower bound
     (`adaptive_center_radius`), optimal `q`-query nonadaptive roster matching every adaptive
     protocol (`optimal_budget_roster`), threshold-sorting optimality (`threshold_roster_optimal`),
     and exact pairwise Shapley gap instantiation (`gapWeight`, `shapley_gap_eq_score`,
     `gapWeight_formula`, `conditional_pairwise_gap`, `top_pairwise_roster_matches_adaptive`).
4. **Section 4 — Signed Shapley Bounds for Intersection-Closed Intervention Families:**
   - Closure-operator fibers `cell` and class dividend totals `classMass`, equivalence of closed
     coalition observations with closure-class totals (`closure_fiber_mass_iff`), multi-cell shared
     `ℓ¹`-budget support (`shared_budget_support`), and exact closed-form Shapley contrast maximum
     over intersection-closed observation families (`closure_shapley_max`).
5. **Section 5 — Linear Scores of Partially Observed Monotone Games via Marked Order Filters:**
   - Horizontal slab decomposition `slab`, marked upper sets `UpperFilter`/`MarkedFilter`,
     single-slab optimal marked filter (`exists_optimal_slab_filter`), binary monotone game rounding
     (`binary_order_filter_rounding`), threshold Minkowski splitting (`marked_order_splitting`),
     and multi-level non-nested filter-game global optimality (`filterGame`,
     `exists_optimal_filter_game`).
6. **Section 6 — Carathéodory-Sparse Extremal Witnesses:**
   - Support-preserving Carathéodory moment compression (`sparse_moments`), `n + 1`-sparse optimal
     mixtures (`sparse_optimal_mixtures`), `(n + 2)`-sparse joint dividend-and-error extremizers
     (`sparse_signed_polyhedral_extremizer`), `(n + 2)`-sparse correlated-noise Shapley extremizers
     (`sparse_correlated_shapley_extremizer`), and `(n + 1)`-sparse exact-observation Shapley
     extremizers (`sparse_exact_shapley_extremizer`).

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Lloyd S. Shapley**, "A Value for n-Person Games," *Contributions to the Theory of Games*
    Vol. II, Annals of Mathematics Studies 28, pp. 307–317, 1953 (Shapley value and its axioms).
  - **John C. Harsanyi**, "A Simplified Bargaining Model for the n-Person Cooperative Game,"
    *International Economic Review* 4(2):194–220, 1963 (Harsanyi dividends / Boolean Möbius
    inversion on `2^N`).
  - **Constantin Carathéodory**, "Über den Variabilitätsbereich der Koeffizienten von
    Potenzreihen, die gegebene Werte nicht annehmen," *Mathematische Annalen* 64:95–115, 1907
    (convex-hull sparsity in `ℝ^n`).
  - **Michel Grabisch & Marc Roubens**, "An axiomatic approach to the concept of interaction among
    players in cooperative games," *International Journal of Game Theory* 28:547–565, 1999
    (interaction indices and coalition transforms).
  - **Mukund Sundararajan & Amir Najmi**, "The Many Shapley Values for Model Explanation,"
    *ICML 2020* (operational ambiguity of Shapley attributions under partial coalition access).
- **Exact Contribution Beyond Literature:**
  - Characterizes the exact `2^(n - 1)` pivotal coalition roster necessary and sufficient to
    identify or decide the sign of a pairwise Shapley gap under any positive `ℓ¹` Harsanyi-mass
    budget, including adaptive query transcripts (`positive_budget_exact_ranking_roster`,
    `adaptive_sign_transcript_must_query`).
  - Proves nonadaptive threshold-sorted query rosters match the worst-case risk of every
    deterministic adaptive query protocol on box-bounded coalition payoffs
    (`optimal_budget_roster`, `top_pairwise_roster_matches_adaptive`).
  - Establishes exact closed-form extrema for Shapley contrasts over intersection-closed
    intervention families (`closure_shapley_max`), multi-slab optimal marked order filters for
    partially observed monotone games (`exists_optimal_filter_game`), and sharp `n + 1` / `n + 2`
    Carathéodory sparsity bounds for extremal Shapley witnesses
    (`sparse_correlated_shapley_extremizer`, `sparse_exact_shapley_extremizer`).

## Scope & Non-Claims

- All theorems apply to finite player sets `ι` (`[Fintype ι] [DecidableEq ι]`), finite preorders
  `P`, and finite observation rosters `Fin n`.
- Adaptive lower bounds (`adaptive_center_radius`, `adaptive_sign_transcript_must_query`) apply to
  deterministic algorithms whose transcripts depend solely on queried entries (`locality`); they
  do not bound randomized Monte Carlo estimators with bounded failure probability.
- Sparsity bounds (`n + 1` exact / `n + 2` correlated-error) count nonzero Harsanyi dividends and
  error vertices at an extremal completion; they do not claim unique attainment or polynomial-time
  recovery of the sparse witness without an LP solver.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.PartialShapleyQueryDesignAndSparseWitnesses

open Finset
open scoped BigOperators

/-! ## Section 1: Self-Contained Möbius–Harsanyi, Shapley & Polyhedral Duality Backbone -/

section Backbone

section MobiusAndShapley

variable {ι : Type*} [DecidableEq ι]

/-- Harsanyi dividend (Boolean Möbius coefficient) of a set function `f : Finset ι → ℝ`. -/
def mobiusSynergy (f : Finset ι → ℝ) (T : Finset ι) : ℝ :=
  ∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * f U

private lemma sum_powerset_insert_aux {x : ι} {s : Finset ι} (hx : x ∉ s) (g : Finset ι → ℝ) :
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

private lemma sum_powerset_neg_one_pow (A : Finset ι) :
    ∑ V ∈ A.powerset, (-1 : ℝ) ^ V.card = if A = ∅ then 1 else 0 := by
  induction A using Finset.induction_on with
  | empty => simp
  | insert x s hx _ =>
    rw [sum_powerset_insert_aux hx, if_neg (Finset.insert_ne_empty x s)]
    have hneg : ∑ U ∈ s.powerset, (-1 : ℝ) ^ (insert x U).card =
        - ∑ U ∈ s.powerset, (-1 : ℝ) ^ U.card := by
      rw [← Finset.sum_neg_distrib]
      refine Finset.sum_congr rfl fun U hU => ?_
      rw [Finset.card_insert_of_notMem (fun h => hx (Finset.mem_powerset.mp hU h)), pow_succ]; ring
    rw [hneg]; ring

omit [DecidableEq ι] in
theorem mobiusSynergy_linear (α β : ℝ) (f g : Finset ι → ℝ) (T : Finset ι) :
    mobiusSynergy (fun S => α * f S + β * g S) T =
      α * mobiusSynergy f T + β * mobiusSynergy g T := by
  unfold mobiusSynergy
  rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun _ _ => by ring

theorem mobius_harsanyi_inversion (f : Finset ι → ℝ) (S : Finset ι) :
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

theorem mobius_harsanyi_unique (f g : Finset ι → ℝ)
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
        (fun U hU => Finset.mem_powerset.mpr
          (Finset.sdiff_subset_sdiff Subset.rfl (Finset.mem_filter.mp hU).2))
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

/-- Shapley value of player `i`, defined from Harsanyi dividends `Δ_f(T) / |T|`. -/
noncomputable def shapleyValue [Fintype ι] (f : Finset ι → ℝ) (i : ι) : ℝ :=
  ∑ T ∈ (Finset.univ : Finset (Finset ι)).filter (fun T => i ∈ T),
    mobiusSynergy f T / (T.card : ℝ)

theorem shapley_linear [Fintype ι] (α β : ℝ) (f g : Finset ι → ℝ) (i : ι) :
    shapleyValue (fun S => α * f S + β * g S) i =
      α * shapleyValue f i + β * shapleyValue g i := by
  unfold shapleyValue
  rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun T _ => by rw [mobiusSynergy_linear]; ring

omit [DecidableEq ι] in
private lemma mobiusSynergy_map_perm (f : Finset ι → ℝ) (σ : Equiv.Perm ι) (T : Finset ι) :
    mobiusSynergy (fun S => f (S.map σ.toEmbedding)) T = mobiusSynergy f (T.map σ.toEmbedding) := by
  unfold mobiusSynergy; symm
  refine Finset.sum_bij (fun U _ => U.map σ.symm.toEmbedding)
    (fun U hU => Finset.mem_powerset.mpr fun x hx => by
      rcases Finset.mem_map.mp hx with ⟨y, hyU, rfl⟩
      rcases Finset.mem_map.mp (Finset.mem_powerset.mp hU hyU) with ⟨z, hzT, hzy⟩
      simpa [← hzy] using hzT)
    (fun _ _ _ _ hEq => by simpa [Finset.map_map] using congrArg (fun W => W.map σ.toEmbedding) hEq)
    (fun V hV => ⟨V.map σ.toEmbedding,
      Finset.mem_powerset.mpr (Finset.map_subset_map.mpr (Finset.mem_powerset.mp hV)), by ext x; simp⟩)
    (fun U _ => by
      dsimp only
      rw [Finset.card_map, Finset.card_map,
        show (U.map σ.symm.toEmbedding).map σ.toEmbedding = U by ext x; simp])

private lemma shapley_symmetry_perm [Fintype ι] (f : Finset ι → ℝ) (σ : Equiv.Perm ι)
    (hinv : ∀ S : Finset ι, f (S.map σ.toEmbedding) = f S) (i : ι) :
    shapleyValue f (σ i) = shapleyValue f i := by
  unfold shapleyValue
  refine Finset.sum_bij (fun T _ => T.map σ.symm.toEmbedding)
    (fun T hT => Finset.mem_filter.mpr
      ⟨Finset.mem_univ _, Finset.mem_map.mpr ⟨σ i, (Finset.mem_filter.mp hT).2, by simp⟩⟩)
    (fun _ _ _ _ hEq => by simpa [Finset.map_map] using congrArg (fun W => W.map σ.toEmbedding) hEq)
    (fun V hV => ⟨V.map σ.toEmbedding, Finset.mem_filter.mpr ⟨Finset.mem_univ _,
      Finset.mem_map.mpr ⟨i, (Finset.mem_filter.mp hV).2, rfl⟩⟩, by ext x; simp⟩)
    (fun T _ => by
      have hsyn : mobiusSynergy f T = mobiusSynergy f (T.map σ.symm.toEmbedding) := by
        calc mobiusSynergy f T = mobiusSynergy f ((T.map σ.symm.toEmbedding).map σ.toEmbedding) := by
              rw [show (T.map σ.symm.toEmbedding).map σ.toEmbedding = T by ext x; simp]
          _ = mobiusSynergy (fun S => f (S.map σ.toEmbedding)) (T.map σ.symm.toEmbedding) :=
              (mobiusSynergy_map_perm f σ _).symm
          _ = mobiusSynergy f (T.map σ.symm.toEmbedding) := by
              rw [show (fun S => f (S.map σ.toEmbedding)) = f from funext hinv]
      rw [hsyn, Finset.card_map])

private lemma map_swap_of_mem_notMem (S : Finset ι) {a b : ι} (ha : a ∈ S) (hb : b ∉ S) :
    S.map (Equiv.swap a b).toEmbedding = insert b (S.erase a) := by
  ext x; simp only [Finset.mem_map, Equiv.toEmbedding_apply, Finset.mem_insert, Finset.mem_erase]
  constructor
  · rintro ⟨y, hy, rfl⟩
    by_cases hya : y = a
    · exact Or.inl (by subst hya; simp)
    · have hyb : y ≠ b := fun h => hb (h ▸ hy)
      exact Or.inr ⟨by rw [Equiv.swap_apply_of_ne_of_ne hya hyb]; exact hya,
        by rw [Equiv.swap_apply_of_ne_of_ne hya hyb]; exact hy⟩
  · rintro (rfl | ⟨hxa, hxS⟩)
    · exact ⟨a, ha, by simp⟩
    · exact ⟨x, hxS, Equiv.swap_apply_of_ne_of_ne hxa (fun h => hb (h ▸ hxS))⟩

theorem shapley_symmetry_swap [Fintype ι] (f : Finset ι → ℝ) (i j : ι)
    (hsym : ∀ S : Finset ι, i ∉ S → j ∉ S → f (insert i S) = f (insert j S)) :
    shapleyValue f i = shapleyValue f j := by
  have hinv : ∀ S : Finset ι, f (S.map (Equiv.swap i j).toEmbedding) = f S := fun S => by
    by_cases hi : i ∈ S <;> by_cases hj : j ∈ S
    · congr 1; ext x; simp only [Finset.mem_map, Equiv.toEmbedding_apply]
      refine ⟨fun ⟨y, hy, hEq⟩ => ?_, fun hx => ⟨Equiv.swap i j x, ?_, by simp⟩⟩
      · subst hEq; by_cases hyi : y = i
        · subst hyi; simpa using hj
        · by_cases hyj : y = j
          · subst hyj; simpa using hi
          · simpa [Equiv.swap_apply_of_ne_of_ne hyi hyj] using hy
      · by_cases hxi : x = i
        · subst hxi; simpa using hj
        · by_cases hxj : x = j
          · subst hxj; simpa using hi
          · simpa [Equiv.swap_apply_of_ne_of_ne hxi hxj] using hx
    · rw [map_swap_of_mem_notMem S hi hj,
        ← hsym (S.erase i) (Finset.notMem_erase i S) (fun h => hj (Finset.mem_of_mem_erase h)),
        Finset.insert_erase hi]
    · rw [show Equiv.swap i j = Equiv.swap j i from Equiv.swap_comm i j,
        map_swap_of_mem_notMem S hj hi,
        hsym (S.erase j) (fun h => hi (Finset.mem_of_mem_erase h)) (Finset.notMem_erase j S),
        Finset.insert_erase hj]
    · congr 1; ext x; simp only [Finset.mem_map, Equiv.toEmbedding_apply]
      refine ⟨fun ⟨y, hy, hEq⟩ => by
          subst hEq
          have hyi : y ≠ i := fun h => hi (h ▸ hy)
          have hyj : y ≠ j := fun h => hj (h ▸ hy)
          simpa [Equiv.swap_apply_of_ne_of_ne hyi hyj] using hy,
        fun hx => ⟨x, hx, Equiv.swap_apply_of_ne_of_ne (fun h => hi (h ▸ hx)) (fun h => hj (h ▸ hx))⟩⟩
  simpa using (shapley_symmetry_perm f (Equiv.swap i j) hinv i).symm

/-- Coefficient of a coalition's Harsanyi dividend in a linear Shapley contrast `∑_i a_i φ_i(f)`. -/
noncomputable def contrastCoeff (a : ι → ℝ) (T : Finset ι) : ℝ :=
  (∑ i ∈ T, a i) / (T.card : ℝ)

theorem shapley_contrast_expansion [Fintype ι] (a : ι → ℝ) (f : Finset ι → ℝ) :
    ∑ i, a i * shapleyValue f i = ∑ T, contrastCoeff a T * mobiusSynergy f T := by
  classical
  simp only [shapleyValue, Finset.sum_filter, Finset.mul_sum, mul_ite, mul_zero]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun T _ => ?_
  rw [← Finset.sum_filter, show Finset.univ.filter (fun i => i ∈ T) = T by ext i; simp]
  unfold contrastCoeff
  rw [← Finset.sum_mul]; ring

end MobiusAndShapley

section PolyhedralDualityBackbone

/-- Sharp support function for signed masses on a finite set with fixed sum `m` and `ℓ¹` budget `B`. -/
theorem signed_mass_support {T : Type*} (s : Finset T) (c : T → ℝ) (l u : T)
    (hlm : l ∈ s) (hum : u ∈ s)
    (hl : ∀ t ∈ s, c l ≤ c t) (hu : ∀ t ∈ s, c t ≤ c u)
    (m B : ℝ) (hm : |m| ≤ B) :
    IsGreatest {v : ℝ | ∃ d : T → ℝ, (∑ t ∈ s, d t) = m ∧
      (∑ t ∈ s, |d t|) ≤ B ∧ v = ∑ t ∈ s, c t * d t}
      ((m * (c u + c l) + B * (c u - c l)) / 2) := by
  classical
  let p := (B + m) / 2
  let n := (B - m) / 2
  have hab := abs_le.mp hm
  have hp : 0 ≤ p := by dsimp [p]; linarith
  have hn : 0 ≤ n := by dsimp [n]; linarith
  let d := fun t : T => (if t = u then p else 0) - (if t = l then n else 0)
  constructor
  · refine ⟨d, ?_, ?_, ?_⟩
    · simp [d, Finset.sum_sub_distrib, hum, hlm, p, n]; ring
    · have hbound (t : T) : |d t| ≤ (if t = u then p else 0) + (if t = l then n else 0) := by
        have hp' : 0 ≤ (if t = u then p else 0) := by split <;> positivity
        have hn' : 0 ≤ (if t = l then n else 0) := by split <;> positivity
        simpa only [d, abs_of_nonneg hp', abs_of_nonneg hn'] using
          (abs_sub (if t = u then p else 0) (if t = l then n else 0))
      calc
        _ ≤ _ := Finset.sum_le_sum fun t _ => hbound t
        _ = B := by simp [Finset.sum_add_distrib, hum, hlm, p, n]; ring
    · simp [d, mul_sub, mul_ite, Finset.sum_sub_distrib, hum, hlm, p, n]; ring
  · rintro v ⟨e, hsum, hmass, rfl⟩
    let mid := (c u + c l) / 2
    let rad := (c u - c l) / 2
    have hr : 0 ≤ rad := by dsimp [rad]; linarith [hu l hlm]
    have hterm (t : T) (ht : t ∈ s) :
        c t * e t ≤ mid * e t + rad * |e t| := by
      have hc : |c t - mid| ≤ rad := by
        apply abs_le.mpr; dsimp [mid, rad]; constructor <;> linarith [hl t ht, hu t ht]
      have hb : (c t - mid) * e t ≤ rad * |e t| := calc
        _ ≤ |(c t - mid) * e t| := le_abs_self _
        _ ≤ _ := by rw [abs_mul]; exact mul_le_mul_of_nonneg_right hc (abs_nonneg _)
      linarith
    calc
      _ ≤ _ := Finset.sum_le_sum fun t ht => hterm t ht
      _ = mid * m + rad * ∑ t ∈ s, |e t| := by
        rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum, hsum]
      _ ≤ mid * m + rad * B := by gcongr
      _ = _ := by dsimp [mid, rad]; ring

private lemma pair_sum_farkas {I J : Type*} [Fintype I] [Fintype J]
    (p : J → ℝ) (h : J → I → ℝ) (v : I → ℝ) :
    ∑ i, (∑ j, p j * h j i) * v i = ∑ j, p j * ∑ i, h j i * v i := by
  simp_rw [sum_mul, Finset.mul_sum, mul_assoc]; rw [sum_comm]

private lemma exists_split_farkas {I : Type*} [Fintype I] (a r : I → ℝ)
    (zero : ∀ i, a i = 0 → 0 ≤ r i)
    (pair : ∀ i j, a i < 0 → 0 < a j → r i / a i ≤ r j / a j) :
    ∃ t : ℝ, ∀ i, a i * t ≤ r i := by
  classical
  let L : Finset I := univ.filter (fun i => a i < 0)
  let P : Finset I := univ.filter (fun i => 0 < a i)
  by_cases hL : L.Nonempty
  · obtain ⟨l, hl, hmax⟩ := exists_max_image L (fun i => r i / a i) hL
    refine ⟨r l / a l, fun i => ?_⟩
    rcases lt_trichotomy (a i) 0 with hi | hi | hi
    · rw [mul_comm]; exact (div_le_iff_of_neg hi).1 (hmax i (mem_filter.mpr ⟨mem_univ _, hi⟩))
    · simpa [hi] using zero i hi
    · rw [mul_comm]; exact (le_div_iff₀ hi).1 (pair l i (mem_filter.mp hl).2 hi)
  · by_cases hP : P.Nonempty
    · obtain ⟨p, _, hmin⟩ := exists_min_image P (fun i => r i / a i) hP
      refine ⟨r p / a p, fun i => ?_⟩
      rcases lt_trichotomy (a i) 0 with hi | hi | hi
      · exact (hL ⟨i, mem_filter.mpr ⟨mem_univ _, hi⟩⟩).elim
      · simpa [hi] using zero i hi
      · rw [mul_comm]; exact (le_div_iff₀ hi).1 (hmin i (mem_filter.mpr ⟨mem_univ _, hi⟩))
    · refine ⟨0, fun i => ?_⟩
      rcases lt_trichotomy (a i) 0 with hi | hi | hi
      · exact (hL ⟨i, mem_filter.mpr ⟨mem_univ _, hi⟩⟩).elim
      · simpa using zero i hi
      · exact (hP ⟨i, mem_filter.mpr ⟨mem_univ _, hi⟩⟩).elim

private def impulse {I : Type*} [DecidableEq I] (k : I) (s : ℝ) (i : I) : ℝ :=
  if i = k then s else 0

private lemma impulse_sum {I : Type*} [Fintype I] [DecidableEq I]
    (k : I) (s : ℝ) (v : I → ℝ) : ∑ i, impulse k s i * v i = s * v k := by
  simp [impulse, ite_mul]

/-- Constructive Fourier–Motzkin proof of Farkas' finite affine alternative. -/
private theorem affine_farkas {I : Type*} [Fintype I] (n : ℕ) (A : I → Fin n → ℝ) (b : I → ℝ) :
    (∃ x : Fin n → ℝ, ∀ i, (∑ j, A i j * x j) ≤ b i) ↔
      ∀ p : I → ℝ, (∀ i, 0 ≤ p i) → (∀ j, (∑ i, p i * A i j) = 0) →
        0 ≤ ∑ i, p i * b i := by
  classical
  constructor
  · rintro ⟨x, hx⟩ p hp hz
    have bound := sum_le_sum (s := univ) fun i _ => mul_le_mul_of_nonneg_left (hx i) (hp i)
    have hzero : (∑ i, p i * ∑ j, A i j * x j) = 0 := by
      simp_rw [Finset.mul_sum, ← mul_assoc]; rw [Finset.sum_comm]
      simp_rw [← Finset.sum_mul, hz, zero_mul, sum_const_zero]
    linarith
  · intro valid
    induction n generalizing I with
    | zero =>
      refine ⟨fun _ => 0, fun i => ?_⟩
      have hb := valid (impulse i 1) (fun j => by unfold impulse; split <;> norm_num)
        (fun j => Fin.elim0 j)
      simpa [impulse_sum] using hb
    | succ n ih =>
      let a := fun i => A i 0
      let Z := {i : I // a i = 0}
      let L := {i : I // a i < 0}
      let P := {i : I // 0 < a i}
      let J := Z ⊕ (L × P)
      let h : J → I → ℝ := Sum.elim
        (fun i : Z => impulse i.val 1)
        (fun z : L × P => fun i => impulse z.1.val (a z.2.val) i +
          impulse z.2.val (-a z.1.val) i)
      have hnon (r : J) (i : I) : 0 ≤ h r i := by
        cases r with
        | inl z => change 0 ≤ impulse _ _ _; unfold impulse; split <;> norm_num
        | inr z =>
          change 0 ≤ impulse _ _ _ + impulse _ _ _
          have hl := z.1.property; have hu := z.2.property
          unfold impulse; split <;> split <;> linarith
      have hz (r : J) : (∑ i, h r i * a i) = 0 := by
        cases r with
        | inl z => change (∑ i, impulse z.val 1 i * a i) = 0; rw [impulse_sum, one_mul, z.property]
        | inr z =>
          change (∑ i, (impulse _ _ i + impulse _ _ i) * a i) = 0
          simp_rw [add_mul, sum_add_distrib, impulse_sum]; ring
      let A' := fun (r : J) (j : Fin n) => ∑ i, h r i * A i j.succ
      let b' := fun (r : J) => ∑ i, h r i * b i
      have valid' (w : J → ℝ) (hw : ∀ r, 0 ≤ w r) (hw0 : ∀ j, (∑ r, w r * A' r j) = 0) :
          0 ≤ ∑ r, w r * b' r := by
        let p := fun i => ∑ r, w r * h r i
        have hp i : 0 ≤ p i := sum_nonneg fun r _ => mul_nonneg (hw r) (hnon r i)
        have hp0 (j : Fin (n + 1)) : (∑ i, p i * A i j) = 0 := by
          refine Fin.cases ?_ (fun k => ?_) j
          · change (∑ i, (∑ r, w r * h r i) * a i) = 0
            simp_rw [pair_sum_farkas, hz, mul_zero, sum_const_zero]
          · rw [show (∑ i, p i * A i k.succ) = ∑ r, w r * A' r k from pair_sum_farkas w h _]
            exact hw0 k
        simpa only [p, b', pair_sum_farkas] using valid p hp hp0
      obtain ⟨x, hx⟩ := ih A' b' valid'
      let residual := fun i => b i - ∑ j, A i j.succ * x j
      have hr (r : J) : 0 ≤ ∑ i, h r i * residual i := by
        have expand : (∑ i, h r i * ∑ j, A i j.succ * x j) = ∑ j, A' r j * x j := by
          simp_rw [Finset.mul_sum, ← mul_assoc]; rw [Finset.sum_comm]; simp [A', sum_mul]
        simp only [residual, mul_sub, sum_sub_distrib, expand]
        exact sub_nonneg.mpr (hx r)
      obtain ⟨t, ht⟩ := exists_split_farkas a residual (fun i hi => by
        have hh := hr (Sum.inl (⟨i, hi⟩ : Z))
        change 0 ≤ ∑ k, impulse i 1 k * residual k at hh
        simpa [impulse_sum] using hh) (fun l u hl hu => by
        have hh := hr (Sum.inr ((⟨l, hl⟩ : L), (⟨u, hu⟩ : P)))
        change 0 ≤ ∑ k, (impulse l (a u) k + impulse u (-a l) k) * residual k at hh
        simp_rw [add_mul, sum_add_distrib, impulse_sum] at hh
        apply (le_div_iff₀ hu).2; rw [div_mul_eq_mul_div]
        apply (div_le_iff_of_neg hl).2; linarith)
      refine ⟨Fin.cons t x, fun i => ?_⟩
      rw [Fin.sum_univ_succ]; simp only [Fin.cons_zero, Fin.cons_succ]
      have := ht i; dsimp [a, residual] at this; linarith

private lemma transpose_dual {T J : Type*} [Fintype T] [Fintype J]
    (A : T → J → ℝ) (w : J → ℝ) (d : T → ℝ) :
    (∑ t, (∑ j, A t j * w j) * d t) = ∑ j, (∑ t, A t j * d t) * w j := by
  simp_rw [sum_mul]; rw [sum_comm]
  exact sum_congr rfl fun _ _ => sum_congr rfl fun _ _ => by ring

private lemma signed_fiber_weak_duality {T J : Type*} [Fintype T] [Fintype J]
    (A : T → J → ℝ) (y : J → ℝ) (c d : T → ℝ) (B : ℝ)
    (hd : (∑ t, |d t|) ≤ B) (hy : ∀ j, (∑ t, A t j * d t) = y j)
    (w : J → ℝ) (r : ℝ) (hr : 0 ≤ r) (hw : ∀ t, |c t - ∑ j, A t j * w j| ≤ r) :
    (∑ t, c t * d t) ≤ (∑ j, y j * w j) + B * r := by
  have ht (t : T) : c t * d t ≤ (∑ j, A t j * w j) * d t + |d t| * r := by
    have h : (c t - ∑ j, A t j * w j) * d t ≤ r * |d t| := calc
      _ ≤ |(c t - ∑ j, A t j * w j) * d t| := le_abs_self _
      _ ≤ _ := by rw [abs_mul]; exact mul_le_mul_of_nonneg_right (hw t) (abs_nonneg _)
    linarith [mul_comm (|d t|) r]
  calc
    _ ≤ _ := sum_le_sum (s := univ) fun t _ => ht t
    _ = (∑ j, y j * w j) + (∑ t, |d t|) * r := by
      rw [sum_add_distrib, transpose_dual A w d, ← sum_mul]; simp_rw [hy]
    _ ≤ _ := by gcongr

private lemma largest_signed_fiber {T J : Type*} [Fintype T] [Fintype J]
    (A : T → J → ℝ) (y : J → ℝ) (c : T → ℝ) (B : ℝ)
    (h : ∃ d : T → ℝ, (∑ t, |d t|) ≤ B ∧ ∀ j, (∑ t, A t j * d t) = y j) :
    ∃ d : T → ℝ, (∑ t, |d t|) ≤ B ∧ (∀ j, (∑ t, A t j * d t) = y j) ∧
      ∀ e : T → ℝ, (∑ t, |e t|) ≤ B → (∀ j, (∑ t, A t j * e t) = y j) →
        (∑ t, c t * e t) ≤ ∑ t, c t * d t := by
  classical
  let K := {d : T → ℝ | (∑ t, |d t|) ≤ B ∧ ∀ j, (∑ t, A t j * d t) = y j}
  have hc : IsClosed K := by
    change IsClosed ({d : T → ℝ | (∑ t, |d t|) ≤ B} ∩ {d | ∀ j, (∑ t, A t j * d t) = y j})
    apply IsClosed.inter
    · apply isClosed_le _ continuous_const; fun_prop
    · rw [Set.setOf_forall]
      exact isClosed_iInter fun j => isClosed_eq (by fun_prop) continuous_const
  have hsub : K ⊆ Set.Icc (fun _ : T => -B) (fun _ => B) := fun d hd => by
    have hb t : |d t| ≤ B := le_trans
      (single_le_sum (f := fun t => |d t|) (fun t _ => abs_nonneg _) (mem_univ t)) hd.1
    exact ⟨fun t => (abs_le.mp (hb t)).1, fun t => (abs_le.mp (hb t)).2⟩
  have hcomp : IsCompact K := isCompact_Icc.of_isClosed_subset hc hsub
  obtain ⟨d, hd, hmax⟩ := hcomp.exists_isMaxOn (show K.Nonempty from h)
    (f := fun e : T → ℝ => ∑ t, c t * e t) (by fun_prop)
  exact ⟨d, hd.1, hd.2, fun e he hy => hmax (show e ∈ K from ⟨he, hy⟩)⟩

private lemma optimal_dual_signed_fiber {T : Type*} [Fintype T] (n : ℕ)
    (A : T → Fin n → ℝ) (y : Fin n → ℝ) (c : T → ℝ) (B U : ℝ)
    (hmax : ∀ d : T → ℝ, (∑ t, |d t|) ≤ B → (∀ j, (∑ t, A t j * d t) = y j) →
      (∑ t, c t * d t) ≤ U) :
    ∃ (w : Fin n → ℝ) (r : ℝ), 0 ≤ r ∧ (∀ t, |c t - ∑ j, A t j * w j| ≤ r) ∧
      (∑ j, y j * w j) + B * r ≤ U := by
  classical
  let Rows := (T ⊕ T) ⊕ Bool
  let rows : Rows → Fin (n + 1) → ℝ := Sum.elim
    (Sum.elim (fun t => Fin.cons (-1) (fun j => -A t j)) (fun t => Fin.cons (-1) (A t)))
    (fun b => if b then Fin.cons B y else Fin.cons (-1) (fun _ => 0))
  let rhs : Rows → ℝ := Sum.elim (Sum.elim (fun t => -c t) c) (fun b => if b then U else 0)
  have valid (v : Rows → ℝ) (hv : ∀ i, 0 ≤ v i) (hz : ∀ j, (∑ i, v i * rows i j) = 0) :
      0 ≤ ∑ i, v i * rhs i := by
    let p := fun t => v (Sum.inl (Sum.inl t))
    let q := fun t => v (Sum.inl (Sum.inr t))
    let k := v (Sum.inr true)
    let s := v (Sum.inr false)
    have hp t : 0 ≤ p t := hv _
    have hq t : 0 ≤ q t := hv _
    have hs : 0 ≤ s := hv _
    have hk : 0 ≤ k := hv _
    have balance := hz 0
    change (∑ i : (T ⊕ T) ⊕ Bool, v i * rows i 0) = 0 at balance
    simp only [Fintype.sum_sum_type, Fintype.sum_bool, rows, Sum.elim_inl, Sum.elim_inr,
      Fin.cons_zero, if_true, if_false, Bool.false_eq_true, mul_neg_one] at balance
    change (∑ t, -p t) + (∑ t, -q t) + (k * B + -s) = 0 at balance
    simp only [sum_neg_distrib] at balance
    have coord (j : Fin n) : (∑ t, A t j * (p t - q t)) = k * y j := by
      have h := hz j.succ
      change (∑ i : (T ⊕ T) ⊕ Bool, v i * rows i j.succ) = 0 at h
      simp only [Fintype.sum_sum_type, Fintype.sum_bool, rows, Sum.elim_inl, Sum.elim_inr,
        Fin.cons_succ, if_true, if_false, Bool.false_eq_true, mul_neg, mul_zero, add_zero,
        sum_neg_distrib] at h
      change -(∑ t, p t * A t j) + (∑ t, q t * A t j) + k * y j = 0 at h
      simp_rw [mul_sub, mul_comm (A _ _) _, sum_sub_distrib]; linarith
    have absbound : (∑ t, |p t - q t|) ≤ (∑ t, p t) + ∑ t, q t := by
      rw [← sum_add_distrib]
      exact sum_le_sum fun t _ => by
        simpa [abs_of_nonneg (hp t), abs_of_nonneg (hq t)] using abs_sub (p t) (q t)
    change 0 ≤ ∑ i : (T ⊕ T) ⊕ Bool, v i * rhs i
    simp only [Fintype.sum_sum_type, Fintype.sum_bool, rhs, Sum.elim_inl, Sum.elim_inr,
      if_true, if_false, Bool.false_eq_true, mul_zero, add_zero, mul_neg, sum_neg_distrib]
    change 0 ≤ -(∑ t, p t * c t) + (∑ t, q t * c t) + k * U
    by_cases hk0 : k = 0
    · have hpsum : (∑ t, p t) = 0 := by
        rw [hk0, zero_mul] at balance
        linarith [sum_nonneg (s := univ) fun t _ => hp t, sum_nonneg (s := univ) fun t _ => hq t]
      have hqsum : (∑ t, q t) = 0 := by
        rw [hk0, zero_mul] at balance
        linarith [sum_nonneg (s := univ) fun t _ => hq t]
      have pzero t : p t = 0 :=
        le_antisymm (hpsum ▸ single_le_sum (fun t _ => hp t) (mem_univ t)) (hp t)
      have qzero t : q t = 0 :=
        le_antisymm (hqsum ▸ single_le_sum (fun t _ => hq t) (mem_univ t)) (hq t)
      simp [pzero, qzero, hk0]
    · have hkpos := lt_of_le_of_ne hk (Ne.symm hk0)
      let d := fun t => (p t - q t) / k
      have hd : (∑ t, |d t|) ≤ B := by
        simp only [d, abs_div, abs_of_pos hkpos, ← sum_div]
        apply (div_le_iff₀ hkpos).2; linarith [mul_comm B k]
      have hy (j : Fin n) : (∑ t, A t j * d t) = y j := by
        simp only [d, ← mul_div_assoc, ← sum_div, coord, mul_div_cancel_left₀ _ hk0]
      have h := hmax d hd hy
      simp only [d, ← mul_div_assoc, ← sum_div] at h
      have h := (div_le_iff₀ hkpos).1 h
      simp_rw [mul_sub, mul_comm (c _) _, sum_sub_distrib] at h
      linarith [mul_comm U k]
  obtain ⟨x, hx⟩ := (affine_farkas (n + 1) rows rhs).mpr valid
  let w := fun j : Fin n => x j.succ
  have hneg (t : T) := hx (Sum.inl (Sum.inl t))
  have hpos (t : T) := hx (Sum.inl (Sum.inr t))
  have hslack := hx (Sum.inr false)
  have hcost := hx (Sum.inr true)
  simp [rows, rhs, Fin.sum_univ_succ] at hslack hcost
  refine ⟨w, x 0, by linarith, fun t => ?_, ?_⟩
  · specialize hneg t; specialize hpos t
    simp [rows, rhs, Fin.sum_univ_succ, neg_mul, sum_neg_distrib] at hneg hpos
    dsimp [w]; exact abs_le.mpr ⟨by linarith, by linarith⟩
  · dsimp [w]; linarith

private theorem signed_fiber_dual {T : Type*} [Fintype T] (n : ℕ) (A : T → Fin n → ℝ)
    (y : Fin n → ℝ) (c : T → ℝ) (B : ℝ)
    (h : ∃ d : T → ℝ, (∑ t, |d t|) ≤ B ∧ ∀ j, (∑ t, A t j * d t) = y j) :
    ∃ (d : T → ℝ) (w : Fin n → ℝ) (r : ℝ), (∑ t, |d t|) ≤ B ∧
      (∀ j, (∑ t, A t j * d t) = y j) ∧ 0 ≤ r ∧ (∀ t, |c t - ∑ j, A t j * w j| ≤ r) ∧
      (∑ t, c t * d t) = (∑ j, y j * w j) + B * r := by
  obtain ⟨d, hd, hy, hmax⟩ := largest_signed_fiber A y c B h
  obtain ⟨w, r, hr, hw, hbest⟩ := optimal_dual_signed_fiber n A y c B _ hmax
  exact ⟨d, w, r, hd, hy, hr, hw,
    le_antisymm (signed_fiber_weak_duality A y c d B hd hy w r hr hw) hbest⟩

private theorem finite_joint_mixture_dual {K : Type*} [Fintype K] (n : ℕ)
    (V : K → Fin n → ℝ) (c : K → ℝ) (y : Fin n → ℝ)
    (h : ∃ p : K → ℝ, (∀ k, 0 ≤ p k) ∧ (∑ k, p k) = 1 ∧ ∀ j, (∑ k, V k j * p k) = y j) :
    ∃ (p : K → ℝ) (w : Fin n → ℝ) (s : ℝ), (∀ k, 0 ≤ p k) ∧ (∑ k, p k) = 1 ∧
      (∀ j, (∑ k, V k j * p k) = y j) ∧ (∀ k, c k ≤ (∑ j, V k j * w j) + s) ∧
      (∑ k, c k * p k) = (∑ j, y j * w j) + s := by
  classical
  let A : K → Fin (n + 1) → ℝ := fun k => Fin.cons (1 : ℝ) (V k)
  let b : Fin (n + 1) → ℝ := Fin.cons (1 : ℝ) y
  obtain ⟨q, hq, hqt, hqy⟩ := h
  have good : ∃ d : K → ℝ, (∑ k, |d k|) ≤ 1 ∧ ∀ j, (∑ k, A k j * d k) = b j := by
    refine ⟨q, by simp [abs_of_nonneg (hq _), hqt], fun j => ?_⟩
    refine Fin.cases ?_ (fun j => ?_) j
    · simpa [A, b] using hqt
    · simpa [A, b] using hqy j
  obtain ⟨p, w, r, hp, hy, hr, hw, hobj⟩ := signed_fiber_dual (n + 1) A b c 1 good
  have ht : (∑ k, p k) = 1 := by simpa [A, b] using hy 0
  have hsign k : 0 ≤ p k := by
    have hle i : 0 ≤ |p i| - p i := sub_nonneg.mpr (le_abs_self _)
    have hterm := single_le_sum (f := fun i => |p i| - p i) (fun i _ => hle i) (mem_univ k)
    rw [sum_sub_distrib, ht] at hterm
    linarith [abs_nonneg (p k)]
  refine ⟨p, fun j => w j.succ, w 0 + r, hsign, ht, fun j => ?_, fun k => ?_, ?_⟩
  · simpa [A, b] using hy j.succ
  · have hh := (abs_le.mp (hw k)).2
    simp [A, Fin.sum_univ_succ] at hh; linarith
  · simp [b, Fin.sum_univ_succ] at hobj; linarith

private theorem finite_mass_dual {K : Type*} [Fintype K] (n : ℕ)
    (V : K → Fin n → ℝ) (c : K → ℝ) (y : Fin n → ℝ) (M : ℝ) (hM : 0 < M)
    (h : ∃ p : K → ℝ, (∀ k, 0 ≤ p k) ∧ (∑ k, p k) = M ∧ ∀ j, (∑ k, V k j * p k) = y j) :
    ∃ (p : K → ℝ) (w : Fin n → ℝ) (s : ℝ), (∀ k, 0 ≤ p k) ∧ (∑ k, p k) = M ∧
      (∀ j, (∑ k, V k j * p k) = y j) ∧ (∀ k, c k ≤ (∑ j, V k j * w j) + s) ∧
      (∑ k, c k * p k) = (∑ j, y j * w j) + M * s := by
  obtain ⟨q, hq, ht, hy⟩ := h
  have good : ∃ p : K → ℝ, (∀ k, 0 ≤ p k) ∧ (∑ k, p k) = 1 ∧
      ∀ j, (∑ k, V k j * p k) = y j / M := by
    refine ⟨fun k => q k / M, fun k => div_nonneg (hq k) hM.le, ?_, fun j => ?_⟩
    · simp [← sum_div, ht, hM.ne']
    · simp only [← mul_div_assoc, ← sum_div, hy]
  obtain ⟨p, w, s, hp, hpt, hpy, hb, ho⟩ := finite_joint_mixture_dual n V c (fun j => y j / M) good
  refine ⟨fun k => p k * M, w, s, fun k => mul_nonneg (hp k) hM.le, ?_, fun j => ?_, hb, ?_⟩
  · rw [← sum_mul, hpt, one_mul]
  · simp only [← mul_assoc, ← sum_mul, hpy, div_mul_cancel₀ _ hM.ne']
  · simp only [← mul_assoc, ← sum_mul, ho, add_mul]
    rw [sum_mul]; congr 1
    · exact sum_congr rfl fun j _ => by field_simp
    · ring

private theorem signed_polyhedral_weak_duality {T K J : Type*} [Fintype T] [Fintype K] [Fintype J]
    (A : T → J → ℝ) (y : J → ℝ) (E : K → J → ℝ) (c d : T → ℝ) (B : ℝ) (p : K → ℝ)
    (hd : (∑ t, |d t|) ≤ B) (hp : ∀ k, 0 ≤ p k) (ht : (∑ k, p k) = 1)
    (hy : ∀ j, (∑ t, A t j * d t) + ∑ k, E k j * p k = y j) (w : J → ℝ) (r s : ℝ)
    (hr : 0 ≤ r) (hw : ∀ t, |c t - ∑ j, A t j * w j| ≤ r)
    (hs : ∀ k, -(∑ j, E k j * w j) ≤ s) :
    (∑ t, c t * d t) ≤ (∑ j, y j * w j) + B * r + s := by
  have hb := signed_fiber_weak_duality A _ c d B hd (fun _ => rfl) w r hr hw
  have hcost := sum_le_sum (s := univ) fun k _ => mul_le_mul_of_nonneg_right (hs k) (hp k)
  simp_rw [neg_mul, sum_neg_distrib, transpose_dual E w p, ← mul_sum, ht, mul_one] at hcost
  have htotal : (∑ j, (∑ t, A t j * d t) * w j) +
      (∑ j, (∑ k, E k j * p k) * w j) = ∑ j, y j * w j := by
    rw [← sum_add_distrib]
    exact sum_congr rfl fun j _ => by rw [← add_mul, hy]
  linarith

private theorem signed_polyhedral_error_dual {T K : Type*} [Fintype T] [Fintype K] (n : ℕ)
    (A : T → Fin n → ℝ) (y : Fin n → ℝ) (E : K → Fin n → ℝ) (c : T → ℝ) (B : ℝ)
    (h : ∃ (d : T → ℝ) (p : K → ℝ), (∑ t, |d t|) ≤ B ∧ (∀ k, 0 ≤ p k) ∧
      (∑ k, p k) = 1 ∧ ∀ j, (∑ t, A t j * d t) + ∑ k, E k j * p k = y j) :
    ∃ (d : T → ℝ) (p : K → ℝ) (w : Fin n → ℝ) (r s : ℝ), (∑ t, |d t|) ≤ B ∧
      (∀ k, 0 ≤ p k) ∧ (∑ k, p k) = 1 ∧
      (∀ j, (∑ t, A t j * d t) + ∑ k, E k j * p k = y j) ∧ 0 ≤ r ∧
      (∀ t, |c t - ∑ j, A t j * w j| ≤ r) ∧ (∀ k, -(∑ j, E k j * w j) ≤ s) ∧
      (∑ t, c t * d t) = (∑ j, y j * w j) + B * r + s := by
  classical
  let I := (T ⊕ T) ⊕ (K ⊕ Unit)
  let F : I → Fin (n + 1) → ℝ := Sum.elim
    (Sum.elim (fun t => Fin.cons 0 (A t)) (fun t => Fin.cons 0 (fun j => -A t j)))
    (Sum.elim (fun k => Fin.cons 1 (E k)) (fun _ => fun _ => 0))
  let C : I → ℝ := Sum.elim (Sum.elim c (fun t => -c t)) (fun _ => 0)
  let b : Fin (n + 1) → ℝ := Fin.cons 1 y
  let pos := fun t : T => (Sum.inl (Sum.inl t) : I)
  let neg := fun t : T => (Sum.inl (Sum.inr t) : I)
  let err := fun k : K => (Sum.inr (Sum.inl k) : I)
  let slack := (Sum.inr (Sum.inr ()) : I)
  have mass (z : I → ℝ) : (∑ i, z i) = (∑ t, z (pos t)) + (∑ t, z (neg t)) +
      ((∑ k, z (err k)) + z slack) := by
    change (∑ i : (T ⊕ T) ⊕ (K ⊕ Unit), z i) = _
    simp [Fintype.sum_sum_type, pos, neg, err, slack]
  have normrow (z : I → ℝ) : (∑ i, F i 0 * z i) = ∑ k, z (err k) := by
    change (∑ i : (T ⊕ T) ⊕ (K ⊕ Unit), F i 0 * z i) = _
    simp [Fintype.sum_sum_type, F, err]
  have datarow (z : I → ℝ) (j : Fin n) : (∑ i, F i j.succ * z i) =
      (∑ t, A t j * (z (pos t) - z (neg t))) + ∑ k, E k j * z (err k) := by
    change (∑ i : (T ⊕ T) ⊕ (K ⊕ Unit), F i j.succ * z i) = _
    simp [Fintype.sum_sum_type, F, pos, neg, err, mul_add, sum_add_distrib, neg_mul, sub_eq_add_neg]
  obtain ⟨d, p, hd, hp, ht, hy⟩ := h
  have hB : 0 ≤ B := (sum_nonneg fun t _ => abs_nonneg (d t)).trans hd
  let plus := fun t => (|d t| + d t) / 2
  let minus := fun t => (|d t| - d t) / 2
  have hplus t : 0 ≤ plus t := by dsimp [plus]; linarith [neg_le_abs (d t)]
  have hminus t : 0 ≤ minus t := by dsimp [minus]; linarith [le_abs_self (d t)]
  have hdiff t : plus t - minus t = d t := by dsimp [plus, minus]; ring
  have hsum t : plus t + minus t = |d t| := by dsimp [plus, minus]; ring
  let z : I → ℝ := Sum.elim (Sum.elim plus minus) (Sum.elim p (fun _ => B - ∑ t, |d t|))
  have good : ∃ z : I → ℝ, (∀ i, 0 ≤ z i) ∧ (∑ i, z i) = B + 1 ∧
      ∀ j, (∑ i, F i j * z i) = b j := by
    refine ⟨z, ?_, ?_, fun j => ?_⟩
    · rintro ((t | t) | (k | u))
      · exact hplus t
      · exact hminus t
      · exact hp k
      · exact sub_nonneg.mpr hd
    · rw [mass]
      change (∑ t, plus t) + (∑ t, minus t) + ((∑ k, p k) + (B - ∑ t, |d t|)) = B + 1
      rw [← sum_add_distrib, ht]; simp_rw [hsum]; ring
    · refine Fin.cases ?_ (fun j => ?_) j
      · rw [normrow]; exact ht
      · rw [datarow]
        change (∑ t, A t j * (plus t - minus t)) + ∑ k, E k j * p k = y j
        simpa only [hdiff] using hy j
  obtain ⟨e, v, r, he, het, hey, hc, ho⟩ := finite_mass_dual (n + 1) F C b (B + 1) (by linarith) good
  let x := fun t => e (pos t) - e (neg t)
  let u := fun k => e (err k)
  let w := fun j : Fin n => v j.succ
  have hu : (∑ k, u k) = 1 := by simpa only [normrow, b, Fin.cons_zero, u] using hey 0
  have ha : (∑ t, |x t|) ≤ B := by
    have hterm t : |x t| ≤ e (pos t) + e (neg t) := by
      simpa only [x, abs_of_nonneg (he _)] using abs_sub (e (pos t)) (e (neg t))
    have hh := sum_le_sum (s := univ) fun t _ => hterm t
    rw [sum_add_distrib] at hh; rw [mass] at het
    change (∑ k, e (err k)) = 1 at hu
    linarith [he slack]
  have hr : 0 ≤ r := by simpa [C, F, slack, Fin.sum_univ_succ] using hc slack
  refine ⟨x, u, w, r, v 0 + r, ha, fun k => he _, hu, fun j => ?_, hr, fun t => ?_, fun k => ?_, ?_⟩
  · simpa only [datarow, b, Fin.cons_succ, x, u] using hey j.succ
  · have hpos := hc (pos t); have hneg := hc (neg t)
    simp [pos, neg, C, F, Fin.sum_univ_succ, neg_mul, sum_neg_distrib] at hpos hneg
    dsimp [w]; exact abs_le.mpr ⟨by linarith, by linarith⟩
  · have hh := hc (err k)
    simp [err, C, F, Fin.sum_univ_succ] at hh; dsimp [w]; linarith
  · change (∑ i : (T ⊕ T) ⊕ (K ⊕ Unit), C i * e i) = _ at ho
    simp [Fintype.sum_sum_type, C, b, Fin.sum_univ_succ, neg_mul, sum_neg_distrib] at ho
    simp [x, pos, neg, w, mul_sub, sum_sub_distrib]; linarith

end PolyhedralDualityBackbone

end Backbone

/-! ## Section 2: Exact Coalition Query Roster for Pairwise Shapley Gaps -/

section PairwiseShapleyQueryRoster

variable {ι : Type*} [DecidableEq ι]

private theorem split_power (a : ι) (C : Finset ι) (ha : a ∉ C) (f : Finset ι → ℝ) :
    ∑ R ∈ (insert a C).powerset, f R = (∑ R ∈ C.powerset, f R) + ∑ R ∈ C.powerset, f (insert a R) := by
  rw [powerset_insert, sum_union, sum_image]
  · intro U hU V hV hEq
    have hu : a ∉ U := fun h => ha (mem_powerset.mp hU h)
    have hv : a ∉ V := fun h => ha (mem_powerset.mp hV h)
    simpa [erase_insert hu, erase_insert hv] using congrArg (·.erase a) hEq
  · refine disjoint_left.mpr fun R hR hin => ?_
    obtain ⟨Q, _, rfl⟩ := mem_image.mp hin
    exact ha (mem_powerset.mp hR (mem_insert_self ..))

private theorem bernstein_weight (C : Finset ι) (k : ℕ) :
    (∑ R ∈ C.powerset, (-1 : ℝ) ^ R.card / ((k + 1 + R.card : ℕ) : ℝ)) =
      (k.factorial : ℝ) * (C.card.factorial : ℝ) / ((k + C.card + 1).factorial : ℝ) := by
  induction C using Finset.induction_on generalizing k with
  | empty =>
    simp [Nat.factorial_succ]
    field_simp
  | insert a C ha ih =>
    rw [split_power a C ha]
    have hs : (∑ R ∈ C.powerset, (-1 : ℝ) ^ (insert a R).card / ((k + 1 + (insert a R).card : ℕ) : ℝ)) =
        -(∑ R ∈ C.powerset, (-1 : ℝ) ^ R.card / ((k + 1 + 1 + R.card : ℕ) : ℝ)) := by
      rw [← sum_neg_distrib]
      refine sum_congr rfl fun R hR => ?_
      rw [card_insert_of_notMem (fun h => ha (mem_powerset.mp hR h)), pow_succ]
      push_cast
      ring
    rw [hs, ih k, ih (k + 1), card_insert_of_notMem ha]
    have heq : k + 1 + C.card + 1 = k + C.card + 1 + 1 := by omega
    have heq' : k + (C.card + 1) + 1 = k + C.card + 1 + 1 := by omega
    rw [heq, heq', Nat.factorial_succ (k + C.card + 1), Nat.factorial_succ k, Nat.factorial_succ C.card]
    push_cast
    field_simp
    ring

private theorem sum_interval {M : Type*} [AddCommMonoid M] (U C : Finset ι)
    (hUC : U ⊆ C) (f : Finset ι → M) :
    (∑ T ∈ C.powerset.filter (fun T => U ⊆ T), f T) =
      ∑ R ∈ (C \ U).powerset, f (R ∪ U) := by
  refine sum_bij (fun T _ => T \ U) (fun T hT => mem_powerset.mpr
    (sdiff_subset_sdiff (mem_powerset.mp (mem_filter.mp hT).1) Subset.rfl)) ?_ ?_ ?_
  · intro T hT V hV heq
    rw [← sdiff_union_of_subset (mem_filter.mp hT).2, heq, sdiff_union_of_subset (mem_filter.mp hV).2]
  · intro R hR
    refine ⟨R ∪ U, mem_filter.mpr ⟨mem_powerset.mpr (union_subset ((mem_powerset.mp hR).trans sdiff_subset) hUC),
      subset_union_right⟩, union_sdiff_cancel_right (disjoint_of_subset_left (mem_powerset.mp hR) sdiff_disjoint)⟩
  · intro T hT
    rw [sdiff_union_of_subset (mem_filter.mp hT).2]

/-- Single-coalition point-mass indicator game. -/
def spike (U T : Finset ι) : ℝ := if T = U then 1 else 0

private theorem spike_dividend (U T : Finset ι) :
    mobiusSynergy (spike U) T = if U ⊆ T then (-1 : ℝ) ^ (T.card - U.card) else 0 := by
  simp [mobiusSynergy, spike, mul_ite, Finset.sum_ite_eq']

variable [Fintype ι]

/-- Exact factorial Shapley gap weight induced by a single pivotal coalition `U` containing `i`
and excluding `j`. -/
theorem point_game_ranking_weight (i j : ι) (U : Finset ι) (hi : i ∈ U) (hj : j ∉ U) :
    shapleyValue (spike U) i - shapleyValue (spike U) j =
      ((U.card - 1).factorial : ℝ) * ((Fintype.card ι - U.card - 1).factorial : ℝ) /
        ((Fintype.card ι - 1).factorial : ℝ) := by
  classical
  let C := (univ : Finset ι).erase j
  have hUC : U ⊆ C := fun x hx => mem_erase.mpr ⟨fun hh => hj (hh ▸ hx), mem_univ _⟩
  let v := fun T : Finset ι => (-1 : ℝ) ^ (T.card - U.card) / (T.card : ℝ)
  have hrewrite : shapleyValue (spike U) i - shapleyValue (spike U) j =
      ∑ T ∈ C.powerset.filter (fun T => U ⊆ T), v T := by
    rw [show (C.powerset.filter (fun T => U ⊆ T)) = univ.filter (fun T : Finset ι => U ⊆ T ∧ j ∉ T) by
      ext T
      simp only [mem_filter, mem_powerset, mem_univ, true_and]
      constructor
      · exact fun h => ⟨h.2, fun hj => (mem_erase.mp (h.1 hj)).1 rfl⟩
      · exact fun h => ⟨fun x hx => mem_erase.mpr ⟨fun e => h.2 (e ▸ hx), mem_univ _⟩, h.1⟩]
    simp only [shapleyValue, sum_filter, ← sum_sub_distrib]
    apply sum_congr rfl
    intro T _
    by_cases hu : U ⊆ T
    · have hit := hu hi
      by_cases hjt : j ∈ T <;> simp [spike_dividend, hu, hit, hjt, v]
    · simp [spike_dividend, hu, v]
  rw [hrewrite, sum_interval U C hUC]
  have hU : 1 ≤ U.card := card_pos.mpr ⟨i, hi⟩
  have hC : C.card = Fintype.card ι - 1 := by simp [C]
  have hle := card_le_card hUC
  have hN : 0 < Fintype.card ι := Fintype.card_pos_iff.mpr ⟨i⟩
  have hc : (C \ U).card = Fintype.card ι - U.card - 1 := by rw [card_sdiff_of_subset hUC]; omega
  have hsum : (∑ R ∈ (C \ U).powerset, v (R ∪ U)) =
      ∑ R ∈ (C \ U).powerset, (-1 : ℝ) ^ R.card / ((U.card - 1 + 1 + R.card : ℕ) : ℝ) := by
    apply sum_congr rfl
    intro R hR
    have hdis : Disjoint R U := disjoint_of_subset_left (mem_powerset.mp hR) sdiff_disjoint
    simp only [v, card_union_of_disjoint hdis, Nat.add_sub_cancel]
    congr 2
    omega
  rw [hsum, bernstein_weight, hc]
  rw [show U.card - 1 + (Fintype.card ι - U.card - 1) + 1 = Fintype.card ι - 1 by omega]

omit [DecidableEq ι] [Fintype ι] in
private theorem scale_dividend (a : ℝ) (f : Finset ι → ℝ) (T : Finset ι) :
    mobiusSynergy (fun S => a * f S) T = a * mobiusSynergy f T := by
  simpa using mobiusSynergy_linear a 0 f f T

private theorem scale_shapley (a : ℝ) (f : Finset ι → ℝ) (i : ι) :
    shapleyValue (fun S => a * f S) i = a * shapleyValue f i := by
  simpa using shapley_linear a 0 f f i

private theorem positive_spike (i j : ι) (U : Finset ι) (hi : i ∈ U) (hj : j ∉ U)
    (D : Finset (Finset ι)) (miss : U ∉ D) (B : ℝ) (hB : 0 < B) :
    ∃ f : Finset ι → ℝ, (∀ T ∈ D, f T = 0) ∧ (∑ T, |mobiusSynergy f T|) ≤ B ∧
      0 < shapleyValue f i - shapleyValue f j := by
  let m := ∑ T, |mobiusSynergy (spike U) T|
  let a := B / (m + 1)
  have hm : 0 ≤ m := sum_nonneg fun _ _ => abs_nonneg _
  have ha : 0 < a := div_pos hB (by linarith)
  have hab : a * (m + 1) = B := div_mul_cancel₀ B (by linarith)
  refine ⟨fun T => a * spike U T, fun T hT => ?_, ?_, ?_⟩
  · have hne : T ≠ U := fun he => miss (he ▸ hT)
    simp [spike, hne]
  · simp only [scale_dividend, abs_mul, abs_of_pos ha, ← mul_sum]
    change a * m ≤ B
    linarith
  · rw [scale_shapley, scale_shapley, ← mul_sub, point_game_ranking_weight i j U hi hj]
    positivity

/-- One missed separating coalition produces two opposite strict rankings on the zero transcript,
at any strictly positive Harsanyi-mass budget. -/
theorem missed_pivotal_row_ambiguity (i j : ι) (D : Finset (Finset ι)) (U : Finset ι)
    (hx : (i ∈ U ∧ j ∉ U) ∨ (j ∈ U ∧ i ∉ U)) (miss : U ∉ D) (B : ℝ) (hB : 0 < B) :
    ∃ f g : Finset ι → ℝ, (∀ T ∈ D, f T = 0 ∧ g T = 0) ∧
      (∑ T, |mobiusSynergy f T|) ≤ B ∧ (∑ T, |mobiusSynergy g T|) ≤ B ∧
      0 < shapleyValue f i - shapleyValue f j ∧ shapleyValue g i - shapleyValue g j < 0 := by
  have other (f : Finset ι → ℝ) : (∑ T, |mobiusSynergy (fun T => (-1 : ℝ) * f T) T|) =
      ∑ T, |mobiusSynergy f T| := by simp only [scale_dividend, abs_mul, abs_neg, abs_one, one_mul]
  rcases hx with ⟨hi, hj⟩ | ⟨hj, hi⟩
  · obtain ⟨f, hd, hb, hpos⟩ := positive_spike i j U hi hj D miss B hB
    refine ⟨f, fun T => (-1 : ℝ) * f T, fun T hT => ⟨hd T hT, by simp [hd T hT]⟩, hb, (other f).le.trans hb, hpos, ?_⟩
    rw [scale_shapley (-1) f i, scale_shapley (-1) f j]; linarith
  · obtain ⟨g, hd, hb, hpos⟩ := positive_spike j i U hj hi D miss B hB
    refine ⟨fun T => (-1 : ℝ) * g T, g, fun T hT => ⟨by simp [hd T hT], hd T hT⟩, (other g).le.trans hb, hb, ?_, by linarith⟩
    rw [scale_shapley (-1) g i, scale_shapley (-1) g j]; linarith

/-- Under any positive `ℓ¹` Harsanyi-mass budget, an observation roster `D` determines the pairwise
Shapley gap `φ_i - φ_j` iff `D` contains every coalition separating `i` and `j`. -/
theorem positive_budget_exact_ranking_roster (i j : ι) (hij : i ≠ j) (D : Finset (Finset ι))
    (B : ℝ) (hB : 0 < B) :
    (∀ f g : Finset ι → ℝ, (∑ T, |mobiusSynergy f T|) ≤ B → (∑ T, |mobiusSynergy g T|) ≤ B →
      (∀ T ∈ D, f T = g T) → shapleyValue f i - shapleyValue f j = shapleyValue g i - shapleyValue g j) ↔
      ∀ S : Finset ι, ((i ∈ S ∧ j ∉ S) ∨ (j ∈ S ∧ i ∉ S)) → S ∈ D := by
  constructor
  · intro hr U hx
    by_contra miss
    obtain ⟨f, g, hd, hf, hg, hp, hn⟩ := missed_pivotal_row_ambiguity i j D U hx miss B hB
    have hh := hr f g hf hg (fun T hT => (hd T hT).1.trans (hd T hT).2.symm)
    linarith
  · intro all f g _ _ hobs
    have heq := shapley_symmetry_swap (fun T => (1 : ℝ) * f T + (-1 : ℝ) * g T) i j (fun R hi hj => by
      have h1 := hobs (insert i R) (all _ (Or.inl ⟨mem_insert_self .., by simpa [hij.symm] using hj⟩))
      have h2 := hobs (insert j R) (all _ (Or.inr ⟨mem_insert_self .., by simpa [hij] using hi⟩))
      simp [h1, h2])
    rw [shapley_linear 1 (-1) f g i, shapley_linear 1 (-1) f g j] at heq
    linarith

private theorem one_side_count (i j : ι) (hij : i ≠ j) :
    (univ.filter (fun S : Finset ι => i ∈ S ∧ j ∉ S)).card = 2 ^ (Fintype.card ι - 2) := by
  classical
  let C := (univ : Finset ι).erase j
  have hC : C.card = Fintype.card ι - 1 := by simp [C]
  have hsub : {i} ⊆ C := singleton_subset_iff.mpr (mem_erase.mpr ⟨hij, mem_univ _⟩)
  have heq : C.powerset.filter (fun S => {i} ⊆ S) = univ.filter (fun S : Finset ι => i ∈ S ∧ j ∉ S) := by
    ext S
    simp only [mem_filter, mem_powerset, mem_univ, true_and, singleton_subset_iff]
    exact ⟨fun h => ⟨h.2, fun hj => (mem_erase.mp (h.1 hj)).1 rfl⟩,
      fun h => ⟨fun x hx => mem_erase.mpr ⟨fun e => h.2 (e ▸ hx), mem_univ _⟩, h.1⟩⟩
  have hh := sum_interval {i} C hsub (fun _ => (1 : ℕ))
  simp only [sum_const, nsmul_eq_mul, mul_one, heq, card_powerset, card_sdiff_of_subset hsub,
    card_singleton, hC] at hh
  exact hh.trans (by congr 1)

/-- Exactly `2^(|ι| - 1)` coalitions separate two distinct players `i ≠ j`. -/
theorem pairwise_roster_count (i j : ι) (hij : i ≠ j) :
    (univ.filter (fun S : Finset ι => (i ∈ S ∧ j ∉ S) ∨ (j ∈ S ∧ i ∉ S))).card =
      2 ^ (Fintype.card ι - 1) := by
  classical
  let P := univ.filter (fun S : Finset ι => i ∈ S ∧ j ∉ S)
  let Q := univ.filter (fun S : Finset ι => j ∈ S ∧ i ∉ S)
  have hu : (univ.filter (fun S : Finset ι => (i ∈ S ∧ j ∉ S) ∨ (j ∈ S ∧ i ∉ S))) = P ∪ Q := by
    ext; simp [P, Q]
  have hd : Disjoint P Q := disjoint_left.mpr fun T hP hQ => (mem_filter.mp hP).2.2 (mem_filter.mp hQ).2.1
  have hN : 2 ≤ Fintype.card ι := by
    have hh := card_le_card (subset_univ ({i, j} : Finset ι))
    simpa [hij] using hh
  rw [hu, card_union_of_disjoint hd, show P.card = _ from one_side_count i j hij,
    show Q.card = _ from one_side_count j i hij.symm,
    show Fintype.card ι - 1 = (Fintype.card ι - 2) + 1 by omega, pow_succ]
  omega

/-- At any strictly interior completion `∑ |Δ_f| < B`, the same full pivotal roster is necessary
and sufficient for exact identification on the observation fiber of `f`. -/
theorem slack_completion_identifiability (i j : ι) (hij : i ≠ j) (D : Finset (Finset ι))
    (B : ℝ) (f : Finset ι → ℝ) (hslack : (∑ T, |mobiusSynergy f T|) < B) :
    (∀ g : Finset ι → ℝ, (∑ T, |mobiusSynergy g T|) ≤ B → (∀ T ∈ D, g T = f T) →
      shapleyValue g i - shapleyValue g j = shapleyValue f i - shapleyValue f j) ↔
      ∀ T : Finset ι, ((i ∈ T ∧ j ∉ T) ∨ (j ∈ T ∧ i ∉ T)) → T ∈ D := by
  have hB := (sum_nonneg (s := univ) fun T _ => abs_nonneg (mobiusSynergy f T)).trans_lt hslack
  constructor
  · intro unique U hx
    by_contra miss
    obtain ⟨u, _, hz, hu, _, hpos, _⟩ := missed_pivotal_row_ambiguity i j D U hx miss
      (B - ∑ T, |mobiusSynergy f T|) (sub_pos.mpr hslack)
    let g := fun T => f T + u T
    have dg T : mobiusSynergy g T = mobiusSynergy f T + mobiusSynergy u T := by
      simpa [g] using mobiusSynergy_linear 1 1 f u T
    have bg : (∑ T, |mobiusSynergy g T|) ≤ B := by
      have hh := sum_le_sum (s := univ) fun T _ => abs_add_le (mobiusSynergy f T) (mobiusSynergy u T)
      rw [sum_add_distrib] at hh
      simp only [dg]; linarith
    have hg := unique g bg (fun T hT => by simp [g, (hz T hT).1])
    have add (k : ι) : shapleyValue g k = shapleyValue f k + shapleyValue u k := by
      simpa [g] using shapley_linear 1 1 f u k
    rw [add i, add j] at hg
    linarith
  · intro complete g hg hd
    exact (positive_budget_exact_ranking_roster i j hij D B hB).mpr complete g f hg hslack.le hd

/-- The all-zero run of any deterministic sign-deciding protocol whose transcript depends only on
queried rows must query all `2^(|ι| - 1)` pivotal coalitions. -/
theorem adaptive_sign_transcript_must_query {τ : Type*} (i j : ι) (hij : i ≠ j)
    (B : ℝ) (hB : 0 < B) (run : (Finset ι → ℝ) → τ) (read : τ → Finset (Finset ι))
    (decideSign : τ → Bool) (locality : ∀ f g, (∀ T ∈ read (run f), g T = f T) → run g = run f)
    (correct : ∀ f : Finset ι → ℝ, (∑ T, |mobiusSynergy f T|) ≤ B →
      (decideSign (run f) = true ↔ shapleyValue f j < shapleyValue f i)) :
    2 ^ (Fintype.card ι - 1) ≤ (read (run (fun _ => (0 : ℝ)))).card := by
  classical
  let zero := fun _ : Finset ι => (0 : ℝ)
  rw [← pairwise_roster_count i j hij]
  apply card_le_card
  intro U hU
  by_contra miss
  obtain ⟨f, g, hd, hf, hg, hp, hn⟩ := missed_pivotal_row_ambiguity i j (read (run zero)) U
    (mem_filter.mp hU).2 miss B hB
  have hfr := locality zero f (fun T hT => (hd T hT).1)
  have hgr := locality zero g (fun T hT => (hd T hT).2)
  have hp' := (correct f hf).mpr (by linarith)
  rw [hfr, ← hgr] at hp'
  have := (correct g hg).mp hp'
  linarith

end PairwiseShapleyQueryRoster

/-! ## Section 3: Optimal Query Design on Bounded Payoff Boxes -/

section BoundedShapleyQueryDesign

variable {κ : Type*} [Fintype κ] [DecidableEq κ]

/-- Coordinatewise box constraint `|f k - c k| ≤ r k`. -/
def inBox (c r f : κ → ℝ) : Prop := ∀ k, |f k - c k| ≤ r k

/-- Linear functional `∑_k a k * f k`. -/
noncomputable def score (a f : κ → ℝ) : ℝ := ∑ k, a k * f k

/-- Midpoint estimator plugging in observed values `y` on `D` and box centers `c` outside `D`. -/
noncomputable def middle (a c y : κ → ℝ) (D : Finset κ) : ℝ :=
  ∑ k, a k * (if k ∈ D then y k else c k)

/-- Unqueried exposure radius `∑_{k ∉ D} |a k| * r k`. -/
noncomputable def radius (a r : κ → ℝ) (D : Finset κ) : ℝ :=
  ∑ k, if k ∈ D then 0 else |a k| * r k

private noncomputable def corner (a c r y : κ → ℝ) (D : Finset κ) (s : ℝ) (k : κ) : ℝ :=
  if k ∈ D then y k else c k + s * (if 0 ≤ a k then r k else -r k)

omit [Fintype κ] in
private theorem corner_fits (a c r y : κ → ℝ) (D : Finset κ) (hr : ∀ k, 0 ≤ r k)
    (hy : ∀ k ∈ D, |y k - c k| ≤ r k) (s : ℝ) (hs : |s| ≤ 1) :
    inBox c r (corner a c r y D s) := by
  intro k
  by_cases hk : k ∈ D
  · simpa [corner, hk] using hy k hk
  · have bound := mul_le_mul_of_nonneg_right hs (hr k)
    by_cases ha : 0 ≤ a k <;> simpa [corner, hk, ha, abs_mul, abs_of_nonneg (hr k)] using bound

private theorem corner_score (a c r y : κ → ℝ) (D : Finset κ) (s : ℝ) :
    score a (corner a c r y D s) = middle a c y D + s * radius a r D := by
  unfold score middle radius
  rw [mul_sum, ← sum_add_distrib]
  apply sum_congr rfl
  intro k _
  by_cases hk : k ∈ D
  · simp [corner, hk]
  · by_cases ha : 0 ≤ a k
    · simp [corner, hk, ha, abs_of_nonneg ha]; ring
    · simp [corner, hk, ha, abs_of_neg (lt_of_not_ge ha)]; ring

/-- Conditional error bound for the midpoint estimator on any box completion agreeing with `y` on `D`. -/
theorem conditional_error_bound (a c r y f : κ → ℝ) (D : Finset κ) (hf : inBox c r f)
    (hD : ∀ k ∈ D, f k = y k) : |score a f - middle a c y D| ≤ radius a r D := by
  unfold score middle radius
  rw [← sum_sub_distrib]
  refine (abs_sum_le_sum_abs _ _).trans (sum_le_sum fun k _ => ?_)
  by_cases hk : k ∈ D
  · simp [hk, hD k hk]
  · simpa [hk, ← mul_sub, abs_mul] using mul_le_mul_of_nonneg_left (hf k) (abs_nonneg (a k))

/-- Every value in the closed interval `[middle - radius, middle + radius]` is attained by a box completion. -/
theorem conditional_score_image (a c r y : κ → ℝ) (D : Finset κ) (hr : ∀ k, 0 ≤ r k)
    (hy : ∀ k ∈ D, |y k - c k| ≤ r k) (z : ℝ) :
    (∃ f, inBox c r f ∧ (∀ k ∈ D, f k = y k) ∧ score a f = z) ↔
      |z - middle a c y D| ≤ radius a r D := by
  constructor
  · rintro ⟨f, hf, hd, rfl⟩
    exact conditional_error_bound a c r y f D hf hd
  · intro hz
    by_cases hpos : 0 < radius a r D
    · let s := (z - middle a c y D) / radius a r D
      have hs : |s| ≤ 1 := by
        simpa [s, abs_div, abs_of_pos hpos] using (div_le_one hpos).mpr hz
      refine ⟨corner a c r y D s, corner_fits a c r y D hr hy s hs, ?_, ?_⟩
      · intro k hk; simp [corner, hk]
      · rw [corner_score, show s * radius a r D = z - middle a c y D from div_mul_cancel₀ _ hpos.ne']
        ring
    · have heq : z = middle a c y D := sub_eq_zero.mp (abs_nonpos_iff.mp (hz.trans (le_of_not_gt hpos)))
      refine ⟨corner a c r y D 0, corner_fits a c r y D hr hy 0 (by norm_num), ?_, ?_⟩
      · intro k hk; simp [corner, hk]
      · simp [corner_score, heq]

/-- Two opposite extremal corners replay the entire center transcript, forcing any deterministic
adaptive estimator's worst-case error `B` to be at least the unqueried radius at `c`. -/
theorem adaptive_center_radius {τ : Type*} (a c r : κ → ℝ) (hr : ∀ k, 0 ≤ r k)
    (run : (κ → ℝ) → τ) (read : τ → Finset κ) (d : τ → ℝ) (B : ℝ)
    (locality : ∀ f g, (∀ k ∈ read (run f), g k = f k) → run g = run f)
    (good : ∀ f, inBox c r f → |d (run f) - score a f| ≤ B) :
    radius a r (read (run c)) ≤ B := by
  let D := read (run c)
  have hc : ∀ k ∈ D, |c k - c k| ≤ r k := fun k _ => by simpa using hr k
  have bound (s : ℝ) (hs : |s| ≤ 1) :
      |d (run c) - (middle a c c D + s * radius a r D)| ≤ B := by
    let f := corner a c r c D s
    have hf := corner_fits a c r c D hr hc s hs
    have heq : run f = run c := locality c f (fun k hk => by simp [f, corner, D, hk])
    have h := good f hf
    rw [heq, show score a f = _ from corner_score a c r c D s] at h
    exact h
  have hp := abs_le.mp (bound 1 (by norm_num))
  have hm := abs_le.mp (bound (-1) (by norm_num))
  change radius a r D ≤ B
  linarith

/-- An optimal static roster of size `≤ q` exists and its midpoint decoder matches every
deterministic adaptive protocol of query budget `≤ q`. -/
theorem optimal_budget_roster {τ : Type*} (a c r : κ → ℝ) (hr : ∀ k, 0 ≤ r k) (q : ℕ) :
    ∃ D : Finset κ, D.card ≤ q ∧
      (∀ f, inBox c r f → |middle a c f D - score a f| ≤ radius a r D) ∧
      (∀ (run : (κ → ℝ) → τ) (read : τ → Finset κ) (d : τ → ℝ) (B : ℝ),
        (∀ f g, (∀ k ∈ read (run f), g k = f k) → run g = run f) →
        (read (run c)).card ≤ q →
        (∀ f, inBox c r f → |d (run f) - score a f| ≤ B) → radius a r D ≤ B) := by
  classical
  let eligible := (univ : Finset (Finset κ)).filter (fun D => D.card ≤ q)
  have hem : (∅ : Finset κ) ∈ eligible := by simp [eligible]
  obtain ⟨D, hD, hmin⟩ := eligible.exists_min_image (radius a r) ⟨_, hem⟩
  refine ⟨D, (mem_filter.mp hD).2, ?_, ?_⟩
  · intro f hf
    rw [abs_sub_comm]
    exact conditional_error_bound a c r f f D hf fun _ _ => rfl
  · intro run read d B hl hc hg
    exact (hmin _ (by simp [eligible, hc])).trans (adaptive_center_radius a c r hr run read d B hl hg)

private theorem captured_add_remaining (a r : κ → ℝ) (D : Finset κ) :
    (∑ k ∈ D, |a k| * r k) + radius a r D = ∑ k, |a k| * r k := by
  classical
  have hd : (∑ k ∈ D, |a k| * r k) = ∑ k, if k ∈ D then |a k| * r k else 0 := by
    rw [← sum_filter]
    simp
  rw [hd, radius, ← sum_add_distrib]
  apply sum_congr rfl
  intro k _
  by_cases hk : k ∈ D <;> simp [hk]

/-- Querying any `q` largest exposures `|a k| * r k` minimizes the remaining radius over all
rosters of size at most `|D|`. -/
theorem threshold_roster_optimal (a r : κ → ℝ) (D E : Finset κ) (t : ℝ) (ht : 0 ≤ t)
    (inside : ∀ k ∈ D, t ≤ |a k| * r k) (outside : ∀ k ∉ D, |a k| * r k ≤ t)
    (afford : E.card ≤ D.card) : radius a r D ≤ radius a r E := by
  classical
  let w := fun k => |a k| * r k
  have hcard : (E \ D).card ≤ (D \ E).card := by
    rw [card_sdiff, card_sdiff, inter_comm D E]
    omega
  have hd : (∑ k ∈ D \ E, t) ≤ ∑ k ∈ D \ E, w k :=
    sum_le_sum fun k hk => inside k (mem_sdiff.mp hk).1
  have he : (∑ k ∈ E \ D, w k) ≤ ∑ k ∈ E \ D, t :=
    sum_le_sum fun k hk => outside k (mem_sdiff.mp hk).2
  have hsize : (∑ k ∈ E \ D, t) ≤ ∑ k ∈ D \ E, t := by
    simp only [sum_const, nsmul_eq_mul]
    exact mul_le_mul_of_nonneg_right (by exact_mod_cast hcard) ht
  have hdiff := he.trans (hsize.trans hd)
  have splitSum (S T : Finset κ) :
      (∑ k ∈ S \ T, w k) + (∑ k ∈ S ∩ T, w k) = ∑ k ∈ S, w k := by
    rw [← sum_union (disjoint_sdiff_inter S T), sdiff_union_inter]
  have hs1 := splitSum D E
  have hs2 := splitSum E D
  rw [inter_comm E D] at hs2
  have hc1 := captured_add_remaining a r D
  have hc2 := captured_add_remaining a r E
  change (∑ k ∈ D, w k) + _ = _ at hc1
  change (∑ k ∈ E, w k) + _ = _ at hc2
  linarith

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- Linear coefficient of coalition `U` in the pairwise Shapley gap `φ_i(f) - φ_j(f)`. -/
noncomputable def gapWeight (i j : ι) (U : Finset ι) : ℝ :=
  shapleyValue (spike U) i - shapleyValue (spike U) j

private theorem basis_sum (f : Finset ι → ℝ) (i : ι) (D : Finset (Finset ι)) :
    shapleyValue (fun T => ∑ U ∈ D, f U * spike U T) i =
      ∑ U ∈ D, f U * shapleyValue (spike U) i := by
  induction D using Finset.induction_on with
  | empty =>
    simpa using shapley_linear 0 0 f f i
  | insert U D hU ih =>
    simp only [sum_insert hU]
    have h := shapley_linear (f U) 1 (spike U) (fun T => ∑ V ∈ D, f V * spike V T) i
    simpa [ih] using h

theorem shapley_gap_eq_score (f : Finset ι → ℝ) (i j : ι) :
    shapleyValue f i - shapleyValue f j = score (gapWeight i j) f := by
  classical
  have hd (i : ι) : shapleyValue f i = ∑ U, f U * shapleyValue (spike U) i := by
    have h := basis_sum f i univ
    simpa [spike, mul_ite] using h
  rw [hd i, hd j, ← sum_sub_distrib]
  apply sum_congr rfl
  intro U _
  unfold gapWeight
  ring

/-- Closed-form factorial coefficients on pivotal coalitions, zero on all remaining coalitions. -/
theorem gapWeight_formula (i j : ι) (U : Finset ι) :
    let w := ((U.card - 1).factorial : ℝ) * ((Fintype.card ι - U.card - 1).factorial : ℝ) /
      ((Fintype.card ι - 1).factorial : ℝ)
    gapWeight i j U = if i ∈ U ∧ j ∉ U then w else if j ∈ U ∧ i ∉ U then -w else 0 := by
  intro w
  by_cases h1 : i ∈ U ∧ j ∉ U
  · simpa [gapWeight, h1, w] using point_game_ranking_weight i j U h1.1 h1.2
  by_cases h2 : j ∈ U ∧ i ∉ U
  · simp only [if_neg h1, if_pos h2, gapWeight]
    have h := point_game_ranking_weight j i U h2.1 h2.2
    dsimp [w]; linarith
  simp only [h1, h2, if_false, gapWeight, sub_eq_zero]
  apply shapley_symmetry_swap
  intro R hi hj
  by_cases hij : i = j
  · rw [hij]
  have n1 : insert i R ≠ U := fun e => h1 ⟨e ▸ mem_insert_self .., by simpa [← e, Ne.symm hij] using hj⟩
  have n2 : insert j R ≠ U := fun e => h2 ⟨e ▸ mem_insert_self .., by simpa [← e, hij] using hi⟩
  simp [spike, n1, n2]

/-- Exact attained interval of pairwise Shapley gaps consistent with box bounds and observations on `D`. -/
theorem conditional_pairwise_gap (c r y : Finset ι → ℝ) (D : Finset (Finset ι))
    (hr : ∀ k, 0 ≤ r k) (hy : ∀ k ∈ D, |y k - c k| ≤ r k) (i j : ι) (z : ℝ) :
    (∃ f, inBox c r f ∧ (∀ k ∈ D, f k = y k) ∧ shapleyValue f i - shapleyValue f j = z) ↔
      |z - middle (gapWeight i j) c y D| ≤ radius (gapWeight i j) r D := by
  simpa only [shapley_gap_eq_score] using conditional_score_image (gapWeight i j) c r y D hr hy z

/-- The midpoint estimator based on the `|D|` largest weighted Shapley exposures matches the
worst-case risk of every deterministic adaptive transcript using at most `|D|` coalition queries. -/
theorem top_pairwise_roster_matches_adaptive {τ : Type*} (i j : ι) (c r : Finset ι → ℝ)
    (hr : ∀ U, 0 ≤ r U) (D : Finset (Finset ι)) (t : ℝ) (ht : 0 ≤ t)
    (hi : ∀ U ∈ D, t ≤ |gapWeight i j U| * r U)
    (ho : ∀ U ∉ D, |gapWeight i j U| * r U ≤ t)
    (run : (Finset ι → ℝ) → τ) (read : τ → Finset (Finset ι)) (d : τ → ℝ) (B : ℝ)
    (hl : ∀ f g, (∀ U ∈ read (run f), g U = f U) → run g = run f)
    (hq : (read (run c)).card ≤ D.card)
    (good : ∀ f, inBox c r f → |d (run f) - (shapleyValue f i - shapleyValue f j)| ≤ B) :
    (∀ f, inBox c r f → |middle (gapWeight i j) c f D - (shapleyValue f i - shapleyValue f j)| ≤
      radius (gapWeight i j) r D) ∧ radius (gapWeight i j) r D ≤ B := by
  constructor
  · intro f hf
    rw [shapley_gap_eq_score, abs_sub_comm]
    exact conditional_error_bound _ _ _ _ _ _ hf fun _ _ => rfl
  · apply (threshold_roster_optimal _ _ D (read (run c)) t ht hi ho hq).trans
    apply adaptive_center_radius _ _ _ hr run read d B hl
    simpa only [shapley_gap_eq_score] using good

end BoundedShapleyQueryDesign

/-! ## Section 4: Signed Shapley Bounds for Intersection-Closed Intervention Families -/

section ClosureShapleyBudget

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- Fiber of coalitions sharing the same least observed (closed) superset `S`. -/
def cell (C : ClosureOperator (Finset ι)) (S : Finset ι) : Finset (Finset ι) :=
  univ.filter (fun T => C T = S)

/-- Signed total Harsanyi dividend mass lying inside the closure fiber of `S`. -/
noncomputable def classMass (C : ClosureOperator (Finset ι)) (f : Finset ι → ℝ)
    (S : Finset ι) : ℝ := ∑ T ∈ cell C S, mobiusSynergy f T

private theorem mass_zeta (C : ClosureOperator (Finset ι)) (f : Finset ι → ℝ)
    (S : Finset ι) (hS : C S = S) :
    ∑ J ∈ S.powerset, classMass C f J = f S := by
  unfold classMass cell
  rw [Finset.sum_fiberwise_eq_sum_filter]
  have hset : univ.filter (fun T : Finset ι => C T ∈ S.powerset) = S.powerset := by
    ext T
    simp only [mem_filter, mem_univ, true_and, mem_powerset]
    exact (C.isClosed_iff.2 hS).closure_le_iff
  rw [hset, mobius_harsanyi_inversion]

/-- Agreement on all observed (closed) coalitions is equivalent to equality of all signed
closure-class dividend totals. -/
theorem closure_fiber_mass_iff (C : ClosureOperator (Finset ι)) (f g : Finset ι → ℝ) :
    (∀ S, C S = S → f S = g S) ↔ ∀ S, classMass C f S = classMass C g S := by
  classical
  constructor
  · intro obs S
    induction S using Finset.strongInductionOn with
    | _ S ih =>
      by_cases hc : C S = S
      · have heq : ∑ J ∈ S.powerset, classMass C f J = ∑ J ∈ S.powerset, classMass C g J :=
          (mass_zeta C f S hc).trans ((obs S hc).trans (mass_zeta C g S hc).symm)
        have hrest : ∑ J ∈ S.powerset.erase S, classMass C f J =
            ∑ J ∈ S.powerset.erase S, classMass C g J := by
          refine sum_congr rfl fun J hJ => ih J ?_
          exact (Finset.ssubset_iff_subset_ne).2
            ⟨mem_powerset.mp (mem_erase.mp hJ).2, (mem_erase.mp hJ).1⟩
        have hm : S ∈ S.powerset := mem_powerset.mpr Subset.rfl
        have hf := sum_erase_add S.powerset (classMass C f) hm
        have hg := sum_erase_add S.powerset (classMass C g) hm
        linarith
      · have hcell : cell C S = ∅ := by
          apply eq_empty_iff_forall_notMem.mpr
          intro T hT
          have ht : C T = S := (mem_filter.mp hT).2
          exact hc (ht ▸ C.idempotent T)
        simp [classMass, hcell]
  · intro masses S hc
    rw [← mass_zeta C f S hc, ← mass_zeta C g S hc]
    exact sum_congr rfl (fun T _ => masses T)

/-- Exact support across multiple disjoint fibers sharing one global `ℓ¹`-mass budget `B`:
all spare cancellation budget flows to a cell `b` of maximum contrast radius. -/
theorem shared_budget_support {J : Type*} {T : J → Type*} (A : Finset J)
    (s : ∀ j, Finset (T j)) (c : ∀ j, T j → ℝ) (l u : ∀ j, T j)
    (hlm : ∀ j ∈ A, l j ∈ s j) (hum : ∀ j ∈ A, u j ∈ s j)
    (hl : ∀ j ∈ A, ∀ t ∈ s j, c j (l j) ≤ c j t)
    (hu : ∀ j ∈ A, ∀ t ∈ s j, c j t ≤ c j (u j))
    (m : J → ℝ) (B : ℝ) (b : J) (hb : b ∈ A)
    (hm : (∑ j ∈ A, |m j|) ≤ B) :
    let mid := fun j => (c j (u j) + c j (l j)) / 2
    let rad := fun j => (c j (u j) - c j (l j)) / 2
    (∀ j ∈ A, rad j ≤ rad b) →
    IsGreatest {v : ℝ | ∃ d : ∀ j, T j → ℝ, (∀ j ∈ A, (∑ t ∈ s j, d j t) = m j) ∧
      (∑ j ∈ A, ∑ t ∈ s j, |d j t|) ≤ B ∧ v = ∑ j ∈ A, ∑ t ∈ s j, c j t * d j t}
      ((∑ j ∈ A, (m j * mid j + |m j| * rad j)) + (B - ∑ j ∈ A, |m j|) * rad b) := by
  classical
  intro mid rad hmax
  let spare := B - ∑ j ∈ A, |m j|
  have hsp : 0 ≤ spare := sub_nonneg.mpr hm
  let cap := fun j => |m j| + (if j = b then spare else 0)
  have hcap (j : J) : |m j| ≤ cap j := by
    dsimp [cap]; split <;> linarith
  have budget : ∑ j ∈ A, cap j = B := by
    simp [cap, Finset.sum_add_distrib, hb, spare]
  have single (j : J) (hj : j ∈ A) (w : ℝ) (hw : |m j| ≤ w) :
      IsGreatest {v : ℝ | ∃ e : T j → ℝ, (∑ t ∈ s j, e t) = m j ∧
        (∑ t ∈ s j, |e t|) ≤ w ∧ v = ∑ t ∈ s j, c j t * e t}
        (m j * mid j + w * rad j) := by
    convert signed_mass_support (s j) (c j) (l j) (u j) (hlm j hj) (hum j hj)
      (hl j hj) (hu j hj) (m j) w hw using 1; dsimp [mid, rad]; ring
  constructor
  · let d (j : J) : T j → ℝ := if hj : j ∈ A then
        Classical.choose (single j hj (cap j) (hcap j)).1 else fun _ => 0
    have hd (j : J) (hj : j ∈ A) : (∑ t ∈ s j, d j t) = m j ∧
        (∑ t ∈ s j, |d j t|) ≤ cap j ∧ m j * mid j + cap j * rad j =
          ∑ t ∈ s j, c j t * d j t := by
      simp only [d, dif_pos hj]
      exact Classical.choose_spec (single j hj (cap j) (hcap j)).1
    refine ⟨d, fun j hj => (hd j hj).1, (sum_le_sum fun j hj => (hd j hj).2.1).trans budget.le, ?_⟩
    rw [← sum_congr rfl (fun j hj => (hd j hj).2.2)]
    have one (j : J) : m j * mid j + cap j * rad j =
        (m j * mid j + |m j| * rad j) + (if j = b then spare * rad b else 0) := by
      by_cases hj : j = b <;> simp [cap, hj]; ring
    simp_rw [one]
    simp [Finset.sum_add_distrib, hb, spare]
  · rintro v ⟨d, hsum, hB, rfl⟩
    let w := fun j => ∑ t ∈ s j, |d j t|
    have hlow (j : J) (hj : j ∈ A) : |m j| ≤ w j := by
      rw [← hsum j hj]
      exact Finset.abs_sum_le_sum_abs _ _
    have hrow (j : J) (hj : j ∈ A) :
        ∑ t ∈ s j, c j t * d j t ≤
        (m j * mid j + |m j| * rad j) + (w j - |m j|) * rad b := calc
      _ ≤ m j * mid j + w j * rad j :=
        (single j hj (w j) (hlow j hj)).2 ⟨d j, hsum j hj, le_rfl, rfl⟩
      _ = (m j * mid j + |m j| * rad j) + (w j - |m j|) * rad j := by ring
      _ ≤ _ := by gcongr; exact sub_nonneg.mpr (hlow _ hj); exact hmax _ hj
    have hrb : 0 ≤ rad b := by dsimp [rad]; linarith [hu b hb (l b) (hlm b hb)]
    calc
      _ ≤ _ := Finset.sum_le_sum hrow
      _ = (∑ j ∈ A, (m j * mid j + |m j| * rad j)) +
            ((∑ j ∈ A, w j) - ∑ j ∈ A, |m j|) * rad b := by
        rw [Finset.sum_add_distrib, ← Finset.sum_mul, Finset.sum_sub_distrib]
      _ ≤ _ := by gcongr

/-- Exact attained maximum of any linear Shapley contrast over games agreeing with `f` on every
closed coalition of a closure operator `C`, under a global `ℓ¹` Harsanyi-mass budget `B`. -/
theorem closure_shapley_max (C : ClosureOperator (Finset ι)) (f : Finset ι → ℝ)
    (a : ι → ℝ) (lo hi : Finset ι → Finset ι) (b : Finset ι) (B : ℝ) :
    let J := univ.image (fun T => C T)
    let c := contrastCoeff a
    let m := classMass C f
    let mid := fun j => (c (hi j) + c (lo j)) / 2
    let rad := fun j => (c (hi j) - c (lo j)) / 2
    b ∈ J → (∀ j ∈ J, C (lo j) = j ∧ C (hi j) = j) →
    (∀ T, c (lo (C T)) ≤ c T ∧ c T ≤ c (hi (C T))) →
    (∀ j ∈ J, rad j ≤ rad b) → (∑ j ∈ J, |m j|) ≤ B →
    IsGreatest {v : ℝ | ∃ g : Finset ι → ℝ, (∀ S, C S = S → g S = f S) ∧
      (∑ T, |mobiusSynergy g T|) ≤ B ∧ v = ∑ i, a i * shapleyValue g i}
      ((∑ j ∈ J, (m j * mid j + |m j| * rad j)) + (B - ∑ j ∈ J, |m j|) * rad b) := by
  classical
  intro J c m mid rad hb hmem hext hrad hcap
  have memJ (T : Finset ι) : C T ∈ J := mem_image_of_mem _ (mem_univ _)
  have fiber_sum (w : Finset ι → ℝ) :
      ∑ j ∈ J, ∑ T ∈ cell C j, w T = ∑ T, w T :=
    Finset.sum_fiberwise_of_maps_to (fun T _ => memJ T) _
  have hlo (j : Finset ι) (hj : j ∈ J) : lo j ∈ cell C j :=
    mem_filter.mpr ⟨mem_univ _, (hmem j hj).1⟩
  have hhi (j : Finset ι) (hj : j ∈ J) : hi j ∈ cell C j :=
    mem_filter.mpr ⟨mem_univ _, (hmem j hj).2⟩
  have hbounds (j T : Finset ι) (hT : T ∈ cell C j) :
      c (lo j) ≤ c T ∧ c T ≤ c (hi j) := (mem_filter.mp hT).2 ▸ hext T
  obtain ⟨⟨d, hd, hB, hval⟩, hupper⟩ :=
    shared_budget_support J (cell C) (fun _ T => c T) lo hi hlo hhi
      (fun j _ T hT => (hbounds j T hT).1) (fun j _ T hT => (hbounds j T hT).2)
      m B b hb hcap hrad
  constructor
  · let e := fun T => d (C T) T
    let g := fun S : Finset ι => ∑ T ∈ S.powerset, e T
    have he (T : Finset ι) : mobiusSynergy g T = e T :=
      (mobius_harsanyi_unique g e (fun _ => rfl) T).symm
    have ed (j T : Finset ι) (hT : T ∈ cell C j) : e T = d j T := by
      dsimp [e]; rw [(mem_filter.mp hT).2]
    refine ⟨g, (closure_fiber_mass_iff C g f).2 ?_, ?_, ?_⟩
    · intro j
      by_cases hj : j ∈ J
      · calc
          classMass C g j = ∑ T ∈ cell C j, d j T :=
            sum_congr rfl fun T hT => (he T).trans (ed j T hT)
          _ = _ := hd j hj
      · have hempty : cell C j = ∅ := by
          apply eq_empty_iff_forall_notMem.mpr
          intro T hT; exact hj ((mem_filter.mp hT).2 ▸ memJ T)
        simp [classMass, hempty]
    · simp_rw [he]
      rw [← fiber_sum (fun T => |e T|)]
      calc
        _ = _ := sum_congr rfl fun j _ => sum_congr rfl fun T hT => congrArg abs (ed j T hT)
        _ ≤ _ := hB
    · rw [hval, shapley_contrast_expansion, ← fiber_sum]
      exact sum_congr rfl fun j _ => sum_congr rfl fun T hT =>
        congrArg (c T * ·) ((he T).trans (ed j T hT)).symm
  · rintro v ⟨g, obs, budget, rfl⟩
    apply hupper
    refine ⟨fun _ T => mobiusSynergy g T, fun j _ => (closure_fiber_mass_iff C g f).1 obs j, ?_, ?_⟩
    · rwa [fiber_sum]
    · rw [shapley_contrast_expansion, fiber_sum]

end ClosureShapleyBudget

/-! ## Section 5: Linear Scores of Partially Observed Monotone Games via Marked Order Filters -/

section MarkedOrderFilterSupport

variable {P : Type*} [Fintype P]

/-- Signed linear functional `∑_{x ∈ P} a x * f x` on a finite poset/preorder. -/
noncomputable def linearScore (a f : P → ℝ) : ℝ := ∑ x, a x * f x

/-- Horizontal layer-cake slab contribution of `f` between heights `l` and `u`. -/
noncomputable def slab (a f : P → ℝ) (l u : ℝ) : ℝ :=
  ∑ x, a x * (min u (f x) - min l (f x))

private noncomputable def cutScore (a f : P → ℝ) (t : ℝ) : ℝ :=
  ∑ x, if t ≤ f x then a x else 0

private theorem slab_add (a f : P → ℝ) (l t u : ℝ) :
    slab a f l u = slab a f l t + slab a f t u := by
  unfold slab
  rw [← sum_add_distrib]
  exact sum_congr rfl fun x _ => by ring

private theorem flat_slab (a f : P → ℝ) {l u : ℝ} (hlu : l < u)
    (h : ∀ x, f x ≤ l ∨ u ≤ f x) :
    slab a f l u = (u - l) * cutScore a f u := by
  unfold slab cutScore
  rw [mul_sum]
  apply sum_congr rfl
  intro x _
  rcases h x with hx | hx
  · rw [min_eq_right (hx.trans hlu.le), min_eq_right hx, if_neg (not_le.mpr (hx.trans_lt hlu))]
    ring
  · rw [min_eq_left hx, min_eq_left (hlu.le.trans hx), if_pos hx]
    ring

private theorem slab_bound_on (heights : Finset ℝ) (a f : P → ℝ) (M : ℝ) :
    ∀ l u : ℝ, l ≤ u → (∀ x, l < f x → f x < u → f x ∈ heights) →
      (∀ t, l < t → t ≤ u → cutScore a f t ≤ M) → slab a f l u ≤ (u - l) * M := by
  classical
  induction heights using Finset.induction_on with
  | empty =>
    intro l u hlu hcover hcut
    rcases hlu.eq_or_lt with rfl | hlu
    · simp [slab]
    have hflat x : f x ≤ l ∨ u ≤ f x := by
      by_contra! hh
      simpa using hcover x hh.1 hh.2
    rw [flat_slab a f hlu hflat]
    exact mul_le_mul_of_nonneg_left (hcut u hlu le_rfl) (sub_nonneg.mpr hlu.le)
  | @insert t H ht ih =>
    intro l u hlu hcover hcut
    by_cases interior : l < t ∧ t < u
    · have left := ih l t interior.1.le (fun x h1 h2 =>
        (mem_insert.mp (hcover x h1 (h2.trans interior.2))).resolve_left (ne_of_lt h2))
        (fun v hv hv' => hcut v hv (hv'.trans interior.2.le))
      have right := ih t u interior.2.le (fun x h1 h2 =>
        (mem_insert.mp (hcover x (interior.1.trans h1) h2)).resolve_left (ne_of_gt h1))
        (fun v hv hv' => hcut v (interior.1.trans hv) hv')
      rw [slab_add a f l t u]
      linarith
    · apply ih l u hlu _ hcut
      intro x h1 h2
      exact (mem_insert.mp (hcover x h1 h2)).resolve_left (fun eq => interior (eq ▸ ⟨h1, h2⟩))

private theorem slab_bound (a f : P → ℝ) (M l u : ℝ) (hlu : l ≤ u)
    (h : ∀ t, l < t → t ≤ u → cutScore a f t ≤ M) : slab a f l u ≤ (u - l) * M := by
  classical
  exact slab_bound_on (univ.image f) a f M l u hlu (fun x _ _ => mem_image_of_mem _ (mem_univ x)) h

variable [Preorder P]

/-- Upward-closed subset (order filter) of `P`. -/
def UpperFilter (U : Finset P) : Prop := ∀ ⦃x y⦄, x ≤ y → x ∈ U → y ∈ U

/-- Order filter matching threshold membership `t ≤ y x` on every observed point `x ∈ D`. -/
def MarkedFilter (D : Finset P) (y : P → ℝ) (t : ℝ) (U : Finset P) : Prop :=
  UpperFilter U ∧ ∀ x ∈ D, x ∈ U ↔ t ≤ y x

/-- Superlevel set `{x ∈ P | t ≤ f x}`. -/
noncomputable def cut (f : P → ℝ) (t : ℝ) : Finset P := univ.filter (fun x => t ≤ f x)

/-- Signed total weight `∑_{x ∈ U} a x` of a subset `U ⊆ P`. -/
noncomputable def weight (a : P → ℝ) (U : Finset P) : ℝ := ∑ x ∈ U, a x

omit [Preorder P] in
private theorem weight_cut (a f : P → ℝ) (t : ℝ) :
    weight a (cut f t) = cutScore a f t := by simp [weight, cut, cutScore, sum_filter]

private theorem cut_marked (D : Finset P) (y f : P → ℝ) (l u t : ℝ)
    (hm : Monotone f) (hobs : ∀ x ∈ D, f x = y x)
    (hpiece : ∀ x ∈ D, y x ≤ l ∨ u ≤ y x) (hlt : l < t) (htu : t ≤ u) :
    MarkedFilter D y u (cut f t) := by
  constructor
  · intro x y hxy hx
    simp only [cut, mem_filter, mem_univ, true_and] at hx ⊢
    exact hx.trans (hm hxy)
  · intro x hx
    simp only [cut, mem_filter, mem_univ, true_and, hobs x hx]
    rcases hpiece x hx with h | h
    · exact iff_of_false (not_le.mpr (h.trans_lt hlt)) (not_le.mpr ((h.trans_lt hlt).trans_le htu))
    · exact iff_of_true (htu.trans h) h

/-- One marked upper set maximizes signed weight and upper-bounds the real-valued slab over every
monotone extension consistent with `y` on `D`. -/
theorem exists_optimal_slab_filter (D : Finset P) (y f₀ a : P → ℝ) (l u : ℝ) (hlu : l < u)
    (hm : Monotone f₀) (hobs : ∀ x ∈ D, f₀ x = y x)
    (hpiece : ∀ x ∈ D, y x ≤ l ∨ u ≤ y x) :
    ∃ U, MarkedFilter D y u U ∧
      (∀ V, MarkedFilter D y u V → weight a V ≤ weight a U) ∧
      ∀ f : P → ℝ, Monotone f → (∀ x ∈ D, f x = y x) → slab a f l u ≤ (u - l) * weight a U := by
  classical
  let candidates := (univ : Finset (Finset P)).filter (MarkedFilter D y u)
  have hmem : ∀ V, V ∈ candidates ↔ MarkedFilter D y u V := by simp [candidates]
  have hne : candidates.Nonempty :=
    ⟨cut f₀ u, (hmem _).mpr (cut_marked D y f₀ l u u hm hobs hpiece hlu le_rfl)⟩
  obtain ⟨U, hU, hmax⟩ := exists_max_image candidates (weight a) hne
  refine ⟨U, (hmem _).mp hU, fun V hV => hmax V ((hmem _).mpr hV), ?_⟩
  intro f hf hd
  apply slab_bound a f _ _ _ hlu.le
  intro t hlt htu
  rw [← weight_cut]
  exact hmax _ ((hmem _).mpr (cut_marked D y f l u t hf hd hpiece hlt htu))

omit [Preorder P] in
private theorem unit_slab (a f : P → ℝ) (hb : ∀ x, 0 ≤ f x ∧ f x ≤ 1) :
    slab a f 0 1 = linearScore a f := by
  unfold slab linearScore
  exact sum_congr rfl fun x _ => by rw [min_eq_right (hb x).2, min_eq_left (hb x).1, sub_zero]

/-- Binary observations extend to a `{0, 1}`-valued monotone game that weakly improves any given
signed linear score relative to a feasible `[0, 1]`-valued monotone game. -/
theorem binary_order_filter_rounding (D : Finset P) (a f : P → ℝ) (hm : Monotone f)
    (hb : ∀ x, 0 ≤ f x ∧ f x ≤ 1) (hd : ∀ x ∈ D, f x = 0 ∨ f x = 1) :
    ∃ g : P → ℝ, Monotone g ∧ (∀ x, g x = 0 ∨ g x = 1) ∧
      (∀ x ∈ D, g x = f x) ∧ linearScore a f ≤ linearScore a g := by
  classical
  obtain ⟨U, hU, _, hbound⟩ := exists_optimal_slab_filter D f f a 0 1 (by norm_num) hm
    (fun _ _ => rfl) (fun x hx => (hd x hx).imp Eq.le Eq.ge)
  let g := fun x => if x ∈ U then (1 : ℝ) else 0
  refine ⟨g, ?_, ?_, ?_, ?_⟩
  · intro x y hxy
    by_cases hx : x ∈ U
    · simp [g, hx, hU.1 hxy hx]
    · by_cases hy : y ∈ U <;> simp [g, hx, hy]
  · intro x
    by_cases hx : x ∈ U <;> simp [g, hx]
  · intro x hx
    rcases hd x hx with h | h <;> simp [g, hU.2 x hx, h]
  · have hs := hbound f hm (fun _ _ => rfl)
    rw [unit_slab a f hb] at hs
    have hg : linearScore a g = weight a U := by
      simp [linearScore, g, weight, mul_ite]
    simpa [hg] using hs

omit [Fintype P] in
/-- Threshold truncation and excess yield a monotone Minkowski splitting preserving observed values. -/
theorem marked_order_splitting (D : Finset P) (y f : P → ℝ) (t : ℝ) (ht : 0 ≤ t) (h1 : t ≤ 1)
    (hf : Monotone f ∧ (∀ x, 0 ≤ f x ∧ f x ≤ 1) ∧ ∀ x ∈ D, f x = y x) :
    ∃ g h : P → ℝ, Monotone g ∧ Monotone h ∧
      (∀ x, 0 ≤ g x ∧ g x ≤ t ∧ 0 ≤ h x ∧ h x ≤ 1 - t ∧ f x = g x + h x) ∧
      ∀ x ∈ D, g x = min (y x) t ∧ h x = max 0 (y x - t) := by
  refine ⟨fun x => min (f x) t, fun x => max 0 (f x - t), ?_, ?_, ?_, ?_⟩
  · exact fun _ _ h => min_le_min_right _ (hf.1 h)
  · exact fun _ _ h => max_le_max_left _ (sub_le_sub_right (hf.1 h) _)
  · intro x
    obtain ⟨hlo, hhi⟩ := hf.2.1 x
    by_cases hx : f x ≤ t
    · simp [hlo, hx, h1]
    · have hle := le_of_not_ge hx
      simp [ht, hle, hhi]
  · intro x hx
    simp [hf.2.2 x hx]

/-- Convex-layer monotone game assembled from a sequence of marked upper filters `U k` on slabs
`[t k, t (k + 1)]`. -/
noncomputable def filterGame (t : ℕ → ℝ) (n : ℕ) (U : ℕ → Finset P) (x : P) : ℝ := by
  classical
  exact ∑ k ∈ range n, (t (k + 1) - t k) * (if x ∈ U k then 1 else 0)

private theorem telescopes (b : ℕ → ℝ) (n : ℕ) :
    (∑ k ∈ range n, (b (k + 1) - b k)) = b n - b 0 := by
  induction n with
  | zero => simp
  | succ n ih => rw [sum_range_succ, ih]; ring

omit [Preorder P] in
private theorem sum_slabs (a f : P → ℝ) (t : ℕ → ℝ) (n : ℕ) :
    (∑ k ∈ range n, slab a f (t k) (t (k + 1))) = slab a f (t 0) (t n) := by
  induction n with
  | zero => simp [slab]
  | succ n ih => rw [sum_range_succ, ih, ← slab_add]

omit [Preorder P] in
private theorem filterGame_score (a : P → ℝ) (t : ℕ → ℝ) (n : ℕ) (U : ℕ → Finset P) :
    linearScore a (filterGame t n U) = ∑ k ∈ range n, (t (k + 1) - t k) * weight a (U k) := by
  classical
  unfold linearScore filterGame
  simp_rw [mul_sum]
  rw [sum_comm]
  apply sum_congr rfl
  intro k _
  unfold weight
  have eq : (∑ x, a x * ((t (k + 1) - t k) * (if x ∈ U k then 1 else 0))) =
      ∑ x, if x ∈ U k then (t (k + 1) - t k) * a x else 0 := by
    apply sum_congr rfl
    intro x _
    by_cases h : x ∈ U k <;> simp [h, mul_comm]
  rw [eq, ← sum_filter, mul_sum]
  simp

/-- Optimizing independent marked filters between consecutive observed heights attains the
global maximum of any signed linear score, even when the optimal filters are not nested. -/
theorem exists_optimal_filter_game (D : Finset P) (y a f₀ : P → ℝ) (n : ℕ) (t : ℕ → ℝ)
    (h0 : t 0 = 0) (h1 : t n = 1) (hinc : ∀ k < n, t k < t (k + 1))
    (hpiece : ∀ x ∈ D, ∀ k < n, y x ≤ t k ∨ t (k + 1) ≤ y x)
    (hm : Monotone f₀) (hb : ∀ x, 0 ≤ f₀ x ∧ f₀ x ≤ 1) (hd : ∀ x ∈ D, f₀ x = y x) :
    ∃ U : ℕ → Finset P,
      (∀ k < n, MarkedFilter D y (t (k + 1)) (U k) ∧
        ∀ V, MarkedFilter D y (t (k + 1)) V → weight a V ≤ weight a (U k)) ∧
      Monotone (filterGame t n U) ∧
      (∀ x, 0 ≤ filterGame t n U x ∧ filterGame t n U x ≤ 1) ∧
      (∀ x ∈ D, filterGame t n U x = y x) ∧
      ∀ f, Monotone f → (∀ x, 0 ≤ f x ∧ f x ≤ 1) → (∀ x ∈ D, f x = y x) →
        linearScore a f ≤ linearScore a (filterGame t n U) := by
  classical
  have pick k : ∃ U : Finset P, k < n → MarkedFilter D y (t (k + 1)) U ∧
      (∀ V, MarkedFilter D y (t (k + 1)) V → weight a V ≤ weight a U) ∧
      ∀ f : P → ℝ, Monotone f → (∀ x ∈ D, f x = y x) →
        slab a f (t k) (t (k + 1)) ≤ (t (k + 1) - t k) * weight a U := by
    by_cases hk : k < n
    · obtain ⟨U, hU⟩ := exists_optimal_slab_filter D y f₀ a (t k) (t (k + 1)) (hinc k hk)
        hm hd (fun x hx => hpiece x hx k hk)
      exact ⟨U, fun _ => hU⟩
    · exact ⟨∅, fun h => (hk h).elim⟩
  choose U hU using pick
  refine ⟨U, fun k hk => ⟨(hU k hk).1, (hU k hk).2.1⟩, ?_, ?_, ?_, ?_⟩
  · intro x z hxz
    unfold filterGame
    apply sum_le_sum
    intro k hk
    have hin := (hU k (mem_range.mp hk)).1.1 hxz
    by_cases hx : x ∈ U k
    · simp [hx, hin hx]
    · by_cases hz : z ∈ U k <;> simp [hx, hz, (hinc k (mem_range.mp hk)).le]
  · intro x
    unfold filterGame
    constructor
    · apply sum_nonneg
      intro k hk
      split_ifs <;> simp [(hinc k (mem_range.mp hk)).le]
    · calc
        _ ≤ ∑ k ∈ range n, (t (k + 1) - t k) := by
          apply sum_le_sum
          intro k hk
          split_ifs <;> simp [(hinc k (mem_range.mp hk)).le]
        _ = 1 := by rw [telescopes, h0, h1]; norm_num
  · intro x hx
    have bounds : 0 ≤ y x ∧ y x ≤ 1 := hd x hx ▸ hb x
    unfold filterGame
    calc
      _ = ∑ k ∈ range n, (min (t (k + 1)) (y x) - min (t k) (y x)) := by
        apply sum_congr rfl
        intro k hk
        have hk' := mem_range.mp hk
        have mark := (hU k hk').1.2 x hx
        rcases hpiece x hx k hk' with h | h
        · simp [mark, not_le.mpr (h.trans_lt (hinc k hk')), min_eq_right h,
            min_eq_right (h.trans (hinc k hk').le)]
        · simp [mark, h, min_eq_left ((hinc k hk').le.trans h)]
      _ = y x := by
        rw [telescopes (fun k => min (t k) (y x)), h0, h1, min_eq_left bounds.1, min_eq_right bounds.2, sub_zero]
  · intro f hf hfb hfd
    rw [← unit_slab a f hfb, ← h0, ← h1, ← sum_slabs, filterGame_score]
    exact sum_le_sum fun k hk => (hU k (mem_range.mp hk)).2.2 f hf hfd

end MarkedOrderFilterSupport

/-! ## Section 6: Carathéodory-Sparse Extremal Witnesses -/

section SparseShapleyWitness

private theorem transpose_sparse {K J : Type*} [Fintype K] [Fintype J]
    (V : K → J → ℝ) (p : K → ℝ) (w : J → ℝ) :
    (∑ k, (∑ j, V k j * w j) * p k) = ∑ j, (∑ k, V k j * p k) * w j := by
  simp_rw [sum_mul]; rw [sum_comm]
  exact sum_congr rfl fun _ _ => sum_congr rfl fun _ _ => by ring

/-- Support-preserving Carathéodory compression: any probability distribution matching `n` scalar
moments can be compressed to at most `n + 1` atoms drawn from its own support. -/
theorem sparse_moments {K : Type*} [Fintype K] (n : ℕ) (V : K → Fin n → ℝ)
    (p : K → ℝ) (hp : ∀ k, 0 ≤ p k) (ht : (∑ k, p k) = 1) :
    ∃ q : K → ℝ, (∀ k, 0 ≤ q k) ∧ (∑ k, q k) = 1 ∧
      (∀ j, (∑ k, V k j * q k) = ∑ k, V k j * p k) ∧
      (∀ k, q k ≠ 0 → p k ≠ 0) ∧ (univ.filter (fun k => q k ≠ 0)).card ≤ n + 1 := by
  classical
  let S := univ.filter (fun k => p k ≠ 0)
  let H := V '' (S : Set K)
  let y := ∑ k, p k • V k
  have cover {M : Type} [AddCommMonoid M] (f : K → M) (h : ∀ k, p k = 0 → f k = 0) :
      (∑ k ∈ S, f k) = ∑ k, f k := by
    apply sum_subset (subset_univ _)
    intro k _ hk
    apply h
    by_contra hn
    exact hk (mem_filter.mpr ⟨mem_univ _, hn⟩)
  have hy : y ∈ convexHull ℝ H := by
    dsimp only [y]
    rw [← cover (fun k => p k • V k) (fun k hk => by simp [hk])]
    exact (convex_convexHull ℝ H).sum_mem (fun k _ => hp k)
      ((cover p (fun _ hx => hx)).trans ht) (fun k hk => subset_convexHull ℝ H ⟨k, hk, rfl⟩)
  obtain ⟨J, hJ, z, a, hz, hi, ha, h1, hbar⟩ := eq_pos_convex_span_of_mem_convexHull hy
  letI := hJ
  have lift (j : J) : ∃ k ∈ S, V k = z j := hz ⟨j, rfl⟩
  choose idx hidx hval using lift
  let q := fun k => ∑ j, if idx j = k then a j else 0
  have agg (f : K → ℝ) : (∑ k, f k * q k) = ∑ j, f (idx j) * a j := by
    simp_rw [q, mul_sum, mul_ite, mul_zero]
    rw [sum_comm]
    simp
  have hq k : 0 ≤ q k := sum_nonneg fun j _ => by split <;> first | exact (ha j).le | exact le_rfl
  have mem (k : K) (hk : q k ≠ 0) : k ∈ univ.image idx := by
    by_contra hn
    apply hk
    apply sum_eq_zero
    intro j _
    exact if_neg (fun he => hn (mem_image.mpr ⟨j, mem_univ _, he⟩))
  have cardJ : Fintype.card J ≤ n + 1 := by
    have hh := hi.card_le_finrank_succ
    have hh' := Submodule.finrank_le (vectorSpan ℝ (Set.range z))
    have hf : Module.finrank ℝ (Fin n → ℝ) = n := by simp
    omega
  refine ⟨q, hq, ?_, fun j => ?_, fun k hk => ?_, ?_⟩
  · simpa [h1] using agg (fun _ => 1)
  · rw [agg]
    have hh := congrFun hbar j
    simpa [hval, y, Finset.sum_apply, mul_comm] using hh
  · obtain ⟨j, _, rfl⟩ := mem_image.mp (mem k hk)
    exact (mem_filter.mp (hidx j)).2
  · calc
      _ ≤ (univ.image idx).card := card_le_card fun k hk => mem k (mem_filter.mp hk).2
      _ ≤ Fintype.card J := card_image_le
      _ ≤ n + 1 := cardJ

/-- Every feasible `n`-moment linear program over a finite simplex attains its maximum on a
distribution supported on at most `n + 1` atoms. -/
theorem sparse_optimal_mixtures {K : Type*} [Fintype K] (n : ℕ) (V : K → Fin n → ℝ)
    (c : K → ℝ) (y : Fin n → ℝ)
    (h : ∃ p : K → ℝ, (∀ k, 0 ≤ p k) ∧ (∑ k, p k) = 1 ∧ ∀ j, (∑ k, V k j * p k) = y j) :
    ∃ p : K → ℝ, (∀ k, 0 ≤ p k) ∧ (∑ k, p k) = 1 ∧ (∀ j, (∑ k, V k j * p k) = y j) ∧
      (univ.filter (fun k => p k ≠ 0)).card ≤ n + 1 ∧
      ∀ q : K → ℝ, (∀ k, 0 ≤ q k) → (∑ k, q k) = 1 → (∀ j, (∑ k, V k j * q k) = y j) →
       (∑ k, c k * q k) ≤ ∑ k, c k * p k := by
  classical
  obtain ⟨p, w, s, hp, ht, hy, hc, ho⟩ := finite_joint_mixture_dual n V c y h
  let u := fun k => (∑ j, V k j * w j) + s
  have upper (q : K → ℝ) (hqt : (∑ k, q k) = 1) (hqy : ∀ j, (∑ k, V k j * q k) = y j) :
      (∑ k, u k * q k) = (∑ j, y j * w j) + s := by
    simp only [u, add_mul, sum_add_distrib, transpose_sparse V q w, hqy, ← mul_sum, hqt, mul_one]
  have hz : (∑ k, (u k - c k) * p k) = 0 := by
    simp_rw [sub_mul, sum_sub_distrib, upper p ht hy, ho, sub_self]
  have touch k (hk : p k ≠ 0) : c k = u k := by
    have hn i : 0 ≤ (u i - c i) * p i := mul_nonneg (sub_nonneg.mpr (hc i)) (hp i)
    have hh := single_le_sum (fun i _ => hn i) (mem_univ k)
    rw [hz] at hh
    have h0 := (mul_eq_zero.mp (le_antisymm hh (hn k))).resolve_right hk
    exact (sub_eq_zero.mp h0).symm
  obtain ⟨q, hq, hqt, hqy, hsupp, hsize⟩ := sparse_moments n V p hp ht
  have hdata j := (hqy j).trans (hy j)
  have hqo : (∑ k, c k * q k) = (∑ j, y j * w j) + s := by
    rw [← upper q hqt hdata]
    apply sum_congr rfl
    intro k _
    by_cases hk : q k = 0
    · simp [hk]
    · rw [touch k (hsupp k hk)]
  refine ⟨q, hq, hqt, hdata, hsize, fun z hn ht hy => ?_⟩
  rw [hqo, ← upper z ht hy]
  exact sum_le_sum fun k _ => mul_le_mul_of_nonneg_right (hc k) (hn k)

private theorem sparse_mass_improves {K : Type*} [Fintype K] (n : ℕ) (V : K → Fin n → ℝ)
    (c : K → ℝ) (y : Fin n → ℝ) (M : ℝ) (hM : 0 < M) (p : K → ℝ) (hp : ∀ k, 0 ≤ p k)
    (ht : (∑ k, p k) = M) (hy : ∀ j, (∑ k, V k j * p k) = y j) :
    ∃ q : K → ℝ, (∀ k, 0 ≤ q k) ∧ (∑ k, q k) = M ∧ (∀ j, (∑ k, V k j * q k) = y j) ∧
      (univ.filter (fun k => q k ≠ 0)).card ≤ n + 1 ∧ (∑ k, c k * p k) ≤ ∑ k, c k * q k := by
  let x := fun k => p k / M
  have hx k : 0 ≤ x k := div_nonneg (hp k) hM.le
  have hxt : (∑ k, x k) = 1 := by simp [x, ← sum_div, ht, hM.ne']
  have hxy j : (∑ k, V k j * x k) = y j / M := by simp [x, ← mul_div_assoc, ← sum_div, hy]
  obtain ⟨q, hq, hqt, hqy, hsize, hmax⟩ := sparse_optimal_mixtures n V c (fun j => y j / M) ⟨x, hx, hxt, hxy⟩
  refine ⟨fun k => q k * M, fun k => mul_nonneg (hq k) hM.le, ?_, fun j => ?_, ?_, ?_⟩
  · rw [← sum_mul, hqt, one_mul]
  · simp only [← mul_assoc, ← sum_mul, hqy, div_mul_cancel₀ _ hM.ne']
  · simpa [hM.ne'] using hsize
  · have hh := hmax x hx hxt hxy
    simp only [x, ← mul_div_assoc, ← sum_div] at hh
    simpa only [← mul_assoc, ← sum_mul] using (div_le_iff₀ hM).mp hh

/-- Every `ℓ¹`-bounded linear identification problem with correlated polyhedral measurement error
admits an optimal pair `(d, p)` with combined support size at most `n + 2`. -/
theorem sparse_signed_polyhedral_extremizer {T K : Type*} [Fintype T] [Fintype K] (n : ℕ)
    (A : T → Fin n → ℝ) (y : Fin n → ℝ) (E : K → Fin n → ℝ) (c : T → ℝ) (B : ℝ)
    (h : ∃ (d : T → ℝ) (p : K → ℝ), (∑ t, |d t|) ≤ B ∧ (∀ k, 0 ≤ p k) ∧
      (∑ k, p k) = 1 ∧ ∀ j, (∑ t, A t j * d t) + ∑ k, E k j * p k = y j) :
    ∃ (d : T → ℝ) (p : K → ℝ), (∑ t, |d t|) ≤ B ∧ (∀ k, 0 ≤ p k) ∧ (∑ k, p k) = 1 ∧
      (∀ j, (∑ t, A t j * d t) + ∑ k, E k j * p k = y j) ∧
      (univ.filter (fun t => d t ≠ 0)).card + (univ.filter (fun k => p k ≠ 0)).card ≤ n + 2 ∧
      ∀ (f : T → ℝ) (q : K → ℝ), (∑ t, |f t|) ≤ B → (∀ k, 0 ≤ q k) → (∑ k, q k) = 1 →
        (∀ j, (∑ t, A t j * f t) + ∑ k, E k j * q k = y j) → (∑ t, c t * f t) ≤ ∑ t, c t * d t := by
  classical
  obtain ⟨d, p, w, r, s, hd, hp, ht, hy, hr, hw, hs, ho⟩ :=
    signed_polyhedral_error_dual n A y E c B h
  let I := (T ⊕ K) ⊕ Unit
  let sig := fun t : T => (Sum.inl (Sum.inl t) : I)
  let err := fun k : K => (Sum.inl (Sum.inr k) : I)
  let slack := (Sum.inr () : I)
  let sgn := fun t => if 0 ≤ d t then (1 : ℝ) else -1
  have sabs t : |sgn t| = 1 := by unfold sgn; split <;> norm_num
  have srep t : sgn t * |d t| = d t := by
    unfold sgn
    split <;> rename_i hs'
    · simp [abs_of_nonneg hs']
    · simp [abs_of_neg (lt_of_not_ge hs')]
  let F : I → Fin (n + 1) → ℝ := Sum.elim
    (Sum.elim (fun t => Fin.cons 0 (fun j => A t j * sgn t)) (fun k => Fin.cons 1 (E k)))
    (fun _ _ => 0)
  let C : I → ℝ := Sum.elim (Sum.elim (fun t => c t * sgn t) (fun _ => 0)) (fun _ => 0)
  let b : Fin (n + 1) → ℝ := Fin.cons 1 y
  have mass (z : I → ℝ) : (∑ i, z i) = (∑ t, z (sig t)) + (∑ k, z (err k)) + z slack := by
    change (∑ i : (T ⊕ K) ⊕ Unit, z i) = _
    simp [Fintype.sum_sum_type, sig, err, slack]
  have normrow (z : I → ℝ) : (∑ i, F i 0 * z i) = ∑ k, z (err k) := by
    change (∑ i : (T ⊕ K) ⊕ Unit, F i 0 * z i) = _
    simp [Fintype.sum_sum_type, F, err]
  have datarow (z : I → ℝ) (j : Fin n) : (∑ i, F i j.succ * z i) =
      (∑ t, A t j * (sgn t * z (sig t))) + ∑ k, E k j * z (err k) := by
    change (∑ i : (T ⊕ K) ⊕ Unit, F i j.succ * z i) = _
    simp [Fintype.sum_sum_type, F, sig, err, mul_assoc]
  have objVal (z : I → ℝ) : (∑ i, C i * z i) = ∑ t, c t * (sgn t * z (sig t)) := by
    change (∑ i : (T ⊕ K) ⊕ Unit, C i * z i) = _
    simp [Fintype.sum_sum_type, C, sig, mul_assoc]
  let z : I → ℝ := Sum.elim (Sum.elim (fun t => |d t|) p) (fun _ => B - ∑ t, |d t|)
  have hz : ∀ i, 0 ≤ z i := by
    rintro ((t | k) | u)
    · exact abs_nonneg _
    · exact hp k
    · exact sub_nonneg.mpr hd
  have hzt : (∑ i, z i) = B + 1 := by
    rw [mass]; change (∑ t, |d t|) + (∑ k, p k) + _ = _; dsimp [z, slack]; linarith
  have hzy (j : Fin (n + 1)) : (∑ i, F i j * z i) = b j := by
    refine Fin.cases ?_ (fun j => ?_) j
    · rw [normrow]; exact ht
    · rw [datarow]
      change (∑ t, A t j * (sgn t * |d t|)) + ∑ k, E k j * p k = y j
      simpa only [srep] using hy j
  have hB := (sum_nonneg (s := univ) fun t _ => abs_nonneg (d t)).trans hd
  obtain ⟨e, he, het, hey, hcard, himprove⟩ := sparse_mass_improves (n + 1) F C b (B + 1) (by linarith) z hz hzt hzy
  let x := fun t => sgn t * e (sig t)
  let u := fun k => e (err k)
  have hu : (∑ k, u k) = 1 := by simpa only [normrow, b, Fin.cons_zero, u] using hey 0
  have ha : (∑ t, |x t|) ≤ B := by
    simp only [x, abs_mul, sabs, one_mul, abs_of_nonneg (he _)]
    rw [mass] at het
    change (∑ k, e (err k)) = 1 at hu
    linarith [he slack]
  refine ⟨x, u, ha, fun k => he _, hu, fun j => ?_, ?_, fun f q hf hq hqt hqy => ?_⟩
  · simpa only [datarow, b, Fin.cons_succ, x, u] using hey j.succ
  · have eqcard : (univ.filter (fun i : I => e i ≠ 0)).card =
        (univ.filter (fun t => e (sig t) ≠ 0)).card + (univ.filter (fun k => u k ≠ 0)).card +
        (if e slack ≠ 0 then 1 else 0) := by
      change (univ.filter (fun i : (T ⊕ K) ⊕ Unit => e i ≠ 0)).card = _
      simp only [card_eq_sum_ones, sum_filter, Fintype.sum_sum_type, Fintype.sum_unique, sig, err, u, slack]
    have hsub : (univ.filter (fun t => x t ≠ 0)).card ≤ (univ.filter (fun t => e (sig t) ≠ 0)).card := by
      apply card_le_card
      intro t ht
      exact mem_filter.mpr ⟨mem_univ _, fun hz => (mem_filter.mp ht).2 (by simp [x, hz])⟩
    omega
  · have hbest := signed_polyhedral_weak_duality A y E c f B q hf hq hqt hqy w r s hr hw hs
    rw [objVal, objVal] at himprove
    change (∑ t, c t * (sgn t * |d t|)) ≤ ∑ t, c t * x t at himprove
    simp only [srep] at himprove
    exact hbest.trans (ho.symm.le.trans himprove)

/-- Under `n` coalition observations with correlated polyhedral error `E`, the sharp maximum of
any linear Shapley contrast is attained by a game-and-error pair with at most `n + 2` total active
Harsanyi dividends and error vertices. -/
theorem sparse_correlated_shapley_extremizer {ι K : Type*} [Fintype ι] [DecidableEq ι] [Fintype K]
    (n : ℕ) (S : Fin n → Finset ι) (y : Fin n → ℝ) (E : K → Fin n → ℝ) (a : ι → ℝ) (B : ℝ)
    (h : ∃ (g : Finset ι → ℝ) (p : K → ℝ), (∑ T, |mobiusSynergy g T|) ≤ B ∧
      (∀ k, 0 ≤ p k) ∧ (∑ k, p k) = 1 ∧ ∀ j, g (S j) + ∑ k, E k j * p k = y j) :
    ∃ (g : Finset ι → ℝ) (p : K → ℝ), (∑ T, |mobiusSynergy g T|) ≤ B ∧ (∀ k, 0 ≤ p k) ∧
      (∑ k, p k) = 1 ∧ (∀ j, g (S j) + ∑ k, E k j * p k = y j) ∧
      (univ.filter (fun T => mobiusSynergy g T ≠ 0)).card + (univ.filter (fun k => p k ≠ 0)).card ≤ n + 2 ∧
      ∀ (f : Finset ι → ℝ) (q : K → ℝ), (∑ T, |mobiusSynergy f T|) ≤ B → (∀ k, 0 ≤ q k) →
        (∑ k, q k) = 1 → (∀ j, f (S j) + ∑ k, E k j * q k = y j) →
        (∑ i, a i * shapleyValue f i) ≤ ∑ i, a i * shapleyValue g i := by
  classical
  let A := fun (T : Finset ι) (j : Fin n) => if T ⊆ S j then (1 : ℝ) else 0
  have readback (d : Finset ι → ℝ) (j : Fin n) : (∑ T, A T j * d T) = ∑ T ∈ (S j).powerset, d T := by
    simp only [A, ite_mul, one_mul, zero_mul, ← sum_filter]
    congr 1; ext T; simp
  have measure (f : Finset ι → ℝ) (j : Fin n) : (∑ T, A T j * mobiusSynergy f T) = f (S j) := by
    rw [readback, mobius_harsanyi_inversion]
  obtain ⟨f, p, hB, hp, ht, hy⟩ := h
  have good : ∃ (d : Finset ι → ℝ) (p : K → ℝ), (∑ T, |d T|) ≤ B ∧ (∀ k, 0 ≤ p k) ∧
      (∑ k, p k) = 1 ∧ ∀ j, (∑ T, A T j * d T) + ∑ k, E k j * p k = y j :=
    ⟨mobiusSynergy f, p, hB, hp, ht, fun j => by rw [measure, hy]⟩
  obtain ⟨d, q, hd, hq, hqt, hobs, hsize, hm⟩ :=
    sparse_signed_polyhedral_extremizer n A y E (contrastCoeff a) B good
  let g := fun S : Finset ι => ∑ T ∈ S.powerset, d T
  have hg T : mobiusSynergy g T = d T := (mobius_harsanyi_unique g d (fun _ => rfl) T).symm
  refine ⟨g, q, ?_, hq, hqt, fun j => ?_, ?_, fun f u hf hu hut huy => ?_⟩
  · simpa only [hg] using hd
  · simpa only [g, readback] using hobs j
  · simpa only [hg] using hsize
  · simpa only [shapley_contrast_expansion, hg] using hm (mobiusSynergy f) u hf hu hut
      (fun j => by rw [measure, huy])

/-- Under `n` exact coalition observations, the sharp maximum of any linear Shapley contrast is
attained by a game supported on at most `n + 1` nonzero Harsanyi dividends. -/
theorem sparse_exact_shapley_extremizer {ι : Type*} [Fintype ι] [DecidableEq ι]
    (n : ℕ) (S : Fin n → Finset ι) (y : Fin n → ℝ) (a : ι → ℝ) (B : ℝ)
    (h : ∃ g : Finset ι → ℝ, (∀ j, g (S j) = y j) ∧ (∑ T, |mobiusSynergy g T|) ≤ B) :
    ∃ g : Finset ι → ℝ, (∀ j, g (S j) = y j) ∧ (∑ T, |mobiusSynergy g T|) ≤ B ∧
      (univ.filter (fun T => mobiusSynergy g T ≠ 0)).card ≤ n + 1 ∧
      ∀ f : Finset ι → ℝ, (∀ j, f (S j) = y j) → (∑ T, |mobiusSynergy f T|) ≤ B →
        (∑ i, a i * shapleyValue f i) ≤ ∑ i, a i * shapleyValue g i := by
  classical
  obtain ⟨f, hf, hB⟩ := h
  let E := fun (_ : Unit) (_ : Fin n) => (0 : ℝ)
  have good : ∃ (g : Finset ι → ℝ) (p : Unit → ℝ), (∑ T, |mobiusSynergy g T|) ≤ B ∧
      (∀ k, 0 ≤ p k) ∧ (∑ k, p k) = 1 ∧ ∀ j, g (S j) + ∑ k, E k j * p k = y j :=
    ⟨f, fun _ => 1, hB, fun _ => zero_le_one, by simp, fun j => by simpa [E] using hf j⟩
  obtain ⟨g, p, hg, hp, ht, hy, hsize, hm⟩ := sparse_correlated_shapley_extremizer n S y E a B good
  have hunit : p () = 1 := by simpa using ht
  have hone : (univ.filter (fun k => p k ≠ 0)).card = 1 := by
    have h p' : p p' ≠ 0 := by cases p'; simp [hunit]
    simp [h]
  refine ⟨g, (by simpa [E] using hy), hg, (by omega), fun f hf hB => ?_⟩
  exact hm f (fun _ => 1) hB (fun _ => zero_le_one) (by simp) (fun j => by simpa [E] using hf j)

end SparseShapleyWitness

end StandaloneProofs.MechanisticInterpretability.PartialShapleyQueryDesignAndSparseWitnesses
