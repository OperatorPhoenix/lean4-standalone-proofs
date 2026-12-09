import Mathlib

/-!
# Möbius–Harsanyi Attribution, Selectope Collapse, Shared-Response Reconciliation & Shapley Duality

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
of finite-coalition attribution theory, Harsanyi–Möbius inversion, Shapley unfaithfulness floors,
selectope collapse, shared-carrier response reconciliation, and partial-observation Shapley duality:

1. **Part I — Exact Möbius–Harsanyi Inversion, Lower-Order Obstructions & Complete Gauge Interval:**
   - Exact zero-residual Möbius–Harsanyi inversion (`mobius_harsanyi_inversion`) and uniqueness
     (`mobius_harsanyi_unique`) on `Finset ι`, first- and second-difference recurrences
     (`mobiusSynergy_insert_recurrence`, `mobiusSynergy_twoFaceCurl_expansion`), and the Harsanyi
     fan expansion of every 2-face curl (`twoFaceCurl_eq_sum_mobiusSynergy`).
   - Uniform corner-error amplification (`mobiusSynergy_error_uniform`) and arbitrary-order
     lower-order approximation floors (`mobiusSynergy_lower_order_corner_error`).
   - Exact closed interval of any coalition member's allocation under all coalition-supported
     normalized sharing rules (`completeShare_supported`, `gauge_member_range_iff`,
     `gauge_positive_iff`, `gauge_negative_iff`).

2. **Part II — Hypercube 2-Face Discrete Hodge Bridge, Shapley Axioms & Impossibility Floors:**
   - Exact bridge equating any disjoint 2-face Harsanyi curl with the directed 4-cycle residue
     on the `2 × 2` square graph (`twoFaceCurl_eq_squareCycle_residue`,
     `twoFace_exact_iff_curl_zero`) and the 4-way flatness equivalence
     (`synergy_zero_iff_all_2faces_flat`).
   - All four Shapley axioms (`shapley_efficiency`, `shapley_linear`, `shapley_dummy`,
     `shapley_symmetry_perm`, `shapley_symmetry_swap`, `shapley_exact_for_additive`).
   - Simultaneous sharp `L²` (`R² / 4`), `L∞` (`|R| / 4`), and marginal-effect (`|R| / 2`)
     attribution-unfaithfulness floors with exact attainment
     (`additive_attribution_twoFace_l2_floor`, `additive_attribution_twoFace_linf_floor`,
     `additive_attribution_twoFace_floors_attained`, `additive_attribution_marginal_unfaithfulness`,
     `shapley_unfaithful_of_nonzero_curl`).

3. **Part III — Harsanyi–Shapley Selectope Collapse & Partial-Collapse Separation:**
   - Exact player-`i` selectope interval `[selectopeLower f i, selectopeUpper f i]`
     (`harsanyiSelectope_mem_iff`), closed-form width `selectopeWidth_eq_sum_abs`, and 2-face curl
     width floor (`selectopeWidth_ge_abs_twoFaceCurl`).
   - Five-way player-local selectope collapse `↔` characterizations
     (`player_local_selectope_collapse_iff_width_zero`, `_iff_higher_dividends_zero`,
     `_iff_twoFace_flat`, `_iff_twoFace_exact`, `_iff_constant_marginal`), global equivalence
     `universal_selectope_collapse_iff_additive`, and the 3-player `partialCollapseWitness`.

4. **Part IV — Shared-Carrier Response Reconciliation, `choose(n, 2)` Curl Telescoping & Hotspots:**
   - Shared-carrier minimum response (`SharedResponse`), nonnegativity and exact higher-order
     Möbius identity for the reconciliation gap (`gap_eq_higher_interactions`,
     `response_gap_eq_higher`), arbitrary-order pure interaction witness (`arbitrary_order_witness`),
     and modular-shift equivariance (`mobiusSynergy_shift_higher`, `shapleyValue_shift`).
   - Five-way `SharedResponse` conflict equivalence (`response_gap_univ_zero_iff_simultaneous_min`,
     `_iff_additive`, `_iff_higher_synergy_zero`, `_iff_all_2faces_flat`,
     `_iff_universal_selectope_collapse`) plus `zeroUnivGapAdversary` proving `SharedResponse` is
     essential.
   - Exact `choose(n, 2)` prefix-filtration 2-face curl telescoping
     (`gap_eq_sum_telescoping_twoFaceCurl`), positive 2-face curl hotspot law
     (`response_positive_gap_forces_positive_twoFaceCurl_hotspot`,
     `response_conflict_forces_selectope_width`, `response_conflict_forces_additive_linf_floor`),
     sharpness witness `pairCountFn`, and the exact 3-player `conflictResponse` witness
     (`negative_dividend_with_positive_gap`, `conflictResponse_shapley_0`,
     `conflictResponse_selectopeWidth_0`).

5. **Part V — Incomplete-Observation & Polyhedral-Uncertainty Shapley Contrast Duality:**
   - Exact attained upper and lower endpoints for linear Shapley contrasts from downset +
     grand-coalition observations under an `ℓ¹` hidden-dividend budget (`signed_mass_support`,
     `signed_partial_shapley_max`, `signed_partial_shapley_min`).
   - Constructive finite Farkas affine alternative (`affine_farkas`), strong duality for arbitrary
     coalition query rosters (`signed_fiber_dual`, `arbitrary_coalition_contrast`), and strong
     duality under correlated polyhedral measurement uncertainty (`signed_polyhedral_error_dual`,
     `polyhedral_error_shapley_dual`).

## Prior Art & Attribution
- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Prior Art:**
  - Lloyd S. Shapley (1953), *"A Value for n-Person Games"*, *Contributions to the Theory of Games*
    Vol. II, Annals of Mathematics Studies 28, pp. 307–317 — Shapley value and its four
    characterizing axioms.
  - John C. Harsanyi (1963), *"A Simplified Bargaining Model for the n-Person Cooperative Game"*,
    *International Economic Review* 4(2), pp. 194–220 — Harsanyi dividends (Möbius transform on the
    Boolean subset lattice `2^N`).
  - Peter L. Hammer, Uri N. Peled, and S. Sorensen (1977), *"Pseudo-Boolean functions and game
    theory. I. Core elements and Shapley value"*, *Cahiers du Centre d'Études de Recherche
    Opérationnelle* 19, pp. 159–176 — introduced the selectope (Harsanyi set).
  - Peter L. Hammer and Ron Holzman (1992), *"Approximations of pseudo-Boolean functions;
    applications to game theory"*, *Zeitschrift für Operations Research* 36, pp. 3–21 — best
    linear/additive approximations of set functions.
  - Michel Grabisch and Marc Roubens (1999), *"An axiomatic approach to the concept of interaction
    among players in cooperative games"*, *International Journal of Game Theory* 28, pp. 547–565 —
    axiomatic coalition interaction indices via Möbius inversion.
  - Jean Derks, Hans Haller, and Hans Peters (2000), *"The selectope for cooperative games"*,
    *International Journal of Game Theory* 29(1), pp. 23–38 — selectope characterization and
    relation to sharing rules.
  - Scott M. Lundberg and Su-In Lee (NeurIPS 2017), *"A Unified Approach to Interpreting Model
    Predictions"* — SHAP feature attribution framework.
  - Mukund Sundararajan and Amir Najmi (ICML 2020), *"The Many Shapley Values for Model
    Explanation"* — multiplicity and operational ambiguity of Shapley attributions in ML.

## Scope & Non-Claims
- Applies to arbitrary finite set functions `f : Finset ι → ℝ` (e.g., intervention/ablation
  readouts on finite component rosters).
- The `L²`/`L∞` attribution-unfaithfulness floors and selectope-width bounds apply to *all* purely
  additive surrogate predictors `g(U) = c + ∑_{i ∈ U} a_i` (including Shapley/SHAP values); they do
  not rule out higher-order (`k ≥ 2`) polynomial or interaction-index surrogates, nor do they
  address sampling variance of Monte Carlo Shapley estimators.
- Partial-observation and polyhedral-uncertainty duality theorems characterize exact worst-case
  contrast intervals under deterministic `ℓ¹` dividend-mass budgets and finite convex error hulls;
  they do not assert statistical confidence intervals under stochastic sampling noise.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.MobiusHarsanyiAttributionAndSharedResponseReconciliation

open scoped BigOperators
open Finset

/-! ## Part I — Exact Möbius–Harsanyi Inversion, Lower-Order Obstructions & Complete Gauge Interval -/

section MobiusHarsanyi

variable {ι : Type*} [DecidableEq ι]

/-- Harsanyi dividend (Boolean Möbius coefficient / synergy) of a set function `f : Finset ι → ℝ`
on subset `T`: `Δ_f(T) = ∑_{U ⊆ T} (-1)^(|T| - |U|) f(U)`. -/
def mobiusSynergy (f : Finset ι → ℝ) (T : Finset ι) : ℝ :=
  ∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * f U

/-- Alternating 2-face four-corner Harsanyi curl on `(S, S ∪ {b}, S ∪ {a}, S ∪ {a, b})`:
`f(S ∪ {a, b}) - f(S ∪ {a}) - f(S ∪ {b}) + f(S)`. -/
def twoFaceCurl (f : Finset ι → ℝ) (S : Finset ι) (a b : ι) : ℝ :=
  f (insert a (insert b S)) - f (insert a S) - f (insert b S) + f S

/-- A set function `f : Finset ι → ℝ` is purely additive if it decomposes as a baseline `c` plus
per-site additive effects `∑_{i ∈ S} a_i`. -/
def IsAdditiveSetFn (f : Finset ι → ℝ) : Prop :=
  ∃ (c : ℝ) (a : ι → ℝ), ∀ S : Finset ι, f S = c + ∑ i ∈ S, a i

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

/-- Alternating powerset cardinality sum: `∑_{V ⊆ A} (-1)^|V| = 1` if `A = ∅`, else `0`. -/
theorem sum_powerset_neg_one_pow (A : Finset ι) :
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
theorem mobiusSynergy_empty (f : Finset ι → ℝ) :
    mobiusSynergy f ∅ = f ∅ := by
  simp [mobiusSynergy]

theorem mobiusSynergy_singleton (f : Finset ι → ℝ) (a : ι) :
    mobiusSynergy f {a} = f {a} - f ∅ := by
  unfold mobiusSynergy
  have hpow : ({a} : Finset ι).powerset = {∅, {a}} := by
    ext U; simp [Finset.mem_powerset, Finset.subset_singleton_iff]
  rw [hpow, Finset.sum_pair (Finset.singleton_ne_empty a).symm]; simp; ring

omit [DecidableEq ι] in
/-- Linearity of the Möbius–Harsanyi synergy operator. -/
theorem mobiusSynergy_linear (α β : ℝ) (f g : Finset ι → ℝ) (T : Finset ι) :
    mobiusSynergy (fun S => α * f S + β * g S) T =
      α * mobiusSynergy f T + β * mobiusSynergy g T := by
  unfold mobiusSynergy
  rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun _ _ => by ring

omit [DecidableEq ι] in
theorem mobiusSynergy_add (f g : Finset ι → ℝ) (T : Finset ι) :
    mobiusSynergy (fun U => f U + g U) T = mobiusSynergy f T + mobiusSynergy g T := by
  simpa using mobiusSynergy_linear 1 1 f g T

omit [DecidableEq ι] in
theorem mobiusSynergy_sub (f g : Finset ι → ℝ) (T : Finset ι) :
    mobiusSynergy (fun U => f U - g U) T = mobiusSynergy f T - mobiusSynergy g T := by
  have h := mobiusSynergy_linear 1 (-1) f g T
  simpa [sub_eq_add_neg] using h

omit [DecidableEq ι] in
theorem mobiusSynergy_weighted {B : Type*} (s : Finset B) (w : B → ℝ)
    (g : B → Finset ι → ℝ) (T : Finset ι) :
    mobiusSynergy (fun U => ∑ b ∈ s, w b * g b U) T =
      ∑ b ∈ s, w b * mobiusSynergy (g b) T := by
  simp only [mobiusSynergy, mul_sum]
  rw [sum_comm]
  refine sum_congr rfl fun b _ => sum_congr rfl fun U _ => by ring

