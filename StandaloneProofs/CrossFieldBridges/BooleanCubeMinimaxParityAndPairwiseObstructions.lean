import Mathlib

/-!
# Boolean-Cube Minimax Proper-Order Approximation, Unequal Tolerance Contact & Pairwise Sign-Certificate Obstructions

A self-contained Lean 4 formalization unifying Boolean-cube Möbius inversion, exact minimax `L∞`
proper-order approximation, unequal per-corner tolerance feasibility, and additive/pairwise/segment
sign-certificate obstructions:

1. **Boolean Möbius Interactions & Finite-Difference Error Laws:**
   On any finite index type `ι`, the anchored mixed difference (Boolean Möbius coefficient)
   `interaction g T := ∑ U ∈ T.powerset, (-1 : ℝ)^(T.card - U.card) * g U` inverts exactly
   (`sum_interaction`: `∑ T ∈ S.powerset, interaction g T = g S`), vanishes on any component
   independent of at least one coordinate of `T` (`interaction_zero_of_independent`), and is
   invariant under subtracting any finite library of lower-order components
   (`interaction_sub_lower_order`). Consequently, any approximation within per-corner errors
   `width U` must pay `|interaction g T| ≤ ∑ U ∈ T.powerset, width U` (`lower_order_error_bound`),
   forcing a corner error of at least `|interaction g T| / 2^|T|` (`lower_order_corner_error`).
2. **Exact Minimax Proper-Order Approximation & Uniform Equioscillation:**
   Removing the top-order coalition `T` from a Möbius expansion (`properFit c T`) incurs the exact
   minimax uniform error `|interaction g T| / 2^|T|` (`least_proper_error`), attained uniformly
   with alternating sign at every corner `U ⊆ T` by the Möbius transform of the explicit
   equioscillating corrected table `corrected g T` (`optimal_fit_error`).
3. **Unequal Per-Corner Tolerance Contact & Exact Inflation Minimax:**
   For arbitrary nonnegative per-corner tolerances `w : Finset I → ℝ` on `T.powerset`, a
   proper-order model `properFit c T` fits within `|g U - properFit c T U| ≤ w U` for all `U ⊆ T`
   if and only if `|interaction g T| ≤ ∑ U ∈ T.powerset, w U` (`proper_contact_iff`). Whenever
   `∑ U ∈ T.powerset, w U > 0`, the exact minimum uniform tolerance inflation factor is
   `|interaction g T| / ∑ U ∈ T.powerset, w U` (`least_contact_inflation`). For any strictly
   alternating table `g`, the self-magnitude (`w U = |g U|`) inflation factor equals `1`
   (`alternating_contact_inflation_eq_one`).
4. **Additive, Pairwise, Higher-Order Parity & Affine-Segment Sign-Certificate Obstructions:**
   A strict sign-certified surrogate (`certified g h`) preserves signs (`certified_sign`). On a
   `2 × 2` checkerboard, no additive row-plus-column center can certify all four corners
   (`checkerboard_no_additive_certificate`). On a `2 × 2 × 2` parity cube, no sum of three pairwise
   two-coordinate tables can certify all eight corners (`parity_cube_no_pairwise_certificate`).
   Both lift to arbitrary finite faces `T.powerset`: no finite sum of lower-order components (and
   in particular no `properFit c T`) can even weakly agree in strict sign with a strictly
   alternating parity table on all corners (`alternating_sign_no_lower_order_sign_match`,
   `alternating_sign_no_proper_certificate`). Along a line segment `[0, 1]`, any sound affine-center
   uniform-radius certificate certifying both endpoints positive forces positivity across the
   entire segment (`segment_certificate_keeps_sign`, `segment_refuses_pair`).
5. **Concrete Sharpness & Boundary Witnesses:**
   For canonical `|T|`-bit alternating parity `cubeParity T U = (-1)^(T.card - U.card)`,
   `interaction (cubeParity T) T = 2^|T|` (`interaction_cubeParity`), the exact minimax proper-order
   error is `1` (`cubeParity_minimax_error_eq_one`), attained identically by the zero model
   (`cubeParity_zero_fit_attains`). On the `2 × 2` checkerboard (`|interaction| = 4`), unequal
   tolerances `(0, 1, 1, 2)` are feasible (`unequal_tolerance_2x2_feasible_witness`) while
   `(0, 1, 1, 1)` are infeasible (`unequal_tolerance_2x2_infeasible_witness`), and a midpoint-zero
   segment witness pins the uniform radius threshold at `r = 1`
   (`segment_midpoint_zero_forces_radius_ge_one`).

## Contents

1. **Section 1 — Boolean Möbius Interactions & Finite-Difference Error Laws:**
   - `interaction`, `interaction_insert`, `interaction_singleton`, `interaction_pair`,
     `four_corner_sub_additive`, `sum_interaction`, `interaction_weighted`, `interaction_add`,
     `interaction_sub`, `interaction_abs_le`, `interaction_error_bound`,
     `interaction_error_uniform`, `interaction_lower_of_contacts`, `interaction_corner_error`,
     `four_corner_error_bound`, `interaction_zero_of_independent`, `interaction_sub_independent`,
     `interaction_sub_lower_order`, `lower_order_error_bound`, `lower_order_corner_error`,
     `lower_order_corner_error_of_contacts`, `interaction_const_nonempty`.
2. **Section 2 — Exact Minimax Proper-Order Approximation & Uniform Equioscillation:**
   - `properFit`, `corrected`, `corrected_top_zero`, `properFit_corrected_eq`,
     `optimal_fit_error`, `least_proper_error`, `proper_top_zero`.
3. **Section 3 — Unequal Per-Corner Tolerance Contact & Exact Inflation Minimax:**
   - `proper_error_budget_necessary`, `proper_contact_iff`, `least_contact_inflation`,
     `alternating_pos_interaction_eq_sum_abs`, `alternating_neg_interaction_eq_neg_sum_abs`,
     `alternating_contact_inflation_eq_one`.
4. **Section 4 — Additive, Pairwise, Higher-Order Parity & Affine-Segment Obstructions:**
   - `certified`, `certified_sign`, `cert_pos`, `cert_neg`,
     `checkerboard_no_additive_certificate`, `pairwise`, `pairwise_alternating`,
     `parity_cube_no_pairwise_certificate`, `alternating_sign_no_lower_order_sign_match`,
     `alternating_sign_no_proper_certificate`, `segment_certificate_keeps_sign`,
     `segment_refuses_pair`.
5. **Section 5 — Concrete Sharpness & Boundary Witnesses:**
   - `cubeParity`, `interaction_cubeParity`, `cubeParity_minimax_error_eq_one`,
     `cubeParity_zero_fit_attains`, `unequal_tolerance_2x2_feasible_witness`,
     `unequal_tolerance_2x2_infeasible_witness`, `segment_midpoint_zero_forces_radius_ge_one`.

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Gian-Carlo Rota**, "On the foundations of combinatorial theory I. Theory of Möbius
    functions," *Zeitschrift für Wahrscheinlichkeitstheorie und verwandte Gebiete*
    2(4):340–368, 1964 (Möbius inversion on the Boolean subset lattice `T.powerset`).
  - **John C. Harsanyi**, "A simplified bargaining model for the n-person cooperative game,"
    *International Economic Review* 4(2):194–220, 1963 (coalition dividends as Boolean Möbius
    transforms of set functions).
  - **Pafnuty L. Chebyshev** (1854) and **Elliott W. Cheney**, *Introduction to Approximation
    Theory*, McGraw-Hill, 1966 (uniform minimax `L∞` approximation and alternating-sign
    equioscillation, specialized here to proper-order Boolean-cube models).
  - **Marvin Minsky & Seymour Papert**, *Perceptrons: An Introduction to Computational Geometry*,
    MIT Press, 1969; **Ryan O'Donnell**, *Analysis of Boolean Functions*, Cambridge University
    Press, 2014 (lower-order / low-degree obstructions to XOR and higher-order Boolean parity).
