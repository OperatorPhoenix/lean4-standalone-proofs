import Mathlib

/-!
# State-Space Models, Gated DeltaNet Householder Geometry, Kaczmarz ICL & Expressivity Walls

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
uniting linear State-Space Model (SSM) stability and observability, generalized Householder / Gated
DeltaNet contraction and associative-memory laws, Kaczmarz in-context learning (ICL) Pythagorean
descent and Newton–Schulz key whitening, the exact two-way Transformer-vs-SSM expressivity
separation with hybrid dominance, and multi-generator reduced-Krylov behavioral collapse with a
horizon-independent Selective-SSM Zaslavsky capacity wall:

1. **Part I — Complex-Rotation SSM Stability, RoPE-as-Unitary-SSM, Memory–Fragility & Diagonal Observability:**
   - Exact `2 × 2` damped-rotation transition algebra `dampedRot2 r θ = r • rot2 θ`, identifying
     Rotary Position Embeddings (RoPE) as the lossless unitary `r = 1` SSM limit (`dampedRot2_one_eq_rot2`),
     exact radial-isometric evolution `‖A(r, θ)^t v‖₂ = |r|^t ‖v‖₂`, and the complete 3-regime
     stability trichotomy (`dampedRot2_stability_trichotomy`).
   - Memory-horizon vs. `ℓ¹`-sensitivity conservation law (`memory_horizon_l1_sensitivity_lower_bound`),
     uniform input-quantization sign-preservation `iff` (`ssm_quantized_input_no_flip_iff`),
     quantization step ceiling (`ssm_memory_horizon_quant_step_ceiling`), and temporal fan relative
     robustness (`ssm_temporal_fan_flipRadius_ge`).
   - Orvieto Linear Recurrent Unit (LRU) `γ = √(1 - r²)` normalization dichotomy: constant unit `ℓ²`
     impulse energy (`lru_l2_impulse_energy_eq_one`) alongside diverging `ℓ¹` sensitivity
     `√((1 + r)/(1 - r)) → +∞` (`lru_l1_sensitivity_eq_sqrt_ratio`, `lru_l1_sensitivity_tendsto_atTop`,
     `lru_l1_sensitivity_horizon_lower_bound`).
   - Exact Vandermonde–Kalman diagonal SSM observability characterization over any field `K`
     (`diagonal_ssm_futureSeparated_iff`, `diagonal_ssm_unobs_eq_bot_iff`,
     `diagonal_ssm_unobs_pos_finrank_of_defect`).

2. **Part II — Gated DeltaNet & DeltaProduct Generalized Householder Contraction and Associative Memory:**
   - Exact 3-regime generalized Householder operator `T_{α,β,k}(v) = α • (v - β ⟨k, v⟩ k)`:
     norm-squared identity (`deltaHouseholder_norm_sq`), exact contraction window
     `0 ≤ β ≤ 2` (`deltaHouseholder_contractive_iff`, `deltaHouseholder_expands_outside_range`),
     `β = 1` idempotent erasure projector, `β = 2` isometric Householder reflection & alternating
     parity iteration (`householderReflection`, `householder_parity_iter`), and `0 < β < 2` strict
     directional contraction.
   - Finite `DeltaProduct` composition decay envelope (`deltaProduct_norm_le`, `deltaProduct_contractive`,
     `deltaProduct_isometric_of_householder`, `deltaProduct_orthogonal_invariant`).
   - Operator and finite-dimensional matrix associative-memory write/recall laws
     (`deltaMemUpdate_recall_key`, `deltaMemUpdate_exact_overwrite`, `deltaMemUpdate_zero_crosstalk`,
     `deltaMemMultiWrite_orthonormal_recall`, `deltaMemMatrixUpdate_mulVec_key`,
     `deltaMemMatrixUpdate_mulVec_overwrite`, `deltaMemMatrixUpdate_mulVec_orth`), together with
     dimension-independent horizon-1 observability collapse (`householder_ssm_stabilizes_at_one`).

3. **Part III — Kaczmarz–DeltaNet ICL: Pythagorean Descent, Gram-KKT Optimality, Frame Decay & Farkas Floors:**
   - General, normalized, and unit-key Pythagorean Frobenius descent
     (`deltaKaczmarzStep_pythagorean_descent_general`, `deltaKaczmarzStep_normalized_kaczmarz_descent`,
     `deltaKaczmarzStep_pythagorean_descent`, `deltaKaczmarzStep_contractive_iff`,
     `deltaKaczmarzStep_steepest_at_one`, `deltaKaczmarzStep_two_isometry`).
   - Exact 1-pass orthonormal equivalence to minimum-Frobenius-norm Gram-KKT synthesis
     (`deltaKaczmarzPass_orthonormal_general`, `orthonormal_row_isKKTCertificate`,
     `deltaKaczmarzPass_pythagorean_min_frob`, `deltaKaczmarzPass_min_frob_unique`,
     `deltaKaczmarzPass_min_perturbation_from_init`).
   - Multi-step finite-horizon energy telescoping, square-summable vanishing residuals for cyclic
     non-orthogonal contexts (`deltaKaczmarzSeq_residual_summable_and_tendsto_zero`,
     `deltaKaczmarzCyclic_residual_tendsto_zero`), greedy lower-frame-bound geometric decay
     (`deltaKaczmarz_frame_geometric_decay`), and conflicting-context Farkas impossibility with a
     sharp positive squared-error floor (`conflicting_context_no_interpolator`,
     `conflicting_context_residual_floor_pos`).

4. **Part IV — 1-Pass Recency–Crosstalk Envelope & Doubly-Exponential Newton–Schulz Key Whitening:**
   - Exact 1-pass recency–crosstalk vector identity (`deltaKaczmarzPass_recency_crosstalk_identity`),
     exact final-key recall (`deltaKaczmarzPass_final_key_exact_recall`), coherence forgetting envelope
     with exact `m = 2` sharpness witness (`deltaKaczmarzPass_coherence_forgetting_envelope`,
     `deltaKaczmarzPass_crosstalk_envelope_sharp_two_keys`).
   - Doubly-exponential Newton–Schulz Gram-eigenvalue contraction across `(0, √3)`
     (`nsStep_iter_sq_doubly_exponential`), dimension-free raw and unit-key coherence contraction
     (`nsWhitenedKey_coherence_doubly_exponential`, `nsUnitKey_coherence_doubly_exponential`),
     end-to-end 1-pass forgetting bound (`deltaKaczmarzPass_nsWhitened_forgetting_doubly_exponential`),
     global lower frame bound (`nsUnitKey_frame_lower_bound`), and multi-pass greedy Kaczmarz decay
     (`deltaKaczmarz_nsWhitened_greedy_geometric_decay`).

5. **Part V — Exact Two-Way Transformer-vs-SSM Expressivity Separation & Hybrid Dominance:**
   - Direction 1: fixed-state `d`-dim linear SSM / DeltaNet associative-recall pigeonhole rank wall
     at `M > d` (`ssm_associative_recall_rank_wall`, `deltanet_seq_cannot_escape_rank_wall`,
     matching converse `ssm_exact_recall_possible_le_dim`), contrasted against unbounded KV-cache
     Softmax Attention recall on `M` regular-polygon unit keys in `d = 2`
     (`circleKey_inner_gap`, `softmax_attention_unbounded_recall`,
     `softmax_attention_log_temp_unbounded_recall`, `softmax_beats_ssm_rank_wall_in_dim2`).
   - Direction 2: exact unbounded-length `O(1)`-state `β = 2` Householder bitstream parity with
     horizon-1 collapse contrasted against unavoidable fixed-temperature Softmax dispersion and
     `log N` logit-margin tax (`householderBitParity_eq_exact_parity`, `householder_parity_ssm_horizon1`,
     `householder_parity_vs_fixed_temp_attention`).
   - Strict dominance of a 2-component hybrid `(SoftmaxAttention, HouseholderDeltaNet)` architecture
     breaking both pure barriers simultaneously (`hybrid_attention_deltanet_strictly_dominates`).

6. **Part VI — Multi-Generator Reduced-Krylov Collapse & Horizon-Independent Selective-SSM Zaslavsky Wall:**
   - Multi-generator reduced-Krylov behavioral collapse at horizon `reducedFutureRank - 1`
     (`polynomial_reduced_krylov_crystallization`, `affine_reduced_krylov_crystallization`).
   - Subspace-restricted 1-layer ReLU disconnected-island Zaslavsky bound
     (`subspace_relu1Layer_disconnected_islands_le_zaslavsky`) and the horizon-independent
     Selective-SSM ReLU capacity wall `N ≤ zaslavskySum m (reducedFutureRank M G)`
     (`affine_polynomial_rollout_relu_zaslavsky_wall`, `affine_polynomial_rollout_relu_ambient_zaslavsky_wall`),
     with a concrete non-commuting 2-generator witness on `ℝ³` of reduced rank `2` strictly beating
     the ambient `ℝ³` ceiling (`witness_reducedFutureRank_eq_two`, `witness_rollout_relu_wall_rank_two`,
     `witness_wall_strictly_beats_ambient`).

## Prior Art & Attribution

- **Continuous-State Kalman Observability, Hankel Realization & Krylov Bounds**
  (`Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge`):
  - Rudolf E. Kalman (1960), *"On the General Theory of Control Systems"*, *Proceedings of the 1st
    IFAC World Congress*, Moscow, pp. 481–492 — linear state-space observability matrix,
    Cayley–Hamilton `d`-step observability collapse, and observability quotient.
  - Popov–Belevitch–Hautus (PBH) observability criterion — diagonal linear system observability
    (distinct eigenvalues and nonzero readout weights).
  - Jack W. Carlyle and Azaria Paz (1971), *"Realizations by stochastic finite automata"*,
    *Journal of Computer and System Sciences* 5(1), pp. 26–40; Michel Fliess (1974),
    *"Matrices de Hankel"*, *Journal de Mathématiques Pures et Appliquées* 53, pp. 197–222;
    Stefan Kiefer (2020), *"Notes on Equivalence and Minimization of Weighted Automata"*,
    `arXiv:2009.01217`.
  - Thomas Zaslavsky (1975), *"Facing up to arrangements: face-count formulas for partitions of
    space by hyperplanes"*, *Memoirs of the AMS* 154 — hyperplane-arrangement region counting bound.
- **Complex-Rotation SSM Stability, RoPE-as-Unitary-SSM & LRU Normalization**
  (`Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge`):
  - Albert Gu, Karan Goel, and Christopher Ré (ICLR 2022), *"Efficiently Modeling Long Sequences
    with Structured State Spaces"* (S4).
  - Antonio Orvieto, Samuel L. Smith, Albert Gu, Anushan Fernando, Caglar Gulcehre, Razvan Pascanu,
    and Soham De (ICML 2023), *"Resurrecting Recurrent Neural Networks for Long Sequences"* —
    Linear Recurrent Unit (LRU) complex diagonalization and exact `γ = √(1 - r²)` steady-state
    variance normalization.
  - Albert Gu and Tri Dao (2023), *"Mamba: Linear-Time Sequence Modeling with Selective State Spaces"*.
  - Jianlin Su et al. (2021), *"RoFormer: Enhanced Transformer with Rotary Position Embedding"*.
- **Gated DeltaNet / DeltaProduct Householder Contraction, Kaczmarz ICL & Two-Way SSM-vs-Transformer Separation**
  (`Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`):
  - Stefan Kaczmarz (1937), *"Angenäherte Auflösung von Systemen linearer Gleichungen"*,
    *Bulletin International de l'Académie Polonaise des Sciences et des Lettres, Série A*,
    pp. 355–357 — iterative row-projection method for linear systems.
  - Songlin Yang, Jan Kautz, and Ali Hatamizadeh (ICLR 2025), *"Gated Delta Networks: Improving
    Mamba2 with Delta Rule"* — gated delta-rule associative memory update
    `S_t = α_t S_{t-1}(I - β_t k_t k_tᵀ) + β_t v_t k_tᵀ`.
  - Julien Siems, Timur Carstensen, Arber Zela, Frank Hutter, Massimiliano Pontil, and Riccardo
    Grazzi (2025), *"DeltaProduct: Improving State-Tracking in Linear RNNs via Householder Products"*,
    and Riccardo Grazzi et al. (ICLR 2025), *"Unlocking State-Tracking in Linear RNNs Through
    Negative Eigenvalues"*.
  - Samy Jelassi, David Brandfonbrener, Sham M. Kakade, and Eran Malach (ICML 2024),
    *"Repeat After Me: Transformers are Better than State Space Models at Copying"*;
    William Merrill, Jackson Petty, and Ashish Sabharwal (ICML 2024),
    *"The Illusion of State in State-Space Models"*;
    David Chiang and Peter Cholak (ACL 2022) and Federico Barbero et al. (NeurIPS 2024) on
    fixed-temperature softmax attention dispersion and `log N` scaling.

## Scope & Non-Claims

- **Linear and Affine State-Space Scope:** The Cayley–Hamilton `d - 1` collapse, diagonal
  Vandermonde observability `iff`, and multi-generator reduced-Krylov Selective-SSM Zaslavsky wall
  apply to exact finite-dimensional linear or finitely switched affine state-space systems over
  fields (and real inner-product spaces for the ReLU wall). Nonlinear recurrent state transitions
  between steps, stochastic state noise, and nonlinear inter-layer MLP mixing are outside the scope
  of these exact algebraic collapses.
- **LTI Damped-Rotation Scope:** The complex-rotation stability trichotomy, `ℓ¹`-sensitivity
  conservation law, and Orvieto LRU `γ = √(1 - r²)` dichotomy apply to linear time-invariant (LTI)
  `2 × 2` real damped-rotation recurrences; they do not analyze input-dependent selective gating
  transitions `A(x_t), B(x_t)` with nonlinear parameterizations.
- **DeltaNet / Kaczmarz & Associative-Recall Rank Wall Scope:** The Householder contraction,
  Kaczmarz Pythagorean descent, recency–crosstalk, and Newton–Schulz whitening bounds apply to
  exact matrix-valued linear-attention / delta-rule recurrences with unit-norm or bounded-norm keys
  over real inner-product spaces. The `M > d` associative-recall rank wall applies to any single
  linear matrix state `S ∈ ℝ^{d_v × d_k}` queried linearly via `S k_t` (independent of how `S` was
  constructed); nonlinear readouts or multi-head mixtures with total capacity `H · d_k ≥ M` escape
  the single-head rank wall.
-/

set_option autoImplicit false

namespace StandaloneProofs.AutomataAndObservability.StateSpaceModelsDeltaNetHouseholderAndExpressivity

open scoped BigOperators Matrix
open Finset Filter Topology

/-! ============================================================================
    PART 0: SELF-CONTAINED PRIMITIVES
    ============================================================================ -/

section DeterministicSystemsAndObservability

universe uDoctrine uObservation uSemantic uState uState' uState'' uIndex

/-- Typed deterministic outcome doctrine with explicit live, nonlive, and exclusion branches. -/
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

/-- Totalized outcome of one primitive generator on a color-indexed carrier. -/
inductive Outcome (D : OutcomeDoctrine.{uDoctrine}) (X : D.Color → Type uState)
    {c : D.Color} (a : D.Generator c) : Type (max uDoctrine uState) where
  | live (tag : D.LiveTag a) (label : D.LiveLabel a tag) (next : X (D.target a tag))
  | nonlive (tag : D.NonliveTag a) (payload : D.NonlivePayload a tag)
  | excluded (witness : D.hasExclusion a = true)

namespace Outcome

variable {D : OutcomeDoctrine.{uDoctrine}} {X : D.Color → Type uState}
  {Y : D.Color → Type uState'} {c : D.Color} {a : D.Generator c}

/-- Functorial action on live successor states. -/
def map (f : (d : D.Color) → X d → Y d) : D.Outcome X a → D.Outcome Y a
  | .live tag label next => .live tag label (f _ next)
  | .nonlive tag payload => .nonlive tag payload
  | .excluded witness => .excluded witness

/-- Constructor-exact heterogeneous lifting of a color-indexed relation. -/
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

end Outcome
end OutcomeDoctrine

/-- Selected grammar inside an ambient outcome doctrine. -/
structure GeneratorRoster (D : OutcomeDoctrine.{uDoctrine}) where
  Admitted : {c : D.Color} → D.Generator c → Prop

/-- Proof-irrelevant subtype of generators admitted by a roster. -/
abbrev GeneratorRoster.Generator {D : OutcomeDoctrine.{uDoctrine}}
    (G : GeneratorRoster D) (c : D.Color) :=
  {a : D.Generator c // G.Admitted a}

/-- Fixed names and value types for distinguished observations. -/
structure ObservationDoctrine (D : OutcomeDoctrine.{uDoctrine}) where
  Name : D.Color → Type uObservation
  Value : {c : D.Color} → Name c → Type uObservation

/-- Deterministic typed transition system for fixed outcome, generator, and observation doctrines. -/
structure DeterministicSystem (D : OutcomeDoctrine.{uDoctrine}) (G : GeneratorRoster D)
    (O : ObservationDoctrine.{uDoctrine, uObservation} D) where
  State : D.Color → Type uState
  observe : {c : D.Color} → (i : O.Name c) → State c → O.Value i
  evaluate : {c : D.Color} → (a : G.Generator c) → State c → D.Outcome State a.1

section RelationTower

variable {D : OutcomeDoctrine.{uSemantic}} {G : GeneratorRoster D}
  {O : ObservationDoctrine.{uSemantic, uSemantic} D} {X : DeterministicSystem D G O}

/-- Color-indexed binary relation family on a deterministic system. -/
abbrev RelationFamily (X : DeterministicSystem D G O) :=
  (c : D.Color) → X.State c → X.State c → Prop

/-- Equality of every distinguished present observation. -/
def PresentEquivalent (X : DeterministicSystem D G O) (c : D.Color) (x y : X.State c) : Prop :=
  ∀ i : O.Name c, X.observe i x = X.observe i y

/-- One future-refinement step comparing outcomes via `Outcome.Rel`. -/
def FutureStep (X : DeterministicSystem D G O) (R : RelationFamily X) : RelationFamily X :=
  fun c x y =>
    PresentEquivalent X c x y ∧
      ∀ a : G.Generator c, OutcomeDoctrine.Outcome.Rel R (X.evaluate a x) (X.evaluate a y)

/-- Finite-depth indistinguishability tower beginning at present equality. -/
def DepthRelation (X : DeterministicSystem D G O) : Nat → RelationFamily X
  | 0 => PresentEquivalent X
  | Nat.succ n => FutureStep X (DepthRelation X n)

/-- Indistinguishability across all finite horizons. -/
def FutureEquivalent (X : DeterministicSystem D G O) : RelationFamily X :=
  fun c x y => ∀ n, DepthRelation X n c x y

/-- A deterministic system is future-separated when complete-future equivalence implies equality. -/
def FutureSeparated (Y : DeterministicSystem D G O) : Prop :=
  ∀ c (y y' : Y.State c), FutureEquivalent Y c y y' → y = y'

private theorem outcomeRel_forall_iff {ι : Type uIndex} (i0 : ι)
    (R : ι → (c : D.Color) → X.State c → X.State c → Prop) {c : D.Color} {a : D.Generator c}
    (u v : D.Outcome X.State a) :
    OutcomeDoctrine.Outcome.Rel (fun d x y => ∀ i, R i d x y) u v ↔
      ∀ i, OutcomeDoctrine.Outcome.Rel (R i) u v := by
  refine ⟨fun huv i => OutcomeDoctrine.Outcome.Rel.mono (fun _ _ _ hxy => hxy i) huv, fun h => ?_⟩
  cases h0 : h i0 with
  | live tag label _ => exact .live tag label fun i => by cases h i with | live _ _ hi => exact hi
  | nonlive tag payload => exact .nonlive tag payload
  | excluded left right => exact .excluded left right

theorem futureEquivalent_iff_step (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔ FutureStep X (FutureEquivalent X) c x y := by
  refine ⟨fun h => ⟨h 0, fun a =>
    (outcomeRel_forall_iff 0 (fun n => DepthRelation X n) (X.evaluate a x) (X.evaluate a y)).2
      fun n => (h (Nat.succ n)).2 a⟩, fun h n => ?_⟩
  cases n with
  | zero => exact h.1
  | succ n => exact ⟨h.1, fun a => OutcomeDoctrine.Outcome.Rel.mono (fun _ _ _ huv => huv n) (h.2 a)⟩

/-- Sound behavioral congruence on a deterministic system. -/
structure IsSoundFutureCongruence (X : DeterministicSystem D G O) (R : RelationFamily X) : Prop where
  refl : ∀ c x, R c x x
  symm : ∀ c x y, R c x y → R c y x
  trans : ∀ c x y z, R c x y → R c y z → R c x z
  stable : ∀ {c : D.Color} (a : G.Generator c) {x y : X.State c},
    R c x y → OutcomeDoctrine.Outcome.Rel R (X.evaluate a x) (X.evaluate a y)
  observes : ∀ {c : D.Color} {x y : X.State c}, R c x y → PresentEquivalent X c x y

theorem soundCongruence_le_futureEquivalent {R : RelationFamily X}
    (hR : IsSoundFutureCongruence X R) :
    ∀ c x y, R c x y → FutureEquivalent X c x y := by
  intro c x y hxy n
  induction n generalizing c x y with
  | zero => exact hR.observes hxy
  | succ n ih =>
      exact ⟨hR.observes hxy,
        fun a => OutcomeDoctrine.Outcome.Rel.mono (fun d u v => ih d u v) (hR.stable a hxy)⟩

end RelationTower

/-! ### Linear SSM DeterministicSystem & Kalman Observability -/

/-- Single-color, single-generator pure-live outcome doctrine for linear state-space models. -/
def ssmDoctrine : OutcomeDoctrine.{0} where
  Color := Unit
  Generator := fun _ => Unit
  LiveTag := fun _ => Unit
  target := fun _ _ => ()
  LiveLabel := fun _ _ => Unit
  NonliveTag := fun _ => PEmpty
  NonlivePayload := fun _ t => PEmpty.elim t
  hasExclusion := fun _ => false

/-- Full generator roster admitting the single SSM time step. -/
def ssmRoster : GeneratorRoster ssmDoctrine where
  Admitted := fun _ => True

/-- Linear readout observation doctrine into `Fin p → K`. -/
def ssmObservation (K : Type) (p : ℕ) : ObservationDoctrine.{0, 0} ssmDoctrine where
  Name := fun _ => Unit
  Value := fun _ => Fin p → K

/-- Linear SSM as a `DeterministicSystem`: state space `Fin d → K`, transition `x ↦ A *ᵥ x`,
and observation `x ↦ C *ᵥ x`. -/
def ssmSystem {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) :
    DeterministicSystem.{0, 0, 0} ssmDoctrine ssmRoster (ssmObservation K p) where
  State := fun _ => Fin d → K
  observe := fun _ x => C *ᵥ x
  evaluate := fun _ x => OutcomeDoctrine.Outcome.live () () (A *ᵥ x)

theorem ssm_presentEquivalent_iff {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K)
    (x y : Fin d → K) :
    PresentEquivalent (ssmSystem A C) () x y ↔ C *ᵥ (x - y) = 0 := by
  constructor
  · intro h
    have hobs : C *ᵥ x = C *ᵥ y := h ()
    rw [Matrix.mulVec_sub, hobs, sub_self]
  · intro h _
    change C *ᵥ x = C *ᵥ y
    rw [Matrix.mulVec_sub] at h
    exact sub_eq_zero.mp h

/-- Exact observability depth characterization for linear SSMs:
`DepthRelation (ssmSystem A C) n () x y ↔ ∀ k ≤ n, C *ᵥ ((A ^ k) *ᵥ (x - y)) = 0`. -/
theorem ssm_depthRelation_iff {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) :
    ∀ (n : ℕ) (x y : Fin d → K),
      DepthRelation (ssmSystem A C) n () x y ↔
        ∀ k ≤ n, C *ᵥ ((A ^ k) *ᵥ (x - y)) = 0
  | 0, x, y => by
    simp only [DepthRelation, Nat.le_zero, forall_eq, pow_zero, Matrix.one_mulVec]
    exact ssm_presentEquivalent_iff A C x y
  | n + 1, x, y => by
    constructor
    · rintro ⟨hpres, hstep⟩ k hk
      cases k with
      | zero =>
        simpa [pow_zero, Matrix.one_mulVec] using (ssm_presentEquivalent_iff A C x y).mp hpres
      | succ k =>
        have hstep0 := hstep ⟨(), trivial⟩
        cases hstep0 with
        | live _ _ hrel =>
          have hk_le : k ≤ n := Nat.le_of_succ_le_succ hk
          have hih := (ssm_depthRelation_iff A C n (A *ᵥ x) (A *ᵥ y)).mp hrel k hk_le
          rw [← Matrix.mulVec_sub, Matrix.mulVec_mulVec (x - y) (A ^ k) A, ← pow_succ] at hih
          exact hih
    · intro hall
      refine ⟨(ssm_presentEquivalent_iff A C x y).mpr ?_, ?_⟩
      · simpa [pow_zero, Matrix.one_mulVec] using hall 0 (Nat.zero_le _)
      · intro a
        rcases a with ⟨g, hg⟩
        cases g
        constructor
        refine (ssm_depthRelation_iff A C n (A *ᵥ x) (A *ᵥ y)).mpr fun k hk => ?_
        rw [← Matrix.mulVec_sub, Matrix.mulVec_mulVec (x - y) (A ^ k) A, ← pow_succ]
        exact hall (k + 1) (Nat.succ_le_succ hk)

theorem ssm_futureEquivalent_iff {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K)
    (x y : Fin d → K) :
    FutureEquivalent (ssmSystem A C) () x y ↔
      ∀ k : ℕ, C *ᵥ ((A ^ k) *ᵥ (x - y)) = 0 := by
  constructor
  · intro h k
    exact (ssm_depthRelation_iff A C k x y).mp (h k) k le_rfl
  · intro h n
    exact (ssm_depthRelation_iff A C n x y).mpr fun k _ => h k

private theorem sum_mulVec_eq {K : Type} [CommRing K] {α : Type*} {d : ℕ}
    (s : Finset α) (M : α → Matrix (Fin d) (Fin d) K) (v : Fin d → K) :
    (∑ i ∈ s, M i) *ᵥ v = ∑ i ∈ s, M i *ᵥ v := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert a t ha ih =>
    rw [Finset.sum_insert ha, Finset.sum_insert ha, Matrix.add_mulVec, ih]

/-- Universal monic-annihilator observability collapse: if `P` is a monic annihilating polynomial
of `A`, vanishing of `C *ᵥ ((A ^ k) *ᵥ v)` for all `k < P.natDegree` forces vanishing for all `n`. -/
theorem monic_annihilator_obs_collapse {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K)
    (P : Polynomial K) (hmon : P.Monic) (hann : Polynomial.aeval A P = 0)
    (v : Fin d → K) (h0 : ∀ k < P.natDegree, C *ᵥ ((A ^ k) *ᵥ v) = 0) :
    ∀ n : ℕ, C *ᵥ ((A ^ n) *ᵥ v) = 0 := by
  let m := P.natDegree
  have hlead : P.coeff m = 1 := hmon.coeff_natDegree
  have hsum_ann : A ^ m + ∑ j ∈ Finset.range m, P.coeff j • A ^ j = 0 := by
    have h1 : Polynomial.aeval A P =
        ∑ j ∈ Finset.range (m + 1), P.coeff j • A ^ j := by
      rw [Polynomial.aeval_def, Polynomial.eval₂_eq_sum_range]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [Algebra.smul_def]
    rw [h1, Finset.sum_range_succ, hlead, one_smul, add_comm] at hann
    exact hann
  have hAm : A ^ m = - ∑ j ∈ Finset.range m, P.coeff j • A ^ j :=
    eq_neg_of_add_eq_zero_left hsum_ann
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    by_cases hlt : n < m
    · exact h0 n hlt
    · have hge : m ≤ n := Nat.le_of_not_lt hlt
      let r := n - m
      have hr : r + m = n := Nat.sub_add_cancel hge
      rw [← hr, pow_add, hAm, Matrix.mul_neg, Matrix.mul_sum]
      have hterm :
          ∑ j ∈ Finset.range m, A ^ r * (P.coeff j • A ^ j) =
            ∑ j ∈ Finset.range m, P.coeff j • A ^ (r + j) := by
        refine Finset.sum_congr rfl fun j _ => ?_
        rw [Matrix.mul_smul, ← pow_add]
      rw [hterm, Matrix.neg_mulVec, Matrix.mulVec_neg, sum_mulVec_eq, Matrix.mulVec_sum]
      have hzero :
          ∑ j ∈ Finset.range m, C *ᵥ ((P.coeff j • A ^ (r + j)) *ᵥ v) = 0 := by
        refine Finset.sum_eq_zero fun j hj => ?_
        have hjm : j < m := Finset.mem_range.mp hj
        have hrj : r + j < n := by omega
        rw [Matrix.smul_mulVec, Matrix.mulVec_smul, ih (r + j) hrj, smul_zero]
      rw [hzero, neg_zero]

theorem ssm_stabilizes_of_monic_annihilator {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K)
    (P : Polynomial K) (hmon : P.Monic) (hdeg : 1 ≤ P.natDegree)
    (hann : Polynomial.aeval A P = 0) (x y : Fin d → K) :
    FutureEquivalent (ssmSystem A C) () x y ↔
      DepthRelation (ssmSystem A C) (P.natDegree - 1) () x y := by
  rw [ssm_futureEquivalent_iff, ssm_depthRelation_iff]
  constructor
  · intro hall k _
    exact hall k
  · intro hlt
    refine monic_annihilator_obs_collapse A C P hmon hann (x - y) fun k hk => ?_
    exact hlt k (by omega)

/-- Cayley–Hamilton observability collapse for any linear pair `(A, C)` of dimension `d`. -/
theorem cayley_hamilton_obs_collapse {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) (v : Fin d → K) :
    (∀ k : ℕ, C *ᵥ ((A ^ k) *ᵥ v) = 0) ↔
      (∀ k : Fin d, C *ᵥ ((A ^ (k : ℕ)) *ᵥ v) = 0) := by
  constructor
  · intro h k
    exact h k
  · intro h
    by_cases hnt : Nontrivial K
    · haveI := hnt
      refine monic_annihilator_obs_collapse A C A.charpoly (Matrix.charpoly_monic A)
        (Matrix.aeval_self_charpoly A) v fun k hk => ?_
      have hkd : k < d := by
        have hdeg : A.charpoly.natDegree = d := by
          rw [Matrix.charpoly_natDegree_eq_dim A, Fintype.card_fin]
        omega
      exact h ⟨k, hkd⟩
    · haveI : Subsingleton K := not_nontrivial_iff_subsingleton.mp hnt
      intro k
      exact Subsingleton.elim _ _

/-- Kalman unobservable subspace `⋂ k : Fin d, ker (C * A^k) ≤ (Fin d → K)`. -/
def unobsSubspace {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) :
    Submodule K (Fin d → K) :=
  ⨅ k : Fin d, LinearMap.ker (Matrix.mulVecLin (C * A ^ (k : ℕ)))

theorem mem_unobsSubspace_iff {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) (v : Fin d → K) :
    v ∈ unobsSubspace A C ↔ ∀ k : Fin d, C *ᵥ ((A ^ (k : ℕ)) *ᵥ v) = 0 := by
  simp only [unobsSubspace, Submodule.mem_iInf, LinearMap.mem_ker, Matrix.mulVecLin_apply,
    ← Matrix.mulVec_mulVec]

theorem mem_unobsSubspace_iff_all_nat {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) (v : Fin d → K) :
    v ∈ unobsSubspace A C ↔ ∀ k : ℕ, C *ᵥ ((A ^ k) *ᵥ v) = 0 := by
  rw [mem_unobsSubspace_iff, cayley_hamilton_obs_collapse]

theorem ssm_futureEquivalent_iff_sub_mem_unobs {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K)
    (x y : Fin d → K) :
    FutureEquivalent (ssmSystem A C) () x y ↔ x - y ∈ unobsSubspace A C := by
  rw [ssm_futureEquivalent_iff, mem_unobsSubspace_iff_all_nat]

theorem ssm_futureSeparated_iff_unobs_eq_bot {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) :
    FutureSeparated (ssmSystem A C) ↔ unobsSubspace A C = ⊥ := by
  constructor
  · intro hsep
    rw [Submodule.eq_bot_iff]
    intro v hv
    have hfe : FutureEquivalent (ssmSystem A C) () v (0 : Fin d → K) :=
      (ssm_futureEquivalent_iff_sub_mem_unobs A C v 0).mpr (by simpa using hv)
    exact hsep () v (0 : Fin d → K) hfe
  · intro hbot c x y hxy
    cases c
    let x' : Fin d → K := x
    let y' : Fin d → K := y
    have hsub : x' - y' ∈ unobsSubspace A C :=
      (ssm_futureEquivalent_iff_sub_mem_unobs A C x' y').mp hxy
    rw [hbot, Submodule.mem_bot] at hsub
    change x' = y'
    exact sub_eq_zero.mp hsub

end DeterministicSystemsAndObservability

section PlanarRotQuantAndFanPrimitives

/-- Standard 2×2 planar rotation matrix `R(θ)`. -/
noncomputable def rot2 (θ : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![Real.cos θ, -Real.sin θ; Real.sin θ, Real.cos θ]

theorem rot2_zero : rot2 0 = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [rot2]

theorem rot2_add (θ φ : ℝ) : rot2 (θ + φ) = rot2 θ * rot2 φ := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [rot2, Matrix.mul_apply, Fin.sum_univ_two, Real.cos_add, Real.sin_add] <;> ring

theorem rot2_transpose (θ : ℝ) : (rot2 θ)ᵀ = rot2 (-θ) := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [rot2, Real.cos_neg, Real.sin_neg]

theorem transpose_mul_rot2 (θ : ℝ) : (rot2 θ)ᵀ * rot2 θ = 1 := by
  rw [rot2_transpose, ← rot2_add, neg_add_cancel, rot2_zero]

/-- Dot product restricted to finite support `s : Finset ι`. -/
def dotOn {ι : Type*} (s : Finset ι) (w x : ι → ℝ) : ℝ :=
  ∑ i ∈ s, w i * x i

/-- `ℓ₁` norm restricted to finite support `s : Finset ι`. -/
def l1Norm {ι : Type*} (s : Finset ι) (w : ι → ℝ) : ℝ :=
  ∑ i ∈ s, |w i|

/-- Uniform coordinatewise quantization error bound: `|qx i - x i| ≤ Δ / 2` on `s`. -/
def UniformQuantError {ι : Type*} (s : Finset ι) (Δ : ℝ) (x qx : ι → ℝ) : Prop :=
  ∀ i ∈ s, |qx i - x i| ≤ Δ / 2

/-- Adversarial worst-case grid-alignment quantization error opposing the sign of `w i`. -/
noncomputable def advQuantErr {ι : Type*} (w : ι → ℝ) (Δ : ℝ) (i : ι) : ℝ :=
  if 0 ≤ w i then -(Δ / 2) else Δ / 2

/-- Adversarial quantized vector `x + advQuantErr w Δ`. -/
noncomputable def advQuantized {ι : Type*} (w : ι → ℝ) (Δ : ℝ) (x : ι → ℝ) : ι → ℝ :=
  fun i => x i + advQuantErr w Δ i

theorem quant_dot_error_bound {ι : Type*} (s : Finset ι) (w x qx : ι → ℝ) (Δ : ℝ)
    (herr : UniformQuantError s Δ x qx) :
    |dotOn s w qx - dotOn s w x| ≤ (Δ / 2) * l1Norm s w := by
  have hdiff : dotOn s w qx - dotOn s w x = ∑ i ∈ s, w i * (qx i - x i) := by
    unfold dotOn
    rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [hdiff]
  calc |∑ i ∈ s, w i * (qx i - x i)|
      ≤ ∑ i ∈ s, |w i * (qx i - x i)| := Finset.abs_sum_le_sum_abs _ _
    _ = ∑ i ∈ s, |w i| * |qx i - x i| := Finset.sum_congr rfl fun i _ => abs_mul _ _
    _ ≤ ∑ i ∈ s, |w i| * (Δ / 2) :=
        Finset.sum_le_sum fun i hi => mul_le_mul_of_nonneg_left (herr i hi) (abs_nonneg _)
    _ = (Δ / 2) * l1Norm s w := by
        unfold l1Norm
        rw [← Finset.sum_mul, mul_comm]

theorem sharp_uniform_quant_no_flip_iff {ι : Type*} (s : Finset ι) (w x : ι → ℝ) {Δ : ℝ}
    (hΔ : 0 ≤ Δ) :
    (∀ qx : ι → ℝ, UniformQuantError s Δ x qx → 0 < dotOn s w qx) ↔
      (Δ / 2) * l1Norm s w < dotOn s w x := by
  constructor
  · intro hall
    have hadm : UniformQuantError s Δ x (advQuantized w Δ x) := by
      intro i _
      unfold advQuantized advQuantErr
      simp only [add_sub_cancel_left]
      split_ifs
      · rw [abs_neg, abs_of_nonneg (by linarith)]
      · rw [abs_of_nonneg (by linarith)]
    have hpos := hall (advQuantized w Δ x) hadm
    have hdot : dotOn s w (advQuantized w Δ x) = dotOn s w x - (Δ / 2) * l1Norm s w := by
      unfold dotOn advQuantized advQuantErr l1Norm
      have hterm : ∀ i ∈ s,
          w i * (x i + if 0 ≤ w i then -(Δ / 2) else Δ / 2) = w i * x i - (Δ / 2) * |w i| := by
        intro i _
        split_ifs with hw
        · rw [abs_of_nonneg hw]; ring
        · rw [abs_of_neg (not_le.mp hw)]; ring
      rw [Finset.sum_congr rfl hterm, Finset.sum_sub_distrib, ← Finset.mul_sum]
    rw [hdot] at hpos
    linarith
  · intro hlt qx herr
    have h := (abs_le.mp (quant_dot_error_bound s w x qx Δ herr)).1
    linarith

/-- Signed fan margin `M = ∑_{i ∈ s} f_i`. -/
def fanMargin {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, f i

/-- Gross fan mass `G = ∑_{i ∈ s} |f_i|`. -/
def grossMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, |f i|

/-- Gross-to-net condition number `κ = G / M`. -/
noncomputable def kappa {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  grossMass s f / fanMargin s f

/-- Sharp coordinatewise-relative no-flip radius `r* = κ⁻¹ = M / G`. -/
noncomputable def flipRadius {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  (kappa s f)⁻¹

/-- Fixed-norm rank-1 erasure family `w'(u) = w - u * ⟨rhat, w⟩ • rhat`. -/
noncomputable def eraseWrite {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (w rhat : E) (u : ℝ) : E :=
  w - (u * inner ℝ rhat w) • rhat

theorem eraseWrite_proj {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (w rhat : E) (u : ℝ) (hr : ‖rhat‖ = 1) :
    inner ℝ rhat (eraseWrite w rhat u) = (1 - u) * inner ℝ rhat w := by
  unfold eraseWrite
  rw [inner_sub_right, real_inner_smul_right, real_inner_self_eq_norm_sq, hr]
  ring

theorem eraseWrite_annihilates {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (w rhat : E) (hr : ‖rhat‖ = 1) :
    inner ℝ rhat (eraseWrite w rhat 1) = 0 := by
  rw [eraseWrite_proj w rhat 1 hr]
  ring

theorem eraseWrite_preserves_orth {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (w rhat v : E) (u : ℝ) (hv : inner ℝ rhat v = 0) :
    inner ℝ v (eraseWrite w rhat u) = inner ℝ v w := by
  unfold eraseWrite
  rw [inner_sub_right, real_inner_smul_right, real_inner_comm rhat v, hv, mul_zero, sub_zero]

end PlanarRotQuantAndFanPrimitives

section SoftmaxGramFarkasAndNSPrimitives

/-- Inverse-temperature-`β` softmax distribution on a finite index set `ι`. -/
noncomputable def softmax {ι : Type*} [Fintype ι] (β : ℝ) (z : ι → ℝ) (i : ι) : ℝ :=
  Real.exp (β * z i) / ∑ j : ι, Real.exp (β * z j)

theorem softmax_denom_pos {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) :
    0 < ∑ j : ι, Real.exp (β * z j) :=
  Finset.sum_pos (fun j _ => Real.exp_pos (β * z j)) Finset.univ_nonempty

theorem softmax_pos {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) (i : ι) :
    0 < softmax β z i :=
  div_pos (Real.exp_pos (β * z i)) (softmax_denom_pos β z)

theorem softmax_sum_one {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) :
    ∑ i : ι, softmax β z i = 1 := by
  unfold softmax
  rw [← Finset.sum_div]
  exact div_self (softmax_denom_pos β z).ne'

/-- Multiplicity-tight Top-1 softmax probability lower bound. -/
theorem softmax_top1_ge {ι : Type*} [Fintype ι] [DecidableEq ι] [Nonempty ι]
    {β Δ : ℝ} (hβ : 0 ≤ β) (z : ι → ℝ) (i₀ : ι)
    (hgap : ∀ j : ι, j ≠ i₀ → Δ ≤ z i₀ - z j) :
    Real.exp (β * Δ) / (((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ)) ≤ softmax β z i₀ := by
  have hN1_nonneg : (0 : ℝ) ≤ (Fintype.card ι : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (Fintype.card ι : ℝ) := Nat.one_le_cast.mpr Fintype.card_pos
    linarith
  have hcard_erase : ((Finset.univ.erase i₀).card : ℝ) = (Fintype.card ι : ℝ) - 1 := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ i₀), Finset.card_univ,
      Nat.cast_sub Fintype.card_pos, Nat.cast_one]
  have hrest_le : ∑ j ∈ Finset.univ.erase i₀, Real.exp (β * z j) ≤
      ((Fintype.card ι : ℝ) - 1) * Real.exp (β * (z i₀ - Δ)) := by
    calc ∑ j ∈ Finset.univ.erase i₀, Real.exp (β * z j)
        ≤ ∑ _j ∈ Finset.univ.erase i₀, Real.exp (β * (z i₀ - Δ)) :=
          Finset.sum_le_sum fun j hj => Real.exp_le_exp.mpr
            (mul_le_mul_of_nonneg_left (by linarith [hgap j (Finset.mem_erase.mp hj).1]) hβ)
      _ = ((Fintype.card ι : ℝ) - 1) * Real.exp (β * (z i₀ - Δ)) := by
          rw [Finset.sum_const, nsmul_eq_mul, hcard_erase]
  have hden_le : ∑ j : ι, Real.exp (β * z j) ≤
      Real.exp (β * z i₀) + ((Fintype.card ι : ℝ) - 1) * Real.exp (β * (z i₀ - Δ)) := by
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i₀)]
    linarith
  have hrhs_pos : 0 < ((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ) := by
    linarith [Real.exp_pos (β * Δ)]
  have hexp_split : Real.exp (β * (z i₀ - Δ)) * Real.exp (β * Δ) = Real.exp (β * z i₀) := by
    rw [← Real.exp_add]; congr 1; ring
  unfold softmax
  rw [div_le_div_iff₀ hrhs_pos (softmax_denom_pos β z)]
  have hmul := mul_le_mul_of_nonneg_left hden_le (Real.exp_pos (β * Δ)).le
  calc Real.exp (β * Δ) * ∑ j : ι, Real.exp (β * z j)
      ≤ Real.exp (β * Δ) * Real.exp (β * z i₀) +
          ((Fintype.card ι : ℝ) - 1) * (Real.exp (β * (z i₀ - Δ)) * Real.exp (β * Δ)) := by linarith
    _ = Real.exp (β * z i₀) * (((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ)) := by
        rw [hexp_split]; ring

/-- Worst-case needle attention mass at context length `N`, inverse temperature `β`, and minimum
needle-over-distractor logit gap `Δ`: `1 / (1 + (N - 1) exp(-β Δ))`. -/
noncomputable def needleMassBound (N : ℕ) (β Δ : ℝ) : ℝ :=
  1 / (1 + ((N : ℝ) - 1) * Real.exp (-(β * Δ)))

theorem needle_mass_ge_iff_log_margin {N : ℕ} (hN : 2 ≤ N) (β Δ : ℝ)
    {τ : ℝ} (hτ0 : 0 < τ) (hτ1 : τ < 1) :
    τ ≤ needleMassBound N β Δ ↔ Real.log ((τ / (1 - τ)) * ((N : ℝ) - 1)) ≤ β * Δ := by
  have hN1_pos : (0 : ℝ) < (N : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (N : ℝ) := Nat.ofNat_le_cast.mpr hN
    linarith
  have h1τ_pos : 0 < 1 - τ := sub_pos.mpr hτ1
  have hden_pos : 0 < 1 + ((N : ℝ) - 1) * Real.exp (-(β * Δ)) := by positivity
  have harg_pos : 0 < (τ / (1 - τ)) * ((N : ℝ) - 1) := by positivity
  unfold needleMassBound
  rw [le_div_iff₀ hden_pos, Real.log_le_iff_le_exp harg_pos]
  constructor
  · intro h
    have h1 : τ * ((N : ℝ) - 1) * Real.exp (-(β * Δ)) ≤ 1 - τ := by linarith
    have h2 : (τ / (1 - τ)) * ((N : ℝ) - 1) * Real.exp (-(β * Δ)) ≤ 1 := by
      rw [div_mul_eq_mul_div, div_mul_eq_mul_div, div_le_one h1τ_pos]
      exact h1
    have hmul := mul_le_mul_of_nonneg_right h2 (Real.exp_pos (β * Δ)).le
    rw [mul_assoc, ← Real.exp_add, neg_add_cancel, Real.exp_zero, mul_one, one_mul] at hmul
    exact hmul
  · intro h
    have hmul := mul_le_mul_of_nonneg_right h (Real.exp_pos (-(β * Δ))).le
    rw [← Real.exp_add, add_neg_cancel, Real.exp_zero] at hmul
    have h1 : τ * ((N : ℝ) - 1) * Real.exp (-(β * Δ)) ≤ 1 - τ := by
      rw [div_mul_eq_mul_div, div_mul_eq_mul_div, div_le_one h1τ_pos] at hmul
      exact hmul
    linarith

theorem needle_mass_const_temp_tendsto_zero (β Δ : ℝ) :
    Tendsto (fun N : ℕ => needleMassBound N β Δ) atTop (nhds 0) := by
  unfold needleMassBound
  have hcast : Tendsto (fun N : ℕ => (N : ℝ)) atTop atTop := tendsto_natCast_atTop_atTop
  have hsub : Tendsto (fun N : ℕ => (N : ℝ) - 1) atTop atTop :=
    hcast.atTop_add tendsto_const_nhds
  have hmul : Tendsto (fun N : ℕ => ((N : ℝ) - 1) * Real.exp (-(β * Δ))) atTop atTop :=
    hsub.atTop_mul_const (Real.exp_pos _)
  have hden : Tendsto (fun N : ℕ => 1 + ((N : ℝ) - 1) * Real.exp (-(β * Δ))) atTop atTop :=
    tendsto_const_nhds.add_atTop hmul
  exact tendsto_const_nhds.div_atTop hden

/-- Needle attention mass under logarithmic temperature scaling `β(N) = c * log N`. -/
noncomputable def logScaledNeedleMass (c Δ : ℝ) (N : ℕ) : ℝ :=
  needleMassBound N (c * Real.log (N : ℝ)) Δ

theorem logScaledNeedleMass_eq (c Δ : ℝ) {N : ℕ} (hN : 1 ≤ N) :
    logScaledNeedleMass c Δ N =
      1 / (1 + (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ)) := by
  have hNpos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr (by omega)
  unfold logScaledNeedleMass needleMassBound
  have hexp : Real.exp (-(c * Real.log (N : ℝ) * Δ)) = (N : ℝ) ^ (-(c * Δ)) := by
    rw [Real.rpow_def_of_pos hNpos]
    congr 1
    ring
  have hpow : (N : ℝ) * (N : ℝ) ^ (-(c * Δ)) = (N : ℝ) ^ (1 - c * Δ) := by
    calc (N : ℝ) * (N : ℝ) ^ (-(c * Δ))
        = (N : ℝ) ^ (1 : ℝ) * (N : ℝ) ^ (-(c * Δ)) := by rw [Real.rpow_one]
      _ = (N : ℝ) ^ ((1 : ℝ) + -(c * Δ)) := (Real.rpow_add hNpos _ _).symm
      _ = (N : ℝ) ^ (1 - c * Δ) := by congr 1
  have hfac : ((N : ℝ) - 1) * (N : ℝ) ^ (-(c * Δ)) = (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ) := by
    rw [← hpow]
    have hNne : (N : ℝ) ≠ 0 := hNpos.ne'
    calc ((N : ℝ) - 1) * (N : ℝ) ^ (-(c * Δ))
        = (1 - (N : ℝ)⁻¹) * (N : ℝ) * (N : ℝ) ^ (-(c * Δ)) := by field_simp [hNne]
      _ = (1 - (N : ℝ)⁻¹) * ((N : ℝ) * (N : ℝ) ^ (-(c * Δ))) := by ring
  rw [hexp, hfac]

theorem needle_phase_supercritical {c Δ : ℝ} (hsup : 1 < c * Δ) :
    Tendsto (logScaledNeedleMass c Δ) atTop (nhds 1) := by
  have hpos_exp : 0 < c * Δ - 1 := sub_pos.mpr hsup
  have hcast : Tendsto (fun N : ℕ => (N : ℝ)) atTop atTop := tendsto_natCast_atTop_atTop
  have hinv : Tendsto (fun N : ℕ => (N : ℝ)⁻¹) atTop (nhds 0) :=
    tendsto_inv_atTop_zero.comp hcast
  have hcoef : Tendsto (fun N : ℕ => 1 - (N : ℝ)⁻¹) atTop (nhds 1) := by
    simpa only [sub_zero] using (tendsto_const_nhds (x := (1 : ℝ))).sub hinv
  have hpow : Tendsto (fun N : ℕ => (N : ℝ) ^ (1 - c * Δ)) atTop (nhds 0) := by
    have h0 : Tendsto (fun N : ℕ => (N : ℝ) ^ (-(c * Δ - 1))) atTop (nhds 0) :=
      (tendsto_rpow_neg_atTop hpos_exp).comp hcast
    have hneg_eq : -(c * Δ - 1) = 1 - c * Δ := by ring
    rw [hneg_eq] at h0
    exact h0
  have hprod : Tendsto (fun N : ℕ => (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ)) atTop (nhds 0) := by
    simpa only [mul_zero] using hcoef.mul hpow
  have hden : Tendsto (fun N : ℕ => 1 + (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ))
      atTop (nhds 1) := by
    simpa only [add_zero] using (tendsto_const_nhds (x := (1 : ℝ))).add hprod
  have hlim : Tendsto (fun N : ℕ => 1 / (1 + (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ)))
      atTop (nhds 1) := by
    have h0 : Tendsto (fun N : ℕ => (1 : ℝ) / (1 + (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ)))
        atTop (nhds ((1 : ℝ) / 1)) :=
      tendsto_const_nhds.div hden one_ne_zero
    rw [div_one] at h0
    exact h0
  refine hlim.congr' ?_
  filter_upwards [eventually_ge_atTop (1 : ℕ)] with N hN
  exact (logScaledNeedleMass_eq c Δ hN).symm

/-- Gram matrix `G_{ij} = ⟨r_i, r_j⟩` of a finite family of vectors `r : Fin K → E`. -/
noncomputable def gramMatrix {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {K : ℕ} (r : Fin K → E) : Matrix (Fin K) (Fin K) ℝ :=
  fun i j => inner ℝ (r i) (r j)

/-- Dual synthesis `u* = ∑_k λ_k r_k`. -/
def gramSynthesize {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {K : ℕ} (r : Fin K → E) (lam : Fin K → ℝ) : E :=
  ∑ k : Fin K, lam k • r k

/-- Gram-space KKT certificate: dual nonnegativity, primal feasibility, and complementary slackness. -/
structure IsKKTCertificate {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {K : ℕ} (r : Fin K → E) (h : Fin K → ℝ) (lam : Fin K → ℝ) : Prop where
  dualNonneg : ∀ k : Fin K, 0 ≤ lam k
  primalFeasible : ∀ k : Fin K, h k ≤ (gramMatrix r).mulVec lam k
  compSlack : ∀ k : Fin K, lam k * ((gramMatrix r).mulVec lam k - h k) = 0

theorem inner_row_gramSynthesize {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {K : ℕ} (r : Fin K → E) (lam : Fin K → ℝ) (k : Fin K) :
    inner ℝ (r k) (gramSynthesize r lam) = (gramMatrix r).mulVec lam k := by
  unfold gramSynthesize gramMatrix
  rw [inner_sum]
  simp only [Matrix.mulVec, dotProduct, real_inner_smul_right]
  refine Finset.sum_congr rfl fun _ _ => by ring

theorem norm_sq_gramSynthesize_eq_quad {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {K : ℕ} (r : Fin K → E) (lam : Fin K → ℝ) :
    ‖gramSynthesize r lam‖ ^ 2 = lam ⬝ᵥ (gramMatrix r).mulVec lam := by
  rw [← real_inner_self_eq_norm_sq]
  have h : inner ℝ (gramSynthesize r lam) (gramSynthesize r lam) =
      ∑ k : Fin K, lam k * inner ℝ (r k) (gramSynthesize r lam) := by
    conv_lhs => rw [gramSynthesize]
    rw [sum_inner]
    refine Finset.sum_congr rfl fun k _ => real_inner_smul_left (r k) (gramSynthesize r lam) (lam k)
  rw [h]
  simp only [dotProduct, inner_row_gramSynthesize]

theorem kkt_pythagorean_surplus {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {K : ℕ} (r : Fin K → E) (h lam : Fin K → ℝ) (u : E)
    (hcs : ∀ k : Fin K, lam k * ((gramMatrix r).mulVec lam k - h k) = 0) :
    ‖u‖ ^ 2 - ‖gramSynthesize r lam‖ ^ 2 =
      ‖u - gramSynthesize r lam‖ ^ 2 +
        2 * ∑ k : Fin K, lam k * (inner ℝ (r k) u - h k) := by
  have hval : ‖gramSynthesize r lam‖ ^ 2 = ∑ k : Fin K, lam k * h k := by
    rw [norm_sq_gramSynthesize_eq_quad]
    simp only [dotProduct]
    refine Finset.sum_congr rfl fun k _ => by linarith [hcs k]
  have hinner : inner ℝ (gramSynthesize r lam) u = ∑ k : Fin K, lam k * inner ℝ (r k) u := by
    unfold gramSynthesize
    rw [sum_inner]
    refine Finset.sum_congr rfl fun k _ => real_inner_smul_left (r k) u (lam k)
  have hsq : ‖u - gramSynthesize r lam‖ ^ 2 =
      ‖u‖ ^ 2 - 2 * inner ℝ (gramSynthesize r lam) u + ‖gramSynthesize r lam‖ ^ 2 := by
    rw [norm_sub_sq_real, real_inner_comm]
  have hsum : (∑ k : Fin K, lam k * (inner ℝ (r k) u - h k)) =
      (∑ k : Fin K, lam k * inner ℝ (r k) u) - ∑ k : Fin K, lam k * h k := by
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun _ _ => by ring
  rw [hsq, hsum, ← hinner, ← hval]
  ring

/-- Farkas rectangular infeasibility lemma: nonnegative weights `lam` satisfying `lam G = 0` and
`lam · b < 0` certify that no `z` satisfies `G z + b ≥ 0`. -/
theorem farkas_rect (K n : ℕ) (G : Matrix (Fin K) (Fin n) ℝ) (b lam : Fin K → ℝ)
    (hpos : ∀ k, 0 ≤ lam k) (hker : Matrix.vecMul lam G = 0) (hneg : lam ⬝ᵥ b < 0) :
    ¬ ∃ z : Fin n → ℝ, ∀ k, 0 ≤ G.mulVec z k + b k := by
  rintro ⟨z, hz⟩
  have hnn : 0 ≤ ∑ k : Fin K, lam k * (G.mulVec z k + b k) :=
    Finset.sum_nonneg fun k _ => mul_nonneg (hpos k) (hz k)
  have hsplit : ∑ k : Fin K, lam k * (G.mulVec z k + b k) =
      lam ⬝ᵥ (G.mulVec z) + lam ⬝ᵥ b := by
    simp only [dotProduct, mul_add, Finset.sum_add_distrib]
  have hzero : lam ⬝ᵥ (G.mulVec z) = 0 := by
    rw [Matrix.dotProduct_mulVec, hker, zero_dotProduct]
  linarith

/-- SVD-factored matrix `U * diag(σ) * Vᵀ`. -/
def svdMatrix {m n r : ℕ} (U : Matrix (Fin m) (Fin r) ℝ) (σ : Fin r → ℝ)
    (V : Matrix (Fin n) (Fin r) ℝ) : Matrix (Fin m) (Fin n) ℝ :=
  U * Matrix.diagonal σ * V.transpose

theorem mulVec_dot_eq_of_semiOrth {m r : ℕ} (U : Matrix (Fin m) (Fin r) ℝ)
    (hU : U.transpose * U = 1) (y : Fin r → ℝ) :
    (U.mulVec y) ⬝ᵥ (U.mulVec y) = y ⬝ᵥ y := by
  rw [Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose, Matrix.mulVec_mulVec, hU, Matrix.one_mulVec]

/-- 3rd-order Newton–Schulz scalar polar iteration `f(x) = (1/2) x (3 - x²)`. -/
noncomputable def nsStep (x : ℝ) : ℝ :=
  (1 / 2 : ℝ) * x * (3 - x ^ 2)

/-- Matrix Newton–Schulz polar iteration `X_{k+1} = (3/2) X_k - (1/2) X_k X_kᵀ X_k`. -/
noncomputable def nsMatStep {m n : ℕ} (X : Matrix (Fin m) (Fin n) ℝ) : Matrix (Fin m) (Fin n) ℝ :=
  ((3 / 2 : ℝ) • X) - ((1 / 2 : ℝ) • (X * X.transpose * X))

theorem nsStep_one_sub (x : ℝ) : 1 - nsStep x = (1 - x) ^ 2 * (1 + x / 2) := by
  unfold nsStep; ring

theorem nsStep_maps_Ioo_sqrt3_into_Ioc_one {x : ℝ} (hx0 : 0 < x) (hx3 : x < Real.sqrt 3) :
    0 < nsStep x ∧ nsStep x ≤ 1 := by
  have hxsq : x ^ 2 < 3 := by
    have h := pow_lt_pow_left₀ hx3 hx0.le two_ne_zero
    rwa [Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3)] at h
  exact ⟨by unfold nsStep; exact mul_pos (mul_pos (by norm_num) hx0) (by linarith),
    by linarith [nsStep_one_sub x, mul_nonneg (sq_nonneg (1 - x)) (show (0 : ℝ) ≤ 1 + x / 2 by linarith)]⟩

theorem nsStep_contraction_on_Ioc {x : ℝ} (hx0 : 0 < x) (hx1 : x ≤ 1) :
    x ≤ nsStep x ∧ nsStep x ≤ 1 ∧ 0 ≤ 1 - nsStep x ∧ 1 - nsStep x ≤ (3 / 2 : ℝ) * (1 - x) ^ 2 := by
  have hdef := nsStep_one_sub x
  have hinc : nsStep x - x = (1 / 2 : ℝ) * x * (1 - x ^ 2) := by unfold nsStep; ring
  have hnn : 0 ≤ (1 - x) ^ 2 * (1 + x / 2) := mul_nonneg (sq_nonneg _) (by linarith)
  exact ⟨by nlinarith, by linarith, by linarith, by nlinarith [sq_nonneg (1 - x)]⟩

theorem nsStep_iter_mem_Icc {x : ℝ} (hx0 : 0 < x) (hx1 : x ≤ 1) (k : ℕ) :
    x ≤ nsStep^[k] x ∧ nsStep^[k] x ≤ 1 := by
  induction k with
  | zero => exact ⟨le_rfl, hx1⟩
  | succ k ih =>
    rw [Function.iterate_succ_apply']
    have hstep := nsStep_contraction_on_Ioc (lt_of_lt_of_le hx0 ih.1) ih.2
    exact ⟨ih.1.trans hstep.1, hstep.2.1⟩

theorem nsMatStep_svd_eq {m n r : ℕ}
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ) (s : Fin r → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) :
    nsMatStep (svdMatrix U s V) = svdMatrix U (fun i => nsStep (s i)) V := by
  unfold nsMatStep svdMatrix
  have hcube : (U * Matrix.diagonal s * V.transpose) * (U * Matrix.diagonal s * V.transpose).transpose *
      (U * Matrix.diagonal s * V.transpose) = U * Matrix.diagonal (fun i => (s i) ^ 3) * V.transpose := by
    rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.diagonal_transpose]
    calc (U * Matrix.diagonal s * V.transpose) * (V * (Matrix.diagonal s * U.transpose)) * (U * Matrix.diagonal s * V.transpose)
        = U * Matrix.diagonal s * (V.transpose * V) * Matrix.diagonal s * (U.transpose * U) *
            Matrix.diagonal s * V.transpose := by simp only [Matrix.mul_assoc]
      _ = U * (Matrix.diagonal s * Matrix.diagonal s * Matrix.diagonal s) * V.transpose := by
          rw [hV, hU, Matrix.mul_one, Matrix.mul_one]; simp only [Matrix.mul_assoc]
      _ = U * Matrix.diagonal (fun i => (s i) ^ 3) * V.transpose := by
          rw [Matrix.diagonal_mul_diagonal, Matrix.diagonal_mul_diagonal]
          congr 3; exact funext fun _ => by ring
  have hsmul : ∀ (c : ℝ) (d : Fin r → ℝ),
      c • (U * Matrix.diagonal d * V.transpose) = U * Matrix.diagonal (fun i => c * d i) * V.transpose := fun c d => by
    rw [← Matrix.smul_mul, ← Matrix.mul_smul]; congr 2; ext i j; by_cases h : i = j <;> simp [h]
  rw [hcube, hsmul, hsmul, ← Matrix.sub_mul, ← Matrix.mul_sub]
  congr 2; ext i j
  by_cases h : i = j
  · subst h; simp only [Matrix.sub_apply, Matrix.diagonal_apply_eq, nsStep]; ring
  · simp [h]

theorem nsMatStep_iter_svd_eq {m n r : ℕ}
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ) (s : Fin r → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) (k : ℕ) :
    nsMatStep^[k] (svdMatrix U s V) = svdMatrix U (fun i => nsStep^[k] (s i)) V := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [Function.iterate_succ_apply', ih, nsMatStep_svd_eq U V _ hU hV]
    congr 1; exact funext fun i => (Function.iterate_succ_apply' _ _ _).symm

end SoftmaxGramFarkasAndNSPrimitives

section PolynomialFutureAndZaslavskyPrimitives

universe uPolySem uPolyState

/-- Ambient extensional polynomial mechanics over a field `k`. -/
structure PolynomialMechanics (k : Type uPolySem) [Field k] where
  Generator : Type uPolySem
  Observation : Type uPolySem
  State : Type uPolyState
  functionAlgebra : Subalgebra k (State → k)
  transition : Generator → State → State
  pullback_mem :
    ∀ (a : Generator) (f : functionAlgebra),
      (fun x => (f : State → k) (transition a x)) ∈ functionAlgebra
  observe : Observation → functionAlgebra

/-- One-color total all-live outcome doctrine of a polynomial mechanics. -/
def totalDoctrine {k : Type uPolySem} [Field k] (P : PolynomialMechanics.{uPolySem, uPolyState} k) :
    OutcomeDoctrine.{uPolySem} where
  Color := PUnit
  Generator := fun _ => P.Generator
  LiveTag := fun _ => PUnit
  target := fun _ _ => PUnit.unit
  LiveLabel := fun _ _ => PUnit
  NonliveTag := fun _ => PEmpty
  NonlivePayload := fun _ tag => PEmpty.elim tag
  hasExclusion := fun _ => false

/-- Scalar observations of a polynomial mechanics. -/
def scalarObservationDoctrine {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k) :
    ObservationDoctrine.{uPolySem, uPolySem} (totalDoctrine P) where
  Name := fun _ => P.Observation
  Value := fun _ => k

/-- Deterministic typed system induced by a polynomial mechanics and generator roster. -/
def typedSystem {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k)
    (G : GeneratorRoster (totalDoctrine P)) :
    DeterministicSystem (totalDoctrine P) G (scalarObservationDoctrine P) where
  State := fun _ => P.State
  observe := fun i x => (P.observe i : P.State → k) x
  evaluate := fun a x => .live PUnit.unit PUnit.unit (P.transition a.1 x)

/-- Execute a word of admitted generators from left to right. -/
def wordMap {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k)
    (G : GeneratorRoster (totalDoctrine P)) :
    List (G.Generator PUnit.unit) → P.State → P.State
  | [], x => x
  | a :: w, x => wordMap P G w (P.transition a.1 x)

/-- Pullback by one ambient generator as an algebra endomorphism of `P.functionAlgebra`. -/
def generatorPullback {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k) (a : P.Generator) :
    P.functionAlgebra →ₐ[k] P.functionAlgebra where
  toFun f := ⟨fun x => (f : P.State → k) (P.transition a x), P.pullback_mem a f⟩
  map_one' := rfl
  map_mul' _ _ := rfl
  map_zero' := rfl
  map_add' _ _ := rfl
  commutes' _ := rfl

@[simp] theorem generatorPullback_apply {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k) (a : P.Generator)
    (f : P.functionAlgebra) (x : P.State) :
    (generatorPullback P a f : P.State → k) x = (f : P.State → k) (P.transition a x) := rfl

/-- Contravariant pullback by an admitted-generator word. -/
def wordPullback {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k)
    (G : GeneratorRoster (totalDoctrine P)) :
    List (G.Generator PUnit.unit) → P.functionAlgebra →ₐ[k] P.functionAlgebra
  | [] => AlgHom.id k P.functionAlgebra
  | a :: w => (generatorPullback P a.1).comp (wordPullback P G w)

@[simp] theorem wordPullback_nil {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k)
    (G : GeneratorRoster (totalDoctrine P)) (f : P.functionAlgebra) :
    wordPullback P G [] f = f := rfl

@[simp] theorem wordPullback_cons {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k)
    (G : GeneratorRoster (totalDoctrine P))
    (a : G.Generator PUnit.unit) (w : List (G.Generator PUnit.unit)) (f : P.functionAlgebra) :
    wordPullback P G (a :: w) f = generatorPullback P a.1 (wordPullback P G w f) := rfl

@[simp] theorem wordPullback_apply {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k)
    (G : GeneratorRoster (totalDoctrine P))
    (w : List (G.Generator PUnit.unit)) (f : P.functionAlgebra) (x : P.State) :
    (wordPullback P G w f : P.State → k) x = (f : P.State → k) (wordMap P G w x) := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih => exact ih (P.transition a.1 x)

/-- Set of scalar word-pullback observations `{T_w^* o}`. -/
def futureGeneratorSet {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k)
    (G : GeneratorRoster (totalDoctrine P)) : Set P.functionAlgebra :=
  {f | ∃ (w : List (G.Generator PUnit.unit)) (o : P.Observation),
      wordPullback P G w (P.observe o) = f}

/-- Cyclic linear future module `F_G = span_k {T_w^* o}`. -/
def futureModule {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k)
    (G : GeneratorRoster (totalDoctrine P)) : Submodule k P.functionAlgebra :=
  Submodule.span k (futureGeneratorSet P G)

theorem wordPullback_mem_futureGeneratorSet {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k)
    (G : GeneratorRoster (totalDoctrine P))
    (w : List (G.Generator PUnit.unit)) (o : P.Observation) :
    wordPullback P G w (P.observe o) ∈ futureGeneratorSet P G :=
  ⟨w, o, rfl⟩

theorem futureGenerator_mem_futureModule {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k)
    (G : GeneratorRoster (totalDoctrine P))
    {f : P.functionAlgebra} (hf : f ∈ futureGeneratorSet P G) :
    f ∈ futureModule P G :=
  Submodule.subset_span hf

theorem futureModule_le {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k)
    (G : GeneratorRoster (totalDoctrine P))
    (M : Submodule k P.functionAlgebra)
    (hM : ∀ (w : List (G.Generator PUnit.unit)) (o : P.Observation),
      wordPullback P G w (P.observe o) ∈ M) :
    futureModule P G ≤ M := by
  apply Submodule.span_le.2
  rintro f ⟨w, o, rfl⟩
  exact hM w o

theorem futureModule_le_of_observe_mem_of_pullback_stable {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k)
    (G : GeneratorRoster (totalDoctrine P))
    (M : Submodule k P.functionAlgebra)
    (observe_mem : ∀ o : P.Observation, P.observe o ∈ M)
    (pullback_stable : ∀ (a : G.Generator PUnit.unit) {f : P.functionAlgebra},
      f ∈ M → generatorPullback P a.1 f ∈ M) :
    futureModule P G ≤ M := by
  apply futureModule_le P G M
  intro w o
  induction w with
  | nil => simpa only [wordPullback_nil] using observe_mem o
  | cons a w ih => simpa only [wordPullback_cons] using pullback_stable a ih

/-- Equality on every scalar word-pullback observation. -/
def WordFiber {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k)
    (G : GeneratorRoster (totalDoctrine P)) (x y : P.State) : Prop :=
  ∀ (w : List (G.Generator PUnit.unit)) (o : P.Observation),
    (P.observe o : P.State → k) (wordMap P G w x) =
      (P.observe o : P.State → k) (wordMap P G w y)

/-- Equality on every element of the linear future module. -/
def ModuleFiber {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k)
    (G : GeneratorRoster (totalDoctrine P)) (x y : P.State) : Prop :=
  ∀ f : futureModule P G, (f.1 : P.State → k) x = (f.1 : P.State → k) y

theorem futureEquivalent_iff_wordFiber {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k)
    (G : GeneratorRoster (totalDoctrine P)) (x y : P.State) :
    FutureEquivalent (typedSystem P G) PUnit.unit x y ↔ WordFiber P G x y := by
  constructor
  · intro hxy w
    induction w generalizing x y with
    | nil => intro o; exact hxy 0 o
    | cons a w ih =>
        intro o
        have hs := ((futureEquivalent_iff_step (X := typedSystem P G) PUnit.unit x y).1 hxy).2 a
        cases hs with
        | live _ _ related => exact ih (P.transition a.1 x) (P.transition a.1 y) related o
  · intro hxy
    have hsound : IsSoundFutureCongruence (typedSystem P G) (fun _ u v => WordFiber P G u v) :=
      { refl := fun _ _ _ _ => rfl
        symm := fun _ _ _ h w o => (h w o).symm
        trans := fun _ _ _ _ h1 h2 w o => (h1 w o).trans (h2 w o)
        stable := fun {c} a {u v} huv => by
          cases c
          exact @OutcomeDoctrine.Outcome.Rel.live (totalDoctrine P) (fun _ => P.State)
            (fun _ => P.State) PUnit.unit a.1 (fun _ x' y' => WordFiber P G x' y')
            PUnit.unit PUnit.unit (P.transition a.1 u) (P.transition a.1 v)
            (fun w o => huv (a :: w) o)
        observes := fun {c} {u v} huv o => by cases c; exact huv [] o }
    exact soundCongruence_le_futureEquivalent hsound PUnit.unit x y hxy

theorem futureEquivalent_iff_moduleFiber {k : Type uPolySem} [Field k]
    (P : PolynomialMechanics.{uPolySem, uPolyState} k)
    (G : GeneratorRoster (totalDoctrine P)) (x y : P.State) :
    FutureEquivalent (typedSystem P G) PUnit.unit x y ↔ ModuleFiber P G x y := by
  rw [futureEquivalent_iff_wordFiber]
  constructor
  · intro hword ⟨f, hf⟩
    change (f : P.State → k) x = (f : P.State → k) y
    induction hf using Submodule.span_induction with
    | mem f hf => rcases hf with ⟨w, o, rfl⟩; simpa only [wordPullback_apply] using hword w o
    | zero => rfl
    | add _ _ _ _ ihf ihg => exact congrArg₂ (· + ·) ihf ihg
    | smul r _ _ ih => exact congrArg (fun z => r * z) ih
  · intro hmodule w o
    have hf : wordPullback P G w (P.observe o) ∈ futureModule P G :=
      futureGenerator_mem_futureModule P G (wordPullback_mem_futureGeneratorSet P G w o)
    simpa only [wordPullback_apply] using hmodule ⟨wordPullback P G w (P.observe o), hf⟩

/-- Zaslavsky's maximum region count for `m` affine hyperplanes in dimension `d`:
`R(m, d) = ∑_{k=0}^d C(m, k)`. -/
def zaslavskySum (m d : ℕ) : ℕ :=
  ∑ k ∈ Finset.range (d + 1), Nat.choose m k

theorem zaslavskySum_zero_left (d : ℕ) : zaslavskySum 0 d = 1 := by
  unfold zaslavskySum; rw [Finset.sum_range_succ']; simp [Nat.choose_zero_succ]

theorem zaslavskySum_zero_right (m : ℕ) : zaslavskySum m 0 = 1 := by
  unfold zaslavskySum; simp

theorem zaslavskySum_succ_succ (m d : ℕ) :
    zaslavskySum (m + 1) (d + 1) = zaslavskySum m (d + 1) + zaslavskySum m d := by
  unfold zaslavskySum
  rw [Finset.sum_range_succ' _ (d + 1)]
  simp only [Nat.choose_zero_right]
  have hsplit : ∑ k ∈ Finset.range (d + 1), Nat.choose (m + 1) (k + 1) =
      ∑ k ∈ Finset.range (d + 1), (Nat.choose m k + Nat.choose m (k + 1)) :=
    Finset.sum_congr rfl fun k _ => Nat.choose_succ_succ m k
  have hright : (∑ k ∈ Finset.range (d + 1), Nat.choose m (k + 1)) + 1 =
      ∑ k ∈ Finset.range (d + 1 + 1), Nat.choose m k := by
    rw [Finset.sum_range_succ' _ (d + 1)]; simp only [Nat.choose_zero_right]
  rw [hsplit, Finset.sum_add_distrib]; omega

theorem zaslavskySum_mono_left {m₁ m₂ : ℕ} (hm : m₁ ≤ m₂) (d : ℕ) :
    zaslavskySum m₁ d ≤ zaslavskySum m₂ d :=
  Finset.sum_le_sum fun k _ => Nat.choose_le_choose k hm

/-- Strict open sign-pattern realization for `m` affine hyperplanes `(L_i, b_i)`. -/
def RealizesSign {V : Type*} [AddCommGroup V] [Module ℝ V] {m : ℕ}
    (L : Fin m → V →ₗ[ℝ] ℝ) (b : Fin m → ℝ) (σ : Fin m → Bool) (x : V) : Prop :=
  ∀ i : Fin m, if σ i then 0 < L i x + b i else L i x + b i < 0

private theorem realizesSign_convex_comb {V : Type*} [AddCommGroup V] [Module ℝ V] {m : ℕ}
    {L : Fin m → V →ₗ[ℝ] ℝ} {b : Fin m → ℝ} {σ : Fin m → Bool} {x y : V} {t : ℝ}
    (ht0 : 0 < t) (ht1 : t < 1)
    (hx : RealizesSign L b σ x) (hy : RealizesSign L b σ y) :
    RealizesSign L b σ ((1 - t) • x + t • y) := fun i => by
  have hlin : L i ((1 - t) • x + t • y) + b i =
      (1 - t) * (L i x + b i) + t * (L i y + b i) := by
    rw [map_add, map_smul, map_smul, smul_eq_mul, smul_eq_mul]; ring
  have hxi := hx i; have hyi := hy i
  cases hσ : σ i <;> simp only [hσ, Bool.false_eq_true, ↓reduceIte] at hxi hyi ⊢ <;>
    (rw [hlin]; nlinarith)

private theorem card_le_proj_add_split {m : ℕ} (S : Finset (Fin (m + 1) → Bool)) :
    let dropLast : (Fin (m + 1) → Bool) → (Fin m → Bool) := fun σ i => σ i.castSucc
    let S_proj := S.image dropLast
    let S_split := S_proj.filter (fun τ => Fin.snoc τ true ∈ S ∧ Fin.snoc τ false ∈ S)
    S.card ≤ S_proj.card + S_split.card := by
  intro dropLast S_proj S_split
  have hfib : S.card = ∑ τ ∈ S_proj, (S.filter (fun σ => dropLast σ = τ)).card := by
    simpa [S_proj] using Finset.card_eq_sum_card_fiberwise (f := dropLast) (s := S) (t := S_proj)
      (fun σ hσ => Finset.mem_image_of_mem dropLast hσ)
  have hper : ∀ τ ∈ S_proj,
      (S.filter (fun σ => dropLast σ = τ)).card ≤ 1 + if τ ∈ S_split then 1 else 0 := by
    intro τ hτ
    have hsub_pair : S.filter (fun σ => dropLast σ = τ) ⊆
        ({Fin.snoc τ true, Fin.snoc τ false} : Finset (Fin (m + 1) → Bool)) := by
      intro σ hσ
      have hsnoc : σ = Fin.snoc τ (σ (Fin.last m)) := by
        funext i; refine Fin.lastCases (by simp) (fun j => ?_) i
        rw [Fin.snoc_castSucc]; exact congrFun (Finset.mem_filter.mp hσ).2 j
      cases hlast : σ (Fin.last m) <;> (rw [hlast] at hsnoc; simp [hsnoc])
    by_cases hmem : τ ∈ S_split
    · rw [if_pos hmem]; exact (Finset.card_le_card hsub_pair).trans Finset.card_le_two
    · rw [if_neg hmem, add_zero]
      have hnotboth : ¬ (Fin.snoc τ true ∈ S ∧ Fin.snoc τ false ∈ S) :=
        fun hb => hmem (Finset.mem_filter.mpr ⟨hτ, hb⟩)
      refine Finset.card_le_one.mpr fun σ₁ hσ₁ σ₂ hσ₂ => ?_
      have h1 := Finset.mem_insert.mp (hsub_pair hσ₁)
      have h2 := Finset.mem_insert.mp (hsub_pair hσ₂)
      rcases h1 with rfl | h1' <;> rcases h2 with rfl | h2'
      · rfl
      · rw [Finset.mem_singleton] at h2'; subst h2'
        exact (hnotboth ⟨(Finset.mem_filter.mp hσ₁).1, (Finset.mem_filter.mp hσ₂).1⟩).elim
      · rw [Finset.mem_singleton] at h1'; subst h1'
        exact (hnotboth ⟨(Finset.mem_filter.mp hσ₂).1, (Finset.mem_filter.mp hσ₁).1⟩).elim
      · rw [Finset.mem_singleton] at h1' h2'; rw [h1', h2']
  calc S.card = ∑ τ ∈ S_proj, (S.filter (fun σ => dropLast σ = τ)).card := hfib
    _ ≤ ∑ τ ∈ S_proj, (1 + if τ ∈ S_split then 1 else 0) := Finset.sum_le_sum hper
    _ = S_proj.card + S_split.card := by
        rw [Finset.sum_add_distrib, Finset.sum_const, smul_eq_mul, mul_one,
          ← Finset.sum_filter (p := fun τ => τ ∈ S_split), Finset.sum_const, smul_eq_mul, mul_one,
          Finset.filter_mem_eq_inter, Finset.inter_eq_right.mpr (Finset.filter_subset _ _)]

private theorem exists_witness_on_last_hyperplane {V : Type*} [AddCommGroup V] [Module ℝ V] {m : ℕ}
    {L : Fin (m + 1) → V →ₗ[ℝ] ℝ} {b : Fin (m + 1) → ℝ} {τ : Fin m → Bool} {xp xm : V}
    (hxp : RealizesSign L b (Fin.snoc τ true) xp)
    (hxm : RealizesSign L b (Fin.snoc τ false) xm) :
    ∃ x : V, L (Fin.last m) x + b (Fin.last m) = 0 ∧
      RealizesSign (fun i => L i.castSucc) (fun i => b i.castSucc) τ x := by
  have hvp : 0 < L (Fin.last m) xp + b (Fin.last m) := by simpa using hxp (Fin.last m)
  have hvm : L (Fin.last m) xm + b (Fin.last m) < 0 := by simpa using hxm (Fin.last m)
  set vp := L (Fin.last m) xp + b (Fin.last m)
  set vm := L (Fin.last m) xm + b (Fin.last m)
  set t := (-vm) / (vp - vm)
  have hden : 0 < vp - vm := by linarith
  refine ⟨(1 - t) • xm + t • xp, ?_, ?_⟩
  · have hlin : L (Fin.last m) ((1 - t) • xm + t • xp) + b (Fin.last m) =
        (1 - t) * vm + t * vp := by
      rw [map_add, map_smul, map_smul, smul_eq_mul, smul_eq_mul]; dsimp only [vp, vm]; ring
    rw [hlin]; dsimp only [t]; field_simp [hden.ne']; ring
  · exact realizesSign_convex_comb (div_pos (by linarith) hden)
      ((div_lt_one hden).mpr (by linarith))
      (fun i => by simpa using hxm i.castSucc) (fun i => by simpa using hxp i.castSucc)

/-- Exact Zaslavsky hyperplane-arrangement region bound in any finite-dimensional real vector space. -/
theorem zaslavsky_region_bound (m d : ℕ)
    {V : Type*} [AddCommGroup V] [Module ℝ V] [FiniteDimensional ℝ V]
    (hdim : Module.finrank ℝ V ≤ d)
    (L : Fin m → V →ₗ[ℝ] ℝ) (b : Fin m → ℝ)
    (S : Finset (Fin m → Bool))
    (hS : ∀ σ ∈ S, ∃ x : V, RealizesSign L b σ x) :
    S.card ≤ zaslavskySum m d := by
  induction m generalizing d V with
  | zero =>
    rw [zaslavskySum_zero_left]
    exact Finset.card_le_one.mpr fun _ _ _ _ => funext fun i => Fin.elim0 i
  | succ m ih =>
    cases d with
    | zero =>
      rw [zaslavskySum_zero_right]
      have hsub : Subsingleton V := Module.finrank_zero_iff.mp (Nat.le_zero.mp hdim)
      refine Finset.card_le_one.mpr fun σ₁ hσ₁ σ₂ hσ₂ => ?_
      obtain ⟨x₁, hx₁⟩ := hS σ₁ hσ₁; obtain ⟨x₂, hx₂⟩ := hS σ₂ hσ₂
      have hx : x₁ = x₂ := Subsingleton.elim x₁ x₂; subst hx
      funext i; have h1 := hx₁ i; have h2 := hx₂ i
      cases h1' : σ₁ i <;> cases h2' : σ₂ i <;>
        simp only [h1', h2', Bool.false_eq_true, ↓reduceIte] at h1 h2 ⊢ <;> linarith
    | succ d =>
      let dropLast : (Fin (m + 1) → Bool) → (Fin m → Bool) := fun σ i => σ i.castSucc
      let S_proj : Finset (Fin m → Bool) := S.image dropLast
      let S_split : Finset (Fin m → Bool) :=
        S_proj.filter (fun τ => Fin.snoc τ true ∈ S ∧ Fin.snoc τ false ∈ S)
      have hcard_split : S.card ≤ S_proj.card + S_split.card := card_le_proj_add_split S
      let L_init : Fin m → V →ₗ[ℝ] ℝ := fun i => L i.castSucc
      let b_init : Fin m → ℝ := fun i => b i.castSucc
      have hproj_bound : S_proj.card ≤ zaslavskySum m (d + 1) :=
        ih (d + 1) hdim L_init b_init S_proj fun τ hτ => by
          obtain ⟨σ, hσS, rfl⟩ := Finset.mem_image.mp hτ
          obtain ⟨x, hx⟩ := hS σ hσS
          exact ⟨x, fun i => hx i.castSucc⟩
      have hsplit_bound : S_split.card ≤ zaslavskySum m d := by
        by_cases hne : S_split.Nonempty
        · let L_last := L (Fin.last m); let b_last := b (Fin.last m)
          have hon_plane : ∀ τ ∈ S_split,
              ∃ x : V, L_last x + b_last = 0 ∧ RealizesSign L_init b_init τ x := fun τ hτ => by
            have hb := (Finset.mem_filter.mp hτ).2
            obtain ⟨xp, hxp⟩ := hS _ hb.1; obtain ⟨xm, hxm⟩ := hS _ hb.2
            exact exists_witness_on_last_hyperplane hxp hxm
          obtain ⟨τ₀, hτ₀⟩ := hne
          obtain ⟨p₀, hp₀_zero, _⟩ := hon_plane τ₀ hτ₀
          have hboth₀ := (Finset.mem_filter.mp hτ₀).2
          obtain ⟨xp₀, hxp₀⟩ := hS _ hboth₀.1; obtain ⟨xm₀, hxm₀⟩ := hS _ hboth₀.2
          have hvp₀ : 0 < L_last xp₀ + b_last := by simpa [L_last, b_last] using hxp₀ (Fin.last m)
          have hvm₀ : L_last xm₀ + b_last < 0 := by simpa [L_last, b_last] using hxm₀ (Fin.last m)
          have hne_val : L_last (xp₀ - xm₀) ≠ 0 := by rw [map_sub]; linarith
          have hrange_top : LinearMap.range L_last = ⊤ := Submodule.eq_top_iff'.mpr fun r =>
            ⟨(r / L_last (xp₀ - xm₀)) • (xp₀ - xm₀), by
              rw [map_smul, smul_eq_mul, div_mul_cancel₀ _ hne_val]⟩
          have hker_dim : Module.finrank ℝ (LinearMap.ker L_last) ≤ d := by
            have hrk := LinearMap.finrank_range_add_finrank_ker L_last
            rw [hrange_top, finrank_top, Module.finrank_self] at hrk; omega
          let W := LinearMap.ker L_last
          refine ih d hker_dim (fun i => (L_init i).comp W.subtype)
            (fun i => L_init i p₀ + b_init i) S_split fun τ hτ => ?_
          obtain ⟨x, hx_zero, hx_sign⟩ := hon_plane τ hτ
          have hker_mem : x - p₀ ∈ W := by rw [LinearMap.mem_ker, map_sub]; linarith
          refine ⟨⟨x - p₀, hker_mem⟩, fun i => ?_⟩
          have hval : (L_init i).comp W.subtype ⟨x - p₀, hker_mem⟩ + (L_init i p₀ + b_init i) =
              L_init i x + b_init i := by
            simp only [LinearMap.comp_apply, Submodule.coe_subtype, map_sub]; ring
          rw [hval]; exact hx_sign i
        · rw [Finset.not_nonempty_iff_eq_empty.mp hne, Finset.card_empty]; exact Nat.zero_le _
      rw [zaslavskySum_succ_succ]; omega

/-- Decision cell `C_y = {x : X | D x = y}` of a classifier `D : X → L`. -/
def DecisionCell {X L : Type*} (D : X → L) (y : L) : Set X :=
  {x : X | D x = y}

/-- Intra-cell path-connectedness predicate: `x₁` and `x₂` are joined by a continuous path inside
`DecisionCell D y`. -/
def CellJoined {X L : Type*} [TopologicalSpace X] (D : X → L) (y : L) (x₁ x₂ : X) : Prop :=
  JoinedIn (DecisionCell D y) x₁ x₂

theorem cellJoined_symm {X L : Type*} [TopologicalSpace X] {D : X → L} {y : L} {x₁ x₂ : X}
    (h : CellJoined D y x₁ x₂) : CellJoined D y x₂ x₁ :=
  h.symm

theorem cellJoined_trans {X L : Type*} [TopologicalSpace X] {D : X → L} {y : L} {x₁ x₂ x₃ : X}
    (h₁ : CellJoined D y x₁ x₂) (h₂ : CellJoined D y x₂ x₃) : CellJoined D y x₁ x₃ :=
  h₁.trans h₂

/-- General 1-hidden-layer ReLU MLP with arbitrary linear skip `⟨u, x⟩` on `E`. -/
noncomputable def relu1Layer {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {m : ℕ} (c : ℝ) (u : E) (a b : Fin m → ℝ) (w : Fin m → E) (x : E) : ℝ :=
  c + inner ℝ u x + ∑ i : Fin m, a i * max (inner ℝ (w i) x + b i) 0

theorem relu1Layer_continuous {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {m : ℕ} (c : ℝ) (u : E) (a b : Fin m → ℝ) (w : Fin m → E) :
    Continuous (relu1Layer c u a b w) :=
  (continuous_const.add (continuous_const.inner continuous_id)).add
    (continuous_finsetSum _ fun _ _ =>
      continuous_const.mul
        (((continuous_const.inner continuous_id).add continuous_const).max continuous_const))

/-- Closed hyperplane sign cell `C_σ`. -/
def ClosedSignCell {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) (σ : Fin m → Bool) : Set E :=
  {x : E | ∀ i : Fin m, if σ i then 0 ≤ inner ℝ (w i) x + b i else inner ℝ (w i) x + b i ≤ 0}

theorem relu1Layer_eq_affine_on_signCell {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {m : ℕ} (c : ℝ) (u : E) (a b : Fin m → ℝ) (w : Fin m → E) (σ : Fin m → Bool) :
    ∃ (cσ : ℝ) (uσ : E), ∀ x ∈ ClosedSignCell w b σ,
      relu1Layer c u a b w x = cσ + inner ℝ uσ x := by
  refine ⟨c + ∑ i : Fin m, if σ i then a i * b i else 0,
    u + ∑ i : Fin m, if σ i then a i • w i else 0, fun x hx => ?_⟩
  unfold relu1Layer
  rw [inner_add_left, sum_inner]
  have hterm : ∀ i : Fin m,
      a i * max (inner ℝ (w i) x + b i) 0 =
        (if σ i then a i * b i else 0) + inner ℝ (if σ i then a i • w i else 0) x := fun i => by
    have hi := hx i
    cases hσ : σ i
    · simp only [hσ, Bool.false_eq_true, ↓reduceIte, inner_zero_left, add_zero] at hi ⊢
      rw [max_eq_right hi, mul_zero]
    · simp only [hσ, ↓reduceIte] at hi ⊢
      rw [max_eq_left hi, real_inner_smul_left]; ring
  simp_rw [hterm, Finset.sum_add_distrib]; ring

theorem relu1Layer_pos_on_signCell_convex {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {m : ℕ} (c : ℝ) (u : E) (a b : Fin m → ℝ) (w : Fin m → E) (σ : Fin m → Bool) :
    Convex ℝ {x : E | x ∈ ClosedSignCell w b σ ∧ 0 < relu1Layer c u a b w x} := by
  obtain ⟨cσ, uσ, haff⟩ := relu1Layer_eq_affine_on_signCell c u a b w σ
  intro x hx y hy t₁ t₂ ht₁ ht₂ hsum
  have hcell : t₁ • x + t₂ • y ∈ ClosedSignCell w b σ := fun i => by
    have hxi := hx.1 i; have hyi := hy.1 i
    have hlin : inner ℝ (w i) (t₁ • x + t₂ • y) + b i =
        t₁ * (inner ℝ (w i) x + b i) + t₂ * (inner ℝ (w i) y + b i) := by
      rw [inner_add_right, real_inner_smul_right, real_inner_smul_right]
      linear_combination -b i * hsum
    cases hσ : σ i <;> simp only [hσ, Bool.false_eq_true, ↓reduceIte] at hxi hyi ⊢ <;>
      rw [hlin] <;> nlinarith
  refine ⟨hcell, ?_⟩
  rw [haff _ hcell, inner_add_right, real_inner_smul_right, real_inner_smul_right]
  have hpx : 0 < cσ + inner ℝ uσ x := haff x hx.1 ▸ hx.2
  have hpy : 0 < cσ + inner ℝ uσ y := haff y hy.1 ▸ hy.2
  have hrew : cσ + (t₁ * inner ℝ uσ x + t₂ * inner ℝ uσ y) =
      t₁ * (cσ + inner ℝ uσ x) + t₂ * (cσ + inner ℝ uσ y) := by linear_combination -cσ * hsum
  rw [hrew]
  rcases eq_or_lt_of_le ht₁ with rfl | ht₁p
  · have : t₂ = 1 := by linarith
    rw [zero_mul, zero_add, this, one_mul]; exact hpy
  · linarith [mul_pos ht₁p hpx, mul_nonneg ht₂ hpy.le]

theorem exists_vec_not_ortho_all {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {ι : Type*} [DecidableEq ι] (s : Finset ι) (w : ι → E)
    (hw : ∀ i ∈ s, w i ≠ 0) :
    ∃ v : E, ∀ i ∈ s, inner ℝ (w i) v ≠ 0 := by
  induction s using Finset.induction_on with
  | empty => exact ⟨0, by simp⟩
  | @insert j s hjs ih =>
    obtain ⟨v₀, hv₀⟩ := ih fun i hi => hw i (Finset.mem_insert_of_mem hi)
    by_cases hj0 : inner ℝ (w j) v₀ ≠ 0
    · exact ⟨v₀, fun i hi => (Finset.mem_insert.mp hi).elim (fun h => h ▸ hj0) (hv₀ i)⟩
    · push Not at hj0
      have hwj_pos : 0 < inner ℝ (w j) (w j) := by
        rw [real_inner_self_eq_norm_sq]
        exact sq_pos_of_pos (norm_pos_iff.mpr (hw j (Finset.mem_insert_self j s)))
      let M : ℝ := 1 + ∑ i ∈ s, |inner ℝ (w i) (w j)| / |inner ℝ (w i) v₀|
      have hM_pos : 0 < M := by
        have := Finset.sum_nonneg (s := s) fun i _ =>
          div_nonneg (abs_nonneg (inner ℝ (w i) (w j))) (abs_nonneg (inner ℝ (w i) v₀))
        dsimp only [M]; linarith
      refine ⟨v₀ + M⁻¹ • w j, fun i hi => ?_⟩
      rcases Finset.mem_insert.mp hi with rfl | his
      · rw [inner_add_right, hj0, zero_add, real_inner_smul_right]
        exact (mul_pos (inv_pos.mpr hM_pos) hwj_pos).ne'
      · rw [inner_add_right, real_inner_smul_right]
        have hvi_pos : 0 < |inner ℝ (w i) v₀| := abs_pos.mpr (hv₀ i his)
        have hle := Finset.single_le_sum (f := fun k => |inner ℝ (w k) (w j)| / |inner ℝ (w k) v₀|)
          (fun k _ => div_nonneg (abs_nonneg _) (abs_nonneg _)) his
        have hmul_lt : M⁻¹ * |inner ℝ (w i) (w j)| < |inner ℝ (w i) v₀| := by
          rw [inv_mul_lt_iff₀ hM_pos]
          have : |inner ℝ (w i) (w j)| / |inner ℝ (w i) v₀| < M := by dsimp only [M]; linarith
          linarith [(div_lt_iff₀ hvi_pos).mp this]
        intro hzero
        have habs : |inner ℝ (w i) v₀| = M⁻¹ * |inner ℝ (w i) (w j)| := by
          rw [show inner ℝ (w i) v₀ = -(M⁻¹ * inner ℝ (w i) (w j)) by linarith,
            abs_neg, abs_mul, abs_of_pos (inv_pos.mpr hM_pos)]
        linarith

theorem exists_ball_point_avoiding_hyperplanes {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] {ι : Type*} [DecidableEq ι] (s : Finset ι)
    (w : ι → E) (b : ι → ℝ) (hw : ∀ i ∈ s, w i ≠ 0) (x₀ : E) {r : ℝ} (hr : 0 < r) :
    ∃ y ∈ Metric.ball x₀ r, ∀ i ∈ s, inner ℝ (w i) y + b i ≠ 0 := by
  by_cases hs : s.Nonempty
  · obtain ⟨v, hv⟩ := exists_vec_not_ortho_all s w hw
    obtain ⟨i₀, hi₀⟩ := hs
    have hvn_pos : 0 < ‖v‖ := norm_pos_iff.mpr fun h0 => hv i₀ hi₀ (by rw [h0, inner_zero_right])
    let s₁ : Finset ι := s.filter (fun i => inner ℝ (w i) x₀ + b i ≠ 0)
    let M : ℝ := 1 + (‖v‖ / r) + ∑ i ∈ s₁, |inner ℝ (w i) v| / |inner ℝ (w i) x₀ + b i|
    have hsum_nn : 0 ≤ ∑ i ∈ s₁, |inner ℝ (w i) v| / |inner ℝ (w i) x₀ + b i| :=
      Finset.sum_nonneg fun _ _ => div_nonneg (abs_nonneg _) (abs_nonneg _)
    have hvr_pos : 0 < ‖v‖ / r := div_pos hvn_pos hr
    have hM_pos : 0 < M := by dsimp only [M]; linarith
    refine ⟨x₀ + M⁻¹ • v, ?_, ?_⟩
    · rw [Metric.mem_ball, dist_eq_norm, add_sub_cancel_left, norm_smul, Real.norm_eq_abs,
        abs_of_pos (inv_pos.mpr hM_pos), inv_mul_lt_iff₀ hM_pos]
      linarith [(div_lt_iff₀ hr).mp (show ‖v‖ / r < M by dsimp only [M]; linarith)]
    · intro i hi
      rw [inner_add_right, real_inner_smul_right]
      by_cases h0 : inner ℝ (w i) x₀ + b i = 0
      · rw [show inner ℝ (w i) x₀ + M⁻¹ * inner ℝ (w i) v + b i = M⁻¹ * inner ℝ (w i) v by linarith]
        exact mul_ne_zero (inv_pos.mpr hM_pos).ne' (hv i hi)
      · have hi1 : i ∈ s₁ := Finset.mem_filter.mpr ⟨hi, h0⟩
        have hle := Finset.single_le_sum (f := fun k => |inner ℝ (w k) v| / |inner ℝ (w k) x₀ + b k|)
          (fun _ _ => div_nonneg (abs_nonneg _) (abs_nonneg _)) hi1
        have hmul_lt : M⁻¹ * |inner ℝ (w i) v| < |inner ℝ (w i) x₀ + b i| := by
          rw [inv_mul_lt_iff₀ hM_pos]
          linarith [(div_lt_iff₀ (abs_pos.mpr h0)).mp (show |inner ℝ (w i) v| / |inner ℝ (w i) x₀ + b i| < M by dsimp only [M]; linarith)]
        intro hzero
        have habs : |inner ℝ (w i) x₀ + b i| = M⁻¹ * |inner ℝ (w i) v| := by
          rw [show inner ℝ (w i) x₀ + b i = -(M⁻¹ * inner ℝ (w i) v) by linarith,
            abs_neg, abs_mul, abs_of_pos (inv_pos.mpr hM_pos)]
        linarith
  · rw [Finset.not_nonempty_iff_eq_empty] at hs; subst hs
    exact ⟨x₀, Metric.mem_ball_self hr, by simp⟩

end PolynomialFutureAndZaslavskyPrimitives

/-! ============================================================================
    PART I: COMPLEX-ROTATION SSM STABILITY, ROPE-AS-UNITARY-SSM,
            MEMORY–FRAGILITY TRADEOFF, LRU NORMALIZATION & DIAGONAL OBSERVABILITY
    ============================================================================ -/

section DampedRotationSSM

/-- 2×2 complex-rotation SSM transition block `A(r, θ) = r • rot2 θ`. -/
noncomputable def dampedRot2 (r θ : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  r • rot2 θ

/-- Euclidean `ℓ₂` norm of a vector `v : Fin 2 → ℝ`: `√(v ⬝ᵥ v)`. -/
noncomputable def l2Norm2 (v : Fin 2 → ℝ) : ℝ :=
  Real.sqrt (v ⬝ᵥ v)

theorem dotProduct_nonneg_fin2 (v : Fin 2 → ℝ) : 0 ≤ v ⬝ᵥ v := by
  simp only [dotProduct, Fin.sum_univ_two]
  exact add_nonneg (mul_self_nonneg _) (mul_self_nonneg _)

theorem dotProduct_eq_zero_iff_fin2 (v : Fin 2 → ℝ) : v ⬝ᵥ v = 0 ↔ v = 0 := by
  constructor
  · intro h
    simp only [dotProduct, Fin.sum_univ_two] at h
    have h0 : v 0 = 0 := by nlinarith [mul_self_nonneg (v 0), mul_self_nonneg (v 1)]
    have h1 : v 1 = 0 := by nlinarith [mul_self_nonneg (v 0), mul_self_nonneg (v 1)]
    ext i
    fin_cases i
    · exact h0
    · exact h1
  · rintro rfl
    simp

theorem l2Norm2_nonneg (v : Fin 2 → ℝ) : 0 ≤ l2Norm2 v :=
  Real.sqrt_nonneg _

theorem l2Norm2_pos_iff (v : Fin 2 → ℝ) : 0 < l2Norm2 v ↔ v ≠ 0 := by
  unfold l2Norm2
  rw [Real.sqrt_pos]
  constructor
  · intro h hv
    rw [hv, dotProduct_zero] at h
    exact lt_irrefl 0 h
  · intro hv
    exact lt_of_le_of_ne (dotProduct_nonneg_fin2 v)
      (fun h => hv ((dotProduct_eq_zero_iff_fin2 v).mp h.symm))

/-- **RoPE = Lossless Unitary SSM:** at `r = 1`, `dampedRot2 1 θ` coincides identically with `rot2 θ`. -/
theorem dampedRot2_one_eq_rot2 (θ : ℝ) : dampedRot2 1 θ = rot2 θ := by
  unfold dampedRot2
  rw [one_smul]

/-- **Exact Power Law for 2×2 Damped-Rotation SSMs:** `(r • rot2 θ)^t = r^t • rot2 (t * θ)`. -/
theorem dampedRot2_pow (r θ : ℝ) (t : ℕ) :
    (dampedRot2 r θ) ^ t = r ^ t • rot2 ((t : ℝ) * θ) := by
  induction t with
  | zero =>
    simp [rot2_zero]
  | succ k ih =>
    rw [pow_succ, ih]
    unfold dampedRot2
    rw [Matrix.smul_mul, Matrix.mul_smul, smul_smul, ← rot2_add, pow_succ]
    congr 1
    congr 1
    push_cast
    ring

/-- Every planar RoPE rotation `rot2 θ` preserves squared Euclidean norm identically. -/
theorem rot2_mulVec_normSq (θ : ℝ) (v : Fin 2 → ℝ) :
    (rot2 θ *ᵥ v) ⬝ᵥ (rot2 θ *ᵥ v) = v ⬝ᵥ v := by
  rw [Matrix.dotProduct_mulVec, Matrix.vecMul_mulVec, transpose_mul_rot2, Matrix.vecMul_one]

/-- Exact squared-norm evolution under `t` steps of `dampedRot2 r θ`:
`‖A(r, θ)^t v‖₂² = (r²)^t ‖v‖₂²`. -/
theorem dampedRot2_pow_normSq (r θ : ℝ) (t : ℕ) (v : Fin 2 → ℝ) :
    ((dampedRot2 r θ) ^ t *ᵥ v) ⬝ᵥ ((dampedRot2 r θ) ^ t *ᵥ v) =
      (r ^ 2) ^ t * (v ⬝ᵥ v) := by
  rw [dampedRot2_pow, Matrix.smul_mulVec, dotProduct_smul, smul_dotProduct,
    smul_eq_mul, smul_eq_mul, rot2_mulVec_normSq]
  rw [← mul_assoc, ← sq, ← pow_mul, mul_comm t 2, pow_mul]

/-- Exact Euclidean norm evolution: `‖A(r, θ)^t v‖₂ = |r|^t ‖v‖₂`. -/
theorem dampedRot2_pow_l2Norm2 (r θ : ℝ) (t : ℕ) (v : Fin 2 → ℝ) :
    l2Norm2 ((dampedRot2 r θ) ^ t *ᵥ v) = |r| ^ t * l2Norm2 v := by
  unfold l2Norm2
  rw [dampedRot2_pow_normSq, Real.sqrt_mul (by positivity)]
  congr 1
  have hpow : (r ^ 2) ^ t = (|r| ^ t) ^ 2 := by
    rw [← sq_abs r, ← pow_mul, ← pow_mul, mul_comm]
  rw [hpow, Real.sqrt_sq (by positivity)]

/-- **Regime 1a (Strictly Stable `0 ≤ r < 1` — Exact `ℓ²` Impulse Energy):**
`∑_{t=0}^∞ ‖A(r, θ)^t v‖₂² = ‖v‖₂² / (1 - r²)`. -/
theorem dampedRot2_l2_energy_hasSum {r θ : ℝ} (hr0 : 0 ≤ r) (hr1 : r < 1) (v : Fin 2 → ℝ) :
    HasSum
      (fun t : ℕ => ((dampedRot2 r θ) ^ t *ᵥ v) ⬝ᵥ ((dampedRot2 r θ) ^ t *ᵥ v))
      ((v ⬝ᵥ v) / (1 - r ^ 2)) := by
  have hr2_lt : r ^ 2 < 1 := by nlinarith
  have hgeom := (hasSum_geometric_of_lt_one (sq_nonneg r) hr2_lt).mul_right (v ⬝ᵥ v)
  have hgoal : (1 - r ^ 2)⁻¹ * (v ⬝ᵥ v) = (v ⬝ᵥ v) / (1 - r ^ 2) := by
    rw [div_eq_mul_inv, mul_comm]
  rw [hgoal] at hgeom
  simpa only [dampedRot2_pow_normSq] using hgeom

theorem dampedRot2_l2_energy_tsum {r θ : ℝ} (hr0 : 0 ≤ r) (hr1 : r < 1) (v : Fin 2 → ℝ) :
    (∑' t : ℕ, ((dampedRot2 r θ) ^ t *ᵥ v) ⬝ᵥ ((dampedRot2 r θ) ^ t *ᵥ v)) =
      (v ⬝ᵥ v) / (1 - r ^ 2) :=
  (dampedRot2_l2_energy_hasSum hr0 hr1 v).tsum_eq

/-- **Regime 1b (Strictly Stable `0 ≤ r < 1` — Exact `ℓ¹` Impulse Sensitivity Sum):**
`∑_{t=0}^∞ ‖A(r, θ)^t v‖₂ = ‖v‖₂ / (1 - r)`. -/
theorem dampedRot2_l1_norm_hasSum {r θ : ℝ} (hr0 : 0 ≤ r) (hr1 : r < 1) (v : Fin 2 → ℝ) :
    HasSum (fun t : ℕ => l2Norm2 ((dampedRot2 r θ) ^ t *ᵥ v)) (l2Norm2 v / (1 - r)) := by
  have hgeom := (hasSum_geometric_of_lt_one hr0 hr1).mul_right (l2Norm2 v)
  have hgoal : (1 - r)⁻¹ * l2Norm2 v = l2Norm2 v / (1 - r) := by
    rw [div_eq_mul_inv, mul_comm]
  rw [hgoal] at hgeom
  simpa only [dampedRot2_pow_l2Norm2, abs_of_nonneg hr0] using hgeom

theorem dampedRot2_l1_norm_tsum {r θ : ℝ} (hr0 : 0 ≤ r) (hr1 : r < 1) (v : Fin 2 → ℝ) :
    (∑' t : ℕ, l2Norm2 ((dampedRot2 r θ) ^ t *ᵥ v)) = l2Norm2 v / (1 - r) :=
  (dampedRot2_l1_norm_hasSum hr0 hr1 v).tsum_eq

/-- **Regime 1c (Exponential Decay):** for `0 ≤ r < 1`, `‖A(r, θ)^t v‖₂ → 0` as `t → ∞`. -/
theorem dampedRot2_stable_tendsto_zero {r θ : ℝ} (hr0 : 0 ≤ r) (hr1 : r < 1) (v : Fin 2 → ℝ) :
    Filter.Tendsto (fun t : ℕ => l2Norm2 ((dampedRot2 r θ) ^ t *ᵥ v)) Filter.atTop (nhds 0) := by
  have h := (tendsto_pow_atTop_nhds_zero_of_lt_one hr0 hr1).mul_const (l2Norm2 v)
  simpa only [dampedRot2_pow_l2Norm2, abs_of_nonneg hr0, zero_mul] using h

/-- **Regime 2 (Lossless Unitary RoPE Regime `r = 1`):**
exact norm preservation `‖rot2(θ)^t v‖₂ = ‖v‖₂` at every horizon `t : ℕ`. -/
theorem dampedRot2_unitary_isometry (θ : ℝ) (t : ℕ) (v : Fin 2 → ℝ) :
    l2Norm2 ((dampedRot2 1 θ) ^ t *ᵥ v) = l2Norm2 v := by
  rw [dampedRot2_pow_l2Norm2, abs_one, one_pow, one_mul]

/-- **Regime 3 (Unstable Blow-Up Regime `1 < r`):**
for every nonzero initial state `v ≠ 0`, `‖A(r, θ)^t v‖₂ → +∞` as `t → ∞`. -/
theorem dampedRot2_unstable_tendsto_atTop {r θ : ℝ} (hr1 : 1 < r) {v : Fin 2 → ℝ} (hv : v ≠ 0) :
    Filter.Tendsto (fun t : ℕ => l2Norm2 ((dampedRot2 r θ) ^ t *ᵥ v)) Filter.atTop Filter.atTop := by
  have hpos : 0 < l2Norm2 v := (l2Norm2_pos_iff v).mpr hv
  have h := (tendsto_pow_atTop_atTop_of_one_lt hr1).atTop_mul_const hpos
  have hr0 : 0 ≤ r := by linarith
  simpa only [dampedRot2_pow_l2Norm2, abs_of_nonneg hr0] using h

/-- **Complete 3-Regime Complex-Rotation SSM Stability Trichotomy (`r ≥ 0`):** -/
theorem dampedRot2_stability_trichotomy {r θ : ℝ} (hr0 : 0 ≤ r) (v : Fin 2 → ℝ) :
    (r < 1 ∧ HasSum (fun t : ℕ => ((dampedRot2 r θ) ^ t *ᵥ v) ⬝ᵥ ((dampedRot2 r θ) ^ t *ᵥ v))
        ((v ⬝ᵥ v) / (1 - r ^ 2)) ∧
      HasSum (fun t : ℕ => l2Norm2 ((dampedRot2 r θ) ^ t *ᵥ v)) (l2Norm2 v / (1 - r))) ∨
    (r = 1 ∧ ∀ t : ℕ, l2Norm2 ((dampedRot2 r θ) ^ t *ᵥ v) = l2Norm2 v) ∨
    (1 < r ∧ (v ≠ 0 → Filter.Tendsto (fun t : ℕ => l2Norm2 ((dampedRot2 r θ) ^ t *ᵥ v))
        Filter.atTop Filter.atTop)) := by
  rcases lt_trichotomy r 1 with hlt | rfl | hgt
  · exact Or.inl ⟨hlt, dampedRot2_l2_energy_hasSum hr0 hlt v, dampedRot2_l1_norm_hasSum hr0 hlt v⟩
  · exact Or.inr (Or.inl ⟨rfl, fun t => dampedRot2_unitary_isometry θ t v⟩)
  · exact Or.inr (Or.inr ⟨hgt, fun hv => dampedRot2_unstable_tendsto_atTop hgt hv⟩)

end DampedRotationSSM

section MemorySensitivityTradeoff

/-- Elementary sharp log bound: for every `r > 0`, `1 - r ≤ -log r`. -/
theorem one_sub_le_neg_log {r : ℝ} (hr : 0 < r) : 1 - r ≤ -Real.log r := by
  linarith [Real.log_le_sub_one_of_pos hr]

/-- **Memory-Horizon vs. `ℓ¹`-Sensitivity Conservation Law:**
if a stable SSM mode `0 < r < 1` retains impulse amplitude `r^L ≥ α ∈ (0, 1)` at memory lag `L`,
then its total `ℓ¹` impulse sensitivity `1 / (1 - r)` grows at least linearly in `L`:
`L / (-Real.log α) ≤ 1 / (1 - r)`. -/
theorem memory_horizon_l1_sensitivity_lower_bound {r α : ℝ} {L : ℕ}
    (hr0 : 0 < r) (hr1 : r < 1) (hα0 : 0 < α) (hα1 : α < 1) (hmem : α ≤ r ^ L) :
    (L : ℝ) / (-Real.log α) ≤ 1 / (1 - r) := by
  have hlog_neg_α : 0 < -Real.log α := neg_pos.mpr (Real.log_neg hα0 hα1)
  have h1r : 0 < 1 - r := sub_pos.mpr hr1
  have hlog_ineq : Real.log α ≤ Real.log (r ^ L) := Real.log_le_log hα0 hmem
  rw [Real.log_pow] at hlog_ineq
  have hL_neg_log : (L : ℝ) * (-Real.log r) ≤ -Real.log α := by linarith
  have h1sub : (L : ℝ) * (1 - r) ≤ (L : ℝ) * (-Real.log r) :=
    mul_le_mul_of_nonneg_left (one_sub_le_neg_log hr0) (Nat.cast_nonneg L)
  have hprod : (L : ℝ) * (1 - r) ≤ -Real.log α := le_trans h1sub hL_neg_log
  rw [div_le_div_iff₀ hlog_neg_α h1r, one_mul]
  exact hprod

/-- Causal `T`-step scalar SSM impulse-response convolution `∑_{t < T} r^t u_t`. -/
def ssmCausalConv (r : ℝ) (T : ℕ) (u : ℕ → ℝ) : ℝ :=
  dotOn (Finset.range T) (fun t => r ^ t) u

/-- Exact finite-horizon `ℓ¹` impulse sensitivity of `ssmCausalConv`:
`l1Norm (range T) (r^·) = (1 - r^T) / (1 - r)` for `0 ≤ r < 1`. -/
theorem ssm_causal_l1_sensitivity {r : ℝ} (hr0 : 0 ≤ r) (hr1 : r < 1) (T : ℕ) :
    l1Norm (Finset.range T) (fun t => r ^ t) = (1 - r ^ T) / (1 - r) := by
  unfold l1Norm
  have habs : ∀ t ∈ Finset.range T, |r ^ t| = r ^ t := fun t _ => abs_of_nonneg (pow_nonneg hr0 t)
  rw [Finset.sum_congr rfl habs, geom_sum_eq hr1.ne]
  have h1r : r - 1 ≠ 0 := by linarith
  have h1r' : 1 - r ≠ 0 := by linarith
  field_simp [h1r, h1r']
  ring

/-- Finite-horizon memory-lag `ℓ¹` floor: if `r^L ≥ α` (`0 ≤ r ≤ 1`), then `L * α ≤ ‖r^·‖₁`. -/
theorem ssm_finite_horizon_l1_lower {r α : ℝ} {L : ℕ}
    (hr0 : 0 ≤ r) (hr1 : r ≤ 1) (hmem : α ≤ r ^ L) :
    (L : ℝ) * α ≤ l1Norm (Finset.range L) (fun t => r ^ t) := by
  unfold l1Norm
  calc (L : ℝ) * α = ∑ _t ∈ Finset.range L, α := by simp
    _ ≤ ∑ t ∈ Finset.range L, |r ^ t| := by
      refine Finset.sum_le_sum fun t ht => ?_
      rw [abs_of_nonneg (pow_nonneg hr0 t)]
      have htL : t ≤ L := (Finset.mem_range.mp ht).le
      exact le_trans hmem (pow_le_pow_of_le_one hr0 hr1 htL)

/-- Uniform input-quantization error ceiling for causal SSMs. -/
theorem ssm_quantized_input_error_bound {r Δ : ℝ} (hr0 : 0 ≤ r) (hr1 : r < 1) (T : ℕ)
    {u qu : ℕ → ℝ} (hq : UniformQuantError (Finset.range T) Δ u qu) :
    |ssmCausalConv r T qu - ssmCausalConv r T u| ≤ (Δ / 2) * ((1 - r ^ T) / (1 - r)) := by
  unfold ssmCausalConv
  rw [← ssm_causal_l1_sensitivity hr0 hr1 T]
  exact quant_dot_error_bound (Finset.range T) (fun t => r ^ t) u qu Δ hq

/-- Sharp `iff` uniform quantization sign preservation for causal SSMs. -/
theorem ssm_quantized_input_no_flip_iff {r Δ : ℝ} (hr0 : 0 ≤ r) (hr1 : r < 1) (hΔ : 0 ≤ Δ)
    (T : ℕ) (u : ℕ → ℝ) :
    (∀ qu : ℕ → ℝ, UniformQuantError (Finset.range T) Δ u qu → 0 < ssmCausalConv r T qu) ↔
      (Δ / 2) * ((1 - r ^ T) / (1 - r)) < ssmCausalConv r T u := by
  unfold ssmCausalConv
  rw [← ssm_causal_l1_sensitivity hr0 hr1 T]
  exact sharp_uniform_quant_no_flip_iff (Finset.range T) (fun t => r ^ t) u hΔ

/-- Memory-horizon quantization step ceiling: retaining amplitude `r^L ≥ α > 0` across lag `L ≥ 1`
under sign-preserving `Δ`-quantization forces `Δ < 2 * M / (L * α)`. -/
theorem ssm_memory_horizon_quant_step_ceiling {r α Δ : ℝ} {L : ℕ}
    (hr0 : 0 ≤ r) (hr1 : r < 1) (hα : 0 < α) (hL : 0 < L) (hΔ : 0 ≤ Δ)
    (hmem : α ≤ r ^ L) {u : ℕ → ℝ}
    (hpres : ∀ qu : ℕ → ℝ, UniformQuantError (Finset.range L) Δ u qu → 0 < ssmCausalConv r L qu) :
    Δ < 2 * ssmCausalConv r L u / ((L : ℝ) * α) := by
  have hiff := (ssm_quantized_input_no_flip_iff hr0 hr1 hΔ L u).mp hpres
  rw [← ssm_causal_l1_sensitivity hr0 hr1 L] at hiff
  have hlo := ssm_finite_horizon_l1_lower hr0 hr1.le hmem
  have hmul : (Δ / 2) * ((L : ℝ) * α) ≤ (Δ / 2) * l1Norm (Finset.range L) (fun t => r ^ t) :=
    mul_le_mul_of_nonneg_left hlo (by linarith)
  have hlt : (Δ / 2) * ((L : ℝ) * α) < ssmCausalConv r L u := lt_of_le_of_lt hmul hiff
  have hden : 0 < (L : ℝ) * α := mul_pos (Nat.cast_pos.mpr hL) hα
  rw [lt_div_iff₀ hden]
  linarith

/-- Temporal SSM fan relative robustness bound: bounded inputs `|u t| ≤ B` certify a lower bound
on `flipRadius` of the temporal contribution fan `t ↦ r^t * u t`. -/
theorem ssm_temporal_fan_flipRadius_ge {r B : ℝ} (hr0 : 0 ≤ r) (hr1 : r < 1) (hB : 0 < B)
    {T : ℕ} (hT : 0 < T) {u : ℕ → ℝ}
    (hbound : ∀ t ∈ Finset.range T, |u t| ≤ B)
    (hM : 0 < fanMargin (Finset.range T) (fun t => r ^ t * u t)) :
    fanMargin (Finset.range T) (fun t => r ^ t * u t) * (1 - r) / (B * (1 - r ^ T)) ≤
      flipRadius (Finset.range T) (fun t => r ^ t * u t) := by
  set f : ℕ → ℝ := fun t => r ^ t * u t
  have h1r : 0 < 1 - r := sub_pos.mpr hr1
  have hrT_lt : r ^ T < 1 := pow_lt_one₀ hr0 hr1 hT.ne'
  have h1rT : 0 < 1 - r ^ T := sub_pos.mpr hrT_lt
  have hgross : grossMass (Finset.range T) f ≤ B * ((1 - r ^ T) / (1 - r)) := by
    rw [← ssm_causal_l1_sensitivity hr0 hr1 T]
    unfold grossMass l1Norm
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum fun t ht => ?_
    dsimp only [f]
    rw [abs_mul, mul_comm B |r ^ t|]
    exact mul_le_mul_of_nonneg_left (hbound t ht) (abs_nonneg _)
  have hG_pos : 0 < grossMass (Finset.range T) f :=
    lt_of_lt_of_le hM (by
      unfold fanMargin grossMass
      exact Finset.sum_le_sum fun t _ => le_abs_self (f t))
  have hflip_eq : flipRadius (Finset.range T) f =
      fanMargin (Finset.range T) f / grossMass (Finset.range T) f := by
    unfold flipRadius kappa
    rw [inv_div]
  rw [hflip_eq]
  have hrewrite : fanMargin (Finset.range T) f * (1 - r) / (B * (1 - r ^ T)) =
      fanMargin (Finset.range T) f / (B * ((1 - r ^ T) / (1 - r))) := by
    field_simp [hB.ne', h1r.ne', h1rT.ne']
  rw [hrewrite]
  exact div_le_div_of_nonneg_left hM.le hG_pos hgross

end MemorySensitivityTradeoff

section OrvietoLRUDichotomy

/-- Orvieto et al. (ICML 2023) Linear Recurrent Unit input normalization factor `γ(r) = √(1 - r²)`. -/
noncomputable def lruGain (r : ℝ) : ℝ :=
  Real.sqrt (1 - r ^ 2)

/-- **Unit `ℓ²` Impulse Energy Invariance:**
scaling a unit impulse `v` (`v ⬝ᵥ v = 1`) by `γ = √(1 - r²)` keeps total `ℓ²` impulse energy
identically equal to `1` across all `r ∈ [0, 1)`. -/
theorem lru_l2_impulse_energy_eq_one {r θ : ℝ} (hr0 : 0 ≤ r) (hr1 : r < 1)
    {v : Fin 2 → ℝ} (hv : v ⬝ᵥ v = 1) :
    HasSum
      (fun t : ℕ => ((dampedRot2 r θ) ^ t *ᵥ (lruGain r • v)) ⬝ᵥ
        ((dampedRot2 r θ) ^ t *ᵥ (lruGain r • v))) 1 := by
  have h1r2 : 0 < 1 - r ^ 2 := by nlinarith
  have hdot : (lruGain r • v) ⬝ᵥ (lruGain r • v) = 1 - r ^ 2 := by
    rw [dotProduct_smul, smul_dotProduct, smul_eq_mul, smul_eq_mul, hv, mul_one, ← sq]
    exact Real.sq_sqrt h1r2.le
  have hsum := dampedRot2_l2_energy_hasSum (θ := θ) hr0 hr1 (lruGain r • v)
  rw [hdot, div_self h1r2.ne'] at hsum
  exact hsum

/-- **Exact Orvieto LRU `ℓ¹` Impulse Sensitivity (`√((1 + r) / (1 - r))`):**
while `ℓ²` energy stays pinned at `1`, exact `ℓ¹` impulse sensitivity equals `√((1 + r) / (1 - r))`. -/
theorem lru_l1_sensitivity_eq_sqrt_ratio {r θ : ℝ} (hr0 : 0 ≤ r) (hr1 : r < 1)
    {v : Fin 2 → ℝ} (hv : v ⬝ᵥ v = 1) :
    HasSum
      (fun t : ℕ => l2Norm2 ((dampedRot2 r θ) ^ t *ᵥ (lruGain r • v)))
      (Real.sqrt ((1 + r) / (1 - r))) := by
  have h1r : 0 < 1 - r := sub_pos.mpr hr1
  have h1rp : 0 ≤ 1 + r := by linarith
  have h1r2 : 0 ≤ 1 - r ^ 2 := by nlinarith
  have hnorm : l2Norm2 (lruGain r • v) = Real.sqrt (1 - r ^ 2) := by
    unfold l2Norm2 lruGain
    rw [dotProduct_smul, smul_dotProduct, smul_eq_mul, smul_eq_mul, hv, mul_one, ← sq,
      Real.sq_sqrt h1r2]
  have hratio : Real.sqrt (1 - r ^ 2) / (1 - r) = Real.sqrt ((1 + r) / (1 - r)) := by
    have hfac : 1 - r ^ 2 = (1 + r) * (1 - r) := by ring
    rw [hfac, Real.sqrt_mul h1rp, Real.sqrt_div h1rp]
    have hsr : Real.sqrt (1 - r) ≠ 0 := (Real.sqrt_pos.mpr h1r).ne'
    field_simp [hsr, h1r.ne']
    exact Real.sq_sqrt h1r.le
  have hsum := dampedRot2_l1_norm_hasSum (θ := θ) hr0 hr1 (lruGain r • v)
  rw [hnorm, hratio] at hsum
  exact hsum

/-- **Divergence of Orvieto LRU `ℓ¹` Sensitivity as `r → 1⁻`:**
even though `ℓ²` energy is identically `1`, `√((1 + r) / (1 - r)) → +∞` as `r → 1⁻`. -/
theorem lru_l1_sensitivity_tendsto_atTop :
    Filter.Tendsto (fun r : ℝ => Real.sqrt ((1 + r) / (1 - r)))
      (nhdsWithin 1 (Set.Iio 1)) Filter.atTop := by
  rw [Filter.tendsto_atTop]
  intro B
  let M : ℝ := max B 0
  let δ : ℝ := min (1 / 2 : ℝ) (1 / (M ^ 2 + 1))
  have hM : 0 ≤ M := le_max_right B 0
  have hδ : 0 < δ := lt_min (by norm_num) (div_pos one_pos (by positivity))
  have hmem : Set.Ioo (1 - δ) 1 ∈ nhdsWithin (1 : ℝ) (Set.Iio 1) :=
    Ioo_mem_nhdsLT (by linarith)
  filter_upwards [hmem] with r hr
  have hr_gt : 1 - δ < r := hr.1
  have hr_lt : r < 1 := hr.2
  have h1r_pos : 0 < 1 - r := sub_pos.mpr hr_lt
  have h1r_lt_δ : 1 - r < δ := by linarith
  have hδ_le_half : δ ≤ 1 / 2 := min_le_left _ _
  have hδ_le_inv : δ ≤ 1 / (M ^ 2 + 1) := min_le_right _ _
  have h1rp_gt : 1 < 1 + r := by linarith
  have hdiv_ge : M ^ 2 ≤ (1 + r) / (1 - r) := by
    rw [le_div_iff₀ h1r_pos]
    have hmul1 : (M ^ 2 + 1) * (1 - r) < 1 := by
      have h1 : (M ^ 2 + 1) * (1 - r) < (M ^ 2 + 1) * δ :=
        mul_lt_mul_of_pos_left h1r_lt_δ (by positivity)
      have h2 : (M ^ 2 + 1) * δ ≤ (M ^ 2 + 1) * (1 / (M ^ 2 + 1)) :=
        mul_le_mul_of_nonneg_left hδ_le_inv (by positivity)
      have h3 : (M ^ 2 + 1) * (1 / (M ^ 2 + 1)) = 1 := by
        have hne : M ^ 2 + 1 ≠ 0 := by positivity
        field_simp [hne]
      linarith
    nlinarith [sq_nonneg M]
  have hsqrt_ge : M ≤ Real.sqrt ((1 + r) / (1 - r)) := by
    rw [← Real.sqrt_sq hM]
    exact Real.sqrt_le_sqrt hdiv_ge
  exact le_trans (le_max_left B 0) hsqrt_ge

/-- **Orvieto LRU `Ω(√L)` Horizon Floor:**
even under exact `γ = √(1 - r²)` LRU normalization, retaining `r^L ≥ α ∈ (0, 1)` forces
`√(L / (-log α)) ≤ √((1 + r) / (1 - r))`. -/
theorem lru_l1_sensitivity_horizon_lower_bound {r α : ℝ} {L : ℕ}
    (hr0 : 0 < r) (hr1 : r < 1) (hα0 : 0 < α) (hα1 : α < 1) (hmem : α ≤ r ^ L) :
    Real.sqrt ((L : ℝ) / (-Real.log α)) ≤ Real.sqrt ((1 + r) / (1 - r)) := by
  have h1 := memory_horizon_l1_sensitivity_lower_bound hr0 hr1 hα0 hα1 hmem
  have h1r : 0 < 1 - r := sub_pos.mpr hr1
  have h2 : 1 / (1 - r) ≤ (1 + r) / (1 - r) :=
    div_le_div_of_nonneg_right (by linarith) h1r.le
  exact Real.sqrt_le_sqrt (le_trans h1 h2)

end OrvietoLRUDichotomy

section DiagonalSSMObservability

/-- Scalar readout row matrix `C = [c_0, …, c_{d-1}] ∈ K^{1 × d}`. -/
def scalarObs {K : Type*} {d : ℕ} (c : Fin d → K) : Matrix (Fin 1) (Fin d) K :=
  Matrix.of fun _ j => c j

/-- Exact `k`-step scalar observation formula for a diagonal SSM `A = diag(lam)`:
`(scalarObs c *ᵥ (diag(lam)^k *ᵥ v)) 0 = ∑ i, c i * lam i ^ k * v i`. -/
theorem diagonal_ssm_obs_apply {K : Type*} [CommRing K] {d : ℕ}
    (lam c v : Fin d → K) (k : ℕ) :
    (scalarObs c *ᵥ ((Matrix.diagonal lam) ^ k *ᵥ v)) 0 =
      ∑ i : Fin d, c i * lam i ^ k * v i := by
  rw [Matrix.diagonal_pow]
  simp only [Matrix.mulVec, dotProduct, scalarObs, Matrix.of_apply, Matrix.diagonal_apply,
    ite_mul, zero_mul, Finset.sum_ite_eq, Finset.mem_univ, ↓reduceIte, Pi.pow_apply]
  refine Finset.sum_congr rfl fun _ _ => by ring

/-- Zero-readout unobservable witness: if `c i = 0`, then `Pi.single i 1` is a nonzero element of
`unobsSubspace (Matrix.diagonal lam) (scalarObs c)`. -/
theorem diagonal_ssm_unobs_of_zero_readout {K : Type} [CommRing K] [Nontrivial K] {d : ℕ}
    (lam c : Fin d → K) {i : Fin d} (hci : c i = 0) :
    (Pi.single i (1 : K) : Fin d → K) ≠ 0 ∧
      (Pi.single i (1 : K) : Fin d → K) ∈ unobsSubspace (Matrix.diagonal lam) (scalarObs c) := by
  refine ⟨?_, ?_⟩
  · intro h0
    have := congrFun h0 i
    simp at this
  · rw [mem_unobsSubspace_iff]
    intro k
    ext r
    fin_cases r
    change (scalarObs c *ᵥ ((Matrix.diagonal lam) ^ (k : ℕ) *ᵥ (Pi.single i (1 : K) : Fin d → K))) 0 = 0
    rw [diagonal_ssm_obs_apply]
    refine Finset.sum_eq_zero fun j _ => ?_
    by_cases hji : j = i
    · subst hji
      simp [hci]
    · simp [Pi.single_eq_of_ne hji]

/-- Eigenvalue-collision unobservable witness: if `i ≠ j` and `lam i = lam j`, then
`v = c j • e_i - c i • e_j` lies in `unobsSubspace` and is nonzero whenever `c i ≠ 0 ∨ c j ≠ 0`. -/
theorem diagonal_ssm_unobs_of_eigenvalue_collision {K : Type} [CommRing K] {d : ℕ}
    (lam c : Fin d → K) {i j : Fin d} (hij : i ≠ j) (hlam : lam i = lam j) :
    let v : Fin d → K := c j • (Pi.single i (1 : K) : Fin d → K) - c i • (Pi.single j (1 : K) : Fin d → K)
    v ∈ unobsSubspace (Matrix.diagonal lam) (scalarObs c) ∧
      ((c i ≠ 0 ∨ c j ≠ 0) → v ≠ 0) := by
  intro v
  constructor
  · rw [mem_unobsSubspace_iff]
    intro k
    ext r
    fin_cases r
    change (scalarObs c *ᵥ ((Matrix.diagonal lam) ^ (k : ℕ) *ᵥ v)) 0 = 0
    rw [diagonal_ssm_obs_apply]
    have hterm : ∀ m : Fin d, c m * lam m ^ (k : ℕ) * v m =
        (if m = i then c i * lam i ^ (k : ℕ) * c j else 0) -
        (if m = j then c j * lam j ^ (k : ℕ) * c i else 0) := by
      intro m
      dsimp only [v]
      by_cases hmi : m = i
      · subst hmi
        simp [hij]
      · by_cases hmj : m = j
        · subst hmj
          simp [Ne.symm hij]
        · simp [hmi, hmj]
    simp_rw [hterm]
    rw [Finset.sum_sub_distrib]
    simp only [Finset.sum_ite_eq', Finset.mem_univ, ↓reduceIte, hlam]
    ring
  · intro hne hv0
    rcases hne with hci | hcj
    · have hj := congrFun hv0 j
      simp [v, Ne.symm hij] at hj
      exact hci hj
    · have hi := congrFun hv0 i
      simp [v, hij] at hi
      exact hcj hi

/-- **Exact Diagonal SSM Observability `iff` (Vandermonde–Kalman Criterion):**
over any field `K`, the diagonal SSM `(Matrix.diagonal lam, scalarObs c)` is `FutureSeparated`
if and only if every mode has nonzero readout (`∀ i, c i ≠ 0`) and all eigenvalues are pairwise
distinct (`Function.Injective lam`). -/
theorem diagonal_ssm_futureSeparated_iff {K : Type} [Field K] {d : ℕ}
    (lam c : Fin d → K) :
    FutureSeparated (ssmSystem (Matrix.diagonal lam) (scalarObs c)) ↔
      (∀ i : Fin d, c i ≠ 0) ∧ Function.Injective lam := by
  rw [ssm_futureSeparated_iff_unobs_eq_bot]
  constructor
  · intro hbot
    have hc : ∀ i : Fin d, c i ≠ 0 := by
      intro i hci
      obtain ⟨hne, hmem⟩ := diagonal_ssm_unobs_of_zero_readout lam c hci
      rw [hbot, Submodule.mem_bot] at hmem
      exact hne hmem
    refine ⟨hc, ?_⟩
    intro i j hlam
    by_contra hij
    obtain ⟨hmem, hne⟩ := diagonal_ssm_unobs_of_eigenvalue_collision lam c hij hlam
    rw [hbot, Submodule.mem_bot] at hmem
    exact hne (Or.inl (hc i)) hmem
  · rintro ⟨hc, hinj⟩
    rw [Submodule.eq_bot_iff]
    intro v hv
    rw [mem_unobsSubspace_iff] at hv
    have hmv : (Matrix.vandermonde lam)ᵀ *ᵥ (fun j => c j * v j) = 0 := by
      ext k
      have hk := congrFun (hv k) 0
      rw [diagonal_ssm_obs_apply] at hk
      simp only [Pi.zero_apply] at hk
      simp only [Matrix.mulVec, dotProduct, Matrix.transpose_apply, Matrix.vandermonde_apply,
        Pi.zero_apply]
      rw [← hk]
      refine Finset.sum_congr rfl fun _ _ => by ring
    have hdet_ne : (Matrix.vandermonde lam).det ≠ 0 := by
      rw [Matrix.det_vandermonde]
      refine Finset.prod_ne_zero_iff.mpr fun i _ =>
        Finset.prod_ne_zero_iff.mpr fun j hj => ?_
      have hij : i < j := Finset.mem_Ioi.mp hj
      exact sub_ne_zero.mpr (fun heq => hij.ne' (hinj heq))
    have hdet_tr : (Matrix.vandermonde lam)ᵀ.det ≠ 0 := by
      rw [Matrix.det_transpose]
      exact hdet_ne
    have hcv : (fun j => c j * v j) = 0 := by
      have hinv := Matrix.nonsing_inv_mul (Matrix.vandermonde lam)ᵀ (isUnit_iff_ne_zero.mpr hdet_tr)
      have h1 : ((Matrix.vandermonde lam)ᵀ)⁻¹ *ᵥ ((Matrix.vandermonde lam)ᵀ *ᵥ (fun j => c j * v j)) = 0 := by
        rw [hmv, Matrix.mulVec_zero]
      rwa [Matrix.mulVec_mulVec, hinv, Matrix.one_mulVec] at h1
    ext j
    have hj := congrFun hcv j
    exact (mul_eq_zero.mp hj).resolve_left (hc j)

/-- Exact characterization of trivial Kalman unobservable subspace for diagonal SSMs. -/
theorem diagonal_ssm_unobs_eq_bot_iff {K : Type} [Field K] {d : ℕ}
    (lam c : Fin d → K) :
    unobsSubspace (Matrix.diagonal lam) (scalarObs c) = ⊥ ↔
      (∀ i : Fin d, c i ≠ 0) ∧ Function.Injective lam := by
  rw [← ssm_futureSeparated_iff_unobs_eq_bot, diagonal_ssm_futureSeparated_iff]

/-- Whenever observability fails (either some `c i = 0` or some `λ i = λ j` with `i ≠ j`),
the Kalman unobservable subspace has strictly positive dimension (`1 ≤ finrank K unobsSubspace`). -/
theorem diagonal_ssm_unobs_pos_finrank_of_defect {K : Type} [Field K] {d : ℕ}
    (lam c : Fin d → K)
    (hdef : (∃ i : Fin d, c i = 0) ∨ (∃ i j : Fin d, i ≠ j ∧ lam i = lam j)) :
    1 ≤ Module.finrank K (unobsSubspace (Matrix.diagonal lam) (scalarObs c)) := by
  have hne : unobsSubspace (Matrix.diagonal lam) (scalarObs c) ≠ ⊥ := by
    intro hbot
    have ⟨hc, hinj⟩ := (diagonal_ssm_unobs_eq_bot_iff lam c).mp hbot
    rcases hdef with ⟨i, hci⟩ | ⟨i, j, hij, hlam⟩
    · exact hc i hci
    · exact hij (hinj hlam)
  exact Module.finrank_pos_iff.mpr (Submodule.nontrivial_iff_ne_bot.mpr hne)

end DiagonalSSMObservability

/-! ============================================================================
    PART II: GATED DELTANET & DELTAPRODUCT GENERALIZED HOUSEHOLDER CONTRACTION,
             ASSOCIATIVE-MEMORY LAWS & HORIZON-1 COLLAPSE
    ============================================================================ -/

section HouseholderOperator

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Un-gated generalized Householder / DeltaNet transition operator `T_{1,β,k}(v) = v - β ⟨k, v⟩ k`. -/
noncomputable def deltaHouseholder (β : ℝ) (k v : E) : E :=
  v - (β * inner ℝ k v) • k

/-- Gated DeltaNet transition operator `T_{α,β,k}(v) = α • (v - β ⟨k, v⟩ k)`. -/
noncomputable def gatedDeltaOp (α β : ℝ) (k v : E) : E :=
  α • deltaHouseholder β k v

/-- Exact identification with `eraseWrite`: `T_{1,β,k}(v) = eraseWrite v k β`. -/
theorem deltaHouseholder_eq_eraseWrite (β : ℝ) (k v : E) :
    deltaHouseholder β k v = eraseWrite v k β :=
  rfl

/-- `deltaHouseholder β k` as a linear endomorphism `E →ₗ[ℝ] E`. -/
noncomputable def deltaHouseholderLM (β : ℝ) (k : E) : E →ₗ[ℝ] E where
  toFun := deltaHouseholder β k
  map_add' u v := by
    simp only [deltaHouseholder, inner_add_right, mul_add, add_smul]
    abel
  map_smul' c v := by
    simp only [deltaHouseholder, real_inner_smul_right, RingHom.id_apply, smul_sub]
    congr 1
    rw [smul_smul]
    congr 1
    ring

/-- `gatedDeltaOp α β k` as a linear endomorphism `E →ₗ[ℝ] E`. -/
noncomputable def gatedDeltaLM (α β : ℝ) (k : E) : E →ₗ[ℝ] E :=
  α • deltaHouseholderLM β k

@[simp]
theorem deltaHouseholder_zero (k v : E) : deltaHouseholder 0 k v = v := by
  simp [deltaHouseholder]

/-- Self-adjointness of `deltaHouseholder β k`. -/
theorem deltaHouseholder_symmetric (β : ℝ) (k u v : E) :
    inner ℝ u (deltaHouseholder β k v) = inner ℝ (deltaHouseholder β k u) v := by
  unfold deltaHouseholder
  rw [inner_sub_right, inner_sub_left, real_inner_smul_right, real_inner_smul_left,
    real_inner_comm u k]
  ring

/-- Eigenvalue `1 - β` along unit key `k`: `T_{1,β,k}(k) = (1 - β) • k`. -/
theorem deltaHouseholder_self (β : ℝ) {k : E} (hk : ‖k‖ = 1) :
    deltaHouseholder β k k = (1 - β) • k := by
  unfold deltaHouseholder
  rw [real_inner_self_eq_norm_sq, hk]
  simp only [one_pow, mul_one, sub_smul, one_smul]

/-- Key-direction projection scales by `1 - β`. -/
theorem deltaHouseholder_proj (β : ℝ) {k : E} (hk : ‖k‖ = 1) (v : E) :
    inner ℝ k (deltaHouseholder β k v) = (1 - β) * inner ℝ k v :=
  eraseWrite_proj v k β hk

/-- Eigenvalue `+1` on `k⊥`: every vector orthogonal to `k` is fixed identically. -/
theorem deltaHouseholder_of_orth (β : ℝ) {k v : E} (hv : inner ℝ k v = 0) :
    deltaHouseholder β k v = v := by
  simp [deltaHouseholder, hv]

/-- Preserves every `k`-orthogonal projection. -/
theorem deltaHouseholder_preserves_orth (β : ℝ) {k u : E} (hu : inner ℝ k u = 0) (v : E) :
    inner ℝ u (deltaHouseholder β k v) = inner ℝ u v :=
  eraseWrite_preserves_orth v k u β hu

/-- Exact same-key semigroup composition law:
`T_{1,β₂,k}(T_{1,β₁,k}(v)) = T_{1, β₁ + β₂ - β₁ * β₂, k}(v)`. -/
theorem deltaHouseholder_comp_same_key (β₁ β₂ : ℝ) {k : E} (hk : ‖k‖ = 1) (v : E) :
    deltaHouseholder β₂ k (deltaHouseholder β₁ k v) =
      deltaHouseholder (β₁ + β₂ - β₁ * β₂) k v := by
  unfold deltaHouseholder
  rw [show inner ℝ k (v - (β₁ * inner ℝ k v) • k) = (1 - β₁) * inner ℝ k v from
    deltaHouseholder_proj β₁ hk v]
  have hcomb :
      (β₁ * inner ℝ k v) • k + (β₂ * ((1 - β₁) * inner ℝ k v)) • k =
        ((β₁ + β₂ - β₁ * β₂) * inner ℝ k v) • k := by
    rw [← add_smul]
    congr 1
    ring
  rw [sub_sub, hcomb]

/-- **Exact Norm-Squared Identity:**
For `‖k‖ = 1`, `‖T_{1,β,k}(v)‖² = ‖v‖² - β (2 - β) ⟨k, v⟩²`. -/
theorem deltaHouseholder_norm_sq (β : ℝ) {k : E} (hk : ‖k‖ = 1) (v : E) :
    ‖deltaHouseholder β k v‖ ^ 2 = ‖v‖ ^ 2 - β * (2 - β) * (inner ℝ k v) ^ 2 := by
  unfold deltaHouseholder
  rw [norm_sub_sq_real, norm_smul, Real.norm_eq_abs, hk, mul_one,
    real_inner_smul_right, real_inner_comm v k, sq_abs]
  ring

/-- Gated norm-squared identity: `‖T_{α,β,k}(v)‖² = α² * (‖v‖² - β (2 - β) ⟨k, v⟩²)`. -/
theorem gatedDeltaOp_norm_sq (α β : ℝ) {k : E} (hk : ‖k‖ = 1) (v : E) :
    ‖gatedDeltaOp α β k v‖ ^ 2 = α ^ 2 * (‖v‖ ^ 2 - β * (2 - β) * (inner ℝ k v) ^ 2) := by
  unfold gatedDeltaOp
  rw [norm_smul, Real.norm_eq_abs, mul_pow, sq_abs, deltaHouseholder_norm_sq β hk v]

/-- **Sharp Contraction `iff` Law:**
For any unit key `k`, `T_{1,β,k}` is contractive (`∀ v, ‖T_{1,β,k}(v)‖ ≤ ‖v‖`)
if and only if `0 ≤ β ∧ β ≤ 2`. -/
theorem deltaHouseholder_contractive_iff (β : ℝ) {k : E} (hk : ‖k‖ = 1) :
    (∀ v : E, ‖deltaHouseholder β k v‖ ≤ ‖v‖) ↔ 0 ≤ β ∧ β ≤ 2 := by
  constructor
  · intro hcon
    have hk_le := hcon k
    rw [deltaHouseholder_self β hk, norm_smul, Real.norm_eq_abs, hk, mul_one] at hk_le
    rw [abs_le] at hk_le
    constructor <;> linarith
  · rintro ⟨h0, h2⟩ v
    have hsq : ‖deltaHouseholder β k v‖ ^ 2 ≤ ‖v‖ ^ 2 := by
      rw [deltaHouseholder_norm_sq β hk v]
      have hterm : 0 ≤ β * (2 - β) * (inner ℝ k v) ^ 2 :=
        mul_nonneg (mul_nonneg h0 (by linarith)) (sq_nonneg _)
      linarith
    have h1 := Real.sqrt_le_sqrt hsq
    rwa [Real.sqrt_sq (norm_nonneg _), Real.sqrt_sq (norm_nonneg _)] at h1

/-- Strict expansion outside `[0, 2]`: whenever `β < 0` or `2 < β`, `v = k` witnesses
`‖k‖ < ‖T_{1,β,k}(k)‖`. -/
theorem deltaHouseholder_expands_outside_range (β : ℝ) {k : E} (hk : ‖k‖ = 1)
    (hout : β < 0 ∨ 2 < β) :
    ‖k‖ < ‖deltaHouseholder β k k‖ := by
  rw [deltaHouseholder_self β hk, norm_smul, Real.norm_eq_abs, hk, mul_one]
  rcases hout with hlt | hgt
  · rw [abs_of_pos (by linarith)]; linarith
  · rw [abs_of_neg (by linarith)]; linarith

theorem deltaHouseholder_one_idempotent {k : E} (hk : ‖k‖ = 1) (v : E) :
    deltaHouseholder 1 k (deltaHouseholder 1 k v) = deltaHouseholder 1 k v := by
  rw [deltaHouseholder_comp_same_key 1 1 hk v]
  norm_num

theorem deltaHouseholder_one_annihilates {k : E} (hk : ‖k‖ = 1) :
    deltaHouseholder 1 k k = 0 := by
  rw [deltaHouseholder_self 1 hk]
  simp

theorem deltaHouseholder_one_proj_zero {k : E} (hk : ‖k‖ = 1) (v : E) :
    inner ℝ k (deltaHouseholder 1 k v) = 0 :=
  eraseWrite_annihilates v k hk

theorem deltaHouseholder_one_pythagorean {k : E} (hk : ‖k‖ = 1) (v : E) :
    ‖v‖ ^ 2 = ‖deltaHouseholder 1 k v‖ ^ 2 + (inner ℝ k v) ^ 2 := by
  rw [deltaHouseholder_norm_sq 1 hk v]
  ring

theorem deltaHouseholder_two_involutive {k : E} (hk : ‖k‖ = 1) (v : E) :
    deltaHouseholder 2 k (deltaHouseholder 2 k v) = v := by
  rw [deltaHouseholder_comp_same_key 2 2 hk v]
  norm_num

theorem deltaHouseholder_two_isometry {k : E} (hk : ‖k‖ = 1) (v : E) :
    ‖deltaHouseholder 2 k v‖ = ‖v‖ := by
  have hsq : ‖deltaHouseholder 2 k v‖ ^ 2 = ‖v‖ ^ 2 := by
    rw [deltaHouseholder_norm_sq 2 hk v]; ring
  have h := congrArg Real.sqrt hsq
  rwa [Real.sqrt_sq (norm_nonneg _), Real.sqrt_sq (norm_nonneg _)] at h

theorem deltaHouseholder_two_inner {k : E} (hk : ‖k‖ = 1) (u v : E) :
    inner ℝ (deltaHouseholder 2 k u) (deltaHouseholder 2 k v) = inner ℝ u v := by
  rw [← deltaHouseholder_symmetric 2 k u (deltaHouseholder 2 k v),
    deltaHouseholder_two_involutive hk v]

theorem deltaHouseholder_two_neg_key {k : E} (hk : ‖k‖ = 1) :
    deltaHouseholder 2 k k = -k := by
  rw [deltaHouseholder_self 2 hk]
  norm_num

/-- Bundled exact orthogonal Householder reflection `E ≃ₗᵢ[ℝ] E` at `β = 2`. -/
noncomputable def householderReflection (k : E) (hk : ‖k‖ = 1) : E ≃ₗᵢ[ℝ] E where
  toLinearEquiv :=
    { toFun := deltaHouseholder 2 k
      invFun := deltaHouseholder 2 k
      left_inv := deltaHouseholder_two_involutive hk
      right_inv := deltaHouseholder_two_involutive hk
      map_add' := (deltaHouseholderLM 2 k).map_add'
      map_smul' := (deltaHouseholderLM 2 k).map_smul' }
  norm_map' := deltaHouseholder_two_isometry hk

/-- **Parity State-Tracking Corollary:** Iterating the `β = 2` Householder reflection `m` times
along key `k` yields exact alternating parity `(-1)^m • k`. -/
theorem householder_parity_iter {k : E} (hk : ‖k‖ = 1) :
    ∀ m : ℕ, ((deltaHouseholder 2 k)^[m]) k = (-1 : ℝ) ^ m • k
  | 0 => by simp
  | m + 1 => by
      rw [Function.iterate_succ_apply', householder_parity_iter hk m]
      change deltaHouseholderLM 2 k ((-1 : ℝ) ^ m • k) = (-1 : ℝ) ^ (m + 1) • k
      rw [map_smul]
      change (-1 : ℝ) ^ m • deltaHouseholder 2 k k = (-1 : ℝ) ^ (m + 1) • k
      rw [deltaHouseholder_two_neg_key hk, smul_neg, ← neg_smul, pow_succ]
      congr 1
      ring

theorem deltaHouseholder_strict_contraction {β : ℝ} (hβ0 : 0 < β) (hβ2 : β < 2)
    {k v : E} (hk : ‖k‖ = 1) (hkv : inner ℝ k v ≠ 0) :
    ‖deltaHouseholder β k v‖ < ‖v‖ := by
  have hsq : ‖deltaHouseholder β k v‖ ^ 2 < ‖v‖ ^ 2 := by
    rw [deltaHouseholder_norm_sq β hk v]
    have hpos : 0 < β * (2 - β) * (inner ℝ k v) ^ 2 :=
      mul_pos (mul_pos hβ0 (by linarith)) (sq_pos_of_ne_zero hkv)
    linarith
  have hsqrt := Real.sqrt_lt_sqrt (sq_nonneg _) hsq
  rwa [Real.sqrt_sq (norm_nonneg _), Real.sqrt_sq (norm_nonneg _)] at hsqrt

theorem deltaHouseholder_span_norm (β c : ℝ) {k : E} (hk : ‖k‖ = 1) :
    ‖deltaHouseholder β k (c • k)‖ = |1 - β| * ‖c • k‖ := by
  change ‖deltaHouseholderLM β k (c • k)‖ = |1 - β| * ‖c • k‖
  rw [map_smul]
  change ‖c • deltaHouseholder β k k‖ = |1 - β| * ‖c • k‖
  rw [deltaHouseholder_self β hk, norm_smul, norm_smul, norm_smul, Real.norm_eq_abs,
    Real.norm_eq_abs, hk]
  ring

end HouseholderOperator

section DeltaProductComposition

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Single Gated DeltaNet transition step `(α, β, k)`. -/
structure DeltaStep (E : Type*) where
  alpha : ℝ
  beta : ℝ
  key : E

/-- Finite `DeltaProduct` composition `v ↦ (∏_{t=1}^m T_{α_t,β_t,k_t}) v` applied left-to-right. -/
noncomputable def deltaProduct (steps : List (DeltaStep E)) (v : E) : E :=
  steps.foldl (fun acc s => gatedDeltaOp s.alpha s.beta s.key acc) v

theorem gatedDeltaOp_norm_le {α β : ℝ} {k : E} (hk : ‖k‖ = 1)
    (hβ0 : 0 ≤ β) (hβ2 : β ≤ 2) (v : E) :
    ‖gatedDeltaOp α β k v‖ ≤ |α| * ‖v‖ := by
  unfold gatedDeltaOp
  rw [norm_smul, Real.norm_eq_abs]
  exact mul_le_mul_of_nonneg_left
    ((deltaHouseholder_contractive_iff β hk).mpr ⟨hβ0, hβ2⟩ v) (abs_nonneg α)

/-- **Finite `DeltaProduct` Decay Envelope:**
Whenever every step has unit key `‖k_t‖ = 1` and `0 ≤ β_t ≤ 2`,
`‖deltaProduct steps v‖ ≤ (∏ |α_t|) * ‖v‖`. -/
theorem deltaProduct_norm_le :
    ∀ (steps : List (DeltaStep E))
      (_hsteps : ∀ s ∈ steps, ‖s.key‖ = 1 ∧ 0 ≤ s.beta ∧ s.beta ≤ 2) (v : E),
      ‖deltaProduct steps v‖ ≤ (steps.map (fun s => |s.alpha|)).prod * ‖v‖
  | [], _, v => by simp [deltaProduct]
  | s :: tl, hsteps, v => by
      have hs := hsteps s (List.mem_cons_self ..)
      have htl : ∀ s' ∈ tl, ‖s'.key‖ = 1 ∧ 0 ≤ s'.beta ∧ s'.beta ≤ 2 :=
        fun s' hs' => hsteps s' (List.mem_cons_of_mem s hs')
      have hih := deltaProduct_norm_le tl htl (gatedDeltaOp s.alpha s.beta s.key v)
      have hstep := gatedDeltaOp_norm_le (α := s.alpha) hs.1 hs.2.1 hs.2.2 v
      have hprod_nonneg : 0 ≤ (tl.map (fun s' => |s'.alpha|)).prod :=
        List.prod_nonneg (fun x hx => by
          rcases List.mem_map.mp hx with ⟨s', _, rfl⟩
          exact abs_nonneg _)
      calc ‖deltaProduct (s :: tl) v‖
          = ‖deltaProduct tl (gatedDeltaOp s.alpha s.beta s.key v)‖ := rfl
        _ ≤ (tl.map (fun s' => |s'.alpha|)).prod * ‖gatedDeltaOp s.alpha s.beta s.key v‖ := hih
        _ ≤ (tl.map (fun s' => |s'.alpha|)).prod * (|s.alpha| * ‖v‖) :=
            mul_le_mul_of_nonneg_left hstep hprod_nonneg
        _ = ((s :: tl).map (fun s' => |s'.alpha|)).prod * ‖v‖ := by
            simp only [List.map_cons, List.prod_cons]
            ring

theorem deltaProduct_contractive (steps : List (DeltaStep E))
    (hsteps : ∀ s ∈ steps, ‖s.key‖ = 1 ∧ 0 ≤ s.beta ∧ s.beta ≤ 2 ∧ |s.alpha| ≤ 1) (v : E) :
    ‖deltaProduct steps v‖ ≤ ‖v‖ := by
  have hprod_le : (steps.map (fun s => |s.alpha|)).prod ≤ 1 := by
    induction steps with
    | nil => simp
    | cons s tl ih =>
        have hs := (hsteps s (List.mem_cons_self ..)).2.2.2
        have htl := ih (fun s' hs' => hsteps s' (List.mem_cons_of_mem s hs'))
        have htl_nonneg : 0 ≤ (tl.map (fun s' => |s'.alpha|)).prod :=
          List.prod_nonneg (fun x hx => by
            rcases List.mem_map.mp hx with ⟨s', _, rfl⟩
            exact abs_nonneg _)
        simp only [List.map_cons, List.prod_cons]
        nlinarith [abs_nonneg s.alpha]
  have h1 := deltaProduct_norm_le steps
    (fun s hs => ⟨(hsteps s hs).1, (hsteps s hs).2.1, (hsteps s hs).2.2.1⟩) v
  calc ‖deltaProduct steps v‖
      ≤ (steps.map (fun s => |s.alpha|)).prod * ‖v‖ := h1
    _ ≤ 1 * ‖v‖ := mul_le_mul_of_nonneg_right hprod_le (norm_nonneg v)
    _ = ‖v‖ := one_mul _

theorem deltaProduct_isometric_of_householder :
    ∀ (steps : List (DeltaStep E))
      (_hsteps : ∀ s ∈ steps, ‖s.key‖ = 1 ∧ |s.alpha| = 1 ∧ s.beta = 2) (v : E),
      ‖deltaProduct steps v‖ = ‖v‖
  | [], _, v => rfl
  | s :: tl, hsteps, v => by
      have hs := hsteps s (List.mem_cons_self ..)
      have htl : ∀ s' ∈ tl, ‖s'.key‖ = 1 ∧ |s'.alpha| = 1 ∧ s'.beta = 2 :=
        fun s' hs' => hsteps s' (List.mem_cons_of_mem s hs')
      have hih := deltaProduct_isometric_of_householder tl htl (gatedDeltaOp s.alpha s.beta s.key v)
      have hstep : ‖gatedDeltaOp s.alpha s.beta s.key v‖ = ‖v‖ := by
        unfold gatedDeltaOp
        rw [norm_smul, Real.norm_eq_abs, hs.2.1, one_mul, hs.2.2,
          deltaHouseholder_two_isometry hs.1 v]
      exact hih.trans hstep

theorem deltaProduct_orthogonal_invariant :
    ∀ (steps : List (DeltaStep E)) (v : E) (_horth : ∀ s ∈ steps, inner ℝ s.key v = 0),
      deltaProduct steps v = (steps.map (fun s => s.alpha)).prod • v
  | [], v, _ => by simp [deltaProduct]
  | s :: tl, v, horth => by
      have hs : inner ℝ s.key v = 0 := horth s (List.mem_cons_self ..)
      have hstep : gatedDeltaOp s.alpha s.beta s.key v = s.alpha • v := by
        rw [gatedDeltaOp, deltaHouseholder_of_orth s.beta hs]
      have htl_orth : ∀ s' ∈ tl, inner ℝ s'.key (s.alpha • v) = 0 := by
        intro s' hs'
        rw [real_inner_smul_right, horth s' (List.mem_cons_of_mem s hs'), mul_zero]
      calc deltaProduct (s :: tl) v
          = deltaProduct tl (s.alpha • v) := by rw [deltaProduct, List.foldl_cons, hstep]; rfl
        _ = (tl.map (fun s' => s'.alpha)).prod • (s.alpha • v) :=
            deltaProduct_orthogonal_invariant tl (s.alpha • v) htl_orth
        _ = ((s :: tl).map (fun s' => s'.alpha)).prod • v := by
            simp only [List.map_cons, List.prod_cons, smul_smul]
            congr 1
            ring

end DeltaProductComposition

section AssociativeMemory

variable {E F : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F]

/-- Gated DeltaNet associative-memory state update `S' = S ∘ T_{α,β,k} + β ⟨k, ·⟩ • val`. -/
noncomputable def deltaMemUpdate (α β : ℝ) (k : E) (val : F) (S : E →ₗ[ℝ] F) : E →ₗ[ℝ] F where
  toFun q := S (gatedDeltaOp α β k q) + (β * inner ℝ k q) • val
  map_add' q₁ q₂ := by
    have hlin : gatedDeltaOp α β k (q₁ + q₂) = gatedDeltaOp α β k q₁ + gatedDeltaOp α β k q₂ :=
      (gatedDeltaLM α β k).map_add q₁ q₂
    rw [hlin, map_add, inner_add_right, mul_add, add_smul]
    abel
  map_smul' c q := by
    have hlin : gatedDeltaOp α β k (c • q) = c • gatedDeltaOp α β k q :=
      (gatedDeltaLM α β k).map_smul c q
    rw [hlin, map_smul, real_inner_smul_right, RingHom.id_apply, smul_add, smul_smul]
    congr 2
    ring

theorem deltaMemUpdate_recall_key (α β : ℝ) {k : E} (hk : ‖k‖ = 1) (val : F) (S : E →ₗ[ℝ] F) :
    deltaMemUpdate α β k val S k = (α * (1 - β)) • S k + β • val := by
  change S (α • deltaHouseholder β k k) + (β * inner ℝ k k) • val =
    (α * (1 - β)) • S k + β • val
  rw [deltaHouseholder_self β hk, smul_smul, map_smul, real_inner_self_eq_norm_sq, hk]
  simp

theorem deltaMemUpdate_recall_key_ungated (β : ℝ) {k : E} (hk : ‖k‖ = 1) (val : F) (S : E →ₗ[ℝ] F) :
    deltaMemUpdate 1 β k val S k = (1 - β) • S k + β • val := by
  rw [deltaMemUpdate_recall_key 1 β hk val S, one_mul]

theorem deltaMemUpdate_exact_overwrite (α : ℝ) {k : E} (hk : ‖k‖ = 1) (val : F) (S : E →ₗ[ℝ] F) :
    deltaMemUpdate α 1 k val S k = val := by
  rw [deltaMemUpdate_recall_key α 1 hk val S]
  simp

theorem deltaMemUpdate_reflection_update {k : E} (hk : ‖k‖ = 1) (val : F) (S : E →ₗ[ℝ] F) :
    deltaMemUpdate 1 2 k val S k = (2 : ℝ) • val - S k := by
  rw [deltaMemUpdate_recall_key 1 2 hk val S]
  have h1 : (1 : ℝ) * (1 - 2) = -1 := by norm_num
  rw [h1, neg_one_smul]
  abel

theorem deltaMemUpdate_zero_crosstalk (α β : ℝ) {k q : E} (hq : inner ℝ k q = 0)
    (val : F) (S : E →ₗ[ℝ] F) :
    deltaMemUpdate α β k val S q = α • S q := by
  change S (α • deltaHouseholder β k q) + (β * inner ℝ k q) • val = α • S q
  rw [deltaHouseholder_of_orth β hq, hq, mul_zero, zero_smul, add_zero, map_smul]

/-- Sequential un-gated `β = 1` exact-overwrite memory writes over a list of `(key, value)` pairs. -/
noncomputable def deltaMemMultiWrite (writes : List (E × F)) (S₀ : E →ₗ[ℝ] F) : E →ₗ[ℝ] F :=
  writes.foldl (fun S kv => deltaMemUpdate 1 1 kv.1 kv.2 S) S₀

theorem deltaMemMultiWrite_orthonormal_recall :
    ∀ (writes : List (E × F)) (S₀ : E →ₗ[ℝ] F)
      (_hunit : ∀ kv ∈ writes, ‖kv.1‖ = 1)
      (_horth : writes.Pairwise (fun a b => inner ℝ a.1 b.1 = 0))
      (kv : E × F) (_hmem : kv ∈ writes),
      deltaMemMultiWrite writes S₀ kv.1 = kv.2
  | [], _, _, _, _, hmem => by cases hmem
  | hd :: tl, S₀, hunit, horth, kv, hmem => by
      have hhd_unit : ‖hd.1‖ = 1 := hunit hd (List.mem_cons_self ..)
      have htl_unit : ∀ p ∈ tl, ‖p.1‖ = 1 := fun p hp => hunit p (List.mem_cons_of_mem hd hp)
      rw [List.pairwise_cons] at horth
      rcases List.mem_cons.mp hmem with rfl | htl_mem
      · have hpreserve : ∀ (ls : List (E × F)) (S : E →ₗ[ℝ] F),
            (∀ p ∈ ls, inner ℝ p.1 kv.1 = 0) →
            deltaMemMultiWrite ls S kv.1 = S kv.1 := by
          intro ls
          induction ls with
          | nil => intro S _; rfl
          | cons a as ih =>
              intro S hls
              have ha : inner ℝ a.1 kv.1 = 0 := hls a (List.mem_cons_self ..)
              have has : ∀ p ∈ as, inner ℝ p.1 kv.1 = 0 :=
                fun p hp => hls p (List.mem_cons_of_mem a hp)
              change deltaMemMultiWrite as (deltaMemUpdate 1 1 a.1 a.2 S) kv.1 = S kv.1
              rw [ih _ has, deltaMemUpdate_zero_crosstalk 1 1 ha a.2 S, one_smul]
        change deltaMemMultiWrite tl (deltaMemUpdate 1 1 kv.1 kv.2 S₀) kv.1 = kv.2
        rw [hpreserve tl _ (fun p hp => by rw [real_inner_comm]; exact horth.1 p hp),
          deltaMemUpdate_exact_overwrite 1 hhd_unit kv.2 S₀]
      · change deltaMemMultiWrite tl (deltaMemUpdate 1 1 hd.1 hd.2 S₀) kv.1 = kv.2
        exact deltaMemMultiWrite_orthonormal_recall tl (deltaMemUpdate 1 1 hd.1 hd.2 S₀)
          htl_unit horth.2 kv htl_mem

end AssociativeMemory

section MatrixFormAndHorizonOne

/-- Explicit matrix Gated DeltaNet state update
`S' = α • S * (1 - β • (k ⊗ k)) + β • (val ⊗ k)`. -/
def deltaMemMatrixUpdate {dv dk : ℕ} (α β : ℝ) (k : Fin dk → ℝ) (val : Fin dv → ℝ)
    (S : Matrix (Fin dv) (Fin dk) ℝ) : Matrix (Fin dv) (Fin dk) ℝ :=
  (α • S) * (1 - β • Matrix.vecMulVec k k) + β • Matrix.vecMulVec val k

theorem vecMulVec_mulVec_eq {m n : ℕ} (u : Fin m → ℝ) (v q : Fin n → ℝ) :
    (Matrix.vecMulVec u v).mulVec q = (v ⬝ᵥ q) • u := by
  ext i
  simp only [Matrix.mulVec, dotProduct, Matrix.vecMulVec_apply, Pi.smul_apply, smul_eq_mul,
    Finset.sum_mul]
  exact Finset.sum_congr rfl fun _ _ => by ring

/-- Matrix write-and-recall identity on unit key `k` (`k ⬝ᵥ k = 1`). -/
theorem deltaMemMatrixUpdate_mulVec_key {dv dk : ℕ} (α β : ℝ) (k : Fin dk → ℝ)
    (hk : k ⬝ᵥ k = 1) (val : Fin dv → ℝ) (S : Matrix (Fin dv) (Fin dk) ℝ) :
    (deltaMemMatrixUpdate α β k val S).mulVec k = (α * (1 - β)) • (S.mulVec k) + β • val := by
  unfold deltaMemMatrixUpdate
  rw [Matrix.add_mulVec, ← Matrix.mulVec_mulVec, Matrix.sub_mulVec, Matrix.one_mulVec,
    Matrix.smul_mulVec, Matrix.smul_mulVec, Matrix.smul_mulVec,
    vecMulVec_mulVec_eq, vecMulVec_mulVec_eq, hk, one_smul]
  have hsub : k - β • k = (1 - β) • k := by rw [sub_smul, one_smul]
  rw [hsub, Matrix.mulVec_smul, smul_smul, one_smul]

/-- Matrix exact single-step overwrite at `β = 1`: `S' *ᵥ k = val`. -/
theorem deltaMemMatrixUpdate_mulVec_overwrite {dv dk : ℕ} (α : ℝ) (k : Fin dk → ℝ)
    (hk : k ⬝ᵥ k = 1) (val : Fin dv → ℝ) (S : Matrix (Fin dv) (Fin dk) ℝ) :
    (deltaMemMatrixUpdate α 1 k val S).mulVec k = val := by
  rw [deltaMemMatrixUpdate_mulVec_key α 1 k hk val S]
  simp

/-- Matrix zero cross-talk on orthogonal queries (`k ⬝ᵥ q = 0`): `S' *ᵥ q = α • (S *ᵥ q)`. -/
theorem deltaMemMatrixUpdate_mulVec_orth {dv dk : ℕ} (α β : ℝ) (k q : Fin dk → ℝ)
    (hq : k ⬝ᵥ q = 0) (val : Fin dv → ℝ) (S : Matrix (Fin dv) (Fin dk) ℝ) :
    (deltaMemMatrixUpdate α β k val S).mulVec q = α • (S.mulVec q) := by
  unfold deltaMemMatrixUpdate
  rw [Matrix.add_mulVec, ← Matrix.mulVec_mulVec, Matrix.sub_mulVec, Matrix.one_mulVec,
    Matrix.smul_mulVec, Matrix.smul_mulVec, Matrix.smul_mulVec,
    vecMulVec_mulVec_eq, vecMulVec_mulVec_eq, hq]
  simp

/-- Rank-1 Gated DeltaNet / Generalized Householder transition matrix
`A_{α,β,k} = α • (I - β • k kᵀ)` on `Fin d → ℝ`. -/
def deltaTransitionMatrix {d : ℕ} (α β : ℝ) (k : Fin d → ℝ) : Matrix (Fin d) (Fin d) ℝ :=
  α • (1 - β • Matrix.vecMulVec k k)

theorem deltaTransitionMatrix_mulVec_eq_gatedDeltaOp {d : ℕ} (α β : ℝ)
    (k v : Fin d → ℝ) :
    WithLp.toLp 2 (deltaTransitionMatrix α β k *ᵥ v) =
      gatedDeltaOp α β (WithLp.toLp 2 k) (WithLp.toLp 2 v) := by
  ext i
  have hinner : inner ℝ (WithLp.toLp 2 k) (WithLp.toLp 2 v) = k ⬝ᵥ v := by
    rw [PiLp.inner_apply]
    unfold dotProduct
    refine Finset.sum_congr rfl fun j _ => ?_
    simp [mul_comm]
  have hvv : (Matrix.vecMulVec k k *ᵥ v) i = (k ⬝ᵥ v) * k i := by
    simp only [Matrix.mulVec, dotProduct, Matrix.vecMulVec_apply]
    calc ∑ j : Fin d, k i * k j * v j
        = ∑ j : Fin d, (k j * v j) * k i := Finset.sum_congr rfl fun _ _ => by ring
      _ = (∑ j : Fin d, k j * v j) * k i := (Finset.sum_mul _ _ _).symm
  change (deltaTransitionMatrix α β k *ᵥ v) i =
    α * (v i - (β * inner ℝ (WithLp.toLp 2 k) (WithLp.toLp 2 v)) * k i)
  unfold deltaTransitionMatrix
  rw [Matrix.smul_mulVec, Matrix.sub_mulVec, Matrix.one_mulVec, Matrix.smul_mulVec]
  simp only [Pi.smul_apply, Pi.sub_apply, smul_eq_mul, hvv, hinner]
  ring

theorem vecMulVec_mul_self_of_unit {d : ℕ} (k : Fin d → ℝ) (hk : k ⬝ᵥ k = 1) :
    Matrix.vecMulVec k k * Matrix.vecMulVec k k = Matrix.vecMulVec k k := by
  ext i j
  simp only [Matrix.mul_apply, Matrix.vecMulVec_apply]
  calc ∑ r : Fin d, k i * k r * (k r * k j)
      = (∑ r : Fin d, k r * k r) * (k i * k j) := by
          rw [Finset.sum_mul]
          refine Finset.sum_congr rfl fun _ _ => by ring
    _ = (k ⬝ᵥ k) * (k i * k j) := rfl
    _ = k i * k j := by rw [hk, one_mul]

/-- Exact quadratic annihilating polynomial of rank-1 Householder / DeltaNet transitions:
`(A - α I)(A - α(1 - β) I) = 0`. -/
theorem deltaTransitionMatrix_quadratic_annihilator {d : ℕ} (α β : ℝ)
    (k : Fin d → ℝ) (hk : k ⬝ᵥ k = 1) :
    let A := deltaTransitionMatrix α β k
    (A - α • (1 : Matrix (Fin d) (Fin d) ℝ)) *
      (A - (α * (1 - β)) • (1 : Matrix (Fin d) (Fin d) ℝ)) = 0 := by
  intro A
  let P : Matrix (Fin d) (Fin d) ℝ := Matrix.vecMulVec k k
  have hP2 : P * P = P := vecMulVec_mul_self_of_unit k hk
  have h1 : A - α • (1 : Matrix (Fin d) (Fin d) ℝ) = -(α * β) • P := by
    ext i j; simp [A, P, deltaTransitionMatrix]; ring
  have h2 : A - (α * (1 - β)) • (1 : Matrix (Fin d) (Fin d) ℝ) =
      (α * β) • ((1 : Matrix (Fin d) (Fin d) ℝ) - P) := by
    ext i j; simp [A, P, deltaTransitionMatrix]; ring
  rw [h1, h2, Matrix.smul_mul, Matrix.mul_smul, Matrix.mul_sub, Matrix.mul_one, hP2, sub_self,
    smul_zero, smul_zero]

/-- **Dimension-Independent Horizon-1 Observability Collapse for Householder / Gated DeltaNet:**
for every ambient dimension `d`, readout `C`, `α, β : ℝ`, and unit key `k`,
`FutureEquivalent` collapses identically to `DepthRelation 1`. -/
theorem householder_ssm_stabilizes_at_one {d p : ℕ} (α β : ℝ)
    (k : Fin d → ℝ) (hk : k ⬝ᵥ k = 1) (C : Matrix (Fin p) (Fin d) ℝ)
    (x y : Fin d → ℝ) :
    let A := deltaTransitionMatrix α β k
    FutureEquivalent (ssmSystem A C) () x y ↔ DepthRelation (ssmSystem A C) 1 () x y := by
  intro A
  let Q : Polynomial ℝ := (Polynomial.X - Polynomial.C α) * (Polynomial.X - Polynomial.C (α * (1 - β)))
  have hmon : Q.Monic := (Polynomial.monic_X_sub_C α).mul (Polynomial.monic_X_sub_C (α * (1 - β)))
  have hdeg : Q.natDegree = 2 := by
    rw [Polynomial.Monic.natDegree_mul (Polynomial.monic_X_sub_C α)
      (Polynomial.monic_X_sub_C (α * (1 - β))), Polynomial.natDegree_X_sub_C,
      Polynomial.natDegree_X_sub_C]
  have hann : Polynomial.aeval A Q = 0 := by
    dsimp only [Q]
    rw [map_mul, map_sub, map_sub, Polynomial.aeval_X, Polynomial.aeval_C, Polynomial.aeval_C,
      Algebra.algebraMap_eq_smul_one, Algebra.algebraMap_eq_smul_one]
    exact deltaTransitionMatrix_quadratic_annihilator α β k hk
  have hstab := ssm_stabilizes_of_monic_annihilator A C Q hmon (by omega) hann x y
  simpa only [hdeg] using hstab

theorem deltaTransitionMatrix_reflection_sq {d : ℕ} (α : ℝ)
    (k : Fin d → ℝ) (hk : k ⬝ᵥ k = 1) :
    let A := deltaTransitionMatrix α 2 k
    A * A = (α ^ 2) • (1 : Matrix (Fin d) (Fin d) ℝ) := by
  intro A
  have h := deltaTransitionMatrix_quadratic_annihilator α 2 k hk
  dsimp only at h
  have h2 : α * (1 - (2 : ℝ)) = -α := by ring
  rw [h2, neg_smul, sub_neg_eq_add, Matrix.sub_mul, Matrix.mul_add, Matrix.mul_add,
    Matrix.smul_mul, Matrix.mul_smul, Matrix.one_mul, Matrix.mul_one] at h
  have hsq : (α • (1 : Matrix (Fin d) (Fin d) ℝ)) * (α • 1) = (α ^ 2) • 1 := by
    rw [Matrix.smul_mul, Matrix.mul_smul, Matrix.one_mul, smul_smul, ← sq]
  rw [hsq] at h
  have hcancel : A * A + α • A - (α • A + α ^ 2 • (1 : Matrix (Fin d) (Fin d) ℝ)) =
      A * A - α ^ 2 • (1 : Matrix (Fin d) (Fin d) ℝ) := by abel
  rw [hcancel] at h
  exact sub_eq_zero.mp h

end MatrixFormAndHorizonOne

/-! ============================================================================
    PART III: KACZMARZ–DELTANET IN-CONTEXT LEARNING — PYTHAGOREAN DESCENT,
              ORTHONORMAL GRAM-KKT OPTIMALITY, FRAME DECAY & FARKAS FLOORS
    ============================================================================ -/

section PythagoreanDescent

/-- Frobenius inner product `⟨A, B⟩_F = ∑_{i,j} A_{ij} B_{ij}` on real matrices. -/
def frobInner {dv dk : ℕ} (A B : Matrix (Fin dv) (Fin dk) ℝ) : ℝ :=
  ∑ i : Fin dv, ∑ j : Fin dk, A i j * B i j

/-- Squared Frobenius norm `‖A‖_F² = ∑_{i,j} A_{ij}²` on real matrices. -/
def frobNormSq {dv dk : ℕ} (A : Matrix (Fin dv) (Fin dk) ℝ) : ℝ :=
  ∑ i : Fin dv, ∑ j : Fin dk, (A i j) ^ 2

/-- Ungated DeltaNet / Kaczmarz associative-memory update:
`S' = S + β • (v - S *ᵥ k) ⊗ k`. -/
def deltaKaczmarzStep {dv dk : ℕ} (β : ℝ) (k : Fin dk → ℝ) (v : Fin dv → ℝ)
    (S : Matrix (Fin dv) (Fin dk) ℝ) : Matrix (Fin dv) (Fin dk) ℝ :=
  S + β • Matrix.vecMulVec (v - S.mulVec k) k

/-- Exact associative-memory interpolation predicate `∀ t, S *ᵥ k_t = v_t`. -/
def IsInterpolator {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ) (v : Fin m → Fin dv → ℝ)
    (S : Matrix (Fin dv) (Fin dk) ℝ) : Prop :=
  ∀ t : Fin m, S.mulVec (k t) = v t

theorem frobNormSq_nonneg {dv dk : ℕ} (A : Matrix (Fin dv) (Fin dk) ℝ) :
    0 ≤ frobNormSq A :=
  Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _

theorem frobNormSq_zero {dv dk : ℕ} :
    frobNormSq (0 : Matrix (Fin dv) (Fin dk) ℝ) = 0 := by
  simp [frobNormSq]

theorem frobNormSq_eq_zero_iff {dv dk : ℕ} (A : Matrix (Fin dv) (Fin dk) ℝ) :
    frobNormSq A = 0 ↔ A = 0 := by
  constructor
  · intro h
    ext i j
    have hi : ∑ j' : Fin dk, (A i j') ^ 2 = 0 :=
      (Finset.sum_eq_zero_iff_of_nonneg fun _ _ =>
        Finset.sum_nonneg fun _ _ => sq_nonneg _).mp h i (Finset.mem_univ i)
    exact sq_eq_zero_iff.mp
      ((Finset.sum_eq_zero_iff_of_nonneg fun _ _ => sq_nonneg _).mp hi j (Finset.mem_univ j))
  · rintro rfl; exact frobNormSq_zero

theorem frobInner_comm {dv dk : ℕ} (A B : Matrix (Fin dv) (Fin dk) ℝ) :
    frobInner A B = frobInner B A :=
  Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => mul_comm _ _

theorem frobNormSq_eq_sum_row_dot {dv dk : ℕ} (A : Matrix (Fin dv) (Fin dk) ℝ) :
    frobNormSq A = ∑ i : Fin dv, (A i) ⬝ᵥ (A i) :=
  Finset.sum_congr rfl fun _ _ => by simp only [dotProduct, sq]

theorem frobNormSq_eq_sum_row_euclid_sq {dv dk : ℕ} (A : Matrix (Fin dv) (Fin dk) ℝ) :
    frobNormSq A = ∑ i : Fin dv, ‖WithLp.toLp 2 (A i)‖ ^ 2 := by
  rw [frobNormSq_eq_sum_row_dot]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [EuclideanSpace.norm_sq_eq]
  simp only [Real.norm_eq_abs, sq_abs]
  simp only [dotProduct, sq]

theorem frobNormSq_eq_trace_transpose_mul {m n : ℕ} (A : Matrix (Fin m) (Fin n) ℝ) :
    frobNormSq A = (A.transpose * A).trace := by
  unfold frobNormSq
  simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.transpose_apply]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring

theorem svdMatrix_frobNormSq {m n r : ℕ}
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ) (σ : Fin r → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) :
    frobNormSq (svdMatrix U σ V) = ∑ i : Fin r, (σ i) ^ 2 := by
  rw [frobNormSq_eq_trace_transpose_mul]
  unfold svdMatrix
  rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.diagonal_transpose]
  have htr : (V * (Matrix.diagonal σ * U.transpose) * (U * Matrix.diagonal σ * V.transpose)).trace =
      (Matrix.diagonal σ * Matrix.diagonal σ).trace := calc
    (V * (Matrix.diagonal σ * U.transpose) * (U * Matrix.diagonal σ * V.transpose)).trace
        = (V * (Matrix.diagonal σ * (U.transpose * U) * Matrix.diagonal σ) * V.transpose).trace := by
            simp only [Matrix.mul_assoc]
      _ = (V * (Matrix.diagonal σ * Matrix.diagonal σ) * V.transpose).trace := by
            rw [hU, Matrix.mul_one]
      _ = (V.transpose * (V * (Matrix.diagonal σ * Matrix.diagonal σ))).trace := Matrix.trace_mul_comm _ _
      _ = ((V.transpose * V) * (Matrix.diagonal σ * Matrix.diagonal σ)).trace := by
            simp only [Matrix.mul_assoc]
      _ = (Matrix.diagonal σ * Matrix.diagonal σ).trace := by rw [hV, Matrix.one_mul]
  rw [htr, Matrix.diagonal_mul_diagonal]
  simp only [Matrix.trace, Matrix.diag, Matrix.diagonal_apply_eq, sq]

theorem frobNormSq_add {dv dk : ℕ} (A B : Matrix (Fin dv) (Fin dk) ℝ) :
    frobNormSq (A + B) = frobNormSq A + 2 * frobInner A B + frobNormSq B := by
  simp only [frobNormSq, frobInner, Matrix.add_apply, add_sq, Finset.sum_add_distrib,
    Finset.mul_sum]
  ring_nf

theorem frobNormSq_sub {dv dk : ℕ} (A B : Matrix (Fin dv) (Fin dk) ℝ) :
    frobNormSq (A - B) = frobNormSq A - 2 * frobInner A B + frobNormSq B := by
  have hneg_in : frobInner A (-B) = -frobInner A B := by
    simp only [frobInner, Matrix.neg_apply, mul_neg, Finset.sum_neg_distrib]
  have hneg_sq : frobNormSq (-B) = frobNormSq B := by
    simp only [frobNormSq, Matrix.neg_apply, neg_sq]
  rw [sub_eq_add_neg, frobNormSq_add, hneg_in, hneg_sq]
  ring

/-- Equivalence with the DeltaNet generalized Householder matrix update form
`S' = S * (I - β k kᵀ) + β v kᵀ`. -/
theorem deltaKaczmarzStep_eq_householder_form {dv dk : ℕ} (β : ℝ) (k : Fin dk → ℝ)
    (v : Fin dv → ℝ) (S : Matrix (Fin dv) (Fin dk) ℝ) :
    deltaKaczmarzStep β k v S =
      S * (1 - β • Matrix.vecMulVec k k) + β • Matrix.vecMulVec v k := by
  ext i j
  simp only [deltaKaczmarzStep, Matrix.add_apply, Matrix.smul_apply, Matrix.sub_apply,
    Matrix.vecMulVec_apply, Pi.sub_apply, smul_eq_mul, Matrix.mul_sub, Matrix.mul_one,
    Matrix.mul_smul, Matrix.mul_apply, Matrix.mulVec, dotProduct]
  have hsum : ∑ x : Fin dk, S i x * (k x * k j) = (∑ x : Fin dk, S i x * k x) * k j := by
    rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hsum]; ring

/-- Exact error matrix recurrence: for `S* *ᵥ k = v`, `S' - S* = (S - S*) * (I - β k kᵀ)`. -/
theorem deltaKaczmarzStep_error_recurrence {dv dk : ℕ} (β : ℝ) (k : Fin dk → ℝ)
    (v : Fin dv → ℝ) (S S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hstar : S_star.mulVec k = v) :
    deltaKaczmarzStep β k v S - S_star =
      (S - S_star) * (1 - β • Matrix.vecMulVec k k) := by
  rw [Matrix.mul_sub, Matrix.mul_one, Matrix.mul_smul]
  ext i j
  have hv : v i = S_star.mulVec k i := (congrFun hstar i).symm
  simp only [deltaKaczmarzStep, Matrix.sub_apply, Matrix.add_apply, Matrix.smul_apply,
    Matrix.vecMulVec_apply, Pi.sub_apply, smul_eq_mul, Matrix.mul_apply, hv, Matrix.mulVec,
    dotProduct]
  have hsum : ∑ x : Fin dk, (S i x - S_star i x) * (k x * k j) =
      ((∑ x : Fin dk, S i x * k x) - ∑ x : Fin dk, S_star i x * k x) * k j := by
    rw [← Finset.sum_sub_distrib, Finset.sum_mul]
    exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hsum]; ring

/-- Row-wise bridge to `eraseWrite`: every output row `i` of `S' - S*` evolves by
`eraseWrite (row_i(S - S*)) k β`. -/
theorem deltaKaczmarzStep_error_row_eq_eraseWrite {dv dk : ℕ} (β : ℝ) (k : Fin dk → ℝ)
    (v : Fin dv → ℝ) (S S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hstar : S_star.mulVec k = v) (i : Fin dv) :
    WithLp.toLp 2 ((deltaKaczmarzStep β k v S - S_star) i) =
      eraseWrite (WithLp.toLp 2 ((S - S_star) i)) (WithLp.toLp 2 k) β := by
  have hv : v i = S_star.mulVec k i := (congrFun hstar i).symm
  ext j
  simp only [eraseWrite, deltaKaczmarzStep, WithLp.ofLp_sub, WithLp.ofLp_smul,
    Matrix.sub_apply, Matrix.add_apply, Matrix.smul_apply, Matrix.vecMulVec_apply,
    Pi.sub_apply, Pi.smul_apply, smul_eq_mul, hv, EuclideanSpace.inner_eq_star_dotProduct,
    star_trivial, Matrix.mulVec, dotProduct]
  have hinner : ∑ x : Fin dk, (S i x - S_star i x) * k x =
      (∑ x : Fin dk, S i x * k x) - ∑ x : Fin dk, S_star i x * k x := by
    rw [← Finset.sum_sub_distrib]; exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hinner]; ring

/-- **General Key-Norm Pythagorean Kaczmarz–DeltaNet Descent Identity:**
for arbitrary `k`, `β`, and consistent target `S* *ᵥ k = v`:
`‖S' - S*‖_F² = ‖S - S*‖_F² - β (2 - β ‖k‖₂²) ‖(S - S*) k‖₂²`. -/
theorem deltaKaczmarzStep_pythagorean_descent_general {dv dk : ℕ} (β : ℝ) (k : Fin dk → ℝ)
    (v : Fin dv → ℝ) (S S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hstar : S_star.mulVec k = v) :
    frobNormSq (deltaKaczmarzStep β k v S - S_star) =
      frobNormSq (S - S_star) -
        β * (2 - β * (k ⬝ᵥ k)) * ((S - S_star).mulVec k ⬝ᵥ (S - S_star).mulVec k) := by
  set E := S - S_star
  set r := E.mulVec k
  have hsplit : deltaKaczmarzStep β k v S - S_star = E - β • Matrix.vecMulVec r k := by
    ext i j
    have hv : v i = S_star.mulVec k i := (congrFun hstar i).symm
    simp only [deltaKaczmarzStep, E, r, Matrix.sub_mulVec, Matrix.sub_apply, Matrix.add_apply,
      Matrix.smul_apply, Matrix.vecMulVec_apply, Pi.sub_apply, smul_eq_mul, hv]
    ring
  have hin : frobInner E (β • Matrix.vecMulVec r k) = β * (r ⬝ᵥ r) := by
    simp only [frobInner, Matrix.smul_apply, Matrix.vecMulVec_apply, smul_eq_mul, dotProduct,
      Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    have hr : ∑ j : Fin dk, E i j * k j = r i := rfl
    calc ∑ j : Fin dk, E i j * (β * (r i * k j))
        = β * r i * ∑ j : Fin dk, E i j * k j := by
          rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ => by ring
      _ = β * (r i * r i) := by rw [hr]; ring
  have hsq : frobNormSq (β • Matrix.vecMulVec r k) = β ^ 2 * (k ⬝ᵥ k) * (r ⬝ᵥ r) := by
    simp only [frobNormSq, Matrix.smul_apply, Matrix.vecMulVec_apply, smul_eq_mul, dotProduct]
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    calc ∑ j : Fin dk, (β * (r i * k j)) ^ 2
        = (β ^ 2 * (r i * r i)) * ∑ j : Fin dk, k j * k j := by
          rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ => by ring
      _ = β ^ 2 * (∑ j : Fin dk, k j * k j) * (r i * r i) := by ring
  rw [hsplit, frobNormSq_sub, hin, hsq]
  ring

/-- Normalized Kaczmarz step identity: for `k ⬝ᵥ k ≠ 0` and `β = η / (k ⬝ᵥ k)`:
`‖S' - S*‖_F² = ‖S - S*‖_F² - (η (2 - η) / ‖k‖₂²) ‖(S - S*) k‖₂²`. -/
theorem deltaKaczmarzStep_normalized_kaczmarz_descent {dv dk : ℕ} (η : ℝ) (k : Fin dk → ℝ)
    (v : Fin dv → ℝ) (S S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hk : k ⬝ᵥ k ≠ 0) (hstar : S_star.mulVec k = v) :
    frobNormSq (deltaKaczmarzStep (η / (k ⬝ᵥ k)) k v S - S_star) =
      frobNormSq (S - S_star) -
        (η * (2 - η) / (k ⬝ᵥ k)) * ((S - S_star).mulVec k ⬝ᵥ (S - S_star).mulVec k) := by
  rw [deltaKaczmarzStep_pythagorean_descent_general (η / (k ⬝ᵥ k)) k v S S_star hstar]
  have hcoef : (η / (k ⬝ᵥ k)) * (2 - (η / (k ⬝ᵥ k)) * (k ⬝ᵥ k)) = η * (2 - η) / (k ⬝ᵥ k) := by
    field_simp [hk]
  rw [hcoef]

/-- Exact unit-key Pythagorean Frobenius descent (`k ⬝ᵥ k = 1`):
`‖S' - S*‖_F² = ‖S - S*‖_F² - β (2 - β) ‖(S - S*) k‖₂²`. -/
theorem deltaKaczmarzStep_pythagorean_descent {dv dk : ℕ} (β : ℝ) (k : Fin dk → ℝ)
    (v : Fin dv → ℝ) (S S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hk : k ⬝ᵥ k = 1) (hstar : S_star.mulVec k = v) :
    frobNormSq (deltaKaczmarzStep β k v S - S_star) =
      frobNormSq (S - S_star) -
        β * (2 - β) * ((S - S_star).mulVec k ⬝ᵥ (S - S_star).mulVec k) := by
  rw [deltaKaczmarzStep_pythagorean_descent_general β k v S S_star hstar, hk, mul_one]

/-- Residual-form Pythagorean descent: `‖S' - S*‖_F² = ‖S - S*‖_F² - β (2 - β) ‖S k - v‖₂²`. -/
theorem deltaKaczmarzStep_pythagorean_descent_residual {dv dk : ℕ} (β : ℝ) (k : Fin dk → ℝ)
    (v : Fin dv → ℝ) (S S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hk : k ⬝ᵥ k = 1) (hstar : S_star.mulVec k = v) :
    frobNormSq (deltaKaczmarzStep β k v S - S_star) =
      frobNormSq (S - S_star) -
        β * (2 - β) * ((S.mulVec k - v) ⬝ᵥ (S.mulVec k - v)) := by
  rw [deltaKaczmarzStep_pythagorean_descent β k v S S_star hk hstar, Matrix.sub_mulVec, hstar]

/-- Exact stability window `↔ 0 ≤ β ≤ 2` for unit-key Kaczmarz–DeltaNet updates. -/
theorem deltaKaczmarzStep_contractive_iff {dv dk : ℕ} (hdv : 0 < dv) (β : ℝ) (k : Fin dk → ℝ)
    (v : Fin dv → ℝ) (hk : k ⬝ᵥ k = 1) :
    (∀ S S_star : Matrix (Fin dv) (Fin dk) ℝ, S_star.mulVec k = v →
      frobNormSq (deltaKaczmarzStep β k v S - S_star) ≤ frobNormSq (S - S_star)) ↔
      0 ≤ β ∧ β ≤ 2 := by
  constructor
  · intro hmono
    let e0 : Fin dv → ℝ := fun i => if i = ⟨0, hdv⟩ then 1 else 0
    let S_star : Matrix (Fin dv) (Fin dk) ℝ := Matrix.vecMulVec v k
    let S : Matrix (Fin dv) (Fin dk) ℝ := S_star + Matrix.vecMulVec e0 k
    have hstar : S_star.mulVec k = v := by simp [S_star, vecMulVec_mulVec_eq, hk]
    have hdiff : (S - S_star).mulVec k = e0 := by
      rw [show S - S_star = Matrix.vecMulVec e0 k by simp [S], vecMulVec_mulVec_eq, hk, one_smul]
    have he0 : e0 ⬝ᵥ e0 = 1 := by simp [dotProduct, e0]
    have hstep := hmono S S_star hstar
    rw [deltaKaczmarzStep_pythagorean_descent β k v S S_star hk hstar, hdiff, he0, mul_one] at hstep
    have hprod : 0 ≤ β * (2 - β) := by linarith
    constructor <;> nlinarith
  · rintro ⟨h0, h2⟩ S S_star hstar
    rw [deltaKaczmarzStep_pythagorean_descent β k v S S_star hk hstar]
    have hres : 0 ≤ (S - S_star).mulVec k ⬝ᵥ (S - S_star).mulVec k :=
      Finset.sum_nonneg fun _ _ => mul_self_nonneg _
    have hprod : 0 ≤ β * (2 - β) := mul_nonneg h0 (sub_nonneg.mpr h2)
    nlinarith

/-- Unique steepest per-step Frobenius descent at `β = 1`. -/
theorem deltaKaczmarzStep_steepest_at_one {dv dk : ℕ} (β : ℝ) (k : Fin dk → ℝ)
    (v : Fin dv → ℝ) (S S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hk : k ⬝ᵥ k = 1) (hstar : S_star.mulVec k = v) :
    frobNormSq (deltaKaczmarzStep 1 k v S - S_star) ≤
        frobNormSq (deltaKaczmarzStep β k v S - S_star) ∧
      (β ≠ 1 → S.mulVec k ≠ v →
        frobNormSq (deltaKaczmarzStep 1 k v S - S_star) <
          frobNormSq (deltaKaczmarzStep β k v S - S_star)) := by
  rw [deltaKaczmarzStep_pythagorean_descent_residual 1 k v S S_star hk hstar,
    deltaKaczmarzStep_pythagorean_descent_residual β k v S S_star hk hstar]
  have hres_nn : 0 ≤ (S.mulVec k - v) ⬝ᵥ (S.mulVec k - v) :=
    Finset.sum_nonneg fun _ _ => mul_self_nonneg _
  refine ⟨by nlinarith [sq_nonneg (β - 1)], fun hβ hne => ?_⟩
  have hres_pos : 0 < (S.mulVec k - v) ⬝ᵥ (S.mulVec k - v) := by
    refine lt_of_le_of_ne hres_nn fun heq => hne (funext fun i => ?_)
    have hi := (Finset.sum_eq_zero_iff_of_nonneg fun _ _ => mul_self_nonneg _).mp heq.symm i
      (Finset.mem_univ i)
    exact sub_eq_zero.mp (mul_self_eq_zero.mp hi)
  nlinarith [sq_pos_of_ne_zero (sub_ne_zero.mpr hβ)]

/-- Sharp `β = 2` Frobenius isometry and Householder value reflection `S' *ᵥ k = 2 • v - S *ᵥ k`. -/
theorem deltaKaczmarzStep_two_isometry {dv dk : ℕ} (k : Fin dk → ℝ) (v : Fin dv → ℝ)
    (S S_star : Matrix (Fin dv) (Fin dk) ℝ) (hk : k ⬝ᵥ k = 1) (hstar : S_star.mulVec k = v) :
    frobNormSq (deltaKaczmarzStep 2 k v S - S_star) = frobNormSq (S - S_star) ∧
      (deltaKaczmarzStep 2 k v S).mulVec k = (2 : ℝ) • v - S.mulVec k := by
  constructor
  · rw [deltaKaczmarzStep_pythagorean_descent 2 k v S S_star hk hstar]; ring
  · ext i
    simp only [deltaKaczmarzStep, Matrix.add_mulVec, Matrix.smul_mulVec, vecMulVec_mulVec_eq,
      hk, one_smul, Pi.add_apply, Pi.smul_apply, Pi.sub_apply, smul_eq_mul]
    ring

end PythagoreanDescent

section OrthonormalGramKKT

/-- Sequential 1-pass DeltaNet associative-memory write over `t = 0, ..., m - 1` at `β = 1`. -/
def deltaKaczmarzPass {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ) (v : Fin m → Fin dv → ℝ)
    (S₀ : Matrix (Fin dv) (Fin dk) ℝ) : Matrix (Fin dv) (Fin dk) ℝ :=
  (List.finRange m).foldl (fun S t => deltaKaczmarzStep 1 (k t) (v t) S) S₀

/-- Closed-form outer-product associative memory `S_m = ∑_{t : Fin m} v_t ⊗ k_t`. -/
def outerSumState {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ) (v : Fin m → Fin dv → ℝ) :
    Matrix (Fin dv) (Fin dk) ℝ :=
  ∑ t : Fin m, Matrix.vecMulVec (v t) (k t)

theorem outerSumState_orthonormal_recall {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ)
    (horth : ∀ a b : Fin m, k a ⬝ᵥ k b = if a = b then 1 else 0) :
    IsInterpolator k v (outerSumState k v) := by
  intro t
  ext i
  simp only [outerSumState, Matrix.mulVec, dotProduct, Matrix.sum_apply, Matrix.vecMulVec_apply]
  calc ∑ j : Fin dk, (∑ s : Fin m, v s i * k s j) * k t j
      = ∑ s : Fin m, ∑ j : Fin dk, v s i * (k s j * k t j) := by
        rw [Finset.sum_comm]
        exact Finset.sum_congr rfl fun _ _ => by
          rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun _ _ => by ring
    _ = ∑ s : Fin m, v s i * (if s = t then 1 else 0) :=
        Finset.sum_congr rfl fun s _ => by rw [← Finset.mul_sum]; exact congrArg _ (horth s t)
    _ = v t i := by simp

private theorem deltaKaczmarzFold_orthonormal_eq {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ)
    (horth : ∀ a b : Fin m, k a ⬝ᵥ k b = if a = b then 1 else 0) :
    ∀ (L : List (Fin m)) (S₀ : Matrix (Fin dv) (Fin dk) ℝ),
      L.Nodup →
      L.foldl (fun S t => deltaKaczmarzStep 1 (k t) (v t) S) S₀ =
        S₀ + (L.map (fun t => Matrix.vecMulVec (v t - S₀.mulVec (k t)) (k t))).sum
  | [], S₀, _ => by simp
  | a :: L, S₀, hnd => by
      rw [List.nodup_cons] at hnd
      rcases hnd with ⟨haL, hndL⟩
      simp only [List.foldl_cons, List.map_cons, List.sum_cons]
      have hstep : deltaKaczmarzStep 1 (k a) (v a) S₀ =
          S₀ + Matrix.vecMulVec (v a - S₀.mulVec (k a)) (k a) := by
        simp [deltaKaczmarzStep]
      rw [hstep, deltaKaczmarzFold_orthonormal_eq k v horth L _ hndL]
      have horth_map :
          L.map (fun t =>
            Matrix.vecMulVec (v t - (S₀ + Matrix.vecMulVec (v a - S₀.mulVec (k a)) (k a)).mulVec (k t)) (k t)) =
          L.map (fun t => Matrix.vecMulVec (v t - S₀.mulVec (k t)) (k t)) := by
        refine List.map_congr_left fun t ht => ?_
        have hne : a ≠ t := fun h => haL (h ▸ ht)
        have hka : k a ⬝ᵥ k t = 0 := by rw [horth a t, if_neg hne]
        rw [Matrix.add_mulVec, vecMulVec_mulVec_eq, hka, zero_smul, add_zero]
      rw [horth_map, add_assoc]

/-- Exact closed form of a 1-pass orthonormal DeltaNet sweep from arbitrary `S₀`. -/
theorem deltaKaczmarzPass_orthonormal_general {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ) (S₀ : Matrix (Fin dv) (Fin dk) ℝ)
    (horth : ∀ a b : Fin m, k a ⬝ᵥ k b = if a = b then 1 else 0) :
    deltaKaczmarzPass k v S₀ =
      S₀ + ∑ t : Fin m, Matrix.vecMulVec (v t - S₀.mulVec (k t)) (k t) := by
  unfold deltaKaczmarzPass
  rw [deltaKaczmarzFold_orthonormal_eq k v horth (List.finRange m) S₀ (List.nodup_finRange m)]
  rfl

theorem deltaKaczmarzPass_orthonormal_eq_outerSum {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ)
    (horth : ∀ a b : Fin m, k a ⬝ᵥ k b = if a = b then 1 else 0) :
    deltaKaczmarzPass k v 0 = outerSumState k v := by
  rw [deltaKaczmarzPass_orthonormal_general k v 0 horth]
  simp [outerSumState]

theorem deltaKaczmarzPass_orthonormal_recall {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ) (S₀ : Matrix (Fin dv) (Fin dk) ℝ)
    (horth : ∀ a b : Fin m, k a ⬝ᵥ k b = if a = b then 1 else 0) :
    IsInterpolator k v (deltaKaczmarzPass k v S₀) := by
  intro t
  rw [deltaKaczmarzPass_orthonormal_general k v S₀ horth, Matrix.add_mulVec]
  have hsum : (∑ s : Fin m, Matrix.vecMulVec (v s - S₀.mulVec (k s)) (k s)).mulVec (k t) =
      v t - S₀.mulVec (k t) :=
    outerSumState_orthonormal_recall k (fun s => v s - S₀.mulVec (k s)) horth t
  rw [hsum]; abel

theorem orthonormal_gramMatrix_eq_one {dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (horth : ∀ a b : Fin m, k a ⬝ᵥ k b = if a = b then 1 else 0) :
    gramMatrix (fun t : Fin m => WithLp.toLp 2 (k t)) = (1 : Matrix (Fin m) (Fin m) ℝ) := by
  ext a b
  simp only [gramMatrix, EuclideanSpace.inner_eq_star_dotProduct, star_trivial, Matrix.one_apply]
  change k b ⬝ᵥ k a = if a = b then 1 else 0
  rw [dotProduct_comm, horth a b]

theorem outerSumState_row_eq_gramSynthesize {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ) (i : Fin dv) :
    WithLp.toLp 2 ((outerSumState k v) i) =
      gramSynthesize (fun t : Fin m => WithLp.toLp 2 (k t)) (fun t : Fin m => v t i) := by
  ext j
  simp only [outerSumState, gramSynthesize, Matrix.sum_apply, Matrix.vecMulVec_apply,
    WithLp.ofLp_sum, WithLp.ofLp_smul, Finset.sum_apply, Pi.smul_apply, smul_eq_mul]

/-- Direct row-wise Gram-KKT certificate witness for 1-pass orthonormal DeltaNet memory. -/
theorem orthonormal_row_isKKTCertificate {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ)
    (horth : ∀ a b : Fin m, k a ⬝ᵥ k b = if a = b then 1 else 0) (i : Fin dv) :
    let sgn : Fin m → ℝ := fun t => if 0 ≤ v t i then 1 else -1
    let r' : Fin m → EuclideanSpace ℝ (Fin dk) := fun t => sgn t • WithLp.toLp 2 (k t)
    let h' : Fin m → ℝ := fun t => |v t i|
    IsKKTCertificate r' h' h' ∧
      gramSynthesize r' h' = WithLp.toLp 2 ((outerSumState k v) i) := by
  intro sgn r' h'
  have hG' : gramMatrix r' = 1 := by
    ext a b
    dsimp only [gramMatrix, r']
    rw [real_inner_smul_left, real_inner_smul_right, Matrix.one_apply,
      EuclideanSpace.inner_eq_star_dotProduct, star_trivial]
    change sgn a * (sgn b * (k b ⬝ᵥ k a)) = if a = b then 1 else 0
    rw [dotProduct_comm, horth a b]
    by_cases hab : a = b
    · subst hab; rw [if_pos rfl, mul_one]; by_cases h : 0 ≤ v a i <;> simp [sgn, h]
    · rw [if_neg hab, mul_zero, mul_zero]
  have hmul : (gramMatrix r').mulVec h' = h' := by rw [hG', Matrix.one_mulVec]
  refine ⟨⟨fun t => abs_nonneg (v t i), fun t => by rw [hmul], fun t => by rw [hmul]; ring⟩, ?_⟩
  rw [outerSumState_row_eq_gramSynthesize]
  refine Finset.sum_congr rfl fun t _ => ?_
  dsimp only [r', h', sgn]
  rw [smul_smul]; congr 1
  by_cases ht : 0 ≤ v t i
  · simp [ht, abs_of_nonneg ht]
  · push Not at ht; simp [not_le.mpr ht, abs_of_neg ht]

theorem orthonormal_row_pythagorean_via_gramKKT {dk m : ℕ}
    (k : Fin m → EuclideanSpace ℝ (Fin dk)) (y : Fin m → ℝ)
    (horth : ∀ a b : Fin m, inner ℝ (k a) (k b) = if a = b then 1 else 0)
    (u : EuclideanSpace ℝ (Fin dk)) (hu : ∀ t : Fin m, inner ℝ (k t) u = y t) :
    ‖u‖ ^ 2 - ‖gramSynthesize k y‖ ^ 2 = ‖u - gramSynthesize k y‖ ^ 2 := by
  have hG : gramMatrix k = 1 := by ext a b; exact horth a b
  have hcs : ∀ t : Fin m, y t * ((gramMatrix k).mulVec y t - y t) = 0 := fun t => by
    rw [hG, Matrix.one_mulVec]; ring
  have hsurp := kkt_pythagorean_surplus k y y u hcs
  have hslack : ∑ t : Fin m, y t * (inner ℝ (k t) u - y t) = 0 :=
    Finset.sum_eq_zero fun t _ => by rw [hu t]; ring
  rw [hslack, mul_zero, add_zero] at hsurp
  exact hsurp

/-- **Exact 1-Pass Orthonormal Minimum-Frobenius-Norm Interpolator:**
`‖S‖_F² = ‖S_m‖_F² + ‖S - S_m‖_F²` against every interpolator `S`. -/
theorem deltaKaczmarzPass_pythagorean_min_frob {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ)
    (horth : ∀ a b : Fin m, k a ⬝ᵥ k b = if a = b then 1 else 0)
    (S : Matrix (Fin dv) (Fin dk) ℝ) (hS : IsInterpolator k v S) :
    frobNormSq S =
      frobNormSq (deltaKaczmarzPass k v 0) + frobNormSq (S - deltaKaczmarzPass k v 0) := by
  rw [deltaKaczmarzPass_orthonormal_eq_outerSum k v horth,
    frobNormSq_eq_sum_row_euclid_sq S, frobNormSq_eq_sum_row_euclid_sq (outerSumState k v),
    frobNormSq_eq_sum_row_euclid_sq (S - outerSumState k v), ← Finset.sum_add_distrib]
  have horthE : ∀ a b : Fin m,
      inner ℝ (WithLp.toLp 2 (k a)) (WithLp.toLp 2 (k b)) = if a = b then 1 else 0 := fun a b => by
    rw [EuclideanSpace.inner_eq_star_dotProduct, star_trivial]
    change k b ⬝ᵥ k a = if a = b then 1 else 0
    rw [dotProduct_comm, horth a b]
  refine Finset.sum_congr rfl fun i _ => ?_
  have hu : ∀ t : Fin m, inner ℝ (WithLp.toLp 2 (k t)) (WithLp.toLp 2 (S i)) = v t i := fun t => by
    rw [EuclideanSpace.inner_eq_star_dotProduct, star_trivial]; exact congrFun (hS t) i
  have hsurp := orthonormal_row_pythagorean_via_gramKKT
    (fun t => WithLp.toLp 2 (k t)) (fun t => v t i) horthE (WithLp.toLp 2 (S i)) hu
  rw [← outerSumState_row_eq_gramSynthesize k v i] at hsurp
  have hsub : WithLp.toLp 2 (S i) - WithLp.toLp 2 ((outerSumState k v) i) =
      WithLp.toLp 2 ((S - outerSumState k v) i) := rfl
  rw [hsub] at hsurp
  linarith

theorem deltaKaczmarzPass_min_frob_unique {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ)
    (horth : ∀ a b : Fin m, k a ⬝ᵥ k b = if a = b then 1 else 0)
    (S : Matrix (Fin dv) (Fin dk) ℝ) (hS : IsInterpolator k v S) :
    frobNormSq (deltaKaczmarzPass k v 0) ≤ frobNormSq S ∧
      (frobNormSq S = frobNormSq (deltaKaczmarzPass k v 0) ↔ S = deltaKaczmarzPass k v 0) := by
  have hpyth := deltaKaczmarzPass_pythagorean_min_frob k v horth S hS
  have hnonneg := frobNormSq_nonneg (S - deltaKaczmarzPass k v 0)
  refine ⟨by linarith, ⟨fun heq => sub_eq_zero.mp ((frobNormSq_eq_zero_iff _).mp (by linarith)),
    fun h => h ▸ rfl⟩⟩

theorem deltaKaczmarzPass_min_perturbation_from_init {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ) (S₀ S : Matrix (Fin dv) (Fin dk) ℝ)
    (horth : ∀ a b : Fin m, k a ⬝ᵥ k b = if a = b then 1 else 0)
    (hS : IsInterpolator k v S) :
    frobNormSq (S - S₀) =
      frobNormSq (deltaKaczmarzPass k v S₀ - S₀) + frobNormSq (S - deltaKaczmarzPass k v S₀) := by
  let v' : Fin m → Fin dv → ℝ := fun t => v t - S₀.mulVec (k t)
  have hS' : IsInterpolator k v' (S - S₀) := fun t => by rw [Matrix.sub_mulVec, hS t]
  have hdiff : deltaKaczmarzPass k v S₀ - S₀ = deltaKaczmarzPass k v' 0 := by
    rw [deltaKaczmarzPass_orthonormal_general k v S₀ horth,
      deltaKaczmarzPass_orthonormal_eq_outerSum k v' horth]
    simp [outerSumState, v']
  have hrem : S - deltaKaczmarzPass k v S₀ = (S - S₀) - deltaKaczmarzPass k v' 0 := by
    rw [← hdiff]; abel
  rw [hdiff, hrem]
  exact deltaKaczmarzPass_pythagorean_min_frob k v' horth (S - S₀) hS'

end OrthonormalGramKKT

section MultiStepAndFarkas

/-- Online Kaczmarz–DeltaNet state sequence `S_{t+1} = deltaKaczmarzStep (β t) (k t) (v t) S_t`. -/
def deltaKaczmarzSeq {dv dk : ℕ} (β : ℕ → ℝ) (k : ℕ → Fin dk → ℝ) (v : ℕ → Fin dv → ℝ)
    (S₀ : Matrix (Fin dv) (Fin dk) ℝ) : ℕ → Matrix (Fin dv) (Fin dk) ℝ
  | 0 => S₀
  | t + 1 => deltaKaczmarzStep (β t) (k t) (v t) (deltaKaczmarzSeq β k v S₀ t)

/-- Exact finite-horizon energy telescope:
`‖S_T - S*‖_F² + ∑_{t < T} β_t (2 - β_t) ‖S_t k_t - v_t‖₂² = ‖S₀ - S*‖_F²`. -/
theorem deltaKaczmarzSeq_energy_telescope {dv dk : ℕ} (β : ℕ → ℝ) (k : ℕ → Fin dk → ℝ)
    (v : ℕ → Fin dv → ℝ) (S₀ S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hk : ∀ t, k t ⬝ᵥ k t = 1) (hstar : ∀ t, S_star.mulVec (k t) = v t) (T : ℕ) :
    frobNormSq (deltaKaczmarzSeq β k v S₀ T - S_star) +
        ∑ t ∈ Finset.range T,
          β t * (2 - β t) *
            (((deltaKaczmarzSeq β k v S₀ t).mulVec (k t) - v t) ⬝ᵥ
              ((deltaKaczmarzSeq β k v S₀ t).mulVec (k t) - v t)) =
      frobNormSq (S₀ - S_star) := by
  induction T with
  | zero => simp [deltaKaczmarzSeq]
  | succ T ih =>
      rw [Finset.sum_range_succ, deltaKaczmarzSeq]
      have hstep := deltaKaczmarzStep_pythagorean_descent_residual (β T) (k T) (v T)
        (deltaKaczmarzSeq β k v S₀ T) S_star (hk T) (hstar T)
      linarith

theorem deltaKaczmarzSeq_monotone_error {dv dk : ℕ} (β : ℕ → ℝ) (k : ℕ → Fin dk → ℝ)
    (v : ℕ → Fin dv → ℝ) (S₀ S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hβ : ∀ t, 0 ≤ β t ∧ β t ≤ 2) (hk : ∀ t, k t ⬝ᵥ k t = 1)
    (hstar : ∀ t, S_star.mulVec (k t) = v t) (T : ℕ) :
    frobNormSq (deltaKaczmarzSeq β k v S₀ T - S_star) ≤ frobNormSq (S₀ - S_star) := by
  have htel := deltaKaczmarzSeq_energy_telescope β k v S₀ S_star hk hstar T
  have hsum : 0 ≤ ∑ t ∈ Finset.range T,
      β t * (2 - β t) *
        (((deltaKaczmarzSeq β k v S₀ t).mulVec (k t) - v t) ⬝ᵥ
          ((deltaKaczmarzSeq β k v S₀ t).mulVec (k t) - v t)) :=
    Finset.sum_nonneg fun t _ => mul_nonneg (mul_nonneg (hβ t).1 (sub_nonneg.mpr (hβ t).2))
      (Finset.sum_nonneg fun _ _ => mul_self_nonneg _)
  linarith

theorem deltaKaczmarzSeq_residual_sum_le {dv dk : ℕ} (β : ℝ) (hβ0 : 0 < β) (hβ2 : β < 2)
    (k : ℕ → Fin dk → ℝ) (v : ℕ → Fin dv → ℝ) (S₀ S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hk : ∀ t, k t ⬝ᵥ k t = 1) (hstar : ∀ t, S_star.mulVec (k t) = v t) (T : ℕ) :
    (∑ t ∈ Finset.range T,
      ((deltaKaczmarzSeq (fun _ => β) k v S₀ t).mulVec (k t) - v t) ⬝ᵥ
        ((deltaKaczmarzSeq (fun _ => β) k v S₀ t).mulVec (k t) - v t)) ≤
      frobNormSq (S₀ - S_star) / (β * (2 - β)) := by
  have htel := deltaKaczmarzSeq_energy_telescope (fun _ => β) k v S₀ S_star hk hstar T
  have hnn := frobNormSq_nonneg (deltaKaczmarzSeq (fun _ => β) k v S₀ T - S_star)
  rw [← Finset.mul_sum] at htel
  rw [le_div_iff₀ (mul_pos hβ0 (sub_pos.mpr hβ2)), mul_comm]
  linarith

/-- Square-summability and asymptotic vanishing of online residuals for `0 < β < 2`. -/
theorem deltaKaczmarzSeq_residual_summable_and_tendsto_zero {dv dk : ℕ} (β : ℝ)
    (hβ0 : 0 < β) (hβ2 : β < 2) (k : ℕ → Fin dk → ℝ) (v : ℕ → Fin dv → ℝ)
    (S₀ S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hk : ∀ t, k t ⬝ᵥ k t = 1) (hstar : ∀ t, S_star.mulVec (k t) = v t) :
    Summable (fun t =>
      ((deltaKaczmarzSeq (fun _ => β) k v S₀ t).mulVec (k t) - v t) ⬝ᵥ
        ((deltaKaczmarzSeq (fun _ => β) k v S₀ t).mulVec (k t) - v t)) ∧
      Filter.Tendsto (fun t =>
        ((deltaKaczmarzSeq (fun _ => β) k v S₀ t).mulVec (k t) - v t) ⬝ᵥ
          ((deltaKaczmarzSeq (fun _ => β) k v S₀ t).mulVec (k t) - v t))
        Filter.atTop (nhds 0) := by
  have hsum : Summable (fun t =>
      ((deltaKaczmarzSeq (fun _ => β) k v S₀ t).mulVec (k t) - v t) ⬝ᵥ
        ((deltaKaczmarzSeq (fun _ => β) k v S₀ t).mulVec (k t) - v t)) :=
    summable_of_sum_range_le
      (fun _ => Finset.sum_nonneg fun _ _ => mul_self_nonneg _)
      (deltaKaczmarzSeq_residual_sum_le β hβ0 hβ2 k v S₀ S_star hk hstar)
  exact ⟨hsum, hsum.tendsto_atTop_zero⟩

theorem deltaKaczmarzCyclic_residual_tendsto_zero {dv dk m : ℕ} (hm : 0 < m)
    (β : ℝ) (hβ0 : 0 < β) (hβ2 : β < 2) (k : Fin m → Fin dk → ℝ) (v : Fin m → Fin dv → ℝ)
    (S₀ S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hk : ∀ j : Fin m, k j ⬝ᵥ k j = 1) (hstar : IsInterpolator k v S_star) :
    let cycK : ℕ → Fin dk → ℝ := fun t => k ⟨t % m, Nat.mod_lt t hm⟩
    let cycV : ℕ → Fin dv → ℝ := fun t => v ⟨t % m, Nat.mod_lt t hm⟩
    Filter.Tendsto (fun t =>
      ((deltaKaczmarzSeq (fun _ => β) cycK cycV S₀ t).mulVec (cycK t) - cycV t) ⬝ᵥ
        ((deltaKaczmarzSeq (fun _ => β) cycK cycV S₀ t).mulVec (cycK t) - cycV t))
      Filter.atTop (nhds 0) :=
  (deltaKaczmarzSeq_residual_summable_and_tendsto_zero β hβ0 hβ2
    (fun t => k ⟨t % m, Nat.mod_lt t hm⟩) (fun t => v ⟨t % m, Nat.mod_lt t hm⟩)
    S₀ S_star (fun _ => hk _) (fun _ => hstar _)).2

private lemma sum_mulVec_dot_eq_row_sum {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (E : Matrix (Fin dv) (Fin dk) ℝ) :
    ∑ t : Fin m, (E.mulVec (k t) ⬝ᵥ E.mulVec (k t)) =
      ∑ i : Fin dv, ∑ t : Fin m, (k t ⬝ᵥ E i) ^ 2 := by
  calc ∑ t : Fin m, (E.mulVec (k t) ⬝ᵥ E.mulVec (k t))
      = ∑ t : Fin m, ∑ i : Fin dv, (E i ⬝ᵥ k t) ^ 2 :=
        Finset.sum_congr rfl fun _ _ => by simp only [dotProduct, Matrix.mulVec, sq]
    _ = ∑ i : Fin dv, ∑ t : Fin m, (E i ⬝ᵥ k t) ^ 2 := Finset.sum_comm
    _ = ∑ i : Fin dv, ∑ t : Fin m, (k t ⬝ᵥ E i) ^ 2 :=
        Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by rw [dotProduct_comm]

theorem frame_sum_residual_ge {dv dk m : ℕ} (lam : ℝ) (k : Fin m → Fin dk → ℝ)
    (hframe : ∀ u : Fin dk → ℝ, lam * (u ⬝ᵥ u) ≤ ∑ t : Fin m, (k t ⬝ᵥ u) ^ 2)
    (E : Matrix (Fin dv) (Fin dk) ℝ) :
    lam * frobNormSq E ≤ ∑ t : Fin m, (E.mulVec (k t) ⬝ᵥ E.mulVec (k t)) := by
  rw [frobNormSq_eq_sum_row_dot, Finset.mul_sum, sum_mulVec_dot_eq_row_sum]
  exact Finset.sum_le_sum fun i _ => hframe (E i)

private lemma greedy_frame_step_contraction {dv dk m : ℕ} (hm : 0 < m)
    (β lam : ℝ) (hβ0 : 0 ≤ β) (hβ2 : β ≤ 2) (k : Fin m → Fin dk → ℝ) (v : Fin m → Fin dv → ℝ)
    (S S_star : Matrix (Fin dv) (Fin dk) ℝ) (t0 : Fin m)
    (hk0 : k t0 ⬝ᵥ k t0 = 1) (hstar0 : S_star.mulVec (k t0) = v t0)
    (hframe : ∀ u : Fin dk → ℝ, lam * (u ⬝ᵥ u) ≤ ∑ t : Fin m, (k t ⬝ᵥ u) ^ 2)
    (hmax : ∀ t : Fin m,
      ((S - S_star).mulVec (k t) ⬝ᵥ (S - S_star).mulVec (k t)) ≤
        ((S - S_star).mulVec (k t0) ⬝ᵥ (S - S_star).mulVec (k t0))) :
    frobNormSq (deltaKaczmarzStep β (k t0) (v t0) S - S_star) ≤
      (1 - β * (2 - β) * lam / (m : ℝ)) * frobNormSq (S - S_star) := by
  set r0 := (S - S_star).mulVec (k t0) ⬝ᵥ (S - S_star).mulVec (k t0)
  have hsum_le : ∑ t : Fin m, ((S - S_star).mulVec (k t) ⬝ᵥ (S - S_star).mulVec (k t)) ≤
      (m : ℝ) * r0 := by
    calc ∑ t : Fin m, ((S - S_star).mulVec (k t) ⬝ᵥ (S - S_star).mulVec (k t))
        ≤ ∑ _t : Fin m, r0 := Finset.sum_le_sum fun t _ => hmax t
      _ = (m : ℝ) * r0 := by simp
  have hframeE := frame_sum_residual_ge lam k hframe (S - S_star)
  have hr0 : lam / (m : ℝ) * frobNormSq (S - S_star) ≤ r0 := by
    rw [div_mul_eq_mul_div, div_le_iff₀ (Nat.cast_pos.mpr hm), mul_comm]; linarith
  have hdrop := mul_le_mul_of_nonneg_left hr0 (mul_nonneg hβ0 (sub_nonneg.mpr hβ2))
  rw [deltaKaczmarzStep_pythagorean_descent β (k t0) (v t0) S S_star hk0 hstar0]
  have hring : frobNormSq (S - S_star) - β * (2 - β) * (lam / (m : ℝ) * frobNormSq (S - S_star)) =
      (1 - β * (2 - β) * lam / (m : ℝ)) * frobNormSq (S - S_star) := by ring
  linarith

theorem deltaKaczmarz_frame_greedy_step {dv dk m : ℕ} (hm : 0 < m)
    (β lam : ℝ) (hβ0 : 0 ≤ β) (hβ2 : β ≤ 2) (k : Fin m → Fin dk → ℝ) (v : Fin m → Fin dv → ℝ)
    (S S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hk : ∀ t : Fin m, k t ⬝ᵥ k t = 1) (hstar : IsInterpolator k v S_star)
    (hframe : ∀ u : Fin dk → ℝ, lam * (u ⬝ᵥ u) ≤ ∑ t : Fin m, (k t ⬝ᵥ u) ^ 2) :
    ∃ t : Fin m,
      frobNormSq (deltaKaczmarzStep β (k t) (v t) S - S_star) ≤
        (1 - β * (2 - β) * lam / (m : ℝ)) * frobNormSq (S - S_star) := by
  haveI : Nonempty (Fin m) := ⟨⟨0, hm⟩⟩
  obtain ⟨t0, _, ht0⟩ := Finset.exists_max_image Finset.univ
    (fun t : Fin m => (S - S_star).mulVec (k t) ⬝ᵥ (S - S_star).mulVec (k t)) Finset.univ_nonempty
  exact ⟨t0, greedy_frame_step_contraction hm β lam hβ0 hβ2 k v S S_star t0
    (hk t0) (hstar t0) hframe fun t => ht0 t (Finset.mem_univ t)⟩

/-- **Greedy Multi-Step Geometric Convergence Rate:**
along any greedy (max-residual) key schedule `idx : ℕ → Fin m`, squared Frobenius error decays as
`(1 - β (2 - β) λ_min / m)^T * ‖S₀ - S*‖_F²`. -/
theorem deltaKaczmarz_frame_geometric_decay {dv dk m : ℕ} (hm : 0 < m)
    (β lam : ℝ) (hβ0 : 0 ≤ β) (hβ2 : β ≤ 2) (k : Fin m → Fin dk → ℝ) (v : Fin m → Fin dv → ℝ)
    (S₀ S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hk : ∀ j : Fin m, k j ⬝ᵥ k j = 1) (hstar : IsInterpolator k v S_star)
    (hframe : ∀ u : Fin dk → ℝ, lam * (u ⬝ᵥ u) ≤ ∑ j : Fin m, (k j ⬝ᵥ u) ^ 2)
    (idx : ℕ → Fin m)
    (hgreedy : ∀ t : ℕ, ∀ j : Fin m,
      ((deltaKaczmarzSeq (fun _ => β) (fun s => k (idx s)) (fun s => v (idx s)) S₀ t - S_star).mulVec (k j) ⬝ᵥ
        (deltaKaczmarzSeq (fun _ => β) (fun s => k (idx s)) (fun s => v (idx s)) S₀ t - S_star).mulVec (k j)) ≤
      ((deltaKaczmarzSeq (fun _ => β) (fun s => k (idx s)) (fun s => v (idx s)) S₀ t - S_star).mulVec (k (idx t)) ⬝ᵥ
        (deltaKaczmarzSeq (fun _ => β) (fun s => k (idx s)) (fun s => v (idx s)) S₀ t - S_star).mulVec (k (idx t))))
    (T : ℕ) :
    frobNormSq (deltaKaczmarzSeq (fun _ => β) (fun s => k (idx s)) (fun s => v (idx s)) S₀ T - S_star) ≤
      (1 - β * (2 - β) * lam / (m : ℝ)) ^ T * frobNormSq (S₀ - S_star) := by
  let seq := deltaKaczmarzSeq (fun _ => β) (fun s => k (idx s)) (fun s => v (idx s)) S₀
  by_cases h0 : frobNormSq (S₀ - S_star) = 0
  · have hle := deltaKaczmarzSeq_monotone_error (fun _ => β)
      (fun s => k (idx s)) (fun s => v (idx s)) S₀ S_star
      (fun _ => ⟨hβ0, hβ2⟩) (fun s => hk (idx s)) (fun s => hstar (idx s)) T
    have hnn := frobNormSq_nonneg (seq T - S_star)
    change frobNormSq (seq T - S_star) ≤ _
    rw [h0, mul_zero]; linarith
  · have h0_pos : 0 < frobNormSq (S₀ - S_star) :=
      lt_of_le_of_ne (frobNormSq_nonneg _) (Ne.symm h0)
    have hlam_le : lam ≤ (m : ℝ) := by
      have hupper : ∑ j : Fin m, ((S₀ - S_star).mulVec (k j) ⬝ᵥ (S₀ - S_star).mulVec (k j)) ≤
          (m : ℝ) * frobNormSq (S₀ - S_star) := by
        rw [sum_mulVec_dot_eq_row_sum, frobNormSq_eq_sum_row_dot, Finset.mul_sum]
        refine Finset.sum_le_sum fun i _ => ?_
        calc ∑ j : Fin m, (k j ⬝ᵥ (S₀ - S_star) i) ^ 2
            ≤ ∑ _j : Fin m, ((S₀ - S_star) i ⬝ᵥ (S₀ - S_star) i) := by
              refine Finset.sum_le_sum fun j _ => ?_
              have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (k j) ((S₀ - S_star) i)
              have hkj : ∑ x : Fin dk, (k j x) ^ 2 = 1 := by simpa [dotProduct, sq] using hk j
              have hu : ∑ x : Fin dk, ((S₀ - S_star) i x) ^ 2 = (S₀ - S_star) i ⬝ᵥ (S₀ - S_star) i := by
                simp [dotProduct, sq]
              rw [hkj, hu, one_mul] at hcs; exact hcs
          _ = (m : ℝ) * ((S₀ - S_star) i ⬝ᵥ (S₀ - S_star) i) := by simp
      have hlower := frame_sum_residual_ge lam k hframe (S₀ - S_star)
      nlinarith
    have hfactor_nn : 0 ≤ 1 - β * (2 - β) * lam / (m : ℝ) := by
      have hβ_nn : 0 ≤ β * (2 - β) := mul_nonneg hβ0 (sub_nonneg.mpr hβ2)
      have hβ_le : β * (2 - β) ≤ 1 := by nlinarith [sq_nonneg (β - 1)]
      have hdiv : β * (2 - β) * lam / (m : ℝ) ≤ 1 := by
        rw [div_le_one (Nat.cast_pos.mpr hm)]; nlinarith
      linarith
    change frobNormSq (seq T - S_star) ≤ _
    induction T with
    | zero => simp [seq, deltaKaczmarzSeq]
    | succ T ih =>
        have hstep_le := greedy_frame_step_contraction hm β lam hβ0 hβ2 k v (seq T) S_star
          (idx T) (hk (idx T)) (hstar (idx T)) hframe (hgreedy T)
        calc frobNormSq (seq (T + 1) - S_star)
            ≤ (1 - β * (2 - β) * lam / (m : ℝ)) * frobNormSq (seq T - S_star) := hstep_le
          _ ≤ (1 - β * (2 - β) * lam / (m : ℝ)) *
                ((1 - β * (2 - β) * lam / (m : ℝ)) ^ T * frobNormSq (S₀ - S_star)) :=
              mul_le_mul_of_nonneg_left ih hfactor_nn
          _ = (1 - β * (2 - β) * lam / (m : ℝ)) ^ (T + 1) * frobNormSq (S₀ - S_star) := by
              rw [pow_succ']; ring

/-- Row-wise conflicting-context Farkas certificate via `farkas_rect`. -/
theorem conflicting_context_row_farkas_rect {dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (y α : Fin m → ℝ) (hker : ∑ t : Fin m, α t • k t = 0)
    (hpos : 0 < ∑ t : Fin m, α t * y t) :
    ¬ ∃ z : Fin dk → ℝ, ∀ t : Fin m, k t ⬝ᵥ z = y t := by
  let e : Fin m ⊕ Fin m ≃ Fin (m + m) := finSumFinEquiv
  let G : Matrix (Fin (m + m)) (Fin dk) ℝ := fun r j =>
    match e.symm r with | Sum.inl t => k t j | Sum.inr t => -k t j
  let b : Fin (m + m) → ℝ := fun r =>
    match e.symm r with | Sum.inl t => -y t | Sum.inr t => y t
  let lam : Fin (m + m) → ℝ := fun r =>
    match e.symm r with | Sum.inl t => max (α t) 0 | Sum.inr t => max (-α t) 0
  have hlam_nn : ∀ r : Fin (m + m), 0 ≤ lam r := fun r => by
    dsimp only [lam]; cases e.symm r <;> exact le_max_right _ _
  have hsplit : ∀ t : Fin m, max (α t) 0 - max (-α t) 0 = α t := fun t => by
    by_cases ht : 0 ≤ α t
    · rw [max_eq_left ht, max_eq_right (by linarith)]; ring
    · rw [max_eq_right (le_of_not_ge ht), max_eq_left (by linarith)]; ring
  have hker_G : Matrix.vecMul lam G = 0 := by
    ext j
    simp only [Matrix.vecMul, dotProduct, Pi.zero_apply]
    rw [← e.sum_comp, Fintype.sum_sum_type, ← Finset.sum_add_distrib]
    have hlhs : ∑ t : Fin m, (lam (e (Sum.inl t)) * G (e (Sum.inl t)) j +
          lam (e (Sum.inr t)) * G (e (Sum.inr t)) j) = ∑ t : Fin m, α t * k t j :=
      Finset.sum_congr rfl fun t _ => by
        simp only [lam, G, Equiv.symm_apply_apply]
        calc max (α t) 0 * k t j + max (-α t) 0 * -k t j
            = (max (α t) 0 - max (-α t) 0) * k t j := by ring
          _ = α t * k t j := by rw [hsplit t]
    rw [hlhs]
    simpa [Finset.sum_apply, Pi.smul_apply, smul_eq_mul] using congrFun hker j
  have hneg_b : lam ⬝ᵥ b < 0 := by
    simp only [dotProduct]
    rw [← e.sum_comp, Fintype.sum_sum_type, ← Finset.sum_add_distrib]
    have hlhs : ∑ t : Fin m, (lam (e (Sum.inl t)) * b (e (Sum.inl t)) +
          lam (e (Sum.inr t)) * b (e (Sum.inr t))) = -(∑ t : Fin m, α t * y t) := by
      rw [← Finset.sum_neg_distrib]
      refine Finset.sum_congr rfl fun t _ => ?_
      simp only [lam, b, Equiv.symm_apply_apply]
      calc max (α t) 0 * -y t + max (-α t) 0 * y t
          = -((max (α t) 0 - max (-α t) 0) * y t) := by ring
        _ = -(α t * y t) := by rw [hsplit t]
    rw [hlhs]; linarith
  have hno := farkas_rect (m + m) dk G b lam hlam_nn hker_G hneg_b
  rintro ⟨z, hz⟩
  refine hno ⟨z, fun r => ?_⟩
  dsimp only [G, b]
  cases hr : e.symm r with
  | inl t =>
      have hmv : G.mulVec z r = k t ⬝ᵥ z := by simp only [Matrix.mulVec, dotProduct, G, hr]
      rw [hmv, hz t]; linarith
  | inr t =>
      have hmv : G.mulVec z r = -(k t ⬝ᵥ z) := by
        simp only [Matrix.mulVec, dotProduct, G, hr, neg_mul, Finset.sum_neg_distrib]
      rw [hmv, hz t]; linarith

/-- Conflicting-context Farkas no-interpolator obstruction. -/
theorem conflicting_context_no_interpolator {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ) (α : Fin m → ℝ)
    (hker : ∑ t : Fin m, α t • k t = 0) (hconf : ∑ t : Fin m, α t • v t ≠ 0) :
    ¬ ∃ S : Matrix (Fin dv) (Fin dk) ℝ, IsInterpolator k v S := by
  have hex : ∃ i : Fin dv, ∑ t : Fin m, α t * v t i ≠ 0 := by
    by_contra hall; push Not at hall
    exact hconf (funext fun i => by simpa [Finset.sum_apply, Pi.smul_apply, smul_eq_mul] using hall i)
  rcases hex with ⟨i0, hi0⟩
  rintro ⟨S, hS⟩
  have hrow : ∃ z : Fin dk → ℝ, ∀ t : Fin m, k t ⬝ᵥ z = v t i0 :=
    ⟨S i0, fun t => by rw [dotProduct_comm]; exact congrFun (hS t) i0⟩
  rcases lt_or_gt_of_ne hi0 with hlt | hgt
  · exact conflicting_context_row_farkas_rect k (fun t => v t i0) (fun t => -α t)
      (by simp only [neg_smul, Finset.sum_neg_distrib, hker, neg_zero])
      (by simp only [neg_mul, Finset.sum_neg_distrib]; linarith) hrow
  · exact conflicting_context_row_farkas_rect k (fun t => v t i0) α hker hgt hrow

/-- Sharp quantitative irreducible ICL conflict-error lower bound. -/
theorem conflicting_context_residual_lower_bound {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ) (α : Fin m → ℝ)
    (hker : ∑ t : Fin m, α t • k t = 0) (S : Matrix (Fin dv) (Fin dk) ℝ) :
    ((∑ t : Fin m, α t • v t) ⬝ᵥ (∑ t : Fin m, α t • v t)) ≤
      (∑ t : Fin m, (α t) ^ 2) *
        (∑ t : Fin m, (S.mulVec (k t) - v t) ⬝ᵥ (S.mulVec (k t) - v t)) := by
  have hS_zero : ∀ i : Fin dv, ∑ t : Fin m, α t * (S.mulVec (k t) i) = 0 := fun i => by
    calc ∑ t : Fin m, α t * (S.mulVec (k t) i)
        = ∑ t : Fin m, ∑ j : Fin dk, S i j * (α t * k t j) :=
          Finset.sum_congr rfl fun t _ => by
            simp only [Matrix.mulVec, dotProduct, Finset.mul_sum]
            exact Finset.sum_congr rfl fun _ _ => by ring
      _ = ∑ j : Fin dk, ∑ t : Fin m, S i j * (α t * k t j) := Finset.sum_comm
      _ = ∑ j : Fin dk, S i j * (∑ t : Fin m, α t * k t j) :=
          Finset.sum_congr rfl fun _ _ => (Finset.mul_sum _ _ _).symm
      _ = 0 := Finset.sum_eq_zero fun j _ => by
          have hj := congrFun hker j
          simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul, Pi.zero_apply] at hj
          rw [hj, mul_zero]
  have hlhs : ((∑ t : Fin m, α t • v t) ⬝ᵥ (∑ t : Fin m, α t • v t)) =
      ∑ i : Fin dv, (∑ t : Fin m, α t * v t i) ^ 2 := by
    simp only [dotProduct, Finset.sum_apply, Pi.smul_apply, smul_eq_mul, sq]
  have hrhs : ∑ t : Fin m, (S.mulVec (k t) - v t) ⬝ᵥ (S.mulVec (k t) - v t) =
      ∑ i : Fin dv, ∑ t : Fin m, (S.mulVec (k t) i - v t i) ^ 2 := by
    calc ∑ t : Fin m, (S.mulVec (k t) - v t) ⬝ᵥ (S.mulVec (k t) - v t)
        = ∑ t : Fin m, ∑ i : Fin dv, (S.mulVec (k t) i - v t i) ^ 2 :=
          Finset.sum_congr rfl fun _ _ => by simp only [dotProduct, Pi.sub_apply, sq]
      _ = ∑ i : Fin dv, ∑ t : Fin m, (S.mulVec (k t) i - v t i) ^ 2 := Finset.sum_comm
  rw [hlhs, hrhs, Finset.mul_sum]
  refine Finset.sum_le_sum fun i _ => ?_
  have heq : ∑ t : Fin m, α t * (S.mulVec (k t) i - v t i) = -(∑ t : Fin m, α t * v t i) := by
    have hsub : ∑ t : Fin m, α t * (S.mulVec (k t) i - v t i) =
        (∑ t : Fin m, α t * S.mulVec (k t) i) - ∑ t : Fin m, α t * v t i := by
      rw [← Finset.sum_sub_distrib]; exact Finset.sum_congr rfl fun _ _ => by ring
    rw [hsub, hS_zero i, zero_sub]
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ α (fun t => S.mulVec (k t) i - v t i)
  rwa [heq, neg_sq] at hcs

/-- Strict positive uneliminable recall-error floor for every matrix `S` on conflicting context. -/
theorem conflicting_context_residual_floor_pos {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ) (α : Fin m → ℝ)
    (hker : ∑ t : Fin m, α t • k t = 0) (hconf : ∑ t : Fin m, α t • v t ≠ 0)
    (S : Matrix (Fin dv) (Fin dk) ℝ) :
    0 < ((∑ t : Fin m, α t • v t) ⬝ᵥ (∑ t : Fin m, α t • v t)) / (∑ t : Fin m, (α t) ^ 2) ∧
      ((∑ t : Fin m, α t • v t) ⬝ᵥ (∑ t : Fin m, α t • v t)) / (∑ t : Fin m, (α t) ^ 2) ≤
        ∑ t : Fin m, (S.mulVec (k t) - v t) ⬝ᵥ (S.mulVec (k t) - v t) := by
  have hα_pos : 0 < ∑ t : Fin m, (α t) ^ 2 :=
    lt_of_le_of_ne (Finset.sum_nonneg fun t _ => sq_nonneg (α t)) fun heq => hconf (by
      have hall : ∀ t : Fin m, α t = 0 := fun t => sq_eq_zero_iff.mp
        ((Finset.sum_eq_zero_iff_of_nonneg fun _ _ => sq_nonneg _).mp heq.symm t (Finset.mem_univ t))
      simp [hall])
  have hnum_pos : 0 < (∑ t : Fin m, α t • v t) ⬝ᵥ (∑ t : Fin m, α t • v t) :=
    lt_of_le_of_ne (Finset.sum_nonneg fun (i : Fin dv) _ => mul_self_nonneg _) fun heq =>
      hconf (funext fun i => mul_self_eq_zero.mp
        ((Finset.sum_eq_zero_iff_of_nonneg fun (i' : Fin dv) _ =>
          mul_self_nonneg ((∑ t : Fin m, α t • v t) i')).mp heq.symm i (Finset.mem_univ i)))
  refine ⟨div_pos hnum_pos hα_pos, ?_⟩
  rw [div_le_iff₀ hα_pos, mul_comm]
  exact conflicting_context_residual_lower_bound k v α hker S

end MultiStepAndFarkas

/-! ============================================================================
    PART IV: 1-PASS RECENCY–CROSSTALK ENVELOPE & DOUBLY-EXPONENTIAL
             NEWTON–SCHULZ KEY WHITENING
    ============================================================================ -/

section RecencyCrosstalk

/-- Prefix state `S_n` after the first `n` steps of a 1-pass `β = 1` DeltaNet sweep over `(k, v)`
starting from `S₀`. For `n ≥ m`, the state remains frozen at `S_m = deltaKaczmarzPass k v S₀`. -/
def deltaKaczmarzPrefix {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ) (v : Fin m → Fin dv → ℝ)
    (S₀ : Matrix (Fin dv) (Fin dk) ℝ) : ℕ → Matrix (Fin dv) (Fin dk) ℝ
  | 0 => S₀
  | n + 1 =>
      if h : n < m then
        deltaKaczmarzStep 1 (k ⟨n, h⟩) (v ⟨n, h⟩) (deltaKaczmarzPrefix k v S₀ n)
      else
        deltaKaczmarzPrefix k v S₀ n

theorem deltaKaczmarzPrefix_eq_take_foldl {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ) (S₀ : Matrix (Fin dv) (Fin dk) ℝ) {n : ℕ} (hn : n ≤ m) :
    deltaKaczmarzPrefix k v S₀ n =
      ((List.finRange m).take n).foldl (fun S t => deltaKaczmarzStep 1 (k t) (v t) S) S₀ := by
  induction n with
  | zero => simp [deltaKaczmarzPrefix]
  | succ n ih =>
      have hlt : n < m := Nat.lt_of_succ_le hn
      have hlen : n < (List.finRange m).length := by simpa using hlt
      rw [deltaKaczmarzPrefix, dif_pos hlt, List.take_succ_eq_append_getElem hlen,
        List.foldl_append, List.foldl_cons, List.foldl_nil, ← ih (Nat.le_of_lt hlt)]
      simp

theorem deltaKaczmarzPrefix_full {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ) (S₀ : Matrix (Fin dv) (Fin dk) ℝ) :
    deltaKaczmarzPrefix k v S₀ m = deltaKaczmarzPass k v S₀ := by
  rw [deltaKaczmarzPrefix_eq_take_foldl k v S₀ le_rfl]
  unfold deltaKaczmarzPass
  rw [show (List.finRange m).take m = List.finRange m by simp]

theorem deltaKaczmarzStep_one_mulVec {dv dk : ℕ} (k q : Fin dk → ℝ) (v : Fin dv → ℝ)
    (S : Matrix (Fin dv) (Fin dk) ℝ) :
    (deltaKaczmarzStep 1 k v S).mulVec q = S.mulVec q - (k ⬝ᵥ q) • (S.mulVec k - v) := by
  ext i
  simp only [deltaKaczmarzStep, one_smul, Matrix.add_mulVec, vecMulVec_mulVec_eq,
    Pi.add_apply, Pi.sub_apply, Pi.smul_apply, smul_eq_mul]
  ring

theorem deltaKaczmarzStep_unit_exact_write {dv dk : ℕ} (k : Fin dk → ℝ) (v : Fin dv → ℝ)
    (S : Matrix (Fin dv) (Fin dk) ℝ) (hk : k ⬝ᵥ k = 1) :
    (deltaKaczmarzStep 1 k v S).mulVec k = v := by
  rw [deltaKaczmarzStep_one_mulVec, hk, one_smul]
  ext i
  simp

theorem deltaKaczmarzPrefix_step_error_action {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ) (S₀ S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hstar : IsInterpolator k v S_star) (s : Fin m) (q : Fin dk → ℝ) :
    (deltaKaczmarzPrefix k v S₀ (s.val + 1) - S_star).mulVec q =
      (deltaKaczmarzPrefix k v S₀ s.val - S_star).mulVec q -
        (k s ⬝ᵥ q) • ((deltaKaczmarzPrefix k v S₀ s.val - S_star).mulVec (k s)) := by
  have hstep : deltaKaczmarzPrefix k v S₀ (s.val + 1) =
      deltaKaczmarzStep 1 (k s) (v s) (deltaKaczmarzPrefix k v S₀ s.val) := by
    rw [deltaKaczmarzPrefix, dif_pos s.isLt]
  rw [hstep, deltaKaczmarzStep_error_recurrence 1 (k s) (v s) _ S_star (hstar s),
    one_smul, Matrix.mul_sub, Matrix.mul_one, Matrix.sub_mulVec, ← Matrix.mulVec_mulVec,
    vecMulVec_mulVec_eq, Matrix.mulVec_smul]

private lemma filter_lt_succ_eq_insert {m n : ℕ} (hn : n < m) (t : Fin m) (ht : t.val < n) :
    Finset.univ.filter (fun s : Fin m => t < s ∧ s.val < n + 1) =
      insert ⟨n, hn⟩ (Finset.univ.filter (fun s : Fin m => t < s ∧ s.val < n)) := by
  ext s
  simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_insert, Fin.lt_def]
  constructor
  · rintro ⟨hts, hsn⟩
    rcases Nat.lt_succ_iff_lt_or_eq.mp hsn with hlt | heq
    · exact Or.inr ⟨hts, hlt⟩
    · exact Or.inl (Fin.ext heq)
  · rintro (rfl | ⟨hts, hlt⟩)
    · exact ⟨ht, Nat.lt_succ_self n⟩
    · exact ⟨hts, Nat.lt_succ_of_lt hlt⟩

private lemma deltaKaczmarzPrefix_crosstalk_from {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ) (S₀ : Matrix (Fin dv) (Fin dk) ℝ) (t : Fin m)
    (hkt : k t ⬝ᵥ k t = 1) :
    ∀ n : ℕ, t.val + 1 ≤ n → n ≤ m →
      (deltaKaczmarzPrefix k v S₀ n).mulVec (k t) - v t =
        - ∑ s ∈ Finset.univ.filter (fun s : Fin m => t < s ∧ s.val < n),
            (k s ⬝ᵥ k t) • ((deltaKaczmarzPrefix k v S₀ s.val).mulVec (k s) - v s) := by
  intro n hlow hhigh
  induction n with
  | zero => exact absurd hlow (Nat.not_succ_le_zero t.val)
  | succ n ih =>
      rcases Nat.eq_or_lt_of_le hlow with heq | hlt
      · have hnt : n = t.val := Nat.succ.inj heq.symm
        subst hnt
        have hstep : deltaKaczmarzPrefix k v S₀ (t.val + 1) =
            deltaKaczmarzStep 1 (k t) (v t) (deltaKaczmarzPrefix k v S₀ t.val) := by
          rw [deltaKaczmarzPrefix, dif_pos t.isLt]
        have hempty : Finset.univ.filter (fun s : Fin m => t < s ∧ s.val < t.val + 1) = ∅ := by
          ext s
          simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.notMem_empty,
            iff_false, Fin.lt_def]
          omega
        rw [hstep, deltaKaczmarzStep_unit_exact_write (k t) (v t) _ hkt, sub_self, hempty,
          Finset.sum_empty, neg_zero]
      · have hlow' : t.val + 1 ≤ n := Nat.lt_succ_iff.mp hlt
        have hn_lt : n < m := Nat.lt_of_succ_le hhigh
        have ht_lt : t.val < n := Nat.lt_of_succ_le hlow'
        have hstep : deltaKaczmarzPrefix k v S₀ (n + 1) =
            deltaKaczmarzStep 1 (k ⟨n, hn_lt⟩) (v ⟨n, hn_lt⟩) (deltaKaczmarzPrefix k v S₀ n) := by
          rw [deltaKaczmarzPrefix, dif_pos hn_lt]
        have hnotmem : (⟨n, hn_lt⟩ : Fin m) ∉
            Finset.univ.filter (fun s : Fin m => t < s ∧ s.val < n) := by
          simp
        rw [hstep, deltaKaczmarzStep_one_mulVec,
          show (deltaKaczmarzPrefix k v S₀ n).mulVec (k t) -
              (k ⟨n, hn_lt⟩ ⬝ᵥ k t) •
                ((deltaKaczmarzPrefix k v S₀ n).mulVec (k ⟨n, hn_lt⟩) - v ⟨n, hn_lt⟩) - v t =
            ((deltaKaczmarzPrefix k v S₀ n).mulVec (k t) - v t) -
              (k ⟨n, hn_lt⟩ ⬝ᵥ k t) •
                ((deltaKaczmarzPrefix k v S₀ n).mulVec (k ⟨n, hn_lt⟩) - v ⟨n, hn_lt⟩) by abel,
          ih hlow' (Nat.le_of_lt hn_lt), filter_lt_succ_eq_insert hn_lt t ht_lt,
          Finset.sum_insert hnotmem]
        abel

/-- **Exact 1-Pass Recency–Crosstalk Vector Identity:**
`(deltaKaczmarzPass k v S₀) *ᵥ k_t - v_t = - ∑_{s > t} (k_s ⬝ᵥ k_t) • (S_s *ᵥ k_s - v_s)`. -/
theorem deltaKaczmarzPass_recency_crosstalk_identity {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ) (S₀ : Matrix (Fin dv) (Fin dk) ℝ) (t : Fin m)
    (hkt : k t ⬝ᵥ k t = 1) :
    (deltaKaczmarzPass k v S₀).mulVec (k t) - v t =
      - ∑ s ∈ Finset.univ.filter (fun s : Fin m => t < s),
          (k s ⬝ᵥ k t) • ((deltaKaczmarzPrefix k v S₀ s.val).mulVec (k s) - v s) := by
  rw [← deltaKaczmarzPrefix_full k v S₀]
  have h := deltaKaczmarzPrefix_crosstalk_from k v S₀ t hkt m t.isLt le_rfl
  have hfilt : Finset.univ.filter (fun s : Fin m => t < s ∧ s.val < m) =
      Finset.univ.filter (fun s : Fin m => t < s) := by
    ext s
    simp
  rwa [hfilt] at h

theorem deltaKaczmarzPass_recency_crosstalk_error_identity {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ) (S₀ S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hstar : IsInterpolator k v S_star) (t : Fin m) (hkt : k t ⬝ᵥ k t = 1) :
    (deltaKaczmarzPass k v S₀ - S_star).mulVec (k t) =
      - ∑ s ∈ Finset.univ.filter (fun s : Fin m => t < s),
          (k s ⬝ᵥ k t) • ((deltaKaczmarzPrefix k v S₀ s.val - S_star).mulVec (k s)) := by
  have h := deltaKaczmarzPass_recency_crosstalk_identity k v S₀ t hkt
  rw [Matrix.sub_mulVec, hstar t, h]
  congr 1
  refine Finset.sum_congr rfl fun s _ => ?_
  rw [Matrix.sub_mulVec, hstar s]

/-- Exact final-key recall (`t = m - 1`) after 1 pass at `β = 1`, even under arbitrary crosstalk. -/
theorem deltaKaczmarzPass_final_key_exact_recall {dv dk m : ℕ} (hm : 0 < m)
    (k : Fin m → Fin dk → ℝ) (v : Fin m → Fin dv → ℝ) (S₀ : Matrix (Fin dv) (Fin dk) ℝ)
    (hk : k ⟨m - 1, Nat.sub_lt hm Nat.one_pos⟩ ⬝ᵥ k ⟨m - 1, Nat.sub_lt hm Nat.one_pos⟩ = 1) :
    (deltaKaczmarzPass k v S₀).mulVec (k ⟨m - 1, Nat.sub_lt hm Nat.one_pos⟩) =
      v ⟨m - 1, Nat.sub_lt hm Nat.one_pos⟩ := by
  have h := deltaKaczmarzPass_recency_crosstalk_identity k v S₀
    ⟨m - 1, Nat.sub_lt hm Nat.one_pos⟩ hk
  have hempty : Finset.univ.filter (fun s : Fin m => (⟨m - 1, Nat.sub_lt hm Nat.one_pos⟩ : Fin m) < s) = ∅ := by
    ext s
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.notMem_empty,
      iff_false, Fin.lt_def]
    omega
  rw [hempty, Finset.sum_empty, neg_zero] at h
  exact sub_eq_zero.mp h

end RecencyCrosstalk

section CoherenceForgettingEnvelope

theorem deltaKaczmarzPrefix_energy_telescope {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ) (S₀ S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hk : ∀ s : Fin m, k s ⬝ᵥ k s = 1) (hstar : IsInterpolator k v S_star)
    {n : ℕ} (hn : n ≤ m) :
    frobNormSq (deltaKaczmarzPrefix k v S₀ n - S_star) +
        ∑ s ∈ Finset.univ.filter (fun s : Fin m => s.val < n),
          ((deltaKaczmarzPrefix k v S₀ s.val).mulVec (k s) - v s) ⬝ᵥ
            ((deltaKaczmarzPrefix k v S₀ s.val).mulVec (k s) - v s) =
      frobNormSq (S₀ - S_star) := by
  rcases Nat.eq_zero_or_pos m with rfl | hm
  · have hn0 : n = 0 := Nat.eq_zero_of_le_zero hn
    subst hn0
    simp [deltaKaczmarzPrefix]
  · let t0 : Fin m := ⟨0, hm⟩
    let kExt : ℕ → Fin dk → ℝ := fun j => if h : j < m then k ⟨j, h⟩ else k t0
    let vExt : ℕ → Fin dv → ℝ := fun j => if h : j < m then v ⟨j, h⟩ else v t0
    have hkExt : ∀ j : ℕ, kExt j ⬝ᵥ kExt j = 1 := fun j => by
      dsimp only [kExt]; split_ifs with h
      · exact hk ⟨j, h⟩
      · exact hk t0
    have hstarExt : ∀ j : ℕ, S_star.mulVec (kExt j) = vExt j := fun j => by
      dsimp only [kExt, vExt]; split_ifs with h
      · exact hstar ⟨j, h⟩
      · exact hstar t0
    have hagree : ∀ j : ℕ, j ≤ m →
        deltaKaczmarzSeq (fun _ => 1) kExt vExt S₀ j = deltaKaczmarzPrefix k v S₀ j := by
      intro j hj
      induction j with
      | zero => rfl
      | succ j ih =>
          have hjlt : j < m := Nat.lt_of_succ_le hj
          rw [deltaKaczmarzSeq, deltaKaczmarzPrefix, dif_pos hjlt, ih (Nat.le_of_lt hjlt)]
          simp [kExt, vExt, hjlt]
    have htel := deltaKaczmarzSeq_energy_telescope (fun _ => 1) kExt vExt S₀ S_star hkExt hstarExt n
    rw [hagree n hn] at htel
    have hsum : (∑ j ∈ Finset.range n,
          (1 : ℝ) * (2 - 1) *
            (((deltaKaczmarzSeq (fun _ => 1) kExt vExt S₀ j).mulVec (kExt j) - vExt j) ⬝ᵥ
              ((deltaKaczmarzSeq (fun _ => 1) kExt vExt S₀ j).mulVec (kExt j) - vExt j))) =
        ∑ s ∈ Finset.univ.filter (fun s : Fin m => s.val < n),
          ((deltaKaczmarzPrefix k v S₀ s.val).mulVec (k s) - v s) ⬝ᵥ
            ((deltaKaczmarzPrefix k v S₀ s.val).mulVec (k s) - v s) := by
      refine Finset.sum_nbij'
        (fun j => if h : j < m then ⟨j, h⟩ else t0)
        (fun s => s.val)
        (fun j hj => by
          have hjlt : j < n := Finset.mem_range.mp hj
          have hjm : j < m := Nat.lt_of_lt_of_le hjlt hn
          simp [hjm, hjlt])
        (fun s hs => Finset.mem_range.mpr (Finset.mem_filter.mp hs).2)
        (fun j hj => by
          have hjm : j < m := Nat.lt_of_lt_of_le (Finset.mem_range.mp hj) hn
          simp [hjm])
        (fun s _ => by simp [s.isLt])
        (fun j hj => by
          have hjm : j < m := Nat.lt_of_lt_of_le (Finset.mem_range.mp hj) hn
          rw [hagree j (Nat.le_of_lt hjm)]
          simp only [kExt, vExt, dif_pos hjm]
          norm_num)
    rw [hsum] at htel
    exact htel

private lemma tail_residual_sum_eq_energy_drop {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ) (S₀ S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hk : ∀ s : Fin m, k s ⬝ᵥ k s = 1) (hstar : IsInterpolator k v S_star) (t : Fin m) :
    (∑ s ∈ Finset.univ.filter (fun s : Fin m => t < s),
        ((deltaKaczmarzPrefix k v S₀ s.val).mulVec (k s) - v s) ⬝ᵥ
          ((deltaKaczmarzPrefix k v S₀ s.val).mulVec (k s) - v s)) =
      frobNormSq (deltaKaczmarzPrefix k v S₀ (t.val + 1) - S_star) -
        frobNormSq (deltaKaczmarzPass k v S₀ - S_star) := by
  have hfull := deltaKaczmarzPrefix_energy_telescope k v S₀ S_star hk hstar le_rfl
  have hpre := deltaKaczmarzPrefix_energy_telescope k v S₀ S_star hk hstar t.isLt
  rw [deltaKaczmarzPrefix_full] at hfull
  have hsplit : Finset.univ.filter (fun s : Fin m => s.val < m) =
      Finset.univ.filter (fun s : Fin m => s.val < t.val + 1) ∪
        Finset.univ.filter (fun s : Fin m => t < s) := by
    ext s
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_union, Fin.lt_def]
    have hs : s.val < m := s.isLt
    omega
  have hdisj : Disjoint
      (Finset.univ.filter (fun s : Fin m => s.val < t.val + 1))
      (Finset.univ.filter (fun s : Fin m => t < s)) := by
    rw [Finset.disjoint_left]
    intro s hs1 hs2
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, Fin.lt_def] at hs1 hs2
    omega
  rw [hsplit, Finset.sum_union hdisj] at hfull
  linarith

theorem deltaKaczmarzPass_tail_energy_envelope {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ) (S₀ S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hk : ∀ s : Fin m, k s ⬝ᵥ k s = 1) (hstar : IsInterpolator k v S_star) (t : Fin m) :
    ((deltaKaczmarzPass k v S₀).mulVec (k t) - v t) ⬝ᵥ
        ((deltaKaczmarzPass k v S₀).mulVec (k t) - v t) ≤
      (∑ s ∈ Finset.univ.filter (fun s : Fin m => t < s), (k s ⬝ᵥ k t) ^ 2) *
        (frobNormSq (deltaKaczmarzPrefix k v S₀ (t.val + 1) - S_star) -
          frobNormSq (deltaKaczmarzPass k v S₀ - S_star)) := by
  let Ft := Finset.univ.filter (fun s : Fin m => t < s)
  let r : Fin m → Fin dv → ℝ := fun s => (deltaKaczmarzPrefix k v S₀ s.val).mulVec (k s) - v s
  have hid := deltaKaczmarzPass_recency_crosstalk_identity k v S₀ t (hk t)
  have hcoord : ∀ i : Fin dv,
      ((deltaKaczmarzPass k v S₀).mulVec (k t) - v t) i ^ 2 ≤
        (∑ s ∈ Ft, (k s ⬝ᵥ k t) ^ 2) * (∑ s ∈ Ft, (r s i) ^ 2) := fun i => by
    have hi : ((deltaKaczmarzPass k v S₀).mulVec (k t) - v t) i =
        - ∑ s ∈ Ft, (k s ⬝ᵥ k t) * r s i := by
      simpa [Ft, r, Finset.sum_apply, Pi.smul_apply, smul_eq_mul] using congrFun hid i
    rw [hi, neg_sq]
    exact Finset.sum_mul_sq_le_sq_mul_sq Ft (fun s => k s ⬝ᵥ k t) (fun s => r s i)
  have hsum : ((deltaKaczmarzPass k v S₀).mulVec (k t) - v t) ⬝ᵥ
        ((deltaKaczmarzPass k v S₀).mulVec (k t) - v t) ≤
      (∑ s ∈ Ft, (k s ⬝ᵥ k t) ^ 2) * (∑ s ∈ Ft, r s ⬝ᵥ r s) := by
    calc ((deltaKaczmarzPass k v S₀).mulVec (k t) - v t) ⬝ᵥ
            ((deltaKaczmarzPass k v S₀).mulVec (k t) - v t)
        = ∑ i : Fin dv, ((deltaKaczmarzPass k v S₀).mulVec (k t) - v t) i ^ 2 := by
            simp only [dotProduct, sq]
      _ ≤ ∑ i : Fin dv, (∑ s ∈ Ft, (k s ⬝ᵥ k t) ^ 2) * (∑ s ∈ Ft, (r s i) ^ 2) :=
            Finset.sum_le_sum fun i _ => hcoord i
      _ = (∑ s ∈ Ft, (k s ⬝ᵥ k t) ^ 2) * ∑ i : Fin dv, ∑ s ∈ Ft, (r s i) ^ 2 := by
            rw [← Finset.mul_sum]
      _ = (∑ s ∈ Ft, (k s ⬝ᵥ k t) ^ 2) * ∑ s ∈ Ft, r s ⬝ᵥ r s := by
            congr 1
            rw [Finset.sum_comm]
            exact Finset.sum_congr rfl fun s _ => by simp only [dotProduct, sq]
  rw [← tail_residual_sum_eq_energy_drop k v S₀ S_star hk hstar t]
  exact hsum

theorem deltaKaczmarzPass_recency_crosstalk_energy_envelope {dv dk m : ℕ}
    (k : Fin m → Fin dk → ℝ) (v : Fin m → Fin dv → ℝ) (S₀ S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hk : ∀ s : Fin m, k s ⬝ᵥ k s = 1) (hstar : IsInterpolator k v S_star) (t : Fin m) :
    ((deltaKaczmarzPass k v S₀).mulVec (k t) - v t) ⬝ᵥ
        ((deltaKaczmarzPass k v S₀).mulVec (k t) - v t) ≤
      (∑ s ∈ Finset.univ.filter (fun s : Fin m => t < s), (k s ⬝ᵥ k t) ^ 2) *
        (frobNormSq (S₀ - S_star) - frobNormSq (deltaKaczmarzPass k v S₀ - S_star)) := by
  have htail := deltaKaczmarzPass_tail_energy_envelope k v S₀ S_star hk hstar t
  have hpre := deltaKaczmarzPrefix_energy_telescope k v S₀ S_star hk hstar t.isLt
  have hpre_nn : 0 ≤ ∑ s ∈ Finset.univ.filter (fun s : Fin m => s.val < t.val + 1),
      ((deltaKaczmarzPrefix k v S₀ s.val).mulVec (k s) - v s) ⬝ᵥ
        ((deltaKaczmarzPrefix k v S₀ s.val).mulVec (k s) - v s) :=
    Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => mul_self_nonneg _
  have hmono : frobNormSq (deltaKaczmarzPrefix k v S₀ (t.val + 1) - S_star) ≤
      frobNormSq (S₀ - S_star) := by linarith
  have hw_nn : 0 ≤ ∑ s ∈ Finset.univ.filter (fun s : Fin m => t < s), (k s ⬝ᵥ k t) ^ 2 :=
    Finset.sum_nonneg fun _ _ => sq_nonneg _
  exact htail.trans (mul_le_mul_of_nonneg_left (by linarith) hw_nn)

private lemma filter_gt_card_cast {m : ℕ} (t : Fin m) :
    ((Finset.univ.filter (fun s : Fin m => t < s)).card : ℝ) = (m : ℝ) - 1 - (t.val : ℝ) := by
  have hcard : (Finset.univ.filter (fun s : Fin m => t < s)).card = m - 1 - t.val := by
    have hbij : (Finset.univ.filter (fun s : Fin m => t < s)).card =
        (Finset.Ico (t.val + 1) m).card := by
      refine Finset.card_nbij'
        (fun s => s.val)
        (fun j => if h : j < m then ⟨j, h⟩ else t)
        (fun s hs => by
          have hts : t.val < s.val := Fin.lt_def.mp (Finset.mem_filter.mp hs).2
          exact Finset.mem_Ico.mpr ⟨hts, s.isLt⟩)
        (fun j hj => by
          rcases Finset.mem_Ico.mp hj with ⟨h1, h2⟩
          dsimp only
          rw [dif_pos h2, Finset.mem_coe, Finset.mem_filter]
          exact ⟨Finset.mem_univ _, h1⟩)
        (fun s _ => by simp [s.isLt])
        (fun j hj => by
          have h2 : j < m := (Finset.mem_Ico.mp hj).2
          simp [h2])
    rw [hbij, Nat.card_Ico]
    omega
  rw [hcard]
  have hle : t.val + 1 ≤ m := t.isLt
  have hnat : m - 1 - t.val + (t.val + 1) = m := by omega
  have hcast : ((m - 1 - t.val : ℕ) : ℝ) + ((t.val : ℝ) + 1) = (m : ℝ) := by
    exact_mod_cast hnat
  linarith

/-- Recency-graded coherence forgetting envelope:
`‖(deltaKaczmarzPass k v S₀) k_t - v_t‖₂² ≤ μ² * (m - 1 - t) * ‖S₀ - S*‖_F²`. -/
theorem deltaKaczmarzPass_coherence_forgetting_envelope {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ) (S₀ S_star : Matrix (Fin dv) (Fin dk) ℝ) (μ : ℝ)
    (hk : ∀ s : Fin m, k s ⬝ᵥ k s = 1)
    (hcoh : ∀ a b : Fin m, a ≠ b → |k a ⬝ᵥ k b| ≤ μ)
    (hstar : IsInterpolator k v S_star) (t : Fin m) :
    ((deltaKaczmarzPass k v S₀).mulVec (k t) - v t) ⬝ᵥ
        ((deltaKaczmarzPass k v S₀).mulVec (k t) - v t) ≤
      μ ^ 2 * ((m : ℝ) - 1 - (t.val : ℝ)) * frobNormSq (S₀ - S_star) := by
  have henv := deltaKaczmarzPass_recency_crosstalk_energy_envelope k v S₀ S_star hk hstar t
  have hgram_le : (∑ s ∈ Finset.univ.filter (fun s : Fin m => t < s), (k s ⬝ᵥ k t) ^ 2) ≤
      μ ^ 2 * ((m : ℝ) - 1 - (t.val : ℝ)) := by
    calc (∑ s ∈ Finset.univ.filter (fun s : Fin m => t < s), (k s ⬝ᵥ k t) ^ 2)
        ≤ ∑ _s ∈ Finset.univ.filter (fun s : Fin m => t < s), μ ^ 2 := by
            refine Finset.sum_le_sum fun s hs => ?_
            have hne : s ≠ t := ne_of_gt (Finset.mem_filter.mp hs).2
            have habs : |k s ⬝ᵥ k t| ≤ μ := hcoh s t hne
            have hsq := pow_le_pow_left₀ (abs_nonneg _) habs 2
            rwa [sq_abs] at hsq
      _ = ((Finset.univ.filter (fun s : Fin m => t < s)).card : ℝ) * μ ^ 2 := by
            simp [nsmul_eq_mul]
      _ = μ ^ 2 * ((m : ℝ) - 1 - (t.val : ℝ)) := by rw [filter_gt_card_cast t]; ring
  have hdrop_le : frobNormSq (S₀ - S_star) - frobNormSq (deltaKaczmarzPass k v S₀ - S_star) ≤
      frobNormSq (S₀ - S_star) := by
    linarith [frobNormSq_nonneg (deltaKaczmarzPass k v S₀ - S_star)]
  have hdrop_nn : 0 ≤ frobNormSq (S₀ - S_star) - frobNormSq (deltaKaczmarzPass k v S₀ - S_star) := by
    have hfull := deltaKaczmarzPrefix_energy_telescope k v S₀ S_star hk hstar le_rfl
    rw [deltaKaczmarzPrefix_full] at hfull
    have hsum_nn : 0 ≤ ∑ s ∈ Finset.univ.filter (fun s : Fin m => s.val < m),
        ((deltaKaczmarzPrefix k v S₀ s.val).mulVec (k s) - v s) ⬝ᵥ
          ((deltaKaczmarzPrefix k v S₀ s.val).mulVec (k s) - v s) :=
      Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => mul_self_nonneg _
    linarith
  have hcard_nn : 0 ≤ (m : ℝ) - 1 - (t.val : ℝ) := by
    rw [← filter_gt_card_cast t]
    exact Nat.cast_nonneg _
  calc ((deltaKaczmarzPass k v S₀).mulVec (k t) - v t) ⬝ᵥ
          ((deltaKaczmarzPass k v S₀).mulVec (k t) - v t)
      ≤ (∑ s ∈ Finset.univ.filter (fun s : Fin m => t < s), (k s ⬝ᵥ k t) ^ 2) *
          (frobNormSq (S₀ - S_star) - frobNormSq (deltaKaczmarzPass k v S₀ - S_star)) := henv
    _ ≤ (μ ^ 2 * ((m : ℝ) - 1 - (t.val : ℝ))) *
          (frobNormSq (S₀ - S_star) - frobNormSq (deltaKaczmarzPass k v S₀ - S_star)) :=
          mul_le_mul_of_nonneg_right hgram_le hdrop_nn
    _ ≤ (μ ^ 2 * ((m : ℝ) - 1 - (t.val : ℝ))) * frobNormSq (S₀ - S_star) :=
          mul_le_mul_of_nonneg_left hdrop_le (mul_nonneg (sq_nonneg μ) hcard_nn)

theorem deltaKaczmarzPass_zero_coherence_recall {dv dk m : ℕ} (k : Fin m → Fin dk → ℝ)
    (v : Fin m → Fin dv → ℝ) (S₀ : Matrix (Fin dv) (Fin dk) ℝ)
    (hk : ∀ s : Fin m, k s ⬝ᵥ k s = 1)
    (hcoh : ∀ a b : Fin m, a ≠ b → |k a ⬝ᵥ k b| ≤ 0) :
    IsInterpolator k v (deltaKaczmarzPass k v S₀) := by
  intro t
  have hid := deltaKaczmarzPass_recency_crosstalk_identity k v S₀ t (hk t)
  have hzero : ∑ s ∈ Finset.univ.filter (fun s : Fin m => t < s),
      (k s ⬝ᵥ k t) • ((deltaKaczmarzPrefix k v S₀ s.val).mulVec (k s) - v s) = 0 := by
    refine Finset.sum_eq_zero fun s hs => ?_
    have hne : s ≠ t := ne_of_gt (Finset.mem_filter.mp hs).2
    have hdot : k s ⬝ᵥ k t = 0 := abs_nonpos_iff.mp (hcoh s t hne)
    rw [hdot, zero_smul]
  rw [hzero, neg_zero] at hid
  exact sub_eq_zero.mp hid

/-- Exact `m = 2` sharpness witness attaining equality in the energy-crosstalk envelope. -/
theorem deltaKaczmarzPass_crosstalk_envelope_sharp_two_keys (c s : ℝ)
    (hcs : c ^ 2 + s ^ 2 = 1) (hs : s ≠ 0) :
    let k : Fin 2 → Fin 2 → ℝ := fun t j =>
      if t = 0 then (if j = 0 then 1 else 0) else (if j = 0 then c else s)
    let v : Fin 2 → Fin 1 → ℝ := fun t _ => if t = 0 then 0 else 1
    let S_star : Matrix (Fin 1) (Fin 2) ℝ := fun _ j => if j = 0 then 0 else s⁻¹
    ((deltaKaczmarzPass k v 0).mulVec (k 0) - v 0) ⬝ᵥ
        ((deltaKaczmarzPass k v 0).mulVec (k 0) - v 0) =
      (∑ j ∈ Finset.univ.filter (fun j : Fin 2 => (0 : Fin 2) < j), (k j ⬝ᵥ k 0) ^ 2) *
        (frobNormSq (0 - S_star) - frobNormSq (deltaKaczmarzPass k v 0 - S_star)) := by
  intro k v S_star
  have hpass : deltaKaczmarzPass k v 0 = Matrix.vecMulVec (v 1) (k 1) := by
    unfold deltaKaczmarzPass
    have hfr : List.finRange 2 = [(0 : Fin 2), (1 : Fin 2)] := rfl
    rw [hfr, List.foldl_cons, List.foldl_cons, List.foldl_nil]
    have h0 : deltaKaczmarzStep 1 (k 0) (v 0) 0 = 0 := by
      ext i j; simp [deltaKaczmarzStep, v, Matrix.vecMulVec_apply]
    rw [h0]
    ext i j
    simp [deltaKaczmarzStep]
  have hdot10 : k 1 ⬝ᵥ k 0 = c := by simp [k, dotProduct]
  have hpass_k0 : (deltaKaczmarzPass k v 0).mulVec (k 0) - v 0 = fun _ => c := by
    rw [hpass, vecMulVec_mulVec_eq, hdot10]
    ext i; simp [v]
  have hlhs : ((deltaKaczmarzPass k v 0).mulVec (k 0) - v 0) ⬝ᵥ
      ((deltaKaczmarzPass k v 0).mulVec (k 0) - v 0) = c ^ 2 := by
    rw [hpass_k0]; simp [dotProduct, sq]
  have hfilt : Finset.univ.filter (fun j : Fin 2 => (0 : Fin 2) < j) = {(1 : Fin 2)} := by
    ext j; fin_cases j <;> simp
  have hf0 : frobNormSq (0 - S_star) = (s⁻¹) ^ 2 := by
    simp [frobNormSq, S_star, Fin.sum_univ_two]
  have hfm : frobNormSq (deltaKaczmarzPass k v 0 - S_star) = c ^ 2 + (s - s⁻¹) ^ 2 := by
    rw [hpass]
    simp [frobNormSq, S_star, k, v, Fin.sum_univ_two, Matrix.vecMulVec_apply]
  rw [hlhs, hfilt, Finset.sum_singleton, hdot10, hf0, hfm]
  have hdrop : (s⁻¹) ^ 2 - (c ^ 2 + (s - s⁻¹) ^ 2) = 1 := by
    have hinv : s * s⁻¹ = 1 := mul_inv_cancel₀ hs
    calc (s⁻¹) ^ 2 - (c ^ 2 + (s - s⁻¹) ^ 2)
        = 2 * (s * s⁻¹) - (c ^ 2 + s ^ 2) := by ring
      _ = 2 * 1 - 1 := by rw [hinv, hcs]
      _ = 1 := by ring
  rw [hdrop, mul_one]

end CoherenceForgettingEnvelope

section NewtonSchulzKeyWhitening

/-- Exact squared-singular-value Newton–Schulz defect identity:
`1 - (nsStep x)² = (1 - x²)² (1 - x² / 4)`. -/
theorem nsStep_sq_one_sub (x : ℝ) :
    1 - (nsStep x) ^ 2 = (1 - x ^ 2) ^ 2 * (1 - x ^ 2 / 4) := by
  unfold nsStep
  ring

theorem nsStep_iter_sq_le_one {x : ℝ} (hx0 : 0 < x) (hx3 : x < Real.sqrt 3) (n : ℕ) :
    (nsStep^[n + 1] x) ^ 2 ≤ 1 := by
  have hy := nsStep_maps_Ioo_sqrt3_into_Ioc_one hx0 hx3
  rw [Function.iterate_succ_apply]
  have hmem := nsStep_iter_mem_Icc hy.1 hy.2 n
  have hpos : 0 ≤ nsStep^[n] (nsStep x) := le_of_lt (lt_of_lt_of_le hy.1 hmem.1)
  nlinarith [hmem.2]

theorem nsStep_iter_sq_pos {x : ℝ} (hx0 : 0 < x) (hx3 : x < Real.sqrt 3) (n : ℕ) :
    0 < (nsStep^[n + 1] x) ^ 2 := by
  have hy := nsStep_maps_Ioo_sqrt3_into_Ioc_one hx0 hx3
  rw [Function.iterate_succ_apply]
  have hmem := nsStep_iter_mem_Icc hy.1 hy.2 n
  exact sq_pos_of_pos (lt_of_lt_of_le hy.1 hmem.1)

/-- Unconditional doubly-exponential Gram-eigenvalue contraction across `(0, √3)`. -/
theorem nsStep_iter_sq_doubly_exponential {x : ℝ} (hx0 : 0 < x) (hx3 : x < Real.sqrt 3) (n : ℕ) :
    1 - (nsStep^[n + 1] x) ^ 2 ≤ (1 - (nsStep x) ^ 2) ^ (2 ^ n) := by
  have hy := nsStep_maps_Ioo_sqrt3_into_Ioc_one hx0 hx3
  rw [Function.iterate_succ_apply]
  set y : ℝ := nsStep x
  induction n with
  | zero => simp
  | succ n ih =>
      rw [Function.iterate_succ_apply', show 2 ^ (n + 1) = 2 ^ n * 2 by rw [pow_succ], pow_mul]
      have hmem := nsStep_iter_mem_Icc hy.1 hy.2 n
      have hz_pos : 0 < nsStep^[n] y := lt_of_lt_of_le hy.1 hmem.1
      have hz_sq_le : (nsStep^[n] y) ^ 2 ≤ 1 := by nlinarith [hmem.2]
      have hz_sq_nn : 0 ≤ (nsStep^[n] y) ^ 2 := sq_nonneg _
      have hstep : 1 - (nsStep (nsStep^[n] y)) ^ 2 ≤ (1 - (nsStep^[n] y) ^ 2) ^ 2 := by
        rw [nsStep_sq_one_sub]
        have hfac : 1 - (nsStep^[n] y) ^ 2 / 4 ≤ 1 := by linarith
        nlinarith [sq_nonneg (1 - (nsStep^[n] y) ^ 2)]
      have hsq := pow_le_pow_left₀ (by linarith : 0 ≤ 1 - (nsStep^[n] y) ^ 2) ih 2
      exact hstep.trans (by simpa [pow_mul] using hsq)

/-- Column `t` of a key matrix `X : Matrix (Fin dk) (Fin m) ℝ`. -/
def nsWhitenedKey {dk m : ℕ} (X : Matrix (Fin dk) (Fin m) ℝ) (t : Fin m) : Fin dk → ℝ :=
  fun j => X j t

/-- Unit-normalized column `t` of a key matrix `X : Matrix (Fin dk) (Fin m) ℝ`. -/
noncomputable def nsUnitKey {dk m : ℕ} (X : Matrix (Fin dk) (Fin m) ℝ) (t : Fin m) : Fin dk → ℝ :=
  fun j => (Real.sqrt (nsWhitenedKey X t ⬝ᵥ nsWhitenedKey X t))⁻¹ * X j t

private lemma ortho_mul_transpose_eq_one {m : ℕ} (V : Matrix (Fin m) (Fin m) ℝ)
    (hV : V.transpose * V = 1) : V * V.transpose = 1 :=
  mul_eq_one_comm.mp hV

private lemma nsWhitenedKey_dot_eq_gram {dk m : ℕ} (X : Matrix (Fin dk) (Fin m) ℝ)
    (a b : Fin m) :
    nsWhitenedKey X a ⬝ᵥ nsWhitenedKey X b = (X.transpose * X) a b := by
  simp [nsWhitenedKey, dotProduct, Matrix.mul_apply]

theorem nsWhitened_gram_eq_svd {dk m : ℕ} (U : Matrix (Fin dk) (Fin m) ℝ)
    (V : Matrix (Fin m) (Fin m) ℝ) (s : Fin m → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) (n : ℕ) :
    (nsMatStep^[n] (svdMatrix U s V)).transpose * (nsMatStep^[n] (svdMatrix U s V)) =
      svdMatrix V (fun i => (nsStep^[n] (s i)) ^ 2) V := by
  rw [nsMatStep_iter_svd_eq U V s hU hV n]
  unfold svdMatrix
  rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose,
    Matrix.diagonal_transpose]
  calc (V * (Matrix.diagonal (fun i => nsStep^[n] (s i)) * U.transpose)) *
          (U * Matrix.diagonal (fun i => nsStep^[n] (s i)) * V.transpose)
      = V * Matrix.diagonal (fun i => nsStep^[n] (s i)) * (U.transpose * U) *
          Matrix.diagonal (fun i => nsStep^[n] (s i)) * V.transpose := by
            simp only [Matrix.mul_assoc]
    _ = V * (Matrix.diagonal (fun i => nsStep^[n] (s i)) *
          Matrix.diagonal (fun i => nsStep^[n] (s i))) * V.transpose := by
            rw [hU, Matrix.mul_one]; simp only [Matrix.mul_assoc]
    _ = V * Matrix.diagonal (fun i => (nsStep^[n] (s i)) ^ 2) * V.transpose := by
            rw [Matrix.diagonal_mul_diagonal]
            congr 2
            ext i j
            by_cases h : i = j
            · subst h; simp [sq]
            · simp [h]

theorem nsWhitened_gram_frobNormSq_eq {dk m : ℕ} (U : Matrix (Fin dk) (Fin m) ℝ)
    (V : Matrix (Fin m) (Fin m) ℝ) (s : Fin m → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) (n : ℕ) :
    frobNormSq ((nsMatStep^[n] (svdMatrix U s V)).transpose *
        (nsMatStep^[n] (svdMatrix U s V)) - 1) =
      ∑ i : Fin m, ((nsStep^[n] (s i)) ^ 2 - 1) ^ 2 := by
  rw [nsWhitened_gram_eq_svd U V s hU hV n]
  have hVt : V * V.transpose = 1 := ortho_mul_transpose_eq_one V hV
  have hdiff : svdMatrix V (fun i => (nsStep^[n] (s i)) ^ 2) V - 1 =
      svdMatrix V (fun i => (nsStep^[n] (s i)) ^ 2 - 1) V := by
    unfold svdMatrix
    have hone : (1 : Matrix (Fin m) (Fin m) ℝ) =
        V * Matrix.diagonal (fun _ : Fin m => (1 : ℝ)) * V.transpose := by
      rw [Matrix.diagonal_one, Matrix.mul_one, hVt]
    rw [hone, ← Matrix.sub_mul, ← Matrix.mul_sub]
    congr 2
    ext i j
    by_cases h : i = j
    · subst h; simp
    · simp [h]
  rw [hdiff]
  exact svdMatrix_frobNormSq V V (fun i => (nsStep^[n] (s i)) ^ 2 - 1) hV hV

theorem nsWhitened_gram_frobNormSq_doubly_exponential {dk m : ℕ} (U : Matrix (Fin dk) (Fin m) ℝ)
    (V : Matrix (Fin m) (Fin m) ℝ) (s : Fin m → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1)
    (hs : ∀ i : Fin m, 0 < s i ∧ s i < Real.sqrt 3)
    (ρ : ℝ) (hρ : ∀ i : Fin m, 1 - (nsStep (s i)) ^ 2 ≤ ρ) (n : ℕ) :
    frobNormSq ((nsMatStep^[n + 1] (svdMatrix U s V)).transpose *
        (nsMatStep^[n + 1] (svdMatrix U s V)) - 1) ≤
      (m : ℝ) * ρ ^ (2 ^ (n + 1)) := by
  rw [nsWhitened_gram_frobNormSq_eq U V s hU hV (n + 1)]
  calc ∑ i : Fin m, ((nsStep^[n + 1] (s i)) ^ 2 - 1) ^ 2
      ≤ ∑ _i : Fin m, ρ ^ (2 ^ (n + 1)) := by
          refine Finset.sum_le_sum fun i _ => ?_
          have hle1 := nsStep_iter_sq_le_one (hs i).1 (hs i).2 n
          have hde := nsStep_iter_sq_doubly_exponential (hs i).1 (hs i).2 n
          have hy := nsStep_maps_Ioo_sqrt3_into_Ioc_one (hs i).1 (hs i).2
          have hy_nn : 0 ≤ 1 - (nsStep (s i)) ^ 2 := by nlinarith [hy.1, hy.2]
          have hbound : 1 - (nsStep^[n + 1] (s i)) ^ 2 ≤ ρ ^ (2 ^ n) :=
            hde.trans (pow_le_pow_left₀ hy_nn (hρ i) (2 ^ n))
          have hsq := pow_le_pow_left₀ (by linarith : 0 ≤ 1 - (nsStep^[n + 1] (s i)) ^ 2) hbound 2
          have hpow : (ρ ^ (2 ^ n)) ^ 2 = ρ ^ (2 ^ (n + 1)) := by
            rw [← pow_mul, pow_succ]
          have heq : ((nsStep^[n + 1] (s i)) ^ 2 - 1) ^ 2 =
              (1 - (nsStep^[n + 1] (s i)) ^ 2) ^ 2 := by ring
          rw [heq, ← hpow]
          exact hsq
    _ = (m : ℝ) * ρ ^ (2 ^ (n + 1)) := by simp [nsmul_eq_mul]

private lemma svd_gram_entry {m : ℕ} (V : Matrix (Fin m) (Fin m) ℝ) (d : Fin m → ℝ)
    (a b : Fin m) :
    svdMatrix V d V a b = ∑ i : Fin m, V a i * V b i * d i := by
  unfold svdMatrix
  rw [Matrix.mul_apply]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Matrix.mul_diagonal, Matrix.transpose_apply]
  ring

private lemma ortho_row_sum_sq {m : ℕ} (V : Matrix (Fin m) (Fin m) ℝ)
    (hV : V.transpose * V = 1) (a : Fin m) :
    ∑ i : Fin m, (V a i) ^ 2 = 1 := by
  have hVt := ortho_mul_transpose_eq_one V hV
  have h := congrFun (congrFun hVt a) a
  simpa [Matrix.mul_apply, sq] using h

private lemma ortho_row_dot_offdiag {m : ℕ} (V : Matrix (Fin m) (Fin m) ℝ)
    (hV : V.transpose * V = 1) {a b : Fin m} (hab : a ≠ b) :
    ∑ i : Fin m, V a i * V b i = 0 := by
  have hVt := ortho_mul_transpose_eq_one V hV
  have h := congrFun (congrFun hVt a) b
  simpa [Matrix.mul_apply, hab] using h

theorem nsWhitenedKey_norm_sq_lower {dk m : ℕ} (U : Matrix (Fin dk) (Fin m) ℝ)
    (V : Matrix (Fin m) (Fin m) ℝ) (s : Fin m → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1)
    (hs : ∀ i : Fin m, 0 < s i ∧ s i < Real.sqrt 3)
    (ρ : ℝ) (hρ : ∀ i : Fin m, 1 - (nsStep (s i)) ^ 2 ≤ ρ) (n : ℕ) (t : Fin m) :
    1 - ρ ^ (2 ^ n) ≤
      nsWhitenedKey (nsMatStep^[n + 1] (svdMatrix U s V)) t ⬝ᵥ
        nsWhitenedKey (nsMatStep^[n + 1] (svdMatrix U s V)) t := by
  rw [nsWhitenedKey_dot_eq_gram, nsWhitened_gram_eq_svd U V s hU hV (n + 1), svd_gram_entry]
  calc 1 - ρ ^ (2 ^ n)
      = (1 - ρ ^ (2 ^ n)) * ∑ i : Fin m, (V t i) ^ 2 := by rw [ortho_row_sum_sq V hV t, mul_one]
    _ = ∑ i : Fin m, (V t i) ^ 2 * (1 - ρ ^ (2 ^ n)) := by
          rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ => by ring
    _ ≤ ∑ i : Fin m, V t i * V t i * (nsStep^[n + 1] (s i)) ^ 2 := by
          refine Finset.sum_le_sum fun i _ => ?_
          have hy := nsStep_maps_Ioo_sqrt3_into_Ioc_one (hs i).1 (hs i).2
          have hy_nn : 0 ≤ 1 - (nsStep (s i)) ^ 2 := by nlinarith [hy.1, hy.2]
          have hde := nsStep_iter_sq_doubly_exponential (hs i).1 (hs i).2 n
          have hbound : 1 - (nsStep^[n + 1] (s i)) ^ 2 ≤ ρ ^ (2 ^ n) :=
            hde.trans (pow_le_pow_left₀ hy_nn (hρ i) (2 ^ n))
          have hsq : V t i * V t i = (V t i) ^ 2 := (sq _).symm
          rw [hsq]
          exact mul_le_mul_of_nonneg_left (by linarith) (sq_nonneg _)

theorem nsWhitenedKey_norm_sq_upper {dk m : ℕ} (U : Matrix (Fin dk) (Fin m) ℝ)
    (V : Matrix (Fin m) (Fin m) ℝ) (s : Fin m → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1)
    (hs : ∀ i : Fin m, 0 < s i ∧ s i < Real.sqrt 3) (n : ℕ) (t : Fin m) :
    nsWhitenedKey (nsMatStep^[n + 1] (svdMatrix U s V)) t ⬝ᵥ
        nsWhitenedKey (nsMatStep^[n + 1] (svdMatrix U s V)) t ≤ 1 := by
  rw [nsWhitenedKey_dot_eq_gram, nsWhitened_gram_eq_svd U V s hU hV (n + 1), svd_gram_entry]
  calc ∑ i : Fin m, V t i * V t i * (nsStep^[n + 1] (s i)) ^ 2
      ≤ ∑ i : Fin m, (V t i) ^ 2 := by
          refine Finset.sum_le_sum fun i _ => ?_
          have hle1 := nsStep_iter_sq_le_one (hs i).1 (hs i).2 n
          nlinarith [sq_nonneg (V t i)]
    _ = 1 := ortho_row_sum_sq V hV t

theorem nsWhitenedKey_coherence_doubly_exponential {dk m : ℕ} (U : Matrix (Fin dk) (Fin m) ℝ)
    (V : Matrix (Fin m) (Fin m) ℝ) (s : Fin m → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1)
    (hs : ∀ i : Fin m, 0 < s i ∧ s i < Real.sqrt 3)
    (ρ : ℝ) (hρ : ∀ i : Fin m, 1 - (nsStep (s i)) ^ 2 ≤ ρ) (n : ℕ)
    {a b : Fin m} (hab : a ≠ b) :
    |nsWhitenedKey (nsMatStep^[n + 1] (svdMatrix U s V)) a ⬝ᵥ
        nsWhitenedKey (nsMatStep^[n + 1] (svdMatrix U s V)) b| ≤ ρ ^ (2 ^ n) / 2 := by
  rw [nsWhitenedKey_dot_eq_gram, nsWhitened_gram_eq_svd U V s hU hV (n + 1), svd_gram_entry]
  set cMid : ℝ := 1 - ρ ^ (2 ^ n) / 2
  have hshift : ∑ i : Fin m, V a i * V b i * (nsStep^[n + 1] (s i)) ^ 2 =
      ∑ i : Fin m, V a i * V b i * ((nsStep^[n + 1] (s i)) ^ 2 - cMid) := by
    have hzero : cMid * ∑ i : Fin m, V a i * V b i = 0 := by
      rw [ortho_row_dot_offdiag V hV hab, mul_zero]
    have hdiff : (∑ i : Fin m, V a i * V b i * (nsStep^[n + 1] (s i)) ^ 2) -
        (∑ i : Fin m, V a i * V b i * ((nsStep^[n + 1] (s i)) ^ 2 - cMid)) =
        cMid * ∑ i : Fin m, V a i * V b i := by
      rw [← Finset.sum_sub_distrib, Finset.mul_sum]
      exact Finset.sum_congr rfl fun _ _ => by ring
    linarith
  have hcs : ∑ i : Fin m, |V a i| * |V b i| ≤ 1 := by
    have hsq := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (fun i => |V a i|) (fun i => |V b i|)
    have ha : ∑ i : Fin m, |V a i| ^ 2 = 1 := by
      simpa [sq_abs] using ortho_row_sum_sq V hV a
    have hb : ∑ i : Fin m, |V b i| ^ 2 = 1 := by
      simpa [sq_abs] using ortho_row_sum_sq V hV b
    rw [ha, hb, mul_one] at hsq
    have hnn : 0 ≤ ∑ i : Fin m, |V a i| * |V b i| :=
      Finset.sum_nonneg fun _ _ => mul_nonneg (abs_nonneg _) (abs_nonneg _)
    nlinarith
  have hρ_nn : 0 ≤ ρ := by
    have hy := nsStep_maps_Ioo_sqrt3_into_Ioc_one (hs a).1 (hs a).2
    have hy_nn : 0 ≤ 1 - (nsStep (s a)) ^ 2 := by nlinarith [hy.1, hy.2]
    exact hy_nn.trans (hρ a)
  rw [hshift]
  calc |∑ i : Fin m, V a i * V b i * ((nsStep^[n + 1] (s i)) ^ 2 - cMid)|
      ≤ ∑ i : Fin m, |V a i * V b i * ((nsStep^[n + 1] (s i)) ^ 2 - cMid)| :=
          Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i : Fin m, |V a i| * |V b i| * (ρ ^ (2 ^ n) / 2) := by
          refine Finset.sum_le_sum fun i _ => ?_
          rw [abs_mul, abs_mul]
          have hle1 := nsStep_iter_sq_le_one (hs i).1 (hs i).2 n
          have hy := nsStep_maps_Ioo_sqrt3_into_Ioc_one (hs i).1 (hs i).2
          have hy_nn : 0 ≤ 1 - (nsStep (s i)) ^ 2 := by nlinarith [hy.1, hy.2]
          have hde := nsStep_iter_sq_doubly_exponential (hs i).1 (hs i).2 n
          have hbound : 1 - (nsStep^[n + 1] (s i)) ^ 2 ≤ ρ ^ (2 ^ n) :=
            hde.trans (pow_le_pow_left₀ hy_nn (hρ i) (2 ^ n))
          have habs : |(nsStep^[n + 1] (s i)) ^ 2 - cMid| ≤ ρ ^ (2 ^ n) / 2 :=
            abs_le.mpr ⟨by dsimp only [cMid]; linarith, by dsimp only [cMid]; linarith⟩
          exact mul_le_mul_of_nonneg_left habs (mul_nonneg (abs_nonneg _) (abs_nonneg _))
    _ = (ρ ^ (2 ^ n) / 2) * ∑ i : Fin m, |V a i| * |V b i| := by
          rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ => by ring
    _ ≤ (ρ ^ (2 ^ n) / 2) * 1 :=
          mul_le_mul_of_nonneg_left hcs (by positivity)
    _ = ρ ^ (2 ^ n) / 2 := mul_one _

theorem nsUnitKey_dot_self {dk m : ℕ} (U : Matrix (Fin dk) (Fin m) ℝ)
    (V : Matrix (Fin m) (Fin m) ℝ) (s : Fin m → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1)
    (hs : ∀ i : Fin m, 0 < s i ∧ s i < Real.sqrt 3)
    (ρ : ℝ) (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1) (hρ : ∀ i : Fin m, 1 - (nsStep (s i)) ^ 2 ≤ ρ)
    (n : ℕ) (t : Fin m) :
    nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V)) t ⬝ᵥ
        nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V)) t = 1 := by
  set X := nsMatStep^[n + 1] (svdMatrix U s V)
  set normSq := nsWhitenedKey X t ⬝ᵥ nsWhitenedKey X t
  have hpow_lt : ρ ^ (2 ^ n) < 1 := pow_lt_one₀ hρ0 hρ1 (by positivity)
  have hlow := nsWhitenedKey_norm_sq_lower U V s hU hV hs ρ hρ n t
  have hpos : 0 < normSq := lt_of_lt_of_le (by linarith) hlow
  have hne : normSq ≠ 0 := ne_of_gt hpos
  have hdot : nsUnitKey X t ⬝ᵥ nsUnitKey X t = ((Real.sqrt normSq)⁻¹ ^ 2) * normSq := by
    change (∑ j : Fin dk, ((Real.sqrt normSq)⁻¹ * X j t) * ((Real.sqrt normSq)⁻¹ * X j t)) =
      ((Real.sqrt normSq)⁻¹ ^ 2) * ∑ j : Fin dk, X j t * X j t
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hdot, inv_pow, Real.sq_sqrt hpos.le, inv_mul_cancel₀ hne]

theorem nsUnitKey_coherence_doubly_exponential {dk m : ℕ} (U : Matrix (Fin dk) (Fin m) ℝ)
    (V : Matrix (Fin m) (Fin m) ℝ) (s : Fin m → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1)
    (hs : ∀ i : Fin m, 0 < s i ∧ s i < Real.sqrt 3)
    (ρ : ℝ) (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1) (hρ : ∀ i : Fin m, 1 - (nsStep (s i)) ^ 2 ≤ ρ)
    (n : ℕ) {a b : Fin m} (hab : a ≠ b) :
    |nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V)) a ⬝ᵥ
        nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V)) b| ≤
      ρ ^ (2 ^ n) / (2 * (1 - ρ ^ (2 ^ n))) := by
  set X := nsMatStep^[n + 1] (svdMatrix U s V)
  set na := nsWhitenedKey X a ⬝ᵥ nsWhitenedKey X a
  set nb := nsWhitenedKey X b ⬝ᵥ nsWhitenedKey X b
  have hpow_lt : ρ ^ (2 ^ n) < 1 := pow_lt_one₀ hρ0 hρ1 (by positivity)
  have h1_pos : 0 < 1 - ρ ^ (2 ^ n) := by linarith
  have hna := nsWhitenedKey_norm_sq_lower U V s hU hV hs ρ hρ n a
  have hnb := nsWhitenedKey_norm_sq_lower U V s hU hV hs ρ hρ n b
  have hdenom_le : 1 - ρ ^ (2 ^ n) ≤ Real.sqrt na * Real.sqrt nb := by
    have hsq1 : Real.sqrt (1 - ρ ^ (2 ^ n)) ≤ Real.sqrt na := Real.sqrt_le_sqrt hna
    have hsq2 : Real.sqrt (1 - ρ ^ (2 ^ n)) ≤ Real.sqrt nb := Real.sqrt_le_sqrt hnb
    calc 1 - ρ ^ (2 ^ n)
        = Real.sqrt (1 - ρ ^ (2 ^ n)) * Real.sqrt (1 - ρ ^ (2 ^ n)) :=
            (Real.mul_self_sqrt h1_pos.le).symm
      _ ≤ Real.sqrt na * Real.sqrt nb :=
            mul_le_mul hsq1 hsq2 (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
  have hdenom_pos : 0 < Real.sqrt na * Real.sqrt nb := lt_of_lt_of_le h1_pos hdenom_le
  have hdot : nsUnitKey X a ⬝ᵥ nsUnitKey X b =
      (nsWhitenedKey X a ⬝ᵥ nsWhitenedKey X b) / (Real.sqrt na * Real.sqrt nb) := by
    change (∑ j : Fin dk, ((Real.sqrt na)⁻¹ * X j a) * ((Real.sqrt nb)⁻¹ * X j b)) =
      (∑ j : Fin dk, X j a * X j b) / (Real.sqrt na * Real.sqrt nb)
    rw [div_eq_mul_inv, mul_inv, Finset.sum_mul]
    exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hdot, abs_div, abs_of_pos hdenom_pos]
  have hcoh := nsWhitenedKey_coherence_doubly_exponential U V s hU hV hs ρ hρ n hab
  calc |nsWhitenedKey X a ⬝ᵥ nsWhitenedKey X b| / (Real.sqrt na * Real.sqrt nb)
      ≤ (ρ ^ (2 ^ n) / 2) / (Real.sqrt na * Real.sqrt nb) :=
          div_le_div_of_nonneg_right hcoh hdenom_pos.le
    _ ≤ (ρ ^ (2 ^ n) / 2) / (1 - ρ ^ (2 ^ n)) :=
          div_le_div_of_nonneg_left (by positivity) h1_pos hdenom_le
    _ = ρ ^ (2 ^ n) / (2 * (1 - ρ ^ (2 ^ n))) := by rw [div_div]

/-- End-to-end doubly-exponential 1-pass DeltaNet forgetting envelope under Newton–Schulz whitening. -/
theorem deltaKaczmarzPass_nsWhitened_forgetting_doubly_exponential {dv dk m : ℕ}
    (U : Matrix (Fin dk) (Fin m) ℝ) (V : Matrix (Fin m) (Fin m) ℝ) (s : Fin m → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1)
    (hs : ∀ i : Fin m, 0 < s i ∧ s i < Real.sqrt 3)
    (ρ : ℝ) (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1) (hρ : ∀ i : Fin m, 1 - (nsStep (s i)) ^ 2 ≤ ρ)
    (n : ℕ) (v : Fin m → Fin dv → ℝ) (S₀ S_star : Matrix (Fin dv) (Fin dk) ℝ)
    (hstar : IsInterpolator (nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V))) v S_star)
    (t : Fin m) :
    ((deltaKaczmarzPass (nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V))) v S₀).mulVec
          (nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V)) t) - v t) ⬝ᵥ
        ((deltaKaczmarzPass (nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V))) v S₀).mulVec
          (nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V)) t) - v t) ≤
      (ρ ^ (2 ^ n) / (2 * (1 - ρ ^ (2 ^ n)))) ^ 2 * ((m : ℝ) - 1 - (t.val : ℝ)) *
        frobNormSq (S₀ - S_star) :=
  deltaKaczmarzPass_coherence_forgetting_envelope
    (nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V))) v S₀ S_star
    (ρ ^ (2 ^ n) / (2 * (1 - ρ ^ (2 ^ n))))
    (nsUnitKey_dot_self U V s hU hV hs ρ hρ0 hρ1 hρ n)
    (fun _ _ hab => nsUnitKey_coherence_doubly_exponential U V s hU hV hs ρ hρ0 hρ1 hρ n hab)
    hstar t

private lemma sum_nsWhitenedKey_dot_sq {dk m : ℕ} (X : Matrix (Fin dk) (Fin m) ℝ)
    (u : Fin dk → ℝ) :
    ∑ t : Fin m, (nsWhitenedKey X t ⬝ᵥ u) ^ 2 = (X.transpose.mulVec u) ⬝ᵥ (X.transpose.mulVec u) := by
  simp only [nsWhitenedKey, Matrix.mulVec, dotProduct, Matrix.transpose_apply, sq]

theorem nsWhitenedKey_subspace_frame_lower_bound {dk m : ℕ} (U : Matrix (Fin dk) (Fin m) ℝ)
    (V : Matrix (Fin m) (Fin m) ℝ) (s : Fin m → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1)
    (hs : ∀ i : Fin m, 0 < s i ∧ s i < Real.sqrt 3)
    (ρ : ℝ) (hρ : ∀ i : Fin m, 1 - (nsStep (s i)) ^ 2 ≤ ρ)
    (n : ℕ) (c : Fin m → ℝ) :
    (1 - ρ ^ (2 ^ n)) * (U.mulVec c ⬝ᵥ U.mulVec c) ≤
      ∑ t : Fin m, (nsWhitenedKey (nsMatStep^[n + 1] (svdMatrix U s V)) t ⬝ᵥ U.mulVec c) ^ 2 := by
  rw [sum_nsWhitenedKey_dot_sq, nsMatStep_iter_svd_eq U V s hU hV (n + 1)]
  set σ : Fin m → ℝ := fun i => nsStep^[n + 1] (s i)
  have htr : (svdMatrix U σ V).transpose.mulVec (U.mulVec c) =
      V.mulVec ((Matrix.diagonal σ).mulVec c) := by
    unfold svdMatrix
    rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose,
      Matrix.diagonal_transpose, Matrix.mulVec_mulVec, Matrix.mulVec_mulVec]
    simp only [Matrix.mul_assoc, hU, Matrix.mul_one]
  rw [htr, mulVec_dot_eq_of_semiOrth V hV, mulVec_dot_eq_of_semiOrth U hU]
  simp only [dotProduct, Matrix.mulVec_diagonal, Finset.mul_sum]
  refine Finset.sum_le_sum fun i _ => ?_
  have hy := nsStep_maps_Ioo_sqrt3_into_Ioc_one (hs i).1 (hs i).2
  have hy_nn : 0 ≤ 1 - (nsStep (s i)) ^ 2 := by nlinarith [hy.1, hy.2]
  have hde := nsStep_iter_sq_doubly_exponential (hs i).1 (hs i).2 n
  have hbound : 1 - ρ ^ (2 ^ n) ≤ (σ i) ^ 2 := by
    have := hde.trans (pow_le_pow_left₀ hy_nn (hρ i) (2 ^ n))
    dsimp only [σ]; linarith
  have hring : σ i * c i * (σ i * c i) = (σ i) ^ 2 * (c i * c i) := by ring
  rw [hring]
  exact mul_le_mul_of_nonneg_right hbound (mul_self_nonneg (c i))

/-- **Doubly-Exponential Multi-Pass Kaczmarz Lower Frame Bound (`m = d`, Unit-Normalized Keys):**
certifies global lower frame bound `λ_min = 1 - ρ^(2^n)`. -/
theorem nsUnitKey_frame_lower_bound {d : ℕ} (U V : Matrix (Fin d) (Fin d) ℝ) (s : Fin d → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1)
    (hs : ∀ i : Fin d, 0 < s i ∧ s i < Real.sqrt 3)
    (ρ : ℝ) (hρ : ∀ i : Fin d, 1 - (nsStep (s i)) ^ 2 ≤ ρ)
    (n : ℕ) (u : Fin d → ℝ) :
    (1 - ρ ^ (2 ^ n)) * (u ⬝ᵥ u) ≤
      ∑ t : Fin d, (nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V)) t ⬝ᵥ u) ^ 2 := by
  set X := nsMatStep^[n + 1] (svdMatrix U s V)
  have hUt : U * U.transpose = 1 := ortho_mul_transpose_eq_one U hU
  have hu_eq : U.mulVec (U.transpose.mulVec u) = u := by
    rw [Matrix.mulVec_mulVec, hUt, Matrix.one_mulVec]
  have hraw := nsWhitenedKey_subspace_frame_lower_bound U V s hU hV hs ρ hρ n (U.transpose.mulVec u)
  rw [hu_eq] at hraw
  refine hraw.trans (Finset.sum_le_sum fun t _ => ?_)
  have hup := nsWhitenedKey_norm_sq_upper U V s hU hV hs n t
  set nt := nsWhitenedKey X t ⬝ᵥ nsWhitenedKey X t
  have hpos : 0 < nt := by
    rw [show nt = (X.transpose * X) t t from nsWhitenedKey_dot_eq_gram X t t,
      nsWhitened_gram_eq_svd U V s hU hV (n + 1), svd_gram_entry]
    have hsum_pos : 0 < ∑ i : Fin d, (V t i) ^ 2 := by
      rw [ortho_row_sum_sq V hV t]; exact zero_lt_one
    have hex : ∃ i : Fin d, (V t i) ^ 2 ≠ 0 := by
      by_contra hall
      push Not at hall
      have hz : ∑ i : Fin d, (V t i) ^ 2 = 0 := Finset.sum_eq_zero fun i _ => hall i
      linarith
    rcases hex with ⟨i0, hi0⟩
    have hterm_pos : 0 < V t i0 * V t i0 * (nsStep^[n + 1] (s i0)) ^ 2 := by
      have hsq_pos : 0 < V t i0 * V t i0 := by
        rw [← sq]; exact lt_of_le_of_ne (sq_nonneg _) (Ne.symm hi0)
      exact mul_pos hsq_pos (nsStep_iter_sq_pos (hs i0).1 (hs i0).2 n)
    exact Finset.sum_pos' (fun i _ => mul_nonneg (mul_self_nonneg _) (sq_nonneg _))
      ⟨i0, Finset.mem_univ i0, hterm_pos⟩
  have hdot : nsUnitKey X t ⬝ᵥ u = (Real.sqrt nt)⁻¹ * (nsWhitenedKey X t ⬝ᵥ u) := by
    change (∑ j : Fin d, ((Real.sqrt nt)⁻¹ * X j t) * u j) =
      (Real.sqrt nt)⁻¹ * ∑ j : Fin d, X j t * u j
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hdot, mul_pow, inv_pow, Real.sq_sqrt hpos.le]
  have hinv_ge : 1 ≤ nt⁻¹ := one_le_inv₀ hpos |>.mpr hup
  nlinarith [sq_nonneg (nsWhitenedKey X t ⬝ᵥ u)]

/-- **Multi-Pass Greedy Kaczmarz Geometric Decay Under Newton–Schulz Key Whitening:**
certifies `‖S_T - S*‖_F² ≤ (1 - β(2 - β)(1 - ρ^(2^n)) / d)^T ‖S₀ - S*‖_F²`. -/
theorem deltaKaczmarz_nsWhitened_greedy_geometric_decay {dv d : ℕ} (hd : 0 < d)
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ2 : β ≤ 2)
    (U V : Matrix (Fin d) (Fin d) ℝ) (s : Fin d → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1)
    (hs : ∀ i : Fin d, 0 < s i ∧ s i < Real.sqrt 3)
    (ρ : ℝ) (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1) (hρ : ∀ i : Fin d, 1 - (nsStep (s i)) ^ 2 ≤ ρ)
    (n : ℕ) (v : Fin d → Fin dv → ℝ) (S₀ S_star : Matrix (Fin dv) (Fin d) ℝ)
    (hstar : IsInterpolator (nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V))) v S_star)
    (idx : ℕ → Fin d)
    (hgreedy : ∀ t : ℕ, ∀ j : Fin d,
      ((deltaKaczmarzSeq (fun _ => β)
          (fun r => nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V)) (idx r))
          (fun r => v (idx r)) S₀ t - S_star).mulVec
            (nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V)) j) ⬝ᵥ
        (deltaKaczmarzSeq (fun _ => β)
          (fun r => nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V)) (idx r))
          (fun r => v (idx r)) S₀ t - S_star).mulVec
            (nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V)) j)) ≤
      ((deltaKaczmarzSeq (fun _ => β)
          (fun r => nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V)) (idx r))
          (fun r => v (idx r)) S₀ t - S_star).mulVec
            (nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V)) (idx t)) ⬝ᵥ
        (deltaKaczmarzSeq (fun _ => β)
          (fun r => nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V)) (idx r))
          (fun r => v (idx r)) S₀ t - S_star).mulVec
            (nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V)) (idx t))))
    (T : ℕ) :
    frobNormSq (deltaKaczmarzSeq (fun _ => β)
        (fun r => nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V)) (idx r))
        (fun r => v (idx r)) S₀ T - S_star) ≤
      (1 - β * (2 - β) * (1 - ρ ^ (2 ^ n)) / (d : ℝ)) ^ T * frobNormSq (S₀ - S_star) :=
  deltaKaczmarz_frame_geometric_decay hd β (1 - ρ ^ (2 ^ n)) hβ0 hβ2
    (nsUnitKey (nsMatStep^[n + 1] (svdMatrix U s V))) v S₀ S_star
    (nsUnitKey_dot_self U V s hU hV hs ρ hρ0 hρ1 hρ n) hstar
    (nsUnitKey_frame_lower_bound U V s hU hV hs ρ hρ n) idx hgreedy T

end NewtonSchulzKeyWhitening

/-! ============================================================================
    PART V: EXACT TWO-WAY TRANSFORMER-VS-SSM EXPRESSIVITY SEPARATION
            AND HYBRID ARCHITECTURE DOMINANCE
    ============================================================================ -/

section AssociativeRecallRankWall

/-- Pigeonhole linear dependence of overcomplete keys (`M > d`). -/
theorem pigeonhole_key_linear_dependence {d M : ℕ} (hM : d < M) (k : Fin M → Fin d → ℝ) :
    ∃ α : Fin M → ℝ, α ≠ 0 ∧ ∑ t : Fin M, α t • k t = 0 := by
  have hnotli : ¬ LinearIndependent ℝ k := by
    intro hli
    have hcard := hli.fintype_card_le_finrank
    rw [Fintype.card_fin, Module.finrank_fin_fun] at hcard
    omega
  rcases Fintype.not_linearIndependent_iff.mp hnotli with ⟨α, hker, t0, ht0⟩
  exact ⟨α, fun h0 => ht0 (congrFun h0 t0), hker⟩

/-- General conflicting-value rank-wall obstruction with positive squared-error floor. -/
theorem ssm_rank_wall_of_conflicting_values {d p M : ℕ} (k : Fin M → Fin d → ℝ)
    (v : Fin M → Fin p → ℝ) (α : Fin M → ℝ)
    (hker : ∑ t : Fin M, α t • k t = 0) (hconf : ∑ t : Fin M, α t • v t ≠ 0) :
    (¬ ∃ S : Matrix (Fin p) (Fin d) ℝ, IsInterpolator k v S) ∧
    ∀ S : Matrix (Fin p) (Fin d) ℝ,
      0 < ((∑ t : Fin M, α t • v t) ⬝ᵥ (∑ t : Fin M, α t • v t)) / (∑ t : Fin M, (α t) ^ 2) ∧
      ((∑ t : Fin M, α t • v t) ⬝ᵥ (∑ t : Fin M, α t • v t)) / (∑ t : Fin M, (α t) ^ 2) ≤
        ∑ t : Fin M, (S.mulVec (k t) - v t) ⬝ᵥ (S.mulVec (k t) - v t) :=
  ⟨conflicting_context_no_interpolator k v α hker hconf,
    conflicting_context_residual_floor_pos k v α hker hconf⟩

/-- **Direction 1 — Associative Recall Pigeonhole / Rank Wall for Fixed-State `d`-Dim Linear SSMs
& DeltaNet (`M > d`):** for every `M > d`, `p ≥ 1`, and any `M` keys in `ℝᵈ`, constructs a value
table `v` where no `d`-dim linear matrix state achieves exact recall and every state incurs an
irreducible strictly positive squared error floor. -/
theorem ssm_associative_recall_rank_wall {d p M : ℕ} (hM : d < M) (hp : 0 < p)
    (k : Fin M → Fin d → ℝ) :
    ∃ (α : Fin M → ℝ) (v : Fin M → Fin p → ℝ),
      α ≠ 0 ∧
      (∑ t : Fin M, α t • k t = 0) ∧
      (∑ t : Fin M, α t • v t ≠ 0) ∧
      (¬ ∃ S : Matrix (Fin p) (Fin d) ℝ, IsInterpolator k v S) ∧
      ∀ S : Matrix (Fin p) (Fin d) ℝ,
        0 < ((∑ t : Fin M, α t • v t) ⬝ᵥ (∑ t : Fin M, α t • v t)) / (∑ t : Fin M, (α t) ^ 2) ∧
        ((∑ t : Fin M, α t • v t) ⬝ᵥ (∑ t : Fin M, α t • v t)) / (∑ t : Fin M, (α t) ^ 2) ≤
          ∑ t : Fin M, (S.mulVec (k t) - v t) ⬝ᵥ (S.mulVec (k t) - v t) := by
  rcases pigeonhole_key_linear_dependence hM k with ⟨α, hα_ne, hker⟩
  let i0 : Fin p := ⟨0, hp⟩
  let e0 : Fin p → ℝ := Pi.single i0 1
  let v : Fin M → Fin p → ℝ := fun t => α t • e0
  have hα_sq_pos : 0 < ∑ t : Fin M, (α t) ^ 2 := by
    have hex : ∃ t0 : Fin M, α t0 ≠ 0 := by
      by_contra hall
      apply hα_ne
      ext t
      by_contra hnt
      exact hall ⟨t, hnt⟩
    rcases hex with ⟨t0, ht0⟩
    exact lt_of_lt_of_le (sq_pos_of_ne_zero ht0)
      (Finset.single_le_sum (fun t _ => sq_nonneg (α t)) (Finset.mem_univ t0))
  have hconf : ∑ t : Fin M, α t • v t ≠ 0 := by
    intro h0
    have hi0 := congrFun h0 i0
    simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul, Pi.zero_apply, v, e0,
      Pi.single_eq_same, mul_one] at hi0
    have hsq : ∑ t : Fin M, (α t) ^ 2 = 0 := by
      simpa only [sq] using hi0
    linarith
  have hwall := ssm_rank_wall_of_conflicting_values k v α hker hconf
  exact ⟨α, v, hα_ne, hker, hconf, hwall.1, hwall.2⟩

/-- Online DeltaNet / Kaczmarz sequences cannot escape the `M > d` rank wall under any schedule. -/
theorem deltanet_seq_cannot_escape_rank_wall {d p M : ℕ} (k : Fin M → Fin d → ℝ)
    (v : Fin M → Fin p → ℝ) (α : Fin M → ℝ)
    (hker : ∑ t : Fin M, α t • k t = 0) (hconf : ∑ t : Fin M, α t • v t ≠ 0)
    (β : ℕ → ℝ) (kSeq : ℕ → Fin d → ℝ) (vSeq : ℕ → Fin p → ℝ)
    (S₀ : Matrix (Fin p) (Fin d) ℝ) (T : ℕ) :
    let S_T := deltaKaczmarzSeq β kSeq vSeq S₀ T
    0 < ((∑ t : Fin M, α t • v t) ⬝ᵥ (∑ t : Fin M, α t • v t)) / (∑ t : Fin M, (α t) ^ 2) ∧
    ((∑ t : Fin M, α t • v t) ⬝ᵥ (∑ t : Fin M, α t • v t)) / (∑ t : Fin M, (α t) ^ 2) ≤
      ∑ t : Fin M, (S_T.mulVec (k t) - v t) ⬝ᵥ (S_T.mulVec (k t) - v t) :=
  conflicting_context_residual_floor_pos k v α hker hconf (deltaKaczmarzSeq β kSeq vSeq S₀ T)

/-- Sharp matching converse at `M ≤ d`: 1-pass `β = 1` DeltaNet achieves exact zero-error recall. -/
theorem ssm_exact_recall_possible_le_dim {d p M : ℕ} (hM : M ≤ d)
    (v : Fin M → Fin p → ℝ) :
    let k : Fin M → Fin d → ℝ := fun t => Pi.single ⟨(t : ℕ), Nat.lt_of_lt_of_le t.isLt hM⟩ 1
    IsInterpolator k v (deltaKaczmarzPass k v 0) := by
  intro k
  refine deltaKaczmarzPass_orthonormal_recall k v 0 ?_
  intro a b
  unfold dotProduct
  dsimp only [k]
  by_cases hab : a = b
  · subst hab
    rw [if_pos rfl]
    rw [Finset.sum_eq_single ⟨(a : ℕ), Nat.lt_of_lt_of_le a.isLt hM⟩]
    · simp
    · intro j _ hj
      simp [Pi.single_eq_of_ne hj]
    · intro hmem; exact absurd (Finset.mem_univ _) hmem
  · rw [if_neg hab]
    refine Finset.sum_eq_zero fun j _ => ?_
    by_cases hja : j = ⟨(a : ℕ), Nat.lt_of_lt_of_le a.isLt hM⟩
    · subst hja
      have hne : (⟨(a : ℕ), Nat.lt_of_lt_of_le a.isLt hM⟩ : Fin d) ≠
          ⟨(b : ℕ), Nat.lt_of_lt_of_le b.isLt hM⟩ := by
        intro heq
        apply hab
        exact Fin.ext (congrArg (Fin.val : Fin d → ℕ) heq)
      simp [Pi.single_eq_of_ne hne]
    · simp [Pi.single_eq_of_ne hja]

end AssociativeRecallRankWall

section UnboundedSoftmaxRecall

/-- KV-cache Softmax Attention recall readout `∑_j softmax β (⟨k ·, q⟩) j • v j`. -/
noncomputable def kvSoftmaxRecall {E V : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [NormedAddCommGroup V] [NormedSpace ℝ V] {M : ℕ} (β : ℝ) (k : Fin M → E) (v : Fin M → V)
    (q : E) : V :=
  ∑ j : Fin M, softmax β (fun i => inner ℝ (k i) q) j • v j

/-- Exact convex-combination Softmax recall error bound under a margin gap `Δ`. -/
theorem kvSoftmaxRecall_error_le_of_gap {E V : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [NormedAddCommGroup V] [NormedSpace ℝ V] {M : ℕ} (hM : 1 ≤ M) {β Δ D_v : ℝ}
    (hβ : 0 ≤ β) (hDv : 0 ≤ D_v) (k : Fin M → E) (v : Fin M → V) (q : E) (t : Fin M)
    (hgap : ∀ j : Fin M, j ≠ t → Δ ≤ inner ℝ (k t) q - inner ℝ (k j) q)
    (hdiam : ∀ j : Fin M, ‖v j - v t‖ ≤ D_v) :
    ‖kvSoftmaxRecall β k v q - v t‖ ≤
      (((M : ℝ) - 1) / (((M : ℝ) - 1) + Real.exp (β * Δ))) * D_v ∧
    ‖kvSoftmaxRecall β k v q - v t‖ ≤
      (2 * ((M : ℝ) - 1) / (((M : ℝ) - 1) + Real.exp (β * Δ))) * D_v := by
  haveI : Nonempty (Fin M) := ⟨⟨0, hM⟩⟩
  let z : Fin M → ℝ := fun i => inner ℝ (k i) q
  let p : Fin M → ℝ := softmax β z
  have hsum1 : ∑ j : Fin M, p j = 1 := softmax_sum_one β z
  have hpos : ∀ j : Fin M, 0 < p j := softmax_pos β z
  have hdiff : kvSoftmaxRecall β k v q - v t = ∑ j ∈ Finset.univ.erase t, p j • (v j - v t) := by
    have h1 : kvSoftmaxRecall β k v q - v t = ∑ j : Fin M, p j • (v j - v t) := by
      unfold kvSoftmaxRecall
      have hv : v t = ∑ j : Fin M, p j • v t := by
        rw [← Finset.sum_smul, hsum1, one_smul]
      conv_lhs => rhs; rw [hv]
      rw [← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [smul_sub]
    rw [h1, ← Finset.add_sum_erase _ _ (Finset.mem_univ t), sub_self, smul_zero, zero_add]
  have hrest_sum : ∑ j ∈ Finset.univ.erase t, p j = 1 - p t := by
    have h := hsum1
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ t)] at h
    linarith
  have hnorm_le : ‖kvSoftmaxRecall β k v q - v t‖ ≤ (1 - p t) * D_v := by
    rw [hdiff]
    calc ‖∑ j ∈ Finset.univ.erase t, p j • (v j - v t)‖
        ≤ ∑ j ∈ Finset.univ.erase t, ‖p j • (v j - v t)‖ := norm_sum_le _ _
      _ = ∑ j ∈ Finset.univ.erase t, p j * ‖v j - v t‖ := by
          refine Finset.sum_congr rfl fun j _ => ?_
          rw [norm_smul, Real.norm_eq_abs, abs_of_pos (hpos j)]
      _ ≤ ∑ j ∈ Finset.univ.erase t, p j * D_v :=
          Finset.sum_le_sum fun j _ => mul_le_mul_of_nonneg_left (hdiam j) (hpos j).le
      _ = (∑ j ∈ Finset.univ.erase t, p j) * D_v := (Finset.sum_mul _ _ _).symm
      _ = (1 - p t) * D_v := by rw [hrest_sum]
  have hpt_ge : Real.exp (β * Δ) / (((M : ℝ) - 1) + Real.exp (β * Δ)) ≤ p t := by
    have h := softmax_top1_ge hβ z t hgap
    simpa only [Fintype.card_fin] using h
  have hM1_nn : (0 : ℝ) ≤ (M : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (M : ℝ) := Nat.one_le_cast.mpr hM
    linarith
  have hden_pos : 0 < ((M : ℝ) - 1) + Real.exp (β * Δ) := by
    linarith [Real.exp_pos (β * Δ)]
  have h1_sub : 1 - Real.exp (β * Δ) / (((M : ℝ) - 1) + Real.exp (β * Δ)) =
      ((M : ℝ) - 1) / (((M : ℝ) - 1) + Real.exp (β * Δ)) := by
    field_simp [hden_pos.ne']
    ring
  have hone_le : 1 - p t ≤ ((M : ℝ) - 1) / (((M : ℝ) - 1) + Real.exp (β * Δ)) := by linarith
  have hsharp : ‖kvSoftmaxRecall β k v q - v t‖ ≤
      (((M : ℝ) - 1) / (((M : ℝ) - 1) + Real.exp (β * Δ))) * D_v :=
    le_trans hnorm_le (mul_le_mul_of_nonneg_right hone_le hDv)
  have hratio_nn : 0 ≤ ((M : ℝ) - 1) / (((M : ℝ) - 1) + Real.exp (β * Δ)) :=
    div_nonneg hM1_nn hden_pos.le
  have htwo : (((M : ℝ) - 1) / (((M : ℝ) - 1) + Real.exp (β * Δ))) * D_v ≤
      (2 * ((M : ℝ) - 1) / (((M : ℝ) - 1) + Real.exp (β * Δ))) * D_v := by
    have hle : ((M : ℝ) - 1) / (((M : ℝ) - 1) + Real.exp (β * Δ)) ≤
        2 * ((M : ℝ) - 1) / (((M : ℝ) - 1) + Real.exp (β * Δ)) := by
      rw [mul_div_assoc]
      linarith
    exact mul_le_mul_of_nonneg_right hle hDv
  exact ⟨hsharp, le_trans hsharp htwo⟩

theorem unit_keys_self_query_margin {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {k₁ k₂ : E} (hk₁ : ‖k₁‖ = 1) (hk₂ : ‖k₂‖ = 1) :
    inner ℝ k₁ k₁ - inner ℝ k₂ k₁ = (1 / 2) * ‖k₁ - k₂‖ ^ 2 ∧
    (k₁ ≠ k₂ → 0 < inner ℝ k₁ k₁ - inner ℝ k₂ k₁) := by
  have hid : inner ℝ k₁ k₁ - inner ℝ k₂ k₁ = (1 / 2) * ‖k₁ - k₂‖ ^ 2 := by
    rw [norm_sub_sq_real, real_inner_self_eq_norm_sq, hk₁, hk₂, real_inner_comm k₂ k₁]
    ring
  refine ⟨hid, fun hne => ?_⟩
  rw [hid]
  have hpos : 0 < ‖k₁ - k₂‖ := norm_pos_iff.mpr (sub_ne_zero.mpr hne)
  positivity

/-- Explicit regular `M`-gon unit keys on `S¹ ⊂ ℝ²`. -/
noncomputable def circleKey (M : ℕ) (t : Fin M) : EuclideanSpace ℝ (Fin 2) :=
  WithLp.toLp 2 ![Real.cos (2 * Real.pi * (t : ℝ) / (M : ℝ)),
    Real.sin (2 * Real.pi * (t : ℝ) / (M : ℝ))]

theorem circleKey_norm_eq_one (M : ℕ) (t : Fin M) : ‖circleKey M t‖ = 1 := by
  have hsq : ‖circleKey M t‖ ^ 2 = 1 := by
    rw [EuclideanSpace.norm_sq_eq, Fin.sum_univ_two]
    simp only [circleKey, Matrix.cons_val_zero, Matrix.cons_val_one, Real.norm_eq_abs, sq_abs]
    exact Real.cos_sq_add_sin_sq _
  have h := congrArg Real.sqrt hsq
  simpa only [Real.sqrt_sq (norm_nonneg _), Real.sqrt_one] using h

/-- Closed-form positive self-query margin `Δ(M) = 1 - cos(2π / M) > 0` for `M ≥ 2` circle keys. -/
theorem circleKey_inner_gap {M : ℕ} (hM : 2 ≤ M) :
    0 < 1 - Real.cos (2 * Real.pi / (M : ℝ)) ∧
    ∀ t j : Fin M, j ≠ t →
      1 - Real.cos (2 * Real.pi / (M : ℝ)) ≤
        inner ℝ (circleKey M t) (circleKey M t) - inner ℝ (circleKey M j) (circleKey M t) := by
  have hM_pos : (0 : ℝ) < (M : ℝ) := Nat.cast_pos.mpr (by omega)
  have hM_ge2 : (2 : ℝ) ≤ (M : ℝ) := Nat.ofNat_le_cast.mpr hM
  have hstep_pos : 0 < 2 * Real.pi / (M : ℝ) := by positivity
  have hstep_le_pi : 2 * Real.pi / (M : ℝ) ≤ Real.pi := by
    rw [div_le_iff₀ hM_pos]
    nlinarith [Real.pi_pos]
  have hcos_lt1 : Real.cos (2 * Real.pi / (M : ℝ)) < 1 := by
    have hlt := Real.strictAntiOn_cos (Set.left_mem_Icc.mpr Real.pi_pos.le)
      ⟨hstep_pos.le, hstep_le_pi⟩ hstep_pos
    simpa only [Real.cos_zero] using hlt
  refine ⟨by linarith, fun t j hne => ?_⟩
  have hself : inner ℝ (circleKey M t) (circleKey M t) = 1 := by
    rw [real_inner_self_eq_norm_sq, circleKey_norm_eq_one, one_pow]
  have hdot : inner ℝ (circleKey M j) (circleKey M t) =
      Real.cos (2 * Real.pi * ((t : ℝ) - (j : ℝ)) / (M : ℝ)) := by
    rw [PiLp.inner_apply, Fin.sum_univ_two]
    simp only [circleKey, RCLike.inner_apply, conj_trivial, Matrix.cons_val_zero,
      Matrix.cons_val_one]
    have harg : 2 * Real.pi * ((t : ℝ) - (j : ℝ)) / (M : ℝ) =
        2 * Real.pi * (t : ℝ) / (M : ℝ) - 2 * Real.pi * (j : ℝ) / (M : ℝ) := by ring
    rw [harg, Real.cos_sub]
  rw [hself, hdot]
  have hcos_le : Real.cos (2 * Real.pi * ((t : ℝ) - (j : ℝ)) / (M : ℝ)) ≤
      Real.cos (2 * Real.pi / (M : ℝ)) := by
    let m : ℕ := if (j : ℕ) ≤ (t : ℕ) then (t : ℕ) - (j : ℕ) else (j : ℕ) - (t : ℕ)
    have hm_ge1 : 1 ≤ m := by
      dsimp only [m]
      have hne_val : (j : ℕ) ≠ (t : ℕ) := fun h => hne (Fin.ext h)
      split_ifs <;> omega
    have hm_le : m ≤ M - 1 := by
      dsimp only [m]
      have ht_lt : (t : ℕ) < M := t.isLt
      have hj_lt : (j : ℕ) < M := j.isLt
      split_ifs <;> omega
    have hcos_m : Real.cos (2 * Real.pi * ((t : ℝ) - (j : ℝ)) / (M : ℝ)) =
        Real.cos (2 * Real.pi * (m : ℝ) / (M : ℝ)) := by
      dsimp only [m]
      split_ifs with hle
      · rw [Nat.cast_sub hle]
      · have hlt : (t : ℕ) ≤ (j : ℕ) := le_of_not_ge hle
        rw [Nat.cast_sub hlt, ← Real.cos_neg]
        congr 1
        ring
    rw [hcos_m]
    set φ : ℝ := 2 * Real.pi * (m : ℝ) / (M : ℝ)
    have hm1_r : (1 : ℝ) ≤ (m : ℝ) := Nat.one_le_cast.mpr hm_ge1
    have hφ_ge : 2 * Real.pi / (M : ℝ) ≤ φ := by
      dsimp only [φ]
      rw [div_le_div_iff_of_pos_right hM_pos]
      nlinarith [Real.pi_pos]
    by_cases hφ_le_pi : φ ≤ Real.pi
    · exact Real.cos_le_cos_of_nonneg_of_le_pi hstep_pos.le hφ_le_pi hφ_ge
    · have hφ_gt_pi : Real.pi < φ := lt_of_not_ge hφ_le_pi
      have hsub_le : 2 * Real.pi - φ ≤ Real.pi := by linarith
      have hm_le_r : (m : ℝ) ≤ (M : ℝ) - 1 := by
        have h1 : (m : ℝ) ≤ ((M - 1 : ℕ) : ℝ) := Nat.cast_le.mpr hm_le
        rwa [Nat.cast_sub (by omega : 1 ≤ M), Nat.cast_one] at h1
      have hsub_ge : 2 * Real.pi / (M : ℝ) ≤ 2 * Real.pi - φ := by
        dsimp only [φ]
        have heq : 2 * Real.pi - 2 * Real.pi * (m : ℝ) / (M : ℝ) =
            2 * Real.pi * ((M : ℝ) - (m : ℝ)) / (M : ℝ) := by
          field_simp [hM_pos.ne']
        rw [heq, div_le_div_iff_of_pos_right hM_pos]
        nlinarith [Real.pi_pos]
      rw [← Real.cos_two_pi_sub φ]
      exact Real.cos_le_cos_of_nonneg_of_le_pi hstep_pos.le hsub_le hsub_ge
  linarith

theorem softmax_attention_unbounded_recall {E V : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] [NormedAddCommGroup V] [NormedSpace ℝ V]
    {M : ℕ} (hM : 2 ≤ M) (k : Fin M → E) (v : Fin M → V) {Δ D_v : ℝ}
    (hΔ : 0 < Δ) (hDv : 0 ≤ D_v)
    (hgap : ∀ t j : Fin M, j ≠ t → Δ ≤ inner ℝ (k t) (k t) - inner ℝ (k j) (k t))
    (hdiam : ∀ i j : Fin M, ‖v i - v j‖ ≤ D_v) :
    (∀ ε : ℝ, 0 < ε → ∃ β₀ : ℝ, ∀ β : ℝ, β₀ ≤ β → ∀ t : Fin M,
      ‖kvSoftmaxRecall β k v (k t) - v t‖ ≤ ε) ∧
    (∀ t : Fin M, Tendsto (fun β : ℝ => ‖kvSoftmaxRecall β k v (k t) - v t‖) atTop (nhds 0)) := by
  have hM1_pos : (0 : ℝ) < (M : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (M : ℝ) := Nat.ofNat_le_cast.mpr hM
    linarith
  have hunif : ∀ ε : ℝ, 0 < ε → ∃ β₀ : ℝ, ∀ β : ℝ, β₀ ≤ β → ∀ t : Fin M,
      ‖kvSoftmaxRecall β k v (k t) - v t‖ ≤ ε := by
    intro ε hε
    rcases eq_or_lt_of_le hDv with rfl | hDv_pos
    · refine ⟨0, fun β hβ t => ?_⟩
      have h := (kvSoftmaxRecall_error_le_of_gap (by omega) hβ le_rfl k v (k t) t
        (hgap t) (fun j => hdiam j t)).1
      rw [mul_zero] at h
      exact le_trans h hε.le
    · let β₀ : ℝ := max 0 (Real.log (((M : ℝ) - 1) * D_v / ε) / Δ)
      refine ⟨β₀, fun β hβ t => ?_⟩
      have hβ0 : 0 ≤ β := le_trans (le_max_left _ _) hβ
      have hβ1 : Real.log (((M : ℝ) - 1) * D_v / ε) / Δ ≤ β := le_trans (le_max_right _ _) hβ
      have hlog_le : Real.log (((M : ℝ) - 1) * D_v / ε) ≤ β * Δ := (div_le_iff₀ hΔ).mp hβ1
      have harg_pos : 0 < ((M : ℝ) - 1) * D_v / ε := by positivity
      have hexp_ge : ((M : ℝ) - 1) * D_v / ε ≤ Real.exp (β * Δ) := by
        calc ((M : ℝ) - 1) * D_v / ε
            = Real.exp (Real.log (((M : ℝ) - 1) * D_v / ε)) := (Real.exp_log harg_pos).symm
          _ ≤ Real.exp (β * Δ) := Real.exp_le_exp.mpr hlog_le
      have hden_pos : 0 < ((M : ℝ) - 1) + Real.exp (β * Δ) := by positivity
      have hbound : (((M : ℝ) - 1) / (((M : ℝ) - 1) + Real.exp (β * Δ))) * D_v ≤ ε := by
        rw [div_mul_eq_mul_div, div_le_iff₀ hden_pos]
        have hmul : ((M : ℝ) - 1) * D_v ≤ ε * Real.exp (β * Δ) := by
          have := (div_le_iff₀ hε).mp hexp_ge
          linarith
        nlinarith
      exact le_trans (kvSoftmaxRecall_error_le_of_gap (by omega) hβ0 hDv_pos.le k v (k t) t
        (hgap t) (fun j => hdiam j t)).1 hbound
  refine ⟨hunif, fun t => ?_⟩
  rw [Metric.tendsto_atTop]
  intro ε hε
  rcases hunif (ε / 2) (half_pos hε) with ⟨β₀, hβ₀⟩
  refine ⟨β₀, fun β hβ => ?_⟩
  rw [Real.dist_eq, sub_zero, abs_of_nonneg (norm_nonneg _)]
  linarith [hβ₀ β hβ t]

theorem softmax_attention_log_temp_unbounded_recall {c Δ D_v : ℝ} (hsup : 1 < c * Δ) :
    Tendsto (fun M : ℕ => (1 - logScaledNeedleMass c Δ M) * D_v) atTop (nhds 0) := by
  have h1 := needle_phase_supercritical hsup
  have hsub : Tendsto (fun M : ℕ => 1 - logScaledNeedleMass c Δ M) atTop (nhds 0) := by
    simpa only [sub_self] using (tendsto_const_nhds (x := (1 : ℝ))).sub h1
  simpa only [zero_mul] using hsub.mul_const D_v

/-- Explicit side-by-side Direction 1 separation in `d = 2` for every `M ≥ 3`. -/
theorem softmax_beats_ssm_rank_wall_in_dim2 {M : ℕ} (hM : 3 ≤ M) :
    ∃ (k : Fin M → Fin 2 → ℝ) (v : Fin M → Fin 1 → ℝ) (α : Fin M → ℝ),
      (¬ ∃ S : Matrix (Fin 1) (Fin 2) ℝ, IsInterpolator k v S) ∧
      (∀ S : Matrix (Fin 1) (Fin 2) ℝ,
        0 < ((∑ t : Fin M, α t • v t) ⬝ᵥ (∑ t : Fin M, α t • v t)) / (∑ t : Fin M, (α t) ^ 2) ∧
        ((∑ t : Fin M, α t • v t) ⬝ᵥ (∑ t : Fin M, α t • v t)) / (∑ t : Fin M, (α t) ^ 2) ≤
          ∑ t : Fin M, (S.mulVec (k t) - v t) ⬝ᵥ (S.mulVec (k t) - v t)) ∧
      (∀ ε : ℝ, 0 < ε → ∃ β₀ : ℝ, ∀ β : ℝ, β₀ ≤ β → ∀ t : Fin M,
        ‖kvSoftmaxRecall β (fun i => WithLp.toLp 2 (k i)) (fun i => WithLp.toLp 2 (v i))
          (WithLp.toLp 2 (k t)) - WithLp.toLp 2 (v t)‖ ≤ ε) := by
  let k : Fin M → Fin 2 → ℝ := fun t => (circleKey M t).ofLp
  rcases ssm_associative_recall_rank_wall (d := 2) (p := 1) (by omega) zero_lt_one k with
    ⟨α, v, _, _, _, hno_interp, hfloor⟩
  have hgap_all := circleKey_inner_gap (M := M) (by omega)
  let D_v : ℝ := 2 * ∑ j : Fin M, ‖WithLp.toLp 2 (v j)‖
  have hDv_nn : 0 ≤ D_v := by
    dsimp only [D_v]
    exact mul_nonneg (by norm_num) (Finset.sum_nonneg fun j _ => norm_nonneg _)
  have hdiam : ∀ i j : Fin M, ‖WithLp.toLp 2 (v i) - WithLp.toLp 2 (v j)‖ ≤ D_v := by
    intro i j
    have hi : ‖WithLp.toLp 2 (v i)‖ ≤ ∑ r : Fin M, ‖WithLp.toLp 2 (v r)‖ :=
      Finset.single_le_sum (f := fun r : Fin M => ‖WithLp.toLp 2 (v r)‖)
        (fun r _ => norm_nonneg _) (Finset.mem_univ i)
    have hj : ‖WithLp.toLp 2 (v j)‖ ≤ ∑ r : Fin M, ‖WithLp.toLp 2 (v r)‖ :=
      Finset.single_le_sum (f := fun r : Fin M => ‖WithLp.toLp 2 (v r)‖)
        (fun r _ => norm_nonneg _) (Finset.mem_univ j)
    have htri : ‖WithLp.toLp 2 (v i) - WithLp.toLp 2 (v j)‖ ≤
        ‖WithLp.toLp 2 (v i)‖ + ‖WithLp.toLp 2 (v j)‖ := norm_sub_le _ _
    dsimp only [D_v]
    linarith
  have hsoft := (softmax_attention_unbounded_recall (by omega)
    (fun i => WithLp.toLp 2 (k i)) (fun i => WithLp.toLp 2 (v i))
    hgap_all.1 hDv_nn hgap_all.2 hdiam).1
  exact ⟨k, v, α, hno_interp, hfloor, hsoft⟩

end UnboundedSoftmaxRecall

section ConverseParitySeparation

/-- Single-bit `β = 2` Householder parity transition. -/
noncomputable def householderBitStep {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (k : E) (b : Bool) (s : E) : E :=
  if b then deltaHouseholder 2 k s else s

/-- Streaming `O(1)`-state `β = 2` Householder DeltaNet bitstream parity transducer. -/
noncomputable def householderBitParity {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (k : E) (bits : List Bool) (s₀ : E) : E :=
  bits.foldl (fun s b => householderBitStep k b s) s₀

private theorem householderBitParity_smul {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {k : E} (hk : ‖k‖ = 1) :
    ∀ (bits : List Bool) (c : ℝ),
      householderBitParity k bits (c • k) = ((-1 : ℝ) ^ (bits.count true) * c) • k
  | [], c => by simp [householderBitParity]
  | b :: tl, c => by
      cases b with
      | false =>
          have hstep : householderBitStep k false (c • k) = c • k := rfl
          change householderBitParity k tl (householderBitStep k false (c • k)) = _
          rw [hstep, householderBitParity_smul hk tl c, List.count_cons_of_ne (by decide)]
      | true =>
          have hstep : householderBitStep k true (c • k) = (-c) • k := by
            change deltaHouseholderLM 2 k (c • k) = (-c) • k
            rw [map_smul]
            change c • deltaHouseholder 2 k k = (-c) • k
            rw [deltaHouseholder_two_neg_key hk, smul_neg, neg_smul]
          change householderBitParity k tl (householderBitStep k true (c • k)) = _
          rw [hstep, householderBitParity_smul hk tl (-c), List.count_cons_self, pow_succ]
          congr 1
          ring

/-- Exact unbounded-length `O(1)`-state Householder bitstream parity with unit norm preservation. -/
theorem householderBitParity_eq_exact_parity {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] {k : E} (hk : ‖k‖ = 1) (bits : List Bool) :
    householderBitParity k bits k = (-1 : ℝ) ^ (bits.count true) • k ∧
    inner ℝ k (householderBitParity k bits k) = (-1 : ℝ) ^ (bits.count true) ∧
    ‖householderBitParity k bits k‖ = 1 := by
  have h1 : householderBitParity k bits k = (-1 : ℝ) ^ (bits.count true) • k := by
    have h := householderBitParity_smul hk bits 1
    simpa only [one_smul, mul_one] using h
  refine ⟨h1, ?_, ?_⟩
  · rw [h1, real_inner_smul_right, real_inner_self_eq_norm_sq, hk]
    ring
  · rw [h1, norm_smul, Real.norm_eq_abs, hk, mul_one, abs_pow, abs_neg, abs_one, one_pow]

theorem householderBitParity_replicate_eq_iter {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] {k : E} (hk : ‖k‖ = 1) (m : ℕ) :
    householderBitParity k (List.replicate m true) k = ((deltaHouseholder 2 k)^[m]) k := by
  rw [(householderBitParity_eq_exact_parity hk (List.replicate m true)).1,
    List.count_replicate_self, householder_parity_iter hk m]

theorem householder_parity_ssm_horizon1 {d p : ℕ} (k : Fin d → ℝ) (hk : k ⬝ᵥ k = 1)
    (C : Matrix (Fin p) (Fin d) ℝ) :
    let A := deltaTransitionMatrix 1 2 k
    A * A = 1 ∧
    (∀ m : ℕ, (A ^ m) *ᵥ k = (-1 : ℝ) ^ m • k) ∧
    (∀ x y : Fin d → ℝ,
      FutureEquivalent (ssmSystem A C) () x y ↔ DepthRelation (ssmSystem A C) 1 () x y) := by
  intro A
  have hsq : A * A = 1 := by
    have h := deltaTransitionMatrix_reflection_sq (1 : ℝ) k hk
    simpa only [one_pow, one_smul] using h
  have hstep1 : A *ᵥ k = (-1 : ℝ) • k := by
    have h2 := deltaTransitionMatrix_mulVec_eq_gatedDeltaOp 1 2 k k
    have hk_norm : ‖WithLp.toLp 2 k‖ = 1 := by
      have hsqk : ‖WithLp.toLp 2 k‖ ^ 2 = 1 := by
        rw [EuclideanSpace.norm_sq_eq]
        have hdot : ∑ i : Fin d, ‖k i‖ ^ 2 = k ⬝ᵥ k := by
          unfold dotProduct
          refine Finset.sum_congr rfl fun i _ => ?_
          rw [Real.norm_eq_abs, sq_abs, sq]
        rw [hdot, hk]
      have hs := congrArg Real.sqrt hsqk
      simpa only [Real.sqrt_sq (norm_nonneg _), Real.sqrt_one] using hs
    have hg : gatedDeltaOp 1 2 (WithLp.toLp 2 k) (WithLp.toLp 2 k) =
        (-1 : ℝ) • WithLp.toLp 2 k := by
      unfold gatedDeltaOp
      rw [one_smul, deltaHouseholder_two_neg_key hk_norm, neg_one_smul]
    rw [hg] at h2
    ext i
    exact congrArg (fun z : EuclideanSpace ℝ (Fin d) => z.ofLp i) h2
  have hpow : ∀ m : ℕ, (A ^ m) *ᵥ k = (-1 : ℝ) ^ m • k := by
    intro m
    induction m with
    | zero => simp
    | succ n ih =>
        rw [pow_succ', ← Matrix.mulVec_mulVec, ih, Matrix.mulVec_smul, hstep1, smul_smul,
          pow_succ]
  exact ⟨hsq, hpow, householder_ssm_stabilizes_at_one 1 2 k hk C⟩

/-- **Direction 2 — Converse Parity / State-Tracking Separation:**
a `d = 1` (`O(1)`-state) Householder `β = 2` DeltaNet computes exact binary parity with unit norm
and horizon-1 observability collapse over arbitrary-length bitstreams, whereas fixed-temperature
Softmax attention disperses to `0` as `N → ∞` and incurs an exact `log N` logit-margin tax. -/
theorem householder_parity_vs_fixed_temp_attention (β_fixed Δ_fixed : ℝ) :
    (let kVec : EuclideanSpace ℝ (Fin 1) := WithLp.toLp 2 (fun _ => 1)
     let k : Fin 1 → ℝ := fun _ => 1
     let A := deltaTransitionMatrix 1 2 k
     let C : Matrix (Fin 1) (Fin 1) ℝ := 1
     ‖kVec‖ = 1 ∧
     (∀ bits : List Bool,
       householderBitParity kVec bits kVec = (-1 : ℝ) ^ (bits.count true) • kVec ∧
       inner ℝ kVec (householderBitParity kVec bits kVec) = (-1 : ℝ) ^ (bits.count true) ∧
       ‖householderBitParity kVec bits kVec‖ = 1) ∧
     (∀ m : ℕ, (A ^ m) *ᵥ k = (-1 : ℝ) ^ m • k) ∧
     (∀ x y : Fin 1 → ℝ,
       FutureEquivalent (ssmSystem A C) () x y ↔ DepthRelation (ssmSystem A C) 1 () x y)) ∧
    Tendsto (fun N : ℕ => needleMassBound N β_fixed Δ_fixed) atTop (nhds 0) ∧
    (∀ {N : ℕ}, 2 ≤ N → ∀ {τ : ℝ}, 0 < τ → τ < 1 →
      (τ ≤ needleMassBound N β_fixed Δ_fixed ↔
        Real.log ((τ / (1 - τ)) * ((N : ℝ) - 1)) ≤ β_fixed * Δ_fixed)) := by
  let kVec : EuclideanSpace ℝ (Fin 1) := WithLp.toLp 2 (fun _ => 1)
  let k : Fin 1 → ℝ := fun _ => 1
  have hk_norm : ‖kVec‖ = 1 := by
    have hsq : ‖kVec‖ ^ 2 = 1 := by
      rw [EuclideanSpace.norm_sq_eq]
      simp [kVec]
    have h := congrArg Real.sqrt hsq
    simpa only [Real.sqrt_sq (norm_nonneg _), Real.sqrt_one] using h
  have hkk : k ⬝ᵥ k = 1 := by simp [k, dotProduct]
  have hssm := householder_parity_ssm_horizon1 k hkk (1 : Matrix (Fin 1) (Fin 1) ℝ)
  refine ⟨⟨hk_norm, fun bits => householderBitParity_eq_exact_parity hk_norm bits,
    hssm.2.1, hssm.2.2⟩,
    needle_mass_const_temp_tendsto_zero β_fixed Δ_fixed,
    fun {_} hN {τ} hτ0 hτ1 => needle_mass_ge_iff_log_margin hN β_fixed Δ_fixed (τ := τ) hτ0 hτ1⟩

end ConverseParitySeparation

section HybridDominance

/-- 2-component hybrid architecture pairing KV-cache Softmax Attention associative recall with an
`O(1)`-state `β = 2` Householder DeltaNet state-tracking channel. -/
structure HybridAttentionDeltaNet (E V S : Type*) [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [NormedAddCommGroup V] [NormedSpace ℝ V] [NormedAddCommGroup S] [InnerProductSpace ℝ S] where
  parityKey : S
  parityKey_unit : ‖parityKey‖ = 1

/-- Associative-recall channel of a `HybridAttentionDeltaNet`. -/
noncomputable def HybridAttentionDeltaNet.recall {E V S : Type*}
    [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [NormedAddCommGroup V] [NormedSpace ℝ V]
    [NormedAddCommGroup S] [InnerProductSpace ℝ S]
    (_H : HybridAttentionDeltaNet E V S) {M : ℕ} (β : ℝ) (k : Fin M → E) (v : Fin M → V)
    (q : E) : V :=
  kvSoftmaxRecall β k v q

/-- Exact `O(1)`-state parity-tracking channel of a `HybridAttentionDeltaNet`. -/
noncomputable def HybridAttentionDeltaNet.trackParity {E V S : Type*}
    [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [NormedAddCommGroup V] [NormedSpace ℝ V]
    [NormedAddCommGroup S] [InnerProductSpace ℝ S]
    (H : HybridAttentionDeltaNet E V S) (bits : List Bool) : ℝ :=
  inner ℝ H.parityKey (householderBitParity H.parityKey bits H.parityKey)

/-- **Hybrid Architecture Strict Dominance Corollary:**
simultaneously breaks the `M > d = 2` linear-SSM associative-recall rank wall and the
fixed-temperature Softmax attention long-context dispersion barrier. -/
theorem hybrid_attention_deltanet_strictly_dominates {M : ℕ} (hM : 3 ≤ M)
    (β_fixed Δ_fixed : ℝ) :
    ∃ (H : HybridAttentionDeltaNet (EuclideanSpace ℝ (Fin 2)) (EuclideanSpace ℝ (Fin 1))
        (EuclideanSpace ℝ (Fin 1)))
      (k : Fin M → Fin 2 → ℝ) (v : Fin M → Fin 1 → ℝ) (α : Fin M → ℝ),
      (¬ ∃ S : Matrix (Fin 1) (Fin 2) ℝ, IsInterpolator k v S) ∧
      (∀ S : Matrix (Fin 1) (Fin 2) ℝ,
        0 < ((∑ t : Fin M, α t • v t) ⬝ᵥ (∑ t : Fin M, α t • v t)) / (∑ t : Fin M, (α t) ^ 2) ∧
        ((∑ t : Fin M, α t • v t) ⬝ᵥ (∑ t : Fin M, α t • v t)) / (∑ t : Fin M, (α t) ^ 2) ≤
          ∑ t : Fin M, (S.mulVec (k t) - v t) ⬝ᵥ (S.mulVec (k t) - v t)) ∧
      (∀ ε : ℝ, 0 < ε → ∃ β₀ : ℝ, ∀ β : ℝ, β₀ ≤ β → ∀ t : Fin M,
        ‖H.recall β (fun i => WithLp.toLp 2 (k i)) (fun i => WithLp.toLp 2 (v i))
          (WithLp.toLp 2 (k t)) - WithLp.toLp 2 (v t)‖ ≤ ε) ∧
      (∀ bits : List Bool, H.trackParity bits = (-1 : ℝ) ^ (bits.count true)) ∧
      (∀ x y : Fin 1 → ℝ,
        FutureEquivalent (ssmSystem (deltaTransitionMatrix 1 2 (fun _ => 1))
          (1 : Matrix (Fin 1) (Fin 1) ℝ)) () x y ↔
        DepthRelation (ssmSystem (deltaTransitionMatrix 1 2 (fun _ => 1))
          (1 : Matrix (Fin 1) (Fin 1) ℝ)) 1 () x y) ∧
      Tendsto (fun N : ℕ => needleMassBound N β_fixed Δ_fixed) atTop (nhds 0) := by
  rcases softmax_beats_ssm_rank_wall_in_dim2 hM with ⟨k, v, α, hno_interp, hfloor, hsoft⟩
  have hdir2 := householder_parity_vs_fixed_temp_attention β_fixed Δ_fixed
  let kVec : EuclideanSpace ℝ (Fin 1) := WithLp.toLp 2 (fun _ => 1)
  have hk_norm : ‖kVec‖ = 1 := hdir2.1.1
  let H : HybridAttentionDeltaNet (EuclideanSpace ℝ (Fin 2)) (EuclideanSpace ℝ (Fin 1))
      (EuclideanSpace ℝ (Fin 1)) :=
    { parityKey := kVec, parityKey_unit := hk_norm }
  refine ⟨H, k, v, α, hno_interp, hfloor, hsoft, ?_, hdir2.1.2.2.2, hdir2.2.1⟩
  intro bits
  exact (hdir2.1.2.1 bits).2.1

end HybridDominance

/-! ============================================================================
    PART VI: MULTI-GENERATOR REDUCED-KRYLOV COLLAPSE & HORIZON-INDEPENDENT
             SELECTIVE-SSM ZASLAVSKY CAPACITY WALL
    ============================================================================ -/

section ReducedKrylovCrystallization

/-- The scalar-constant submodule `k · 1 ≤ P.functionAlgebra`. -/
def constSubmodule {k : Type*} [Field k] (P : PolynomialMechanics k) :
    Submodule k P.functionAlgebra :=
  LinearMap.range (Algebra.linearMap k P.functionAlgebra)

/-- The depth-`n` augmented future submodule
`V_n = constSubmodule P ⊔ span_k { T_w^* o | |w| ≤ n }`. -/
def tildeFutureModule {k : Type*} [Field k] (P : PolynomialMechanics k)
    (G : GeneratorRoster (totalDoctrine P)) (n : ℕ) :
    Submodule k P.functionAlgebra :=
  constSubmodule P ⊔ Submodule.span k
    {f | ∃ (w : List (G.Generator PUnit.unit)) (o : P.Observation),
      w.length ≤ n ∧ wordPullback P G w (P.observe o) = f}

/-- The reduced future rank `r̄ = dim_k (F_G / (F_G ∩ k·1))` realized as the finrank of the
quotient image `(futureModule P G).map (constSubmodule P).mkQ`. -/
noncomputable def reducedFutureRank {k : Type*} [Field k] (P : PolynomialMechanics k)
    (G : GeneratorRoster (totalDoctrine P)) : ℕ :=
  Module.finrank k ((futureModule P G).map (constSubmodule P).mkQ)

theorem mem_constSubmodule_iff {k : Type*} [Field k] (P : PolynomialMechanics k)
    (f : P.functionAlgebra) :
    f ∈ constSubmodule P ↔ ∃ c : k, algebraMap k P.functionAlgebra c = f :=
  Iff.rfl

theorem constSubmodule_eval_eq {k : Type*} [Field k] (P : PolynomialMechanics k)
    {f : P.functionAlgebra} (hf : f ∈ constSubmodule P) (x y : P.State) :
    (f : P.State → k) x = (f : P.State → k) y := by
  rcases hf with ⟨c, rfl⟩
  rfl

theorem generatorPullback_eq_self_of_mem_constSubmodule {k : Type*} [Field k]
    (P : PolynomialMechanics k) (a : P.Generator) {f : P.functionAlgebra}
    (hf : f ∈ constSubmodule P) :
    generatorPullback P a f = f := by
  rcases hf with ⟨c, rfl⟩
  exact (generatorPullback P a).commutes c

theorem constSubmodule_le_tildeFutureModule {k : Type*} [Field k] (P : PolynomialMechanics k)
    (G : GeneratorRoster (totalDoctrine P)) (n : ℕ) :
    constSubmodule P ≤ tildeFutureModule P G n :=
  le_sup_left

theorem wordPullback_mem_tildeFutureModule {k : Type*} [Field k] (P : PolynomialMechanics k)
    (G : GeneratorRoster (totalDoctrine P)) {n : ℕ}
    (w : List (G.Generator PUnit.unit)) (o : P.Observation) (hw : w.length ≤ n) :
    wordPullback P G w (P.observe o) ∈ tildeFutureModule P G n :=
  Submodule.mem_sup_right (Submodule.subset_span ⟨w, o, hw, rfl⟩)

theorem observe_mem_tildeFutureModule {k : Type*} [Field k] (P : PolynomialMechanics k)
    (G : GeneratorRoster (totalDoctrine P)) (n : ℕ) (o : P.Observation) :
    P.observe o ∈ tildeFutureModule P G n := by
  simpa only [wordPullback_nil] using
    wordPullback_mem_tildeFutureModule P G [] o (Nat.zero_le n)

theorem tildeFutureModule_mono {k : Type*} [Field k] (P : PolynomialMechanics k)
    (G : GeneratorRoster (totalDoctrine P)) {m n : ℕ} (hmn : m ≤ n) :
    tildeFutureModule P G m ≤ tildeFutureModule P G n := by
  refine sup_le_sup_left (Submodule.span_mono ?_) (constSubmodule P)
  rintro f ⟨w, o, hw, rfl⟩
  exact ⟨w, o, hw.trans hmn, rfl⟩

theorem tildeFutureModule_le_sup_futureModule {k : Type*} [Field k] (P : PolynomialMechanics k)
    (G : GeneratorRoster (totalDoctrine P)) (n : ℕ) :
    tildeFutureModule P G n ≤ constSubmodule P ⊔ futureModule P G := by
  refine sup_le_sup_left (Submodule.span_mono ?_) (constSubmodule P)
  rintro f ⟨w, o, _, rfl⟩
  exact ⟨w, o, rfl⟩

theorem tildeFutureModule_map_mkQ_le {k : Type*} [Field k] (P : PolynomialMechanics k)
    (G : GeneratorRoster (totalDoctrine P)) (n : ℕ) :
    (tildeFutureModule P G n).map (constSubmodule P).mkQ ≤
      (futureModule P G).map (constSubmodule P).mkQ := by
  intro q hq
  rcases Submodule.mem_map.mp hq with ⟨f, hf, rfl⟩
  have hf' : f ∈ constSubmodule P ⊔ futureModule P G :=
    tildeFutureModule_le_sup_futureModule P G n hf
  rcases Submodule.mem_sup.mp hf' with ⟨c, hc, g, hg, rfl⟩
  refine Submodule.mem_map.mpr ⟨g, hg, ?_⟩
  rw [map_add]
  have hc0 : (constSubmodule P).mkQ c = 0 :=
    (Submodule.Quotient.mk_eq_zero (constSubmodule P)).mpr hc
  rw [hc0, zero_add]

theorem generatorPullback_mem_tildeFutureModule_succ {k : Type*} [Field k]
    (P : PolynomialMechanics k) (G : GeneratorRoster (totalDoctrine P))
    (n : ℕ) (a : G.Generator PUnit.unit) {f : P.functionAlgebra}
    (hf : f ∈ tildeFutureModule P G n) :
    generatorPullback P a.1 f ∈ tildeFutureModule P G (n + 1) := by
  rcases Submodule.mem_sup.mp hf with ⟨c, hc, s, hs, rfl⟩
  clear hf
  rw [map_add, generatorPullback_eq_self_of_mem_constSubmodule P a.1 hc]
  refine Submodule.add_mem _ (constSubmodule_le_tildeFutureModule P G (n + 1) hc) ?_
  induction hs using Submodule.span_induction with
  | mem g hg =>
    rcases hg with ⟨w, o, hw, rfl⟩
    have hlen : (a :: w).length ≤ n + 1 := Nat.succ_le_succ hw
    simpa only [wordPullback_cons] using
      wordPullback_mem_tildeFutureModule P G (a :: w) o hlen
  | zero =>
    rw [map_zero]
    exact (tildeFutureModule P G (n + 1)).zero_mem
  | add g₁ g₂ _ _ ih₁ ih₂ =>
    rw [map_add]
    exact (tildeFutureModule P G (n + 1)).add_mem ih₁ ih₂
  | smul r g _ ih =>
    rw [map_smul]
    exact (tildeFutureModule P G (n + 1)).smul_mem r ih

theorem futureModule_le_tildeFutureModule_of_succ_le {k : Type*} [Field k]
    (P : PolynomialMechanics k) (G : GeneratorRoster (totalDoctrine P)) (n : ℕ)
    (hplat : tildeFutureModule P G (n + 1) ≤ tildeFutureModule P G n) :
    futureModule P G ≤ tildeFutureModule P G n :=
  futureModule_le_of_observe_mem_of_pullback_stable P G (tildeFutureModule P G n)
    (observe_mem_tildeFutureModule P G n)
    (fun a _ hf => hplat (generatorPullback_mem_tildeFutureModule_succ P G n a hf))

private theorem tildeFutureModule_le_of_map_mkQ_le {k : Type*} [Field k]
    (P : PolynomialMechanics k) (G : GeneratorRoster (totalDoctrine P)) {m n : ℕ}
    (hle : (tildeFutureModule P G m).map (constSubmodule P).mkQ ≤
      (tildeFutureModule P G n).map (constSubmodule P).mkQ) :
    tildeFutureModule P G m ≤ tildeFutureModule P G n := by
  intro f hf
  have hmf : (constSubmodule P).mkQ f ∈ (tildeFutureModule P G n).map (constSubmodule P).mkQ :=
    hle (Submodule.mem_map_of_mem hf)
  rcases Submodule.mem_map.mp hmf with ⟨g, hg, hfg⟩
  have hdiff : f - g ∈ constSubmodule P := by
    rw [← Submodule.Quotient.mk_eq_zero]
    change (constSubmodule P).mkQ (f - g) = 0
    rw [map_sub, hfg, sub_self]
  have hsum : g + (f - g) = f := add_sub_cancel g f
  rw [← hsum]
  exact (tildeFutureModule P G n).add_mem hg (constSubmodule_le_tildeFutureModule P G n hdiff)

/-- **Reduced-Krylov Stabilization Theorem:**
for any finite-dimensional polynomial future module, `futureModule P G` is captured inside
`tildeFutureModule P G (reducedFutureRank P G - 1)`. -/
theorem futureModule_le_tildeFutureModule_reducedFutureRank_sub_one
    {k : Type*} [Field k] (P : PolynomialMechanics k) (G : GeneratorRoster (totalDoctrine P))
    [FiniteDimensional k (futureModule P G)] :
    futureModule P G ≤ tildeFutureModule P G (reducedFutureRank P G - 1) := by
  classical
  let qTop : Submodule k (P.functionAlgebra ⧸ constSubmodule P) :=
    (futureModule P G).map (constSubmodule P).mkQ
  let qChain : ℕ → Submodule k (P.functionAlgebra ⧸ constSubmodule P) :=
    fun n => (tildeFutureModule P G n).map (constSubmodule P).mkQ
  haveI : FiniteDimensional k qTop := Module.Finite.map (futureModule P G) (constSubmodule P).mkQ
  have hqle : ∀ n, qChain n ≤ qTop := tildeFutureModule_map_mkQ_le P G
  haveI : ∀ n, FiniteDimensional k (qChain n) :=
    fun n => Submodule.finiteDimensional_of_le (hqle n)
  let r : ℕ := reducedFutureRank P G
  change futureModule P G ≤ tildeFutureModule P G (r - 1)
  by_cases hr0 : r = 0
  · have hbot : qTop = ⊥ := Submodule.finrank_eq_zero.mp hr0
    intro f hf
    have hmk : (constSubmodule P).mkQ f = 0 := by
      have hmem : (constSubmodule P).mkQ f ∈ qTop := Submodule.mem_map_of_mem hf
      rw [hbot, Submodule.mem_bot] at hmem
      exact hmem
    have hc : f ∈ constSubmodule P := (Submodule.Quotient.mk_eq_zero (constSubmodule P)).mp hmk
    exact constSubmodule_le_tildeFutureModule P G (r - 1) hc
  · have hr1 : 1 ≤ r := Nat.pos_of_ne_zero hr0
    by_contra hnot
    have hq0_ne : qChain 0 ≠ ⊥ := by
      intro hbot0
      have hobs_const : ∀ o : P.Observation, P.observe o ∈ constSubmodule P := fun o => by
        have hmem : (constSubmodule P).mkQ (P.observe o) ∈ qChain 0 :=
          Submodule.mem_map_of_mem (observe_mem_tildeFutureModule P G 0 o)
        rw [hbot0, Submodule.mem_bot] at hmem
        exact (Submodule.Quotient.mk_eq_zero (constSubmodule P)).mp hmem
      have hF_const : futureModule P G ≤ constSubmodule P :=
        futureModule_le_of_observe_mem_of_pullback_stable P G (constSubmodule P) hobs_const
          (fun a _ hf => by
            rw [generatorPullback_eq_self_of_mem_constSubmodule P a.1 hf]
            exact hf)
      exact hnot (hF_const.trans (constSubmodule_le_tildeFutureModule P G (r - 1)))
    have hq0_pos : 1 ≤ Module.finrank k (qChain 0) := by
      have hne0 : Module.finrank k (qChain 0) ≠ 0 :=
        fun hz => hq0_ne (Submodule.finrank_eq_zero.mp hz)
      omega
    have hstrict : ∀ j : ℕ, j ≤ r - 1 → qChain j < qChain (j + 1) := fun j hj => by
      have hle_step : qChain j ≤ qChain (j + 1) :=
        Submodule.map_mono (tildeFutureModule_mono P G (Nat.le_succ j))
      refine lt_of_le_of_ne hle_step fun heq => ?_
      have hplat : tildeFutureModule P G (j + 1) ≤ tildeFutureModule P G j :=
        tildeFutureModule_le_of_map_mkQ_le P G heq.ge
      have hF_le : futureModule P G ≤ tildeFutureModule P G j :=
        futureModule_le_tildeFutureModule_of_succ_le P G j hplat
      exact hnot (hF_le.trans (tildeFutureModule_mono P G hj))
    have hclimb : ∀ m : ℕ, m ≤ r → m + 1 ≤ Module.finrank k (qChain m) := by
      intro m
      induction m with
      | zero => intro _; simpa using hq0_pos
      | succ m ih =>
        intro hm
        have hlt : qChain m < qChain (m + 1) := hstrict m (by omega)
        have hfin_lt : Module.finrank k (qChain m) < Module.finrank k (qChain (m + 1)) :=
          Submodule.finrank_lt_finrank_of_lt hlt
        have ihm := ih (by omega)
        omega
    have hr_climb : r + 1 ≤ Module.finrank k (qChain r) := hclimb r le_rfl
    have hr_le : Module.finrank k (qChain r) ≤ r := Submodule.finrank_mono (hqle r)
    omega

theorem depthRelation_typedSystem_iff_wordLength
    {k : Type*} [Field k] (P : PolynomialMechanics k) (G : GeneratorRoster (totalDoctrine P)) :
    ∀ (n : ℕ) (x y : P.State),
      DepthRelation (typedSystem P G) n PUnit.unit x y ↔
        ∀ (w : List (G.Generator PUnit.unit)) (o : P.Observation),
          w.length ≤ n →
            (wordPullback P G w (P.observe o) : P.State → k) x =
              (wordPullback P G w (P.observe o) : P.State → k) y
  | 0, x, y => by
    constructor
    · intro h w o hw
      cases w with
      | nil => exact h o
      | cons _ _ => simp at hw
    · intro h o
      exact h [] o le_rfl
  | n + 1, x, y => by
    constructor
    · rintro ⟨hpres, hstep⟩ w o hw
      cases w with
      | nil => exact hpres o
      | cons a w' =>
        have ha := hstep a
        cases ha with
        | live _ _ hrel =>
          have hw' : w'.length ≤ n := Nat.le_of_succ_le_succ hw
          have hih := (depthRelation_typedSystem_iff_wordLength P G n
            (P.transition a.1 x) (P.transition a.1 y)).mp hrel w' o hw'
          simpa only [wordPullback_cons, generatorPullback_apply] using hih
    · intro hall
      refine ⟨fun o => hall [] o (Nat.zero_le _), fun a => ?_⟩
      change OutcomeDoctrine.Outcome.Rel (DepthRelation (typedSystem P G) n)
        (.live PUnit.unit PUnit.unit (P.transition a.1 x))
        (.live PUnit.unit PUnit.unit (P.transition a.1 y))
      exact @OutcomeDoctrine.Outcome.Rel.live
        (totalDoctrine P)
        (fun _ => P.State)
        (fun _ => P.State)
        PUnit.unit
        a.1
        (DepthRelation (typedSystem P G) n)
        PUnit.unit
        PUnit.unit
        (P.transition a.1 x)
        (P.transition a.1 y)
        ((depthRelation_typedSystem_iff_wordLength P G n
          (P.transition a.1 x) (P.transition a.1 y)).mpr fun w' o hw' => by
          have hcons := hall (a :: w') o (Nat.succ_le_succ hw')
          simpa only [wordPullback_cons, generatorPullback_apply] using hcons)

theorem depthRelation_typedSystem_iff_tildeFutureModule
    {k : Type*} [Field k] (P : PolynomialMechanics k) (G : GeneratorRoster (totalDoctrine P))
    (n : ℕ) (x y : P.State) :
    DepthRelation (typedSystem P G) n PUnit.unit x y ↔
      ∀ f ∈ tildeFutureModule P G n, (f : P.State → k) x = (f : P.State → k) y := by
  rw [depthRelation_typedSystem_iff_wordLength]
  constructor
  · intro hword f hf
    rcases Submodule.mem_sup.mp hf with ⟨c, hc, s, hs, rfl⟩
    clear hf
    have hc_eq : (c : P.State → k) x = (c : P.State → k) y := constSubmodule_eval_eq P hc x y
    have hs_eq : (s : P.State → k) x = (s : P.State → k) y := by
      induction hs using Submodule.span_induction with
      | mem g hg =>
        rcases hg with ⟨w, o, hw, rfl⟩
        exact hword w o hw
      | zero => rfl
      | add g₁ g₂ _ _ ih₁ ih₂ => exact congrArg₂ (· + ·) ih₁ ih₂
      | smul r g _ ih => exact congrArg (fun z => r * z) ih
    exact congrArg₂ (· + ·) hc_eq hs_eq
  · intro hmod w o hw
    exact hmod _ (wordPullback_mem_tildeFutureModule P G w o hw)

/-- **Multi-Generator Reduced-Krylov Collapse Law:**
for any polynomial mechanics `P` over a field `k` and any generator roster `G` with
`FiniteDimensional k (futureModule P G)`, full infinite-horizon `FutureEquivalent` collapses
identically to `DepthRelation (reducedFutureRank P G - 1)`. -/
theorem polynomial_reduced_krylov_crystallization
    {k : Type*} [Field k] (P : PolynomialMechanics k) (G : GeneratorRoster (totalDoctrine P))
    [FiniteDimensional k (futureModule P G)] (x y : P.State) :
    FutureEquivalent (typedSystem P G) PUnit.unit x y ↔
      DepthRelation (typedSystem P G) (reducedFutureRank P G - 1) PUnit.unit x y := by
  constructor
  · intro h
    exact h (reducedFutureRank P G - 1)
  · intro hdepth
    rw [futureEquivalent_iff_moduleFiber]
    have htilde := (depthRelation_typedSystem_iff_tildeFutureModule P G
      (reducedFutureRank P G - 1) x y).mp hdepth
    have hsub := futureModule_le_tildeFutureModule_reducedFutureRank_sub_one P G
    intro f
    exact htilde f.1 (hsub f.2)

end ReducedKrylovCrystallization

section SubspaceReLUWall

theorem subspace_strict_chambers_le_zaslavsky
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    {m : ℕ} (W : Submodule ℝ E) (w : Fin m → E) (b : Fin m → ℝ)
    (hw : ∀ i : Fin m, w i ∈ W) (S : Finset (Fin m → Bool))
    (hS : ∀ σ ∈ S, ∃ x : E,
      ∀ i : Fin m, if σ i then 0 < inner ℝ (w i) x + b i else inner ℝ (w i) x + b i < 0) :
    S.card ≤ zaslavskySum m (Module.finrank ℝ W) := by
  haveI : CompleteSpace W := FiniteDimensional.complete ℝ W
  haveI : W.HasOrthogonalProjection := Submodule.HasOrthogonalProjection.ofCompleteSpace W
  let wW : Fin m → W := fun i => ⟨w i, hw i⟩
  let L : Fin m → W →ₗ[ℝ] ℝ := fun i => (innerSL ℝ (wW i)).toLinearMap
  refine zaslavsky_region_bound m (Module.finrank ℝ W) le_rfl L b S fun σ hσ => ?_
  obtain ⟨x, hx⟩ := hS σ hσ
  have hx_sup : x ∈ W ⊔ Wᗮ := by
    rw [W.sup_orthogonal_of_hasOrthogonalProjection]
    trivial
  rcases Submodule.mem_sup.mp hx_sup with ⟨p, hpW, q, hqOrth, rfl⟩
  refine ⟨⟨p, hpW⟩, fun i => ?_⟩
  have hq_zero : inner ℝ (w i) q = 0 :=
    (Submodule.mem_orthogonal W q).mp hqOrth (w i) (hw i)
  have hL : L i ⟨p, hpW⟩ + b i = inner ℝ (w i) (p + q) + b i := by
    change inner ℝ (w i) p + b i = inner ℝ (w i) (p + q) + b i
    rw [inner_add_right, hq_zero, add_zero]
  rw [hL]
  exact hx i

/-- Subspace-restricted 1-layer ReLU disconnected-island Zaslavsky capacity wall. -/
theorem subspace_relu1Layer_disconnected_islands_le_zaslavsky
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    {m N : ℕ} (W : Submodule ℝ E) (c : ℝ) (u : E) (a b : Fin m → ℝ) (w : Fin m → E)
    (hw : ∀ i : Fin m, w i ∈ W) (pts : Fin N → E)
    (hpos : ∀ j : Fin N, 0 < relu1Layer c u a b w (pts j))
    (hdisconn : ∀ j₁ j₂ : Fin N, j₁ ≠ j₂ →
      ¬ CellJoined (fun x => @decide (0 < relu1Layer c u a b w x) (Classical.propDecidable _))
          true (pts j₁) (pts j₂)) :
    N ≤ zaslavskySum m (Module.finrank ℝ W) := by
  classical
  let D : E → Bool := fun x => @decide (0 < relu1Layer c u a b w x) (Classical.propDecidable _)
  let act : Finset (Fin m) := Finset.univ.filter fun i => w i ≠ 0
  have hopen : IsOpen (DecisionCell D true) := by
    have : DecisionCell D true = (relu1Layer c u a b w) ⁻¹' Set.Ioi 0 := by
      ext x; simp [DecisionCell, D]
    rw [this]
    exact isOpen_Ioi.preimage (relu1Layer_continuous c u a b w)
  have hex_int : ∀ k : Fin N, ∃ y : E,
      CellJoined D true (pts k) y ∧ 0 < relu1Layer c u a b w y ∧
      ∀ i ∈ act, inner ℝ (w i) y + b i ≠ 0 := fun k => by
    obtain ⟨r, hr, hball⟩ := Metric.isOpen_iff.mp hopen (pts k) (by simp [DecisionCell, D, hpos k])
    obtain ⟨y, hy_ball, hy_avoid⟩ := exists_ball_point_avoiding_hyperplanes act w b
      (fun _ hi => (Finset.mem_filter.mp hi).2) (pts k) hr
    have hj := ((convex_ball (pts k) r).isPathConnected ⟨pts k, Metric.mem_ball_self hr⟩).joinedIn
      (pts k) (Metric.mem_ball_self hr) y hy_ball
    exact ⟨y, hj.mono hball, by simpa [DecisionCell, D] using hball hy_ball, hy_avoid⟩
  choose y hy_join hy_pos hy_avoid using hex_int
  let kAct : ℕ := act.card
  let eAct : Fin kAct ≃ {i : Fin m // i ∈ act} :=
    (Fintype.equivFinOfCardEq (Fintype.card_coe act)).symm
  let wAct : Fin kAct → E := fun j => w (eAct j).1
  let bAct : Fin kAct → ℝ := fun j => b (eAct j).1
  let sig : Fin N → (Fin kAct → Bool) := fun p j => decide (0 < inner ℝ (wAct j) (y p) + bAct j)
  have hsig_inj : Function.Injective sig := fun p₁ p₂ hEq => by_contra fun hne => by
    let σFull : Fin m → Bool := fun i => decide (0 ≤ inner ℝ (w i) (y p₁) + b i)
    have hp1 : y p₁ ∈ ClosedSignCell w b σFull := fun i => by
      dsimp only [σFull]
      by_cases h : 0 ≤ inner ℝ (w i) (y p₁) + b i
      · simp [h]
      · simp [h]; linarith
    have hp2 : y p₂ ∈ ClosedSignCell w b σFull := fun i => by
      dsimp only [σFull]
      by_cases hact : i ∈ act
      · let j := eAct.symm ⟨i, hact⟩
        have hsig_j := congrFun hEq j
        have hj_eq : (eAct j).1 = i := congrArg Subtype.val (eAct.apply_symm_apply ⟨i, hact⟩)
        simp only [sig, wAct, bAct, hj_eq] at hsig_j
        by_cases h1 : 0 < inner ℝ (w i) (y p₁) + b i
        · have h2 : 0 < inner ℝ (w i) (y p₂) + b i :=
            of_decide_eq_true (hsig_j ▸ decide_eq_true h1)
          simp [h1.le, h2.le]
        · have hlt1 : inner ℝ (w i) (y p₁) + b i < 0 :=
            lt_of_le_of_ne (not_lt.mp h1) (hy_avoid p₁ i hact)
          have h2 : ¬ 0 < inner ℝ (w i) (y p₂) + b i :=
            of_decide_eq_false (hsig_j ▸ decide_eq_false h1)
          have hlt2 : inner ℝ (w i) (y p₂) + b i < 0 :=
            lt_of_le_of_ne (not_lt.mp h2) (hy_avoid p₂ i hact)
          simp [not_le.mpr hlt1, hlt2.le]
      · have hw0 : w i = 0 :=
          by_contra fun h => hact (Finset.mem_filter.mpr ⟨Finset.mem_univ i, h⟩)
        simp only [hw0, inner_zero_left, zero_add]
        by_cases hbi : 0 ≤ b i
        · simp [hbi]
        · simp [hbi]; linarith
    have hjoin_y : CellJoined D true (y p₁) (y p₂) :=
      (((relu1Layer_pos_on_signCell_convex c u a b w σFull).isPathConnected
        ⟨y p₁, hp1, hy_pos p₁⟩).joinedIn (y p₁) ⟨hp1, hy_pos p₁⟩ (y p₂) ⟨hp2, hy_pos p₂⟩).mono
        fun z hz => by simp [DecisionCell, D, hz.2]
    exact hdisconn p₁ p₂ hne
      (cellJoined_trans (hy_join p₁) (cellJoined_trans hjoin_y (cellJoined_symm (hy_join p₂))))
  let S : Finset (Fin kAct → Bool) := Finset.univ.image sig
  have hS_card : S.card = N := by
    rw [Finset.card_image_of_injective _ hsig_inj, Finset.card_fin]
  have hS_real : ∀ σ ∈ S, ∃ x : E,
      ∀ j : Fin kAct, if σ j then 0 < inner ℝ (wAct j) x + bAct j
        else inner ℝ (wAct j) x + bAct j < 0 := by
    intro σ hσ
    obtain ⟨p, _, rfl⟩ := Finset.mem_image.mp hσ
    refine ⟨y p, fun j => ?_⟩
    dsimp only [sig]
    by_cases h : 0 < inner ℝ (wAct j) (y p) + bAct j
    · simp [h]
    · simp only [h, decide_false, Bool.false_eq_true, ↓reduceIte]
      exact lt_of_le_of_ne (not_lt.mp h) (hy_avoid p (eAct j).1 (eAct j).2)
  have hbound : S.card ≤ zaslavskySum kAct (Module.finrank ℝ W) :=
    subspace_strict_chambers_le_zaslavsky W wAct bAct (fun j => hw (eAct j).1) S hS_real
  exact le_trans (hS_card ▸ hbound)
    (zaslavskySum_mono_left ((Finset.card_le_univ act).trans_eq (Fintype.card_fin m))
      (Module.finrank ℝ W))

theorem zaslavskySum_mono_right (m : ℕ) {d₁ d₂ : ℕ} (hd : d₁ ≤ d₂) :
    zaslavskySum m d₁ ≤ zaslavskySum m d₂ :=
  Finset.sum_le_sum_of_subset (Finset.range_mono (Nat.succ_le_succ hd))

end SubspaceReLUWall

section AffineSelectiveSSMWall

/-- Multi-generator affine real dynamical mechanics on a real inner-product space `E`. -/
structure AffineRealMechanics (E : Type*) [NormedAddCommGroup E] [InnerProductSpace ℝ E] where
  Gen : Type
  Obs : Type
  linPart : Gen → (E →ₗ[ℝ] E)
  shiftPart : Gen → E
  obsVec : Obs → E
  obsBias : Obs → ℝ

/-- Embed `AffineRealMechanics E` into `PolynomialMechanics ℝ` with `functionAlgebra := ⊤`. -/
noncomputable def AffineRealMechanics.toPolynomialMechanics
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (M : AffineRealMechanics E) : PolynomialMechanics ℝ where
  Generator := M.Gen
  Observation := M.Obs
  State := E
  functionAlgebra := ⊤
  transition := fun a x => M.linPart a x + M.shiftPart a
  pullback_mem := fun _ _ => trivial
  observe := fun o => ⟨fun x => M.obsBias o + inner ℝ (M.obsVec o) x, trivial⟩

/-- 1-hidden-layer ReLU readout over `m` arbitrary-length Selective-SSM word pullbacks. -/
noncomputable def affineRolloutReLU
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (M : AffineRealMechanics E) (G : GeneratorRoster (totalDoctrine M.toPolynomialMechanics))
    {m : ℕ} (c₀ : ℝ) (u₀ : E) (a b : Fin m → ℝ)
    (words : Fin m → List (G.Generator PUnit.unit)) (obs : Fin m → M.Obs) (x : E) : ℝ :=
  c₀ + inner ℝ u₀ x + ∑ i : Fin m,
    a i * max ((wordPullback M.toPolynomialMechanics G (words i)
      (M.toPolynomialMechanics.observe (obs i))).1 x + b i) 0

/-- Exact Riesz normal vector of the word pullback `T_w^* (observe o)`. -/
noncomputable def wordPullbackVec
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    (M : AffineRealMechanics E) (G : GeneratorRoster (totalDoctrine M.toPolynomialMechanics)) :
    List (G.Generator PUnit.unit) → M.Obs → E
  | [], o => M.obsVec o
  | a :: w, o => LinearMap.adjoint (M.linPart a.1) (wordPullbackVec M G w o)

/-- Exact scalar bias of the word pullback `T_w^* (observe o)`. -/
noncomputable def wordPullbackBias
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    (M : AffineRealMechanics E) (G : GeneratorRoster (totalDoctrine M.toPolynomialMechanics)) :
    List (G.Generator PUnit.unit) → M.Obs → ℝ
  | [], o => M.obsBias o
  | a :: w, o =>
    wordPullbackBias M G w o + inner ℝ (wordPullbackVec M G w o) (M.shiftPart a.1)

theorem wordPullback_affine_eq
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    (M : AffineRealMechanics E) (G : GeneratorRoster (totalDoctrine M.toPolynomialMechanics))
    (w : List (G.Generator PUnit.unit)) (o : M.Obs) (x : E) :
    (wordPullback M.toPolynomialMechanics G w (M.toPolynomialMechanics.observe o)).1 x =
      wordPullbackBias M G w o + inner ℝ (wordPullbackVec M G w o) x := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih =>
    simp only [wordPullbackBias, wordPullbackVec]
    change (wordPullback M.toPolynomialMechanics G w
      (M.toPolynomialMechanics.observe o)).1 (M.linPart a.1 x + M.shiftPart a.1) = _
    rw [ih (M.linPart a.1 x + M.shiftPart a.1), inner_add_right, LinearMap.adjoint_inner_left]
    ring

/-- Observable linear-gradient subspace `W_obs(M, G) ≤ E`. -/
noncomputable def affineObsSubspace
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    (M : AffineRealMechanics E) (G : GeneratorRoster (totalDoctrine M.toPolynomialMechanics)) :
    Submodule ℝ E :=
  Submodule.span ℝ
    {v : E | ∃ (w : List (G.Generator PUnit.unit)) (o : M.Obs), wordPullbackVec M G w o = v}

private noncomputable def affineFuncMap
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (M : AffineRealMechanics E) :
    (ℝ × E) →ₗ[ℝ] M.toPolynomialMechanics.functionAlgebra where
  toFun p := ⟨fun x => p.1 + inner ℝ p.2 x, trivial⟩
  map_add' p q := by
    apply Subtype.ext
    funext x
    change (p.1 + q.1) + inner ℝ (p.2 + q.2) x = (p.1 + inner ℝ p.2 x) + (q.1 + inner ℝ q.2 x)
    rw [inner_add_left]
    ring
  map_smul' r p := by
    apply Subtype.ext
    funext x
    change r * p.1 + inner ℝ (r • p.2) x = r * (p.1 + inner ℝ p.2 x)
    rw [real_inner_smul_left]
    ring

private theorem affineFuncMap_injective
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (M : AffineRealMechanics E) :
    Function.Injective (affineFuncMap M) := by
  intro p q hpq
  have hfun : ∀ x : E, p.1 + inner ℝ p.2 x = q.1 + inner ℝ q.2 x :=
    fun x => congrFun (congrArg Subtype.val hpq) x
  have h1 : p.1 = q.1 := by
    have h0 := hfun 0
    simp only [inner_zero_right, add_zero] at h0
    exact h0
  have h2 : p.2 = q.2 := by
    have hd := hfun (p.2 - q.2)
    have hlin : inner ℝ (p.2 - q.2) (p.2 - q.2) = 0 := by
      rw [inner_sub_left]
      linarith
    rw [real_inner_self_eq_norm_sq] at hlin
    have hnorm : ‖p.2 - q.2‖ = 0 := sq_eq_zero_iff.mp hlin
    exact sub_eq_zero.mp (norm_eq_zero.mp hnorm)
  exact Prod.ext h1 h2

private theorem futureModule_le_range_affineFuncMap
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    (M : AffineRealMechanics E) (G : GeneratorRoster (totalDoctrine M.toPolynomialMechanics)) :
    futureModule M.toPolynomialMechanics G ≤ LinearMap.range (affineFuncMap M) := by
  refine futureModule_le M.toPolynomialMechanics G (LinearMap.range (affineFuncMap M)) fun w o => ?_
  refine ⟨(wordPullbackBias M G w o, wordPullbackVec M G w o), ?_⟩
  apply Subtype.ext
  funext x
  exact (wordPullback_affine_eq M G w o x).symm

theorem affineRealMechanics_finiteDimensional_futureModule
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    (M : AffineRealMechanics E) (G : GeneratorRoster (totalDoctrine M.toPolynomialMechanics)) :
    FiniteDimensional ℝ (futureModule M.toPolynomialMechanics G) := by
  let eAff : (ℝ × E) ≃ₗ[ℝ] LinearMap.range (affineFuncMap M) :=
    LinearEquiv.ofInjective (affineFuncMap M) (affineFuncMap_injective M)
  haveI : FiniteDimensional ℝ (LinearMap.range (affineFuncMap M)) :=
    LinearEquiv.finiteDimensional eAff
  exact Submodule.finiteDimensional_of_le (futureModule_le_range_affineFuncMap M G)

private noncomputable def affineRangeEquiv
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (M : AffineRealMechanics E) :
    (ℝ × E) ≃ₗ[ℝ] LinearMap.range (affineFuncMap M) :=
  LinearEquiv.ofInjective (affineFuncMap M) (affineFuncMap_injective M)

private noncomputable def affineRangeLinPart
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (M : AffineRealMechanics E) :
    LinearMap.range (affineFuncMap M) →ₗ[ℝ] E :=
  (LinearMap.snd ℝ ℝ E).comp (affineRangeEquiv M).symm.toLinearMap

private theorem finrank_range_eq_of_ker_eq {R V W₁ W₂ : Type*} [DivisionRing R]
    [AddCommGroup V] [Module R V] [FiniteDimensional R V]
    [AddCommGroup W₁] [Module R W₁] [AddCommGroup W₂] [Module R W₂]
    (f : V →ₗ[R] W₁) (g : V →ₗ[R] W₂) (hker : LinearMap.ker f = LinearMap.ker g) :
    Module.finrank R (LinearMap.range f) = Module.finrank R (LinearMap.range g) := by
  have hf := LinearMap.finrank_range_add_finrank_ker f
  have hg := LinearMap.finrank_range_add_finrank_ker g
  rw [hker] at hf
  omega

/-- Exact Riesz–Quotient rank identity:
`Module.finrank ℝ (affineObsSubspace M G) = reducedFutureRank M.toPolynomialMechanics G`. -/
theorem affineObsSubspace_finrank_eq_reducedFutureRank
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    (M : AffineRealMechanics E) (G : GeneratorRoster (totalDoctrine M.toPolynomialMechanics)) :
    Module.finrank ℝ (affineObsSubspace M G) =
      reducedFutureRank M.toPolynomialMechanics G := by
  haveI : FiniteDimensional ℝ (futureModule M.toPolynomialMechanics G) :=
    affineRealMechanics_finiteDimensional_futureModule M G
  have hle : futureModule M.toPolynomialMechanics G ≤ LinearMap.range (affineFuncMap M) :=
    futureModule_le_range_affineFuncMap M G
  let linPartMap : futureModule M.toPolynomialMechanics G →ₗ[ℝ] E :=
    (affineRangeLinPart M).comp (Submodule.inclusion hle)
  let qMap : futureModule M.toPolynomialMechanics G →ₗ[ℝ]
      (M.toPolynomialMechanics.functionAlgebra ⧸ constSubmodule M.toPolynomialMechanics) :=
    (constSubmodule M.toPolynomialMechanics).mkQ.comp
      (futureModule M.toPolynomialMechanics G).subtype
  have hlin_gen : ∀ (w : List (G.Generator PUnit.unit)) (o : M.Obs),
      linPartMap ⟨wordPullback M.toPolynomialMechanics G w (M.toPolynomialMechanics.observe o),
        futureGenerator_mem_futureModule M.toPolynomialMechanics G
          (wordPullback_mem_futureGeneratorSet M.toPolynomialMechanics G w o)⟩ =
        wordPullbackVec M G w o := fun w o => by
    have heq : Submodule.inclusion hle
        ⟨wordPullback M.toPolynomialMechanics G w (M.toPolynomialMechanics.observe o),
          futureGenerator_mem_futureModule M.toPolynomialMechanics G
            (wordPullback_mem_futureGeneratorSet M.toPolynomialMechanics G w o)⟩ =
        affineRangeEquiv M (wordPullbackBias M G w o, wordPullbackVec M G w o) := by
      apply Subtype.ext
      apply Subtype.ext
      funext x
      exact wordPullback_affine_eq M G w o x
    change ((affineRangeEquiv M).symm (Submodule.inclusion hle _)).2 = wordPullbackVec M G w o
    rw [heq, LinearEquiv.symm_apply_apply]
  have hrange_lin : LinearMap.range linPartMap = affineObsSubspace M G := by
    apply le_antisymm
    · let goodSub : Submodule ℝ M.toPolynomialMechanics.functionAlgebra :=
        ((affineObsSubspace M G).comap (affineRangeLinPart M)).map
          (LinearMap.range (affineFuncMap M)).subtype
      have hF_good : futureModule M.toPolynomialMechanics G ≤ goodSub := by
        refine futureModule_le M.toPolynomialMechanics G goodSub fun w o => ?_
        have hmem_F :
            wordPullback M.toPolynomialMechanics G w (M.toPolynomialMechanics.observe o) ∈
              futureModule M.toPolynomialMechanics G :=
          futureGenerator_mem_futureModule M.toPolynomialMechanics G
            (wordPullback_mem_futureGeneratorSet M.toPolynomialMechanics G w o)
        have hmem_range :
            wordPullback M.toPolynomialMechanics G w (M.toPolynomialMechanics.observe o) ∈
              LinearMap.range (affineFuncMap M) :=
          hle hmem_F
        refine Submodule.mem_map.mpr ⟨⟨_, hmem_range⟩, ?_, rfl⟩
        change linPartMap ⟨_, hmem_F⟩ ∈ affineObsSubspace M G
        rw [hlin_gen w o]
        exact Submodule.subset_span ⟨w, o, rfl⟩
      rintro v ⟨⟨f, hf⟩, rfl⟩
      rcases Submodule.mem_map.mp (hF_good hf) with ⟨g, hg, hgf⟩
      have hsub_eq : Submodule.inclusion hle ⟨f, hf⟩ = g := Subtype.ext hgf.symm
      change affineRangeLinPart M (Submodule.inclusion hle ⟨f, hf⟩) ∈ affineObsSubspace M G
      rw [hsub_eq]
      exact hg
    · refine Submodule.span_le.mpr ?_
      rintro v ⟨w, o, rfl⟩
      exact ⟨_, hlin_gen w o⟩
  have hrange_q : LinearMap.range qMap =
      (futureModule M.toPolynomialMechanics G).map (constSubmodule M.toPolynomialMechanics).mkQ := by
    ext q
    constructor
    · rintro ⟨⟨f, hf⟩, rfl⟩
      exact Submodule.mem_map.mpr ⟨f, hf, rfl⟩
    · intro hq
      rcases Submodule.mem_map.mp hq with ⟨f, hf, rfl⟩
      exact ⟨⟨f, hf⟩, rfl⟩
  have hker_eq : LinearMap.ker linPartMap = LinearMap.ker qMap := by
    ext ⟨f, hf⟩
    simp only [LinearMap.mem_ker, qMap, LinearMap.comp_apply, Submodule.coe_subtype]
    have hmk_iff : (constSubmodule M.toPolynomialMechanics).mkQ f = 0 ↔
        f ∈ constSubmodule M.toPolynomialMechanics :=
      Submodule.Quotient.mk_eq_zero (constSubmodule M.toPolynomialMechanics)
    rw [hmk_iff]
    set p : ℝ × E := (affineRangeEquiv M).symm (Submodule.inclusion hle ⟨f, hf⟩)
    have hp : affineFuncMap M p = f := by
      have h2 := (affineRangeEquiv M).apply_symm_apply (Submodule.inclusion hle ⟨f, hf⟩)
      exact congrArg Subtype.val h2
    change p.2 = 0 ↔ f ∈ constSubmodule M.toPolynomialMechanics
    constructor
    · intro hp2
      refine ⟨p.1, ?_⟩
      rw [← hp]
      apply Subtype.ext
      funext x
      change p.1 = p.1 + inner ℝ p.2 x
      rw [hp2, inner_zero_left, add_zero]
    · rintro ⟨c, hc⟩
      have hceq : affineFuncMap M (c, (0 : E)) = affineFuncMap M p := by
        rw [hp, ← hc]
        apply Subtype.ext
        funext x
        change c + inner ℝ (0 : E) x = c
        simp
      have hpair : (c, (0 : E)) = p := affineFuncMap_injective M hceq
      exact (congrArg Prod.snd hpair).symm
  have hfin := @finrank_range_eq_of_ker_eq ℝ (futureModule M.toPolynomialMechanics G) E
    (M.toPolynomialMechanics.functionAlgebra ⧸ constSubmodule M.toPolynomialMechanics)
    _ (Submodule.addCommGroup _) (Submodule.module _)
    (affineRealMechanics_finiteDimensional_futureModule M G) _ _ _ _ linPartMap qMap hker_eq
  rw [hrange_lin, hrange_q] at hfin
  exact hfin

theorem affine_polynomial_reducedFutureRank_le_finrank
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    (M : AffineRealMechanics E) (G : GeneratorRoster (totalDoctrine M.toPolynomialMechanics)) :
    reducedFutureRank M.toPolynomialMechanics G ≤ Module.finrank ℝ E := by
  rw [← affineObsSubspace_finrank_eq_reducedFutureRank M G]
  exact Submodule.finrank_le (affineObsSubspace M G)

/-- Multi-generator affine Selective-SSM reduced-Krylov collapse at horizon `r̄ - 1`. -/
theorem affine_reduced_krylov_crystallization
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    (M : AffineRealMechanics E) (G : GeneratorRoster (totalDoctrine M.toPolynomialMechanics))
    (x y : E) :
    FutureEquivalent (typedSystem M.toPolynomialMechanics G) PUnit.unit x y ↔
      DepthRelation (typedSystem M.toPolynomialMechanics G)
        (reducedFutureRank M.toPolynomialMechanics G - 1) PUnit.unit x y := by
  haveI : FiniteDimensional ℝ (futureModule M.toPolynomialMechanics G) :=
    affineRealMechanics_finiteDimensional_futureModule M G
  exact polynomial_reduced_krylov_crystallization M.toPolynomialMechanics G x y

theorem affineRolloutReLU_eq_relu1Layer
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    (M : AffineRealMechanics E) (G : GeneratorRoster (totalDoctrine M.toPolynomialMechanics))
    {m : ℕ} (c₀ : ℝ) (u₀ : E) (a b : Fin m → ℝ)
    (words : Fin m → List (G.Generator PUnit.unit)) (obs : Fin m → M.Obs) (x : E) :
    affineRolloutReLU M G c₀ u₀ a b words obs x =
      relu1Layer c₀ u₀ a
        (fun i => wordPullbackBias M G (words i) (obs i) + b i)
        (fun i => wordPullbackVec M G (words i) (obs i)) x := by
  unfold affineRolloutReLU relu1Layer
  congr 1
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [wordPullback_affine_eq M G (words i) (obs i) x]
  ring_nf

/-- **Horizon-Independent Selective-SSM Zaslavsky Capacity Wall:**
for any multi-generator affine Selective-SSM `M` on `E` and any width-`m` ReLU readout over
arbitrary-length rollout words `words`, any `N` pairwise-disconnected positive decision islands
satisfy `N ≤ zaslavskySum m (reducedFutureRank M.toPolynomialMechanics G)`. -/
theorem affine_polynomial_rollout_relu_zaslavsky_wall
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    (M : AffineRealMechanics E) (G : GeneratorRoster (totalDoctrine M.toPolynomialMechanics))
    {m N : ℕ} (c₀ : ℝ) (u₀ : E) (a b : Fin m → ℝ)
    (words : Fin m → List (G.Generator PUnit.unit)) (obs : Fin m → M.Obs) (pts : Fin N → E)
    (hpos : ∀ j : Fin N, 0 < affineRolloutReLU M G c₀ u₀ a b words obs (pts j))
    (hdisconn : ∀ j₁ j₂ : Fin N, j₁ ≠ j₂ →
      ¬ CellJoined (fun x => @decide (0 < affineRolloutReLU M G c₀ u₀ a b words obs x)
          (Classical.propDecidable _)) true (pts j₁) (pts j₂)) :
    N ≤ zaslavskySum m (reducedFutureRank M.toPolynomialMechanics G) := by
  rw [← affineObsSubspace_finrank_eq_reducedFutureRank M G]
  have hfun : affineRolloutReLU M G c₀ u₀ a b words obs =
      relu1Layer c₀ u₀ a
        (fun i => wordPullbackBias M G (words i) (obs i) + b i)
        (fun i => wordPullbackVec M G (words i) (obs i)) :=
    funext (affineRolloutReLU_eq_relu1Layer M G c₀ u₀ a b words obs)
  rw [hfun] at hpos hdisconn
  exact subspace_relu1Layer_disconnected_islands_le_zaslavsky (affineObsSubspace M G)
    c₀ u₀ a (fun i => wordPullbackBias M G (words i) (obs i) + b i)
    (fun i => wordPullbackVec M G (words i) (obs i))
    (fun i => Submodule.subset_span ⟨words i, obs i, rfl⟩)
    pts hpos hdisconn

theorem affine_polynomial_rollout_relu_ambient_zaslavsky_wall
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    (M : AffineRealMechanics E) (G : GeneratorRoster (totalDoctrine M.toPolynomialMechanics))
    {m N : ℕ} (c₀ : ℝ) (u₀ : E) (a b : Fin m → ℝ)
    (words : Fin m → List (G.Generator PUnit.unit)) (obs : Fin m → M.Obs) (pts : Fin N → E)
    (hpos : ∀ j : Fin N, 0 < affineRolloutReLU M G c₀ u₀ a b words obs (pts j))
    (hdisconn : ∀ j₁ j₂ : Fin N, j₁ ≠ j₂ →
      ¬ CellJoined (fun x => @decide (0 < affineRolloutReLU M G c₀ u₀ a b words obs x)
          (Classical.propDecidable _)) true (pts j₁) (pts j₂)) :
    N ≤ zaslavskySum m (Module.finrank ℝ E) :=
  (affine_polynomial_rollout_relu_zaslavsky_wall M G c₀ u₀ a b words obs pts hpos hdisconn).trans
    (zaslavskySum_mono_right m (affine_polynomial_reducedFutureRank_le_finrank M G))

end AffineSelectiveSSMWall

section NonVacuousWitness

/-- Linear transition for generator `false` on `ℝ³`: `(x₀, x₁, x₂) ↦ (x₁, 0, x₂)`. -/
noncomputable def witnessLinFalse :
    EuclideanSpace ℝ (Fin 3) →ₗ[ℝ] EuclideanSpace ℝ (Fin 3) where
  toFun x := WithLp.toLp 2 ![x 1, 0, x 2]
  map_add' x y := by ext i; fin_cases i <;> simp
  map_smul' r x := by ext i; fin_cases i <;> simp

/-- Linear transition for generator `true` on `ℝ³`: `(x₀, x₁, x₂) ↦ (2 x₀ + x₁, x₁, -x₂)`. -/
noncomputable def witnessLinTrue :
    EuclideanSpace ℝ (Fin 3) →ₗ[ℝ] EuclideanSpace ℝ (Fin 3) where
  toFun x := WithLp.toLp 2 ![2 * x 0 + x 1, x 1, -(x 2)]
  map_add' x y := by
    ext i
    fin_cases i
    · simp; ring
    · simp
    · simp; ring
  map_smul' r x := by
    ext i
    fin_cases i
    · simp; ring
    · simp
    · simp

/-- Non-commuting 2-generator affine Selective-SSM on `ℝ³` with reduced future rank `2 < 3`. -/
noncomputable def witnessMechanics : AffineRealMechanics (EuclideanSpace ℝ (Fin 3)) where
  Gen := Bool
  Obs := PUnit
  linPart := fun g => if g then witnessLinTrue else witnessLinFalse
  shiftPart := fun g => if g then WithLp.toLp 2 ![(0 : ℝ), 1, 2] else WithLp.toLp 2 ![(1 : ℝ), 0, 0]
  obsVec := fun _ => WithLp.toLp 2 ![(1 : ℝ), 0, 0]
  obsBias := fun _ => 3

/-- Full generator roster admitting both `false` and `true` transitions of `witnessMechanics`. -/
def witnessRoster : GeneratorRoster (totalDoctrine witnessMechanics.toPolynomialMechanics) where
  Admitted := fun _ => True

private theorem witnessMechanics_linPart_false :
    witnessMechanics.linPart false = witnessLinFalse := rfl

private theorem witnessMechanics_linPart_true :
    witnessMechanics.linPart true = witnessLinTrue := rfl

private theorem witnessMechanics_shiftPart_false :
    witnessMechanics.shiftPart false = WithLp.toLp 2 ![(1 : ℝ), 0, 0] := rfl

private theorem witnessMechanics_obsVec (o : PUnit) :
    witnessMechanics.obsVec o = WithLp.toLp 2 ![(1 : ℝ), 0, 0] := rfl

private theorem witnessMechanics_obsBias (o : PUnit) :
    witnessMechanics.obsBias o = 3 := rfl

private theorem witness_inner_eq (u v : EuclideanSpace ℝ (Fin 3)) :
    inner ℝ u v = u 0 * v 0 + u 1 * v 1 + u 2 * v 2 := by
  rw [EuclideanSpace.inner_eq_star_dotProduct]
  simp only [star_trivial, dotProduct, Fin.sum_univ_three]
  ring

private theorem witnessLinFalse_adjoint_apply (v : EuclideanSpace ℝ (Fin 3)) :
    LinearMap.adjoint witnessLinFalse v = WithLp.toLp 2 ![(0 : ℝ), v 0, v 2] := by
  apply ext_inner_right ℝ
  intro x
  rw [LinearMap.adjoint_inner_left, witness_inner_eq, witness_inner_eq]
  simp only [witnessLinFalse, LinearMap.coe_mk, AddHom.coe_mk, WithLp.ofLp_toLp,
    Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
  ring

private theorem witnessLinTrue_adjoint_apply (v : EuclideanSpace ℝ (Fin 3)) :
    LinearMap.adjoint witnessLinTrue v = WithLp.toLp 2 ![2 * v 0, v 0 + v 1, -(v 2)] := by
  apply ext_inner_right ℝ
  intro x
  rw [LinearMap.adjoint_inner_left, witness_inner_eq, witness_inner_eq]
  simp only [witnessLinTrue, LinearMap.coe_mk, AddHom.coe_mk, WithLp.ofLp_toLp,
    Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
  ring

theorem witness_generators_noncommuting :
    let e1 : EuclideanSpace ℝ (Fin 3) := WithLp.toLp 2 ![(0 : ℝ), 1, 0]
    witnessMechanics.linPart false (witnessMechanics.linPart true e1) ≠
      witnessMechanics.linPart true (witnessMechanics.linPart false e1) := by
  intro e1 hEq
  have h0 := congrArg (fun v : EuclideanSpace ℝ (Fin 3) => v 0) hEq
  simp only [witnessMechanics_linPart_false, witnessMechanics_linPart_true,
    witnessLinFalse, witnessLinTrue, LinearMap.coe_mk, AddHom.coe_mk, e1, WithLp.ofLp_toLp,
    Matrix.cons_val_zero, Matrix.cons_val_one] at h0
  norm_num at h0

private theorem witness_wordPullbackVec_coord2
    (w : List (witnessRoster.Generator PUnit.unit)) (o : PUnit) :
    wordPullbackVec witnessMechanics witnessRoster w o 2 = 0 := by
  induction w with
  | nil =>
    change (witnessMechanics.obsVec o) 2 = 0
    rw [witnessMechanics_obsVec]
    simp
  | cons a w ih =>
    rcases a with ⟨g, _⟩
    cases g
    · change (LinearMap.adjoint (witnessMechanics.linPart false)
        (wordPullbackVec witnessMechanics witnessRoster w o)) 2 = 0
      rw [witnessMechanics_linPart_false, witnessLinFalse_adjoint_apply]
      simpa using ih
    · change (LinearMap.adjoint (witnessMechanics.linPart true)
        (wordPullbackVec witnessMechanics witnessRoster w o)) 2 = 0
      rw [witnessMechanics_linPart_true, witnessLinTrue_adjoint_apply]
      simp [ih]

theorem witness_affineObsSubspace_eq_ker_coord2 :
    affineObsSubspace witnessMechanics witnessRoster =
      LinearMap.ker (EuclideanSpace.proj (2 : Fin 3) : EuclideanSpace ℝ (Fin 3) →L[ℝ] ℝ).toLinearMap := by
  apply le_antisymm
  · refine Submodule.span_le.mpr ?_
    rintro v ⟨w, o, rfl⟩
    exact witness_wordPullbackVec_coord2 w o
  · intro v hv
    have hv2 : v 2 = 0 := hv
    have he0 : (WithLp.toLp 2 ![(1 : ℝ), 0, 0] : EuclideanSpace ℝ (Fin 3)) ∈
        affineObsSubspace witnessMechanics witnessRoster :=
      Submodule.subset_span ⟨[], PUnit.unit, rfl⟩
    have he1 : (WithLp.toLp 2 ![(0 : ℝ), 1, 0] : EuclideanSpace ℝ (Fin 3)) ∈
        affineObsSubspace witnessMechanics witnessRoster := by
      refine Submodule.subset_span ⟨[⟨false, trivial⟩], PUnit.unit, ?_⟩
      change LinearMap.adjoint (witnessMechanics.linPart false)
        (witnessMechanics.obsVec PUnit.unit) = WithLp.toLp 2 ![(0 : ℝ), 1, 0]
      rw [witnessMechanics_linPart_false, witnessMechanics_obsVec, witnessLinFalse_adjoint_apply]
      ext i
      fin_cases i <;> simp
    have hdecomp : v = v 0 • WithLp.toLp 2 ![(1 : ℝ), 0, 0] +
        v 1 • WithLp.toLp 2 ![(0 : ℝ), 1, 0] := by
      ext i
      fin_cases i
      · simp
      · simp
      · simp [hv2]
    rw [hdecomp]
    exact Submodule.add_mem _ (Submodule.smul_mem _ (v 0) he0) (Submodule.smul_mem _ (v 1) he1)

theorem witness_reducedFutureRank_eq_two :
    reducedFutureRank witnessMechanics.toPolynomialMechanics witnessRoster = 2 := by
  rw [← affineObsSubspace_finrank_eq_reducedFutureRank, witness_affineObsSubspace_eq_ker_coord2]
  let p2 : EuclideanSpace ℝ (Fin 3) →ₗ[ℝ] ℝ :=
    (EuclideanSpace.proj (2 : Fin 3) : EuclideanSpace ℝ (Fin 3) →L[ℝ] ℝ).toLinearMap
  have hrange : LinearMap.range p2 = ⊤ := Submodule.eq_top_iff'.mpr fun r =>
    ⟨WithLp.toLp 2 ![(0 : ℝ), 0, r], by simp [p2]⟩
  have hrn := LinearMap.finrank_range_add_finrank_ker p2
  rw [hrange, finrank_top, Module.finrank_self, finrank_euclideanSpace_fin] at hrn
  change Module.finrank ℝ (LinearMap.ker p2) = 2
  omega

theorem witness_stabilizes_at_one (x y : EuclideanSpace ℝ (Fin 3)) :
    FutureEquivalent (typedSystem witnessMechanics.toPolynomialMechanics witnessRoster)
        PUnit.unit x y ↔
      DepthRelation (typedSystem witnessMechanics.toPolynomialMechanics witnessRoster)
        1 PUnit.unit x y := by
  have h := affine_reduced_krylov_crystallization witnessMechanics witnessRoster x y
  rw [witness_reducedFutureRank_eq_two] at h
  exact h

theorem witness_depth0_indistinguishable :
    DepthRelation (typedSystem witnessMechanics.toPolynomialMechanics witnessRoster) 0 PUnit.unit
      (0 : EuclideanSpace ℝ (Fin 3)) (WithLp.toLp 2 ![(0 : ℝ), 1, 0]) := by
  intro o
  change 3 + inner ℝ (WithLp.toLp 2 ![(1 : ℝ), 0, 0]) (0 : EuclideanSpace ℝ (Fin 3)) =
    3 + inner ℝ (WithLp.toLp 2 ![(1 : ℝ), 0, 0]) (WithLp.toLp 2 ![(0 : ℝ), 1, 0])
  rw [witness_inner_eq, witness_inner_eq]
  simp

theorem witness_depth1_separated :
    ¬ DepthRelation (typedSystem witnessMechanics.toPolynomialMechanics witnessRoster) 1 PUnit.unit
      (0 : EuclideanSpace ℝ (Fin 3)) (WithLp.toLp 2 ![(0 : ℝ), 1, 0]) := by
  intro h1
  have hword := (depthRelation_typedSystem_iff_wordLength witnessMechanics.toPolynomialMechanics
    witnessRoster 1 _ _).mp h1 [⟨false, trivial⟩] PUnit.unit le_rfl
  change (wordPullback witnessMechanics.toPolynomialMechanics witnessRoster [⟨false, trivial⟩]
    (witnessMechanics.toPolynomialMechanics.observe PUnit.unit)).1 (0 : EuclideanSpace ℝ (Fin 3)) =
    (wordPullback witnessMechanics.toPolynomialMechanics witnessRoster [⟨false, trivial⟩]
    (witnessMechanics.toPolynomialMechanics.observe PUnit.unit)).1
      (WithLp.toLp 2 ![(0 : ℝ), 1, 0]) at hword
  rw [wordPullback_affine_eq, wordPullback_affine_eq] at hword
  simp only [wordPullbackVec, wordPullbackBias, witnessMechanics_linPart_false,
    witnessMechanics_shiftPart_false, witnessMechanics_obsVec, witnessMechanics_obsBias,
    witnessLinFalse_adjoint_apply, witness_inner_eq, PiLp.zero_apply] at hword
  simp at hword

theorem witness_unobs_coord_futureEquivalent :
    FutureEquivalent (typedSystem witnessMechanics.toPolynomialMechanics witnessRoster) PUnit.unit
      (0 : EuclideanSpace ℝ (Fin 3)) (WithLp.toLp 2 ![(0 : ℝ), 0, 1]) := by
  rw [futureEquivalent_iff_wordFiber]
  intro w o
  rw [← wordPullback_apply, ← wordPullback_apply]
  have h0 := wordPullback_affine_eq witnessMechanics witnessRoster w o (0 : EuclideanSpace ℝ (Fin 3))
  have he2 := wordPullback_affine_eq witnessMechanics witnessRoster w o (WithLp.toLp 2 ![(0 : ℝ), 0, 1])
  change (wordPullback witnessMechanics.toPolynomialMechanics witnessRoster w
    (witnessMechanics.toPolynomialMechanics.observe o)).1 (0 : EuclideanSpace ℝ (Fin 3)) =
    (wordPullback witnessMechanics.toPolynomialMechanics witnessRoster w
    (witnessMechanics.toPolynomialMechanics.observe o)).1 (WithLp.toLp 2 ![(0 : ℝ), 0, 1])
  rw [h0, he2, witness_inner_eq, witness_inner_eq, witness_wordPullbackVec_coord2]
  simp

theorem witness_rollout_relu_wall_rank_two
    {m N : ℕ} (c₀ : ℝ) (u₀ : EuclideanSpace ℝ (Fin 3)) (a b : Fin m → ℝ)
    (words : Fin m → List (witnessRoster.Generator PUnit.unit)) (obs : Fin m → PUnit)
    (pts : Fin N → EuclideanSpace ℝ (Fin 3))
    (hpos : ∀ j : Fin N, 0 < affineRolloutReLU witnessMechanics witnessRoster
      c₀ u₀ a b words obs (pts j))
    (hdisconn : ∀ j₁ j₂ : Fin N, j₁ ≠ j₂ →
      ¬ CellJoined (fun x => @decide (0 < affineRolloutReLU witnessMechanics witnessRoster
          c₀ u₀ a b words obs x) (Classical.propDecidable _)) true (pts j₁) (pts j₂)) :
    N ≤ zaslavskySum m 2 := by
  have h := affine_polynomial_rollout_relu_zaslavsky_wall witnessMechanics witnessRoster
    c₀ u₀ a b words obs pts hpos hdisconn
  rw [witness_reducedFutureRank_eq_two] at h
  exact h

theorem witness_wall_strictly_beats_ambient {m : ℕ} (hm : 3 ≤ m) :
    zaslavskySum m 2 < zaslavskySum m 3 := by
  have hdiff : zaslavskySum m 3 = zaslavskySum m 2 + Nat.choose m 3 := by
    unfold zaslavskySum
    rw [Finset.sum_range_succ]
  have hpos : 0 < Nat.choose m 3 := Nat.choose_pos hm
  omega

end NonVacuousWitness

end StandaloneProofs.AutomataAndObservability.StateSpaceModelsDeltaNetHouseholderAndExpressivity