/-- **First-Difference Recurrence for Möbius–Harsanyi Synergy:**
Adding a fresh site `a ∉ T` replaces `f` by its discrete marginal derivative
`U ↦ f (insert a U) - f U`. -/
theorem mobiusSynergy_insert_recurrence (f : Finset ι → ℝ) {a : ι} {T : Finset ι} (ha : a ∉ T) :
    mobiusSynergy f (insert a T) = mobiusSynergy (fun U => f (insert a U) - f U) T := by
  unfold mobiusSynergy
  rw [sum_powerset_insert_aux ha, add_comm, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun U hU => ?_
  have hUT : U ⊆ T := Finset.mem_powerset.mp hU
  have hle : U.card ≤ T.card := Finset.card_le_card hUT
  have hcT : (insert a T).card = T.card + 1 := Finset.card_insert_of_notMem ha
  have hcU : (insert a U).card = U.card + 1 := Finset.card_insert_of_notMem (fun h => ha (hUT h))
  rw [show (insert a T).card - (insert a U).card = T.card - U.card by omega,
    show (insert a T).card - U.card = (T.card - U.card) + 1 by omega, pow_succ]; ring

theorem mobiusSynergy_pair (f : Finset ι → ℝ) {a b : ι} (hab : a ≠ b) :
    mobiusSynergy f {a, b} = twoFaceCurl f ∅ a b := by
  rw [mobiusSynergy_insert_recurrence f (by simp [hab]), mobiusSynergy_singleton]
  unfold twoFaceCurl; simp; ring

/-- **Exact Zero-Residual Möbius–Harsanyi Inversion on `Finset ι`:**
Every set function `f : Finset ι → ℝ` is identically the sum of its Harsanyi synergies over all
subsets `T ⊆ S`. -/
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

/-- Zero-residual phrasing of Möbius–Harsanyi inversion. -/
theorem mobius_harsanyi_residual_zero (f : Finset ι → ℝ) (S : Finset ι) :
    f S - ∑ T ∈ S.powerset, mobiusSynergy f T = 0 := by
  rw [mobius_harsanyi_inversion, sub_self]

/-- **Uniqueness of the Möbius–Harsanyi Synergy Fan:**
If any synergy assignment `g : Finset ι → ℝ` reconstructs `f` on every subset `S`, then `g`
equals `mobiusSynergy f` identically. -/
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

/-- **Second-Difference Recurrence (Exact Möbius–Curl Identity):**
For any distinct sites `a ≠ b` outside `T`, `mobiusSynergy f (insert a (insert b T))` is the exact
Möbius transform of the 2-face curl `U ↦ twoFaceCurl f U a b`. -/
theorem mobiusSynergy_twoFaceCurl_expansion (f : Finset ι → ℝ) {a b : ι} {T : Finset ι}
    (ha : a ∉ T) (hb : b ∉ T) (hab : a ≠ b) :
    mobiusSynergy f (insert a (insert b T)) = mobiusSynergy (fun U => twoFaceCurl f U a b) T := by
  rw [mobiusSynergy_insert_recurrence f (by simp [Finset.mem_insert, hab, ha]),
    mobiusSynergy_insert_recurrence _ hb]
  unfold mobiusSynergy twoFaceCurl; exact Finset.sum_congr rfl fun _ _ => by ring

/-- **Exact Harsanyi Fan Expansion of Every 2-Face Curl:**
Every 2-face four-corner curl `twoFaceCurl f S a b` is identically the sum of all higher-order
Harsanyi synergies `mobiusSynergy f (insert a (insert b T))` over `T ⊆ S`. -/
theorem twoFaceCurl_eq_sum_mobiusSynergy (f : Finset ι → ℝ) {S : Finset ι} {a b : ι}
    (ha : a ∉ S) (hb : b ∉ S) (hab : a ≠ b) :
    twoFaceCurl f S a b = ∑ T ∈ S.powerset, mobiusSynergy f (insert a (insert b T)) := by
  rw [← mobius_harsanyi_inversion (fun U => twoFaceCurl f U a b) S]
  refine Finset.sum_congr rfl fun T hT => ?_
  have hTS := Finset.mem_powerset.mp hT
  exact (mobiusSynergy_twoFaceCurl_expansion f (fun h => ha (hTS h)) (fun h => hb (hTS h)) hab).symm

omit [DecidableEq ι] in
/-- Each corner enters `mobiusSynergy` with coefficient `±1`. -/
theorem mobiusSynergy_abs_le (f : Finset ι → ℝ) (T : Finset ι) :
    |mobiusSynergy f T| ≤ ∑ U ∈ T.powerset, |f U| := by
  simpa only [mobiusSynergy, abs_mul, abs_pow, abs_neg, abs_one, one_pow, one_mul] using
    (Finset.abs_sum_le_sum_abs (fun U => (-1 : ℝ) ^ (T.card - U.card) * f U) T.powerset)

omit [DecidableEq ι] in
theorem mobiusSynergy_error_bound (f g width : Finset ι → ℝ) (T : Finset ι)
    (contact : ∀ U ⊆ T, |f U - g U| ≤ width U) :
    |mobiusSynergy f T - mobiusSynergy g T| ≤ ∑ U ∈ T.powerset, width U := by
  rw [← mobiusSynergy_sub]
  exact (mobiusSynergy_abs_le _ T).trans
    (sum_le_sum fun U hU => contact U (mem_powerset.mp hU))

omit [DecidableEq ι] in
/-- Uniform corner error amplification: `|Δ_f(T) - Δ_g(T)| ≤ 2^|T| ε`. -/
theorem mobiusSynergy_error_uniform (f g : Finset ι → ℝ) (T : Finset ι) (ε : ℝ)
    (contact : ∀ U ⊆ T, |f U - g U| ≤ ε) :
    |mobiusSynergy f T - mobiusSynergy g T| ≤ (2 : ℝ) ^ T.card * ε := by
  simpa [card_powerset] using mobiusSynergy_error_bound f g (fun _ => ε) T contact

omit [DecidableEq ι] in
/-- Some corner in `T.powerset` pays at least `|Δ_f(T) - Δ_g(T)| / 2^|T|`. -/
theorem mobiusSynergy_corner_error (f g : Finset ι → ℝ) (T : Finset ι) :
    ∃ U ⊆ T, |mobiusSynergy f T - mobiusSynergy g T| / (2 : ℝ) ^ T.card ≤ |f U - g U| := by
  classical
  obtain ⟨U, hU, largest⟩ := T.powerset.exists_max_image (fun U => |f U - g U|)
    ⟨∅, mem_powerset.mpr (empty_subset T)⟩
  have bound := mobiusSynergy_error_uniform f g T |f U - g U|
    (fun V hV => largest V (mem_powerset.mpr hV))
  exact ⟨U, mem_powerset.mp hU, (div_le_iff₀ (by positivity)).mpr (by
    simpa only [mul_comm] using bound)⟩

/-- A component ignoring a site `i ∉ T` has zero Möbius synergy on `insert i T`. -/
theorem mobiusSynergy_zero_of_independent (g : Finset ι → ℝ) (T : Finset ι) (i : ι)
    (hi : i ∉ T) (ignore : ∀ U ⊆ T, g (insert i U) = g U) :
    mobiusSynergy g (insert i T) = 0 := by
  rw [mobiusSynergy_insert_recurrence g hi]
  refine Finset.sum_eq_zero fun U hU => ?_
  dsimp only
  rw [ignore U (mem_powerset.mp hU), sub_self, mul_zero]

/-- Removing any library of lower-order explanations (each ignoring some site in `T`) preserves
`mobiusSynergy f T` identically. -/
theorem mobiusSynergy_sub_lower_order {B : Type*} (parts : Finset B)
    (f : Finset ι → ℝ) (h : B → Finset ι → ℝ) (T : Finset ι)
    (lower_order : ∀ b ∈ parts, ∃ i ∈ T, ∀ U ⊆ T.erase i, h b (insert i U) = h b U) :
    mobiusSynergy (fun U => f U - ∑ b ∈ parts, h b U) T = mobiusSynergy f T := by
  rw [mobiusSynergy_sub]
  have linear := mobiusSynergy_weighted parts (fun _ => (1 : ℝ)) h T
  simp only [one_mul] at linear
  rw [linear]
  have zero : (∑ b ∈ parts, mobiusSynergy (h b) T) = 0 := by
    apply sum_eq_zero
    intro b hb
    obtain ⟨i, hi, ignore⟩ := lower_order b hb
    rw [← insert_erase hi]
    exact mobiusSynergy_zero_of_independent _ _ i (by simp) ignore
  rw [zero, sub_zero]

/-- Arbitrary-order `L∞` lower-order approximation floor: any sum of components each ignoring some
site of `T` pays corner error at least `|mobiusSynergy f T| / 2^|T|`. -/
theorem mobiusSynergy_lower_order_corner_error {B : Type*} (parts : Finset B)
    (f : Finset ι → ℝ) (h : B → Finset ι → ℝ) (T : Finset ι)
    (lower_order : ∀ b ∈ parts, ∃ i ∈ T, ∀ U ⊆ T.erase i, h b (insert i U) = h b U) :
    ∃ U ⊆ T, |mobiusSynergy f T| / (2 : ℝ) ^ T.card ≤ |f U - ∑ b ∈ parts, h b U| := by
  have bound := mobiusSynergy_corner_error f (fun U => ∑ b ∈ parts, h b U) T
  rwa [← mobiusSynergy_sub, mobiusSynergy_sub_lower_order parts f h T lower_order] at bound

theorem mobiusSynergy_const_nonempty (c : ℝ) (T : Finset ι) (hT : T.Nonempty) :
    mobiusSynergy (fun _ => c) T = 0 := by
  obtain ⟨i, hi⟩ := hT
  rw [← insert_erase hi]
  exact mobiusSynergy_zero_of_independent _ _ i (by simp) (fun _ _ => rfl)

end MobiusHarsanyi

section DividendAllocationGauge

variable {I T : Type*} [Fintype I] [Fintype T]

/-- Efficiency of any normalized sharing rule distributing dividends `d : T → ℝ` across `I`. -/
theorem gauge_efficiency (d : T → ℝ) (a : T → I → ℝ) (ha : ∀ t, ∑ i, a t i = 1) :
    (∑ i, ∑ t, a t i * d t) = ∑ t, d t := by
  rw [sum_comm]
  refine sum_congr rfl fun t _ => ?_
  rw [← sum_mul, ha, one_mul]

/-- Allocated coordinate of one member with baseline `b`, dividends `d`, and share vector `s`. -/
def gaugeCoordinate (b : ℝ) (d s : T → ℝ) : ℝ := b + ∑ t, s t * d t

/-- Minimum attainable coordinate over `[0, 1]^T`. -/
def gaugeLower (b : ℝ) (d : T → ℝ) : ℝ := b + ∑ t, min 0 (d t)

/-- Maximum attainable coordinate over `[0, 1]^T`. -/
def gaugeUpper (b : ℝ) (d : T → ℝ) : ℝ := b + ∑ t, max 0 (d t)

noncomputable def lowShare (d : T → ℝ) (t : T) : ℝ := by
  classical exact if d t < 0 then 1 else 0

noncomputable def highShare (d : T → ℝ) (t : T) : ℝ := by
  classical exact if d t < 0 then 0 else 1

omit [Fintype T] in
theorem lowShare_valid (d : T → ℝ) (t : T) : 0 ≤ lowShare d t ∧ lowShare d t ≤ 1 := by
  classical unfold lowShare; split_ifs <;> norm_num

omit [Fintype T] in
theorem highShare_valid (d : T → ℝ) (t : T) : 0 ≤ highShare d t ∧ highShare d t ≤ 1 := by
  classical unfold highShare; split_ifs <;> norm_num

theorem gaugeCoordinate_bounds (b : ℝ) (d s : T → ℝ) (hs : ∀ t, 0 ≤ s t ∧ s t ≤ 1) :
    gaugeLower b d ≤ gaugeCoordinate b d s ∧ gaugeCoordinate b d s ≤ gaugeUpper b d := by
  have h : ∀ t, min 0 (d t) ≤ s t * d t ∧ s t * d t ≤ max 0 (d t) := fun t => by
    by_cases hd : 0 ≤ d t
    · rw [min_eq_left hd, max_eq_right hd]
      exact ⟨mul_nonneg (hs t).1 hd, by nlinarith [(hs t).2]⟩
    · have hn := le_of_lt (lt_of_not_ge hd)
      rw [min_eq_right hn, max_eq_left hn]
      exact ⟨by nlinarith [(hs t).1, (hs t).2], by nlinarith [(hs t).1, (hs t).2]⟩
  exact ⟨add_le_add le_rfl (sum_le_sum fun t _ => (h t).1),
    add_le_add le_rfl (sum_le_sum fun t _ => (h t).2)⟩

theorem lowShare_attains (b : ℝ) (d : T → ℝ) :
    gaugeCoordinate b d (lowShare d) = gaugeLower b d := by
  classical
  unfold gaugeCoordinate gaugeLower
  congr 1
  refine sum_congr rfl fun t _ => ?_
  by_cases h : d t < 0
  · simp [lowShare, h, min_eq_right h.le]
  · simp [lowShare, h, min_eq_left (le_of_not_gt h)]

theorem highShare_attains (b : ℝ) (d : T → ℝ) :
    gaugeCoordinate b d (highShare d) = gaugeUpper b d := by
  classical
  unfold gaugeCoordinate gaugeUpper
  congr 1
  refine sum_congr rfl fun t _ => ?_
  by_cases h : d t < 0
  · simp [highShare, h, max_eq_left h.le]
  · simp [highShare, h, max_eq_right (le_of_not_gt h)]

theorem gaugeCoordinate_interpolate (b : ℝ) (d s z : T → ℝ) (q : ℝ) :
    gaugeCoordinate b d (fun t => (1 - q) * s t + q * z t) =
      (1 - q) * gaugeCoordinate b d s + q * gaugeCoordinate b d z := by
  unfold gaugeCoordinate
  simp_rw [add_mul, mul_assoc]
  rw [sum_add_distrib, ← mul_sum, ← mul_sum]
  ring

/-- Every value in `[gaugeLower b d, gaugeUpper b d]` is attained by a valid share vector `s`. -/
theorem gaugeCoordinate_range_iff (b : ℝ) (d : T → ℝ) (v : ℝ) :
    (∃ s, (∀ t, 0 ≤ s t ∧ s t ≤ 1) ∧ gaugeCoordinate b d s = v) ↔
      gaugeLower b d ≤ v ∧ v ≤ gaugeUpper b d := by
  constructor
  · rintro ⟨s, hs, rfl⟩
    exact gaugeCoordinate_bounds b d s hs
  · intro hv
    by_cases he : gaugeUpper b d = gaugeLower b d
    · refine ⟨lowShare d, lowShare_valid d, ?_⟩
      rw [lowShare_attains]; linarith
    · have hd : 0 < gaugeUpper b d - gaugeLower b d := by
        have h := gaugeCoordinate_bounds b d (lowShare d) (lowShare_valid d)
        rw [lowShare_attains] at h
        exact sub_pos.mpr (lt_of_le_of_ne h.2 (Ne.symm he))
      let q := (v - gaugeLower b d) / (gaugeUpper b d - gaugeLower b d)
      have hq0 : 0 ≤ q := div_nonneg (sub_nonneg.mpr hv.1) hd.le
      have hq1 : q ≤ 1 := (div_le_one hd).mpr (by linarith)
      refine ⟨fun t => (1 - q) * lowShare d t + q * highShare d t, ?_, ?_⟩
      · intro t
        have hl := lowShare_valid d t
        have hh := highShare_valid d t
        exact ⟨add_nonneg (mul_nonneg (sub_nonneg.mpr hq1) hl.1) (mul_nonneg hq0 hh.1), by
          nlinarith [mul_nonneg (sub_nonneg.mpr hq1) (sub_nonneg.mpr hl.2),
            mul_nonneg hq0 (sub_nonneg.mpr hh.2)]⟩
      · rw [gaugeCoordinate_interpolate, lowShare_attains, highShare_attains]
        dsimp [q]; field_simp; nlinarith

theorem gauge_positive_iff (b : ℝ) (d : T → ℝ) :
    (∀ s : T → ℝ, (∀ t, 0 ≤ s t ∧ s t ≤ 1) → 0 < gaugeCoordinate b d s) ↔
      0 < gaugeLower b d := by
  constructor
  · intro h
    simpa only [lowShare_attains] using h (lowShare d) (lowShare_valid d)
  · intro h s hs
    exact lt_of_lt_of_le h (gaugeCoordinate_bounds b d s hs).1

theorem gauge_negative_iff (b : ℝ) (d : T → ℝ) :
    (∀ s : T → ℝ, (∀ t, 0 ≤ s t ∧ s t ≤ 1) → gaugeCoordinate b d s < 0) ↔
      gaugeUpper b d < 0 := by
  constructor
  · intro h
    simpa only [highShare_attains] using h (highShare d) (highShare_valid d)
  · intro h s hs
    exact lt_of_le_of_lt (gaugeCoordinate_bounds b d s hs).2 h

variable [DecidableEq I]

/-- Coalition-supported extension of a single-member share vector `s` by assigning `1 - s t` to a
distinguished co-member `other t` of each incident coalition. -/
def completeShare (i : I) (other : T → I) (s : T → ℝ) (t : T) (j : I) : ℝ :=
  (if j = i then s t else 0) + (if j = other t then 1 - s t else 0)

omit [Fintype T] in
theorem completeShare_normalized (i : I) (other : T → I) (s : T → ℝ) (t : T) :
    ∑ j, completeShare i other s t j = 1 := by
  simp [completeShare, sum_add_distrib]

omit [Fintype I] [Fintype T] in
theorem completeShare_at_member (i : I) (other : T → I) (s : T → ℝ)
    (h : ∀ t, other t ≠ i) (t : T) : completeShare i other s t i = s t := by
  simp [completeShare, Ne.symm (h t)]

omit [Fintype I] [Fintype T] in
theorem completeShare_nonneg (i : I) (other : T → I) (s : T → ℝ)
    (hs : ∀ t, 0 ≤ s t ∧ s t ≤ 1) (t : T) (j : I) :
    0 ≤ completeShare i other s t j := by
  unfold completeShare
  split_ifs <;> linarith [(hs t).1, (hs t).2]

omit [Fintype I] [Fintype T] in
theorem completeShare_supported (i : I) (other : T → I) (s : T → ℝ)
    (members : T → Finset I) (hi : ∀ t, i ∈ members t)
    (ho : ∀ t, other t ∈ members t) (t : T) (j : I) (hj : j ∉ members t) :
    completeShare i other s t j = 0 := by
  have hji : j ≠ i := fun h => hj (h ▸ hi t)
  have hjo : j ≠ other t := fun h => hj (h ▸ ho t)
  simp [completeShare, hji, hjo]

/-- Exact range of one member's payoff over all complete coalition-supported normalized gauges. -/
theorem gauge_member_range_iff (i : I) (other : T → I) (members : T → Finset I)
    (hi : ∀ t, i ∈ members t) (ho : ∀ t, other t ∈ members t)
    (hne : ∀ t, other t ≠ i) (b : ℝ) (d : T → ℝ) (v : ℝ) :
    (∃ a : T → I → ℝ,
      (∀ t j, 0 ≤ a t j) ∧ (∀ t, ∑ j, a t j = 1) ∧
      (∀ t j, j ∉ members t → a t j = 0) ∧
      b + ∑ t, a t i * d t = v) ↔ gaugeLower b d ≤ v ∧ v ≤ gaugeUpper b d := by
  constructor
  · rintro ⟨a, hp, hn, _, hv⟩
    apply (gaugeCoordinate_range_iff b d v).mp
    refine ⟨fun t => a t i, fun t => ⟨hp t i, ?_⟩, hv⟩
    have h := single_le_sum (fun j (_ : j ∈ univ) => hp t j) (mem_univ i)
    rwa [hn] at h
  · intro hv
    obtain ⟨s, hs, he⟩ := (gaugeCoordinate_range_iff b d v).mpr hv
    refine ⟨completeShare i other s, completeShare_nonneg i other s hs,
      completeShare_normalized i other s, completeShare_supported i other s members hi ho, ?_⟩
    simpa only [gaugeCoordinate, completeShare_at_member i other s hne] using he

end DividendAllocationGauge

/-! ## Part II — Hypercube 2-Face Discrete Hodge Bridge, Shapley Axioms & Impossibility Floors -/

section DiscreteSquareHodge

/-- Minimal finite directed multigraph for discrete 1-cochain exactness on hypercube 2-faces. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

/-- Discrete gradient / coboundary operator `(d0 G φ) e = φ (tgt e) - φ (src e)`. -/
def d0 {V E : Type*} (G : DirGraph V E) (φ : V → ℝ) (e : E) : ℝ :=
  φ (G.tgt e) - φ (G.src e)

/-- A 1-cochain `ω : E → ℝ` is exact if `ω = d0 G φ` for some 0-cochain potential `φ : V → ℝ`. -/
def IsExact {V E : Type*} (G : DirGraph V E) (ω : E → ℝ) : Prop :=
  ∃ φ : V → ℝ, ω = d0 G φ

/-- Oriented step evaluation along an edge. -/
def stepEval {E : Type*} (ω : E → ℝ) (step : E × Bool) : ℝ :=
  if step.2 then ω step.1 else -ω step.1

/-- Path integral (walk sum) of a 1-cochain along an oriented edge list. -/
def walkSum {E : Type*} (ω : E → ℝ) : List (E × Bool) → ℝ
  | [] => 0
  | s :: rest => stepEval ω s + walkSum ω rest

/-- Directed 4-cycle graph on the `2 × 2` square:
`0 : (0,0) → (0,1)`, `1 : (0,1) → (1,1)`, `2 : (1,1) → (1,0)`, `3 : (1,0) → (0,0)`. -/
def squareGraph : DirGraph (Fin 2 × Fin 2) (Fin 4) where
  src
    | ⟨0, _⟩ => (0, 0)
    | ⟨1, _⟩ => (0, 1)
    | ⟨2, _⟩ => (1, 1)
    | ⟨3, _⟩ => (1, 0)
  tgt
    | ⟨0, _⟩ => (0, 1)
    | ⟨1, _⟩ => (1, 1)
    | ⟨2, _⟩ => (1, 0)
    | ⟨3, _⟩ => (0, 0)

/-- The canonical closed 4-cycle `(0,0) → (0,1) → (1,1) → (1,0) → (0,0)`. -/
def squareCycle : List (Fin 4 × Bool) :=
  [(0, true), (1, true), (2, true), (3, true)]

/-- Alternating 1-cochain on `squareGraph` induced by a four-corner field `h : Fin 2 → Fin 2 → ℝ`. -/
def squareCochain (h : Fin 2 → Fin 2 → ℝ) : Fin 4 → ℝ
  | ⟨0, _⟩ => h 0 0
  | ⟨1, _⟩ => -h 0 1
  | ⟨2, _⟩ => h 1 1
  | ⟨3, _⟩ => -h 1 0

/-- Four-corner subset embedding of a hypercube 2-face `(S, a, b)` into `Fin 2 → Fin 2 → Finset ι`. -/
def faceSet {ι : Type*} [DecidableEq ι] (S : Finset ι) (a b : ι) (i j : Fin 2) : Finset ι :=
  match i, j with
  | ⟨0, _⟩, ⟨0, _⟩ => S
  | ⟨0, _⟩, ⟨1, _⟩ => insert b S
  | ⟨1, _⟩, ⟨0, _⟩ => insert a S
  | ⟨1, _⟩, ⟨1, _⟩ => insert a (insert b S)

/-- Four-corner `Fin 2 → Fin 2 → ℝ` restriction of `f` to `faceSet S a b`. -/
def faceField {ι : Type*} [DecidableEq ι] (f : Finset ι → ℝ) (S : Finset ι) (a b : ι)
    (i j : Fin 2) : ℝ :=
  f (faceSet S a b i j)

/-- Exact 4-cycle residue equals the alternating four-corner interaction. -/
theorem squareCycle_residue_eq_four_corner (h : Fin 2 → Fin 2 → ℝ) :
    walkSum (squareCochain h) squareCycle = h 1 1 - h 0 1 - h 1 0 + h 0 0 := by
  simp only [squareCycle, walkSum, stepEval, ↓reduceIte, squareCochain]
  ring

/-- Any exact 1-cochain on `squareGraph` has zero 4-cycle residue. -/
theorem exact_squareCycle_zero {ω : Fin 4 → ℝ} (h : IsExact squareGraph ω) :
    walkSum ω squareCycle = 0 := by
  rcases h with ⟨φ, rfl⟩
  simp only [squareCycle, walkSum, stepEval, ↓reduceIte, d0, squareGraph]
  ring

/-- Explicit 0-cochain potential witnessing that every additive four-corner field `l i + r j`
induces an exact 1-cochain on `squareGraph`. -/
def additiveSquarePotential (l r : Fin 2 → ℝ) : Fin 2 × Fin 2 → ℝ
  | (0, 0) => 0
  | (0, 1) => l 0 + r 0
  | (1, 1) => r 0 - r 1
  | (1, 0) => l 1 + r 0

theorem additive_squareCochain_eq_d0 (l r : Fin 2 → ℝ) :
    squareCochain (fun i j => l i + r j) = d0 squareGraph (additiveSquarePotential l r) := by
  funext e
  fin_cases e <;> simp [squareCochain, d0, squareGraph, additiveSquarePotential] <;> ring

/-- Exact 3-way characterization on the `2 × 2` square: additivity ↔ exactness ↔ zero 4-cycle residue. -/
theorem square_additive_iff_exact_iff_zero_residue (h : Fin 2 → Fin 2 → ℝ) :
    ((∃ l r : Fin 2 → ℝ, ∀ i j, h i j = l i + r j) ↔ IsExact squareGraph (squareCochain h)) ∧
    (IsExact squareGraph (squareCochain h) ↔ h 1 1 - h 0 1 - h 1 0 + h 0 0 = 0) := by
  have h1 : (∃ l r : Fin 2 → ℝ, ∀ i j, h i j = l i + r j) →
      IsExact squareGraph (squareCochain h) := by
    rintro ⟨l, r, hlr⟩
    have heq : h = fun i j => l i + r j := funext fun i => funext fun j => hlr i j
    rw [heq]
    exact ⟨additiveSquarePotential l r, additive_squareCochain_eq_d0 l r⟩
  have h2 : IsExact squareGraph (squareCochain h) → h 1 1 - h 0 1 - h 1 0 + h 0 0 = 0 := by
    intro hex
    rw [← squareCycle_residue_eq_four_corner h]
    exact exact_squareCycle_zero hex
  have h3 : h 1 1 - h 0 1 - h 1 0 + h 0 0 = 0 →
      ∃ l r : Fin 2 → ℝ, ∀ i j, h i j = l i + r j := by
    intro hz
    refine ⟨fun i => if i = 0 then h 0 0 else h 1 0,
      fun j => if j = 0 then 0 else h 0 1 - h 0 0, fun i j => ?_⟩
    fin_cases i <;> fin_cases j <;> (simp; try linarith)
  exact ⟨⟨h1, fun hex => h3 (h2 hex)⟩, ⟨h2, fun hz => h1 (h3 hz)⟩⟩

/-- **Sharp Quantitative `L²` Obstruction on the `2 × 2` Square:**
Any additive approximation `l i + r j` to a four-corner field `h` pays total squared error at
least `(h 1 1 - h 0 1 - h 1 0 + h 0 0)^2 / 4`. -/
theorem squareCochain_min_l2_lower (h : Fin 2 → Fin 2 → ℝ) (l r : Fin 2 → ℝ) :
    (h 1 1 - h 0 1 - h 1 0 + h 0 0) ^ 2 / 4 ≤
      (h 0 0 - (l 0 + r 0)) ^ 2 + (h 0 1 - (l 0 + r 1)) ^ 2 +
      (h 1 0 - (l 1 + r 0)) ^ 2 + (h 1 1 - (l 1 + r 1)) ^ 2 := by
  set e00 := h 0 0 - (l 0 + r 0)
  set e01 := h 0 1 - (l 0 + r 1)
  set e10 := h 1 0 - (l 1 + r 0)
  set e11 := h 1 1 - (l 1 + r 1)
  have hsum : h 1 1 - h 0 1 - h 1 0 + h 0 0 = e11 - e01 - e10 + e00 := by
    dsimp [e00, e01, e10, e11]; ring
  rw [hsum]
  nlinarith [sq_nonneg (e11 + e01), sq_nonneg (e11 + e10), sq_nonneg (e11 - e00),
    sq_nonneg (e01 - e10), sq_nonneg (e01 + e00), sq_nonneg (e10 + e00)]

/-- **Bridge to `squareCycle`:** The alternating 4-cycle residue of `faceField f S a b` on
`squareGraph` is identically `twoFaceCurl f S a b`. -/
theorem twoFaceCurl_eq_squareCycle_residue {ι : Type*} [DecidableEq ι]
    (f : Finset ι → ℝ) (S : Finset ι) (a b : ι) :
    walkSum (squareCochain (faceField f S a b)) squareCycle = twoFaceCurl f S a b := by
  rw [squareCycle_residue_eq_four_corner]
  simp only [faceField, faceSet, twoFaceCurl]; ring

/-- A hypercube 2-face 1-cochain is exact on `squareGraph` iff its Harsanyi curl vanishes. -/
theorem twoFace_exact_iff_curl_zero {ι : Type*} [DecidableEq ι]
    (f : Finset ι → ℝ) (S : Finset ι) (a b : ι) :
    IsExact squareGraph (squareCochain (faceField f S a b)) ↔ twoFaceCurl f S a b = 0 := by
  rw [(square_additive_iff_exact_iff_zero_residue _).2, ← squareCycle_residue_eq_four_corner,
    twoFaceCurl_eq_squareCycle_residue]

/-- Every additive set function `f S = c + ∑_{i ∈ S} a_i` satisfies
`f S = f ∅ + ∑_{i ∈ S} (f {i} - f ∅)`. -/
theorem additive_eq_empty_add_sum_singletons {ι : Type*} {f : Finset ι → ℝ}
    (hadd : IsAdditiveSetFn f) (S : Finset ι) :
    f S = f ∅ + ∑ i ∈ S, (f {i} - f ∅) := by
  rcases hadd with ⟨c, a, hf⟩
  have h0 : f ∅ = c := by simpa using hf ∅
  have h1 : ∀ i : ι, f {i} - f ∅ = a i := fun i => by rw [hf {i}, h0]; simp
  simp_rw [h1, h0]; exact hf S

/-- **Complete 4-Way Flatness Equivalence (`synergy_zero_iff_all_2faces_flat`):**
Additivity of `f`, vanishing of all order `≥ 2` Möbius–Harsanyi synergies, vanishing of all
disjoint 2-face curls, and discrete exactness of every disjoint 2-face 1-cochain are equivalent. -/
theorem synergy_zero_iff_all_2faces_flat {ι : Type*} [DecidableEq ι] (f : Finset ι → ℝ) :
    (IsAdditiveSetFn f ↔ ∀ T : Finset ι, 2 ≤ T.card → mobiusSynergy f T = 0) ∧
    (IsAdditiveSetFn f ↔
      ∀ (S : Finset ι) (a b : ι), a ∉ S → b ∉ S → a ≠ b → twoFaceCurl f S a b = 0) ∧
    (IsAdditiveSetFn f ↔
      ∀ (S : Finset ι) (a b : ι), a ∉ S → b ∉ S → a ≠ b →
        IsExact squareGraph (squareCochain (faceField f S a b))) := by
  have h13 : IsAdditiveSetFn f →
      ∀ (S : Finset ι) (a b : ι), a ∉ S → b ∉ S → a ≠ b → twoFaceCurl f S a b = 0 := by
    rintro ⟨c, a_wt, hf⟩ S x y hx hy hxy
    unfold twoFaceCurl
    rw [hf (insert x (insert y S)), hf (insert x S), hf (insert y S), hf S,
      Finset.sum_insert (by simp [Finset.mem_insert, hxy, hx]),
      Finset.sum_insert hy, Finset.sum_insert hx]; ring
  have h32 : (∀ (S : Finset ι) (a b : ι), a ∉ S → b ∉ S → a ≠ b → twoFaceCurl f S a b = 0) →
      ∀ T : Finset ι, 2 ≤ T.card → mobiusSynergy f T = 0 := fun hflat T hcard => by
    obtain ⟨a, haT⟩ := Finset.card_pos.mp (by omega : 0 < T.card)
    obtain ⟨b, hbTa⟩ := Finset.card_pos.mp
      (by rw [Finset.card_erase_of_mem haT]; omega : 0 < (T.erase a).card)
    have hba : b ≠ a := (Finset.mem_erase.mp hbTa).1
    let T' : Finset ι := (T.erase a).erase b
    have haT' : a ∉ T' := fun h => (Finset.mem_erase.mp (Finset.mem_erase.mp h).2).1 rfl
    have hbT' : b ∉ T' := fun h => (Finset.mem_erase.mp h).1 rfl
    have hTeq : T = insert a (insert b T') := by
      dsimp [T']; rw [Finset.insert_erase hbTa, Finset.insert_erase haT]
    rw [hTeq, mobiusSynergy_twoFaceCurl_expansion f haT' hbT' hba.symm]
    refine Finset.sum_eq_zero fun U hU => ?_
    have hUT' := Finset.mem_powerset.mp hU
    dsimp only
    rw [hflat U a b (fun h => haT' (hUT' h)) (fun h => hbT' (hUT' h)) hba.symm, mul_zero]
  have h21 : (∀ T : Finset ι, 2 ≤ T.card → mobiusSynergy f T = 0) → IsAdditiveSetFn f := fun hzero => by
    refine ⟨f ∅, fun i => f {i} - f ∅, fun S => ?_⟩
    rw [← mobius_harsanyi_inversion f S,
      ← Finset.add_sum_erase S.powerset (mobiusSynergy f) (Finset.empty_mem_powerset S),
      mobiusSynergy_empty]
    congr 1
    have hsing : ∑ T ∈ S.powerset.erase ∅, mobiusSynergy f T =
        ∑ T ∈ S.image (fun i => ({i} : Finset ι)), mobiusSynergy f T := by
      refine (Finset.sum_subset (fun T hT => by
        rcases Finset.mem_image.mp hT with ⟨i, hiS, rfl⟩
        exact Finset.mem_erase.mpr
          ⟨Finset.singleton_ne_empty i, Finset.mem_powerset.mpr (Finset.singleton_subset_iff.mpr hiS)⟩)
        fun T hT hnot => ?_).symm
      have hpos : 1 ≤ T.card := Finset.card_pos.mpr
        (Finset.nonempty_iff_ne_empty.mpr (Finset.mem_erase.mp hT).1)
      by_cases h1 : T.card = 1
      · obtain ⟨i, rfl⟩ := Finset.card_eq_one.mp h1
        exact False.elim (hnot (Finset.mem_image.mpr
          ⟨i, Finset.mem_powerset.mp (Finset.mem_erase.mp hT).2 (Finset.mem_singleton_self i), rfl⟩))
      · exact hzero T (by omega)
    rw [hsing, Finset.sum_image (fun _ _ _ _ h => Finset.singleton_injective h)]
    exact Finset.sum_congr rfl fun i _ => mobiusSynergy_singleton f i
  have h34 : (∀ (S : Finset ι) (a b : ι), a ∉ S → b ∉ S → a ≠ b → twoFaceCurl f S a b = 0) ↔
      (∀ (S : Finset ι) (a b : ι), a ∉ S → b ∉ S → a ≠ b →
        IsExact squareGraph (squareCochain (faceField f S a b))) :=
    ⟨fun h S a b ha hb hab => (twoFace_exact_iff_curl_zero f S a b).mpr (h S a b ha hb hab),
     fun h S a b ha hb hab => (twoFace_exact_iff_curl_zero f S a b).mp (h S a b ha hb hab)⟩
  have hiff13 : IsAdditiveSetFn f ↔
      ∀ (S : Finset ι) (a b : ι), a ∉ S → b ∉ S → a ≠ b → twoFaceCurl f S a b = 0 :=
    ⟨h13, fun h => h21 (h32 h)⟩
  exact ⟨⟨fun h => h32 (h13 h), h21⟩, hiff13, hiff13.trans h34⟩

end DiscreteSquareHodge

section ShapleyAndImpossibility

variable {ι : Type*} [DecidableEq ι]

/-- Shapley attribution value of site `i`, defined canonically from the Harsanyi synergy fan:
`φ_i(f) = ∑_{T ∋ i} mobiusSynergy f T / |T|`. -/
noncomputable def shapleyValue [Fintype ι] (f : Finset ι → ℝ) (i : ι) : ℝ :=
  ∑ T ∈ (Finset.univ : Finset (Finset ι)).filter (fun T => i ∈ T),
    mobiusSynergy f T / (T.card : ℝ)

/-- Additive Shapley surrogate predictor `g_Shap(U) = f ∅ + ∑_{k ∈ U} φ_k(f)`. -/
noncomputable def shapleySurrogate [Fintype ι] (f : Finset ι → ℝ) (U : Finset ι) : ℝ :=
  f ∅ + ∑ k ∈ U, shapleyValue f k

/-- **Shapley Axiom 1 — Efficiency:** The sum of all per-site Shapley attributions equals the exact
total causal effect `f univ - f ∅`. -/
theorem shapley_efficiency [Fintype ι] (f : Finset ι → ℝ) :
    ∑ i : ι, shapleyValue f i = f Finset.univ - f ∅ := by
  unfold shapleyValue
  simp_rw [Finset.sum_filter]
  rw [Finset.sum_comm]
  have hterm : ∀ T : Finset ι,
      ∑ i : ι, (if i ∈ T then mobiusSynergy f T / (T.card : ℝ) else 0) =
        if T = ∅ then 0 else mobiusSynergy f T := fun T => by
    rw [← Finset.sum_filter,
      show (Finset.univ : Finset ι).filter (fun i => i ∈ T) = T by ext i; simp,
      Finset.sum_const, nsmul_eq_mul]
    by_cases hT : T = ∅
    · subst hT; simp
    · rw [if_neg hT]
      have hpos : (T.card : ℝ) ≠ 0 :=
        Nat.cast_ne_zero.mpr (Finset.card_pos.mpr (Finset.nonempty_iff_ne_empty.mpr hT)).ne'
      field_simp [hpos]
  simp_rw [hterm]
  have hinv := mobius_harsanyi_inversion f (Finset.univ : Finset ι)
  rw [show (Finset.univ : Finset ι).powerset = Finset.univ by ext T; simp] at hinv
  have hsplit := (Finset.add_sum_erase Finset.univ (mobiusSynergy f) (Finset.mem_univ ∅)).symm
  have hsum_ite : ∑ T : Finset ι, (if T = ∅ then (0 : ℝ) else mobiusSynergy f T) =
      ∑ T ∈ (Finset.univ : Finset (Finset ι)).erase ∅, mobiusSynergy f T := by
    rw [← Finset.add_sum_erase Finset.univ
      (fun T => if T = ∅ then (0 : ℝ) else mobiusSynergy f T) (Finset.mem_univ ∅),
      if_pos rfl, zero_add]
    exact Finset.sum_congr rfl fun T hT => if_neg (Finset.mem_erase.mp hT).1
  rw [hsum_ite]; rw [mobiusSynergy_empty] at hsplit; linarith

/-- **Shapley Axiom 2 — Linearity:** `φ_i(α f + β g) = α φ_i(f) + β φ_i(g)`. -/
theorem shapley_linear [Fintype ι] (α β : ℝ) (f g : Finset ι → ℝ) (i : ι) :
    shapleyValue (fun S => α * f S + β * g S) i =
      α * shapleyValue f i + β * shapleyValue g i := by
  unfold shapleyValue
  rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun T _ => by rw [mobiusSynergy_linear]; ring

/-- **Shapley Axiom 3 — Dummy / Null Site:** Any site `i` with zero marginal effect on every
context `S` receives identically zero Shapley attribution. -/
theorem shapley_dummy [Fintype ι] (f : Finset ι → ℝ) (i : ι)
    (hdummy : ∀ S : Finset ι, i ∉ S → f (insert i S) = f S) :
    shapleyValue f i = 0 := by
  refine Finset.sum_eq_zero fun T hT => ?_
  have hsyn : mobiusSynergy f T = 0 := by
    rw [(Finset.insert_erase (Finset.mem_filter.mp hT).2).symm,
      mobiusSynergy_insert_recurrence f (Finset.notMem_erase i T)]
    refine Finset.sum_eq_zero fun U hU => ?_
    dsimp only
    rw [hdummy U (fun h => Finset.notMem_erase i T (Finset.mem_powerset.mp hU h)), sub_self, mul_zero]
  rw [hsyn, zero_div]

omit [DecidableEq ι] in
/-- Equivariance of `mobiusSynergy` under any site permutation `σ : Equiv.Perm ι`. -/
theorem mobiusSynergy_map_perm (f : Finset ι → ℝ) (σ : Equiv.Perm ι) (T : Finset ι) :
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

/-- **Shapley Axiom 4 — Symmetry (Permutation Form):** Any permutation `σ : Equiv.Perm ι` leaving
`f` invariant satisfies `shapleyValue f (σ i) = shapleyValue f i`. -/
theorem shapley_symmetry_perm [Fintype ι] (f : Finset ι → ℝ) (σ : Equiv.Perm ι)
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

/-- **Shapley Axiom 4' — Two-Site Swap Symmetry:** If sites `i` and `j` have identical marginal
effects on every disjoint context `S`, then `shapleyValue f i = shapleyValue f j`. -/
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

/-- For every additive readout `f S = c + ∑_{k ∈ S} a_k`, Shapley recovers the exact weights `a_i`
and `shapleySurrogate f = f` identically. -/
theorem shapley_exact_for_additive [Fintype ι] {f : Finset ι → ℝ} (c : ℝ) (a : ι → ℝ)
    (hf : ∀ S : Finset ι, f S = c + ∑ k ∈ S, a k) :
    (∀ i : ι, shapleyValue f i = a i) ∧ ∀ S : Finset ι, shapleySurrogate f S = f S := by
  have hzero := (synergy_zero_iff_all_2faces_flat f).1.mp ⟨c, a, hf⟩
  have hphi : ∀ i : ι, shapleyValue f i = a i := fun i => by
    unfold shapleyValue
    rw [Finset.sum_eq_single ({i} : Finset ι)]
    · rw [mobiusSynergy_singleton, hf {i}, hf ∅]; simp
    · intro T hT hne
      have hiT := (Finset.mem_filter.mp hT).2
      have hpos : 1 ≤ T.card := Finset.card_pos.mpr ⟨i, hiT⟩
      have h2 : 2 ≤ T.card := by
        by_contra hlt
        obtain ⟨j, rfl⟩ := Finset.card_eq_one.mp (by omega : T.card = 1)
        exact hne (by rw [Finset.mem_singleton.mp hiT])
      rw [hzero T h2, zero_div]
    · intro hnot; exact False.elim (hnot (by simp))
  exact ⟨hphi, fun S => by unfold shapleySurrogate; simp_rw [hphi]; rw [hf ∅, hf S]; simp⟩

/-- **Sharp `L²` Attribution-Faithfulness Impossibility Floor:**
For any additive attribution `g(U) = c + ∑_{k ∈ U} a_k` and any disjoint 2-face `(S, x, y)` with
Harsanyi curl `R = twoFaceCurl f S x y`, the sum of squared errors of `g` across the 4 corners of
the 2-face is at least `R² / 4`. -/
theorem additive_attribution_twoFace_l2_floor (f : Finset ι → ℝ) (c : ℝ) (a : ι → ℝ)
    (S : Finset ι) (x y : ι) (hx : x ∉ S) (hy : y ∉ S) (hxy : x ≠ y) :
    let R := twoFaceCurl f S x y
    let g : Finset ι → ℝ := fun U => c + ∑ k ∈ U, a k
    R ^ 2 / 4 ≤
      (f S - g S) ^ 2 + (f (insert y S) - g (insert y S)) ^ 2 +
      (f (insert x S) - g (insert x S)) ^ 2 +
      (f (insert x (insert y S)) - g (insert x (insert y S))) ^ 2 := by
  dsimp only
  let base : ℝ := c + ∑ k ∈ S, a k
  let l : Fin 2 → ℝ := fun i => if i = 0 then base else base + a x
  let r : Fin 2 → ℝ := fun j => if j = 0 then 0 else a y
  have hlow := squareCochain_min_l2_lower (faceField f S x y) l r
  have hx_ins : x ∉ insert y S := by simp [Finset.mem_insert, hxy, hx]
  have h00 : l 0 + r 0 = c + ∑ k ∈ S, a k := by simp [l, r, base]
  have h01 : l 0 + r 1 = c + ∑ k ∈ insert y S, a k := by simp [l, r, base, Finset.sum_insert hy]; ring
  have h10 : l 1 + r 0 = c + ∑ k ∈ insert x S, a k := by simp [l, r, base, Finset.sum_insert hx]; ring
  have h11 : l 1 + r 1 = c + ∑ k ∈ insert x (insert y S), a k := by
    simp [l, r, base, Finset.sum_insert hx_ins, Finset.sum_insert hy]; ring
  have hcurl : faceField f S x y 1 1 - faceField f S x y 0 1 -
      faceField f S x y 1 0 + faceField f S x y 0 0 = twoFaceCurl f S x y := by
    simp [faceField, faceSet, twoFaceCurl]; ring
  rw [hcurl, h00, h01, h10, h11] at hlow
  simpa [faceField, faceSet] using hlow

/-- **Sharp `L∞` Attribution-Faithfulness Impossibility Floor:**
For any additive attribution `g(U) = c + ∑_{k ∈ U} a_k` and any disjoint 2-face `(S, x, y)` with
Harsanyi curl `R = twoFaceCurl f S x y`, at least one of the 4 corners of the 2-face suffers
absolute error at least `|R| / 4`. -/
theorem additive_attribution_twoFace_linf_floor (f : Finset ι → ℝ) (c : ℝ) (a : ι → ℝ)
    (S : Finset ι) (x y : ι) (hx : x ∉ S) (hy : y ∉ S) (hxy : x ≠ y) :
    let R := twoFaceCurl f S x y
    let g : Finset ι → ℝ := fun U => c + ∑ k ∈ U, a k
    ∃ U ∈ ({S, insert y S, insert x S, insert x (insert y S)} : Finset (Finset ι)),
      |R| / 4 ≤ |f U - g U| := by
  dsimp only
  let g : Finset ι → ℝ := fun U => c + ∑ k ∈ U, a k
  have hx_ins : x ∉ insert y S := by simp [Finset.mem_insert, hxy, hx]
  have hident : twoFaceCurl f S x y =
      (f (insert x (insert y S)) - g (insert x (insert y S))) -
      (f (insert x S) - g (insert x S)) -
      (f (insert y S) - g (insert y S)) +
      (f S - g S) := by
    unfold twoFaceCurl g
    rw [Finset.sum_insert hx_ins, Finset.sum_insert hy, Finset.sum_insert hx]; ring
  have htri : |twoFaceCurl f S x y| ≤
      |f S - g S| + |f (insert y S) - g (insert y S)| +
      |f (insert x S) - g (insert x S)| + |f (insert x (insert y S)) - g (insert x (insert y S))| := by
    rw [hident]
    have h1 := abs_add_le
      ((f (insert x (insert y S)) - g (insert x (insert y S))) - (f (insert x S) - g (insert x S)) -
        (f (insert y S) - g (insert y S)))
      (f S - g S)
    have h2 := abs_sub
      ((f (insert x (insert y S)) - g (insert x (insert y S))) - (f (insert x S) - g (insert x S)))
      (f (insert y S) - g (insert y S))
    have h3 := abs_sub
      (f (insert x (insert y S)) - g (insert x (insert y S)))
      (f (insert x S) - g (insert x S))
    linarith
  by_contra hnot
  push Not at hnot
  have h00 := hnot S (by simp)
  have h01 := hnot (insert y S) (by simp)
  have h10 := hnot (insert x S) (by simp)
  have h11 := hnot (insert x (insert y S)) (by simp)
  linarith

/-- **Simultaneous Sharp Attainment of Both `L∞ = |R| / 4` and `L² = R² / 4`:**
On any disjoint 2-face `(S, x, y)`, there exists an explicit additive attribution
`g*(U) = c* + ∑_{k ∈ U} a*_k` attaining `|f U - g* U| = |R| / 4` on all four corners and total
squared error `R² / 4`. -/
theorem additive_attribution_twoFace_floors_attained (f : Finset ι → ℝ)
    (S : Finset ι) (x y : ι) (hx : x ∉ S) (hy : y ∉ S) (hxy : x ≠ y) :
    let R := twoFaceCurl f S x y
    ∃ (c : ℝ) (a : ι → ℝ),
      let g : Finset ι → ℝ := fun U => c + ∑ k ∈ U, a k
      |f S - g S| = |R| / 4 ∧
      |f (insert y S) - g (insert y S)| = |R| / 4 ∧
      |f (insert x S) - g (insert x S)| = |R| / 4 ∧
      |f (insert x (insert y S)) - g (insert x (insert y S))| = |R| / 4 ∧
      (f S - g S) ^ 2 + (f (insert y S) - g (insert y S)) ^ 2 +
        (f (insert x S) - g (insert x S)) ^ 2 +
        (f (insert x (insert y S)) - g (insert x (insert y S))) ^ 2 = R ^ 2 / 4 := by
  dsimp only
  let R := twoFaceCurl f S x y
  let a : ι → ℝ := fun k =>
    if k = x then f (insert x S) - f S + R / 2 else if k = y then f (insert y S) - f S + R / 2 else 0
  let c : ℝ := f S - R / 4
  have hsumS : ∑ k ∈ S, a k = 0 := Finset.sum_eq_zero fun k hk => by
    simp [a, show k ≠ x from fun h => hx (h ▸ hk), show k ≠ y from fun h => hy (h ▸ hk)]
  have hax : a x = f (insert x S) - f S + R / 2 := by simp [a]
  have hay : a y = f (insert y S) - f S + R / 2 := by simp [a, hxy.symm]
  have he00 : f S - (c + ∑ k ∈ S, a k) = R / 4 := by rw [hsumS]; dsimp [c]; ring
  have he01 : f (insert y S) - (c + ∑ k ∈ insert y S, a k) = -(R / 4) := by
    rw [Finset.sum_insert hy, hsumS, hay]; dsimp [c]; ring
  have he10 : f (insert x S) - (c + ∑ k ∈ insert x S, a k) = -(R / 4) := by
    rw [Finset.sum_insert hx, hsumS, hax]; dsimp [c]; ring
  have he11 : f (insert x (insert y S)) - (c + ∑ k ∈ insert x (insert y S), a k) = R / 4 := by
    rw [Finset.sum_insert (by simp [Finset.mem_insert, hxy, hx]), Finset.sum_insert hy, hsumS, hax, hay]
    dsimp [c, R, twoFaceCurl]; ring
  have habs_pos : |R / 4| = |R| / 4 := by rw [abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 4)]
  have habs_neg : |-(R / 4)| = |R| / 4 := by rw [abs_neg, habs_pos]
  exact ⟨c, a, by rw [he00, habs_pos], by rw [he01, habs_neg], by rw [he10, habs_neg],
    by rw [he11, habs_pos], by rw [he00, he01, he10, he11]; ring⟩

