import Mathlib

/-!
# Institutional Cellular-Sheaf Belief Gluing, Governance Algebra & Finite Exchangeability / Marginal Repair

## Provenance
**`Mechanization of Known Theorem`** + **`Conditional Reduction / Cross-Domain Bridge`**

## Prior Art & Attribution
- **Kenneth J. Arrow (1951)**, *Social Choice and Individual Values*, Wiley — axiomatic
  social-choice impossibility / aggregation barriers.
- **Nikolai N. Vorob'ev (1962)**, *"Consistent families of measures and their extensions"*,
  *Theory of Probability and Its Applications* 7(2), pp. 147–163 — marginal compatibility and
  local-to-global extension obstructions.
- **Persi Diaconis and David Freedman (1980)**, *"Finite exchangeable sequences"*, *The Annals of
  Probability* 8(4), pp. 745–764 — characterization of finite exchangeable binary sequences via
  occupancy distributions (finite de Finetti theorem).
- **Jakob Hansen and Robert Ghrist (2019)**, *"Toward a Spectral Theory of Cellular Sheaves"*, and
  **(2021)**, *"Opinion dynamics on discourse sheaves"*, *SIAM Journal on Applied Mathematics*
  81(5), pp. 2033–2060 — discourse-sheaf belief gluing, sheaf cohomology `H¹` disagreement
  obstructions, and sheaf-Laplacian consensus/resolvent dynamics.

## Scope & Non-Claims
The sheaf-epistemics theorems analyze finite-dimensional linear cellular sheaves and static
quadratic viability objectives; the 5-signal governance scalarization impossibility applies
specifically to rules with order-convex (interval) verdict fibers on `ℝ` satisfying
quorum/dissent/silence/vacancy soundness axioms (not arbitrary nonlinear or multi-dimensional
voting rules). Finite exchangeability and marginal repair apply to exact finite probability tables
over finite alphabets and do not formalize infinite-sequence de Finetti measure theory.

## Main Results
1. **Institutional Cellular-Sheaf Belief Gluing, `k`-KPI Blindness & Channel Suppression:**
   - `federation_global_belief_iff_H1_zero`: 4-way equivalence between global institutional belief,
     vanishing `H¹(G; F)`, zero Hodge harmonic floor, and zero-limit forced Chebyshev sheaf
     diffusion.
   - `federation_ring_local_consistent_global_obstructed`: every `n`-node ring (`n ≥ 3`) with
     nonzero cycle sum `R` is locally satisfiable on every channel yet globally obstructed with
     sharp `L²` floor `R² / n` and `L∞` floor `|R| / n`.
   - `k_scalar_summaries_blind_to_H1` and `low_rank_reform_preserves_scalar_blindness`: any
     `k < dim H¹(G; F)` linear scalar KPIs are blind to arbitrarily large harmonic contradictions,
     persisting under any restriction edit of rank `r` with `k + r < dim H¹(G; F)`.
   - `channel_suppression_creates_false_consensus`, `observedSheaf_H1_suppression_sandwich`,
     `min_suppression_dim_to_mask_H1`, `multi_cycle_suppression_amplification`, and
     `shared_blind_spot_invariance`.
2. **Local-vs-Global Viability Conflict & Sheaf Resolvent Optimality:**
   - `sheaf_federation_viability_resolvent_opt`: `x_F* = (α I + β L_F)⁻¹ (α x*)` uniquely
     maximizes global sheaf viability `Φ_F`, with exact eigenmode gap vanishing iff `x* ∈ H⁰(G; F)`.
   - `sheaf_local_max_strictly_degrades_federation` and `dominant_local_strategy_degrades_federation`:
     purely local maximization strictly degrades global sheaf viability while naive scalar averaging
     hides the degradation (universal `n ≥ 2` witness).
3. **5-Signal 4-Way Governance Algebra & Scalarization Impossibility:**
   - `canonicalGovernanceRule_sound`: constructive soundness of the typed 4-way governance rule.
   - `governance_four_way_non_collapsible`: every state-compression map factoring a sound rule for
     `2 ≤ q ≤ |V| - 1` must be injective on all 5 signals (`assent`, `dissent`, `abstention`,
     `unheardSilence`, `vacancy`).
   - `governance_no_convex_fiber_weighted_scalarization`,
     `governance_no_convex_fiber_additive_scalarization`, and
     `suppression_caught_by_typed_silence_missed_by_collapse`.
4. **Finite Binary Exchangeability Extension (Finite de Finetti):**
   - `factorial_moment_polygon`, `binary_pair_extension`, `pair_extension_facets`, and
     `four_cliques_pass_five_fails` (explicit witness where 3- and 4-cliques pass and 5-cliques
     fail).
5. **Sharp Total-Variation Repair of Overlapping Marginals & Group Difference Laws:**
   - `exact_repair_split` and `repair_budget_iff` for two overlapping tables on `S × A` and
     `S × B`.
   - `pair_repair_iff_difference`, `failure_budget_iff_weights`, `offset_repair_iff_weighted`,
     `cyclic_gradient_iff`, and `cycle_repair_budget`.
-/

namespace StandaloneProofs.CrossFieldBridges.InstitutionalSheafBeliefGluingAndGovernanceAlgebra

set_option autoImplicit false

open scoped BigOperators
open Finset Filter

/-! ## Section 1: Directed Graphs, Cycle `H¹`, Cellular Sheaf Hodge Theory & Spectral Diffusion -/

section GraphAndCycleCore

/-- A directed multigraph with vertex type `V`, edge type `E`, and incidence maps `src`, `tgt`. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

variable {V E : Type*}

/-- Discrete 0-to-1 coboundary (graph gradient): `(d₀ φ)(e) = φ(tgt e) - φ(src e)`. -/
def d0 (G : DirGraph V E) (φ : V → ℝ) (e : E) : ℝ :=
  φ (G.tgt e) - φ (G.src e)

/-- A 1-cochain `ω : E → ℝ` is exact if it is the coboundary of some 0-cochain `φ : V → ℝ`. -/
def IsExact (G : DirGraph V E) (ω : E → ℝ) : Prop :=
  ∃ φ : V → ℝ, ω = d0 G φ

