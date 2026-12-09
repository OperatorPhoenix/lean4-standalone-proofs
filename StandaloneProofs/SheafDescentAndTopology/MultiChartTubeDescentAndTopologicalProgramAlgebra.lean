import Mathlib

/-!
# Multi-Chart Čech Tube Descent, Compositional Topological Program Algebra & Stabilized Metric Holonomy

Self-contained Lean 4 (`import Mathlib` only, `0 sorry`, standard axioms
`[Classical.choice, Quot.sound, propext]`) formalization uniting five layers of multi-chart
covering descent, weight-fixed topological program synthesis, quotient-lifted soundness, and
stabilized metric holonomy:

1. **Part I — Stratified Multi-Chart Čech Tube Descent & Folding-Crease Converse:**
   - Local directional affine-tube charts `LocalDirectionalChart` on normed spaces, overlap
     frame-transition defect bound `‖g_{ij}(x)‖ ≤ δ_i + δ_j` (`overlap_frame_defect_bound`), and
     exact triple-overlap 2-cocycle closure `g_{ij}(x) + g_{jk}(x) + g_{ki}(x) = 0`
     (`triple_overlap_cocycle_zero`).
   - Full-vocabulary directional pullback strict-winner certification
     (`full_vocab_quotient_pullback_strictWinner`), multi-chart Čech winner gluing
     (`multi_chart_cech_tube_descent_winner`), overlap-connected `H⁰` Čech descent
     (`connected_cover_overlap_consistency_forces_global_winner`), and multi-chart preference-margin
     descent (`multi_chart_cech_tube_descent_dpo`).
   - Quadratic geodesic partition tightening by exact factor `N²`
     (`geodesic_chart_partition_curvature_tightening`) and the intermediate-value folding-crease
     `H¹` obstruction converse (`folding_crease_h1_obstruction_converse`).

2. **Part II — Compositional Topological Programming Algebra & Controllability Walls:**
   - Monoid of state-space topological operations `TopoOp S := S → S`, invariant preservation
     (`Preserves`, `preserves_id_and_seq`), and frozen-weight lifting
     (`fixedWeight_program_preserves_weights`).
   - Disjoint-support masked interventions commute identically (`disjoint_mask_ops_commute`),
     contrasted with a concrete coupled-support non-commutation witness
     (`coupled_support_ops_fail_commutation_witness`).
   - Exact finite-program reachability (`ProgramReachable`), invariant-barrier controllability
     walls (`invariant_blocks_program_reachability`), absorbing-mode escape impossibility
     (`calcified_mode_unreachable_escape`), non-increasing budget debt trap
     (`positive_cost_ops_cannot_escape_debt`), and fixed-basin routing vs. topological surgery
     controllability separation (`routing_vs_surgery_controllability_separation`).

3. **Part III — Constructive Program Synthesis, Reachability–Invariant Duality & Parallel Compression:**
   - Exact reachability–invariant duality (`reachability_dual_invariant_iff`): unreachability holds
     if and only if an invariant separating predicate exists.
   - Finite-state inflationary stabilization in at most `|S|` steps
     (`finite_monotone_finset_stabilizes`) and exact BFS reachability completeness
     (`finite_program_reachability_iff_mem_reachSet`).
   - Pigeonhole loop elimination bounding shortest programs strictly below `|S|`
     (`shortest_program_length_lt_card`), complete synthesis-or-dual-invariant dichotomy
     (`constructive_synthesis_or_dual_invariant`), and disjoint-mask parallel depth-1 compression
     (`disjoint_mask_parallel_depth_one`).

4. **Part IV — Quotient-Lifted Soundness, Fiber Leakage & Margin-Guarded Native Replay:**
   - Indexed semiconjugacy (`OpListSemiconj`), exact quotient-lifted program replay
     (`quotient_lifted_program_replay_exact`), lifting finite quotient dual invariants to
     impossibility on arbitrary infinite/continuous concrete substrates
     (`quotient_dual_invariant_lifts_to_concrete_impossibility`), and the concrete-substrate
     synthesis-or-impossibility dichotomy (`quotient_lifted_dichotomy`).
   - Coarse-quotient fiber leakage obstruction blocking any semiconjugate quotient map
     (`coarse_quotient_fiber_leakage_blocks_semiconjugacy`) and margin-guarded multi-step argmax
     preservation under bounded score perturbations (`margin_guarded_trace_preserves_argmax`).

5. **Part V — Stabilized Future-Behavior Quotients (`E_n → E_∞`) & Quantitative Metric Holonomy:**
   - Finite- and infinite-horizon observational equivalence (`horizonEq`, `infHorizonEq`),
     one-step stabilization implying forward bisimulation congruence and full tower collapse
     `E_n = E_∞` (`finite_horizon_stabilization_implies_inf_and_bisimulation`), and a `Fin 3`
     strict pre-stabilization refinement witness (`strict_refinement_before_stabilization_witness`).
   - Contractive loop monodromy geometric decay and uniform drift ceiling `dist(L s, s) / (1 - ρ)`
     (`contractive_loop_holonomy_geometric_decay`), contrasted with unbounded linear drift under
     isometric shift holonomy (`isometric_holonomy_unbounded_drift_witness`), plus Lipschitz
     approximate overlap cocycle triangle composition (`approximate_cocycle_triangle_composition`).

## Prior Art & Attribution
- **Finite Čech Descent & Overlap Cocycles:** A. Grothendieck (1959–1960), *Technique de descente
  et théorèmes d'existence en géométrie algébrique. I. Généralités*, Séminaire Bourbaki Exposé 190;
  A. Vistoli (2005), *Notes on Grothendieck topologies, fibered categories and descent theory*, in
  *Fundamental Algebraic Geometry: Grothendieck's FGA Explained*, AMS Mathematical Surveys and
  Monographs 123; J. Leray (1945), *Sur la forme des espaces topologiques et sur les points fixes
  des représentations*, J. Math. Pures Appl. 24, 95–167.
- **Inductive Invariants, Finite-State Reachability & Behavioral Quotients:** E. F. Moore (1956),
  *Gedanken-experiments on sequential machines*, in *Automata Studies*, Princeton Univ. Press,
  pp. 129–153; A. Tarski (1955), *A lattice-theoretical fixpoint theorem and its applications*,
  Pacific J. Math. 5(2), 285–309; J. J. M. M. Rutten (2000), *Universal coalgebra: a theory of
  systems*, Theor. Comput. Sci. 249(1), 3–80; E. M. Clarke, O. Grumberg & D. Peled (1999),
  *Model Checking*, MIT Press.
- **Contractive Metric Holonomy:** S. Banach (1922), *Sur les opérations dans les ensembles
  abstraits et leur application aux équations intégrales*, Fund. Math. 3, 133–181.
- **Provenance:** **Mechanization of Known Theorem** + **Conditional Reduction / Cross-Domain
  Bridge**.

## Scope & Non-Claims
- Part I applies to finite/indexed closed-ball directional affine-tube covers of maps between real
  normed/inner-product spaces and real-valued finite-vocabulary score functions; it does not prove
  existence of covering charts or construct explicit neural Taylor bounds automatically.
- Parts II–IV apply to deterministic transition primitives `S → S` and exact finite-state
  semiconjugate quotients `q : X → Q`; stochastic/nondeterministic transition systems, approximate
  (non-exact) semiconjugacies, and computational complexity of finding minimal quotients are
  outside the scope of these theorems.
- Part V applies to deterministic single-step transition systems `(step, obs)` and pseudo-metric
  loop monodromy maps `L : M → M`; it does not formalize continuous-time Riemannian holonomy
  groups or non-deterministic bisimulation metrics.
-/

set_option autoImplicit false

namespace StandaloneProofs.SheafDescentAndTopology.MultiChartTubeDescentAndTopologicalProgramAlgebra

open scoped BigOperators
open Finset Metric

/-! ## Part I: Stratified Multi-Chart Čech Tube Descent & Folding-Crease Converse -/

section MultiChartCechTubeDescent

noncomputable section

/-- Strict winner predicate for a family of real-valued class scores `s : Fin V → E → ℝ`. -/
def IsStrictWinner {E : Type*} {V : ℕ} (s : Fin V → E → ℝ) (v_win : Fin V) (x : E) : Prop :=
  ∀ v : Fin V, v ≠ v_win → s v x < s v_win x