/-- **Marginal-Effect Unfaithfulness Floor:**
Any additive attribution pays marginal-effect `L∞ ≥ |R| / 2` and mean-squared `L² ≥ R² / 4`. -/
theorem additive_attribution_marginal_unfaithfulness (f : Finset ι → ℝ) (a : ι → ℝ)
    (S : Finset ι) (x y : ι) :
    let R := twoFaceCurl f S x y
    let dx0 := f (insert x S) - f S
    let dx1 := f (insert x (insert y S)) - f (insert y S)
    |R| / 2 ≤ max |dx1 - a x| |dx0 - a x| ∧
      R ^ 2 / 4 ≤ ((dx1 - a x) ^ 2 + (dx0 - a x) ^ 2) / 2 := by
  dsimp only
  set dx0 := f (insert x S) - f S
  set dx1 := f (insert x (insert y S)) - f (insert y S)
  have hdiff : dx1 - dx0 = twoFaceCurl f S x y := by unfold twoFaceCurl; dsimp [dx0, dx1]; ring
  rw [← hdiff]
  constructor
  · have htri : |dx1 - dx0| ≤ |dx1 - a x| + |dx0 - a x| := by
      have : dx1 - dx0 = (dx1 - a x) - (dx0 - a x) := by ring
      rw [this]; exact abs_sub _ _
    have h1 := le_max_left |dx1 - a x| |dx0 - a x|
    have h2 := le_max_right |dx1 - a x| |dx0 - a x|
    linarith
  · nlinarith [sq_nonneg ((dx1 - a x) + (dx0 - a x))]

