import Mathlib

/-!
# Discrete-Cent Galois Lattice Transfer for Eisenberg–Noe Clearing Networks

Self-contained, `0 sorry` Lean 4 formalization lifting zero-imprecision Galois rank transfer
to arbitrary **`n`-ary monotone real operators** `F : (Fin n → ℝ) → (Fin n → ℝ)` over any
strictly monotone discrete grid `val : ℤ → ℝ` admitting a Galois right-adjoint floor
`floorRank : ℝ → ℤ` (`GaloisConnection val floorRank`), instantiated directly to **Eisenberg–Noe
interbank financial clearing networks** on discrete currency units (cents `k / 100`, integer ticks):

1. **General `n`-ary Zero-Imprecision Galois Transfer & Box Dichotomy:**
   - `galois_floor_val_eq`, `galoisOp`, `galoisOp_monotone`, `galois_nary_zero_imprecision_iff`,
     `galois_nary_real_feasible_iff_lattice_feasible`,
     `galois_nary_greatest_real_iff_greatest_lattice`, `galois_exact_real_fixed_is_lattice_fixed`.
   - `nary_box_dichotomy_complete` & `galois_nary_box_dichotomy_complete`: synchronous downward
     box relaxation `stepSync T r i := min (r i) (T r i)` from `hi` terminates in at most
     `boxPotential lo hi + 1` steps, returning either the unique pointwise-greatest discrete
     sub-solution in `[lo, hi]` or a finite coordinate-drop witness certifying infeasibility.
   - `nary_prefixed_fixed_point_dichotomy` & `galois_nary_prefixed_clearing_dichotomy`: whenever
     the upper bound is pre-fixed (`∀ i, F (val ∘ hi) i ≤ val (hi i)`), `stepSync` coincides with
     raw Tarski iteration `T^[k] hi` and the feasible branch returns an exact discrete clearing
     fixed point `T r* = r*`.
2. **Eisenberg–Noe Interbank Clearing Instantiation:**
   - `EisenbergNoeNetwork`, `eisenbergNoeOp`, `eisenbergNoeOp_monotone`, `centVal`, `centFloor`,
     `cent_galoisConnection`, `eisenbergNoe_discrete_clearing_dichotomy`, and
     `eisenbergNoe_obligation_cap_clearing_dichotomy`.
3. **Concrete Non-Vacuous Witnesses:**
   - `threeBank_exact_discrete_clearing_witness`: a 3-bank cyclic default cascade (`0 → 1 → 2 → 0`)
     converging to its unique greatest discrete-cent clearing fixed point `(280¢, 210¢, 140¢)`.
   - `twoBank_continuous_vs_discrete_separation_witness`: a 2-bank symmetric high-leverage loop
     whose exact continuous clearing vector `p* = (1/19, 9/190)` lies strictly inside
     `[(5¢, 4¢), (6¢, 5¢)]`, yet zero discrete-cent clearing vectors exist anywhere in
     `[(5¢, 4¢), (100¢, 100¢)]` (certified in 3 steps from `(6¢, 5¢)`), while on
     `[(0¢, 0¢), (100¢, 100¢)]` rounding-induced contagion collapses the unique greatest
     discrete-cent clearing vector `10×` to `(1¢, 0¢)`.

## Prior Art & Attribution

- **Provenance Badge:** `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`
- **Verified Prior Art:**
  - Larry Eisenberg and Thomas H. Noe (2001), *"Systemic Risk in Financial Systems"*,
    *Management Science* 47(2), pp. 236–249 — Knaster–Tarski clearing payment vector fixed point
    `p* = Φ(p*) = min(L̄, e + Πᵀ p*)` on real-valued interbank liability networks.

## Scope & Non-Claims

Applies to the standard static Eisenberg–Noe proportional-repayment clearing operator
`Φ_i(p) = min(L̄_i, e_i + ∑_j Π_{ji} p_j)` with nonnegative operating cash flows `e_i ≥ 0` and
column-substochastic relative liability matrix `Π`. Does not model bankruptcy costs
(Rogers–Veraart extensions), fire sales, cross-holdings, or multi-period dynamic liquidity cascades.
-/

set_option autoImplicit false

namespace StandaloneProofs.CrossFieldBridges.DiscreteEisenbergNoeLatticeClearingNetworks

open scoped BigOperators
open Finset

/-! ## Preliminaries: Discrete Rank Vectors & Box Potential -/

section LatticePreliminaries

/-- Pointwise order `a ≤ b` on discrete rank vectors `Fin n → ℤ`. -/
def LeVec {n : ℕ} (a b : Fin n → ℤ) : Prop :=
  ∀ i : Fin n, a i ≤ b i

/-- Total nonnegative slack of `r` above `lo`: `∑ i, (r i - lo i).toNat`. -/
def boxPotential {n : ℕ} (lo r : Fin n → ℤ) : ℕ :=
  ∑ i : Fin n, (r i - lo i).toNat

/-- Any strictly descending relaxation step that stays `≥ lo` strictly decreases `boxPotential`. -/
theorem boxPotential_lt_of_strict_step {n : ℕ} (lo a b : Fin n → ℤ)
    (hle : LeVec a b) (hlo : LeVec lo a) (j : Fin n) (hlt : a j < b j) :
    boxPotential lo a < boxPotential lo b := by
  unfold boxPotential
  refine Finset.sum_lt_sum ?_ ⟨j, Finset.mem_univ j, ?_⟩
  · intro i _
    have hsub : a i - lo i ≤ b i - lo i := sub_le_sub_right (hle i) (lo i)
    exact Int.toNat_le_toNat hsub
  · have hpos : 0 < b j - lo j := by
      have := hlo j
      linarith
    have hlt_sub : a j - lo j < b j - lo j := sub_lt_sub_right hlt (lo j)
    omega

end LatticePreliminaries

/-! ## Section 1: General `n`-ary Monotone Discrete-Grid Relaxation & Galois Transfer -/

section NaryGaloisLattice

