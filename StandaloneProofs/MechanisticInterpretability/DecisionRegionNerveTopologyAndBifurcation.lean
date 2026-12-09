import Mathlib

/-!
# Decision-Region Nerve Topology, Bifurcation Walls, Compositional Pullback Algebra & Hadamard Margin Obstructions

Self-contained Lean 4 (`import Mathlib` only, `0 sorry`, standard axioms
`[Classical.choice, Quot.sound, propext]`) formalization uniting four foundational pillars of
decision-region topology in mechanistic interpretability:

1. **Part I — Decision-Region Nerve, Bi-Lipschitz Residual-Stack Invariance & 3-Tier Realizability
   Obstruction Ladder:**
   - Substrate-agnostic decision-region invariants (`DecisionCell`, `LabelOccurs`, `BoundaryAdjacent`,
     `CellJoined`), intermediate-value separation-wall disconnection (`separation_wall_disconnection`),
     and exact preservation under arbitrary homeomorphisms (`labelOccurs_homeomorph_iff`,
     `boundaryAdjacent_homeomorph_iff`, `cellJoined_homeomorph_iff`,
     `isPathConnected_decisionCell_homeomorph_iff`).
   - Banach contractive residual blocks `resBlock f x = x + f x` and heterogeneous stacks
     `evalResStack` induce exact topological homeomorphisms (`homeomorphOfBiLipschitz`,
     `resBlockHomeomorph`, `resBlockIterateHomeomorph`, `evalResStackHomeomorph`) preserving
     decision-region topology identically.
   - Universal path-connectedness of BOTH strict sides of every Pre-Norm linear readout in ALL bias
     regimes (`prenorm_strict_pos_isPathConnected`, `prenorm_strict_neg_isPathConnected`), paired
     with the active hyperboloid Tier-0 vs. Tier-1 separation (`prenorm_active_hyperboloid_class1_separation`:
     strictly non-convex yet path-connected, with positive apex radius and vertex curvature).
   - Tier-2 `XOR` 2-island disconnection (`xor_pos_region_disconnected`), impossibility of realization
     by any homeomorphism or contractive residual stack followed by a Pre-Norm readout
     (`xor_not_realizable_by_homeo_prenorm`, `xor_not_realizable_by_resStack_prenorm`), and exact
     2-face Harsanyi/Hodge curl `|R| = 4` forcing `L² ≥ 4` and `L∞ ≥ 1` error on every additive
     attribution (`xor_four_corner_hodge_curl_and_floors`).

2. **Part II — Certified Margin-Ball Covers, Trajectory Persistence, Morse Island-Birth Criticality
   & Explicit Safe Corridors:**
   - Lipschitz margin-ball covers (`BallCover`, `IsCertifiedCover`), the Zero-Missed-Island theorem
     (`zero_missed_island_of_finite_cover`), overlap-graph walks (`CoverWalk`,
     `certified_path_connected_of_coverWalk`), IVT separation-wall disconnection
     (`certified_separation_wall_disconnection`), and cover stability radius `η*`
     (`certified_cover_topological_stability`, `multiclass_score_perturbation_stability`).
   - Parameterized trajectory persistence (`certified_nerve_persistent_on_interval`,
     `certified_nerve_persistent_of_uniform_drift`, `multiclass_trajectory_persistent_on_interval`),
     compact-domain first-birth and extinction margin-zero necessity
     (`bifurcation_requires_margin_zero`, `island_disappearance_requires_margin_zero`,
     `multiclass_label_birth_requires_tie`), simultaneous interior Morse criticality
     (`morse_island_birth_criticality`, `morse_island_birth_time_deriv_nonneg`,
     `compact_island_birth_morse_criticality`, `linear_readout_no_interior_island_birth`), and
     explicit safe corridors for trajectories, linear weight interpolation, coordinatewise
     `Δ`-quantization, and contractive residual-block pullback (`safe_trajectory_corridor`,
     `linear_weight_interpolation_safe_corridor`, `linear_quantization_safe_corridor`,
     `resBlock_pullback_safe_corridor`).

3. **Part III — Compositional Pullback Decision Algebra, Topological Folding Necessity & Benign vs.
   Destructive Compression Dichotomy:**
   - Contravariant pullback functor `pullbackDecision F D = D ∘ F` (`pullback_functoriality_and_pushforward`,
     `separation_wall_pullback`, `pullback_lipschitz_margin_ball_sound`, `pullback_zero_missed_island`).
   - Topological folding necessity (`folding_necessary_for_disconnection`,
     `resBlock_cannot_disconnect_pathConnected_cell`, `evalResStack_cannot_disconnect_pathConnected_cell`,
     `folding_necessary_for_prenorm_disconnection`, `open_map_folding_not_bijective`,
     `closed_map_folding_not_bijective`), witnessed concretely by the 2-neuron ReLU fold
     `reluAbsFold(x) = max(0, x) + max(0, -x) = |x|` (`relu_fold_splits_connected_halfLine`).
   - Sharp behavioral-quotient compression dichotomy on finite-state deterministic transition systems
     (`benign_kernel_quotient_factorization_iff`, `benign_compression_preserves_quotient`,
     `benign_compression_optimal_cpr_cmd`, `destructive_collapse_blocks_all_decoders`,
     `destructive_collapse_blocks_causal_dynamics`, `destructive_collapse_irreversible_mib_gap`,
     `benign_vs_destructive_compression_dichotomy`), showing every destructive fiber collision forces
     an irreversible faithfulness gap `CPR ≤ W / 2`, `CMD ≥ W / 2`, `CPR + CMD = W`.

4. **Part IV — Boolean Sylvester–Hadamard Discrepancy, Monochromatic Cover, Forster Halfspace Margin
   & Low-Rank Attention Frobenius Walls:**
   - Exact orthogonality `(H_n)ᵀ H_n = 2^n I` and quadratic Parseval identity (`hadamardMat_orthogonality`,
     `hadamardMat_quad_norm_eq`).
   - Lindsey's combinatorial rectangle discrepancy bound (`lindsey_hadamard_rectangle_discrepancy`,
     `lindsey_hadamard_abs_le_sqrt`) and exponential monochromatic rectangle cover lower bound
     `2^n ≤ m` (`monochromatic_rectangle_cover_lower_bound`).
   - Forster's universal dimension-free halfspace margin ceiling `γ² ≤ 1 / 2^n` and exact tightness
     (`forster_hadamard_margin_ceiling`, `forster_hadamard_margin_tight`).
   - Exact low-rank attention `Q Kᵀ` Frobenius error floor `2^n (2^n - d_k) ≤ ‖H_n - Q Kᵀ‖_F²`
     (`hadamard_low_rank_attention_frobenius_floor`).

## Prior Art & Attribution
- **Nerve Topology, Bi-Lipschitz Residual Flows & Morse Bifurcation:** J. Leray (1945),
  *Sur la forme des espaces topologiques et sur les points fixes des représentations*, J. Math.
  Pures Appl. 24, 95–167; U. Bauer, M. Kerber, F. Roll & A. Rolle (2023), *A unified view on the
  functorial nerve theorem and its variations*, J. Eur. Math. Soc.; J. Milnor (1963), *Morse Theory*,
  Princeton Univ. Press; J. Behrmann, W. Grathwohl, R. T. Q. Chen, D. Duvenaud & J.-H. Jacobsen
  (ICML 2019), *Invertible Residual Networks*; E. Dupont, A. Doucet & Y. W. Teh (NeurIPS 2019),
  *Augmented Neural ODEs*; G. Naitzat, A. Zhitnikov & L.-H. Lim (JMLR 2020), *Topology of Deep
  Neural Networks*. Provenance: **Mechanization of Known Theorem** + **Conditional Reduction /
  Cross-Domain Bridge**.
- **Pre-Norm Readout Geometry & Additive Attribution Obstructions:** J. L. Ba, J. R. Kiros &
  G. E. Hinton (2016), *Layer Normalization*; B. Zhang & R. Sennrich (NeurIPS 2019), *Root Mean
  Square Layer Normalization*; R. Xiong et al. (ICML 2020), *On Layer Normalization in the
  Transformer Architecture*; L. S. Shapley (1953) & J. C. Harsanyi (1963) on Möbius/Harsanyi
  interaction curls. Provenance: **Exact Sharpening / Boundary Counterexample**.
- **Behavioral Quotients & Causal Abstraction Faithfulness:** E. F. Moore (1956), *Gedanken-experiments
  on sequential machines*; J. Myhill (1957) & A. Nerode (1958); A. Geiger, H. Lu, T. F. Icard &
  C. Potts (NeurIPS 2021) and A. Geiger et al. (JMLR 2025), *Causal Abstraction: A Theoretical
  Foundation for Mechanistic Interpretability*; A. Mueller et al. (ICML 2025), *MIB: A Mechanistic
  Interpretability Benchmark* (`CPR`/`CMD` circuit faithfulness). Provenance: **Conditional
  Reduction / Cross-Domain Bridge** + **Exact Sharpening / Boundary Counterexample**.
- **Sylvester–Hadamard Discrepancy, Forster Margin & Low-Rank Attention Walls:** J. H. Lindsey II
  (1964; cf. Kushilevitz & Nisan, *Communication Complexity*, Cambridge 1997); J. Forster (JCSS
  2002), *A linear lower bound on the unbounded error probabilistic communication complexity*;
  J. Alman & Z. Song (NeurIPS 2023), *Fast Attention Requires Bounded Entries*. Provenance:
  **Mechanization of Known Theorem**.

## Scope & Non-Claims
- Part I formalizes low-degree topological invariants (`LabelOccurs`, `BoundaryAdjacent`,
  `CellJoined`, `IsPathConnected`) and exact 2-face Harsanyi curl; it does not formalize higher
  homotopy groups `π_k` (`k ≥ 2`) or singular homology of arbitrary non-triangulable spaces.
  Bi-Lipschitz residual-stack invariance applies to contractive residual branches (`Lip(f) < 1`)
  on complete normed spaces.
- Part II's cover persistence and safe corridors are conditional on caller-supplied spatial and
  temporal Lipschitz constants (`L`, `L_t`) and strictly positive cover stability radius `η* > 0`.
  Morse island-birth criticality proves first-order stationarity (`M = 0`, `L = 0`, `∂_t M ≥ 0`)
  at interior first-birth points without assuming non-degeneracy of the second-order Hessian.
- Part III's benign-vs-destructive compression dichotomy applies to exact deterministic finite-state
  transition systems (`MooreMachine`) and exact zero-error causal abstractions; approximate or
  stochastic interchange accuracy (`IIA < 1`) requires separate quantitative perturbation bounds.
- Part IV applies to exact Boolean functions on the finite hypercube `Fin n → Fin 2` and real
  halfspace/low-rank matrix representations, establishing worst-case algebraic walls for the
  Sylvester–Hadamard matrix without making average-case or depth-`≥ 2` threshold-circuit claims.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.DecisionRegionNerveTopologyAndBifurcation

open scoped BigOperators Matrix
open Finset Metric Matrix

/-! ============================================================================================
    PART I: DECISION-REGION NERVE, BI-LIPSCHITZ RESIDUAL-STACK INVARIANCE & REALIZABILITY LADDER
    ============================================================================================ -/

/-! ## Section 1.1: Decision Partition, Boundary Adjacency Nerve & IVT Separation Wall -/

section DecisionNerveCore

variable {X L : Type*} [TopologicalSpace X]

/-- Decision cell `C_y = {x : X | D x = y}` of a classifier `D : X → L`. -/
def DecisionCell (D : X → L) (y : L) : Set X :=
  {x : X | D x = y}

/-- Whether label `y` is realized anywhere on `X`. -/
def LabelOccurs (D : X → L) (y : L) : Prop :=
  (DecisionCell D y).Nonempty

/-- Boundary adjacency nerve edge between labels `y₁` and `y₂`: their closed decision cells meet
(`closure C_{y₁} ∩ closure C_{y₂} ≠ ∅`). -/
def BoundaryAdjacent (D : X → L) (y₁ y₂ : L) : Prop :=
  (closure (DecisionCell D y₁) ∩ closure (DecisionCell D y₂)).Nonempty

/-- Intra-cell path-connectedness predicate: `x₁` and `x₂` are joined by a continuous path lying
entirely inside `DecisionCell D y`. -/
def CellJoined (D : X → L) (y : L) (x₁ x₂ : X) : Prop :=
  JoinedIn (DecisionCell D y) x₁ x₂

omit [TopologicalSpace X] in
theorem mem_decisionCell_iff (D : X → L) (y : L) (x : X) :
    x ∈ DecisionCell D y ↔ D x = y :=
  Iff.rfl

omit [TopologicalSpace X] in
theorem decisionCell_disjoint (D : X → L) {y₁ y₂ : L} (hne : y₁ ≠ y₂) :
    Disjoint (DecisionCell D y₁) (DecisionCell D y₂) := by
  rw [Set.disjoint_left]
  intro x h1 h2
  exact hne (h1.symm.trans h2)

omit [TopologicalSpace X] in
theorem decisionCell_iUnion_eq_univ (D : X → L) :
    (⋃ y : L, DecisionCell D y) = Set.univ := by
  ext x
  simp [DecisionCell]

theorem boundaryAdjacent_symm {D : X → L} {y₁ y₂ : L} (h : BoundaryAdjacent D y₁ y₂) :
    BoundaryAdjacent D y₂ y₁ := by
  unfold BoundaryAdjacent at h ⊢
  rwa [Set.inter_comm]

theorem boundaryAdjacent_refl_of_labelOccurs {D : X → L} {y : L} (h : LabelOccurs D y) :
    BoundaryAdjacent D y y := by
  obtain ⟨x, hx⟩ := h
  exact ⟨x, subset_closure hx, subset_closure hx⟩

theorem cellJoined_refl {D : X → L} {y : L} {x : X} (hx : x ∈ DecisionCell D y) :
    CellJoined D y x x :=
  JoinedIn.refl hx

theorem cellJoined_symm {D : X → L} {y : L} {x₁ x₂ : X} (h : CellJoined D y x₁ x₂) :
    CellJoined D y x₂ x₁ :=
  h.symm

theorem cellJoined_trans {D : X → L} {y : L} {x₁ x₂ x₃ : X}
    (h12 : CellJoined D y x₁ x₂) (h23 : CellJoined D y x₂ x₃) :
    CellJoined D y x₁ x₃ :=
  h12.trans h23

theorem isPathConnected_decisionCell_iff (D : X → L) (y : L) :
    IsPathConnected (DecisionCell D y) ↔
      LabelOccurs D y ∧ ∀ x₁ ∈ DecisionCell D y, ∀ x₂ ∈ DecisionCell D y, CellJoined D y x₁ x₂ := by
  constructor
  · rintro ⟨x₀, hx₀, hall⟩
    exact ⟨⟨x₀, hx₀⟩, fun x₁ hx₁ x₂ hx₂ => (hall hx₁).symm.trans (hall hx₂)⟩
  · rintro ⟨⟨x₀, hx₀⟩, hall⟩
    exact ⟨x₀, hx₀, fun x hx => hall x₀ hx₀ x hx⟩

/-- **IVT Certified Separation-Wall Disconnection Theorem:**
If a continuous scalar functional `φ : X → ℝ` strictly separates `x₁` and `x₂` (`φ x₁ < t < φ x₂`)
and the level wall `{x | φ x = t}` contains no point of `DecisionCell D y`, then `x₁` and `x₂`
cannot be joined by any continuous path inside `DecisionCell D y`. -/
theorem separation_wall_disconnection (D : X → L) (y : L) (φ : X → ℝ) (hφ : Continuous φ)
    (t : ℝ) {x₁ x₂ : X} (h1 : φ x₁ < t) (h2 : t < φ x₂)
    (hwall : ∀ x : X, φ x = t → D x ≠ y) :
    ¬ CellJoined D y x₁ x₂ := by
  rintro ⟨γ, hγ⟩
  let g : ℝ → ℝ := fun s => φ (γ (Set.projIcc (0 : ℝ) 1 zero_le_one s))
  have hg_cont : Continuous g := hφ.comp (γ.continuous.comp continuous_projIcc)
  have hg0 : g 0 = φ x₁ := by
    dsimp only [g]
    have hp0 : Set.projIcc (0 : ℝ) 1 zero_le_one 0 = (0 : unitInterval) := by
      ext; simp [Set.projIcc]
    rw [hp0, γ.source]
  have hg1 : g 1 = φ x₂ := by
    dsimp only [g]
    have hp1 : Set.projIcc (0 : ℝ) 1 zero_le_one 1 = (1 : unitInterval) := by
      ext; simp [Set.projIcc]
    rw [hp1, γ.target]
  have ht_mem : t ∈ Set.Icc (g 0) (g 1) := by
    rw [hg0, hg1]
    exact ⟨h1.le, h2.le⟩
  obtain ⟨s, _, hgs⟩ := intermediate_value_Icc (zero_le_one : (0 : ℝ) ≤ 1) hg_cont.continuousOn ht_mem
  have hmem_cell : γ (Set.projIcc (0 : ℝ) 1 zero_le_one s) ∈ DecisionCell D y :=
    hγ (Set.projIcc (0 : ℝ) 1 zero_le_one s)
  exact hwall (γ (Set.projIcc (0 : ℝ) 1 zero_le_one s)) hgs hmem_cell

end DecisionNerveCore

/-! ## Section 1.2: Homeomorphism & Bi-Lipschitz Residual-Stack Topological Invariance -/

section HomeomorphismInvariance

variable {X Y L : Type*} [TopologicalSpace X] [TopologicalSpace Y]

/-- Transported decision cell under a homeomorphism `e : X ≃ₜ Y`:
`DecisionCell (D ∘ e.symm) y = e '' DecisionCell D y`. -/
theorem decisionCell_comp_symm_eq_image (e : X ≃ₜ Y) (D : X → L) (y : L) :
    DecisionCell (D ∘ e.symm) y = e '' DecisionCell D y := by
  ext z
  simp only [DecisionCell, Function.comp_apply, Set.mem_setOf_eq, Set.mem_image]
  constructor
  · intro h
    exact ⟨e.symm z, h, e.apply_symm_apply z⟩
  · rintro ⟨x, hx, rfl⟩
    simpa using hx

/-- Pullback decision cell under a homeomorphism `e : X ≃ₜ Y`. -/
theorem decisionCell_comp_eq_preimage (e : X ≃ₜ Y) (D : Y → L) (y : L) :
    DecisionCell (D ∘ e) y = e ⁻¹' DecisionCell D y :=
  rfl

/-- Explicit homeomorphism between corresponding decision cells under `e : X ≃ₜ Y`. -/
def decisionCell_homeomorph_equiv (e : X ≃ₜ Y) (D : X → L) (y : L) :
    DecisionCell D y ≃ₜ DecisionCell (D ∘ e.symm) y :=
  { toFun := fun p => ⟨e p.1, by
      simp only [DecisionCell, Function.comp_apply, Set.mem_setOf_eq, Homeomorph.symm_apply_apply]
      exact p.2⟩
    invFun := fun q => ⟨e.symm q.1, q.2⟩
    left_inv := fun p => Subtype.ext (e.symm_apply_apply p.1)
    right_inv := fun q => Subtype.ext (e.apply_symm_apply q.1)
    continuous_toFun :=
      (e.continuous.comp continuous_subtype_val).subtype_mk (fun p => by
        simp only [DecisionCell, Function.comp_apply, Set.mem_setOf_eq, Homeomorph.symm_apply_apply]
        exact p.2)
    continuous_invFun :=
      (e.symm.continuous.comp continuous_subtype_val).subtype_mk (fun q => q.2) }

theorem labelOccurs_homeomorph_iff (e : X ≃ₜ Y) (D : X → L) (y : L) :
    LabelOccurs (D ∘ e.symm) y ↔ LabelOccurs D y := by
  unfold LabelOccurs
  rw [decisionCell_comp_symm_eq_image]
  exact Set.image_nonempty

/-- Exact boundary-adjacency nerve invariance under arbitrary homeomorphisms. -/
theorem boundaryAdjacent_homeomorph_iff (e : X ≃ₜ Y) (D : X → L) (y₁ y₂ : L) :
    BoundaryAdjacent (D ∘ e.symm) y₁ y₂ ↔ BoundaryAdjacent D y₁ y₂ := by
  unfold BoundaryAdjacent
  rw [decisionCell_comp_symm_eq_image, decisionCell_comp_symm_eq_image,
    ← e.image_closure, ← e.image_closure, ← Set.image_inter e.injective]
  exact Set.image_nonempty

/-- Exact intra-cell path-connectedness invariance under arbitrary homeomorphisms. -/
theorem cellJoined_homeomorph_iff (e : X ≃ₜ Y) (D : X → L) (y : L) (x₁ x₂ : X) :
    CellJoined (D ∘ e.symm) y (e x₁) (e x₂) ↔ CellJoined D y x₁ x₂ := by
  unfold CellJoined
  constructor
  · rintro ⟨γ, hγ⟩
    refine ⟨{
      toFun := fun t => e.symm (γ t)
      continuous_toFun := e.symm.continuous.comp γ.continuous
      source' := by simp
      target' := by simp }, fun t => hγ t⟩
  · rintro ⟨γ, hγ⟩
    refine ⟨γ.map e.continuous, fun t => ?_⟩
    simp only [Path.map_coe, Function.comp_apply, DecisionCell, Set.mem_setOf_eq,
      Homeomorph.symm_apply_apply]
    exact hγ t

/-- Exact cell path-connectedness invariance under arbitrary homeomorphisms. -/
theorem isPathConnected_decisionCell_homeomorph_iff (e : X ≃ₜ Y) (D : X → L) (y : L) :
    IsPathConnected (DecisionCell (D ∘ e.symm) y) ↔ IsPathConnected (DecisionCell D y) := by
  rw [decisionCell_comp_symm_eq_image]
  constructor
  · intro h
    have hback := h.image e.symm.continuous
    have himg : e.symm '' (e '' DecisionCell D y) = DecisionCell D y := by
      ext x; simp
    rwa [himg] at hback
  · intro h
    exact h.image e.continuous

/-- Exact cell disconnection invariance under arbitrary homeomorphisms. -/
theorem disconnected_decisionCell_homeomorph_iff (e : X ≃ₜ Y) (D : X → L) (y : L) :
    (∃ z₁ ∈ DecisionCell (D ∘ e.symm) y, ∃ z₂ ∈ DecisionCell (D ∘ e.symm) y,
      ¬ CellJoined (D ∘ e.symm) y z₁ z₂) ↔
    (∃ x₁ ∈ DecisionCell D y, ∃ x₂ ∈ DecisionCell D y, ¬ CellJoined D y x₁ x₂) := by
  constructor
  · rintro ⟨z₁, hz₁, z₂, hz₂, hnot⟩
    refine ⟨e.symm z₁, hz₁, e.symm z₂, hz₂, ?_⟩
    intro hj
    have h := (cellJoined_homeomorph_iff e D y (e.symm z₁) (e.symm z₂)).mpr hj
    simp only [Homeomorph.apply_symm_apply] at h
    exact hnot h
  · rintro ⟨x₁, hx₁, x₂, hx₂, hnot⟩
    refine ⟨e x₁, by simp only [DecisionCell, Function.comp_apply, Set.mem_setOf_eq,
      Homeomorph.symm_apply_apply]; exact hx₁,
      e x₂, by simp only [DecisionCell, Function.comp_apply, Set.mem_setOf_eq,
      Homeomorph.symm_apply_apply]; exact hx₂, ?_⟩
    intro hj
    exact hnot ((cellJoined_homeomorph_iff e D y x₁ x₂).mp hj)

end HomeomorphismInvariance

/-! ### Bi-Lipschitz Residual-Stack Homeomorphisms -/

section BiLipschitzResidualStacks

variable {E : Type*} [NormedAddCommGroup E]

/-- Residual block `B(x) = x + f(x)`. -/
def resBlock (f : E → E) (x : E) : E :=
  x + f x

/-- Sequential composition of a list of residual blocks `[f₁, …, f_d]`. -/
def evalResStack : List (E → E) → E → E
  | [], x => x
  | f :: fs, x => evalResStack fs (resBlock f x)

/-- Two-sided bi-Lipschitz residual envelope for any `L`-Lipschitz branch `f`. -/
theorem resBlock_bilipschitz {f : E → E} {L : ℝ}
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) (x y : E) :
    (1 - L) * ‖x - y‖ ≤ ‖resBlock f x - resBlock f y‖ ∧
      ‖resBlock f x - resBlock f y‖ ≤ (1 + L) * ‖x - y‖ := by
  have hdiff : resBlock f x - resBlock f y = (x - y) + (f x - f y) := by
    unfold resBlock; abel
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

/-- Global injectivity of contractive residual blocks (`L < 1`). -/
theorem resBlock_injective {f : E → E} {L : ℝ} (hL1 : L < 1)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) :
    Function.Injective (resBlock f) := by
  intro x y hxy
  have hlo := (resBlock_bilipschitz hLip x y).1
  rw [hxy, sub_self, norm_zero] at hlo
  have hnorm0 : ‖x - y‖ ≤ 0 := nonpos_of_mul_nonpos_right hlo (sub_pos.mpr hL1)
  exact sub_eq_zero.mp (norm_eq_zero.mp (le_antisymm hnorm0 (norm_nonneg _)))

/-- Banach fixed-point bijectivity of contractive residual blocks (`0 ≤ L < 1`) on complete spaces. -/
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
  exact ⟨x, (sub_eq_iff_eq_add.mp hx_fix).symm⟩

/-- Homogeneous depth-`d` bi-Lipschitz envelope. -/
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
        _ ≤ (1 + L) * ((1 + L) ^ k * ‖x - y‖) := mul_le_mul_of_nonneg_left ih.2 h1Lp
        _ = (1 + L) ^ (k + 1) * ‖x - y‖ := by rw [pow_succ', mul_assoc]

/-- Homogeneous depth-`d` Banach bijectivity on complete spaces. -/
theorem resBlock_iterate_bijective [CompleteSpace E] {f : E → E} {L : ℝ}
    (hL0 : 0 ≤ L) (hL1 : L < 1)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) (d : ℕ) :
    Function.Bijective ((resBlock f)^[d]) := by
  have hbij := resBlock_bijective_of_complete hL0 hL1 hLip
  induction d with
  | zero => exact Function.bijective_id
  | succ k ih => rw [Function.iterate_succ']; exact hbij.comp ih

/-- Construct a topological `Homeomorph E E` from any bijective bi-Lipschitz map `F : E → E`. -/
noncomputable def homeomorphOfBiLipschitz (F : E → E) {cLo cHi : ℝ}
    (hcLo : 0 < cLo) (hcHi : 0 ≤ cHi)
    (hbij : Function.Bijective F)
    (hbilip : ∀ x y : E, cLo * ‖x - y‖ ≤ ‖F x - F y‖ ∧ ‖F x - F y‖ ≤ cHi * ‖x - y‖) :
    E ≃ₜ E :=
  let e := Equiv.ofBijective F hbij
  { toEquiv := e
    continuous_toFun := by
      have hlip : LipschitzWith ⟨cHi, hcHi⟩ e := by
        rw [lipschitzWith_iff_dist_le_mul]
        intro x y
        rw [dist_eq_norm, dist_eq_norm]
        exact (hbilip x y).2
      exact hlip.continuous
    continuous_invFun := by
      have hlip_inv : LipschitzWith ⟨cLo⁻¹, inv_nonneg.mpr hcLo.le⟩ e.symm := by
        rw [lipschitzWith_iff_dist_le_mul]
        intro a b
        rw [dist_eq_norm, dist_eq_norm]
        change ‖e.symm a - e.symm b‖ ≤ cLo⁻¹ * ‖a - b‖
        have hlo := (hbilip (e.symm a) (e.symm b)).1
        have ha : F (e.symm a) = a := e.apply_symm_apply a
        have hb : F (e.symm b) = b := e.apply_symm_apply b
        rw [ha, hb] at hlo
        exact (le_inv_mul_iff₀ hcLo).mpr hlo
      exact hlip_inv.continuous }

@[simp] theorem homeomorphOfBiLipschitz_apply (F : E → E) {cLo cHi : ℝ}
    (hcLo : 0 < cLo) (hcHi : 0 ≤ cHi)
    (hbij : Function.Bijective F)
    (hbilip : ∀ x y : E, cLo * ‖x - y‖ ≤ ‖F x - F y‖ ∧ ‖F x - F y‖ ≤ cHi * ‖x - y‖)
    (x : E) :
    homeomorphOfBiLipschitz F hcLo hcHi hbij hbilip x = F x :=
  rfl

/-- Every contractive residual block `B(x) = x + f(x)` (`0 ≤ K < 1`) on a Banach space induces an
exact topological homeomorphism `E ≃ₜ E`. -/
noncomputable def resBlockHomeomorph [CompleteSpace E] {f : E → E} {K : ℝ}
    (hK0 : 0 ≤ K) (hK1 : K < 1)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ K * ‖x - y‖) :
    E ≃ₜ E :=
  homeomorphOfBiLipschitz (resBlock f) (sub_pos.mpr hK1) (by linarith)
    (resBlock_bijective_of_complete hK0 hK1 hLip) (resBlock_bilipschitz hLip)