/-- **Shapley Surrogate Impossibility Corollary:**
Whenever any disjoint 2-face `(S, x, y)` carries nonzero Harsanyi curl `R ≠ 0`, `shapleySurrogate f`
strictly fails faithfulness on that 2-face, paying `L² ≥ R² / 4 > 0` and `L∞ ≥ |R| / 4 > 0`. -/
theorem shapley_unfaithful_of_nonzero_curl [Fintype ι] (f : Finset ι → ℝ)
    (S : Finset ι) (x y : ι) (hx : x ∉ S) (hy : y ∉ S) (hxy : x ≠ y)
    (hR : twoFaceCurl f S x y ≠ 0) :
    let R := twoFaceCurl f S x y
    (0 < R ^ 2 / 4 ∧
      R ^ 2 / 4 ≤
        (f S - shapleySurrogate f S) ^ 2 +
        (f (insert y S) - shapleySurrogate f (insert y S)) ^ 2 +
        (f (insert x S) - shapleySurrogate f (insert x S)) ^ 2 +
        (f (insert x (insert y S)) - shapleySurrogate f (insert x (insert y S))) ^ 2) ∧
    (0 < |R| / 4 ∧
      ∃ U ∈ ({S, insert y S, insert x S, insert x (insert y S)} : Finset (Finset ι)),
        |R| / 4 ≤ |f U - shapleySurrogate f U|) :=
  ⟨⟨div_pos (sq_pos_of_ne_zero hR) (by norm_num),
    additive_attribution_twoFace_l2_floor f (f ∅) (shapleyValue f) S x y hx hy hxy⟩,
   ⟨div_pos (abs_pos.mpr hR) (by norm_num),
    additive_attribution_twoFace_linf_floor f (f ∅) (shapleyValue f) S x y hx hy hxy⟩⟩

end ShapleyAndImpossibility

/-! ## Part III — Harsanyi–Shapley Selectope Collapse & Partial-Collapse Separation -/

section PlayerLocalSelectopeCollapse

variable {ι : Type*} [DecidableEq ι]

/-- A coalition-supported convex sharing rule (Harsanyi selector): assigns nonnegative weights
supported on each coalition `T` summing to `1` on every nonempty coalition `T`. -/
structure IsHarsanyiShare [Fintype ι] (a : Finset ι → ι → ℝ) : Prop where
  nonneg : ∀ T i, 0 ≤ a T i
  supported : ∀ T i, i ∉ T → a T i = 0
  normalized : ∀ T : Finset ι, T.Nonempty → ∑ i : ι, a T i = 1

/-- Uniform coalition sharing rule inducing the Shapley value. -/
noncomputable def shapleyShare (T : Finset ι) (i : ι) : ℝ :=
  if i ∈ T then (T.card : ℝ)⁻¹ else 0

/-- Payoff assigned to player `i` by a Harsanyi sharing rule `a` on set function `f`. -/
noncomputable def harsanyiPayoff [Fintype ι] (f : Finset ι → ℝ) (a : Finset ι → ι → ℝ) (i : ι) :
    ℝ :=
  ∑ T : Finset ι, a T i * mobiusSynergy f T

/-- All multi-player (`|T| ≥ 2`) coalitions containing player `i`. -/
def incidentMulti [Fintype ι] (i : ι) : Finset (Finset ι) :=
  (Finset.univ : Finset (Finset ι)).filter (fun T => i ∈ T ∧ 2 ≤ T.card)

/-- Exact lower endpoint of player `i`'s Harsanyi selectope projection. -/
noncomputable def selectopeLower [Fintype ι] (f : Finset ι → ℝ) (i : ι) : ℝ :=
  mobiusSynergy f {i} + ∑ T ∈ incidentMulti i, min 0 (mobiusSynergy f T)

/-- Exact upper endpoint of player `i`'s Harsanyi selectope projection. -/
noncomputable def selectopeUpper [Fintype ι] (f : Finset ι → ℝ) (i : ι) : ℝ :=
  mobiusSynergy f {i} + ∑ T ∈ incidentMulti i, max 0 (mobiusSynergy f T)

/-- Exact width `selectopeUpper f i - selectopeLower f i` of player `i`'s Harsanyi selectope
interval. -/
noncomputable def selectopeWidth [Fintype ι] (f : Finset ι → ℝ) (i : ι) : ℝ :=
  selectopeUpper f i - selectopeLower f i