/-- Start vertex of an oriented step `(e, dir)`. -/
def stepStart (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.src s.1 else G.tgt s.1

/-- End vertex of an oriented step `(e, dir)`. -/
def stepEnd (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.tgt s.1 else G.src s.1

/-- Signed evaluation of a 1-cochain `ω` on an oriented step. -/
def stepEval (ω : E → ℝ) (s : E × Bool) : ℝ :=
  if s.2 then ω s.1 else -ω s.1

theorem stepEval_d0 (G : DirGraph V E) (φ : V → ℝ) (s : E × Bool) :
    stepEval (d0 G φ) s = φ (stepEnd G s) - φ (stepStart G s) := by
  cases h : s.2 <;> simp [stepEval, stepStart, stepEnd, d0, h]

theorem stepEval_sub (ω η : E → ℝ) (s : E × Bool) :
    stepEval (ω - η) s = stepEval ω s - stepEval η s := by
  cases h : s.2
  · simp [stepEval, h]; ring
  · simp [stepEval, h]

/-- `IsWalk G u v w` holds when the oriented steps `w` form a continuous walk from `u` to `v`. -/
def IsWalk (G : DirGraph V E) : V → V → List (E × Bool) → Prop
  | u, v, [] => u = v
  | u, v, s :: ws => stepStart G s = u ∧ IsWalk G (stepEnd G s) v ws

/-- Line integral / circulation `∮_w ω` of a 1-cochain `ω` along a walk `w`. -/
def walkSum (ω : E → ℝ) : List (E × Bool) → ℝ
  | [] => 0
  | s :: ws => stepEval ω s + walkSum ω ws

theorem isWalk_singleton_fwd (G : DirGraph V E) (e : E) :
    IsWalk G (G.src e) (G.tgt e) [(e, true)] :=
  ⟨rfl, rfl⟩

theorem isWalk_append (G : DirGraph V E) {u v x : V} {w₁ w₂ : List (E × Bool)}
    (h₁ : IsWalk G u v w₁) (h₂ : IsWalk G v x w₂) :
    IsWalk G u x (w₁ ++ w₂) := by
  induction w₁ generalizing u with
  | nil => cases h₁; exact h₂
  | cons s ws ih => exact ⟨h₁.1, ih h₁.2⟩

theorem walkSum_append (ω : E → ℝ) (w₁ w₂ : List (E × Bool)) :
    walkSum ω (w₁ ++ w₂) = walkSum ω w₁ + walkSum ω w₂ := by
  induction w₁ with
  | nil => simp [walkSum]
  | cons s ws ih => simp [walkSum, ih, add_assoc]

theorem walkSum_sub (ω η : E → ℝ) (w : List (E × Bool)) :
    walkSum (ω - η) w = walkSum ω w - walkSum η w := by
  induction w with
  | nil => simp [walkSum]
  | cons s ws ih => simp only [walkSum, stepEval_sub, ih]; ring

theorem walkSum_d0 (G : DirGraph V E) (φ : V → ℝ) {u v : V} {w : List (E × Bool)}
    (hw : IsWalk G u v w) :
    walkSum (d0 G φ) w = φ v - φ u := by
  induction w generalizing u with
  | nil => cases hw; simp [walkSum]
  | cons s ws ih =>
    rcases hw with ⟨hs, hws⟩
    rw [walkSum, stepEval_d0, hs, ih hws]; ring

theorem d0_cycleSum_zero (G : DirGraph V E) (φ : V → ℝ) {u : V} {γ : List (E × Bool)}
    (hγ : IsWalk G u u γ) :
    walkSum (d0 G φ) γ = 0 := by
  rw [walkSum_d0 G φ hγ, sub_self]

theorem abs_walkSum_le_length_mul_bound (η : E → ℝ) (γ : List (E × Bool)) (M : ℝ)
    (hM : ∀ s ∈ γ, |η s.1| ≤ M) :
    |walkSum η γ| ≤ (γ.length : ℝ) * M := by
  induction γ with
  | nil => simp [walkSum]
  | cons s ws ih =>
    have hs : |stepEval η s| ≤ M := by
      have h1 := hM s List.mem_cons_self
      cases hb : s.2 <;> simp [stepEval, hb, h1]
    have hws : |walkSum η ws| ≤ (ws.length : ℝ) * M :=
      ih (fun t ht => hM t (List.mem_cons_of_mem s ht))
    have htri : |stepEval η s + walkSum η ws| ≤ |stepEval η s| + |walkSum η ws| :=
      abs_add_le _ _
    simp only [walkSum, List.length_cons, Nat.cast_add, Nat.cast_one]
    linarith

theorem abs_walkSum_lt_length_mul_bound (η : E → ℝ) (γ : List (E × Bool))
    (hne : γ ≠ []) (M : ℝ) (hM : ∀ s ∈ γ, |η s.1| < M) :
    |walkSum η γ| < (γ.length : ℝ) * M := by
  cases γ with
  | nil => exact absurd rfl hne
  | cons s ws =>
    have hs : |stepEval η s| < M := by
      have h1 := hM s List.mem_cons_self
      cases hb : s.2 <;> simp [stepEval, hb, h1]
    have hws : |walkSum η ws| ≤ (ws.length : ℝ) * M :=
      abs_walkSum_le_length_mul_bound η ws M (fun t ht => (hM t (List.mem_cons_of_mem s ht)).le)
    have htri : |stepEval η s + walkSum η ws| ≤ |stepEval η s| + |walkSum η ws| :=
      abs_add_le _ _
    simp only [walkSum, List.length_cons, Nat.cast_add, Nat.cast_one]
    linarith

/-- Sharp `L∞` worst-edge impossibility bound on any nonempty closed oriented walk `γ`. -/
theorem cycle_residue_linf_lower (G : DirGraph V E) (ω : E → ℝ) (φ : V → ℝ)
    {u : V} {γ : List (E × Bool)} (hγ : IsWalk G u u γ) (hne : γ ≠ []) :
    ∃ s ∈ γ, |walkSum ω γ| / (γ.length : ℝ) ≤ |ω s.1 - d0 G φ s.1| := by
  by_contra hnone
  push Not at hnone
  have hlen_pos : (0 : ℝ) < (γ.length : ℝ) :=
    Nat.cast_pos.mpr (List.length_pos_of_ne_nil hne)
  have hlt := abs_walkSum_lt_length_mul_bound (ω - d0 G φ) γ hne
    (|walkSum ω γ| / (γ.length : ℝ)) (fun s hs => hnone s hs)
  have hres : walkSum (ω - d0 G φ) γ = walkSum ω γ := by
    rw [walkSum_sub, d0_cycleSum_zero G φ hγ, sub_zero]
  rw [hres, mul_div_cancel₀ _ (ne_of_gt hlen_pos)] at hlt
  exact lt_irrefl _ hlt

/-- Cyclic successor `i ↦ (i + 1) mod n` on `Fin n` (`0 < n`). -/
def cycNext {n : ℕ} (hn : 0 < n) (i : Fin n) : Fin n :=
  ⟨(i.val + 1) % n, Nat.mod_lt _ hn⟩

/-- Directed `n`-cycle graph `C_n`. -/
def cycleGraph (n : ℕ) (hn : 0 < n) : DirGraph (Fin n) (Fin n) where
  src := id
  tgt := cycNext hn

/-- Directed prefix walk `0 → 1 → ... → k` of length `k ≤ n` on `cycleGraph n hn`. -/
def cyclePathTo (n : ℕ) (hn : 0 < n) : ∀ k : ℕ, k ≤ n → List (Fin n × Bool)
  | 0, _ => []
  | k + 1, hk => cyclePathTo n hn k (Nat.le_of_succ_le hk) ++ [(⟨k, by omega⟩, true)]

/-- Canonical closed oriented cycle walk `0 → 1 → ... → n - 1 → 0` on `cycleGraph n hn`. -/
def cycleWalk (n : ℕ) (hn : 0 < n) : List (Fin n × Bool) :=
  cyclePathTo n hn n le_rfl

theorem cyclePathTo_isWalk {n : ℕ} (hn : 0 < n) :
    ∀ (k : ℕ) (hk : k ≤ n),
      IsWalk (cycleGraph n hn) ⟨0, hn⟩ ⟨k % n, Nat.mod_lt _ hn⟩ (cyclePathTo n hn k hk) := by
  intro k
  induction k with
  | zero => intro _; exact Fin.ext (by simp)
  | succ k ih =>
    intro hk; unfold cyclePathTo
    have hlt : k < n := by omega
    have hmod : (⟨k % n, Nat.mod_lt _ hn⟩ : Fin n) = ⟨k, hlt⟩ := Fin.ext (Nat.mod_eq_of_lt hlt)
    have hprev : IsWalk (cycleGraph n hn) ⟨0, hn⟩ ⟨k, hlt⟩
        (cyclePathTo n hn k (Nat.le_of_succ_le hk)) := by
      simpa only [hmod] using ih (Nat.le_of_succ_le hk)
    exact isWalk_append (cycleGraph n hn) hprev (isWalk_singleton_fwd (cycleGraph n hn) ⟨k, hlt⟩)

theorem cyclePathTo_walkSum {n : ℕ} (hn : 0 < n) (ω : Fin n → ℝ) :
    ∀ (k : ℕ) (hk : k ≤ n),
      walkSum ω (cyclePathTo n hn k hk) = ∑ j : Fin k, ω ⟨j.val, by omega⟩ := by
  intro k
  induction k with
  | zero => intro _; simp [cyclePathTo, walkSum]
  | succ k ih =>
    intro hk; unfold cyclePathTo
    rw [walkSum_append, ih (Nat.le_of_succ_le hk), Fin.sum_univ_castSucc]
    simp [walkSum, stepEval]

theorem cycleWalk_isWalk {n : ℕ} (hn : 0 < n) :
    IsWalk (cycleGraph n hn) ⟨0, hn⟩ ⟨0, hn⟩ (cycleWalk n hn) := by
  have hmod : (⟨n % n, Nat.mod_lt _ hn⟩ : Fin n) = ⟨0, hn⟩ := Fin.ext (Nat.mod_self n)
  simpa only [cycleWalk, hmod] using cyclePathTo_isWalk hn n le_rfl

theorem cycleWalk_walkSum {n : ℕ} (hn : 0 < n) (ω : Fin n → ℝ) :
    walkSum ω (cycleWalk n hn) = ∑ e : Fin n, ω e := by
  simpa [cycleWalk] using cyclePathTo_walkSum hn ω n le_rfl

theorem cycle_d0_sum_zero {n : ℕ} (hn : 0 < n) (φ : Fin n → ℝ) :
    ∑ e : Fin n, d0 (cycleGraph n hn) φ e = 0 := by
  rw [← cycleWalk_walkSum hn]
  exact d0_cycleSum_zero (cycleGraph n hn) φ (cycleWalk_isWalk hn)

theorem cycle_h1_exact_iff_sum_zero {n : ℕ} (hn : 0 < n) (ω : Fin n → ℝ) :
    IsExact (cycleGraph n hn) ω ↔ ∑ e : Fin n, ω e = 0 := by
  constructor
  · rintro ⟨φ, rfl⟩; exact cycle_d0_sum_zero hn φ
  · intro hsum0
    let φ : Fin n → ℝ := fun v => ∑ j : Fin v.val, ω ⟨j.val, by omega⟩
    have hsum_cast : ∀ (m₁ m₂ : ℕ) (hm : m₁ = m₂) (hm₁ : m₁ ≤ n) (hm₂ : m₂ ≤ n),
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

end GraphAndCycleCore

section CellularSheafCore

variable {E₀ E₁ : Type*}

theorem finrank_range_add_le
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (A B : E₀ →ₗ[ℝ] E₁) :
    Module.finrank ℝ (LinearMap.range (A + B)) ≤
      Module.finrank ℝ (LinearMap.range A) + Module.finrank ℝ (LinearMap.range B) := by
  have hsub : LinearMap.range (A + B) ≤ LinearMap.range A ⊔ LinearMap.range B := by
    rintro y ⟨x, rfl⟩
    exact Submodule.add_mem_sup ⟨x, rfl⟩ ⟨x, rfl⟩
  have h1 : Module.finrank ℝ (LinearMap.range (A + B)) ≤
      Module.finrank ℝ (↥(LinearMap.range A ⊔ LinearMap.range B)) :=
    Submodule.finrank_mono hsub
  have h2 := Submodule.finrank_sup_add_finrank_inf_eq (LinearMap.range A) (LinearMap.range B)
  omega

theorem range_neg_eq [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁]
    (Δ : E₀ →ₗ[ℝ] E₁) :
    LinearMap.range (-Δ) = LinearMap.range Δ := by
  ext y
  constructor
  · rintro ⟨x, rfl⟩; exact ⟨-x, by simp⟩
  · rintro ⟨x, rfl⟩; exact ⟨-x, by simp⟩

theorem linear_rank_change_le
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (A B : E₀ →ₗ[ℝ] E₁) :
    |(Module.finrank ℝ (LinearMap.range B) : ℤ) - (Module.finrank ℝ (LinearMap.range A) : ℤ)| ≤
      (Module.finrank ℝ (LinearMap.range (B - A)) : ℤ) := by
  have h1 : Module.finrank ℝ (LinearMap.range B) ≤
      Module.finrank ℝ (LinearMap.range A) + Module.finrank ℝ (LinearMap.range (B - A)) := by
    have heq : B = A + (B - A) := (add_sub_cancel A B).symm
    conv_lhs => rw [heq]
    exact finrank_range_add_le A (B - A)
  have h2 : Module.finrank ℝ (LinearMap.range A) ≤
      Module.finrank ℝ (LinearMap.range B) + Module.finrank ℝ (LinearMap.range (B - A)) := by
    have heq : A = B + (-(B - A)) := by abel
    have hle := finrank_range_add_le B (-(B - A))
    rw [← heq, range_neg_eq] at hle
    exact hle
  rw [abs_le]; omega

theorem linear_cokernel_rank_change_le
    [AddCommGroup E₀] [Module ℝ E₀]
    [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (δ δ' : E₀ →ₗ[ℝ] E₁) :
    |(Module.finrank ℝ (E₁ ⧸ LinearMap.range δ') : ℤ) -
        (Module.finrank ℝ (E₁ ⧸ LinearMap.range δ) : ℤ)| ≤
      (Module.finrank ℝ (LinearMap.range (δ' - δ)) : ℤ) := by
  have hq := Submodule.finrank_quotient_add_finrank (LinearMap.range δ)
  have hq' := Submodule.finrank_quotient_add_finrank (LinearMap.range δ')
  have hrc := linear_rank_change_le δ δ'
  have hdiff : (Module.finrank ℝ (E₁ ⧸ LinearMap.range δ') : ℤ) -
      (Module.finrank ℝ (E₁ ⧸ LinearMap.range δ) : ℤ) =
      -((Module.finrank ℝ (LinearMap.range δ') : ℤ) -
        (Module.finrank ℝ (LinearMap.range δ) : ℤ)) := by omega
  rw [hdiff, abs_neg]; exact hrc

/-- A finite-dimensional real linear-restriction cellular sheaf on a directed graph `G`. -/
structure CellularSheaf {V E : Type*} (G : DirGraph V E) where
  vDim : V → ℕ
  eDim : E → ℕ
  resSrc : ∀ e : E, (Fin (vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (eDim e) → ℝ)
  resTgt : ∀ e : E, (Fin (vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (eDim e) → ℝ)

/-- Total vertex-stalk 0-cochain Hilbert space `C⁰(G; F) = ⨁_v ℝ^{vDim v}`. -/
abbrev C0 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) :=
  EuclideanSpace ℝ (Σ v : V, Fin (F.vDim v))

/-- Total edge-stalk 1-cochain Hilbert space `C¹(G; F) = ⨁_e ℝ^{eDim e}`. -/
abbrev C1 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) :=
  EuclideanSpace ℝ (Σ e : E, Fin (F.eDim e))

/-- Extract the local vertex stalk vector of a 0-cochain `φ` at vertex `v`. -/
def stalkAt {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) (φ : C0 F) (v : V) :
    Fin (F.vDim v) → ℝ :=
  fun i => φ ⟨v, i⟩

/-- Sheaf coboundary operator `δ₀ : C⁰(G; F) →ₗ[ℝ] C¹(G; F)`. -/
noncomputable def δ0 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) :
    C0 F →ₗ[ℝ] C1 F where
  toFun φ :=
    (EuclideanSpace.equiv (Σ e : E, Fin (F.eDim e)) ℝ).symm (fun p =>
      F.resTgt p.1 (stalkAt F φ (G.tgt p.1)) p.2 -
        F.resSrc p.1 (stalkAt F φ (G.src p.1)) p.2)
  map_add' φ ψ := by
    ext ⟨e, i⟩
    have hadd_t : stalkAt F (φ + ψ) (G.tgt e) = stalkAt F φ (G.tgt e) + stalkAt F ψ (G.tgt e) := rfl
    have hadd_s : stalkAt F (φ + ψ) (G.src e) = stalkAt F φ (G.src e) + stalkAt F ψ (G.src e) := rfl
    change F.resTgt e (stalkAt F (φ + ψ) (G.tgt e)) i -
        F.resSrc e (stalkAt F (φ + ψ) (G.src e)) i =
      (F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i) +
      (F.resTgt e (stalkAt F ψ (G.tgt e)) i - F.resSrc e (stalkAt F ψ (G.src e)) i)
    rw [hadd_t, hadd_s, map_add, map_add]
    simp only [Pi.add_apply]; ring
  map_smul' c φ := by
    ext ⟨e, i⟩
    have hsmul_t : stalkAt F (c • φ) (G.tgt e) = c • stalkAt F φ (G.tgt e) := rfl
    have hsmul_s : stalkAt F (c • φ) (G.src e) = c • stalkAt F φ (G.src e) := rfl
    change F.resTgt e (stalkAt F (c • φ) (G.tgt e)) i -
        F.resSrc e (stalkAt F (c • φ) (G.src e)) i =
      c * (F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i)
    rw [hsmul_t, hsmul_s, map_smul, map_smul]
    simp only [Pi.smul_apply, smul_eq_mul]; ring

/-- Global sections `H⁰(G; F) = ker δ₀`. -/
noncomputable def H0 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) :
    Submodule ℝ (C0 F) :=
  LinearMap.ker (δ0 F)

/-- First cohomology / gluing obstruction space `H¹(G; F) = C¹(G; F) ⧸ im δ₀`. -/
abbrev H1 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) :=
  C1 F ⧸ LinearMap.range (δ0 F)

/-- Cellular sheaf with edited restriction maps preserving stalk dimensions. -/
noncomputable abbrev editedSheaf {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ)) :
    CellularSheaf G where
  vDim := F.vDim
  eDim := F.eDim
  resSrc := resSrc'
  resTgt := resTgt'

end CellularSheafCore

section SheafHodgeAndSpectral

variable {V E : Type*} [Fintype V] [Fintype E] {G : DirGraph V E}

/-- Adjoint codifferential `δ₀ᵀ : C¹(G; F) →ₗ[ℝ] C⁰(G; F)`. -/
noncomputable def δ0Adjoint (F : CellularSheaf G) : C1 F →ₗ[ℝ] C0 F :=
  LinearMap.adjoint (δ0 F)

/-- Sheaf Laplacian `L_F = δ₀ᵀ ∘ δ₀ : C⁰(G; F) →ₗ[ℝ] C⁰(G; F)`. -/
noncomputable def sheafLaplacian (F : CellularSheaf G) : C0 F →ₗ[ℝ] C0 F :=
  (δ0Adjoint F).comp (δ0 F)

/-- Harmonic 1-cochains `Harmonic1 F = ker δ₀ᵀ`. -/
noncomputable def Harmonic1 (F : CellularSheaf G) : Submodule ℝ (C1 F) :=
  LinearMap.ker (δ0Adjoint F)

theorem harmonic1_eq_range_ortho (F : CellularSheaf G) :
    Harmonic1 F = (LinearMap.range (δ0 F))ᗮ := by
  ext ω
  rw [Harmonic1, LinearMap.mem_ker, Submodule.mem_orthogonal]
  constructor
  · intro hker y hy
    rcases hy with ⟨φ, rfl⟩
    rw [← LinearMap.adjoint_inner_right, show LinearMap.adjoint (δ0 F) ω = 0 from hker,
      inner_zero_right]
  · intro hortho
    apply ext_inner_left ℝ
    intro φ
    unfold δ0Adjoint
    rw [inner_zero_right, LinearMap.adjoint_inner_right]
    exact hortho (δ0 F φ) ⟨φ, rfl⟩

theorem inner_sheafLaplacian (F : CellularSheaf G) (φ ψ : C0 F) :
    inner ℝ φ (sheafLaplacian F ψ) = inner ℝ (δ0 F φ) (δ0 F ψ) := by
  change inner ℝ φ (LinearMap.adjoint (δ0 F) (δ0 F ψ)) = inner ℝ (δ0 F φ) (δ0 F ψ)
  exact LinearMap.adjoint_inner_right (δ0 F) φ (δ0 F ψ)

theorem sheafLaplacian_psd (F : CellularSheaf G) (φ : C0 F) :
    inner ℝ φ (sheafLaplacian F φ) = ‖δ0 F φ‖ ^ 2 ∧ 0 ≤ inner ℝ φ (sheafLaplacian F φ) := by
  rw [inner_sheafLaplacian, real_inner_self_eq_norm_sq]
  exact ⟨rfl, sq_nonneg _⟩

theorem ker_sheafLaplacian_eq_H0 (F : CellularSheaf G) :
    LinearMap.ker (sheafLaplacian F) = H0 F := by
  ext φ
  rw [LinearMap.mem_ker, H0, LinearMap.mem_ker]
  constructor
  · intro hL
    have h0 : ‖δ0 F φ‖ ^ 2 = 0 := by
      have hpsd := (sheafLaplacian_psd F φ).1
      rw [hL, inner_zero_right] at hpsd; exact hpsd.symm
    exact norm_eq_zero.mp (sq_eq_zero_iff.mp h0)
  · intro hδ; simp [sheafLaplacian, hδ]

theorem sheaf_hodge_decomposition (F : CellularSheaf G) (ω : C1 F) :
    ∃ (φ : C0 F) (h : C1 F),
      ω = δ0 F φ + h ∧
      h ∈ Harmonic1 F ∧
      inner ℝ (δ0 F φ) h = 0 ∧
      ‖ω‖ ^ 2 = ‖δ0 F φ‖ ^ 2 + ‖h‖ ^ 2 := by
  let K : Submodule ℝ (C1 F) := LinearMap.range (δ0 F)
  have hmem : ω ∈ K ⊔ Kᗮ := by
    rw [K.sup_orthogonal_of_hasOrthogonalProjection]; trivial
  rcases Submodule.mem_sup.mp hmem with ⟨p, hp, h, hh, hadd⟩
  rcases hp with ⟨φ, rfl⟩
  have hharm : h ∈ Harmonic1 F := by rw [harmonic1_eq_range_ortho]; exact hh
  have hortho : inner ℝ (δ0 F φ) h = 0 :=
    (Submodule.mem_orthogonal K h).mp hh (δ0 F φ) ⟨φ, rfl⟩
  refine ⟨φ, h, hadd.symm, hharm, hortho, ?_⟩
  rw [← hadd, norm_add_sq_real, hortho]; ring

theorem sheaf_hodge_min_l2 (F : CellularSheaf G) {ω : C1 F} {φ : C0 F} {h : C1 F}
    (hdecomp : ω = δ0 F φ + h) (hh : h ∈ Harmonic1 F) (ψ : C0 F) :
    ‖ω - δ0 F ψ‖ ^ 2 = ‖h‖ ^ 2 + ‖δ0 F (φ - ψ)‖ ^ 2 ∧
    ‖h‖ ^ 2 ≤ ‖ω - δ0 F ψ‖ ^ 2 ∧
    (‖ω - δ0 F ψ‖ ^ 2 = ‖h‖ ^ 2 ↔ δ0 F ψ = δ0 F φ) := by
  have hrew : ω - δ0 F ψ = δ0 F (φ - ψ) + h := by rw [hdecomp, map_sub]; abel
  have hortho : inner ℝ (δ0 F (φ - ψ)) h = 0 := by
    rw [harmonic1_eq_range_ortho] at hh
    exact (Submodule.mem_orthogonal _ h).mp hh (δ0 F (φ - ψ)) ⟨φ - ψ, rfl⟩
  have hsplit : ‖ω - δ0 F ψ‖ ^ 2 = ‖δ0 F (φ - ψ)‖ ^ 2 + ‖h‖ ^ 2 := by
    rw [hrew, norm_add_sq_real, hortho]; ring
  refine ⟨by linarith, by nlinarith [sq_nonneg ‖δ0 F (φ - ψ)‖], ?_⟩
  constructor
  · intro heq
    have h0 : ‖δ0 F (φ - ψ)‖ = 0 := sq_eq_zero_iff.mp (by linarith)
    have hsub0 : δ0 F φ - δ0 F ψ = 0 := by rw [← map_sub]; exact norm_eq_zero.mp h0
    exact (sub_eq_zero.mp hsub0).symm
  · intro heq
    have hsub0 : δ0 F (φ - ψ) = 0 := by rw [map_sub, heq, sub_self]
    rw [hsplit, hsub0, norm_zero]; ring

noncomputable def harmonic1_equiv_H1 (F : CellularSheaf G) : Harmonic1 F ≃ₗ[ℝ] H1 F := by
  have hcompl : IsCompl (LinearMap.range (δ0 F)) (Harmonic1 F) := by
    rw [harmonic1_eq_range_ortho]
    exact ⟨disjoint_iff.mpr (Submodule.inf_orthogonal_eq_bot _),
      codisjoint_iff.mpr (LinearMap.range (δ0 F)).sup_orthogonal_of_hasOrthogonalProjection⟩
  exact (Submodule.quotientEquivOfIsCompl (LinearMap.range (δ0 F)) (Harmonic1 F) hcompl).symm

theorem finrank_H1_eq_finrank_harmonic1 (F : CellularSheaf G) :
    Module.finrank ℝ (H1 F) = Module.finrank ℝ (Harmonic1 F) :=
  (harmonic1_equiv_H1 F).symm.finrank_eq

omit [Fintype V] in
theorem volk_H1_rank_change_bound (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ)) :
    let F' := editedSheaf F resSrc' resTgt'
    |(Module.finrank ℝ (H1 F') : ℤ) - (Module.finrank ℝ (H1 F) : ℤ)| ≤
      (Module.finrank ℝ (LinearMap.range (δ0 F' - δ0 F)) : ℤ) :=
  linear_cokernel_rank_change_le (δ0 F) (δ0 (editedSheaf F resSrc' resTgt'))

theorem sheafLaplacian_isSymmetric (F : CellularSheaf G) : (sheafLaplacian F).IsSymmetric := by
  intro φ ψ
  rw [real_inner_comm ψ (sheafLaplacian F φ), inner_sheafLaplacian, inner_sheafLaplacian,
    real_inner_comm]

theorem sheafLaplacian_eq_zero_of_mem_H0 (F : CellularSheaf G) {φ : C0 F} (hφ : φ ∈ H0 F) :
    sheafLaplacian F φ = 0 := by
  rw [← ker_sheafLaplacian_eq_H0 F] at hφ; exact LinearMap.mem_ker.mp hφ

theorem sheafLaplacian_mem_H0_ortho (F : CellularSheaf G) (φ : C0 F) :
    sheafLaplacian F φ ∈ (H0 F)ᗮ := by
  rw [Submodule.mem_orthogonal]
  intro ψ hψ
  rw [← sheafLaplacian_isSymmetric F ψ φ, sheafLaplacian_eq_zero_of_mem_H0 F hψ, inner_zero_left]

noncomputable def sheafEigenbasis (F : CellularSheaf G) :
    OrthonormalBasis (Fin (Module.finrank ℝ (C0 F))) ℝ (C0 F) :=
  (sheafLaplacian_isSymmetric F).eigenvectorBasis rfl

noncomputable def sheafEigenvalues (F : CellularSheaf G) :
    Fin (Module.finrank ℝ (C0 F)) → ℝ :=
  (sheafLaplacian_isSymmetric F).eigenvalues rfl

theorem sheafLaplacian_apply_eigenbasis (F : CellularSheaf G)
    (i : Fin (Module.finrank ℝ (C0 F))) :
    sheafLaplacian F (sheafEigenbasis F i) = sheafEigenvalues F i • sheafEigenbasis F i :=
  (sheafLaplacian_isSymmetric F).apply_eigenvectorBasis rfl i

theorem sheafEigenvalues_nonneg (F : CellularSheaf G)
    (i : Fin (Module.finrank ℝ (C0 F))) : 0 ≤ sheafEigenvalues F i := by
  have hnorm : ‖sheafEigenbasis F i‖ = 1 := (sheafEigenbasis F).orthonormal.1 i
  have hinner : inner ℝ (sheafEigenbasis F i) (sheafLaplacian F (sheafEigenbasis F i)) =
      sheafEigenvalues F i := by
    rw [sheafLaplacian_apply_eigenbasis, real_inner_smul_right, real_inner_self_eq_norm_sq, hnorm]
    ring
  rw [← hinner]; exact (sheafLaplacian_psd F (sheafEigenbasis F i)).2

theorem sheafEigenbasis_mem_H0_ortho_of_ne_zero (F : CellularSheaf G)
    {i : Fin (Module.finrank ℝ (C0 F))} (hμ : sheafEigenvalues F i ≠ 0) :
    sheafEigenbasis F i ∈ (H0 F)ᗮ := by
  have heq : sheafEigenbasis F i =
      (sheafEigenvalues F i)⁻¹ • sheafLaplacian F (sheafEigenbasis F i) := by
    rw [sheafLaplacian_apply_eigenbasis, smul_smul, inv_mul_cancel₀ hμ, one_smul]
  rw [heq]; exact Submodule.smul_mem _ _ (sheafLaplacian_mem_H0_ortho F (sheafEigenbasis F i))

theorem sheafLaplacian_repr_eigenbasis (F : CellularSheaf G) (φ : C0 F)
    (i : Fin (Module.finrank ℝ (C0 F))) :
    (sheafEigenbasis F).repr (sheafLaplacian F φ) i =
      sheafEigenvalues F i * (sheafEigenbasis F).repr φ i := by
  rw [OrthonormalBasis.repr_apply_apply, OrthonormalBasis.repr_apply_apply,
    ← sheafLaplacian_isSymmetric F (sheafEigenbasis F i) φ,
    sheafLaplacian_apply_eigenbasis, real_inner_smul_left]

theorem norm_sq_eq_sum_eigenbasis (F : CellularSheaf G) (φ : C0 F) :
    ‖φ‖ ^ 2 = ∑ i : Fin (Module.finrank ℝ (C0 F)), ((sheafEigenbasis F).repr φ i) ^ 2 := by
  rw [← (sheafEigenbasis F).repr.norm_map φ, EuclideanSpace.norm_sq_eq]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Real.norm_eq_abs, sq_abs]

theorem inner_sheafLaplacian_eq_sum_eigenbasis (F : CellularSheaf G) (φ : C0 F) :
    inner ℝ φ (sheafLaplacian F φ) =
      ∑ i : Fin (Module.finrank ℝ (C0 F)),
        sheafEigenvalues F i * ((sheafEigenbasis F).repr φ i) ^ 2 := by
  rw [← (sheafEigenbasis F).repr.inner_map_map φ (sheafLaplacian F φ),
    EuclideanSpace.inner_eq_star_dotProduct]
  simp only [dotProduct, star_trivial]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [sheafLaplacian_repr_eigenbasis]; ring

theorem sheafEigenvalues_bounds_of_spectral_gap (F : CellularSheaf G) {lmin lmax : ℝ}
    (hgap : ∀ φ ∈ (H0 F)ᗮ,
      lmin * ‖φ‖ ^ 2 ≤ inner ℝ φ (sheafLaplacian F φ) ∧
      inner ℝ φ (sheafLaplacian F φ) ≤ lmax * ‖φ‖ ^ 2)
    {i : Fin (Module.finrank ℝ (C0 F))} (hμ : sheafEigenvalues F i ≠ 0) :
    lmin ≤ sheafEigenvalues F i ∧ sheafEigenvalues F i ≤ lmax := by
  have hmem := sheafEigenbasis_mem_H0_ortho_of_ne_zero F hμ
  have hnorm : ‖sheafEigenbasis F i‖ = 1 := (sheafEigenbasis F).orthonormal.1 i
  have hinner : inner ℝ (sheafEigenbasis F i) (sheafLaplacian F (sheafEigenbasis F i)) =
      sheafEigenvalues F i := by
    rw [sheafLaplacian_apply_eigenbasis, real_inner_smul_right, real_inner_self_eq_norm_sq, hnorm]
    ring
  have hb := hgap (sheafEigenbasis F i) hmem
  simp only [hnorm, one_pow, mul_one, hinner] at hb
  exact hb

/-- Orthogonal projection `P_{H⁰} : C⁰(G; F) →ₗ[ℝ] C⁰(G; F)` onto global sections `H⁰(G; F)`. -/
noncomputable def projH0 (F : CellularSheaf G) : C0 F →ₗ[ℝ] C0 F :=
  (H0 F).starProjection.toLinearMap

omit [Fintype E] in
theorem projH0_mem (F : CellularSheaf G) (φ : C0 F) : projH0 F φ ∈ H0 F :=
  (H0 F).starProjection_apply_mem φ

omit [Fintype E] in
theorem sub_projH0_mem_H0_ortho (F : CellularSheaf G) (φ : C0 F) :
    φ - projH0 F φ ∈ (H0 F)ᗮ :=
  (H0 F).sub_starProjection_mem_orthogonal φ

/-- One discrete sheaf-diffusion consensus step `φ ↦ (I - η L_F) φ`. -/
noncomputable def sheafStep (F : CellularSheaf G) (η : ℝ) : C0 F →ₗ[ℝ] C0 F :=
  LinearMap.id - η • sheafLaplacian F

/-- Spectral contraction factor `ρ(η) = max(|1 - η λ₁|, |1 - η λ_max|)`. -/
def chebyshevRate (lmin lmax η : ℝ) : ℝ :=
  max |1 - η * lmin| |1 - η * lmax|

/-- Optimal Chebyshev step size `η* = 2 / (λ₁ + λ_max)`. -/
noncomputable def optimalChebyshevStep (lmin lmax : ℝ) : ℝ :=
  2 / (lmin + lmax)

/-- Optimal Chebyshev contraction rate `(λ_max - λ₁) / (λ_max + λ₁)`. -/
noncomputable def optimalChebyshevRate (lmin lmax : ℝ) : ℝ :=
  (lmax - lmin) / (lmax + lmin)

theorem sheafStep_iter_repr_eigenbasis (F : CellularSheaf G) (η : ℝ) (φ : C0 F) (t : ℕ)
    (i : Fin (Module.finrank ℝ (C0 F))) :
    (sheafEigenbasis F).repr ((sheafStep F η)^[t] φ) i =
      (1 - η * sheafEigenvalues F i) ^ t * (sheafEigenbasis F).repr φ i := by
  induction t with
  | zero => simp
  | succ t ih =>
    rw [Function.iterate_succ_apply']
    change (sheafEigenbasis F).repr
        ((sheafStep F η)^[t] φ - η • sheafLaplacian F ((sheafStep F η)^[t] φ)) i = _
    rw [map_sub, map_smul]
    change (sheafEigenbasis F).repr ((sheafStep F η)^[t] φ) i -
        η * (sheafEigenbasis F).repr (sheafLaplacian F ((sheafStep F η)^[t] φ)) i = _
    rw [sheafLaplacian_repr_eigenbasis, ih]; ring

theorem abs_one_sub_mul_le_chebyshevRate {lmin lmax η μ : ℝ}
    (hη : 0 ≤ η) (hlo : lmin ≤ μ) (hhi : μ ≤ lmax) :
    |1 - η * μ| ≤ chebyshevRate lmin lmax η := by
  unfold chebyshevRate
  have h1 : 1 - η * lmax ≤ 1 - η * μ := by nlinarith
  have h2 : 1 - η * μ ≤ 1 - η * lmin := by nlinarith
  rw [abs_le]
  constructor
  · have hm : -(1 - η * lmax) ≤ |1 - η * lmax| := neg_le_abs _
    have hmax : |1 - η * lmax| ≤ max |1 - η * lmin| |1 - η * lmax| := le_max_right _ _
    linarith
  · have hm : 1 - η * lmin ≤ |1 - η * lmin| := le_abs_self _
    have hmax : |1 - η * lmin| ≤ max |1 - η * lmin| |1 - η * lmax| := le_max_left _ _
    linarith

theorem chebyshevRate_nonneg (lmin lmax η : ℝ) : 0 ≤ chebyshevRate lmin lmax η :=
  le_trans (abs_nonneg _) (le_max_left _ _)

theorem chebyshevRate_lt_one {lmin lmax η : ℝ} (hl1 : 0 < lmin) (hle : lmin ≤ lmax)
    (hη0 : 0 < η) (hηmax : η < 2 / lmax) :
    chebyshevRate lmin lmax η < 1 := by
  have hlmax_pos : 0 < lmax := lt_of_lt_of_le hl1 hle
  have hprod_max : η * lmax < 2 := (lt_div_iff₀ hlmax_pos).mp hηmax
  have hprod_min : η * lmin < 2 := lt_of_le_of_lt (mul_le_mul_of_nonneg_left hle hη0.le) hprod_max
  unfold chebyshevRate
  rw [max_lt_iff, abs_lt, abs_lt]
  constructor <;> constructor <;> nlinarith

theorem sheafStep_dirichlet_energy_step (F : CellularSheaf G) {lmin lmax η : ℝ}
    (hη : 0 ≤ η)
    (hgap : ∀ ψ ∈ (H0 F)ᗮ,
      lmin * ‖ψ‖ ^ 2 ≤ inner ℝ ψ (sheafLaplacian F ψ) ∧
      inner ℝ ψ (sheafLaplacian F ψ) ≤ lmax * ‖ψ‖ ^ 2)
    (φ : C0 F) :
    ‖δ0 F (sheafStep F η φ)‖ ^ 2 ≤ (chebyshevRate lmin lmax η) ^ 2 * ‖δ0 F φ‖ ^ 2 := by
  rw [← (sheafLaplacian_psd F (sheafStep F η φ)).1, ← (sheafLaplacian_psd F φ).1,
    inner_sheafLaplacian_eq_sum_eigenbasis, inner_sheafLaplacian_eq_sum_eigenbasis, Finset.mul_sum]
  refine Finset.sum_le_sum fun i _ => ?_
  have hrep : (sheafEigenbasis F).repr (sheafStep F η φ) i =
      (1 - η * sheafEigenvalues F i) * (sheafEigenbasis F).repr φ i := by
    simpa using sheafStep_iter_repr_eigenbasis F η φ 1 i
  rw [hrep, mul_pow]
  by_cases hμ : sheafEigenvalues F i = 0
  · simp [hμ]
  · have hb := sheafEigenvalues_bounds_of_spectral_gap F hgap hμ
    have habs := abs_one_sub_mul_le_chebyshevRate hη hb.1 hb.2
    have hsq_le : (1 - η * sheafEigenvalues F i) ^ 2 ≤ (chebyshevRate lmin lmax η) ^ 2 := by
      rw [← sq_abs (1 - η * sheafEigenvalues F i)]
      exact pow_le_pow_left₀ (abs_nonneg _) habs 2
    have hμ_nn : 0 ≤ sheafEigenvalues F i := sheafEigenvalues_nonneg F i
    have hprod := mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_right hsq_le (sq_nonneg ((sheafEigenbasis F).repr φ i))) hμ_nn
    linarith

theorem sheafConsensus_dirichlet_energy_decay (F : CellularSheaf G) {lmin lmax η : ℝ}
    (hη : 0 ≤ η)
    (hgap : ∀ ψ ∈ (H0 F)ᗮ,
      lmin * ‖ψ‖ ^ 2 ≤ inner ℝ ψ (sheafLaplacian F ψ) ∧
      inner ℝ ψ (sheafLaplacian F ψ) ≤ lmax * ‖ψ‖ ^ 2)
    (φ : C0 F) (t : ℕ) :
    ‖δ0 F ((sheafStep F η)^[t] φ)‖ ^ 2 ≤ (chebyshevRate lmin lmax η) ^ (2 * t) * ‖δ0 F φ‖ ^ 2 := by
  induction t with
  | zero => simp
  | succ t ih =>
    rw [Function.iterate_succ_apply']
    calc
      ‖δ0 F (sheafStep F η ((sheafStep F η)^[t] φ))‖ ^ 2
        ≤ (chebyshevRate lmin lmax η) ^ 2 * ‖δ0 F ((sheafStep F η)^[t] φ)‖ ^ 2 :=
          sheafStep_dirichlet_energy_step F hη hgap _
      _ ≤ (chebyshevRate lmin lmax η) ^ 2 *
            ((chebyshevRate lmin lmax η) ^ (2 * t) * ‖δ0 F φ‖ ^ 2) :=
          mul_le_mul_of_nonneg_left ih (sq_nonneg _)
      _ = (chebyshevRate lmin lmax η) ^ (2 * (t + 1)) * ‖δ0 F φ‖ ^ 2 := by
          rw [show 2 * (t + 1) = 2 + 2 * t by omega, pow_add]; ring

theorem chebyshevRate_unique_min {lmin lmax : ℝ} (hl1 : 0 < lmin) (hle : lmin ≤ lmax) :
    0 < optimalChebyshevStep lmin lmax ∧
    optimalChebyshevStep lmin lmax < 2 / lmax ∧
    chebyshevRate lmin lmax (optimalChebyshevStep lmin lmax) = optimalChebyshevRate lmin lmax ∧
    (∀ η : ℝ, optimalChebyshevRate lmin lmax ≤ chebyshevRate lmin lmax η) ∧
    (∀ η : ℝ, chebyshevRate lmin lmax η = optimalChebyshevRate lmin lmax ↔
      η = optimalChebyshevStep lmin lmax) := by
  have hlmax_pos : 0 < lmax := lt_of_lt_of_le hl1 hle
  have hsum_pos : 0 < lmin + lmax := by linarith
  have hopt_pos : 0 < optimalChebyshevStep lmin lmax := div_pos (by norm_num) hsum_pos
  have hopt_lt : optimalChebyshevStep lmin lmax < 2 / lmax := by
    unfold optimalChebyshevStep
    exact div_lt_div_of_pos_left (by norm_num) hlmax_pos (by linarith)
  have hatt : chebyshevRate lmin lmax (optimalChebyshevStep lmin lmax) =
      optimalChebyshevRate lmin lmax := by
    unfold chebyshevRate optimalChebyshevStep optimalChebyshevRate
    have h1 : 1 - 2 / (lmin + lmax) * lmin = (lmax - lmin) / (lmax + lmin) := by
      field_simp [ne_of_gt hsum_pos]; ring
    have h2 : 1 - 2 / (lmin + lmax) * lmax = -((lmax - lmin) / (lmax + lmin)) := by
      field_simp [ne_of_gt hsum_pos]; ring
    have hnn : 0 ≤ (lmax - lmin) / (lmax + lmin) := div_nonneg (by linarith) (by linarith)
    rw [h1, h2, abs_neg, abs_of_nonneg hnn, max_self]
  have hlb : ∀ η : ℝ, optimalChebyshevRate lmin lmax ≤ chebyshevRate lmin lmax η := by
    intro η
    unfold optimalChebyshevRate chebyshevRate
    have hcomb : lmax - lmin = lmax * (1 - η * lmin) + lmin * (η * lmax - 1) := by ring
    have h1 : 1 - η * lmin ≤ max |1 - η * lmin| |1 - η * lmax| :=
      le_trans (le_abs_self _) (le_max_left _ _)
    have h2 : η * lmax - 1 ≤ max |1 - η * lmin| |1 - η * lmax| := by
      have : -(1 - η * lmax) ≤ |1 - η * lmax| := neg_le_abs _
      have hm : |1 - η * lmax| ≤ max |1 - η * lmin| |1 - η * lmax| := le_max_right _ _
      linarith
    have hmul : lmax - lmin ≤ (lmax + lmin) * max |1 - η * lmin| |1 - η * lmax| := by nlinarith
    exact (div_le_iff₀ (by linarith : 0 < lmax + lmin)).mpr (by linarith)
  refine ⟨hopt_pos, hopt_lt, hatt, hlb, fun η => ⟨?_, fun h => h ▸ hatt⟩⟩
  intro heq
  unfold optimalChebyshevRate chebyshevRate at heq
  set ρ := (lmax - lmin) / (lmax + lmin)
  have hle1 : 1 - η * lmin ≤ ρ := by
    have : 1 - η * lmin ≤ max |1 - η * lmin| |1 - η * lmax| :=
      le_trans (le_abs_self _) (le_max_left _ _)
    linarith
  have hle2 : η * lmax - 1 ≤ ρ := by
    have : -(1 - η * lmax) ≤ |1 - η * lmax| := neg_le_abs _
    have hm : |1 - η * lmax| ≤ max |1 - η * lmin| |1 - η * lmax| := le_max_right _ _
    linarith
  have hsum_eq : lmax * (1 - η * lmin) + lmin * (η * lmax - 1) = (lmax + lmin) * ρ := by
    dsimp only [ρ]; field_simp [show lmax + lmin ≠ 0 by linarith]; ring
  have h1eq : 1 - η * lmin = ρ := by nlinarith
  have h2eq : η * lmax - 1 = ρ := by nlinarith
  unfold optimalChebyshevStep
  have hlin : η * (lmin + lmax) = 2 := by linarith
  exact eq_div_of_mul_eq (ne_of_gt hsum_pos) hlin

/-- One step of inhomogeneous gradient descent on `E_ω(φ) = (1/2) ‖δ₀ φ - ω‖²`. -/
noncomputable def forcedSheafStep (F : CellularSheaf G) (ω : C1 F) (η : ℝ) (φ : C0 F) : C0 F :=
  φ - η • (sheafLaplacian F φ - δ0Adjoint F ω)

theorem forcedSheafStep_sub_pot (F : CellularSheaf G) {ω : C1 F} {φstar : C0 F} {h : C1 F}
    (hdecomp : ω = δ0 F φstar + h) (hh : h ∈ Harmonic1 F) (η : ℝ) (φ : C0 F) :
    forcedSheafStep F ω η φ - φstar = sheafStep F η (φ - φstar) := by
  have hharm0 : δ0Adjoint F h = 0 := LinearMap.mem_ker.mp hh
  have hadj : δ0Adjoint F ω = sheafLaplacian F φstar := by
    rw [hdecomp, map_add, hharm0, add_zero]; rfl
  unfold forcedSheafStep sheafStep
  rw [hadj]
  simp only [LinearMap.sub_apply, LinearMap.id_apply, LinearMap.smul_apply, map_sub, smul_sub]
  module

theorem forcedSheafFlow_sub_pot (F : CellularSheaf G) {ω : C1 F} {φstar : C0 F} {h : C1 F}
    (hdecomp : ω = δ0 F φstar + h) (hh : h ∈ Harmonic1 F) (η : ℝ) (φ₀ : C0 F) (t : ℕ) :
    (forcedSheafStep F ω η)^[t] φ₀ - φstar = (sheafStep F η)^[t] (φ₀ - φstar) := by
  induction t with
  | zero => rfl
  | succ t ih =>
    rw [Function.iterate_succ_apply', Function.iterate_succ_apply',
      forcedSheafStep_sub_pot F hdecomp hh η _, ih]

theorem forcedSheafFlow_energy_split (F : CellularSheaf G) {ω : C1 F} {φstar : C0 F} {h : C1 F}
    (hdecomp : ω = δ0 F φstar + h) (hh : h ∈ Harmonic1 F) (η : ℝ) (φ₀ : C0 F) (t : ℕ) :
    ‖δ0 F ((forcedSheafStep F ω η)^[t] φ₀) - ω‖ ^ 2 =
      ‖h‖ ^ 2 + ‖δ0 F ((sheafStep F η)^[t] (φ₀ - φstar))‖ ^ 2 := by
  have hsymm : ‖δ0 F ((forcedSheafStep F ω η)^[t] φ₀) - ω‖ =
      ‖ω - δ0 F ((forcedSheafStep F ω η)^[t] φ₀)‖ := norm_sub_rev _ _
  rw [hsymm, (sheaf_hodge_min_l2 F hdecomp hh ((forcedSheafStep F ω η)^[t] φ₀)).1]
  have hneg : φstar - (forcedSheafStep F ω η)^[t] φ₀ =
      -((forcedSheafStep F ω η)^[t] φ₀ - φstar) := by abel
  rw [hneg, map_neg, norm_neg, forcedSheafFlow_sub_pot F hdecomp hh η φ₀ t]

theorem forcedSheafFlow_exp_decay_to_harmonic (F : CellularSheaf G) {lmin lmax η : ℝ}
    (hη : 0 ≤ η)
    (hgap : ∀ ψ ∈ (H0 F)ᗮ,
      lmin * ‖ψ‖ ^ 2 ≤ inner ℝ ψ (sheafLaplacian F ψ) ∧
      inner ℝ ψ (sheafLaplacian F ψ) ≤ lmax * ‖ψ‖ ^ 2)
    {ω : C1 F} {φstar : C0 F} {h : C1 F}
    (hdecomp : ω = δ0 F φstar + h) (hh : h ∈ Harmonic1 F)
    (φ₀ : C0 F) (t : ℕ) :
    ‖h‖ ^ 2 ≤ ‖δ0 F ((forcedSheafStep F ω η)^[t] φ₀) - ω‖ ^ 2 ∧
    ‖δ0 F ((forcedSheafStep F ω η)^[t] φ₀) - ω‖ ^ 2 ≤
      ‖h‖ ^ 2 + (chebyshevRate lmin lmax η) ^ (2 * t) * ‖δ0 F (φ₀ - φstar)‖ ^ 2 := by
  rw [forcedSheafFlow_energy_split F hdecomp hh η φ₀ t]
  constructor
  · linarith [sq_nonneg ‖δ0 F ((sheafStep F η)^[t] (φ₀ - φstar))‖]
  · linarith [sheafConsensus_dirichlet_energy_decay F hη hgap (φ₀ - φstar) t]

theorem forcedSheafFlow_tendsto_harmonic_energy (F : CellularSheaf G) {lmin lmax η : ℝ}
    (hl1 : 0 < lmin) (hle : lmin ≤ lmax) (hη0 : 0 < η) (hηmax : η < 2 / lmax)
    (hgap : ∀ ψ ∈ (H0 F)ᗮ,
      lmin * ‖ψ‖ ^ 2 ≤ inner ℝ ψ (sheafLaplacian F ψ) ∧
      inner ℝ ψ (sheafLaplacian F ψ) ≤ lmax * ‖ψ‖ ^ 2)
    {ω : C1 F} {φstar : C0 F} {h : C1 F}
    (hdecomp : ω = δ0 F φstar + h) (hh : h ∈ Harmonic1 F) (φ₀ : C0 F) :
    Tendsto (fun t => ‖δ0 F ((forcedSheafStep F ω η)^[t] φ₀) - ω‖ ^ 2) atTop (nhds (‖h‖ ^ 2)) := by
  have hlt1 : chebyshevRate lmin lmax η < 1 := chebyshevRate_lt_one hl1 hle hη0 hηmax
  have hnn : 0 ≤ chebyshevRate lmin lmax η := chebyshevRate_nonneg lmin lmax η
  have hsq_lt1 : (chebyshevRate lmin lmax η) ^ 2 < 1 := by nlinarith
  have hpow : Tendsto
      (fun t : ℕ => ‖h‖ ^ 2 + ((chebyshevRate lmin lmax η) ^ 2) ^ t * ‖δ0 F (φ₀ - φstar)‖ ^ 2)
      atTop (nhds (‖h‖ ^ 2 + 0 * ‖δ0 F (φ₀ - φstar)‖ ^ 2)) :=
    tendsto_const_nhds.add ((tendsto_pow_atTop_nhds_zero_of_lt_one (sq_nonneg _) hsq_lt1).mul_const _)
  rw [zero_mul, add_zero] at hpow
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds hpow
    (fun t => (forcedSheafFlow_exp_decay_to_harmonic F hη0.le hgap hdecomp hh φ₀ t).1)
    (fun t => ?_)
  have h2 := (forcedSheafFlow_exp_decay_to_harmonic F hη0.le hgap hdecomp hh φ₀ t).2
  simpa only [pow_mul] using h2

/-- Forced sheaf diffusion drives coboundary disagreement energy to `0` iff `[ω] = 0 ∈ H¹(G; F)`. -/
theorem forcedSheafFlow_converges_to_zero_iff_H1_zero (F : CellularSheaf G) {lmin lmax η : ℝ}
    (hl1 : 0 < lmin) (hle : lmin ≤ lmax) (hη0 : 0 < η) (hηmax : η < 2 / lmax)
    (hgap : ∀ ψ ∈ (H0 F)ᗮ,
      lmin * ‖ψ‖ ^ 2 ≤ inner ℝ ψ (sheafLaplacian F ψ) ∧
      inner ℝ ψ (sheafLaplacian F ψ) ≤ lmax * ‖ψ‖ ^ 2)
    (ω : C1 F) (φ₀ : C0 F) :
    Tendsto (fun t => ‖δ0 F ((forcedSheafStep F ω η)^[t] φ₀) - ω‖ ^ 2) atTop (nhds 0) ↔
      (Submodule.Quotient.mk ω : H1 F) = 0 := by
  rcases sheaf_hodge_decomposition F ω with ⟨φstar, h, hdecomp, hh, _, _⟩
  have htend := forcedSheafFlow_tendsto_harmonic_energy F hl1 hle hη0 hηmax hgap hdecomp hh φ₀
  constructor
  · intro ht0
    have hsq0 : ‖h‖ ^ 2 = 0 := tendsto_nhds_unique htend ht0
    have hh0 : h = 0 := norm_eq_zero.mp (sq_eq_zero_iff.mp hsq0)
    rw [Submodule.Quotient.mk_eq_zero]
    exact ⟨φstar, by rw [hdecomp, hh0, add_zero]⟩
  · intro hmk0
    rw [Submodule.Quotient.mk_eq_zero] at hmk0
    rcases hmk0 with ⟨ψ, hψ⟩
    have hmin := (sheaf_hodge_min_l2 F hdecomp hh ψ).2.1
    rw [hψ, sub_self, norm_zero, zero_pow two_ne_zero] at hmin
    have hsq0 : ‖h‖ ^ 2 = 0 := le_antisymm hmin (sq_nonneg _)
    rwa [hsq0] at htend

end SheafHodgeAndSpectral

/-! ## Section 2: Institutional Sheaf Belief Gluing, `k`-KPI Blindness & Channel Suppression -/

section InstitutionalSheafGluing

variable {V E : Type*} [Fintype V] [Fintype E] {G : DirGraph V E}

/-- A single channel `e` is **locally satisfiable** for observation `ω : C1 F` if there exist
local beliefs `x_s` at `src e` and `x_t` at `tgt e` reproducing `ω` on edge `e`. -/
def ChannelLocallySatisfiable (F : CellularSheaf G) (ω : C1 F) (e : E) : Prop :=
  ∃ (x_s : Fin (F.vDim (G.src e)) → ℝ) (x_t : Fin (F.vDim (G.tgt e)) → ℝ),
    ∀ i : Fin (F.eDim e), F.resTgt e x_t i - F.resSrc e x_s i = ω ⟨e, i⟩

/-- A channel observation `ω : C1 F` admits a **globally coherent institutional belief** (a global
0-cochain realizing `ω`) when `ω` lies in the image of the sheaf coboundary `δ₀`. -/
def HasGlobalInstitutionalBelief (F : CellularSheaf G) (ω : C1 F) : Prop :=
  ∃ φ : C0 F, δ0 F φ = ω

/-- **Exact 4-Way Institutional Belief Gluing Dichotomy:**
Equivalence of global institutional belief existence, vanishing `H¹(G; F)`, zero Hodge harmonic
floor `‖h‖² = 0`, and zero-limit forced Chebyshev sheaf diffusion. -/
theorem federation_global_belief_iff_H1_zero (F : CellularSheaf G)
    {lmin lmax : ℝ} (hl1 : 0 < lmin) (hle : lmin ≤ lmax)
    (hgap : ∀ ψ ∈ (H0 F)ᗮ,
      lmin * ‖ψ‖ ^ 2 ≤ inner ℝ ψ (sheafLaplacian F ψ) ∧
      inner ℝ ψ (sheafLaplacian F ψ) ≤ lmax * ‖ψ‖ ^ 2)
    (ω : C1 F) (φ₀ : C0 F) :
    (HasGlobalInstitutionalBelief F ω ↔ (Submodule.Quotient.mk ω : H1 F) = 0) ∧
    ((Submodule.Quotient.mk ω : H1 F) = 0 ↔
      ∀ (φ : C0 F) (h : C1 F), ω = δ0 F φ + h → h ∈ Harmonic1 F → ‖h‖ ^ 2 = 0) ∧
    ((Submodule.Quotient.mk ω : H1 F) = 0 ↔
      Tendsto (fun t =>
        ‖δ0 F ((forcedSheafStep F ω (optimalChebyshevStep lmin lmax))^[t] φ₀) - ω‖ ^ 2)
        atTop (nhds 0)) := by
  have hcheb := chebyshevRate_unique_min hl1 hle
  refine ⟨by rw [HasGlobalInstitutionalBelief, Submodule.Quotient.mk_eq_zero]; rfl, ⟨?_, ?_⟩,
    (forcedSheafFlow_converges_to_zero_iff_H1_zero F hl1 hle hcheb.1 hcheb.2.1 hgap ω φ₀).symm⟩
  · intro hmk0 φ h hdecomp hh
    rcases (Submodule.Quotient.mk_eq_zero _).mp hmk0 with ⟨ψ, hψ⟩
    have hmin := (sheaf_hodge_min_l2 F hdecomp hh ψ).2.1
    rw [hψ, sub_self, norm_zero, zero_pow two_ne_zero] at hmin
    exact le_antisymm hmin (sq_nonneg _)
  · intro hall
    rcases sheaf_hodge_decomposition F ω with ⟨φ, h, hdecomp, hh, _, _⟩
    have hh0 : h = 0 := norm_eq_zero.mp (sq_eq_zero_iff.mp (hall φ h hdecomp hh))
    exact (Submodule.Quotient.mk_eq_zero _).mpr ⟨φ, by rw [hdecomp, hh0, add_zero]⟩

/-- **Universal `n`-Department Ring: Locally Consistent Yet Globally Obstructed:**
On any `n`-ring (`n ≥ 3`) with nonzero cycle sum `R = ∑ ω e`, every channel is locally satisfiable,
yet global coherence fails with sharp `L²` floor `R² / n` and `L∞` floor `|R| / n`. -/
theorem federation_ring_local_consistent_global_obstructed {n : ℕ} (hn3 : 3 ≤ n)
    (ω : Fin n → ℝ) (hR : ∑ e : Fin n, ω e ≠ 0) :
    let hn : 0 < n := by omega
    let Gc := cycleGraph n hn
    (∀ e : Fin n, ∃ x_s x_t : ℝ, x_t - x_s = ω e) ∧
    ¬ IsExact Gc ω ∧
    (∀ φ : Fin n → ℝ,
      ((∑ e : Fin n, ω e) ^ 2) / (n : ℝ) ≤ ∑ e : Fin n, (ω e - d0 Gc φ e) ^ 2 ∧
      ∃ e : Fin n, |∑ j : Fin n, ω j| / (n : ℝ) ≤ |ω e - d0 Gc φ e|) := by
  intro hn Gc
  have hlen : (cycleWalk n hn).length = n := by
    have hpath : ∀ (k : ℕ) (hk : k ≤ n),
        (cyclePathTo n hn k hk).length = k := by
      intro k
      induction k with
      | zero => intro _; rfl
      | succ k ih =>
        intro hk
        unfold cyclePathTo
        simp [List.length_append, ih (Nat.le_of_succ_le hk)]
    exact hpath n le_rfl
  have hne : cycleWalk n hn ≠ [] := by
    intro hemp; rw [hemp] at hlen; simp at hlen; omega
  refine ⟨fun e => ⟨0, ω e, by ring⟩,
    (cycle_h1_exact_iff_sum_zero hn ω).not.mpr hR,
    fun φ => ⟨cycle_h1_harmonic_energy_floor hn ω φ, ?_⟩⟩
  rcases cycle_residue_linf_lower Gc ω φ (cycleWalk_isWalk hn) hne with ⟨s, _, hbd⟩
  rw [cycleWalk_walkSum hn ω, hlen] at hbd
  exact ⟨s.1, hbd⟩

/-- **`k`-Scalar-KPI Blindness to `H¹` Institutional Contradictions:**
Any `k < dim H¹(G; F)` linear scalar KPIs `A` are blind (`A ω = 0`) to a harmonic contradiction
`ω ∈ Harmonic1 F` with arbitrarily large irreducible `L²` distortion `≥ M`. -/
theorem k_scalar_summaries_blind_to_H1 (F : CellularSheaf G) {k : ℕ}
    (A : C1 F →ₗ[ℝ] (Fin k → ℝ))
    (hdim : k < Module.finrank ℝ (H1 F)) (M : ℝ) :
    ∃ ω : C1 F,
      ω ∈ Harmonic1 F ∧
      A ω = 0 ∧
      (Submodule.Quotient.mk ω : H1 F) ≠ 0 ∧
      ∀ ψ : C0 F, M ≤ ‖ω - δ0 F ψ‖ ^ 2 := by
  let A_res : Harmonic1 F →ₗ[ℝ] (Fin k → ℝ) := A.comp (Harmonic1 F).subtype
  have hrank_ker := LinearMap.finrank_range_add_finrank_ker A_res
  have hrange_le : Module.finrank ℝ (LinearMap.range A_res) ≤ k :=
    (Submodule.finrank_le _).trans (Module.finrank_fin_fun ℝ).le
  have hharm_dim : Module.finrank ℝ (Harmonic1 F) = Module.finrank ℝ (H1 F) :=
    (finrank_H1_eq_finrank_harmonic1 F).symm
  have hker_pos : 0 < Module.finrank ℝ (LinearMap.ker A_res) := by omega
  haveI : Nontrivial (LinearMap.ker A_res) :=
    Module.nontrivial_of_finrank_pos hker_pos
  rcases exists_ne (0 : LinearMap.ker A_res) with ⟨⟨⟨h0, hh0_mem⟩, hh0_ker⟩, hne0⟩
  have hnorm_pos : 0 < ‖h0‖ := norm_pos_iff.mpr fun h0z => hne0 (Subtype.ext (Subtype.ext h0z))
  let c : ℝ := max 1 (|M| + 1) / ‖h0‖
  have hc_pos : 0 < c := div_pos (lt_of_lt_of_le zero_lt_one (le_max_left _ _)) hnorm_pos
  let ω : C1 F := c • h0
  have hω_harm : ω ∈ Harmonic1 F := Submodule.smul_mem _ c hh0_mem
  have hω_norm : ‖ω‖ = max 1 (|M| + 1) := by
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos hc_pos, div_mul_cancel₀ _ hnorm_pos.ne']
  have hω_sq_ge_one : (1 : ℝ) ≤ ‖ω‖ ^ 2 := by
    have : (1 : ℝ) ≤ ‖ω‖ := hω_norm ▸ le_max_left _ _
    nlinarith
  have hω_sq_ge_M : M ≤ ‖ω‖ ^ 2 := by
    have : |M| + 1 ≤ ‖ω‖ := hω_norm ▸ le_max_right _ _
    have := le_abs_self M; have := abs_nonneg M; nlinarith
  have hdecomp : ω = δ0 F 0 + ω := by simp
  refine ⟨ω, hω_harm, by dsimp only [ω]; rw [map_smul, show A h0 = 0 from hh0_ker, smul_zero],
    ?_, fun ψ => hω_sq_ge_M.trans (sheaf_hodge_min_l2 F hdecomp hω_harm ψ).2.1⟩
  intro hmk0
  rcases (Submodule.Quotient.mk_eq_zero _).mp hmk0 with ⟨ψ, hψ⟩
  have hmin := (sheaf_hodge_min_l2 F hdecomp hω_harm ψ).2.1
  rw [hψ, sub_self, norm_zero, zero_pow two_ne_zero] at hmin
  linarith

/-- **Low-Rank Institutional Reform Preserves `k`-KPI Blindness:**
Any restriction-map edit of rank `r` with `k + r < dim H¹(G; F)` preserves `k`-KPI blindness. -/
theorem low_rank_reform_preserves_scalar_blindness (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    {k : ℕ}
    (hkr : k + Module.finrank ℝ (LinearMap.range (δ0 (editedSheaf F resSrc' resTgt') - δ0 F)) <
      Module.finrank ℝ (H1 F))
    (A : C1 (editedSheaf F resSrc' resTgt') →ₗ[ℝ] (Fin k → ℝ)) (M : ℝ) :
    let F' := editedSheaf F resSrc' resTgt'
    ∃ ω : C1 F',
      ω ∈ Harmonic1 F' ∧
      A ω = 0 ∧
      (Submodule.Quotient.mk ω : H1 F') ≠ 0 ∧
      ∀ ψ : C0 F', M ≤ ‖ω - δ0 F' ψ‖ ^ 2 := by
  intro F'
  have hvolk : |(Module.finrank ℝ (H1 F') : ℤ) - (Module.finrank ℝ (H1 F) : ℤ)| ≤
      (Module.finrank ℝ (LinearMap.range (δ0 F' - δ0 F)) : ℤ) :=
    volk_H1_rank_change_bound F resSrc' resTgt'
  have hkr' : k + Module.finrank ℝ (LinearMap.range (δ0 F' - δ0 F)) < Module.finrank ℝ (H1 F) := hkr
  have habs := (abs_le.mp hvolk).1
  exact k_scalar_summaries_blind_to_H1 F' A (by omega) M

/-- **Visibility-Suppression False Consensus & Exact `n×` Distortion Blowup:**
Silencing one channel `e₀` on an `n`-ring (`n ≥ 2`) admits an exact `0`-residual fit on the
surviving `n - 1` channels while concentrating 100% of `R` (`R² = n · (R² / n)`) onto `e₀`. -/
theorem channel_suppression_creates_false_consensus {n : ℕ} (hn2 : 2 ≤ n)
    (ω : Fin n → ℝ) (e₀ : Fin n) :
    let hn : 0 < n := by omega
    let Gc := cycleGraph n hn
    let R : ℝ := ∑ e : Fin n, ω e
    (∃ φ_supp : Fin n → ℝ,
      (∀ e : Fin n, e ≠ e₀ → d0 Gc φ_supp e = ω e) ∧
      ω e₀ - d0 Gc φ_supp e₀ = R ∧
      ∑ e : Fin n, (ω e - d0 Gc φ_supp e) ^ 2 = (n : ℝ) * (R ^ 2 / (n : ℝ))) ∧
    (∀ φ : Fin n → ℝ,
      (∀ e : Fin n, e ≠ e₀ → d0 Gc φ e = ω e) →
      ω e₀ - d0 Gc φ e₀ = R ∧
      ∑ e : Fin n, (ω e - d0 Gc φ e) ^ 2 = R ^ 2) := by
  intro hn Gc R
  have hn_pos : (0 : ℝ) < (n : ℝ) := by exact_mod_cast hn
  have hconverse : ∀ φ : Fin n → ℝ,
      (∀ e : Fin n, e ≠ e₀ → d0 Gc φ e = ω e) →
      ω e₀ - d0 Gc φ e₀ = R ∧ ∑ e : Fin n, (ω e - d0 Gc φ e) ^ 2 = R ^ 2 := by
    intro φ hzero
    have hsum : ∑ e : Fin n, (ω e - d0 Gc φ e) = R := by
      rw [Finset.sum_sub_distrib, cycle_d0_sum_zero hn φ, sub_zero]
    have hval : ω e₀ - d0 Gc φ e₀ = R := by
      rw [← hsum, Finset.sum_eq_single e₀ (fun e _ he => by rw [hzero e he, sub_self])
        (fun h => absurd (Finset.mem_univ e₀) h)]
    exact ⟨hval, by
      rw [Finset.sum_eq_single e₀ (fun e _ he => by rw [hzero e he, sub_self]; ring)
        (fun h => absurd (Finset.mem_univ e₀) h), hval]⟩
  let ω' : Fin n → ℝ := fun e => if e = e₀ then ω e - R else ω e
  have hsum' : ∑ e : Fin n, ω' e = 0 := by
    have hdiff : ∑ e : Fin n, (ω e - ω' e) = R := by
      rw [Finset.sum_eq_single e₀ (fun e _ he => by simp [ω', he])
        (fun h => absurd (Finset.mem_univ e₀) h)]
      simp [ω']
    rw [Finset.sum_sub_distrib] at hdiff; linarith
  rcases (cycle_h1_exact_iff_sum_zero hn ω').mpr hsum' with ⟨φ_supp, hφ⟩
  have hagree : ∀ e : Fin n, e ≠ e₀ → d0 Gc φ_supp e = ω e := fun e he => by
    have h1 := congrFun hφ e; simp only [ω', if_neg he] at h1; exact h1.symm
  have hres := hconverse φ_supp hagree
  exact ⟨⟨φ_supp, hagree, hres.1, by rw [hres.2]; field_simp [hn_pos.ne']⟩, hconverse⟩

/-- Cellular sheaf obtained by silencing (zeroing restriction maps on) a cutset `S : Finset E`. -/
noncomputable abbrev suppressedSheaf [DecidableEq E] (F : CellularSheaf G) (S : Finset E) :
    CellularSheaf G :=
  editedSheaf F
    (fun e => if e ∈ S then 0 else F.resSrc e)
    (fun e => if e ∈ S then 0 else F.resTgt e)

/-- Subgraph retaining only the unsuppressed (observed) channels `e ∉ S`. -/
def observedGraph (G : DirGraph V E) (S : Finset E) : DirGraph V {e : E // e ∉ S} where
  src e := G.src e.1
  tgt e := G.tgt e.1

/-- Cellular sheaf restricted to the surviving (observed) channels `e ∉ S`. -/
abbrev observedSheaf (F : CellularSheaf G) (S : Finset E) :
    CellularSheaf (observedGraph G S) where
  vDim := F.vDim
  eDim e := F.eDim e.1
  resSrc e := F.resSrc e.1
  resTgt e := F.resTgt e.1

/-- Squared `L²` energy of a 1-cochain `z : C1 F` supported on a channel cutset `S : Finset E`. -/
def cutsetEnergy (F : CellularSheaf G) (S : Finset E) (z : C1 F) : ℝ :=
  ∑ e ∈ S, ∑ i : Fin (F.eDim e), (z ⟨e, i⟩) ^ 2

omit [Fintype V] [Fintype E] in
private lemma δ0_suppressedSheaf_apply [DecidableEq E] (F : CellularSheaf G) (S : Finset E)
    (φ : C0 F) (e : E) (i : Fin (F.eDim e)) :
    δ0 (suppressedSheaf F S) φ ⟨e, i⟩ = if e ∈ S then 0 else δ0 F φ ⟨e, i⟩ := by
  change (if e ∈ S then (0 : (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
      else F.resTgt e) (stalkAt F φ (G.tgt e)) i -
    (if e ∈ S then (0 : (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
      else F.resSrc e) (stalkAt F φ (G.src e)) i = _
  split_ifs with he
  · simp
  · rfl

omit [Fintype V] in
/-- **Cutset Suppression Edit-Rank Bound:**
Silencing a channel cutset `S` perturbs `δ₀` by rank at most `∑ e ∈ S, F.eDim e`. -/
theorem suppressedSheaf_edit_rank_le [DecidableEq E] (F : CellularSheaf G) (S : Finset E) :
    Module.finrank ℝ (LinearMap.range (δ0 (suppressedSheaf F S) - δ0 F)) ≤
      ∑ e ∈ S, F.eDim e := by
  let projS : C1 F →ₗ[ℝ] ((Σ e : {e : E // e ∈ S}, Fin (F.eDim e.1)) → ℝ) :=
    { toFun := fun z p => z ⟨p.1.1, p.2⟩, map_add' := fun _ _ => rfl, map_smul' := fun _ _ => rfl }
  let restr := projS.comp (LinearMap.range (δ0 (suppressedSheaf F S) - δ0 F)).subtype
  have hinj : Function.Injective restr := by
    rw [← LinearMap.ker_eq_bot, Submodule.eq_bot_iff]
    rintro ⟨z, ⟨φ, rfl⟩⟩ hz
    apply Subtype.ext; ext ⟨e, i⟩
    by_cases he : e ∈ S
    · exact congrFun hz ⟨⟨e, he⟩, i⟩
    · change δ0 (suppressedSheaf F S) φ ⟨e, i⟩ - δ0 F φ ⟨e, i⟩ = 0
      rw [δ0_suppressedSheaf_apply, if_neg he, sub_self]
  have hle := LinearMap.finrank_le_finrank_of_injective hinj
  have hcard : Module.finrank ℝ ((Σ e : {e : E // e ∈ S}, Fin (F.eDim e.1)) → ℝ) =
      ∑ e ∈ S, F.eDim e := by
    rw [Module.finrank_pi, Fintype.card_sigma]
    simp only [Fintype.card_fin]
    exact Finset.sum_coe_sort S F.eDim
  omega

omit [Fintype V] in
/-- **`H¹` Stability Under Channel-Cutset Suppression:**
Silencing cutset `S` changes `dim H¹` of the full-space sheaf by at most `∑ e ∈ S, F.eDim e`. -/
theorem suppressedSheaf_volk_H1_bound [DecidableEq E] (F : CellularSheaf G) (S : Finset E) :
    |(Module.finrank ℝ (H1 (suppressedSheaf F S)) : ℤ) - (Module.finrank ℝ (H1 F) : ℤ)| ≤
      (∑ e ∈ S, F.eDim e : ℤ) :=
  le_trans (volk_H1_rank_change_bound F _ _) (by exact_mod_cast suppressedSheaf_edit_rank_le F S)

/-- **Multi-Cycle Cutset `H¹` Suppression Sandwich:**
`dim H¹(F) - ∑_{e ∈ S} eDim e ≤ dim H¹(observedSheaf F S) ≤ dim H¹(F)`. -/
theorem observedSheaf_H1_suppression_sandwich [DecidableEq E] (F : CellularSheaf G) (S : Finset E) :
    Module.finrank ℝ (H1 F) ≤ Module.finrank ℝ (H1 (observedSheaf F S)) + ∑ e ∈ S, F.eDim e ∧
    Module.finrank ℝ (H1 (observedSheaf F S)) ≤ Module.finrank ℝ (H1 F) := by
  have hker_eq :
      (LinearMap.ker (δ0 (observedSheaf F S)) : Submodule ℝ (C0 F)) =
        (LinearMap.ker (δ0 (suppressedSheaf F S)) : Submodule ℝ (C0 F)) := by
    ext φ
    change δ0 (observedSheaf F S) φ = 0 ↔ δ0 (suppressedSheaf F S) φ = 0
    constructor
    · intro hobs; ext ⟨e, i⟩
      rw [δ0_suppressedSheaf_apply]
      split_ifs with he
      · rfl
      · exact congrArg (fun z : C1 (observedSheaf F S) => z ⟨⟨e, he⟩, i⟩) hobs
    · intro hsupp; ext ⟨⟨e, he⟩, i⟩
      have h1 := congrArg (fun z : C1 (suppressedSheaf F S) => z ⟨e, i⟩) hsupp
      rw [δ0_suppressedSheaf_apply, if_neg he] at h1
      exact h1
  have hker_le :
      (LinearMap.ker (δ0 F) : Submodule ℝ (C0 F)) ≤
        (LinearMap.ker (δ0 (suppressedSheaf F S)) : Submodule ℝ (C0 F)) := by
    intro φ hφ; change δ0 (suppressedSheaf F S) φ = 0; ext ⟨e, i⟩
    rw [δ0_suppressedSheaf_apply]
    split_ifs with he
    · rfl
    · exact congrArg (fun z : C1 F => z ⟨e, i⟩) hφ
  have h1 : Module.finrank ℝ (LinearMap.range (δ0 (observedSheaf F S))) +
      Module.finrank ℝ (LinearMap.ker (δ0 (observedSheaf F S))) = Module.finrank ℝ (C0 F) :=
    LinearMap.finrank_range_add_finrank_ker (δ0 (observedSheaf F S))
  have h2 : Module.finrank ℝ (LinearMap.range (δ0 (suppressedSheaf F S))) +
      Module.finrank ℝ (LinearMap.ker (δ0 (suppressedSheaf F S))) = Module.finrank ℝ (C0 F) :=
    LinearMap.finrank_range_add_finrank_ker (δ0 (suppressedSheaf F S))
  have h3 : Module.finrank ℝ (LinearMap.range (δ0 F)) +
      Module.finrank ℝ (LinearMap.ker (δ0 F)) = Module.finrank ℝ (C0 F) :=
    LinearMap.finrank_range_add_finrank_ker (δ0 F)
  have hk_eq : Module.finrank ℝ (LinearMap.ker (δ0 (observedSheaf F S))) =
      Module.finrank ℝ (LinearMap.ker (δ0 (suppressedSheaf F S))) :=
    congrArg (fun M : Submodule ℝ (C0 F) => Module.finrank ℝ M) hker_eq
  have hk_le : Module.finrank ℝ (LinearMap.ker (δ0 F)) ≤
      Module.finrank ℝ (LinearMap.ker (δ0 (suppressedSheaf F S))) :=
    Submodule.finrank_mono hker_le
  have hrc : |(Module.finrank ℝ (LinearMap.range (δ0 (suppressedSheaf F S))) : ℤ) -
      (Module.finrank ℝ (LinearMap.range (δ0 F)) : ℤ)| ≤
      (Module.finrank ℝ (LinearMap.range (δ0 (suppressedSheaf F S) - δ0 F)) : ℤ) :=
    linear_rank_change_le (δ0 F) (δ0 (suppressedSheaf F S))
  have hlo := (abs_le.mp hrc).1
  have hed := suppressedSheaf_edit_rank_le F S
  have hdim_split :
      Module.finrank ℝ (C1 (observedSheaf F S)) + ∑ e ∈ S, F.eDim e = Module.finrank ℝ (C1 F) := by
    rw [finrank_euclideanSpace, finrank_euclideanSpace, Fintype.card_sigma, Fintype.card_sigma]
    simp only [Fintype.card_fin]
    have hobs_sum : (∑ e : {e : E // e ∉ S}, F.eDim e.1) =
        ∑ e ∈ Finset.univ.filter (fun e : E => e ∉ S), F.eDim e := by
      rw [← Finset.sum_coe_sort (Finset.univ.filter fun e : E => e ∉ S) F.eDim]
      exact Fintype.sum_equiv
        { toFun := fun x => ⟨x.1, Finset.mem_filter.mpr ⟨Finset.mem_univ _, x.2⟩⟩
          invFun := fun x => ⟨x.1, (Finset.mem_filter.mp x.2).2⟩
          left_inv := fun _ => rfl, right_inv := fun _ => rfl } _ _ (fun _ => rfl)
    change (∑ e : {e : E // e ∉ S}, F.eDim e.1) + ∑ e ∈ S, F.eDim e = ∑ e : E, F.eDim e
    rw [hobs_sum]
    have hpart := Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset E) (· ∈ S) F.eDim
    rw [show Finset.univ.filter (· ∈ S) = S by ext; simp] at hpart
    linarith
  have hqF : Module.finrank ℝ (H1 F) + Module.finrank ℝ (LinearMap.range (δ0 F)) =
      Module.finrank ℝ (C1 F) :=
    Submodule.finrank_quotient_add_finrank (LinearMap.range (δ0 F))
  have hqObs : Module.finrank ℝ (H1 (observedSheaf F S)) +
      Module.finrank ℝ (LinearMap.range (δ0 (observedSheaf F S))) =
      Module.finrank ℝ (C1 (observedSheaf F S)) :=
    Submodule.finrank_quotient_add_finrank (LinearMap.range (δ0 (observedSheaf F S)))
  omega

/-- **Minimum Suppression Dimension to Mask All `H¹` Obstructions:**
Eliminating all observed cohomology requires `dim H¹(G; F) ≤ ∑ e ∈ S, F.eDim e`. -/
theorem min_suppression_dim_to_mask_H1 [DecidableEq E] (F : CellularSheaf G) (S : Finset E)
    (hmask : Module.finrank ℝ (H1 (observedSheaf F S)) = 0) :
    Module.finrank ℝ (H1 F) ≤ ∑ e ∈ S, F.eDim e := by
  have := (observedSheaf_H1_suppression_sandwich F S).1; omega

/-- **Universal Multi-Cycle Cutset Distortion-Amplification Law:**
For any exact fit `φ_supp` on `E \ S`, `‖h‖⁴ ≤ cutsetEnergy F S h * ‖ω - δ₀ φ_supp‖²`, yielding
exact multiplicative amplification `(‖h‖² / cutsetEnergy F S h) * ‖h‖² ≤ ‖ω - δ₀ φ_supp‖²`. -/
theorem multi_cycle_suppression_amplification [DecidableEq E] (F : CellularSheaf G) (S : Finset E)
    {ω : C1 F} {φstar : C0 F} {h : C1 F}
    (hdecomp : ω = δ0 F φstar + h) (hh : h ∈ Harmonic1 F)
    (φ_supp : C0 F)
    (hobs0 : ∀ e : E, e ∉ S → ∀ i : Fin (F.eDim e), δ0 F φ_supp ⟨e, i⟩ = ω ⟨e, i⟩) :
    ‖h‖ ^ 4 ≤ cutsetEnergy F S h * ‖ω - δ0 F φ_supp‖ ^ 2 ∧
    (‖h‖ ^ 2 ≠ 0 →
      0 < cutsetEnergy F S h ∧
      (‖h‖ ^ 2 / cutsetEnergy F S h) * ‖h‖ ^ 2 ≤ ‖ω - δ0 F φ_supp‖ ^ 2) ∧
    (0 < ‖h‖ ^ 2 → cutsetEnergy F S h < ‖h‖ ^ 2 → ‖h‖ ^ 2 < ‖ω - δ0 F φ_supp‖ ^ 2) := by
  let r : C1 F := ω - δ0 F φ_supp
  have hr_zero_out : ∀ e : E, e ∉ S → ∀ i : Fin (F.eDim e), r ⟨e, i⟩ = 0 := fun e he i => by
    change ω ⟨e, i⟩ - δ0 F φ_supp ⟨e, i⟩ = 0; rw [hobs0 e he i, sub_self]
  have hinner_eq : inner ℝ h r = ‖h‖ ^ 2 := by
    have hr_rew : r = h + δ0 F (φstar - φ_supp) := by dsimp only [r]; rw [hdecomp, map_sub]; abel
    have hortho : inner ℝ h (δ0 F (φstar - φ_supp)) = 0 := by
      rw [harmonic1_eq_range_ortho] at hh; rw [real_inner_comm]
      exact (Submodule.mem_orthogonal _ h).mp hh _ ⟨φstar - φ_supp, rfl⟩
    rw [hr_rew, inner_add_right, hortho, add_zero, real_inner_self_eq_norm_sq]
  have hr_norm_sq : ‖r‖ ^ 2 = cutsetEnergy F S r := by
    rw [EuclideanSpace.norm_sq_eq, Fintype.sum_sigma]
    unfold cutsetEnergy
    rw [← Finset.sum_subset (Finset.subset_univ S)]
    · refine Finset.sum_congr rfl fun e _ => Finset.sum_congr rfl fun i _ => ?_
      rw [Real.norm_eq_abs, sq_abs]
    · intro e _ he; exact Finset.sum_eq_zero fun i _ => by
        rw [hr_zero_out e he i, norm_zero, zero_pow two_ne_zero]
  let idxS : Finset (Σ e : E, Fin (F.eDim e)) := S.sigma (fun _ => Finset.univ)
  have hinner_sum : inner ℝ h r = ∑ p ∈ idxS, h p * r p := by
    rw [EuclideanSpace.inner_eq_star_dotProduct]
    simp only [dotProduct, star_trivial, Fintype.sum_sigma, idxS, Finset.sum_sigma]
    rw [← Finset.sum_subset (Finset.subset_univ S)]
    · exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring
    · intro e _ he; exact Finset.sum_eq_zero fun i _ => by rw [hr_zero_out e he i, zero_mul]
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq idxS (fun p => h p) (fun p => r p)
  have hsum_ce : ∀ z : C1 F, (∑ p ∈ idxS, (z p) ^ 2) = cutsetEnergy F S z := fun z => by
    dsimp only [idxS, cutsetEnergy]; rw [Finset.sum_sigma]
  rw [← hinner_sum, hinner_eq, hsum_ce h, hsum_ce r, ← hr_norm_sq] at hcs
  have hmain : ‖h‖ ^ 4 ≤ cutsetEnergy F S h * ‖ω - δ0 F φ_supp‖ ^ 2 := by
    simpa only [show (‖h‖ ^ 2) ^ 2 = ‖h‖ ^ 4 by ring] using hcs
  have hce_nn : 0 ≤ cutsetEnergy F S h :=
    Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _
  have hce_pos_of : 0 < ‖h‖ ^ 2 → 0 < cutsetEnergy F S h := fun hpos =>
    lt_of_le_of_ne hce_nn fun h0 => by rw [← h0, zero_mul] at hmain; nlinarith
  refine ⟨hmain, fun hne => ?_, fun hpos hlt => by have := hce_pos_of hpos; nlinarith⟩
  have hce_pos := hce_pos_of (lt_of_le_of_ne (sq_nonneg _) (Ne.symm hne))
  refine ⟨hce_pos, ?_⟩
  rw [div_mul_eq_mul_div, div_le_iff₀ hce_pos]
  nlinarith [show ‖h‖ ^ 2 * ‖h‖ ^ 2 = ‖h‖ ^ 4 by ring]

omit [Fintype V] in
/-- **Shared Blind-Spot Invariance:**
Any perturbation annihilated by every member observation map is invisible to every routing
operator factoring through member observations. -/
theorem shared_blind_spot_invariance {State Out : Type*} {Obs : V → Type*}
    [AddCommGroup State] [Module ℝ State]
    [∀ v, AddCommGroup (Obs v)] [∀ v, Module ℝ (Obs v)]
    (obs : ∀ v : V, State →ₗ[ℝ] Obs v)
    (agg : (∀ v : V, Obs v) → Out)
    (s Δ : State) (hblind : ∀ v : V, obs v Δ = 0) :
    agg (fun v => obs v (s + Δ)) = agg (fun v => obs v s) := by
  congr 1; funext v; rw [map_add, hblind v, add_zero]

end InstitutionalSheafGluing

/-! ## Section 3: Local-vs-Global Viability Conflict & Sheaf Resolvent Gap -/

section ViabilityConflict

variable {V E : Type*} [Fintype V] [Fintype E] {G : DirGraph V E}

/-- Local viability of member `v` at profile `x : C0 F` with private target `xstar : C0 F`,
baseline `c v`, and curvature `α > 0`. -/
noncomputable def memberLocalViability (F : CellularSheaf G) (c : V → ℝ) (α : ℝ)
    (xstar x : C0 F) (v : V) : ℝ :=
  c v - α * ∑ i : Fin (F.vDim v), (x ⟨v, i⟩ - xstar ⟨v, i⟩) ^ 2

omit [Fintype E] in
theorem sum_memberLocalViability_eq (F : CellularSheaf G) (c : V → ℝ) (α : ℝ)
    (xstar x : C0 F) :
    (∑ v : V, memberLocalViability F c α xstar x v) =
      (∑ v : V, c v) - α * ‖x - xstar‖ ^ 2 := by
  unfold memberLocalViability
  rw [Finset.sum_sub_distrib, ← Finset.mul_sum, EuclideanSpace.norm_sq_eq, Fintype.sum_sigma]
  congr 2
  refine Finset.sum_congr rfl fun v _ => Finset.sum_congr rfl fun i _ => ?_
  change (x ⟨v, i⟩ - xstar ⟨v, i⟩) ^ 2 = ‖(x - xstar) ⟨v, i⟩‖ ^ 2
  rw [Real.norm_eq_abs, sq_abs]; rfl

/-- Naive scalar average local viability `(1 / |V|) ∑_v Φ_loc(v, x)`. -/
noncomputable def naiveAvgViability (F : CellularSheaf G) (c : V → ℝ) (α : ℝ)
    (xstar x : C0 F) : ℝ :=
  (∑ v : V, memberLocalViability F c α xstar x v) / (Fintype.card V : ℝ)

/-- Global sheaf viability `Φ_F(x) = ∑_v Φ_loc(v, x) - β ⟨x, L_F x⟩`, accounting for sheaf
coordination strain `⟨x, L_F x⟩ = ‖δ₀ x‖²`. -/
noncomputable def federationViability (F : CellularSheaf G) (c : V → ℝ) (α β : ℝ)
    (xstar x : C0 F) : ℝ :=
  (∑ v : V, memberLocalViability F c α xstar x v) - β * inner ℝ x (sheafLaplacian F x)

/-- Resolvent-optimal profile `x_F* = (α I + β L_F)⁻¹ (α x*)` in the orthonormal sheaf eigenbasis. -/
noncomputable def resolventOptProfile (F : CellularSheaf G) (α β : ℝ) (xstar : C0 F) : C0 F :=
  (sheafEigenbasis F).repr.symm
    ((EuclideanSpace.equiv (Fin (Module.finrank ℝ (C0 F))) ℝ).symm
      (fun i => (α / (α + β * sheafEigenvalues F i)) * (sheafEigenbasis F).repr xstar i))

private theorem repr_resolventOptProfile (F : CellularSheaf G) (α β : ℝ) (xstar : C0 F)
    (i : Fin (Module.finrank ℝ (C0 F))) :
    (sheafEigenbasis F).repr (resolventOptProfile F α β xstar) i =
      (α / (α + β * sheafEigenvalues F i)) * (sheafEigenbasis F).repr xstar i := by
  unfold resolventOptProfile; rw [LinearIsometryEquiv.apply_symm_apply]; rfl

/-- **Exact Sheaf Resolvent Optimality & Eigenmode Conflict Gap:**
`x_F* = (α I + β L_F)⁻¹ (α x*)` uniquely maximizes `Φ_F`, with exact eigenmode gap
`Φ_F(x_F*) - Φ_F(x*) = ∑_i (β² μ_i² / (α + β μ_i)) (b.repr x* i)²`, vanishing iff `x* ∈ H⁰(G; F)`. -/
theorem sheaf_federation_viability_resolvent_opt (F : CellularSheaf G) (c : V → ℝ)
    {α β : ℝ} (hα : 0 < α) (hβ : 0 < β) (xstar : C0 F) :
    let xOpt := resolventOptProfile F α β xstar
    (∀ x : C0 F,
      federationViability F c α β xstar xOpt - federationViability F c α β xstar x =
        ∑ i : Fin (Module.finrank ℝ (C0 F)),
          (α + β * sheafEigenvalues F i) *
            ((sheafEigenbasis F).repr x i - (sheafEigenbasis F).repr xOpt i) ^ 2) ∧
    (∀ x : C0 F, federationViability F c α β xstar x ≤ federationViability F c α β xstar xOpt) ∧
    (federationViability F c α β xstar xOpt - federationViability F c α β xstar xstar =
      ∑ i : Fin (Module.finrank ℝ (C0 F)),
        (β ^ 2 * (sheafEigenvalues F i) ^ 2 / (α + β * sheafEigenvalues F i)) *
          ((sheafEigenbasis F).repr xstar i) ^ 2) ∧
    (federationViability F c α β xstar xstar = federationViability F c α β xstar xOpt ↔
      xstar ∈ H0 F) := by
  intro xOpt
  have hdenom_pos : ∀ i, 0 < α + β * sheafEigenvalues F i := fun i => by
    have := sheafEigenvalues_nonneg F i; nlinarith
  have hfed_eq : ∀ x : C0 F,
      federationViability F c α β xstar x =
        (∑ v : V, c v) - ∑ i,
          (α * ((sheafEigenbasis F).repr x i - (sheafEigenbasis F).repr xstar i) ^ 2 +
            β * sheafEigenvalues F i * ((sheafEigenbasis F).repr x i) ^ 2) := by
    intro x
    unfold federationViability
    rw [sum_memberLocalViability_eq, norm_sq_eq_sum_eigenbasis,
      inner_sheafLaplacian_eq_sum_eigenbasis, Finset.mul_sum, Finset.mul_sum]
    have hcomb :
        (∑ i, α * ((sheafEigenbasis F).repr (x - xstar) i) ^ 2) +
        (∑ i, β * (sheafEigenvalues F i * ((sheafEigenbasis F).repr x i) ^ 2)) =
        ∑ i, (α * ((sheafEigenbasis F).repr x i - (sheafEigenbasis F).repr xstar i) ^ 2 +
            β * sheafEigenvalues F i * ((sheafEigenbasis F).repr x i) ^ 2) := by
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [map_sub]
      change α * ((sheafEigenbasis F).repr x i - (sheafEigenbasis F).repr xstar i) ^ 2 +
          β * (sheafEigenvalues F i * ((sheafEigenbasis F).repr x i) ^ 2) = _
      ring
    linarith
  have hgap_eq : ∀ x : C0 F,
      federationViability F c α β xstar xOpt - federationViability F c α β xstar x =
        ∑ i, (α + β * sheafEigenvalues F i) *
          ((sheafEigenbasis F).repr x i - (sheafEigenbasis F).repr xOpt i) ^ 2 := by
    intro x
    rw [hfed_eq xOpt, hfed_eq x]
    rw [show ∀ a s1 s2 : ℝ, (a - s1) - (a - s2) = s2 - s1 from fun _ _ _ => by ring,
      ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [repr_resolventOptProfile]
    have hd := (hdenom_pos i).ne'
    field_simp [hd]; ring
  have hmax : ∀ x : C0 F,
      federationViability F c α β xstar x ≤ federationViability F c α β xstar xOpt := fun x => by
    have : 0 ≤ federationViability F c α β xstar xOpt - federationViability F c α β xstar x := by
      rw [hgap_eq x]; exact Finset.sum_nonneg fun i _ => mul_nonneg (hdenom_pos i).le (sq_nonneg _)
    linarith
  have hxstar_gap :
      federationViability F c α β xstar xOpt - federationViability F c α β xstar xstar =
        ∑ i, (β ^ 2 * (sheafEigenvalues F i) ^ 2 / (α + β * sheafEigenvalues F i)) *
          ((sheafEigenbasis F).repr xstar i) ^ 2 := by
    rw [hgap_eq xstar]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [repr_resolventOptProfile]
    have hd := (hdenom_pos i).ne'
    field_simp [hd]; ring
  refine ⟨hgap_eq, hmax, hxstar_gap, ⟨?_, ?_⟩⟩
  · intro heq
    have hsum0 : ∑ i, (β ^ 2 * (sheafEigenvalues F i) ^ 2 / (α + β * sheafEigenvalues F i)) *
        ((sheafEigenbasis F).repr xstar i) ^ 2 = 0 := by linarith [hxstar_gap]
    have hall := (Finset.sum_eq_zero_iff_of_nonneg (fun i _ =>
      mul_nonneg (div_nonneg (mul_nonneg (sq_nonneg _) (sq_nonneg _)) (hdenom_pos i).le)
        (sq_nonneg _))).mp hsum0
    have hquad0 : inner ℝ xstar (sheafLaplacian F xstar) = 0 := by
      rw [inner_sheafLaplacian_eq_sum_eigenbasis]
      refine Finset.sum_eq_zero fun i _ => ?_
      rcases mul_eq_zero.mp (hall i (Finset.mem_univ i)) with hcoef | hrep
      · have hnum := (div_eq_zero_iff.mp hcoef).resolve_right (hdenom_pos i).ne'
        have hμ0 := sq_eq_zero_iff.mp ((mul_eq_zero.mp hnum).resolve_left (pow_ne_zero 2 hβ.ne'))
        rw [hμ0, zero_mul]
      · rw [hrep, mul_zero]
    rw [← ker_sheafLaplacian_eq_H0 F, LinearMap.mem_ker]
    have hδ0 : δ0 F xstar = 0 :=
      norm_eq_zero.mp (sq_eq_zero_iff.mp (by rw [← (sheafLaplacian_psd F xstar).1, hquad0]))
    simp [sheafLaplacian, hδ0]
  · intro hmem
    have hquad0 : inner ℝ xstar (sheafLaplacian F xstar) = 0 := by
      rw [sheafLaplacian_eq_zero_of_mem_H0 F hmem, inner_zero_right]
    rw [inner_sheafLaplacian_eq_sum_eigenbasis] at hquad0
    have hall := (Finset.sum_eq_zero_iff_of_nonneg (fun i _ =>
      mul_nonneg (sheafEigenvalues_nonneg F i) (sq_nonneg _))).mp hquad0
    have hsum0 : ∑ i, (β ^ 2 * (sheafEigenvalues F i) ^ 2 / (α + β * sheafEigenvalues F i)) *
        ((sheafEigenbasis F).repr xstar i) ^ 2 = 0 :=
      Finset.sum_eq_zero fun i _ => by
        rcases mul_eq_zero.mp (hall i (Finset.mem_univ i)) with h | h <;> simp [h]
    linarith [hxstar_gap]

/-- **Local Maximization Strictly Degrades Global Sheaf Viability & Naive Averaging Hides It:**
For `x* ∉ H⁰(G; F)`, `x*` uniquely maximizes every member's local viability and `Φ_avg`, yet
strictly degrades `Φ_F`; when `α < β * λ₁`, pure consensus projection `P_{H⁰}(x*)` already beats
`x*` in `Φ_F` while strictly lowering `Φ_avg`. -/
theorem sheaf_local_max_strictly_degrades_federation [Nonempty V] (F : CellularSheaf G)
    (c : V → ℝ) {α β lmin : ℝ} (hα : 0 < α) (hβ : 0 < β)
    (hgap : ∀ ψ ∈ (H0 F)ᗮ, lmin * ‖ψ‖ ^ 2 ≤ inner ℝ ψ (sheafLaplacian F ψ))
    (xstar : C0 F) (hnotH0 : xstar ∉ H0 F) :
    let xOpt := resolventOptProfile F α β xstar
    (∀ (v : V) (x : C0 F),
      memberLocalViability F c α xstar x v ≤ memberLocalViability F c α xstar xstar v) ∧
    (∀ x : C0 F, x ≠ xstar →
      naiveAvgViability F c α xstar x < naiveAvgViability F c α xstar xstar) ∧
    federationViability F c α β xstar xstar < federationViability F c α β xstar xOpt ∧
    naiveAvgViability F c α xstar xOpt < naiveAvgViability F c α xstar xstar ∧
    (α < β * lmin →
      federationViability F c α β xstar xstar <
        federationViability F c α β xstar (projH0 F xstar) ∧
      naiveAvgViability F c α xstar (projH0 F xstar) <
        naiveAvgViability F c α xstar xstar) := by
  intro xOpt
  have hcard_pos : (0 : ℝ) < (Fintype.card V : ℝ) := Nat.cast_pos.mpr Fintype.card_pos
  have hloc_max : ∀ (v : V) (x : C0 F),
      memberLocalViability F c α xstar x v ≤ memberLocalViability F c α xstar xstar v := by
    intro v x; unfold memberLocalViability
    have hnn : 0 ≤ α * ∑ i : Fin (F.vDim v), (x ⟨v, i⟩ - xstar ⟨v, i⟩) ^ 2 :=
      mul_nonneg hα.le (Finset.sum_nonneg fun _ _ => sq_nonneg _)
    simp only [sub_self, zero_pow two_ne_zero, Finset.sum_const_zero, mul_zero, sub_zero]
    linarith
  have havg_strict : ∀ x : C0 F, x ≠ xstar →
      naiveAvgViability F c α xstar x < naiveAvgViability F c α xstar xstar := by
    intro x hne; unfold naiveAvgViability
    rw [sum_memberLocalViability_eq, sum_memberLocalViability_eq, sub_self, norm_zero,
      zero_pow two_ne_zero, mul_zero, sub_zero]
    have hpos : 0 < α * ‖x - xstar‖ ^ 2 :=
      mul_pos hα (sq_pos_of_pos (norm_pos_iff.mpr (sub_ne_zero.mpr hne)))
    exact div_lt_div_of_pos_right (by linarith) hcard_pos
  have hres := sheaf_federation_viability_resolvent_opt F c hα hβ xstar
  have hfed_strict := lt_of_le_of_ne (hres.2.1 xstar) (mt hres.2.2.2.mp hnotH0)
  have hxOpt_ne : xOpt ≠ xstar := fun heq => by
    rw [show resolventOptProfile F α β xstar = xstar from heq] at hfed_strict
    exact lt_irrefl _ hfed_strict
  refine ⟨hloc_max, havg_strict, hfed_strict, havg_strict xOpt hxOpt_ne, fun hthresh => ?_⟩
  have hproj_ne : projH0 F xstar ≠ xstar := fun heq => hnotH0 (heq ▸ projH0_mem F xstar)
  have hdiff_norm_pos : 0 < ‖xstar - projH0 F xstar‖ ^ 2 :=
    sq_pos_of_pos (norm_pos_iff.mpr (sub_ne_zero.mpr hproj_ne.symm))
  have hL0 : sheafLaplacian F (projH0 F xstar) = 0 :=
    sheafLaplacian_eq_zero_of_mem_H0 F (projH0_mem F xstar)
  have hL_eq : inner ℝ xstar (sheafLaplacian F xstar) =
      inner ℝ (xstar - projH0 F xstar) (sheafLaplacian F (xstar - projH0 F xstar)) := by
    rw [map_sub, hL0, sub_zero, inner_sub_left,
      ← sheafLaplacian_isSymmetric F (projH0 F xstar) xstar, hL0, inner_zero_left, sub_zero]
  have hL_lb : lmin * ‖xstar - projH0 F xstar‖ ^ 2 ≤ inner ℝ xstar (sheafLaplacian F xstar) :=
    hL_eq ▸ hgap _ (sub_projH0_mem_H0_ortho F xstar)
  refine ⟨?_, havg_strict (projH0 F xstar) hproj_ne⟩
  unfold federationViability
  rw [sum_memberLocalViability_eq, sum_memberLocalViability_eq, sub_self, norm_zero,
    zero_pow two_ne_zero, mul_zero, sub_zero, hL0, inner_zero_right, mul_zero, sub_zero,
    norm_sub_rev (projH0 F xstar) xstar]
  nlinarith

/-- **Universal `n ≥ 2` Dominant-Strategy Local Maximization Degrades Global Viability:**
Complete-graph externality witness where `a_v = 1` is strictly dominant for every member and
increases `avgU`, yet strictly degrades (and for `γ > 1` drives negative) `Φ_F`. -/
theorem dominant_local_strategy_degrades_federation {n : ℕ} (hn2 : 2 ≤ n) {γ : ℝ}
    (hγ : (2 : ℝ) / 3 < γ) :
    let U : Fin n → (Fin n → ℝ) → ℝ := fun v a => a v
    let avgU : (Fin n → ℝ) → ℝ := fun a => (∑ v : Fin n, U v a) / (n : ℝ)
    let Φ_F : (Fin n → ℝ) → ℝ := fun a =>
      (∑ v : Fin n, U v a) -
        (γ / ((n : ℝ) - 1)) * ∑ u : Fin n, ∑ v : Fin n, if u = v then 0 else a u * a v
    let aNash : Fin n → ℝ := fun _ => 1
    let aCoop : Fin n → ℝ := fun _ => (1 : ℝ) / 2
    (∀ (v : Fin n) (a : Fin n → ℝ), a v < 1 →
      U v a < U v (Function.update a v 1)) ∧
    avgU aCoop < avgU aNash ∧
    Φ_F aNash < Φ_F aCoop ∧
    (1 < γ → Φ_F aNash < 0 ∧ (γ < 2 → 0 < Φ_F aCoop)) := by
  intro U avgU Φ_F aNash aCoop
  have hn_pos : (0 : ℝ) < (n : ℝ) := by exact_mod_cast (by omega : 0 < n)
  have hn1_pos : (0 : ℝ) < (n : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (n : ℝ) := by exact_mod_cast hn2
    linarith
  have hΦ_const : ∀ c : ℝ, Φ_F (fun _ => c) = (n : ℝ) * (c - γ * c ^ 2) := fun c => by
    have hinner : ∀ u : Fin n,
        (∑ v : Fin n, if u = v then (0 : ℝ) else c * c) = ((n : ℝ) - 1) * c ^ 2 := fun u => by
      have h1 : (∑ v : Fin n, if u = v then (0 : ℝ) else c * c) +
          (∑ v : Fin n, if u = v then c * c else (0 : ℝ)) = ∑ _v : Fin n, c * c := by
        rw [← Finset.sum_add_distrib]
        exact Finset.sum_congr rfl fun v _ => by split_ifs <;> ring
      simp only [Finset.sum_ite_eq, Finset.mem_univ, ↓reduceIte, Finset.sum_const,
        Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] at h1
      linarith
    dsimp only [Φ_F, U]
    simp only [hinner, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    field_simp [hn1_pos.ne']
  have havg_const : ∀ c : ℝ, avgU (fun _ => c) = c := fun c => by
    dsimp only [avgU, U]
    rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
      mul_div_cancel_left₀ _ hn_pos.ne']
  refine ⟨fun v a hv => by dsimp only [U]; simpa [Function.update_self] using hv,
    by rw [havg_const, havg_const]; norm_num,
    by rw [hΦ_const, hΦ_const]; nlinarith,
    fun hγ1 => by rw [hΦ_const, hΦ_const]; exact ⟨by nlinarith, fun hγ2 => by nlinarith⟩⟩

end ViabilityConflict

/-! ## Section 4: 5-Signal 4-Way Governance Algebra, Non-Collapsibility & Scalarization Impossibility -/

section GovernanceAlgebra

/-- Typed member-level governance signal: separates active endorsement (`assent`) and all four
distinct non-assent governance states (`dissent`, `abstention`, `unheardSilence`, `vacancy`). -/
inductive MemberSignal : Type
  | assent
  | dissent
  | abstention
  | unheardSilence
  | vacancy
  deriving DecidableEq, Repr

/-- Typed institutional governance verdict. -/
inductive CouncilDecision : Type
  | enact
  | rejectWithDissent
  | deferSilence
  | vacancyHalt
  deriving DecidableEq, Repr

/-- Count of members emitting a given signal `s` in council profile `p`. -/
def signalCount {V : Type*} [Fintype V] (p : V → MemberSignal) (s : MemberSignal) : ℕ :=
  (Finset.univ.filter fun v => p v = s).card

/-- Count of valid seated evaluators (excludes structurally vacant seats `vacancy`). -/
def seatedCapacity {V : Type*} [Fintype V] (p : V → MemberSignal) : ℕ :=
  (Finset.univ.filter fun v => p v ≠ MemberSignal.vacancy).card

/-- **Epistemic & Quorum Soundness Specification:**
A governance aggregator on finite council `V` with quorum `q` satisfies vacancy authority
suspension, active dissent preservation, uninterpreted silence guard, compatible consensus without
unanimity, and no endorsement under unanimous non-assent. -/
structure IsSoundGovernanceRule {V : Type*} [Fintype V] (q : ℕ)
    (R : (V → MemberSignal) → CouncilDecision) : Prop where
  vacancy_halts : ∀ p, seatedCapacity p < q → R p = CouncilDecision.vacancyHalt
  dissent_rejects : ∀ p, q ≤ seatedCapacity p → 0 < signalCount p MemberSignal.dissent →
    R p = CouncilDecision.rejectWithDissent
  silence_defers : ∀ p, q ≤ seatedCapacity p → signalCount p MemberSignal.dissent = 0 →
    0 < signalCount p MemberSignal.unheardSilence → R p = CouncilDecision.deferSilence
  compatible_enacts : ∀ p, q ≤ seatedCapacity p → signalCount p MemberSignal.dissent = 0 →
    signalCount p MemberSignal.unheardSilence = 0 → 0 < signalCount p MemberSignal.assent →
    R p = CouncilDecision.enact
  all_abstain_no_enact : ∀ p, q ≤ seatedCapacity p → signalCount p MemberSignal.assent = 0 →
    signalCount p MemberSignal.dissent = 0 → signalCount p MemberSignal.unheardSilence = 0 →
    R p ≠ CouncilDecision.enact

/-- Canonical typed 4-way governance aggregator operating on exact signal counts. -/
def canonicalGovernanceRule {V : Type*} [Fintype V] (q : ℕ)
    (p : V → MemberSignal) : CouncilDecision :=
  if seatedCapacity p < q then
    CouncilDecision.vacancyHalt
  else if 0 < signalCount p MemberSignal.dissent then
    CouncilDecision.rejectWithDissent
  else if 0 < signalCount p MemberSignal.unheardSilence then
    CouncilDecision.deferSilence
  else if 0 < signalCount p MemberSignal.assent then
    CouncilDecision.enact
  else
    CouncilDecision.deferSilence

/-- **Constructive Non-Vacuity:** `canonicalGovernanceRule q` is sound for every council `V` and
quorum threshold `q`. -/
theorem canonicalGovernanceRule_sound {V : Type*} [Fintype V] (q : ℕ) :
    IsSoundGovernanceRule q (canonicalGovernanceRule (V := V) q) where
  vacancy_halts := fun p h => by simp [canonicalGovernanceRule, h]
  dissent_rejects := fun p hq hd => by
    simp [canonicalGovernanceRule, not_lt.mpr hq, hd]
  silence_defers := fun p hq hd hu => by
    simp [canonicalGovernanceRule, not_lt.mpr hq, hd, hu]
  compatible_enacts := fun p hq hd hu ha => by
    simp [canonicalGovernanceRule, not_lt.mpr hq, hd, hu, ha]
  all_abstain_no_enact := fun p hq ha hd hu => by
    simp [canonicalGovernanceRule, not_lt.mpr hq, ha, hd, hu]

/-- **4-Way Governance State Non-Collapsibility Theorem:**
On any finite council `V` with quorum `2 ≤ q ≤ |V| - 1`, any state-compression map
`f : MemberSignal → S` factoring a sound governance rule must be injective on all 5 signals. -/
theorem governance_four_way_non_collapsible {V S : Type*} [Fintype V] [DecidableEq V]
    {q : ℕ} (hq2 : 2 ≤ q) (hqn : q + 1 ≤ Fintype.card V)
    (f : MemberSignal → S) (G : (V → S) → CouncilDecision)
    (hsound : IsSoundGovernanceRule q (fun p => G (fun v => f (p v)))) :
    Function.Injective f := by
  let n := Fintype.card V
  let e : V ≃ Fin n := Fintype.equivFin V
  let prof : MemberSignal → V → MemberSignal :=
    fun s v => if (e v).val < q - 1 then MemberSignal.assent else s
  let val : MemberSignal → CouncilDecision := fun s => G (fun v => f (prof s v))
  have hfull : ∀ s ≠ MemberSignal.vacancy, seatedCapacity (prof s) = n := fun s hs => by
    unfold seatedCapacity
    rw [show (Finset.univ.filter fun v => prof s v ≠ MemberSignal.vacancy) = Finset.univ by
      ext v; simp only [Finset.mem_filter, Finset.mem_univ, true_and, iff_true, prof]
      split_ifs
      · decide
      · exact hs]
    exact Finset.card_univ
  have hzero : ∀ s t, t ≠ MemberSignal.assent → t ≠ s → signalCount (prof s) t = 0 :=
    fun s t hta hts => by
      unfold signalCount
      rw [show (Finset.univ.filter fun v => prof s v = t) = ∅ by
        ext v; simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.notMem_empty,
          iff_false, prof]
        split_ifs
        · exact hta.symm
        · exact hts.symm]
      exact Finset.card_empty
  have hpos_head : ∀ s, 0 < signalCount (prof s) MemberSignal.assent := fun s =>
    Finset.card_pos.mpr ⟨e.symm ⟨0, by omega⟩, Finset.mem_filter.mpr
      ⟨Finset.mem_univ _, by simp only [prof, Equiv.apply_symm_apply]; rw [if_pos (by omega)]⟩⟩
  have hpos_tail : ∀ s, 0 < signalCount (prof s) s := fun s =>
    Finset.card_pos.mpr ⟨e.symm ⟨q - 1, by omega⟩, Finset.mem_filter.mpr
      ⟨Finset.mem_univ _, by simp only [prof, Equiv.apply_symm_apply]; rw [if_neg (by omega)]⟩⟩
  have hcap_vac : seatedCapacity (prof MemberSignal.vacancy) = q - 1 := by
    unfold seatedCapacity
    have hfilt : (Finset.univ.filter fun v => prof MemberSignal.vacancy v ≠ MemberSignal.vacancy) =
        Finset.univ.filter fun v => (e v).val < q - 1 := by
      ext v; simp only [Finset.mem_filter, Finset.mem_univ, true_and, prof]
      split_ifs with hlt <;> simp [hlt]
    rw [hfilt]
    have hbij : (Finset.univ.filter fun v : V => (e v).val < q - 1).card =
        (Finset.univ : Finset (Fin (q - 1))).card :=
      Finset.card_bij (fun v hv => (⟨(e v).val, (Finset.mem_filter.mp hv).2⟩ : Fin (q - 1)))
        (fun _ _ => Finset.mem_univ _)
        (fun _ _ _ _ h => e.injective (Fin.ext (congrArg (fun x : Fin (q - 1) => x.val) h)))
        (fun j _ => ⟨e.symm ⟨j.val, by omega⟩,
          Finset.mem_filter.mpr ⟨Finset.mem_univ _, by simp [j.isLt]⟩, Fin.ext (by simp)⟩)
    simpa using hbij
  have hvA : val .assent = .enact := hsound.compatible_enacts _ (by rw [hfull _ (by decide)]; omega)
    (hzero _ _ (by decide) (by decide)) (hzero _ _ (by decide) (by decide)) (hpos_head _)
  have hvB : val .abstention = .enact := hsound.compatible_enacts _ (by rw [hfull _ (by decide)]; omega)
    (hzero _ _ (by decide) (by decide)) (hzero _ _ (by decide) (by decide)) (hpos_head _)
  have hvD : val .dissent = .rejectWithDissent :=
    hsound.dissent_rejects _ (by rw [hfull _ (by decide)]; omega) (hpos_tail _)
  have hvU : val .unheardSilence = .deferSilence :=
    hsound.silence_defers _ (by rw [hfull _ (by decide)]; omega)
      (hzero _ _ (by decide) (by decide)) (hpos_tail _)
  have hvV : val .vacancy = .vacancyHalt := hsound.vacancy_halts _ (by rw [hcap_vac]; omega)
  have hAB : f .assent ≠ f .abstention := fun heq => by
    have hA : G (fun _ => f .assent) = .enact :=
      hsound.compatible_enacts (fun _ => .assent)
        (by unfold seatedCapacity; simp; omega)
        (by unfold signalCount; simp) (by unfold signalCount; simp)
        (by unfold signalCount; simp; omega)
    have hB : G (fun _ => f .abstention) ≠ .enact :=
      hsound.all_abstain_no_enact (fun _ => .abstention)
        (by unfold seatedCapacity; simp; omega)
        (by unfold signalCount; simp) (by unfold signalCount; simp) (by unfold signalCount; simp)
    exact hB (by simpa only [← heq] using hA)
  intro x y hxy
  have hval_eq : val x = val y := by
    dsimp only [val]; congr 1; funext v; dsimp only [prof]
    split_ifs
    · rfl
    · exact hxy
  cases x <;> cases y <;> try rfl
  all_goals try exact absurd hxy hAB
  all_goals try exact absurd hxy.symm hAB
  all_goals simp only [hvA, hvB, hvD, hvU, hvV] at hval_eq
  all_goals cases hval_eq

/-- A scalar decision rule `decide : ℝ → CouncilDecision` has **convex (interval) fibers** if
every verdict region `{r : ℝ | decide r = c}` is order-convex. -/
def HasConvexFibers (decide : ℝ → CouncilDecision) : Prop :=
  ∀ (c : CouncilDecision) (x y z : ℝ),
    decide x = c → decide y = c → x ≤ z → z ≤ y → decide z = c

/-- Standard Mathlib `Convex ℝ` fibers imply `HasConvexFibers`. -/
theorem convex_fibers_implies_hasConvexFibers (decide : ℝ → CouncilDecision)
    (hconv : ∀ c : CouncilDecision, Convex ℝ {r : ℝ | decide r = c}) :
    HasConvexFibers decide :=
  fun c _ _ _ hx hy hxz hzy => (hconv c).ordConnected.out hx hy ⟨hxz, hzy⟩

private theorem seatedCapacity_add_vacancy {V : Type*} [Fintype V] (p : V → MemberSignal) :
    seatedCapacity p + signalCount p MemberSignal.vacancy = Fintype.card V := by
  unfold seatedCapacity signalCount
  simpa [ne_eq] using Finset.card_filter_add_card_filter_not
    (s := (Finset.univ : Finset V)) (p := fun v => p v ≠ MemberSignal.vacancy)

private theorem convex_fiber_six_point_pos (decide : ℝ → CouncilDecision)
    (hconv : HasConvexFibers decide) {c0 W₁ W₂ v δ : ℝ}
    (hW1 : 0 < W₁) (hW12 : W₁ < W₂) (hW2 : W₂ ≤ 2 * W₁) (hv : 0 < v)
    (hSA0 : decide c0 = .enact) (hSA1 : decide (c0 + W₁ * v) = .enact)
    (hSV0 : decide (c0 + W₂ * v) = .vacancyHalt)
    (hSD0 : decide (c0 + δ) = .rejectWithDissent)
    (hSD1 : decide (c0 + W₁ * v + δ) = .rejectWithDissent)
    (hSVD : decide (c0 + W₂ * v + δ) = .vacancyHalt) : False := by
  by_cases h1 : 0 ≤ δ ∧ δ ≤ W₁ * v
  · have hc := hconv .enact _ _ (c0 + δ) hSA0 hSA1 (by linarith) (by linarith)
    rw [hSD0] at hc; exact absurd hc (by decide)
  · by_cases h2 : -W₁ * v ≤ δ ∧ δ < 0
    · have hc := hconv .enact _ _ (c0 + W₁ * v + δ) hSA0 hSA1 (by linarith) (by linarith)
      rw [hSD1] at hc; exact absurd hc (by decide)
    · by_cases h3 : δ < -W₁ * v
      · have hc := hconv .vacancyHalt _ _ (c0 + W₁ * v) hSVD hSV0 (by nlinarith) (by nlinarith)
        rw [hSA1] at hc; exact absurd hc (by decide)
      · by_cases h4 : δ ≤ W₂ * v
        · have hδ_gt : W₁ * v < δ := by
            by_contra hle; push Not at hle
            by_cases hδ0 : 0 ≤ δ
            · exact h1 ⟨hδ0, hle⟩
            · exact h2 ⟨by linarith, not_le.mp hδ0⟩
          have hc := hconv .rejectWithDissent _ _ (c0 + W₂ * v) hSD0 hSD1 (by linarith) (by nlinarith)
          rw [hSV0] at hc; exact absurd hc (by decide)
        · have hc := hconv .vacancyHalt _ _ (c0 + δ) hSV0 hSVD (by linarith) (by nlinarith)
          rw [hSD0] at hc; exact absurd hc (by decide)

private theorem convex_fiber_six_point_absurd (decide : ℝ → CouncilDecision)
    (hconv : HasConvexFibers decide) {c0 W₁ W₂ v δ : ℝ}
    (hW1 : 0 < W₁) (hW12 : W₁ < W₂) (hW2 : W₂ ≤ 2 * W₁)
    (hSA0 : decide c0 = .enact) (hSA1 : decide (c0 + W₁ * v) = .enact)
    (hSV0 : decide (c0 + W₂ * v) = .vacancyHalt)
    (hSD0 : decide (c0 + δ) = .rejectWithDissent)
    (hSD1 : decide (c0 + W₁ * v + δ) = .rejectWithDissent)
    (hSVD : decide (c0 + W₂ * v + δ) = .vacancyHalt) : False := by
  rcases lt_trichotomy v 0 with hv_neg | hv0 | hv_pos
  · have hconv' : HasConvexFibers (fun r => decide (-r)) :=
      fun c x y z hx hy hxz hzy => hconv c (-y) (-x) (-z) hy hx (by linarith) (by linarith)
    exact convex_fiber_six_point_pos (fun r => decide (-r)) hconv'
      (c0 := -c0) (W₁ := W₁) (W₂ := W₂) (v := -v) (δ := -δ)
      hW1 hW12 hW2 (neg_pos.mpr hv_neg)
      (by simpa using hSA0) (by convert hSA1 using 2; ring)
      (by convert hSV0 using 2; ring) (by convert hSD0 using 2; ring)
      (by convert hSD1 using 2; ring) (by convert hSVD using 2; ring)
  · rw [hv0, mul_zero, add_zero, hSA0] at hSV0; exact absurd hSV0 (by decide)
  · exact convex_fiber_six_point_pos decide hconv hW1 hW12 hW2 hv_pos
      hSA0 hSA1 hSV0 hSD0 hSD1 hSVD

/-- **No Convex-Fiber Weighted Linear Scalarization:**
For any council `V` with `2 ≤ q ≤ |V| - 1`, nonnegative weights `w`, real score `score`, and
convex-fiber decision rule `decide`, `p ↦ decide (∑ v, w v * score (p v))` cannot be sound. -/
theorem governance_no_convex_fiber_weighted_scalarization {V : Type*} [Fintype V] [DecidableEq V]
    {q : ℕ} (hq2 : 2 ≤ q) (hqn : q + 1 ≤ Fintype.card V)
    (w : V → ℝ) (hw : ∀ x : V, 0 ≤ w x)
    (score : MemberSignal → ℝ) (decide : ℝ → CouncilDecision)
    (hconv : HasConvexFibers decide) :
    ¬ IsSoundGovernanceRule q (fun p => decide (∑ x : V, w x * score (p x))) := by
  intro hsound
  let n := Fintype.card V
  by_cases hzero : ∃ v₀ : V, w v₀ = 0
  · rcases hzero with ⟨v₀, hv₀⟩
    let pA : V → MemberSignal := fun _ => .assent
    let pD : V → MemberSignal := fun x => if x = v₀ then .dissent else .assent
    have hsum_eq : (∑ x : V, w x * score (pA x)) = ∑ x : V, w x * score (pD x) :=
      Finset.sum_congr rfl fun x _ => by
        by_cases hx : x = v₀
        · subst hx; simp [hv₀]
        · simp [pA, pD, hx]
    have hcapD : seatedCapacity pD = n := by
      unfold seatedCapacity
      rw [show (Finset.univ.filter fun x => pD x ≠ .vacancy) = Finset.univ by
        ext x; simp only [Finset.mem_filter, Finset.mem_univ, true_and, iff_true, pD]
        split_ifs <;> decide, Finset.card_univ]
    have hdecA := hsound.compatible_enacts pA (by unfold seatedCapacity; simp [pA]; omega)
      (by unfold signalCount; simp [pA]) (by unfold signalCount; simp [pA])
      (by unfold signalCount; simp only [pA, Finset.filter_true, Finset.card_univ]; omega)
    have hdecD := hsound.dissent_rejects pD (by omega)
      (Finset.card_pos.mpr ⟨v₀, Finset.mem_filter.mpr ⟨Finset.mem_univ _, by simp [pD]⟩⟩)
    rw [hsum_eq, hdecD] at hdecA; exact absurd hdecA (by decide)
  · push Not at hzero
    have hw_pos : ∀ x : V, 0 < w x := fun x => lt_of_le_of_ne (hw x) (Ne.symm (hzero x))
    let e₀ : Fin n ≃ V := (Fintype.equivFin V).symm
    let e : Fin n ≃ V := (Tuple.sort fun i : Fin n => w (e₀ i)).trans e₀
    have hmono : Monotone (fun i : Fin n => w (e i)) := Tuple.monotone_sort (fun i => w (e₀ i))
    let u : V := e ⟨0, by omega⟩
    let b : V := e ⟨q - 1, by omega⟩
    let S₁ : Finset V := Finset.univ.filter fun x => q ≤ (e.symm x).val
    let S₂ : Finset V := insert b S₁
    have hu_not_S1 : u ∉ S₁ := by simp [S₁, u]; omega
    have hb_not_S1 : b ∉ S₁ := by simp [S₁, b]; omega
    have hu_ne_b : u ≠ b := fun heq => by
      have hv := congrArg (fun x => (e.symm x).val) heq
      simp only [u, b, Equiv.symm_apply_apply] at hv; omega
    have hu_not_S2 : u ∉ S₂ := by simp [S₂, hu_ne_b, hu_not_S1]
    have hcardS1 : S₁.card = n - q := by
      have h : S₁.card = (Finset.univ : Finset (Fin (n - q))).card :=
        Finset.card_bij (fun x hx => ⟨(e.symm x).val - q, by
            have := (Finset.mem_filter.mp hx).2; have := (e.symm x).isLt; omega⟩)
          (fun _ _ => Finset.mem_univ _)
          (fun x₁ hx₁ x₂ hx₂ h => by
            have h1 := (Finset.mem_filter.mp hx₁).2; have h2 := (Finset.mem_filter.mp hx₂).2
            have hv := congrArg Fin.val h; dsimp only at hv
            exact e.symm.injective (Fin.ext (by omega)))
          (fun j _ => ⟨e ⟨q + j.val, by omega⟩,
            Finset.mem_filter.mpr ⟨Finset.mem_univ _, by simp⟩, Fin.ext (by simp)⟩)
      simpa using h
    have hcardS2 : S₂.card = n - q + 1 := by rw [Finset.card_insert_of_notMem hb_not_S1, hcardS1]
    let W₁ : ℝ := ∑ x ∈ S₁, w x
    let W₂ : ℝ := ∑ x ∈ S₂, w x
    have hW2_eq : W₂ = w b + W₁ := Finset.sum_insert hb_not_S1
    have hwb_le_W1 : w b ≤ W₁ := by
      let xq : V := e ⟨q, by omega⟩
      have hxq_mem : xq ∈ S₁ := Finset.mem_filter.mpr ⟨Finset.mem_univ _, by simp [xq]⟩
      have h1 : w b ≤ w xq := hmono (show (⟨q - 1, by omega⟩ : Fin n) ≤ ⟨q, by omega⟩ by
        change q - 1 ≤ q; omega)
      have h2 : w xq ≤ W₁ := Finset.single_le_sum (fun x _ => (hw_pos x).le) hxq_mem
      linarith
    let prof (S : Finset V) (hasD : Bool) : V → MemberSignal :=
      fun x => if x ∈ S then .vacancy else if hasD && (x == u) then .dissent else .assent
    have hvac : ∀ S hasD, signalCount (prof S hasD) .vacancy = S.card := fun S hasD => by
      unfold signalCount
      rw [show (Finset.univ.filter fun x => prof S hasD x = .vacancy) = S by
        ext x; simp only [Finset.mem_filter, Finset.mem_univ, true_and, prof]
        by_cases hx : x ∈ S
        · simp [hx]
        · simp only [hx, ↓reduceIte]; split_ifs <;> decide]
    have hsil : ∀ S hasD, signalCount (prof S hasD) .unheardSilence = 0 := fun S hasD => by
      unfold signalCount
      rw [show (Finset.univ.filter fun x => prof S hasD x = .unheardSilence) = ∅ by
        ext x; simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.notMem_empty,
          iff_false, prof]
        split_ifs <;> decide, Finset.card_empty]
    have hdis0 : ∀ S, signalCount (prof S false) .dissent = 0 := fun S => by
      unfold signalCount
      rw [show (Finset.univ.filter fun x => prof S false x = .dissent) = ∅ by
        ext x; simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.notMem_empty,
          iff_false, prof, Bool.false_and, Bool.false_eq_true, ↓reduceIte]
        split_ifs <;> decide, Finset.card_empty]
    have hass_pos : ∀ S, u ∉ S → 0 < signalCount (prof S false) .assent := fun S huS =>
      Finset.card_pos.mpr ⟨u, Finset.mem_filter.mpr ⟨Finset.mem_univ _, by simp [prof, huS]⟩⟩
    have hdis_pos : ∀ S, u ∉ S → 0 < signalCount (prof S true) .dissent := fun S huS =>
      Finset.card_pos.mpr ⟨u, Finset.mem_filter.mpr ⟨Finset.mem_univ _, by simp [prof, huS]⟩⟩
    set sA := score .assent; set sD := score .dissent; set sV := score .vacancy
    set c0 := (∑ x : V, w x) * sA; set v := sV - sA; set δ := w u * (sD - sA)
    have hsum_prof : ∀ (S : Finset V) (hasD : Bool), u ∉ S →
        (∑ x : V, w x * score (prof S hasD x)) =
          c0 + (∑ x ∈ S, w x) * v + (if hasD then δ else 0) := by
      intro S hasD huS
      have hdiff : (∑ x : V, w x * score (prof S hasD x)) - c0 =
          ∑ x : V, w x * (score (prof S hasD x) - sA) := by
        dsimp only [c0]; rw [Finset.sum_mul, ← Finset.sum_sub_distrib]
        exact Finset.sum_congr rfl fun _ _ => by ring
      have hsplit : (∑ x : V, w x * (score (prof S hasD x) - sA)) =
          (∑ x ∈ S, w x) * v + (if hasD then δ else 0) := by
        rw [← Finset.sum_filter_add_sum_filter_not Finset.univ (· ∈ S)]
        have hS_part : (∑ x ∈ Finset.univ.filter (· ∈ S), w x * (score (prof S hasD x) - sA)) =
            (∑ x ∈ S, w x) * v := by
          rw [show Finset.univ.filter (· ∈ S) = S by ext; simp, Finset.sum_mul]
          exact Finset.sum_congr rfl fun x hx => by simp [prof, hx, v, sV, sA]
        have hcomp_part :
            (∑ x ∈ Finset.univ.filter (· ∉ S), w x * (score (prof S hasD x) - sA)) =
              if hasD then δ else 0 := by
          rw [Finset.sum_eq_single u]
          · cases hasD <;> simp [prof, huS, δ, sD, sA]
          · intro x hx hxu
            have hxS : x ∉ S := (Finset.mem_filter.mp hx).2
            simp [prof, hxS, hxu, sA]
          · intro hu_mem
            exact absurd (Finset.mem_filter.mpr ⟨Finset.mem_univ u, huS⟩) hu_mem
        rw [hS_part, hcomp_part]
      linarith
    have hSA0 : decide c0 = .enact := by
      have hv := seatedCapacity_add_vacancy (prof ∅ false); rw [hvac] at hv
      have hd := hsound.compatible_enacts (prof ∅ false) (by simp at hv; omega)
        (hdis0 ∅) (hsil ∅ false) (hass_pos ∅ (Finset.notMem_empty u))
      simpa [hsum_prof ∅ false (Finset.notMem_empty u)] using hd
    have hSA1 : decide (c0 + W₁ * v) = .enact := by
      have hv := seatedCapacity_add_vacancy (prof S₁ false); rw [hvac, hcardS1] at hv
      have hd := hsound.compatible_enacts (prof S₁ false) (by omega)
        (hdis0 S₁) (hsil S₁ false) (hass_pos S₁ hu_not_S1)
      simpa [hsum_prof S₁ false hu_not_S1, W₁] using hd
    have hSV0 : decide (c0 + W₂ * v) = .vacancyHalt := by
      have hv := seatedCapacity_add_vacancy (prof S₂ false); rw [hvac, hcardS2] at hv
      have hd := hsound.vacancy_halts (prof S₂ false) (by omega)
      simpa [hsum_prof S₂ false hu_not_S2, W₂] using hd
    have hSD0 : decide (c0 + δ) = .rejectWithDissent := by
      have hv := seatedCapacity_add_vacancy (prof ∅ true); rw [hvac] at hv
      have hd := hsound.dissent_rejects (prof ∅ true) (by simp at hv; omega)
        (hdis_pos ∅ (Finset.notMem_empty u))
      simpa [hsum_prof ∅ true (Finset.notMem_empty u)] using hd
    have hSD1 : decide (c0 + W₁ * v + δ) = .rejectWithDissent := by
      have hv := seatedCapacity_add_vacancy (prof S₁ true); rw [hvac, hcardS1] at hv
      have hd := hsound.dissent_rejects (prof S₁ true) (by omega) (hdis_pos S₁ hu_not_S1)
      simpa [hsum_prof S₁ true hu_not_S1, W₁] using hd
    have hSVD : decide (c0 + W₂ * v + δ) = .vacancyHalt := by
      have hv := seatedCapacity_add_vacancy (prof S₂ true); rw [hvac, hcardS2] at hv
      have hd := hsound.vacancy_halts (prof S₂ true) (by omega)
      simpa [hsum_prof S₂ true hu_not_S2, W₂] using hd
    exact convex_fiber_six_point_absurd decide hconv
      (lt_of_lt_of_le (hw_pos b) hwb_le_W1) (by linarith [hw_pos b]) (by linarith [hW2_eq, hwb_le_W1])
      hSA0 hSA1 hSV0 hSD0 hSD1 hSVD

/-- **No Convex-Fiber Unweighted Additive Scalarization:**
No unweighted additive tally composed with any convex-fiber decision rule can satisfy
`IsSoundGovernanceRule q` for `2 ≤ q ≤ |V| - 1`. -/
theorem governance_no_convex_fiber_additive_scalarization {V : Type*} [Fintype V] [DecidableEq V]
    {q : ℕ} (hq2 : 2 ≤ q) (hqn : q + 1 ≤ Fintype.card V)
    (score : MemberSignal → ℝ) (decide : ℝ → CouncilDecision)
    (hconv : HasConvexFibers decide) :
    ¬ IsSoundGovernanceRule q (fun p => decide (∑ v : V, score (p v))) := by
  simpa only [one_mul] using governance_no_convex_fiber_weighted_scalarization (V := V) hq2 hqn
    (fun _ => (1 : ℝ)) (fun _ => zero_le_one) score decide hconv

/-- **Coupled Sheaf–Governance Bridge (Suppression Caught by Typed Silence, Missed by Collapse):**
Silencing one channel `e₀` on an `n`-ring (`n ≥ 3`) with `R ≠ 0` achieves `0` residual on `n - 1`
channels while hiding error `R² = n · (R² / n)`; typed 4-way governance catches the silence
(`deferSilence`), whereas collapsing `unheardSilence ↦ abstention` falsely certifies `enact`. -/
theorem suppression_caught_by_typed_silence_missed_by_collapse {n q : ℕ}
    (hn3 : 3 ≤ n) (hqn : q ≤ n)
    (ω : Fin n → ℝ) (hR : ∑ e : Fin n, ω e ≠ 0) (e₀ : Fin n) :
    let hn : 0 < n := by omega
    let Gc := cycleGraph n hn
    let R : ℝ := ∑ e : Fin n, ω e
    let pTyped : Fin n → MemberSignal := fun v =>
      if v = e₀ then MemberSignal.unheardSilence else MemberSignal.assent
    let collapseSilence : MemberSignal → MemberSignal := fun s =>
      match s with
      | MemberSignal.unheardSilence => MemberSignal.abstention
      | other => other
    ∃ φ_supp : Fin n → ℝ,
      (∀ e : Fin n, e ≠ e₀ → d0 Gc φ_supp e = ω e) ∧
      (ω e₀ - d0 Gc φ_supp e₀) ^ 2 = (n : ℝ) * (R ^ 2 / (n : ℝ)) ∧
      0 < (ω e₀ - d0 Gc φ_supp e₀) ^ 2 ∧
      canonicalGovernanceRule q pTyped = CouncilDecision.deferSilence ∧
      canonicalGovernanceRule q (fun v => collapseSilence (pTyped v)) = CouncilDecision.enact := by
  intro hn Gc R pTyped collapseSilence
  rcases (channel_suppression_creates_false_consensus (by omega : 2 ≤ n) ω e₀).1 with
    ⟨φ_supp, hagree, herr, _⟩
  have hn_pos : (0 : ℝ) < (n : ℝ) := by exact_mod_cast hn
  have hsound := canonicalGovernanceRule_sound (V := Fin n) q
  have hcap : ∀ s₁ ≠ MemberSignal.vacancy,
      seatedCapacity (fun v : Fin n => if v = e₀ then s₁ else .assent) = n := fun s₁ hs₁ => by
    unfold seatedCapacity
    rw [show (Finset.univ.filter fun v : Fin n =>
        (if v = e₀ then s₁ else .assent) ≠ .vacancy) = Finset.univ by
      ext v; simp only [Finset.mem_filter, Finset.mem_univ, true_and, iff_true]
      split_ifs
      · exact hs₁
      · decide, Finset.card_univ, Fintype.card_fin]
  have hzero_cnt : ∀ s₁ t, t ≠ s₁ → t ≠ MemberSignal.assent →
      signalCount (fun v : Fin n => if v = e₀ then s₁ else .assent) t = 0 := fun s₁ t h1 h2 => by
    unfold signalCount
    rw [show (Finset.univ.filter fun v : Fin n => (if v = e₀ then s₁ else .assent) = t) = ∅ by
      ext v; simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.notMem_empty, iff_false]
      split_ifs
      · exact h1.symm
      · exact h2.symm, Finset.card_empty]
  have hpCol_eq : (fun v => collapseSilence (pTyped v)) =
      fun v => if v = e₀ then .abstention else .assent := by
    funext v; dsimp only [pTyped, collapseSilence]; split_ifs <;> rfl
  have hother : ∃ v₁ : Fin n, v₁ ≠ e₀ := by
    by_cases h0 : (⟨0, hn⟩ : Fin n) = e₀
    · exact ⟨⟨1, by omega⟩, fun h => by have := congrArg Fin.val (h.trans h0.symm); simp at this⟩
    · exact ⟨⟨0, hn⟩, h0⟩
  rcases hother with ⟨v₁, hv₁⟩
  refine ⟨φ_supp, hagree, by rw [herr]; dsimp only [R]; field_simp [hn_pos.ne'],
    by rw [herr]; exact sq_pos_of_ne_zero hR, ?_, ?_⟩
  · exact hsound.silence_defers pTyped (by rw [hcap _ (by decide)]; omega)
      (hzero_cnt _ _ (by decide) (by decide))
      (Finset.card_pos.mpr ⟨e₀, Finset.mem_filter.mpr ⟨Finset.mem_univ _, by simp [pTyped]⟩⟩)
  · rw [hpCol_eq]
    exact hsound.compatible_enacts _ (by rw [hcap _ (by decide)]; omega)
      (hzero_cnt _ _ (by decide) (by decide)) (hzero_cnt _ _ (by decide) (by decide))
      (Finset.card_pos.mpr ⟨v₁, Finset.mem_filter.mpr ⟨Finset.mem_univ _, by simp [hv₁]⟩⟩)

end GovernanceAlgebra

/-! ## Section 5: Finite Probability Tables, Separating Payoffs & Factorial Moment Hull -/

section FiniteProbAndPayoffs

open scoped Pointwise

/-- A real vector on a finite type is a probability distribution if it is nonnegative and sums to 1. -/
def IsProbDist {α : Type*} [Fintype α] (p : α → ℝ) : Prop :=
  (∀ a : α, 0 ≤ p a) ∧ ∑ a : α, p a = 1

/-- Total variation distance `TV(p, q) = (1/2) ∑_a |p a - q a|`. -/
noncomputable def tvDist {α : Type*} [Fintype α] (p q : α → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ a : α, |p a - q a|

theorem tvDist_symm {α : Type*} [Fintype α] (p q : α → ℝ) : tvDist p q = tvDist q p := by
  unfold tvDist
  congr 1
  exact Finset.sum_congr rfl fun a _ => abs_sub_comm (p a) (q a)

theorem tvDist_triangle {α : Type*} [Fintype α] (p q r : α → ℝ) :
    tvDist p r ≤ tvDist p q + tvDist q r := by
  unfold tvDist
  have hsum : ∑ a : α, |p a - r a| ≤ (∑ a : α, |p a - q a|) + (∑ a : α, |q a - r a|) := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_le_sum fun a _ => abs_sub_le (p a) (q a) (r a)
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

theorem tvDist_probVec_single {α : Type*} [Fintype α] [DecidableEq α]
    {p : α → ℝ} (hp : IsProbDist p) (d : α) :
    tvDist p (Pi.single d 1) = 1 - p d := by
  have hpd_le : p d ≤ 1 := by
    rw [← hp.2]
    exact Finset.single_le_sum (fun a _ => hp.1 a) (Finset.mem_univ d)
  have hsum : ∑ a : α, |p a - (Pi.single d (1 : ℝ) : α → ℝ) a| =
      |p d - 1| + ∑ a ∈ Finset.univ.erase d, |p a| := by
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ d)]
    congr 1
    · simp
    · exact Finset.sum_congr rfl fun a ha => by
        simp [Pi.single_eq_of_ne (Finset.ne_of_mem_erase ha)]
  have herase : ∑ a ∈ Finset.univ.erase d, |p a| = 1 - p d := by
    have h1 : ∑ a ∈ Finset.univ.erase d, |p a| = ∑ a ∈ Finset.univ.erase d, p a :=
      Finset.sum_congr rfl fun a _ => abs_of_nonneg (hp.1 a)
    have h2 := Finset.add_sum_erase Finset.univ p (Finset.mem_univ d)
    rw [hp.2] at h2
    linarith
  unfold tvDist
  rw [hsum, herase, abs_of_nonpos (by linarith)]
  ring

/-- Linear expectation map induced by observables `a : W → I → ℝ`. -/
noncomputable def expectation {W I : Type*} [Fintype W] (a : W → I → ℝ) :
    (W → ℝ) →ₗ[ℝ] (I → ℝ) :=
  ∑ w, (LinearMap.proj w).smulRight (a w)

theorem expectation_apply {W I : Type*} [Fintype W] (a : W → I → ℝ) (μ : W → ℝ) (i : I) :
    expectation a μ i = ∑ w, μ w * a w i := by
  simp [expectation, LinearMap.sum_apply, Finset.sum_apply, LinearMap.smulRight_apply]

private theorem eval_eq_sum {I : Type*} [Fintype I] [DecidableEq I]
    (f : StrongDual ℝ (I → ℝ)) (v : I → ℝ) :
    f v = ∑ i, f (Pi.single i 1) * v i := by
  have expand : ∑ i, v i • Pi.single i (1 : ℝ) = v := by
    funext j
    simp [Finset.sum_apply, Pi.single_apply, Pi.smul_apply]
  conv_lhs => rw [← expand]
  simp [mul_comm]

private noncomputable def corner {I : Type*} (e c : I → ℝ) (i : I) :=
  if 0 ≤ c i then e i else -e i

private theorem corner_mem {I : Type*} (e c : I → ℝ) (he : ∀ i, 0 ≤ e i) :
    corner e c ∈ Set.Icc (-e) e := by
  constructor <;> intro i <;> simp only [corner, Pi.neg_apply] <;> split <;> linarith [he i]

private theorem corner_value {I : Type*} (e c : I → ℝ) (i : I) :
    c i * corner e c i = |c i| * e i := by
  unfold corner
  split_ifs with h
  · rw [abs_of_nonneg h]
  · rw [abs_of_neg (lt_of_not_ge h)]; ring

/-- Complete separating-payoff criterion for matching finite observations within coordinatewise
error budgets. -/
theorem feasible_iff_all_payoffs {W I : Type*} [Fintype W] [Nonempty W] [Fintype I]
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
    let image := expectation a '' stdSimplex ℝ W
    let band := Set.Icc (-e) e
    have hconv : Convex ℝ (image + band) :=
      ((convex_stdSimplex ℝ W).linear_image (expectation a)).add (convex_Icc _ _)
    have hclosed : IsClosed (image + band) :=
      (((isCompact_stdSimplex ℝ W).image
        (expectation a).continuous_of_finiteDimensional).add isCompact_Icc).isClosed
    have hmem : p ∈ image + band := by
      by_contra h
      obtain ⟨f, u, below, above⟩ := geometric_hahn_banach_closed_point hconv hclosed h
      let c := fun i => f (Pi.single i (1 : ℝ))
      obtain ⟨w, hw⟩ := hall c
      have world : a w ∈ image := by
        refine ⟨Pi.single w 1, single_mem_stdSimplex _ _, ?_⟩
        funext i
        simp [expectation_apply, Pi.single_apply]
      have strict := below _ (Set.add_mem_add world (corner_mem e c he))
      rw [map_add, eval_eq_sum f (a w), eval_eq_sum f (corner e c)] at strict
      change (∑ i, c i * a w i) + (∑ i, c i * corner e c i) < u at strict
      simp only [corner_value] at strict
      rw [eval_eq_sum f p] at above
      exact (not_lt_of_ge hw) (strict.trans above)
    obtain ⟨_, ⟨μ, hμ, rfl⟩, v, hv, hz⟩ := hmem
    refine ⟨μ, hμ, fun i => ?_⟩
    have eqn := congrFun hz i
    change expectation a μ i + v i = p i at eqn
    rw [expectation_apply] at eqn
    exact abs_le.mpr ⟨by linarith [show -e i ≤ v i from hv.1 i],
      by linarith [show v i ≤ e i from hv.2 i]⟩

/-- The event of positive excess mass attains total variation exactly. -/
theorem tv_attaining_event {Y : Type*} [Fintype Y] (p q : Y → ℝ)
    (hp : IsProbDist p) (hq : IsProbDist q) :
    ∃ T : Finset Y, tvDist p q = (∑ y ∈ T, p y) - ∑ y ∈ T, q y := by
  classical
  let d := fun y => p y - q y
  let T := Finset.univ.filter fun y => 0 ≤ d y
  have ident (y : Y) : |p y - q y| = 2 * (if 0 ≤ d y then d y else 0) - d y := by
    change |d y| = _
    split_ifs with h
    · rw [abs_of_nonneg h]; ring
    · rw [abs_of_neg (lt_of_not_ge h)]; ring
  have zero : ∑ y, d y = 0 := by simp [d, Finset.sum_sub_distrib, hp.2, hq.2]
  have pos : (∑ y, if 0 ≤ d y then d y else 0) = ∑ y ∈ T, d y := by
    simp [T, Finset.sum_filter]
  refine ⟨T, ?_⟩
  simp only [tvDist, ident, Finset.sum_sub_distrib, ← Finset.mul_sum, zero, sub_zero, pos]
  simp [d, Finset.sum_sub_distrib]

/-- Marginalizing a global distribution through a local observation map `view : W → Y`. -/
def viewLaw {W Y : Type*} [Fintype W] [DecidableEq Y] (view : W → Y) (μ : W → ℝ) (y : Y) : ℝ :=
  ∑ w, if view w = y then μ w else 0

theorem viewLaw_prob {W Y : Type*} [Fintype W] [Fintype Y] [DecidableEq Y]
    (view : W → Y) (μ : W → ℝ) (hμ : IsProbDist μ) :
    IsProbDist (viewLaw view μ) := by
  refine ⟨fun y => Finset.sum_nonneg (fun w _ => by split <;> simp [hμ.1]), ?_⟩
  simp only [viewLaw]
  rw [Finset.sum_comm]
  simpa using hμ.2

theorem event_viewLaw {W Y : Type*} [Fintype W] [DecidableEq Y]
    (view : W → Y) (μ : W → ℝ) (T : Finset Y) :
    (∑ y ∈ T, viewLaw view μ y) = ∑ w, μ w * (if view w ∈ T then (1 : ℝ) else 0) := by
  simp only [viewLaw]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro w _
  simp

/-- A joint law fits local TV budgets iff every signed event payoff is bounded by a legal world's
score plus the uncertainty cost on those events. -/
theorem global_repair_iff_event_payoffs {W C Y : Type*} [Fintype W] [Nonempty W] [Fintype C]
    [Fintype Y] [DecidableEq Y] (view : C → W → Y) (p : C → Y → ℝ)
    (hp : ∀ c, IsProbDist (p c)) (e : C → ℝ) (he : ∀ c, 0 ≤ e c) :
    (∃ μ : W → ℝ, IsProbDist μ ∧ ∀ c, tvDist (p c) (viewLaw (view c) μ) ≤ e c) ↔
      ∀ score : C × Finset Y → ℝ, ∃ w : W, (∑ z, score z * ∑ y ∈ z.2, p z.1 y) ≤
        (∑ z, score z * (if view z.1 w ∈ z.2 then (1 : ℝ) else 0)) + ∑ z, |score z| * e z.1 := by
  let a := fun (w : W) (z : C × Finset Y) => if view z.1 w ∈ z.2 then (1 : ℝ) else 0
  let obs := fun z : C × Finset Y => ∑ y ∈ z.2, p z.1 y
  rw [← feasible_iff_all_payoffs a obs (fun z => e z.1) (fun z => he z.1)]
  apply exists_congr
  intro μ
  apply and_congr_right
  intro hμ
  constructor
  · intro h z
    change |(∑ y ∈ z.2, p z.1 y) - _| ≤ _
    rw [← event_viewLaw]
    exact (abs_event_prob_sub_le_tvDist (hp z.1) (viewLaw_prob _ _ hμ) z.2).trans (h z.1)
  · intro h c
    obtain ⟨T, ht⟩ := tv_attaining_event (p c) (viewLaw (view c) μ) (hp c) (viewLaw_prob _ _ hμ)
    rw [ht, event_viewLaw]
    exact (le_abs_self _).trans (h (c, T))

/-- Realizability of the first two factorial moments `(a, b)` by an occupancy distribution on
`Fin (n + 1)`. -/
def HasMoments (n : ℕ) (a b : ℝ) : Prop :=
  ∃ ρ : Fin (n + 1) → ℝ, IsProbDist ρ ∧ (∑ k, ρ k * (k.val : ℝ)) = a ∧
    (∑ k, ρ k * ((k.val : ℝ) * (k.val - 1 : ℝ))) = b

private theorem atom {n : ℕ} (i : Fin (n + 1)) :
    HasMoments n i.val ((i.val : ℝ) * (i.val - 1)) := by
  let ρ := fun k : Fin (n + 1) => if k = i then (1 : ℝ) else 0
  refine ⟨ρ, ⟨fun k => by dsimp [ρ]; split <;> norm_num, by simp [ρ]⟩, ?_, ?_⟩ <;>
    simp [ρ, ite_mul]

private theorem blend {n : ℕ} {a b c d t : ℝ} (hab : HasMoments n a b)
    (hcd : HasMoments n c d) (ht : 0 ≤ t) (ht' : t ≤ 1) :
    HasMoments n ((1 - t) * a + t * c) ((1 - t) * b + t * d) := by
  obtain ⟨p, hp, pa, pb⟩ := hab
  obtain ⟨r, hr, rc, rd⟩ := hcd
  let μ := fun k => (1 - t) * p k + t * r k
  have expected (v : Fin (n + 1) → ℝ) : ∑ k, μ k * v k =
      (1 - t) * (∑ k, p k * v k) + t * (∑ k, r k * v k) := by
    simp [μ, add_mul, mul_assoc, Finset.mul_sum, Finset.sum_add_distrib]
  refine ⟨μ, ⟨fun k => add_nonneg (mul_nonneg (sub_nonneg.mpr ht') (hp.1 k))
      (mul_nonneg ht (hr.1 k)), ?_⟩, ?_, ?_⟩
  · simp [μ, Finset.sum_add_distrib, ← Finset.mul_sum, hp.2, hr.2]
  · rw [expected, pa, rc]
  · rw [expected, pb, rd]

private theorem vertical {n : ℕ} {a b l u : ℝ} (hl : HasMoments n a l)
    (hu : HasMoments n a u) (low : l ≤ b) (high : b ≤ u) : HasMoments n a b := by
  rcases eq_or_lt_of_le (low.trans high) with eq | lt
  · rwa [show b = l by linarith]
  let t := (b - l) / (u - l)
  have hp := sub_pos.mpr lt
  have ht : 0 ≤ t := div_nonneg (sub_nonneg.mpr low) hp.le
  have ht' : t ≤ 1 := (div_le_one hp).mpr (by linarith)
  have h := blend hl hu ht ht'
  have tgt : (1 - t) * l + t * u = b := by dsimp [t]; field_simp; ring
  simpa only [show (1 - t) * a + t * a = a by ring, tgt] using h

private theorem integer_chord (j k : ℕ) :
    2 * (j : ℝ) * k - (j : ℝ) * (j + 1) ≤ (k : ℝ) * (k - 1) := by
  rcases le_or_gt k j with h | h
  · have hh : (k : ℝ) ≤ j := by exact_mod_cast h
    nlinarith [mul_nonneg_of_nonpos_of_nonpos (sub_nonpos.mpr hh)
      (show (k : ℝ) - j - 1 ≤ 0 by linarith)]
  · have hh : (j : ℝ) + 1 ≤ k := by exact_mod_cast h
    nlinarith [mul_nonneg (show 0 ≤ (k : ℝ) - j by linarith)
      (show 0 ≤ (k : ℝ) - j - 1 by linarith)]

/-- All the facets of the occupancy-moment polygon for `n` Bernoulli coordinates. -/
theorem factorial_moment_polygon {n : ℕ} (hn : 2 ≤ n) (a b : ℝ) :
    HasMoments n a b ↔ 0 ≤ a ∧ a ≤ n ∧ b ≤ (n - 1 : ℝ) * a ∧
      ∀ j : Fin n, 2 * (j.val : ℝ) * a - (j.val : ℝ) * (j.val + 1) ≤ b := by
  constructor
  · rintro ⟨ρ, hρ, ha, hb⟩
    have bound (k : Fin (n + 1)) : (k.val : ℝ) ≤ n := by exact_mod_cast Nat.le_of_lt_succ k.isLt
    have weighted (f g : Fin (n + 1) → ℝ) (h : ∀ k, f k ≤ g k) :
        (∑ k, ρ k * f k) ≤ ∑ k, ρ k * g k :=
      Finset.sum_le_sum fun k _ => mul_le_mul_of_nonneg_left (h k) (hρ.1 k)
    refine ⟨ha ▸ Finset.sum_nonneg (fun k _ => mul_nonneg (hρ.1 k) (by positivity)), ?_, ?_, ?_⟩
    · have h := weighted (fun k => (k.val : ℝ)) (fun _ => (n : ℝ)) bound
      simpa only [ha, ← Finset.sum_mul, hρ.2, one_mul] using h
    · have h := weighted (fun k => (k.val : ℝ) * (k.val - 1)) (fun k => (n - 1 : ℝ) * k.val)
          (fun k => by
            nlinarith [mul_nonneg (show (0 : ℝ) ≤ k.val by positivity) (sub_nonneg.mpr (bound k))])
      simpa only [hb, show ∀ k : Fin (n + 1), ρ k * ((n - 1 : ℝ) * k.val) = (n - 1) * (ρ k * k.val)
        by intro k; ring, ← Finset.mul_sum, ha] using h
    · intro j
      have h := weighted (fun k => 2 * (j.val : ℝ) * k.val - (j.val : ℝ) * (j.val + 1))
        (fun k => (k.val : ℝ) * (k.val - 1)) (fun k => integer_chord j.val k.val)
      rw [hb] at h
      simp only [mul_sub, Finset.sum_sub_distrib, ← Finset.sum_mul, hρ.2, one_mul,
        show ∀ k : Fin (n + 1), ρ k * (2 * (j.val : ℝ) * k.val) = 2 * j.val * (ρ k * k.val)
          by intro k; ring, ← Finset.mul_sum, ha] at h
      exact h
  · rintro ⟨ha, han, upper, lower⟩
    have npos : (0 : ℝ) < n := by exact_mod_cast (show 0 < n by omega)
    let j := min ⌊a⌋₊ (n - 1)
    have jlt : j < n := by dsimp [j]; omega
    have jlo : (j : ℝ) ≤ a :=
      (by exact_mod_cast (min_le_left ⌊a⌋₊ (n - 1)) : (j : ℝ) ≤ ⌊a⌋₊).trans (Nat.floor_le ha)
    have jhi : a ≤ (j : ℝ) + 1 := by
      dsimp [j]
      rcases le_total ⌊a⌋₊ (n - 1) with h | h
      · rw [min_eq_left h]; exact (Nat.lt_floor_add_one a).le
      · rw [min_eq_right h, Nat.cast_sub (by omega : 1 ≤ n), Nat.cast_one]; linarith
    let l : Fin (n + 1) := ⟨j, by omega⟩
    let r : Fin (n + 1) := ⟨j + 1, by omega⟩
    let t := a - j
    have lowPoint := blend (atom l) (atom r) (t := t) (by dsimp [t]; linarith) (by dsimp [t]; linarith)
    have hp : HasMoments n a (2 * (j : ℝ) * a - (j : ℝ) * (j + 1)) := by
      convert lowPoint using 1 <;> dsimp [l, r, t] <;> push_cast <;> ring
    let u := a / n
    have top := blend (atom (0 : Fin (n + 1))) (atom (Fin.last n)) (t := u)
      (div_nonneg ha npos.le) ((div_le_one npos).mpr han)
    have htop : HasMoments n a ((n - 1 : ℝ) * a) := by
      convert top using 1 <;> simp [u] <;> field_simp
    exact vertical hp htop (lower ⟨j, jlt⟩) upper

/-- Raw distribution interface for composition with finite binary pair extension. -/
theorem occupancy_facets {n : ℕ} (hn : 2 ≤ n) (a b : ℝ) :
    (∃ ρ : Fin (n + 1) → ℝ, IsProbDist ρ ∧ (∑ k, ρ k * (k.val : ℝ)) = a ∧
      (∑ k, ρ k * (k.val : ℝ) * (k.val - 1 : ℝ)) = b) ↔
      0 ≤ a ∧ a ≤ n ∧ b ≤ (n - 1 : ℝ) * a ∧
        ∀ j : Fin n, 2 * (j.val : ℝ) * a - (j.val : ℝ) * (j.val + 1) ≤ b := by
  simpa only [HasMoments, mul_assoc] using factorial_moment_polygon hn a b

end FiniteProbAndPayoffs

/-! ## Section 6: Finite Extension of a Common Binary Pair Law (Finite de Finetti) -/

section FiniteBinaryExchangeability

noncomputable section

variable {n : ℕ}

abbrev Word (n : ℕ) := Fin n → Bool

/-- Hamming weight, including the all-zero and all-one layers. -/
def occupancy (w : Word n) : Fin (n + 1) :=
  ⟨(Finset.univ.filter (fun i => w i = true)).card, by
    have h := Finset.card_le_card (Finset.filter_subset (fun i => w i = true) Finset.univ)
    simpa using Nat.lt_succ_of_le h⟩

private def bit (w : Word n) (i : Fin n) : ℝ := if w i then 1 else 0

private theorem bit_sum (w : Word n) : (∑ i, bit w i) = ((occupancy w).val : ℝ) := by
  simp [occupancy, bit, Finset.sum_boole]

private theorem bit_sq (w : Word n) (i : Fin n) : bit w i * bit w i = bit w i := by
  simp only [bit]; cases w i <;> simp

private theorem occupancy_surjective : Function.Surjective (@occupancy n) := by
  intro k
  obtain ⟨T, _, hT⟩ := Finset.exists_subset_card_eq (s := (Finset.univ : Finset (Fin n)))
    (n := k.val) (by simp; omega)
  refine ⟨fun i => decide (i ∈ T), Fin.ext ?_⟩
  simpa [occupancy] using hT

private theorem push_sum (μ : Word n → ℝ) (f : Fin (n + 1) → ℝ) :
    (∑ k, viewLaw occupancy μ k * f k) = ∑ w, μ w * f (occupancy w) := by
  classical
  simp only [viewLaw, Finset.sum_mul]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro w _
  simp [ite_mul]

private def layer (k : Fin (n + 1)) : Finset (Word n) :=
  Finset.univ.filter (fun w => occupancy w = k)

private theorem layer_nonempty (k : Fin (n + 1)) : (layer k).Nonempty := by
  obtain ⟨w, hw⟩ := occupancy_surjective k
  exact ⟨w, Finset.mem_filter.mpr ⟨Finset.mem_univ _, hw⟩⟩

/-- Spread the mass at each occupancy uniformly over all words in that layer. -/
def exchangeableLift (ρ : Fin (n + 1) → ℝ) (w : Word n) : ℝ :=
  ρ (occupancy w) / (layer (occupancy w)).card

theorem occupancy_lift (ρ : Fin (n + 1) → ℝ) : viewLaw occupancy (exchangeableLift ρ) = ρ := by
  funext k
  have hc : (0 : ℝ) < (layer k).card := by exact_mod_cast (Finset.card_pos.mpr (layer_nonempty k))
  change (∑ w, if occupancy w = k then exchangeableLift ρ w else 0) = ρ k
  rw [← Finset.sum_filter]
  calc
    (∑ w ∈ layer k, exchangeableLift ρ w) = ∑ _w ∈ layer k, ρ k / (layer k).card := by
      apply Finset.sum_congr rfl
      intro w hw
      simp only [exchangeableLift, (Finset.mem_filter.mp hw).2]
    _ = ρ k := by simp [nsmul_eq_mul]; field_simp

theorem exchangeableLift_prob (ρ : Fin (n + 1) → ℝ) (hρ : IsProbDist ρ) :
    IsProbDist (exchangeableLift ρ) := by
  constructor
  · intro w; exact div_nonneg (hρ.1 _) (Nat.cast_nonneg _)
  · have h := push_sum (exchangeableLift ρ) (fun _ => 1)
    simpa [occupancy_lift, hρ.2] using h.symm

private def oneMass (μ : Word n → ℝ) (i : Fin n) := ∑ w, μ w * bit w i
private def twoMass (μ : Word n → ℝ) (i j : Fin n) := ∑ w, μ w * (bit w i * bit w j)

private theorem one_event (μ : Word n → ℝ) (i : Fin n) :
    oneMass μ i = ∑ w, if w i then μ w else 0 := by
  apply Finset.sum_congr rfl
  intro w _
  cases h : w i <;> simp [bit, h]

private theorem two_event (μ : Word n → ℝ) (i j : Fin n) :
    twoMass μ i j = ∑ w, if w i && w j then μ w else 0 := by
  apply Finset.sum_congr rfl
  intro w _
  cases h : w i <;> cases h' : w j <;> simp [bit, h, h']

private theorem total_one (μ : Word n → ℝ) :
    (∑ i, oneMass μ i) = ∑ w, μ w * ((occupancy w).val : ℝ) := by
  simp only [oneMass]
  rw [Finset.sum_comm]
  simp only [← Finset.mul_sum, bit_sum]

private theorem total_two (μ : Word n → ℝ) :
    (∑ i, ∑ j, twoMass μ i j) = ∑ w, μ w * (((occupancy w).val : ℝ) ^ 2) := by
  simp only [twoMass]
  calc
    _ = ∑ i, ∑ w, ∑ j, μ w * (bit w i * bit w j) :=
      Finset.sum_congr rfl fun i _ => Finset.sum_comm
    _ = ∑ w, ∑ i, ∑ j, μ w * (bit w i * bit w j) := Finset.sum_comm
    _ = _ := by simp only [← Finset.mul_sum, bit_sum, ← Finset.sum_mul, pow_two]

private theorem totals (μ : Word n → ℝ) (p z : ℝ) (ho : ∀ i, oneMass μ i = p)
    (ht : ∀ i j, i ≠ j → twoMass μ i j = z) :
    (∑ k, viewLaw occupancy μ k * (k.val : ℝ)) = n * p ∧
    (∑ k, viewLaw occupancy μ k * (k.val : ℝ) * (k.val - 1 : ℝ)) = (n : ℝ) * (n - 1) * z := by
  have hfirst : (∑ w, μ w * ((occupancy w).val : ℝ)) = n * p := by
    rw [← total_one]; simp [ho, nsmul_eq_mul]
  refine ⟨(push_sum μ _).trans hfirst, ?_⟩
  have hentry (i j : Fin n) : twoMass μ i j = (if j = i then p - z else 0) + z := by
    by_cases he : j = i
    · subst j; simp [twoMass, bit_sq, ← ho i, oneMass]
    · simp [he, ht i j (Ne.symm he)]
  have hsecond := total_two μ
  simp only [hentry, Finset.sum_add_distrib] at hsecond
  simp [nsmul_eq_mul] at hsecond
  simp_rw [mul_assoc]
  rw [push_sum]
  calc
    _ = (∑ w, μ w * (((occupancy w).val : ℝ) ^ 2)) - ∑ w, μ w * ((occupancy w).val : ℝ) := by
      rw [← Finset.sum_sub_distrib]
      apply Finset.sum_congr rfl; intro w _; ring
    _ = _ := by rw [← hsecond, hfirst]; ring

private def permute (e : Equiv.Perm (Fin n)) : Equiv.Perm (Word n) :=
  e.symm.arrowCongr (Equiv.refl Bool)

private theorem occupancy_permute (e : Equiv.Perm (Fin n)) (w : Word n) :
    occupancy (permute e w) = occupancy w := by
  apply Fin.ext
  have he : ((occupancy (permute e w)).val : ℝ) = ((occupancy w).val : ℝ) := by
    rw [← bit_sum, ← bit_sum]
    exact Equiv.sum_comp e (bit w)
  exact_mod_cast he

/-- The constructed extension is invariant under every coordinate permutation. -/
theorem lift_permutation (ρ : Fin (n + 1) → ℝ) (e : Equiv.Perm (Fin n)) (w : Word n) :
    exchangeableLift ρ (fun i => w (e i)) = exchangeableLift ρ w := by
  change exchangeableLift ρ (permute e w) = _
  simp only [exchangeableLift, occupancy_permute]

private theorem symmetric_one (ρ : Fin (n + 1) → ℝ) (e : Equiv.Perm (Fin n)) (i : Fin n) :
    oneMass (exchangeableLift ρ) i = oneMass (exchangeableLift ρ) (e i) := by
  let f := fun w : Word n => exchangeableLift ρ w * bit w i
  have he := Equiv.sum_comp (permute e) f
  change (∑ w, exchangeableLift ρ (permute e w) * bit w (e i)) = oneMass _ i at he
  simp only [show ∀ w, exchangeableLift ρ (permute e w) = exchangeableLift ρ w
    from lift_permutation ρ e] at he
  exact he.symm

private theorem symmetric_two (ρ : Fin (n + 1) → ℝ) (e : Equiv.Perm (Fin n)) (i j : Fin n) :
    twoMass (exchangeableLift ρ) i j = twoMass (exchangeableLift ρ) (e i) (e j) := by
  let f := fun w : Word n => exchangeableLift ρ w * (bit w i * bit w j)
  have he := Equiv.sum_comp (permute e) f
  change (∑ w, exchangeableLift ρ (permute e w) * (bit w (e i) * bit w (e j))) =
    twoMass _ i j at he
  simp only [show ∀ w, exchangeableLift ρ (permute e w) = exchangeableLift ρ w
    from lift_permutation ρ e] at he
  exact he.symm

private theorem match_pair (i j a b : Fin n) (hij : i ≠ j) (hab : a ≠ b) :
    ∃ e : Equiv.Perm (Fin n), e i = a ∧ e j = b := by
  let f := Equiv.swap i a
  have hi : f i = a := Equiv.swap_apply_left _ _
  have hj : a ≠ f j := by rw [← hi]; exact fun h => hij (f.injective h)
  refine ⟨f.trans (Equiv.swap (f j) b), ?_, ?_⟩
  · exact hi ▸ Equiv.swap_apply_of_ne_of_ne (by rw [hi]; exact hj) (by rw [hi]; exact hab)
  · exact Equiv.swap_apply_left _ _

/-- The common first and distinct-pair success probabilities are determined exactly by the first
two factorial moments of the occupancy law. -/
theorem binary_pair_extension {n : ℕ} (hn : 2 ≤ n) (a b : ℝ) :
    (∃ μ : (Fin n → Bool) → ℝ, IsProbDist μ ∧
      (∀ i, (∑ w, if w i then μ w else 0) = a / n) ∧
      (∀ i j, i ≠ j → (∑ w, if w i && w j then μ w else 0) = b / ((n : ℝ) * (n - 1)))) ↔
    (∃ ρ : Fin (n + 1) → ℝ, IsProbDist ρ ∧ (∑ k, ρ k * (k.val : ℝ)) = a ∧
      (∑ k, ρ k * (k.val : ℝ) * (k.val - 1 : ℝ)) = b) := by
  have hnreal : (2 : ℝ) ≤ n := by exact_mod_cast hn
  have hnon : (n : ℝ) ≠ 0 := by linarith
  have hsub : (n : ℝ) - 1 ≠ 0 := by linarith
  constructor
  · rintro ⟨μ, hμ, ho, ht⟩
    have hs := totals μ (a / n) (b / ((n : ℝ) * (n - 1))) (fun i => (one_event μ i).trans (ho i))
      (fun i j hij => (two_event μ i j).trans (ht i j hij))
    refine ⟨viewLaw occupancy μ, viewLaw_prob _ _ hμ, hs.1.trans ?_, hs.2.trans ?_⟩ <;> field_simp
  · rintro ⟨ρ, hρ, ha, hb⟩
    let i₀ : Fin n := ⟨0, by omega⟩
    let j₀ : Fin n := ⟨1, by omega⟩
    have hij₀ : i₀ ≠ j₀ := by intro h; have hh := congrArg Fin.val h; norm_num [i₀, j₀] at hh
    let μ := exchangeableLift ρ
    let p := oneMass μ i₀
    let z := twoMass μ i₀ j₀
    have ho (i : Fin n) : oneMass μ i = p := by
      simpa [p, μ] using symmetric_one ρ (Equiv.swap i i₀) i
    have ht (i j : Fin n) (hij : i ≠ j) : twoMass μ i j = z := by
      obtain ⟨e, hei, hej⟩ := match_pair i j i₀ j₀ hij hij₀
      simpa [z, μ, hei, hej] using symmetric_two ρ e i j
    have hs := totals μ p z ho ht
    rw [show viewLaw occupancy μ = ρ from occupancy_lift ρ, ha, hb] at hs
    refine ⟨μ, exchangeableLift_prob _ hρ, fun i => ?_, fun i j hij => ?_⟩
    · rw [← one_event, ho, eq_div_iff hnon]; linarith [hs.1]
    · rw [← two_event, ht i j hij, eq_div_iff (mul_ne_zero hnon hsub)]; linarith only [hs.2]

/-- The complete ordered binary table, including the single-success and zero-success cells. -/
def cell (μ : Word n → ℝ) (i j : Fin n) (x y : Bool) : ℝ :=
  ∑ w, if w i = x ∧ w j = y then μ w else 0

theorem pair_cells (μ : Word n → ℝ) (hμ : IsProbDist μ) (i j : Fin n) (p z : ℝ)
    (hi : (∑ w, if w i then μ w else 0) = p) (hj : (∑ w, if w j then μ w else 0) = p)
    (hz : (∑ w, if w i && w j then μ w else 0) = z) :
    cell μ i j true true = z ∧ cell μ i j true false = p - z ∧
      cell μ i j false true = p - z ∧ cell μ i j false false = 1 - 2 * p + z := by
  have ht : cell μ i j true true = z := by simpa [cell] using hz
  have hi' : cell μ i j true true + cell μ i j true false = p := by
    rw [← hi, cell, cell, ← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl; intro w _; cases w i <;> cases w j <;> simp
  have hj' : cell μ i j true true + cell μ i j false true = p := by
    rw [← hj, cell, cell, ← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl; intro w _; cases w i <;> cases w j <;> simp
  have hall : cell μ i j true true + cell μ i j true false +
      cell μ i j false true + cell μ i j false false = 1 := by
    simp only [cell, ← Finset.sum_add_distrib, ← hμ.2]
    apply Finset.sum_congr rfl; intro w _; cases w i <;> cases w j <;> simp
  exact ⟨ht, by linarith, by linarith, by linarith⟩

/-- A common ordered pair table is specified by a common marginal `p` and double-success mass `z`. -/
def ExtendiblePair (n : ℕ) (p z : ℝ) : Prop :=
  ∃ μ : Word n → ℝ, IsProbDist μ ∧ (∀ i, (∑ w, if w i then μ w else 0) = p) ∧
    (∀ i j, i ≠ j → (∑ w, if w i && w j then μ w else 0) = z)

/-- Complete normalized polygonal test for extension of a common binary pair law. -/
theorem pair_extension_facets {n : ℕ} (hn : 2 ≤ n) (p z : ℝ) :
    ExtendiblePair n p z ↔
      0 ≤ (n : ℝ) * p ∧ (n : ℝ) * p ≤ n ∧ (n : ℝ) * (n - 1) * z ≤ (n - 1) * ((n : ℝ) * p) ∧
        ∀ j : Fin n, 2 * (j.val : ℝ) * ((n : ℝ) * p) - (j.val : ℝ) * (j.val + 1) ≤
          (n : ℝ) * (n - 1) * z := by
  have hr : (2 : ℝ) ≤ n := by exact_mod_cast hn
  have hn' : (n : ℝ) ≠ 0 := by linarith
  have hn1 : (n : ℝ) - 1 ≠ 0 := by linarith
  have hp : ((n : ℝ) * p) / n = p := by field_simp
  have hz : ((n : ℝ) * (n - 1) * z) / ((n : ℝ) * (n - 1)) = z := by field_simp
  exact (by simpa only [ExtendiblePair, hp, hz] using
    ((binary_pair_extension hn ((n : ℝ) * p) ((n : ℝ) * (n - 1) * z)).trans
      (occupancy_facets hn _ _)))

/-- The table with equal `1/6` diagonals and equal `1/3` off-diagonals extends to each triangle
and 4-clique, while on 5 vertices the occupancy-two facet excludes it. -/
theorem four_cliques_pass_five_fails :
    ExtendiblePair 3 (1 / 2) (1 / 6) ∧ ExtendiblePair 4 (1 / 2) (1 / 6) ∧
      ¬ ExtendiblePair 5 (1 / 2) (1 / 6) := by
  constructor
  · apply (pair_extension_facets (n := 3) (by decide) _ _).mpr
    norm_num; intro j; fin_cases j <;> norm_num
  constructor
  · apply (pair_extension_facets (n := 4) (by decide) _ _).mpr
    norm_num; intro j; fin_cases j <;> norm_num
  · intro h
    have hfacet := ((pair_extension_facets (n := 5) (by decide) _ _).mp h).2.2.2 (2 : Fin 5)
    norm_num at hfacet

end

end FiniteBinaryExchangeability

/-! ## Section 7: Sharp Total-Variation Repair of Two Overlapping Marginal Tables -/

section TwoMarginalRepair

variable {S A B : Type*} [Fintype S] [Fintype A] [Fintype B]

/-- Restriction to the shared coordinate `S`. -/
def marginal (p : S × A → ℝ) (s : S) : ℝ := ∑ a, p (s, a)

theorem marginal_prob {p : S × A → ℝ} (hp : IsProbDist p) : IsProbDist (marginal p) := by
  refine ⟨fun s => Finset.sum_nonneg (fun a _ => hp.1 (s, a)), ?_⟩
  simpa [marginal, Fintype.sum_prod_type] using hp.2

theorem marginal_tv_le (p q : S × A → ℝ) :
    tvDist (marginal p) (marginal q) ≤ tvDist p q := by
  unfold tvDist marginal
  rw [Fintype.sum_prod_type]
  apply mul_le_mul_of_nonneg_left _ (by norm_num)
  apply Finset.sum_le_sum
  intro s _
  rw [← Finset.sum_sub_distrib]
  exact Finset.abs_sum_le_sum_abs _ _

/-- Extend conditional distributions across zero-mass rows with a point mass. -/
noncomputable def conditional [Nonempty A] (p : S × A → ℝ) (s : S) (a : A) : ℝ := by
  classical
  exact if marginal p s = 0 then (if a = Classical.arbitrary A then 1 else 0)
         else p (s, a) / marginal p s

theorem conditional_prob [Nonempty A] {p : S × A → ℝ} (hp : IsProbDist p) (s : S) :
    IsProbDist (conditional p s) := by
  classical
  by_cases h : marginal p s = 0
  · constructor
    · intro a; simp only [conditional, if_pos h]; split <;> norm_num
    · simp [conditional, h]
  · refine ⟨fun a => ?_, ?_⟩
    · simpa [conditional, h] using div_nonneg (hp.1 (s, a)) ((marginal_prob hp).1 s)
    · simp only [conditional, if_neg h, ← Finset.sum_div]; exact div_self h

theorem marginal_mul_conditional [Nonempty A] {p : S × A → ℝ} (hp : IsProbDist p)
    (s : S) (a : A) : marginal p s * conditional p s a = p (s, a) := by
  classical
  by_cases h : marginal p s = 0
  · have hle : p (s, a) ≤ marginal p s :=
      Finset.single_le_sum (f := fun i => p (s, i)) (fun i _ => hp.1 (s, i)) (Finset.mem_univ a)
    rw [h, zero_mul]
    exact le_antisymm (hp.1 _) (h ▸ hle)
  · simp [conditional, h, mul_div_cancel₀]

/-- Lifting two shared-coordinate laws through the same conditional preserves TV exactly. -/
theorem tv_lift (r r' : S → ℝ) (k : S → A → ℝ) (hk : ∀ s, IsProbDist (k s)) :
    tvDist (fun x : S × A => r x.1 * k x.1 x.2) (fun x => r' x.1 * k x.1 x.2) =
      tvDist r r' := by
  unfold tvDist
  rw [Fintype.sum_prod_type]
  congr 1
  apply Finset.sum_congr rfl
  intro s _
  simp only [← sub_mul, abs_mul, abs_of_nonneg ((hk s).1 _), ← Finset.mul_sum, (hk s).2, mul_one]

/-- Joint distribution formed from a shared law and two conditional kernels. -/
def join (r : S → ℝ) (k : S → A → ℝ) (l : S → B → ℝ) (x : S × (A × B)) : ℝ :=
  r x.1 * k x.1 x.2.1 * l x.1 x.2.2

def leftTable (z : S × (A × B) → ℝ) (x : S × A) : ℝ := ∑ b, z (x.1, x.2, b)
def rightTable (z : S × (A × B) → ℝ) (x : S × B) : ℝ := ∑ a, z (x.1, a, x.2)

omit [Fintype S] [Fintype A] in
theorem left_join (r : S → ℝ) (k : S → A → ℝ) (l : S → B → ℝ)
    (hl : ∀ s, IsProbDist (l s)) :
    leftTable (join r k l) = fun x => r x.1 * k x.1 x.2 := by
  funext x
  simp [leftTable, join, ← Finset.mul_sum, (hl x.1).2]

omit [Fintype S] [Fintype B] in
theorem right_join (r : S → ℝ) (k : S → A → ℝ) (l : S → B → ℝ)
    (hk : ∀ s, IsProbDist (k s)) :
    rightTable (join r k l) = fun x => r x.1 * l x.1 x.2 := by
  funext x
  simp [rightTable, join, ← Finset.sum_mul, ← Finset.mul_sum, (hk x.1).2]

theorem join_prob {r : S → ℝ} {k : S → A → ℝ} {l : S → B → ℝ}
    (hr : IsProbDist r) (hk : ∀ s, IsProbDist (k s)) (hl : ∀ s, IsProbDist (l s)) :
    IsProbDist (join r k l) := by
  refine ⟨fun x => mul_nonneg (mul_nonneg (hr.1 _) ((hk _).1 _)) ((hl _).1 _), ?_⟩
  simp only [Fintype.sum_prod_type, join, ← Finset.mul_sum, (hl _).2, mul_one, (hk _).2, hr.2]

private def mix (p q : S → ℝ) (t : ℝ) (s : S) : ℝ := (1 - t) * p s + t * q s

private theorem mix_prob {p q : S → ℝ} (hp : IsProbDist p) (hq : IsProbDist q)
    {t : ℝ} (ht : 0 ≤ t) (ht' : t ≤ 1) : IsProbDist (mix p q t) := by
  refine ⟨fun s => add_nonneg (mul_nonneg (sub_nonneg.mpr ht') (hp.1 s)) (mul_nonneg ht (hq.1 s)), ?_⟩
  simp [mix, Finset.sum_add_distrib, ← Finset.mul_sum, hp.2, hq.2]

private theorem tv_mix_left (p q : S → ℝ) {t : ℝ} (ht : 0 ≤ t) :
    tvDist p (mix p q t) = t * tvDist p q := by
  have eqn (s : S) : p s - mix p q t s = t * (p s - q s) := by unfold mix; ring
  simp only [tvDist, eqn, abs_mul, abs_of_nonneg ht, ← Finset.mul_sum]; ring

/-- Every point of the sharp TV tradeoff between two overlapping marginals is attained. -/
theorem exact_repair_split [Nonempty A] [Nonempty B] (p : S × A → ℝ) (q : S × B → ℝ)
    (hp : IsProbDist p) (hq : IsProbDist q) {t : ℝ} (ht : 0 ≤ t) (ht' : t ≤ 1) :
    ∃ z : S × (A × B) → ℝ, IsProbDist z ∧
      tvDist p (leftTable z) = t * tvDist (marginal p) (marginal q) ∧
      tvDist q (rightTable z) = (1 - t) * tvDist (marginal p) (marginal q) := by
  let r := mix (marginal p) (marginal q) t
  use join r (conditional p) (conditional q)
  refine ⟨join_prob (mix_prob (marginal_prob hp) (marginal_prob hq) ht ht')
      (conditional_prob hp) (conditional_prob hq), ?_, ?_⟩
  · rw [left_join _ _ _ (conditional_prob hq), ← tv_mix_left _ _ ht]
    have e := tv_lift (marginal p) r (conditional p) (conditional_prob hp)
    simpa only [marginal_mul_conditional hp] using e
  · rw [right_join _ _ _ (conditional_prob hp)]
    have e := tv_lift (marginal q) r (conditional q) (conditional_prob hq)
    simp only [marginal_mul_conditional hq] at e
    rw [e]
    have swap : r = mix (marginal q) (marginal p) (1 - t) := by
      funext s; dsimp [r, mix]; ring
    rw [swap, tv_mix_left _ _ (sub_nonneg.mpr ht'), tvDist_symm (marginal q) (marginal p)]

/-- A common joint exists within both budgets `u, v` iff they cover separator disagreement. -/
theorem repair_budget_iff [Nonempty A] [Nonempty B] (p : S × A → ℝ) (q : S × B → ℝ)
    (hp : IsProbDist p) (hq : IsProbDist q) (u v : ℝ) (hu : 0 ≤ u) (hv : 0 ≤ v) :
    (∃ z : S × (A × B) → ℝ, IsProbDist z ∧ tvDist p (leftTable z) ≤ u ∧
      tvDist q (rightTable z) ≤ v) ↔ tvDist (marginal p) (marginal q) ≤ u + v := by
  constructor
  · rintro ⟨z, _, hL, hR⟩
    have same : marginal (leftTable z) = marginal (rightTable z) := funext fun _ => Finset.sum_comm
    have bound := tvDist_triangle (marginal p) (marginal (leftTable z)) (marginal q)
    have left := marginal_tv_le p (leftTable z)
    have right := marginal_tv_le q (rightTable z)
    rw [← same, tvDist_symm (marginal q)] at right
    linarith
  · intro budget
    let d := tvDist (marginal p) (marginal q)
    change d ≤ u + v at budget
    by_cases h : d ≤ u
    · obtain ⟨z, hz, hL, hR⟩ := exact_repair_split p q hp hq (t := 1) (by norm_num) le_rfl
      exact ⟨z, hz, by simpa [hL] using h, by simpa [hR] using hv⟩
    · have hd : 0 < d := lt_of_le_of_lt hu (lt_of_not_ge h)
      have ht : u / d ≤ 1 := (div_le_one hd).2 (lt_of_not_ge h).le
      obtain ⟨z, hz, hL, hR⟩ := exact_repair_split p q hp hq (div_nonneg hu hd.le) ht
      change tvDist p (leftTable z) = u / d * d at hL
      change tvDist q (rightTable z) = (1 - u / d) * d at hR
      rw [div_mul_cancel₀ _ hd.ne'] at hL
      rw [sub_mul, one_mul, div_mul_cancel₀ _ hd.ne'] at hR
      exact ⟨z, hz, hL.le, by linarith⟩

end TwoMarginalRepair

/-! ## Section 8: Repairing Group-Valued Pair Measurements from Their Differences -/

section DifferenceLawRepair

private theorem view_comp {X Y Z : Type*} [Fintype X] [Fintype Y]
    [DecidableEq Y] [DecidableEq Z] (f : X → Y) (g : Y → Z) (μ : X → ℝ) :
    viewLaw g (viewLaw f μ) = viewLaw (fun x => g (f x)) μ := by
  funext z
  unfold viewLaw
  have distribute (y : Y) : (if g y = z then ∑ x, if f x = y then μ x else 0 else 0) =
      ∑ x, if f x = y then (if g (f x) = z then μ x else 0) else 0 := by
    by_cases hy : g y = z
    · simp only [hy, if_true]
      apply Finset.sum_congr rfl; intro x _
      by_cases h : f x = y <;> simp [h, hy]
    · simp only [hy, if_false]
      symm; apply Finset.sum_eq_zero; intro x _
      by_cases h : f x = y <;> simp [h, hy]
  simp_rw [distribute]
  rw [Finset.sum_comm]
  simp

private theorem view_contract {X Y : Type*} [Fintype X] [Fintype Y] [DecidableEq Y]
    (f : X → Y) (p q : X → ℝ) : tvDist (viewLaw f p) (viewLaw f q) ≤ tvDist p q := by
  unfold tvDist
  apply mul_le_mul_of_nonneg_left _ (by norm_num)
  calc
    _ = ∑ y, |∑ x, if f x = y then p x - q x else 0| := by
      simp only [viewLaw, ← Finset.sum_sub_distrib]
      congr 1; ext y; congr 1
      apply Finset.sum_congr rfl; intro x _; split <;> simp
    _ ≤ ∑ y, ∑ x, |if f x = y then p x - q x else 0| :=
      Finset.sum_le_sum fun y _ => Finset.abs_sum_le_sum_abs _ _
    _ = _ := by rw [Finset.sum_comm]; simp [apply_ite abs]

variable {A V E : Type*} [Fintype A] [DecidableEq A] [AddCommGroup A]
variable [Fintype V] [DecidableEq V]

/-- Lift a difference distribution on `A` to all ordered pairs with uniform absolute position. -/
noncomputable def pairLift (p : A → ℝ) (z : A × A) := p (z.2 - z.1) / Fintype.card A

theorem difference_pairLift (p : A → ℝ) :
    viewLaw (fun z : A × A => z.2 - z.1) (pairLift p) = p := by
  funext d
  have hn : (Fintype.card A : ℝ) ≠ 0 := by exact_mod_cast Fintype.card_ne_zero
  simp only [viewLaw, pairLift, Fintype.sum_prod_type, sub_eq_iff_eq_add]
  simp; field_simp

omit [DecidableEq A] in
theorem pairLift_tv (p q : A → ℝ) : tvDist (pairLift p) (pairLift q) = tvDist p q := by
  have hn : (Fintype.card A : ℝ) ≠ 0 := by exact_mod_cast Fintype.card_ne_zero
  unfold tvDist pairLift
  congr 1
  simp only [Fintype.sum_prod_type, ← sub_div, abs_div, Nat.abs_cast, ← Finset.sum_div]
  have shift (a : A) : (∑ b, |p (b - a) - q (b - a)|) = ∑ b, |p b - q b| :=
    Fintype.sum_equiv (Equiv.subRight a) _ _ (fun _ => rfl)
  simp [shift, hn]

private noncomputable def jointShift (μ : (V → A) → ℝ) : ((V → A) × A) → ℝ :=
  fun z => μ z.1 / Fintype.card A

omit [DecidableEq A] in
private theorem jointShift_prob {μ : (V → A) → ℝ} (hμ : IsProbDist μ) :
    IsProbDist (jointShift μ) := by
  have hn : (Fintype.card A : ℝ) ≠ 0 := by exact_mod_cast Fintype.card_ne_zero
  refine ⟨fun z => div_nonneg (hμ.1 z.1) (by positivity), ?_⟩
  have cancel (t : ℝ) : (Fintype.card A : ℝ) * (t / Fintype.card A) = t := by field_simp
  simpa [jointShift, Fintype.sum_prod_type, cancel] using hμ.2

private def translate (z : (V → A) × A) (v : V) : A := z.1 v + z.2

theorem translated_pair (μ : (V → A) → ℝ) (l r : V) :
    viewLaw (fun w : V → A => (w l, w r)) (viewLaw translate (jointShift μ)) =
      pairLift (viewLaw (fun w : V → A => w r - w l) μ) := by
  rw [view_comp]
  funext z
  rcases z with ⟨a, b⟩
  simp only [viewLaw, jointShift, translate, pairLift, Fintype.sum_prod_type, Finset.sum_div]
  apply Finset.sum_congr rfl
  intro w _
  have h (t : A) : (w l + t, w r + t) = (a, b) ↔ t = a - w l ∧ w r - w l = b - a := by
    simp only [Prod.mk.injEq]
    constructor
    · rintro ⟨h₁, h₂⟩; rw [← h₁, ← h₂]; constructor <;> abel
    · rintro ⟨rfl, hd⟩
      constructor
      · abel
      · calc w r + (a - w l) = (w r - w l) + a := by abel
          _ = b := by rw [hd]; abel
  by_cases hd : w r - w l = b - a <;> simp [h, hd]

/-- Feasibility of simultaneous full-table TV budgets is equivalent to feasibility of the same
budgets on edge differences for translation-invariant edge targets. -/
theorem pair_repair_iff_difference (l r : E → V) (p : E → A → ℝ) (e : E → ℝ) :
    (∃ μ : (V → A) → ℝ, IsProbDist μ ∧ ∀ i,
      tvDist (pairLift (p i)) (viewLaw (fun w : V → A => (w (l i), w (r i))) μ) ≤ e i) ↔
    (∃ μ : (V → A) → ℝ, IsProbDist μ ∧ ∀ i,
      tvDist (p i) (viewLaw (fun w : V → A => w (r i) - w (l i)) μ) ≤ e i) := by
  constructor
  · rintro ⟨μ, hμ, hs⟩
    refine ⟨μ, hμ, fun i => ?_⟩
    have h := view_contract (fun z : A × A => z.2 - z.1) (pairLift (p i))
      (viewLaw (fun w : V → A => (w (l i), w (r i))) μ)
    rw [difference_pairLift, view_comp] at h
    exact h.trans (hs i)
  · rintro ⟨μ, hμ, hs⟩
    refine ⟨viewLaw translate (jointShift μ), viewLaw_prob _ _ (jointShift_prob hμ), fun i => ?_⟩
    rw [translated_pair, pairLift_tv]
    exact hs i

/-- To fit budgets on failure probabilities, it is necessary and sufficient to test nonnegative
edge weights against the cheapest single assignment. -/
theorem failure_budget_iff_weights {W I : Type*} [Fintype W] [Nonempty W] [Fintype I]
    (bad : W → I → Bool) (e : I → ℝ) (he : ∀ i, 0 ≤ e i) :
    (∃ μ : W → ℝ, IsProbDist μ ∧ ∀ i, (∑ w, μ w * (if bad w i then 1 else 0)) ≤ e i) ↔
      ∀ c : I → ℝ, (∀ i, 0 ≤ c i) → ∃ w : W,
        (∑ i, c i * (if bad w i then 1 else 0)) ≤ ∑ i, c i * e i := by
  let a : W → I → ℝ := fun w i => if bad w i then 1 else 0
  have ha (w : W) (i : I) : 0 ≤ a w i := by dsimp [a]; split <;> norm_num
  have exchange : (∃ μ : W → ℝ, IsProbDist μ ∧ ∀ i, (∑ w, μ w * a w i) ≤ e i) ↔
      (∀ c : I → ℝ, ∃ w : W, 0 ≤ (∑ i, c i * a w i) + ∑ i, |c i| * e i) := by
    have h := feasible_iff_all_payoffs a (fun _ => 0) e he
    simpa only [zero_sub, abs_neg, mul_zero, Finset.sum_const_zero] using
      (show (∃ μ : W → ℝ, IsProbDist μ ∧ ∀ i, (∑ w, μ w * a w i) ≤ e i) ↔
        ∀ c : I → ℝ, ∃ w : W, (∑ i, c i * 0) ≤
          (∑ i, c i * a w i) + ∑ i, |c i| * e i from by
        rw [← h]
        apply exists_congr; intro μ
        apply and_congr_right; intro hμ
        congr! 2 with i
        rw [zero_sub, abs_neg,
          abs_of_nonneg (Finset.sum_nonneg (fun w _ => mul_nonneg (hμ.1 w) (ha w i)))])
  rw [show (∃ μ : W → ℝ, IsProbDist μ ∧ ∀ i, (∑ w, μ w * (if bad w i then 1 else 0)) ≤ e i) ↔ _
    from exchange]
  constructor
  · intro h c hc
    obtain ⟨w, hw⟩ := h (fun i => -c i)
    simp only [neg_mul, Finset.sum_neg_distrib, abs_neg, abs_of_nonneg (hc _)] at hw
    exact ⟨w, by change (∑ i, c i * a w i) ≤ _; linarith only [hw]⟩
  · intro h c
    let u := fun i => max (-c i) 0
    obtain ⟨w, hw⟩ := h u (fun i => le_max_right _ _)
    change (∑ i, u i * a w i) ≤ ∑ i, u i * e i at hw
    have hleft : -(∑ i, c i * a w i) ≤ ∑ i, u i * a w i := by
      rw [← Finset.sum_neg_distrib]
      apply Finset.sum_le_sum; intro i _
      rw [← neg_mul]
      exact mul_le_mul_of_nonneg_right (le_max_left _ _) (ha w i)
    have hright : (∑ i, u i * e i) ≤ ∑ i, |c i| * e i :=
      Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_right
        (max_le (neg_le_abs _) (abs_nonneg _)) (he i)
    exact ⟨w, by linarith only [hleft.trans (hw.trans hright)]⟩

omit [AddCommGroup A] in
private theorem offset_tv {W : Type*} [Fintype W] (f : W → A) (d : A) (μ : W → ℝ)
    (hμ : IsProbDist μ) :
    tvDist (Pi.single d 1) (viewLaw f μ) = ∑ w, μ w * (if f w ≠ d then 1 else 0) := by
  rw [tvDist_symm]
  have point : tvDist (viewLaw f μ) (Pi.single d 1) = 1 - viewLaw f μ d :=
    tvDist_probVec_single (viewLaw_prob f μ hμ) d
  rw [point]
  conv_lhs => lhs; rw [← hμ.2]
  unfold viewLaw
  rw [← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl; intro w _
  by_cases h : f w = d <;> simp [h]

/-- Complete weighted certificate on a graph with prescribed group offsets. -/
theorem offset_repair_iff_weighted [Fintype E] (l r : E → V) (d : E → A)
    (e : E → ℝ) (he : ∀ i, 0 ≤ e i) :
    (∃ μ : (V → A) → ℝ, IsProbDist μ ∧ ∀ i,
      tvDist (pairLift (Pi.single (d i) 1)) (viewLaw (fun w : V → A => (w (l i), w (r i))) μ) ≤ e i) ↔
      ∀ c : E → ℝ, (∀ i, 0 ≤ c i) → ∃ w : V → A,
        (∑ i, c i * (if w (r i) - w (l i) ≠ d i then 1 else 0)) ≤ ∑ i, c i * e i := by
  let bad := fun (w : V → A) i => decide (w (r i) - w (l i) ≠ d i)
  rw [pair_repair_iff_difference]
  have h := failure_budget_iff_weights bad e he
  simp only [bad, decide_eq_true_eq] at h
  rw [← h]
  apply exists_congr; intro μ
  apply and_congr_right; intro hμ
  simp only [offset_tv _ _ _ hμ]

omit [Fintype A] [DecidableEq A] in
private theorem sum_cycle_diff {n : ℕ} (w : Fin (n + 1) → A) :
    ∑ i, (w (i + 1) - w i) = 0 := by
  rw [Finset.sum_sub_distrib, sub_eq_zero]
  exact Fintype.sum_equiv (Equiv.addRight (1 : Fin (n + 1))) _ _ (fun _ => rfl)

omit [Fintype A] [DecidableEq A] in
/-- Integrating offsets around a cycle closes precisely when their sum vanishes. -/
theorem cyclic_gradient_iff {n : ℕ} (d : Fin (n + 1) → A) :
    (∃ w : Fin (n + 1) → A, ∀ i, w (i + 1) - w i = d i) ↔ ∑ i, d i = 0 := by
  constructor
  · rintro ⟨w, hw⟩
    simpa only [hw] using sum_cycle_diff w
  · intro hd
    let w := Fin.partialSum fun i : Fin n => d i.castSucc
    have step (i : Fin n) : w (i.castSucc + 1) - w i.castSucc = d i.castSucc := by
      have hs : i.castSucc + 1 = i.succ := by
        apply Fin.ext
        rw [Fin.val_add_one_of_lt]
        · rfl
        · exact i.isLt
      rw [hs]; simp [w, Fin.partialSum_succ]
    refine ⟨w, Fin.lastCases ?_ step⟩
    have cycle := sum_cycle_diff w
    rw [Fin.sum_univ_castSucc] at hd cycle
    simp only [step] at cycle
    exact add_left_cancel (cycle.trans hd.symm)

/-- Around a cycle, an incompatible offset can be concentrated on any one edge, so the entire
feasible region for local TV errors is a single half-space `∑ e_i ≥ 1`. -/
theorem cycle_repair_budget {n : ℕ} (d : Fin (n + 1) → A) (e : Fin (n + 1) → ℝ)
    (he : ∀ i, 0 ≤ e i) :
    (∃ μ : (Fin (n + 1) → A) → ℝ, IsProbDist μ ∧ ∀ i,
      tvDist (pairLift (Pi.single (d i) 1))
        (viewLaw (fun w : Fin (n + 1) → A => (w i, w (i + 1))) μ) ≤ e i) ↔
      (∑ i, d i) = 0 ∨ 1 ≤ ∑ i, e i := by
  refine (offset_repair_iff_weighted (fun i : Fin (n + 1) => i) (fun i => i + 1) d e he).trans ?_
  constructor
  · intro hall
    by_cases hd : ∑ i, d i = 0
    · exact Or.inl hd
    right
    obtain ⟨w, hw⟩ := hall (fun _ => 1) (fun _ => zero_le_one)
    simp only [one_mul] at hw
    have fail : ∃ j, w (j + 1) - w j ≠ d j := by
      by_contra! h
      exact hd ((cyclic_gradient_iff d).mp ⟨w, h⟩)
    obtain ⟨j, hj⟩ := fail
    have atLeast := Finset.single_le_sum (s := Finset.univ)
      (f := fun i => if w (i + 1) - w i ≠ d i then (1 : ℝ) else 0)
      (fun i _ => by split <;> norm_num) (Finset.mem_univ j)
    change (if w (j + 1) - w j ≠ d j then (1 : ℝ) else 0) ≤ _ at atLeast
    rw [if_pos hj] at atLeast
    exact atLeast.trans hw
  · rintro (hd | hbudget) c hc
    · obtain ⟨w, hw⟩ := (cyclic_gradient_iff d).mpr hd
      refine ⟨w, ?_⟩
      simpa only [hw, ne_self_iff_false, if_false, mul_zero, Finset.sum_const_zero] using
        (Finset.sum_nonneg (s := Finset.univ) fun i _ => mul_nonneg (hc i) (he i))
    · obtain ⟨j, _, hmin⟩ := Finset.exists_min_image Finset.univ c Finset.univ_nonempty
      let corrected := fun i => d i - if i = j then ∑ t, d t else 0
      have sums : ∑ i, corrected i = 0 := by simp [corrected, Finset.sum_sub_distrib]
      obtain ⟨w, hw⟩ := (cyclic_gradient_iff corrected).mpr sums
      have cost (i : Fin (n + 1)) : c i * (if w (i + 1) - w i ≠ d i then 1 else 0) ≤
          if i = j then c j else 0 := by
        rw [hw]
        by_cases hij : i = j
        · subst i; simp only [if_true]; split <;> simp [hc]
        · simp [corrected, hij]
      refine ⟨w, (Finset.sum_le_sum (fun i _ => cost i)).trans ?_⟩
      simp only [Finset.sum_ite_eq', Finset.mem_univ, if_true]
      calc c j = c j * 1 := (mul_one _).symm
        _ ≤ c j * ∑ i, e i := mul_le_mul_of_nonneg_left hbudget (hc j)
        _ = ∑ i, c j * e i := Finset.mul_sum _ _ _
        _ ≤ ∑ i, c i * e i := Finset.sum_le_sum
          fun i _ => mul_le_mul_of_nonneg_right (hmin i (Finset.mem_univ _)) (he i)

end DifferenceLawRepair

end StandaloneProofs.CrossFieldBridges.InstitutionalSheafBeliefGluingAndGovernanceAlgebra