/-- Under any Galois adjunction `val k ≤ x ↔ k ≤ floorRank x` with strictly monotone grid decoding
`val : ℤ → ℝ`, `floorRank` is a left inverse to `val`. -/
theorem galois_floor_val_eq {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (hstrict : StrictMono val) (k : ℤ) :
    floorRank (val k) = k := by
  apply le_antisymm
  · exact hstrict.le_iff_le.mp ((hgc (floorRank (val k)) (val k)).mpr le_rfl)
  · exact (hgc k (val k)).mp le_rfl

/-- Discretized `n`-ary lattice operator `T r i := floorRank (F (val ∘ r) i)` induced by a real
`n`-ary operator `F : (Fin n → ℝ) → (Fin n → ℝ)` and Galois grid `(val, floorRank)`. -/
def galoisOp {n : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (_hgc : GaloisConnection val floorRank) (F : (Fin n → ℝ) → (Fin n → ℝ))
    (r : Fin n → ℤ) (i : Fin n) : ℤ :=
  floorRank (F (val ∘ r) i)

/-- Discretizing any coordinatewise monotone real operator `F` via a Galois adjunction yields a
monotone `n`-ary integer lattice operator. -/
theorem galoisOp_monotone {n : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) {F : (Fin n → ℝ) → (Fin n → ℝ)} (hF : Monotone F) :
    Monotone (galoisOp hgc F) := by
  intro a b hab i
  have hval : val ∘ a ≤ val ∘ b := fun j => hgc.monotone_l (hab j)
  exact hgc.monotone_u (hF hval i)

/-- **Zero-Imprecision `n`-ary Galois Equivalence:** On every discrete grid point `r : Fin n → ℤ`,
the real `n`-ary sub-solution condition `∀ i, val (r i) ≤ F (val ∘ r) i` holds **if and only if**
the integer-lattice inequality `∀ i, r i ≤ galoisOp hgc F r i` holds (`imprecision = 0`). -/
theorem galois_nary_zero_imprecision_iff {n : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (F : (Fin n → ℝ) → (Fin n → ℝ)) (r : Fin n → ℤ) :
    (∀ i : Fin n, val (r i) ≤ F (val ∘ r) i) ↔
      (∀ i : Fin n, r i ≤ galoisOp hgc F r i) := by
  constructor <;> intro h i
  · exact (hgc (r i) (F (val ∘ r) i)).mp (h i)
  · exact (hgc (r i) (F (val ∘ r) i)).mpr (h i)

/-- Real-valued grid sub-solution feasibility in box `[val ∘ lo, val ∘ hi]`. -/
def RealGridFeasible {n : ℕ} (val : ℤ → ℝ) (F : (Fin n → ℝ) → (Fin n → ℝ))
    (lo hi r : Fin n → ℤ) : Prop :=
  (∀ i : Fin n, val (lo i) ≤ val (r i)) ∧
  (∀ i : Fin n, val (r i) ≤ val (hi i)) ∧
  (∀ i : Fin n, val (r i) ≤ F (val ∘ r) i)

/-- Discrete integer-lattice sub-solution (post-fixed point) feasibility in box `[lo, hi]`. -/
def OpFeasible {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) (lo hi r : Fin n → ℤ) : Prop :=
  LeVec lo r ∧ LeVec r hi ∧ (∀ i : Fin n, r i ≤ T r i)

/-- Exact real-to-lattice feasibility transfer for arbitrary `n`-ary real operators `F`. -/
theorem galois_nary_real_feasible_iff_lattice_feasible {n : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (hstrict : StrictMono val)
    (F : (Fin n → ℝ) → (Fin n → ℝ)) (lo hi r : Fin n → ℤ) :
    RealGridFeasible val F lo hi r ↔ OpFeasible (galoisOp hgc F) lo hi r := by
  unfold RealGridFeasible OpFeasible LeVec
  simp only [hstrict.le_iff_le, galois_nary_zero_imprecision_iff hgc F r]

/-- Exact real-to-lattice greatest-solution transfer for arbitrary `n`-ary real operators `F`. -/
theorem galois_nary_greatest_real_iff_greatest_lattice {n : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (hstrict : StrictMono val)
    (F : (Fin n → ℝ) → (Fin n → ℝ)) (lo hi r : Fin n → ℤ) :
    (RealGridFeasible val F lo hi r ∧
      ∀ y : Fin n → ℤ, RealGridFeasible val F lo hi y → ∀ i : Fin n, val (y i) ≤ val (r i)) ↔
    (OpFeasible (galoisOp hgc F) lo hi r ∧
      ∀ y : Fin n → ℤ, OpFeasible (galoisOp hgc F) lo hi y → LeVec y r) := by
  have hiff := galois_nary_real_feasible_iff_lattice_feasible hgc hstrict F lo hi
  constructor
  · rintro ⟨hr, hmax⟩
    refine ⟨(hiff r).mp hr, fun y hy i => ?_⟩
    exact hstrict.le_iff_le.mp (hmax y ((hiff y).mpr hy) i)
  · rintro ⟨hr, hmax⟩
    refine ⟨(hiff r).mpr hr, fun y hy i => ?_⟩
    exact hstrict.le_iff_le.mpr (hmax y ((hiff y).mp hy) i)

/-- Every exact real fixed point landing on the discrete grid (`∀ i, val (r i) = F (val ∘ r) i`)
is automatically an exact discrete lattice fixed point (`galoisOp hgc F r = r`). -/
theorem galois_exact_real_fixed_is_lattice_fixed {n : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (hstrict : StrictMono val)
    (F : (Fin n → ℝ) → (Fin n → ℝ)) {r : Fin n → ℤ}
    (hfix : ∀ i : Fin n, val (r i) = F (val ∘ r) i) :
    galoisOp hgc F r = r := by
  funext i
  unfold galoisOp
  rw [← hfix i, galois_floor_val_eq hgc hstrict (r i)]

/-- Synchronous downward box relaxation step for an `n`-ary lattice operator `T`:
`stepSync T r i := min (r i) (T r i)`. -/
def stepSync {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) (r : Fin n → ℤ) (i : Fin n) : ℤ :=
  min (r i) (T r i)

theorem stepSync_le {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) (r : Fin n → ℤ) :
    LeVec (stepSync T r) r :=
  fun i => min_le_left (r i) (T r i)

theorem stepSync_monotone {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T)
    {a b : Fin n → ℤ} (hab : LeVec a b) :
    LeVec (stepSync T a) (stepSync T b) :=
  fun i => min_le_min (hab i) (hT hab i)

theorem stepSync_eq_self_iff {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) (r : Fin n → ℤ) :
    stepSync T r = r ↔ (∀ i : Fin n, r i ≤ T r i) := by
  constructor
  · intro h i
    have hi := congrFun h i
    unfold stepSync at hi
    exact min_eq_left_iff.mp hi
  · intro h
    funext i
    exact min_eq_left (h i)

theorem subsolution_le_stepSync {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T)
    {x r : Fin n → ℤ} (hx : ∀ i : Fin n, x i ≤ T x i) (hle : LeVec x r) :
    LeVec x (stepSync T r) :=
  fun i => le_min (hle i) (le_trans (hx i) (hT hle i))

theorem iterate_stepSync_le {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) (r : Fin n → ℤ) :
    ∀ k : ℕ, LeVec (((stepSync T)^[k]) r) r
  | 0 => fun _ => le_rfl
  | k + 1 => by
      rw [Function.iterate_succ_apply']
      exact fun i => le_trans (stepSync_le T _ i) (iterate_stepSync_le T r k i)

theorem iterate_stepSync_anti {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) (r : Fin n → ℤ)
    {m k : ℕ} (hmk : m ≤ k) :
    LeVec (((stepSync T)^[k]) r) (((stepSync T)^[m]) r) := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hmk
  rw [Nat.add_comm, Function.iterate_add_apply]
  exact iterate_stepSync_le T _ d

theorem iterate_stepSync_fixed {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) (r : Fin n → ℤ) (k : ℕ)
    (hfix : stepSync T (((stepSync T)^[k]) r) = ((stepSync T)^[k]) r) :
    ∀ d : ℕ, ((stepSync T)^[k + d]) r = ((stepSync T)^[k]) r
  | 0 => rfl
  | d + 1 => by
      rw [← Nat.add_assoc, Function.iterate_succ_apply', iterate_stepSync_fixed T r k hfix d, hfix]

theorem opFeasible_le_iterate {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T)
    (lo hi x : Fin n → ℤ) (hx : OpFeasible T lo hi x) :
    ∀ k : ℕ, LeVec x (((stepSync T)^[k]) hi)
  | 0 => hx.2.1
  | k + 1 => by
      rw [Function.iterate_succ_apply']
      exact subsolution_le_stepSync hT hx.2.2 (opFeasible_le_iterate hT lo hi x hx k)

/-- If any finite iterate `r = (stepSync T)^[k] hi` drops strictly below `lo j`, then no
`OpFeasible` solution exists anywhere in `[lo, hi]`. -/
theorem nary_infeasible_of_iterate_below_lo {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T)
    (lo hi : Fin n → ℤ) (k : ℕ) (j : Fin n) (hdrop : ((stepSync T)^[k]) hi j < lo j) :
    ¬ ∃ x : Fin n → ℤ, OpFeasible T lo hi x := by
  rintro ⟨x, hx⟩
  have hle := opFeasible_le_iterate hT lo hi x hx k j
  have hlo := hx.1 j
  linarith

private theorem exists_strict_coord_of_stepSync_ne {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ))
    (r : Fin n → ℤ) (hne : stepSync T r ≠ r) : ∃ j : Fin n, stepSync T r j < r j := by
  by_contra h
  apply hne
  funext i
  exact le_antisymm (stepSync_le T r i) (not_lt.mp (fun hlt => h ⟨i, hlt⟩))

private theorem boxPotential_strict_stepSync_drop {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ))
    (lo hi : Fin n → ℤ) :
    ∀ k : ℕ,
      (∀ m < k, stepSync T (((stepSync T)^[m]) hi) ≠ ((stepSync T)^[m]) hi) →
      LeVec lo (((stepSync T)^[k]) hi) →
      boxPotential lo (((stepSync T)^[k]) hi) + k ≤ boxPotential lo hi
  | 0, _, _ => by simp
  | k + 1, hne, hlo => by
      have hlo_k : LeVec lo (((stepSync T)^[k]) hi) := fun i =>
        le_trans (hlo i) (iterate_stepSync_anti T hi (Nat.le_succ k) i)
      have hih := boxPotential_strict_stepSync_drop T lo hi k
        (fun m hm => hne m (Nat.lt_succ_of_lt hm)) hlo_k
      obtain ⟨j, hj⟩ :=
        exists_strict_coord_of_stepSync_ne T (((stepSync T)^[k]) hi) (hne k (Nat.lt_succ_self k))
      have hlt : boxPotential lo (((stepSync T)^[k + 1]) hi) <
          boxPotential lo (((stepSync T)^[k]) hi) := by
        rw [Function.iterate_succ_apply'] at hlo ⊢
        exact boxPotential_lt_of_strict_step lo _ _ (stepSync_le T _) hlo j hj
      omega

/-- If `(stepSync T)^[boxPotential lo hi + 1] hi ≥ lo`, then `stepSync T` has reached an exact
fixed point within at most `boxPotential lo hi` steps. -/
theorem stepSync_fixed_at_box_horizon {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ))
    (lo hi : Fin n → ℤ) (hlo : LeVec lo (((stepSync T)^[boxPotential lo hi + 1]) hi)) :
    stepSync T (((stepSync T)^[boxPotential lo hi + 1]) hi) =
      ((stepSync T)^[boxPotential lo hi + 1]) hi := by
  have hex : ∃ k < boxPotential lo hi + 1,
      stepSync T (((stepSync T)^[k]) hi) = ((stepSync T)^[k]) hi := by
    by_contra hall
    have hne : ∀ m < boxPotential lo hi + 1,
        stepSync T (((stepSync T)^[m]) hi) ≠ ((stepSync T)^[m]) hi :=
      fun m hm h => hall ⟨m, hm, h⟩
    have hbound := boxPotential_strict_stepSync_drop T lo hi (boxPotential lo hi + 1) hne hlo
    omega
  rcases hex with ⟨k, hk, hfix⟩
  obtain ⟨d, hd⟩ := Nat.exists_eq_add_of_le hk.le
  rw [hd, iterate_stepSync_fixed T hi k hfix d, hfix]

/-- **Complete Finite-Step `n`-ary Box Dichotomy (`nary_box_dichotomy_complete`):**
For any monotone `n`-ary integer lattice operator `T : (Fin n → ℤ) → (Fin n → ℤ)` and any finite
box `[lo, hi]`, let `r* := (stepSync T)^[boxPotential lo hi + 1] hi`. Then either:
1. `INFEASIBLE`: some coordinate drops strictly below `lo j` and no `OpFeasible` solution exists
   anywhere in `[lo, hi]`; or
2. `GREATEST`: `lo ≤ r*`, `stepSync T r* = r*`, and `r*` is the **unique pointwise-greatest**
   `OpFeasible` solution in `[lo, hi]`. -/
theorem nary_box_dichotomy_complete {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T)
    (lo hi : Fin n → ℤ) :
    let r := ((stepSync T)^[boxPotential lo hi + 1]) hi
    ((∃ j : Fin n, r j < lo j) ∧ ¬ ∃ x : Fin n → ℤ, OpFeasible T lo hi x) ∨
      (LeVec lo r ∧ stepSync T r = r ∧ OpFeasible T lo hi r ∧
        ∀ x : Fin n → ℤ, OpFeasible T lo hi x → LeVec x r) := by
  intro r
  by_cases hlo : LeVec lo r
  · right
    have hfix : stepSync T r = r := stepSync_fixed_at_box_horizon T lo hi hlo
    have hfeas : OpFeasible T lo hi r :=
      ⟨hlo, iterate_stepSync_le T hi (boxPotential lo hi + 1), (stepSync_eq_self_iff T r).mp hfix⟩
    refine ⟨hlo, hfix, hfeas, fun x hx => opFeasible_le_iterate hT lo hi x hx (boxPotential lo hi + 1)⟩
  · left
    have hex : ∃ j : Fin n, r j < lo j := by
      by_contra h
      apply hlo
      intro i
      exact not_lt.mp (fun hlt => h ⟨i, hlt⟩)
    rcases hex with ⟨j, hj⟩
    exact ⟨⟨j, hj⟩, nary_infeasible_of_iterate_below_lo hT lo hi (boxPotential lo hi + 1) j hj⟩

/-- **Exact `n`-ary Decision Equivalence:** `[lo, hi]` admits an `OpFeasible` solution iff
`((stepSync T)^[boxPotential lo hi + 1]) hi ≥ lo`. -/
theorem nary_feasible_iff_iterate_ge_lo {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T)
    (lo hi : Fin n → ℤ) :
    (∃ x : Fin n → ℤ, OpFeasible T lo hi x) ↔
      LeVec lo (((stepSync T)^[boxPotential lo hi + 1]) hi) := by
  rcases nary_box_dichotomy_complete hT lo hi with ⟨⟨j, hj⟩, hno⟩ | ⟨hlo, _, hfeas, _⟩
  · constructor
    · intro h; exact (hno h).elim
    · intro hlo; linarith [hlo j]
  · exact ⟨fun _ => hlo, fun _ => ⟨_, hfeas⟩⟩

/-- **Horizon-Iterate Characterization of the Greatest Solution:** If `x` is the greatest
`OpFeasible` solution in `[lo, hi]`, then `((stepSync T)^[boxPotential lo hi + 1]) hi = x`. -/
theorem nary_greatest_eq_horizon_iterate {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T)
    (lo hi x : Fin n → ℤ) (hx : OpFeasible T lo hi x)
    (hmax : ∀ y : Fin n → ℤ, OpFeasible T lo hi y → LeVec y x) :
    ((stepSync T)^[boxPotential lo hi + 1]) hi = x := by
  rcases nary_box_dichotomy_complete hT lo hi with ⟨_, hno⟩ | ⟨_, _, hfeas, hdom⟩
  · exact (hno ⟨x, hx⟩).elim
  · funext i
    exact le_antisymm (hmax _ hfeas i) (hdom x hx i)

/-- Whenever `hi` is pre-fixed (`T hi ≤ hi`), synchronous downward relaxation `stepSync T` agrees
identically with raw Tarski iteration `T^[k] hi`, and every iterate stays pre-fixed. -/
theorem stepSync_iterate_eq_op_iterate_of_preFixed {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)}
    (hT : Monotone T) (hi : Fin n → ℤ) (hpre : ∀ i : Fin n, T hi i ≤ hi i) :
    ∀ k : ℕ, ((stepSync T)^[k]) hi = (T^[k]) hi ∧ ∀ i : Fin n, T ((T^[k]) hi) i ≤ (T^[k]) hi i
  | 0 => ⟨rfl, hpre⟩
  | k + 1 => by
      obtain ⟨heq, hle⟩ := stepSync_iterate_eq_op_iterate_of_preFixed hT hi hpre k
      refine ⟨?_, ?_⟩
      · rw [Function.iterate_succ_apply', Function.iterate_succ_apply', heq]
        funext i
        exact min_eq_right (hle i)
      · rw [Function.iterate_succ_apply']
        exact fun i => hT hle i

/-- **Exact Pre-Fixed Tarski Fixed-Point Box Dichotomy (`nary_prefixed_fixed_point_dichotomy`):**
When the upper box bound is pre-fixed (`∀ i, T hi i ≤ hi i` — automatic in Eisenberg–Noe at the
nominal obligation cap `pBar`), iterating `stepSync T` for `boxPotential lo hi + 1` steps returns
either:
1. `INFEASIBLE`: `r* j < lo j` certifying no `OpFeasible` sub-solution and no fixed point `T x = x`
   exists in `[lo, hi]`; or
2. `GREATEST EXACT FIXED POINT`: `r* ∈ [lo, hi]` satisfies `T r* = r*` and dominates every
   `OpFeasible` solution (hence every fixed point) in `[lo, hi]`. -/
theorem nary_prefixed_fixed_point_dichotomy {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)}
    (hT : Monotone T) (lo hi : Fin n → ℤ) (hpre : ∀ i : Fin n, T hi i ≤ hi i) :
    let r := ((stepSync T)^[boxPotential lo hi + 1]) hi
    ((∃ j : Fin n, r j < lo j) ∧
        (¬ ∃ x : Fin n → ℤ, OpFeasible T lo hi x) ∧
        (¬ ∃ x : Fin n → ℤ, LeVec lo x ∧ LeVec x hi ∧ T x = x)) ∨
      (LeVec lo r ∧ LeVec r hi ∧ T r = r ∧
        ∀ x : Fin n → ℤ, OpFeasible T lo hi x → LeVec x r) := by
  intro r
  rcases nary_box_dichotomy_complete hT lo hi with ⟨hdrop, hno⟩ | ⟨hlo, hfix, hfeas, hdom⟩
  · left
    refine ⟨hdrop, hno, ?_⟩
    rintro ⟨x, hxlo, hxhi, hxfix⟩
    exact hno ⟨x, hxlo, hxhi, fun i => by rw [hxfix]⟩
  · right
    have hpre_r : ∀ i : Fin n, T r i ≤ r i := by
      have ⟨heq, hle⟩ :=
        stepSync_iterate_eq_op_iterate_of_preFixed hT hi hpre (boxPotential lo hi + 1)
      simpa [r, heq] using hle
    have hge_r : ∀ i : Fin n, r i ≤ T r i := (stepSync_eq_self_iff T r).mp hfix
    have hTr : T r = r := funext fun i => le_antisymm (hpre_r i) (hge_r i)
    exact ⟨hlo, hfeas.2.1, hTr, hdom⟩

/-- **End-to-End `n`-ary Zero-Imprecision Real-Grid Box Dichotomy:**
For any `n`-ary monotone real operator `F : (Fin n → ℝ) → (Fin n → ℝ)` and any strictly monotone
Galois discrete grid `(val, floorRank)`, iterating `stepSync (galoisOp hgc F)` from `hi` for
`boxPotential lo hi + 1` steps decides real-grid feasibility in `[val ∘ lo, val ∘ hi]` with zero
abstraction imprecision and returns either the unique pointwise-greatest real-valued grid solution
or a finite drop witness certifying infeasibility. -/
theorem galois_nary_box_dichotomy_complete {n : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (hstrict : StrictMono val)
    {F : (Fin n → ℝ) → (Fin n → ℝ)} (hF : Monotone F) (lo hi : Fin n → ℤ) :
    let T := galoisOp hgc F
    let r := ((stepSync T)^[boxPotential lo hi + 1]) hi
    ((∃ j : Fin n, r j < lo j) ∧ ¬ ∃ x : Fin n → ℤ, RealGridFeasible val F lo hi x) ∨
      (RealGridFeasible val F lo hi r ∧
        ∀ x : Fin n → ℤ, RealGridFeasible val F lo hi x → ∀ i : Fin n, val (x i) ≤ val (r i)) := by
  intro T r
  have hT : Monotone T := galoisOp_monotone hgc hF
  have hiff := galois_nary_real_feasible_iff_lattice_feasible hgc hstrict F lo hi
  rcases nary_box_dichotomy_complete hT lo hi with ⟨hdrop, hno⟩ | ⟨_, _, hfeas, hdom⟩
  · left
    exact ⟨hdrop, fun ⟨x, hx⟩ => hno ⟨x, (hiff x).mp hx⟩⟩
  · right
    exact (galois_nary_greatest_real_iff_greatest_lattice hgc hstrict F lo hi r).mpr ⟨hfeas, hdom⟩

/-- **End-to-End Pre-Fixed `n`-ary Discrete Clearing Fixed-Point Dichotomy:**
Whenever the real operator satisfies `∀ i, F (val ∘ hi) i ≤ val (hi i)`, the deterministic
horizon iterate `r* = (stepSync (galoisOp hgc F))^[boxPotential lo hi + 1] hi` terminates in either:
1. `INFEASIBLE`: `r* j < lo j` certifying no real-grid sub-solution, no discrete clearing fixed
   point `galoisOp hgc F x = x`, and no exact real fixed point on the grid exists in `[lo, hi]`; or
2. `GREATEST DISCRETE CLEARING FIXED POINT`: `r* ∈ [lo, hi]` satisfies `galoisOp hgc F r* = r*`
   and maximizes `val (r* i)` coordinatewise over every real-grid sub-solution and every discrete
   clearing fixed point in `[lo, hi]`. -/
theorem galois_nary_prefixed_clearing_dichotomy {n : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (hstrict : StrictMono val)
    {F : (Fin n → ℝ) → (Fin n → ℝ)} (hF : Monotone F) (lo hi : Fin n → ℤ)
    (hpreReal : ∀ i : Fin n, F (val ∘ hi) i ≤ val (hi i)) :
    let T := galoisOp hgc F
    let r := ((stepSync T)^[boxPotential lo hi + 1]) hi
    ((∃ j : Fin n, r j < lo j) ∧
        (¬ ∃ x : Fin n → ℤ, RealGridFeasible val F lo hi x) ∧
        (¬ ∃ x : Fin n → ℤ, LeVec lo x ∧ LeVec x hi ∧ T x = x) ∧
        (¬ ∃ x : Fin n → ℤ, LeVec lo x ∧ LeVec x hi ∧ ∀ i, val (x i) = F (val ∘ x) i)) ∨
      (LeVec lo r ∧ LeVec r hi ∧ T r = r ∧ RealGridFeasible val F lo hi r ∧
        ∀ x : Fin n → ℤ, RealGridFeasible val F lo hi x → ∀ i : Fin n, val (x i) ≤ val (r i)) := by
  intro T r
  have hT : Monotone T := galoisOp_monotone hgc hF
  have hpreInt : ∀ i : Fin n, T hi i ≤ hi i := fun i => by
    have h1 : floorRank (F (val ∘ hi) i) ≤ floorRank (val (hi i)) := hgc.monotone_u (hpreReal i)
    rwa [galois_floor_val_eq hgc hstrict (hi i)] at h1
  have hiff := galois_nary_real_feasible_iff_lattice_feasible hgc hstrict F lo hi
  rcases nary_prefixed_fixed_point_dichotomy hT lo hi hpreInt with
      ⟨hdrop, hnoOp, hnoFix⟩ | ⟨hlo, hhi, hTr, hdom⟩
  · left
    refine ⟨hdrop, fun ⟨x, hx⟩ => hnoOp ⟨x, (hiff x).mp hx⟩, hnoFix, ?_⟩
    rintro ⟨x, hxlo, hxhi, hxreal⟩
    exact hnoFix ⟨x, hxlo, hxhi, galois_exact_real_fixed_is_lattice_fixed hgc hstrict F hxreal⟩
  · right
    have hOpFeas : OpFeasible T lo hi r := ⟨hlo, hhi, fun i => by rw [hTr]⟩
    have hRealGr :=
      (galois_nary_greatest_real_iff_greatest_lattice hgc hstrict F lo hi r).mpr ⟨hOpFeas, hdom⟩
    exact ⟨hlo, hhi, hTr, hRealGr.1, hRealGr.2⟩

end NaryGaloisLattice

/-! ## Section 2: Eisenberg–Noe Interbank Clearing Networks & Discrete-Cent Grid -/

section EisenbergNoe

/-- An Eisenberg–Noe interbank financial clearing network on `n` institutions:
- `pBar i ≥ 0`: total nominal debt obligation of bank `i`;
- `extCash i ≥ 0`: exogenous operating cash inflow of bank `i`;
- `relLiab j i ≥ 0`: relative liability share `Π_{j,i}` paid by bank `j` to bank `i`. -/
structure EisenbergNoeNetwork (n : ℕ) where
  pBar : Fin n → ℝ
  extCash : Fin n → ℝ
  relLiab : Fin n → Fin n → ℝ
  pBar_nonneg : ∀ i : Fin n, 0 ≤ pBar i
  extCash_nonneg : ∀ i : Fin n, 0 ≤ extCash i
  relLiab_nonneg : ∀ j i : Fin n, 0 ≤ relLiab j i

/-- Classical Eisenberg–Noe clearing operator:
`F_i(p) := min (pBar i) (extCash i + ∑_j relLiab j i * p j)`. -/
noncomputable def eisenbergNoeOp {n : ℕ} (N : EisenbergNoeNetwork n) (p : Fin n → ℝ) (i : Fin n) : ℝ :=
  min (N.pBar i) (N.extCash i + ∑ j : Fin n, N.relLiab j i * p j)

/-- Exact continuous real Eisenberg–Noe clearing vector predicate (`p = F(p)`). -/
def IsRealClearingVector {n : ℕ} (N : EisenbergNoeNetwork n) (p : Fin n → ℝ) : Prop :=
  ∀ i : Fin n, p i = eisenbergNoeOp N p i

/-- The Eisenberg–Noe clearing operator is coordinatewise monotone on `Fin n → ℝ`. -/
theorem eisenbergNoeOp_monotone {n : ℕ} (N : EisenbergNoeNetwork n) :
    Monotone (eisenbergNoeOp N) := by
  intro a b hab i
  unfold eisenbergNoeOp
  refine min_le_min le_rfl (add_le_add_right ?_ (N.extCash i))
  refine Finset.sum_le_sum fun j _ => ?_
  exact mul_le_mul_of_nonneg_left (hab j) (N.relLiab_nonneg j i)

/-- Every coordinate of `eisenbergNoeOp N p` is bounded above by the nominal obligation `N.pBar i`. -/
theorem eisenbergNoeOp_le_pBar {n : ℕ} (N : EisenbergNoeNetwork n) (p : Fin n → ℝ) (i : Fin n) :
    eisenbergNoeOp N p i ≤ N.pBar i :=
  min_le_left _ _

/-- Discrete-cent valuation map `k ↦ k / 100` (1 unit = 1 cent = `$0.01`). -/
noncomputable def centVal (k : ℤ) : ℝ := (k : ℝ) / 100

/-- Discrete-cent floor map `x ↦ ⌊100 * x⌋` (largest whole cent `≤ x`). -/
noncomputable def centFloor (x : ℝ) : ℤ := ⌊(100 : ℝ) * x⌋

/-- `(centVal, centFloor)` forms an exact Galois connection `k / 100 ≤ x ↔ k ≤ ⌊100 * x⌋`. -/
theorem cent_galoisConnection : GaloisConnection centVal centFloor := by
  intro k x
  unfold centVal centFloor
  rw [div_le_iff₀ (by norm_num : (0 : ℝ) < 100), mul_comm x (100 : ℝ)]
  exact Int.le_floor.symm

/-- `centVal` is strictly monotone on `ℤ`. -/
theorem centVal_strictMono : StrictMono centVal := by
  intro a b hab
  unfold centVal
  have hab' : (a : ℝ) < (b : ℝ) := Int.cast_lt.mpr hab
  linarith

/-- **Exact Discrete-Grid Eisenberg–Noe Clearing Range Dichotomy (Arbitrary Box `[lo, hi]`):**
For any `n`-bank Eisenberg–Noe network `N`, any strictly monotone Galois currency grid
`(val, floorRank)`, and any box `[lo, hi]`, iterating `stepSync (galoisOp hgc (eisenbergNoeOp N))`
for `boxPotential lo hi + 1` steps decides discrete clearing sub-solution existence in `[lo, hi]`
with zero abstraction gap. -/
theorem eisenbergNoe_discrete_clearing_dichotomy {n : ℕ} (N : EisenbergNoeNetwork n)
    {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (hstrict : StrictMono val)
    (lo hi : Fin n → ℤ) :
    let T := galoisOp hgc (eisenbergNoeOp N)
    let r := ((stepSync T)^[boxPotential lo hi + 1]) hi
    ((∃ j : Fin n, r j < lo j) ∧
        ¬ ∃ x : Fin n → ℤ, RealGridFeasible val (eisenbergNoeOp N) lo hi x) ∨
      (RealGridFeasible val (eisenbergNoeOp N) lo hi r ∧
        ∀ x : Fin n → ℤ, RealGridFeasible val (eisenbergNoeOp N) lo hi x →
          ∀ i : Fin n, val (x i) ≤ val (r i)) :=
  galois_nary_box_dichotomy_complete hgc hstrict (eisenbergNoeOp_monotone N) lo hi

/-- **Exact Obligation-Capped Discrete-Cent Eisenberg–Noe Fixed-Point Dichotomy:**
Whenever the upper bound `hi` covers nominal obligations (`∀ i, N.pBar i ≤ val (hi i)`), the
obligation cap automatically makes `hi` pre-fixed (`eisenbergNoeOp N (val ∘ hi) ≤ val ∘ hi`), so
iterating `stepSync` for `boxPotential lo hi + 1` steps returns either:
- `INFEASIBLE`: `r* j < lo j` certifying no real-grid sub-solution, no discrete clearing fixed
  point, and no exact grid-valued real clearing vector exists anywhere in `[lo, hi]`; or
- `GREATEST EXACT DISCRETE CLEARING FIXED POINT`: `r* ∈ [lo, hi]` with `T r* = r*` maximizing
  every bank's clearing payment over all discrete clearing vectors in `[lo, hi]`. -/
theorem eisenbergNoe_obligation_cap_clearing_dichotomy {n : ℕ} (N : EisenbergNoeNetwork n)
    {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (hstrict : StrictMono val)
    (lo hi : Fin n → ℤ) (hcap : ∀ i : Fin n, N.pBar i ≤ val (hi i)) :
    let T := galoisOp hgc (eisenbergNoeOp N)
    let r := ((stepSync T)^[boxPotential lo hi + 1]) hi
    ((∃ j : Fin n, r j < lo j) ∧
        (¬ ∃ x : Fin n → ℤ, RealGridFeasible val (eisenbergNoeOp N) lo hi x) ∧
        (¬ ∃ x : Fin n → ℤ, LeVec lo x ∧ LeVec x hi ∧ T x = x) ∧
        (¬ ∃ x : Fin n → ℤ, LeVec lo x ∧ LeVec x hi ∧
          IsRealClearingVector N (val ∘ x))) ∨
      (LeVec lo r ∧ LeVec r hi ∧ T r = r ∧
        RealGridFeasible val (eisenbergNoeOp N) lo hi r ∧
        ∀ x : Fin n → ℤ, RealGridFeasible val (eisenbergNoeOp N) lo hi x →
          ∀ i : Fin n, val (x i) ≤ val (r i)) :=
  galois_nary_prefixed_clearing_dichotomy hgc hstrict (eisenbergNoeOp_monotone N) lo hi
    (fun i => le_trans (eisenbergNoeOp_le_pBar N (val ∘ hi) i) (hcap i))

end EisenbergNoe

/-! ## Section 3: Concrete Witness 1 — Feasible 3-Bank Cyclic Default Cascade -/

section ThreeBankWitness

/-- 3-bank cyclic default network (`0 → 1 → 2 → 0`):
- Nominal obligations: `pBar = ($5.00, $5.00, $5.00)`;
- External cash: `extCash = ($2.10, $0.70, $0.35)`;
- Cyclic interbank liabilities: `relLiab 0 1 = relLiab 1 2 = relLiab 2 0 = 1/2`. -/
noncomputable def threeBankNet : EisenbergNoeNetwork 3 where
  pBar := fun _ => (5 : ℝ)
  extCash := ![((210 : ℝ) / 100), ((70 : ℝ) / 100), ((35 : ℝ) / 100)]
  relLiab := fun j i =>
    if (j = 0 ∧ i = 1) ∨ (j = 1 ∧ i = 2) ∨ (j = 2 ∧ i = 0) then (1 : ℝ) / 2 else 0
  pBar_nonneg := fun _ => by norm_num
  extCash_nonneg := fun i => by fin_cases i <;> norm_num
  relLiab_nonneg := fun j i => by split_ifs <;> norm_num

/-- Exact discrete-cent clearing vector `(280¢, 210¢, 140¢)` = `($2.80, $2.10, $1.40)`. -/
def threeBankClearingCents : Fin 3 → ℤ := ![280, 210, 140]

private theorem threeBank_eval (p : Fin 3 → ℝ) :
    eisenbergNoeOp threeBankNet p 0 = min 5 ((210 : ℝ) / 100 + (1 / 2) * p 2) ∧
    eisenbergNoeOp threeBankNet p 1 = min 5 ((70 : ℝ) / 100 + (1 / 2) * p 0) ∧
    eisenbergNoeOp threeBankNet p 2 = min 5 ((35 : ℝ) / 100 + (1 / 2) * p 1) := by
  refine ⟨?_, ?_, ?_⟩ <;>
    simp [eisenbergNoeOp, threeBankNet]

/-- **Witness 1 (Feasible 3-Bank Cyclic Discrete-Cent Clearing Cascade):**
On `threeBankNet` with box `lo = (0¢, 0¢, 0¢)`, `hi = (500¢, 500¢, 500¢)`:
1. All three banks strictly default (`centVal (r* i) < $5.00`);
2. `r* = (280¢, 210¢, 140¢)` is both an exact continuous real clearing vector and an exact
   discrete-cent clearing fixed point `T r* = r*`;
3. `r*` is the unique pointwise-greatest discrete-cent clearing vector in `[lo, hi]`;
4. The deterministic box-horizon iterate `((stepSync T)^[boxPotential lo hi + 1]) hi` equals `r*`. -/
theorem threeBank_exact_discrete_clearing_witness :
    let lo : Fin 3 → ℤ := fun _ => 0
    let hi : Fin 3 → ℤ := fun _ => 500
    let T := galoisOp cent_galoisConnection (eisenbergNoeOp threeBankNet)
    (∀ i : Fin 3, centVal (threeBankClearingCents i) < threeBankNet.pBar i) ∧
    IsRealClearingVector threeBankNet (centVal ∘ threeBankClearingCents) ∧
    T threeBankClearingCents = threeBankClearingCents ∧
    RealGridFeasible centVal (eisenbergNoeOp threeBankNet) lo hi threeBankClearingCents ∧
    (∀ y : Fin 3 → ℤ, RealGridFeasible centVal (eisenbergNoeOp threeBankNet) lo hi y →
      LeVec y threeBankClearingCents) ∧
    ((stepSync T)^[boxPotential lo hi + 1]) hi = threeBankClearingCents := by
  intro lo hi T
  have hreal : IsRealClearingVector threeBankNet (centVal ∘ threeBankClearingCents) := by
    intro i
    obtain ⟨h0, h1, h2⟩ := threeBank_eval (centVal ∘ threeBankClearingCents)
    fin_cases i
    · change centVal (threeBankClearingCents 0) =
        eisenbergNoeOp threeBankNet (centVal ∘ threeBankClearingCents) 0
      rw [h0]; simp [threeBankClearingCents, centVal]; norm_num
    · change centVal (threeBankClearingCents 1) =
        eisenbergNoeOp threeBankNet (centVal ∘ threeBankClearingCents) 1
      rw [h1]; simp [threeBankClearingCents, centVal]; norm_num
    · change centVal (threeBankClearingCents 2) =
        eisenbergNoeOp threeBankNet (centVal ∘ threeBankClearingCents) 2
      rw [h2]; simp [threeBankClearingCents, centVal]; norm_num
  have hTfix : T threeBankClearingCents = threeBankClearingCents :=
    galois_exact_real_fixed_is_lattice_fixed cent_galoisConnection centVal_strictMono
      (eisenbergNoeOp threeBankNet) hreal
  have hdef : ∀ i : Fin 3, centVal (threeBankClearingCents i) < threeBankNet.pBar i := by
    intro i
    fin_cases i <;> simp [threeBankClearingCents, threeBankNet, centVal] <;> norm_num
  have hfeas : RealGridFeasible centVal (eisenbergNoeOp threeBankNet) lo hi threeBankClearingCents := by
    refine ⟨fun i => ?_, fun i => ?_, fun i => le_of_eq (hreal i)⟩
    · fin_cases i <;> simp [lo, threeBankClearingCents, centVal] <;> norm_num
    · fin_cases i <;> simp [hi, threeBankClearingCents, centVal] <;> norm_num
  have hdom : ∀ y : Fin 3 → ℤ,
      RealGridFeasible centVal (eisenbergNoeOp threeBankNet) lo hi y →
      LeVec y threeBankClearingCents := by
    intro y hy
    obtain ⟨h0, h1, h2⟩ := threeBank_eval (centVal ∘ y)
    have hy0 : centVal (y 0) ≤ (210 : ℝ) / 100 + (1 / 2) * centVal (y 2) :=
      le_trans (hy.2.2 0) (by rw [h0]; exact min_le_right _ _)
    have hy1 : centVal (y 1) ≤ (70 : ℝ) / 100 + (1 / 2) * centVal (y 0) :=
      le_trans (hy.2.2 1) (by rw [h1]; exact min_le_right _ _)
    have hy2 : centVal (y 2) ≤ (35 : ℝ) / 100 + (1 / 2) * centVal (y 1) :=
      le_trans (hy.2.2 2) (by rw [h2]; exact min_le_right _ _)
    have hb2 : centVal (y 2) ≤ (140 : ℝ) / 100 := by linarith
    have hb0 : centVal (y 0) ≤ (280 : ℝ) / 100 := by linarith
    have hb1 : centVal (y 1) ≤ (210 : ℝ) / 100 := by linarith
    intro i
    fin_cases i
    · exact centVal_strictMono.le_iff_le.mp (by simpa [threeBankClearingCents, centVal] using hb0)
    · exact centVal_strictMono.le_iff_le.mp (by simpa [threeBankClearingCents, centVal] using hb1)
    · exact centVal_strictMono.le_iff_le.mp (by simpa [threeBankClearingCents, centVal] using hb2)
  have hOpFeas : OpFeasible T lo hi threeBankClearingCents :=
    (galois_nary_real_feasible_iff_lattice_feasible cent_galoisConnection centVal_strictMono
      (eisenbergNoeOp threeBankNet) lo hi threeBankClearingCents).mp hfeas
  have hOpMax : ∀ y : Fin 3 → ℤ, OpFeasible T lo hi y → LeVec y threeBankClearingCents :=
    fun y hy => hdom y ((galois_nary_real_feasible_iff_lattice_feasible cent_galoisConnection
      centVal_strictMono (eisenbergNoeOp threeBankNet) lo hi y).mpr hy)
  have hiter : ((stepSync T)^[boxPotential lo hi + 1]) hi = threeBankClearingCents :=
    nary_greatest_eq_horizon_iterate
      (galoisOp_monotone cent_galoisConnection (eisenbergNoeOp_monotone threeBankNet))
      lo hi threeBankClearingCents hOpFeas hOpMax
  exact ⟨hdef, hreal, hTfix, hfeas, hdom, hiter⟩

end ThreeBankWitness

/-! ## Section 4: Concrete Witness 2 — Continuous-vs-Discrete Rounding Contagion Separation -/

section TwoBankRoundingSeparation

/-- 2-bank symmetric high-leverage interbank loop:
- Nominal obligations: `pBar = ($1.00, $1.00)`;
- External cash: `extCash = ($0.01, $0.00)`;
- Mutual liability shares: `relLiab 0 1 = relLiab 1 0 = 9/10`.
Its exact continuous clearing vector is `p* = (1/19, 9/190) ≈ (5.263¢, 4.737¢)` (total `10¢`), yet
discrete 1-cent rounding triggers a contagion cascade collapsing clearing to `(1¢, 0¢)`. -/
noncomputable def twoBankRoundingNet : EisenbergNoeNetwork 2 where
  pBar := fun _ => (1 : ℝ)
  extCash := ![((1 : ℝ) / 100), 0]
  relLiab := fun j i => if j = i then 0 else (9 : ℝ) / 10
  pBar_nonneg := fun _ => by norm_num
  extCash_nonneg := fun i => by fin_cases i <;> norm_num
  relLiab_nonneg := fun j i => by split_ifs <;> norm_num

/-- Exact continuous Eisenberg–Noe clearing vector `p* = (1/19, 9/190)`. -/
noncomputable def twoBankRealClearing : Fin 2 → ℝ := ![(1 : ℝ) / 19, (9 : ℝ) / 190]

/-- Collapsed discrete-cent greatest clearing vector `(1¢, 0¢)`. -/
def twoBankCollapsedCents : Fin 2 → ℤ := ![1, 0]

private theorem twoBank_eval (p : Fin 2 → ℝ) :
    eisenbergNoeOp twoBankRoundingNet p 0 = min 1 ((1 : ℝ) / 100 + (9 / 10) * p 1) ∧
    eisenbergNoeOp twoBankRoundingNet p 1 = min 1 ((9 / 10) * p 0) := by
  refine ⟨?_, ?_⟩ <;>
    simp [eisenbergNoeOp, twoBankRoundingNet, Fin.sum_univ_two]

/-- Every discrete-cent sub-solution of `twoBankRoundingNet` collapses via rounding contagion
to `r 0 ≤ 1 ∧ r 1 ≤ 0`. -/
private theorem twoBank_discrete_cascade_bound (r : Fin 2 → ℤ)
    (hr : ∀ i : Fin 2, centVal (r i) ≤ eisenbergNoeOp twoBankRoundingNet (centVal ∘ r) i) :
    r 0 ≤ 1 ∧ r 1 ≤ 0 := by
  obtain ⟨h0, h1⟩ := twoBank_eval (centVal ∘ r)
  have hle0 : (r 0 : ℝ) / 100 ≤ 1 / 100 + (9 / 10) * ((r 1 : ℝ) / 100) := by
    have h : centVal (r 0) ≤ min 1 ((1 : ℝ) / 100 + (9 / 10) * centVal (r 1)) := by
      simpa [h0] using hr 0
    simpa [centVal] using (le_min_iff.mp h).2
  have hle1 : (r 1 : ℝ) / 100 ≤ (9 / 10) * ((r 0 : ℝ) / 100) := by
    have h : centVal (r 1) ≤ min 1 ((9 / 10) * centVal (r 0)) := by
      simpa [h1] using hr 1
    simpa [centVal] using (le_min_iff.mp h).2
  have hi0 : 10 * r 0 ≤ 10 + 9 * r 1 := by
    have : ((10 * r 0 : ℤ) : ℝ) ≤ ((10 + 9 * r 1 : ℤ) : ℝ) := by push_cast; linarith
    exact Int.cast_le.mp this
  have hi1 : 10 * r 1 ≤ 9 * r 0 := by
    have : ((10 * r 1 : ℤ) : ℝ) ≤ ((9 * r 0 : ℤ) : ℝ) := by push_cast; linarith
    exact Int.cast_le.mp this
  have h0_5 : r 0 ≤ 5 := by omega
  have h1_4 : r 1 ≤ 4 := by omega
  have h0_4 : r 0 ≤ 4 := by omega
  have h1_3 : r 1 ≤ 3 := by omega
  have h0_3 : r 0 ≤ 3 := by omega
  have h1_2 : r 1 ≤ 2 := by omega
  have h0_2 : r 0 ≤ 2 := by omega
  have h1_1 : r 1 ≤ 1 := by omega
  have h0_1 : r 0 ≤ 1 := by omega
  have h1_0 : r 1 ≤ 0 := by omega
  exact ⟨h0_1, h1_0⟩

private theorem centFloor_eq_of_bounds {x : ℝ} {k : ℤ}
    (hlo : (k : ℝ) ≤ 100 * x) (hhi : 100 * x < (k : ℝ) + 1) :
    centFloor x = k := by
  unfold centFloor
  exact Int.floor_eq_iff.mpr ⟨hlo, hhi⟩

/-- **Witness 2 (Sharp Continuous-vs-Discrete Separation & `10×` Rounding Contagion Collapse):**
On `twoBankRoundingNet`:
1. `p* = (1/19, 9/190)` is an exact real Eisenberg–Noe clearing vector lying strictly inside
   the tight discrete-cent bracket `[centVal ∘ lo, centVal ∘ hiTight]` where `lo = (5¢, 4¢)` and
   `hiTight = (6¢, 5¢)`;
2. Zero discrete-cent clearing vectors exist anywhere in `[(5¢, 4¢), (100¢, 100¢)]` (nor in
   `[(5¢, 4¢), (6¢, 5¢)]`), certified in 3 steps of `stepSync` from `hiTight = (6¢, 5¢)` dropping
   bank 0 strictly below `5¢`;
3. On the full obligation box `[(0¢, 0¢), (100¢, 100¢)]`, the unique greatest discrete-cent
   clearing fixed point collapses to `(1¢, 0¢)`, losing 90% of continuous interbank clearing volume. -/
theorem twoBank_continuous_vs_discrete_separation_witness :
    let lo : Fin 2 → ℤ := ![5, 4]
    let hiTight : Fin 2 → ℤ := ![6, 5]
    let hiFull : Fin 2 → ℤ := ![100, 100]
    let loZero : Fin 2 → ℤ := ![0, 0]
    let T := galoisOp cent_galoisConnection (eisenbergNoeOp twoBankRoundingNet)
    IsRealClearingVector twoBankRoundingNet twoBankRealClearing ∧
    (∀ i : Fin 2, centVal (lo i) < twoBankRealClearing i ∧
      twoBankRealClearing i < centVal (hiTight i)) ∧
    (¬ ∃ x : Fin 2 → ℤ, RealGridFeasible centVal (eisenbergNoeOp twoBankRoundingNet) lo hiFull x) ∧
    (¬ ∃ x : Fin 2 → ℤ, RealGridFeasible centVal (eisenbergNoeOp twoBankRoundingNet) lo hiTight x) ∧
    ((stepSync T)^[3]) hiTight 0 < lo 0 ∧
    T twoBankCollapsedCents = twoBankCollapsedCents ∧
    ((stepSync T)^[boxPotential loZero hiFull + 1]) hiFull = twoBankCollapsedCents ∧
    (∑ i : Fin 2, twoBankRealClearing i) = 10 * (∑ i : Fin 2, centVal (twoBankCollapsedCents i)) := by
  intro lo hiTight hiFull loZero T
  have hreal : IsRealClearingVector twoBankRoundingNet twoBankRealClearing := by
    intro i
    obtain ⟨h0, h1⟩ := twoBank_eval twoBankRealClearing
    fin_cases i
    · change twoBankRealClearing 0 = eisenbergNoeOp twoBankRoundingNet twoBankRealClearing 0
      rw [h0]; simp [twoBankRealClearing]; norm_num
    · change twoBankRealClearing 1 = eisenbergNoeOp twoBankRoundingNet twoBankRealClearing 1
      rw [h1]; simp [twoBankRealClearing]; norm_num
  have hstrict_in : ∀ i : Fin 2,
      centVal (lo i) < twoBankRealClearing i ∧ twoBankRealClearing i < centVal (hiTight i) := by
    intro i
    fin_cases i <;> simp [lo, hiTight, twoBankRealClearing, centVal] <;> constructor <;> norm_num
  have hnoFull : ¬ ∃ x : Fin 2 → ℤ,
      RealGridFeasible centVal (eisenbergNoeOp twoBankRoundingNet) lo hiFull x := by
    rintro ⟨x, hxlo, _, hxsat⟩
    have hx0 : x 0 ≤ 1 := (twoBank_discrete_cascade_bound x hxsat).1
    have hlo0 : (5 : ℤ) ≤ x 0 := centVal_strictMono.le_iff_le.mp (hxlo 0)
    omega
  have hnoTight : ¬ ∃ x : Fin 2 → ℤ,
      RealGridFeasible centVal (eisenbergNoeOp twoBankRoundingNet) lo hiTight x := by
    rintro ⟨x, hxlo, _, hxsat⟩
    have hx0 : x 0 ≤ 1 := (twoBank_discrete_cascade_bound x hxsat).1
    have hlo0 : (5 : ℤ) ≤ x 0 := centVal_strictMono.le_iff_le.mp (hxlo 0)
    omega
  have hstep1 : stepSync T hiTight = ![5, 5] := by
    funext i
    obtain ⟨h0, h1⟩ := twoBank_eval (centVal ∘ hiTight)
    fin_cases i
    · change min (hiTight 0) (centFloor (eisenbergNoeOp twoBankRoundingNet (centVal ∘ hiTight) 0)) = 5
      rw [h0]; dsimp only [Function.comp_apply]
      have hf : centFloor (min 1 ((1 : ℝ) / 100 + 9 / 10 * centVal (hiTight 1))) = 5 :=
        centFloor_eq_of_bounds (k := 5) (by simp [hiTight, centVal]; norm_num)
          (by simp [hiTight, centVal]; norm_num)
      rw [hf]; simp [hiTight]
    · change min (hiTight 1) (centFloor (eisenbergNoeOp twoBankRoundingNet (centVal ∘ hiTight) 1)) = 5
      rw [h1]; dsimp only [Function.comp_apply]
      have hf : centFloor (min 1 (9 / 10 * centVal (hiTight 0))) = 5 :=
        centFloor_eq_of_bounds (k := 5) (by simp [hiTight, centVal]; norm_num)
          (by simp [hiTight, centVal]; norm_num)
      rw [hf]; simp [hiTight]
  have hstep2 : stepSync T ![5, 5] = ![5, 4] := by
    funext i
    obtain ⟨h0, h1⟩ := twoBank_eval (centVal ∘ (![5, 5] : Fin 2 → ℤ))
    fin_cases i
    · change min ((![5, 5] : Fin 2 → ℤ) 0)
          (centFloor (eisenbergNoeOp twoBankRoundingNet (centVal ∘ (![5, 5] : Fin 2 → ℤ)) 0)) = 5
      rw [h0]; dsimp only [Function.comp_apply]
      have hf : centFloor (min 1 ((1 : ℝ) / 100 + 9 / 10 * centVal ((![5, 5] : Fin 2 → ℤ) 1))) = 5 :=
        centFloor_eq_of_bounds (k := 5) (by simp [centVal]; norm_num) (by simp [centVal]; norm_num)
      rw [hf]; norm_num
    · change min ((![5, 5] : Fin 2 → ℤ) 1)
          (centFloor (eisenbergNoeOp twoBankRoundingNet (centVal ∘ (![5, 5] : Fin 2 → ℤ)) 1)) = 4
      rw [h1]; dsimp only [Function.comp_apply]
      have hf : centFloor (min 1 (9 / 10 * centVal ((![5, 5] : Fin 2 → ℤ) 0))) = 4 :=
        centFloor_eq_of_bounds (k := 4) (by simp [centVal]; norm_num) (by simp [centVal]; norm_num)
      rw [hf]; norm_num
  have hstep3_0 : stepSync T ![5, 4] 0 = 4 := by
    obtain ⟨h0, _⟩ := twoBank_eval (centVal ∘ (![5, 4] : Fin 2 → ℤ))
    change min ((![5, 4] : Fin 2 → ℤ) 0)
        (centFloor (eisenbergNoeOp twoBankRoundingNet (centVal ∘ (![5, 4] : Fin 2 → ℤ)) 0)) = 4
    rw [h0]; dsimp only [Function.comp_apply]
    have hf : centFloor (min 1 ((1 : ℝ) / 100 + 9 / 10 * centVal ((![5, 4] : Fin 2 → ℤ) 1))) = 4 :=
      centFloor_eq_of_bounds (k := 4) (by simp [centVal]; norm_num) (by simp [centVal]; norm_num)
    rw [hf]; norm_num
  have hdrop3 : ((stepSync T)^[3]) hiTight 0 < lo 0 := by
    have h3 : ((stepSync T)^[3]) hiTight = stepSync T ![5, 4] := by
      simp [Function.iterate_succ_apply, hstep1, hstep2]
    rw [h3, hstep3_0]
    simp [lo]
  have hTcol : T twoBankCollapsedCents = twoBankCollapsedCents := by
    funext i
    obtain ⟨h0, h1⟩ := twoBank_eval (centVal ∘ twoBankCollapsedCents)
    fin_cases i
    · change centFloor (eisenbergNoeOp twoBankRoundingNet (centVal ∘ twoBankCollapsedCents) 0) = 1
      rw [h0]; dsimp only [Function.comp_apply]
      exact centFloor_eq_of_bounds (k := 1) (by simp [twoBankCollapsedCents, centVal]; norm_num)
        (by simp [twoBankCollapsedCents, centVal]; norm_num)
    · change centFloor (eisenbergNoeOp twoBankRoundingNet (centVal ∘ twoBankCollapsedCents) 1) = 0
      rw [h1]; dsimp only [Function.comp_apply]
      exact centFloor_eq_of_bounds (k := 0) (by simp [twoBankCollapsedCents, centVal])
        (by simp [twoBankCollapsedCents, centVal]; norm_num)
  have hColFeas : OpFeasible T loZero hiFull twoBankCollapsedCents := by
    refine ⟨fun i => ?_, fun i => ?_, fun i => by rw [hTcol]⟩
    · fin_cases i <;> simp [loZero, twoBankCollapsedCents]
    · fin_cases i <;> simp [hiFull, twoBankCollapsedCents]
  have hColMax : ∀ y : Fin 2 → ℤ, OpFeasible T loZero hiFull y → LeVec y twoBankCollapsedCents := by
    intro y hy
    have hRealY := (galois_nary_real_feasible_iff_lattice_feasible cent_galoisConnection
      centVal_strictMono (eisenbergNoeOp twoBankRoundingNet) loZero hiFull y).mpr hy
    obtain ⟨hy0, hy1⟩ := twoBank_discrete_cascade_bound y hRealY.2.2
    intro i
    fin_cases i
    · simpa [twoBankCollapsedCents] using hy0
    · simpa [twoBankCollapsedCents] using hy1
  have hColIter : ((stepSync T)^[boxPotential loZero hiFull + 1]) hiFull = twoBankCollapsedCents :=
    nary_greatest_eq_horizon_iterate
      (galoisOp_monotone cent_galoisConnection (eisenbergNoeOp_monotone twoBankRoundingNet))
      loZero hiFull twoBankCollapsedCents hColFeas hColMax
  have hvol : (∑ i : Fin 2, twoBankRealClearing i) =
      10 * (∑ i : Fin 2, centVal (twoBankCollapsedCents i)) := by
    simp [Fin.sum_univ_two, twoBankRealClearing, twoBankCollapsedCents, centVal]
    norm_num
  exact ⟨hreal, hstrict_in, hnoFull, hnoTight, hdrop3, hTcol, hColIter, hvol⟩

end TwoBankRoundingSeparation

end StandaloneProofs.CrossFieldBridges.DiscreteEisenbergNoeLatticeClearingNetworks