theorem shapleyShare_isHarsanyiShare [Fintype ι] : IsHarsanyiShare (shapleyShare (ι := ι)) where
  nonneg T i := by
    unfold shapleyShare
    split_ifs
    · positivity
    · exact le_rfl
  supported T i hi := by simp [shapleyShare, hi]
  normalized T hT := by
    unfold shapleyShare
    rw [← Finset.sum_filter,
      show (Finset.univ : Finset ι).filter (fun i => i ∈ T) = T by ext i; simp,
      Finset.sum_const, nsmul_eq_mul]
    have hpos : (T.card : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (Finset.card_pos.mpr hT).ne'
    exact mul_inv_cancel₀ hpos

theorem harsanyiPayoff_shapleyShare [Fintype ι] (f : Finset ι → ℝ) (i : ι) :
    harsanyiPayoff f shapleyShare i = shapleyValue f i := by
  unfold harsanyiPayoff shapleyShare shapleyValue
  rw [Finset.sum_filter]
  refine Finset.sum_congr rfl fun T _ => ?_
  by_cases hi : i ∈ T <;> simp [hi, div_eq_inv_mul]

omit [DecidableEq ι] in
theorem isHarsanyiShare_empty_zero [Fintype ι] {a : Finset ι → ι → ℝ}
    (ha : IsHarsanyiShare a) (i : ι) : a ∅ i = 0 :=
  ha.supported ∅ i (by simp)

omit [DecidableEq ι] in
theorem isHarsanyiShare_singleton_self [Fintype ι] {a : Finset ι → ι → ℝ}
    (ha : IsHarsanyiShare a) (i : ι) : a {i} i = 1 := by
  have hsum := ha.normalized {i} (Finset.singleton_nonempty i)
  rw [Finset.sum_eq_single i] at hsum
  · exact hsum
  · intro j _ hji; exact ha.supported {i} j (by simp [hji])
  · intro hi; exact False.elim (hi (Finset.mem_univ i))

/-- Efficiency of every Harsanyi selectope vector: all players' payoffs sum to `f univ - f ∅`. -/
theorem harsanyiPayoff_efficiency [Fintype ι] (f : Finset ι → ℝ) {a : Finset ι → ι → ℝ}
    (ha : IsHarsanyiShare a) :
    ∑ i : ι, harsanyiPayoff f a i = f Finset.univ - f ∅ := by
  unfold harsanyiPayoff
  rw [Finset.sum_comm]
  have hterm : ∀ T : Finset ι,
      ∑ i : ι, a T i * mobiusSynergy f T = if T = ∅ then 0 else mobiusSynergy f T := fun T => by
    rw [← Finset.sum_mul]
    by_cases hT : T = ∅
    · subst hT
      have hz : ∑ i : ι, a ∅ i = 0 := Finset.sum_eq_zero fun i _ => isHarsanyiShare_empty_zero ha i
      simp [hz]
    · rw [if_neg hT, ha.normalized T (Finset.nonempty_iff_ne_empty.mpr hT), one_mul]
  simp_rw [hterm]
  have hinv := mobius_harsanyi_inversion f (Finset.univ : Finset ι)
  rw [show (Finset.univ : Finset ι).powerset = Finset.univ by ext T; simp] at hinv
  have hsplit := (Finset.add_sum_erase Finset.univ (mobiusSynergy f) (Finset.mem_univ ∅)).symm
  have hsum_ite : ∑ T : Finset ι, (if T = ∅ then (0 : ℝ) else mobiusSynergy f T) =
      ∑ T ∈ (Finset.univ : Finset (Finset ι)).erase ∅, mobiusSynergy f T := by
    rw [← Finset.add_sum_erase Finset.univ
      (fun T => if T = ∅ then (0 : ℝ) else mobiusSynergy f T) (Finset.mem_univ ∅),
      if_pos rfl, zero_add]
    exact Finset.sum_congr rfl fun T hT => if_neg (Finset.mem_erase.mp hT).1
  rw [hsum_ite]; rw [mobiusSynergy_empty] at hsplit; linarith

/-- Decomposition of player `i`'s Harsanyi payoff into the fixed singleton dividend plus allocated
shares of all `i`-incident multi-player coalitions. -/
theorem harsanyiPayoff_eq_singleton_add_incidentMulti [Fintype ι] (f : Finset ι → ℝ)
    {a : Finset ι → ι → ℝ} (ha : IsHarsanyiShare a) (i : ι) :
    harsanyiPayoff f a i =
      mobiusSynergy f {i} + ∑ T ∈ incidentMulti i, a T i * mobiusSynergy f T := by
  unfold harsanyiPayoff
  have hsub : insert ({i} : Finset ι) (incidentMulti i) ⊆ Finset.univ := Finset.subset_univ _
  rw [← Finset.sum_subset hsub]
  · rw [Finset.sum_insert]
    · rw [isHarsanyiShare_singleton_self ha i, one_mul]
    · simp [incidentMulti]
  · intro T _ hnot
    by_cases hi : i ∈ T
    · have hcard : T.card < 2 := by
        by_contra hge
        exact hnot (Finset.mem_insert_of_mem (Finset.mem_filter.mpr ⟨Finset.mem_univ T, hi, by omega⟩))
      have hpos : 1 ≤ T.card := Finset.card_pos.mpr ⟨i, hi⟩
      obtain ⟨j, rfl⟩ := Finset.card_eq_one.mp (by omega : T.card = 1)
      have hj : i = j := Finset.mem_singleton.mp hi
      exact False.elim (hnot (Finset.mem_insert.mpr (Or.inl (by simp [hj]))))
    · rw [ha.supported T i hi, zero_mul]

/-- **Exact Player-`i` Harsanyi Selectope Projection Theorem:**
A real value `v` is realized as player `i`'s payoff under some coalition-supported Harsanyi
sharing rule **if and only if** `v ∈ [selectopeLower f i, selectopeUpper f i]`. -/
theorem harsanyiSelectope_mem_iff [Fintype ι] (f : Finset ι → ℝ) (i : ι) (v : ℝ) :
    (∃ a, IsHarsanyiShare a ∧ harsanyiPayoff f a i = v) ↔
      selectopeLower f i ≤ v ∧ v ≤ selectopeUpper f i := by
  let M := { T : Finset ι // T ∈ incidentMulti i }
  have hex_other : ∀ t : M, ∃ j : ι, j ∈ t.1 ∧ j ≠ i := fun t => by
    have ht := (Finset.mem_filter.mp t.2).2
    have hcard : 0 < (t.1.erase i).card := by rw [Finset.card_erase_of_mem ht.1]; omega
    obtain ⟨j, hj⟩ := Finset.card_pos.mp hcard
    exact ⟨j, Finset.mem_of_mem_erase hj, (Finset.mem_erase.mp hj).1⟩
  choose other hother_mem hother_ne using hex_other
  let d : M → ℝ := fun t => mobiusSynergy f t.1
  have hlow : gaugeLower (mobiusSynergy f {i}) d = selectopeLower f i := by
    unfold gaugeLower selectopeLower
    congr 1
    exact Finset.sum_coe_sort (incidentMulti i) (fun T => min 0 (mobiusSynergy f T))
  have hup : gaugeUpper (mobiusSynergy f {i}) d = selectopeUpper f i := by
    unfold gaugeUpper selectopeUpper
    congr 1
    exact Finset.sum_coe_sort (incidentMulti i) (fun T => max 0 (mobiusSynergy f T))
  have hgauge := gauge_member_range_iff i other (fun t => t.1)
    (fun t => (Finset.mem_filter.mp t.2).2.1) hother_mem hother_ne (mobiusSynergy f {i}) d v
  rw [hlow, hup] at hgauge
  rw [← hgauge]
  constructor
  · rintro ⟨a, ha, hv⟩
    refine ⟨fun t j => a t.1 j, fun t j => ha.nonneg t.1 j, ?_,
      fun t j hj => ha.supported t.1 j hj, ?_⟩
    · intro t; exact ha.normalized t.1 ⟨i, (Finset.mem_filter.mp t.2).2.1⟩
    · have hsum : ∑ t : M, a t.1 i * d t = ∑ T ∈ incidentMulti i, a T i * mobiusSynergy f T :=
        Finset.sum_coe_sort (incidentMulti i) (fun T => a T i * mobiusSynergy f T)
      rw [hsum, ← harsanyiPayoff_eq_singleton_add_incidentMulti f ha i]
      exact hv
  · rintro ⟨aM, hnonneg, hnorm, hsupp, hv⟩
    let a : Finset ι → ι → ℝ := fun T j =>
      if hT : T ∈ incidentMulti i then aM ⟨T, hT⟩ j else shapleyShare T j
    have ha : IsHarsanyiShare a := by
      refine ⟨?_, ?_, ?_⟩
      · intro T j; dsimp [a]; split_ifs with hT
        · exact hnonneg ⟨T, hT⟩ j
        · exact shapleyShare_isHarsanyiShare.nonneg T j
      · intro T j hj; dsimp [a]; split_ifs with hT
        · exact hsupp ⟨T, hT⟩ j hj
        · exact shapleyShare_isHarsanyiShare.supported T j hj
      · intro T hne; dsimp [a]; by_cases hT : T ∈ incidentMulti i
        · simp only [dif_pos hT]; exact hnorm ⟨T, hT⟩
        · simp only [dif_neg hT]; exact shapleyShare_isHarsanyiShare.normalized T hne
    refine ⟨a, ha, ?_⟩
    rw [harsanyiPayoff_eq_singleton_add_incidentMulti f ha i]
    have hsum : ∑ T ∈ incidentMulti i, a T i * mobiusSynergy f T = ∑ t : M, aM t i * d t := by
      rw [← Finset.sum_coe_sort (incidentMulti i) (fun T => a T i * mobiusSynergy f T)]
      refine Finset.sum_congr rfl fun t _ => by simp [a, d, t.2]
    rw [hsum]; exact hv

theorem selectopeLower_le_harsanyiPayoff [Fintype ι] (f : Finset ι → ℝ)
    {a : Finset ι → ι → ℝ} (ha : IsHarsanyiShare a) (i : ι) :
    selectopeLower f i ≤ harsanyiPayoff f a i :=
  ((harsanyiSelectope_mem_iff f i (harsanyiPayoff f a i)).mp ⟨a, ha, rfl⟩).1

theorem harsanyiPayoff_le_selectopeUpper [Fintype ι] (f : Finset ι → ℝ)
    {a : Finset ι → ι → ℝ} (ha : IsHarsanyiShare a) (i : ι) :
    harsanyiPayoff f a i ≤ selectopeUpper f i :=
  ((harsanyiSelectope_mem_iff f i (harsanyiPayoff f a i)).mp ⟨a, ha, rfl⟩).2

theorem selectopeLower_le_shapleyValue [Fintype ι] (f : Finset ι → ℝ) (i : ι) :
    selectopeLower f i ≤ shapleyValue f i := by
  rw [← harsanyiPayoff_shapleyShare f i]
  exact selectopeLower_le_harsanyiPayoff f shapleyShare_isHarsanyiShare i

theorem shapleyValue_le_selectopeUpper [Fintype ι] (f : Finset ι → ℝ) (i : ι) :
    shapleyValue f i ≤ selectopeUpper f i := by
  rw [← harsanyiPayoff_shapleyShare f i]
  exact harsanyiPayoff_le_selectopeUpper f shapleyShare_isHarsanyiShare i

/-- Exact closed form for player `i`'s Harsanyi selectope width: the `L¹` sum of all `i`-incident
higher-order Harsanyi dividends. -/
theorem selectopeWidth_eq_sum_abs [Fintype ι] (f : Finset ι → ℝ) (i : ι) :
    selectopeWidth f i = ∑ T ∈ incidentMulti i, |mobiusSynergy f T| := by
  unfold selectopeWidth selectopeUpper selectopeLower
  have hsub : (mobiusSynergy f {i} + ∑ T ∈ incidentMulti i, max 0 (mobiusSynergy f T)) -
      (mobiusSynergy f {i} + ∑ T ∈ incidentMulti i, min 0 (mobiusSynergy f T)) =
      ∑ T ∈ incidentMulti i, (max 0 (mobiusSynergy f T) - min 0 (mobiusSynergy f T)) := by
    rw [Finset.sum_sub_distrib]; ring
  rw [hsub]
  refine Finset.sum_congr rfl fun T _ => ?_
  by_cases h : 0 ≤ mobiusSynergy f T
  · rw [max_eq_right h, min_eq_left h, abs_of_nonneg h, sub_zero]
  · have hlt : mobiusSynergy f T < 0 := lt_of_not_ge h
    rw [max_eq_left hlt.le, min_eq_right hlt.le, abs_of_neg hlt, zero_sub]

theorem selectopeWidth_nonneg [Fintype ι] (f : Finset ι → ℝ) (i : ι) :
    0 ≤ selectopeWidth f i := by
  rw [selectopeWidth_eq_sum_abs]
  exact Finset.sum_nonneg fun _ _ => abs_nonneg _

/-- **Quantitative 2-Face Curl Floor on Selectope Width:** Every `i`-incident disjoint 2-face curl
`|twoFaceCurl f S i j|` lower-bounds player `i`'s Harsanyi selectope width. -/
theorem selectopeWidth_ge_abs_twoFaceCurl [Fintype ι] (f : Finset ι → ℝ)
    (S : Finset ι) (i j : ι) (hi : i ∉ S) (hj : j ∉ S) (hij : i ≠ j) :
    |twoFaceCurl f S i j| ≤ selectopeWidth f i := by
  rw [twoFaceCurl_eq_sum_mobiusSynergy f hi hj hij, selectopeWidth_eq_sum_abs]
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  let emb : Finset ι → Finset ι := fun T => insert i (insert j T)
  have hinj : Set.InjOn emb ↑(S.powerset) := by
    intro T₁ hT₁ T₂ hT₂ hEq
    have hi1 : i ∉ T₁ := fun h => hi (Finset.mem_powerset.mp hT₁ h)
    have hj1 : j ∉ T₁ := fun h => hj (Finset.mem_powerset.mp hT₁ h)
    have hi2 : i ∉ T₂ := fun h => hi (Finset.mem_powerset.mp hT₂ h)
    have hj2 : j ∉ T₂ := fun h => hj (Finset.mem_powerset.mp hT₂ h)
    have hstep1 := congrArg (fun W => W.erase i) hEq
    rw [Finset.erase_insert (by simp [Finset.mem_insert, hij, hi1]),
      Finset.erase_insert (by simp [Finset.mem_insert, hij, hi2])] at hstep1
    have hstep2 := congrArg (fun W => W.erase j) hstep1
    simpa [Finset.erase_insert hj1, Finset.erase_insert hj2] using hstep2
  have hsub : S.powerset.image emb ⊆ incidentMulti i := by
    intro W hW
    rcases Finset.mem_image.mp hW with ⟨T, hT, rfl⟩
    have hiT : i ∉ T := fun h => hi (Finset.mem_powerset.mp hT h)
    have hjT : j ∉ T := fun h => hj (Finset.mem_powerset.mp hT h)
    refine Finset.mem_filter.mpr ⟨Finset.mem_univ _, Finset.mem_insert_self i _, ?_⟩
    rw [Finset.card_insert_of_notMem (by simp [Finset.mem_insert, hij, hiT]),
      Finset.card_insert_of_notMem hjT]
    omega
  rw [← Finset.sum_image (f := fun W => |mobiusSynergy f W|) hinj]
  exact Finset.sum_le_sum_of_subset_of_nonneg hsub (fun _ _ _ => abs_nonneg _)

theorem player_local_higher_dividends_zero_iff_flat (f : Finset ι → ℝ) (i : ι) :
    (∀ T : Finset ι, i ∈ T → 2 ≤ T.card → mobiusSynergy f T = 0) ↔
      (∀ (S : Finset ι) (j : ι), i ∉ S → j ∉ S → i ≠ j → twoFaceCurl f S i j = 0) := by
  constructor
  · intro hzero S j hi hj hij
    rw [twoFaceCurl_eq_sum_mobiusSynergy f hi hj hij]
    refine Finset.sum_eq_zero fun T hT => ?_
    have hiT : i ∉ T := fun h => hi (Finset.mem_powerset.mp hT h)
    have hjT : j ∉ T := fun h => hj (Finset.mem_powerset.mp hT h)
    refine hzero (insert i (insert j T)) (Finset.mem_insert_self i _) ?_
    rw [Finset.card_insert_of_notMem (by simp [Finset.mem_insert, hij, hiT]),
      Finset.card_insert_of_notMem hjT]
    omega
  · intro hflat T hiT hcard
    have hpos : 0 < (T.erase i).card := by rw [Finset.card_erase_of_mem hiT]; omega
    obtain ⟨j, hjTi⟩ := Finset.card_pos.mp hpos
    have hji : j ≠ i := (Finset.mem_erase.mp hjTi).1
    let T' : Finset ι := (T.erase i).erase j
    have hiT' : i ∉ T' := fun h => (Finset.mem_erase.mp (Finset.mem_erase.mp h).2).1 rfl
    have hjT' : j ∉ T' := fun h => (Finset.mem_erase.mp h).1 rfl
    have hTeq : T = insert i (insert j T') := by
      dsimp [T']; rw [Finset.insert_erase hjTi, Finset.insert_erase hiT]
    rw [hTeq, mobiusSynergy_twoFaceCurl_expansion f hiT' hjT' hji.symm]
    refine Finset.sum_eq_zero fun U hU => ?_
    have hUT' := Finset.mem_powerset.mp hU
    dsimp only
    rw [hflat U j (fun h => hiT' (hUT' h)) (fun h => hjT' (hUT' h)) hji.symm, mul_zero]

theorem player_local_flat_iff_exact (f : Finset ι → ℝ) (i : ι) :
    (∀ (S : Finset ι) (j : ι), i ∉ S → j ∉ S → i ≠ j → twoFaceCurl f S i j = 0) ↔
      (∀ (S : Finset ι) (j : ι), i ∉ S → j ∉ S → i ≠ j →
        IsExact squareGraph (squareCochain (faceField f S i j))) :=
  ⟨fun h S j hi hj hij => (twoFace_exact_iff_curl_zero f S i j).mpr (h S j hi hj hij),
   fun h S j hi hj hij => (twoFace_exact_iff_curl_zero f S i j).mp (h S j hi hj hij)⟩

theorem player_local_constant_marginal_iff_flat (f : Finset ι → ℝ) (i : ι) :
    (∀ S : Finset ι, i ∉ S → f (insert i S) - f S = f {i} - f ∅) ↔
      (∀ (S : Finset ι) (j : ι), i ∉ S → j ∉ S → i ≠ j → twoFaceCurl f S i j = 0) := by
  constructor
  · intro hconst S j hi hj hij
    have hi_ins : i ∉ insert j S := by simp [Finset.mem_insert, hij, hi]
    have h1 := hconst (insert j S) hi_ins
    have h2 := hconst S hi
    unfold twoFaceCurl; linarith
  · intro hflat S hi
    have hzero := (player_local_higher_dividends_zero_iff_flat f i).mpr hflat
    have hinv1 := mobius_harsanyi_inversion f (insert i S)
    have hinv0 := mobius_harsanyi_inversion f S
    rw [Finset.sum_powerset_insert hi] at hinv1
    have hdiff : f (insert i S) - f S = ∑ U ∈ S.powerset, mobiusSynergy f (insert i U) := by
      linarith
    rw [hdiff, Finset.sum_eq_single (∅ : Finset ι)]
    · simpa using mobiusSynergy_singleton f i
    · intro U hU hne
      have hiU : i ∉ U := fun h => hi (Finset.mem_powerset.mp hU h)
      have hpos : 1 ≤ U.card := Finset.card_pos.mpr (Finset.nonempty_iff_ne_empty.mpr hne)
      refine hzero (insert i U) (Finset.mem_insert_self i U) ?_
      rw [Finset.card_insert_of_notMem hiU]; omega
    · intro hmem; exact False.elim (hmem (Finset.empty_mem_powerset S))

theorem selectopeWidth_eq_zero_iff_higher_dividends_zero [Fintype ι] (f : Finset ι → ℝ) (i : ι) :
    selectopeWidth f i = 0 ↔ ∀ T : Finset ι, i ∈ T → 2 ≤ T.card → mobiusSynergy f T = 0 := by
  rw [selectopeWidth_eq_sum_abs, Finset.sum_eq_zero_iff_of_nonneg (fun _ _ => abs_nonneg _)]
  constructor
  · intro h T hiT hcard
    exact abs_eq_zero.mp (h T (Finset.mem_filter.mpr ⟨Finset.mem_univ T, hiT, hcard⟩))
  · intro h T hT
    have ht := (Finset.mem_filter.mp hT).2
    exact abs_eq_zero.mpr (h T ht.1 ht.2)

theorem player_local_selectope_collapse_iff_width_zero [Fintype ι] (f : Finset ι → ℝ) (i : ι) :
    (∀ a, IsHarsanyiShare a → harsanyiPayoff f a i = shapleyValue f i) ↔
      selectopeWidth f i = 0 := by
  constructor
  · intro hcoll
    have hle : selectopeLower f i ≤ selectopeUpper f i :=
      (selectopeLower_le_shapleyValue f i).trans (shapleyValue_le_selectopeUpper f i)
    obtain ⟨aL, haL, hvalL⟩ :=
      (harsanyiSelectope_mem_iff f i (selectopeLower f i)).mpr ⟨le_rfl, hle⟩
    obtain ⟨aU, haU, hvalU⟩ :=
      (harsanyiSelectope_mem_iff f i (selectopeUpper f i)).mpr ⟨hle, le_rfl⟩
    have hEqL : selectopeLower f i = shapleyValue f i := hvalL.symm.trans (hcoll aL haL)
    have hEqU : selectopeUpper f i = shapleyValue f i := hvalU.symm.trans (hcoll aU haU)
    unfold selectopeWidth; linarith
  · intro hw a ha
    have h1 := selectopeLower_le_harsanyiPayoff f ha i
    have h2 := harsanyiPayoff_le_selectopeUpper f ha i
    have h3 := selectopeLower_le_shapleyValue f i
    have h4 := shapleyValue_le_selectopeUpper f i
    unfold selectopeWidth at hw; linarith

theorem player_local_selectope_collapse_iff_higher_dividends_zero [Fintype ι]
    (f : Finset ι → ℝ) (i : ι) :
    (∀ a, IsHarsanyiShare a → harsanyiPayoff f a i = shapleyValue f i) ↔
      ∀ T : Finset ι, i ∈ T → 2 ≤ T.card → mobiusSynergy f T = 0 :=
  (player_local_selectope_collapse_iff_width_zero f i).trans
    (selectopeWidth_eq_zero_iff_higher_dividends_zero f i)

theorem player_local_selectope_collapse_iff_twoFace_flat [Fintype ι]
    (f : Finset ι → ℝ) (i : ι) :
    (∀ a, IsHarsanyiShare a → harsanyiPayoff f a i = shapleyValue f i) ↔
      ∀ (S : Finset ι) (j : ι), i ∉ S → j ∉ S → i ≠ j → twoFaceCurl f S i j = 0 :=
  (player_local_selectope_collapse_iff_higher_dividends_zero f i).trans
    (player_local_higher_dividends_zero_iff_flat f i)

theorem player_local_selectope_collapse_iff_twoFace_exact [Fintype ι]
    (f : Finset ι → ℝ) (i : ι) :
    (∀ a, IsHarsanyiShare a → harsanyiPayoff f a i = shapleyValue f i) ↔
      ∀ (S : Finset ι) (j : ι), i ∉ S → j ∉ S → i ≠ j →
        IsExact squareGraph (squareCochain (faceField f S i j)) :=
  (player_local_selectope_collapse_iff_twoFace_flat f i).trans
    (player_local_flat_iff_exact f i)

theorem player_local_selectope_collapse_iff_constant_marginal [Fintype ι]
    (f : Finset ι → ℝ) (i : ι) :
    (∀ a, IsHarsanyiShare a → harsanyiPayoff f a i = shapleyValue f i) ↔
      ∀ S : Finset ι, i ∉ S → f (insert i S) - f S = f {i} - f ∅ :=
  (player_local_selectope_collapse_iff_twoFace_flat f i).trans
    (player_local_constant_marginal_iff_flat f i).symm

/-- **Player-Universal Selectope Collapse (`↔` Global Additivity):**
Every player's Harsanyi selectope collapses to `{shapleyValue f i}` iff `f` is globally additive. -/
theorem universal_selectope_collapse_iff_additive [Fintype ι] (f : Finset ι → ℝ) :
    (∀ (i : ι) (a : Finset ι → ι → ℝ), IsHarsanyiShare a →
      harsanyiPayoff f a i = shapleyValue f i) ↔ IsAdditiveSetFn f := by
  rw [(synergy_zero_iff_all_2faces_flat f).1]
  constructor
  · intro hall T hcard
    obtain ⟨i, hiT⟩ := Finset.card_pos.mp (by omega : 0 < T.card)
    exact (player_local_selectope_collapse_iff_higher_dividends_zero f i).mp (hall i) T hiT hcard
  · intro hzero i
    exact (player_local_selectope_collapse_iff_higher_dividends_zero f i).mpr
      (fun T _ hcard => hzero T hcard)

/-- Explicit 3-player witness separating player-local collapse from global additivity: player `0`
contributes a decoupled additive effect `3`, while players `1` and `2` carry a pairwise synergy `1`. -/
def partialCollapseWitness (S : Finset (Fin 3)) : ℝ :=
  (if (0 : Fin 3) ∈ S then 3 else 0) + (if (1 : Fin 3) ∈ S ∧ (2 : Fin 3) ∈ S then 1 else 0)

theorem partialCollapseWitness_player0_collapse :
    ∀ a, IsHarsanyiShare a →
      harsanyiPayoff partialCollapseWitness a (0 : Fin 3) =
        shapleyValue partialCollapseWitness (0 : Fin 3) := by
  rw [player_local_selectope_collapse_iff_constant_marginal]
  intro S h0
  have h01 : (0 : Fin 3) ≠ 1 := by decide
  have h02 : (0 : Fin 3) ≠ 2 := by decide
  simp [partialCollapseWitness, h0, h01.symm, h02.symm]

theorem partialCollapseWitness_player0_shapley :
    shapleyValue partialCollapseWitness (0 : Fin 3) = 3 := by
  have hflat := (player_local_selectope_collapse_iff_higher_dividends_zero
    partialCollapseWitness (0 : Fin 3)).mp partialCollapseWitness_player0_collapse
  have hw := (selectopeWidth_eq_zero_iff_higher_dividends_zero
    partialCollapseWitness (0 : Fin 3)).mpr hflat
  have h1 := selectopeLower_le_shapleyValue partialCollapseWitness (0 : Fin 3)
  have h2 := shapleyValue_le_selectopeUpper partialCollapseWitness (0 : Fin 3)
  have hlow : selectopeLower partialCollapseWitness (0 : Fin 3) =
      mobiusSynergy partialCollapseWitness {(0 : Fin 3)} := by
    unfold selectopeLower
    have hz : ∑ T ∈ incidentMulti (0 : Fin 3), min 0 (mobiusSynergy partialCollapseWitness T) = 0 :=
      Finset.sum_eq_zero fun T hT => by
        have ht := (Finset.mem_filter.mp hT).2
        rw [hflat T ht.1 ht.2, min_self]
    rw [hz, add_zero]
  have hsing : mobiusSynergy partialCollapseWitness {(0 : Fin 3)} = 3 := by
    rw [mobiusSynergy_singleton]; norm_num [partialCollapseWitness]
  unfold selectopeWidth at hw; linarith

theorem partialCollapseWitness_twoFaceCurl_12 :
    twoFaceCurl partialCollapseWitness ∅ (1 : Fin 3) 2 = 1 := by
  have h01 : (0 : Fin 3) ≠ 1 := by decide
  have h02 : (0 : Fin 3) ≠ 2 := by decide
  have h12 : (1 : Fin 3) ≠ 2 := by decide
  norm_num [twoFaceCurl, partialCollapseWitness, h01, h02, h12, h01.symm, h02.symm, h12.symm]

theorem partialCollapseWitness_not_additive : ¬ IsAdditiveSetFn partialCollapseWitness := by
  intro hadd
  have hflat := (synergy_zero_iff_all_2faces_flat partialCollapseWitness).2.1.mp hadd
  have h0 := hflat ∅ 1 2 (by simp) (by simp) (by decide)
  rw [partialCollapseWitness_twoFaceCurl_12] at h0
  norm_num at h0

theorem partialCollapseWitness_player1_width_ge_one :
    1 ≤ selectopeWidth partialCollapseWitness (1 : Fin 3) := by
  have h := selectopeWidth_ge_abs_twoFaceCurl partialCollapseWitness ∅ 1 2
    (by simp) (by simp) (by decide)
  simpa [partialCollapseWitness_twoFaceCurl_12] using h

end PlayerLocalSelectopeCollapse

/-! ## Part IV — Shared-Carrier Response Reconciliation, `choose(n, 2)` Telescoping & Hotspots -/

section SharedResponseReconciliation

variable {I B : Type*} [DecidableEq I]

/-- Total additive cost of subassembly `S` at shared carrier choice `b`. -/
def carrierCost (E : I → B → ℝ) (S : Finset I) (b : B) : ℝ := ∑ i ∈ S, E i b

/-- Attained minimum response over a shared carrier `B`: `F(S) = min_{b ∈ B} ∑_{i ∈ S} E_i(b)`. -/
structure SharedResponse (E : I → B → ℝ) (F : Finset I → ℝ) : Prop where
  lower : ∀ S b, F S ≤ carrierCost E S b
  attained : ∀ S, ∃ b, carrierCost E S b = F S

/-- Shared-carrier reconciliation gap: excess of joint minimum over sum of isolated minima. -/
def reconciliationGap (F : Finset I → ℝ) (S : Finset I) : ℝ := F S - ∑ i ∈ S, F {i}

/-- Modular additive shift by component constants `c : I → ℝ`. -/
def modularOffsets (c : I → ℝ) (S : Finset I) : ℝ := ∑ i ∈ S, c i

/-- Set function shifted by modular offsets `c`. -/
def shiftedSetFn (F : Finset I → ℝ) (c : I → ℝ) (S : Finset I) : ℝ := F S + modularOffsets c S

omit [DecidableEq I] in
theorem finite_response_exists [Fintype B] [Nonempty B] (E : I → B → ℝ) :
    ∃ F, SharedResponse E F := by
  classical
  have hm : ∀ S : Finset I, ∃ b, ∀ x, carrierCost E S b ≤ carrierCost E S x := fun S => by
    obtain ⟨b, _, hb⟩ := exists_min_image univ (carrierCost E S) univ_nonempty
    exact ⟨b, fun x => hb x (mem_univ x)⟩
  choose b hb using hm
  exact ⟨fun S => carrierCost E S (b S), ⟨hb, fun S => ⟨b S, rfl⟩⟩⟩

omit [DecidableEq I] in
theorem response_empty {E : I → B → ℝ} {F : Finset I → ℝ} (h : SharedResponse E F) :
    F ∅ = 0 := by
  obtain ⟨b, hb⟩ := h.attained ∅
  simpa [carrierCost] using hb.symm

omit [DecidableEq I] in
theorem singleton_lower {E : I → B → ℝ} {F : Finset I → ℝ} (h : SharedResponse E F)
    (i : I) (b : B) : F {i} ≤ E i b := by
  simpa [carrierCost] using h.lower {i} b

omit [DecidableEq I] in
theorem reconciliationGap_nonneg {E : I → B → ℝ} {F : Finset I → ℝ}
    (h : SharedResponse E F) (S : Finset I) : 0 ≤ reconciliationGap F S := by
  obtain ⟨b, hb⟩ := h.attained S
  have hl := sum_le_sum (fun i (_ : i ∈ S) => singleton_lower h i b)
  dsimp [reconciliationGap]; rw [← hb]; exact sub_nonneg.mpr hl

omit [DecidableEq I] in
/-- The reconciliation gap vanishes iff a single carrier choice simultaneously minimizes every
component in `S`. -/
theorem reconciliationGap_zero_iff {E : I → B → ℝ} {F : Finset I → ℝ}
    (h : SharedResponse E F) (S : Finset I) :
    reconciliationGap F S = 0 ↔ ∃ b, ∀ i ∈ S, E i b = F {i} := by
  rw [reconciliationGap, sub_eq_zero]
  constructor
  · intro heq
    obtain ⟨b, hb⟩ := h.attained S
    refine ⟨b, fun i hi => ?_⟩
    have hsum : ∑ j ∈ S, E j b = ∑ j ∈ S, F {j} := hb.trans heq
    have hle : ∀ j ∈ S, F {j} ≤ E j b := fun j _ => singleton_lower h j b
    exact ((Finset.sum_eq_sum_iff_of_le hle).mp hsum.symm i hi).symm
  · rintro ⟨b, hb⟩
    have h1 : carrierCost E S b = ∑ i ∈ S, F {i} := Finset.sum_congr rfl hb
    have h2 : F S ≤ ∑ i ∈ S, F {i} := h1 ▸ h.lower S b
    obtain ⟨b', hb'⟩ := h.attained S
    have h3 : ∑ i ∈ S, F {i} ≤ F S :=
      hb' ▸ Finset.sum_le_sum fun i _ => singleton_lower h i b'
    exact le_antisymm h2 h3

theorem low_order_sum (F : Finset I → ℝ) (S : Finset I) (h0 : F ∅ = 0) :
    ∑ T ∈ S.powerset.filter (fun T => T.card ≤ 1), mobiusSynergy F T = ∑ i ∈ S, F {i} := by
  have he : S.powerset.filter (fun T => T.card ≤ 1) =
      insert ∅ (S.image (fun i => ({i} : Finset I))) := by
    ext T
    simp only [mem_filter, mem_powerset, mem_insert, mem_image]
    constructor
    · rintro ⟨hTS, hc⟩
      rcases Nat.le_one_iff_eq_zero_or_eq_one.mp hc with hz | ho
      · exact Or.inl (card_eq_zero.mp hz)
      · obtain ⟨i, rfl⟩ := card_eq_one.mp ho
        exact Or.inr ⟨i, hTS (by simp), rfl⟩
    · rintro (rfl | ⟨i, hi, rfl⟩)
      · simp
      · exact ⟨singleton_subset_iff.mpr hi, by simp⟩
  rw [he, sum_insert (by simp)]
  have hi : Set.InjOn (fun i : I => ({i} : Finset I)) ↑S := fun i _ j _ hij => by simpa using hij
  rw [sum_image hi]
  have hz : mobiusSynergy F ∅ = 0 := by simp [mobiusSynergy, h0]
  simp only [hz, zero_add, mobiusSynergy_singleton, h0, sub_zero]

/-- **Exact Higher-Order Möbius Bridge:** Whenever `F ∅ = 0`, the reconciliation gap equals the
exact sum of all Harsanyi–Möbius dividends of order `|T| ≥ 2`. -/
theorem gap_eq_higher_interactions (F : Finset I → ℝ) (S : Finset I) (h0 : F ∅ = 0) :
    reconciliationGap F S =
      ∑ T ∈ S.powerset.filter (fun T => 2 ≤ T.card), mobiusSynergy F T := by
  have hp := sum_filter_add_sum_filter_not S.powerset
    (fun T : Finset I => T.card ≤ 1) (mobiusSynergy F)
  rw [low_order_sum F S h0, mobius_harsanyi_inversion F S] at hp
  have he : S.powerset.filter (fun T => ¬ T.card ≤ 1) =
      S.powerset.filter (fun T => 2 ≤ T.card) := by
    congr 1; funext T; exact propext (by omega)
  rw [he] at hp
  dsimp [reconciliationGap]; linarith

theorem response_gap_eq_higher {E : I → B → ℝ} {F : Finset I → ℝ}
    (h : SharedResponse E F) (S : Finset I) :
    reconciliationGap F S =
      ∑ T ∈ S.powerset.filter (fun T => 2 ≤ T.card), mobiusSynergy F T :=
  gap_eq_higher_interactions F S (response_empty h)

/-- Modular offsets have zero Möbius synergy on every coalition of order `|T| ≥ 2`. -/
theorem modularOffsets_higher_zero (c : I → ℝ) (T : Finset I) (hc : 2 ≤ T.card) :
    mobiusSynergy (modularOffsets c) T = 0 := by
  obtain ⟨i, hi⟩ := card_pos.mp (by omega : 0 < T.card)
  have hn : (T.erase i).Nonempty := by
    apply card_pos.mp; rw [card_erase_of_mem hi]; omega
  have he : mobiusSynergy (fun U => modularOffsets c (insert i U)) (T.erase i) =
      mobiusSynergy (fun U => c i + modularOffsets c U) (T.erase i) := by
    refine Finset.sum_congr rfl fun U hU => ?_
    have hiU : i ∉ U := fun hx => (notMem_erase i T) ((mem_powerset.mp hU) hx)
    simp [modularOffsets, sum_insert hiU]
  rw [← insert_erase hi, mobiusSynergy_insert_recurrence _ (notMem_erase i T)]
  have hdiff : (fun U => modularOffsets c (insert i U) - modularOffsets c U) =
      fun U => (modularOffsets c (insert i U)) - (modularOffsets c U) := rfl
  rw [hdiff, mobiusSynergy_sub, he, mobiusSynergy_add, mobiusSynergy_const_nonempty _ _ hn]
  ring

/-- Modular shifts leave every order `≥ 2` Harsanyi synergy invariant. -/
theorem mobiusSynergy_shift_higher (F : Finset I → ℝ) (c : I → ℝ)
    (T : Finset I) (hc : 2 ≤ T.card) :
    mobiusSynergy (shiftedSetFn F c) T = mobiusSynergy F T := by
  change mobiusSynergy (fun S => F S + modularOffsets c S) T = _
  rw [mobiusSynergy_add, modularOffsets_higher_zero c T hc, add_zero]

/-- Modular shifts preserve every disjoint 2-face curl. -/
theorem twoFaceCurl_shift (f : Finset I → ℝ) (c : I → ℝ)
    (S : Finset I) (a b : I) (ha : a ∉ S) (hb : b ∉ S) (hab : a ≠ b) :
    twoFaceCurl (shiftedSetFn f c) S a b = twoFaceCurl f S a b := by
  unfold twoFaceCurl shiftedSetFn modularOffsets
  rw [Finset.sum_insert (by simp [Finset.mem_insert, hab, ha]),
    Finset.sum_insert hb, Finset.sum_insert ha]; ring

/-- Modular shift equivariance of `shapleyValue`. -/
theorem shapleyValue_shift [Fintype I] (f : Finset I → ℝ) (c : I → ℝ) (i : I) :
    shapleyValue (shiftedSetFn f c) i = shapleyValue f i + c i := by
  have hfun : shiftedSetFn f c = fun S => (1 : ℝ) * f S + (1 : ℝ) * modularOffsets c S := by
    funext S; simp [shiftedSetFn]
  have hadd : shapleyValue (shiftedSetFn f c) i =
      shapleyValue f i + shapleyValue (modularOffsets c) i := by
    rw [hfun, shapley_linear]; ring
  have hoff : shapleyValue (modularOffsets c) i = c i :=
    (shapley_exact_for_additive 0 c (fun S => by simp [modularOffsets])).1 i
  rw [hadd, hoff]

omit [DecidableEq I] in
theorem gap_as_shift (F : Finset I → ℝ) :
    reconciliationGap F = shiftedSetFn F (fun i => -F {i}) := by
  funext S; simp [reconciliationGap, shiftedSetFn, modularOffsets, sum_neg_distrib, sub_eq_add_neg]

theorem mobiusSynergy_gap_eq (F : Finset I → ℝ) (h0 : F ∅ = 0) (T : Finset I) :
    mobiusSynergy (reconciliationGap F) T =
      if 2 ≤ T.card then mobiusSynergy F T else 0 := by
  split_ifs with hc
  · rw [gap_as_shift]; exact mobiusSynergy_shift_higher F _ T hc
  · rcases Nat.le_one_iff_eq_zero_or_eq_one.mp (by omega : T.card ≤ 1) with hz | ho
    · have he := card_eq_zero.mp hz; subst T; simp [mobiusSynergy, reconciliationGap, h0]
    · obtain ⟨i, rfl⟩ := card_eq_one.mp ho
      rw [mobiusSynergy_singleton]; simp [reconciliationGap, h0]

theorem shapleyValue_gap [Fintype I] (f : Finset I → ℝ) (i : I) :
    shapleyValue (reconciliationGap f) i = shapleyValue f i - f {i} := by
  rw [gap_as_shift, shapleyValue_shift]; ring

/-- Superadditivity of any shared-carrier response on disjoint subassemblies. -/
theorem response_superadditive {E : I → B → ℝ} {F : Finset I → ℝ}
    (h : SharedResponse E F) {S T : Finset I} (hdisj : Disjoint S T) :
    F S + F T ≤ F (S ∪ T) := by
  obtain ⟨b, hb⟩ := h.attained (S ∪ T)
  have hsplit : carrierCost E (S ∪ T) b = carrierCost E S b + carrierCost E T b :=
    Finset.sum_union hdisj
  linarith [h.lower S b, h.lower T b]

/-- Monotonicity of the reconciliation gap under subset inclusion. -/
theorem response_gap_mono {E : I → B → ℝ} {F : Finset I → ℝ}
    (h : SharedResponse E F) {S T : Finset I} (hST : S ⊆ T) :
    reconciliationGap F S ≤ reconciliationGap F T := by
  obtain ⟨b, hb⟩ := h.attained T
  have hcost : carrierCost E T b = carrierCost E S b + carrierCost E (T \ S) b := by
    unfold carrierCost
    rw [← Finset.sum_union Finset.disjoint_sdiff, Finset.union_sdiff_of_subset hST]
  have hsing : ∑ i ∈ T, F {i} = (∑ i ∈ S, F {i}) + ∑ i ∈ T \ S, F {i} := by
    rw [← Finset.sum_union Finset.disjoint_sdiff, Finset.union_sdiff_of_subset hST]
  have hrest : ∑ i ∈ T \ S, F {i} ≤ carrierCost E (T \ S) b :=
    Finset.sum_le_sum fun i _ => singleton_lower h i b
  unfold reconciliationGap
  linarith [h.lower S b]

omit [DecidableEq I] in
theorem response_gap_univ_zero_iff_simultaneous_min [Fintype I] {E : I → B → ℝ}
    {F : Finset I → ℝ} (h : SharedResponse E F) :
    reconciliationGap F Finset.univ = 0 ↔ ∃ b : B, ∀ i : I, E i b = F {i} := by
  simpa using reconciliationGap_zero_iff h Finset.univ

theorem response_gap_univ_zero_iff_additive [Fintype I] {E : I → B → ℝ}
    {F : Finset I → ℝ} (h : SharedResponse E F) :
    reconciliationGap F Finset.univ = 0 ↔ IsAdditiveSetFn F := by
  constructor
  · intro hgap
    refine ⟨0, fun i => F {i}, fun S => ?_⟩
    have hle : reconciliationGap F S ≤ 0 := hgap ▸ response_gap_mono h (Finset.subset_univ S)
    have hge : 0 ≤ reconciliationGap F S := reconciliationGap_nonneg h S
    have hz : reconciliationGap F S = 0 := le_antisymm hle hge
    unfold reconciliationGap at hz; linarith
  · intro hadd
    have hval := additive_eq_empty_add_sum_singletons hadd Finset.univ
    have h0 := response_empty h
    unfold reconciliationGap
    simp only [h0, zero_add, sub_zero] at hval
    linarith

theorem response_gap_univ_zero_iff_higher_synergy_zero [Fintype I] {E : I → B → ℝ}
    {F : Finset I → ℝ} (h : SharedResponse E F) :
    reconciliationGap F Finset.univ = 0 ↔ ∀ T : Finset I, 2 ≤ T.card → mobiusSynergy F T = 0 :=
  (response_gap_univ_zero_iff_additive h).trans (synergy_zero_iff_all_2faces_flat F).1

theorem response_gap_univ_zero_iff_all_2faces_flat [Fintype I] {E : I → B → ℝ}
    {F : Finset I → ℝ} (h : SharedResponse E F) :
    reconciliationGap F Finset.univ = 0 ↔
      ∀ (S : Finset I) (a b : I), a ∉ S → b ∉ S → a ≠ b → twoFaceCurl F S a b = 0 :=
  (response_gap_univ_zero_iff_additive h).trans (synergy_zero_iff_all_2faces_flat F).2.1

theorem response_gap_univ_zero_iff_all_2faces_exact [Fintype I] {E : I → B → ℝ}
    {F : Finset I → ℝ} (h : SharedResponse E F) :
    reconciliationGap F Finset.univ = 0 ↔
      ∀ (S : Finset I) (a b : I), a ∉ S → b ∉ S → a ≠ b →
        IsExact squareGraph (squareCochain (faceField F S a b)) :=
  (response_gap_univ_zero_iff_additive h).trans (synergy_zero_iff_all_2faces_flat F).2.2

theorem response_gap_univ_zero_iff_universal_selectope_collapse [Fintype I] {E : I → B → ℝ}
    {F : Finset I → ℝ} (h : SharedResponse E F) :
    reconciliationGap F Finset.univ = 0 ↔
      ∀ (i : I) (a : Finset I → I → ℝ), IsHarsanyiShare a →
        harsanyiPayoff F a i = shapleyValue F i :=
  (response_gap_univ_zero_iff_additive h).trans (universal_selectope_collapse_iff_additive F).symm

/-- Direct end-to-end equivalence between simultaneous shared-carrier minimization and
player-universal Harsanyi–Shapley selectope collapse. -/
theorem response_simultaneous_min_iff_universal_selectope_collapse [Fintype I] {E : I → B → ℝ}
    {F : Finset I → ℝ} (h : SharedResponse E F) :
    (∃ b : B, ∀ i : I, E i b = F {i}) ↔
      ∀ (i : I) (a : Finset I → I → ℝ), IsHarsanyiShare a →
        harsanyiPayoff F a i = shapleyValue F i :=
  (response_gap_univ_zero_iff_simultaneous_min h).symm.trans
    (response_gap_univ_zero_iff_universal_selectope_collapse h)

/-- Planted adversary showing `SharedResponse E F` is essential for `gap F univ = 0 → additive`. -/
def zeroUnivGapAdversary (S : Finset (Fin 3)) : ℝ :=
  if S = {(0 : Fin 3), 1} then 1 else 0

theorem zeroUnivGapAdversary_gap_univ :
    reconciliationGap zeroUnivGapAdversary Finset.univ = 0 := by
  have huniv : (Finset.univ : Finset (Fin 3)) = {0, 1, 2} := by decide
  have h1 : ({(0 : Fin 3), 1, 2} : Finset (Fin 3)) ≠ {0, 1} := by decide
  have h2 : ({(0 : Fin 3)} : Finset (Fin 3)) ≠ {0, 1} := by decide
  have h3 : ({(1 : Fin 3)} : Finset (Fin 3)) ≠ {0, 1} := by decide
  have h4 : ({(2 : Fin 3)} : Finset (Fin 3)) ≠ {0, 1} := by decide
  rw [reconciliationGap, huniv]
  norm_num [zeroUnivGapAdversary, h1, h2, h3, h4]

theorem zeroUnivGapAdversary_not_additive : ¬ IsAdditiveSetFn zeroUnivGapAdversary := by
  intro hadd
  have hflat := (synergy_zero_iff_all_2faces_flat zeroUnivGapAdversary).2.1.mp hadd
  have h0 := hflat ∅ 0 1 (by simp) (by simp) (by decide)
  have h2 : ({(0 : Fin 3)} : Finset (Fin 3)) ≠ {0, 1} := by decide
  have h3 : ({(1 : Fin 3)} : Finset (Fin 3)) ≠ {0, 1} := by decide
  have h4 : (∅ : Finset (Fin 3)) ≠ {(0 : Fin 3), 1} := by decide
  norm_num [twoFaceCurl, zeroUnivGapAdversary, h2, h3, h4] at h0

theorem zeroUnivGapAdversary_not_response {C : Type*} (E : Fin 3 → C → ℝ) :
    ¬ SharedResponse E zeroUnivGapAdversary := fun hresp =>
  zeroUnivGapAdversary_not_additive
    ((response_gap_univ_zero_iff_additive hresp).mp zeroUnivGapAdversary_gap_univ)

section ArbitraryOrderWitness

variable [Fintype I] [Nonempty I]

def oneHotField (i b : I) : ℝ := if i = b then 1 else 0
def fullOnlyResponse (S : Finset I) : ℝ := if S = univ then 1 else 0

omit [Fintype I] [Nonempty I] in
theorem oneHotField_cost (S : Finset I) (b : I) :
    carrierCost oneHotField S b = if b ∈ S then 1 else 0 := by
  classical simp [carrierCost, oneHotField]

theorem oneHot_response : SharedResponse (oneHotField : I → I → ℝ) fullOnlyResponse := by
  classical
  constructor
  · intro S b; rw [oneHotField_cost]
    by_cases hS : S = univ
    · simp [fullOnlyResponse, hS]
    · simp only [fullOnlyResponse, if_neg hS]; split_ifs <;> norm_num
  · intro S
    by_cases hS : S = univ
    · obtain ⟨b⟩ := ‹Nonempty I›
      exact ⟨b, by simp [oneHotField_cost, fullOnlyResponse, hS]⟩
    · have hex : ∃ b, b ∉ S := by
        by_contra hn; push Not at hn; exact hS (eq_univ_of_forall hn)
      obtain ⟨b, hb⟩ := hex
      exact ⟨b, by simp [oneHotField_cost, fullOnlyResponse, hS, hb]⟩

/-- Arbitrary-order pure interaction witness: every proper subassembly has zero response and zero
Möbius synergy, while the grand coalition alone has response `1` and Möbius synergy `1`. -/
theorem arbitrary_order_witness :
    SharedResponse (oneHotField : I → I → ℝ) fullOnlyResponse ∧
    (∀ T : Finset I, T ≠ univ → fullOnlyResponse T = 0 ∧ mobiusSynergy fullOnlyResponse T = 0) ∧
    fullOnlyResponse (univ : Finset I) = 1 ∧
    mobiusSynergy fullOnlyResponse (univ : Finset I) = 1 := by
  refine ⟨oneHot_response, fun T hT => ⟨by simp [fullOnlyResponse, hT], ?_⟩,
    by simp [fullOnlyResponse], ?_⟩
  · refine sum_eq_zero fun U hU => ?_
    have hU' : U ≠ univ := fun he =>
      hT (eq_univ_of_forall fun i => (mem_powerset.mp hU) (by simp [he]))
    simp [fullOnlyResponse, hU']
  · unfold mobiusSynergy
    rw [sum_eq_single univ]
    · simp [fullOnlyResponse]
    · intro U _ hU; simp [fullOnlyResponse, hU]
    · simp

end ArbitraryOrderWitness

/-! ### Exact `choose(n, 2)` 2-Face Curl Telescoping, Hotspot Law & `conflictResponse` Witness -/

/-- Prefix subset `{e 0, ..., e (j - 1)}` for an enumeration `e : Fin n ↪ I`. -/
def prefixSet {n : ℕ} (e : Fin n ↪ I) (j : Fin n) : Finset I :=
  ((Finset.univ : Finset (Fin n)).filter (fun r => r < j)).map e

/-- Strictly ordered index pairs `{(j, k) | j < k}` on `Fin n`. -/
def orderedPairs (n : ℕ) : Finset (Fin n × Fin n) :=
  (Finset.univ : Finset (Fin n × Fin n)).filter (fun p => p.1 < p.2)

omit [DecidableEq I] in
private lemma prefixSet_zero {n : ℕ} (e : Fin (n + 1) ↪ I) : prefixSet e 0 = ∅ := by
  ext x; simp [prefixSet]

private lemma prefixSet_succ {n : ℕ} (e : Fin (n + 1) ↪ I) (j : Fin n) :
    prefixSet e j.succ = insert (e j.castSucc) (prefixSet e j.castSucc) := by
  ext x
  simp only [prefixSet, Finset.mem_map, Finset.mem_filter, Finset.mem_univ, true_and,
    Finset.mem_insert]
  constructor
  · rintro ⟨r, hr, rfl⟩
    by_cases hEq : r = j.castSucc
    · exact Or.inl (congrArg e hEq)
    · exact Or.inr ⟨r, lt_of_le_of_ne (Fin.le_castSucc_iff.mpr hr) hEq, rfl⟩
  · rintro (rfl | ⟨r, hr, rfl⟩)
    · exact ⟨j.castSucc, Fin.castSucc_lt_succ, rfl⟩
    · exact ⟨r, hr.trans Fin.castSucc_lt_succ, rfl⟩

omit [DecidableEq I] in
private lemma prefixSet_castSucc_eq {n : ℕ} (e : Fin (n + 1) ↪ I) (j : Fin n) :
    prefixSet e j.castSucc = prefixSet (Fin.castSuccEmb.trans e) j := by
  ext x
  simp only [prefixSet, Finset.mem_map, Finset.mem_filter, Finset.mem_univ, true_and,
    Function.Embedding.trans_apply, Fin.castSuccEmb_apply]
  constructor
  · rintro ⟨r, hr, rfl⟩; exact ⟨⟨r.1, lt_trans hr j.2⟩, hr, rfl⟩
  · rintro ⟨r, hr, rfl⟩; exact ⟨r.castSucc, hr, rfl⟩

omit [DecidableEq I] in
private lemma prefixSet_last {n : ℕ} (e : Fin (n + 1) ↪ I) :
    prefixSet e (Fin.last n) = Finset.univ.map (Fin.castSuccEmb.trans e) := by
  ext x
  simp only [prefixSet, Finset.mem_map, Finset.mem_filter, Finset.mem_univ, true_and,
    Function.Embedding.trans_apply, Fin.castSuccEmb_apply]
  constructor
  · rintro ⟨r, hr, rfl⟩; exact ⟨⟨r.1, hr⟩, rfl⟩
  · rintro ⟨r, rfl⟩; exact ⟨r.castSucc, Fin.castSucc_lt_last r, rfl⟩

omit [DecidableEq I] in
private lemma notMem_prefixSet_of_le {n : ℕ} (e : Fin n ↪ I) {j k : Fin n} (hjk : j ≤ k) :
    e k ∉ prefixSet e j := by
  simp only [prefixSet, Finset.mem_map, Finset.mem_filter, Finset.mem_univ, true_and]
  rintro ⟨r, hr, hEq⟩
  have hrk : r = k := e.injective hEq
  subst hrk; exact not_lt_of_ge hjk hr

private def castSuccPairEmb (n : ℕ) : (Fin n × Fin n) ↪ (Fin (n + 1) × Fin (n + 1)) :=
  ⟨fun p => (p.1.castSucc, p.2.castSucc), fun _ _ h =>
    Prod.ext (Fin.castSucc_injective n (congrArg Prod.fst h))
      (Fin.castSucc_injective n (congrArg Prod.snd h))⟩

private def lastPairEmb (n : ℕ) : Fin n ↪ (Fin (n + 1) × Fin (n + 1)) :=
  ⟨fun j => (j.castSucc, Fin.last n), fun _ _ h =>
    Fin.castSucc_injective n (congrArg Prod.fst h)⟩

private lemma orderedPairs_succ_partition (n : ℕ) :
    orderedPairs (n + 1) =
      (orderedPairs n).map (castSuccPairEmb n) ∪ (Finset.univ : Finset (Fin n)).map (lastPairEmb n) := by
  ext ⟨j, k⟩
  simp only [orderedPairs, Finset.mem_union, Finset.mem_map, Finset.mem_filter,
    Finset.mem_univ, true_and, castSuccPairEmb, lastPairEmb, Function.Embedding.coeFn_mk,
    Prod.mk.injEq]
  constructor
  · intro hjk
    by_cases hk : k = Fin.last n
    · subst hk; exact Or.inr ⟨⟨j.1, hjk⟩, Fin.ext rfl, rfl⟩
    · have hklt : k.1 < n :=
        Nat.lt_of_le_of_ne (Nat.lt_succ_iff.mp k.2) (fun h => hk (Fin.ext h))
      exact Or.inl ⟨(⟨j.1, lt_trans hjk hklt⟩, ⟨k.1, hklt⟩), hjk, Fin.ext rfl, Fin.ext rfl⟩
  · rintro (⟨⟨a, b⟩, hab, h1, h2⟩ | ⟨a, h1, h2⟩)
    · rw [← h1, ← h2]; exact hab
    · rw [← h1, ← h2]; exact Fin.castSucc_lt_last a

private lemma orderedPairs_succ_disjoint (n : ℕ) :
    Disjoint ((orderedPairs n).map (castSuccPairEmb n))
      ((Finset.univ : Finset (Fin n)).map (lastPairEmb n)) := by
  refine Finset.disjoint_left.mpr fun p hp1 hp2 => ?_
  rcases Finset.mem_map.mp hp1 with ⟨⟨a, b⟩, _, rfl⟩
  rcases Finset.mem_map.mp hp2 with ⟨c, _, hEq⟩
  exact (Fin.castSucc_lt_last b).ne (congrArg Prod.snd hEq).symm

theorem card_orderedPairs (n : ℕ) : (orderedPairs n).card = n.choose 2 := by
  induction n with
  | zero => decide
  | succ n ih =>
    rw [orderedPairs_succ_partition, Finset.card_union_of_disjoint (orderedPairs_succ_disjoint n),
      Finset.card_map, Finset.card_map, Finset.card_fin, ih, Nat.choose_succ_succ,
      Nat.choose_one_right]; ring

private lemma fin_sum_telescope {n : ℕ} (g : Fin (n + 1) → ℝ) :
    ∑ j : Fin n, (g j.succ - g j.castSucc) = g (Fin.last n) - g 0 := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Fin.sum_univ_castSucc]
    have hcongr : ∑ i : Fin n, (g i.castSucc.succ - g i.castSucc.castSucc) =
        ∑ i : Fin n, (g i.succ.castSucc - g i.castSucc.castSucc) :=
      Finset.sum_congr rfl fun i _ => by rw [show i.castSucc.succ = i.succ.castSucc from Fin.ext rfl]
    rw [hcongr, ih (fun r => g r.castSucc)]
    have hsucc_last : (Fin.last n).succ = Fin.last (n + 1) := rfl
    have h0 : (0 : Fin (n + 1)).castSucc = (0 : Fin (n + 2)) := rfl
    rw [hsucc_last, h0]; ring

private lemma marginal_telescope {n : ℕ} (f : Finset I → ℝ) (e : Fin (n + 1) ↪ I) :
    (f (insert (e (Fin.last n)) (prefixSet e (Fin.last n))) - f (prefixSet e (Fin.last n))) -
      (f {e (Fin.last n)} - f ∅) =
      ∑ j : Fin n, twoFaceCurl f (prefixSet e j.castSucc) (e (Fin.last n)) (e j.castSucc) := by
  let g : Fin (n + 1) → ℝ := fun r =>
    f (insert (e (Fin.last n)) (prefixSet e r)) - f (prefixSet e r)
  have htel : ∑ j : Fin n, (g j.succ - g j.castSucc) = g (Fin.last n) - g 0 :=
    fin_sum_telescope g
  have h0 : g 0 = f {e (Fin.last n)} - f ∅ := by simp [g, prefixSet_zero]
  rw [← h0, ← htel]
  refine Finset.sum_congr rfl fun j _ => ?_
  dsimp [g]; rw [prefixSet_succ e j]; unfold twoFaceCurl; ring

/-- **Exact `choose(n, 2)` Telescoping Identity for Reconciliation Gap:**
For every set function `f` with `f ∅ = 0` and every ordering `e : Fin n ↪ I`,
`reconciliationGap f (univ.map e)` equals the exact sum of `n.choose 2` disjoint 2-face curls
along the prefix filtration of `e`. -/
theorem gap_eq_sum_telescoping_twoFaceCurl {n : ℕ} (f : Finset I → ℝ) (h0 : f ∅ = 0)
    (e : Fin n ↪ I) :
    reconciliationGap f (Finset.univ.map e) =
      ∑ p ∈ orderedPairs n, twoFaceCurl f (prefixSet e p.1) (e p.2) (e p.1) := by
  induction n with
  | zero => simp [reconciliationGap, orderedPairs, h0]
  | succ n ih =>
    let e' : Fin n ↪ I := Fin.castSuccEmb.trans e
    have huniv_map : Finset.univ.map e = insert (e (Fin.last n)) (Finset.univ.map e') := by
      ext x
      simp only [Finset.mem_map, Finset.mem_univ, true_and, Finset.mem_insert, e',
        Function.Embedding.trans_apply, Fin.castSuccEmb_apply]
      constructor
      · rintro ⟨r, rfl⟩
        by_cases hr : r = Fin.last n
        · exact Or.inl (congrArg e hr)
        · have hlt : r.1 < n := Nat.lt_of_le_of_ne (Nat.lt_succ_iff.mp r.2) (fun h => hr (Fin.ext h))
          exact Or.inr ⟨⟨r.1, hlt⟩, rfl⟩
      · rintro (rfl | ⟨r, rfl⟩)
        · exact ⟨Fin.last n, rfl⟩
        · exact ⟨r.castSucc, rfl⟩
    have hnotmem : e (Fin.last n) ∉ Finset.univ.map e' := by
      rw [← prefixSet_last e]; exact notMem_prefixSet_of_le e le_rfl
    have hgap_step : reconciliationGap f (Finset.univ.map e) =
        reconciliationGap f (Finset.univ.map e') +
        ((f (insert (e (Fin.last n)) (prefixSet e (Fin.last n))) - f (prefixSet e (Fin.last n))) -
          (f {e (Fin.last n)} - f ∅)) := by
      unfold reconciliationGap
      rw [huniv_map, Finset.sum_insert hnotmem, prefixSet_last e, h0]; ring
    rw [hgap_step, ih e', marginal_telescope f e, orderedPairs_succ_partition,
      Finset.sum_union (orderedPairs_succ_disjoint n), Finset.sum_map, Finset.sum_map]
    congr 1
    refine Finset.sum_congr rfl fun p _ => by simp [e', castSuccPairEmb, prefixSet_castSucc_eq]

/-- **Universal Signed 2-Face Curl Hotspot Bound:**
Every subset `S` with `|S| ≥ 2` contains a disjoint 2-face `(U, a, b)` inside `S` whose signed
Harsanyi curl is at least `reconciliationGap f S / choose(|S|, 2)`. -/
theorem exists_twoFaceCurl_ge_gap_div_choose (f : Finset I → ℝ) (h0 : f ∅ = 0)
    (S : Finset I) (hcard : 2 ≤ S.card) :
    ∃ (U : Finset I) (a b : I),
      U ⊆ S ∧ a ∈ S ∧ b ∈ S ∧ a ∉ U ∧ b ∉ U ∧ a ≠ b ∧
      reconciliationGap f S / (S.card.choose 2 : ℝ) ≤ twoFaceCurl f U a b := by
  let eqv := S.equivFin
  let e : Fin S.card ↪ I := ⟨fun k => (eqv.symm k).1, fun a b h => eqv.symm.injective (Subtype.ext h)⟩
  have hmap : Finset.univ.map e = S := by
    ext x
    simp only [Finset.mem_map, Finset.mem_univ, true_and, e, Function.Embedding.coeFn_mk]
    exact ⟨fun ⟨k, hk⟩ => hk ▸ (eqv.symm k).2, fun hx => ⟨eqv ⟨x, hx⟩, by simp⟩⟩
  have hsum := gap_eq_sum_telescoping_twoFaceCurl f h0 e
  rw [hmap] at hsum
  have hpos_nat : 0 < S.card.choose 2 := Nat.choose_pos hcard
  have hnonempty : (orderedPairs S.card).Nonempty :=
    Finset.card_pos.mp (by rw [card_orderedPairs]; exact hpos_nat)
  obtain ⟨p, hp_mem, hp_max⟩ := Finset.exists_max_image (orderedPairs S.card)
    (fun q => twoFaceCurl f (prefixSet e q.1) (e q.2) (e q.1)) hnonempty
  have hle_sum : reconciliationGap f S ≤
      (S.card.choose 2 : ℝ) * twoFaceCurl f (prefixSet e p.1) (e p.2) (e p.1) := by
    rw [hsum]
    calc ∑ q ∈ orderedPairs S.card, twoFaceCurl f (prefixSet e q.1) (e q.2) (e q.1)
        ≤ ∑ _q ∈ orderedPairs S.card, twoFaceCurl f (prefixSet e p.1) (e p.2) (e p.1) :=
          Finset.sum_le_sum fun q hq => hp_max q hq
      _ = ((orderedPairs S.card).card : ℝ) * twoFaceCurl f (prefixSet e p.1) (e p.2) (e p.1) := by
          rw [Finset.sum_const, nsmul_eq_mul]
      _ = (S.card.choose 2 : ℝ) * twoFaceCurl f (prefixSet e p.1) (e p.2) (e p.1) := by
          rw [card_orderedPairs]
  have hpos_real : (0 : ℝ) < (S.card.choose 2 : ℝ) := Nat.cast_pos.mpr hpos_nat
  have hdiv : reconciliationGap f S / (S.card.choose 2 : ℝ) ≤
      twoFaceCurl f (prefixSet e p.1) (e p.2) (e p.1) :=
    (div_le_iff₀ hpos_real).mpr (by simpa [mul_comm] using hle_sum)
  have hlt : p.1 < p.2 := (Finset.mem_filter.mp hp_mem).2
  refine ⟨prefixSet e p.1, e p.2, e p.1, ?_, (eqv.symm p.2).2, (eqv.symm p.1).2,
    notMem_prefixSet_of_le e hlt.le, notMem_prefixSet_of_le e le_rfl,
    fun hEq => hlt.ne (e.injective hEq).symm, hdiv⟩
  intro x hx
  rcases Finset.mem_map.mp hx with ⟨r, _, rfl⟩
  exact (eqv.symm r).2

omit [DecidableEq I] in
theorem card_ge_two_of_gap_pos (f : Finset I → ℝ) (h0 : f ∅ = 0) (S : Finset I)
    (hpos : 0 < reconciliationGap f S) : 2 ≤ S.card := by
  by_contra hlt
  rcases Nat.le_one_iff_eq_zero_or_eq_one.mp (by omega : S.card ≤ 1) with hz | ho
  · have hS : S = ∅ := Finset.card_eq_zero.mp hz
    subst hS; simp [reconciliationGap, h0] at hpos
  · obtain ⟨i, rfl⟩ := Finset.card_eq_one.mp ho
    simp [reconciliationGap] at hpos

/-- **Positive 2-Face Curl Hotspot Theorem for `SharedResponse`:**
Whenever `reconciliationGap F S > 0`, there exists a disjoint 2-face `(U, a, b)` inside `S` with
strictly positive Harsanyi curl `twoFaceCurl F U a b ≥ gap F S / choose(|S|, 2) > 0`. -/
theorem response_positive_gap_forces_positive_twoFaceCurl_hotspot {E : I → B → ℝ}
    {F : Finset I → ℝ} (h : SharedResponse E F)
    (S : Finset I) (hpos : 0 < reconciliationGap F S) :
    ∃ (U : Finset I) (a b : I),
      U ⊆ S ∧ a ∈ S ∧ b ∈ S ∧ a ∉ U ∧ b ∉ U ∧ a ≠ b ∧
      0 < reconciliationGap F S / (S.card.choose 2 : ℝ) ∧
      reconciliationGap F S / (S.card.choose 2 : ℝ) ≤ twoFaceCurl F U a b := by
  have h0 := response_empty h
  have hcard := card_ge_two_of_gap_pos F h0 S hpos
  have hchoose_pos : (0 : ℝ) < (S.card.choose 2 : ℝ) := Nat.cast_pos.mpr (Nat.choose_pos hcard)
  obtain ⟨U, a, b, hUS, haS, hbS, haU, hbU, hab, hbound⟩ :=
    exists_twoFaceCurl_ge_gap_div_choose F h0 S hcard
  exact ⟨U, a, b, hUS, haS, hbS, haU, hbU, hab, div_pos hpos hchoose_pos, hbound⟩

/-- Any shared-carrier response conflict `gap F S > 0` forces at least one member `a ∈ S` to have
Harsanyi selectope width at least `gap F S / choose(|S|, 2) > 0`. -/
theorem response_conflict_forces_selectope_width [Fintype I] {E : I → B → ℝ} {F : Finset I → ℝ}
    (h : SharedResponse E F) (S : Finset I) (hpos : 0 < reconciliationGap F S) :
    ∃ a ∈ S, reconciliationGap F S / (S.card.choose 2 : ℝ) ≤ selectopeWidth F a := by
  obtain ⟨U, a, b, _, haS, _, haU, hbU, hab, hdiv_pos, hcurl⟩ :=
    response_positive_gap_forces_positive_twoFaceCurl_hotspot h S hpos
  refine ⟨a, haS, ?_⟩
  have hnonneg : 0 ≤ twoFaceCurl F U a b := hdiv_pos.le.trans hcurl
  calc reconciliationGap F S / (S.card.choose 2 : ℝ)
      ≤ twoFaceCurl F U a b := hcurl
    _ = |twoFaceCurl F U a b| := (abs_of_nonneg hnonneg).symm
    _ ≤ selectopeWidth F a := selectopeWidth_ge_abs_twoFaceCurl F U a b haU hbU hab

/-- Any shared-carrier response conflict `gap F S > 0` forces every additive surrogate
`T ↦ c + ∑_{k ∈ T} a k` (including `shapleySurrogate F`) to suffer corner `L∞` error at least
`gap F S / (4 * choose(|S|, 2))` on some subset `T ⊆ S`. -/
theorem response_conflict_forces_additive_linf_floor {E : I → B → ℝ} {F : Finset I → ℝ}
    (h : SharedResponse E F) (S : Finset I) (hpos : 0 < reconciliationGap F S)
    (c : ℝ) (a : I → ℝ) :
    ∃ T ⊆ S,
      reconciliationGap F S / (4 * (S.card.choose 2 : ℝ)) ≤ |F T - (c + ∑ k ∈ T, a k)| := by
  obtain ⟨U, x, y, hUS, hxS, hyS, hxU, hyU, hxy, hdiv_pos, hcurl⟩ :=
    response_positive_gap_forces_positive_twoFaceCurl_hotspot h S hpos
  obtain ⟨T, hT_mem, hT_err⟩ :=
    additive_attribution_twoFace_linf_floor F c a U x y hxU hyU hxy
  have hTS : T ⊆ S := by
    simp only [Finset.mem_insert, Finset.mem_singleton] at hT_mem
    rcases hT_mem with rfl | rfl | rfl | rfl
    · exact hUS
    · exact Finset.insert_subset hyS hUS
    · exact Finset.insert_subset hxS hUS
    · exact Finset.insert_subset hxS (Finset.insert_subset hyS hUS)
  have hnonneg : 0 ≤ twoFaceCurl F U x y := hdiv_pos.le.trans hcurl
  refine ⟨T, hTS, ?_⟩
  calc reconciliationGap F S / (4 * (S.card.choose 2 : ℝ))
      = (reconciliationGap F S / (S.card.choose 2 : ℝ)) / 4 := by ring
    _ ≤ twoFaceCurl F U x y / 4 := div_le_div_of_nonneg_right hcurl (by norm_num)
    _ = |twoFaceCurl F U x y| / 4 := by rw [abs_of_nonneg hnonneg]
    _ ≤ |F T - (c + ∑ k ∈ T, a k)| := hT_err

/-- Sharpness witness for the `1 / choose(|S|, 2)` denominator: `pairCountFn S = choose(|S|, 2)`
attains exact equality `twoFaceCurl = gap / choose(|S|, 2) = 1` on every disjoint 2-face. -/
def pairCountFn (S : Finset I) : ℝ := (S.card.choose 2 : ℝ)

theorem pairCountFn_twoFaceCurl_eq_one (U : Finset I) (a b : I)
    (ha : a ∉ U) (hb : b ∉ U) (hab : a ≠ b) :
    twoFaceCurl pairCountFn U a b = 1 := by
  unfold twoFaceCurl pairCountFn
  rw [Finset.card_insert_of_notMem (by simp [Finset.mem_insert, hab, ha]),
    Finset.card_insert_of_notMem hb, Finset.card_insert_of_notMem ha]
  set k : ℕ := U.card
  have h1 : (k + 1).choose 2 = k.choose 2 + k := by
    rw [Nat.choose_succ_succ, Nat.choose_one_right]; ring
  have h2 : (k + 1 + 1).choose 2 = (k + 1).choose 2 + (k + 1) := by
    rw [Nat.choose_succ_succ, Nat.choose_one_right]; ring
  rw [h2, h1]; push_cast; ring

omit [DecidableEq I] in
theorem pairCountFn_gap_div_choose_eq_one (S : Finset I) (hcard : 2 ≤ S.card) :
    reconciliationGap pairCountFn S / (S.card.choose 2 : ℝ) = 1 := by
  unfold reconciliationGap pairCountFn
  have hsing : ∀ i ∈ S, (({i} : Finset I).card.choose 2 : ℝ) = 0 := fun i _ => by norm_num
  rw [Finset.sum_eq_zero hsing, sub_zero]
  exact div_self (Nat.cast_ne_zero.mpr (Nat.choose_pos hcard).ne')

/-- Explicit 3-player shared-carrier conflict witness: component `0` prefers `true`, components `1`
and `2` prefer `false`. Carries a strictly negative 3-way Möbius dividend (`-1`), a strictly
positive reconciliation gap (`+1`), and a positive 2-face curl hotspot (`+1`). -/
def conflictField (i : Fin 3) (b : Bool) : ℝ :=
  if b then (if i = 0 then 0 else 1) else (if i = 0 then 1 else 0)

def conflictResponse (S : Finset (Fin 3)) : ℝ :=
  min (carrierCost conflictField S false) (carrierCost conflictField S true)

theorem conflict_is_response : SharedResponse conflictField conflictResponse := by
  constructor
  · intro S b; cases b
    · exact min_le_left _ _
    · exact min_le_right _ _
  · intro S
    by_cases h : carrierCost conflictField S false ≤ carrierCost conflictField S true
    · exact ⟨false, (min_eq_left h).symm⟩
    · exact ⟨true, (min_eq_right (le_of_not_ge h)).symm⟩

theorem negative_dividend_with_positive_gap :
    mobiusSynergy conflictResponse {(0 : Fin 3), 1, 2} = -1 ∧
    reconciliationGap conflictResponse {(0 : Fin 3), 1, 2} = 1 := by
  have h01 : (0 : Fin 3) ≠ 1 := by decide
  have h02 : (0 : Fin 3) ≠ 2 := by decide
  have h12 : (1 : Fin 3) ≠ 2 := by decide
  norm_num [mobiusSynergy_insert_recurrence, mobiusSynergy_singleton,
    conflictResponse, conflictField, carrierCost, reconciliationGap, h01, h02, h12,
    Ne.symm h01, Ne.symm h02, Ne.symm h12]

theorem conflictResponse_hotspot_curl_01 :
    twoFaceCurl conflictResponse ∅ (0 : Fin 3) 1 = 1 := by
  have h01 : (0 : Fin 3) ≠ 1 := by decide
  norm_num [twoFaceCurl, conflictResponse, conflictField, carrierCost, h01, h01.symm]

private lemma incidentMulti_fin3_zero :
    incidentMulti (0 : Fin 3) =
      {{(0 : Fin 3), 1}, {(0 : Fin 3), 2}, {(0 : Fin 3), 1, 2}} := by decide

private lemma conflictResponse_synergy_0 :
    mobiusSynergy conflictResponse {(0 : Fin 3)} = 0 := by
  rw [mobiusSynergy_singleton]
  norm_num [conflictResponse, conflictField, carrierCost]

private lemma conflictResponse_synergy_01 :
    mobiusSynergy conflictResponse {(0 : Fin 3), 1} = 1 := by
  rw [mobiusSynergy_pair _ (by decide : (0 : Fin 3) ≠ 1)]
  exact conflictResponse_hotspot_curl_01

private lemma conflictResponse_synergy_02 :
    mobiusSynergy conflictResponse {(0 : Fin 3), 2} = 1 := by
  rw [mobiusSynergy_pair _ (by decide : (0 : Fin 3) ≠ 2)]
  have h02 : (0 : Fin 3) ≠ 2 := by decide
  norm_num [twoFaceCurl, conflictResponse, conflictField, carrierCost, h02, h02.symm]

theorem conflictResponse_shapley_0 :
    shapleyValue conflictResponse (0 : Fin 3) = 2 / 3 := by
  rw [← harsanyiPayoff_shapleyShare,
    harsanyiPayoff_eq_singleton_add_incidentMulti _ shapleyShare_isHarsanyiShare,
    incidentMulti_fin3_zero]
  rw [Finset.sum_insert (by decide), Finset.sum_insert (by decide), Finset.sum_singleton]
  rw [conflictResponse_synergy_0, conflictResponse_synergy_01, conflictResponse_synergy_02,
    negative_dividend_with_positive_gap.1]
  have hc01 : ({(0 : Fin 3), 1} : Finset (Fin 3)).card = 2 := by decide
  have hc02 : ({(0 : Fin 3), 2} : Finset (Fin 3)).card = 2 := by decide
  have hc012 : ({(0 : Fin 3), 1, 2} : Finset (Fin 3)).card = 3 := by decide
  simp only [shapleyShare, Finset.mem_insert, Finset.mem_singleton, true_or, ↓reduceIte,
    hc01, hc02, hc012]
  norm_num

theorem conflictResponse_selectopeWidth_0 :
    selectopeWidth conflictResponse (0 : Fin 3) = 3 := by
  rw [selectopeWidth_eq_sum_abs, incidentMulti_fin3_zero,
    Finset.sum_insert (by decide), Finset.sum_insert (by decide), Finset.sum_singleton,
    conflictResponse_synergy_01, conflictResponse_synergy_02,
    negative_dividend_with_positive_gap.1]
  norm_num

end SharedResponseReconciliation

/-! ## Part V — Incomplete-Observation & Polyhedral-Uncertainty Shapley Contrast Duality -/

section PartialObservationShapleyDuality

/-- Sharp support function for signed masses on a finite set when their total `m` and an `ℓ¹` upper
bound `B` (`|m| ≤ B`) are prescribed. -/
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

/-- Coefficient of a coalition's dividend in a weighted Shapley contrast `∑_i a_i φ_i(f)`. -/
noncomputable def contrastCoeff {ι : Type*} (a : ι → ℝ) (T : Finset ι) : ℝ :=
  (∑ i ∈ T, a i) / (T.card : ℝ)

theorem shapley_contrast_expansion {ι : Type*} [Fintype ι] [DecidableEq ι]
    (a : ι → ℝ) (f : Finset ι → ℝ) :
    ∑ i, a i * shapleyValue f i = ∑ T, contrastCoeff a T * mobiusSynergy f T := by
  classical
  simp only [shapleyValue, Finset.sum_filter, Finset.mul_sum, mul_ite, mul_zero]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun T _ => ?_
  rw [← Finset.sum_filter, show Finset.univ.filter (fun i => i ∈ T) = T by ext i; simp]
  unfold contrastCoeff
  rw [← Finset.sum_mul]; ring

/-- Set of attainable weighted Shapley contrasts of all full games extending the observed downset
`D` and grand coalition under the hidden-dividend `ℓ¹` budget `B`. -/
def completions {ι : Type*} [Fintype ι] [DecidableEq ι]
    (D : Finset (Finset ι)) (f : Finset ι → ℝ) (a : ι → ℝ) (B : ℝ) : Set ℝ :=
  {v | ∃ g : Finset ι → ℝ, (∀ S ∈ D, g S = f S) ∧ g univ = f univ ∧
    (∑ T ∈ univ \ D, |mobiusSynergy g T|) ≤ B ∧ v = ∑ i, a i * shapleyValue g i}

private theorem grand_eq_total {ι : Type*} [Fintype ι] [DecidableEq ι] (f : Finset ι → ℝ) :
    f univ = ∑ T, mobiusSynergy f T := by
  simpa only [Finset.powerset_univ] using (mobius_harsanyi_inversion f univ).symm

theorem completion_iff_hidden_table {ι : Type*} [Fintype ι] [DecidableEq ι]
    (D : Finset (Finset ι)) (hD : ∀ S ∈ D, ∀ T : Finset ι, T ⊆ S → T ∈ D)
    (f : Finset ι → ℝ) (a : ι → ℝ) (B v : ℝ) :
    let U := univ \ D
    let k := ∑ T ∈ D, contrastCoeff a T * mobiusSynergy f T
    let m := f univ - ∑ T ∈ D, mobiusSynergy f T
    v ∈ completions D f a B ↔ ∃ d : Finset ι → ℝ, (∑ T ∈ U, d T) = m ∧
      (∑ T ∈ U, |d T|) ≤ B ∧ v = k + ∑ T ∈ U, contrastCoeff a T * d T := by
  classical
  dsimp only
  have split (w : Finset ι → ℝ) :
      (∑ T ∈ univ \ D, w T) + (∑ T ∈ D, w T) = ∑ T, w T :=
    Finset.sum_sdiff (subset_univ D)
  constructor
  · rintro ⟨g, hobs, hgrand, hB, rfl⟩
    have hk (T : Finset ι) (hT : T ∈ D) : mobiusSynergy g T = mobiusSynergy f T := by
      unfold mobiusSynergy
      exact Finset.sum_congr rfl fun S hS => by rw [hobs S (hD T hT S (mem_powerset.mp hS))]
    have hs := split (mobiusSynergy g)
    rw [← grand_eq_total, hgrand, Finset.sum_congr rfl hk] at hs
    refine ⟨mobiusSynergy g, by linarith, hB, ?_⟩
    rw [shapley_contrast_expansion, ← split, add_comm]
    congr 1
    exact Finset.sum_congr rfl fun T hT => by rw [hk T hT]
  · rintro ⟨d, hsum, hB, hv⟩
    let e := fun T => if T ∈ D then mobiusSynergy f T else d T
    let g := fun S : Finset ι => ∑ T ∈ S.powerset, e T
    have he (T : Finset ι) : mobiusSynergy g T = e T :=
      (mobius_harsanyi_unique g e (fun _ => rfl) T).symm
    have hk (T : Finset ι) (hT : T ∈ D) : e T = mobiusSynergy f T := by simp [e, hT]
    have hu (T : Finset ι) (hT : T ∈ univ \ D) : e T = d T := by simp [e, (mem_sdiff.mp hT).2]
    refine ⟨g, ?_, ?_, ?_, ?_⟩
    · intro S hS
      rw [← mobius_harsanyi_inversion f S]
      exact Finset.sum_congr rfl fun T hT => hk T (hD S hS T (mem_powerset.mp hT))
    · rw [grand_eq_total g]; simp_rw [he]
      rw [← split, Finset.sum_congr rfl hu, Finset.sum_congr rfl hk, hsum]; ring
    · simp_rw [he]
      rwa [Finset.sum_congr rfl fun T hT => congrArg abs (hu T hT)]
    · rw [hv, shapley_contrast_expansion, ← split, add_comm]
      simp_rw [he]
      congr 1
      · exact Finset.sum_congr rfl fun T hT => by rw [hu T hT]
      · exact Finset.sum_congr rfl fun T hT => by rw [hk T hT]

/-- Attained sharp upper endpoint for a weighted Shapley contrast from downset + grand-coalition
observations under an `ℓ¹` hidden-dividend budget `B`. -/
theorem signed_partial_shapley_max {ι : Type*} [Fintype ι] [DecidableEq ι]
    (D : Finset (Finset ι)) (hD : ∀ S ∈ D, ∀ T : Finset ι, T ⊆ S → T ∈ D)
    (f : Finset ι → ℝ) (a : ι → ℝ) (lo hi : Finset ι) (B : ℝ) :
    let U := univ \ D
    let c := contrastCoeff a
    let k := ∑ T ∈ D, c T * mobiusSynergy f T
    let m := f univ - ∑ T ∈ D, mobiusSynergy f T
    lo ∈ U → hi ∈ U → (∀ T ∈ U, c lo ≤ c T) → (∀ T ∈ U, c T ≤ c hi) → |m| ≤ B →
    IsGreatest (completions D f a B) (k + (m * (c hi + c lo) + B * (c hi - c lo)) / 2) := by
  intro U c k m hlo hhi hl hu hm
  obtain ⟨⟨d, hsum, hB, hval⟩, hupper⟩ := signed_mass_support U c lo hi hlo hhi hl hu m B hm
  constructor
  · exact (completion_iff_hidden_table D hD f a B _).2 ⟨d, hsum, hB, congrArg (k + ·) hval⟩
  · intro v hv
    obtain ⟨e, hs, hb, he⟩ := (completion_iff_hidden_table D hD f a B _).1 hv
    rw [he]; exact add_le_add_right (hupper ⟨e, hs, hb, rfl⟩) k

/-- Attained sharp lower endpoint for a weighted Shapley contrast. -/
theorem signed_partial_shapley_min {ι : Type*} [Fintype ι] [DecidableEq ι]
    (D : Finset (Finset ι)) (hD : ∀ S ∈ D, ∀ T : Finset ι, T ⊆ S → T ∈ D)
    (f : Finset ι → ℝ) (a : ι → ℝ) (lo hi : Finset ι) (B : ℝ) :
    let U := univ \ D
    let c := contrastCoeff a
    let k := ∑ T ∈ D, c T * mobiusSynergy f T
    let m := f univ - ∑ T ∈ D, mobiusSynergy f T
    lo ∈ U → hi ∈ U → (∀ T ∈ U, c lo ≤ c T) → (∀ T ∈ U, c T ≤ c hi) → |m| ≤ B →
    IsLeast (completions D f a B) (k + (m * (c hi + c lo) - B * (c hi - c lo)) / 2) := by
  intro U c k m hlo hhi hl hu hm
  obtain ⟨⟨d, hs, hB, hv⟩, hupper⟩ := signed_mass_support U (fun t => -c t)
    hi lo hhi hlo (fun t ht => neg_le_neg (hu t ht)) (fun t ht => neg_le_neg (hl t ht)) m B hm
  have negsum (e : Finset ι → ℝ) : (∑ t ∈ U, -c t * e t) = -(∑ t ∈ U, c t * e t) := by
    simp [neg_mul]
  rw [negsum] at hv
  constructor
  · apply (completion_iff_hidden_table D hD f a B _).2
    refine ⟨d, hs, hB, ?_⟩
    change k + _ = k + ∑ t ∈ U, c t * d t; linarith
  · intro v hv'
    obtain ⟨e, hem, heb, hev⟩ := (completion_iff_hidden_table D hD f a B _).1 hv'
    have bound := hupper (show (∑ t ∈ U, -c t * e t) ∈ _ from ⟨e, hem, heb, rfl⟩)
    rw [negsum] at bound
    change v = k + ∑ t ∈ U, c t * e t at hev; linarith

/-! ### Finite Affine Farkas Alternative & Polyhedral-Uncertainty Strong Duality -/

private theorem pair_sum_farkas {I J : Type*} [Fintype I] [Fintype J]
    (p : J → ℝ) (h : J → I → ℝ) (v : I → ℝ) :
    ∑ i, (∑ j, p j * h j i) * v i = ∑ j, p j * ∑ i, h j i * v i := by
  simp_rw [sum_mul, Finset.mul_sum, mul_assoc]; rw [sum_comm]

private theorem exists_split_farkas {I : Type*} [Fintype I] (a r : I → ℝ)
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

private theorem impulse_sum {I : Type*} [Fintype I] [DecidableEq I]
    (k : I) (s : ℝ) (v : I → ℝ) : ∑ i, impulse k s i * v i = s * v k := by
  simp [impulse, ite_mul]

/-- Constructive Fourier–Motzkin proof of Farkas' finite affine alternative. -/
theorem affine_farkas {I : Type*} [Fintype I] (n : ℕ) (A : I → Fin n → ℝ) (b : I → ℝ) :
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

private theorem transpose_dual {T J : Type*} [Fintype T] [Fintype J]
    (A : T → J → ℝ) (w : J → ℝ) (d : T → ℝ) :
    (∑ t, (∑ j, A t j * w j) * d t) = ∑ j, (∑ t, A t j * d t) * w j := by
  simp_rw [sum_mul]; rw [sum_comm]
  exact sum_congr rfl fun _ _ => sum_congr rfl fun _ _ => by ring

theorem signed_fiber_weak_duality {T J : Type*} [Fintype T] [Fintype J]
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

private theorem largest_signed_fiber {T J : Type*} [Fintype T] [Fintype J]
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

private theorem optimal_dual_signed_fiber {T : Type*} [Fintype T] (n : ℕ)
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

/-- **Strong Duality on Signed Observation Fibers:** On every nonempty `ℓ¹`-bounded fiber, an
explicit primal-dual certificate attains exact equality. -/
theorem signed_fiber_dual {T : Type*} [Fintype T] (n : ℕ) (A : T → Fin n → ℝ)
    (y : Fin n → ℝ) (c : T → ℝ) (B : ℝ)
    (h : ∃ d : T → ℝ, (∑ t, |d t|) ≤ B ∧ ∀ j, (∑ t, A t j * d t) = y j) :
    ∃ (d : T → ℝ) (w : Fin n → ℝ) (r : ℝ), (∑ t, |d t|) ≤ B ∧
      (∀ j, (∑ t, A t j * d t) = y j) ∧ 0 ≤ r ∧ (∀ t, |c t - ∑ j, A t j * w j| ≤ r) ∧
      (∑ t, c t * d t) = (∑ j, y j * w j) + B * r := by
  obtain ⟨d, hd, hy, hmax⟩ := largest_signed_fiber A y c B h
  obtain ⟨w, r, hr, hw, hbest⟩ := optimal_dual_signed_fiber n A y c B _ hmax
  exact ⟨d, w, r, hd, hy, hr, hw,
    le_antisymm (signed_fiber_weak_duality A y c d B hd hy w r hr hw) hbest⟩

/-- **Attained Dual Certificate for Arbitrary Coalition Observation Rosters:**
For any finite list of observed coalitions `S : Fin n → Finset ι` and values `y`, there exists a
consistent game `g` and dual weights `(w, r)` attaining the sharp upper Shapley contrast. -/
theorem arbitrary_coalition_contrast {ι : Type*} [Fintype ι] [DecidableEq ι]
    (n : ℕ) (S : Fin n → Finset ι) (y : Fin n → ℝ) (a : ι → ℝ) (B : ℝ)
    (h : ∃ g : Finset ι → ℝ, (∀ j, g (S j) = y j) ∧ (∑ T, |mobiusSynergy g T|) ≤ B) :
    ∃ (g : Finset ι → ℝ) (w : Fin n → ℝ) (r : ℝ), (∀ j, g (S j) = y j) ∧
      (∑ T, |mobiusSynergy g T|) ≤ B ∧ 0 ≤ r ∧ (∀ T : Finset ι,
        |(∑ i ∈ T, a i) / (T.card : ℝ) - ∑ j, (if T ⊆ S j then w j else 0)| ≤ r) ∧
      (∑ i, a i * shapleyValue g i) = (∑ j, y j * w j) + B * r := by
  classical
  let A := fun (T : Finset ι) (j : Fin n) => if T ⊆ S j then (1 : ℝ) else 0
  have measure (d : Finset ι → ℝ) (j : Fin n) :
      (∑ T, A T j * d T) = ∑ T ∈ (S j).powerset, d T := by
    simp only [A, ite_mul, one_mul, zero_mul, ← sum_filter]
    congr 1; ext T; simp
  obtain ⟨f, hf, hB⟩ := h
  have consistent : ∃ d : Finset ι → ℝ, (∑ T, |d T|) ≤ B ∧ ∀ j, (∑ T, A T j * d T) = y j :=
    ⟨mobiusSynergy f, hB, fun j => by rw [measure, mobius_harsanyi_inversion, hf]⟩
  obtain ⟨d, w, r, hd, hy, hr, hw, hobj⟩ := signed_fiber_dual n A y (contrastCoeff a) B consistent
  let g := fun S : Finset ι => ∑ T ∈ S.powerset, d T
  have hg T : mobiusSynergy g T = d T := (mobius_harsanyi_unique g d (fun _ => rfl) T).symm
  refine ⟨g, w, r, fun j => (measure d j).symm.trans (hy j), ?_, hr, ?_, ?_⟩
  · simpa only [hg] using hd
  · simpa only [A, contrastCoeff, ite_mul, one_mul, zero_mul] using hw
  · simpa only [shapley_contrast_expansion, hg] using hobj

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

/-- Weak duality under correlated polyhedral measurement error `E`. -/
theorem signed_polyhedral_weak_duality {T K J : Type*} [Fintype T] [Fintype K] [Fintype J]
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

/-- Strong duality under correlated polyhedral measurement error `E`. -/
theorem signed_polyhedral_error_dual {T K : Type*} [Fintype T] [Fintype K] (n : ℕ)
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

/-- **Attained Dual Certificate for Shapley Contrasts under Correlated Polyhedral Uncertainty:**
Unites arbitrary coalition observations with a shared convex-hull error model `E`. -/
theorem polyhedral_error_shapley_dual {ι K : Type*} [Fintype ι] [DecidableEq ι] [Fintype K]
    (n : ℕ) (S : Fin n → Finset ι) (y : Fin n → ℝ) (E : K → Fin n → ℝ)
    (a : ι → ℝ) (B : ℝ) (h : ∃ (g : Finset ι → ℝ) (p : K → ℝ),
      (∑ T, |mobiusSynergy g T|) ≤ B ∧ (∀ k, 0 ≤ p k) ∧ (∑ k, p k) = 1 ∧
        ∀ j, g (S j) + ∑ k, E k j * p k = y j) :
    ∃ (g : Finset ι → ℝ) (p : K → ℝ) (w : Fin n → ℝ) (r s : ℝ),
      (∑ T, |mobiusSynergy g T|) ≤ B ∧ (∀ k, 0 ≤ p k) ∧ (∑ k, p k) = 1 ∧
      (∀ j, g (S j) + ∑ k, E k j * p k = y j) ∧ 0 ≤ r ∧
      (∀ T : Finset ι, |(∑ i ∈ T, a i) / (T.card : ℝ) -
        ∑ j, (if T ⊆ S j then w j else 0)| ≤ r) ∧ (∀ k, -(∑ j, E k j * w j) ≤ s) ∧
      (∑ i, a i * shapleyValue g i) = (∑ j, y j * w j) + B * r + s := by
  classical
  let A := fun (T : Finset ι) (j : Fin n) => if T ⊆ S j then (1 : ℝ) else 0
  have measure (d : Finset ι → ℝ) (j : Fin n) :
      (∑ T, A T j * d T) = ∑ T ∈ (S j).powerset, d T := by
    simp only [A, ite_mul, one_mul, zero_mul, ← sum_filter]
    congr 1; ext T; simp
  obtain ⟨f, p, hB, hp, ht, hy⟩ := h
  have good : ∃ (d : Finset ι → ℝ) (p : K → ℝ), (∑ T, |d T|) ≤ B ∧ (∀ k, 0 ≤ p k) ∧
      (∑ k, p k) = 1 ∧ ∀ j, (∑ T, A T j * d T) + ∑ k, E k j * p k = y j :=
    ⟨mobiusSynergy f, p, hB, hp, ht, fun j => by rw [measure, mobius_harsanyi_inversion, hy]⟩
  obtain ⟨d, q, w, r, s, hd, hq, htq, hobs, hr, hw, hs, ho⟩ :=
    signed_polyhedral_error_dual n A y E (contrastCoeff a) B good
  let g := fun S : Finset ι => ∑ T ∈ S.powerset, d T
  have hg T : mobiusSynergy g T = d T := (mobius_harsanyi_unique g d (fun _ => rfl) T).symm
  refine ⟨g, q, w, r, s, ?_, hq, htq, fun j => ?_, hr, ?_, hs, ?_⟩
  · simpa only [hg] using hd
  · simpa only [measure, g] using hobs j
  · simpa only [A, contrastCoeff, ite_mul, one_mul, zero_mul] using hw
  · simpa only [shapley_contrast_expansion, hg] using ho

end PartialObservationShapleyDuality

end StandaloneProofs.MechanisticInterpretability.MobiusHarsanyiAttributionAndSharedResponseReconciliation