/-- Every homogeneous depth-`d` contractive residual stack `B^d` on a Banach space induces an
exact topological homeomorphism `E ≃ₜ E`. -/
noncomputable def resBlockIterateHomeomorph [CompleteSpace E] {f : E → E} {K : ℝ}
    (hK0 : 0 ≤ K) (hK1 : K < 1)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ K * ‖x - y‖) (d : ℕ) :
    E ≃ₜ E :=
  homeomorphOfBiLipschitz ((resBlock f)^[d])
    (pow_pos (sub_pos.mpr hK1) d)
    (pow_nonneg (by linarith) d)
    (resBlock_iterate_bijective hK0 hK1 hLip d)
    (resBlock_iterate_bilipschitz hK0 hK1.le hLip d)

/-- Every heterogeneous depth-`d` contractive residual stack `evalResStack` on a Banach space
induces an exact topological homeomorphism `E ≃ₜ E`. -/
noncomputable def evalResStackHomeomorph [CompleteSpace E] :
    (blocks : List ((E → E) × ℝ)) →
    (∀ b ∈ blocks, 0 ≤ b.2 ∧ b.2 < 1 ∧ ∀ x y : E, ‖b.1 x - b.1 y‖ ≤ b.2 * ‖x - y‖) →
    E ≃ₜ E
  | [], _ => Homeomorph.refl E
  | b :: bs, h =>
    let hb := h b List.mem_cons_self
    (resBlockHomeomorph hb.1 hb.2.1 hb.2.2).trans
      (evalResStackHomeomorph bs (fun c hc => h c (List.mem_cons_of_mem b hc)))

theorem evalResStackHomeomorph_apply [CompleteSpace E] :
    ∀ (blocks : List ((E → E) × ℝ))
      (h : ∀ b ∈ blocks, 0 ≤ b.2 ∧ b.2 < 1 ∧ ∀ x y : E, ‖b.1 x - b.1 y‖ ≤ b.2 * ‖x - y‖)
      (x : E),
      evalResStackHomeomorph blocks h x = evalResStack (blocks.map Prod.fst) x
  | [], _, _ => rfl
  | b :: bs, h, x => by
    simp only [evalResStackHomeomorph, Homeomorph.trans_apply, List.map_cons, evalResStack]
    rw [evalResStackHomeomorph_apply bs (fun c hc => h c (List.mem_cons_of_mem b hc))]
    rfl

/-- Homogeneous residual-stack topological invariance. -/
theorem resBlock_iterate_preserves_decision_topology [CompleteSpace E] {L : Type*}
    {f : E → E} {K : ℝ} (hK0 : 0 ≤ K) (hK1 : K < 1)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ K * ‖x - y‖) (d : ℕ) (D : E → L) (y y₁ y₂ : L) :
    (LabelOccurs (D ∘ (resBlock f)^[d]) y ↔ LabelOccurs D y) ∧
    (BoundaryAdjacent (D ∘ (resBlock f)^[d]) y₁ y₂ ↔ BoundaryAdjacent D y₁ y₂) ∧
    (IsPathConnected (DecisionCell (D ∘ (resBlock f)^[d]) y) ↔ IsPathConnected (DecisionCell D y)) := by
  let e : E ≃ₜ E := (resBlockIterateHomeomorph hK0 hK1 hLip d).symm
  have hcomp : D ∘ (resBlock f)^[d] = D ∘ e.symm := rfl
  rw [hcomp]
  exact ⟨labelOccurs_homeomorph_iff e D y,
    boundaryAdjacent_homeomorph_iff e D y₁ y₂,
    isPathConnected_decisionCell_homeomorph_iff e D y⟩

/-- Heterogeneous residual-stack topological invariance. -/
theorem evalResStack_preserves_decision_topology [CompleteSpace E] {L : Type*}
    (blocks : List ((E → E) × ℝ))
    (h : ∀ b ∈ blocks, 0 ≤ b.2 ∧ b.2 < 1 ∧ ∀ x y : E, ‖b.1 x - b.1 y‖ ≤ b.2 * ‖x - y‖)
    (D : E → L) (y y₁ y₂ : L) :
    (LabelOccurs (D ∘ evalResStack (blocks.map Prod.fst)) y ↔ LabelOccurs D y) ∧
    (BoundaryAdjacent (D ∘ evalResStack (blocks.map Prod.fst)) y₁ y₂ ↔ BoundaryAdjacent D y₁ y₂) ∧
    (IsPathConnected (DecisionCell (D ∘ evalResStack (blocks.map Prod.fst)) y) ↔
      IsPathConnected (DecisionCell D y)) := by
  let e : E ≃ₜ E := (evalResStackHomeomorph blocks h).symm
  have hcomp : D ∘ evalResStack (blocks.map Prod.fst) = D ∘ e.symm := by
    funext x
    simp only [Function.comp_apply, e, Homeomorph.symm_symm, evalResStackHomeomorph_apply]
  rw [hcomp]
  exact ⟨labelOccurs_homeomorph_iff e D y,
    boundaryAdjacent_homeomorph_iff e D y₁ y₂,
    isPathConnected_decisionCell_homeomorph_iff e D y⟩

/-- Coordinatewise uniform `Δ`-quantizer on `EuclideanSpace ℝ (Fin n)`:
every coordinate rounds within half-step `|q(z)_j - z_j| ≤ Δ / 2`. -/
def IsCoordQuantizer {n : ℕ} (Δ : ℝ)
    (q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)) : Prop :=
  ∀ z : EuclideanSpace ℝ (Fin n), ∀ j : Fin n, |q z j - z j| ≤ Δ / 2

/-- Euclidean `ℓ₂` quantization error ceiling: `‖q(z) - z‖ ≤ (Δ / 2) * √n`. -/
theorem coord_quantizer_l2_error_le {n : ℕ} {Δ : ℝ} (hΔ : 0 ≤ Δ)
    {q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)} (hq : IsCoordQuantizer Δ q)
    (z : EuclideanSpace ℝ (Fin n)) :
    ‖q z - z‖ ≤ (Δ / 2) * Real.sqrt (n : ℝ) := by
  have hsq : ‖q z - z‖ ^ 2 ≤ ((Δ / 2) * Real.sqrt (n : ℝ)) ^ 2 := by
    rw [EuclideanSpace.norm_sq_eq, mul_pow, Real.sq_sqrt (Nat.cast_nonneg n)]
    calc ∑ j : Fin n, ‖(q z - z) j‖ ^ 2
        = ∑ j : Fin n, |q z j - z j| ^ 2 := by
          refine Finset.sum_congr rfl fun j _ => by simp [Real.norm_eq_abs]
      _ ≤ ∑ _j : Fin n, (Δ / 2) ^ 2 :=
          Finset.sum_le_sum fun j _ => pow_le_pow_left₀ (abs_nonneg _) (hq z j) 2
      _ = (n : ℝ) * (Δ / 2) ^ 2 := by simp [Finset.sum_const, nsmul_eq_mul]
      _ = (Δ / 2) ^ 2 * (n : ℝ) := by ring
  nlinarith [norm_nonneg (q z - z), show 0 ≤ (Δ / 2) * Real.sqrt (n : ℝ) by positivity,
    sq_nonneg ((Δ / 2) * Real.sqrt (n : ℝ) - ‖q z - z‖)]

end BiLipschitzResidualStacks

/-! ## Section 1.3: 3-Tier Substrate-Agnostic Realizability Obstruction Ladder -/

section RealizabilityLadder

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- RMSNorm scale `σ(x) = √(ε + ‖x‖² / D)`. -/
noncomputable def normScale (D eps : ℝ) (x : E) : ℝ :=
  Real.sqrt (eps + ‖x‖ ^ 2 / D)

/-- Pre-Norm linear readout `b + ⟨w, x⟩ / √(ε + ‖x‖² / D)`. -/
noncomputable def prenormRead (D eps : ℝ) (w : E) (b : ℝ) (x : E) : ℝ :=
  b + inner ℝ w x / normScale D eps x

/-- Hyperboloid apex radius `|b| √(ε D) / √(D ‖w‖² - b²)` of an active biased Pre-Norm boundary. -/
noncomputable def apexRadius (D eps : ℝ) (w : E) (b : ℝ) : ℝ :=
  |b| * Real.sqrt (eps * D) / Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)

/-- Hyperboloid vertex normal curvature `|b| / √(ε D (D ‖w‖² - b²))`. -/
noncomputable def vertexCurvature (D eps : ℝ) (w : E) (b : ℝ) : ℝ :=
  |b| / Real.sqrt (eps * D * (D * ‖w‖ ^ 2 - b ^ 2))

omit [InnerProductSpace ℝ E] in
theorem normScale_pos {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x : E) :
    0 < normScale D eps x :=
  Real.sqrt_pos.mpr (by positivity)

omit [InnerProductSpace ℝ E] in
theorem normScale_sq {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps) (x : E) :
    (normScale D eps x) ^ 2 = eps + ‖x‖ ^ 2 / D :=
  Real.sq_sqrt (by positivity)

