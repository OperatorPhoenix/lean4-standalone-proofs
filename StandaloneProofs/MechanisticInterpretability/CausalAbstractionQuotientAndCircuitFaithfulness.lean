import Mathlib

/-!
# Interchange-Faithful Causal Abstraction Quotients & Circuit-Localization Faithfulness Algebra

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
uniting exact deterministic causal abstractions, behavioral quotient universality, finite-horizon
Moore witness bounds, circuit-localization `(CPR, CMD)` integral algebra, DAG Kirchhoff/bottleneck
conservation, Grassmann subspace disentanglement, and universal monotone-warp `CMD` blowup:

1. **Part I — Exact Interchange-Faithful Causal Abstractions & Coarsest Behavioral Quotient:**
   - Typed deterministic transition systems (`DeterministicSystem`), finite-horizon depth relations
     (`DepthRelation`), complete future equivalence (`FutureEquivalent`), and the canonical
     behavioral quotient (`CrystalState`, `crystalSystem`, `FutureSeparated`).
   - Exact interchange-faithful causal abstractions (`CausalAbstraction`, `SurjectiveCausalAbstraction`),
     bisimulation kernel soundness (`causalKernel_isSoundCongruence`, `causalKernel_le_futureEquivalent`),
     and multi-step intervention path commutation (`CausalAbstraction.path_interchange_commute`,
     `CausalAbstraction.path_observe_faithful`).
   - Terminal universality of the behavioral quotient (`crystal_is_unique_coarsest_causal_abstraction`),
     uniqueness of future-separated high-level causal models up to canonical isomorphism
     (`surjective_futureSeparated_iso_crystal`, `futureSeparated_causalAbstraction_unique_up_to_iso`),
     and the exact factorization dichotomy (`surjection_admits_causal_dynamics_iff_sound_congruence`,
     `crystal_factors_through_iff_kernel_le_future`) with the 3-state separation witness
     `kernel_le_future_strictly_weaker_than_dynamics`.

2. **Part II — Finite-Carrier Moore Horizon Inheritance & Unfaithfulness Disagreement Floors:**
   - Partition-refinement Moore stabilization (`finite_carrier_stabilization_exact`,
     `finite_carrier_moore_bound`, `finite_carrier_moore_bound_of_obs_split`) and finite-abstraction
     horizon collapse even for infinite-state low-level models
     (`finite_abstraction_forces_finite_horizon`, `finite_abstraction_forces_finite_horizon_of_obs_split`).
   - Exact finite-path characterization of behavioral separation (`distinguishing_path_iff_not_depthRelation`),
     Moore-bounded unfaithfulness witnesses (`unfaithful_alignment_finite_witness`,
     `unfaithful_alignment_finite_witness_of_obs_split`), exact `≥ 1/2` interchange-intervention
     disagreement and `L∞`/`L²` readout floors (`unfaithful_interchange_error_ge_half`,
     `unfaithful_scalar_readout_linf_l2_floor`), and the tight `(k + 3)`-state countdown witness
     `unfaithful_delaySystem_tight_witness`.

3. **Part III — Circuit-Localization `(CPR, CMD)` Manifold, Live-Patching Split & Unfaithfulness Bridge:**
   - Universal `(CPR, CMD)` trapezoid manifold: `trapezoid_const_one`,
     `cpr_add_cmd_eq_width_of_le_one`, `cmd_ge_abs_cpr_sub_width`, `not_single_curve_of_gap_gt_cmd`,
     and `trapezoidIntegral_eq_node_weights`.
   - End-to-end bridge from unfaithful causal abstractions to `(CPR, CMD)` gaps
     (`exact_causal_abstraction_cpr_cmd`, `unfaithful_abstraction_cpr_cmd_gap`,
     `unfaithful_colliding_pair_mib_obstruction`, `unfaithful_delaySystem_mib_gap_witness`).
   - Exact zero-residual 3-term live-patching margin decomposition (`constant_complement_identity`,
     `content_eq_restoration_add_mixed`, `three_term_margin_closure`,
     `restoration_independent_of_live_writes`) and read-position-local / `<q>`-only chain invariance
     (`positionwise_chain_invariant`, `attnQOnly_isReadPosLocal`, `readPosLocal_chain_invariant`).

4. **Part IV — DAG Kirchhoff Cut Conservation, Bottleneck Path Closure & Grassmann Disentanglement:**
   - Exact topological cut conservation and Kirchhoff telescoping (`dag_cut_step_eq_kirchhoff`,
     `dag_kirchhoff_telescoping`, `dag_cut_invariant_of_kirchhoff_zero`, `dag_path_length_multiplicity`).
   - Exact bottleneck path closure interior operator (`bottleneckClosure_le`,
     `bottleneckClosure_superlevel_eq_prune`, `bottleneckClosure_zero_orphans`,
     `bottleneckClosure_idempotent`).
   - First-order Grassmann subspace interchange & multi-variable disentanglement
     (`trace_projector_symmOuterGrad`, `grassmann_first_order_ascent_eq_frobSq`,
     `grassmann_ascent_eq_zero_iff_commutes`, `positive_spectrum_projector_optimal`,
     `strict_suboptimality_of_negative_leakage`, `coupled_complement_ascent_eq_diff_frobSq`,
     `first_token_blindness_separation_witness`).

5. **Part V — Cancellation Identities, Universal `StrictMono` Static-Warp `CMD` Blowup & Greedy Rescue:**
   - Exact cancellation-fraction identities (`absSum_sub_abs_sum_eq_two_min`,
     `cancelFraction_eq_one_sub_flipRadius`, `kappa_eq_inv_one_sub_cancelFraction`,
     `negMass_div_margin_eq_cancelFraction_div`, `classShare_eq_one_add_cancelFraction_div`).
   - Universal `StrictMono` zero-fixing static attribution warp separation and `CMD` blowup
     (`strictMono_warp_strictly_separates_pos_neg`, `strictMono_warp_transition_faithfulness_eq`,
     `strictMono_warp_transition_cmd_lower_bound`, `id_transition_cmd_lower_bound`,
     `softCapNeg_transition_cmd_lower_bound`, `strictMono_warp_cmd_exceeds_threshold`,
     `cmd_floor_tendsto_atTop`).
   - Sequential greedy margin-tracking rescue with cancellation-independent `CMD ≤ B · W` ceiling
     (`margin_tracking_step_bound`, `margin_tracking_trace_envelope`, `greedyMarginTrace_cmd_le`).