- **Exact Contribution Beyond Literature:**
  - Mechanizes Boolean-cube Möbius inversion, lower-order invariance, and exact minimax uniform
    proper-order approximation (`optimal_fit_error`, `least_proper_error`) directly over arbitrary
    finite sets `T : Finset I`.
  - Sharpens uniform minimax to arbitrary nonnegative per-corner tolerances `w : Finset I → ℝ`,
    proving exact necessary-and-sufficient feasibility (`proper_contact_iff`) and the exact
    minimum tolerance-inflation factor (`least_contact_inflation`), with `1` attained identically
    for self-magnitude weights on strictly alternating parity tables
    (`alternating_contact_inflation_eq_one`).
  - Connects finite-difference cancellation directly to additive (`2 × 2`), pairwise (`2 × 2 × 2`),
    arbitrary-dimension (`2^|T|`) lower-order sign-certificate obstructions and affine-segment
    uniform-radius sign preservation/refusal, paired with sharp boundary attainment witnesses.

## Scope & Non-Claims

- Pure theoretical / algebraic result on finite Boolean faces `T.powerset` and real-valued tables
  `g : Finset I → ℝ` (no empirical model checkpoint run).
- `least_proper_error`, `proper_contact_iff`, and `least_contact_inflation` characterize
  approximation by proper-subset models `properFit c T` on the complete face `T.powerset`
  (omitting only the top coalition `T`). Approximation on incomplete sub-cubes with missing corners
  or simultaneous omission of multiple lower-order coalitions of size `< |T|` is outside this
  single-constraint characterization.
- `checkerboard_no_additive_certificate`, `parity_cube_no_pairwise_certificate`, and
  `alternating_sign_no_proper_certificate` rule out additive, pairwise-sum, and general
  proper-order sign certificates on complete `2 × 2`, `2 × 2 × 2`, and `2^|T|` alternating-sign
  faces; they do not restrict nonlinear compositions, multi-layer networks, or adaptive query trees.
- `segment_certificate_keeps_sign` and `segment_refuses_pair` apply to affine centers
  `(1 - t) * a + t * b` with a uniform sound error radius `r` on `[0, 1]`, not to non-affine
  surrogate centers or non-uniform radii.
-/

set_option autoImplicit false

namespace StandaloneProofs.CrossFieldBridges.BooleanCubeMinimaxParityAndPairwiseObstructions

open Finset
open scoped BigOperators

/-! ## Section 1: Boolean Möbius Interactions & Finite-Difference Error Laws -/

section MobiusInteractions

variable {ι : Type*} [DecidableEq ι]

/-- The anchored mixed finite difference (Boolean Möbius coefficient / Harsanyi dividend) of a
real-valued set function `g` on a finite subset `T`. -/
def interaction (g : Finset ι → ℝ) (T : Finset ι) : ℝ :=
  ∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * g U

/-- Inserting a fresh coordinate `i ∉ T` takes the discrete derivative of the Möbius coefficient
along coordinate `i`. -/
theorem interaction_insert (g : Finset ι → ℝ) (T : Finset ι) (i : ι) (hi : i ∉ T) :
    interaction g (insert i T) =
      interaction (fun U => g (insert i U)) T - interaction g T := by
  unfold interaction
  rw [sum_powerset_insert hi, ← sum_sub_distrib, ← sum_add_distrib]
  apply sum_congr rfl
  intro U hU
  have hUT : U ⊆ T := mem_powerset.mp hU
  have hiU : i ∉ U := fun h => hi (hUT h)
  have hcard : U.card ≤ T.card := card_le_card hUT
  rw [card_insert_of_notMem hi, card_insert_of_notMem hiU]
  rw [show T.card + 1 - U.card = T.card - U.card + 1 by omega]
  rw [show T.card + 1 - (U.card + 1) = T.card - U.card by omega]
  rw [pow_succ]
  ring

/-- Singleton interaction is the first-order difference `g {i} - g ∅`. -/
theorem interaction_singleton (g : Finset ι → ℝ) (i : ι) :
    interaction g {i} = g {i} - g ∅ := by
  change interaction g (insert i ∅) = _
  rw [interaction_insert g ∅ i (by simp)]
  simp [interaction]

/-- Two-coordinate interaction equals the classical four-corner alternating difference. -/
theorem interaction_pair (g : Finset ι → ℝ) {i j : ι} (distinct : i ≠ j) :
    interaction g {i, j} = g {i, j} - g {i} - g {j} + g ∅ := by
  rw [interaction_insert g {j} i (by simpa using distinct), interaction_singleton,
    interaction_singleton]
  simp only [insert_empty_eq]
  ring

/-- Subtracting any sum of a row effect and a column effect preserves the four-corner alternating
difference in any additive commutative group. -/
theorem four_corner_sub_additive {A : Type*} [AddCommGroup A]
    (base left right both l₀ l₁ r₀ r₁ : A) :
    both - left - right + base =
      (both - (l₁ + r₁)) - (left - (l₁ + r₀)) - (right - (l₀ + r₁)) + (base - (l₀ + r₀)) := by
  abel

/-- Exact Boolean Möbius inversion: the sum of `interaction g T` over all `T ⊆ S` reconstructs
`g S` identically. -/
theorem sum_interaction (g : Finset ι → ℝ) (S : Finset ι) :
    ∑ T ∈ S.powerset, interaction g T = g S := by
  induction S using Finset.induction_on generalizing g with
  | empty => simp [interaction]
  | @insert i S hi ih =>
      rw [sum_powerset_insert hi]
      calc
        _ = ∑ T ∈ S.powerset, interaction (fun U => g (insert i U)) T := by
          rw [← sum_add_distrib]
          apply sum_congr rfl
          intro T hT
          have hiT : i ∉ T := fun h => hi ((mem_powerset.mp hT) h)
          rw [interaction_insert g T i hiT]
          ring
        _ = g (insert i S) := ih _

omit [DecidableEq ι] in
/-- Mixed finite differences commute with arbitrary finite weighted linear combinations. -/
theorem interaction_weighted {B : Type*} (s : Finset B) (w : B → ℝ)
    (g : B → Finset ι → ℝ) (T : Finset ι) :
    interaction (fun U => ∑ b ∈ s, w b * g b U) T =
      ∑ b ∈ s, w b * interaction (g b) T := by
  simp only [interaction, mul_sum]
  rw [sum_comm]
  apply sum_congr rfl
  intro b _
  apply sum_congr rfl
  intro U _
  ring

omit [DecidableEq ι] in
/-- Additivity of `interaction` in the table argument. -/
theorem interaction_add (g h : Finset ι → ℝ) (T : Finset ι) :
    interaction (fun U => g U + h U) T = interaction g T + interaction h T := by
  simp [interaction, mul_add, sum_add_distrib]

omit [DecidableEq ι] in
/-- Subtractivity of `interaction` in the table argument. -/
theorem interaction_sub (g h : Finset ι → ℝ) (T : Finset ι) :
    interaction (fun U => g U - h U) T = interaction g T - interaction h T := by
  simp [interaction, mul_sub, sum_sub_distrib]

