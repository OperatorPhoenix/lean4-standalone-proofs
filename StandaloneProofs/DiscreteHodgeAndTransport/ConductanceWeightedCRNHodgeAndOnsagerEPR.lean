import Mathlib

/-!
# Conductance-Weighted Chemical Reaction Network Hodge Theory & Onsager Entropy Production

A self-contained Lean 4 formalization bridging linear-response Onsager chemical reaction networks
(`J_e = L_e A_e`, `L_e > 0`) to conductance-weighted discrete Hodge theory on finite directed
graphs, proving exact cutset localization and amplification of housekeeping entropy production
rate (EPR):

1. **Onsager Conductance Metric & Weighted Discrete Hodge Decomposition:**
   - Conductance-weighted inner product `⟨ω₁, ω₂⟩_L = ∑ e, L e * ω₁ e * ω₂ e`, squared norm
     `‖ω‖²_L`, linear-response flux `onsagerFlux`, effective affinity `effAffinity`, housekeeping
     EPR `Σ̇_hk(ω, φ) = ‖ω - d₀ φ‖²_L`, and cutset energy `cutsetWeightedEnergy`.
   - Exact Pythagorean EPR split (`weighted_hodge_pythagorean`), Prigogine linear-response minimum
     entropy production principle (`weighted_hodge_min_epr`), existence and uniqueness of the
     conductance-weighted Hodge orthogonal decomposition (`weighted_hodge_decomposition`,
     `weighted_hodge_decomposition_unique`), and the 4-way Wegscheider–Kolmogoroff detailed
     balance characterization (`detailed_balance_iff_harmonic_zero`).
2. **Cutset Localization & Weighted `C_n` False-Equilibrium Amplification:**
   - Main theorem `conductance_weighted_cutset_entropy_amplification`: if a chemical potential
     `φ_supp` exhibits apparent detailed balance on all observed reactions `e ∉ S`, then 100% of
     housekeeping EPR localizes on `S`, obeying the sharp Cauchy–Schwarz localization floor
     `(‖h_L‖²_L)² ≤ (∑ e ∈ S, L e * (h_L e)²) * Σ̇_hk(ω, φ_supp)`, mandatory intersection with the
     harmonic support (`no_apparent_detailed_balance_if_cutset_misses_harmonic`), and strict EPR
     amplification whenever harmonic flux extends outside `S`.
   - Exact conductance-weighted `C_n` NESS harmonic projection (`cycle_weighted_hodge_decomposition`,
     `cycle_weighted_epr_floor`) and single-edge suppressed-reaction false equilibrium
     (`weighted_single_edge_suppressed_reaction_false_equilibrium`) with exact amplification factor
     `L(e*) * ∑ e, (L e)⁻¹`, recovering the uniform `n×` factor (`cycle_weighted_amplification_factor_const`).
3. **Concrete Non-Vacuous 3-Reaction Cycle Witnesses:**
   - Heterogeneous 3-reaction cycle `L = (1, 2, 4)`, `ω = (1, 2, 4)` (`witness3_heterogeneous_crn_cutset_and_cycle`)
     achieving exact `7×` fast-reaction amplification (exceeding uniform `3×`), `(7/4)×` slow-reaction
     amplification, and strict multi-edge cutset `S = {1, 2}` blowup (`28 < 108`).
   - Uniform 3-reaction cycle `L = (1, 1, 1)`, `ω = (1, 1, 1)` (`witness3_uniform_crn_exact_3x`)
     recovering exact `3×` blowup (`9 = 3 * 3`).

## Prior Art & Attribution