## Prior Art & Attribution
- **Provenance Badge:** `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Prior Art:**
  - Atticus Geiger, Hanson Lu, Thomas F. Icard, and Christopher Potts (NeurIPS 2021), *"Causal
    Abstractions of Neural Networks"* — interchange-intervention alignment between low-level neural
    representations and high-level causal models.
  - Atticus Geiger, Duligur Ibeling, Amir Zur, Maheep Chaudhary, Sonakshi Chauhan, Jing Huang,
    Aryaman Arora, Zhengxuan Wu, Noah Goodman, Christopher Potts, and Thomas Icard (JMLR 2025, 26),
    *"Causal Abstraction: A Theoretical Foundation for Mechanistic Interpretability"* — unified
    causal abstraction framework for circuit analysis, patching, and DAS.
  - Aaron Mueller, Atticus Geiger, Sarah Wiegreffe, Dana Arad, Iván Arcuschin, Adam Belfki,
    Yik Siu Chan, Jaden Fiotto-Kaufman, Tal Haklay, Michael Hanna, Jing Huang, Rohan Gupta,
    Yaniv Nikankin, Hadas Orgad, Nikhil Prakash, Anja Reusch, Aruna Sankaranarayanan, Shun Shao,
    Alessandro Stolfo, Martin Tutek, Amir Zur, David Bau, and Yonatan Belinkov (ICML 2025),
    *"MIB: A Mechanistic Interpretability Benchmark"* — standardized circuit-localization metrics
    (CPR, CMD) and causal-variable tracks.
  - Edward F. Moore (1956), *"Gedanken-experiments on sequential machines"*, *Automata Studies*,
    pp. 129–153 — finite-state distinguishability bound `N - 1` (and `N - 2` with split
    observations).

## Scope & Non-Claims
- The causal-abstraction equivalence theorems apply to *exact* (zero-error) deterministic
  interchange-faithful abstractions over declared intervention sets; approximate / graded
  stochastic interchange accuracy (e.g., `IIA < 1`) requires separate quantitative perturbation
  bounds.
- The circuit-localization algebraic laws (`CPR`/`CMD` manifold, Kirchhoff cut telescoping,
  bottleneck path closure, 3-term live-patching split, and `StrictMono` warp `CMD` blowup) hold
  identically for any finite scored DAG and grid quadrature without assuming specific neural
  weights.
- First-order Grassmann subspace disentanglement characterizes linearized interchange objectives
  `tr(P S)` for symmetric operators `S`; nonlinear downstream activation curvature is outside the
  first-order trace objective.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.CausalAbstractionQuotientAndCircuitFaithfulness

open scoped BigOperators Matrix
open Finset

/-! ## Part I — Deterministic Systems, Behavioral Quotients & Exact Causal Abstractions -/

section DeterministicSystemsCore

universe uDoctrine uObservation uState uState' uState''

/-- Typed totalized outcome doctrine separating live transitions, nonlive dispositions, and
structural exclusions. -/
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

/-- Declared roster of admitted intervention generators. -/
structure GeneratorRoster (D : OutcomeDoctrine.{uDoctrine}) where
  Admitted : {c : D.Color} → D.Generator c → Prop

abbrev GeneratorRoster.Generator {D : OutcomeDoctrine.{uDoctrine}} (G : GeneratorRoster D)
    (c : D.Color) :=
  {a : D.Generator c // G.Admitted a}

/-- Distinguished observation names and value types per color. -/
structure ObservationDoctrine (D : OutcomeDoctrine.{uDoctrine}) where
  Name : D.Color → Type uObservation
  Value : {c : D.Color} → Name c → Type uObservation

/-- Deterministic state-transition system over an outcome doctrine, generator roster, and
observation doctrine. -/
structure DeterministicSystem (D : OutcomeDoctrine.{uDoctrine}) (G : GeneratorRoster D)
    (O : ObservationDoctrine D) where
  State : D.Color → Type uState
  observe : {c : D.Color} → (i : O.Name c) → State c → O.Value i
  evaluate : {c : D.Color} → (a : G.Generator c) → State c → D.Outcome State a.1

/-- One literal admitted live edge leaving `source`. -/
structure LiveEdge {D : OutcomeDoctrine.{uDoctrine}} (G : GeneratorRoster D) (source : D.Color) where
  generator : G.Generator source
  tag : D.LiveTag generator.1

def LiveEdge.target {D : OutcomeDoctrine.{uDoctrine}} {G : GeneratorRoster D} {source : D.Color}
    (edge : LiveEdge G source) : D.Color :=
  D.target edge.generator.1 edge.tag

/-- Free typed syntax of finite live intervention paths. -/
inductive Path {D : OutcomeDoctrine.{uDoctrine}} (G : GeneratorRoster D) :
    D.Color → D.Color → Type uDoctrine where
  | nil (c : D.Color) : Path G c c
  | cons {c d : D.Color} (edge : LiveEdge G c) (tail : Path G edge.target d) : Path G c d

def Path.length {D : OutcomeDoctrine.{uDoctrine}} {G : GeneratorRoster D} :
    {c d : D.Color} → Path G c d → ℕ
  | _, _, .nil _ => 0
  | _, _, .cons _ tail => tail.length + 1

@[simp] theorem Path.length_nil {D : OutcomeDoctrine.{uDoctrine}} {G : GeneratorRoster D}
    (c : D.Color) : (Path.nil (G := G) c).length = 0 := rfl

@[simp] theorem Path.length_cons {D : OutcomeDoctrine.{uDoctrine}} {G : GeneratorRoster D}
    {c d : D.Color} (edge : LiveEdge G c) (tail : Path G edge.target d) :
    (Path.cons edge tail).length = tail.length + 1 := rfl

/-- Realized live trajectory executing path `p` from starting state `x` in `X`. -/
inductive LiveThread {D : OutcomeDoctrine.{uDoctrine}} {G : GeneratorRoster D}
    {O : ObservationDoctrine.{uDoctrine, uObservation} D}
    (X : DeterministicSystem.{uDoctrine, uState, uObservation} D G O) :
    {c d : D.Color} → Path G c d → X.State c → Type (max uDoctrine uState) where
  | nil {c : D.Color} (x : X.State c) : LiveThread X (.nil c) x
  | cons {c d : D.Color} (edge : LiveEdge G c) (tail : Path G edge.target d)
      {x : X.State c} (label : D.LiveLabel edge.generator.1 edge.tag)
      (next : X.State edge.target)
      (realizes : X.evaluate edge.generator x = .live edge.tag label next)
      (rest : LiveThread X tail next) :
      LiveThread X (.cons edge tail) x

def LiveThread.finish {D : OutcomeDoctrine.{uDoctrine}} {G : GeneratorRoster D}
    {O : ObservationDoctrine.{uDoctrine, uObservation} D}
    {X : DeterministicSystem.{uDoctrine, uState, uObservation} D G O} :
    {c d : D.Color} → {p : Path G c d} → {x : X.State c} → LiveThread X p x → X.State d
  | _, _, _, _, .nil x => x
  | _, _, _, _, .cons _ _ _ _ _ rest => rest.finish

end DeterministicSystemsCore

section BehavioralQuotientCore

universe uSemantic uState uState' uState''

variable {D : OutcomeDoctrine.{uSemantic}} {G : GeneratorRoster D}
  {O : ObservationDoctrine.{uSemantic, uSemantic} D}

abbrev RelationFamily (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O) :=
  (c : D.Color) → X.State c → X.State c → Prop

/-- Agreement on all present observations. -/
def PresentEquivalent (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    (c : D.Color) (x y : X.State c) : Prop :=
  ∀ i : O.Name c, X.observe i x = X.observe i y

/-- One refinement step comparing present observations and immediate outcome lifting. -/
def FutureStep (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    (R : RelationFamily X) : RelationFamily X :=
  fun c x y =>
    PresentEquivalent X c x y ∧
      ∀ a : G.Generator c, OutcomeDoctrine.Outcome.Rel R (X.evaluate a x) (X.evaluate a y)

/-- Finite-depth behavioral equivalence tower. -/
def DepthRelation (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O) :
    ℕ → RelationFamily X
  | 0 => PresentEquivalent X
  | n + 1 => FutureStep X (DepthRelation X n)

/-- Complete finite-horizon behavioral equivalence (`∀ n, DepthRelation X n`). -/
def FutureEquivalent (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O) :
    RelationFamily X :=
  fun c x y => ∀ n, DepthRelation X n c x y

/-- A relation family is a sound future congruence (bisimulation) if related states share present
observations and step to related outcomes under every admitted generator. -/
structure IsSoundFutureCongruence (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    (R : RelationFamily X) : Prop where
  observes : ∀ {c : D.Color} {x y : X.State c}, R c x y → PresentEquivalent X c x y
  stable : ∀ {c : D.Color} (a : G.Generator c) {x y : X.State c},
    R c x y → OutcomeDoctrine.Outcome.Rel R (X.evaluate a x) (X.evaluate a y)

theorem futureStep_mono {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {R S : RelationFamily X} (h : ∀ c x y, R c x y → S c x y) :
    ∀ c x y, FutureStep X R c x y → FutureStep X S c x y :=
  fun _ _ _ hxy => ⟨hxy.1, fun a => OutcomeDoctrine.Outcome.Rel.mono h (hxy.2 a)⟩

theorem depthRelation_succ_implies {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O} :
    ∀ (n : ℕ) {c : D.Color} {x y : X.State c},
      DepthRelation X (n + 1) c x y → DepthRelation X n c x y
  | 0, _, _, _, h => h.1
  | n + 1, _, _, _, h =>
    futureStep_mono (fun _ _ _ h' => depthRelation_succ_implies n h') _ _ _ h

theorem depthRelation_le_of_le (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    {m n : ℕ} (hmn : m ≤ n) {c : D.Color} {x y : X.State c} (h : DepthRelation X n c x y) :
    DepthRelation X m c x y := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hmn
  clear hmn
  induction d with
  | zero => simpa using h
  | succ d ih => exact ih (depthRelation_succ_implies (m + d) h)

theorem depthRelation_refl {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O} :
    ∀ (n : ℕ) (c : D.Color) (x : X.State c), DepthRelation X n c x x
  | 0, _, _ => fun _ => rfl
  | n + 1, c, x => ⟨fun _ => rfl, fun a => by
      cases X.evaluate a x with
      | live tag label next => exact .live tag label (depthRelation_refl n _ next)
      | nonlive tag payload => exact .nonlive tag payload
      | excluded w => exact .excluded w w⟩

theorem depthRelation_symm {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O} :
    ∀ (n : ℕ) {c : D.Color} {x y : X.State c},
      DepthRelation X n c x y → DepthRelation X n c y x
  | 0, _, _, _, h => fun i => (h i).symm
  | n + 1, _, x, y, h => ⟨fun i => (h.1 i).symm, fun a => by
      have ha := h.2 a
      generalize X.evaluate a x = ox at ha ⊢
      generalize X.evaluate a y = oy at ha ⊢
      cases ha with
      | live tag label hrel => exact .live tag label (depthRelation_symm n hrel)
      | nonlive tag payload => exact .nonlive tag payload
      | excluded w1 w2 => exact .excluded w2 w1⟩

theorem depthRelation_trans {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O} :
    ∀ (n : ℕ) {c : D.Color} {x y z : X.State c},
      DepthRelation X n c x y → DepthRelation X n c y z → DepthRelation X n c x z
  | 0, _, _, _, _, hxy, hyz => fun i => (hxy i).trans (hyz i)
  | n + 1, _, x, y, z, hxy, hyz =>
    ⟨fun i => (hxy.1 i).trans (hyz.1 i), fun a => by
      have h1 := hxy.2 a; have h2 := hyz.2 a
      generalize X.evaluate a x = ox at h1 ⊢
      generalize X.evaluate a y = oy at h1 h2
      generalize X.evaluate a z = oz at h2 ⊢
      cases h1 with
      | live tag label h12 =>
        cases h2 with
        | live _ _ h23 => exact .live tag label (depthRelation_trans n h12 h23)
      | nonlive tag payload =>
        cases h2 with
        | nonlive _ _ => exact .nonlive tag payload
      | excluded w1 _ =>
        cases h2 with
        | excluded _ w3 => exact .excluded w1 w3⟩

theorem futureEquivalent_refl {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    (c : D.Color) (x : X.State c) : FutureEquivalent X c x x :=
  fun n => depthRelation_refl n c x

theorem futureEquivalent_symm {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {c : D.Color} {x y : X.State c} (h : FutureEquivalent X c x y) :
    FutureEquivalent X c y x :=
  fun n => depthRelation_symm n (h n)

theorem futureEquivalent_trans {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {c : D.Color} {x y z : X.State c}
    (h1 : FutureEquivalent X c x y) (h2 : FutureEquivalent X c y z) :
    FutureEquivalent X c x z :=
  fun n => depthRelation_trans n (h1 n) (h2 n)

theorem soundCongruence_le_depthRelation {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {R : RelationFamily X} (hR : IsSoundFutureCongruence X R) :
    ∀ (n : ℕ) (c : D.Color) (x y : X.State c), R c x y → DepthRelation X n c x y
  | 0, _, _, _, h => hR.observes h
  | n + 1, _, _, _, h =>
    ⟨hR.observes h, fun a =>
      OutcomeDoctrine.Outcome.Rel.mono (fun d u v huv => soundCongruence_le_depthRelation hR n d u v huv)
        (hR.stable a h)⟩

theorem soundCongruence_le_futureEquivalent {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {R : RelationFamily X} (hR : IsSoundFutureCongruence X R) :
    ∀ (c : D.Color) (x y : X.State c), R c x y → FutureEquivalent X c x y :=
  fun c x y h n => soundCongruence_le_depthRelation hR n c x y h

theorem futureEquivalent_sound {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O} :
    IsSoundFutureCongruence X (FutureEquivalent X) where
  observes := fun h => h 0
  stable := fun {_} a {x y} h => by
    have h1 := (h 1).2 a
    generalize hx : X.evaluate a x = ox at h1 ⊢
    generalize hy : X.evaluate a y = oy at h1 ⊢
    cases h1 with
    | @live tag label nx ny _ =>
      refine .live tag label fun n => ?_
      have hn := (h (n + 1)).2 a
      rw [hx, hy] at hn
      cases hn with
      | live _ _ hrel => exact hrel
    | nonlive tag payload => exact .nonlive tag payload
    | excluded w1 w2 => exact .excluded w1 w2

/-- Setoid of complete-future behavioral equivalence. -/
def futureSetoid (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    (c : D.Color) : Setoid (X.State c) where
  r := FutureEquivalent X c
  iseqv := ⟨futureEquivalent_refl c, futureEquivalent_symm, futureEquivalent_trans⟩

/-- Behavioral quotient state space `X_c / FutureEquivalent`. -/
def CrystalState (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    (c : D.Color) : Type uState :=
  Quotient (futureSetoid X c)

/-- Canonical behavioral quotient projection. -/
def crystalQuotient (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    (c : D.Color) : X.State c → CrystalState X c :=
  Quotient.mk (futureSetoid X c)

theorem crystalQuotient_surjective (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    (c : D.Color) : Function.Surjective (crystalQuotient X c) :=
  fun q => Quotient.inductionOn q fun x => ⟨x, rfl⟩

theorem crystalQuotient_eq_iff (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    (c : D.Color) (x y : X.State c) :
    crystalQuotient X c x = crystalQuotient X c y ↔ FutureEquivalent X c x y :=
  ⟨Quotient.exact, fun h => Quotient.sound (s := futureSetoid X c) h⟩

def crystalObserve (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    {c : D.Color} (i : O.Name c) : CrystalState X c → O.Value i :=
  Quotient.lift (X.observe i) (fun _ _ hxy => hxy 0 i)

def crystalEvaluate (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    {c : D.Color} (a : G.Generator c) : CrystalState X c → D.Outcome (CrystalState X) a.1 :=
  Quotient.lift (fun x => OutcomeDoctrine.Outcome.map (crystalQuotient X) (X.evaluate a x))
    (fun _ _ hxy =>
      (OutcomeDoctrine.Outcome.rel_kernel_iff_map_eq (crystalQuotient X) _ _).mp
        (OutcomeDoctrine.Outcome.Rel.mono (fun _ _ _ huv => Quotient.sound huv)
          (futureEquivalent_sound.stable a hxy)))

/-- The minimal behavioral quotient deterministic system. -/
def crystalSystem (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O) :
    DeterministicSystem.{uSemantic, uState, uSemantic} D G O where
  State := CrystalState X
  observe := crystalObserve X
  evaluate := crystalEvaluate X

/-- A system is future-separated (minimal) when distinct states have distinct complete futures. -/
def FutureSeparated (Y : DeterministicSystem.{uSemantic, uState, uSemantic} D G O) : Prop :=
  ∀ c (y y' : Y.State c), FutureEquivalent Y c y y' → y = y'

/-! ### Exact Interchange-Faithful Causal Abstractions -/

/-- **Exact Interchange-Faithful Causal Abstraction (`Geiger et al. 2021, 2025`):**
An alignment `align : (c : D.Color) → X.State c → Y.State c` from low-level system `X` to
high-level causal model `Y` preserving all observations and commuting strictly with every admitted
intervention generator. -/
structure CausalAbstraction
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    (Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O) where
  align : (c : D.Color) → X.State c → Y.State c
  obs_faithful : ∀ {c : D.Color} (i : O.Name c) (x : X.State c), Y.observe i (align c x) = X.observe i x
  interchange_commute :
    ∀ {c : D.Color} (a : G.Generator c) (x : X.State c),
      OutcomeDoctrine.Outcome.map align (X.evaluate a x) = Y.evaluate a (align c x)

theorem CausalAbstraction.ext
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    {τ₁ τ₂ : CausalAbstraction X Y} (h : ∀ c x, τ₁.align c x = τ₂.align c x) :
    τ₁ = τ₂ := by
  cases τ₁; cases τ₂
  have ha : _ = _ := funext fun c => funext (h c)
  cases ha; rfl

def CausalAbstraction.id (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O) :
    CausalAbstraction X X where
  align := fun _ x => x
  obs_faithful := fun _ _ => rfl
  interchange_commute := fun _ _ => OutcomeDoctrine.Outcome.map_id _

def CausalAbstraction.comp
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    {Z : DeterministicSystem.{uSemantic, uState'', uSemantic} D G O}
    (σ : CausalAbstraction Y Z) (τ : CausalAbstraction X Y) :
    CausalAbstraction X Z where
  align := fun c x => σ.align c (τ.align c x)
  obs_faithful := fun i x => by rw [σ.obs_faithful, τ.obs_faithful]
  interchange_commute := fun a x => by
    rw [OutcomeDoctrine.Outcome.map_comp, τ.interchange_commute, σ.interchange_commute]

def CausalKernel
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (τ : CausalAbstraction X Y) : RelationFamily X :=
  fun c x y => τ.align c x = τ.align c y

/-- **Bisimulation Kernel Theorem:** the kernel of any exact causal abstraction is a sound future
congruence on `X`. -/
theorem causalKernel_isSoundCongruence
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (τ : CausalAbstraction X Y) :
    IsSoundFutureCongruence X (CausalKernel τ) where
  observes := fun h i => by rw [← τ.obs_faithful i, ← τ.obs_faithful i, h]
  stable := fun {_} a {_ _} h => by
    apply (OutcomeDoctrine.Outcome.rel_kernel_iff_map_eq τ.align _ _).mpr
    rw [τ.interchange_commute, τ.interchange_commute, h]

/-- **Exact Faithfulness Implies Future-Equivalence Containment (`ker τ ⊆ FutureEquivalent X`).** -/
theorem causalKernel_le_futureEquivalent
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (τ : CausalAbstraction X Y) :
    ∀ c (x y : X.State c), τ.align c x = τ.align c y → FutureEquivalent X c x y :=
  soundCongruence_le_futureEquivalent (causalKernel_isSoundCongruence τ)

/-- Exact causal abstractions preserve and reflect every finite-depth behavioral relation. -/
theorem causalAbstraction_depthRelation_iff
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (τ : CausalAbstraction X Y) :
    ∀ (n : ℕ) (c : D.Color) (x y : X.State c),
      DepthRelation Y n c (τ.align c x) (τ.align c y) ↔ DepthRelation X n c x y
  | 0, c, x, y => by
    unfold DepthRelation PresentEquivalent
    simp_rw [τ.obs_faithful]
  | n + 1, c, x, y => by
    constructor
    · rintro ⟨hobs, hstep⟩
      refine ⟨fun i => by simpa [τ.obs_faithful] using hobs i, fun a => ?_⟩
      have ha := hstep a
      rw [← τ.interchange_commute a x, ← τ.interchange_commute a y] at ha
      generalize X.evaluate a x = ox at ha ⊢
      generalize X.evaluate a y = oy at ha ⊢
      cases ox <;> cases oy <;>
        simp only [OutcomeDoctrine.Outcome.map_live, OutcomeDoctrine.Outcome.map_nonlive,
          OutcomeDoctrine.Outcome.map_excluded] at ha
      · cases ha with
        | live _ _ hrel =>
          exact .live _ _ ((causalAbstraction_depthRelation_iff τ n _ _ _).mp hrel)
      · cases ha
      · cases ha
      · cases ha
      · cases ha with
        | nonlive _ _ => exact .nonlive _ _
      · cases ha
      · cases ha
      · cases ha
      · exact .excluded _ _
    · rintro ⟨hobs, hstep⟩
      refine ⟨fun i => by simpa [τ.obs_faithful] using hobs i, fun a => ?_⟩
      rw [← τ.interchange_commute a x, ← τ.interchange_commute a y]
      have ha := hstep a
      generalize X.evaluate a x = ox at ha ⊢
      generalize X.evaluate a y = oy at ha ⊢
      cases ha with
      | live tag label hrel =>
        exact .live tag label ((causalAbstraction_depthRelation_iff τ n _ _ _).mpr hrel)
      | nonlive tag payload => exact .nonlive tag payload
      | excluded w1 w2 => exact .excluded w1 w2

/-- Exact causal abstractions preserve and reflect complete future equivalence. -/
theorem causalAbstraction_futureEquivalent_iff
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (τ : CausalAbstraction X Y) (c : D.Color) (x y : X.State c) :
    FutureEquivalent Y c (τ.align c x) (τ.align c y) ↔ FutureEquivalent X c x y :=
  ⟨fun h n => (causalAbstraction_depthRelation_iff τ n c x y).mp (h n),
   fun h n => (causalAbstraction_depthRelation_iff τ n c x y).mpr (h n)⟩

/-- Transport any multi-step realized live intervention path through an exact causal abstraction. -/
def CausalAbstraction.mapLiveThread
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (τ : CausalAbstraction X Y) :
    ∀ {c d : D.Color} {p : Path G c d} {x : X.State c},
      LiveThread X p x → LiveThread Y p (τ.align c x)
  | _, _, .nil _, _, .nil _ => .nil _
  | _, _, .cons edge tailPath, _, .cons _ _ label next realizes tail =>
    .cons edge tailPath label (τ.align edge.target next)
      (by rw [← τ.interchange_commute edge.generator, realizes]; rfl)
      (τ.mapLiveThread tail)

/-- **Multi-Step Path Interchange Commutation.** -/
@[simp] theorem CausalAbstraction.path_interchange_commute
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (τ : CausalAbstraction X Y)
    {c d : D.Color} {p : Path G c d} {x : X.State c} (th : LiveThread X p x) :
    (τ.mapLiveThread th).finish = τ.align d th.finish := by
  induction th with
  | nil _ => rfl
  | cons _ _ _ _ _ _ ih => exact ih

theorem CausalAbstraction.path_observe_faithful
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (τ : CausalAbstraction X Y)
    {c d : D.Color} {p : Path G c d} {x : X.State c}
    (th : LiveThread X p x) (i : O.Name d) :
    Y.observe i (τ.mapLiveThread th).finish = X.observe i th.finish := by
  rw [τ.path_interchange_commute th, τ.obs_faithful]

/-- A surjective exact interchange-faithful causal abstraction `τ : X ↠ Y`. -/
structure SurjectiveCausalAbstraction
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    (Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O)
    extends CausalAbstraction X Y where
  surjective : ∀ c : D.Color, Function.Surjective (align c)

/-- Isomorphism of causal models in the causal-abstraction interface. -/
structure CausalAbstractionIso
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    (Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O) where
  toAbs : CausalAbstraction X Y
  invAbs : CausalAbstraction Y X
  left_inv : invAbs.comp toAbs = CausalAbstraction.id X
  right_inv : toAbs.comp invAbs = CausalAbstraction.id Y

def CausalAbstractionIso.symm
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (e : CausalAbstractionIso X Y) : CausalAbstractionIso Y X :=
  ⟨e.invAbs, e.toAbs, e.right_inv, e.left_inv⟩

def CausalAbstractionIso.trans
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    {Z : DeterministicSystem.{uSemantic, uState'', uSemantic} D G O}
    (e₁ : CausalAbstractionIso X Y) (e₂ : CausalAbstractionIso Y Z) :
    CausalAbstractionIso X Z where
  toAbs := e₂.toAbs.comp e₁.toAbs
  invAbs := e₁.invAbs.comp e₂.invAbs
  left_inv := CausalAbstraction.ext fun c x =>
    (congrArg (e₁.invAbs.align c)
      (congrArg (fun k : CausalAbstraction Y Y => k.align c (e₁.toAbs.align c x)) e₂.left_inv)).trans
      (congrArg (fun k : CausalAbstraction X X => k.align c x) e₁.left_inv)
  right_inv := CausalAbstraction.ext fun c z =>
    (congrArg (e₂.toAbs.align c)
      (congrArg (fun k : CausalAbstraction Y Y => k.align c (e₂.invAbs.align c z)) e₁.right_inv)).trans
      (congrArg (fun k : CausalAbstraction Z Z => k.align c z) e₂.right_inv)

/-- Canonical behavioral quotient projection as a surjective causal abstraction. -/
def crystalCausalAbstraction (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O) :
    SurjectiveCausalAbstraction X (crystalSystem X) where
  align := crystalQuotient X
  obs_faithful _ _ := rfl
  interchange_commute _ _ := rfl
  surjective := crystalQuotient_surjective X

/-- The behavioral quotient `crystalSystem X` is itself future-separated. -/
theorem crystalSystem_futureSeparated (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O) :
    FutureSeparated (crystalSystem X) := fun c q q' hqq' =>
  Quotient.inductionOn q (fun x => Quotient.inductionOn q' (fun y h =>
    Quotient.sound ((causalAbstraction_futureEquivalent_iff
      (crystalCausalAbstraction X).toCausalAbstraction c x y).mp h))) hqq'

/-- Direct factorization of any causal abstraction into a future-separated target through
`crystalSystem X`. -/
def reflectionFactor
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (τ : CausalAbstraction X Y) (hY : FutureSeparated Y) :
    CausalAbstraction (crystalSystem X) Y where
  align c := Quotient.lift (τ.align c) fun x y hxy =>
    hY c _ _ ((causalAbstraction_futureEquivalent_iff τ c x y).mpr hxy)
  obs_faithful i q := Quotient.inductionOn q fun x => τ.obs_faithful i x
  interchange_commute a q := Quotient.inductionOn q fun x => by
    change OutcomeDoctrine.Outcome.map
        (fun d q => Quotient.lift (τ.align d) _ q)
        (OutcomeDoctrine.Outcome.map (crystalQuotient X) (X.evaluate a x)) =
      Y.evaluate a (τ.align _ x)
    rw [← OutcomeDoctrine.Outcome.map_comp]
    exact τ.interchange_commute a x

/-- Canonical terminal coarsening map `Y → crystalSystem X` from any surjective exact causal
abstraction `τ : X ↠ Y`. -/
noncomputable def SurjectiveCausalAbstraction.toCrystal
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (τ : SurjectiveCausalAbstraction X Y) : CausalAbstraction Y (crystalSystem X) where
  align c y := crystalQuotient X c (Classical.choose (τ.surjective c y))
  obs_faithful {c} i y := by
    change X.observe i (Classical.choose (τ.surjective c y)) = Y.observe i y
    rw [← τ.obs_faithful, Classical.choose_spec (τ.surjective c y)]
  interchange_commute {c} a y := by
    let x := Classical.choose (τ.surjective c y)
    have hxy : τ.align c x = y := Classical.choose_spec (τ.surjective c y)
    change OutcomeDoctrine.Outcome.map
        (fun d v => crystalQuotient X d (Classical.choose (τ.surjective d v))) (Y.evaluate a y) =
      OutcomeDoctrine.Outcome.map (crystalQuotient X) (X.evaluate a x)
    rw [← hxy, ← τ.interchange_commute a x, ← OutcomeDoctrine.Outcome.map_comp]
    cases X.evaluate a x with
    | live tag label next =>
      simp only [OutcomeDoctrine.Outcome.map_live]
      exact congrArg (OutcomeDoctrine.Outcome.live tag label) <|
        Quotient.sound (causalKernel_le_futureEquivalent τ.toCausalAbstraction _ _ next
          (Classical.choose_spec (τ.surjective _ (τ.align _ next))))
    | nonlive _ _ => rfl
    | excluded _ => rfl

@[simp] theorem SurjectiveCausalAbstraction.toCrystal_align
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (τ : SurjectiveCausalAbstraction X Y) (c : D.Color) (x : X.State c) :
    τ.toCrystal.align c (τ.align c x) = crystalQuotient X c x :=
  Quotient.sound (causalKernel_le_futureEquivalent τ.toCausalAbstraction c _ x
    (Classical.choose_spec (τ.surjective c (τ.align c x))))

theorem SurjectiveCausalAbstraction.toCrystal_surjective
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (τ : SurjectiveCausalAbstraction X Y) (c : D.Color) :
    Function.Surjective (τ.toCrystal.align c) :=
  fun q => Quotient.inductionOn q fun x => ⟨τ.align c x, τ.toCrystal_align c x⟩

/-- **`CrystalState X` Is the Unique Coarsest Faithful Causal Abstraction:**
For every surjective exact causal abstraction `τ : X ↠ Y`, there exists a unique exact causal
abstraction `h : Y → crystalSystem X` with `h ∘ τ = crystalQuotient X`, and `h` is surjective. -/
theorem crystal_is_unique_coarsest_causal_abstraction
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (τ : SurjectiveCausalAbstraction X Y) :
    ∃ h : CausalAbstraction Y (crystalSystem X),
      (∀ c, Function.Surjective (h.align c)) ∧
      h.comp τ.toCausalAbstraction = (crystalCausalAbstraction X).toCausalAbstraction ∧
      ∀ h' : CausalAbstraction Y (crystalSystem X),
        h'.comp τ.toCausalAbstraction = (crystalCausalAbstraction X).toCausalAbstraction →
          h' = h :=
  ⟨τ.toCrystal, τ.toCrystal_surjective,
   CausalAbstraction.ext fun c x => τ.toCrystal_align c x,
   fun h' hh' => CausalAbstraction.ext fun c y => by
     rcases τ.surjective c y with ⟨x, rfl⟩
     exact (congrArg (fun k : CausalAbstraction X (crystalSystem X) => k.align c x) hh').trans
       (τ.toCrystal_align c x).symm⟩

/-- Canonical isomorphism between any surjective future-separated causal abstraction `Y` and
`crystalSystem X`. -/
noncomputable def surjective_futureSeparated_iso_crystal
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (τ : SurjectiveCausalAbstraction X Y) (hY : FutureSeparated Y) :
    CausalAbstractionIso Y (crystalSystem X) where
  toAbs := τ.toCrystal
  invAbs := reflectionFactor τ.toCausalAbstraction hY
  left_inv := CausalAbstraction.ext fun c y => by
    rcases τ.surjective c y with ⟨x, rfl⟩
    change (reflectionFactor τ.toCausalAbstraction hY).align c (τ.toCrystal.align c (τ.align c x)) =
      τ.align c x
    rw [τ.toCrystal_align c x]; rfl
  right_inv := CausalAbstraction.ext fun c q => Quotient.inductionOn q fun x =>
    τ.toCrystal_align c x

/-- Any two surjective exact causal abstractions onto future-separated high-level models are
canonically isomorphic over `X`. -/
noncomputable def futureSeparated_causalAbstraction_unique_up_to_iso
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y₁ : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    {Y₂ : DeterministicSystem.{uSemantic, uState'', uSemantic} D G O}
    (τ₁ : SurjectiveCausalAbstraction X Y₁) (hY₁ : FutureSeparated Y₁)
    (τ₂ : SurjectiveCausalAbstraction X Y₂) (hY₂ : FutureSeparated Y₂) :
    CausalAbstractionIso Y₁ Y₂ :=
  (surjective_futureSeparated_iso_crystal τ₁ hY₁).trans
    (surjective_futureSeparated_iso_crystal τ₂ hY₂).symm

/-- **Exact Causal-Dynamics Existence Criterion (`iff`):**
A surjective state map `τ : X.State ↠ S` admits exact interchange-faithful causal dynamics
`(obs, eval)` on `S` iff its kernel is a sound future congruence. -/
theorem surjection_admits_causal_dynamics_iff_sound_congruence
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    (S : D.Color → Type uState') (τ : (c : D.Color) → X.State c → S c)
    (hsurj : ∀ c, Function.Surjective (τ c)) :
    (∃ (obs : {c : D.Color} → (i : O.Name c) → S c → O.Value i)
       (eval : {c : D.Color} → (a : G.Generator c) → S c → D.Outcome S a.1),
       (∀ {c} (i : O.Name c) (x : X.State c), obs i (τ c x) = X.observe i x) ∧
       (∀ {c} (a : G.Generator c) (x : X.State c),
         OutcomeDoctrine.Outcome.map τ (X.evaluate a x) = eval a (τ c x))) ↔
    IsSoundFutureCongruence X (fun c x y => τ c x = τ c y) := by
  constructor
  · rintro ⟨obs, eval, hobs, heval⟩
    exact causalKernel_isSoundCongruence
      (Y := { State := S, observe := obs, evaluate := eval })
      { align := τ, obs_faithful := hobs, interchange_commute := heval }
  · intro hcong
    let sec : (c : D.Color) → S c → X.State c := fun c s => Classical.choose (hsurj c s)
    have hsec : ∀ c s, τ c (sec c s) = s := fun c s => Classical.choose_spec (hsurj c s)
    exact ⟨fun i s => X.observe i (sec _ s),
      fun a s => OutcomeDoctrine.Outcome.map τ (X.evaluate a (sec _ s)),
      fun i x => hcong.observes (hsec _ (τ _ x)) i,
      fun a x => ((OutcomeDoctrine.Outcome.rel_kernel_iff_map_eq τ _ _).mp
        (hcong.stable a (hsec _ (τ _ x)))).symm⟩

/-- **Exact Quotient Factorization Criterion:** `crystalQuotient X` factors through a surjection
`τ : X.State ↠ S` iff `ker τ ⊆ FutureEquivalent X`. -/
theorem crystal_factors_through_iff_kernel_le_future
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    (S : D.Color → Type uState') (τ : (c : D.Color) → X.State c → S c)
    (hsurj : ∀ c, Function.Surjective (τ c)) :
    (∃ h : (c : D.Color) → S c → CrystalState X c,
      ∀ c x, h c (τ c x) = crystalQuotient X c x) ↔
    (∀ c (x y : X.State c), τ c x = τ c y → FutureEquivalent X c x y) :=
  ⟨fun ⟨h, hh⟩ c x y hxy => (crystalQuotient_eq_iff X c x y).mp (by rw [← hh c x, ← hh c y, hxy]),
   fun hker => ⟨fun c s => crystalQuotient X c (Classical.choose (hsurj c s)),
     fun c x => Quotient.sound (hker c _ x (Classical.choose_spec (hsurj c (τ c x))))⟩⟩

end BehavioralQuotientCore

/-! ## Part II — Finite-Carrier Moore Horizon Inheritance & Unfaithfulness Witness Floors -/

section MooreHorizonAndUnfaithfulness

universe uSemantic uState uState'

variable {D : OutcomeDoctrine.{uSemantic}} {G : GeneratorRoster D}
  {O : ObservationDoctrine.{uSemantic, uSemantic} D}

theorem depthRelation_stabilizes_of_step
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O) (n : ℕ)
    (hstep : ∀ c (x y : X.State c), DepthRelation X n c x y → DepthRelation X (n + 1) c x y) :
    ∀ m, n ≤ m → ∀ c (x y : X.State c), DepthRelation X m c x y ↔ DepthRelation X n c x y := by
  intro m hnm
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hnm
  clear hnm
  induction d with
  | zero => intro c x y; simp
  | succ d ih =>
    intro c x y
    exact ⟨fun h => depthRelation_le_of_le X (Nat.le_add_right n (d + 1)) h,
      fun hn => futureStep_mono (fun d' u v huv => (ih d' u v).mpr huv) c x y (hstep c x y hn)⟩

theorem futureEquivalent_iff_depthRelation_of_step
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O) (n : ℕ)
    (hstep : ∀ c (x y : X.State c), DepthRelation X n c x y → DepthRelation X (n + 1) c x y)
    (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔ DepthRelation X n c x y :=
  ⟨fun hfe => hfe n, fun hn m => by
    by_cases hnm : n ≤ m
    · exact (depthRelation_stabilizes_of_step X n hstep m hnm c x y).mpr hn
    · exact depthRelation_le_of_le X (Nat.le_of_lt (Nat.lt_of_not_ge hnm)) hn⟩

theorem strict_refinement_before_stabilization
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O) (n : ℕ)
    (hnot : ¬ ∀ c (x y : X.State c), DepthRelation X n c x y → DepthRelation X (n + 1) c x y) :
    ∀ j ≤ n, ∃ (c : D.Color) (x y : X.State c),
      DepthRelation X j c x y ∧ ¬ DepthRelation X (j + 1) c x y := by
  intro j hjn
  by_contra hall; push Not at hall; apply hnot
  intro c x y hn
  exact (depthRelation_stabilizes_of_step X j hall (n + 1) (Nat.le_succ_of_le hjn) c x y).mpr
    (depthRelation_le_of_le X hjn hn)

/-- Equivalence class of `x` under `R` inside a finite carrier `α`. -/
noncomputable def eqClass {α : Type*} [Fintype α] (R : α → α → Prop) (x : α) : Finset α := by
  classical exact Finset.univ.filter fun y => R x y

noncomputable def numClasses {α : Type*} [Fintype α] (R : α → α → Prop) : ℕ := by
  classical exact (Finset.univ.image (eqClass R)).card

private lemma mem_eqClass_iff {α : Type*} [Fintype α] (R : α → α → Prop) (x y : α) :
    y ∈ eqClass R x ↔ R x y := by classical simp [eqClass]

private lemma eqClass_eq_of_rel {α : Type*} [Fintype α] {R : α → α → Prop}
    (hR : Equivalence R) {x y : α} (hxy : R x y) : eqClass R x = eqClass R y := by
  ext z; simp only [mem_eqClass_iff]
  exact ⟨fun hxz => hR.trans (hR.symm hxy) hxz, fun hyz => hR.trans hxy hyz⟩

private lemma eqClass_ne_of_not_rel {α : Type*} [Fintype α] {R : α → α → Prop}
    (hR : Equivalence R) {x y : α} (hxy : ¬ R x y) : eqClass R x ≠ eqClass R y := by
  intro heq
  have hy : y ∈ eqClass R y := (mem_eqClass_iff R y y).mpr (hR.refl y)
  rw [← heq, mem_eqClass_iff] at hy; exact hxy hy

private lemma numClasses_le_card {α : Type*} [Fintype α] (R : α → α → Prop) :
    numClasses R ≤ Fintype.card α := by
  classical
  unfold numClasses
  calc (Finset.univ.image (eqClass R)).card ≤ (Finset.univ : Finset α).card := Finset.card_image_le
    _ = Fintype.card α := Finset.card_univ

private lemma one_le_numClasses {α : Type*} [Fintype α] (R : α → α → Prop) (x : α) :
    1 ≤ numClasses R := by
  classical
  unfold numClasses
  exact Finset.card_pos.mpr ⟨eqClass R x, Finset.mem_image_of_mem _ (Finset.mem_univ x)⟩

private lemma two_le_numClasses_of_not_rel {α : Type*} [Fintype α] {R : α → α → Prop}
    (hR : Equivalence R) {x y : α} (hxy : ¬ R x y) : 2 ≤ numClasses R := by
  classical
  unfold numClasses
  have hne : eqClass R x ≠ eqClass R y := eqClass_ne_of_not_rel hR hxy
  have hsub : ({eqClass R x, eqClass R y} : Finset (Finset α)) ⊆ Finset.univ.image (eqClass R) := by
    intro C hC; simp only [Finset.mem_insert, Finset.mem_singleton] at hC
    rcases hC with rfl | rfl <;> exact Finset.mem_image_of_mem _ (Finset.mem_univ _)
  exact (Finset.card_pair hne) ▸ Finset.card_le_card hsub

private lemma numClasses_lt_of_strict_refinement {α : Type*} [Fintype α] {R S : α → α → Prop}
    (hR : Equivalence R) (hS : Equivalence S) (hle : ∀ u v, S u v → R u v)
    {x y : α} (hRxy : R x y) (hSxy : ¬ S x y) : numClasses R < numClasses S := by
  classical
  let coarsen : Finset α → Finset α := fun C => Finset.univ.filter (fun z => ∃ w ∈ C, R w z)
  have hcoarsen : ∀ u : α, coarsen (eqClass S u) = eqClass R u := fun u => by
    ext z; simp only [coarsen, Finset.mem_filter, Finset.mem_univ, true_and, mem_eqClass_iff]
    exact ⟨fun ⟨w, huw, hwz⟩ => hR.trans (hle u w huw) hwz, fun huz => ⟨u, hS.refl u, huz⟩⟩
  have hmem_y : eqClass S y ∈ Finset.univ.image (eqClass S) :=
    Finset.mem_image_of_mem _ (Finset.mem_univ y)
  have hne_xy : eqClass S x ≠ eqClass S y := eqClass_ne_of_not_rel hS hSxy
  have himg_eq : ((Finset.univ.image (eqClass S)).erase (eqClass S y)).image coarsen =
      Finset.univ.image (eqClass R) := by
    ext C
    simp only [Finset.mem_image, Finset.mem_erase, Finset.mem_univ, true_and]
    constructor
    · rintro ⟨D, ⟨_, ⟨u, rfl⟩⟩, rfl⟩; exact ⟨u, (hcoarsen u).symm⟩
    · rintro ⟨u, rfl⟩
      by_cases hu : eqClass S u = eqClass S y
      · refine ⟨eqClass S x, ⟨hne_xy, ⟨x, rfl⟩⟩, ?_⟩
        have huy : S u y := by
          have hy : y ∈ eqClass S y := (mem_eqClass_iff S y y).mpr (hS.refl y)
          rw [← hu, mem_eqClass_iff] at hy; exact hy
        rw [hcoarsen x]
        exact eqClass_eq_of_rel hR (hR.trans hRxy (hR.symm (hle u y huy)))
      · exact ⟨eqClass S u, ⟨hu, ⟨u, rfl⟩⟩, hcoarsen u⟩
  have hle_erase : numClasses R ≤ ((Finset.univ.image (eqClass S)).erase (eqClass S y)).card := by
    unfold numClasses; rw [← himg_eq]; exact Finset.card_image_le
  exact Nat.lt_of_le_of_lt hle_erase (Finset.card_erase_lt_of_mem hmem_y)

/-- Combined depth-`n` equivalence relation on the total color-indexed state carrier. -/
def TotalDepthRel (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O) (n : ℕ)
    (p q : Σ c : D.Color, X.State c) : Prop :=
  ∃ h : p.1 = q.1, DepthRelation X n q.1 (h ▸ p.2) q.2

private lemma totalDepthRel_equivalence
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O) (n : ℕ) :
    Equivalence (TotalDepthRel X n) where
  refl p := ⟨rfl, depthRelation_refl n p.1 p.2⟩
  symm := by
    rintro ⟨c₁, x₁⟩ ⟨c₂, x₂⟩ ⟨h, hrel⟩
    cases h
    exact ⟨rfl, depthRelation_symm n hrel⟩
  trans := by
    rintro ⟨c₁, x₁⟩ ⟨c₂, x₂⟩ ⟨c₃, x₃⟩ ⟨h12, h1⟩ ⟨h23, h2⟩
    cases h12; cases h23
    exact ⟨rfl, depthRelation_trans n h1 h2⟩

/-- **Sharp Exact Finite-Carrier Stabilization (`N - c₀`):**
Complete future equivalence coincides with horizon `N - c₀` where `c₀ = numClasses (TotalDepthRel X 0)`. -/
theorem finite_carrier_stabilization_exact
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    [Fintype (Σ c : D.Color, X.State c)]
    (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔
      DepthRelation X (Fintype.card (Σ c : D.Color, X.State c) - numClasses (TotalDepthRel X 0)) c x y := by
  set N := Fintype.card (Σ c : D.Color, X.State c)
  set c₀ := numClasses (TotalDepthRel X 0)
  have hstep : ∀ d (u v : X.State d),
      DepthRelation X (N - c₀) d u v → DepthRelation X (N - c₀ + 1) d u v := by
    by_contra hnot
    have hge : ∀ j ≤ N - c₀ + 1, c₀ + j ≤ numClasses (TotalDepthRel X j) := by
      intro j
      induction j with
      | zero => intro _; simp [c₀]
      | succ j ih =>
        intro hj
        have hjn : j ≤ N - c₀ := Nat.le_of_succ_le_succ hj
        have hih := ih (Nat.le_succ_of_le hjn)
        rcases strict_refinement_before_stabilization X (N - c₀) hnot j hjn with
          ⟨d, u, v, hDj, hNotDsucc⟩
        have hlt : numClasses (TotalDepthRel X j) < numClasses (TotalDepthRel X (j + 1)) :=
          numClasses_lt_of_strict_refinement (totalDepthRel_equivalence X j)
            (totalDepthRel_equivalence X (j + 1))
            (fun _ _ ⟨hEq, hr⟩ => ⟨hEq, depthRelation_succ_implies j hr⟩)
            (⟨rfl, hDj⟩ : TotalDepthRel X j ⟨d, u⟩ ⟨d, v⟩)
            (fun ⟨hEq, hr⟩ => hNotDsucc (by simpa using hr))
        omega
    have h1 := hge (N - c₀ + 1) le_rfl
    have h2 : numClasses (TotalDepthRel X (N - c₀ + 1)) ≤ N := numClasses_le_card _
    have h3 : c₀ ≤ N := numClasses_le_card _
    omega
  exact futureEquivalent_iff_depthRelation_of_step X (N - c₀) hstep c x y

/-- **Unconditional Finite-Carrier Moore Bound (`N - 1`).** -/
theorem finite_carrier_moore_bound
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    [Fintype (Σ c : D.Color, X.State c)]
    (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔
      DepthRelation X (Fintype.card (Σ c : D.Color, X.State c) - 1) c x y := by
  have h1 : 1 ≤ numClasses (TotalDepthRel X 0) := one_le_numClasses _ ⟨c, x⟩
  have hle : Fintype.card (Σ c : D.Color, X.State c) - numClasses (TotalDepthRel X 0) ≤
      Fintype.card (Σ c : D.Color, X.State c) - 1 := Nat.sub_le_sub_left h1 _
  exact ⟨fun hfe => hfe _, fun h =>
    (finite_carrier_stabilization_exact X c x y).mpr (depthRelation_le_of_le X hle h)⟩

/-- **Split-Observation Finite-Carrier Moore Bound (`N - 2`).** -/
theorem finite_carrier_moore_bound_of_obs_split
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    [Fintype (Σ c : D.Color, X.State c)]
    (hsplit : ∃ (c₀ : D.Color) (u v : X.State c₀), ¬ PresentEquivalent X c₀ u v)
    (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔
      DepthRelation X (Fintype.card (Σ c : D.Color, X.State c) - 2) c x y := by
  rcases hsplit with ⟨c₀, u, v, huv⟩
  have h2 : 2 ≤ numClasses (TotalDepthRel X 0) :=
    two_le_numClasses_of_not_rel (totalDepthRel_equivalence X 0)
      (fun ⟨hEq, hr⟩ => huv (by cases hEq; exact hr) : ¬ TotalDepthRel X 0 ⟨c₀, u⟩ ⟨c₀, v⟩)
  have hle : Fintype.card (Σ c : D.Color, X.State c) - numClasses (TotalDepthRel X 0) ≤
      Fintype.card (Σ c : D.Color, X.State c) - 2 := Nat.sub_le_sub_left h2 _
  exact ⟨fun hfe => hfe _, fun h =>
    (finite_carrier_stabilization_exact X c x y).mpr (depthRelation_le_of_le X hle h)⟩

/-- **Horizon-Stabilization Invariance under Surjective Causal Abstraction.** -/
theorem surjectiveCausalAbstraction_stabilization_iff
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (τ : SurjectiveCausalAbstraction X Y) (n : ℕ) :
    (∀ c (x₁ x₂ : X.State c), DepthRelation X n c x₁ x₂ → DepthRelation X (n + 1) c x₁ x₂) ↔
    (∀ c (y₁ y₂ : Y.State c), DepthRelation Y n c y₁ y₂ → DepthRelation Y (n + 1) c y₁ y₂) := by
  constructor
  · intro hX c y₁ y₂ hYn
    rcases τ.surjective c y₁ with ⟨x₁, rfl⟩
    rcases τ.surjective c y₂ with ⟨x₂, rfl⟩
    exact (causalAbstraction_depthRelation_iff τ.toCausalAbstraction (n + 1) c x₁ x₂).mpr
      (hX c x₁ x₂ ((causalAbstraction_depthRelation_iff τ.toCausalAbstraction n c x₁ x₂).mp hYn))
  · intro hY c x₁ x₂ hXn
    exact (causalAbstraction_depthRelation_iff τ.toCausalAbstraction (n + 1) c x₁ x₂).mp
      (hY c (τ.align c x₁) (τ.align c x₂)
        ((causalAbstraction_depthRelation_iff τ.toCausalAbstraction n c x₁ x₂).mpr hXn))

/-- **Finite-Abstraction Horizon Collapse (Even for Infinite-State Low-Level Models `X`):**
If `X` admits an exact causal abstraction into a finite-carrier high-level model `Y`, then `X`
stabilizes in at most `|Y| - 1` steps. -/
theorem finite_abstraction_forces_finite_horizon
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    [Fintype (Σ c : D.Color, Y.State c)]
    (τ : CausalAbstraction X Y) (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔
      DepthRelation X (Fintype.card (Σ c : D.Color, Y.State c) - 1) c x y := by
  rw [← causalAbstraction_futureEquivalent_iff τ c x y,
    ← causalAbstraction_depthRelation_iff τ (Fintype.card (Σ c : D.Color, Y.State c) - 1) c x y]
  exact finite_carrier_moore_bound Y c (τ.align c x) (τ.align c y)

theorem finite_abstraction_forces_finite_horizon_of_obs_split
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    [Fintype (Σ c : D.Color, Y.State c)]
    (τ : CausalAbstraction X Y)
    (hsplit : ∃ (c₀ : D.Color) (u v : Y.State c₀), ¬ PresentEquivalent Y c₀ u v)
    (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔
      DepthRelation X (Fintype.card (Σ c : D.Color, Y.State c) - 2) c x y := by
  rw [← causalAbstraction_futureEquivalent_iff τ c x y,
    ← causalAbstraction_depthRelation_iff τ (Fintype.card (Σ c : D.Color, Y.State c) - 2) c x y]
  exact finite_carrier_moore_bound_of_obs_split Y hsplit c (τ.align c x) (τ.align c y)

/-- Immediate outcome-head agreement ignoring successor state identity on `live`. -/
def OutcomeHeadEq {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {c : D.Color} {a : D.Generator c} (u v : D.Outcome X.State a) : Prop :=
  OutcomeDoctrine.Outcome.Rel (fun _ _ _ => True) u v

theorem depthRelation_along_liveThread
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O) :
    ∀ {c d : D.Color} {p : Path G c d} {x y : X.State c} {n : ℕ},
      p.length ≤ n → DepthRelation X n c x y →
      (thx : LiveThread X p x) → (thy : LiveThread X p y) →
      DepthRelation X (n - p.length) d thx.finish thy.finish
  | _, _, .nil _, _, _, _, _, hrel, .nil _, .nil _ => by simpa [LiveThread.finish] using hrel
  | _, _, .cons _ _, _, _, 0, hlen, _, .cons _ _ _ _ _ _, .cons _ _ _ _ _ _ => by simp at hlen
  | _, _, .cons edge _, _, _, m + 1, hlen, hrel,
      .cons _ _ _ _ realx tailx, .cons _ _ _ _ realy taily => by
    have hstep := hrel.2 edge.generator
    rw [realx, realy] at hstep
    cases hstep with
    | live _ _ hnext =>
      simpa [LiveThread.finish, Path.length_cons, Nat.succ_sub_succ] using
        depthRelation_along_liveThread X (Nat.le_of_succ_le_succ hlen) hnext tailx taily

/-- **Exact Finite-Path Characterization of Behavioral Separation (`¬ DepthRelation X n c x y`).** -/
theorem distinguishing_path_iff_not_depthRelation
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    (n : ℕ) (c : D.Color) (x y : X.State c) :
    ¬ DepthRelation X n c x y ↔
      ∃ (d : D.Color) (p : Path G c d) (thx : LiveThread X p x) (thy : LiveThread X p y),
        (p.length ≤ n ∧ ∃ i : O.Name d, X.observe i thx.finish ≠ X.observe i thy.finish) ∨
        (p.length < n ∧ ∃ a : G.Generator d,
          ¬ OutcomeHeadEq (X.evaluate a thx.finish) (X.evaluate a thy.finish)) := by
  constructor
  · intro hnot
    induction n generalizing c x y with
    | zero =>
      have hnotObs : ¬ PresentEquivalent X c x y := hnot
      unfold PresentEquivalent at hnotObs; push Not at hnotObs
      rcases hnotObs with ⟨i, hi⟩
      exact ⟨c, .nil c, .nil x, .nil y, Or.inl ⟨le_rfl, i, hi⟩⟩
    | succ n ih =>
      by_cases hobs : PresentEquivalent X c x y
      · have hnotAll : ¬ ∀ a : G.Generator c,
            OutcomeDoctrine.Outcome.Rel (DepthRelation X n) (X.evaluate a x) (X.evaluate a y) :=
          fun hall => hnot ⟨hobs, hall⟩
        push Not at hnotAll
        rcases hnotAll with ⟨a, hnotRel⟩
        by_cases hhead : OutcomeHeadEq (X.evaluate a x) (X.evaluate a y)
        · generalize hx : X.evaluate a x = ox at hhead hnotRel
          generalize hy : X.evaluate a y = oy at hhead hnotRel
          cases hhead with
          | @live tag label nextx nexty _ =>
            have hnotNext : ¬ DepthRelation X n (D.target a.1 tag) nextx nexty :=
              fun hrel => hnotRel (OutcomeDoctrine.Outcome.Rel.live tag label hrel)
            rcases ih (D.target a.1 tag) nextx nexty hnotNext with ⟨d, p, thx, thy, hdist⟩
            let edge : LiveEdge G c := { generator := a, tag := tag }
            exact ⟨d, .cons edge p, .cons edge p label nextx hx thx, .cons edge p label nexty hy thy,
              hdist.imp (fun ⟨hl, i, hi⟩ => ⟨Nat.succ_le_succ hl, i, hi⟩)
                        (fun ⟨hl, b, hb⟩ => ⟨Nat.succ_lt_succ hl, b, hb⟩)⟩
          | nonlive tag payload => exact absurd (OutcomeDoctrine.Outcome.Rel.nonlive tag payload) hnotRel
          | excluded wx wy => exact absurd (OutcomeDoctrine.Outcome.Rel.excluded wx wy) hnotRel
        · exact ⟨c, .nil c, .nil x, .nil y, Or.inr ⟨Nat.zero_lt_succ n, a, hhead⟩⟩
      · unfold PresentEquivalent at hobs; push Not at hobs
        rcases hobs with ⟨i, hi⟩
        exact ⟨c, .nil c, .nil x, .nil y, Or.inl ⟨Nat.zero_le _, i, hi⟩⟩
  · rintro ⟨d, p, thx, thy, ⟨hlen, i, hi⟩ | ⟨hlt, a, ha⟩⟩ hrel
    · exact hi (depthRelation_le_of_le X (Nat.zero_le _)
        (depthRelation_along_liveThread X hlen hrel thx thy) i)
    · have h1 := depthRelation_le_of_le X (Nat.le_sub_of_add_le (by omega) : 1 ≤ n - p.length)
        (depthRelation_along_liveThread X (Nat.le_of_lt hlt) hrel thx thy)
      exact ha (OutcomeDoctrine.Outcome.Rel.mono (fun _ _ _ _ => trivial) (h1.2 a))

/-- **Finite-Carrier Unfaithfulness Witness (`N - 1` Moore Bound).** -/
theorem unfaithful_alignment_finite_witness
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    [Fintype (Σ c : D.Color, X.State c)]
    {S : D.Color → Type uState'} (τ : (c : D.Color) → X.State c → S c)
    (hsurj : ∀ c, Function.Surjective (τ c))
    (hunfaithful : ¬ ∃ h : (c : D.Color) → S c → CrystalState X c,
      ∀ c x, h c (τ c x) = crystalQuotient X c x) :
    let N := Fintype.card (Σ c : D.Color, X.State c)
    ∃ (c : D.Color) (x y : X.State c),
      τ c x = τ c y ∧
      ∃ (d : D.Color) (p : Path G c d) (thx : LiveThread X p x) (thy : LiveThread X p y),
        (p.length ≤ N - 1 ∧ ∃ i : O.Name d, X.observe i thx.finish ≠ X.observe i thy.finish) ∨
        (p.length < N - 1 ∧ ∃ a : G.Generator d,
          ¬ OutcomeHeadEq (X.evaluate a thx.finish) (X.evaluate a thy.finish)) := by
  intro N
  have hnotker : ¬ ∀ c (x y : X.State c), τ c x = τ c y → FutureEquivalent X c x y :=
    fun hker => hunfaithful ((crystal_factors_through_iff_kernel_le_future X S τ hsurj).mpr hker)
  push Not at hnotker
  rcases hnotker with ⟨c, x, y, hcoll, hnotfe⟩
  exact ⟨c, x, y, hcoll, (distinguishing_path_iff_not_depthRelation X (N - 1) c x y).mp
    (fun h => hnotfe ((finite_carrier_moore_bound X c x y).mpr h))⟩

/-- **Split-Observation Finite-Carrier Unfaithfulness Witness (`N - 2` Moore Bound).** -/
theorem unfaithful_alignment_finite_witness_of_obs_split
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    [Fintype (Σ c : D.Color, X.State c)]
    (hsplit : ∃ (c₀ : D.Color) (u v : X.State c₀), ¬ PresentEquivalent X c₀ u v)
    {S : D.Color → Type uState'} (τ : (c : D.Color) → X.State c → S c)
    (hsurj : ∀ c, Function.Surjective (τ c))
    (hunfaithful : ¬ ∃ h : (c : D.Color) → S c → CrystalState X c,
      ∀ c x, h c (τ c x) = crystalQuotient X c x) :
    let N := Fintype.card (Σ c : D.Color, X.State c)
    ∃ (c : D.Color) (x y : X.State c),
      τ c x = τ c y ∧
      ∃ (d : D.Color) (p : Path G c d) (thx : LiveThread X p x) (thy : LiveThread X p y),
        (p.length ≤ N - 2 ∧ ∃ i : O.Name d, X.observe i thx.finish ≠ X.observe i thy.finish) ∨
        (p.length < N - 2 ∧ ∃ a : G.Generator d,
          ¬ OutcomeHeadEq (X.evaluate a thx.finish) (X.evaluate a thy.finish)) := by
  intro N
  have hnotker : ¬ ∀ c (x y : X.State c), τ c x = τ c y → FutureEquivalent X c x y :=
    fun hker => hunfaithful ((crystal_factors_through_iff_kernel_le_future X S τ hsurj).mpr hker)
  push Not at hnotker
  rcases hnotker with ⟨c, x, y, hcoll, hnotfe⟩
  exact ⟨c, x, y, hcoll, (distinguishing_path_iff_not_depthRelation X (N - 2) c x y).mp
    (fun h => hnotfe ((finite_carrier_moore_bound_of_obs_split X hsplit c x y).mpr h))⟩

theorem unfaithful_obs_witness_of_uniform_head
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    [Fintype (Σ c : D.Color, X.State c)]
    (hhead : ∀ {c : D.Color} (a : G.Generator c) (u v : X.State c),
      OutcomeHeadEq (X.evaluate a u) (X.evaluate a v))
    {c : D.Color} {x y : X.State c} (hnotfe : ¬ FutureEquivalent X c x y) :
    ∃ (d : D.Color) (p : Path G c d) (thx : LiveThread X p x) (thy : LiveThread X p y)
      (i : O.Name d),
      p.length ≤ Fintype.card (Σ c : D.Color, X.State c) - 1 ∧
      X.observe i thx.finish ≠ X.observe i thy.finish := by
  have hnotN : ¬ DepthRelation X (Fintype.card (Σ c : D.Color, X.State c) - 1) c x y :=
    fun h => hnotfe ((finite_carrier_moore_bound X c x y).mpr h)
  rcases (distinguishing_path_iff_not_depthRelation X _ c x y).mp hnotN with
    ⟨d, p, thx, thy, ⟨hlen, i, hi⟩ | ⟨_, a, ha⟩⟩
  · exact ⟨d, p, thx, thy, i, hlen, hi⟩
  · exact absurd (hhead a thx.finish thy.finish) ha

/-! ### Exact `≥ 1/2` Interchange-Intervention Disagreement Floor & Concrete Witnesses -/

def interchangeDisagreement {α : Type*} [DecidableEq α] (actual pred : α) : ℝ :=
  if actual = pred then 0 else 1

theorem unfaithful_interchange_error_ge_half {α : Type*} [DecidableEq α]
    (ox oy pred : α) (hne : ox ≠ oy) :
    (1 : ℝ) / 2 ≤ (interchangeDisagreement ox pred + interchangeDisagreement oy pred) / 2 := by
  unfold interchangeDisagreement
  split_ifs with h1 h2
  · exact absurd (h1.trans h2.symm) hne
  all_goals norm_num

theorem unfaithful_interchange_error_attained {α : Type*} [DecidableEq α]
    (ox oy : α) (hne : ox ≠ oy) :
    (interchangeDisagreement ox ox + interchangeDisagreement oy ox) / 2 = (1 : ℝ) / 2 := by
  simp [interchangeDisagreement, hne.symm]

theorem unfaithful_scalar_readout_linf_l2_floor (rx ry yhat : ℝ) :
    |rx - ry| / 2 ≤ max |rx - yhat| |ry - yhat| ∧
    (rx - ry) ^ 2 / 4 ≤ ((rx - yhat) ^ 2 + (ry - yhat) ^ 2) / 2 := by
  refine ⟨?_, by nlinarith [sq_nonneg (yhat - (rx + ry) / 2)]⟩
  have htri : |rx - ry| ≤ |rx - yhat| + |ry - yhat| := by
    simpa [abs_sub_comm yhat ry] using abs_sub_le rx yhat ry
  linarith [le_max_left |rx - yhat| |ry - yhat|, le_max_right |rx - yhat| |ry - yhat|]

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

def delayRoster : GeneratorRoster delayDoctrine := ⟨fun _ => True⟩

def delayObservation : ObservationDoctrine.{0, 0} delayDoctrine := ⟨fun _ => Unit, fun _ => Bool⟩

def trivialDelayObservation : ObservationDoctrine.{0, 0} delayDoctrine :=
  ⟨fun _ => PEmpty, fun i => PEmpty.elim i⟩

def countdownStep {m : ℕ} (s : Fin m) : Fin m :=
  ⟨s.val - 1, Nat.lt_of_le_of_lt (Nat.sub_le _ _) s.isLt⟩

/-- Explicit `(k + 3)`-state countdown system witnessing tightness of the `N - 2` Moore bound. -/
def delaySystem (k : ℕ) :
    DeterministicSystem.{0, 0, 0} delayDoctrine delayRoster delayObservation where
  State := fun _ => Fin (k + 3)
  observe := fun _ s => decide (s.val = 0)
  evaluate := fun _ s => OutcomeDoctrine.Outcome.live () () (countdownStep s)

/-- Explicit 3-state chain `0 → 1 → 2 ↺` with trivial observations. -/
def nonStableChainSystem :
    DeterministicSystem.{0, 0, 0} delayDoctrine delayRoster trivialDelayObservation where
  State := fun _ => Fin 3
  observe := fun i _ => PEmpty.elim i
  evaluate := fun _ s =>
    OutcomeDoctrine.Outcome.live () () (if s.val = 0 then ⟨1, by omega⟩ else ⟨2, by omega⟩)

/-- **Sharp Separation Witness (`ker τ ⊆ FutureEquivalent X` is strictly weaker than admitting
exact causal dynamics):** `crystalQuotient` factors through `τ`, yet `τ` admits no exact causal
dynamics on `Bool`. -/
theorem kernel_le_future_strictly_weaker_than_dynamics :
    let X := nonStableChainSystem
    let S : delayDoctrine.Color → Type 0 := fun _ => Bool
    let τ : (c : delayDoctrine.Color) → X.State c → S c := fun _ s => decide (s.val = 2)
    (∀ c, Function.Surjective (τ c)) ∧
    (∀ c (x y : X.State c), τ c x = τ c y → FutureEquivalent X c x y) ∧
    ¬ IsSoundFutureCongruence X (fun c x y => τ c x = τ c y) := by
  intro X S τ
  have hall_fe : ∀ c (x y : X.State c), FutureEquivalent X c x y := fun c x y n => by
    induction n generalizing c x y with
    | zero => exact fun i => PEmpty.elim i
    | succ _ ih =>
      refine ⟨fun i => PEmpty.elim i, fun ⟨u, _⟩ => ?_⟩
      cases c; cases u
      exact OutcomeDoctrine.Outcome.Rel.live (D := delayDoctrine) (a := ()) () () (ih () _ _)
  refine ⟨fun c b => by cases c; cases b; exact ⟨⟨0, by omega⟩, rfl⟩; exact ⟨⟨2, by omega⟩, rfl⟩,
    fun c x y _ => hall_fe c x y, fun hcong => ?_⟩
  have h01 : τ () ⟨0, by omega⟩ = τ () ⟨1, by omega⟩ := rfl
  have hstab := hcong.stable (c := ()) ⟨(), trivial⟩ h01
  cases hstab with
  | live _ _ hnext => simp [τ] at hnext

theorem delaySystem_depthRelation_iff (k n : ℕ) (x y : Fin (k + 3)) :
    DepthRelation (delaySystem k) n () x y ↔ ∀ m ≤ n, decide (x.val ≤ m) = decide (y.val ≤ m) := by
  induction n generalizing x y with
  | zero =>
    constructor
    · intro h m hm
      have hm0 : m = 0 := Nat.eq_zero_of_le_zero hm; subst hm0
      have h0 : decide (x.val = 0) = decide (y.val = 0) := h ()
      simpa [Nat.le_zero] using h0
    · intro h _
      change decide (x.val = 0) = decide (y.val = 0)
      simpa [Nat.le_zero] using h 0 le_rfl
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
          simpa [countdownStep, Nat.sub_le_iff_le_add] using
            (ih (countdownStep x) (countdownStep y)).mp hrel m (Nat.le_of_succ_le_succ hm)
    · intro h
      refine ⟨fun _ => by
        change decide (x.val = 0) = decide (y.val = 0)
        simpa [Nat.le_zero] using h 0 (Nat.zero_le _), fun ⟨u, _⟩ => by
        cases u
        exact OutcomeDoctrine.Outcome.Rel.live (D := delayDoctrine) (a := ()) () ()
          ((ih (countdownStep x) (countdownStep y)).mpr fun m hm => by
            simpa [countdownStep, Nat.sub_le_iff_le_add] using h (m + 1) (Nat.succ_le_succ hm))⟩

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

/-- **Tightness of the `N - 2` Moore Unfaithfulness Witness Bound (`delaySystem k`).** -/
theorem unfaithful_delaySystem_tight_witness (k : ℕ) :
    let X := delaySystem k
    let x : X.State () := ⟨k + 1, by omega⟩
    let y : X.State () := ⟨k + 2, by omega⟩
    (∀ (d : delayDoctrine.Color) (p : Path delayRoster () d)
       (thx : LiveThread X p x) (thy : LiveThread X p y),
       p.length ≤ k → X.observe () thx.finish = X.observe () thy.finish) ∧
    (∃ (d : delayDoctrine.Color) (p : Path delayRoster () d)
       (thx : LiveThread X p x) (thy : LiveThread X p y),
       p.length ≤ k + 1 ∧
       (X.observe () thx.finish : Bool) ≠ (X.observe () thy.finish : Bool) ∧
       ∀ pred : Bool,
         (1 : ℝ) / 2 ≤
           (interchangeDisagreement (α := Bool) (X.observe () thx.finish) pred +
             interchangeDisagreement (α := Bool) (X.observe () thy.finish) pred) / 2) := by
  intro X x y
  refine ⟨fun d p thx thy hlen => by
    cases d
    exact depthRelation_le_of_le X (Nat.zero_le _)
      (depthRelation_along_liveThread X hlen (delaySystem_depth_k k) thx thy) (), ?_⟩
  rcases (distinguishing_path_iff_not_depthRelation X (k + 1) () x y).mp
      (delaySystem_not_depth_succ k) with ⟨d, p, thx, thy, ⟨hlen, i, hi⟩ | ⟨_, ⟨u, _⟩, ha⟩⟩
  · cases d; cases i
    exact ⟨(), p, thx, thy, hlen, hi, fun pred =>
      unfaithful_interchange_error_ge_half (α := Bool) _ _ pred hi⟩
  · cases d; cases u
    exact absurd (OutcomeDoctrine.Outcome.Rel.live (D := delayDoctrine) (a := ()) () () trivial) ha

end MooreHorizonAndUnfaithfulness

/-! ## Part III — Circuit-Localization `(CPR, CMD)` Manifold, Live-Patching Split & Unfaithfulness Bridge -/

section TrapezoidManifoldAndMibBridge

/-- Trapezoid integral of `f` over a grid `x : Fin (n + 1) → ℝ`. -/
noncomputable def trapezoidIntegral {n : ℕ} (x f : Fin (n + 1) → ℝ) : ℝ :=
  ∑ i : Fin n, (x i.succ - x i.castSucc) * ((f i.castSucc + f i.succ) / 2)

/-- Circuit Performance Ratio (`CPR`): trapezoid integral of faithfulness curve `f`. -/
noncomputable def cpr {n : ℕ} (x f : Fin (n + 1) → ℝ) : ℝ :=
  trapezoidIntegral x f

/-- Circuit Margin Deviation (`CMD`): trapezoid integral of `|1 - f|`. -/
noncomputable def cmd {n : ℕ} (x f : Fin (n + 1) → ℝ) : ℝ :=
  trapezoidIntegral x (fun j => |1 - f j|)

/-- Grid width `x_n - x_0`. -/
def gridWidth {n : ℕ} (x : Fin (n + 1) → ℝ) : ℝ :=
  x (Fin.last n) - x 0

theorem sum_grid_steps : ∀ {n : ℕ} (x : Fin (n + 1) → ℝ),
    (∑ i : Fin n, (x i.succ - x i.castSucc)) = gridWidth x
  | 0, x => by simp [gridWidth]
  | n + 1, x => by
    rw [Fin.sum_univ_castSucc]
    have ih := sum_grid_steps (fun j : Fin (n + 1) => x j.castSucc)
    unfold gridWidth at ih ⊢
    have hsum : (∑ i : Fin n, (x i.castSucc.succ - x i.castSucc.castSucc)) =
        x (Fin.last n).castSucc - x (0 : Fin (n + 1)).castSucc := by simpa using ih
    rw [hsum]
    have h0 : (0 : Fin (n + 1)).castSucc = (0 : Fin (n + 2)) := rfl
    have hlast : (Fin.last (n + 1) : Fin (n + 2)) = (Fin.last n).succ := rfl
    rw [h0, hlast]; ring

theorem trapezoid_const_one {n : ℕ} (x : Fin (n + 1) → ℝ) :
    trapezoidIntegral x (fun _ => (1 : ℝ)) = gridWidth x := by
  unfold trapezoidIntegral
  have h : ∀ i : Fin n, (x i.succ - x i.castSucc) * (((1 : ℝ) + 1) / 2) = x i.succ - x i.castSucc :=
    fun _ => by ring
  simp_rw [h]; exact sum_grid_steps x

/-- **Below-Seam Conservation:** wherever `f ≤ 1`, `CPR + CMD = gridWidth x` identically. -/
theorem cpr_add_cmd_eq_width_of_le_one {n : ℕ} (x f : Fin (n + 1) → ℝ)
    (hsub : ∀ j : Fin (n + 1), f j ≤ 1) :
    cpr x f + cmd x f = gridWidth x := by
  unfold cpr cmd trapezoidIntegral
  rw [← Finset.sum_add_distrib]
  have hterm : ∀ i : Fin n,
      (x i.succ - x i.castSucc) * ((f i.castSucc + f i.succ) / 2) +
        (x i.succ - x i.castSucc) * ((|1 - f i.castSucc| + |1 - f i.succ|) / 2) =
      x i.succ - x i.castSucc := fun i => by
    rw [abs_of_nonneg (sub_nonneg.mpr (hsub i.castSucc)),
      abs_of_nonneg (sub_nonneg.mpr (hsub i.succ))]; ring
  simp_rw [hterm]; exact sum_grid_steps x

/-- **Universal `(CPR, CMD)` Manifold Bound:** for every faithfulness curve `f` on every monotone
grid `x`, `|CPR(f) - gridWidth x| ≤ CMD(f)`. -/
theorem cmd_ge_abs_cpr_sub_width {n : ℕ} (x f : Fin (n + 1) → ℝ)
    (hmono : ∀ i : Fin n, x i.castSucc ≤ x i.succ) :
    |cpr x f - gridWidth x| ≤ cmd x f := by
  have hdiff : gridWidth x - cpr x f =
      ∑ i : Fin n, (x i.succ - x i.castSucc) * (((1 - f i.castSucc) + (1 - f i.succ)) / 2) := by
    rw [← sum_grid_steps x]; unfold cpr trapezoidIntegral; rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun _ _ => by ring
  rw [abs_sub_comm, hdiff]
  calc
    |∑ i : Fin n, (x i.succ - x i.castSucc) * (((1 - f i.castSucc) + (1 - f i.succ)) / 2)|
      ≤ ∑ i : Fin n, |(x i.succ - x i.castSucc) * (((1 - f i.castSucc) + (1 - f i.succ)) / 2)| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i : Fin n, (x i.succ - x i.castSucc) * ((|1 - f i.castSucc| + |1 - f i.succ|) / 2) := by
        refine Finset.sum_le_sum fun i _ => ?_
        have hdx : 0 ≤ x i.succ - x i.castSucc := sub_nonneg.mpr (hmono i)
        rw [abs_mul, abs_of_nonneg hdx]
        refine mul_le_mul_of_nonneg_left ?_ hdx
        rw [abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
        exact div_le_div_of_nonneg_right (abs_add_le _ _) (by norm_num)

theorem not_single_curve_of_gap_gt_cmd {n : ℕ} (x : Fin (n + 1) → ℝ)
    (hmono : ∀ i : Fin n, x i.castSucc ≤ x i.succ) {C D : ℝ} (hgap : D < |C - gridWidth x|) :
    ¬ ∃ f : Fin (n + 1) → ℝ, cpr x f = C ∧ cmd x f = D := by
  rintro ⟨f, hC, hD⟩
  have hle := cmd_ge_abs_cpr_sub_width x f hmono
  rw [hC, hD] at hle; linarith

/-- Exact trapezoid node-weight representation. -/
theorem trapezoidIntegral_eq_node_weights : ∀ {n : ℕ} (x f : Fin (n + 2) → ℝ),
    trapezoidIntegral x f =
      ((x 1 - x 0) / 2) * f 0 +
      (∑ k : Fin n, ((x k.succ.succ - x k.castSucc.castSucc) / 2) * f k.castSucc.succ) +
      ((x (Fin.last (n + 1)) - x (Fin.last n).castSucc) / 2) * f (Fin.last (n + 1))
  | 0, x, f => by unfold trapezoidIntegral; simp; ring
  | n + 1, x, f => by
    unfold trapezoidIntegral
    rw [Fin.sum_univ_castSucc]
    have ih := trapezoidIntegral_eq_node_weights
      (fun j : Fin (n + 2) => x j.castSucc) (fun j : Fin (n + 2) => f j.castSucc)
    unfold trapezoidIntegral at ih
    have hhead :
        (∑ i : Fin (n + 1),
          (x i.castSucc.succ - x i.castSucc.castSucc) *
            ((f i.castSucc.castSucc + f i.castSucc.succ) / 2)) =
        ((x 1 - x 0) / 2) * f 0 +
        (∑ k : Fin n,
          ((x k.succ.succ.castSucc - x k.castSucc.castSucc.castSucc) / 2) *
            f k.castSucc.succ.castSucc) +
        ((x (Fin.last (n + 1)).castSucc - x (Fin.last n).castSucc.castSucc) / 2) *
          f (Fin.last (n + 1)).castSucc := by simpa using ih
    rw [hhead, Fin.sum_univ_castSucc]
    have h1 : (Fin.last (n + 1) : Fin (n + 2)).succ = Fin.last (n + 2) := by ext; simp
    have h2 : (Fin.last n : Fin (n + 1)).succ.succ = Fin.last (n + 2) := by ext; simp
    have h4 : (Fin.last n : Fin (n + 1)).castSucc.succ = (Fin.last (n + 1)).castSucc := by ext; simp
    have hsum_eq :
        (∑ k : Fin n,
          ((x k.castSucc.succ.succ - x k.castSucc.castSucc.castSucc) / 2) *
            f k.castSucc.castSucc.succ) =
        ∑ k : Fin n,
          ((x k.succ.succ.castSucc - x k.castSucc.castSucc.castSucc) / 2) *
            f k.castSucc.succ.castSucc :=
      Finset.sum_congr rfl fun k _ => by
        rw [show k.castSucc.succ.succ = k.succ.succ.castSucc by ext; simp,
          show k.castSucc.castSucc.succ = k.castSucc.succ.castSucc by ext; simp]
    rw [hsum_eq, h1, h2, h4]; ring

/-- Exact causal abstraction attains `CPR = gridWidth` and `CMD = 0`. -/
theorem exact_causal_abstraction_cpr_cmd {n : ℕ} (x : Fin (n + 1) → ℝ) :
    cpr x (fun _ => (1 : ℝ)) = gridWidth x ∧ cmd x (fun _ => (1 : ℝ)) = 0 :=
  ⟨trapezoid_const_one x, by simp [cmd, trapezoidIntegral]⟩

/-- Irreducible interchange error `ε` forces `CPR ≤ (1 - ε) W` and `CMD ≥ ε W`. -/
theorem unfaithful_abstraction_cpr_cmd_gap {n : ℕ} (x f : Fin (n + 1) → ℝ)
    (hmono : ∀ i : Fin n, x i.castSucc ≤ x i.succ)
    (ε : ℝ) (hε : 0 ≤ ε) (hf : ∀ j : Fin (n + 1), f j ≤ 1 - ε) :
    cpr x f ≤ (1 - ε) * gridWidth x ∧
    ε * gridWidth x ≤ cmd x f ∧
    cpr x f + cmd x f = gridWidth x := by
  have hcons := cpr_add_cmd_eq_width_of_le_one x f (fun j => by linarith [hf j])
  have hcpr : cpr x f ≤ (1 - ε) * gridWidth x := by
    rw [← sum_grid_steps x, Finset.mul_sum]; unfold cpr trapezoidIntegral
    refine Finset.sum_le_sum fun i _ => ?_
    have hdx : 0 ≤ x i.succ - x i.castSucc := sub_nonneg.mpr (hmono i)
    have havg : (f i.castSucc + f i.succ) / 2 ≤ 1 - ε := by linarith [hf i.castSucc, hf i.succ]
    nlinarith
  exact ⟨hcpr, by linarith, hcons⟩

/-- **End-to-End Unfaithful Alignment → `(CPR, CMD)` Obstruction:**
Any unfaithful surjective alignment on a finite-carrier uniform-head system yields a colliding pair
and Moore-bounded path forcing `CPR ≤ W / 2` and `CMD ≥ W / 2` for every abstract predictor. -/
theorem unfaithful_colliding_pair_mib_obstruction
    {D : OutcomeDoctrine.{0}} {G : GeneratorRoster D} {O : ObservationDoctrine.{0, 0} D}
    (X : DeterministicSystem.{0, 0, 0} D G O) [Fintype (Σ c : D.Color, X.State c)]
    (hhead : ∀ {c : D.Color} (a : G.Generator c) (u v : X.State c),
      OutcomeHeadEq (X.evaluate a u) (X.evaluate a v))
    {S : D.Color → Type 0} (τ : (c : D.Color) → X.State c → S c)
    (hsurj : ∀ c, Function.Surjective (τ c))
    (hunfaithful : ¬ ∃ h : (c : D.Color) → S c → CrystalState X c,
      ∀ c x, h c (τ c x) = crystalQuotient X c x) :
    ∃ (c : D.Color) (x y : X.State c),
      τ c x = τ c y ∧
      ∃ (d : D.Color) (p : Path G c d) (thx : LiveThread X p x) (thy : LiveThread X p y)
        (i : O.Name d),
        p.length ≤ Fintype.card (Σ c : D.Color, X.State c) - 1 ∧
        ∀ {n : ℕ} [DecidableEq (O.Value i)] (grid : Fin (n + 1) → ℝ),
          (∀ k : Fin n, grid k.castSucc ≤ grid k.succ) →
          ∀ (pred : Fin (n + 1) → S c → O.Value i),
          let f : Fin (n + 1) → ℝ := fun j =>
            1 - (interchangeDisagreement (X.observe i thx.finish) (pred j (τ c x)) +
                  interchangeDisagreement (X.observe i thy.finish) (pred j (τ c y))) / 2
          cpr grid f ≤ gridWidth grid / 2 ∧
          gridWidth grid / 2 ≤ cmd grid f ∧
          cpr grid f + cmd grid f = gridWidth grid := by
  have hnotker : ¬ ∀ c (x y : X.State c), τ c x = τ c y → FutureEquivalent X c x y :=
    fun hker => hunfaithful ((crystal_factors_through_iff_kernel_le_future X S τ hsurj).mpr hker)
  push Not at hnotker
  rcases hnotker with ⟨c, x, y, hcoll, hnotfe⟩
  rcases unfaithful_obs_witness_of_uniform_head X hhead hnotfe with ⟨d, p, thx, thy, i, hlen, hi⟩
  refine ⟨c, x, y, hcoll, d, p, thx, thy, i, hlen, ?_⟩
  intro n _ grid hmono pred f
  have hf : ∀ j : Fin (n + 1), f j ≤ 1 - (1 : ℝ) / 2 := fun j => by
    dsimp only [f]; rw [hcoll]
    linarith [unfaithful_interchange_error_ge_half
      (X.observe i thx.finish) (X.observe i thy.finish) (pred j (τ c y)) hi]
  have hgap := unfaithful_abstraction_cpr_cmd_gap grid f hmono ((1 : ℝ) / 2) (by norm_num) hf
  exact ⟨by linarith [hgap.1], by linarith [hgap.2.1], hgap.2.2⟩

theorem unfaithful_delaySystem_mib_gap_witness (k : ℕ) :
    let X := delaySystem k
    ∃ (d : delayDoctrine.Color) (p : Path delayRoster () d)
      (thx : LiveThread X p ⟨k + 1, by omega⟩) (thy : LiveThread X p ⟨k + 2, by omega⟩),
      p.length ≤ k + 1 ∧
      ∀ {n : ℕ} (grid : Fin (n + 1) → ℝ),
        (∀ j : Fin n, grid j.castSucc ≤ grid j.succ) →
        ∀ (pred : Fin (n + 1) → Bool),
        let f : Fin (n + 1) → ℝ := fun j =>
          1 - (interchangeDisagreement (α := Bool) (X.observe () thx.finish) (pred j) +
                interchangeDisagreement (α := Bool) (X.observe () thy.finish) (pred j)) / 2
        cpr grid f ≤ gridWidth grid / 2 ∧
        gridWidth grid / 2 ≤ cmd grid f := by
  intro X
  rcases (unfaithful_delaySystem_tight_witness k).2 with ⟨d, p, thx, thy, hlen, _, herr⟩
  refine ⟨d, p, thx, thy, hlen, ?_⟩
  intro n grid hmono pred f
  have hgap := unfaithful_abstraction_cpr_cmd_gap grid f hmono ((1 : ℝ) / 2) (by norm_num)
    (fun j => by dsimp only [f]; linarith [herr (pred j)])
  exact ⟨by linarith [hgap.1], by linarith [hgap.2.1]⟩

/-! ### Exact 3-Term Live-Patching Margin Decomposition & Position-Local Invariance -/

section LiveComplementAndLocality

variable {ι : Type*} [Fintype ι] [DecidableEq ι]
variable {V : Type*} [AddCommGroup V]

/-- Final residual stream under live complement patching for direct-to-logits circuit set `S`. -/
def xf (apb : V) (w_cor w_live : ι → V) (S : Finset ι) : V :=
  apb + ∑ s : ι, if s ∈ S then w_live s else w_cor s

theorem constant_complement_identity (apb : V) (w_cor w_live : ι → V) (S : Finset ι) :
    xf apb w_cor w_live S = xf apb w_cor w_live ∅ + ∑ s ∈ S, (w_live s - w_cor s) := by
  unfold xf
  simp only [Finset.notMem_empty, ↓reduceIte]
  rw [add_assoc]; congr 1
  have hsplit : (∑ s : ι, if s ∈ S then w_live s else w_cor s) - (∑ s : ι, w_cor s) =
      ∑ s ∈ S, (w_live s - w_cor s) := by
    rw [← Finset.sum_sub_distrib]
    have hite : ∀ s : ι, (if s ∈ S then w_live s else w_cor s) - w_cor s =
        if s ∈ S then w_live s - w_cor s else 0 := fun s => by split_ifs <;> simp
    simp_rw [hite]; simp [Finset.sum_ite_mem]
  rw [← hsplit]; abel

noncomputable def margin (proj : V →+ ℝ) (bias σ : ℝ) (x : V) : ℝ := proj x / σ + bias
noncomputable def restoration (proj : V →+ ℝ) (σ₀ : ℝ) (w_clean w_cor : ι → V) (s : ι) : ℝ :=
  proj (w_clean s - w_cor s) / σ₀
noncomputable def mixedResponse (proj : V →+ ℝ) (σ₀ : ℝ) (w_live w_clean : ι → V) (s : ι) : ℝ :=
  proj (w_live s - w_clean s) / σ₀
noncomputable def content (proj : V →+ ℝ) (σ₀ : ℝ) (w_live w_cor : ι → V) (s : ι) : ℝ :=
  proj (w_live s - w_cor s) / σ₀
noncomputable def gaugeTerm (proj : V →+ ℝ) (σ₀ σ_S : ℝ) (x_S : V) : ℝ :=
  proj x_S * (1 / σ_S - 1 / σ₀)

omit [Fintype ι] [DecidableEq ι] in
theorem content_eq_restoration_add_mixed (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_clean w_cor w_live : ι → V) (s : ι) :
    content proj σ₀ w_live w_cor s =
      restoration proj σ₀ w_clean w_cor s + mixedResponse proj σ₀ w_live w_clean s := by
  unfold content restoration mixedResponse
  rw [← add_div, ← map_add]; congr 2; abel

/-- **Exact 3-Term Live-Patching Margin Closure (`0` residual):**
`margin(S) - margin(∅) = ∑_{s ∈ S} (restoration s + mixedResponse s) + gaugeTerm`. -/
theorem three_term_margin_closure (proj : V →+ ℝ) (bias σ₀ σ_S : ℝ)
    (apb : V) (w_clean w_cor w_live : ι → V) (S : Finset ι) :
    margin proj bias σ_S (xf apb w_cor w_live S) -
      margin proj bias σ₀ (xf apb w_cor w_live ∅) =
    (∑ s ∈ S, (restoration proj σ₀ w_clean w_cor s + mixedResponse proj σ₀ w_live w_clean s)) +
      gaugeTerm proj σ₀ σ_S (xf apb w_cor w_live S) := by
  have hsum :
      (∑ s ∈ S, (restoration proj σ₀ w_clean w_cor s + mixedResponse proj σ₀ w_live w_clean s)) =
      proj (∑ s ∈ S, (w_live s - w_cor s)) / σ₀ := by
    have hcongr : ∀ s ∈ S,
        restoration proj σ₀ w_clean w_cor s + mixedResponse proj σ₀ w_live w_clean s =
        proj (w_live s - w_cor s) / σ₀ :=
      fun s _ => (content_eq_restoration_add_mixed proj σ₀ w_clean w_cor w_live s).symm
    rw [Finset.sum_congr rfl hcongr, ← Finset.sum_div, ← map_sum]
  rw [hsum]
  have hproj : proj (xf apb w_cor w_live S) =
      proj (xf apb w_cor w_live ∅) + proj (∑ s ∈ S, (w_live s - w_cor s)) := by
    conv_lhs => rw [constant_complement_identity apb w_cor w_live S]
    exact map_add proj _ _
  unfold margin gaugeTerm; rw [hproj]; ring

omit [Fintype ι] [DecidableEq ι] in
theorem restoration_independent_of_live_writes (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_clean w_cor w_live w_live' : ι → V) (S : Finset ι) :
    (∑ s ∈ S, content proj σ₀ w_live' w_cor s) - (∑ s ∈ S, content proj σ₀ w_live w_cor s) =
    (∑ s ∈ S, mixedResponse proj σ₀ w_live' w_clean s) -
      (∑ s ∈ S, mixedResponse proj σ₀ w_live w_clean s) := by
  rw [Finset.sum_congr rfl fun s _ => content_eq_restoration_add_mixed proj σ₀ w_clean w_cor w_live' s,
    Finset.sum_congr rfl fun s _ => content_eq_restoration_add_mixed proj σ₀ w_clean w_cor w_live s,
    Finset.sum_add_distrib, Finset.sum_add_distrib]; ring

def evalPositionwiseChain {Pos α : Type*} : List (α → α) → (Pos → α) → (Pos → α)
  | [], x => x
  | f :: fs, x => evalPositionwiseChain fs (fun p => f (x p))

theorem positionwise_chain_invariant {Pos α : Type*} :
    ∀ (fs : List (α → α)) (x y : Pos → α) (rp : Pos),
      x rp = y rp → evalPositionwiseChain fs x rp = evalPositionwiseChain fs y rp
  | [], _, _, _, h => h
  | f :: fs, x, y, rp, h =>
    positionwise_chain_invariant fs (fun p => f (x p)) (fun p => f (y p)) rp (congrArg f h)

def IsReadPosLocal {Pos α : Type*} (rp : Pos) (f : (Pos → α) → (Pos → α)) : Prop :=
  ∀ x y : Pos → α, x rp = y rp → f x rp = f y rp

def attnQOnlyReadout {Pos α Q K V' : Type*} [Fintype Pos] [AddCommMonoid V'] [Module ℝ V']
    (qProj : α → Q) (weight : Q → K → ℝ) (k_fixed : Pos → K) (v_fixed : Pos → V')
    (x : Pos → α) (p : Pos) : V' :=
  ∑ j : Pos, weight (qProj (x p)) (k_fixed j) • v_fixed j

theorem attnQOnly_isReadPosLocal {Pos α Q K : Type*} [Fintype Pos] [AddCommMonoid α] [Module ℝ α]
    (rp : Pos) (qProj : α → Q) (weight : Q → K → ℝ) (k_fixed : Pos → K) (v_fixed : Pos → α) :
    IsReadPosLocal rp (fun x p => x p + attnQOnlyReadout qProj weight k_fixed v_fixed x p) := by
  intro x y hxy; simp only [attnQOnlyReadout, hxy]

def evalSeqChain {Pos α : Type*} : List ((Pos → α) → (Pos → α)) → (Pos → α) → (Pos → α)
  | [], x => x
  | f :: fs, x => evalSeqChain fs (f x)

theorem readPosLocal_chain_invariant {Pos α : Type*} (rp : Pos) :
    ∀ (fs : List ((Pos → α) → (Pos → α))) (_hloc : ∀ f ∈ fs, IsReadPosLocal rp f)
      (x y : Pos → α), x rp = y rp → evalSeqChain fs x rp = evalSeqChain fs y rp
  | [], _, _, _, h => h
  | f :: fs, hloc, x, y, h =>
    readPosLocal_chain_invariant rp fs (fun g hg => hloc g (List.mem_cons_of_mem f hg))
      (f x) (f y) (hloc f List.mem_cons_self x y h)

end LiveComplementAndLocality

end TrapezoidManifoldAndMibBridge

/-! ## Part IV — DAG Kirchhoff Cut Conservation, Bottleneck Path Closure & Grassmann Disentanglement -/

section DagKirchhoffAndBottleneck

/-- Topological prefix cut across layer boundary `k` (`u ≤ k < v`) in a layered DAG on `Fin (N + 2)`. -/
def dagCut {N : ℕ} (f : Fin (N + 2) → Fin (N + 2) → ℝ) (k : Fin (N + 1)) : ℝ :=
  ∑ u : Fin (N + 2), ∑ v : Fin (N + 2), if u.val ≤ k.val ∧ k.val < v.val then f u v else 0

/-- Interior Kirchhoff defect `out_flow - in_flow` at interior node `v + 1`. -/
def dagKirchhoff {N : ℕ} (f : Fin (N + 2) → Fin (N + 2) → ℝ) (v : Fin N) : ℝ :=
  (∑ w : Fin (N + 2), if v.val + 1 < w.val then f ⟨v.val + 1, by omega⟩ w else 0) -
  (∑ u : Fin (N + 2), if u.val < v.val + 1 then f u ⟨v.val + 1, by omega⟩ else 0)

theorem dag_cut_step_eq_kirchhoff {N : ℕ} (f : Fin (N + 2) → Fin (N + 2) → ℝ) (k : Fin N) :
    dagCut f k.succ - dagCut f k.castSucc = dagKirchhoff f k := by
  unfold dagCut dagKirchhoff
  set mid : Fin (N + 2) := ⟨k.val + 1, by omega⟩
  have h1 :
      (∑ u : Fin (N + 2), ∑ v : Fin (N + 2),
        if u.val ≤ k.val + 1 ∧ k.val + 1 < v.val then f u v else 0) =
      (∑ u : Fin (N + 2), ∑ v : Fin (N + 2),
        if u.val ≤ k.val ∧ k.val + 1 < v.val then f u v else 0) +
      (∑ w : Fin (N + 2), if k.val + 1 < w.val then f mid w else 0) := by
    have hrow : ∀ u : Fin (N + 2),
        (∑ v : Fin (N + 2), if u.val ≤ k.val + 1 ∧ k.val + 1 < v.val then f u v else 0) =
        (∑ v : Fin (N + 2), if u.val ≤ k.val ∧ k.val + 1 < v.val then f u v else 0) +
        (if u = mid then ∑ w : Fin (N + 2), if k.val + 1 < w.val then f mid w else 0 else 0) := by
      intro u
      by_cases hu : u = mid
      · subst hu
        have hlt : ¬ (mid.val ≤ k.val) := by simp [mid]
        have hle : mid.val ≤ k.val + 1 := by simp [mid]
        simp [hlt, hle]
      · have hne : u.val ≠ k.val + 1 := fun h => hu (Fin.ext h)
        have hiff : u.val ≤ k.val + 1 ↔ u.val ≤ k.val := by omega
        simp [hu, hiff]
    simp_rw [hrow, Finset.sum_add_distrib, Finset.sum_ite_eq']
    simp only [Finset.mem_univ, ↓reduceIte]
  have h2 :
      (∑ u : Fin (N + 2), ∑ v : Fin (N + 2),
        if u.val ≤ k.val ∧ k.val < v.val then f u v else 0) =
      (∑ u : Fin (N + 2), ∑ v : Fin (N + 2),
        if u.val ≤ k.val ∧ k.val + 1 < v.val then f u v else 0) +
      (∑ u : Fin (N + 2), if u.val < k.val + 1 then f u mid else 0) := by
    have hrow : ∀ u : Fin (N + 2),
        (∑ v : Fin (N + 2), if u.val ≤ k.val ∧ k.val < v.val then f u v else 0) =
        (∑ v : Fin (N + 2), if u.val ≤ k.val ∧ k.val + 1 < v.val then f u v else 0) +
        (if u.val < k.val + 1 then f u mid else 0) := by
      intro u
      have hterm : ∀ v : Fin (N + 2),
          (if u.val ≤ k.val ∧ k.val < v.val then f u v else 0) =
          (if u.val ≤ k.val ∧ k.val + 1 < v.val then f u v else 0) +
          (if v = mid then (if u.val < k.val + 1 then f u mid else 0) else 0) := by
        intro v
        by_cases hv : v = mid
        · subst hv
          have h1' : k.val < mid.val := by simp [mid]
          have h2' : ¬ (k.val + 1 < mid.val) := by simp [mid]
          have h3' : u.val ≤ k.val ↔ u.val < k.val + 1 := by omega
          simp only [h1', h2', h3', and_true, and_false, ↓reduceIte, zero_add]
        · have hne : v.val ≠ k.val + 1 := fun h => hv (Fin.ext h)
          have hiff : k.val < v.val ↔ k.val + 1 < v.val := by omega
          simp only [hv, hiff, ↓reduceIte, add_zero]
      simp_rw [hterm, Finset.sum_add_distrib, Finset.sum_ite_eq']
      simp only [Finset.mem_univ, ↓reduceIte]
    simp_rw [hrow, Finset.sum_add_distrib]
  have hs1 : k.succ.val = k.val + 1 := Fin.val_succ k
  have hs0 : k.castSucc.val = k.val := Fin.val_castSucc k
  simp only [hs1, hs0]; rw [h1, h2]; ring

theorem dag_kirchhoff_telescoping {N : ℕ} (f : Fin (N + 2) → Fin (N + 2) → ℝ) :
    dagCut f (Fin.last N) - dagCut f 0 = ∑ k : Fin N, dagKirchhoff f k := by
  simp_rw [fun k : Fin N => (dag_cut_step_eq_kirchhoff f k).symm]
  exact (sum_grid_steps (fun k : Fin (N + 1) => dagCut f k)).symm

theorem dag_cut_invariant_of_kirchhoff_zero {N : ℕ} (f : Fin (N + 2) → Fin (N + 2) → ℝ)
    (hzero : ∀ k : Fin N, dagKirchhoff f k = 0) :
    ∀ k : Fin (N + 1), dagCut f k = dagCut f (Fin.last N) := by
  have hconst : ∀ m : ℕ, (hm : m ≤ N) →
      dagCut f ⟨m, Nat.lt_succ_of_le hm⟩ = dagCut f 0 := by
    intro m
    induction m with
    | zero => intro _; rfl
    | succ m ih =>
      intro hm
      have hm' : m ≤ N := Nat.le_of_succ_le hm
      have hdiff := dag_cut_step_eq_kirchhoff f ⟨m, hm⟩
      rw [hzero ⟨m, hm⟩] at hdiff
      have hsucc : (⟨m, hm⟩ : Fin N).succ = ⟨m + 1, Nat.lt_succ_of_le hm⟩ := rfl
      have hcast : (⟨m, hm⟩ : Fin N).castSucc = ⟨m, Nat.lt_succ_of_le hm'⟩ := rfl
      rw [hsucc, hcast] at hdiff; linarith [ih hm']
  have hlast : dagCut f (Fin.last N) = dagCut f 0 := hconst N (le_refl N)
  intro k; rw [hlast]; exact hconst k.val (Nat.le_of_lt_succ k.isLt)

theorem dag_path_length_multiplicity {E P : Type*} [Fintype E] [DecidableEq E] [Fintype P]
    (edgesOf : P → Finset E) (Δ : P → ℝ) :
    (∑ e : E, ∑ p : P, if e ∈ edgesOf p then Δ p else 0) =
      ∑ p : P, ((edgesOf p).card : ℝ) * Δ p := by
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun p _ => ?_
  rw [Finset.sum_ite_mem, Finset.univ_inter, Finset.sum_const, nsmul_eq_mul]

/-- Path-pruning operator retaining edges belonging to some complete path inside `A`. -/
def prunePaths {E : Type*} [DecidableEq E] (paths : Finset (Finset E)) (A : Finset E) : Finset E :=
  A.filter fun e => ∃ P ∈ paths, e ∈ P ∧ P ⊆ A

noncomputable def superlevel {E : Type*} [Fintype E] (s : E → ℝ) (θ : ℝ) : Finset E :=
  Finset.univ.filter fun e => θ ≤ s e

/-- Bottleneck path closure interior operator `s★(e) = max_{P ∋ e} min_{e' ∈ P} s(e')`. -/
noncomputable def bottleneckClosure {E : Type*} [DecidableEq E]
    (paths : Finset (Finset E)) (hne : ∀ P ∈ paths, P.Nonempty)
    (hcov : ∀ e : E, ∃ P ∈ paths, e ∈ P) (s : E → ℝ) (e : E) : ℝ :=
  (paths.filter (fun P => e ∈ P)).attach.sup'
    (by obtain ⟨P, hP, heP⟩ := hcov e
        exact ⟨⟨P, Finset.mem_filter.mpr ⟨hP, heP⟩⟩, Finset.mem_attach _ _⟩)
    (fun P => P.1.inf' (hne P.1 (Finset.mem_filter.mp P.2).1) s)

theorem bottleneckClosure_le {E : Type*} [DecidableEq E]
    (paths : Finset (Finset E)) (hne : ∀ P ∈ paths, P.Nonempty)
    (hcov : ∀ e : E, ∃ P ∈ paths, e ∈ P) (s : E → ℝ) (e : E) :
    bottleneckClosure paths hne hcov s e ≤ s e := by
  unfold bottleneckClosure; rw [Finset.sup'_le_iff]
  intro P _; exact Finset.inf'_le s (Finset.mem_filter.mp P.2).2

private lemma le_bottleneckClosure_iff {E : Type*} [DecidableEq E]
    (paths : Finset (Finset E)) (hne : ∀ P ∈ paths, P.Nonempty)
    (hcov : ∀ e : E, ∃ P ∈ paths, e ∈ P) (s : E → ℝ) (e : E) (θ : ℝ) :
    θ ≤ bottleneckClosure paths hne hcov s e ↔ ∃ P ∈ paths, e ∈ P ∧ ∀ e' ∈ P, θ ≤ s e' := by
  unfold bottleneckClosure; rw [Finset.le_sup'_iff]
  constructor
  · rintro ⟨⟨P, hPm⟩, _, hle⟩
    obtain ⟨hP, heP⟩ := Finset.mem_filter.mp hPm
    exact ⟨P, hP, heP, (Finset.le_inf'_iff _ _).mp hle⟩
  · rintro ⟨P, hP, heP, hall⟩
    exact ⟨⟨P, Finset.mem_filter.mpr ⟨hP, heP⟩⟩, Finset.mem_attach _ _, (Finset.le_inf'_iff _ _).mpr hall⟩

theorem bottleneckClosure_superlevel_eq_prune {E : Type*} [Fintype E] [DecidableEq E]
    (paths : Finset (Finset E)) (hne : ∀ P ∈ paths, P.Nonempty)
    (hcov : ∀ e : E, ∃ P ∈ paths, e ∈ P) (s : E → ℝ) (θ : ℝ) :
    superlevel (bottleneckClosure paths hne hcov s) θ = prunePaths paths (superlevel s θ) := by
  ext e
  simp only [superlevel, prunePaths, Finset.mem_filter, Finset.mem_univ, true_and,
    le_bottleneckClosure_iff]
  constructor
  · rintro ⟨P, hP, heP, hall⟩
    exact ⟨hall e heP, P, hP, heP, fun e' he' => Finset.mem_filter.mpr ⟨Finset.mem_univ e', hall e' he'⟩⟩
  · rintro ⟨_, P, hP, heP, hsub⟩
    exact ⟨P, hP, heP, fun e' he' => (Finset.mem_filter.mp (hsub he')).2⟩

theorem bottleneckClosure_zero_orphans {E : Type*} [Fintype E] [DecidableEq E]
    (paths : Finset (Finset E)) (hne : ∀ P ∈ paths, P.Nonempty)
    (hcov : ∀ e : E, ∃ P ∈ paths, e ∈ P) (s : E → ℝ) (θ : ℝ) :
    prunePaths paths (superlevel (bottleneckClosure paths hne hcov s) θ) =
      superlevel (bottleneckClosure paths hne hcov s) θ := by
  ext e
  simp only [prunePaths, superlevel, Finset.mem_filter, Finset.mem_univ, true_and]
  refine ⟨And.left, fun hle => ⟨hle, ?_⟩⟩
  obtain ⟨P, hP, heP, hall⟩ := (le_bottleneckClosure_iff paths hne hcov s e θ).mp hle
  exact ⟨P, hP, heP, fun e' he' => Finset.mem_filter.mpr
    ⟨Finset.mem_univ e', (le_bottleneckClosure_iff paths hne hcov s e' θ).mpr ⟨P, hP, he', hall⟩⟩⟩

theorem bottleneckClosure_idempotent {E : Type*} [DecidableEq E]
    (paths : Finset (Finset E)) (hne : ∀ P ∈ paths, P.Nonempty)
    (hcov : ∀ e : E, ∃ P ∈ paths, e ∈ P) (s : E → ℝ) :
    bottleneckClosure paths hne hcov (bottleneckClosure paths hne hcov s) =
      bottleneckClosure paths hne hcov s := by
  funext e
  apply le_antisymm
  · exact bottleneckClosure_le paths hne hcov _ e
  · set θ := bottleneckClosure paths hne hcov s e
    obtain ⟨P, hP, heP, hall⟩ := (le_bottleneckClosure_iff paths hne hcov s e θ).mp (le_refl θ)
    exact (le_bottleneckClosure_iff paths hne hcov _ e θ).mpr
      ⟨P, hP, heP, fun e' he' =>
        (le_bottleneckClosure_iff paths hne hcov s e' θ).mpr ⟨P, hP, he', hall⟩⟩

end DagKirchhoffAndBottleneck

section GrassmannDisentanglement

/-- Symmetric first-order interchange gradient outer product `½ (u vᵀ + v uᵀ)`. -/
noncomputable def symmOuterGrad {n : Type*} [Fintype n] (u v : n → ℝ) : Matrix n n ℝ :=
  (1 / 2 : ℝ) • Matrix.of (fun i j => u i * v j + v i * u j)

theorem trace_projector_symmOuterGrad {n : Type*} [Fintype n] [DecidableEq n]
    (P : Matrix n n ℝ) (hP : P.IsSymm) (u v : n → ℝ) :
    (P * symmOuterGrad u v).trace = ∑ i, v i * (P.mulVec u) i := by
  have hPsym : ∀ i j, P j i = P i j := fun i j => by
    simpa [Matrix.transpose_apply] using congrFun (congrFun hP.eq i) j
  have hterm : (P * symmOuterGrad u v).trace =
      (1 / 2 : ℝ) * ∑ i, ∑ j, P i j * (u j * v i + v j * u i) := by
    simp only [symmOuterGrad, Matrix.trace, Matrix.diag, Matrix.mul_apply,
      Matrix.smul_apply, Matrix.of_apply, smul_eq_mul, Finset.mul_sum]
    exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring
  rw [hterm]
  have hsplit : (∑ i, ∑ j, P i j * (u j * v i + v j * u i)) =
      (∑ i, ∑ j, P i j * (u j * v i)) + (∑ i, ∑ j, P i j * (v j * u i)) := by
    simp only [mul_add, Finset.sum_add_distrib]
  have hswap : (∑ i, ∑ j, P i j * (v j * u i)) = (∑ i, ∑ j, P i j * (u j * v i)) := by
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by rw [hPsym i j]; ring
  rw [hsplit, hswap]
  have hmulvec : (∑ i, ∑ j, P i j * (u j * v i)) = ∑ i, v i * (P.mulVec u) i :=
    Finset.sum_congr rfl fun i _ => by
      simp only [Matrix.mulVec, dotProduct, Finset.mul_sum]
      exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hmulvec]; ring

private lemma commutator_transpose_eq_neg {n : Type*} [Fintype n] [DecidableEq n]
    (S P : Matrix n n ℝ) (hS : S.IsSymm) (hP : P.IsSymm) :
    (S * P - P * S)ᵀ = -(S * P - P * S) := by
  rw [Matrix.transpose_sub, Matrix.transpose_mul, Matrix.transpose_mul, hS.eq, hP.eq]; abel

theorem grassmannTangent_isSymm {n : Type*} [Fintype n] [DecidableEq n]
    (S P : Matrix n n ℝ) (hS : S.IsSymm) (hP : P.IsSymm) :
    let Ω := S * P - P * S
    (Ω * P - P * Ω).IsSymm := by
  intro Ω
  rw [Matrix.IsSymm, Matrix.transpose_sub, Matrix.transpose_mul, Matrix.transpose_mul,
    hP.eq, commutator_transpose_eq_neg S P hS hP]
  simp only [Matrix.mul_neg, Matrix.neg_mul, sub_neg_eq_add]; abel

/-- **Exact First-Order Grassmann Ascent Identity:** `tr(S [Ω, P]) = ‖Ω‖_F² ≥ 0`. -/
theorem grassmann_first_order_ascent_eq_frobSq {n : Type*} [Fintype n] [DecidableEq n]
    (S P : Matrix n n ℝ) (hS : S.IsSymm) (hP : P.IsSymm) :
    let Ω := S * P - P * S
    (S * (Ω * P - P * Ω)).trace = ∑ i, ∑ j, (Ω i j) ^ 2 := by
  intro Ω
  have h1 : S * (Ω * P - P * Ω) = S * Ω * P - S * P * Ω := by
    rw [Matrix.mul_sub, Matrix.mul_assoc, Matrix.mul_assoc]
  rw [h1, Matrix.trace_sub, Matrix.trace_mul_cycle S Ω P, ← Matrix.trace_sub, ← Matrix.sub_mul]
  have hneg : P * S - S * P = Ωᵀ := by rw [commutator_transpose_eq_neg S P hS hP]; abel
  rw [hneg]
  simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.transpose_apply]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring

theorem grassmann_ascent_eq_zero_iff_commutes {n : Type*} [Fintype n] [DecidableEq n]
    (S P : Matrix n n ℝ) (hS : S.IsSymm) (hP : P.IsSymm) :
    let Ω := S * P - P * S
    (S * (Ω * P - P * Ω)).trace = 0 ↔ S * P = P * S := by
  intro Ω
  rw [grassmann_first_order_ascent_eq_frobSq S P hS hP]
  constructor
  · intro hsum
    have hrow : ∀ i ∈ (Finset.univ : Finset n), ∑ j : n, (Ω i j) ^ 2 = 0 :=
      (Finset.sum_eq_zero_iff_of_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _).mp hsum
    have hΩ0 : S * P - P * S = 0 := by
      ext i j
      exact sq_eq_zero_iff.mp ((Finset.sum_eq_zero_iff_of_nonneg fun _ _ => sq_nonneg _).mp
        (hrow i (Finset.mem_univ i)) j (Finset.mem_univ j))
    exact sub_eq_zero.mp hΩ0
  · intro hcomm; simp [hcomm]

theorem projector_diag_bounds {n : Type*} [Fintype n] [DecidableEq n]
    (P : Matrix n n ℝ) (hPsym : P.IsSymm) (hPidem : P * P = P) (i : n) :
    0 ≤ P i i ∧ P i i ≤ 1 := by
  have hnonneg : ∀ (Q : Matrix n n ℝ), Q.IsSymm → Q * Q = Q → 0 ≤ Q i i := fun Q hQs hQi => by
    have hq : Q i i = ∑ j : n, (Q i j) ^ 2 := by
      rw [← congrFun (congrFun hQi i) i, Matrix.mul_apply]
      refine Finset.sum_congr rfl fun j _ => ?_
      have hs := congrFun (congrFun hQs.eq i) j
      simp only [Matrix.transpose_apply] at hs; rw [hs]; ring
    rw [hq]; exact Finset.sum_nonneg fun _ _ => sq_nonneg _
  refine ⟨hnonneg P hPsym hPidem, ?_⟩
  let Q : Matrix n n ℝ := 1 - P
  have hQsym : Q.IsSymm := by change (1 - P)ᵀ = 1 - P; rw [Matrix.transpose_sub, Matrix.transpose_one, hPsym.eq]
  have hQidem : Q * Q = Q := by
    change (1 - P) * (1 - P) = 1 - P
    rw [Matrix.mul_sub, Matrix.sub_mul, Matrix.sub_mul, Matrix.one_mul, Matrix.one_mul, Matrix.mul_one, hPidem]; abel
  have hQ0 : 0 ≤ Q i i := hnonneg Q hQsym hQidem
  have hQval : Q i i = 1 - P i i := by simp [Q, Matrix.sub_apply]
  linarith

noncomputable def posSpecProj {n : Type*} [DecidableEq n] (μ : n → ℝ) : Matrix n n ℝ :=
  Matrix.diagonal (fun i => if 0 < μ i then (1 : ℝ) else 0)

theorem trace_posSpecProj_diagonal {n : Type*} [Fintype n] [DecidableEq n] (μ : n → ℝ) :
    (posSpecProj μ * Matrix.diagonal μ).trace = ∑ i : n, max (μ i) 0 := by
  unfold posSpecProj; rw [Matrix.diagonal_mul_diagonal, Matrix.trace_diagonal]
  refine Finset.sum_congr rfl fun i _ => ?_
  split_ifs with h
  · rw [one_mul, max_eq_left (le_of_lt h)]
  · rw [zero_mul, max_eq_right (not_lt.mp h)]

/-- **Positive-Spectrum Projector Optimality:** over all variable-rank orthogonal projectors `P`,
`tr(P * diag μ) ≤ ∑ max(μ_i, 0)`, attained by `posSpecProj μ`. -/
theorem positive_spectrum_projector_optimal {n : Type*} [Fintype n] [DecidableEq n]
    (P : Matrix n n ℝ) (hPsym : P.IsSymm) (hPidem : P * P = P) (μ : n → ℝ) :
    (P * Matrix.diagonal μ).trace ≤ ∑ i : n, max (μ i) 0 := by
  have htr : (P * Matrix.diagonal μ).trace = ∑ i : n, P i i * μ i := by
    simp [Matrix.trace, Matrix.diag, Matrix.mul_diagonal]
  rw [htr]
  refine Finset.sum_le_sum fun i _ => ?_
  obtain ⟨h0, h1⟩ := projector_diag_bounds P hPsym hPidem i
  by_cases hμ : 0 ≤ μ i
  · exact ((mul_le_mul_of_nonneg_right h1 hμ).trans (by rw [one_mul])).trans (le_max_left _ _)
  · exact (mul_nonpos_of_nonneg_of_nonpos h0 (le_of_not_ge hμ)).trans (le_max_right _ _)

theorem strict_suboptimality_of_negative_leakage {n : Type*} [Fintype n] [DecidableEq n]
    (P : Matrix n n ℝ) (hPsym : P.IsSymm) (hPidem : P * P = P) (μ : n → ℝ)
    {i₀ : n} (hneg : μ i₀ < 0) (hpos : 0 < P i₀ i₀) :
    (P * Matrix.diagonal μ).trace < (posSpecProj μ * Matrix.diagonal μ).trace := by
  rw [trace_posSpecProj_diagonal]
  have htr : (P * Matrix.diagonal μ).trace = ∑ i : n, P i i * μ i := by
    simp [Matrix.trace, Matrix.diag, Matrix.mul_diagonal]
  rw [htr]
  refine Finset.sum_lt_sum ?_ ⟨i₀, Finset.mem_univ i₀, ?_⟩
  · intro i _
    obtain ⟨h0, h1⟩ := projector_diag_bounds P hPsym hPidem i
    by_cases hμ : 0 ≤ μ i
    · exact ((mul_le_mul_of_nonneg_right h1 hμ).trans (by rw [one_mul])).trans (le_max_left _ _)
    · exact (mul_nonpos_of_nonneg_of_nonpos h0 (le_of_not_ge hμ)).trans (le_max_right _ _)
  · rw [max_eq_right (le_of_lt hneg)]; exact mul_neg_of_pos_of_neg hpos hneg

/-- Coupled orthogonal-complement disentanglement objective reduces to `tr(S₂) + tr(P(S₁ - S₂))`. -/
theorem coupled_complement_objective_eq_diff {n : Type*} [Fintype n] [DecidableEq n]
    (S₁ S₂ P : Matrix n n ℝ) :
    (P * S₁).trace + ((1 - P) * S₂).trace = S₂.trace + (P * (S₁ - S₂)).trace := by
  rw [Matrix.sub_mul, Matrix.one_mul, Matrix.mul_sub, Matrix.trace_sub, Matrix.trace_sub]; ring

theorem coupled_complement_ascent_eq_diff_frobSq {n : Type*} [Fintype n] [DecidableEq n]
    (S₁ S₂ P : Matrix n n ℝ) (h1 : S₁.IsSymm) (h2 : S₂.IsSymm) (hP : P.IsSymm) :
    let D := S₁ - S₂
    let Ω := D * P - P * D
    let dP := Ω * P - P * Ω
    (dP * S₁).trace + ((-dP) * S₂).trace = ∑ i : n, ∑ j : n, (Ω i j) ^ 2 := by
  intro D Ω dP
  have hD : D.IsSymm := by change (S₁ - S₂)ᵀ = S₁ - S₂; rw [Matrix.transpose_sub, h1.eq, h2.eq]
  have hred : (dP * S₁).trace + ((-dP) * S₂).trace = (D * dP).trace := by
    rw [Matrix.neg_mul, Matrix.trace_neg, ← sub_eq_add_neg, Matrix.trace_mul_comm dP S₁,
      Matrix.trace_mul_comm dP S₂, ← Matrix.trace_sub, ← Matrix.sub_mul]
  rw [hred]; exact grassmann_first_order_ascent_eq_frobSq D P hD hP

noncomputable def multiTokenGrassmannOp {n ι : Type*} [Fintype n] [Fintype ι]
    (dx : n → ℝ) (g : ι → n → ℝ) (w : ι → ℝ) : Matrix n n ℝ :=
  ∑ m : ι, w m • symmOuterGrad dx (g m)

theorem trace_projector_multiTokenGrassmannOp {n ι : Type*} [Fintype n] [DecidableEq n] [Fintype ι]
    (P : Matrix n n ℝ) (hP : P.IsSymm) (dx : n → ℝ) (g : ι → n → ℝ) (w : ι → ℝ) :
    (P * multiTokenGrassmannOp dx g w).trace =
      ∑ m : ι, w m * ∑ i : n, g m i * (P.mulVec dx) i := by
  unfold multiTokenGrassmannOp; rw [Matrix.mul_sum, Matrix.trace_sum]
  refine Finset.sum_congr rfl fun m _ => ?_
  rw [Matrix.mul_smul, Matrix.trace_smul, smul_eq_mul, trace_projector_symmOuterGrad P hP dx (g m)]

theorem first_token_blindness_separation_witness :
    ∃ (dx : Fin 2 → ℝ) (g : Fin 2 → Fin 2 → ℝ) (P : Matrix (Fin 2) (Fin 2) ℝ),
      P.IsSymm ∧ P * P = P ∧
      symmOuterGrad dx (g 0) = 0 ∧
      0 < (P * multiTokenGrassmannOp dx g (fun _ => (1 : ℝ))).trace := by
  refine ⟨![1, 0], ![![0, 0], ![1, 0]], Matrix.diagonal ![1, 0], ?_, ?_, ?_, ?_⟩
  · change (Matrix.diagonal ![1, 0])ᵀ = Matrix.diagonal ![1, 0]; rw [Matrix.diagonal_transpose]
  · rw [Matrix.diagonal_mul_diagonal]; congr 1; ext i; fin_cases i <;> norm_num
  · ext i j; fin_cases i <;> fin_cases j <;> simp [symmOuterGrad]
  · have hP : (Matrix.diagonal ![(1 : ℝ), 0]).IsSymm := by
      change (Matrix.diagonal ![(1 : ℝ), 0])ᵀ = Matrix.diagonal ![(1 : ℝ), 0]
      rw [Matrix.diagonal_transpose]
    rw [trace_projector_multiTokenGrassmannOp _ hP]; simp [Fin.sum_univ_two, Matrix.mulVec_diagonal]

end GrassmannDisentanglement

/-! ## Part V — Cancellation Identities, Universal `StrictMono` Static-Warp `CMD` Blowup & Greedy Rescue -/

section MonotoneWarpCMDBlowupAndRescue

/-- Exact cancellation-pair identity: `∑ |μ_i| - |∑ μ_i| = 2 min(P, N)`. -/
theorem absSum_sub_abs_sum_eq_two_min {ι : Type*} (S : Finset ι) (μ : ι → ℝ) :
    (∑ i ∈ S, |μ i|) - |∑ i ∈ S, μ i| =
      2 * min (∑ i ∈ S, max (μ i) 0) (∑ i ∈ S, max (-μ i) 0) := by
  set P := ∑ i ∈ S, max (μ i) 0
  set N := ∑ i ∈ S, max (-μ i) 0
  have hA : ∑ i ∈ S, |μ i| = P + N := by
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rcases le_total 0 (μ i) with h | h
    · rw [abs_of_nonneg h, max_eq_left h, max_eq_right (by linarith)]; ring
    · rw [abs_of_nonpos h, max_eq_right h, max_eq_left (by linarith)]; ring
  have hF : ∑ i ∈ S, μ i = P - N := by
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rcases le_total 0 (μ i) with h | h
    · rw [max_eq_left h, max_eq_right (by linarith)]; ring
    · rw [max_eq_right h, max_eq_left (by linarith)]; ring
  rw [hA, hF]
  rcases le_total P N with hPN | hNP
  · rw [abs_of_nonpos (sub_nonpos.mpr hPN), min_eq_left hPN]; ring
  · rw [abs_of_nonneg (sub_nonneg.mpr hNP), min_eq_right hNP]; ring

def fanMargin {ι : Type*} (S : Finset ι) (μ : ι → ℝ) : ℝ := ∑ i ∈ S, μ i
def grossMass {ι : Type*} (S : Finset ι) (μ : ι → ℝ) : ℝ := ∑ i ∈ S, |μ i|
def posMass {ι : Type*} (S : Finset ι) (μ : ι → ℝ) : ℝ := ∑ i ∈ S, max (μ i) 0
def negMass {ι : Type*} (S : Finset ι) (μ : ι → ℝ) : ℝ := ∑ i ∈ S, max (-μ i) 0
noncomputable def kappa {ι : Type*} (S : Finset ι) (μ : ι → ℝ) : ℝ := grossMass S μ / fanMargin S μ
noncomputable def flipRadius {ι : Type*} (S : Finset ι) (μ : ι → ℝ) : ℝ := (kappa S μ)⁻¹
noncomputable def classShare {ι : Type*} (S : Finset ι) (μ : ι → ℝ) : ℝ := posMass S μ / fanMargin S μ

noncomputable def cancelFraction {ι : Type*} (S : Finset ι) (μ : ι → ℝ) : ℝ :=
  if ∑ i ∈ S, |μ i| = 0 then 0 else ((∑ i ∈ S, |μ i|) - |∑ i ∈ S, μ i|) / (∑ i ∈ S, |μ i|)

theorem cancelFraction_mem_Icc {ι : Type*} (S : Finset ι) (μ : ι → ℝ) :
    0 ≤ cancelFraction S μ ∧ cancelFraction S μ ≤ 1 := by
  unfold cancelFraction
  split_ifs with h0
  · exact ⟨le_refl 0, by norm_num⟩
  · have hAnn : 0 ≤ ∑ i ∈ S, |μ i| := Finset.sum_nonneg fun _ _ => abs_nonneg _
    have hApos : 0 < ∑ i ∈ S, |μ i| := lt_of_le_of_ne hAnn (Ne.symm h0)
    have htri : |∑ i ∈ S, μ i| ≤ ∑ i ∈ S, |μ i| := Finset.abs_sum_le_sum_abs μ S
    exact ⟨div_nonneg (sub_nonneg.mpr htri) hApos.le,
      (div_le_one hApos).mpr (by linarith [abs_nonneg (∑ i ∈ S, μ i)])⟩

private lemma posMass_sub_negMass {ι : Type*} (S : Finset ι) (μ : ι → ℝ) :
    posMass S μ - negMass S μ = fanMargin S μ := by
  unfold posMass negMass fanMargin; rw [← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rcases le_total 0 (μ i) with h | h
  · rw [max_eq_left h, max_eq_right (by linarith)]; ring
  · rw [max_eq_right h, max_eq_left (by linarith)]; ring

private lemma posMass_add_negMass {ι : Type*} (S : Finset ι) (μ : ι → ℝ) :
    posMass S μ + negMass S μ = grossMass S μ := by
  unfold posMass negMass grossMass; rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rcases le_total 0 (μ i) with h | h
  · rw [abs_of_nonneg h, max_eq_left h, max_eq_right (by linarith)]; ring
  · rw [abs_of_nonpos h, max_eq_right h, max_eq_left (by linarith)]; ring

theorem cancelFraction_eq_one_sub_flipRadius {ι : Type*} (S : Finset ι) (μ : ι → ℝ)
    (hM : 0 < fanMargin S μ) :
    cancelFraction S μ = 1 - flipRadius S μ := by
  have hM' : 0 < ∑ i ∈ S, μ i := hM
  have hGpos : 0 < grossMass S μ :=
    lt_of_lt_of_le (by rwa [abs_of_pos hM']) (Finset.abs_sum_le_sum_abs μ S)
  have hGne : ∑ i ∈ S, |μ i| ≠ 0 := hGpos.ne'
  unfold cancelFraction flipRadius kappa fanMargin grossMass
  rw [if_neg hGne, inv_div, abs_of_pos hM']
  field_simp [hGne]

theorem kappa_eq_inv_one_sub_cancelFraction {ι : Type*} (S : Finset ι) (μ : ι → ℝ)
    (hM : 0 < fanMargin S μ) :
    kappa S μ = (1 - cancelFraction S μ)⁻¹ := by
  have hfr : flipRadius S μ = 1 - cancelFraction S μ := by
    linarith [cancelFraction_eq_one_sub_flipRadius S μ hM]
  unfold flipRadius at hfr; rw [← hfr, inv_inv]

theorem cancelFraction_lt_one_of_margin_pos {ι : Type*} (S : Finset ι) (μ : ι → ℝ)
    (hM : 0 < fanMargin S μ) :
    cancelFraction S μ < 1 := by
  have hM' : 0 < ∑ i ∈ S, μ i := hM
  have hGpos : 0 < grossMass S μ :=
    lt_of_lt_of_le (by rwa [abs_of_pos hM']) (Finset.abs_sum_le_sum_abs μ S)
  have hfr : 0 < flipRadius S μ := inv_pos.mpr (div_pos hGpos hM)
  linarith [cancelFraction_eq_one_sub_flipRadius S μ hM]

theorem negMass_div_margin_eq_cancelFraction_div {ι : Type*} (S : Finset ι) (μ : ι → ℝ)
    (hM : 0 < fanMargin S μ) :
    negMass S μ / fanMargin S μ =
      cancelFraction S μ / (2 * (1 - cancelFraction S μ)) := by
  have hc1 : 1 - cancelFraction S μ ≠ 0 :=
    sub_ne_zero.mpr (ne_of_gt (cancelFraction_lt_one_of_margin_pos S μ hM))
  have hkap := kappa_eq_inv_one_sub_cancelFraction S μ hM
  have h2N : grossMass S μ - fanMargin S μ = 2 * negMass S μ := by
    linarith [posMass_sub_negMass S μ, posMass_add_negMass S μ]
  have hkap_sub : kappa S μ - 1 = 2 * (negMass S μ / fanMargin S μ) := by
    unfold kappa; have hMne : fanMargin S μ ≠ 0 := hM.ne'
    field_simp [hMne]; linarith [h2N]
  rw [hkap] at hkap_sub; field_simp [hc1] at hkap_sub ⊢; linarith

theorem classShare_eq_one_add_cancelFraction_div {ι : Type*} (S : Finset ι) (μ : ι → ℝ)
    (hM : 0 < fanMargin S μ) :
    classShare S μ = 1 + cancelFraction S μ / (2 * (1 - cancelFraction S μ)) := by
  have hsplit : classShare S μ = 1 + negMass S μ / fanMargin S μ := by
    unfold classShare; have hMne : fanMargin S μ ≠ 0 := hM.ne'
    have hPN := posMass_sub_negMass S μ; field_simp [hMne]; linarith
  rw [hsplit, negMass_div_margin_eq_cancelFraction_div S μ hM]

/-- Soft-capped inhibitory damping warp preserving positive scores and tail `[-τ, 0]`. -/
noncomputable def softCapNeg (τ β x : ℝ) : ℝ :=
  if 0 ≤ x then x else if -τ ≤ x then x else -(τ + β * (-x - τ))

theorem softCapNeg_strictMono {τ β : ℝ} (hτ : 0 ≤ τ) (hβ : 0 < β) : StrictMono (softCapNeg τ β) := by
  intro a b hab; unfold softCapNeg; split_ifs <;> nlinarith

theorem softCapNeg_abs_eq_on_tail {τ β x : ℝ} (_hτ : 0 ≤ τ) (hx : |x| ≤ τ) :
    |softCapNeg τ β x| = |x| := by
  have hlo : -τ ≤ x := (abs_le.mp hx).1
  unfold softCapNeg; by_cases h0 : 0 ≤ x <;> simp [h0, hlo]

noncomputable def posEdgeSet {ι : Type*} [DecidableEq ι] (S : Finset ι) (μ : ι → ℝ) : Finset ι :=
  letI := Classical.propDecidable; S.filter fun e => 0 < μ e

noncomputable def nonnegEdgeSet {ι : Type*} [DecidableEq ι] (S : Finset ι) (μ : ι → ℝ) : Finset ι :=
  letI := Classical.propDecidable; S.filter fun e => 0 ≤ μ e

noncomputable def negEdgeSet {ι : Type*} [DecidableEq ι] (S : Finset ι) (μ : ι → ℝ) : Finset ι :=
  letI := Classical.propDecidable; S.filter fun e => μ e < 0

/-- `A` is an upper prefix of `score` on `S`: no excluded element strictly outscores an included one. -/
def IsUpperPrefix {ι : Type*} (S : Finset ι) (score : ι → ℝ) (A : Finset ι) : Prop :=
  A ⊆ S ∧ ∀ a ∈ A, ∀ b ∈ S, score a < score b → b ∈ A

/-- Normalized additive circuit faithfulness `f(A) = (∑_{e ∈ A} μ e) / fanMargin S μ`. -/
noncomputable def additiveFaithfulness {ι : Type*} (S : Finset ι) (μ : ι → ℝ) (A : Finset ι) : ℝ :=
  (∑ e ∈ A, μ e) / fanMargin S μ

theorem strictMono_warp_strictly_separates_pos_neg {ι : Type*} [DecidableEq ι]
    (S : Finset ι) (μ : ι → ℝ) (φ : ℝ → ℝ) (hmono : StrictMono φ) (_h0 : φ 0 = 0)
    {e_pos e_neg : ι} (hpos : e_pos ∈ posEdgeSet S μ) (hneg : e_neg ∈ negEdgeSet S μ) :
    φ (μ e_neg) < φ (μ e_pos) := by
  have hp : 0 < μ e_pos := by simpa [posEdgeSet] using (Finset.mem_filter.mp hpos).2
  have hn : μ e_neg < 0 := by simpa [negEdgeSet] using (Finset.mem_filter.mp hneg).2
  exact hmono (lt_trans hn hp)

theorem strictMono_warp_upper_prefix_sum_eq_posMass {ι : Type*} [DecidableEq ι]
    (S A : Finset ι) (μ : ι → ℝ) (φ : ℝ → ℝ)
    (hmono : StrictMono φ) (_h0 : φ 0 = 0)
    (hupper : IsUpperPrefix S (fun e => φ (μ e)) A)
    (hlo : (posEdgeSet S μ).card ≤ A.card) (hhi : A.card ≤ (nonnegEdgeSet S μ).card) :
    ∑ e ∈ A, μ e = posMass S μ := by
  classical
  have hpos_sub : posEdgeSet S μ ⊆ A := by
    intro b hb; by_contra hbA
    have hbS : b ∈ S := (Finset.mem_filter.mp hb).1
    have hbpos : 0 < μ b := (Finset.mem_filter.mp hb).2
    have hsub : A ⊆ (posEdgeSet S μ).erase b := fun a ha => by
      have hne : a ≠ b := fun h => hbA (h ▸ ha)
      have hle : μ b ≤ μ a :=
        hmono.le_iff_le.mp (le_of_not_gt fun hlt => hbA (hupper.2 a ha b hbS hlt))
      exact Finset.mem_erase.mpr ⟨hne, Finset.mem_filter.mpr ⟨hupper.1 ha, lt_of_lt_of_le hbpos hle⟩⟩
    have := Finset.card_le_card hsub; have := Finset.card_erase_lt_of_mem hb; omega
  have hsub_nn : A ⊆ nonnegEdgeSet S μ := by
    intro a ha; by_contra han
    have haneg : μ a < 0 := by
      by_contra hge; exact han (Finset.mem_filter.mpr ⟨hupper.1 ha, le_of_not_gt hge⟩)
    have hsub : insert a (nonnegEdgeSet S μ) ⊆ A := fun b hb => by
      rcases Finset.mem_insert.mp hb with rfl | hbn
      · exact ha
      · exact hupper.2 a ha b (Finset.mem_filter.mp hbn).1
          (hmono (lt_of_lt_of_le haneg (Finset.mem_filter.mp hbn).2))
    have hcard := Finset.card_le_card hsub
    rw [Finset.card_insert_of_notMem han] at hcard; omega
  have hA_eq_pos : ∑ e ∈ A, μ e = ∑ e ∈ posEdgeSet S μ, μ e := by
    symm
    refine Finset.sum_subset hpos_sub fun e heA hePos => ?_
    have henn : 0 ≤ μ e := (Finset.mem_filter.mp (hsub_nn heA)).2
    have hnotpos : ¬ (0 < μ e) := fun h => hePos (Finset.mem_filter.mpr ⟨hupper.1 heA, h⟩)
    linarith
  rw [hA_eq_pos]; unfold posMass
  have hpos_eq : ∑ e ∈ posEdgeSet S μ, μ e = ∑ e ∈ posEdgeSet S μ, max (μ e) 0 :=
    Finset.sum_congr rfl fun e he => (max_eq_left (le_of_lt (Finset.mem_filter.mp he).2)).symm
  rw [hpos_eq]
  refine Finset.sum_subset (Finset.filter_subset _ S) fun e heS hePos =>
    max_eq_right (le_of_not_gt fun h => hePos (Finset.mem_filter.mpr ⟨heS, h⟩))

theorem strictMono_warp_transition_faithfulness_eq {ι : Type*} [DecidableEq ι]
    (S A : Finset ι) (μ : ι → ℝ) (φ : ℝ → ℝ)
    (hM : 0 < fanMargin S μ) (hmono : StrictMono φ) (h0 : φ 0 = 0)
    (hupper : IsUpperPrefix S (fun e => φ (μ e)) A)
    (hlo : (posEdgeSet S μ).card ≤ A.card) (hhi : A.card ≤ (nonnegEdgeSet S μ).card) :
    additiveFaithfulness S μ A = 1 + cancelFraction S μ / (2 * (1 - cancelFraction S μ)) := by
  unfold additiveFaithfulness
  rw [strictMono_warp_upper_prefix_sum_eq_posMass S A μ φ hmono h0 hupper hlo hhi]
  exact classShare_eq_one_add_cancelFraction_div S μ hM

theorem cmd_interior_node_lower_bound {n : ℕ} (x f : Fin (n + 2) → ℝ) (k : Fin n)
    (hmono : ∀ i : Fin (n + 1), x i.castSucc ≤ x i.succ) :
    ((x k.succ.succ - x k.castSucc.castSucc) / 2) * |1 - f k.castSucc.succ| ≤ cmd x f := by
  unfold cmd; rw [trapezoidIntegral_eq_node_weights x (fun j => |1 - f j|)]
  have h0 : 0 ≤ ((x 1 - x 0) / 2) * |1 - f 0| :=
    mul_nonneg (div_nonneg (by simpa using sub_nonneg.mpr (hmono 0)) (by norm_num)) (abs_nonneg _)
  have hlast :
      0 ≤ ((x (Fin.last (n + 1)) - x (Fin.last n).castSucc) / 2) * |1 - f (Fin.last (n + 1))| := by
    have hls : (Fin.last n : Fin (n + 1)).succ = Fin.last (n + 1) := by ext; simp
    exact mul_nonneg (div_nonneg (by rw [← hls]; exact sub_nonneg.mpr (hmono (Fin.last n))) (by norm_num))
      (abs_nonneg _)
  have hterm_nn : ∀ j : Fin n,
      0 ≤ ((x j.succ.succ - x j.castSucc.castSucc) / 2) * |1 - f j.castSucc.succ| := fun j => by
    have h1 := hmono j.castSucc; have h2 := hmono j.succ
    rw [show j.succ.castSucc = j.castSucc.succ by ext; simp] at h2
    exact mul_nonneg (div_nonneg (sub_nonneg.mpr (le_trans h1 h2)) (by norm_num)) (abs_nonneg _)
  have hsingle := Finset.single_le_sum (fun j _ => hterm_nn j) (Finset.mem_univ k)
  linarith

/-- **Universal `StrictMono` Static-Warp `CMD` Blowup Floor:**
Every `StrictMono` zero-fixing warp `φ` pays at least `w_k · c / (2(1 - c))` in `CMD` at the `S_+`
transition node `k`. -/
theorem strictMono_warp_transition_cmd_lower_bound {ι : Type*} [DecidableEq ι] {n : ℕ}
    (S A : Finset ι) (μ : ι → ℝ) (φ : ℝ → ℝ) (x f : Fin (n + 2) → ℝ) (k : Fin n)
    (hM : 0 < fanMargin S μ) (hmono_x : ∀ i : Fin (n + 1), x i.castSucc ≤ x i.succ)
    (hmono_φ : StrictMono φ) (h0 : φ 0 = 0)
    (hupper : IsUpperPrefix S (fun e => φ (μ e)) A)
    (hlo : (posEdgeSet S μ).card ≤ A.card) (hhi : A.card ≤ (nonnegEdgeSet S μ).card)
    (hf : f k.castSucc.succ = additiveFaithfulness S μ A) :
    ((x k.succ.succ - x k.castSucc.castSucc) / 2) *
        (cancelFraction S μ / (2 * (1 - cancelFraction S μ))) ≤ cmd x f := by
  have hfaith := strictMono_warp_transition_faithfulness_eq S A μ φ hM hmono_φ h0 hupper hlo hhi
  have hc0 : 0 ≤ cancelFraction S μ := (cancelFraction_mem_Icc S μ).1
  have hc1 : 0 < 1 - cancelFraction S μ := sub_pos.mpr (cancelFraction_lt_one_of_margin_pos S μ hM)
  have hover_nn : 0 ≤ cancelFraction S μ / (2 * (1 - cancelFraction S μ)) :=
    div_nonneg hc0 (by linarith)
  have habs : |1 - f k.castSucc.succ| = cancelFraction S μ / (2 * (1 - cancelFraction S μ)) := by
    rw [hf, hfaith]
    rw [show 1 - (1 + cancelFraction S μ / (2 * (1 - cancelFraction S μ))) =
      -(cancelFraction S μ / (2 * (1 - cancelFraction S μ))) by ring, abs_neg, abs_of_nonneg hover_nn]
  have hlb := cmd_interior_node_lower_bound x f k hmono_x
  rwa [habs] at hlb

theorem id_transition_cmd_lower_bound {ι : Type*} [DecidableEq ι] {n : ℕ}
    (S A : Finset ι) (μ : ι → ℝ) (x f : Fin (n + 2) → ℝ) (k : Fin n)
    (hM : 0 < fanMargin S μ) (hmono_x : ∀ i : Fin (n + 1), x i.castSucc ≤ x i.succ)
    (hupper : IsUpperPrefix S (fun e => id (μ e)) A)
    (hlo : (posEdgeSet S μ).card ≤ A.card) (hhi : A.card ≤ (nonnegEdgeSet S μ).card)
    (hf : f k.castSucc.succ = additiveFaithfulness S μ A) :
    ((x k.succ.succ - x k.castSucc.castSucc) / 2) *
        (cancelFraction S μ / (2 * (1 - cancelFraction S μ))) ≤ cmd x f :=
  strictMono_warp_transition_cmd_lower_bound S A μ id x f k hM hmono_x
    strictMono_id rfl hupper hlo hhi hf

theorem softCapNeg_transition_cmd_lower_bound {ι : Type*} [DecidableEq ι] {n : ℕ}
    {τ β : ℝ} (hτ : 0 ≤ τ) (hβ : 0 < β)
    (S A : Finset ι) (μ : ι → ℝ) (x f : Fin (n + 2) → ℝ) (k : Fin n)
    (hM : 0 < fanMargin S μ) (hmono_x : ∀ i : Fin (n + 1), x i.castSucc ≤ x i.succ)
    (hupper : IsUpperPrefix S (fun e => softCapNeg τ β (μ e)) A)
    (hlo : (posEdgeSet S μ).card ≤ A.card) (hhi : A.card ≤ (nonnegEdgeSet S μ).card)
    (hf : f k.castSucc.succ = additiveFaithfulness S μ A) :
    ((x k.succ.succ - x k.castSucc.castSucc) / 2) *
        (cancelFraction S μ / (2 * (1 - cancelFraction S μ))) ≤ cmd x f :=
  strictMono_warp_transition_cmd_lower_bound S A μ (softCapNeg τ β) x f k hM hmono_x
    (softCapNeg_strictMono hτ hβ) (by simp [softCapNeg]) hupper hlo hhi hf

noncomputable def cancelThreshold (w M : ℝ) : ℝ :=
  (2 * (max M 0 + 1)) / (w + 2 * (max M 0 + 1))

theorem cancelThreshold_lt_one {w : ℝ} (hw : 0 < w) (M : ℝ) : cancelThreshold w M < 1 := by
  unfold cancelThreshold
  have hM' : 0 < max M 0 + 1 := by linarith [le_max_right M 0]
  rw [div_lt_one (by linarith)]; linarith

theorem strictMono_warp_cmd_exceeds_threshold {ι : Type*} [DecidableEq ι] {n : ℕ}
    (S A : Finset ι) (μ : ι → ℝ) (φ : ℝ → ℝ) (x f : Fin (n + 2) → ℝ) (k : Fin n) (M : ℝ)
    (hM : 0 < fanMargin S μ) (hmono_x : ∀ i : Fin (n + 1), x i.castSucc ≤ x i.succ)
    (hw : x k.castSucc.castSucc < x k.succ.succ)
    (hc_ge : cancelThreshold ((x k.succ.succ - x k.castSucc.castSucc) / 2) M ≤ cancelFraction S μ)
    (hmono_φ : StrictMono φ) (h0 : φ 0 = 0)
    (hupper : IsUpperPrefix S (fun e => φ (μ e)) A)
    (hlo : (posEdgeSet S μ).card ≤ A.card) (hhi : A.card ≤ (nonnegEdgeSet S μ).card)
    (hf : f k.castSucc.succ = additiveFaithfulness S μ A) :
    M < cmd x f := by
  set w : ℝ := (x k.succ.succ - x k.castSucc.castSucc) / 2
  set c : ℝ := cancelFraction S μ
  set M' : ℝ := max M 0 + 1
  have hw_pos : 0 < w := by dsimp [w]; linarith
  have hM'_pos : 0 < M' := by dsimp [M']; linarith [le_max_right M 0]
  have h1c_pos : 0 < 1 - c := sub_pos.mpr (cancelFraction_lt_one_of_margin_pos S μ hM)
  have hcross : 2 * M' ≤ c * (w + 2 * M') := (div_le_iff₀ (by linarith)).mp hc_ge
  have hfloor_ge : M' ≤ w * (c / (2 * (1 - c))) := by
    rw [show w * (c / (2 * (1 - c))) = (w * c) / (2 * (1 - c)) by ring, le_div_iff₀ (by linarith)]
    nlinarith
  have hcmd := strictMono_warp_transition_cmd_lower_bound S A μ φ x f k hM hmono_x hmono_φ h0
    hupper hlo hhi hf
  change w * (c / (2 * (1 - c))) ≤ cmd x f at hcmd
  linarith [le_max_left M 0]

/-- Analytical divergence `w · c / (2(1 - c)) → +∞` as `c → 1⁻`. -/
theorem cmd_floor_tendsto_atTop {w : ℝ} (hw : 0 < w) :
    Filter.Tendsto (fun c : ℝ => w * (c / (2 * (1 - c))))
      (nhdsWithin 1 (Set.Iio 1)) Filter.atTop := by
  rw [Filter.tendsto_atTop]
  intro M
  filter_upwards [Ioo_mem_nhdsLT (cancelThreshold_lt_one hw M)] with c hc
  have hM'_pos : 0 < max M 0 + 1 := by linarith [le_max_right M 0]
  have h1c_pos : 0 < 1 - c := sub_pos.mpr hc.2
  have hcross : 2 * (max M 0 + 1) ≤ c * (w + 2 * (max M 0 + 1)) :=
    (div_le_iff₀ (by linarith)).mp (le_of_lt hc.1)
  have hge : max M 0 + 1 ≤ w * (c / (2 * (1 - c))) := by
    rw [show w * (c / (2 * (1 - c))) = (w * c) / (2 * (1 - c)) by ring, le_div_iff₀ (by linarith)]
    nlinarith
  linarith [le_max_left M 0]

/-! ### Sequential Greedy Margin-Tracking Rescue (`CMD ≤ B · gridWidth`, Independent of `c`) -/

theorem margin_tracking_step_bound {S T p n B : ℝ}
    (hp : 0 < p) (hn : 0 < n) (hpB : p ≤ B) (hnB : n ≤ B) (hcur : |S - T| ≤ B) :
    |(if S < T then S + p else S - n) - T| ≤ B := by
  have ⟨hlo, hhi⟩ := abs_le.mp hcur
  split_ifs <;> (rw [abs_le]; constructor <;> linarith)

noncomputable def greedyMarginTrace (T : ℝ) : ℝ → List ℝ → List ℝ → List ℝ
  | S, [], [] => [S]
  | S, p :: ps, [] => S :: greedyMarginTrace T (S + p) ps []
  | S, [], n :: ns => S :: greedyMarginTrace T (S - n) [] ns
  | S, p :: ps, n :: ns =>
      if S < T then S :: greedyMarginTrace T (S + p) ps (n :: ns)
      else S :: greedyMarginTrace T (S - n) (p :: ps) ns

theorem margin_tracking_trace_envelope (T B : ℝ) :
    ∀ (ps ns : List ℝ) (S : ℝ),
      (∀ p ∈ ps, 0 < p ∧ p ≤ B) → (∀ n ∈ ns, 0 < n ∧ n ≤ B) →
      |S - T| ≤ B → S + ps.sum - ns.sum = T →
      ∀ s ∈ greedyMarginTrace T S ps ns, |s - T| ≤ B
  | [], [], S, _, _, hcur, _, s, hs => by simp only [greedyMarginTrace, List.mem_singleton] at hs; rwa [hs]
  | p :: ps, [], S, hps, _, hcur, hcons, s, hs => by
    simp only [greedyMarginTrace, List.mem_cons] at hs
    rcases hs with rfl | htail
    · exact hcur
    · have hp := hps p List.mem_cons_self
      have hps' : ∀ q ∈ ps, 0 < q ∧ q ≤ B := fun q hq => hps q (List.mem_cons_of_mem p hq)
      have hsum_nn : 0 ≤ ps.sum := List.sum_nonneg fun q hq => (hps' q hq).1.le
      have hcons' : (S + p) + ps.sum - ([] : List ℝ).sum = T := by
        simp only [List.sum_cons, List.sum_nil] at hcons ⊢; linarith
      have hcur' : |(S + p) - T| ≤ B := by
        have hlo := (abs_le.mp hcur).1
        have hcons_s : (S + p) + ps.sum = T := by simpa using hcons'
        rw [abs_le]; constructor <;> linarith
      exact margin_tracking_trace_envelope T B ps [] (S + p) hps' (by simp) hcur' hcons' s htail
  | [], n :: ns, S, _, hns, hcur, hcons, s, hs => by
    simp only [greedyMarginTrace, List.mem_cons] at hs
    rcases hs with rfl | htail
    · exact hcur
    · have hn := hns n List.mem_cons_self
      have hns' : ∀ m ∈ ns, 0 < m ∧ m ≤ B := fun m hm => hns m (List.mem_cons_of_mem n hm)
      have hsum_nn : 0 ≤ ns.sum := List.sum_nonneg fun m hm => (hns' m hm).1.le
      have hcons' : (S - n) + ([] : List ℝ).sum - ns.sum = T := by
        simp only [List.sum_cons, List.sum_nil] at hcons ⊢; linarith
      have hcur' : |(S - n) - T| ≤ B := by
        have hhi := (abs_le.mp hcur).2
        have hcons_s : (S - n) - ns.sum = T := by simpa using hcons'
        rw [abs_le]; constructor <;> linarith
      exact margin_tracking_trace_envelope T B [] ns (S - n) (by simp) hns' hcur' hcons' s htail
  | p :: ps, n :: ns, S, hps, hns, hcur, hcons, s, hs => by
    have hp := hps p List.mem_cons_self
    have hn := hns n List.mem_cons_self
    have hps' : ∀ q ∈ ps, 0 < q ∧ q ≤ B := fun q hq => hps q (List.mem_cons_of_mem p hq)
    have hns' : ∀ m ∈ ns, 0 < m ∧ m ≤ B := fun m hm => hns m (List.mem_cons_of_mem n hm)
    unfold greedyMarginTrace at hs
    split_ifs at hs with hlt
    · simp only [List.mem_cons] at hs
      rcases hs with rfl | htail
      · exact hcur
      · have hcur' : |(S + p) - T| ≤ B := by simpa [hlt] using margin_tracking_step_bound hp.1 hn.1 hp.2 hn.2 hcur
        have hcons' : (S + p) + ps.sum - (n :: ns).sum = T := by simp only [List.sum_cons] at hcons ⊢; linarith
        exact margin_tracking_trace_envelope T B ps (n :: ns) (S + p) hps' hns hcur' hcons' s htail
    · simp only [List.mem_cons] at hs
      rcases hs with rfl | htail
      · exact hcur
      · have hcur' : |(S - n) - T| ≤ B := by simpa [hlt] using margin_tracking_step_bound hp.1 hn.1 hp.2 hn.2 hcur
        have hcons' : (S - n) + (p :: ps).sum - ns.sum = T := by simp only [List.sum_cons] at hcons ⊢; linarith
        exact margin_tracking_trace_envelope T B (p :: ps) ns (S - n) hps hns' hcur' hcons' s htail

/-- **Cancellation-Independent `greedyMarginTrace` Uniform `CMD` Ceiling (`≤ B · gridWidth`).** -/
theorem greedyMarginTrace_cmd_le {n : ℕ} (x f : Fin (n + 1) → ℝ)
    (B S : ℝ) (ps ns : List ℝ)
    (hmono_x : ∀ i : Fin n, x i.castSucc ≤ x i.succ)
    (hps : ∀ p ∈ ps, 0 < p ∧ p ≤ B) (hns : ∀ q ∈ ns, 0 < q ∧ q ≤ B)
    (hcur : |S - 1| ≤ B) (hcons : S + ps.sum - ns.sum = 1)
    (htrace : ∀ j : Fin (n + 1), f j ∈ greedyMarginTrace 1 S ps ns) :
    cmd x f ≤ B * gridWidth x := by
  have hpt : ∀ j : Fin (n + 1), |1 - f j| ≤ B := fun j => by
    rw [abs_sub_comm]
    exact margin_tracking_trace_envelope 1 B ps ns S hps hns hcur hcons (f j) (htrace j)
  unfold cmd trapezoidIntegral
  calc
    ∑ i : Fin n, (x i.succ - x i.castSucc) * ((|1 - f i.castSucc| + |1 - f i.succ|) / 2)
      ≤ ∑ i : Fin n, (x i.succ - x i.castSucc) * ((B + B) / 2) := by
        refine Finset.sum_le_sum fun i _ => ?_
        have hdx : 0 ≤ x i.succ - x i.castSucc := sub_nonneg.mpr (hmono_x i)
        exact mul_le_mul_of_nonneg_left (by linarith [hpt i.castSucc, hpt i.succ]) hdx
    _ = B * ∑ i : Fin n, (x i.succ - x i.castSucc) := by
        rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ => by ring
    _ = B * gridWidth x := by rw [sum_grid_steps x]

end MonotoneWarpCMDBlowupAndRescue

end StandaloneProofs.MechanisticInterpretability.CausalAbstractionQuotientAndCircuitFaithfulness