omit [DecidableEq ι] in
/-- Triangle bound: each corner enters `interaction g T` with coefficient `±1`. -/
theorem interaction_abs_le (g : Finset ι → ℝ) (T : Finset ι) :
    |interaction g T| ≤ ∑ U ∈ T.powerset, |g U| := by
  simpa only [interaction, abs_mul, abs_pow, abs_neg, abs_one, one_pow, one_mul] using
    (Finset.abs_sum_le_sum_abs (fun U => (-1 : ℝ) ^ (T.card - U.card) * g U) T.powerset)

omit [DecidableEq ι] in
/-- Per-corner approximation errors bound the interaction discrepancy by their sum over the face. -/
theorem interaction_error_bound (g h width : Finset ι → ℝ) (T : Finset ι)
    (contact : ∀ U ⊆ T, |g U - h U| ≤ width U) :
    |interaction g T - interaction h T| ≤ ∑ U ∈ T.powerset, width U := by
  rw [← interaction_sub]
  exact (interaction_abs_le _ T).trans
    (sum_le_sum fun U hU => contact U (mem_powerset.mp hU))

omit [DecidableEq ι] in
/-- A uniform per-corner error allowance `ε` bounds the interaction discrepancy by `2^|T| * ε`. -/
theorem interaction_error_uniform (g h : Finset ι → ℝ) (T : Finset ι) (ε : ℝ)
    (contact : ∀ U ⊆ T, |g U - h U| ≤ ε) :
    |interaction g T - interaction h T| ≤ (2 : ℝ) ^ T.card * ε := by
  simpa [card_powerset] using interaction_error_bound g h (fun _ => ε) T contact

omit [DecidableEq ι] in
/-- Lower bound on `|interaction g T|` from an approximating table `retained` with per-corner
error bounds `width`. -/
theorem interaction_lower_of_contacts (g retained width : Finset ι → ℝ) (T : Finset ι)
    (contact : ∀ U ⊆ T, |retained U - g U| ≤ width U) :
    max 0 (|interaction retained T| - ∑ U ∈ T.powerset, width U) ≤ |interaction g T| := by
  have bound := interaction_error_bound retained g width T contact
  have triangle : |interaction retained T| ≤
      |interaction retained T - interaction g T| + |interaction g T| := by
    simpa only [sub_add_cancel] using
      abs_add_le (interaction retained T - interaction g T) (interaction g T)
  exact max_le (abs_nonneg _) (by linarith)

omit [DecidableEq ι] in
/-- Pigeonhole corner error: some corner `U ⊆ T` pays at least
`|interaction g T - interaction h T| / 2^|T|`. -/
theorem interaction_corner_error (g h : Finset ι → ℝ) (T : Finset ι) :
    ∃ U ⊆ T, |interaction g T - interaction h T| / (2 : ℝ) ^ T.card ≤ |g U - h U| := by
  classical
  obtain ⟨U, hU, largest⟩ := T.powerset.exists_max_image (fun U => |g U - h U|)
    ⟨∅, mem_powerset.mpr (empty_subset T)⟩
  have bound := interaction_error_uniform g h T |g U - h U|
    (fun V hV => largest V (mem_powerset.mpr hV))
  exact ⟨U, mem_powerset.mp hU, (div_le_iff₀ (by positivity)).mpr (by
    simpa only [mul_comm] using bound)⟩

/-- The two-coordinate specialization of `interaction_error_bound` on `Bool × Bool`. -/
theorem four_corner_error_bound (f h width : Bool → Bool → ℝ)
    (contact : ∀ i j, |f i j - h i j| ≤ width i j) :
    |(f true true - f true false - f false true + f false false) -
      (h true true - h true false - h false true + h false false)| ≤
      width true true + width true false + width false true + width false false := by
  classical
  let lift (v : Bool → Bool → ℝ) (U : Finset Bool) := v (true ∈ U) (false ∈ U)
  have bound := interaction_error_bound (lift f) (lift h) (lift width) {true, false}
    (fun U _ => contact (true ∈ U) (false ∈ U))
  rw [interaction_pair _ (by decide : true ≠ false),
    interaction_pair _ (by decide : true ≠ false)] at bound
  rw [show ({true, false} : Finset Bool).powerset =
    {∅, {true}, {false}, {true, false}} by decide] at bound
  rw [sum_insert (by decide), sum_insert (by decide), sum_insert (by decide), sum_singleton]
    at bound
  simpa [lift, add_comm, add_left_comm, add_assoc] using bound

/-- A table independent of coordinate `i` on `T.powerset` has zero interaction on `insert i T`. -/
theorem interaction_zero_of_independent (g : Finset ι → ℝ) (T : Finset ι) (i : ι)
    (hi : i ∉ T) (ignore : ∀ U ⊆ T, g (insert i U) = g U) :
    interaction g (insert i T) = 0 := by
  rw [interaction_insert g T i hi]
  have same : interaction (fun U => g (insert i U)) T = interaction g T := by
    unfold interaction
    apply sum_congr rfl
    intro U hU
    exact congrArg (fun z => (-1 : ℝ) ^ (T.card - U.card) * z) (ignore U (mem_powerset.mp hU))
  rw [same, sub_self]

/-- Subtracting any table independent of coordinate `i` preserves `interaction g (insert i T)`. -/
theorem interaction_sub_independent (g h : Finset ι → ℝ) (T : Finset ι) (i : ι)
    (hi : i ∉ T) (ignore : ∀ U ⊆ T, h (insert i U) = h U) :
    interaction (fun U => g U - h U) (insert i T) = interaction g (insert i T) := by
  rw [interaction_sub, interaction_zero_of_independent h T i hi ignore, sub_zero]

/-- Subtracting any finite library of lower-order tables (each ignoring at least one coordinate
in `T`) leaves `interaction g T` invariant. -/
theorem interaction_sub_lower_order {B : Type*} (parts : Finset B)
    (g : Finset ι → ℝ) (h : B → Finset ι → ℝ) (T : Finset ι)
    (lower_order : ∀ b ∈ parts, ∃ i ∈ T, ∀ U ⊆ T.erase i, h b (insert i U) = h b U) :
    interaction (fun U => g U - ∑ b ∈ parts, h b U) T = interaction g T := by
  rw [interaction_sub]
  have linear := interaction_weighted parts (fun _ => (1 : ℝ)) h T
  simp only [one_mul] at linear
  rw [linear]
  have zero : (∑ b ∈ parts, interaction (h b) T) = 0 := by
    apply sum_eq_zero
    intro b hb
    obtain ⟨i, hi, ignore⟩ := lower_order b hb
    rw [← insert_erase hi]
    exact interaction_zero_of_independent _ _ i (by simp) ignore
  rw [zero, sub_zero]

/-- Any sum of lower-order components approximating `g` within per-corner tolerances `width` must
satisfy `|interaction g T| ≤ ∑ U ∈ T.powerset, width U`. -/
theorem lower_order_error_bound {B : Type*} (parts : Finset B)
    (g : Finset ι → ℝ) (h : B → Finset ι → ℝ) (T : Finset ι) (width : Finset ι → ℝ)
    (lower_order : ∀ b ∈ parts, ∃ i ∈ T, ∀ U ⊆ T.erase i, h b (insert i U) = h b U)
    (contact : ∀ U ⊆ T, |g U - ∑ b ∈ parts, h b U| ≤ width U) :
    |interaction g T| ≤ ∑ U ∈ T.powerset, width U := by
  have bound := interaction_error_bound g (fun U => ∑ b ∈ parts, h b U) width T contact
  rwa [← interaction_sub, interaction_sub_lower_order parts g h T lower_order] at bound