/-- Full-vocabulary directional pullback strict-winner certificate, invariant under any common-mode
score shift `μ_shift : E → ℝ`. -/
theorem full_vocab_quotient_pullback_strictWinner
    {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [InnerProductSpace ℝ F]
    {V : ℕ} (Φ_hat : E → F) (w_vocab : Fin V → F) (μ_shift : E → ℝ)
    (s_fl : Fin V → E → ℝ) (M_full : E →L[ℝ] F)
    (c₀ : E) (c_norm : F) (r₀ δ_full Δ_vocab : ℝ)
    (v_win : Fin V) (B_pull : Fin V → ℝ)
    (_hr₀ : 0 ≤ r₀) (_hδ : 0 ≤ δ_full) (_hΔ : 0 ≤ Δ_vocab)
    (hB : ∀ v : Fin V, 0 ≤ B_pull v)
    (htube : ∀ x ∈ Metric.closedBall c₀ r₀, ‖Φ_hat x - c_norm - M_full (x - c₀)‖ ≤ δ_full)
    (hpull : ∀ v : Fin V, v ≠ v_win → ∀ d : E,
      |inner ℝ (w_vocab v_win - w_vocab v) (M_full d)| ≤ B_pull v * ‖d‖)
    (hfl : ∀ x ∈ Metric.closedBall c₀ r₀, ∀ v : Fin V,
      |s_fl v x - (inner ℝ (w_vocab v) (Φ_hat x) + μ_shift x)| ≤ Δ_vocab)
    (hmargin : ∀ v : Fin V, v ≠ v_win →
      B_pull v * r₀ + ‖w_vocab v_win - w_vocab v‖ * δ_full + 2 * Δ_vocab <
        inner ℝ (w_vocab v_win - w_vocab v) c_norm) :
    ∀ x ∈ Metric.closedBall c₀ r₀, IsStrictWinner s_fl v_win x := by
  intro x hx v hv
  set d : E := x - c₀
  set e : F := Φ_hat x - c_norm - M_full d
  set u : F := w_vocab v_win - w_vocab v
  have hd_le : ‖d‖ ≤ r₀ := by
    simpa only [Metric.mem_closedBall, dist_eq_norm, d] using hx
  have he_le : ‖e‖ ≤ δ_full := htube x hx
  have hphi : Φ_hat x = (c_norm + M_full d) + e := by dsimp only [e]; abel
  have hdiff :
      (inner ℝ (w_vocab v_win) (Φ_hat x) + μ_shift x) -
        (inner ℝ (w_vocab v) (Φ_hat x) + μ_shift x) =
      inner ℝ u c_norm + inner ℝ u (M_full d) + inner ℝ u e := by
    have hsub :
        (inner ℝ (w_vocab v_win) (Φ_hat x) + μ_shift x) -
          (inner ℝ (w_vocab v) (Φ_hat x) + μ_shift x) =
        inner ℝ u (Φ_hat x) := by
      dsimp only [u]
      rw [inner_sub_left]
      ring
    rw [hsub, hphi, inner_add_right, inner_add_right]
  have hp_bd : |inner ℝ u (M_full d)| ≤ B_pull v * r₀ :=
    le_trans (hpull v hv d) (mul_le_mul_of_nonneg_left hd_le (hB v))
  have he_bd : |inner ℝ u e| ≤ ‖u‖ * δ_full :=
    le_trans (abs_real_inner_le_norm u e) (mul_le_mul_of_nonneg_left he_le (norm_nonneg u))
  have hp_lo := (abs_le.mp hp_bd).1
  have he_lo := (abs_le.mp he_bd).1
  have hfl_win := (abs_le.mp (hfl x hx v_win)).1
  have hfl_riv := (abs_le.mp (hfl x hx v)).2
  have hmarg := hmargin v hv
  dsimp only [u] at hdiff hp_lo he_lo hmarg
  linarith

/-- A local directional affine-tube chart for a map `Φ_hat : E → F` on `closedBall center radius`. -/
structure LocalDirectionalChart (E F : Type*)
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F] where
  center : E
  radius : ℝ
  outCenter : F
  diff : E →L[ℝ] F
  slack : ℝ
  radius_nonneg : 0 ≤ radius
  slack_nonneg : 0 ≤ slack

/-- Affine approximation assigned to input `x` by chart `C`. -/
def LocalDirectionalChart.affineEval {E F : Type*}
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    (C : LocalDirectionalChart E F) (x : E) : F :=
  C.outCenter + C.diff (x - C.center)

/-- Soundness predicate: `Φ_hat` lies within `C.slack` of `C.affineEval` on `closedBall`. -/
def LocalDirectionalChart.SoundFor {E F : Type*}
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    (C : LocalDirectionalChart E F) (Φ_hat : E → F) : Prop :=
  ∀ x ∈ Metric.closedBall C.center C.radius,
    ‖Φ_hat x - C.outCenter - C.diff (x - C.center)‖ ≤ C.slack

/-- Overlap frame-transition defect between charts `C_i` and `C_j` at point `x`. -/
def overlapFrameDefect {E F : Type*}
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    (C_i C_j : LocalDirectionalChart E F) (x : E) : F :=
  C_i.affineEval x - C_j.affineEval x

/-- **Overlap Frame-Transition Defect Bound:**
On any overlap point `x ∈ U_i ∩ U_j`, two sound local charts agree up to `δ_i + δ_j`. -/
theorem overlap_frame_defect_bound {E F : Type*}
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    (Φ_hat : E → F) (C_i C_j : LocalDirectionalChart E F)
    (hi : C_i.SoundFor Φ_hat) (hj : C_j.SoundFor Φ_hat)
    {x : E} (hxi : x ∈ Metric.closedBall C_i.center C_i.radius)
    (hxj : x ∈ Metric.closedBall C_j.center C_j.radius) :
    ‖overlapFrameDefect C_i C_j x‖ ≤ C_i.slack + C_j.slack := by
  have h1 : ‖Φ_hat x - C_i.affineEval x‖ ≤ C_i.slack := by
    simpa only [LocalDirectionalChart.affineEval, sub_add_eq_sub_sub] using hi x hxi
  have h2 : ‖Φ_hat x - C_j.affineEval x‖ ≤ C_j.slack := by
    simpa only [LocalDirectionalChart.affineEval, sub_add_eq_sub_sub] using hj x hxj
  have hrew : overlapFrameDefect C_i C_j x =
      (Φ_hat x - C_j.affineEval x) - (Φ_hat x - C_i.affineEval x) := by
    unfold overlapFrameDefect; abel
  rw [hrew]
  calc ‖(Φ_hat x - C_j.affineEval x) - (Φ_hat x - C_i.affineEval x)‖
      ≤ ‖Φ_hat x - C_j.affineEval x‖ + ‖Φ_hat x - C_i.affineEval x‖ := norm_sub_le _ _
    _ ≤ C_j.slack + C_i.slack := add_le_add h2 h1
    _ = C_i.slack + C_j.slack := add_comm _ _

/-- **Exact Triple-Overlap Frame 2-Cocycle Identity:**
Frame transitions satisfy `g_{ij}(x) + g_{jk}(x) + g_{ki}(x) = 0` identically. -/
theorem triple_overlap_cocycle_zero {E F : Type*}
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    (C_i C_j C_k : LocalDirectionalChart E F) (x : E) :
    overlapFrameDefect C_i C_j x + overlapFrameDefect C_j C_k x +
      overlapFrameDefect C_k C_i x = 0 := by
  unfold overlapFrameDefect
  abel