/-- `x ↦ σ(x) = √(ε + ‖x‖² / D)` is convex on every real inner-product space `E`. -/
theorem normScale_convex {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps) :
    ConvexOn ℝ Set.univ (normScale (E := E) D eps) := by
  refine ⟨convex_univ, fun x _ y _ α β hα hβ hαβ => ?_⟩
  change normScale D eps (α • x + β • y) ≤ α * normScale D eps x + β * normScale D eps y
  set sx := normScale D eps x
  set sy := normScale D eps y
  have hsx0 : 0 ≤ sx := Real.sqrt_nonneg _
  have hsy0 : 0 ≤ sy := Real.sqrt_nonneg _
  have hsx2 : sx ^ 2 = eps + ‖x‖ ^ 2 / D := normScale_sq hD heps x
  have hsy2 : sy ^ 2 = eps + ‖y‖ ^ 2 / D := normScale_sq hD heps y
  have hcs : eps + ‖x‖ * ‖y‖ / D ≤ sx * sy := by
    have hdiff : (sx * sy) ^ 2 - (eps + ‖x‖ * ‖y‖ / D) ^ 2 = (eps / D) * (‖x‖ - ‖y‖) ^ 2 := by
      rw [mul_pow, hsx2, hsy2]; field_simp [hD.ne']; ring
    nlinarith [div_nonneg heps hD.le, sq_nonneg (‖x‖ - ‖y‖),
      show 0 ≤ eps + ‖x‖ * ‖y‖ / D by positivity, mul_nonneg hsx0 hsy0,
      sq_nonneg (sx * sy - (eps + ‖x‖ * ‖y‖ / D))]
  have htri : ‖α • x + β • y‖ ≤ α * ‖x‖ + β * ‖y‖ := by
    simpa [norm_smul, Real.norm_eq_abs, abs_of_nonneg hα, abs_of_nonneg hβ] using
      norm_add_le (α • x) (β • y)
  have hdiv : ‖α • x + β • y‖ ^ 2 / D ≤ (α * ‖x‖ + β * ‖y‖) ^ 2 / D :=
    div_le_div_of_nonneg_right (pow_le_pow_left₀ (norm_nonneg _) htri 2) hD.le
  have hexpand : eps + (α * ‖x‖ + β * ‖y‖) ^ 2 / D =
      α ^ 2 * sx ^ 2 + β ^ 2 * sy ^ 2 + 2 * α * β * (eps + ‖x‖ * ‖y‖ / D) := by
    have he1 : eps = (α + β) ^ 2 * eps := by rw [hαβ]; ring
    rw [hsx2, hsy2]
    calc eps + (α * ‖x‖ + β * ‖y‖) ^ 2 / D
        = (α + β) ^ 2 * eps + (α * ‖x‖ + β * ‖y‖) ^ 2 / D := by rw [← he1]
      _ = α ^ 2 * (eps + ‖x‖ ^ 2 / D) + β ^ 2 * (eps + ‖y‖ ^ 2 / D) +
          2 * α * β * (eps + ‖x‖ * ‖y‖ / D) := by field_simp [hD.ne']; ring
  unfold normScale; rw [Real.sqrt_le_iff]
  exact ⟨add_nonneg (mul_nonneg hα hsx0) (mul_nonneg hβ hsy0), by nlinarith [mul_nonneg hα hβ]⟩

/-- Every nonempty convex decision cell is path-connected. -/
theorem convex_cell_isPathConnected {L : Type*} {D : E → L} {y : L}
    (hconv : Convex ℝ (DecisionCell D y)) (hne : LabelOccurs D y) :
    IsPathConnected (DecisionCell D y) :=
  hconv.isPathConnected hne

/-- Any non-convex segment flip certifies `¬ Convex ℝ (DecisionCell D y)`. -/
theorem not_convex_cell_of_midpoint_witness {L : Type*} {D : E → L} {y : L}
    {x₁ x₂ : E} {t : ℝ} (ht0 : 0 ≤ t) (ht1 : t ≤ 1)
    (hx₁ : x₁ ∈ DecisionCell D y) (hx₂ : x₂ ∈ DecisionCell D y)
    (hflip : (1 - t) • x₁ + t • x₂ ∉ DecisionCell D y) :
    ¬ Convex ℝ (DecisionCell D y) := by
  intro hconv
  exact hflip (hconv hx₁ hx₂ (sub_nonneg.mpr ht1) ht0 (by ring))

/-- Any disconnected pair certifies both non-path-connectedness and non-convexity. -/
theorem not_convex_cell_of_disconnected {L : Type*} {D : E → L} {y : L}
    {x₁ x₂ : E} (hx₁ : x₁ ∈ DecisionCell D y) (hx₂ : x₂ ∈ DecisionCell D y)
    (hdisc : ¬ CellJoined D y x₁ x₂) :
    ¬ IsPathConnected (DecisionCell D y) ∧ ¬ Convex ℝ (DecisionCell D y) := by
  have hnotpc : ¬ IsPathConnected (DecisionCell D y) := by
    intro hpc
    exact hdisc (((isPathConnected_decisionCell_iff D y).mp hpc).2 x₁ hx₁ x₂ hx₂)
  exact ⟨hnotpc, fun hconv => hnotpc (hconv.isPathConnected ⟨x₁, hx₁⟩)⟩

/-- Homeomorphism-invariant convex-readout obstruction for disconnected decision cells. -/
theorem not_homeo_convex_realizable_of_disconnected {L : Type*} {D : E → L} {y : L}
    {x₁ x₂ : E} (hx₁ : x₁ ∈ DecisionCell D y) (hx₂ : x₂ ∈ DecisionCell D y)
    (hdisc : ¬ CellJoined D y x₁ x₂) (e : E ≃ₜ E) :
    ¬ Convex ℝ (DecisionCell (D ∘ e.symm) y) := by
  intro hconv
  have hne : LabelOccurs (D ∘ e.symm) y := (labelOccurs_homeomorph_iff e D y).mpr ⟨x₁, hx₁⟩
  have hpc' : IsPathConnected (DecisionCell (D ∘ e.symm) y) := hconv.isPathConnected hne
  have hpc : IsPathConnected (DecisionCell D y) :=
    (isPathConnected_decisionCell_homeomorph_iff e D y).mp hpc'
  exact (not_convex_cell_of_disconnected hx₁ hx₂ hdisc).1 hpc

/-- For nonpositive bias `b ≤ 0`, the strict Pre-Norm positive region is convex. -/
theorem prenorm_strict_pos_convex_of_nonpos_bias {D eps b : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps) (hb : b ≤ 0) :
    Convex ℝ {x : E | 0 < prenormRead D eps w b x} := by
  intro x hx y hy α β hα hβ hαβ
  have hiff : ∀ z : E, 0 < prenormRead D eps w b z ↔
      (-b) * normScale D eps z < inner ℝ w z := by
    intro z
    have hσ : 0 < normScale D eps z := normScale_pos hD heps z
    unfold prenormRead
    constructor
    · intro h
      have h1 : -b < inner ℝ w z / normScale D eps z := by linarith
      exact (lt_div_iff₀ hσ).mp h1
    · intro h
      have h1 : -b < inner ℝ w z / normScale D eps z := (lt_div_iff₀ hσ).mpr h
      linarith
  have hx' := (hiff x).mp hx
  have hy' := (hiff y).mp hy
  rw [Set.mem_setOf_eq, hiff]
  have hσ_conv : normScale D eps (α • x + β • y) ≤ α * normScale D eps x + β * normScale D eps y :=
    (normScale_convex (E := E) hD heps.le).2 (Set.mem_univ x) (Set.mem_univ y) hα hβ hαβ
  have hnb : 0 ≤ -b := neg_nonneg.mpr hb
  have h1 : (-b) * normScale D eps (α • x + β • y) ≤
      α * ((-b) * normScale D eps x) + β * ((-b) * normScale D eps y) := by
    calc (-b) * normScale D eps (α • x + β • y)
        ≤ (-b) * (α * normScale D eps x + β * normScale D eps y) :=
          mul_le_mul_of_nonneg_left hσ_conv hnb
      _ = α * ((-b) * normScale D eps x) + β * ((-b) * normScale D eps y) := by ring
  have hinner : inner ℝ w (α • x + β • y) = α * inner ℝ w x + β * inner ℝ w y := by
    rw [inner_add_right, real_inner_smul_right, real_inner_smul_right]
  rw [hinner]
  rcases eq_or_lt_of_le hα with rfl | hαp
  · have hβ1 : β = 1 := by linarith
    subst hβ1
    linarith
  · exact lt_of_le_of_lt h1 (add_lt_add_of_lt_of_le (mul_lt_mul_of_pos_left hx' hαp)
      (mul_le_mul_of_nonneg_left hy'.le hβ))

/-- Positive-ray invariance of active biased Pre-Norm regions (`b > 0`). -/
theorem prenorm_pos_ray_invariant {D eps b : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps) (hb : 0 < b)
    {x : E} (hx : 0 < prenormRead D eps w b x) {t : ℝ} (ht : 0 ≤ t) :
    0 < prenormRead D eps w b (x + t • w) := by
  have hσx : 0 < normScale D eps x := normScale_pos hD heps x
  have hσxt : 0 < normScale D eps (x + t • w) := normScale_pos hD heps (x + t • w)
  have hinner_xt : inner ℝ w (x + t • w) = inner ℝ w x + t * ‖w‖ ^ 2 := by
    rw [inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq]
  by_cases hnonneg : 0 ≤ inner ℝ w (x + t • w)
  · unfold prenormRead
    have hdiv : 0 ≤ inner ℝ w (x + t • w) / normScale D eps (x + t • w) :=
      div_nonneg hnonneg hσxt.le
    linarith
  · have hneg_xt : inner ℝ w (x + t • w) < 0 := not_le.mp hnonneg
    have hneg_x : inner ℝ w x < 0 := by nlinarith [sq_nonneg ‖w‖]
    by_cases hsat : ‖w‖ * Real.sqrt D ≤ b
    · have hcs : |inner ℝ w (x + t • w)| ≤ ‖w‖ * ‖x + t • w‖ := abs_real_inner_le_norm w _
      have hb2 : ‖w‖ ^ 2 * D ≤ b ^ 2 := by
        have h1 : (‖w‖ * Real.sqrt D) ^ 2 ≤ b ^ 2 := pow_le_pow_left₀ (by positivity) hsat 2
        rwa [mul_pow, Real.sq_sqrt hD.le] at h1
      have hσ2 : (normScale D eps (x + t • w)) ^ 2 = eps + ‖x + t • w‖ ^ 2 / D :=
        normScale_sq hD heps.le (x + t • w)
      have hsq_lt : (‖w‖ * ‖x + t • w‖) ^ 2 < (b * normScale D eps (x + t • w)) ^ 2 := by
        rw [mul_pow, mul_pow, hσ2]
        have hdiv : ‖w‖ ^ 2 * ‖x + t • w‖ ^ 2 ≤ b ^ 2 * (‖x + t • w‖ ^ 2 / D) := by
          rw [mul_div_assoc', le_div_iff₀ hD]
          have : ‖w‖ ^ 2 * ‖x + t • w‖ ^ 2 * D = (‖w‖ ^ 2 * D) * ‖x + t • w‖ ^ 2 := by ring
          rw [this]
          exact mul_le_mul_of_nonneg_right hb2 (sq_nonneg _)
        nlinarith [mul_pos (sq_pos_of_pos hb) heps]
      have hlt_abs : |inner ℝ w (x + t • w)| < b * normScale D eps (x + t • w) := by
        have hlt_n : ‖w‖ * ‖x + t • w‖ < b * normScale D eps (x + t • w) := by
          nlinarith [show 0 ≤ ‖w‖ * ‖x + t • w‖ by positivity,
            show 0 ≤ b * normScale D eps (x + t • w) by positivity,
            sq_nonneg (b * normScale D eps (x + t • w) - ‖w‖ * ‖x + t • w‖)]
        exact lt_of_le_of_lt hcs hlt_n
      have hneg_lt : -(b * normScale D eps (x + t • w)) < inner ℝ w (x + t • w) := by
        linarith [neg_abs_le (inner ℝ w (x + t • w))]
      unfold prenormRead
      have hdiv : -b < inner ℝ w (x + t • w) / normScale D eps (x + t • w) :=
        (lt_div_iff₀ hσxt).mpr (by linarith)
      linarith
    · have hact : b < ‖w‖ * Real.sqrt D := not_le.mp hsat
      have hcoef : 0 < D * ‖w‖ ^ 2 - b ^ 2 := by
        have h1 : b ^ 2 < (‖w‖ * Real.sqrt D) ^ 2 := by nlinarith [Real.sqrt_nonneg D]
        rw [mul_pow, Real.sq_sqrt hD.le] at h1
        linarith
      have hσx2 : (normScale D eps x) ^ 2 = eps + ‖x‖ ^ 2 / D := normScale_sq hD heps.le x
      have hσxt2 : (normScale D eps (x + t • w)) ^ 2 = eps + ‖x + t • w‖ ^ 2 / D :=
        normScale_sq hD heps.le (x + t • w)
      have hx_mul : -(b * normScale D eps x) < inner ℝ w x := by
        unfold prenormRead at hx
        have h1 : -b < inner ℝ w x / normScale D eps x := by linarith
        have h2 := (lt_div_iff₀ hσx).mp h1
        linarith
      have hx_sq : D * (inner ℝ w x) ^ 2 - b ^ 2 * ‖x‖ ^ 2 < D * eps * b ^ 2 := by
        have hlt1 : (-inner ℝ w x) ^ 2 < (b * normScale D eps x) ^ 2 := by
          nlinarith [mul_pos hb hσx]
        rw [neg_sq, mul_pow, hσx2] at hlt1
        have hmul := mul_lt_mul_of_pos_left hlt1 hD
        have hclean : D * (b ^ 2 * (eps + ‖x‖ ^ 2 / D)) = D * eps * b ^ 2 + b ^ 2 * ‖x‖ ^ 2 := by
          field_simp [hD.ne']
        rw [hclean] at hmul
        linarith
      have hnorm_diff : ‖x + t • w‖ ^ 2 - ‖x‖ ^ 2 = t * (2 * inner ℝ w x + t * ‖w‖ ^ 2) := by
        rw [norm_add_sq_real, norm_smul, Real.norm_eq_abs, abs_of_nonneg ht,
          real_inner_smul_right, real_inner_comm]
        ring
      have hinner_diff : (inner ℝ w (x + t • w)) ^ 2 - (inner ℝ w x) ^ 2 =
          ‖w‖ ^ 2 * (t * (2 * inner ℝ w x + t * ‖w‖ ^ 2)) := by
        rw [hinner_xt]; ring
      have hdelta : (D * (inner ℝ w (x + t • w)) ^ 2 - b ^ 2 * ‖x + t • w‖ ^ 2) -
          (D * (inner ℝ w x) ^ 2 - b ^ 2 * ‖x‖ ^ 2) =
          (D * ‖w‖ ^ 2 - b ^ 2) * (t * (2 * inner ℝ w x + t * ‖w‖ ^ 2)) := by
        linear_combination D * hinner_diff - b ^ 2 * hnorm_diff
      have hfactor : 2 * inner ℝ w x + t * ‖w‖ ^ 2 < 0 := by linarith
      have hnonpos : (D * ‖w‖ ^ 2 - b ^ 2) * (t * (2 * inner ℝ w x + t * ‖w‖ ^ 2)) ≤ 0 :=
        mul_nonpos_of_nonneg_of_nonpos hcoef.le (mul_nonpos_of_nonneg_of_nonpos ht hfactor.le)
      have hxt_sq : (inner ℝ w (x + t • w)) ^ 2 < (b * normScale D eps (x + t • w)) ^ 2 := by
        have h1 : D * (inner ℝ w (x + t • w)) ^ 2 < D * (b ^ 2 * (eps + ‖x + t • w‖ ^ 2 / D)) := by
          have hclean : D * (b ^ 2 * (eps + ‖x + t • w‖ ^ 2 / D)) =
              D * eps * b ^ 2 + b ^ 2 * ‖x + t • w‖ ^ 2 := by
            field_simp [hD.ne']
          rw [hclean]
          linarith
        have h2 := lt_of_mul_lt_mul_left h1 hD.le
        rwa [mul_pow, hσxt2]
      have hxt_mul : -(b * normScale D eps (x + t • w)) < inner ℝ w (x + t • w) := by
        nlinarith [mul_pos hb hσxt,
          sq_nonneg (b * normScale D eps (x + t • w) + inner ℝ w (x + t • w))]
      unfold prenormRead
      have hdiv : -b < inner ℝ w (x + t • w) / normScale D eps (x + t • w) :=
        (lt_div_iff₀ hσxt).mpr (by linarith)
      linarith

/-- **Universal Path-Connectedness of Pre-Norm Positive Regions (All Bias Regimes):**
For every `D > 0`, `ε > 0`, `w ≠ 0`, and every `b ∈ ℝ` (whether `b ≤ 0`, active curved hyperboloid
`0 < b < ‖w‖ √D`, or saturated `‖w‖ √D ≤ b`), `{x : E | 0 < prenormRead D eps w b x}` is always
path-connected whenever nonempty. -/
theorem prenorm_strict_pos_isPathConnected {D eps b : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps) (hw : w ≠ 0)
    (hne : {x : E | 0 < prenormRead D eps w b x}.Nonempty) :
    IsPathConnected {x : E | 0 < prenormRead D eps w b x} := by
  rcases le_or_gt b 0 with hb | hb
  · exact (prenorm_strict_pos_convex_of_nonpos_bias hD heps hb).isPathConnected hne
  · obtain ⟨x₀, hx₀⟩ := hne
    refine ⟨x₀, hx₀, fun x hx => ?_⟩
    have hwn2 : 0 < ‖w‖ ^ 2 := sq_pos_of_pos (norm_pos_iff.mpr hw)
    let t₀ : ℝ := max 0 (-inner ℝ w x₀ / ‖w‖ ^ 2)
    let t₁ : ℝ := max 0 (-inner ℝ w x / ‖w‖ ^ 2)
    let y₀ : E := x₀ + t₀ • w
    let y₁ : E := x + t₁ • w
    have hjoin1 : JoinedIn {z : E | 0 < prenormRead D eps w b z} x₀ y₀ := by
      refine ⟨{
        toFun := fun s => x₀ + ((s : ℝ) * t₀) • w
        continuous_toFun := continuous_const.add
          (((continuous_subtype_val.mul continuous_const).smul continuous_const))
        source' := by simp
        target' := by simp [y₀] }, fun s => ?_⟩
      exact prenorm_pos_ray_invariant hD heps hb hx₀ (mul_nonneg s.2.1 (le_max_left 0 _))
    have hjoin3 : JoinedIn {z : E | 0 < prenormRead D eps w b z} x y₁ := by
      refine ⟨{
        toFun := fun s => x + ((s : ℝ) * t₁) • w
        continuous_toFun := continuous_const.add
          (((continuous_subtype_val.mul continuous_const).smul continuous_const))
        source' := by simp
        target' := by simp [y₁] }, fun s => ?_⟩
      exact prenorm_pos_ray_invariant hD heps hb hx (mul_nonneg s.2.1 (le_max_left 0 _))
    have hy₀_nn : 0 ≤ inner ℝ w y₀ := by
      dsimp only [y₀, t₀]
      rw [inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq]
      have hmul := mul_le_mul_of_nonneg_right (le_max_right (0 : ℝ) (-inner ℝ w x₀ / ‖w‖ ^ 2)) hwn2.le
      rw [div_mul_cancel₀ _ hwn2.ne'] at hmul
      linarith
    have hy₁_nn : 0 ≤ inner ℝ w y₁ := by
      dsimp only [y₁, t₁]
      rw [inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq]
      have hmul := mul_le_mul_of_nonneg_right (le_max_right (0 : ℝ) (-inner ℝ w x / ‖w‖ ^ 2)) hwn2.le
      rw [div_mul_cancel₀ _ hwn2.ne'] at hmul
      linarith
    have hjoin2 : JoinedIn {z : E | 0 < prenormRead D eps w b z} y₀ y₁ := by
      refine ⟨{
        toFun := fun s => (1 - (s : ℝ)) • y₀ + (s : ℝ) • y₁
        continuous_toFun := ((continuous_const.sub continuous_subtype_val).smul continuous_const).add
          (continuous_subtype_val.smul continuous_const)
        source' := by simp
        target' := by simp }, fun s => ?_⟩
      change 0 < b + inner ℝ w ((1 - (s : ℝ)) • y₀ + (s : ℝ) • y₁) /
        normScale D eps ((1 - (s : ℝ)) • y₀ + (s : ℝ) • y₁)
      have hinner_nn : 0 ≤ inner ℝ w ((1 - (s : ℝ)) • y₀ + (s : ℝ) • y₁) := by
        rw [inner_add_right, real_inner_smul_right, real_inner_smul_right]
        exact add_nonneg (mul_nonneg (sub_nonneg.mpr s.2.2) hy₀_nn) (mul_nonneg s.2.1 hy₁_nn)
      have hdiv_nn : 0 ≤ inner ℝ w ((1 - (s : ℝ)) • y₀ + (s : ℝ) • y₁) /
          normScale D eps ((1 - (s : ℝ)) • y₀ + (s : ℝ) • y₁) :=
        div_nonneg hinner_nn (normScale_pos hD heps _).le
      linarith
    exact (hjoin1.trans hjoin2).trans hjoin3.symm

/-- Universal path-connectedness of Pre-Norm negative regions in all bias regimes. -/
theorem prenorm_strict_neg_isPathConnected {D eps b : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps) (hw : w ≠ 0)
    (hne : {x : E | prenormRead D eps w b x < 0}.Nonempty) :
    IsPathConnected {x : E | prenormRead D eps w b x < 0} := by
  have hset : {x : E | prenormRead D eps w b x < 0} =
      {x : E | 0 < prenormRead D eps (-w) (-b) x} := by
    ext x
    simp only [Set.mem_setOf_eq]
    unfold prenormRead
    rw [inner_neg_left, neg_div]
    constructor <;> intro h <;> linarith
  rw [hset] at hne ⊢
  exact prenorm_strict_pos_isPathConnected hD heps (neg_ne_zero.mpr hw) hne

/-- Orthogonal-energy midpoint flip witnessing strict non-convexity of active biased Pre-Norm
regions (`0 < b < ‖w‖ √D`) in any dimension `≥ 2`. -/
theorem prenorm_midpoint_flips_of_pos_bias {D eps b : ℝ} {w u : E}
    (hD : 0 < D) (heps : 0 < eps) (hb0 : 0 < b) (hb : b < ‖w‖ * Real.sqrt D)
    (hu : ‖u‖ = 1) (hwu : inner ℝ w u = 0) :
    ∃ x₁ x₂ : E,
      0 < prenormRead D eps w b x₁ ∧
      0 < prenormRead D eps w b x₂ ∧
      prenormRead D eps w b ((1 / 2 : ℝ) • x₁ + (1 / 2 : ℝ) • x₂) < 0 := by
  have hA : 0 < ‖w‖ := pos_of_mul_pos_left (lt_trans hb0 hb) (Real.sqrt_pos.mpr hD).le
  obtain ⟨e, he_def⟩ : ∃ e : E, e = ‖w‖⁻¹ • w := ⟨_, rfl⟩
  have he : ‖e‖ = 1 := by
    rw [he_def, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hA), inv_mul_cancel₀ hA.ne']
  have heu : inner ℝ e u = 0 := by
    rw [he_def, real_inner_smul_left, hwu, mul_zero]
  have hwe : ∀ z : E, inner ℝ w z = ‖w‖ * inner ℝ e z := fun z => by
    rw [he_def, real_inner_smul_left, ← mul_assoc, mul_inv_cancel₀ hA.ne', one_mul]
  have hgap : 0 < ‖w‖ ^ 2 - b ^ 2 / D := by
    have hsq : b ^ 2 < (‖w‖ * Real.sqrt D) ^ 2 := by nlinarith
    rw [mul_pow, Real.sq_sqrt hD.le] at hsq
    rwa [sub_pos, div_lt_iff₀ hD]
  let t : ℝ := Real.sqrt (b ^ 2 * eps / (‖w‖ ^ 2 - b ^ 2 / D) + 1)
  have ht_pos : 0 < t := Real.sqrt_pos.mpr (by positivity)
  have ht_sq : t ^ 2 = b ^ 2 * eps / (‖w‖ ^ 2 - b ^ 2 / D) + 1 := Real.sq_sqrt (by positivity)
  let s : ℝ := ‖w‖ * t * Real.sqrt D / b + 1
  have hs_pos : 0 < s := by positivity
  let x₁ : E := (-t) • e + s • u
  let x₂ : E := (-t) • e + (-s) • u
  have hmid : (1 / 2 : ℝ) • x₁ + (1 / 2 : ℝ) • x₂ = (-t) • e := by
    dsimp [x₁, x₂]; simp only [smul_add, smul_smul]
    calc ((1 / 2 : ℝ) * -t) • e + ((1 / 2 : ℝ) * s) • u +
          (((1 / 2 : ℝ) * -t) • e + ((1 / 2 : ℝ) * -s) • u)
        = (((1 / 2 : ℝ) * -t) + ((1 / 2 : ℝ) * -t)) • e +
          (((1 / 2 : ℝ) * s) + ((1 / 2 : ℝ) * -s)) • u := by rw [add_smul, add_smul]; abel
      _ = (-t) • e := by
          rw [show (1 / 2 : ℝ) * -t + (1 / 2 : ℝ) * -t = -t by ring,
              show (1 / 2 : ℝ) * s + (1 / 2 : ℝ) * -s = 0 by ring, zero_smul, add_zero]
  have hnorm_orth : ∀ c : ℝ, ‖(-t) • e + c • u‖ ^ 2 = t ^ 2 + c ^ 2 := fun c => by
    rw [norm_add_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
      he, hu, mul_one, mul_one, sq_abs, sq_abs, real_inner_smul_left, real_inner_smul_right, heu]; ring
  have hinner_orth : ∀ c : ℝ, inner ℝ e ((-t) • e + c • u) = -t := fun c => by
    rw [inner_add_right, real_inner_smul_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq, he, heu]; ring
  have hpos_end : ∀ c : ℝ, c ^ 2 = s ^ 2 → 0 < prenormRead D eps w b ((-t) • e + c • u) := fun c hc2 => by
    unfold prenormRead normScale; rw [hwe, hinner_orth c, hnorm_orth c, hc2]
    have hrad : 0 < eps + (t ^ 2 + s ^ 2) / D := by positivity
    have hden : 0 < Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) := Real.sqrt_pos.mpr hrad
    have hbs_gt : ‖w‖ * t * Real.sqrt D < b * s := by
      have := (div_lt_iff₀ hb0).mp (show ‖w‖ * t * Real.sqrt D / b < s by dsimp [s]; linarith); linarith
    have hsq_lt : (‖w‖ * t) ^ 2 < (b * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)) ^ 2 := by
      have h1 : (‖w‖ * t * Real.sqrt D) ^ 2 < (b * s) ^ 2 := by
        nlinarith [mul_pos (mul_pos hA ht_pos) (Real.sqrt_pos.mpr hD), mul_pos hb0 hs_pos]
      rw [mul_pow, Real.sq_sqrt hD.le] at h1
      have h2 : (‖w‖ * t) ^ 2 < b ^ 2 * (s ^ 2 / D) := by rw [mul_div_assoc', lt_div_iff₀ hD]; nlinarith
      rw [mul_pow b, Real.sq_sqrt hrad.le]
      nlinarith [show 0 < b ^ 2 * (eps + t ^ 2 / D) by positivity,
        show b ^ 2 * (eps + (t ^ 2 + s ^ 2) / D) = b ^ 2 * (eps + t ^ 2 / D) + b ^ 2 * (s ^ 2 / D) by ring]
    have hlt_b : ‖w‖ * t < b * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) := by
      nlinarith [mul_pos hA ht_pos, mul_pos hb0 hden]
    have hdiv := (div_lt_iff₀ hden).mpr hlt_b
    rw [show ‖w‖ * -t / Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) =
      -(‖w‖ * t / Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)) by ring]; linarith
  have hneg_mid : prenormRead D eps w b ((-t) • e) < 0 := by
    unfold prenormRead normScale
    rw [hwe, real_inner_smul_right, real_inner_self_eq_norm_sq, he,
      norm_smul, Real.norm_eq_abs, he, mul_one, sq_abs]
    have hrad : 0 < eps + (-t) ^ 2 / D := by positivity
    have hden : 0 < Real.sqrt (eps + (-t) ^ 2 / D) := Real.sqrt_pos.mpr hrad
    have hsq_gt : (b * Real.sqrt (eps + (-t) ^ 2 / D)) ^ 2 < (‖w‖ * t) ^ 2 := by
      have h1 : b ^ 2 * eps < (‖w‖ ^ 2 - b ^ 2 / D) * t ^ 2 := by
        rw [ht_sq, mul_add, mul_div_cancel₀ _ hgap.ne', mul_one]; linarith
      rw [mul_pow, Real.sq_sqrt hrad.le, show (-t) ^ 2 = t ^ 2 by ring]
      nlinarith [show (‖w‖ ^ 2 - b ^ 2 / D) * t ^ 2 = (‖w‖ * t) ^ 2 - b ^ 2 * (t ^ 2 / D) by ring]
    have hgt_b : b * Real.sqrt (eps + (-t) ^ 2 / D) < ‖w‖ * t := by
      nlinarith [mul_pos hA ht_pos, mul_pos hb0 hden]
    have hdiv := (lt_div_iff₀ hden).mpr hgt_b
    rw [show ‖w‖ * (-t * 1 ^ 2) / Real.sqrt (eps + (-t) ^ 2 / D) =
      -(‖w‖ * t / Real.sqrt (eps + (-t) ^ 2 / D)) by ring]; linarith
  exact ⟨x₁, x₂, hpos_end s rfl, hpos_end (-s) (by ring), hmid ▸ hneg_mid⟩

/-- **Tier-0 vs. Tier-1 Separation (Active Biased Pre-Norm Hyperboloid):**
In dimension `≥ 2` (`w ⊥ u`, `‖u‖ = 1`) with active bias `0 < b < ‖w‖ √D`, the Pre-Norm active
region `{x | 0 < prenormRead D eps w b x}` is strictly non-convex yet strictly path-connected,
with strictly positive `apexRadius` and `vertexCurvature`. -/
theorem prenorm_active_hyperboloid_class1_separation {D eps b : ℝ} {w u : E}
    (hD : 0 < D) (heps : 0 < eps) (hb0 : 0 < b) (hb : b < ‖w‖ * Real.sqrt D)
    (hu : ‖u‖ = 1) (hwu : inner ℝ w u = 0) :
    ¬ Convex ℝ {x : E | 0 < prenormRead D eps w b x} ∧
    IsPathConnected {x : E | 0 < prenormRead D eps w b x} ∧
    0 < apexRadius D eps w b ∧
    0 < vertexCurvature D eps w b := by
  have hwn_pos : 0 < ‖w‖ := pos_of_mul_pos_left (lt_trans hb0 hb) (Real.sqrt_pos.mpr hD).le
  have hw0 : w ≠ 0 := norm_ne_zero_iff.mp hwn_pos.ne'
  have hnotconv : ¬ Convex ℝ {x : E | 0 < prenormRead D eps w b x} := by
    intro hconv
    obtain ⟨x₁, x₂, h1, h2, hmid⟩ := prenorm_midpoint_flips_of_pos_bias hD heps hb0 hb hu hwu
    exact not_lt_of_gt (hconv h1 h2 (by norm_num) (by norm_num) (by norm_num)) hmid
  have hne : {x : E | 0 < prenormRead D eps w b x}.Nonempty :=
    ⟨0, by simp [prenormRead, hb0]⟩
  have hdenom : 0 < D * ‖w‖ ^ 2 - b ^ 2 := by
    have hsq : b ^ 2 < (‖w‖ * Real.sqrt D) ^ 2 := by nlinarith [Real.sqrt_nonneg D]
    rw [mul_pow, Real.sq_sqrt hD.le] at hsq
    linarith
  have hapex : 0 < apexRadius D eps w b := by
    unfold apexRadius
    exact div_pos (mul_pos (abs_pos.mpr hb0.ne') (Real.sqrt_pos.mpr (mul_pos heps hD)))
      (Real.sqrt_pos.mpr hdenom)
  have hcurv : 0 < vertexCurvature D eps w b := by
    unfold vertexCurvature
    exact div_pos (abs_pos.mpr hb0.ne')
      (Real.sqrt_pos.mpr (mul_pos (mul_pos heps hD) hdenom))
  exact ⟨hnotconv, prenorm_strict_pos_isPathConnected hD heps hw0 hne, hapex, hcurv⟩

/-! ### Tier 2: Disconnected 2-Island `XOR` & Exact 2-Face Harsanyi/Hodge Curl Floors -/

/-- Canonical 2-D `XOR` quadrant classifier on `ℝ²`: `true` on strict quadrants I & III
(`x₀ · x₁ > 0`), `false` elsewhere. -/
noncomputable def xorClassifier (x : EuclideanSpace ℝ (Fin 2)) : Bool :=
  decide (0 < x.ofLp 0 * x.ofLp 1)

/-- Explicit 4-corner points of the unit square `{±1}² ⊆ ℝ²`. -/
noncomputable def xorCorner (b₀ b₁ : Bool) : EuclideanSpace ℝ (Fin 2) :=
  WithLp.toLp 2 (fun i : Fin 2 =>
    if i = 0 then (if b₀ then (1 : ℝ) else -1) else (if b₁ then (1 : ℝ) else -1))

theorem xor_corners_mem :
    xorCorner true true ∈ DecisionCell xorClassifier true ∧
    xorCorner false false ∈ DecisionCell xorClassifier true ∧
    xorCorner true false ∈ DecisionCell xorClassifier false ∧
    xorCorner false true ∈ DecisionCell xorClassifier false := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> simp [DecisionCell, xorClassifier, xorCorner]

/-- The two positive quadrants of `xorClassifier` are disconnected across the axis wall `x₀ = 0`. -/
theorem xor_pos_region_disconnected :
    ¬ CellJoined xorClassifier true (xorCorner false false) (xorCorner true true) ∧
    ¬ IsPathConnected (DecisionCell xorClassifier true) := by
  have hdisc : ¬ CellJoined xorClassifier true (xorCorner false false) (xorCorner true true) := by
    refine separation_wall_disconnection xorClassifier true
      (fun x : EuclideanSpace ℝ (Fin 2) => x.ofLp 0)
      (PiLp.continuous_apply 2 (fun _ : Fin 2 => ℝ) 0) 0 ?_ ?_ ?_
    · simp [xorCorner]
    · simp [xorCorner]
    · intro x hx0; simp [xorClassifier, hx0]
  have hcm := xor_corners_mem
  exact ⟨hdisc, (not_convex_cell_of_disconnected hcm.2.1 hcm.1 hdisc).1⟩

/-- **Tier-2 Absolute Topological Realizability Obstruction (`XOR` vs. Any Homeomorphic Pre-Norm):**
No homeomorphism `e : ℝ² ≃ₜ ℝ²` composed with any Pre-Norm linear readout `(D, ε, w, b)` can
realize the 2-island `XOR` positive region. -/
theorem xor_not_realizable_by_homeo_prenorm (D eps b : ℝ) (w : EuclideanSpace ℝ (Fin 2))
    (e : EuclideanSpace ℝ (Fin 2) ≃ₜ EuclideanSpace ℝ (Fin 2))
    (hD : 0 < D) (heps : 0 < eps) (hw : w ≠ 0) :
    DecisionCell xorClassifier true ≠
      {x : EuclideanSpace ℝ (Fin 2) | 0 < prenormRead D eps w b (e x)} := by
  intro heq
  have hne_pre : {y : EuclideanSpace ℝ (Fin 2) | 0 < prenormRead D eps w b y}.Nonempty := by
    refine ⟨e (xorCorner true true), ?_⟩
    have hmem : xorCorner true true ∈ DecisionCell xorClassifier true := xor_corners_mem.1
    rw [heq] at hmem
    exact hmem
  have hpc_target : IsPathConnected {y : EuclideanSpace ℝ (Fin 2) | 0 < prenormRead D eps w b y} :=
    prenorm_strict_pos_isPathConnected hD heps hw hne_pre
  have hpre_eq : {x : EuclideanSpace ℝ (Fin 2) | 0 < prenormRead D eps w b (e x)} =
      e.symm '' {y : EuclideanSpace ℝ (Fin 2) | 0 < prenormRead D eps w b y} := by
    ext x
    simp only [Set.mem_setOf_eq, Set.mem_image]
    constructor
    · intro h; exact ⟨e x, h, e.symm_apply_apply x⟩
    · rintro ⟨y, hy, rfl⟩; simpa using hy
  have hpc_xor : IsPathConnected (DecisionCell xorClassifier true) := by
    rw [heq, hpre_eq]
    exact hpc_target.image e.symm.continuous
  exact xor_pos_region_disconnected.2 hpc_xor

/-- **Corollary — Impossibility for Any Contractive Residual Stack + Pre-Norm Readout:**
No heterogeneous contractive residual stack `evalResStack` followed by any Pre-Norm readout can
realize the 2-island `XOR` decision region. -/
theorem xor_not_realizable_by_resStack_prenorm
    (blocks : List ((EuclideanSpace ℝ (Fin 2) → EuclideanSpace ℝ (Fin 2)) × ℝ))
    (hblocks : ∀ b ∈ blocks, 0 ≤ b.2 ∧ b.2 < 1 ∧
      ∀ x y : EuclideanSpace ℝ (Fin 2), ‖b.1 x - b.1 y‖ ≤ b.2 * ‖x - y‖)
    (D eps b : ℝ) (w : EuclideanSpace ℝ (Fin 2))
    (hD : 0 < D) (heps : 0 < eps) (hw : w ≠ 0) :
    DecisionCell xorClassifier true ≠
      {x : EuclideanSpace ℝ (Fin 2) |
        0 < prenormRead D eps w b (evalResStack (blocks.map Prod.fst) x)} := by
  let e := evalResStackHomeomorph blocks hblocks
  have hfn : ∀ x, evalResStack (blocks.map Prod.fst) x = e x :=
    fun x => (evalResStackHomeomorph_apply blocks hblocks x).symm
  simp_rw [hfn]
  exact xor_not_realizable_by_homeo_prenorm D eps b w e hD heps hw

/-- 2-face Harsanyi/Hodge interaction curl of a set function `f : Finset ι → ℝ`. -/
def twoFaceCurl {ι : Type*} [DecidableEq ι] (f : Finset ι → ℝ) (S : Finset ι) (x y : ι) : ℝ :=
  f (insert x (insert y S)) - f (insert x S) - f (insert y S) + f S

/-- Additive set function `g(U) = c + ∑_{k ∈ U} a_k`. -/
def IsAdditiveSetFn {ι : Type*} (g : Finset ι → ℝ) : Prop :=
  ∃ (c : ℝ) (a : ι → ℝ), ∀ U : Finset ι, g U = c + ∑ k ∈ U, a k

/-- Exact `L²` and `L∞` additive-attribution impossibility floors on any disjoint 2-face. -/
theorem additive_attribution_twoFace_floors {ι : Type*} [DecidableEq ι]
    (f : Finset ι → ℝ) (c : ℝ) (a : ι → ℝ)
    (S : Finset ι) (x y : ι) (hx : x ∉ S) (hy : y ∉ S) (hxy : x ≠ y) :
    let R := twoFaceCurl f S x y
    let g : Finset ι → ℝ := fun U => c + ∑ k ∈ U, a k
    R ^ 2 / 4 ≤
      (f S - g S) ^ 2 + (f (insert y S) - g (insert y S)) ^ 2 +
      (f (insert x S) - g (insert x S)) ^ 2 +
      (f (insert x (insert y S)) - g (insert x (insert y S))) ^ 2 ∧
    ∃ U ∈ ({S, insert y S, insert x S, insert x (insert y S)} : Finset (Finset ι)),
      |R| / 4 ≤ |f U - g U| := by
  dsimp only
  set R := twoFaceCurl f S x y
  let g : Finset ι → ℝ := fun U => c + ∑ k ∈ U, a k
  have hx_ins : x ∉ insert y S := by simp [Finset.mem_insert, hxy, hx]
  have hg_curl : g (insert x (insert y S)) - g (insert x S) - g (insert y S) + g S = 0 := by
    simp only [g, Finset.sum_insert hx_ins, Finset.sum_insert hx, Finset.sum_insert hy]; ring
  set e00 := f S - g S
  set e01 := f (insert y S) - g (insert y S)
  set e10 := f (insert x S) - g (insert x S)
  set e11 := f (insert x (insert y S)) - g (insert x (insert y S))
  have hR : R = e11 - e10 - e01 + e00 := by
    dsimp only [R, twoFaceCurl, e00, e01, e10, e11]; linarith
  refine ⟨?_, ?_⟩
  · rw [hR]
    nlinarith [sq_nonneg (e11 + e10), sq_nonneg (e11 + e01), sq_nonneg (e11 - e00),
      sq_nonneg (e10 - e01), sq_nonneg (e10 + e00), sq_nonneg (e01 + e00)]
  · have htri : |R| ≤ |e11| + |e10| + |e01| + |e00| := by
      rw [hR]
      calc |e11 - e10 - e01 + e00|
          ≤ |e11 - e10 - e01| + |e00| := abs_add_le _ _
        _ ≤ |e11 - e10| + |e01| + |e00| := by linarith [abs_sub (e11 - e10) e01]
        _ ≤ |e11| + |e10| + |e01| + |e00| := by linarith [abs_sub e11 e10]
    by_contra hall
    push Not at hall
    have h00 : |e00| < |R| / 4 := hall S (by simp)
    have h01 : |e01| < |R| / 4 := hall (insert y S) (by simp)
    have h10 : |e10| < |R| / 4 := hall (insert x S) (by simp)
    have h11 : |e11| < |R| / 4 := hall (insert x (insert y S)) (by simp)
    linarith

/-- 4-corner signed readout `±1` of `xorClassifier` as a 2-site intervention function. -/
noncomputable def xorSetFn (S : Finset (Fin 2)) : ℝ :=
  if xorClassifier (xorCorner (0 ∈ S) (1 ∈ S)) then 1 else -1

/-- **Exact 2-Face Harsanyi/Hodge Curl `|R| = 4` & Additive Attribution Floors for `XOR`:**
Every additive attribution `g` on the 2-face incurs squared error `≥ 4` and worst-corner error
`≥ 1`. -/
theorem xor_four_corner_hodge_curl_and_floors :
    twoFaceCurl xorSetFn ∅ (0 : Fin 2) (1 : Fin 2) = 4 ∧
    ¬ IsAdditiveSetFn xorSetFn ∧
    (∀ g : Finset (Fin 2) → ℝ, IsAdditiveSetFn g →
      (4 : ℝ) ≤ (xorSetFn ∅ - g ∅) ^ 2 + (xorSetFn {1} - g {1}) ^ 2 +
        (xorSetFn {0} - g {0}) ^ 2 + (xorSetFn {0, 1} - g {0, 1}) ^ 2) ∧
    (∀ g : Finset (Fin 2) → ℝ, IsAdditiveSetFn g →
      ∃ U ∈ ({∅, {1}, {0}, {0, 1}} : Finset (Finset (Fin 2))),
        (1 : ℝ) ≤ |xorSetFn U - g U|) := by
  have h00 : xorSetFn ∅ = 1 := by
    unfold xorSetFn; simp [show xorClassifier (xorCorner false false) = true from xor_corners_mem.2.1]
  have h10 : xorSetFn {0} = -1 := by
    unfold xorSetFn; simp [show xorClassifier (xorCorner true false) = false from xor_corners_mem.2.2.1]
  have h01 : xorSetFn {1} = -1 := by
    unfold xorSetFn; simp [show xorClassifier (xorCorner false true) = false from xor_corners_mem.2.2.2]
  have h11 : xorSetFn {0, 1} = 1 := by
    unfold xorSetFn; simp [show xorClassifier (xorCorner true true) = true from xor_corners_mem.1]
  have hins : (insert (0 : Fin 2) (insert (1 : Fin 2) (∅ : Finset (Fin 2)))) = {0, 1} := rfl
  have h0s : (insert (0 : Fin 2) (∅ : Finset (Fin 2))) = {0} := rfl
  have h1s : (insert (1 : Fin 2) (∅ : Finset (Fin 2))) = {1} := rfl
  have hcurl : twoFaceCurl xorSetFn ∅ (0 : Fin 2) (1 : Fin 2) = 4 := by
    unfold twoFaceCurl
    rw [hins, h0s, h1s, h11, h10, h01, h00]
    norm_num
  have hne01 : (0 : Fin 2) ≠ (1 : Fin 2) := by decide
  have hnotadd : ¬ IsAdditiveSetFn xorSetFn := by
    rintro ⟨c, a, hadd⟩
    have hl2 := (additive_attribution_twoFace_floors xorSetFn c a ∅ 0 1
      (by simp) (by simp) hne01).1
    dsimp only at hl2
    rw [hcurl, hins, h0s, h1s, ← hadd ∅, ← hadd {1}, ← hadd {0}, ← hadd {0, 1}] at hl2
    norm_num at hl2
  refine ⟨hcurl, hnotadd, fun g ⟨c, a, hg_eq⟩ => ?_, fun g ⟨c, a, hg_eq⟩ => ?_⟩
  · have hl2 := (additive_attribution_twoFace_floors xorSetFn c a ∅ 0 1
      (by simp) (by simp) hne01).1
    dsimp only at hl2
    rw [hcurl, hins, h0s, h1s] at hl2
    rw [hg_eq ∅, hg_eq {1}, hg_eq {0}, hg_eq {0, 1}]
    norm_num at hl2 ⊢
    exact hl2
  · have hlinf := (additive_attribution_twoFace_floors xorSetFn c a ∅ 0 1
      (by simp) (by simp) hne01).2
    dsimp only at hlinf
    rw [hcurl] at hlinf
    obtain ⟨U, hU, hge⟩ := hlinf
    refine ⟨U, by simpa using hU, ?_⟩
    rw [hg_eq U]
    norm_num at hge
    exact hge

end RealizabilityLadder

/-! ============================================================================================
    PART II: CERTIFIED MARGIN-BALL COVERS, TRAJECTORY PERSISTENCE, MORSE CRITICALITY & CORRIDORS
    ============================================================================================ -/

/-! ## Section 2.1: Certified Margin-Ball Covers, Overlap-Graph Nerve & Stability Radius `η*` -/

section CertifiedCoverCore

variable {E Y I : Type*} [NormedAddCommGroup E]

/-- Multi-class strict winner predicate: `s y x` strictly beats every rival `j ≠ y`. -/
def IsStrictWinner (s : Y → E → ℝ) (y : Y) (x : E) : Prop :=
  ∀ j : Y, j ≠ y → s j x < s y x

/-- Multi-class winner margin `min_{j ≠ y} (s_y(x) - s_j(x))`. -/
noncomputable def winnerMargin [Fintype Y] [DecidableEq Y]
    (s : Y → E → ℝ) (y : Y) (hy : (Finset.univ.erase y).Nonempty) (x : E) : ℝ :=
  (Finset.univ.erase y).inf' hy (fun j => s y x - s j x)

/-- A labeled family of closed metric balls indexed by `I`. -/
structure BallCover (E : Type*) [NormedAddCommGroup E] (Y I : Type*) where
  center : I → E
  radius : I → ℝ
  label : I → Y

/-- A finite subcollection `S : Finset I` of `C` is a certified cover of domain `K` for classifier
`D` if `K` is covered by the closed balls in `S` and every ball is monochromatic with its label. -/
def IsCertifiedCover (D : E → Y) (K : Set E) (S : Finset I) (C : BallCover E Y I) : Prop :=
  (K ⊆ ⋃ i ∈ S, Metric.closedBall (C.center i) (C.radius i)) ∧
    (∀ i ∈ S, Metric.closedBall (C.center i) (C.radius i) ⊆ DecisionCell D (C.label i))

/-- Cover overlap-graph adjacency: two balls in `S` share a label and have nonempty intersection. -/
def OverlapAdj (C : BallCover E Y I) (S : Finset I) (i j : I) : Prop :=
  i ∈ S ∧ j ∈ S ∧ C.label i = C.label j ∧
    (Metric.closedBall (C.center i) (C.radius i) ∩
      Metric.closedBall (C.center j) (C.radius j)).Nonempty

/-- Finite walk in the cover overlap graph on `S`. -/
inductive CoverWalk (C : BallCover E Y I) (S : Finset I) : I → I → Prop
  | refl {i : I} (hi : i ∈ S) : CoverWalk C S i i
  | step {i j k : I} (hadj : OverlapAdj C S i j) (hrest : CoverWalk C S j k) :
      CoverWalk C S i k

/-- Per-ball certified Lipschitz margin slack `M_i(c_i) - L r_i`. -/
def ballSlack (M : I → E → ℝ) (L : ℝ) (C : BallCover E Y I) (i : I) : ℝ :=
  M i (C.center i) - L * C.radius i

/-- Topological perturbation stability radius `η* = min_{i ∈ S} (M_i(c_i) - L r_i)`. -/
noncomputable def coverStabilityRadius (M : I → E → ℝ) (L : ℝ) (C : BallCover E Y I)
    (S : Finset I) (hS : S.Nonempty) : ℝ :=
  S.inf' hS (ballSlack M L C)

theorem lipschitz_margin_ball_slack {M : E → ℝ} {L r : ℝ} {x₀ : E}
    (hL : 0 ≤ L) (hLip : ∀ x y : E, |M x - M y| ≤ L * ‖x - y‖) :
    ∀ x ∈ Metric.closedBall x₀ r, |M x - M x₀| ≤ L * r ∧ M x₀ - L * r ≤ M x := fun x hx => by
  rw [Metric.mem_closedBall, dist_eq_norm] at hx
  have hdev := le_trans (hLip x x₀) (mul_le_mul_of_nonneg_left hx hL)
  exact ⟨hdev, by linarith [(abs_le.mp hdev).1]⟩

theorem lipschitz_margin_ball_slack_and_pos {M : E → ℝ} {L r : ℝ} {x₀ : E}
    (hL : 0 ≤ L) (hLip : ∀ x y : E, |M x - M y| ≤ L * ‖x - y‖)
    (hcert : L * r < M x₀) :
    ∀ x ∈ Metric.closedBall x₀ r, M x₀ - L * r ≤ M x ∧ 0 < M x := fun x hx =>
  let hsl := (lipschitz_margin_ball_slack hL hLip x hx).2
  ⟨hsl, by linarith⟩

theorem lipschitz_cover_isCertifiedCover {D : E → Y} {K : Set E} {S : Finset I}
    {C : BallCover E Y I} (M : I → E → ℝ) {L : ℝ} (hL : 0 ≤ L)
    (hcov : K ⊆ ⋃ i ∈ S, Metric.closedBall (C.center i) (C.radius i))
    (hLip : ∀ i ∈ S, ∀ x y : E, |M i x - M i y| ≤ L * ‖x - y‖)
    (hD : ∀ i ∈ S, ∀ x : E, 0 < M i x → D x = C.label i)
    (hmargin : ∀ i ∈ S, L * C.radius i < M i (C.center i)) :
    IsCertifiedCover D K S C :=
  ⟨hcov, fun i hi x hx => hD i hi x (lipschitz_margin_ball_slack_and_pos hL (hLip i hi) (hmargin i hi) x hx).2⟩

/-- **Zero-Missed-Island Theorem:** every `x ∈ K` lies in some certified ball `i ∈ S` with
`D x = C.label i`. -/
theorem zero_missed_island_of_finite_cover {D : E → Y} {K : Set E} {S : Finset I}
    {C : BallCover E Y I} (hcert : IsCertifiedCover D K S C) :
    ∀ x ∈ K, ∃ i ∈ S, x ∈ Metric.closedBall (C.center i) (C.radius i) ∧ D x = C.label i := fun x hx => by
  have hmem := hcert.1 hx; simp only [Set.mem_iUnion, exists_prop] at hmem
  rcases hmem with ⟨i, hi, hball⟩; exact ⟨i, hi, hball, hcert.2 i hi hball⟩

theorem coverStabilityRadius_le_ballSlack (M : I → E → ℝ) (L : ℝ) (C : BallCover E Y I)
    (S : Finset I) (hS : S.Nonempty) {i : I} (hi : i ∈ S) :
    coverStabilityRadius M L C S hS ≤ ballSlack M L C i :=
  Finset.inf'_le (ballSlack M L C) hi

omit [NormedAddCommGroup E] in
theorem multiclass_winnerMargin_pos_iff [Fintype Y] [DecidableEq Y]
    (s : Y → E → ℝ) (y : Y) (hy : (Finset.univ.erase y).Nonempty) (x : E) :
    0 < winnerMargin s y hy x ↔ IsStrictWinner s y x := by
  unfold winnerMargin IsStrictWinner; rw [Finset.lt_inf'_iff]
  exact ⟨fun h j hj => by linarith [h j (Finset.mem_erase.mpr ⟨hj, Finset.mem_univ j⟩)],
    fun h j hj => by linarith [h j (Finset.mem_erase.mp hj).1]⟩

theorem multiclass_winnerMargin_lipschitz [Fintype Y] [DecidableEq Y]
    (s : Y → E → ℝ) (y : Y) (hy : (Finset.univ.erase y).Nonempty) {L_s : ℝ}
    (hLip : ∀ c : Y, ∀ x₁ x₂ : E, |s c x₁ - s c x₂| ≤ L_s * ‖x₁ - x₂‖) :
    ∀ x₁ x₂ : E, |winnerMargin s y hy x₁ - winnerMargin s y hy x₂| ≤ (2 * L_s) * ‖x₁ - x₂‖ := by
  have hone : ∀ a b : E, winnerMargin s y hy a - winnerMargin s y hy b ≤ (2 * L_s) * ‖a - b‖ := fun a b => by
    obtain ⟨j₀, hj₀, hmin⟩ := Finset.exists_mem_eq_inf' hy (fun j => s y b - s j b)
    have hle_a : winnerMargin s y hy a ≤ s y a - s j₀ a :=
      Finset.inf'_le (fun j => s y a - s j a) hj₀
    have hwb : winnerMargin s y hy b = s y b - s j₀ b := hmin
    linarith [(abs_le.mp (hLip y a b)).2, (abs_le.mp (hLip j₀ a b)).1]
  intro x₁ x₂; rw [abs_le]
  have h2 := hone x₂ x₁; rw [norm_sub_rev] at h2
  exact ⟨by linarith, hone x₁ x₂⟩

theorem joinedIn_closedBall [NormedSpace ℝ E] (c : E) (r : ℝ) {x₁ x₂ : E}
    (hx₁ : x₁ ∈ Metric.closedBall c r) (hx₂ : x₂ ∈ Metric.closedBall c r) :
    JoinedIn (Metric.closedBall c r) x₁ x₂ :=
  ((convex_closedBall c r).isPathConnected ⟨x₁, hx₁⟩).joinedIn x₁ hx₁ x₂ hx₂

theorem certified_path_connected_of_coverWalk [NormedSpace ℝ E] {D : E → Y} {C : BallCover E Y I}
    {S : Finset I}
    (hsound : ∀ k ∈ S, Metric.closedBall (C.center k) (C.radius k) ⊆ DecisionCell D (C.label k))
    {i j : I} (hwalk : CoverWalk C S i j) :
    ∀ {x₁ x₂ : E},
      x₁ ∈ Metric.closedBall (C.center i) (C.radius i) →
      x₂ ∈ Metric.closedBall (C.center j) (C.radius j) →
      JoinedIn (DecisionCell D (C.label i)) x₁ x₂ := by
  induction hwalk with
  | refl hi => intro x₁ x₂ hx₁ hx₂; exact (joinedIn_closedBall _ _ hx₁ hx₂).mono (hsound _ hi)
  | @step i j k hadj _ ih =>
    intro x₁ x₂ hx₁ hx₂; rcases hadj.2.2.2 with ⟨p, hpi, hpj⟩
    exact ((joinedIn_closedBall _ _ hx₁ hpi).mono (hsound i hadj.1)).trans
      (hadj.2.2.1 ▸ ih hpj hx₂)

theorem certified_separation_wall_disconnection {D : E → Y} {y : Y} {K : Set E} {W : Finset I}
    {C : BallCover E Y I} (φ : E → ℝ) (hφ : Continuous φ) {t : ℝ} {x₁ x₂ : E}
    (h1 : φ x₁ < t) (h2 : t < φ x₂)
    (hwall : ∀ x ∈ K, φ x = t → ∃ i ∈ W, x ∈ Metric.closedBall (C.center i) (C.radius i))
    (hsound : ∀ i ∈ W, Metric.closedBall (C.center i) (C.radius i) ⊆ DecisionCell D (C.label i))
    (hdiff : ∀ i ∈ W, C.label i ≠ y) :
    ¬ JoinedIn (DecisionCell D y ∩ K) x₁ x₂ := by
  rintro ⟨γ, hγ⟩
  let g : ℝ → ℝ := fun s => φ (γ (Set.projIcc (0 : ℝ) 1 zero_le_one s))
  have hg0 : g 0 = φ x₁ := by
    dsimp only [g]; rw [Set.projIcc_left (a := (0 : ℝ)) (b := 1) zero_le_one]; exact congrArg φ γ.source
  have hg1 : g 1 = φ x₂ := by
    dsimp only [g]; rw [Set.projIcc_right (a := (0 : ℝ)) (b := 1) zero_le_one]; exact congrArg φ γ.target
  have hg_cont : ContinuousOn g (Set.Icc 0 1) :=
    (hφ.comp (γ.continuous.comp continuous_projIcc)).continuousOn
  rcases intermediate_value_Icc (zero_le_one : (0 : ℝ) ≤ 1) hg_cont
    (⟨by linarith, by linarith⟩ : t ∈ Set.Icc (g 0) (g 1)) with ⟨s, _, hgs⟩
  let u : unitInterval := Set.projIcc (0 : ℝ) 1 zero_le_one s
  rcases hwall (γ u) (hγ u).2 hgs with ⟨i, hi, hball⟩
  exact hdiff i hi ((hsound i hi hball).symm.trans (hγ u).1)

theorem perturbed_ball_margin_pos {M M' : I → E → ℝ} {C : BallCover E Y I}
    {S : Finset I} (hS : S.Nonempty) {L : ℝ} (hL : 0 ≤ L)
    (hLip : ∀ i ∈ S, ∀ x y : E, |M i x - M i y| ≤ L * ‖x - y‖)
    (hpert : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      |M' i x - M i x| < coverStabilityRadius M L C S hS) :
    ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), 0 < M' i x := fun i hi x hx => by
  have hslack := lipschitz_margin_ball_slack hL (hLip i hi) x hx
  have hη_le : coverStabilityRadius M L C S hS ≤ M i (C.center i) - L * C.radius i :=
    coverStabilityRadius_le_ballSlack M L C S hS hi
  linarith [(abs_lt.mp (hpert i hi x hx)).1]

/-- **Master Topological Stability Theorem (`η*`):** any perturbation within `η*` preserves the
certified cover, zero missed islands, overlap-graph walks, and separation walls. -/
theorem certified_cover_topological_stability [NormedSpace ℝ E]
    {M M' : I → E → ℝ} {D' : E → Y} {K : Set E} {C : BallCover E Y I}
    {S : Finset I} (hS : S.Nonempty) {L : ℝ} (hL : 0 ≤ L)
    (hcov : K ⊆ ⋃ i ∈ S, Metric.closedBall (C.center i) (C.radius i))
    (hLip : ∀ i ∈ S, ∀ x y : E, |M i x - M i y| ≤ L * ‖x - y‖)
    (hD' : ∀ i ∈ S, ∀ x : E, 0 < M' i x → D' x = C.label i)
    (hpert : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      |M' i x - M i x| < coverStabilityRadius M L C S hS) :
    IsCertifiedCover D' K S C ∧
      (∀ x ∈ K, ∃ i ∈ S, x ∈ Metric.closedBall (C.center i) (C.radius i) ∧ D' x = C.label i) ∧
      (∀ {i j : I}, CoverWalk C S i j → ∀ {x₁ x₂ : E},
        x₁ ∈ Metric.closedBall (C.center i) (C.radius i) →
        x₂ ∈ Metric.closedBall (C.center j) (C.radius j) →
        JoinedIn (DecisionCell D' (C.label i)) x₁ x₂) ∧
      (∀ (y : Y) (W : Finset I), W ⊆ S → (∀ i ∈ W, C.label i ≠ y) →
        ∀ (φ : E → ℝ), Continuous φ → ∀ {t : ℝ} {x₁ x₂ : E},
          φ x₁ < t → t < φ x₂ →
          (∀ x ∈ K, φ x = t → ∃ i ∈ W, x ∈ Metric.closedBall (C.center i) (C.radius i)) →
          ¬ JoinedIn (DecisionCell D' y ∩ K) x₁ x₂) := by
  have hsound' : ∀ i ∈ S, Metric.closedBall (C.center i) (C.radius i) ⊆ DecisionCell D' (C.label i) :=
    fun i hi x hx => hD' i hi x (perturbed_ball_margin_pos hS hL hLip hpert i hi x hx)
  exact ⟨⟨hcov, hsound'⟩, zero_missed_island_of_finite_cover ⟨hcov, hsound'⟩,
    fun {_ _} hwalk {_ _} hx₁ hx₂ => certified_path_connected_of_coverWalk hsound' hwalk hx₁ hx₂,
    fun y W hWS hdiff φ hφ _ _ _ h1 h2 hwall =>
      certified_separation_wall_disconnection φ hφ h1 h2 hwall (fun i hi => hsound' i (hWS hi)) hdiff⟩

/-- Multi-class score perturbation stability within `η* / 2`. -/
theorem multiclass_score_perturbation_stability [Fintype Y] [DecidableEq Y]
    {s s' : Y → E → ℝ} {C : BallCover E Y I} {S : Finset I} (hS : S.Nonempty)
    (hy : ∀ y : Y, (Finset.univ.erase y).Nonempty)
    {L_s : ℝ} (hL : 0 ≤ L_s)
    (hLip : ∀ c : Y, ∀ x₁ x₂ : E, |s c x₁ - s c x₂| ≤ L_s * ‖x₁ - x₂‖)
    (hpert : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ∀ c : Y,
      |s' c x - s c x| <
        coverStabilityRadius (fun j => winnerMargin s (C.label j) (hy (C.label j)))
          (2 * L_s) C S hS / 2) :
    ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      IsStrictWinner s' (C.label i) x := by
  let M : I → E → ℝ := fun j => winnerMargin s (C.label j) (hy (C.label j))
  let M' : I → E → ℝ := fun j => winnerMargin s' (C.label j) (hy (C.label j))
  have hpertM : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      |M' i x - M i x| < coverStabilityRadius M (2 * L_s) C S hS := fun i hi x hx => by
    set η := coverStabilityRadius M (2 * L_s) C S hS
    have hone : ∀ (a b : Y → E → ℝ), (∀ c : Y, |a c x - b c x| < η / 2) →
        winnerMargin a (C.label i) (hy (C.label i)) x - winnerMargin b (C.label i) (hy (C.label i)) x < η :=
      fun a b hab => by
        obtain ⟨j₀, hj₀, hmin⟩ := Finset.exists_mem_eq_inf' (hy (C.label i)) (fun j => b (C.label i) x - b j x)
        have hle_a : winnerMargin a (C.label i) (hy (C.label i)) x ≤ a (C.label i) x - a j₀ x :=
          Finset.inf'_le (fun j => a (C.label i) x - a j x) hj₀
        have hwb : winnerMargin b (C.label i) (hy (C.label i)) x = b (C.label i) x - b j₀ x := hmin
        linarith [(abs_lt.mp (hab (C.label i))).2, (abs_lt.mp (hab j₀)).1]
    rw [abs_lt]
    exact ⟨by linarith [hone s s' (fun c => by rw [abs_sub_comm]; exact hpert i hi x hx c)],
      hone s' s (hpert i hi x hx)⟩
  have hpos := perturbed_ball_margin_pos (M := M) (M' := M') hS (by linarith : 0 ≤ 2 * L_s)
    (fun i _ => multiclass_winnerMargin_lipschitz s (C.label i) (hy (C.label i)) hLip) hpertM
  exact fun i hi x hx => (multiclass_winnerMargin_pos_iff s' (C.label i) (hy (C.label i)) x).mp (hpos i hi x hx)

end CertifiedCoverCore

/-! ## Section 2.2: Parameterized Trajectory Persistence -/

section TrajectoryPersistence

variable {E Y I : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- **Trajectory Persistence Theorem:** positive cover stability radius across `[a, b]` keeps the
certified cover, zero missed islands, pointwise decisions on `K`, overlap-graph `CoverWalk`
path-connectedness, and IVT separation-wall disconnections strictly constant across `[a, b]`. -/
theorem certified_nerve_persistent_on_interval
    {M : ℝ → I → E → ℝ} {D : ℝ → E → Y} {K : Set E} {C : BallCover E Y I}
    {S : Finset I} (hS : S.Nonempty) {L : ℝ → ℝ} {a b : ℝ}
    (hcov : K ⊆ ⋃ i ∈ S, Metric.closedBall (C.center i) (C.radius i))
    (hL : ∀ t ∈ Set.Icc a b, 0 ≤ L t)
    (hLip : ∀ t ∈ Set.Icc a b, ∀ i ∈ S, ∀ x y : E, |M t i x - M t i y| ≤ L t * ‖x - y‖)
    (hD : ∀ t ∈ Set.Icc a b, ∀ i ∈ S, ∀ x : E, 0 < M t i x → D t x = C.label i)
    (hpos : ∀ t ∈ Set.Icc a b, 0 < coverStabilityRadius (M t) (L t) C S hS) :
    (∀ t ∈ Set.Icc a b, IsCertifiedCover (D t) K S C) ∧
      (∀ t ∈ Set.Icc a b, ∀ x ∈ K,
        ∃ i ∈ S, x ∈ Metric.closedBall (C.center i) (C.radius i) ∧ D t x = C.label i) ∧
      (∀ t₁ ∈ Set.Icc a b, ∀ t₂ ∈ Set.Icc a b, ∀ x ∈ K, D t₁ x = D t₂ x) ∧
      (∀ t ∈ Set.Icc a b, ∀ {i j : I}, CoverWalk C S i j → ∀ {x₁ x₂ : E},
        x₁ ∈ Metric.closedBall (C.center i) (C.radius i) →
        x₂ ∈ Metric.closedBall (C.center j) (C.radius j) →
        JoinedIn (DecisionCell (D t) (C.label i)) x₁ x₂) ∧
      (∀ t ∈ Set.Icc a b, ∀ (y : Y) (W : Finset I), W ⊆ S → (∀ i ∈ W, C.label i ≠ y) →
        ∀ (φ : E → ℝ), Continuous φ → ∀ {r : ℝ} {x₁ x₂ : E},
          φ x₁ < r → r < φ x₂ →
          (∀ x ∈ K, φ x = r → ∃ i ∈ W, x ∈ Metric.closedBall (C.center i) (C.radius i)) →
          ¬ JoinedIn (DecisionCell (D t) y ∩ K) x₁ x₂) := by
  have hcert : ∀ t ∈ Set.Icc a b, IsCertifiedCover (D t) K S C := fun t ht =>
    lipschitz_cover_isCertifiedCover (M t) (hL t ht) hcov (hLip t ht) (hD t ht) fun i hi => by
      have hgt := lt_of_lt_of_le (hpos t ht) (coverStabilityRadius_le_ballSlack (M t) (L t) C S hS hi)
      unfold ballSlack at hgt; linarith
  refine ⟨hcert, fun t ht => zero_missed_island_of_finite_cover (hcert t ht), ?_,
    fun t ht _ _ hw _ _ hx₁ hx₂ => certified_path_connected_of_coverWalk (hcert t ht).2 hw hx₁ hx₂,
    fun t ht y W hWS hdiff φ hφ r x₁ x₂ h1 h2 hwall =>
      certified_separation_wall_disconnection φ hφ h1 h2 hwall
        (fun i hi => (hcert t ht).2 i (hWS hi)) hdiff⟩
  intro t₁ ht₁ t₂ ht₂ x hx
  rcases zero_missed_island_of_finite_cover (hcert t₁ ht₁) x hx with ⟨i, hi, hball, hD1⟩
  exact hD1.trans ((hcert t₂ ht₂).2 i hi hball).symm

/-- Anchor-drift trajectory persistence across `[a, b]`. -/
theorem certified_nerve_persistent_of_uniform_drift
    {M : ℝ → I → E → ℝ} {D : ℝ → E → Y} {K : Set E} {C : BallCover E Y I}
    {S : Finset I} (hS : S.Nonempty) {L t₀ a b : ℝ} (hL : 0 ≤ L)
    (hcov : K ⊆ ⋃ i ∈ S, Metric.closedBall (C.center i) (C.radius i))
    (hLip₀ : ∀ i ∈ S, ∀ x y : E, |M t₀ i x - M t₀ i y| ≤ L * ‖x - y‖)
    (hD₀ : ∀ i ∈ S, ∀ x : E, 0 < M t₀ i x → D t₀ x = C.label i)
    (hD : ∀ t ∈ Set.Icc a b, ∀ i ∈ S, ∀ x : E, 0 < M t i x → D t x = C.label i)
    (hdrift : ∀ t ∈ Set.Icc a b, ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      |M t i x - M t₀ i x| < coverStabilityRadius (M t₀) L C S hS) :
    (∀ t ∈ Set.Icc a b, IsCertifiedCover (D t) K S C) ∧
      (∀ t ∈ Set.Icc a b, ∀ x ∈ K,
        ∃ i ∈ S, x ∈ Metric.closedBall (C.center i) (C.radius i) ∧ D t x = C.label i) ∧
      (∀ t ∈ Set.Icc a b, ∀ x ∈ K, D t x = D t₀ x) ∧
      (∀ t ∈ Set.Icc a b, ∀ {i j : I}, CoverWalk C S i j → ∀ {x₁ x₂ : E},
        x₁ ∈ Metric.closedBall (C.center i) (C.radius i) →
        x₂ ∈ Metric.closedBall (C.center j) (C.radius j) →
        JoinedIn (DecisionCell (D t) (C.label i)) x₁ x₂) ∧
      (∀ t ∈ Set.Icc a b, ∀ (y : Y) (W : Finset I), W ⊆ S → (∀ i ∈ W, C.label i ≠ y) →
        ∀ (φ : E → ℝ), Continuous φ → ∀ {r : ℝ} {x₁ x₂ : E},
          φ x₁ < r → r < φ x₂ →
          (∀ x ∈ K, φ x = r → ∃ i ∈ W, x ∈ Metric.closedBall (C.center i) (C.radius i)) →
          ¬ JoinedIn (DecisionCell (D t) y ∩ K) x₁ x₂) := by
  have hstab := fun t ht =>
    certified_cover_topological_stability hS hL hcov hLip₀ (hD t ht) (hdrift t ht)
  refine ⟨fun t ht => (hstab t ht).1, fun t ht => (hstab t ht).2.1, ?_,
    fun t ht => (hstab t ht).2.2.1, fun t ht => (hstab t ht).2.2.2⟩
  intro t ht x hx
  rcases (hstab t ht).2.1 x hx with ⟨i, hi, hball, hDt⟩
  have hη : 0 < coverStabilityRadius (M t₀) L C S hS :=
    lt_of_le_of_lt (abs_nonneg _) (hdrift t ht i hi x hball)
  have hslack := coverStabilityRadius_le_ballSlack (M t₀) L C S hS hi
  unfold ballSlack at hslack
  exact hDt.trans (hD₀ i hi x
    (lipschitz_margin_ball_slack_and_pos hL (hLip₀ i hi) (by linarith) x hball).2).symm

omit [NormedSpace ℝ E] in
theorem multiclass_trajectory_persistent_on_interval [Fintype Y] [DecidableEq Y]
    {s : ℝ → Y → E → ℝ} {C : BallCover E Y I} {S : Finset I} (hS : S.Nonempty)
    (hy : ∀ y : Y, (Finset.univ.erase y).Nonempty) {L_s t₀ a b : ℝ} (hL : 0 ≤ L_s)
    (hLip₀ : ∀ c : Y, ∀ x₁ x₂ : E, |s t₀ c x₁ - s t₀ c x₂| ≤ L_s * ‖x₁ - x₂‖)
    (hdrift : ∀ t ∈ Set.Icc a b, ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      ∀ c : Y, |s t c x - s t₀ c x| <
        coverStabilityRadius (fun j => winnerMargin (s t₀) (C.label j) (hy (C.label j)))
          (2 * L_s) C S hS / 2) :
    ∀ t ∈ Set.Icc a b, ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      IsStrictWinner (s t) (C.label i) x :=
  fun t ht => multiclass_score_perturbation_stability hS hy hL hLip₀ (hdrift t ht)

omit [NormedAddCommGroup E] [NormedSpace ℝ E] in
theorem trajectory_const_decision_preserves_nerve {X L : Type*} [TopologicalSpace X]
    {D : ℝ → X → L} {t₀ a b : ℝ}
    (hconst : ∀ t ∈ Set.Icc a b, ∀ x : X, D t x = D t₀ x)
    (y y₁ y₂ : L) (x₁ x₂ : X) :
    ∀ t ∈ Set.Icc a b,
      (LabelOccurs (D t) y ↔ LabelOccurs (D t₀) y) ∧
      (BoundaryAdjacent (D t) y₁ y₂ ↔ BoundaryAdjacent (D t₀) y₁ y₂) ∧
      (CellJoined (D t) y x₁ x₂ ↔ CellJoined (D t₀) y x₁ x₂) ∧
      (IsPathConnected (DecisionCell (D t) y) ↔ IsPathConnected (DecisionCell (D t₀) y)) := by
  intro t ht
  rw [show D t = D t₀ from funext (hconst t ht)]
  exact ⟨Iff.rfl, Iff.rfl, Iff.rfl, Iff.rfl⟩

end TrajectoryPersistence

/-! ## Section 2.3: Bifurcation Margin-Zero Necessity & Simultaneous Morse Island-Birth Criticality -/

section BifurcationAndMorse

private lemma continuousOn_finset_inf' {X ι : Type*} [TopologicalSpace X]
    {U : Set X} {f : ι → X → ℝ} :
    ∀ (s : Finset ι) (hs : s.Nonempty),
      (∀ i ∈ s, ContinuousOn (f i) U) →
      ContinuousOn (fun x => s.inf' hs (fun i => f i x)) U := by
  intro s hs
  induction hs using Finset.Nonempty.cons_induction with
  | singleton a => intro hcont; simpa using hcont a (Finset.mem_singleton_self a)
  | cons a t ha ht ih =>
    intro hcont
    have heq : (fun x => (Finset.cons a t ha).inf' (Finset.cons_nonempty ha) (fun i => f i x)) =
        fun x => min (f a x) (t.inf' ht (fun i => f i x)) :=
      funext fun x => Finset.inf'_cons (H := ht) (f := fun i => f i x) (hb := ha)
    rw [heq]
    exact ContinuousOn.inf (hcont a (Finset.mem_cons_self a t))
      (ih fun i hi => hcont i (Finset.mem_cons_of_mem hi))

private lemma exists_left_in_ball {a c δ : ℝ} (hac : a < c) (hδ : 0 < δ) :
    ∃ t ∈ Set.Ico a c, t ∈ Metric.ball c δ := by
  have hlt : max a (c - δ / 2) < c := max_lt hac (by linarith)
  refine ⟨max a (c - δ / 2), ⟨le_max_left _ _, hlt⟩, ?_⟩
  rw [Metric.mem_ball, Real.dist_eq, abs_lt]
  have := le_max_right a (c - δ / 2); constructor <;> linarith

/-- Pointwise sign-flip margin-zero necessity via IVT. -/
theorem pointwise_sign_flip_requires_margin_zero {E : Type*} {M : ℝ → E → ℝ} {a b : ℝ} {x : E}
    (hab : a < b) (hcont : ContinuousOn (fun t => M t x) (Set.Icc a b))
    (hflip : (M a x < 0 ∧ 0 < M b x) ∨ (0 < M a x ∧ M b x < 0)) :
    ∃ tStar ∈ Set.Ioo a b, M tStar x = 0 := by
  have hzero : ∃ tStar ∈ Set.Icc a b, M tStar x = 0 := by
    rcases hflip with ⟨ha, hb⟩ | ⟨ha, hb⟩
    · exact intermediate_value_Icc hab.le hcont ⟨ha.le, hb.le⟩
    · exact intermediate_value_Icc' hab.le hcont ⟨hb.le, ha.le⟩
  rcases hzero with ⟨tStar, htStar, hEq⟩
  refine ⟨tStar, ⟨lt_of_le_of_ne htStar.1 ?_, lt_of_le_of_ne htStar.2 ?_⟩, hEq⟩
  · rintro rfl; rcases hflip with ⟨ha, _⟩ | ⟨ha, _⟩ <;> linarith
  · rintro rfl; rcases hflip with ⟨_, hb⟩ | ⟨_, hb⟩ <;> linarith

/-- **Exact Compact-Domain First-Birth / Margin-Zero Necessity:**
On any compact `K`, a jointly continuous transition from `∀ x ∈ K, M a x < 0` to
`∃ x ∈ K, 0 < M b x` (`a < b`) attains an exact first birth time `t* ∈ (a, b)` and contact point
`x* ∈ K` with `M t* x* = 0`, `∀ t ∈ [a, t*), M t x < 0`, and `∀ t ∈ [a, t*], M t x ≤ 0`. -/
theorem bifurcation_requires_margin_zero {E : Type*} [TopologicalSpace E]
    {M : ℝ → E → ℝ} {K : Set E} {a b : ℝ} (hab : a < b) (hK_comp : IsCompact K)
    (hM_cont : ContinuousOn (Function.uncurry M) (Set.Icc a b ×ˢ K))
    (ha : ∀ x ∈ K, M a x < 0) (hb : ∃ x ∈ K, 0 < M b x) :
    ∃ tStar ∈ Set.Ioo a b, ∃ xStar ∈ K,
      M tStar xStar = 0 ∧
      (∀ t ∈ Set.Ico a tStar, ∀ x ∈ K, M t x < 0) ∧
      (∀ t ∈ Set.Icc a tStar, ∀ x ∈ K, M t x ≤ 0) := by
  haveI : CompactSpace (Set.Icc a b ×ˢ K) :=
    isCompact_iff_compactSpace.mp (isCompact_Icc.prod hK_comp)
  let Q : Set (Set.Icc a b ×ˢ K) := (fun p => Function.uncurry M p.1) ⁻¹' Set.Ici 0
  have hQ : IsCompact Q :=
    (isClosed_Ici.preimage (continuousOn_iff_continuous_restrict.mp hM_cont)).isCompact
  let A : Set ℝ := (fun p : Set.Icc a b ×ˢ K => p.1.1) '' Q
  have hA_closed : IsClosed A := (hQ.image (continuous_fst.comp continuous_subtype_val)).isClosed
  rcases hb with ⟨x_b, hx_bK, hx_bpos⟩
  have hA_ne : A.Nonempty := ⟨b, ⟨(b, x_b), ⟨⟨hab.le, le_rfl⟩, hx_bK⟩⟩, hx_bpos.le, rfl⟩
  have hA_bdd : BddBelow A := ⟨a, by rintro _ ⟨⟨⟨_, _⟩, ⟨ht', _⟩⟩, _, rfl⟩; exact ht'.1⟩
  let tStar : ℝ := sInf A
  rcases hA_closed.csInf_mem hA_ne hA_bdd with ⟨⟨⟨t', xStar⟩, ⟨ht'_Icc, hxStarK⟩⟩, hM_ge0, ht'_eq⟩
  change t' = tStar at ht'_eq; subst ht'_eq
  have hM0 : 0 ≤ M tStar xStar := hM_ge0
  have hslice_cont : ∀ x ∈ K, ContinuousOn (fun t => M t x) (Set.Icc a b) := fun x hx =>
    hM_cont.comp (continuous_id.prodMk continuous_const).continuousOn fun _ ht => ⟨ht, hx⟩
  have ha_lt_tStar : a < tStar :=
    lt_of_le_of_ne ht'_Icc.1 fun hEq => by have := ha xStar hxStarK; rw [hEq] at this; linarith
  have htStar_lt_b : tStar < b := by
    have hnhds := hslice_cont x_b hx_bK b ⟨hab.le, le_rfl⟩ (Ioi_mem_nhds hx_bpos)
    rcases Metric.mem_nhdsWithin_iff.mp hnhds with ⟨δ, hδ_pos, hball⟩
    rcases exists_left_in_ball hab hδ_pos with ⟨t1, ⟨ht1_a, ht1_lt⟩, ht1_ball⟩
    have ht1_pos : 0 < M t1 x_b := hball ⟨ht1_ball, ht1_a, ht1_lt.le⟩
    exact lt_of_le_of_lt
      (csInf_le hA_bdd ⟨⟨(t1, x_b), ⟨⟨ht1_a, ht1_lt.le⟩, hx_bK⟩⟩, ht1_pos.le, rfl⟩) ht1_lt
  have hstrict_before : ∀ t ∈ Set.Ico a tStar, ∀ x ∈ K, M t x < 0 := by
    intro t ht x hx; by_contra hnot
    have hle := csInf_le hA_bdd
      ⟨⟨(t, x), ⟨⟨ht.1, ht.2.le.trans htStar_lt_b.le⟩, hx⟩⟩, not_lt.mp hnot, rfl⟩
    linarith [ht.2]
  have hle_at_tStar : ∀ x ∈ K, M tStar x ≤ 0 := by
    intro x hx; by_contra hnot
    have hnhds := hslice_cont x hx tStar ht'_Icc (Ioi_mem_nhds (not_le.mp hnot))
    rcases Metric.mem_nhdsWithin_iff.mp hnhds with ⟨δ, hδ_pos, hball⟩
    rcases exists_left_in_ball ha_lt_tStar hδ_pos with ⟨t1, ⟨ht1_a, ht1_lt⟩, ht1_ball⟩
    have ht1_pos : 0 < M t1 x := hball ⟨ht1_ball, ht1_a, ht1_lt.le.trans htStar_lt_b.le⟩
    linarith [hstrict_before t1 ⟨ht1_a, ht1_lt⟩ x hx]
  refine ⟨tStar, ⟨ha_lt_tStar, htStar_lt_b⟩, xStar, hxStarK,
    le_antisymm (hle_at_tStar xStar hxStarK) hM_ge0, hstrict_before, fun t ht x hx => ?_⟩
  rcases eq_or_lt_of_le ht.2 with rfl | hlt
  · exact hle_at_tStar x hx
  · exact (hstrict_before t ⟨ht.1, hlt⟩ x hx).le

/-- Exact compact-domain island-disappearance necessity (time-reversed dual). -/
theorem island_disappearance_requires_margin_zero {E : Type*} [TopologicalSpace E]
    {M : ℝ → E → ℝ} {K : Set E} {a b : ℝ} (hab : a < b) (hK_comp : IsCompact K)
    (hM_cont : ContinuousOn (Function.uncurry M) (Set.Icc a b ×ˢ K))
    (ha : ∃ x ∈ K, 0 < M a x) (hb : ∀ x ∈ K, M b x < 0) :
    ∃ tStar ∈ Set.Ioo a b, ∃ xStar ∈ K,
      M tStar xStar = 0 ∧
      (∀ t ∈ Set.Ioc tStar b, ∀ x ∈ K, M t x < 0) ∧
      (∀ t ∈ Set.Icc tStar b, ∀ x ∈ K, M t x ≤ 0) := by
  let revM : ℝ → E → ℝ := fun u x => M (a + b - u) x
  have hrev_cont : ContinuousOn (Function.uncurry revM) (Set.Icc a b ×ˢ K) :=
    hM_cont.comp ((continuous_const.sub continuous_fst).prodMk continuous_snd).continuousOn
      (by rintro ⟨u, x⟩ ⟨⟨hua, hub⟩, hx⟩
          exact ⟨⟨by simp only [Pi.sub_apply]; linarith, by simp only [Pi.sub_apply]; linarith⟩, hx⟩)
  rcases ha with ⟨x_a, hx_aK, hx_apos⟩
  rcases bifurcation_requires_margin_zero hab hK_comp hrev_cont
      (fun x hx => by simpa [revM] using hb x hx)
      ⟨x_a, hx_aK, by simpa [revM] using hx_apos⟩ with
    ⟨uStar, huStar_Ioo, xStar, hxStarK, hzero, hstrict, hle⟩
  refine ⟨a + b - uStar, ⟨by linarith [huStar_Ioo.2], by linarith [huStar_Ioo.1]⟩,
    xStar, hxStarK, hzero, ?_, ?_⟩
  · intro t ht x hx
    simpa [revM] using hstrict (a + b - t) ⟨by linarith [ht.2], by linarith [ht.1]⟩ x hx
  · intro t ht x hx
    simpa [revM] using hle (a + b - t) ⟨by linarith [ht.2], by linarith [ht.1]⟩ x hx

/-- Multi-class label emergence requires an exact decision-boundary tie. -/
theorem multiclass_label_birth_requires_tie {E Y : Type*} [TopologicalSpace E]
    [Fintype Y] [DecidableEq Y] {s : ℝ → Y → E → ℝ} (y : Y)
    (hy : (Finset.univ.erase y).Nonempty) {K : Set E} {a b : ℝ}
    (hab : a < b) (hK_comp : IsCompact K)
    (hs_cont : ∀ c : Y, ContinuousOn (Function.uncurry (fun t x => s t c x)) (Set.Icc a b ×ˢ K))
    (ha : ∀ x ∈ K, winnerMargin (s a) y hy x < 0)
    (hb : ∃ x ∈ K, IsStrictWinner (s b) y x) :
    ∃ tStar ∈ Set.Ioo a b, ∃ xStar ∈ K,
      winnerMargin (s tStar) y hy xStar = 0 ∧
      ∃ j : Y, j ≠ y ∧ s tStar y xStar = s tStar j xStar := by
  let M : ℝ → E → ℝ := fun t x => winnerMargin (s t) y hy x
  have hM_cont : ContinuousOn (Function.uncurry M) (Set.Icc a b ×ˢ K) :=
    continuousOn_finset_inf' (Finset.univ.erase y) hy fun j _ => (hs_cont y).sub (hs_cont j)
  rcases hb with ⟨x_b, hx_bK, hwin⟩
  rcases bifurcation_requires_margin_zero hab hK_comp hM_cont ha
      ⟨x_b, hx_bK, (multiclass_winnerMargin_pos_iff (s b) y hy x_b).mpr hwin⟩ with
    ⟨tStar, htStar, xStar, hxStar, hzero, _, _⟩
  obtain ⟨j₀, hj₀_mem, hj₀_eq⟩ := Finset.exists_mem_eq_inf' hy
    (fun j => s tStar y xStar - s tStar j xStar)
  exact ⟨tStar, htStar, xStar, hxStar, hzero, j₀, (Finset.mem_erase.mp hj₀_mem).1,
    by linarith [hj₀_eq.symm.trans hzero]⟩

/-- Simultaneous Morse island-birth criticality (`M t* x* = 0 ∧ L = 0`). -/
theorem morse_island_birth_criticality {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {M : ℝ → E → ℝ} {K : Set E} {tStar : ℝ} {xStar : E}
    {L : E →L[ℝ] ℝ} (hx_int : xStar ∈ interior K)
    (hle : ∀ t ≤ tStar, ∀ x ∈ K, M t x ≤ 0)
    (hzero : M tStar xStar = 0)
    (hfderiv : HasFDerivAt (M tStar) L xStar) :
    M tStar xStar = 0 ∧ L = 0 := by
  have hmax : IsLocalMax (M tStar) xStar :=
    Filter.eventually_of_mem (mem_interior_iff_mem_nhds.mp hx_int) fun x hx =>
      hzero.symm ▸ hle tStar le_rfl x hx
  exact ⟨hzero, hmax.hasFDerivAt_eq_zero hfderiv⟩

/-- Simultaneous time-drift nonnegativity at island birth (`0 ≤ d_t`). -/
theorem morse_island_birth_time_deriv_nonneg {E : Type*} {M : ℝ → E → ℝ} {a tStar d_t : ℝ} {xStar : E}
    (hat : a < tStar) (hle : ∀ t ∈ Set.Icc a tStar, M t xStar ≤ 0)
    (hzero : M tStar xStar = 0)
    (hderiv : HasDerivAt (fun t => M t xStar) d_t tStar) :
    0 ≤ d_t := by
  by_contra hneg
  have hmem := (hasDerivAt_iff_tendsto_slope.mp hderiv) (Iio_mem_nhds (not_le.mp hneg))
  rcases Metric.mem_nhdsWithin_iff.mp hmem with ⟨δ, hδ_pos, hball⟩
  rcases exists_left_in_ball hat hδ_pos with ⟨t1, ⟨ht1_a, ht1_lt⟩, ht1_ball⟩
  have hslope_neg : slope (fun t => M t xStar) tStar t1 < 0 :=
    hball ⟨ht1_ball, Set.mem_compl_singleton_iff.mpr ht1_lt.ne⟩
  rw [slope_def_field, hzero, sub_zero] at hslope_neg
  have hdiv := div_nonneg_of_nonpos (hle t1 ⟨ht1_a, ht1_lt.le⟩) (sub_neg.mpr ht1_lt).le
  linarith

/-- End-to-end compact interior island-birth Morse theorem. -/
theorem compact_island_birth_morse_criticality {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {M : ℝ → E → ℝ} {K : Set E} {a b : ℝ}
    (hab : a < b) (hK_comp : IsCompact K)
    (hM_cont : ContinuousOn (Function.uncurry M) (Set.Icc a b ×ˢ K))
    (ha : ∀ x ∈ K, M a x < 0) (hb : ∃ x ∈ K, 0 < M b x)
    (hbdy : ∀ t ∈ Set.Icc a b, ∀ x ∈ frontier K, M t x < 0) :
    ∃ tStar ∈ Set.Ioo a b, ∃ xStar ∈ interior K,
      M tStar xStar = 0 ∧
      (∀ t ∈ Set.Icc a tStar, ∀ x ∈ K, M t x ≤ 0) ∧
      (∀ L : E →L[ℝ] ℝ, HasFDerivAt (M tStar) L xStar → L = 0) ∧
      (∀ d_t : ℝ, HasDerivAt (fun t => M t xStar) d_t tStar → 0 ≤ d_t) := by
  rcases bifurcation_requires_margin_zero hab hK_comp hM_cont ha hb with
    ⟨tStar, htStar_Ioo, xStar, hxStarK, hzero, _, hle_upto⟩
  have hx_int : xStar ∈ interior K := by
    by_contra hnot_int
    linarith [hbdy tStar ⟨htStar_Ioo.1.le, htStar_Ioo.2.le⟩ xStar ⟨subset_closure hxStarK, hnot_int⟩]
  refine ⟨tStar, htStar_Ioo, xStar, hx_int, hzero, hle_upto, fun L hfderiv => ?_,
    fun d_t hderiv => morse_island_birth_time_deriv_nonneg htStar_Ioo.1
      (fun t ht => hle_upto t ht xStar hxStarK) hzero hderiv⟩
  have hmax : IsLocalMax (M tStar) xStar :=
    Filter.eventually_of_mem (mem_interior_iff_mem_nhds.mp hx_int) fun x hx =>
      hzero.symm ▸ hle_upto tStar ⟨htStar_Ioo.1.le, le_rfl⟩ x hx
  exact hmax.hasFDerivAt_eq_zero hfderiv

/-- Regular-margin interior-birth impossibility. -/
theorem no_interior_island_birth_of_nonzero_fderiv {E : Type*} [NormedAddCommGroup E]
    [NormedSpace ℝ E] {M : ℝ → E → ℝ} {K : Set E} {a b : ℝ}
    (hab : a < b) (hK_comp : IsCompact K)
    (hM_cont : ContinuousOn (Function.uncurry M) (Set.Icc a b ×ˢ K))
    (ha : ∀ x ∈ K, M a x < 0) (hb : ∃ x ∈ K, 0 < M b x)
    (hreg : ∀ t ∈ Set.Ioo a b, ∀ x ∈ interior K, M t x = 0 →
      ∃ L : E →L[ℝ] ℝ, HasFDerivAt (M t) L x ∧ L ≠ 0) :
    ¬ (∀ t ∈ Set.Icc a b, ∀ x ∈ frontier K, M t x < 0) := by
  intro hbdy
  rcases compact_island_birth_morse_criticality hab hK_comp hM_cont ha hb hbdy with
    ⟨tStar, htStar_Ioo, xStar, hx_int, hzero, _, hL0, _⟩
  rcases hreg tStar htStar_Ioo xStar hx_int hzero with ⟨L, hfderiv, hLne⟩
  exact hLne (hL0 L hfderiv)

/-- Linear-readout interior-birth impossibility: any continuous linear readout with `w t ≠ 0`
cannot birth a decision island strictly inside `interior K`. -/
theorem linear_readout_no_interior_island_birth
    {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    {w : ℝ → V} {bias : ℝ → ℝ} {K : Set V} {a b : ℝ}
    (hab : a < b) (hK_comp : IsCompact K)
    (hw_cont : ContinuousOn w (Set.Icc a b)) (hb_cont : ContinuousOn bias (Set.Icc a b))
    (hw_ne : ∀ t ∈ Set.Ioo a b, w t ≠ 0)
    (ha : ∀ x ∈ K, inner ℝ (w a) x + bias a < 0)
    (hb : ∃ x ∈ K, 0 < inner ℝ (w b) x + bias b) :
    ¬ (∀ t ∈ Set.Icc a b, ∀ x ∈ frontier K, inner ℝ (w t) x + bias t < 0) := by
  let M : ℝ → V → ℝ := fun t x => inner ℝ (w t) x + bias t
  have hM_cont : ContinuousOn (Function.uncurry M) (Set.Icc a b ×ˢ K) :=
    ((hw_cont.comp continuous_fst.continuousOn fun _ hp => hp.1).inner
      continuous_snd.continuousOn).add
      (hb_cont.comp continuous_fst.continuousOn fun _ hp => hp.1)
  refine no_interior_island_birth_of_nonzero_fderiv (M := M) hab hK_comp hM_cont ha hb
    fun t ht x _ _ => ⟨innerSL ℝ (w t), ((innerSL ℝ (w t)).hasFDerivAt (x := x)).add_const (bias t),
      fun h0 => ?_⟩
  have heval : inner ℝ (w t) (w t) = 0 := by
    change (innerSL ℝ (w t)) (w t) = 0; rw [h0]; rfl
  rw [real_inner_self_eq_norm_sq] at heval
  exact hw_ne t ht (norm_eq_zero.mp (sq_eq_zero_iff.mp heval))

end BifurcationAndMorse

/-! ## Section 2.4: Explicit Safe Corridors (Trajectory, Weight Interpolation, Quantization & Pullback) -/

section SafeTrajectoryCorridor

variable {E Y I : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

private lemma linear_score_lipschitz {V Y : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] {a₀ : Y → V} {b₀ : Y → ℝ} {L_s : ℝ}
    (ha : ∀ c : Y, ‖a₀ c‖ ≤ L_s) (c : Y) (x₁ x₂ : V) :
    |(inner ℝ (a₀ c) x₁ + b₀ c) - (inner ℝ (a₀ c) x₂ + b₀ c)| ≤ L_s * ‖x₁ - x₂‖ := by
  have h : (inner ℝ (a₀ c) x₁ + b₀ c) - (inner ℝ (a₀ c) x₂ + b₀ c) = inner ℝ (a₀ c) (x₁ - x₂) := by
    rw [inner_sub_right]; ring
  rw [h]
  exact le_trans (abs_real_inner_le_norm _ _) (mul_le_mul_of_nonneg_right (ha c) (norm_nonneg _))

/-- Explicit safe trajectory corridor `|t - t₀| < η*(t₀) / L_t`. -/
theorem safe_trajectory_corridor
    {M : ℝ → I → E → ℝ} {D : ℝ → E → Y} {K : Set E} {C : BallCover E Y I}
    {S : Finset I} (hS : S.Nonempty) {L L_t t₀ : ℝ} (hL : 0 ≤ L) (hLt : 0 < L_t)
    (hcov : K ⊆ ⋃ i ∈ S, Metric.closedBall (C.center i) (C.radius i))
    (hLip : ∀ i ∈ S, ∀ x y : E, |M t₀ i x - M t₀ i y| ≤ L * ‖x - y‖)
    (hD : ∀ t : ℝ, ∀ i ∈ S, ∀ x : E, 0 < M t i x → D t x = C.label i)
    (hDrift : ∀ t : ℝ, ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      |M t i x - M t₀ i x| ≤ L_t * |t - t₀|) :
    ∀ t : ℝ, |t - t₀| < coverStabilityRadius (M t₀) L C S hS / L_t →
      (∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), 0 < M t i x) ∧
      IsCertifiedCover (D t) K S C ∧
      (∀ x ∈ K, D t x = D t₀ x) ∧
      (∀ {i j : I}, CoverWalk C S i j → ∀ {x₁ x₂ : E},
        x₁ ∈ Metric.closedBall (C.center i) (C.radius i) →
        x₂ ∈ Metric.closedBall (C.center j) (C.radius j) →
        JoinedIn (DecisionCell (D t) (C.label i)) x₁ x₂) ∧
      (∀ (y : Y) (W : Finset I), W ⊆ S → (∀ i ∈ W, C.label i ≠ y) →
        ∀ (φ : E → ℝ), Continuous φ → ∀ {r : ℝ} {x₁ x₂ : E},
          φ x₁ < r → r < φ x₂ →
          (∀ x ∈ K, φ x = r → ∃ i ∈ W, x ∈ Metric.closedBall (C.center i) (C.radius i)) →
          ¬ JoinedIn (DecisionCell (D t) y ∩ K) x₁ x₂) := by
  intro t ht
  have hmul : L_t * |t - t₀| < coverStabilityRadius (M t₀) L C S hS := by
    linarith [(lt_div_iff₀ hLt).mp ht]
  have hpert := fun i hi x hx => lt_of_le_of_lt (hDrift t i hi x hx) hmul
  have hstab := certified_cover_topological_stability hS hL hcov hLip (hD t) hpert
  refine ⟨perturbed_ball_margin_pos hS hL hLip hpert, hstab.1, ?_, hstab.2.2.1, hstab.2.2.2⟩
  intro x hx
  rcases hstab.2.1 x hx with ⟨i, hi, hball, hDt⟩
  have hη : 0 < coverStabilityRadius (M t₀) L C S hS :=
    lt_of_le_of_lt (mul_nonneg hLt.le (abs_nonneg _)) hmul
  have hslack := coverStabilityRadius_le_ballSlack (M t₀) L C S hS hi
  unfold ballSlack at hslack
  exact hDt.trans (hD t₀ i hi x
    (lipschitz_margin_ball_slack_and_pos hL (hLip i hi) (by linarith) x hball).2).symm

omit [NormedSpace ℝ E] in
/-- Multi-class safe trajectory corridor `|t - t₀| < η*(t₀) / (2 L_t)`. -/
theorem multiclass_safe_trajectory_corridor [Fintype Y] [DecidableEq Y]
    {s : ℝ → Y → E → ℝ} {C : BallCover E Y I} {S : Finset I} (hS : S.Nonempty)
    (hy : ∀ y : Y, (Finset.univ.erase y).Nonempty) {L_s L_t t₀ : ℝ}
    (hLs : 0 ≤ L_s) (hLt : 0 < L_t)
    (hLip : ∀ c : Y, ∀ x₁ x₂ : E, |s t₀ c x₁ - s t₀ c x₂| ≤ L_s * ‖x₁ - x₂‖)
    (hDrift : ∀ t : ℝ, ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ∀ c : Y,
      |s t c x - s t₀ c x| ≤ L_t * |t - t₀|) :
    ∀ t : ℝ,
      |t - t₀| <
        coverStabilityRadius (fun j => winnerMargin (s t₀) (C.label j) (hy (C.label j)))
          (2 * L_s) C S hS / (2 * L_t) →
      ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
        IsStrictWinner (s t) (C.label i) x := by
  intro t ht
  have hmul := (lt_div_iff₀ (show 0 < 2 * L_t by linarith)).mp ht
  exact multiclass_score_perturbation_stability hS hy hLs hLip fun i hi x hx c => by
    linarith [hDrift t i hi x hx c]

/-- Linear weight-interpolation safe corridor `(1 - t) W₀ + t W₁`. -/
theorem linear_weight_interpolation_safe_corridor
    {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    [Fintype Y] [DecidableEq Y]
    {a₀ a₁ : Y → V} {b₀ b₁ : Y → ℝ} {C : BallCover V Y I} {S : Finset I} (hS : S.Nonempty)
    (hy : ∀ y : Y, (Finset.univ.erase y).Nonempty)
    {L_s R Δ_w Δ_b : ℝ} (hLs : 0 ≤ L_s) (hStep : 0 < Δ_w * R + Δ_b)
    (ha_bound : ∀ c : Y, ‖a₀ c‖ ≤ L_s)
    (hΔw : ∀ c : Y, ‖a₁ c - a₀ c‖ ≤ Δ_w)
    (hΔb : ∀ c : Y, |b₁ c - b₀ c| ≤ Δ_b)
    (hball_R : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ‖x‖ ≤ R) :
    let s : ℝ → Y → V → ℝ := fun t c x =>
      inner ℝ ((1 - t) • a₀ c + t • a₁ c) x + ((1 - t) * b₀ c + t * b₁ c)
    ∀ t : ℝ,
      |t| <
        coverStabilityRadius (fun j => winnerMargin (s 0) (C.label j) (hy (C.label j)))
          (2 * L_s) C S hS / (2 * (Δ_w * R + Δ_b)) →
      ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
        IsStrictWinner (s t) (C.label i) x := by
  intro s t ht
  have hLip : ∀ c : Y, ∀ x₁ x₂ : V, |s 0 c x₁ - s 0 c x₂| ≤ L_s * ‖x₁ - x₂‖ := fun c x₁ x₂ => by
    dsimp only [s]; simp only [sub_zero, one_smul, zero_smul, add_zero, one_mul, zero_mul]
    exact linear_score_lipschitz ha_bound c x₁ x₂
  have hDrift : ∀ u : ℝ, ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ∀ c : Y,
      |s u c x - s 0 c x| ≤ (Δ_w * R + Δ_b) * |u - 0| := by
    intro u i hi x hx c
    have hvec : ((1 - u) • a₀ c + u • a₁ c) - a₀ c = u • (a₁ c - a₀ c) := by
      rw [sub_smul, one_smul, smul_sub]; abel
    have hdiff : s u c x - s 0 c x = u * inner ℝ (a₁ c - a₀ c) x + u * (b₁ c - b₀ c) := by
      dsimp only [s]; simp only [sub_zero, one_smul, zero_smul, add_zero, one_mul, zero_mul]
      have hin : inner ℝ ((1 - u) • a₀ c + u • a₁ c) x - inner ℝ (a₀ c) x =
          u * inner ℝ (a₁ c - a₀ c) x := by
        rw [← inner_sub_left, hvec, real_inner_smul_left]
      linarith
    have hinner : |inner ℝ (a₁ c - a₀ c) x| ≤ Δ_w * R :=
      (abs_real_inner_le_norm _ _).trans
        (mul_le_mul (hΔw c) (hball_R i hi x hx) (norm_nonneg x) ((norm_nonneg _).trans (hΔw c)))
    rw [hdiff, sub_zero]
    have htri : |u * inner ℝ (a₁ c - a₀ c) x + u * (b₁ c - b₀ c)| ≤
        |u| * |inner ℝ (a₁ c - a₀ c) x| + |u| * |b₁ c - b₀ c| := by
      simpa only [abs_mul] using abs_add_le (u * inner ℝ (a₁ c - a₀ c) x) (u * (b₁ c - b₀ c))
    linarith [mul_le_mul_of_nonneg_left hinner (abs_nonneg u),
      mul_le_mul_of_nonneg_left (hΔb c) (abs_nonneg u)]
  exact multiclass_safe_trajectory_corridor hS hy hLs hStep hLip hDrift t
    (by simpa only [sub_zero] using ht)

/-- Coordinatewise `Δ`-quantization safe corridor (`Δ √n R + 2 δ_b < η*`). -/
theorem linear_quantization_safe_corridor {n : ℕ} [Fintype Y] [DecidableEq Y]
    {a₀ : Y → EuclideanSpace ℝ (Fin n)} {b₀ bq : Y → ℝ}
    {q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)}
    {C : BallCover (EuclideanSpace ℝ (Fin n)) Y I} {S : Finset I} (hS : S.Nonempty)
    (hy : ∀ y : Y, (Finset.univ.erase y).Nonempty)
    {L_s R Δ δ_b : ℝ} (hLs : 0 ≤ L_s) (hΔ : 0 ≤ Δ)
    (ha_bound : ∀ c : Y, ‖a₀ c‖ ≤ L_s)
    (hq : IsCoordQuantizer Δ q)
    (hb_err : ∀ c : Y, |bq c - b₀ c| ≤ δ_b)
    (hball_R : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ‖x‖ ≤ R)
    (hsafe : Δ * Real.sqrt (n : ℝ) * R + 2 * δ_b <
      coverStabilityRadius
        (fun j => winnerMargin (fun c x => inner ℝ (a₀ c) x + b₀ c) (C.label j) (hy (C.label j)))
        (2 * L_s) C S hS) :
    ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      IsStrictWinner (fun c z => inner ℝ (q (a₀ c)) z + bq c) (C.label i) x := by
  let s₀ : Y → EuclideanSpace ℝ (Fin n) → ℝ := fun c x => inner ℝ (a₀ c) x + b₀ c
  let sq : Y → EuclideanSpace ℝ (Fin n) → ℝ := fun c x => inner ℝ (q (a₀ c)) x + bq c
  refine multiclass_score_perturbation_stability (s := s₀) (s' := sq) hS hy hLs
    (fun c x₁ x₂ => linear_score_lipschitz (b₀ := b₀) ha_bound c x₁ x₂) fun i hi x hx c => ?_
  have hdiff : sq c x - s₀ c x = inner ℝ (q (a₀ c) - a₀ c) x + (bq c - b₀ c) := by
    dsimp only [sq, s₀]; rw [inner_sub_left]; ring
  have hinner : |inner ℝ (q (a₀ c) - a₀ c) x| ≤ ((Δ / 2) * Real.sqrt (n : ℝ)) * R :=
    (abs_real_inner_le_norm _ _).trans
      (mul_le_mul (coord_quantizer_l2_error_le hΔ hq (a₀ c)) (hball_R i hi x hx)
        (norm_nonneg x) (by positivity))
  have htot : |sq c x - s₀ c x| ≤ ((Δ / 2) * Real.sqrt (n : ℝ)) * R + δ_b := by
    rw [hdiff]; exact (abs_add_le _ _).trans (add_le_add hinner (hb_err c))
  linarith

/-- Bi-Lipschitz residual-block pullback safe trajectory corridor. -/
theorem resBlock_pullback_safe_corridor [CompleteSpace E]
    {f : ℝ → E → E} {M : ℝ → I → E → ℝ} {D : ℝ → E → Y}
    {K : Set E} {C : BallCover E Y I} {S : Finset I} (hS : S.Nonempty)
    {K_f L_M L_ft L_Mt t₀ : ℝ}
    (hKf0 : 0 ≤ K_f) (hKf1 : K_f < 1) (hLM : 0 ≤ L_M) (hStep : 0 < L_Mt + L_M * L_ft)
    (hcov : K ⊆ ⋃ i ∈ S, Metric.closedBall (C.center i) (C.radius i))
    (hLip_f : ∀ t : ℝ, ∀ x y : E, ‖f t x - f t y‖ ≤ K_f * ‖x - y‖)
    (hDrift_f : ∀ t : ℝ, ∀ x : E, ‖f t x - f t₀ x‖ ≤ L_ft * |t - t₀|)
    (hLip_M : ∀ t : ℝ, ∀ i ∈ S, ∀ x y : E, |M t i x - M t i y| ≤ L_M * ‖x - y‖)
    (hDrift_M : ∀ t : ℝ, ∀ i ∈ S, ∀ z : E, |M t i z - M t₀ i z| ≤ L_Mt * |t - t₀|)
    (hD : ∀ t : ℝ, ∀ i ∈ S, ∀ z : E, 0 < M t i z → D t z = C.label i) :
    let P : ℝ → I → E → ℝ := fun t i x => M t i (resBlock (f t) x)
    let Dp : ℝ → E → Y := fun t x => D t (resBlock (f t) x)
    ∀ t : ℝ,
      |t - t₀| < coverStabilityRadius (P t₀) (L_M * (1 + K_f)) C S hS / (L_Mt + L_M * L_ft) →
      IsCertifiedCover (Dp t) K S C ∧
      (∀ x ∈ K, Dp t x = Dp t₀ x) ∧
      (∀ y y₁ y₂ : Y,
        (LabelOccurs (Dp t) y ↔ LabelOccurs (D t) y) ∧
        (BoundaryAdjacent (Dp t) y₁ y₂ ↔ BoundaryAdjacent (D t) y₁ y₂) ∧
        (IsPathConnected (DecisionCell (Dp t) y) ↔ IsPathConnected (DecisionCell (D t) y))) := by
  intro P Dp t ht
  have hLipP : ∀ i ∈ S, ∀ x y : E, |P t₀ i x - P t₀ i y| ≤ (L_M * (1 + K_f)) * ‖x - y‖ :=
    fun i hi x y => by
      have h1 := (hLip_M t₀ i hi _ _).trans
        (mul_le_mul_of_nonneg_left (resBlock_bilipschitz (hLip_f t₀) x y).2 hLM)
      simpa only [P, mul_assoc] using h1
  have hDriftP : ∀ u : ℝ, ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      |P u i x - P t₀ i x| ≤ (L_Mt + L_M * L_ft) * |u - t₀| := by
    intro u i hi x _
    have hres : resBlock (f u) x - resBlock (f t₀) x = f u x - f t₀ x := by unfold resBlock; abel
    have h1 : |M u i (resBlock (f u) x) - M u i (resBlock (f t₀) x)| ≤ L_M * (L_ft * |u - t₀|) :=
      (hLip_M u i hi _ _).trans (by rw [hres]; exact mul_le_mul_of_nonneg_left (hDrift_f u x) hLM)
    have hsplit : P u i x - P t₀ i x =
        (M u i (resBlock (f u) x) - M u i (resBlock (f t₀) x)) +
        (M u i (resBlock (f t₀) x) - M t₀ i (resBlock (f t₀) x)) := by dsimp only [P]; ring
    have htri := (abs_add_le _ _).trans (add_le_add h1 (hDrift_M u i hi (resBlock (f t₀) x)))
    rw [hsplit]; linarith
  have hcorr := safe_trajectory_corridor hS (mul_nonneg hLM (by linarith)) hStep hcov
    hLipP (fun u i hi x hpos => hD u i hi (resBlock (f u) x) hpos) hDriftP t ht
  refine ⟨hcorr.2.1, hcorr.2.2.1, fun y y₁ y₂ => ?_⟩
  let e : E ≃ₜ E := (resBlockHomeomorph hKf0 hKf1 (hLip_f t)).symm
  change (LabelOccurs (D t ∘ e.symm) y ↔ _) ∧
    (BoundaryAdjacent (D t ∘ e.symm) y₁ y₂ ↔ _) ∧
    (IsPathConnected (DecisionCell (D t ∘ e.symm) y) ↔ _)
  exact ⟨labelOccurs_homeomorph_iff e (D t) y,
    boundaryAdjacent_homeomorph_iff e (D t) y₁ y₂,
    isPathConnected_decisionCell_homeomorph_iff e (D t) y⟩

end SafeTrajectoryCorridor

/-! ============================================================================================
    PART III: COMPOSITIONAL PULLBACK ALGEBRA, TOPOLOGICAL FOLDING & COMPRESSION DICHOTOMY
    ============================================================================================ -/

/-! ## Section 3.1: Contravariant Pullback Functor on Decision Topologies -/

section PullbackFunctor

/-- Contravariant pullback of a downstream decision map `D : Y → Dec` along `F : X → Y`. -/
def pullbackDecision {X Y Dec : Type*} (F : X → Y) (D : Y → Dec) : X → Dec :=
  D ∘ F

theorem pullbackDecision_id {X Dec : Type*} (D : X → Dec) :
    pullbackDecision id D = D :=
  rfl

theorem pullbackDecision_comp {X Y Z Dec : Type*} (G : Y → Z) (F : X → Y) (D : Z → Dec) :
    pullbackDecision (G ∘ F) D = pullbackDecision F (pullbackDecision G D) :=
  rfl

theorem decisionCell_pullback {X Y Dec : Type*} (F : X → Y) (D : Y → Dec) (y : Dec) :
    DecisionCell (pullbackDecision F D) y = F ⁻¹' DecisionCell D y :=
  rfl

theorem labelOccurs_pullback_imp {X Y Dec : Type*} (F : X → Y) (D : Y → Dec) (y : Dec)
    (h : LabelOccurs (pullbackDecision F D) y) : LabelOccurs D y := by
  rcases h with ⟨x, hx⟩; exact ⟨F x, hx⟩

theorem labelOccurs_pullback_iff_of_surjective {X Y Dec : Type*} {F : X → Y}
    (hsurj : Function.Surjective F) (D : Y → Dec) (y : Dec) :
    LabelOccurs (pullbackDecision F D) y ↔ LabelOccurs D y := by
  constructor
  · exact labelOccurs_pullback_imp F D y
  · rintro ⟨z, hz⟩; rcases hsurj z with ⟨x, rfl⟩; exact ⟨x, hz⟩

/-- Boundary-adjacency nerve pushforward under any continuous representation map `F`. -/
theorem boundaryAdjacent_pullback_imp {X Y Dec : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    {F : X → Y} (hF : Continuous F) (D : Y → Dec) {y₁ y₂ : Dec}
    (hadj : BoundaryAdjacent (pullbackDecision F D) y₁ y₂) :
    BoundaryAdjacent D y₁ y₂ := by
  rcases hadj with ⟨x, hx₁, hx₂⟩
  refine ⟨F x, ?_, ?_⟩
  · exact closure_mono (Set.image_preimage_subset F (DecisionCell D y₁))
      (image_closure_subset_closure_image hF ⟨x, hx₁, rfl⟩)
  · exact closure_mono (Set.image_preimage_subset F (DecisionCell D y₂))
      (image_closure_subset_closure_image hF ⟨x, hx₂, rfl⟩)

/-- Intra-cell path pushforward under any continuous `F`. -/
theorem cellJoined_pullback_pushforward {X Y Dec : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    {F : X → Y} (hF : Continuous F) (D : Y → Dec) (y : Dec) {x₁ x₂ : X}
    (hjoin : CellJoined (pullbackDecision F D) y x₁ x₂) :
    CellJoined D y (F x₁) (F x₂) := by
  rcases hjoin with ⟨γ, hγ⟩
  exact ⟨γ.map hF, fun t => hγ t⟩

theorem isPathConnected_pullback_pushforward {X Y Dec : Type*} [TopologicalSpace X]
    [TopologicalSpace Y] {F : X → Y} (hF : Continuous F) (D : Y → Dec) (y : Dec)
    (hpc : IsPathConnected (DecisionCell (pullbackDecision F D) y)) :
    IsPathConnected (F '' DecisionCell (pullbackDecision F D) y) :=
  hpc.image hF

theorem pullback_functoriality_and_pushforward {X Y Dec : Type*} [TopologicalSpace X]
    [TopologicalSpace Y] (F : X → Y) (hF : Continuous F) (D : Y → Dec) (y : Dec) :
    DecisionCell (pullbackDecision F D) y = F ⁻¹' DecisionCell D y ∧
    (∀ y₁ y₂ : Dec, BoundaryAdjacent (pullbackDecision F D) y₁ y₂ → BoundaryAdjacent D y₁ y₂) ∧
    (∀ x₁ x₂ : X, CellJoined (pullbackDecision F D) y x₁ x₂ → CellJoined D y (F x₁) (F x₂)) :=
  ⟨decisionCell_pullback F D y,
   fun _ _ h => boundaryAdjacent_pullback_imp hF D h,
   fun _ _ h => cellJoined_pullback_pushforward hF D y h⟩

/-- Pullback of IVT separation walls along continuous `F`. -/
theorem separation_wall_pullback {X Y Dec : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    (F : X → Y) (hF : Continuous F) (D : Y → Dec) (y : Dec)
    (φ : Y → ℝ) (hφ : Continuous φ) {t : ℝ} {x₁ x₂ : X}
    (h1 : φ (F x₁) < t) (h2 : t < φ (F x₂))
    (hwall : ∀ z ∈ DecisionCell D y, φ z ≠ t) :
    ¬ CellJoined (pullbackDecision F D) y x₁ x₂ :=
  separation_wall_disconnection (D := pullbackDecision F D) (y := y)
    (φ := φ ∘ F) (hφ.comp hF) t h1 h2 (fun x hφx hx => hwall (F x) hx hφx)

/-- Lipschitz margin-ball pullback soundness. -/
theorem pullback_lipschitz_margin_ball_sound
    {E₁ E₂ Dec : Type*} [NormedAddCommGroup E₁] [NormedAddCommGroup E₂]
    {F : E₁ → E₂} {D : E₂ → Dec} {y : Dec} {M : E₂ → ℝ} {L_F L_M r : ℝ} {x₀ : E₁}
    (hLF : 0 ≤ L_F) (hLM : 0 ≤ L_M)
    (hLipF : ∀ u v : E₁, ‖F u - F v‖ ≤ L_F * ‖u - v‖)
    (hLipM : ∀ u v : E₂, |M u - M v| ≤ L_M * ‖u - v‖)
    (hD : ∀ z : E₂, 0 < M z → D z = y)
    (hcert : (L_M * L_F) * r < M (F x₀)) :
    ∀ x ∈ Metric.closedBall x₀ r,
      M (F x₀) - (L_M * L_F) * r ≤ M (F x) ∧
      0 < M (F x) ∧
      pullbackDecision F D x = y := by
  have hLipComp : ∀ u v : E₁, |M (F u) - M (F v)| ≤ (L_M * L_F) * ‖u - v‖ := fun u v =>
    calc |M (F u) - M (F v)| ≤ L_M * ‖F u - F v‖ := hLipM (F u) (F v)
      _ ≤ L_M * (L_F * ‖u - v‖) := mul_le_mul_of_nonneg_left (hLipF u v) hLM
      _ = (L_M * L_F) * ‖u - v‖ := by ring
  intro x hx
  have h := lipschitz_margin_ball_slack_and_pos (mul_nonneg hLM hLF) hLipComp hcert x hx
  exact ⟨h.1, h.2, hD (F x) h.2⟩

/-- Zero-missed-island pullback across an upstream encoder `F`. -/
theorem pullback_zero_missed_island
    {E₁ E₂ Dec I : Type*} [NormedAddCommGroup E₂]
    {F : E₁ → E₂} {D : E₂ → Dec} {K₁ : Set E₁} {K₂ : Set E₂}
    {S : Finset I} {C : BallCover E₂ Dec I}
    (himg : F '' K₁ ⊆ K₂) (hcert : IsCertifiedCover D K₂ S C) :
    ∀ x ∈ K₁, ∃ i ∈ S, F x ∈ Metric.closedBall (C.center i) (C.radius i) ∧
      pullbackDecision F D x = C.label i :=
  fun x hx => zero_missed_island_of_finite_cover hcert (F x) (himg ⟨x, hx, rfl⟩)

end PullbackFunctor

/-! ## Section 3.2: Topological Folding Necessary Condition & ReLU Fold Witness -/

section TopologicalFolding

theorem homeomorph_pullback_isPathConnected_iff {X Y Dec : Type*} [TopologicalSpace X]
    [TopologicalSpace Y] (e : X ≃ₜ Y) (D : Y → Dec) (y : Dec) :
    IsPathConnected (DecisionCell (pullbackDecision e D) y) ↔
      IsPathConnected (DecisionCell D y) := by
  have h := isPathConnected_decisionCell_homeomorph_iff e.symm D y
  simpa [pullbackDecision, Homeomorph.symm_symm] using h

/-- **Topological Folding Necessary Condition for Disconnection:**
Creating disconnected pullback islands from a path-connected downstream cell strictly requires
non-homeomorphic representation `F`. -/
theorem folding_necessary_for_disconnection {X Y Dec : Type*} [TopologicalSpace X]
    [TopologicalSpace Y] (F : X → Y) (D : Y → Dec) (y : Dec)
    (hconn : IsPathConnected (DecisionCell D y))
    {x₁ x₂ : X} (hx₁ : x₁ ∈ DecisionCell (pullbackDecision F D) y)
    (hx₂ : x₂ ∈ DecisionCell (pullbackDecision F D) y)
    (hdisc : ¬ CellJoined (pullbackDecision F D) y x₁ x₂) :
    ∀ e : X ≃ₜ Y, (e : X → Y) ≠ F := by
  intro e he
  have hpc : IsPathConnected (DecisionCell (pullbackDecision F D) y) := by
    rw [← he]
    exact (homeomorph_pullback_isPathConnected_iff e D y).mpr hconn
  exact hdisc (hpc.joinedIn x₁ hx₁ x₂ hx₂)

theorem resBlock_cannot_disconnect_pathConnected_cell
    {E Dec : Type*} [NormedAddCommGroup E] [CompleteSpace E]
    {g : E → E} {K : ℝ} (hK0 : 0 ≤ K) (hK1 : K < 1)
    (hLip : ∀ x y : E, ‖g x - g y‖ ≤ K * ‖x - y‖)
    (D : E → Dec) (y : Dec) (hconn : IsPathConnected (DecisionCell D y))
    {x₁ x₂ : E} (hx₁ : x₁ ∈ DecisionCell (pullbackDecision (resBlock g) D) y)
    (hx₂ : x₂ ∈ DecisionCell (pullbackDecision (resBlock g) D) y) :
    CellJoined (pullbackDecision (resBlock g) D) y x₁ x₂ := by
  by_contra hdisc
  exact folding_necessary_for_disconnection (resBlock g) D y hconn hx₁ hx₂ hdisc
    (resBlockHomeomorph hK0 hK1 hLip) rfl

theorem resBlockIterate_cannot_disconnect_pathConnected_cell
    {E Dec : Type*} [NormedAddCommGroup E] [CompleteSpace E]
    {g : E → E} {K : ℝ} (hK0 : 0 ≤ K) (hK1 : K < 1)
    (hLip : ∀ x y : E, ‖g x - g y‖ ≤ K * ‖x - y‖) (d : ℕ)
    (D : E → Dec) (y : Dec) (hconn : IsPathConnected (DecisionCell D y))
    {x₁ x₂ : E} (hx₁ : x₁ ∈ DecisionCell (pullbackDecision ((resBlock g)^[d]) D) y)
    (hx₂ : x₂ ∈ DecisionCell (pullbackDecision ((resBlock g)^[d]) D) y) :
    CellJoined (pullbackDecision ((resBlock g)^[d]) D) y x₁ x₂ := by
  by_contra hdisc
  exact folding_necessary_for_disconnection ((resBlock g)^[d]) D y hconn hx₁ hx₂ hdisc
    (resBlockIterateHomeomorph hK0 hK1 hLip d) rfl

theorem evalResStack_cannot_disconnect_pathConnected_cell
    {E Dec : Type*} [NormedAddCommGroup E] [CompleteSpace E]
    (blocks : List ((E → E) × ℝ))
    (hblocks : ∀ b ∈ blocks, 0 ≤ b.2 ∧ b.2 < 1 ∧ ∀ x y : E, ‖b.1 x - b.1 y‖ ≤ b.2 * ‖x - y‖)
    (D : E → Dec) (y : Dec) (hconn : IsPathConnected (DecisionCell D y))
    {x₁ x₂ : E}
    (hx₁ : x₁ ∈ DecisionCell (pullbackDecision (evalResStack (blocks.map Prod.fst)) D) y)
    (hx₂ : x₂ ∈ DecisionCell (pullbackDecision (evalResStack (blocks.map Prod.fst)) D) y) :
    CellJoined (pullbackDecision (evalResStack (blocks.map Prod.fst)) D) y x₁ x₂ := by
  by_contra hdisc
  refine folding_necessary_for_disconnection (evalResStack (blocks.map Prod.fst)) D y hconn
    hx₁ hx₂ hdisc (evalResStackHomeomorph blocks hblocks) ?_
  funext x
  exact evalResStackHomeomorph_apply blocks hblocks x

theorem folding_necessary_for_prenorm_disconnection
    {X E : Type*} [TopologicalSpace X] [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (F : X → E) {D eps b : ℝ} {w : E} (hD : 0 < D) (heps : 0 < eps) (hw : w ≠ 0)
    {x₁ x₂ : X}
    (hx₁ : x₁ ∈ DecisionCell (pullbackDecision F (fun z => decide (0 < prenormRead D eps w b z))) true)
    (hx₂ : x₂ ∈ DecisionCell (pullbackDecision F (fun z => decide (0 < prenormRead D eps w b z))) true)
    (hdisc : ¬ CellJoined (pullbackDecision F (fun z => decide (0 < prenormRead D eps w b z))) true x₁ x₂) :
    ∀ e : X ≃ₜ E, (e : X → E) ≠ F := by
  have hcell_eq :
      DecisionCell (fun z : E => decide (0 < prenormRead D eps w b z)) true =
        {z : E | 0 < prenormRead D eps w b z} := by
    ext z; simp [DecisionCell]
  have hne : {z : E | 0 < prenormRead D eps w b z}.Nonempty :=
    ⟨F x₁, by simpa [DecisionCell, pullbackDecision] using hx₁⟩
  have hconn : IsPathConnected
      (DecisionCell (fun z : E => decide (0 < prenormRead D eps w b z)) true) := by
    rw [hcell_eq]
    exact prenorm_strict_pos_isPathConnected hD heps hw hne
  exact folding_necessary_for_disconnection F _ true hconn hx₁ hx₂ hdisc

theorem open_map_folding_not_bijective {X Y Dec : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    (F : X → Y) (hF : Continuous F) (hopen : IsOpenMap F) (D : Y → Dec) (y : Dec)
    (hconn : IsPathConnected (DecisionCell D y))
    {x₁ x₂ : X} (hx₁ : x₁ ∈ DecisionCell (pullbackDecision F D) y)
    (hx₂ : x₂ ∈ DecisionCell (pullbackDecision F D) y)
    (hdisc : ¬ CellJoined (pullbackDecision F D) y x₁ x₂) :
    ¬ Function.Bijective F := by
  intro hbij
  let e : X ≃ₜ Y :=
    { toEquiv := Equiv.ofBijective F hbij
      continuous_toFun := hF
      continuous_invFun := by
        rw [continuous_def]
        intro U hU
        have hpre : (Equiv.ofBijective F hbij).symm ⁻¹' U = F '' U := by
          ext z; constructor
          · intro hz; exact ⟨(Equiv.ofBijective F hbij).symm z, hz, (Equiv.ofBijective F hbij).apply_symm_apply z⟩
          · rintro ⟨x, hx, rfl⟩
            change (Equiv.ofBijective F hbij).symm ((Equiv.ofBijective F hbij) x) ∈ U
            rwa [Equiv.symm_apply_apply]
        change IsOpen ((Equiv.ofBijective F hbij).symm ⁻¹' U)
        rw [hpre]; exact hopen U hU }
  exact folding_necessary_for_disconnection F D y hconn hx₁ hx₂ hdisc e rfl

theorem closed_map_folding_not_bijective {X Y Dec : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    (F : X → Y) (hF : Continuous F) (hclosed : IsClosedMap F) (D : Y → Dec) (y : Dec)
    (hconn : IsPathConnected (DecisionCell D y))
    {x₁ x₂ : X} (hx₁ : x₁ ∈ DecisionCell (pullbackDecision F D) y)
    (hx₂ : x₂ ∈ DecisionCell (pullbackDecision F D) y)
    (hdisc : ¬ CellJoined (pullbackDecision F D) y x₁ x₂) :
    ¬ Function.Bijective F := by
  intro hbij
  let e : X ≃ₜ Y :=
    { toEquiv := Equiv.ofBijective F hbij
      continuous_toFun := hF
      continuous_invFun := by
        rw [continuous_iff_isClosed]
        intro C hC
        have hpre : (Equiv.ofBijective F hbij).symm ⁻¹' C = F '' C := by
          ext z; constructor
          · intro hz; exact ⟨(Equiv.ofBijective F hbij).symm z, hz, (Equiv.ofBijective F hbij).apply_symm_apply z⟩
          · rintro ⟨x, hx, rfl⟩
            change (Equiv.ofBijective F hbij).symm ((Equiv.ofBijective F hbij) x) ∈ C
            rwa [Equiv.symm_apply_apply]
        change IsClosed ((Equiv.ofBijective F hbij).symm ⁻¹' C)
        rw [hpre]; exact hclosed C hC }
  exact folding_necessary_for_disconnection F D y hconn hx₁ hx₂ hdisc e rfl

/-- Exact 2-neuron 1-D ReLU fold `max(0, x) + max(0, -x) = |x|`. -/
def reluAbsFold (x : ℝ) : ℝ :=
  max 0 x + max 0 (-x)

/-- Downstream half-line decision head `z ↦ decide (1 < z)`. -/
noncomputable def halfLineDec (z : ℝ) : Bool :=
  decide (1 < z)

theorem reluAbsFold_eq_abs (x : ℝ) : reluAbsFold x = |x| := by
  unfold reluAbsFold
  rcases le_total 0 x with hx | hx
  · rw [max_eq_right hx, max_eq_left (by linarith), abs_of_nonneg hx, add_zero]
  · rw [max_eq_left hx, max_eq_right (by linarith), abs_of_nonpos hx, zero_add]

theorem reluAbsFold_continuous : Continuous reluAbsFold := by
  rw [show reluAbsFold = abs from funext reluAbsFold_eq_abs]
  exact continuous_abs

theorem reluAbsFold_not_injective : ¬ Function.Injective reluAbsFold := by
  intro hinj
  have h : reluAbsFold (-2) = reluAbsFold 2 := by
    rw [reluAbsFold_eq_abs, reluAbsFold_eq_abs]; norm_num
  exact (by norm_num : (-2 : ℝ) ≠ 2) (hinj h)

theorem halfLineDec_cell_eq_Ioi : DecisionCell halfLineDec true = Set.Ioi (1 : ℝ) := by
  ext z; simp [DecisionCell, halfLineDec]

/-- **Explicit 1-D ReLU Fold Disconnection Witness:**
`reluAbsFold(x) = |x|` pulls back the convex, path-connected half-line `(1, ∞)` into two
disconnected islands `(-∞, -1) ∪ (1, ∞)` separated by `x = 0`. -/
theorem relu_fold_splits_connected_halfLine :
    Continuous reluAbsFold ∧
    (∀ x : ℝ, reluAbsFold x = |x|) ∧
    Convex ℝ (DecisionCell halfLineDec true) ∧
    IsPathConnected (DecisionCell halfLineDec true) ∧
    (-2 : ℝ) ∈ DecisionCell (pullbackDecision reluAbsFold halfLineDec) true ∧
    (2 : ℝ) ∈ DecisionCell (pullbackDecision reluAbsFold halfLineDec) true ∧
    ¬ CellJoined (pullbackDecision reluAbsFold halfLineDec) true (-2) 2 ∧
    ¬ IsPathConnected (DecisionCell (pullbackDecision reluAbsFold halfLineDec) true) ∧
    ¬ Function.Injective reluAbsFold := by
  have hconv : Convex ℝ (DecisionCell halfLineDec true) := by
    rw [halfLineDec_cell_eq_Ioi]; exact convex_Ioi (1 : ℝ)
  have hpc : IsPathConnected (DecisionCell halfLineDec true) :=
    hconv.isPathConnected ⟨2, by rw [halfLineDec_cell_eq_Ioi]; norm_num⟩
  have hm2 : (-2 : ℝ) ∈ DecisionCell (pullbackDecision reluAbsFold halfLineDec) true := by
    simp [DecisionCell, pullbackDecision, halfLineDec, reluAbsFold_eq_abs]
  have hp2 : (2 : ℝ) ∈ DecisionCell (pullbackDecision reluAbsFold halfLineDec) true := by
    simp [DecisionCell, pullbackDecision, halfLineDec, reluAbsFold_eq_abs]
  have hdisc : ¬ CellJoined (pullbackDecision reluAbsFold halfLineDec) true (-2) 2 := by
    apply separation_wall_disconnection (D := pullbackDecision reluAbsFold halfLineDec) (y := true)
      (φ := id) continuous_id (0 : ℝ) (by norm_num) (by norm_num)
    intro x h0 hx
    have hx0 : x = 0 := h0
    rw [hx0] at hx
    simp [pullbackDecision, halfLineDec, reluAbsFold_eq_abs] at hx
    linarith
  have hnotpc : ¬ IsPathConnected (DecisionCell (pullbackDecision reluAbsFold halfLineDec) true) :=
    fun h => hdisc (h.joinedIn (-2) hm2 2 hp2)
  exact ⟨reluAbsFold_continuous, reluAbsFold_eq_abs, hconv, hpc, hm2, hp2, hdisc, hnotpc,
    reluAbsFold_not_injective⟩

end TopologicalFolding

/-! ## Section 3.3: Benign Compression vs. Irreversible Destructive Fiber Collapse (`CMD ≥ W / 2`) -/

section BenignVsDestructiveCompression

/-- Deterministic Moore-style transition system over action alphabet `Act` and observation space
`Obs`. -/
structure MooreMachine (Act Obs : Type*) where
  State : Type*
  observe : State → Obs
  step : Act → State → State

/-- Action-word execution `run M w x` folding left across a finite word `w : List Act`. -/
def MooreMachine.run {Act Obs : Type*} (M : MooreMachine Act Obs) :
    List Act → M.State → M.State
  | [], x => x
  | a :: ws, x => M.run ws (M.step a x)

/-- Complete future behavioral signature `w ↦ M.observe (M.run w x)`. -/
def MooreMachine.behavior {Act Obs : Type*} (M : MooreMachine Act Obs) (x : M.State) :
    List Act → Obs :=
  fun w => M.observe (M.run w x)

/-- Depth-`n` behavioral indistinguishability on `M`. -/
def MooreMachine.DepthEq {Act Obs : Type*} (M : MooreMachine Act Obs) :
    ℕ → M.State → M.State → Prop
  | 0, x, y => M.observe x = M.observe y
  | n + 1, x, y => M.observe x = M.observe y ∧ ∀ a : Act, M.DepthEq n (M.step a x) (M.step a y)

/-- Complete future equivalence (Myhill–Nerode / Moore behavioral equivalence). -/
def MooreMachine.FutureEq {Act Obs : Type*} (M : MooreMachine Act Obs) (x y : M.State) : Prop :=
  ∀ w : List Act, M.observe (M.run w x) = M.observe (M.run w y)

theorem MooreMachine.depthEq_iff_words {Act Obs : Type*} (M : MooreMachine Act Obs) :
    ∀ (n : ℕ) (x y : M.State),
      M.DepthEq n x y ↔ ∀ w : List Act, w.length ≤ n → M.observe (M.run w x) = M.observe (M.run w y)
  | 0, x, y => by
    constructor
    · intro h w hw
      cases w with
      | nil => exact h
      | cons _ _ => simp at hw
    · intro h; exact h [] (by simp)
  | n + 1, x, y => by
    constructor
    · rintro ⟨h0, hstep⟩ w hw
      cases w with
      | nil => exact h0
      | cons a ws =>
        exact (M.depthEq_iff_words n (M.step a x) (M.step a y)).mp (hstep a) ws (by simpa using hw)
    · intro h
      refine ⟨h [] (by simp), fun a => (M.depthEq_iff_words n (M.step a x) (M.step a y)).mpr ?_⟩
      intro ws hws
      exact h (a :: ws) (by simpa using hws)

theorem MooreMachine.futureEq_iff_forall_depthEq {Act Obs : Type*} (M : MooreMachine Act Obs)
    (x y : M.State) :
    M.FutureEq x y ↔ ∀ n : ℕ, M.DepthEq n x y := by
  constructor
  · intro h n; exact (M.depthEq_iff_words n x y).mpr fun w _ => h w
  · intro h w; exact (M.depthEq_iff_words w.length x y).mp (h w.length) w le_rfl

theorem MooreMachine.depthEq_refl {Act Obs : Type*} (M : MooreMachine Act Obs) (n : ℕ) (x : M.State) :
    M.DepthEq n x x :=
  (M.depthEq_iff_words n x x).mpr fun _ _ => rfl

theorem MooreMachine.depthEq_symm {Act Obs : Type*} (M : MooreMachine Act Obs) {n : ℕ}
    {x y : M.State} (h : M.DepthEq n x y) : M.DepthEq n y x :=
  (M.depthEq_iff_words n y x).mpr fun w hw => ((M.depthEq_iff_words n x y).mp h w hw).symm

theorem MooreMachine.depthEq_trans {Act Obs : Type*} (M : MooreMachine Act Obs) {n : ℕ}
    {x y z : M.State} (h1 : M.DepthEq n x y) (h2 : M.DepthEq n y z) : M.DepthEq n x z :=
  (M.depthEq_iff_words n x z).mpr fun w hw =>
    ((M.depthEq_iff_words n x y).mp h1 w hw).trans ((M.depthEq_iff_words n y z).mp h2 w hw)

theorem MooreMachine.depthEq_mono {Act Obs : Type*} (M : MooreMachine Act Obs) {m n : ℕ}
    (hmn : m ≤ n) {x y : M.State} (h : M.DepthEq n x y) : M.DepthEq m x y :=
  (M.depthEq_iff_words m x y).mpr fun w hw =>
    (M.depthEq_iff_words n x y).mp h w (hw.trans hmn)

theorem MooreMachine.depthEq_stabilize {Act Obs : Type*} (M : MooreMachine Act Obs) {n : ℕ}
    (hstab : ∀ x y : M.State, M.DepthEq n x y → M.DepthEq (n + 1) x y) :
    ∀ k : ℕ, ∀ x y : M.State, M.DepthEq n x y → M.DepthEq (n + k) x y := by
  intro k
  induction k with
  | zero => intro x y h; simpa using h
  | succ k ih =>
    intro x y h
    have h1 := hstab x y h
    change M.DepthEq (n + k + 1) x y
    refine ⟨h1.1, fun a => ih (M.step a x) (M.step a y) (h1.2 a)⟩

/-- **Finite-Carrier Moore Stabilization Bound (`N - 1`):**
On any finite-state `MooreMachine M` with `N = Fintype.card M.State`, two states are future-equivalent
iff they agree on all words of length `≤ N - 1`. -/
theorem MooreMachine.finite_moore_bound {Act Obs : Type*} (M : MooreMachine Act Obs)
    [Fintype M.State] (x y : M.State) :
    M.FutureEq x y ↔ M.DepthEq (Fintype.card M.State - 1) x y := by
  classical
  constructor
  · intro h; exact (M.futureEq_iff_forall_depthEq x y).mp h _
  · intro hN
    set N := Fintype.card M.State
    have hne : Nonempty M.State := ⟨x⟩
    have hNpos : 1 ≤ N := Fintype.card_pos
    let cls : ℕ → M.State → Finset M.State := fun k u =>
      Finset.univ.filter (fun v => M.DepthEq k u v)
    let C : ℕ → Finset (Finset M.State) := fun k => Finset.univ.image (cls k)
    have hcls_eq : ∀ k u v, cls k u = cls k v ↔ M.DepthEq k u v := by
      intro k u v; constructor
      · intro heq
        have hv : v ∈ cls k v := by simp [cls, M.depthEq_refl]
        rw [← heq] at hv
        exact (Finset.mem_filter.mp hv).2
      · intro h
        ext z; simp only [cls, Finset.mem_filter, Finset.mem_univ, true_and]
        exact ⟨fun huz => M.depthEq_trans (M.depthEq_symm h) huz, fun hvz => M.depthEq_trans h hvz⟩
    have hC_le : ∀ k, (C k).card ≤ N := fun k =>
      (Finset.card_image_le).trans (by simp [N])
    have hC0_ge : 1 ≤ (C 0).card :=
      Finset.card_pos.mpr ⟨cls 0 x, Finset.mem_image_of_mem _ (Finset.mem_univ x)⟩
    have hstrict : ∀ k, (∃ u v : M.State, M.DepthEq k u v ∧ ¬ M.DepthEq (k + 1) u v) →
        (C k).card < (C (k + 1)).card := by
      rintro k ⟨u, v, hkuv, hnot⟩
      have hsub_inj : ∃ f : Finset M.State → Finset M.State,
          (∀ S ∈ C (k + 1), f S ∈ C k) ∧
          (∀ T ∈ C k, ∃ S ∈ C (k + 1), f S = T) ∧
          ∃ S₁ ∈ C (k + 1), ∃ S₂ ∈ C (k + 1), S₁ ≠ S₂ ∧ f S₁ = f S₂ := by
        let pick : Finset M.State → M.State := fun S =>
          if h : S.Nonempty then h.choose else x
        let f : Finset M.State → Finset M.State := fun S => cls k (pick S)
        have hf_cls : ∀ a : M.State, f (cls (k + 1) a) = cls k a := by
          intro a
          have hne_a : (cls (k + 1) a).Nonempty := ⟨a, by simp [cls, M.depthEq_refl]⟩
          have hmem : hne_a.choose ∈ cls (k + 1) a := hne_a.choose_spec
          have hdeq : M.DepthEq (k + 1) a hne_a.choose := (Finset.mem_filter.mp hmem).2
          have hdk : M.DepthEq k hne_a.choose a := M.depthEq_symm (M.depthEq_mono (Nat.le_succ k) hdeq)
          change cls k (if h : (cls (k + 1) a).Nonempty then h.choose else x) = cls k a
          rw [dif_pos hne_a]
          exact (hcls_eq k _ _).mpr hdk
        refine ⟨f, ?_, ?_, cls (k + 1) u, Finset.mem_image_of_mem _ (Finset.mem_univ u),
          cls (k + 1) v, Finset.mem_image_of_mem _ (Finset.mem_univ v), ?_, ?_⟩
        · intro S hS
          rcases Finset.mem_image.mp hS with ⟨a, _, rfl⟩
          rw [hf_cls a]; exact Finset.mem_image_of_mem _ (Finset.mem_univ a)
        · intro T hT
          rcases Finset.mem_image.mp hT with ⟨a, _, rfl⟩
          exact ⟨cls (k + 1) a, Finset.mem_image_of_mem _ (Finset.mem_univ a), hf_cls a⟩
        · intro heq; exact hnot ((hcls_eq (k + 1) u v).mp heq)
        · rw [hf_cls u, hf_cls v]; exact (hcls_eq k u v).mpr hkuv
      rcases hsub_inj with ⟨f, hmaps, hsurj, S₁, hS₁, S₂, hS₂, hneS, hfeq⟩
      have himg_eq : (C (k + 1)).image f = C k := by
        ext T; constructor
        · intro hT; rcases Finset.mem_image.mp hT with ⟨S, hS, rfl⟩; exact hmaps S hS
        · intro hT; rcases hsurj T hT with ⟨S, hS, rfl⟩; exact Finset.mem_image_of_mem f hS
      have hlt_img : ((C (k + 1)).image f).card < (C (k + 1)).card := by
        have herase : (C (k + 1)).image f = ((C (k + 1)).erase S₂).image f := by
          ext T; simp only [Finset.mem_image, Finset.mem_erase]
          constructor
          · rintro ⟨S, hS, rfl⟩
            by_cases hSS₂ : S = S₂
            · subst hSS₂; exact ⟨S₁, ⟨hneS, hS₁⟩, hfeq⟩
            · exact ⟨S, ⟨hSS₂, hS⟩, rfl⟩
          · rintro ⟨S, ⟨_, hS⟩, rfl⟩; exact ⟨S, hS, rfl⟩
        rw [herase]
        exact (Finset.card_image_le).trans_lt (Finset.card_erase_lt_of_mem hS₂)
      rwa [himg_eq] at hlt_img
    have hex_stab : ∃ k ≤ N - 1, ∀ u v : M.State, M.DepthEq k u v → M.DepthEq (k + 1) u v := by
      by_contra hno
      push Not at hno
      have hgrow : ∀ j ≤ N, j + 1 ≤ (C j).card := by
        intro j
        induction j with
        | zero => intro _; exact hC0_ge
        | succ m ih =>
          intro hm
          have hm1 : m ≤ N - 1 := by omega
          have hlt := hstrict m (hno m hm1)
          have ihm := ih (by omega)
          omega
      have hbad := hgrow N le_rfl
      have hleN := hC_le N
      omega
    rcases hex_stab with ⟨k, hk_le, hstab⟩
    have hxy_k : M.DepthEq k x y := M.depthEq_mono hk_le hN
    refine (M.futureEq_iff_forall_depthEq x y).mpr fun n => ?_
    by_cases hnk : n ≤ k
    · exact M.depthEq_mono hnk hxy_k
    · have hsub : k + (n - k) = n := by omega
      rw [← hsub]
      exact M.depthEq_stabilize hstab (n - k) x y hxy_k

/-- Behavioral quotient setoid on `M.State`. -/
def MooreMachine.futureSetoid {Act Obs : Type*} (M : MooreMachine Act Obs) : Setoid M.State where
  r := M.FutureEq
  iseqv := ⟨fun _ _ => rfl, fun h w => (h w).symm, fun h1 h2 w => (h1 w).trans (h2 w)⟩

/-- Minimal behavioral quotient state space `M.State / FutureEq`. -/
def QuotientState {Act Obs : Type*} (M : MooreMachine Act Obs) : Type _ :=
  Quotient M.futureSetoid

/-- Canonical projection onto the behavioral quotient. -/
def quotientProj {Act Obs : Type*} (M : MooreMachine Act Obs) : M.State → QuotientState M :=
  Quotient.mk M.futureSetoid

theorem quotientProj_eq_iff {Act Obs : Type*} (M : MooreMachine Act Obs) (x y : M.State) :
    quotientProj M x = quotientProj M y ↔ M.FutureEq x y :=
  ⟨Quotient.exact, fun h => Quotient.sound h⟩

/-- Minimal behavioral quotient machine `quotientMachine M`. -/
def quotientMachine {Act Obs : Type*} (M : MooreMachine Act Obs) : MooreMachine Act Obs where
  State := QuotientState M
  observe := Quotient.lift M.observe (fun _ _ h => h [])
  step := fun a => Quotient.lift (fun x => quotientProj M (M.step a x))
    (fun _ _ h => Quotient.sound fun w => h (a :: w))

/-- Sound future congruence predicate for an equivalence relation on `M.State`. -/
def IsSoundFutureCongruence {Act Obs : Type*} (M : MooreMachine Act Obs)
    (R : M.State → M.State → Prop) : Prop :=
  (∀ x y, R x y → M.observe x = M.observe y) ∧
  (∀ a x y, R x y → R (M.step a x) (M.step a y))

/-- Exact deterministic causal abstraction (Moore-machine homomorphism). -/
structure CausalAbstraction {Act Obs : Type*} (X Y : MooreMachine Act Obs) where
  align : X.State → Y.State
  obs_faithful : ∀ x, Y.observe (align x) = X.observe x
  step_commute : ∀ a x, Y.step a (align x) = align (X.step a x)

/-- Isomorphism of Moore machines. -/
structure MachineIso {Act Obs : Type*} (X Y : MooreMachine Act Obs) where
  toAbs : CausalAbstraction X Y
  invAbs : CausalAbstraction Y X
  left_inv : ∀ x, invAbs.align (toAbs.align x) = x
  right_inv : ∀ y, toAbs.align (invAbs.align y) = y

/-- Two systems have the same dynamical decision quotient iff their minimal quotients are isomorphic. -/
def SameDynamicalQuotient {Act Obs : Type*} (X Y : MooreMachine Act Obs) : Prop :=
  Nonempty (MachineIso (quotientMachine X) (quotientMachine Y))

theorem CausalAbstraction.preserves_run {Act Obs : Type*} {X Y : MooreMachine Act Obs}
    (τ : CausalAbstraction X Y) :
    ∀ (w : List Act) (x : X.State), Y.run w (τ.align x) = τ.align (X.run w x)
  | [], _ => rfl
  | a :: ws, x => by
    simp only [MooreMachine.run, τ.step_commute]
    exact τ.preserves_run ws (X.step a x)

theorem CausalAbstraction.preserves_behavior {Act Obs : Type*} {X Y : MooreMachine Act Obs}
    (τ : CausalAbstraction X Y) (x : X.State) :
    Y.behavior (τ.align x) = X.behavior x := by
  funext w
  simp only [MooreMachine.behavior, τ.preserves_run, τ.obs_faithful]

theorem CausalAbstraction.kernel_le_futureEq {Act Obs : Type*} {X Y : MooreMachine Act Obs}
    (τ : CausalAbstraction X Y) {x₁ x₂ : X.State} (h : τ.align x₁ = τ.align x₂) :
    X.FutureEq x₁ x₂ := by
  intro w
  have hb := congrFun (τ.preserves_behavior x₁) w
  have hb2 := congrFun (τ.preserves_behavior x₂) w
  rw [h] at hb
  exact hb.symm.trans hb2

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

/-- Binary 0/1 interchange-intervention disagreement indicator. -/
def interchangeDisagreement {α : Type*} [DecidableEq α] (actual pred : α) : ℝ :=
  if actual = pred then 0 else 1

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
  simp_rw [hterm]
  exact sum_grid_steps x

theorem unfaithful_interchange_error_ge_half {α : Type*} [DecidableEq α]
    (ox oy pred : α) (hne : ox ≠ oy) :
    (1 : ℝ) / 2 ≤ (interchangeDisagreement ox pred + interchangeDisagreement oy pred) / 2 := by
  unfold interchangeDisagreement
  split_ifs with h1 h2
  · exact absurd (h1.trans h2.symm) hne
  all_goals norm_num

/-- **Exact Lossless Quotient Factorization Criterion:**
A surjective encoder `F : X.State ↠ Z` factors `quotientProj X` iff `ker F ⊆ FutureEq X`. -/
theorem benign_kernel_quotient_factorization_iff {Act Obs Z : Type*}
    (X : MooreMachine Act Obs) (F : X.State → Z) (hsurj : Function.Surjective F) :
    (∃ h : Z → QuotientState X, ∀ x, h (F x) = quotientProj X x) ↔
    (∀ x₁ x₂ : X.State, F x₁ = F x₂ → X.FutureEq x₁ x₂) := by
  constructor
  · rintro ⟨h, hh⟩ x₁ x₂ hF
    exact (quotientProj_eq_iff X x₁ x₂).mp (by rw [← hh x₁, ← hh x₂, hF])
  · intro hker
    refine ⟨fun z => quotientProj X (hsurj z).choose, fun x => ?_⟩
    exact (quotientProj_eq_iff X _ x).mpr (hker _ x (hsurj (F x)).choose_spec)

/-- **Benign Compression Theorem (Zero Dynamical Quotient Loss):**
If a surjective encoder `F : X.State ↠ Z` has a sound future congruence kernel, then `Z` carries
exact induced causal dynamics `Y` with `SameDynamicalQuotient X Y`, identical behavior ranges, and
exact lossless quotient factorization. -/
theorem benign_compression_preserves_quotient {Act Obs Z : Type*}
    (X : MooreMachine Act Obs) (F : X.State → Z) (hsurj : Function.Surjective F)
    (hcong : IsSoundFutureCongruence X (fun x y => F x = F y)) :
    ∃ (Y : MooreMachine Act Obs),
      Y.State = Z ∧
      SameDynamicalQuotient X Y ∧
      Set.range X.behavior = Set.range Y.behavior ∧
      (∃ h : Z → QuotientState X, ∀ x, h (F x) = quotientProj X x) := by
  let Y : MooreMachine Act Obs :=
    { State := Z
      observe := fun z => X.observe (hsurj z).choose
      step := fun a z => F (X.step a (hsurj z).choose) }
  have hobs : ∀ x, Y.observe (F x) = X.observe x := fun x =>
    hcong.1 (hsurj (F x)).choose x (hsurj (F x)).choose_spec
  have hstep : ∀ a x, Y.step a (F x) = F (X.step a x) := fun a x =>
    hcong.2 a (hsurj (F x)).choose x (hsurj (F x)).choose_spec
  let τ : CausalAbstraction X Y :=
    { align := F, obs_faithful := hobs, step_commute := hstep }
  have hker : ∀ x₁ x₂, F x₁ = F x₂ → X.FutureEq x₁ x₂ := fun x₁ x₂ h => τ.kernel_le_futureEq h
  have hbeh_range : Set.range X.behavior = Set.range Y.behavior := by
    ext s; constructor
    · rintro ⟨x, rfl⟩; exact ⟨F x, τ.preserves_behavior x⟩
    · rintro ⟨z, rfl⟩
      rcases hsurj z with ⟨x, rfl⟩
      exact ⟨x, (τ.preserves_behavior x).symm⟩
  let toQ : CausalAbstraction (quotientMachine X) (quotientMachine Y) :=
    { align := Quotient.lift (fun x => quotientProj Y (F x)) (fun x₁ x₂ h =>
        Quotient.sound fun w => by
          have h1 := congrFun (τ.preserves_behavior x₁) w
          have h2 := congrFun (τ.preserves_behavior x₂) w
          exact h1.trans ((h w).trans h2.symm))
      obs_faithful := fun q => Quotient.inductionOn q fun x => hobs x
      step_commute := fun a q => Quotient.inductionOn q fun x => by
        change quotientProj Y (Y.step a (F x)) = quotientProj Y (F (X.step a x))
        rw [hstep a x] }
  let invQ : CausalAbstraction (quotientMachine Y) (quotientMachine X) :=
    { align := Quotient.lift (fun z => quotientProj X (hsurj z).choose) (fun z₁ z₂ h =>
        Quotient.sound fun w => by
          have h1 : Y.observe (Y.run w (F (hsurj z₁).choose)) =
              X.observe (X.run w (hsurj z₁).choose) :=
            congrFun (τ.preserves_behavior (hsurj z₁).choose) w
          have h2 : Y.observe (Y.run w (F (hsurj z₂).choose)) =
              X.observe (X.run w (hsurj z₂).choose) :=
            congrFun (τ.preserves_behavior (hsurj z₂).choose) w
          rw [(hsurj z₁).choose_spec] at h1
          rw [(hsurj z₂).choose_spec] at h2
          exact h1.symm.trans ((h w).trans h2))
      obs_faithful := fun q => Quotient.inductionOn q fun z => rfl
      step_commute := fun a q => Quotient.inductionOn q fun z => by
        change quotientProj X (X.step a (hsurj z).choose) =
          quotientProj X (hsurj (F (X.step a (hsurj z).choose))).choose
        exact (quotientProj_eq_iff X _ _).mpr
          (hker _ _ ((hsurj (F (X.step a (hsurj z).choose))).choose_spec.symm)) }
  have hiso : MachineIso (quotientMachine X) (quotientMachine Y) :=
    { toAbs := toQ
      invAbs := invQ
      left_inv := fun q => Quotient.inductionOn q fun x =>
        (quotientProj_eq_iff X _ _).mpr (hker _ x (hsurj (F x)).choose_spec)
      right_inv := fun q => Quotient.inductionOn q fun z => by
        change quotientProj Y (F (hsurj z).choose) = quotientProj Y z
        rw [(hsurj z).choose_spec] }
  exact ⟨Y, rfl, ⟨hiso⟩, hbeh_range, (benign_kernel_quotient_factorization_iff X F hsurj).mpr hker⟩

/-- Benign compression attains optimal `CPR = W, CMD = 0` on every grid. -/
theorem benign_compression_optimal_cpr_cmd {n : ℕ} (grid : Fin (n + 1) → ℝ) :
    cpr grid (fun _ => (1 : ℝ)) = gridWidth grid ∧
    cmd grid (fun _ => (1 : ℝ)) = 0 := by
  refine ⟨?_, by simp [cmd, trapezoidIntegral]⟩
  unfold cpr trapezoidIntegral
  have h : ∀ i : Fin n, (grid i.succ - grid i.castSucc) * (((1 : ℝ) + 1) / 2) =
      grid i.succ - grid i.castSucc := fun i => by ring
  simp_rw [h]
  exact sum_grid_steps grid

/-- Destructive fiber collapse blocks all downstream quotient decoders. -/
theorem destructive_collapse_blocks_all_decoders {Act Obs Z : Type*}
    (X : MooreMachine Act Obs) (F : X.State → Z)
    {x₁ x₂ : X.State} (hcoll : F x₁ = F x₂) (hnotfe : ¬ X.FutureEq x₁ x₂) :
    ¬ ∃ h : Z → QuotientState X, ∀ x, h (F x) = quotientProj X x := by
  rintro ⟨h, hh⟩
  have hq : quotientProj X x₁ = quotientProj X x₂ := by rw [← hh x₁, ← hh x₂, hcoll]
  exact hnotfe ((quotientProj_eq_iff X x₁ x₂).mp hq)

/-- Destructive fiber collapse blocks all faithful downstream causal dynamics. -/
theorem destructive_collapse_blocks_causal_dynamics {Act Obs Z : Type*}
    (X : MooreMachine Act Obs) (F : X.State → Z)
    {x₁ x₂ : X.State} (hcoll : F x₁ = F x₂) (hnotfe : ¬ X.FutureEq x₁ x₂) :
    ¬ ∃ (Y : MooreMachine Act Obs) (hS : Y.State = Z),
      ∃ τ : CausalAbstraction X Y, ∀ x, hS ▸ τ.align x = F x := by
  rintro ⟨Y, rfl, τ, halign⟩
  have htau_eq : τ.align x₁ = τ.align x₂ := by
    rw [show τ.align x₁ = F x₁ from halign x₁, show τ.align x₂ = F x₂ from halign x₂, hcoll]
  exact hnotfe (τ.kernel_le_futureEq htau_eq)

/-- **Irreversible `CPR ≤ W / 2`, `CMD ≥ W / 2` Gap Under Destructive Fiber Collapse:**
On any finite-state `MooreMachine X` (`N = Fintype.card X.State`), any colliding non-future-equivalent
pair admits a distinguishing word `w` of length `≤ N - 1` forcing `CPR ≤ W / 2`, `CMD ≥ W / 2`, and
`CPR + CMD = W` for every downstream predictor factoring through `F`. -/
theorem destructive_collapse_irreversible_mib_gap {Act Obs Z : Type*}
    (X : MooreMachine Act Obs) [Fintype X.State] [DecidableEq Obs]
    (F : X.State → Z) {x₁ x₂ : X.State}
    (hcoll : F x₁ = F x₂) (hnotfe : ¬ X.FutureEq x₁ x₂) :
    (¬ ∃ h : Z → QuotientState X, ∀ x, h (F x) = quotientProj X x) ∧
    ∃ w : List Act,
      w.length ≤ Fintype.card X.State - 1 ∧
      X.observe (X.run w x₁) ≠ X.observe (X.run w x₂) ∧
      ∀ {n : ℕ} (grid : Fin (n + 1) → ℝ),
        (∀ k : Fin n, grid k.castSucc ≤ grid k.succ) →
        ∀ (G_dec : Fin (n + 1) → Z → Obs),
        let f : Fin (n + 1) → ℝ := fun j =>
          1 - (interchangeDisagreement (X.observe (X.run w x₁)) (G_dec j (F x₁)) +
                interchangeDisagreement (X.observe (X.run w x₂)) (G_dec j (F x₂))) / 2
        cpr grid f ≤ gridWidth grid / 2 ∧
        gridWidth grid / 2 ≤ cmd grid f ∧
        cpr grid f + cmd grid f = gridWidth grid := by
  refine ⟨destructive_collapse_blocks_all_decoders X F hcoll hnotfe, ?_⟩
  have hnotN : ¬ X.DepthEq (Fintype.card X.State - 1) x₁ x₂ :=
    fun h => hnotfe ((X.finite_moore_bound x₁ x₂).mpr h)
  rw [X.depthEq_iff_words] at hnotN
  push Not at hnotN
  rcases hnotN with ⟨w, hw_len, hw_ne⟩
  refine ⟨w, hw_len, hw_ne, ?_⟩
  intro n grid hmono G_dec f
  have hf : ∀ j : Fin (n + 1), f j ≤ 1 / 2 := fun j => by
    dsimp only [f]; rw [hcoll]
    linarith [unfaithful_interchange_error_ge_half
      (X.observe (X.run w x₁)) (X.observe (X.run w x₂)) (G_dec j (F x₂)) hw_ne]
  have hcons := cpr_add_cmd_eq_width_of_le_one grid f (fun j => by linarith [hf j])
  have hcpr : cpr grid f ≤ gridWidth grid / 2 := by
    have hmul : (1 / 2 : ℝ) * gridWidth grid = gridWidth grid / 2 := by ring
    rw [← hmul, ← sum_grid_steps grid, Finset.mul_sum]
    unfold cpr trapezoidIntegral
    refine Finset.sum_le_sum fun i _ => ?_
    have hdx : 0 ≤ grid i.succ - grid i.castSucc := sub_nonneg.mpr (hmono i)
    have havg : (f i.castSucc + f i.succ) / 2 ≤ 1 / 2 := by linarith [hf i.castSucc, hf i.succ]
    nlinarith
  exact ⟨hcpr, by linarith, hcons⟩

/-- **Master Benign-vs-Destructive Compression Dichotomy:**
Every surjective encoder `F : X.State ↠ Z` on a finite-state system `X` either preserves the
behavioral quotient losslessly (`ker F ⊆ FutureEq X`) or suffers an irreversible Moore-bounded
`CPR ≤ W / 2`, `CMD ≥ W / 2` faithfulness obstruction. -/
theorem benign_vs_destructive_compression_dichotomy {Act Obs Z : Type*}
    (X : MooreMachine Act Obs) [Fintype X.State] [DecidableEq Obs]
    (F : X.State → Z) (hsurj : Function.Surjective F) :
    ((∀ x₁ x₂ : X.State, F x₁ = F x₂ → X.FutureEq x₁ x₂) ∧
      ∃ h : Z → QuotientState X, ∀ x, h (F x) = quotientProj X x) ∨
    (∃ x₁ x₂ : X.State,
      F x₁ = F x₂ ∧ ¬ X.FutureEq x₁ x₂ ∧
      (¬ ∃ h : Z → QuotientState X, ∀ x, h (F x) = quotientProj X x) ∧
      ∃ w : List Act,
        w.length ≤ Fintype.card X.State - 1 ∧
        X.observe (X.run w x₁) ≠ X.observe (X.run w x₂) ∧
        ∀ {n : ℕ} (grid : Fin (n + 1) → ℝ),
          (∀ k : Fin n, grid k.castSucc ≤ grid k.succ) →
          ∀ (G_dec : Fin (n + 1) → Z → Obs),
          let f : Fin (n + 1) → ℝ := fun j =>
            1 - (interchangeDisagreement (X.observe (X.run w x₁)) (G_dec j (F x₁)) +
                  interchangeDisagreement (X.observe (X.run w x₂)) (G_dec j (F x₂))) / 2
          cpr grid f ≤ gridWidth grid / 2 ∧
          gridWidth grid / 2 ≤ cmd grid f ∧
          cpr grid f + cmd grid f = gridWidth grid) := by
  by_cases hker : ∀ x₁ x₂ : X.State, F x₁ = F x₂ → X.FutureEq x₁ x₂
  · exact Or.inl ⟨hker, (benign_kernel_quotient_factorization_iff X F hsurj).mpr hker⟩
  · push Not at hker
    rcases hker with ⟨x₁, x₂, hcoll, hnotfe⟩
    rcases destructive_collapse_irreversible_mib_gap X F hcoll hnotfe with ⟨hno, hwit⟩
    exact Or.inr ⟨x₁, x₂, hcoll, hnotfe, hno, hwit⟩

end BenignVsDestructiveCompression

/-! ============================================================================================
    PART IV: BOOLEAN SYLVESTER–HADAMARD DISCREPANCY, FORSTER MARGIN & LOW-RANK ATTENTION WALLS
    ============================================================================================ -/

section BooleanHadamardWalls

/-- The `n`-bit Boolean hypercube `{0, 1}^n` of cardinality `2^n`. -/
abbrev BoolCube (n : ℕ) : Type := Fin n → Fin 2

theorem card_boolCube (n : ℕ) : Fintype.card (BoolCube n) = 2 ^ n := by
  simp [BoolCube]

/-- Sylvester–Hadamard / Boolean Inner-Product-Mod-2 matrix `H_n ∈ {±1}^{2^n × 2^n}`. -/
def hadamardMat (n : ℕ) : Matrix (BoolCube n) (BoolCube n) ℝ :=
  Matrix.of fun x y => (-1 : ℝ) ^ (∑ i : Fin n, (x i).val * (y i).val)

@[simp] theorem hadamardMat_apply (n : ℕ) (x y : BoolCube n) :
    hadamardMat n x y = (-1 : ℝ) ^ (∑ i : Fin n, (x i).val * (y i).val) := rfl

theorem hadamardMat_symm (n : ℕ) (x y : BoolCube n) :
    hadamardMat n x y = hadamardMat n y x := by
  simp only [hadamardMat_apply]
  congr 1
  exact Finset.sum_congr rfl fun i _ => Nat.mul_comm _ _

theorem hadamardMat_transpose (n : ℕ) : (hadamardMat n)ᵀ = hadamardMat n := by
  ext x y; exact hadamardMat_symm n y x

theorem hadamardMat_entry_sq (n : ℕ) (x y : BoolCube n) :
    (hadamardMat n x y) ^ 2 = 1 := by
  simp only [hadamardMat_apply]
  rw [← pow_mul, mul_comm, pow_mul, neg_one_sq, one_pow]

/-- Bit-flip involution at coordinate `i₀ : Fin n` on `BoolCube n`. -/
def flipCoord {n : ℕ} (i₀ : Fin n) (x : BoolCube n) : BoolCube n :=
  Function.update x i₀ ⟨1 - (x i₀).val, by omega⟩

private lemma flipCoord_involutive {n : ℕ} (i₀ : Fin n) :
    Function.Involutive (flipCoord i₀) := by
  intro x; funext i
  by_cases hi : i = i₀
  · subst hi; simp only [flipCoord, Function.update_self]; ext; dsimp; omega
  · simp [flipCoord, hi]

private lemma fin2_ne_val_add_eq_one {a b : Fin 2} (hne : a ≠ b) :
    a.val + b.val = 1 := by
  fin_cases a <;> fin_cases b <;> simp_all

private lemma hadamard_prod_flip_neg {n : ℕ} {y z : BoolCube n} {i₀ : Fin n}
    (hyz : y i₀ ≠ z i₀) (x : BoolCube n) :
    hadamardMat n (flipCoord i₀ x) y * hadamardMat n (flipCoord i₀ x) z =
      -(hadamardMat n x y * hadamardMat n x z) := by
  simp only [hadamardMat_apply, ← pow_add]
  have hsum_eq :
      ∀ w : BoolCube n,
        (∑ i : Fin n, (w i).val * (y i).val) + (∑ i : Fin n, (w i).val * (z i).val) =
        ((w i₀).val * ((y i₀).val + (z i₀).val)) +
          ∑ i ∈ Finset.univ.erase i₀, (w i).val * ((y i).val + (z i).val) := fun w => by
    rw [← Finset.sum_add_distrib]
    have hcongr :
        (∑ i : Fin n, ((w i).val * (y i).val + (w i).val * (z i).val)) =
        ∑ i : Fin n, (w i).val * ((y i).val + (z i).val) :=
      Finset.sum_congr rfl fun i _ => (Nat.mul_add _ _ _).symm
    rw [hcongr, ← Finset.add_sum_erase _ _ (Finset.mem_univ i₀)]
  rw [hsum_eq (flipCoord i₀ x), hsum_eq x]
  have herase :
      (∑ i ∈ Finset.univ.erase i₀, (flipCoord i₀ x i).val * ((y i).val + (z i).val)) =
      ∑ i ∈ Finset.univ.erase i₀, (x i).val * ((y i).val + (z i).val) :=
    Finset.sum_congr rfl fun i hi => by simp [flipCoord, Finset.ne_of_mem_erase hi]
  rw [herase]
  set R := ∑ i ∈ Finset.univ.erase i₀, (x i).val * ((y i).val + (z i).val)
  rw [fin2_ne_val_add_eq_one hyz, Nat.mul_one, Nat.mul_one]
  simp only [flipCoord, Function.update_self]
  rcases hxi : x i₀ with ⟨b, hb⟩
  have hb_cases : b = 0 ∨ b = 1 := by omega
  rcases hb_cases with rfl | rfl <;> simp [pow_add]

/-- **Exact Sylvester–Hadamard Orthogonality:** `(H_n)ᵀ H_n = 2^n I`. -/
theorem hadamardMat_orthogonality (n : ℕ) :
    (hadamardMat n)ᵀ * hadamardMat n =
      ((2 : ℝ) ^ n) • (1 : Matrix (BoolCube n) (BoolCube n) ℝ) := by
  ext y z
  simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.smul_apply, Matrix.one_apply,
    smul_eq_mul]
  by_cases hyz : y = z
  · subst hyz
    have h1 : (∑ x : BoolCube n, hadamardMat n x y * hadamardMat n x y) =
        ∑ _x : BoolCube n, (1 : ℝ) :=
      Finset.sum_congr rfl fun x _ => by rw [← sq, hadamardMat_entry_sq]
    rw [h1, Finset.sum_const, Finset.card_univ, card_boolCube]; simp
  · simp only [hyz, ↓reduceIte, mul_zero]
    have hex : ∃ i₀ : Fin n, y i₀ ≠ z i₀ := by
      by_contra hall; apply hyz; funext i
      exact by_contra fun hi => hall ⟨i, hi⟩
    rcases hex with ⟨i₀, hi₀⟩
    set S := ∑ x : BoolCube n, hadamardMat n x y * hadamardMat n x z
    let perm : Equiv.Perm (BoolCube n) := (flipCoord_involutive i₀).toPerm
    have hperm : (∑ x : BoolCube n, hadamardMat n (perm x) y * hadamardMat n (perm x) z) = S :=
      Equiv.sum_comp perm (fun x => hadamardMat n x y * hadamardMat n x z)
    have hneg : (∑ x : BoolCube n, hadamardMat n (perm x) y * hadamardMat n (perm x) z) = -S := by
      change (∑ x : BoolCube n, hadamardMat n (flipCoord i₀ x) y *
          hadamardMat n (flipCoord i₀ x) z) = -S
      rw [Finset.sum_congr rfl fun x _ => hadamard_prod_flip_neg hi₀ x, Finset.sum_neg_distrib]
    linarith

/-- **Quadratic Parseval Identity for `hadamardMat n`:**
`∑ x, (∑ y, H_n(x, y) w(y))² = 2^n ∑ y, w(y)²`. -/
theorem hadamardMat_quad_norm_eq (n : ℕ) (w : BoolCube n → ℝ) :
    (∑ x : BoolCube n, (∑ y : BoolCube n, hadamardMat n x y * w y) ^ 2) =
      (2 : ℝ) ^ n * ∑ y : BoolCube n, (w y) ^ 2 := by
  have hexp :
      (∑ x : BoolCube n, (∑ y : BoolCube n, hadamardMat n x y * w y) ^ 2) =
      ∑ y : BoolCube n, ∑ z : BoolCube n,
        ((hadamardMat n)ᵀ * hadamardMat n) y z * (w y * w z) := by
    trans (∑ x : BoolCube n, ∑ y : BoolCube n, ∑ z : BoolCube n,
        (hadamardMat n x y * hadamardMat n x z) * (w y * w z))
    · refine Finset.sum_congr rfl fun x _ => ?_
      rw [sq, Finset.sum_mul]
      refine Finset.sum_congr rfl fun y _ => ?_
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun z _ => by ring
    · rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun y _ => ?_
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun z _ => ?_
      simp only [Matrix.mul_apply, Matrix.transpose_apply, Finset.sum_mul]
  rw [hexp, hadamardMat_orthogonality, Finset.mul_sum]
  refine Finset.sum_congr rfl fun y _ => ?_
  have hz :
      (∑ z : BoolCube n, (((2 : ℝ) ^ n) • (1 : Matrix (BoolCube n) (BoolCube n) ℝ)) y z * (w y * w z)) =
      ∑ z : BoolCube n, if y = z then (2 : ℝ) ^ n * (w y) ^ 2 else 0 :=
    Finset.sum_congr rfl fun z _ => by by_cases hyz : y = z <;> simp [hyz, sq]
  rw [hz, Finset.sum_ite_eq]; simp

/-- **Lindsey's Combinatorial Rectangle Discrepancy Lemma:**
for every combinatorial rectangle `S × T`, `(∑_{x ∈ S} ∑_{y ∈ T} H_n(x, y))² ≤ 2^n |S| |T|`. -/
theorem lindsey_hadamard_rectangle_discrepancy (n : ℕ) (S T : Finset (BoolCube n)) :
    (∑ x ∈ S, ∑ y ∈ T, hadamardMat n x y) ^ 2 ≤
      (2 : ℝ) ^ n * (S.card : ℝ) * (T.card : ℝ) := by
  let w : BoolCube n → ℝ := fun y => if y ∈ T then 1 else 0
  let g : BoolCube n → ℝ := fun x => ∑ y ∈ T, hadamardMat n x y
  have hg_eq : ∀ x : BoolCube n, g x = ∑ y : BoolCube n, hadamardMat n x y * w y := fun x => by
    simp only [g, w, mul_ite, mul_one, mul_zero, Finset.sum_ite_mem, Finset.univ_inter]
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq S (fun _ => (1 : ℝ)) g
  have h1 : (∑ _x ∈ S, (1 : ℝ) ^ 2) = (S.card : ℝ) := by simp
  have hsub : (∑ x ∈ S, (g x) ^ 2) ≤ ∑ x : BoolCube n, (g x) ^ 2 :=
    Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ S) (fun _ _ _ => sq_nonneg _)
  have hparseval : (∑ x : BoolCube n, (g x) ^ 2) = (2 : ℝ) ^ n * (T.card : ℝ) := by
    simp_rw [hg_eq]
    rw [hadamardMat_quad_norm_eq]
    congr 1
    have hw_sq : (∑ y : BoolCube n, (w y) ^ 2) = ∑ y ∈ T, (1 : ℝ) := by
      have hcongr : (∑ y : BoolCube n, (w y) ^ 2) = ∑ y : BoolCube n, if y ∈ T then (1 : ℝ) else 0 :=
        Finset.sum_congr rfl fun y _ => by by_cases hy : y ∈ T <;> simp [w, hy]
      rw [hcongr, Finset.sum_ite_mem, Finset.univ_inter]
    rw [hw_sq, Finset.sum_const, nsmul_eq_mul, mul_one]
  calc (∑ x ∈ S, ∑ y ∈ T, hadamardMat n x y) ^ 2
      = (∑ x ∈ S, 1 * g x) ^ 2 := by simp [g]
    _ ≤ (S.card : ℝ) * ∑ x ∈ S, (g x) ^ 2 := by simpa only [h1] using hcs
    _ ≤ (S.card : ℝ) * ((2 : ℝ) ^ n * (T.card : ℝ)) :=
        mul_le_mul_of_nonneg_left (hsub.trans_eq hparseval) (Nat.cast_nonneg S.card)
    _ = (2 : ℝ) ^ n * (S.card : ℝ) * (T.card : ℝ) := by ring

theorem lindsey_hadamard_abs_le_sqrt (n : ℕ) (S T : Finset (BoolCube n)) :
    |∑ x ∈ S, ∑ y ∈ T, hadamardMat n x y| ≤
      Real.sqrt ((2 : ℝ) ^ n * (S.card : ℝ) * (T.card : ℝ)) := by
  rw [← Real.sqrt_sq_eq_abs]
  exact Real.sqrt_le_sqrt (lindsey_hadamard_rectangle_discrepancy n S T)

/-- Every `±1`-monochromatic rectangle `S × T` of `hadamardMat n` has area `|S| * |T| ≤ 2^n`. -/
theorem monochromatic_rectangle_area_le {n : ℕ} (S T : Finset (BoolCube n))
    {σ : ℝ} (hsign : σ = 1 ∨ σ = -1)
    (hmono : ∀ x ∈ S, ∀ y ∈ T, hadamardMat n x y = σ) :
    S.card * T.card ≤ 2 ^ n := by
  by_cases hzero : S.card * T.card = 0
  · rw [hzero]; exact Nat.zero_le (2 ^ n)
  · have hpos : (0 : ℝ) < (S.card : ℝ) * (T.card : ℝ) := by
      exact_mod_cast Nat.pos_of_ne_zero hzero
    have hsum : (∑ x ∈ S, ∑ y ∈ T, hadamardMat n x y) = (S.card : ℝ) * (T.card : ℝ) * σ := by
      rw [Finset.sum_congr rfl fun x hx => Finset.sum_congr rfl fun y hy => hmono x hx y hy]
      simp [nsmul_eq_mul, mul_assoc]
    have hσ_sq : σ ^ 2 = 1 := by rcases hsign with rfl | rfl <;> norm_num
    have hlind := lindsey_hadamard_rectangle_discrepancy n S T
    rw [hsum] at hlind
    have hsq_lhs : ((S.card : ℝ) * (T.card : ℝ) * σ) ^ 2 =
        ((S.card : ℝ) * (T.card : ℝ)) * ((S.card : ℝ) * (T.card : ℝ)) := by
      calc ((S.card : ℝ) * (T.card : ℝ) * σ) ^ 2
          = ((S.card : ℝ) * (T.card : ℝ)) ^ 2 * σ ^ 2 := by ring
        _ = ((S.card : ℝ) * (T.card : ℝ)) * ((S.card : ℝ) * (T.card : ℝ)) := by rw [hσ_sq]; ring
    rw [hsq_lhs] at hlind
    have hle_real : (S.card : ℝ) * (T.card : ℝ) ≤ (2 : ℝ) ^ n := by
      have hrhs : (2 : ℝ) ^ n * (S.card : ℝ) * (T.card : ℝ) =
          (2 : ℝ) ^ n * ((S.card : ℝ) * (T.card : ℝ)) := by ring
      rw [hrhs] at hlind
      exact le_of_mul_le_mul_right hlind hpos
    exact_mod_cast hle_real

/-- **Exponential Monochromatic Rectangle Cover Lower Bound:**
covering `BoolCube n × BoolCube n` with `m` monochromatic rectangles requires `2^n ≤ m`. -/
theorem monochromatic_rectangle_cover_lower_bound {n m : ℕ}
    (S T : Fin m → Finset (BoolCube n)) (σ : Fin m → ℝ)
    (hsign : ∀ k : Fin m, σ k = 1 ∨ σ k = -1)
    (hmono : ∀ (k : Fin m) (x y : BoolCube n), x ∈ S k → y ∈ T k → hadamardMat n x y = σ k)
    (hcover : ∀ x y : BoolCube n, ∃ k : Fin m, x ∈ S k ∧ y ∈ T k) :
    2 ^ n ≤ m := by
  have hsub : (Finset.univ : Finset (BoolCube n × BoolCube n)) ⊆
      Finset.univ.biUnion (fun k : Fin m => S k ×ˢ T k) := by
    intro ⟨x, y⟩ _
    rcases hcover x y with ⟨k, hx, hy⟩
    exact Finset.mem_biUnion.mpr ⟨k, Finset.mem_univ k, Finset.mem_product.mpr ⟨hx, hy⟩⟩
  have hcard_univ : (Finset.univ : Finset (BoolCube n × BoolCube n)).card = 2 ^ n * 2 ^ n := by
    rw [Finset.card_univ, Fintype.card_prod, card_boolCube]
  have hle_sum : 2 ^ n * 2 ^ n ≤ ∑ k : Fin m, (S k).card * (T k).card := by
    calc 2 ^ n * 2 ^ n
        = (Finset.univ : Finset (BoolCube n × BoolCube n)).card := hcard_univ.symm
      _ ≤ (Finset.univ.biUnion (fun k : Fin m => S k ×ˢ T k)).card := Finset.card_le_card hsub
      _ ≤ ∑ k ∈ Finset.univ, (S k ×ˢ T k).card := Finset.card_biUnion_le
      _ = ∑ k : Fin m, (S k).card * (T k).card :=
          Finset.sum_congr rfl fun k _ => Finset.card_product (S k) (T k)
  have harea : ∑ k : Fin m, (S k).card * (T k).card ≤ m * 2 ^ n := by
    calc ∑ k : Fin m, (S k).card * (T k).card
        ≤ ∑ _k : Fin m, 2 ^ n :=
          Finset.sum_le_sum fun k _ =>
            monochromatic_rectangle_area_le (S k) (T k) (hsign k) (fun x hx y hy => hmono k x y hx hy)
      _ = m * 2 ^ n := by simp
  exact Nat.le_of_mul_le_mul_right (hle_sum.trans harea) (Nat.pos_of_ne_zero (by positivity))

/-- **Forster's Universal Dimension-Free Halfspace Margin Ceiling:**
in any dimension `d`, unit-ball embeddings achieving signed margin `γ ≥ 0` on `H_n` satisfy
`γ² ≤ 1 / 2^n`. -/
theorem forster_hadamard_margin_ceiling {n d : ℕ}
    (u v : BoolCube n → Fin d → ℝ) {γ : ℝ} (hγ : 0 ≤ γ)
    (hu : ∀ x : BoolCube n, ∑ j : Fin d, (u x j) ^ 2 ≤ 1)
    (hv : ∀ y : BoolCube n, ∑ j : Fin d, (v y j) ^ 2 ≤ 1)
    (hmargin : ∀ x y : BoolCube n, γ ≤ hadamardMat n x y * ∑ j : Fin d, u x j * v y j) :
    γ ^ 2 ≤ 1 / (2 : ℝ) ^ n := by
  set N : ℝ := (2 : ℝ) ^ n
  have hN_pos : 0 < N := by positivity
  have hsum_lb : (N * N) * γ ≤
      ∑ x : BoolCube n, ∑ y : BoolCube n, hadamardMat n x y * ∑ j : Fin d, u x j * v y j := by
    have hconst : (∑ _x : BoolCube n, ∑ _y : BoolCube n, γ) = (N * N) * γ := by
      simp [N, nsmul_eq_mul, mul_assoc]
    rw [← hconst]
    exact Finset.sum_le_sum fun x _ => Finset.sum_le_sum fun y _ => hmargin x y
  let g : BoolCube n × Fin d → ℝ := fun xj => ∑ y : BoolCube n, hadamardMat n xj.1 y * v y xj.2
  have hrearr :
      (∑ x : BoolCube n, ∑ y : BoolCube n, hadamardMat n x y * ∑ j : Fin d, u x j * v y j) =
      ∑ xj : BoolCube n × Fin d, u xj.1 xj.2 * g xj := by
    rw [Fintype.sum_prod_type]
    refine Finset.sum_congr rfl fun x _ => ?_
    trans (∑ y : BoolCube n, ∑ j : Fin d, u x j * (hadamardMat n x y * v y j))
    · refine Finset.sum_congr rfl fun y _ => ?_
      rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun j _ => by ring
    · rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun j _ => ?_
      simp only [g, ← Finset.mul_sum]
  rw [hrearr] at hsum_lb
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (BoolCube n × Fin d))
    (fun xj => u xj.1 xj.2) g
  have hu_tot : (∑ xj : BoolCube n × Fin d, (u xj.1 xj.2) ^ 2) ≤ N := by
    rw [Fintype.sum_prod_type]
    calc (∑ x : BoolCube n, ∑ j : Fin d, (u x j) ^ 2)
        ≤ ∑ _x : BoolCube n, (1 : ℝ) := Finset.sum_le_sum fun x _ => hu x
      _ = N := by simp [N]
  have hg_tot : (∑ xj : BoolCube n × Fin d, (g xj) ^ 2) ≤ N * N := by
    rw [Fintype.sum_prod_type, Finset.sum_comm]
    have hparse :
        (∑ j : Fin d, ∑ x : BoolCube n, (g (x, j)) ^ 2) =
        ∑ j : Fin d, N * ∑ y : BoolCube n, (v y j) ^ 2 :=
      Finset.sum_congr rfl fun j _ => hadamardMat_quad_norm_eq n (fun y => v y j)
    rw [hparse, ← Finset.mul_sum, Finset.sum_comm]
    calc N * ∑ y : BoolCube n, ∑ j : Fin d, (v y j) ^ 2
        ≤ N * ∑ _y : BoolCube n, (1 : ℝ) :=
          mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun y _ => hv y) hN_pos.le
      _ = N * N := by simp [N]
  have hsq_chain : ((N * N) * γ) ^ 2 ≤ N * (N * N) :=
    (pow_le_pow_left₀ (by positivity) hsum_lb 2).trans
      (hcs.trans (mul_le_mul hu_tot hg_tot (Finset.sum_nonneg fun _ _ => sq_nonneg _) hN_pos.le))
  rw [le_div_iff₀ hN_pos]
  have hfinal : N ^ 3 * (γ ^ 2 * N) ≤ N ^ 3 * 1 := by
    calc N ^ 3 * (γ ^ 2 * N) = ((N * N) * γ) ^ 2 := by ring
      _ ≤ N * (N * N) := hsq_chain
      _ = N ^ 3 * 1 := by ring
  exact le_of_mul_le_mul_left hfinal (by positivity)

/-- Exact tightness of Forster's margin ceiling in dimension `2^n`. -/
theorem forster_hadamard_margin_tight (n : ℕ) [DecidableEq (BoolCube n)] :
    ∃ (u v : BoolCube n → BoolCube n → ℝ) (γ : ℝ),
      0 < γ ∧
      γ ^ 2 = 1 / (2 : ℝ) ^ n ∧
      (∀ x : BoolCube n, ∑ z : BoolCube n, (u x z) ^ 2 = 1) ∧
      (∀ y : BoolCube n, ∑ z : BoolCube n, (v y z) ^ 2 = 1) ∧
      (∀ x y : BoolCube n, hadamardMat n x y * (∑ z : BoolCube n, u x z * v y z) = γ) := by
  let s : ℝ := Real.sqrt ((2 : ℝ) ^ n)
  have hs_pos : 0 < s := Real.sqrt_pos.mpr (by positivity)
  have hs_sq : s ^ 2 = (2 : ℝ) ^ n := Real.sq_sqrt (by positivity)
  refine ⟨fun x z => hadamardMat n x z / s, fun y z => if z = y then 1 else 0,
    1 / s, by positivity, ?_, ?_, ?_, ?_⟩
  · rw [div_pow, one_pow, hs_sq]
  · intro x
    have h1 : (∑ z : BoolCube n, (hadamardMat n x z / s) ^ 2) =
        ∑ _z : BoolCube n, 1 / (2 : ℝ) ^ n :=
      Finset.sum_congr rfl fun z _ => by rw [div_pow, hadamardMat_entry_sq, hs_sq]
    rw [h1, Finset.sum_const, Finset.card_univ, card_boolCube, nsmul_eq_mul]
    push_cast; field_simp
  · intro y
    have h1 : (∑ z : BoolCube n, (if z = y then (1 : ℝ) else 0) ^ 2) =
        ∑ z : BoolCube n, if z = y then (1 : ℝ) else 0 :=
      Finset.sum_congr rfl fun z _ => by by_cases hz : z = y <;> simp [hz]
    rw [h1, Finset.sum_ite_eq']; simp
  · intro x y
    simp only [mul_ite, mul_one, mul_zero, Finset.sum_ite_eq', Finset.mem_univ, ↓reduceIte]
    calc hadamardMat n x y * (hadamardMat n x y / s)
        = (hadamardMat n x y) ^ 2 / s := by ring
      _ = 1 / s := by rw [hadamardMat_entry_sq]

private lemma orthonormal_sum_inner_sq_le {E : Type*}
    [NormedAddCommGroup E] [InnerProductSpace ℝ E] {m : ℕ}
    {e : Fin m → E} (horth : Orthonormal ℝ e) (c : E) :
    (∑ r : Fin m, (inner ℝ (e r) c) ^ 2) ≤ ‖c‖ ^ 2 := by
  let proj : E := ∑ r : Fin m, inner ℝ (e r) c • e r
  have hnonneg : 0 ≤ ‖c - proj‖ ^ 2 := sq_nonneg _
  rw [← real_inner_self_eq_norm_sq, inner_sub_left, inner_sub_right, inner_sub_right,
    real_inner_self_eq_norm_sq] at hnonneg
  have hcp : inner ℝ c proj = ∑ r : Fin m, (inner ℝ (e r) c) ^ 2 := by
    simp only [proj, inner_sum, inner_smul_right, real_inner_comm c]
    exact Finset.sum_congr rfl fun r _ => (sq _).symm
  have hpc : inner ℝ proj c = ∑ r : Fin m, (inner ℝ (e r) c) ^ 2 := by
    rw [real_inner_comm]; exact hcp
  have hpp : inner ℝ proj proj = ∑ r : Fin m, (inner ℝ (e r) c) ^ 2 := by
    simp only [proj, inner_sum, sum_inner, inner_smul_left, inner_smul_right, RCLike.conj_to_real]
    refine Finset.sum_congr rfl fun r _ => ?_
    have hinner : (∑ s : Fin m, inner ℝ (e s) c * inner ℝ (e s) (e r)) = inner ℝ (e r) c := by
      have hite : (∑ s : Fin m, inner ℝ (e s) c * inner ℝ (e s) (e r)) =
          ∑ s : Fin m, if s = r then inner ℝ (e r) c else 0 :=
        Finset.sum_congr rfl fun s _ => by
          by_cases hsr : s = r
          · subst hsr
            rw [if_pos rfl, show inner ℝ (e s) (e s) = 1 by
              rw [real_inner_self_eq_norm_sq, horth.1 s, one_pow], mul_one]
          · rw [if_neg hsr, horth.2 hsr, mul_zero]
      rw [hite, Finset.sum_ite_eq']; simp
    rw [hinner, sq]
  linarith

/-- **Exact Low-Rank Attention Logit Frobenius Floor:**
for every `n, d_k` and every `Q, K ∈ ℝ^{2^n × d_k}`,
`2^n (2^n - d_k) ≤ ∑_{x, y} (H_n(x, y) - (Q Kᵀ)_{x, y})²`. -/
theorem hadamard_low_rank_attention_frobenius_floor (n d_k : ℕ)
    (Q K : Matrix (BoolCube n) (Fin d_k) ℝ) :
    (2 : ℝ) ^ n * ((2 : ℝ) ^ n - (d_k : ℝ)) ≤
      ∑ x : BoolCube n, ∑ y : BoolCube n, (hadamardMat n x y - (Q * Kᵀ) x y) ^ 2 := by
  have hreal_norm_sq : ∀ z : ℝ, ‖z‖ ^ 2 = z ^ 2 := fun z => by rw [Real.norm_eq_abs, sq_abs]
  let qMap : (Fin d_k → ℝ) →ₗ[ℝ] EuclideanSpace ℝ (BoolCube n) :=
    { toFun := fun z => WithLp.toLp 2 (Q *ᵥ z)
      map_add' := fun z₁ z₂ => by ext x; simp [Matrix.mulVec_add, Pi.add_apply]
      map_smul' := fun r z => by ext x; simp [Matrix.mulVec_smul, Pi.smul_apply] }
  let W : Submodule ℝ (EuclideanSpace ℝ (BoolCube n)) := LinearMap.range qMap
  have hdim_W : Module.finrank ℝ W ≤ d_k := by
    simpa [Module.finrank_fin_fun] using LinearMap.finrank_range_le qMap
  have hdim_sum : Module.finrank ℝ W + Module.finrank ℝ (Wᗮ) = 2 ^ n := by
    have h := Submodule.finrank_add_finrank_orthogonal W
    rwa [finrank_euclideanSpace, card_boolCube] at h
  set m := Module.finrank ℝ (Wᗮ)
  let b := stdOrthonormalBasis ℝ (Wᗮ)
  let e : Fin m → EuclideanSpace ℝ (BoolCube n) := fun r => (b r : EuclideanSpace ℝ (BoolCube n))
  have he_orth : Orthonormal ℝ e := ⟨fun r => b.orthonormal.1 r, fun {_ _} hrs => b.orthonormal.2 hrs⟩
  let colDiff (y : BoolCube n) : EuclideanSpace ℝ (BoolCube n) :=
    WithLp.toLp 2 (fun x => hadamardMat n x y - (Q * Kᵀ) x y)
  have hinner_col : ∀ (r : Fin m) (y : BoolCube n),
      inner ℝ (e r) (colDiff y) = ∑ x : BoolCube n, hadamardMat n y x * (e r).ofLp x := by
    intro r y
    let qCol : EuclideanSpace ℝ (BoolCube n) := qMap (fun j => K y j)
    have hqCol_mem : qCol ∈ W := ⟨fun j => K y j, rfl⟩
    have horth_zero : inner ℝ (e r) qCol = 0 := by
      rw [real_inner_comm]
      exact (Submodule.mem_orthogonal W (b r : EuclideanSpace ℝ (BoolCube n))).mp (b r).2 qCol hqCol_mem
    have hsplit : colDiff y = WithLp.toLp 2 (fun x => hadamardMat n x y) - qCol := by
      ext x; simp [colDiff, qCol, qMap, Matrix.mul_apply, Matrix.transpose_apply, Matrix.mulVec, dotProduct]
    rw [hsplit, inner_sub_right, horth_zero, sub_zero, EuclideanSpace.inner_eq_star_dotProduct]
    simp only [star_trivial, dotProduct]
    exact Finset.sum_congr rfl fun x _ => by rw [hadamardMat_symm n x y]
  have hbessel_sum :
      (∑ y : BoolCube n, ∑ r : Fin m, (inner ℝ (e r) (colDiff y)) ^ 2) ≤
      ∑ y : BoolCube n, ‖colDiff y‖ ^ 2 :=
    Finset.sum_le_sum fun y _ => orthonormal_sum_inner_sq_le he_orth (colDiff y)
  have hlhs_eval :
      (∑ y : BoolCube n, ∑ r : Fin m, (inner ℝ (e r) (colDiff y)) ^ 2) =
      (2 : ℝ) ^ n * (m : ℝ) := by
    rw [Finset.sum_comm]
    have hper_r :
        (∑ r : Fin m, ∑ y : BoolCube n, (inner ℝ (e r) (colDiff y)) ^ 2) =
        ∑ _r : Fin m, (2 : ℝ) ^ n := by
      refine Finset.sum_congr rfl fun r _ => ?_
      simp_rw [hinner_col r]
      rw [hadamardMat_quad_norm_eq n (fun x => (e r).ofLp x)]
      have hnorm1 : (∑ x : BoolCube n, ((e r).ofLp x) ^ 2) = 1 := by
        have hsq : ‖e r‖ ^ 2 = 1 := by rw [he_orth.1 r, one_pow]
        rw [EuclideanSpace.norm_sq_eq] at hsq
        simpa only [hreal_norm_sq] using hsq
      simp [hnorm1]
    rw [hper_r, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, mul_comm]
  have hrhs_eval :
      (∑ y : BoolCube n, ‖colDiff y‖ ^ 2) =
      ∑ x : BoolCube n, ∑ y : BoolCube n, (hadamardMat n x y - (Q * Kᵀ) x y) ^ 2 := by
    have hcol :
        (∑ y : BoolCube n, ‖colDiff y‖ ^ 2) =
        ∑ y : BoolCube n, ∑ x : BoolCube n, (hadamardMat n x y - (Q * Kᵀ) x y) ^ 2 :=
      Finset.sum_congr rfl fun y _ => by
        rw [EuclideanSpace.norm_sq_eq]; exact Finset.sum_congr rfl fun x _ => hreal_norm_sq _
    rw [hcol, Finset.sum_comm]
  rw [hlhs_eval, hrhs_eval] at hbessel_sum
  have hm_ge : (2 : ℝ) ^ n - (d_k : ℝ) ≤ (m : ℝ) := by
    have hnat : 2 ^ n ≤ d_k + m := by omega
    have hcast : ((2 ^ n : ℕ) : ℝ) ≤ ((d_k + m : ℕ) : ℝ) := by exact_mod_cast hnat
    push_cast at hcast; linarith
  exact (mul_le_mul_of_nonneg_left hm_ge (by positivity)).trans hbessel_sum

end BooleanHadamardWalls

end StandaloneProofs.MechanisticInterpretability.DecisionRegionNerveTopologyAndBifurcation