/-- Quantitative lower-order corner-error floor: every finite sum of lower-order components pays at
least `|interaction g T| / 2^|T|` at some corner `U ⊆ T`. -/
theorem lower_order_corner_error {B : Type*} (parts : Finset B)
    (g : Finset ι → ℝ) (h : B → Finset ι → ℝ) (T : Finset ι)
    (lower_order : ∀ b ∈ parts, ∃ i ∈ T, ∀ U ⊆ T.erase i, h b (insert i U) = h b U) :
    ∃ U ⊆ T, |interaction g T| / (2 : ℝ) ^ T.card ≤ |g U - ∑ b ∈ parts, h b U| := by
  have bound := interaction_corner_error g (fun U => ∑ b ∈ parts, h b U) T
  rwa [← interaction_sub, interaction_sub_lower_order parts g h T lower_order] at bound

/-- Perturbation-robust corner-error floor: if `retained` approximates `g` within `width`, any
lower-order approximation to `g` still pays at least the residual interaction divided by `2^|T|`. -/
theorem lower_order_corner_error_of_contacts {B : Type*} (parts : Finset B)
    (g retained width : Finset ι → ℝ) (h : B → Finset ι → ℝ) (T : Finset ι)
    (contact : ∀ U ⊆ T, |retained U - g U| ≤ width U)
    (lower_order : ∀ b ∈ parts, ∃ i ∈ T, ∀ U ⊆ T.erase i, h b (insert i U) = h b U) :
    ∃ U ⊆ T, max 0 (|interaction retained T| - ∑ V ∈ T.powerset, width V) /
      (2 : ℝ) ^ T.card ≤ |g U - ∑ b ∈ parts, h b U| := by
  obtain ⟨U, hU, error⟩ := lower_order_corner_error parts g h T lower_order
  exact ⟨U, hU, (div_le_div_of_nonneg_right
    (interaction_lower_of_contacts g retained width T contact) (by positivity)).trans error⟩

/-- Every constant function has zero interaction on any nonempty subset `T`. -/
theorem interaction_const_nonempty (c : ℝ) (T : Finset ι) (hT : T.Nonempty) :
    interaction (fun _ => c) T = 0 := by
  obtain ⟨i, hi⟩ := hT
  rw [← insert_erase hi]
  exact interaction_zero_of_independent _ _ i (by simp) (fun _ _ => rfl)

end MobiusInteractions

/-! ## Section 2: Exact Minimax Proper-Order Approximation & Uniform Equioscillation -/

section ProperOrderMinimax

variable {I : Type*} [DecidableEq I]

/-- A proper-order Möbius model on face `T`: sums coefficients `c A` over all subsets `A ⊆ U`
except the top coalition `T`. -/
def properFit (c : Finset I → ℝ) (T U : Finset I) : ℝ :=
  ∑ A ∈ U.powerset.erase T, c A

/-- The explicit equioscillating corrected table obtained by subtracting the alternating constant
`(-1)^(T.card - U.card) * (interaction g T / 2^|T|)` from `g`. -/
noncomputable def corrected (g : Finset I → ℝ) (T U : Finset I) : ℝ :=
  g U - (-1 : ℝ) ^ (T.card - U.card) * (interaction g T / (2 : ℝ) ^ T.card)

omit [DecidableEq I] in
/-- Removing the alternating minimax residual annihilates the top-order interaction on `T`. -/
theorem corrected_top_zero (g : Finset I → ℝ) (T : Finset I) :
    interaction (corrected g T) T = 0 := by
  let d := interaction g T / (2 : ℝ) ^ T.card
  have parity : interaction (fun U : Finset I => (-1 : ℝ) ^ (T.card - U.card) * d) T =
      (2 : ℝ) ^ T.card * d := by
    unfold interaction
    calc
      _ = ∑ _U ∈ T.powerset, d := by
        apply sum_congr rfl
        intro U _
        rw [← mul_assoc, ← mul_pow]
        norm_num
      _ = _ := by simp [card_powerset]
  change interaction (fun U => g U - (-1 : ℝ) ^ (T.card - U.card) * d) T = 0
  rw [interaction_sub, parity]
  dsimp [d]
  field_simp
  ring

/-- The proper-order model built from the Möbius coefficients of `corrected g T` reproduces
`corrected g T` identically at every subset `U`. -/
theorem properFit_corrected_eq (g : Finset I → ℝ) (T U : Finset I) :
    properFit (interaction (corrected g T)) T U = corrected g T U := by
  unfold properFit
  by_cases ht : T ∈ U.powerset
  · have h := sum_erase_add U.powerset (interaction (corrected g T)) ht
    rwa [corrected_top_zero, add_zero, sum_interaction] at h
  · rw [erase_eq_of_notMem ht, sum_interaction]

/-- Uniform equioscillation: the proper-order model `properFit (interaction (corrected g T)) T`
attains the exact same absolute error `|interaction g T| / 2^|T|` at every corner `U`. -/
theorem optimal_fit_error (g : Finset I → ℝ) (T U : Finset I) :
    |g U - properFit (interaction (corrected g T)) T U| = |interaction g T| / (2 : ℝ) ^ T.card := by
  rw [properFit_corrected_eq]
  simp [corrected, abs_mul, abs_div]

private theorem fit_as_sum (c : Finset I → ℝ) {T U : Finset I} (hU : U ⊆ T) :
    (∑ A ∈ T.powerset.erase T, if A ⊆ U then c A else 0) = properFit c T U := by
  rw [← sum_filter, properFit]
  apply sum_congr _ (fun _ _ => rfl)
  ext A
  simp only [mem_filter, mem_erase, mem_powerset]
  constructor
  · rintro ⟨⟨ne, _⟩, ha⟩
    exact ⟨ne, ha⟩
  · rintro ⟨ne, ha⟩
    exact ⟨⟨ne, ha.trans hU⟩, ha⟩

/-- **Exact Minimax Proper-Order Approximation Theorem:**
On the complete Boolean face `T.powerset`, the minimum uniform (`L∞`) approximation error
achievable by any proper-order model `properFit c T` is exactly `|interaction g T| / 2^|T|`. -/
theorem least_proper_error (g : Finset I → ℝ) (T : Finset I) :
    IsLeast {r : ℝ | ∃ c : Finset I → ℝ, ∀ U ⊆ T, |g U - properFit c T U| ≤ r}
      (|interaction g T| / (2 : ℝ) ^ T.card) := by
  refine ⟨⟨interaction (corrected g T), fun U _ => (optimal_fit_error g T U).le⟩, ?_⟩
  rintro r ⟨c, hr⟩
  let h := fun A U : Finset I => if A ⊆ U then c A else 0
  have low : ∀ A ∈ T.powerset.erase T, ∃ i ∈ T, ∀ U ⊆ T.erase i,
      h A (insert i U) = h A U := by
    intro A hA
    obtain ⟨hne, hmem⟩ := mem_erase.mp hA
    have hAT := mem_powerset.mp hmem
    have no : ¬ T ⊆ A := fun hTA => hne (Subset.antisymm hAT hTA)
    obtain ⟨i, hi, hni⟩ := Finset.not_subset.mp no
    refine ⟨i, hi, fun U _ => ?_⟩
    have equiv : A ⊆ insert i U ↔ A ⊆ U := by
      constructor
      · intro sub j hj
        exact (mem_insert.mp (sub hj)).resolve_left (fun eq => hni (eq ▸ hj))
      · exact fun sub => sub.trans (subset_insert _ _)
    simp [h, equiv]
  obtain ⟨U, hU, error⟩ := lower_order_corner_error (T.powerset.erase T) g h T low
  change _ ≤ |g U - ∑ A ∈ T.powerset.erase T, if A ⊆ U then c A else 0| at error
  rw [fit_as_sum c hU] at error
  exact error.trans (hr U hU)