/-- **Multi-Chart Čech Tube Winner Descent:**
If a region `S ⊆ ⋃ i, closedBall (C i).center (C i).radius` is covered by sound directional charts
each certifying `v_win`, then `IsStrictWinner s_fl v_win x` holds across all of `S`. -/
theorem multi_chart_cech_tube_descent_winner
    {ι E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [InnerProductSpace ℝ F]
    {V : ℕ} (Φ_hat : E → F) (w_vocab : Fin V → F) (μ_shift : E → ℝ)
    (s_fl : Fin V → E → ℝ) (C : ι → LocalDirectionalChart E F)
    (S : Set E) (v_win : Fin V) (Δ_vocab : ℝ) (B_pull : ι → Fin V → ℝ)
    (hΔ : 0 ≤ Δ_vocab)
    (hcover : S ⊆ ⋃ i : ι, Metric.closedBall (C i).center (C i).radius)
    (hsound : ∀ i : ι, (C i).SoundFor Φ_hat)
    (hB : ∀ i : ι, ∀ v : Fin V, 0 ≤ B_pull i v)
    (hpull : ∀ i : ι, ∀ v : Fin V, v ≠ v_win → ∀ d : E,
      |inner ℝ (w_vocab v_win - w_vocab v) ((C i).diff d)| ≤ B_pull i v * ‖d‖)
    (hfl : ∀ i : ι, ∀ x ∈ Metric.closedBall (C i).center (C i).radius, ∀ v : Fin V,
      |s_fl v x - (inner ℝ (w_vocab v) (Φ_hat x) + μ_shift x)| ≤ Δ_vocab)
    (hmargin : ∀ i : ι, ∀ v : Fin V, v ≠ v_win →
      B_pull i v * (C i).radius + ‖w_vocab v_win - w_vocab v‖ * (C i).slack + 2 * Δ_vocab <
        inner ℝ (w_vocab v_win - w_vocab v) (C i).outCenter) :
    ∀ x ∈ S, IsStrictWinner s_fl v_win x := by
  intro x hx
  rcases Set.mem_iUnion.mp (hcover hx) with ⟨i, hxi⟩
  exact full_vocab_quotient_pullback_strictWinner Φ_hat w_vocab μ_shift s_fl
    (C i).diff (C i).center (C i).outCenter (C i).radius (C i).slack Δ_vocab
    v_win (B_pull i) (C i).radius_nonneg (C i).slack_nonneg hΔ
    (hB i) (hsound i) (hpull i) (hfl i) (hmargin i) x hxi

/-- Overlap-adjacency relation on an indexed cover `{U i}`. -/
def CoverOverlap {ι E : Type*} (U : ι → Set E) (i j : ι) : Prop :=
  (U i ∩ U j).Nonempty

/-- **Overlap-Connected `H⁰` Čech Descent:**
Local winner agreement on every nonempty chart overlap automatically forces a single global
winner across all charts of a connected cover nerve (`Relation.ReflTransGen (CoverOverlap U)`). -/
theorem connected_cover_overlap_consistency_forces_global_winner
    {ι E Y : Type*} (U : ι → Set E) (win : ι → Y)
    (hconn : ∀ i j : ι, Relation.ReflTransGen (CoverOverlap U) i j)
    (hlocal : ∀ i j : ι, CoverOverlap U i j → win i = win j) :
    ∀ i j : ι, win i = win j := by
  intro i j
  induction hconn i j with
  | refl => rfl
  | tail _ hstep ih => exact ih.trans (hlocal _ _ hstep)

/-- **Multi-Chart Čech Preference Margin Descent:**
Glues strict local preference-contrast margins across every chart of a cover `S ⊆ ⋃ i, U_i`
into a global margin warranty on `S`. -/
theorem multi_chart_cech_tube_descent_dpo
    {ι E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [InnerProductSpace ℝ F]
    (Φ_hat : E → F) (w_pref w_rej : F) (μ_shift : E → ℝ)
    (s_pref s_rej : E → ℝ) (C : ι → LocalDirectionalChart E F)
    (S : Set E) (Δ_vocab : ℝ) (B_pull : ι → ℝ) (τ_ref : E → ℝ)
    (hcover : S ⊆ ⋃ i : ι, Metric.closedBall (C i).center (C i).radius)
    (hsound : ∀ i : ι, (C i).SoundFor Φ_hat)
    (hB : ∀ i : ι, 0 ≤ B_pull i)
    (hpull : ∀ i : ι, ∀ d : E,
      |inner ℝ (w_pref - w_rej) ((C i).diff d)| ≤ B_pull i * ‖d‖)
    (hfl_pref : ∀ i : ι, ∀ x ∈ Metric.closedBall (C i).center (C i).radius,
      |s_pref x - (inner ℝ w_pref (Φ_hat x) + μ_shift x)| ≤ Δ_vocab)
    (hfl_rej : ∀ i : ι, ∀ x ∈ Metric.closedBall (C i).center (C i).radius,
      |s_rej x - (inner ℝ w_rej (Φ_hat x) + μ_shift x)| ≤ Δ_vocab)
    (hmargin : ∀ i : ι, ∀ x ∈ Metric.closedBall (C i).center (C i).radius,
      τ_ref x + B_pull i * (C i).radius + ‖w_pref - w_rej‖ * (C i).slack + 2 * Δ_vocab <
        inner ℝ (w_pref - w_rej) (C i).outCenter) :
    ∀ x ∈ S, τ_ref x < s_pref x - s_rej x := by
  intro x hx
  rcases Set.mem_iUnion.mp (hcover hx) with ⟨i, hxi⟩
  set d : E := x - (C i).center
  set e : F := Φ_hat x - (C i).outCenter - (C i).diff d
  set u : F := w_pref - w_rej
  have hd_le : ‖d‖ ≤ (C i).radius := by
    simpa only [Metric.mem_closedBall, dist_eq_norm, d] using hxi
  have he_le : ‖e‖ ≤ (C i).slack := hsound i x hxi
  have hphi : Φ_hat x = ((C i).outCenter + (C i).diff d) + e := by dsimp only [e]; abel
  have hdiff :
      (inner ℝ w_pref (Φ_hat x) + μ_shift x) - (inner ℝ w_rej (Φ_hat x) + μ_shift x) =
      inner ℝ u (C i).outCenter + inner ℝ u ((C i).diff d) + inner ℝ u e := by
    have hsub :
        (inner ℝ w_pref (Φ_hat x) + μ_shift x) - (inner ℝ w_rej (Φ_hat x) + μ_shift x) =
        inner ℝ u (Φ_hat x) := by
      dsimp only [u]; rw [inner_sub_left]; ring
    rw [hsub, hphi, inner_add_right, inner_add_right]
  have hp_bd : |inner ℝ u ((C i).diff d)| ≤ B_pull i * (C i).radius :=
    le_trans (hpull i d) (mul_le_mul_of_nonneg_left hd_le (hB i))
  have he_bd : |inner ℝ u e| ≤ ‖u‖ * (C i).slack :=
    le_trans (abs_real_inner_le_norm u e) (mul_le_mul_of_nonneg_left he_le (norm_nonneg u))
  have hp_lo := (abs_le.mp hp_bd).1
  have he_lo := (abs_le.mp he_bd).1
  have hfp := (abs_le.mp (hfl_pref i x hxi)).1
  have hfr := (abs_le.mp (hfl_rej i x hxi)).2
  have hmarg := hmargin i x hxi
  dsimp only [u] at hdiff hp_lo he_lo hmarg
  linarith

/-- **Quadratic Geodesic Partition Tightening:**
Partitioning a geodesic radius `R` into `N ≥ 1` equal sub-charts of radius `R / N` divides the
quadratic Taylor curvature slack `(1/2) H r²` by exact factor `N²`. -/
theorem geodesic_chart_partition_curvature_tightening
    (H R : ℝ) (N : ℕ) (hN : 0 < N) :
    (1 / 2 : ℝ) * H * (R / (N : ℝ)) ^ 2 = ((1 / 2 : ℝ) * H * R ^ 2) / ((N : ℝ) ^ 2) := by
  have hNr : (N : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.pos_iff_ne_zero.mp hN)
  field_simp [hNr]

/-- **Folding-Crease `H¹` Obstruction Converse:**
If a continuous score contrast `g : ℝ → ℝ` takes strictly negative value at `a` and strictly
positive value at `b` (`a ≤ b`), then no constant winner descends across `[a, b]` because a
mandatory zero-margin crease `∃ x* ∈ [a, b], g x* = 0` exists. -/
theorem folding_crease_h1_obstruction_converse
    (g : ℝ → ℝ) (a b : ℝ) (hab : a ≤ b)
    (hcont : ContinuousOn g (Set.Icc a b))
    (ha : g a < 0) (hb : 0 < g b) :
    (∃ x ∈ Set.Icc a b, g x = 0) ∧
    (¬ ∀ x ∈ Set.Icc a b, 0 < g x) ∧
    (¬ ∀ x ∈ Set.Icc a b, g x < 0) := by
  have h0 : (0 : ℝ) ∈ Set.Icc (g a) (g b) := ⟨ha.le, hb.le⟩
  have hmem := intermediate_value_Icc hab hcont h0
  refine ⟨hmem, ?_, ?_⟩
  · intro hall
    have := hall a ⟨le_rfl, hab⟩
    linarith
  · intro hall
    have := hall b ⟨hab, le_rfl⟩
    linarith

end

end MultiChartCechTubeDescent

/-! ## Part II: Compositional Topological Programming Algebra & Controllability Walls -/

section TopologicalProgramCompositionAlgebra

/-- A topological programming step transforming control/chart/gate state `S`. -/
abbrev TopoOp (S : Type*) := S → S

/-- Identity (no-op) topological operation. -/
def TopoOp.id (S : Type*) : TopoOp S := fun s => s

/-- Sequential composition (`f` followed by `g`). -/
def TopoOp.seq {S : Type*} (f g : TopoOp S) : TopoOp S := fun s => g (f s)

/-- Sequential composition is associative. -/
theorem topoOp_seq_assoc {S : Type*} (f g h : TopoOp S) :
    TopoOp.seq (TopoOp.seq f g) h = TopoOp.seq f (TopoOp.seq g h) := rfl

/-- Left and right identity laws for topological operation composition. -/
theorem topoOp_seq_id {S : Type*} (f : TopoOp S) :
    TopoOp.seq (TopoOp.id S) f = f ∧ TopoOp.seq f (TopoOp.id S) = f := ⟨rfl, rfl⟩

/-- Operation `f` preserves state invariant `P`. -/
def Preserves {S : Type*} (P : S → Prop) (f : TopoOp S) : Prop :=
  ∀ s, P s → P (f s)

/-- Invariant preservation is closed under identity and sequential composition. -/
theorem preserves_id_and_seq {S : Type*} (P : S → Prop) {f g : TopoOp S}
    (hf : Preserves P f) (hg : Preserves P g) :
    Preserves P (TopoOp.id S) ∧ Preserves P (TopoOp.seq f g) :=
  ⟨fun _ h => h, fun s hs => hg (f s) (hf s hs)⟩

/-- Composite system state separating frozen underlying weights `W` from topological control `C`. -/
structure FixedWeightState (W C : Type*) where
  weights : W
  ctrl : C

/-- Lift a pure topological control operation `C → C` to `FixedWeightState W C` without weight edits. -/
def fixedWeightLift {W C : Type*} (op : TopoOp C) : TopoOp (FixedWeightState W C) :=
  fun s => { weights := s.weights, ctrl := op s.ctrl }

/-- Any finite sequence of lifted topological control operations leaves `weights` identically frozen. -/
theorem fixedWeight_program_preserves_weights {W C : Type*}
    (prog : List (TopoOp C)) (s : FixedWeightState W C) :
    (prog.foldl (fun cur op => fixedWeightLift op cur) s).weights = s.weights := by
  induction prog generalizing s with
  | nil => rfl
  | cons op rest ih =>
    simpa [fixedWeightLift] using ih (fixedWeightLift op s)

/-- Exact commutation predicate for two topological operations. -/
def Commutes {S : Type*} (f g : TopoOp S) : Prop :=
  TopoOp.seq f g = TopoOp.seq g f

/-- Masked topological intervention updating only coordinates in `M : Finset ι`. -/
def maskedOp {ι V : Type*} [DecidableEq ι] (M : Finset ι) (u : ι → V → V) :
    TopoOp (ι → V) :=
  fun s i => if i ∈ M then u i (s i) else s i

/-- **Disjoint-Support Topological Interventions Commute:**
If masks `M₁, M₂ : Finset ι` are disjoint, then `maskedOp M₁ u₁` and `maskedOp M₂ u₂`
commute identically on every state `s : ι → V`. -/
theorem disjoint_mask_ops_commute {ι V : Type*} [DecidableEq ι]
    (M₁ M₂ : Finset ι) (hdisj : Disjoint M₁ M₂) (u₁ u₂ : ι → V → V) :
    Commutes (maskedOp M₁ u₁) (maskedOp M₂ u₂) := by
  funext s i
  unfold TopoOp.seq maskedOp
  by_cases h1 : i ∈ M₁
  · have h2 : i ∉ M₂ := Finset.disjoint_left.mp hdisj h1
    simp [h1, h2]
  · by_cases h2 : i ∈ M₂
    · simp [h1, h2]
    · simp [h1, h2]

/-- **Coupled-Support Operations Break Commutation:**
When `f₁` modifies a bit that `f₂` reads, `f₁` and `f₂` fail to commute. -/
theorem coupled_support_ops_fail_commutation_witness :
    let f₁ : TopoOp (Bool × Bool) := fun s => (true, s.2)
    let f₂ : TopoOp (Bool × Bool) := fun s => (s.1, s.1)
    ¬ Commutes f₁ f₂ := by
  intro f₁ f₂ hcomm
  have heq := congrFun hcomm (false, false)
  simp [TopoOp.seq, f₁, f₂] at heq

/-- Exact finite-program reachability from `s₀` to `s` using primitive operations `ops`. -/
def ProgramReachable {S : Type*} (ops : Set (TopoOp S)) (s₀ s : S) : Prop :=
  Relation.ReflTransGen (fun x y => ∃ f ∈ ops, f x = y) s₀ s

/-- **Invariant-Barrier Controllability Wall:**
If every primitive `f ∈ ops` preserves `P`, then every state reachable by any finite program
over `ops` starting from `P s₀` still satisfies `P`. -/
theorem invariant_blocks_program_reachability {S : Type*}
    (ops : Set (TopoOp S)) (P : S → Prop)
    (hinv : ∀ f ∈ ops, Preserves P f) {s₀ s : S}
    (hreach : ProgramReachable ops s₀ s) :
    P s₀ → P s := by
  intro h0
  induction hreach with
  | refl => exact h0
  | tail _ hstep ih =>
    rcases hstep with ⟨f, hf, rfl⟩
    exact hinv f hf _ ih

/-- Six operational modes of a hysteretic rupture state machine with an absorbing terminal state. -/
inductive RuptureMode where
  | normal | strained | crisis | ruptured | repair | calcified
  deriving DecidableEq, Repr

/-- Deterministic mode transition step parameterized by entry/exit/crisis/rupture/repair
thresholds and calcification time. -/
noncomputable def stepRuptureMode (θ_ent θ_ex θ_cri θ_rup θ_rep : ℝ) (t_calc : ℕ)
    (m : RuptureMode) (S : ℝ) (repairAct : Bool) (timeInRup : ℕ) : RuptureMode :=
  match m with
  | .calcified => .calcified
  | .normal => if θ_ent ≤ S then .strained else .normal
  | .strained =>
      if θ_cri ≤ S then .crisis
      else if S < θ_ex then .normal
      else .strained
  | .crisis =>
      if θ_rup ≤ S then .ruptured
      else if S < θ_ent then .strained
      else .crisis
  | .ruptured =>
      if t_calc ≤ timeInRup ∧ !repairAct ∧ θ_rep ≤ S then .calcified
      else if S < θ_rep ∧ repairAct then .repair
      else .ruptured
  | .repair =>
      if θ_rup ≤ S then .ruptured
      else if S < θ_ex then .normal
      else .repair

/-- **Calcified Absorbing Barrier Under Any Finite Control Program:**
No finite sequence of `stepRuptureMode` control steps can drive a `.calcified` state to any
non-calcified mode. -/
theorem calcified_mode_unreachable_escape (θ_ent θ_ex θ_cri θ_rup θ_rep : ℝ) (t_calc : ℕ)
    (m_target : RuptureMode) (hne : m_target ≠ .calcified) :
    let ops : Set (TopoOp RuptureMode) :=
      { f | ∃ S rep tR, f = fun m => stepRuptureMode θ_ent θ_ex θ_cri θ_rup θ_rep t_calc m S rep tR }
    ¬ ProgramReachable ops .calcified m_target := by
  intro ops hreach
  have hinv : ∀ f ∈ ops, Preserves (fun m => m = RuptureMode.calcified) f := by
    rintro f ⟨S, rep, tR, rfl⟩ m hm
    subst hm
    rfl
  exact hne (invariant_blocks_program_reachability ops (fun m => m = RuptureMode.calcified) hinv hreach rfl)

/-- **Non-Increasing Budget Primitives Cannot Escape Debt:**
If every primitive operation in `ops` is non-budget-generating (`∀ s, f s ≤ s`), then no finite
program over `ops` can move a debt state `b₀ < 0` to any non-negative budget `0 ≤ b₁`. -/
theorem positive_cost_ops_cannot_escape_debt (ops : Set (TopoOp ℝ))
    (hnoninc : ∀ f ∈ ops, ∀ b, f b ≤ b) {b₀ b₁ : ℝ} (hdebt : b₀ < 0) (hrec : 0 ≤ b₁) :
    ¬ ProgramReachable ops b₀ b₁ := by
  intro hreach
  have hinv : ∀ f ∈ ops, Preserves (fun b => b < 0) f :=
    fun f hf b hb => lt_of_le_of_lt (hnoninc f hf b) hb
  have hlt : b₁ < 0 := invariant_blocks_program_reachability ops (fun b => b < 0) hinv hreach hdebt
  linarith

/-- **Routing vs. Topological Surgery Controllability Separation:**
On two basins `Fin 2`, fixed-basin routing primitives `{id}` cannot reach basin `1` from
basin `0`, while adjoining a single bridge primitive (`0 ↦ 1`) makes basin `1` reachable in
one step. -/
theorem routing_vs_surgery_controllability_separation :
    let ops_route : Set (TopoOp (Fin 2)) := {TopoOp.id (Fin 2)}
    let op_bridge : TopoOp (Fin 2) := fun _ => 1
    ¬ ProgramReachable ops_route 0 1 ∧
    ProgramReachable (insert op_bridge ops_route) 0 1 := by
  intro ops_route op_bridge
  constructor
  · intro hreach
    have hinv : ∀ f ∈ ops_route, Preserves (fun x : Fin 2 => x = 0) f := by
      intro f hf x hx
      rw [Set.mem_singleton_iff] at hf
      subst hf
      exact hx
    have h0 : (1 : Fin 2) = 0 :=
      invariant_blocks_program_reachability ops_route (fun x : Fin 2 => x = 0) hinv hreach rfl
    exact absurd h0 (by decide)
  · exact Relation.ReflTransGen.single ⟨op_bridge, Set.mem_insert _ _, rfl⟩

end TopologicalProgramCompositionAlgebra

/-! ## Part III: Constructive Program Synthesis, Dual Invariants & Parallel Compression -/

section TopologicalProgramSynthesisAndDualInvariants

/-- **Exact Reachability–Invariant Duality:**
Target `s_target` is unreachable from `s₀` by any finite program over `ops` if and only if
there exists an `ops`-invariant barrier predicate `P` holding at `s₀` and failing at `s_target`. -/
theorem reachability_dual_invariant_iff {S : Type*}
    (ops : Set (TopoOp S)) (s₀ s_target : S) :
    (¬ ProgramReachable ops s₀ s_target) ↔
      ∃ P : S → Prop, P s₀ ∧ ¬ P s_target ∧ ∀ f ∈ ops, Preserves P f := by
  constructor
  · intro hunreach
    refine ⟨ProgramReachable ops s₀, Relation.ReflTransGen.refl, hunreach, ?_⟩
    intro f hf x hx
    exact Relation.ReflTransGen.tail hx ⟨f, hf, rfl⟩
  · rintro ⟨P, h0, hnt, hinv⟩ hreach
    exact hnt (invariant_blocks_program_reachability ops P hinv hreach h0)

/-- **Finite Inflationary Stabilization Bound:**
Any inflationary operator `F : Finset S → Finset S` (`∀ A, A ⊆ F A`) on a finite type `S`
reaches a fixed point `F (F^[k] A₀) = F^[k] A₀` at some `k ≤ Fintype.card S`. -/
theorem finite_monotone_finset_stabilizes {S : Type*} [Fintype S] [DecidableEq S]
    (F : Finset S → Finset S) (hinc : ∀ A, A ⊆ F A) (A₀ : Finset S) :
    ∃ k ≤ Fintype.card S, F (F^[k] A₀) = F^[k] A₀ := by
  by_contra hno
  push Not at hno
  have hgrow : ∀ m ≤ Fintype.card S + 1, m ≤ (F^[m] A₀).card := by
    intro m hm
    induction m with
    | zero => exact Nat.zero_le _
    | succ m ih =>
      have hm_le : m ≤ Fintype.card S := Nat.le_of_succ_le_succ hm
      have hss : F^[m] A₀ ⊂ F (F^[m] A₀) :=
        Finset.ssubset_iff_subset_ne.mpr ⟨hinc (F^[m] A₀), (hno m hm_le).symm⟩
      have hlt : (F^[m] A₀).card < (F (F^[m] A₀)).card := Finset.card_lt_card hss
      have hstep : F^[m + 1] A₀ = F (F^[m] A₀) := Function.iterate_succ_apply' F m A₀
      rw [hstep]
      have := ih (Nat.le_succ_of_le hm_le)
      omega
  have hbig := hgrow (Fintype.card S + 1) le_rfl
  have hcap : (F^[Fintype.card S + 1] A₀).card ≤ Fintype.card S := Finset.card_le_univ _
  omega

/-- Once an operator fixes `F^[k] A₀`, every later iterate `n ≥ k` stays equal to `F^[k] A₀`. -/
theorem iterate_eq_of_fixpoint {α : Type*} (F : α → α) {a : α} {k : ℕ}
    (hfix : F (F^[k] a) = F^[k] a) :
    ∀ n, k ≤ n → F^[n] a = F^[k] a := by
  intro n hkn
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hkn
  induction d with
  | zero => simp
  | succ d ih =>
    have h1 : F^[k + (d + 1)] a = F (F^[k + d] a) := by
      rw [← Nat.add_assoc, Function.iterate_succ_apply']
    rw [h1, ih (Nat.le_add_right k d), hfix]

/-- One-step finite BFS expansion under a finite list of topological primitives `ops`. -/
def stepReach {S : Type*} [DecidableEq S] (ops : List (TopoOp S)) (A : Finset S) : Finset S :=
  A ∪ A.biUnion (fun x => (ops.map (fun f => f x)).toFinset)

/-- `k`-step BFS reachable finset from `s₀` under finite primitive list `ops`. -/
def reachSet {S : Type*} [DecidableEq S] (ops : List (TopoOp S)) (s₀ : S) (k : ℕ) : Finset S :=
  (stepReach ops)^[k] {s₀}

theorem subset_stepReach {S : Type*} [DecidableEq S] (ops : List (TopoOp S)) (A : Finset S) :
    A ⊆ stepReach ops A :=
  Finset.subset_union_left

theorem mem_stepReach_of_op {S : Type*} [DecidableEq S] (ops : List (TopoOp S))
    {A : Finset S} {f : TopoOp S} (hf : f ∈ ops) {x : S} (hx : x ∈ A) :
    f x ∈ stepReach ops A := by
  unfold stepReach
  refine Finset.mem_union_right _ ?_
  rw [Finset.mem_biUnion]
  refine ⟨x, hx, ?_⟩
  rw [List.mem_toFinset, List.mem_map]
  exact ⟨f, hf, rfl⟩

/-- Every element in `reachSet ops s₀ k` is `ProgramReachable` from `s₀`. -/
theorem reachable_of_mem_reachSet {S : Type*} [DecidableEq S]
    (ops : List (TopoOp S)) (s₀ : S) :
    ∀ k x, x ∈ reachSet ops s₀ k → ProgramReachable {f | f ∈ ops} s₀ x := by
  intro k
  induction k with
  | zero =>
    intro x hx
    simp [reachSet] at hx
    subst hx
    exact Relation.ReflTransGen.refl
  | succ k ih =>
    intro x hx
    have hstep : reachSet ops s₀ (k + 1) = stepReach ops (reachSet ops s₀ k) :=
      Function.iterate_succ_apply' (stepReach ops) k {s₀}
    rw [hstep, stepReach, Finset.mem_union] at hx
    rcases hx with hx_old | hx_new
    · exact ih x hx_old
    · rw [Finset.mem_biUnion] at hx_new
      rcases hx_new with ⟨y, hy, hxy⟩
      rw [List.mem_toFinset, List.mem_map] at hxy
      rcases hxy with ⟨f, hf, rfl⟩
      exact Relation.ReflTransGen.tail (ih y hy) ⟨f, hf, rfl⟩

/-- **Exact Finite-State Reachability Completeness & Dual Invariant Certificate:**
On any finite state space `S`, `I := reachSet ops s₀ (Fintype.card S)` contains `s₀`, is
closed under every `f ∈ ops`, and satisfies `ProgramReachable {f | f ∈ ops} s₀ s_t ↔ s_t ∈ I`. -/
theorem finite_program_reachability_iff_mem_reachSet {S : Type*} [Fintype S] [DecidableEq S]
    (ops : List (TopoOp S)) (s₀ : S) :
    let I : Finset S := reachSet ops s₀ (Fintype.card S)
    (s₀ ∈ I) ∧
    (∀ f ∈ ops, ∀ x ∈ I, f x ∈ I) ∧
    (∀ s_t, ProgramReachable {f | f ∈ ops} s₀ s_t ↔ s_t ∈ I) := by
  intro I
  obtain ⟨k, hk_le, hfix⟩ := finite_monotone_finset_stabilizes (stepReach ops) (subset_stepReach ops) {s₀}
  have hI_eq : I = (stepReach ops)^[k] {s₀} :=
    iterate_eq_of_fixpoint (stepReach ops) hfix (Fintype.card S) hk_le
  have hI_fix : stepReach ops I = I := by rw [hI_eq, hfix]
  have hs0 : s₀ ∈ I := by
    have hmono : ∀ n, s₀ ∈ reachSet ops s₀ n := by
      intro n
      induction n with
      | zero => simp [reachSet]
      | succ n ih =>
        rw [reachSet, Function.iterate_succ_apply']
        exact subset_stepReach ops _ ih
    exact hmono (Fintype.card S)
  have hclosed : ∀ f ∈ ops, ∀ x ∈ I, f x ∈ I := by
    intro f hf x hx
    rw [← hI_fix]
    exact mem_stepReach_of_op ops hf hx
  refine ⟨hs0, hclosed, fun s_t => ⟨fun hreach => ?_, fun hmem => reachable_of_mem_reachSet ops s₀ _ s_t hmem⟩⟩
  exact invariant_blocks_program_reachability {f | f ∈ ops} (fun x => x ∈ I) hclosed hreach hs0

/-- Execute an indexed finite topological program `prog : List (Fin ops.length)` from `s₀`. -/
def execProgram {S : Type*} (ops : List (TopoOp S)) (prog : List (Fin ops.length)) (s₀ : S) : S :=
  prog.foldl (fun cur i => ops.get i cur) s₀

theorem execProgram_append {S : Type*} (ops : List (TopoOp S))
    (p₁ p₂ : List (Fin ops.length)) (s₀ : S) :
    execProgram ops (p₁ ++ p₂) s₀ = execProgram ops p₂ (execProgram ops p₁ s₀) := by
  unfold execProgram
  exact List.foldl_append

/-- Every `ProgramReachable` path over finite list `ops` is realized by an explicit `List (Fin ops.length)`. -/
theorem exists_execProgram_of_reachable {S : Type*} (ops : List (TopoOp S)) {s₀ s_t : S}
    (hreach : ProgramReachable {f | f ∈ ops} s₀ s_t) :
    ∃ prog : List (Fin ops.length), execProgram ops prog s₀ = s_t := by
  induction hreach with
  | refl => exact ⟨[], rfl⟩
  | tail _ hstep ih =>
    rcases ih with ⟨prog, hrun⟩
    rcases hstep with ⟨f, hf, rfl⟩
    obtain ⟨idx, hidx⟩ := List.mem_iff_get.mp hf
    refine ⟨prog ++ [idx], ?_⟩
    rw [execProgram_append, hrun]
    exact congrFun hidx _

/-- **Pigeonhole Shortest-Program Bound:**
If any finite program reaches `s_t` from `s₀`, there exists a loop-free program `prog'` with
`prog'.length < Fintype.card S` achieving the exact same transition `s₀ ↦ s_t`. -/
theorem shortest_program_length_lt_card {S : Type*} [Fintype S]
    (ops : List (TopoOp S)) (s₀ s_t : S) :
    ∀ (n : ℕ) (prog : List (Fin ops.length)),
      prog.length = n → execProgram ops prog s₀ = s_t →
      ∃ prog' : List (Fin ops.length), prog'.length < Fintype.card S ∧ execProgram ops prog' s₀ = s_t := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro prog hlen hrun
    by_cases hlt : prog.length < Fintype.card S
    · exact ⟨prog, hlt, hrun⟩
    · have hcard : Fintype.card S < Fintype.card (Fin (prog.length + 1)) := by
        simp; omega
      let trace : Fin (prog.length + 1) → S := fun k => execProgram ops (prog.take k.1) s₀
      obtain ⟨i, j, hij, heq⟩ := Fintype.exists_ne_map_eq_of_card_lt trace hcard
      have hord : i.1 < j.1 ∨ j.1 < i.1 := Nat.lt_or_gt.mp (Fin.val_ne_of_ne hij)
      have hcut : ∀ (a b : Fin (prog.length + 1)), a.1 < b.1 → trace a = trace b →
          ∃ prog' : List (Fin ops.length), prog'.length < Fintype.card S ∧ execProgram ops prog' s₀ = s_t := by
        intro a b hab htab
        let p_short := prog.take a.1 ++ prog.drop b.1
        have hlen_short : p_short.length < n := by
          have ha_le : a.1 ≤ prog.length := Nat.le_of_lt_succ a.2
          have hb_le : b.1 ≤ prog.length := Nat.le_of_lt_succ b.2
          have hps : p_short.length = a.1 + (prog.length - b.1) := by
            simp [p_short, List.length_append, List.length_take, List.length_drop, Nat.min_eq_left ha_le]
          omega
        have hrun_short : execProgram ops p_short s₀ = s_t := by
          have hsplit : prog.take b.1 ++ prog.drop b.1 = prog := List.take_append_drop b.1 prog
          have h1 : execProgram ops (prog.drop b.1) (trace b) = s_t := by
            dsimp only [trace]
            rw [← execProgram_append, hsplit, hrun]
          dsimp only [p_short]
          rw [execProgram_append]
          change execProgram ops (prog.drop b.1) (trace a) = s_t
          rw [htab, h1]
        exact ih p_short.length hlen_short p_short rfl hrun_short
      rcases hord with h1 | h2
      · exact hcut i j h1 heq
      · exact hcut j i h2 heq.symm

/-- **Complete Constructive Synthesis vs. Dual-Invariant Dichotomy:**
For any finite state space `S`, finite primitive list `ops`, start `s₀`, and target `s_t`,
either there exists a loop-free program of length `< Fintype.card S` executing `s₀ ↦ s_t`,
or there exists an explicit finite closed dual invariant `I : Finset S` separating `s₀` from `s_t`. -/
theorem constructive_synthesis_or_dual_invariant {S : Type*} [Fintype S] [DecidableEq S]
    (ops : List (TopoOp S)) (s₀ s_t : S) :
    (∃ prog : List (Fin ops.length), prog.length < Fintype.card S ∧ execProgram ops prog s₀ = s_t) ∨
    (∃ I : Finset S, s₀ ∈ I ∧ s_t ∉ I ∧ ∀ f ∈ ops, ∀ x ∈ I, f x ∈ I) := by
  have hfin := finite_program_reachability_iff_mem_reachSet ops s₀
  by_cases hmem : s_t ∈ reachSet ops s₀ (Fintype.card S)
  · left
    have hreach := (hfin.2.2 s_t).mpr hmem
    obtain ⟨prog, hrun⟩ := exists_execProgram_of_reachable ops hreach
    exact shortest_program_length_lt_card ops s₀ s_t prog.length prog rfl hrun
  · right
    exact ⟨reachSet ops s₀ (Fintype.card S), hfin.1, hmem, hfin.2.1⟩

/-- Single-step parallel application of two masked operations on disjoint masks `M₁, M₂`. -/
def parallelMaskOp {ι V : Type*} [DecidableEq ι]
    (M₁ M₂ : Finset ι) (u₁ u₂ : ι → V → V) : TopoOp (ι → V) :=
  fun s i => if i ∈ M₁ then u₁ i (s i) else if i ∈ M₂ then u₂ i (s i) else s i

/-- **Disjoint-Mask Parallel Depth-1 Compression:**
Whenever `Disjoint M₁ M₂`, executing `maskedOp M₁ u₁` followed sequentially by `maskedOp M₂ u₂`
compresses identically to single-step parallel depth `1` (`parallelMaskOp M₁ M₂ u₁ u₂`). -/
theorem disjoint_mask_parallel_depth_one {ι V : Type*} [DecidableEq ι]
    (M₁ M₂ : Finset ι) (hdisj : Disjoint M₁ M₂) (u₁ u₂ : ι → V → V) :
    TopoOp.seq (maskedOp M₁ u₁) (maskedOp M₂ u₂) = parallelMaskOp M₁ M₂ u₁ u₂ := by
  funext s i
  unfold TopoOp.seq maskedOp parallelMaskOp
  by_cases h1 : i ∈ M₁
  · have h2 : i ∉ M₂ := Finset.disjoint_left.mp hdisj h1
    simp [h1, h2]
  · by_cases h2 : i ∈ M₂
    · simp [h1, h2]
    · simp [h1, h2]

end TopologicalProgramSynthesisAndDualInvariants

/-! ## Part IV: Quotient-Lifted Soundness, Fiber Leakage & Margin-Guarded Native Replay -/

section QuotientLiftedTopologicalProgramSoundness

/-- Exact indexed semiconjugacy between concrete operations `opsX` on `X` and quotient operations
`opsQ` on `Q` along readout/abstraction `q : X → Q`. -/
def OpListSemiconj {X Q : Type*} (q : X → Q)
    (opsX : List (TopoOp X)) (opsQ : List (TopoOp Q)) (hlen : opsX.length = opsQ.length) : Prop :=
  ∀ (i : Fin opsX.length) (x : X), q (opsX.get i x) = opsQ.get (i.cast hlen) (q x)

/-- **Exact Quotient-Lifted Program Replay:**
Under indexed semiconjugacy `OpListSemiconj q opsX opsQ hlen`, executing any finite program
`prog` on the concrete substrate `X` projects via `q` to the exact quotient execution on `Q`. -/
theorem quotient_lifted_program_replay_exact {X Q : Type*} (q : X → Q)
    (opsX : List (TopoOp X)) (opsQ : List (TopoOp Q)) (hlen : opsX.length = opsQ.length)
    (hsemi : OpListSemiconj q opsX opsQ hlen)
    (prog : List (Fin opsX.length)) (x₀ : X) :
    q (execProgram opsX prog x₀) = execProgram opsQ (prog.map (Fin.cast hlen)) (q x₀) := by
  induction prog generalizing x₀ with
  | nil => rfl
  | cons idx rest ih =>
    unfold execProgram
    simp only [List.map_cons, List.foldl_cons]
    have hstep : q (opsX.get idx x₀) = opsQ.get (idx.cast hlen) (q x₀) := hsemi idx x₀
    have hrec := ih (opsX.get idx x₀)
    unfold execProgram at hrec
    rw [hrec, hstep]

/-- **Quotient Dual-Invariant Certificate Lifts to Concrete Impossibility:**
If a finite quotient admits a closed dual invariant `I : Finset Q` with `q x₀ ∈ I` and
`q x_t ∉ I`, then no finite concrete program over `opsX` can reach `x_t` from `x₀`
on the full (possibly infinite/continuous) substrate `X`. -/
theorem quotient_dual_invariant_lifts_to_concrete_impossibility {X Q : Type*} [DecidableEq Q]
    (q : X → Q) (opsX : List (TopoOp X)) (opsQ : List (TopoOp Q))
    (hlen : opsX.length = opsQ.length) (hsemi : OpListSemiconj q opsX opsQ hlen)
    (I : Finset Q) (x₀ x_t : X)
    (h0 : q x₀ ∈ I) (ht : q x_t ∉ I)
    (hclosed : ∀ fQ ∈ opsQ, ∀ y ∈ I, fQ y ∈ I) :
    ¬ ProgramReachable {f | f ∈ opsX} x₀ x_t := by
  intro hreach
  have hinv : ∀ f ∈ ({f | f ∈ opsX} : Set (TopoOp X)), Preserves (fun x : X => q x ∈ I) f := by
    intro f hf x hx
    obtain ⟨idx, rfl⟩ := List.mem_iff_get.mp hf
    rw [hsemi idx x]
    exact hclosed (opsQ.get (idx.cast hlen)) (List.get_mem opsQ _) (q x) hx
  exact ht (invariant_blocks_program_reachability {f | f ∈ opsX} (fun x => q x ∈ I) hinv hreach h0)

/-- **Concrete-Substrate Lifted Synthesis-or-Impossibility Dichotomy:**
For any concrete substrate `X` semiconjugate onto a finite quotient `Q`, start `x₀ : X`, and
target quotient class `q_t : Q`, either there exists a loop-free concrete program of length
`< Fintype.card Q` steering `x₀` into class `q_t`, or there exists a finite closed dual
invariant `I : Finset Q` certifying no finite concrete program on `X` can ever enter `q_t`. -/
theorem quotient_lifted_dichotomy {X Q : Type*} [Fintype Q] [DecidableEq Q]
    (q : X → Q) (opsX : List (TopoOp X)) (opsQ : List (TopoOp Q))
    (hlen : opsX.length = opsQ.length) (hsemi : OpListSemiconj q opsX opsQ hlen)
    (x₀ : X) (q_t : Q) :
    (∃ prog : List (Fin opsX.length),
      prog.length < Fintype.card Q ∧ q (execProgram opsX prog x₀) = q_t) ∨
    (∃ I : Finset Q, q x₀ ∈ I ∧ q_t ∉ I ∧
      ∀ x_t : X, q x_t = q_t → ¬ ProgramReachable {f | f ∈ opsX} x₀ x_t) := by
  rcases constructive_synthesis_or_dual_invariant opsQ (q x₀) q_t with
    ⟨progQ, hlt, hrunQ⟩ | ⟨I, h0, hnt, hclosed⟩
  · left
    let progX : List (Fin opsX.length) := progQ.map (Fin.cast hlen.symm)
    refine ⟨progX, by simp [progX, hlt], ?_⟩
    rw [quotient_lifted_program_replay_exact q opsX opsQ hlen hsemi progX x₀]
    have hmap : progX.map (Fin.cast hlen) = progQ := by
      dsimp only [progX]
      rw [List.map_map]
      have hid : Fin.cast hlen ∘ Fin.cast hlen.symm = id := by funext i; ext; rfl
      rw [hid, List.map_id]
    rw [hmap, hrunQ]
  · right
    refine ⟨I, h0, hnt, fun x_t hqt => ?_⟩
    exact quotient_dual_invariant_lifts_to_concrete_impossibility
      q opsX opsQ hlen hsemi I x₀ x_t h0 (by rw [hqt]; exact hnt) hclosed

/-- Fiber incompatibility witness: if two states share the same summary `img s = img t`
yet differ in `P s ≠ P t`, then `P` cannot factor through `img`. -/
theorem no_factor_of_witness {S K B : Type*} (img : S → K) (P : S → B) {s t : S}
    (himg : img s = img t) (hP : P s ≠ P t) :
    ¬ ∃ G : K → B, ∀ x, P x = G (img x) := by
  rintro ⟨G, hG⟩
  exact hP (by rw [hG s, hG t, himg])

/-- **Fiber Leakage Blocks Any Quotient-Level Transition Map:**
If two concrete states share the same coarse quotient class (`q x₁ = q x₂`) yet diverge after
applying `fX` (`q (fX x₁) ≠ q (fX x₂)`), then no quotient operator `fQ : Q → Q` is
semiconjugate to `fX`, and every candidate `fQ` fails replay on at least one of `{x₁, x₂}`. -/
theorem coarse_quotient_fiber_leakage_blocks_semiconjugacy {X Q : Type*}
    (q : X → Q) (fX : X → X) (x₁ x₂ : X)
    (hsame : q x₁ = q x₂) (hsplit : q (fX x₁) ≠ q (fX x₂)) :
    (¬ ∃ fQ : Q → Q, ∀ x : X, q (fX x) = fQ (q x)) ∧
    (∀ fQ : Q → Q, q (fX x₁) ≠ fQ (q x₁) ∨ q (fX x₂) ≠ fQ (q x₂)) := by
  have hno : ¬ ∃ fQ : Q → Q, ∀ x : X, q (fX x) = fQ (q x) :=
    no_factor_of_witness q (fun x => q (fX x)) hsame hsplit
  refine ⟨hno, fun fQ => ?_⟩
  by_contra hboth
  push Not at hboth
  rcases hboth with ⟨h1, h2⟩
  apply hsplit
  rw [h1, h2, hsame]

/-- **Margin-Guarded Multi-Step Native Replay:**
If a perturbed scoring readout `score'` lies within `‖score' - score‖_∞ ≤ eps` and every step
`k ≤ N` along a compiled trajectory `traj` maintains strict margin
`2 * eps < score (traj k) (win k) - score (traj k) v` for all `v ≠ win k`, then `win k`
remains the unique strict winner under `score'` at every step `k ≤ N`. -/
theorem margin_guarded_trace_preserves_argmax {X V : Type*}
    (score score' : X → V → ℝ) (eps : ℝ)
    (hpert : ∀ x v, |score' x v - score x v| ≤ eps)
    (traj : ℕ → X) (win : ℕ → V) (N : ℕ)
    (hguard : ∀ k ≤ N, ∀ v, v ≠ win k → 2 * eps < score (traj k) (win k) - score (traj k) v) :
    ∀ k ≤ N, ∀ v, v ≠ win k → score' (traj k) v < score' (traj k) (win k) := by
  intro k hk v hv
  have hg := hguard k hk v hv
  have h1 := (abs_le.mp (hpert (traj k) (win k))).1
  have h2 := (abs_le.mp (hpert (traj k) v)).2
  linarith

end QuotientLiftedTopologicalProgramSoundness

/-! ## Part V: Stabilized Future-Behavior Quotients (`E_n → E_∞`) & Metric Holonomy -/

section StabilizedFiberQuotientsAndMetricHolonomy

/-- `n`-step observational equivalence `E_n` for deterministic dynamics `(step, obs)`. -/
def horizonEq {S O : Type*} (step : S → S) (obs : S → O) (n : ℕ) (x y : S) : Prop :=
  ∀ k < n, obs (step^[k] x) = obs (step^[k] y)

/-- Infinite-horizon observational equivalence `E_∞`. -/
def infHorizonEq {S O : Type*} (step : S → S) (obs : S → O) (x y : S) : Prop :=
  ∀ k : ℕ, obs (step^[k] x) = obs (step^[k] y)

/-- Each `E_n` is an equivalence relation on `S`. -/
theorem horizonEq_equivalence {S O : Type*} (step : S → S) (obs : S → O) (n : ℕ) :
    Equivalence (horizonEq step obs n) where
  refl _ _ _ := rfl
  symm h k hk := (h k hk).symm
  trans h1 h2 k hk := (h1 k hk).trans (h2 k hk)

/-- Higher horizons refine lower horizons (`m ≤ n → E_n ≤ E_m`). -/
theorem horizonEq_antitone {S O : Type*} (step : S → S) (obs : S → O) {m n : ℕ}
    (hmn : m ≤ n) {x y : S} (h : horizonEq step obs n x y) :
    horizonEq step obs m x y :=
  fun k hk => h k (lt_of_lt_of_le hk hmn)

/-- `E_∞` is the exact intersection `⋂_n E_n` of all finite-horizon equivalences. -/
theorem infHorizonEq_iff_forall_horizonEq {S O : Type*} (step : S → S) (obs : S → O) (x y : S) :
    infHorizonEq step obs x y ↔ ∀ n : ℕ, horizonEq step obs n x y := by
  constructor
  · intro h n k _; exact h k
  · intro h k; exact h (k + 1) k (Nat.lt_succ_self k)

/-- **One-Step Stabilization Collapses `E_n → E_∞` and Certifies Forward Bisimulation:**
If `E_n` does not strictly refine at `n + 1` (`∀ x y, E_n x y → E_{n+1} x y`), then:
1. `E_n` is a forward congruence (`E_n x y → E_n (step x) (step y)`), and
2. `E_n x y ↔ E_∞ x y` identically for all `x, y : S`. -/
theorem finite_horizon_stabilization_implies_inf_and_bisimulation {S O : Type*}
    (step : S → S) (obs : S → O) (n : ℕ)
    (hstab : ∀ x y, horizonEq step obs n x y → horizonEq step obs (n + 1) x y) :
    (∀ x y, horizonEq step obs n x y → horizonEq step obs n (step x) (step y)) ∧
    (∀ x y, horizonEq step obs n x y ↔ infHorizonEq step obs x y) := by
  have hcong : ∀ x y, horizonEq step obs n x y → horizonEq step obs n (step x) (step y) := by
    intro x y hxy k hk
    have hnext := hstab x y hxy (k + 1) (Nat.succ_lt_succ hk)
    simpa [Function.iterate_succ_apply] using hnext
  have hiter : ∀ m x y, horizonEq step obs n x y →
      horizonEq step obs n (step^[m] x) (step^[m] y) := by
    intro m
    induction m with
    | zero => intro x y h; simpa using h
    | succ m ih =>
      intro x y h
      have h1 := ih x y h
      have h2 := hcong _ _ h1
      simpa [Function.iterate_succ_apply'] using h2
  refine ⟨hcong, fun x y => ⟨fun hxy k => ?_, fun hinf k _ => hinf k⟩⟩
  have hstepk := hiter k x y hxy
  have h0 := hstab _ _ hstepk 0 (Nat.zero_lt_succ n)
  simpa using h0

/-- **Strict Refinement Witness Before Stabilization:**
On `Fin 3` with shift `0 ↦ 1 ↦ 2 ↦ 2` and readout `obs i = (i == 2)`, states `0` and `1`
agree at horizon `1` (`E_1`) yet separate at horizon `2` (`¬ E_2`). -/
theorem strict_refinement_before_stabilization_witness :
    let step : Fin 3 → Fin 3 := fun i => if i = 0 then 1 else 2
    let obs : Fin 3 → Bool := fun i => decide (i = 2)
    horizonEq step obs 1 0 1 ∧ ¬ horizonEq step obs 2 0 1 := by
  intro step obs
  constructor
  · intro k hk
    have hk0 : k = 0 := by omega
    subst hk0
    decide
  · intro h2
    have h1 := h2 1 (by decide)
    simp [step, obs] at h1

/-- **Contractive Loop Holonomy Geometric Decay & Uniform Drift Ceiling:**
If loop monodromy `L : M → M` is `ρ`-contractive (`0 ≤ ρ`, `dist (L x) (L y) ≤ ρ * dist x y`),
then for every `n : ℕ`:
1. `dist (L^[n] x) (L^[n] y) ≤ ρ ^ n * dist x y`,
2. `dist (L^[n] s) s ≤ (∑ k ∈ range n, ρ ^ k) * dist (L s) s`, and
3. when `ρ < 1`, `dist (L^[n] s) s ≤ dist (L s) s / (1 - ρ)` uniformly for all `n`. -/
theorem contractive_loop_holonomy_geometric_decay {M : Type*} [PseudoMetricSpace M]
    (L : M → M) (ρ : ℝ) (hρ0 : 0 ≤ ρ)
    (hcon : ∀ x y, dist (L x) (L y) ≤ ρ * dist x y) :
    (∀ n x y, dist (L^[n] x) (L^[n] y) ≤ ρ ^ n * dist x y) ∧
    (∀ n s, dist (L^[n] s) s ≤ (∑ k ∈ Finset.range n, ρ ^ k) * dist (L s) s) ∧
    (ρ < 1 → ∀ n s, dist (L^[n] s) s ≤ dist (L s) s / (1 - ρ)) := by
  have hpow : ∀ n x y, dist (L^[n] x) (L^[n] y) ≤ ρ ^ n * dist x y := by
    intro n
    induction n with
    | zero => intro x y; simp
    | succ n ih =>
      intro x y
      rw [Function.iterate_succ_apply', Function.iterate_succ_apply']
      have h1 := hcon (L^[n] x) (L^[n] y)
      have h2 := mul_le_mul_of_nonneg_left (ih x y) hρ0
      calc dist (L (L^[n] x)) (L (L^[n] y))
          ≤ ρ * dist (L^[n] x) (L^[n] y) := h1
        _ ≤ ρ * (ρ ^ n * dist x y) := h2
        _ = ρ ^ (n + 1) * dist x y := by ring
  have hsum : ∀ n s, dist (L^[n] s) s ≤ (∑ k ∈ Finset.range n, ρ ^ k) * dist (L s) s := by
    intro n s
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Finset.sum_range_succ, add_mul]
      have hstep : dist (L^[n + 1] s) (L^[n] s) ≤ ρ ^ n * dist (L s) s := by
        simpa [Function.iterate_succ_apply] using hpow n (L s) s
      calc dist (L^[n + 1] s) s
          ≤ dist (L^[n + 1] s) (L^[n] s) + dist (L^[n] s) s := dist_triangle _ _ _
        _ ≤ ρ ^ n * dist (L s) s + (∑ k ∈ Finset.range n, ρ ^ k) * dist (L s) s :=
            add_le_add hstep ih
        _ = (∑ k ∈ Finset.range n, ρ ^ k) * dist (L s) s + ρ ^ n * dist (L s) s := by ring
  refine ⟨hpow, hsum, fun hρ1 n s => ?_⟩
  have hden : 0 < 1 - ρ := by linarith
  have hgeom : (∑ k ∈ Finset.range n, ρ ^ k) * (1 - ρ) = 1 - ρ ^ n := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Finset.sum_range_succ, add_mul, ih]
      ring
  have hsum_le : ∑ k ∈ Finset.range n, ρ ^ k ≤ 1 / (1 - ρ) := by
    rw [le_div_iff₀ hden, hgeom]
    have hnn : 0 ≤ ρ ^ n := pow_nonneg hρ0 n
    linarith
  have hd_nn : 0 ≤ dist (L s) s := dist_nonneg
  calc dist (L^[n] s) s
      ≤ (∑ k ∈ Finset.range n, ρ ^ k) * dist (L s) s := hsum n s
    _ ≤ (1 / (1 - ρ)) * dist (L s) s := mul_le_mul_of_nonneg_right hsum_le hd_nn
    _ = dist (L s) s / (1 - ρ) := by ring

/-- **Zero-Dissipation Isometric Holonomy Produces Unbounded Secular Drift:**
On `ℝ` with `L x = x + δ` (`δ > 0`, `ρ = 1`), iterating the loop gives `dist (L^[n] s) s = n * δ`,
exceeding every finite drift ceiling `B`. -/
theorem isometric_holonomy_unbounded_drift_witness (δ : ℝ) (hδ : 0 < δ) (s B : ℝ) :
    let L : ℝ → ℝ := fun x => x + δ
    (∀ n : ℕ, L^[n] s = s + (n : ℝ) * δ) ∧
    (∃ n : ℕ, B < dist (L^[n] s) s) := by
  intro L
  have hiter : ∀ n : ℕ, L^[n] s = s + (n : ℝ) * δ := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Function.iterate_succ_apply', ih]
      dsimp only [L]
      push_cast
      ring
  refine ⟨hiter, ?_⟩
  obtain ⟨n, hn⟩ := exists_nat_gt (B / δ)
  refine ⟨n, ?_⟩
  rw [hiter n, Real.dist_eq]
  have hsub : s + (n : ℝ) * δ - s = (n : ℝ) * δ := by ring
  rw [hsub, abs_of_nonneg (mul_nonneg (Nat.cast_nonneg n) hδ.le)]
  exact (div_lt_iff₀ hδ).mp hn

/-- **Approximate Overlap Cocycle Composition:**
If overlap transition `g₂₃` is `K`-Lipschitz (`K ≥ 0`) and local overlap matching defects are
bounded by `δ₁, δ₂`, then composed transport obeys `dist (g₂₃ (g₁₂ s₁)) s₃ ≤ K * δ₁ + δ₂`. -/
theorem approximate_cocycle_triangle_composition {M : Type*} [PseudoMetricSpace M]
    (g₁₂ g₂₃ : M → M) (K δ₁ δ₂ : ℝ) (hK : 0 ≤ K)
    (hlip : ∀ x y, dist (g₂₃ x) (g₂₃ y) ≤ K * dist x y)
    (s₁ s₂ s₃ : M) (h1 : dist (g₁₂ s₁) s₂ ≤ δ₁) (h2 : dist (g₂₃ s₂) s₃ ≤ δ₂) :
    dist (g₂₃ (g₁₂ s₁)) s₃ ≤ K * δ₁ + δ₂ := by
  calc dist (g₂₃ (g₁₂ s₁)) s₃
      ≤ dist (g₂₃ (g₁₂ s₁)) (g₂₃ s₂) + dist (g₂₃ s₂) s₃ := dist_triangle _ _ _
    _ ≤ K * dist (g₁₂ s₁) s₂ + δ₂ := add_le_add (hlip _ _) h2
    _ ≤ K * δ₁ + δ₂ := by linarith [mul_le_mul_of_nonneg_left h1 hK]

end StabilizedFiberQuotientsAndMetricHolonomy

end StandaloneProofs.SheafDescentAndTopology.MultiChartTubeDescentAndTopologicalProgramAlgebra