- **Provenance Badge:** `Conditional Reduction / Cross-Domain Bridge` +
  `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Lars Onsager (1931)**, *"Reciprocal Relations in Irreversible Processes. I & II"*,
    *Physical Review* 37, pp. 405–426 and 38, pp. 2265–2279 — linear-response flux–affinity
    relation `J = L A` and symmetric conductance metric.
  - **Jürgen Schnakenberg (1976)**, *"Network theory of microscopic and macroscopic behavior of
    master equation systems"*, *Reviews of Modern Physics* 48(4), pp. 571–585 — graph-theoretic
    cycle affinities, detailed balance, and steady-state entropy production rate (EPR).
  - **Beno Eckmann (1944)**, *"Harmonische Funktionen und Randwertaufgaben in einem Komplex"*,
    *Commentarii Mathematici Helvetici* 17, pp. 240–255; and **Lek-Heng Lim (2020)**, *"Hodge
    Laplacians on Graphs"*, *SIAM Review* 62(3), pp. 685–715 — weighted discrete Hodge
    decomposition on graphs.

## Scope & Non-Claims

Applies strictly to the **linear-response** Onsager regime (`J_e = L_e A_e` with fixed positive
edge conductances `L_e > 0`) on finite reaction graphs. Does not formalize nonlinear
far-from-equilibrium mass-action kinetics (`J_e = k_e^+ - k_e^-`, logarithmic
`A_e = log(k_e^+/k_e^-)`) or stochastic chemical master-equation fluctuations.
-/

set_option autoImplicit false

namespace StandaloneProofs.DiscreteHodgeAndTransport.ConductanceWeightedCRNHodgeAndOnsagerEPR

open scoped BigOperators
open Finset

noncomputable section

/-! ## Section 1: Inlined Finite Directed Graph & Weighted Discrete Hodge Primitives -/

section DiscreteHodgePrimitives

/-- A directed multigraph with vertex type `V`, edge type `E`, and incidence maps `src`, `tgt`. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

section Walks

variable {V E : Type*}

/-- Discrete 0-to-1 coboundary (graph gradient): `(d₀ φ)(e) = φ(tgt e) - φ(src e)`. -/
def d0 (G : DirGraph V E) (φ : V → ℝ) (e : E) : ℝ :=
  φ (G.tgt e) - φ (G.src e)

/-- A 1-cochain `ω : E → ℝ` is exact if it is the coboundary of some 0-cochain `φ : V → ℝ`. -/
def IsExact (G : DirGraph V E) (ω : E → ℝ) : Prop :=
  ∃ φ : V → ℝ, ω = d0 G φ

theorem d0_add (G : DirGraph V E) (φ ψ : V → ℝ) :
    d0 G (φ + ψ) = d0 G φ + d0 G ψ := by
  funext e; simp [d0]; ring

theorem d0_sub (G : DirGraph V E) (φ ψ : V → ℝ) :
    d0 G (φ - ψ) = d0 G φ - d0 G ψ := by
  funext e; simp [d0]; ring

theorem d0_smul (G : DirGraph V E) (c : ℝ) (φ : V → ℝ) :
    d0 G (c • φ) = c • d0 G φ := by
  funext e; simp [d0]; ring

/-- Start vertex of an oriented step `(e, dir)`. -/
def stepStart (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.src s.1 else G.tgt s.1

/-- End vertex of an oriented step `(e, dir)`. -/
def stepEnd (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.tgt s.1 else G.src s.1

/-- Reversing the orientation of a single step. -/
def stepRev (s : E × Bool) : E × Bool := (s.1, !s.2)

/-- Signed evaluation of a 1-cochain `ω` on an oriented step. -/
def stepEval (ω : E → ℝ) (s : E × Bool) : ℝ :=
  if s.2 then ω s.1 else -ω s.1

@[simp] theorem stepStart_rev (G : DirGraph V E) (s : E × Bool) :
    stepStart G (stepRev s) = stepEnd G s := by
  cases h : s.2 <;> simp [stepStart, stepEnd, stepRev, h]

@[simp] theorem stepEnd_rev (G : DirGraph V E) (s : E × Bool) :
    stepEnd G (stepRev s) = stepStart G s := by
  cases h : s.2 <;> simp [stepStart, stepEnd, stepRev, h]

@[simp] theorem stepEval_rev (ω : E → ℝ) (s : E × Bool) :
    stepEval ω (stepRev s) = -stepEval ω s := by
  cases h : s.2 <;> simp [stepEval, stepRev, h]

theorem stepEval_d0 (G : DirGraph V E) (φ : V → ℝ) (s : E × Bool) :
    stepEval (d0 G φ) s = φ (stepEnd G s) - φ (stepStart G s) := by
  cases h : s.2 <;> simp [stepEval, stepStart, stepEnd, d0, h]

/-- `IsWalk G u v w` holds when the list of oriented steps `w` forms a walk from `u` to `v`. -/
def IsWalk (G : DirGraph V E) : V → V → List (E × Bool) → Prop
  | u, v, [] => u = v
  | u, v, s :: ws => stepStart G s = u ∧ IsWalk G (stepEnd G s) v ws

/-- Line integral / circulation `∮_w ω` of a 1-cochain `ω` along a walk `w`. -/
def walkSum (ω : E → ℝ) : List (E × Bool) → ℝ
  | [] => 0
  | s :: ws => stepEval ω s + walkSum ω ws

/-- Reversal of an oriented walk. -/
def revWalk (w : List (E × Bool)) : List (E × Bool) :=
  (w.map stepRev).reverse

theorem isWalk_nil (G : DirGraph V E) (u : V) : IsWalk G u u [] := rfl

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

theorem isWalk_rev (G : DirGraph V E) {u v : V} {w : List (E × Bool)}
    (hw : IsWalk G u v w) : IsWalk G v u (revWalk w) := by
  induction w generalizing u with
  | nil => cases hw; rfl
  | cons s ws ih =>
    rcases hw with ⟨hs, hws⟩
    have h1 : IsWalk G v (stepEnd G s) (revWalk ws) := ih hws
    have h2 : IsWalk G (stepEnd G s) u [stepRev s] := by
      refine ⟨stepStart_rev G s, ?_⟩; rw [stepEnd_rev, hs]; rfl
    simpa [revWalk, List.map_cons, List.reverse_cons] using isWalk_append G h1 h2

theorem walkSum_rev (ω : E → ℝ) (w : List (E × Bool)) :
    walkSum ω (revWalk w) = -walkSum ω w := by
  induction w with
  | nil => simp [revWalk, walkSum]
  | cons s ws ih =>
    simp only [revWalk, List.map_cons, List.reverse_cons, walkSum_append, walkSum,
      stepEval_rev, add_zero] at ih ⊢
    linarith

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

/-- Two vertices are reachable if joined by an oriented walk. -/
def Reachable (G : DirGraph V E) (u v : V) : Prop :=
  ∃ w : List (E × Bool), IsWalk G u v w

theorem reachable_equivalence (G : DirGraph V E) : Equivalence (Reachable G) where
  refl u := ⟨[], isWalk_nil G u⟩
  symm := fun ⟨w, hw⟩ => ⟨revWalk w, isWalk_rev G hw⟩
  trans := fun ⟨w₁, h₁⟩ ⟨w₂, h₂⟩ => ⟨w₁ ++ w₂, isWalk_append G h₁ h₂⟩

/-- Discrete Poincaré lemma: a 1-cochain is exact iff every closed oriented walk has zero sum. -/
theorem exact_iff_zero_cycle_residue (G : DirGraph V E) (ω : E → ℝ) :
    IsExact G ω ↔ ∀ (u : V) (γ : List (E × Bool)), IsWalk G u u γ → walkSum ω γ = 0 := by
  constructor
  · rintro ⟨φ, rfl⟩ u γ hγ; exact d0_cycleSum_zero G φ hγ
  · intro hzero
    let S : Setoid V := ⟨Reachable G, reachable_equivalence G⟩
    let root : V → V := fun v => @Quotient.out V S (Quotient.mk S v)
    have hroot_reach : ∀ v : V, Reachable G (root v) v := fun v =>
      @Quotient.exact V S (root v) v (Quotient.out_eq (Quotient.mk S v))
    choose path hpath using hroot_reach
    refine ⟨fun v => walkSum ω (path v), ?_⟩
    funext e
    have hrel : Reachable G (G.src e) (G.tgt e) := ⟨[(e, true)], isWalk_singleton_fwd G e⟩
    have hroot_eq : root (G.src e) = root (G.tgt e) :=
      congrArg (@Quotient.out V S) (Quotient.sound hrel)
    have hwalk_src : IsWalk G (root (G.src e)) (G.src e) (path (G.src e)) := hpath (G.src e)
    have hwalk_tgt : IsWalk G (root (G.src e)) (G.tgt e) (path (G.tgt e)) := by
      simpa only [hroot_eq] using hpath (G.tgt e)
    let γ : List (E × Bool) := path (G.src e) ++ [(e, true)] ++ revWalk (path (G.tgt e))
    have hclosed : IsWalk G (root (G.src e)) (root (G.src e)) γ :=
      isWalk_append G (isWalk_append G hwalk_src (isWalk_singleton_fwd G e)) (isWalk_rev G hwalk_tgt)
    have hsum := hzero (root (G.src e)) γ hclosed
    simp only [γ, walkSum_append, walkSum, stepEval, ↓reduceIte, add_zero, walkSum_rev] at hsum
    dsimp only [d0]; linarith

end Walks

section WeightedInnerAndHodge

variable {V E : Type*} [DecidableEq V] [Fintype V] [Fintype E]

/-- Weighted inner product on 1-cochains: `⟨ω, η⟩_W = ∑ e, W e * ω e * η e`. -/
def inner1 (W : E → ℝ) (ω η : E → ℝ) : ℝ :=
  ∑ e : E, W e * ω e * η e

/-- Weighted `L²` Dirichlet energy of a 1-cochain: `‖ω‖_W² = ∑ e, W e * (ω e)²`. -/
def energy (W : E → ℝ) (ω : E → ℝ) : ℝ :=
  inner1 W ω ω

/-- Weighted divergence (adjoint `d₀*` of coboundary `d₀`) at vertex `v`. -/
def wdiv (G : DirGraph V E) (W : E → ℝ) (η : E → ℝ) (v : V) : ℝ :=
  (∑ e : E, if G.tgt e = v then W e * η e else 0) -
    (∑ e : E, if G.src e = v then W e * η e else 0)

/-- A 1-cochain `h` is weighted harmonic (co-closed / divergence-free) when `wdiv G W h = 0`. -/
def IsHarmonic (G : DirGraph V E) (W : E → ℝ) (h : E → ℝ) : Prop :=
  wdiv G W h = 0

omit [DecidableEq V] [Fintype V] in
theorem inner1_symm (W ω η : E → ℝ) : inner1 W ω η = inner1 W η ω :=
  Finset.sum_congr rfl fun _ _ => by ring

omit [DecidableEq V] [Fintype V] in
theorem inner1_add_left (W ω₁ ω₂ η : E → ℝ) :
    inner1 W (ω₁ + ω₂) η = inner1 W ω₁ η + inner1 W ω₂ η := by
  simp only [inner1, Pi.add_apply, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun _ _ => by ring

omit [DecidableEq V] [Fintype V] in
theorem inner1_add_right (W ω η₁ η₂ : E → ℝ) :
    inner1 W ω (η₁ + η₂) = inner1 W ω η₁ + inner1 W ω η₂ := by
  rw [inner1_symm, inner1_add_left, inner1_symm, inner1_symm W η₂]

omit [DecidableEq V] [Fintype V] in
theorem energy_eq_sum_sq (W ω : E → ℝ) :
    energy W ω = ∑ e : E, W e * (ω e) ^ 2 :=
  Finset.sum_congr rfl fun _ _ => by ring

omit [DecidableEq V] [Fintype V] in
theorem energy_nonneg (W : E → ℝ) (hW : ∀ e, 0 ≤ W e) (ω : E → ℝ) :
    0 ≤ energy W ω := by
  rw [energy_eq_sum_sq]
  exact Finset.sum_nonneg fun e _ => mul_nonneg (hW e) (sq_nonneg (ω e))

omit [DecidableEq V] [Fintype V] in
theorem energy_eq_zero_iff (W : E → ℝ) (hW : ∀ e, 0 < W e) (ω : E → ℝ) :
    energy W ω = 0 ↔ ω = 0 := by
  rw [energy_eq_sum_sq]
  constructor
  · intro hzero
    have hall := (Finset.sum_eq_zero_iff_of_nonneg fun e _ =>
      mul_nonneg (hW e).le (sq_nonneg _)).mp hzero
    funext e
    exact sq_eq_zero_iff.mp
      ((mul_eq_zero.mp (hall e (Finset.mem_univ e))).resolve_left (ne_of_gt (hW e)))
  · rintro rfl; simp

omit [DecidableEq V] [Fintype V] in
theorem energy_pos_of_ne_zero (W : E → ℝ) (hW : ∀ e, 0 < W e) {ω : E → ℝ} (hne : ω ≠ 0) :
    0 < energy W ω :=
  lt_of_le_of_ne (energy_nonneg W (fun e => (hW e).le) ω)
    (Ne.symm (mt (energy_eq_zero_iff W hW ω).mp hne))

omit [DecidableEq V] [Fintype V] in
theorem energy_add_of_ortho (W ω η : E → ℝ) (hortho : inner1 W ω η = 0) :
    energy W (ω + η) = energy W ω + energy W η := by
  unfold energy
  rw [inner1_add_left, inner1_add_right, inner1_add_right, inner1_symm W η ω, hortho]
  ring

theorem inner1_d0_eq_sum_wdiv (G : DirGraph V E) (W : E → ℝ) (φ : V → ℝ) (η : E → ℝ) :
    inner1 W (d0 G φ) η = ∑ v : V, φ v * wdiv G W η v := by
  have hreidx : ∀ f : E → V, (∑ e : E, φ (f e) * (W e * η e)) =
      ∑ v : V, φ v * (∑ e : E, if f e = v then W e * η e else 0) := fun f =>
    calc (∑ e : E, φ (f e) * (W e * η e))
        = ∑ e : E, ∑ v : V, if f e = v then φ v * (W e * η e) else 0 :=
            Finset.sum_congr rfl fun e _ => by simp
      _ = ∑ v : V, ∑ e : E, if f e = v then φ v * (W e * η e) else 0 := Finset.sum_comm
      _ = ∑ v : V, φ v * (∑ e : E, if f e = v then W e * η e else 0) :=
            Finset.sum_congr rfl fun v _ => by
              rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun e _ => by split_ifs <;> ring
  have hlhs : inner1 W (d0 G φ) η =
      (∑ e : E, φ (G.tgt e) * (W e * η e)) - (∑ e : E, φ (G.src e) * (W e * η e)) := by
    unfold inner1 d0; rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hlhs, hreidx G.tgt, hreidx G.src, ← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun _ _ => by unfold wdiv; ring

theorem inner_exact_harmonic_zero (G : DirGraph V E) (W : E → ℝ) (φ : V → ℝ) {h : E → ℝ}
    (hh : IsHarmonic G W h) :
    inner1 W (d0 G φ) h = 0 := by
  rw [inner1_d0_eq_sum_wdiv, hh]; simp

theorem isHarmonic_iff_ortho_d0 (G : DirGraph V E) (W : E → ℝ) (h : E → ℝ) :
    IsHarmonic G W h ↔ ∀ φ : V → ℝ, inner1 W (d0 G φ) h = 0 := by
  constructor
  · intro hh φ; exact inner_exact_harmonic_zero G W φ hh
  · intro hortho
    funext v
    have hv := hortho (fun u => if u = v then 1 else 0)
    rw [inner1_d0_eq_sum_wdiv] at hv; simpa using hv

theorem energy_hodge_split (G : DirGraph V E) (W : E → ℝ) (φ : V → ℝ) {h : E → ℝ}
    (hh : IsHarmonic G W h) :
    energy W (d0 G φ + h) = energy W (d0 G φ) + energy W h :=
  energy_add_of_ortho W (d0 G φ) h (inner_exact_harmonic_zero G W φ hh)

theorem hodge_decomposition_unique (G : DirGraph V E) (W : E → ℝ) (hW : ∀ e, 0 < W e)
    {ω : E → ℝ} {φ₁ φ₂ : V → ℝ} {h₁ h₂ : E → ℝ}
    (h1 : ω = d0 G φ₁ + h₁) (hh₁ : IsHarmonic G W h₁)
    (h2 : ω = d0 G φ₂ + h₂) (hh₂ : IsHarmonic G W h₂) :
    d0 G φ₁ = d0 G φ₂ ∧ h₁ = h₂ := by
  have hdiff : h₁ - h₂ = d0 G (φ₂ - φ₁) := by
    rw [d0_sub]; funext e
    have he := congrFun (h1.symm.trans h2) e
    simp only [Pi.add_apply, Pi.sub_apply] at he ⊢; linarith
  have hharm : IsHarmonic G W (h₁ - h₂) := by
    rw [isHarmonic_iff_ortho_d0]; intro ψ
    have hsub : inner1 W (d0 G ψ) (h₁ - h₂) = inner1 W (d0 G ψ) h₁ - inner1 W (d0 G ψ) h₂ := by
      simp only [inner1, Pi.sub_apply, ← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl fun _ _ => by ring
    rw [hsub, inner_exact_harmonic_zero G W ψ hh₁, inner_exact_harmonic_zero G W ψ hh₂, sub_self]
  have henergy : energy W (h₁ - h₂) = 0 := by
    change inner1 W (h₁ - h₂) (h₁ - h₂) = 0
    rw [hdiff]; exact inner_exact_harmonic_zero G W (φ₂ - φ₁) (hdiff ▸ hharm)
  have hheq : h₁ = h₂ := sub_eq_zero.mp ((energy_eq_zero_iff W hW _).mp henergy)
  exact ⟨add_right_cancel (hheq ▸ h1.symm.trans h2), hheq⟩

theorem hodge_decomposition (G : DirGraph V E) (W : E → ℝ) (hW : ∀ e, 0 < W e) (ω : E → ℝ) :
    ∃ (φ : V → ℝ) (h : E → ℝ),
      ω = d0 G φ + h ∧
      IsHarmonic G W h ∧
      inner1 W (d0 G φ) h = 0 ∧
      energy W ω = energy W (d0 G φ) + energy W h := by
  let s : E → ℝ := fun e => Real.sqrt (W e)
  have hs_ne : ∀ e, s e ≠ 0 := fun e => ne_of_gt (Real.sqrt_pos.mpr (hW e))
  have hs_sq : ∀ e, s e * s e = W e := fun e => Real.mul_self_sqrt (hW e).le
  let L : (V → ℝ) →ₗ[ℝ] EuclideanSpace ℝ E :=
    { toFun := fun φ => (EuclideanSpace.equiv E ℝ).symm (fun e => s e * d0 G φ e)
      map_add' := fun _ _ => by ext e; simp [d0_add, mul_add]
      map_smul' := fun _ _ => by ext e; simp [d0_smul]; ring }
  let K : Submodule ℝ (EuclideanSpace ℝ E) := LinearMap.range L
  let y : EuclideanSpace ℝ E := (EuclideanSpace.equiv E ℝ).symm (fun e => s e * ω e)
  have hmem_sup : y ∈ K ⊔ Kᗮ := by rw [K.sup_orthogonal_of_hasOrthogonalProjection]; trivial
  rcases Submodule.mem_sup.mp hmem_sup with ⟨p, ⟨φ, hφ⟩, q, hq_ortho, hpq⟩
  let h : E → ℝ := fun e => q e / s e
  have hdecomp : ω = d0 G φ + h := by
    funext e
    have hpqe : p e + q e = s e * ω e := congrArg (fun z : EuclideanSpace ℝ E => z e) hpq
    have hpe : p e = s e * d0 G φ e := by
      simpa [L] using congrArg (fun z : EuclideanSpace ℝ E => z e) hφ.symm
    have hqe : q e = s e * ω e - s e * d0 G φ e := by linarith
    simp only [Pi.add_apply, h, hqe]; field_simp [hs_ne e]; ring
  have hharm : IsHarmonic G W h := by
    rw [isHarmonic_iff_ortho_d0]; intro ψ
    have hinner : inner ℝ (L ψ) q = 0 := by
      simpa [real_inner_comm] using (Submodule.mem_orthogonal K q).mp hq_ortho (L ψ) ⟨ψ, rfl⟩
    have hcalc : inner1 W (d0 G ψ) h = inner ℝ (L ψ) q := by
      rw [EuclideanSpace.inner_eq_star_dotProduct]
      simp only [dotProduct, star_trivial, inner1]
      refine Finset.sum_congr rfl fun e _ => ?_
      change W e * d0 G ψ e * (q e / s e) = q e * (s e * d0 G ψ e)
      rw [← hs_sq e]; field_simp [hs_ne e]
    rw [hcalc, hinner]
  exact ⟨φ, h, hdecomp, hharm, inner_exact_harmonic_zero G W φ hharm,
    by rw [hdecomp]; exact energy_hodge_split G W φ hharm⟩

theorem hodge_min_l2 (G : DirGraph V E) (W : E → ℝ) (hW : ∀ e, 0 < W e)
    {ω : E → ℝ} {φ : V → ℝ} {h : E → ℝ}
    (hdecomp : ω = d0 G φ + h) (hh : IsHarmonic G W h) (ψ : V → ℝ) :
    energy W (ω - d0 G ψ) = energy W h + energy W (d0 G (φ - ψ)) ∧
    energy W h ≤ energy W (ω - d0 G ψ) ∧
    (energy W (ω - d0 G ψ) = energy W h ↔ d0 G ψ = d0 G φ) := by
  have hrew : ω - d0 G ψ = d0 G (φ - ψ) + h := by
    rw [hdecomp, d0_sub]; funext e; simp only [Pi.add_apply, Pi.sub_apply]; ring
  have hsplit : energy W (ω - d0 G ψ) = energy W (d0 G (φ - ψ)) + energy W h :=
    hrew ▸ energy_hodge_split G W (φ - ψ) hh
  have hnonneg : 0 ≤ energy W (d0 G (φ - ψ)) := energy_nonneg W (fun e => (hW e).le) _
  refine ⟨by linarith, by linarith, ⟨fun heq => ?_, fun heq => ?_⟩⟩
  · have hd0z : d0 G (φ - ψ) = 0 := (energy_eq_zero_iff W hW _).mp (by linarith)
    rw [d0_sub] at hd0z; exact (sub_eq_zero.mp hd0z).symm
  · have hd0z : d0 G (φ - ψ) = 0 := by rw [d0_sub, heq, sub_self]
    rw [hsplit, hd0z, (energy_eq_zero_iff W hW 0).mpr rfl, zero_add]

end WeightedInnerAndHodge

section CycleGraphPrimitives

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
    have hprev : IsWalk (cycleGraph n hn) ⟨0, hn⟩ ⟨k, hlt⟩ (cyclePathTo n hn k (Nat.le_of_succ_le hk)) := by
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

/-- Every coboundary `d₀ φ` on the `n`-cycle sums to `0`. -/
theorem cycle_d0_sum_zero {n : ℕ} (hn : 0 < n) (φ : Fin n → ℝ) :
    ∑ e : Fin n, d0 (cycleGraph n hn) φ e = 0 := by
  rw [← cycleWalk_walkSum hn]
  exact d0_cycleSum_zero (cycleGraph n hn) φ (cycleWalk_isWalk hn)

/-- Exactness on `C_n`: a 1-cochain is exact iff its cycle sum vanishes. -/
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

/-- Dissipative edge residual `D_diss(e) = C(e) + d₀ Φ(e)`. -/
def dissipation {V E : Type*} (G : DirGraph V E) (C : E → ℝ) (Φ : V → ℝ) (e : E) : ℝ :=
  C e + d0 G Φ e

/-- Cyclic distance along `cycleGraph n hn` starting at `cycNext hn eStar`. -/
def cycDist {n : ℕ} (eStar v : Fin n) : ℕ :=
  (v.val + n - (eStar.val + 1) % n) % n

theorem cycDist_lt {n : ℕ} (eStar v : Fin n) :
    cycDist eStar v < n :=
  Nat.mod_lt _ (Nat.zero_lt_of_lt eStar.isLt)

theorem cycDist_cycNext_of_ne {n : ℕ} (hn : 0 < n) (eStar e : Fin n) (hne : e ≠ eStar) :
    cycDist eStar (cycNext hn e) = cycDist eStar e + 1 := by
  have hne_val : e.val ≠ eStar.val := fun h => hne (Fin.ext h)
  have he := e.isLt
  have hs := eStar.isLt
  unfold cycDist cycNext
  dsimp only
  by_cases h1 : eStar.val + 1 < n <;> by_cases h2 : e.val + 1 < n
  · rw [Nat.mod_eq_of_lt h1, Nat.mod_eq_of_lt h2]
    by_cases hcmp : e.val < eStar.val
    · have ha : e.val + 1 + n - (eStar.val + 1) < n := by omega
      have hb : e.val + n - (eStar.val + 1) < n := by omega
      rw [Nat.mod_eq_of_lt ha, Nat.mod_eq_of_lt hb]; omega
    · have ha : e.val + 1 + n - (eStar.val + 1) = (e.val - eStar.val) + n := by omega
      have hb : e.val + n - (eStar.val + 1) = (e.val - eStar.val - 1) + n := by omega
      rw [ha, hb, Nat.add_mod_right, Nat.add_mod_right,
        Nat.mod_eq_of_lt (by omega), Nat.mod_eq_of_lt (by omega)]
      omega
  · have he_eq : e.val + 1 = n := by omega
    rw [Nat.mod_eq_of_lt h1, he_eq, Nat.mod_self]
    have ha : 0 + n - (eStar.val + 1) < n := by omega
    have hb : e.val + n - (eStar.val + 1) = (e.val - eStar.val - 1) + n := by omega
    rw [Nat.mod_eq_of_lt ha, hb, Nat.add_mod_right, Nat.mod_eq_of_lt (by omega)]
    omega
  · have hs_eq : eStar.val + 1 = n := by omega
    rw [hs_eq, Nat.mod_self, Nat.mod_eq_of_lt h2, Nat.sub_zero, Nat.sub_zero]
    rw [Nat.add_mod_right, Nat.add_mod_right, Nat.mod_eq_of_lt h2, Nat.mod_eq_of_lt he]
  · omega

/-- Cyclic reindexing equivalence `Fin n ≃ Fin n` starting at `cycNext hn eStar`. -/
def cycShift {n : ℕ} (hn : 0 < n) (eStar : Fin n) : Fin n ≃ Fin n where
  toFun j := ⟨((eStar.val + 1) + j.val) % n, Nat.mod_lt _ hn⟩
  invFun v := ⟨cycDist eStar v, cycDist_lt eStar v⟩
  left_inv j := by
    apply Fin.ext
    dsimp only [cycDist]
    have hj := j.isLt
    have hs := eStar.isLt
    by_cases h1 : eStar.val + 1 < n
    · rw [Nat.mod_eq_of_lt h1]
      by_cases h2 : eStar.val + 1 + j.val < n
      · rw [Nat.mod_eq_of_lt h2]
        have hsub : eStar.val + 1 + j.val + n - (eStar.val + 1) = j.val + n := by omega
        rw [hsub, Nat.add_mod_right, Nat.mod_eq_of_lt hj]
      · have hmod : (eStar.val + 1 + j.val) % n = eStar.val + 1 + j.val - n := by
          have hsplit : eStar.val + 1 + j.val = (eStar.val + 1 + j.val - n) + n := by omega
          conv_lhs => rw [hsplit]
          rw [Nat.add_mod_right, Nat.mod_eq_of_lt (by omega)]
        rw [hmod]
        have hsub : eStar.val + 1 + j.val - n + n - (eStar.val + 1) = j.val := by omega
        rw [hsub, Nat.mod_eq_of_lt hj]
    · have hs_eq : eStar.val + 1 = n := by omega
      rw [hs_eq, Nat.mod_self, Nat.sub_zero, Nat.add_comm n j.val, Nat.add_mod_right,
        Nat.add_mod_right, Nat.mod_eq_of_lt hj, Nat.mod_eq_of_lt hj]
  right_inv v := by
    apply Fin.ext
    dsimp only [cycDist]
    have hv := v.isLt
    have hs := eStar.isLt
    by_cases h1 : eStar.val + 1 < n
    · rw [Nat.mod_eq_of_lt h1]
      by_cases hcmp : v.val < eStar.val + 1
      · have hb : v.val + n - (eStar.val + 1) < n := by omega
        rw [Nat.mod_eq_of_lt hb]
        have hadd : eStar.val + 1 + (v.val + n - (eStar.val + 1)) = v.val + n := by omega
        rw [hadd, Nat.add_mod_right, Nat.mod_eq_of_lt hv]
      · have hb : v.val + n - (eStar.val + 1) = (v.val - (eStar.val + 1)) + n := by omega
        have hlt : v.val - (eStar.val + 1) < n := by omega
        rw [hb, Nat.add_mod_right, Nat.mod_eq_of_lt hlt]
        have hadd : eStar.val + 1 + (v.val - (eStar.val + 1)) = v.val := by omega
        rw [hadd, Nat.mod_eq_of_lt hv]
    · have hs_eq : eStar.val + 1 = n := by omega
      rw [hs_eq, Nat.mod_self, Nat.sub_zero, Nat.add_mod_right, Nat.mod_eq_of_lt hv,
        Nat.add_comm n v.val, Nat.add_mod_right, Nat.mod_eq_of_lt hv]

/-- Constructive false-equilibrium gauge potential on `cycleGraph n hn` after silencing `eStar`. -/
def suppressedEdgePotential {n : ℕ} (hn : 0 < n) (C : Fin n → ℝ) (eStar : Fin n) (v : Fin n) : ℝ :=
  - ∑ j : Fin (cycDist eStar v), C (cycShift hn eStar ⟨j.val, lt_trans j.isLt (cycDist_lt eStar v)⟩)

theorem suppressed_edge_false_equilibrium {n : ℕ} (hn : 0 < n) (C : Fin n → ℝ) (eStar : Fin n) :
    (∀ e : Fin n, e ≠ eStar →
      dissipation (cycleGraph n hn) C (suppressedEdgePotential hn C eStar) e = 0) ∧
    dissipation (cycleGraph n hn) C (suppressedEdgePotential hn C eStar) eStar =
      ∑ e : Fin n, C e := by
  have hsum_cast : ∀ (m₁ m₂ : ℕ) (hm : m₁ = m₂) (hm₁ : m₁ ≤ n) (hm₂ : m₂ ≤ n),
      (∑ j : Fin m₁, C (cycShift hn eStar ⟨j.val, lt_of_lt_of_le j.isLt hm₁⟩)) =
        ∑ j : Fin m₂, C (cycShift hn eStar ⟨j.val, lt_of_lt_of_le j.isLt hm₂⟩) := by
    intro m₁ m₂ hm _ _; subst hm; rfl
  have hobs : ∀ e : Fin n, e ≠ eStar →
      dissipation (cycleGraph n hn) C (suppressedEdgePotential hn C eStar) e = 0 := by
    intro e hne
    unfold dissipation d0 cycleGraph suppressedEdgePotential
    dsimp only [id]
    have hstep : cycDist eStar (cycNext hn e) = cycDist eStar e + 1 :=
      cycDist_cycNext_of_ne hn eStar e hne
    have hle1 : cycDist eStar e + 1 ≤ n := by
      have := cycDist_lt eStar (cycNext hn e); omega
    have hrew := hsum_cast (cycDist eStar (cycNext hn e)) (cycDist eStar e + 1) hstep
      (cycDist_lt eStar (cycNext hn e)).le hle1
    rw [hrew, Fin.sum_univ_castSucc]
    have hlast : cycShift hn eStar ⟨cycDist eStar e, cycDist_lt eStar e⟩ = e :=
      (cycShift hn eStar).apply_symm_apply e
    simp only [Fin.val_castSucc, Fin.val_last, hlast]
    have hsum_same :
        (∑ x : Fin (cycDist eStar e),
            C (cycShift hn eStar ⟨x.val, lt_of_lt_of_le (Nat.lt_succ_of_lt x.isLt) hle1⟩)) =
          ∑ j : Fin (cycDist eStar e),
            C (cycShift hn eStar ⟨j.val, lt_trans j.isLt (cycDist_lt eStar e)⟩) := rfl
    rw [hsum_same]
    have hzero : ∀ a b : ℝ, a + (-(b + a) - -b) = 0 := fun a b => by ring
    exact hzero _ _
  refine ⟨hobs, ?_⟩
  have htot : ∑ e : Fin n, dissipation (cycleGraph n hn) C (suppressedEdgePotential hn C eStar) e =
      ∑ e : Fin n, C e := by
    have hfn : dissipation (cycleGraph n hn) C (suppressedEdgePotential hn C eStar) =
        C + d0 (cycleGraph n hn) (suppressedEdgePotential hn C eStar) := rfl
    rw [hfn]
    simp only [Pi.add_apply, Finset.sum_add_distrib, cycle_d0_sum_zero hn, add_zero]
  have hsplit := Finset.add_sum_erase Finset.univ
    (fun e : Fin n => dissipation (cycleGraph n hn) C (suppressedEdgePotential hn C eStar) e)
    (Finset.mem_univ eStar)
  have herase : ∑ e ∈ Finset.univ.erase eStar,
      dissipation (cycleGraph n hn) C (suppressedEdgePotential hn C eStar) e = 0 :=
    Finset.sum_eq_zero fun e he => hobs e (Finset.ne_of_mem_erase he)
  linarith

theorem suppressed_edge_dissipation_uniquely_forced {n : ℕ} (hn : 0 < n) (C : Fin n → ℝ)
    (eStar : Fin n) {Φ : Fin n → ℝ}
    (hobs : ∀ e : Fin n, e ≠ eStar → dissipation (cycleGraph n hn) C Φ e = 0) :
    dissipation (cycleGraph n hn) C Φ eStar = ∑ e : Fin n, C e := by
  have htot : ∑ e : Fin n, dissipation (cycleGraph n hn) C Φ e = ∑ e : Fin n, C e := by
    have hfn : dissipation (cycleGraph n hn) C Φ = C + d0 (cycleGraph n hn) Φ := rfl
    rw [hfn]
    simp only [Pi.add_apply, Finset.sum_add_distrib, cycle_d0_sum_zero hn, add_zero]
  have hsplit := Finset.add_sum_erase Finset.univ
    (fun e : Fin n => dissipation (cycleGraph n hn) C Φ e) (Finset.mem_univ eStar)
  have herase : ∑ e ∈ Finset.univ.erase eStar, dissipation (cycleGraph n hn) C Φ e = 0 :=
    Finset.sum_eq_zero fun e he => hobs e (Finset.ne_of_mem_erase he)
  linarith

end CycleGraphPrimitives

end DiscreteHodgePrimitives

/-! ## Section 2: Onsager Conductance Metric, Weighted Hodge Decomposition & Detailed Balance -/

section OnsagerMetric

variable {V E : Type*} [Fintype E]

/-- Onsager conductance-weighted `C¹` inner product:
`⟨ω₁, ω₂⟩_L := ∑ e, L e * ω₁ e * ω₂ e`. -/
def onsagerInner (L : E → ℝ) (ω₁ ω₂ : E → ℝ) : ℝ :=
  ∑ e : E, L e * ω₁ e * ω₂ e

/-- Onsager conductance-weighted squared `C¹` norm:
`‖ω‖²_L := ∑ e, L e * (ω e)²`. -/
def onsagerNormSq (L : E → ℝ) (ω : E → ℝ) : ℝ :=
  ∑ e : E, L e * (ω e) ^ 2

/-- Linear-response Onsager reaction flux `J_e = L_e A_e`. -/
def onsagerFlux (L : E → ℝ) (A : E → ℝ) (e : E) : ℝ :=
  L e * A e

/-- Effective net reaction affinity `A_e(ω, φ) = ω_e - (d₀ φ)_e`. -/
def effAffinity (G : DirGraph V E) (ω : E → ℝ) (φ : V → ℝ) (e : E) : ℝ :=
  ω e - d0 G φ e

/-- Linear-response housekeeping entropy production rate:
`Σ̇_hk(ω, φ) := ‖ω - d₀ φ‖²_L = ∑ e, L e * (ω e - d₀ φ e)²`. -/
def housekeepingEPR (G : DirGraph V E) (L : E → ℝ) (ω : E → ℝ) (φ : V → ℝ) : ℝ :=
  onsagerNormSq L (ω - d0 G φ)

/-- Conductance-weighted squared energy of a 1-cochain `ω` restricted to reaction cutset `S`:
`∑ e ∈ S, L e * (ω e)²`. -/
def cutsetWeightedEnergy (L : E → ℝ) (S : Finset E) (ω : E → ℝ) : ℝ :=
  ∑ e ∈ S, L e * (ω e) ^ 2

theorem onsagerInner_eq_inner1 (L ω₁ ω₂ : E → ℝ) :
    onsagerInner L ω₁ ω₂ = inner1 L ω₁ ω₂ := rfl

theorem onsagerNormSq_eq_onsagerInner (L ω : E → ℝ) :
    onsagerNormSq L ω = onsagerInner L ω ω :=
  Finset.sum_congr rfl fun _ _ => by ring

theorem onsagerNormSq_eq_energy (L ω : E → ℝ) :
    onsagerNormSq L ω = energy L ω := by
  rw [energy_eq_sum_sq]; rfl

theorem housekeepingEPR_eq_flux_affinity (G : DirGraph V E) (L : E → ℝ) (ω : E → ℝ) (φ : V → ℝ) :
    housekeepingEPR G L ω φ =
      ∑ e : E, onsagerFlux L (effAffinity G ω φ) e * effAffinity G ω φ e :=
  Finset.sum_congr rfl fun _ _ => by simp only [onsagerFlux, effAffinity, Pi.sub_apply]; ring

theorem onsagerInner_symm (L ω₁ ω₂ : E → ℝ) :
    onsagerInner L ω₁ ω₂ = onsagerInner L ω₂ ω₁ :=
  inner1_symm L ω₁ ω₂

theorem onsagerInner_add_left (L ω₁ ω₂ η : E → ℝ) :
    onsagerInner L (ω₁ + ω₂) η = onsagerInner L ω₁ η + onsagerInner L ω₂ η :=
  inner1_add_left L ω₁ ω₂ η

theorem onsagerInner_add_right (L ω η₁ η₂ : E → ℝ) :
    onsagerInner L ω (η₁ + η₂) = onsagerInner L ω η₁ + onsagerInner L ω η₂ :=
  inner1_add_right L ω η₁ η₂

theorem onsagerNormSq_nonneg {L : E → ℝ} (hL : ∀ e, 0 ≤ L e) (ω : E → ℝ) :
    0 ≤ onsagerNormSq L ω := by
  rw [onsagerNormSq_eq_energy]; exact energy_nonneg L hL ω

theorem onsagerNormSq_eq_zero_iff {L : E → ℝ} (hL : ∀ e, 0 < L e) (ω : E → ℝ) :
    onsagerNormSq L ω = 0 ↔ ω = 0 := by
  rw [onsagerNormSq_eq_energy]; exact energy_eq_zero_iff L hL ω

theorem onsagerNormSq_pos_of_ne_zero {L : E → ℝ} (hL : ∀ e, 0 < L e) {ω : E → ℝ} (hne : ω ≠ 0) :
    0 < onsagerNormSq L ω := by
  rw [onsagerNormSq_eq_energy]; exact energy_pos_of_ne_zero L hL hne

theorem housekeepingEPR_nonneg (G : DirGraph V E) {L : E → ℝ} (hL : ∀ e, 0 ≤ L e)
    (ω : E → ℝ) (φ : V → ℝ) :
    0 ≤ housekeepingEPR G L ω φ :=
  onsagerNormSq_nonneg hL _

omit [Fintype E] in
theorem cutsetWeightedEnergy_nonneg {L : E → ℝ} (hL : ∀ e, 0 ≤ L e) (S : Finset E) (ω : E → ℝ) :
    0 ≤ cutsetWeightedEnergy L S ω :=
  Finset.sum_nonneg fun e _ => mul_nonneg (hL e) (sq_nonneg (ω e))

theorem cutsetWeightedEnergy_le_onsagerNormSq {L : E → ℝ} (hL : ∀ e, 0 ≤ L e)
    (S : Finset E) (ω : E → ℝ) :
    cutsetWeightedEnergy L S ω ≤ onsagerNormSq L ω :=
  Finset.sum_le_univ_sum_of_nonneg fun e => mul_nonneg (hL e) (sq_nonneg (ω e))

/-- If `ω` carries any nonzero value outside cutset `S`, then the cutset energy is strictly smaller
than the full Onsager squared norm. -/
theorem cutsetWeightedEnergy_lt_onsagerNormSq_of_outside_ne_zero [DecidableEq E]
    {L : E → ℝ} (hL : ∀ e, 0 < L e) (S : Finset E) {ω : E → ℝ}
    (hout : ∃ e : E, e ∉ S ∧ ω e ≠ 0) :
    cutsetWeightedEnergy L S ω < onsagerNormSq L ω := by
  rcases hout with ⟨e₀, he₀_not, he₀_ne⟩
  have hpos : 0 < L e₀ * (ω e₀) ^ 2 := mul_pos (hL e₀) (sq_pos_of_ne_zero he₀_ne)
  have hsub : S ⊆ Finset.univ.erase e₀ := fun e he =>
    Finset.mem_erase.mpr ⟨fun h => he₀_not (h ▸ he), Finset.mem_univ e⟩
  have hle : cutsetWeightedEnergy L S ω ≤ ∑ e ∈ Finset.univ.erase e₀, L e * (ω e) ^ 2 :=
    Finset.sum_le_sum_of_subset_of_nonneg hsub fun e _ _ => mul_nonneg (hL e).le (sq_nonneg (ω e))
  have hsplit := Finset.add_sum_erase Finset.univ (fun e : E => L e * (ω e) ^ 2) (Finset.mem_univ e₀)
  unfold onsagerNormSq; linarith

end OnsagerMetric

section WeightedHodge

variable {V E : Type*} [DecidableEq V] [Fintype V] [Fintype E]

/-- **Exact Pythagorean Identity for Linear-Response Housekeeping EPR:**
If `ω = d₀ φ_L + h_L` with `h_L` Onsager-harmonic (`IsHarmonic G L h_L`), then for every
chemical potential `φ : V → ℝ`:
`Σ̇_hk(ω, φ) = ‖h_L‖²_L + ‖d₀ (φ_L - φ)‖²_L`. -/
theorem weighted_hodge_pythagorean (G : DirGraph V E) (L : E → ℝ)
    {ω : E → ℝ} {φ_L : V → ℝ} {h_L : E → ℝ}
    (hdecomp : ω = d0 G φ_L + h_L) (hh : IsHarmonic G L h_L) (φ : V → ℝ) :
    housekeepingEPR G L ω φ = onsagerNormSq L h_L + onsagerNormSq L (d0 G (φ_L - φ)) := by
  unfold housekeepingEPR
  rw [onsagerNormSq_eq_energy, onsagerNormSq_eq_energy, onsagerNormSq_eq_energy,
    show ω - d0 G φ = d0 G (φ_L - φ) + h_L by
      rw [hdecomp, d0_sub]; funext e; simp only [Pi.add_apply, Pi.sub_apply]; ring,
    energy_hodge_split G L (φ_L - φ) hh, add_comm]

/-- **Prigogine Linear-Response Minimum Entropy Production Principle:**
Given `ω = d₀ φ_L + h_L` with `h_L` Onsager-harmonic and `L > 0`, every chemical potential `φ`
satisfies `‖h_L‖²_L ≤ Σ̇_hk(ω, φ)`, with equality iff `d₀ φ = d₀ φ_L`. -/
theorem weighted_hodge_min_epr (G : DirGraph V E) {L : E → ℝ} (hL : ∀ e, 0 < L e)
    {ω : E → ℝ} {φ_L : V → ℝ} {h_L : E → ℝ}
    (hdecomp : ω = d0 G φ_L + h_L) (hh : IsHarmonic G L h_L) (φ : V → ℝ) :
    housekeepingEPR G L ω φ = onsagerNormSq L h_L + onsagerNormSq L (d0 G (φ_L - φ)) ∧
    onsagerNormSq L h_L ≤ housekeepingEPR G L ω φ ∧
    (housekeepingEPR G L ω φ = onsagerNormSq L h_L ↔ d0 G φ = d0 G φ_L) := by
  unfold housekeepingEPR
  rw [onsagerNormSq_eq_energy, onsagerNormSq_eq_energy, onsagerNormSq_eq_energy]
  exact hodge_min_l2 G L hL hdecomp hh φ

/-- **Conductance-Weighted Discrete Hodge Orthogonal Decomposition:**
On any finite directed reaction network `G` with strictly positive Onsager conductances `L > 0`,
every bare affinity 1-cochain `ω` decomposes as `ω = d₀ φ_L + h_L` with Kirchhoff-conserving
harmonic part `h_L`, Onsager orthogonality, Pythagorean EPR split, and global minimum-EPR
optimality. -/
theorem weighted_hodge_decomposition (G : DirGraph V E) {L : E → ℝ} (hL : ∀ e, 0 < L e)
    (ω : E → ℝ) :
    ∃ (φ_L : V → ℝ) (h_L : E → ℝ),
      ω = d0 G φ_L + h_L ∧
      IsHarmonic G L h_L ∧
      (∀ ψ : V → ℝ, onsagerInner L (d0 G ψ) h_L = 0) ∧
      onsagerNormSq L ω = onsagerNormSq L (d0 G φ_L) + onsagerNormSq L h_L ∧
      (∀ φ : V → ℝ,
        housekeepingEPR G L ω φ = onsagerNormSq L h_L + onsagerNormSq L (d0 G (φ_L - φ))) ∧
      (∀ φ : V → ℝ,
        onsagerNormSq L h_L ≤ housekeepingEPR G L ω φ ∧
        (housekeepingEPR G L ω φ = onsagerNormSq L h_L ↔ d0 G φ = d0 G φ_L)) := by
  rcases hodge_decomposition G L hL ω with ⟨φ_L, h_L, hdecomp, hharm, _, hsplit⟩
  refine ⟨φ_L, h_L, hdecomp, hharm, fun ψ => inner_exact_harmonic_zero G L ψ hharm, ?_,
    fun φ => weighted_hodge_pythagorean G L hdecomp hharm φ,
    fun φ => ⟨(weighted_hodge_min_epr G hL hdecomp hharm φ).2.1,
              (weighted_hodge_min_epr G hL hdecomp hharm φ).2.2⟩⟩
  rw [onsagerNormSq_eq_energy, onsagerNormSq_eq_energy, onsagerNormSq_eq_energy]; exact hsplit

/-- Uniqueness of the conductance-weighted Hodge decomposition components `d₀ φ_L` and `h_L`. -/
theorem weighted_hodge_decomposition_unique (G : DirGraph V E) {L : E → ℝ} (hL : ∀ e, 0 < L e)
    {ω : E → ℝ} {φ₁ φ₂ : V → ℝ} {h₁ h₂ : E → ℝ}
    (h1 : ω = d0 G φ₁ + h₁) (hh₁ : IsHarmonic G L h₁)
    (h2 : ω = d0 G φ₂ + h₂) (hh₂ : IsHarmonic G L h₂) :
    d0 G φ₁ = d0 G φ₂ ∧ h₁ = h₂ :=
  hodge_decomposition_unique G L hL h1 hh₁ h2 hh₂

/-- **4-Way Exact Detailed Balance Characterization (Wegscheider / Kolmogoroff Cycle Criterion):**
Exact detailed balance, exactness of bare affinities, zero cycle affinity around every closed
walk, and vanishing Onsager-harmonic component are all equivalent. -/
theorem detailed_balance_iff_harmonic_zero (G : DirGraph V E) {L : E → ℝ} (hL : ∀ e, 0 < L e)
    (ω : E → ℝ) :
    ((∃ φ : V → ℝ, housekeepingEPR G L ω φ = 0) ↔ IsExact G ω) ∧
    (IsExact G ω ↔ ∀ (u : V) (γ : List (E × Bool)), IsWalk G u u γ → walkSum ω γ = 0) ∧
    (IsExact G ω ↔ ∀ (φ_L : V → ℝ) (h_L : E → ℝ),
      ω = d0 G φ_L + h_L → IsHarmonic G L h_L → h_L = 0) := by
  refine ⟨⟨fun ⟨φ, h0⟩ => ⟨φ, sub_eq_zero.mp ((onsagerNormSq_eq_zero_iff hL _).mp h0)⟩,
      fun ⟨φ, hφ⟩ => ⟨φ, by unfold housekeepingEPR; rw [hφ, sub_self]; exact (onsagerNormSq_eq_zero_iff hL 0).mpr rfl⟩⟩,
    exact_iff_zero_cycle_residue G ω,
    ⟨fun ⟨ψ, hψ⟩ φ_L h_L hdecomp hh =>
      (weighted_hodge_decomposition_unique G hL (hψ ▸ hdecomp) hh
        (show d0 G ψ = d0 G ψ + 0 by simp) (by funext v; simp [wdiv])).2,
     fun hall => by
      rcases weighted_hodge_decomposition G hL ω with ⟨φ_L, h_L, hdecomp, hh, _, _, _, _⟩
      exact ⟨φ_L, by rw [hdecomp, hall φ_L h_L hdecomp hh, add_zero]⟩⟩⟩

end WeightedHodge

/-! ## Section 3: Cutset Localization & Weighted `C_n` False-Equilibrium Amplification -/

section CutsetLocalization

variable {V E : Type*} [DecidableEq V] [Fintype V] [Fintype E]

/-- **Main Theorem (Conductance-Weighted Cutset Localization of Hidden Housekeeping EPR):**
For any finite directed reaction network `G`, strictly positive Onsager conductances `L > 0`,
suppressed reaction cutset `S : Finset E`, conductance-weighted Hodge decomposition
`ω = d₀ φ_L + h_L` (`IsHarmonic G L h_L`), and chemical potential `φ_supp` exhibiting apparent
detailed balance outside `S` (`∀ e ∉ S, (ω - d₀ φ_supp) e = 0`):
1. 100% of housekeeping EPR localizes on `S`;
2. Sharp Cauchy–Schwarz localization floor `(‖h_L‖²_L)² ≤ (∑ e ∈ S, L e * (h_L e)²) * Σ̇_hk`;
3. Whenever `h_L ≠ 0`, `S` intersects the harmonic support and the amplification ratio obeys
   `‖h_L‖²_L / (∑ e ∈ S, L e * (h_L e)²) ≤ Σ̇_hk / ‖h_L‖²_L`;
4. Whenever `h_L ≠ 0` and harmonic flux extends outside `S`, total housekeeping EPR strictly
   exceeds the NESS floor `‖h_L‖²_L < Σ̇_hk(ω, φ_supp)`. -/
theorem conductance_weighted_cutset_entropy_amplification [DecidableEq E]
    (G : DirGraph V E) {L : E → ℝ} (hL : ∀ e, 0 < L e) (S : Finset E)
    {ω : E → ℝ} {φ_L : V → ℝ} {h_L : E → ℝ}
    (hdecomp : ω = d0 G φ_L + h_L) (hh : IsHarmonic G L h_L)
    (φ_supp : V → ℝ)
    (hobs0 : ∀ e : E, e ∉ S → (ω - d0 G φ_supp) e = 0) :
    housekeepingEPR G L ω φ_supp = cutsetWeightedEnergy L S (ω - d0 G φ_supp) ∧
    (onsagerNormSq L h_L) ^ 2 ≤
      (∑ e ∈ S, L e * (h_L e) ^ 2) * housekeepingEPR G L ω φ_supp ∧
    (h_L ≠ 0 →
      0 < (∑ e ∈ S, L e * (h_L e) ^ 2) ∧
      onsagerNormSq L h_L / (∑ e ∈ S, L e * (h_L e) ^ 2) ≤
        housekeepingEPR G L ω φ_supp / onsagerNormSq L h_L ∧
      (onsagerNormSq L h_L / (∑ e ∈ S, L e * (h_L e) ^ 2)) * onsagerNormSq L h_L ≤
        housekeepingEPR G L ω φ_supp) ∧
    (h_L ≠ 0 → (∃ e : E, e ∉ S ∧ h_L e ≠ 0) →
      onsagerNormSq L h_L < housekeepingEPR G L ω φ_supp) := by
  let r : E → ℝ := ω - d0 G φ_supp
  have hr_loc : housekeepingEPR G L ω φ_supp = cutsetWeightedEnergy L S r :=
    (Finset.sum_subset (Finset.subset_univ S) fun e _ he => by
      rw [hobs0 e he, zero_pow two_ne_zero, mul_zero]).symm
  have hinner_eq : onsagerInner L h_L r = onsagerNormSq L h_L := by
    have hr_rew : r = h_L + d0 G (φ_L - φ_supp) := by
      dsimp only [r]; rw [hdecomp, d0_sub]; funext e; simp only [Pi.add_apply, Pi.sub_apply]; ring
    have hortho : onsagerInner L h_L (d0 G (φ_L - φ_supp)) = 0 := by
      rw [onsagerInner_symm, onsagerInner_eq_inner1]; exact inner_exact_harmonic_zero G L _ hh
    rw [hr_rew, onsagerInner_add_right, hortho, add_zero, onsagerNormSq_eq_onsagerInner]
  have hinner_S : onsagerInner L h_L r = ∑ e ∈ S, L e * h_L e * r e :=
    (Finset.sum_subset (Finset.subset_univ S) fun e _ he => by
      dsimp only [r]; rw [hobs0 e he, mul_zero]).symm
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq S
    (fun e => Real.sqrt (L e) * h_L e) (fun e => Real.sqrt (L e) * r e)
  have hlhs : (∑ e ∈ S, (Real.sqrt (L e) * h_L e) * (Real.sqrt (L e) * r e)) = onsagerNormSq L h_L := by
    rw [← hinner_eq, hinner_S]
    refine Finset.sum_congr rfl fun e _ => ?_
    calc (Real.sqrt (L e) * h_L e) * (Real.sqrt (L e) * r e)
        = (Real.sqrt (L e) * Real.sqrt (L e)) * h_L e * r e := by ring
      _ = L e * h_L e * r e := by rw [Real.mul_self_sqrt (hL e).le]
  have hrhs1 : (∑ e ∈ S, (Real.sqrt (L e) * h_L e) ^ 2) = ∑ e ∈ S, L e * (h_L e) ^ 2 :=
    Finset.sum_congr rfl fun e _ => by rw [mul_pow, Real.sq_sqrt (hL e).le]
  have hrhs2 : (∑ e ∈ S, (Real.sqrt (L e) * r e) ^ 2) = housekeepingEPR G L ω φ_supp := by
    rw [hr_loc]; exact Finset.sum_congr rfl fun e _ => by rw [mul_pow, Real.sq_sqrt (hL e).le]
  rw [hlhs, hrhs1, hrhs2] at hcs
  have hS_pos_of_ne : h_L ≠ 0 → 0 < ∑ e ∈ S, L e * (h_L e) ^ 2 := fun hne =>
    lt_of_le_of_ne (cutsetWeightedEnergy_nonneg (fun e => (hL e).le) S h_L) fun h0 => by
      rw [← h0, zero_mul] at hcs; nlinarith [onsagerNormSq_pos_of_ne_zero hL hne]
  refine ⟨hr_loc, hcs, fun hne => ?_, fun hne hout => ?_⟩
  · have hnorm_pos := onsagerNormSq_pos_of_ne_zero hL hne
    have hS_pos := hS_pos_of_ne hne
    have hsq : onsagerNormSq L h_L * onsagerNormSq L h_L = (onsagerNormSq L h_L) ^ 2 := by ring
    exact ⟨hS_pos,
      (div_le_div_iff₀ hS_pos hnorm_pos).mpr (by linarith),
      by rw [div_mul_eq_mul_div, div_le_iff₀ hS_pos]; linarith⟩
  · have hlt : (∑ e ∈ S, L e * (h_L e) ^ 2) < onsagerNormSq L h_L :=
      cutsetWeightedEnergy_lt_onsagerNormSq_of_outside_ne_zero hL S hout
    nlinarith [onsagerNormSq_pos_of_ne_zero hL hne, hS_pos_of_ne hne]

/-- **Impossibility Corollary (Cutset Missing Harmonic Flux Support):**
If `h_L ≠ 0` and cutset `S` misses the entire harmonic flux support (`∀ e ∈ S, h_L e = 0`), then
no chemical potential `φ_supp` can produce apparent detailed balance outside `S`. -/
theorem no_apparent_detailed_balance_if_cutset_misses_harmonic [DecidableEq E]
    (G : DirGraph V E) {L : E → ℝ} (hL : ∀ e, 0 < L e) (S : Finset E)
    {ω : E → ℝ} {φ_L : V → ℝ} {h_L : E → ℝ}
    (hdecomp : ω = d0 G φ_L + h_L) (hh : IsHarmonic G L h_L)
    (hne : h_L ≠ 0) (hmiss : ∀ e ∈ S, h_L e = 0) :
    ¬ ∃ φ_supp : V → ℝ, ∀ e : E, e ∉ S → (ω - d0 G φ_supp) e = 0 := by
  rintro ⟨φ_supp, hobs0⟩
  have hS_pos := ((conductance_weighted_cutset_entropy_amplification G hL S hdecomp hh φ_supp hobs0).2.2.1 hne).1
  have hS_zero : (∑ e ∈ S, L e * (h_L e) ^ 2) = 0 :=
    Finset.sum_eq_zero fun e he => by rw [hmiss e he, zero_pow two_ne_zero, mul_zero]
  linarith

end CutsetLocalization

section WeightedCycleFalseEquilibrium

/-- Total Onsager cycle resistance `R_tot(L) = ∑ e, (L e)⁻¹` on the `n`-reaction cycle `C_n`. -/
def cycleTotalResistance {n : ℕ} (L : Fin n → ℝ) : ℝ :=
  ∑ e : Fin n, (L e)⁻¹

theorem cycleTotalResistance_pos {n : ℕ} (hn : 0 < n) {L : Fin n → ℝ} (hL : ∀ e, 0 < L e) :
    0 < cycleTotalResistance L := by
  unfold cycleTotalResistance
  let e0 : Fin n := ⟨0, hn⟩
  have hsplit := Finset.add_sum_erase Finset.univ (fun e : Fin n => (L e)⁻¹) (Finset.mem_univ e0)
  have hrest : 0 ≤ ∑ e ∈ Finset.univ.erase e0, (L e)⁻¹ :=
    Finset.sum_nonneg fun e _ => (inv_pos.mpr (hL e)).le
  linarith [inv_pos.mpr (hL e0)]

/-- Explicit Onsager-weighted NESS harmonic affinity on `C_n`:
`h_L(e) = (H / R_tot) * (L e)⁻¹`, yielding constant Kirchhoff current `J_e = H / R_tot`. -/
def cycleWeightedHarmonic {n : ℕ} (L ω : Fin n → ℝ) (e : Fin n) : ℝ :=
  ((∑ j : Fin n, ω j) / cycleTotalResistance L) * (L e)⁻¹

theorem cycleWeightedHarmonic_flux_const {n : ℕ} {L : Fin n → ℝ} (hL : ∀ e, 0 < L e)
    (ω : Fin n → ℝ) (e : Fin n) :
    onsagerFlux L (cycleWeightedHarmonic L ω) e = (∑ j : Fin n, ω j) / cycleTotalResistance L := by
  unfold onsagerFlux cycleWeightedHarmonic; field_simp [(hL e).ne']

theorem cycle_weighted_harmonic_isHarmonic {n : ℕ} (hn : 0 < n) {L : Fin n → ℝ}
    (hL : ∀ e, 0 < L e) (ω : Fin n → ℝ) :
    IsHarmonic (cycleGraph n hn) L (cycleWeightedHarmonic L ω) := by
  rw [isHarmonic_iff_ortho_d0]; intro ψ; unfold inner1
  have hterm : ∀ e : Fin n,
      L e * d0 (cycleGraph n hn) ψ e * cycleWeightedHarmonic L ω e =
        ((∑ j : Fin n, ω j) / cycleTotalResistance L) * d0 (cycleGraph n hn) ψ e := fun e => by
    have hflux := cycleWeightedHarmonic_flux_const hL ω e; unfold onsagerFlux at hflux
    calc L e * d0 (cycleGraph n hn) ψ e * cycleWeightedHarmonic L ω e
        = (L e * cycleWeightedHarmonic L ω e) * d0 (cycleGraph n hn) ψ e := by ring
      _ = ((∑ j : Fin n, ω j) / cycleTotalResistance L) * d0 (cycleGraph n hn) ψ e := by rw [hflux]
  rw [Finset.sum_congr rfl fun e _ => hterm e, ← Finset.mul_sum, cycle_d0_sum_zero hn ψ, mul_zero]

theorem cycle_weighted_harmonic_sum {n : ℕ} (hn : 0 < n) {L : Fin n → ℝ}
    (hL : ∀ e, 0 < L e) (ω : Fin n → ℝ) :
    ∑ e : Fin n, cycleWeightedHarmonic L ω e = ∑ e : Fin n, ω e := by
  unfold cycleWeightedHarmonic; rw [← Finset.mul_sum]
  exact div_mul_cancel₀ _ (cycleTotalResistance_pos hn hL).ne'

theorem cycle_weighted_harmonic_normSq {n : ℕ} (hn : 0 < n) {L : Fin n → ℝ}
    (hL : ∀ e, 0 < L e) (ω : Fin n → ℝ) :
    onsagerNormSq L (cycleWeightedHarmonic L ω) =
      (∑ e : Fin n, ω e) ^ 2 / cycleTotalResistance L := by
  unfold onsagerNormSq cycleWeightedHarmonic
  have hterm : ∀ e : Fin n,
      L e * (((∑ j : Fin n, ω j) / cycleTotalResistance L) * (L e)⁻¹) ^ 2 =
        ((∑ j : Fin n, ω j) / cycleTotalResistance L) ^ 2 * (L e)⁻¹ := fun e => by
    field_simp [(hL e).ne']
  rw [Finset.sum_congr rfl fun e _ => hterm e, ← Finset.mul_sum]
  change ((∑ j : Fin n, ω j) / cycleTotalResistance L) ^ 2 * cycleTotalResistance L =
    (∑ e : Fin n, ω e) ^ 2 / cycleTotalResistance L
  field_simp [(cycleTotalResistance_pos hn hL).ne']

/-- **Explicit Onsager-Weighted Hodge Decomposition on `C_n`:**
Every bare affinity `ω` on `C_n` decomposes as `ω = d₀ φ_L + cycleWeightedHarmonic L ω` with
exact Ohm's-law / Schnakenberg NESS housekeeping EPR `‖h_L‖²_L = H² / (∑ e, (L e)⁻¹)`. -/
theorem cycle_weighted_hodge_decomposition {n : ℕ} (hn : 0 < n) {L : Fin n → ℝ}
    (hL : ∀ e, 0 < L e) (ω : Fin n → ℝ) :
    ∃ φ_L : Fin n → ℝ,
      ω = d0 (cycleGraph n hn) φ_L + cycleWeightedHarmonic L ω ∧
      IsHarmonic (cycleGraph n hn) L (cycleWeightedHarmonic L ω) ∧
      onsagerNormSq L (cycleWeightedHarmonic L ω) =
        (∑ e : Fin n, ω e) ^ 2 / cycleTotalResistance L := by
  have hrem0 : ∑ e : Fin n, (ω - cycleWeightedHarmonic L ω) e = 0 := by
    simp only [Pi.sub_apply, Finset.sum_sub_distrib, cycle_weighted_harmonic_sum hn hL ω, sub_self]
  rcases (cycle_h1_exact_iff_sum_zero hn (ω - cycleWeightedHarmonic L ω)).mpr hrem0 with ⟨φ_L, hφ⟩
  refine ⟨φ_L, funext fun e => by
      have he := congrFun hφ e; simp only [Pi.sub_apply, Pi.add_apply] at he ⊢; linarith,
    cycle_weighted_harmonic_isHarmonic hn hL ω, cycle_weighted_harmonic_normSq hn hL ω⟩

/-- **Sharp Schnakenberg / Ohm's-Law Cycle EPR Floor on `C_n`:**
For every chemical potential `φ` on `C_n`, `(∑ e, ω e)² / (∑ e, (L e)⁻¹) ≤ Σ̇_hk(ω, φ)`. -/
theorem cycle_weighted_epr_floor {n : ℕ} (hn : 0 < n) {L : Fin n → ℝ} (hL : ∀ e, 0 < L e)
    (ω φ : Fin n → ℝ) :
    (∑ e : Fin n, ω e) ^ 2 / cycleTotalResistance L ≤
      housekeepingEPR (cycleGraph n hn) L ω φ := by
  rcases cycle_weighted_hodge_decomposition hn hL ω with ⟨φ_L, hdecomp, hh, hnorm⟩
  rw [← hnorm]; exact (weighted_hodge_min_epr (cycleGraph n hn) hL hdecomp hh φ).2.1

/-- Universal lower bound on the conductance-weighted amplification factor:
`1 ≤ L(e*) * ∑ e, (L e)⁻¹`, and strictly `1 < L(e*) * ∑ e, (L e)⁻¹` whenever `2 ≤ n`. -/
theorem cycle_weighted_amplification_factor_ge_one {n : ℕ} {L : Fin n → ℝ} (hL : ∀ e, 0 < L e)
    (eStar : Fin n) :
    1 ≤ L eStar * cycleTotalResistance L ∧
    (2 ≤ n → 1 < L eStar * cycleTotalResistance L) := by
  have hLe : 0 < L eStar := hL eStar
  have hsplit := Finset.add_sum_erase Finset.univ (fun e : Fin n => (L e)⁻¹) (Finset.mem_univ eStar)
  have hrest_nn : 0 ≤ ∑ e ∈ Finset.univ.erase eStar, (L e)⁻¹ :=
    Finset.sum_nonneg fun e _ => (inv_pos.mpr (hL e)).le
  refine ⟨by
      have hmul := mul_le_mul_of_nonneg_left (show (L eStar)⁻¹ ≤ cycleTotalResistance L by
        unfold cycleTotalResistance; linarith) hLe.le
      rwa [mul_inv_cancel₀ hLe.ne'] at hmul,
    fun hn2 => ?_⟩
  have hcard : 0 < (Finset.univ.erase eStar : Finset (Fin n)).card := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ eStar), Finset.card_univ, Fintype.card_fin]; omega
  rcases Finset.card_pos.mp hcard with ⟨e1, he1⟩
  have hsplit2 := Finset.add_sum_erase (Finset.univ.erase eStar) (fun e : Fin n => (L e)⁻¹) he1
  have hrest2_nn : 0 ≤ ∑ e ∈ (Finset.univ.erase eStar).erase e1, (L e)⁻¹ :=
    Finset.sum_nonneg fun e _ => (inv_pos.mpr (hL e)).le
  have hmul := mul_lt_mul_of_pos_left (show (L eStar)⁻¹ < cycleTotalResistance L by
    unfold cycleTotalResistance; linarith [inv_pos.mpr (hL e1)]) hLe
  rwa [mul_inv_cancel₀ hLe.ne'] at hmul

/-- Constant-conductance recovery: when `L ≡ c > 0`, the weighted amplification factor
`L(e*) * ∑ e, (L e)⁻¹` collapses identically to the unweighted cycle length `n`. -/
theorem cycle_weighted_amplification_factor_const {n : ℕ} {L : Fin n → ℝ} {c : ℝ}
    (hc : 0 < c) (hconst : ∀ e : Fin n, L e = c) (eStar : Fin n) :
    L eStar * cycleTotalResistance L = (n : ℝ) := by
  unfold cycleTotalResistance
  simp only [hconst, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  field_simp [hc.ne']

/-- Constructive false-equilibrium chemical potential on `C_n` after silencing reaction `eStar`. -/
def cycleSuppressedReactionPotential {n : ℕ} (hn : 0 < n) (ω : Fin n → ℝ) (eStar : Fin n) :
    Fin n → ℝ :=
  -suppressedEdgePotential hn ω eStar

/-- **Weighted Single-Edge Suppressed-Reaction False Equilibrium Theorem on `C_n`:**
Silencing any single reaction `e* : Fin n` on an `n`-reaction cycle (`n ≥ 1`) with strictly
positive Onsager conductances `L > 0` and bare affinities `ω` (`H = ∑ e, ω e`,
`R_tot = ∑ e, (L e)⁻¹`) yields exact zero observed affinities, 100% holonomy concentration on
`e*`, exact amplification `Σ̇_hk = (L(e*) * R_tot) * ‖h_L‖²_L` saturating the Cauchy–Schwarz floor,
uniqueness across all apparent-detailed-balance potentials, and exact `n×` recovery at uniform `L`. -/
theorem weighted_single_edge_suppressed_reaction_false_equilibrium {n : ℕ} (hn : 0 < n)
    {L : Fin n → ℝ} (hL : ∀ e, 0 < L e) (ω : Fin n → ℝ) (eStar : Fin n) :
    let G := cycleGraph n hn
    let H : ℝ := ∑ e : Fin n, ω e
    let R_tot : ℝ := ∑ e : Fin n, (L e)⁻¹
    let h_L : Fin n → ℝ := cycleWeightedHarmonic L ω
    let φ_supp : Fin n → ℝ := cycleSuppressedReactionPotential hn ω eStar
    (∀ e : Fin n, e ≠ eStar → (ω - d0 G φ_supp) e = 0) ∧
    (ω - d0 G φ_supp) eStar = H ∧
    housekeepingEPR G L ω φ_supp = L eStar * H ^ 2 ∧
    housekeepingEPR G L ω φ_supp = (L eStar * R_tot) * onsagerNormSq L h_L ∧
    (onsagerNormSq L h_L) ^ 2 =
      (∑ e ∈ ({eStar} : Finset (Fin n)), L e * (h_L e) ^ 2) * housekeepingEPR G L ω φ_supp ∧
    1 ≤ L eStar * R_tot ∧
    (2 ≤ n → 1 < L eStar * R_tot) ∧
    (∀ φ : Fin n → ℝ,
      (∀ e : Fin n, e ≠ eStar → (ω - d0 G φ) e = 0) →
      (ω - d0 G φ) eStar = H ∧
      housekeepingEPR G L ω φ = L eStar * H ^ 2 ∧
      housekeepingEPR G L ω φ = (L eStar * R_tot) * onsagerNormSq L h_L) ∧
    (∀ c : ℝ, 0 < c → (∀ e : Fin n, L e = c) →
      L eStar * R_tot = (n : ℝ) ∧
      housekeepingEPR G L ω φ_supp = (n : ℝ) * onsagerNormSq L h_L) := by
  intro G H R_tot h_L φ_supp
  have hR_pos : 0 < R_tot := cycleTotalResistance_pos hn hL
  have hnorm_eq : onsagerNormSq L h_L = H ^ 2 / R_tot := cycle_weighted_harmonic_normSq hn hL ω
  have hamp_id : L eStar * H ^ 2 = (L eStar * R_tot) * onsagerNormSq L h_L := by
    rw [hnorm_eq]; field_simp [hR_pos.ne']
  have huniq : ∀ φ : Fin n → ℝ,
      (∀ e : Fin n, e ≠ eStar → (ω - d0 G φ) e = 0) →
      (ω - d0 G φ) eStar = H ∧
      housekeepingEPR G L ω φ = L eStar * H ^ 2 ∧
      housekeepingEPR G L ω φ = (L eStar * R_tot) * onsagerNormSq L h_L := fun φ hobs => by
    have hdiss_eq : ∀ e : Fin n, dissipation G ω (-φ) e = (ω - d0 G φ) e := fun e => by
      unfold dissipation d0; simp only [Pi.sub_apply, Pi.neg_apply]; ring
    have heStar : (ω - d0 G φ) eStar = H := by
      rw [← hdiss_eq eStar]
      exact suppressed_edge_dissipation_uniquely_forced hn ω eStar fun e he => by
        rw [hdiss_eq e]; exact hobs e he
    have hepr : housekeepingEPR G L ω φ = L eStar * H ^ 2 := by
      unfold housekeepingEPR onsagerNormSq
      rw [← Finset.add_sum_erase Finset.univ (fun e : Fin n => L e * ((ω - d0 G φ) e) ^ 2)
        (Finset.mem_univ eStar), heStar,
        Finset.sum_eq_zero fun e he => by
          rw [hobs e (Finset.ne_of_mem_erase he), zero_pow two_ne_zero, mul_zero], add_zero]
    exact ⟨heStar, hepr, hepr.trans hamp_id⟩
  have hsupp_obs : ∀ e : Fin n, e ≠ eStar → (ω - d0 G φ_supp) e = 0 := fun e he => by
    have heq : (ω - d0 G φ_supp) e = dissipation G ω (suppressedEdgePotential hn ω eStar) e := by
      unfold φ_supp cycleSuppressedReactionPotential dissipation d0
      simp only [Pi.sub_apply, Pi.neg_apply]; ring
    rw [heq]; exact (suppressed_edge_false_equilibrium hn ω eStar).1 e he
  have hsupp_res := huniq φ_supp hsupp_obs
  have hcs_eq : (onsagerNormSq L h_L) ^ 2 =
      (∑ e ∈ ({eStar} : Finset (Fin n)), L e * (h_L e) ^ 2) * housekeepingEPR G L ω φ_supp := by
    rw [Finset.sum_singleton, hnorm_eq, hsupp_res.2.1]
    dsimp only [h_L, cycleWeightedHarmonic]
    change (H ^ 2 / R_tot) ^ 2 = L eStar * (H / R_tot * (L eStar)⁻¹) ^ 2 * (L eStar * H ^ 2)
    field_simp [(hL eStar).ne', hR_pos.ne']
  have hge1 := cycle_weighted_amplification_factor_ge_one hL eStar
  exact ⟨hsupp_obs, hsupp_res.1, hsupp_res.2.1, hsupp_res.2.2, hcs_eq, hge1.1, hge1.2, huniq,
    fun c hc hconst =>
      have hfac : L eStar * R_tot = (n : ℝ) := cycle_weighted_amplification_factor_const hc hconst eStar
      ⟨hfac, by rw [hsupp_res.2.2, hfac]⟩⟩

end WeightedCycleFalseEquilibrium

/-! ## Section 4: Concrete Non-Vacuous 3-Reaction Cycle Witnesses -/

section ConcreteWitnesses

/-- Positive-conductance witness on the heterogeneous 3-reaction cycle `L = (1, 2, 4)`. -/
def witness3L : Fin 3 → ℝ := ![1, 2, 4]

/-- Bare driving affinities `ω = (1, 2, 4)` (loop affinity `H = 7`) on `C_3`. -/
def witness3Omega : Fin 3 → ℝ := ![1, 2, 4]

/-- Exact Onsager-weighted Hodge potential `φ_L = (0, -3, -3)` for `L = (1, 2, 4)`, `ω = (1, 2, 4)`. -/
def witness3PhiL : Fin 3 → ℝ := ![0, -3, -3]

/-- Exact Onsager-weighted harmonic affinity `h_L = (4, 2, 1)` (constant NESS current `J = 4`). -/
def witness3Harmonic : Fin 3 → ℝ := ![4, 2, 1]

/-- Apparent-detailed-balance potential `φ_supp = (0, 1, 3)` silencing fast reaction `e* = 2`. -/
def witness3PhiSuppFast : Fin 3 → ℝ := ![0, 1, 3]

/-- Multi-edge cutset potential `φ_multi = (0, 1, 1)` zeroing observed reaction `e = 0 ∉ {1, 2}`. -/
def witness3PhiMultiCut : Fin 3 → ℝ := ![0, 1, 1]

theorem witness3L_pos : ∀ e : Fin 3, 0 < witness3L e := fun e => by
  fin_cases e <;> norm_num [witness3L]

/-- **Concrete Non-Vacuous Heterogeneous 3-Reaction Cycle Witness (`L = (1, 2, 4)`, `ω = (1, 2, 4)`):**
Verifies exact Hodge decomposition (`R_tot = 7/4`, `‖h_L‖²_L = 28`), `7×` fast-reaction
amplification (`196 = 7 * 28`, saturating Cauchy–Schwarz `28² = 4 * 196` and exceeding uniform
`3×`), `(7/4)×` slow-reaction amplification (`49`), and strict multi-edge cutset `S = {1, 2}`
blowup (`28 < 108`). -/
theorem witness3_heterogeneous_crn_cutset_and_cycle :
    let hn : 0 < 3 := by decide
    let G := cycleGraph 3 hn
    let S_fast : Finset (Fin 3) := {2}
    let S_multi : Finset (Fin 3) := {1, 2}
    witness3Omega = d0 G witness3PhiL + witness3Harmonic ∧
    IsHarmonic G witness3L witness3Harmonic ∧
    witness3Harmonic ≠ 0 ∧
    cycleTotalResistance witness3L = 7 / 4 ∧
    onsagerNormSq witness3L witness3Harmonic = 28 ∧
    (∀ e : Fin 3, e ∉ S_fast → (witness3Omega - d0 G witness3PhiSuppFast) e = 0) ∧
    (witness3Omega - d0 G witness3PhiSuppFast) 2 = 7 ∧
    cutsetWeightedEnergy witness3L S_fast witness3Harmonic = 4 ∧
    housekeepingEPR G witness3L witness3Omega witness3PhiSuppFast = 196 ∧
    housekeepingEPR G witness3L witness3Omega witness3PhiSuppFast /
      onsagerNormSq witness3L witness3Harmonic = 7 ∧
    (onsagerNormSq witness3L witness3Harmonic) ^ 2 =
      cutsetWeightedEnergy witness3L S_fast witness3Harmonic *
        housekeepingEPR G witness3L witness3Omega witness3PhiSuppFast ∧
    (3 : ℝ) < witness3L 2 * cycleTotalResistance witness3L ∧
    witness3L 0 * cycleTotalResistance witness3L = 7 / 4 ∧
    housekeepingEPR G witness3L witness3Omega
      (cycleSuppressedReactionPotential hn witness3Omega 0) = 49 ∧
    (∀ e : Fin 3, e ∉ S_multi → (witness3Omega - d0 G witness3PhiMultiCut) e = 0) ∧
    cutsetWeightedEnergy witness3L S_multi witness3Harmonic = 12 ∧
    housekeepingEPR G witness3L witness3Omega witness3PhiMultiCut = 108 ∧
    (onsagerNormSq witness3L witness3Harmonic) ^ 2 ≤
      cutsetWeightedEnergy witness3L S_multi witness3Harmonic *
        housekeepingEPR G witness3L witness3Omega witness3PhiMultiCut ∧
    onsagerNormSq witness3L witness3Harmonic <
      housekeepingEPR G witness3L witness3Omega witness3PhiMultiCut := by
  intro hn G S_fast S_multi
  have hR : cycleTotalResistance witness3L = 7 / 4 := by
    unfold cycleTotalResistance; rw [Fin.sum_univ_three]
    simp only [witness3L, Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two]
    norm_num
  have hH7 : ∑ e : Fin 3, witness3Omega e = 7 := by
    rw [Fin.sum_univ_three]
    simp only [witness3Omega, Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two]
    norm_num
  have hdecomp : witness3Omega = d0 G witness3PhiL + witness3Harmonic := funext fun e => by
    fin_cases e <;> simp [G, cycleGraph, cycNext, d0, witness3Omega, witness3PhiL, witness3Harmonic] <;>
      norm_num
  have hharm : IsHarmonic G witness3L witness3Harmonic := by
    have hEq : witness3Harmonic = cycleWeightedHarmonic witness3L witness3Omega := funext fun e => by
      unfold cycleWeightedHarmonic; rw [hH7, hR]
      fin_cases e <;> (simp [witness3Harmonic, witness3L]; try norm_num)
    rw [hEq]; exact cycle_weighted_harmonic_isHarmonic hn witness3L_pos witness3Omega
  have hne : witness3Harmonic ≠ 0 := fun h0 => by
    have h := congrFun h0 0; norm_num [witness3Harmonic] at h
  have hnorm : onsagerNormSq witness3L witness3Harmonic = 28 := by
    unfold onsagerNormSq; rw [Fin.sum_univ_three]
    simp only [witness3L, witness3Harmonic, Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one,
      Matrix.cons_val_two]; norm_num
  have hobs_fast : ∀ e : Fin 3, e ∉ S_fast → (witness3Omega - d0 G witness3PhiSuppFast) e = 0 :=
    fun e he => by
      fin_cases e
      · simp [G, cycleGraph, cycNext, d0, witness3Omega, witness3PhiSuppFast]
      · simp [G, cycleGraph, cycNext, d0, witness3Omega, witness3PhiSuppFast]; norm_num
      · exact absurd (by simp [S_fast]) he
  have hfast_uniq := (weighted_single_edge_suppressed_reaction_false_equilibrium hn witness3L_pos
    witness3Omega 2).2.2.2.2.2.2.2.1 witness3PhiSuppFast (fun e he => hobs_fast e (by simpa [S_fast] using he))
  have hfast_epr : housekeepingEPR G witness3L witness3Omega witness3PhiSuppFast = 196 := by
    rw [hfast_uniq.2.1, hH7]; simp [witness3L]; norm_num
  have hfast_cut : cutsetWeightedEnergy witness3L S_fast witness3Harmonic = 4 := by
    unfold cutsetWeightedEnergy; simp [S_fast, witness3L, witness3Harmonic]
  have hslow_epr : housekeepingEPR G witness3L witness3Omega
      (cycleSuppressedReactionPotential hn witness3Omega 0) = 49 := by
    rw [(weighted_single_edge_suppressed_reaction_false_equilibrium hn witness3L_pos
      witness3Omega 0).2.2.1, hH7]; simp [witness3L]; norm_num
  have hobs_multi : ∀ e : Fin 3, e ∉ S_multi → (witness3Omega - d0 G witness3PhiMultiCut) e = 0 :=
    fun e he => by
      fin_cases e
      · simp [G, cycleGraph, cycNext, d0, witness3Omega, witness3PhiMultiCut]
      · exact absurd (by simp [S_multi]) he
      · exact absurd (by simp [S_multi]) he
  have hamp_multi := conductance_weighted_cutset_entropy_amplification G witness3L_pos S_multi
    hdecomp hharm witness3PhiMultiCut hobs_multi
  have hmulti_cut : cutsetWeightedEnergy witness3L S_multi witness3Harmonic = 12 := by
    unfold cutsetWeightedEnergy; rw [Finset.sum_pair (by decide : (1 : Fin 3) ≠ 2)]
    simp only [witness3L, witness3Harmonic, Fin.isValue, Matrix.cons_val_one, Matrix.cons_val_two]
    norm_num
  have hmulti_epr : housekeepingEPR G witness3L witness3Omega witness3PhiMultiCut = 108 := by
    unfold housekeepingEPR onsagerNormSq; rw [Fin.sum_univ_three]
    simp [G, cycleGraph, cycNext, d0, witness3L, witness3Omega, witness3PhiMultiCut]; norm_num
  exact ⟨hdecomp, hharm, hne, hR, hnorm, hobs_fast, by rw [hfast_uniq.1, hH7], hfast_cut,
    hfast_epr, by rw [hfast_epr, hnorm]; norm_num, by rw [hnorm, hfast_cut, hfast_epr]; norm_num,
    by rw [hR]; simp [witness3L]; norm_num, by rw [hR]; simp [witness3L], hslow_epr, hobs_multi,
    hmulti_cut, hmulti_epr, hamp_multi.2.1,
    hamp_multi.2.2.2 hne ⟨0, by simp [S_multi], by norm_num [witness3Harmonic]⟩⟩

/-- **Concrete Non-Vacuous Uniform 3-Reaction Cycle Witness (`L = (1, 1, 1)`, `ω = (1, 1, 1)`):**
Verifies exact recovery of the unweighted `n = 3×` cycle amplification (`9 = 3 * 3`). -/
theorem witness3_uniform_crn_exact_3x :
    let hn : 0 < 3 := by decide
    let G := cycleGraph 3 hn
    let L : Fin 3 → ℝ := fun _ => 1
    let ω : Fin 3 → ℝ := fun _ => 1
    let h_L := cycleWeightedHarmonic L ω
    let φ_supp := cycleSuppressedReactionPotential hn ω 2
    onsagerNormSq L h_L = 3 ∧
    L 2 * cycleTotalResistance L = 3 ∧
    housekeepingEPR G L ω φ_supp = 9 ∧
    housekeepingEPR G L ω φ_supp = 3 * onsagerNormSq L h_L := by
  intro hn G L ω h_L φ_supp
  have hL : ∀ e : Fin 3, 0 < L e := fun _ => zero_lt_one
  have hconst := (weighted_single_edge_suppressed_reaction_false_equilibrium hn hL ω 2).2.2.2.2.2.2.2.2
    1 zero_lt_one (fun _ => rfl)
  have hnorm : onsagerNormSq L h_L = 3 := by
    rw [cycle_weighted_harmonic_normSq hn hL ω,
      show ∑ e : Fin 3, ω e = 3 by rw [Fin.sum_univ_three]; norm_num [ω],
      show cycleTotalResistance L = 3 by unfold cycleTotalResistance; rw [Fin.sum_univ_three]; norm_num [L]]
    norm_num
  have hepr_rel : housekeepingEPR G L ω φ_supp = 3 * onsagerNormSq L h_L := by simpa using hconst.2
  exact ⟨hnorm, by simpa [cycleTotalResistance] using hconst.1, by rw [hepr_rel, hnorm]; norm_num, hepr_rel⟩

end ConcreteWitnesses

end

end StandaloneProofs.DiscreteHodgeAndTransport.ConductanceWeightedCRNHodgeAndOnsagerEPR