/-- Every proper-order model has zero top-order interaction on `T`. -/
theorem proper_top_zero (c : Finset I → ℝ) (T : Finset I) :
    interaction (properFit c T) T = 0 := by
  have bound := (least_proper_error (properFit c T) T).2
    (show (0 : ℝ) ∈ {r : ℝ | ∃ k : Finset I → ℝ, ∀ U ⊆ T,
      |properFit c T U - properFit k T U| ≤ r} from ⟨c, by simp⟩)
  exact abs_nonpos_iff.mp (by simpa using (div_le_iff₀ (by positivity)).mp bound)

end ProperOrderMinimax

/-! ## Section 3: Unequal Per-Corner Tolerance Contact & Exact Inflation Minimax -/

section UnequalToleranceContact

variable {I : Type*} [DecidableEq I]

/-- Necessity of the total per-corner error budget for any proper-order contact approximation. -/
theorem proper_error_budget_necessary (g w c : Finset I → ℝ) (T : Finset I)
    (contact : ∀ U ⊆ T, |g U - properFit c T U| ≤ w U) :
    |interaction g T| ≤ ∑ U ∈ T.powerset, w U := by
  have bound := interaction_error_bound g (properFit c T) w T contact
  simpa [proper_top_zero] using bound

/-- **Exact Unequal Per-Corner Tolerance Contact Theorem:**
For nonnegative per-corner tolerances `w : Finset I → ℝ` on `T.powerset`, a proper-order model
approximating `g` within `|g U - properFit c T U| ≤ w U` at every corner `U ⊆ T` exists if and
only if the total tolerance budget covers the top-order interaction:
`|interaction g T| ≤ ∑ U ∈ T.powerset, w U`. -/
theorem proper_contact_iff (g w : Finset I → ℝ) (T : Finset I)
    (hw : ∀ U ⊆ T, 0 ≤ w U) :
    (∃ c : Finset I → ℝ, ∀ U ⊆ T, |g U - properFit c T U| ≤ w U) ↔
      |interaction g T| ≤ ∑ U ∈ T.powerset, w U := by
  constructor
  · rintro ⟨c, h⟩
    exact proper_error_budget_necessary g w c T h
  intro budget
  let W := ∑ U ∈ T.powerset, w U
  let a := interaction g T / W
  let sign := fun U : Finset I => (-1 : ℝ) ^ (T.card - U.card)
  let e := fun U : Finset I => sign U * (w U * a)
  have nonnegative : 0 ≤ W := sum_nonneg fun U hU => hw U (mem_powerset.mp hU)
  have reconstruct : W * a = interaction g T := by
    by_cases hz : W = 0
    · have z : interaction g T = 0 :=
        abs_nonpos_iff.mp (hz ▸ (show |interaction g T| ≤ W from budget))
      simp [a, hz, z]
    · dsimp [a]
      field_simp
  have small : |a| ≤ 1 := by
    by_cases hz : W = 0
    · simp [a, hz]
    · rw [show |a| = |interaction g T| / W by simp [a, abs_div, abs_of_nonneg nonnegative]]
      exact (div_le_iff₀ (lt_of_le_of_ne nonnegative (Ne.symm hz))).2 (by simpa using budget)
  have alt : interaction e T = interaction g T := by
    rw [← reconstruct]
    change interaction e T = (∑ U ∈ T.powerset, w U) * a
    rw [sum_mul]
    unfold interaction
    apply sum_congr rfl
    intro U _
    change sign U * (sign U * (w U * a)) = _
    have square : sign U * sign U = 1 := by
      dsimp [sign]
      rw [← mul_pow]
      norm_num
    rw [← mul_assoc, square, one_mul]
  let h := fun U : Finset I => g U - e U
  have zero : interaction h T = 0 := by
    change interaction (fun U => g U - e U) T = 0
    rw [interaction_sub, alt, sub_self]
  refine ⟨interaction (corrected h T), ?_⟩
  intro U hU
  have exactFit := optimal_fit_error h T U
  simp [zero] at exactFit
  rw [← sub_eq_zero.mp exactFit]
  change |g U - (g U - e U)| ≤ w U
  have wpos := hw U hU
  simpa [e, sign, abs_mul, abs_of_nonneg wpos] using mul_le_mul_of_nonneg_left small wpos

/-- **Exact Minimax Tolerance Inflation Theorem:**
For nonnegative per-corner tolerances `w` with positive total budget `∑ U ∈ T.powerset, w U > 0`,
the minimum scaling factor `s` admitting a proper-order fit within `s * w U` at every corner
`U ⊆ T` is exactly `|interaction g T| / ∑ U ∈ T.powerset, w U`. -/
theorem least_contact_inflation (g w : Finset I → ℝ) (T : Finset I)
    (hw : ∀ U ⊆ T, 0 ≤ w U) (hW : 0 < ∑ U ∈ T.powerset, w U) :
    IsLeast {s : ℝ | ∃ c : Finset I → ℝ, ∀ U ⊆ T, |g U - properFit c T U| ≤ s * w U}
      (|interaction g T| / (∑ U ∈ T.powerset, w U)) := by
  let a := |interaction g T| / (∑ U ∈ T.powerset, w U)
  have ha : 0 ≤ a := div_nonneg (abs_nonneg _) hW.le
  constructor
  · apply (proper_contact_iff g (fun U => a * w U) T (fun U hU => mul_nonneg ha (hw U hU))).2
    rw [← mul_sum]
    exact (le_of_eq (div_mul_cancel₀ _ hW.ne').symm)
  · rintro s ⟨c, hc⟩
    have bound := proper_error_budget_necessary g (fun U => s * w U) c T hc
    rw [← mul_sum] at bound
    exact (div_le_iff₀ hW).2 bound

omit [DecidableEq I] in
/-- If every corner `U ⊆ T` satisfies `0 < (-1)^(T.card - U.card) * g U`, then the top-order
interaction equals the full `L¹` norm `∑ U ∈ T.powerset, |g U|`. -/
theorem alternating_pos_interaction_eq_sum_abs (g : Finset I → ℝ) (T : Finset I)
    (halt : ∀ U ⊆ T, 0 < (-1 : ℝ) ^ (T.card - U.card) * g U) :
    interaction g T = ∑ U ∈ T.powerset, |g U| := by
  unfold interaction
  apply sum_congr rfl
  intro U hU
  have hpos := halt U (mem_powerset.mp hU)
  rw [← abs_of_pos hpos, abs_mul, abs_pow, abs_neg, abs_one, one_pow, one_mul]

omit [DecidableEq I] in
/-- If every corner `U ⊆ T` satisfies `(-1)^(T.card - U.card) * g U < 0`, then the top-order
interaction equals `- ∑ U ∈ T.powerset, |g U|`. -/
theorem alternating_neg_interaction_eq_neg_sum_abs (g : Finset I → ℝ) (T : Finset I)
    (halt : ∀ U ⊆ T, (-1 : ℝ) ^ (T.card - U.card) * g U < 0) :
    interaction g T = - ∑ U ∈ T.powerset, |g U| := by
  unfold interaction
  rw [← sum_neg_distrib]
  apply sum_congr rfl
  intro U hU
  have hneg := halt U (mem_powerset.mp hU)
  have habs : |(-1 : ℝ) ^ (T.card - U.card) * g U| = |g U| := by
    rw [abs_mul, abs_pow, abs_neg, abs_one, one_pow, one_mul]
  rw [← habs, abs_of_neg hneg, neg_neg]

/-- **Self-Magnitude Contact Inflation Barrier for Strictly Alternating Tables:**
Whenever `g` has strictly alternating parity signs across all corners `U ⊆ T`, the exact minimax
relative tolerance inflation for self-magnitude weights `w U = |g U|` is `1`. In particular, no
proper-order model can achieve relative error `< 1` simultaneously at every corner. -/
theorem alternating_contact_inflation_eq_one (g : Finset I → ℝ) (T : Finset I)
    (halt : (∀ U ⊆ T, 0 < (-1 : ℝ) ^ (T.card - U.card) * g U) ∨
      (∀ U ⊆ T, (-1 : ℝ) ^ (T.card - U.card) * g U < 0)) :
    IsLeast {s : ℝ | ∃ c : Finset I → ℝ, ∀ U ⊆ T, |g U - properFit c T U| ≤ s * |g U|} 1 := by
  have hWpos : 0 < ∑ U ∈ T.powerset, |g U| := by
    refine sum_pos (fun U hU => ?_) ⟨∅, mem_powerset.mpr (empty_subset T)⟩
    have hne : g U ≠ 0 := by
      intro hz
      rcases halt with hpos | hneg
      · have := hpos U (mem_powerset.mp hU); simp [hz] at this
      · have := hneg U (mem_powerset.mp hU); simp [hz] at this
    exact abs_pos.mpr hne
  have habs : |interaction g T| = ∑ U ∈ T.powerset, |g U| := by
    rcases halt with hpos | hneg
    · rw [alternating_pos_interaction_eq_sum_abs g T hpos, abs_of_pos hWpos]
    · rw [alternating_neg_interaction_eq_neg_sum_abs g T hneg, abs_neg, abs_of_pos hWpos]
  have hleast := least_contact_inflation g (fun U => |g U|) T (fun _ _ => abs_nonneg _) hWpos
  rwa [habs, div_self hWpos.ne'] at hleast

end UnequalToleranceContact

/-! ## Section 4: Additive, Pairwise, Higher-Order Parity & Affine-Segment Obstructions -/

section SignCertificateObstructions

/-- A scalar margin `g` is sign-certified by a surrogate center `h` when `h` lies strictly on `g`'s
side of zero by more than its distance `|g - h|` to `g` (equivalently, some per-corner radius
`r ≥ |g - h|` satisfies `r < |h|`). -/
def certified (g h : ℝ) : Prop :=
  (0 < g ∧ |g - h| < h) ∨ (g < 0 ∧ |g - h| < -h)

/-- Every sign-certified pair `(g, h)` agrees in strict sign. -/
theorem certified_sign {g h : ℝ} (c : certified g h) : (0 < g ∧ 0 < h) ∨ (g < 0 ∧ h < 0) := by
  rcases c with ⟨hg, hc⟩ | ⟨hg, hc⟩
  · left; exact ⟨hg, lt_of_le_of_lt (abs_nonneg _) hc⟩
  · right; refine ⟨hg, ?_⟩; have := abs_nonneg (g - h); linarith

/-- Sign certification on a positive margin forces a positive center. -/
theorem cert_pos {g h : ℝ} (c : certified g h) (hg : 0 < g) : 0 < h := by
  rcases certified_sign c with ⟨_, q⟩ | ⟨m, _⟩
  · exact q
  · linarith

/-- Sign certification on a negative margin forces a negative center. -/
theorem cert_neg {g h : ℝ} (c : certified g h) (hg : g < 0) : h < 0 := by
  rcases certified_sign c with ⟨m, _⟩ | ⟨_, q⟩
  · linarith
  · exact q

/-- **`2 × 2` Checkerboard Additive-Certificate Obstruction:**
On a `2 × 2` grid whose margins have alternating checkerboard signs (`-, +, +, -`), no additive
row-plus-column center `(l_i + r_j)` can certify all four corners. -/
theorem checkerboard_no_additive_certificate (l₀ l₁ r₀ r₁ : ℝ) (g₀₀ g₀₁ g₁₀ g₁₁ : ℝ)
    (s₀₀ : g₀₀ < 0) (s₀₁ : 0 < g₀₁) (s₁₀ : 0 < g₁₀) (s₁₁ : g₁₁ < 0) :
    ¬ (certified g₀₀ (l₀ + r₀) ∧ certified g₀₁ (l₀ + r₁) ∧ certified g₁₀ (l₁ + r₀) ∧
        certified g₁₁ (l₁ + r₁)) := by
  rintro ⟨c₀₀, c₀₁, c₁₀, c₁₁⟩
  have k := four_corner_sub_additive (l₀ + r₀) (l₀ + r₁) (l₁ + r₀) (l₁ + r₁) l₀ l₁ r₀ r₁
  have z : (l₁ + r₁) - (l₀ + r₁) - (l₁ + r₀) + (l₀ + r₀) = 0 := by rw [k]; ring
  have h₀₀ := cert_neg c₀₀ s₀₀
  have h₀₁ := cert_pos c₀₁ s₀₁
  have h₁₀ := cert_pos c₁₀ s₁₀
  have h₁₁ := cert_neg c₁₁ s₁₁
  linarith

/-- A sum of three pairwise two-coordinate tables on the `2 × 2 × 2` Boolean cube. -/
def pairwise (f₀₁ f₀₂ f₁₂ : Fin 2 → Fin 2 → ℝ) (a b c : Fin 2) : ℝ :=
  f₀₁ a b + f₀₂ a c + f₁₂ b c

/-- The three-dimensional alternating parity sum of any pairwise-sum table vanishes identically. -/
theorem pairwise_alternating (f₀₁ f₀₂ f₁₂ : Fin 2 → Fin 2 → ℝ) :
    let h := pairwise f₀₁ f₀₂ f₁₂
    h 0 0 0 - h 0 0 1 - h 0 1 0 + h 0 1 1 - h 1 0 0 + h 1 0 1 + h 1 1 0 - h 1 1 1 = 0 := by
  simp only [pairwise]
  ring

/-- **`2 × 2 × 2` Parity-Cube Pairwise-Certificate Obstruction:**
On a `2 × 2 × 2` box whose margins have alternating 3-bit parity signs (negative on even-weight
corners, positive on odd-weight corners), no sum of three pairwise two-coordinate tables can
certify all eight corners. -/
theorem parity_cube_no_pairwise_certificate (f₀₁ f₀₂ f₁₂ : Fin 2 → Fin 2 → ℝ)
    (g : Fin 2 → Fin 2 → Fin 2 → ℝ)
    (e₀ : g 0 0 0 < 0) (e₁ : g 0 1 1 < 0) (e₂ : g 1 0 1 < 0) (e₃ : g 1 1 0 < 0)
    (o₀ : 0 < g 0 0 1) (o₁ : 0 < g 0 1 0) (o₂ : 0 < g 1 0 0) (o₃ : 0 < g 1 1 1) :
    ¬ ∀ a b c, certified (g a b c) (pairwise f₀₁ f₀₂ f₁₂ a b c) := by
  intro hc
  have z := pairwise_alternating f₀₁ f₀₂ f₁₂
  simp only at z
  have n : ∀ a b c, g a b c < 0 → pairwise f₀₁ f₀₂ f₁₂ a b c < 0 :=
    fun a b c hg => cert_neg (hc a b c) hg
  have p : ∀ a b c, 0 < g a b c → 0 < pairwise f₀₁ f₀₂ f₁₂ a b c :=
    fun a b c hg => cert_pos (hc a b c) hg
  have := n 0 0 0 e₀
  have := n 0 1 1 e₁
  have := n 1 0 1 e₂
  have := n 1 1 0 e₃
  have := p 0 0 1 o₀
  have := p 0 1 0 o₁
  have := p 1 0 0 o₂
  have := p 1 1 1 o₃
  linarith

/-- **Arbitrary-Dimension Alternating-Sign Lower-Order Sign Obstruction:**
On any finite Boolean face `T.powerset`, if `g` has strictly alternating parity signs across all
`2^|T|` corners, then no finite sum `∑ b ∈ parts, h b U` of lower-order tables (each independent
of at least one coordinate in `T`) can even agree in strict sign with `g` at every corner `U ⊆ T`. -/
theorem alternating_sign_no_lower_order_sign_match {I B : Type*} [DecidableEq I]
    (parts : Finset B) (g : Finset I → ℝ) (h : B → Finset I → ℝ) (T : Finset I)
    (halt : (∀ U ⊆ T, 0 < (-1 : ℝ) ^ (T.card - U.card) * g U) ∨
      (∀ U ⊆ T, (-1 : ℝ) ^ (T.card - U.card) * g U < 0))
    (lower_order : ∀ b ∈ parts, ∃ i ∈ T, ∀ U ⊆ T.erase i, h b (insert i U) = h b U) :
    ¬ ∀ U ⊆ T, 0 < g U * (∑ b ∈ parts, h b U) := by
  intro hmatch
  let H : Finset I → ℝ := fun U => ∑ b ∈ parts, h b U
  have hzero : interaction H T = 0 := by
    have hsub := interaction_sub_lower_order parts (fun _ => (0 : ℝ)) h T lower_order
    have h0 : interaction (fun _ : Finset I => (0 : ℝ)) T = 0 := by simp [interaction]
    rw [interaction_sub, h0, zero_sub] at hsub
    linarith
  have hne : T.powerset.Nonempty := ⟨∅, mem_powerset.mpr (empty_subset T)⟩
  rcases halt with hpos | hneg
  · have hsum_pos : 0 < interaction H T := by
      unfold interaction
      refine sum_pos (fun U hU => ?_) hne
      have hUT := mem_powerset.mp hU
      have h1 : 0 < (-1 : ℝ) ^ (T.card - U.card) * g U := hpos U hUT
      have h2 : 0 < g U * H U := hmatch U hUT
      have hg_ne : g U ≠ 0 := fun hz => by simp [hz] at h2
      have hsq : 0 < g U * g U := mul_self_pos.mpr hg_ne
      have hprod : 0 < ((-1 : ℝ) ^ (T.card - U.card) * H U) * (g U * g U) := by
        have : ((-1 : ℝ) ^ (T.card - U.card) * H U) * (g U * g U) =
            ((-1 : ℝ) ^ (T.card - U.card) * g U) * (g U * H U) := by ring
        rw [this]
        exact mul_pos h1 h2
      exact pos_of_mul_pos_left hprod hsq.le
    linarith
  · have hsum_neg : interaction H T < 0 := by
      unfold interaction
      refine sum_neg (fun U hU => ?_) hne
      have hUT := mem_powerset.mp hU
      have h1 : (-1 : ℝ) ^ (T.card - U.card) * g U < 0 := hneg U hUT
      have h2 : 0 < g U * H U := hmatch U hUT
      have hg_ne : g U ≠ 0 := fun hz => by simp [hz] at h2
      have hsq : 0 < g U * g U := mul_self_pos.mpr hg_ne
      have hprod : ((-1 : ℝ) ^ (T.card - U.card) * H U) * (g U * g U) < 0 := by
        have : ((-1 : ℝ) ^ (T.card - U.card) * H U) * (g U * g U) =
            ((-1 : ℝ) ^ (T.card - U.card) * g U) * (g U * H U) := by ring
        rw [this]
        exact mul_neg_of_neg_of_pos h1 h2
      exact neg_of_mul_neg_left hprod hsq.le
    linarith

/-- **Arbitrary-Dimension Proper-Order Sign-Certificate Obstruction:**
On any finite Boolean face `T.powerset`, no proper-order model `properFit c T` can sign-certify
every corner of a strictly alternating parity table `g`. -/
theorem alternating_sign_no_proper_certificate {I : Type*} [DecidableEq I]
    (g c : Finset I → ℝ) (T : Finset I)
    (halt : (∀ U ⊆ T, 0 < (-1 : ℝ) ^ (T.card - U.card) * g U) ∨
      (∀ U ⊆ T, (-1 : ℝ) ^ (T.card - U.card) * g U < 0)) :
    ¬ ∀ U ⊆ T, certified (g U) (properFit c T U) := by
  intro hcert
  have hzero : interaction (properFit c T) T = 0 := proper_top_zero c T
  have hmatch : ∀ U ⊆ T, 0 < g U * properFit c T U := by
    intro U hU
    rcases certified_sign (hcert U hU) with ⟨hg, hh⟩ | ⟨hg, hh⟩
    · exact mul_pos hg hh
    · exact mul_pos_of_neg_of_neg hg hh
  have hne : T.powerset.Nonempty := ⟨∅, mem_powerset.mpr (empty_subset T)⟩
  rcases halt with hpos | hneg
  · have hsum_pos : 0 < interaction (properFit c T) T := by
      unfold interaction
      refine sum_pos (fun U hU => ?_) hne
      have hUT := mem_powerset.mp hU
      have h1 := hpos U hUT
      have h2 := hmatch U hUT
      have hg_ne : g U ≠ 0 := fun hz => by simp [hz] at h2
      have hsq : 0 < g U * g U := mul_self_pos.mpr hg_ne
      have hprod : 0 < ((-1 : ℝ) ^ (T.card - U.card) * properFit c T U) * (g U * g U) := by
        have : ((-1 : ℝ) ^ (T.card - U.card) * properFit c T U) * (g U * g U) =
            ((-1 : ℝ) ^ (T.card - U.card) * g U) * (g U * properFit c T U) := by ring
        rw [this]
        exact mul_pos h1 h2
      exact pos_of_mul_pos_left hprod hsq.le
    linarith
  · have hsum_neg : interaction (properFit c T) T < 0 := by
      unfold interaction
      refine sum_neg (fun U hU => ?_) hne
      have hUT := mem_powerset.mp hU
      have h1 := hneg U hUT
      have h2 := hmatch U hUT
      have hg_ne : g U ≠ 0 := fun hz => by simp [hz] at h2
      have hsq : 0 < g U * g U := mul_self_pos.mpr hg_ne
      have hprod : ((-1 : ℝ) ^ (T.card - U.card) * properFit c T U) * (g U * g U) < 0 := by
        have : ((-1 : ℝ) ^ (T.card - U.card) * properFit c T U) * (g U * g U) =
            ((-1 : ℝ) ^ (T.card - U.card) * g U) * (g U * properFit c T U) := by ring
        rw [this]
        exact mul_neg_of_neg_of_pos h1 h2
      exact neg_of_mul_neg_left hprod hsq.le
    linarith

/-- **Affine-Segment Uniform-Radius Sign Preservation:**
If a surrogate with affine center `(1 - t) * a + t * b` and uniform sound error radius `r`
certifies both endpoints strictly positive (`r < a` and `r < b`), then the true margin `g` is
strictly positive at every point `t ∈ [0, 1]` of the segment. -/
theorem segment_certificate_keeps_sign (a b r t g : ℝ) (ht0 : 0 ≤ t) (ht1 : t ≤ 1)
    (ca : r < a) (cb : r < b) (sound : |g - ((1 - t) * a + t * b)| ≤ r) : 0 < g := by
  have hl : (1 - t) * a + t * b - r ≤ g := by
    linarith [neg_abs_le (g - ((1 - t) * a + t * b))]
  have key : (1 - t) * a + t * b - r = (1 - t) * (a - r) + t * (b - r) := by ring
  rcases lt_or_eq_of_le ht1 with h | h
  · have h1 := mul_pos (sub_pos.2 h) (sub_pos.2 ca)
    have h2 := mul_nonneg ht0 (sub_pos.2 cb).le
    linarith
  · subst h
    have : (1 - (1 : ℝ)) * a + 1 * b - r = b - r := by ring
    linarith

/-- **Affine-Segment Interior Refusal:**
Any interior point `t ∈ [0, 1]` with nonpositive margin `g ≤ 0` and sound affine-segment radius `r`
refutes certifying both endpoints positive (`¬ (r < a ∧ r < b)`). -/
theorem segment_refuses_pair (a b r t g : ℝ) (ht0 : 0 ≤ t) (ht1 : t ≤ 1) (hg : g ≤ 0)
    (sound : |g - ((1 - t) * a + t * b)| ≤ r) : ¬ (r < a ∧ r < b) := by
  rintro ⟨ca, cb⟩
  have := segment_certificate_keeps_sign a b r t g ht0 ht1 ca cb sound
  linarith

end SignCertificateObstructions

/-! ## Section 5: Concrete Sharpness & Boundary Witnesses -/

section SharpnessWitnesses

/-- The canonical alternating `±1` parity function on the Boolean face `T.powerset`. -/
def cubeParity {I : Type*} (T U : Finset I) : ℝ :=
  (-1 : ℝ) ^ (T.card - U.card)

/-- The top-order Möbius interaction of `cubeParity T` on `T` equals `2^|T|`. -/
theorem interaction_cubeParity {I : Type*} [DecidableEq I] (T : Finset I) :
    interaction (cubeParity T) T = (2 : ℝ) ^ T.card := by
  unfold interaction cubeParity
  calc
    _ = ∑ _U ∈ T.powerset, (1 : ℝ) := by
      apply sum_congr rfl
      intro U _
      rw [← mul_pow]
      norm_num
    _ = (2 : ℝ) ^ T.card := by simp [card_powerset]

/-- **Sharp Parity Minimax Theorem:**
For canonical `|T|`-bit parity `cubeParity T` taking values in `{-1, +1}`, the exact minimax `L∞`
approximation error achievable by any proper-order model on `T.powerset` is `1`. -/
theorem cubeParity_minimax_error_eq_one {I : Type*} [DecidableEq I] (T : Finset I) :
    IsLeast {r : ℝ | ∃ c : Finset I → ℝ, ∀ U ⊆ T, |cubeParity T U - properFit c T U| ≤ r} 1 := by
  have h := least_proper_error (cubeParity T) T
  have hpos : (0 : ℝ) < (2 : ℝ) ^ T.card := by positivity
  rw [interaction_cubeParity, abs_of_pos hpos, div_self hpos.ne'] at h
  exact h

/-- The identically zero proper-order model attains the exact minimax error `1` at every corner
of `T.powerset` for `cubeParity T`. -/
theorem cubeParity_zero_fit_attains {I : Type*} [DecidableEq I] (T U : Finset I) :
    |cubeParity T U - properFit (fun _ => 0) T U| = 1 := by
  simp [cubeParity, properFit]

/-- **Sharp Boundary Witness (Feasible Unequal Tolerances on `2 × 2` Checkerboard):**
On `T = {0, 1} : Finset (Fin 2)` with `g = cubeParity T` (`|interaction g T| = 4`), the unequal
per-corner tolerance vector `(w ∅, w {0}, w {1}, w {0, 1}) = (0, 1, 1, 2)` sums to `4` and
admits an exact proper-order contact fit (zero error at `∅`). -/
theorem unequal_tolerance_2x2_feasible_witness :
    let T : Finset (Fin 2) := {0, 1}
    let w : Finset (Fin 2) → ℝ := fun U =>
      if U = ∅ then 0 else if U = T then 2 else 1
    ∃ c : Finset (Fin 2) → ℝ, ∀ U ⊆ T, |cubeParity T U - properFit c T U| ≤ w U := by
  intro T w
  rw [proper_contact_iff (cubeParity T) w T]
  · have hpow : T.powerset = {∅, {0}, {1}, {0, 1}} := by decide
    have hsum : ∑ U ∈ T.powerset, w U = 4 := by
      have h0 : ({0} : Finset (Fin 2)) ≠ T := by decide
      have h1 : ({1} : Finset (Fin 2)) ≠ T := by decide
      have h01 : ({0, 1} : Finset (Fin 2)) = T := rfl
      have hTne : T ≠ ∅ := by decide
      rw [hpow, sum_insert (by decide), sum_insert (by decide), sum_insert (by decide),
        sum_singleton]
      simp [w, h0, h1, h01, hTne]
      norm_num
    have hint : |interaction (cubeParity T) T| = 4 := by
      rw [interaction_cubeParity]
      have hcard : T.card = 2 := by decide
      rw [hcard]
      norm_num
    linarith
  · intro U _
    dsimp [w]
    split_ifs <;> norm_num

/-- **Sharp Boundary Witness (Infeasible Unequal Tolerances on `2 × 2` Checkerboard):**
Tightening the top-corner tolerance on `T = {0, 1}` from `2` to `1` lowers the total budget from
`4` to `3 < |interaction (cubeParity T) T|`, making every proper-order fit infeasible. -/
theorem unequal_tolerance_2x2_infeasible_witness :
    let T : Finset (Fin 2) := {0, 1}
    let w' : Finset (Fin 2) → ℝ := fun U => if U = ∅ then 0 else 1
    ¬ ∃ c : Finset (Fin 2) → ℝ, ∀ U ⊆ T, |cubeParity T U - properFit c T U| ≤ w' U := by
  intro T w'
  rw [proper_contact_iff (cubeParity T) w' T]
  · have hpow : T.powerset = {∅, {0}, {1}, {0, 1}} := by decide
    have hsum : ∑ U ∈ T.powerset, w' U = 3 := by
      rw [hpow, sum_insert (by decide), sum_insert (by decide), sum_insert (by decide),
        sum_singleton]
      simp [w']
      norm_num
    have hint : |interaction (cubeParity T) T| = 4 := by
      rw [interaction_cubeParity]
      have hcard : T.card = 2 := by decide
      rw [hcard]
      norm_num
    linarith
  · intro U _
    dsimp [w']
    split_ifs <;> norm_num

/-- **Sharp Affine-Segment Witness:**
With endpoint centers `a = 1`, `b = 1` and midpoint margin `g = 0` at `t = 1/2`, every sound
uniform-radius affine certificate must have `r ≥ 1` (refusing every `r < 1`), whereas at `r = 1/2`
any point satisfying `|g - 1| ≤ 1/2` is forced strictly positive (`0 < g`). -/
theorem segment_midpoint_zero_forces_radius_ge_one :
    (∀ r : ℝ, |(0 : ℝ) - ((1 - (1 / 2 : ℝ)) * 1 + (1 / 2 : ℝ) * 1)| ≤ r → 1 ≤ r) ∧
    (∀ g : ℝ, |g - ((1 - (1 / 2 : ℝ)) * 1 + (1 / 2 : ℝ) * 1)| ≤ (1 / 2 : ℝ) → 0 < g) := by
  constructor
  · intro r hsound
    by_contra hlt
    push Not at hlt
    exact segment_refuses_pair 1 1 r (1 / 2) 0 (by norm_num) (by norm_num) le_rfl hsound
      ⟨hlt, hlt⟩
  · intro g hsound
    exact segment_certificate_keeps_sign 1 1 (1 / 2) (1 / 2) g (by norm_num) (by norm_num)
      (by norm_num) (by norm_num) hsound

end SharpnessWitnesses

end StandaloneProofs.CrossFieldBridges.BooleanCubeMinimaxParityAndPairwiseObstructions
