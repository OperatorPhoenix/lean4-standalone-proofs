import Mathlib

/-!
# Lawvere Fixed-Point Diagonal Blindspots & Reflexive Performative Equilibrium Limits

Self-contained, `0 sorry` Lean 4 formalization of:
1. **Section 1 — Lawvere Diagonal Fixed-Point Theorem & Embedded Self-Model Limits:**
   - Abstract Lawvere Fixed-Point Theorem (`lawvere_fixed_point_theorem`) and contrapositive
     diagonal impossibility (`lawvere_no_point_surjective_with_flip`);
   - Embedded decision-model impossibility (`no_complete_internal_self_decision_model`,
     `binary_embedded_self_model_blindspot`): no internal self-model `M : S → (S → A)` with a
     fixed-point-free flip can achieve `DecisionEquiv` on `diagPolicy M flip` — every internal
     state `s₀` suffers an explicit diagonal `DecisionCell` blindspot;
   - Quantitative finite Cantor capacity wall (`internal_cantor_cardinality_wall`: `|S| < |A|^{|S|}`)
     and exact meta-observer capacity escape (`meta_observer_capacity_escape`,
     `meta_observer_strict_cardinality_escape`: `|Obj| < |Meta|`).
2. **Section 2 — Reflexive Performative Fixed-Point Bifurcation (`p_{t+1} = F(p_t)`):**
   - Globally contractive (`Lip(F) < 1`) performative feedback admits a unique globally attracting
     calibrated equilibrium (`contractive_performative_unique_calibrated_equilibrium`);
   - Local contractive basin snap-back (`local_contractive_performative_snapback`);
   - Any expansive fixed point (`F'(p*) > 1`) repels a punctured neighborhood and cannot admit any
     contractive basin (`expansive_performative_repels_center`);
   - Smooth cubic reflexive pitchfork family `cubicReflexMap μ p = p + μ * p * (1 - p²)`
     transitioning from a unique calibrated contractive basin around `0` (`μ = -1/2`, `ρ = 5/8`)
     to dual disjoint self-fulfilling contractive attractors `{-1, +1}` (`μ = +1/2`, `r = 1/4`,
     `ρ = 1/2`, permanently separated by `≥ 1` via `two_basin_separatrix_flip`).

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge`
- **Verified Prior Art:**
  - F. William Lawvere (1969), *"Diagonal arguments and cartesian closed categories"*,
    *Category Theory, Homology Theory and their Applications II*, Lecture Notes in Mathematics 92,
    Springer, pp. 134–145 — categorical diagonal fixed-point theorem unifying Cantor, Russell, and
    Gödel.
  - Juan C. Perdomo, Tijana Zrnic, Celestine Mendler-Dünner, and Moritz Hardt (ICML 2020,
    `arXiv:2002.06673`), *"Performative Prediction"* — performative feedback loops
    `p_{t+1} = F(p_t)` and contraction-based performative stability.

## Scope & Non-Claims

Section 1 formalizes pure set-theoretic Lawvere/Cantor diagonalization and finite-cardinality
separation (not Gödelian syntactic provability predicates or Turing-computability Rice theorems).
Section 2 formalizes deterministic 1D real iterated maps `p_{t+1} = F(p_t)` (Banach contraction
and smooth cubic pitchfork witness); does not model high-dimensional stochastic performative
gradient descent or non-stationary data drift.
-/

set_option autoImplicit false

namespace StandaloneProofs.CrossFieldBridges.LawvereFixedPointAndPerformativeEquilibriumLimits

open scoped BigOperators
open Filter Topology Metric

noncomputable section

/-! ## Preliminaries: Decision-Region Equivalence & Contractive Basins -/

section DecisionAndBasinPreliminaries

/-- Decision cell `C_y = {x : X | D x = y}` of a classifier `D : X → L`. -/
def DecisionCell {X L : Type*} (D : X → L) (y : L) : Set X :=
  {x : X | D x = y}

/-- Decision-partition equivalence: identical decision cell for every label `y : L`. -/
def DecisionEquiv {X L : Type*} (D₁ D₂ : X → L) : Prop :=
  ∀ y : L, DecisionCell D₁ y = DecisionCell D₂ y

/-- Decision-topology equivalence: decision partitions coincide up to a homeomorphism `h : X ≃ₜ X`. -/
def DecisionTopologyEquiv {X L : Type*} [TopologicalSpace X] (D₁ D₂ : X → L) : Prop :=
  ∃ h : X ≃ₜ X, ∀ x : X, D₂ (h x) = D₁ x

theorem decisionEquiv_iff_eq {X L : Type*} (D₁ D₂ : X → L) :
    DecisionEquiv D₁ D₂ ↔ D₁ = D₂ := by
  constructor
  · intro h
    funext x
    have hx : x ∈ DecisionCell D₂ (D₁ x) := by
      rw [← h (D₁ x)]
      rfl
    exact hx.symm
  · rintro rfl _
    rfl

theorem decisionEquiv_implies_decisionTopologyEquiv {X L : Type*} [TopologicalSpace X]
    {D₁ D₂ : X → L} (h : DecisionEquiv D₁ D₂) :
    DecisionTopologyEquiv D₁ D₂ := by
  refine ⟨Homeomorph.refl X, fun x => ?_⟩
  rw [(decisionEquiv_iff_eq D₁ D₂).mp h]
  rfl

/-- A contractive basin around fixed point `x₀` of radius `r > 0` and contraction rate `0 ≤ ρ < 1`
on a metric / pseudometric space `(X, dist)`. -/
structure IsContractiveBasin {X : Type*} [PseudoMetricSpace X] (F : X → X) (x₀ : X) (r ρ : ℝ) :
    Prop where
  fix : F x₀ = x₀
  r_pos : 0 < r
  rho_nonneg : 0 ≤ ρ
  rho_lt_one : ρ < 1
  contr : ∀ x : X, dist x x₀ ≤ r → dist (F x) x₀ ≤ ρ * dist x x₀

/-- Every trajectory initialized inside the closed basin ball `dist x x₀ ≤ r` remains inside it for
all future steps `t : ℕ`. -/
theorem basin_self_invariant {X : Type*} [PseudoMetricSpace X] {F : X → X} {x₀ : X} {r ρ : ℝ}
    (hb : IsContractiveBasin F x₀ r ρ) {x : X} (hx : dist x x₀ ≤ r) (t : ℕ) :
    dist (F^[t] x) x₀ ≤ r := by
  induction t with
  | zero => simpa using hx
  | succ t ih =>
    rw [Function.iterate_succ_apply']
    have h1 := hb.contr (F^[t] x) ih
    have h2 : ρ * dist (F^[t] x) x₀ ≤ 1 * dist (F^[t] x) x₀ :=
      mul_le_mul_of_nonneg_right hb.rho_lt_one.le dist_nonneg
    linarith

/-- **Exponential Basin Snap-Back Law:** for every initial state `x` within basin radius `r` and
every step `t : ℕ`, `dist (F^[t] x) x₀ ≤ ρ ^ t * dist x x₀`. -/
theorem exponential_basin_snapback {X : Type*} [PseudoMetricSpace X] {F : X → X} {x₀ : X}
    {r ρ : ℝ} (hb : IsContractiveBasin F x₀ r ρ) {x : X} (hx : dist x x₀ ≤ r) (t : ℕ) :
    dist (F^[t] x) x₀ ≤ ρ ^ t * dist x x₀ := by
  induction t with
  | zero => simp
  | succ t ih =>
    rw [Function.iterate_succ_apply', pow_succ']
    have hstay := basin_self_invariant hb hx t
    have hstep := hb.contr (F^[t] x) hstay
    have hmul := mul_le_mul_of_nonneg_left ih hb.rho_nonneg
    linarith

/-- Asymptotic basin convergence `F^[t] x → x₀`. -/
theorem basin_tendsto_attractor {X : Type*} [PseudoMetricSpace X] {F : X → X} {x₀ : X} {r ρ : ℝ}
    (hb : IsContractiveBasin F x₀ r ρ) {x : X} (hx : dist x x₀ ≤ r) :
    Filter.Tendsto (fun t : ℕ => F^[t] x) Filter.atTop (nhds x₀) := by
  rw [tendsto_iff_dist_tendsto_zero]
  refine squeeze_zero (fun _ => dist_nonneg) (exponential_basin_snapback hb hx) ?_
  have hpow : Filter.Tendsto (fun t : ℕ => ρ ^ t) Filter.atTop (nhds 0) :=
    tendsto_pow_atTop_nhds_zero_of_lt_one hb.rho_nonneg hb.rho_lt_one
  simpa using hpow.mul_const (dist x x₀)

/-- Uniqueness of the attractor fixed point inside its contractive basin. -/
theorem basin_unique_fixed_point {X : Type*} [MetricSpace X] {F : X → X} {x₀ : X} {r ρ : ℝ}
    (hb : IsContractiveBasin F x₀ r ρ) {y : X} (hy : dist y x₀ ≤ r) (hfix : F y = y) :
    y = x₀ := by
  have hstep := hb.contr y hy
  rw [hfix] at hstep
  have hle : (1 - ρ) * dist y x₀ ≤ 0 := by linarith
  have h1ρ : 0 < 1 - ρ := sub_pos.mpr hb.rho_lt_one
  have hd0 : dist y x₀ ≤ 0 := nonpos_of_mul_nonpos_right hle h1ρ
  exact dist_le_zero.mp hd0

/-- **Two-Basin Separatrix Crossing:** if `F` has two contractive basins around distinct
attractors `x₀ ≠ x₁`, trajectories starting inside the two basins converge to `x₀` and `x₁`
respectively and stay separated by at least `dist x₀ x₁ / 2 > 0` after a finite horizon `T`. -/
theorem two_basin_separatrix_flip {X : Type*} [MetricSpace X] {F : X → X}
    {x₀ x₁ : X} {r₀ r₁ ρ₀ ρ₁ : ℝ} (hne : x₀ ≠ x₁)
    (hb₀ : IsContractiveBasin F x₀ r₀ ρ₀) (hb₁ : IsContractiveBasin F x₁ r₁ ρ₁)
    {x x' : X} (hx : dist x x₀ ≤ r₀) (hx' : dist x' x₁ ≤ r₁) :
    Filter.Tendsto (fun t : ℕ => F^[t] x) Filter.atTop (nhds x₀) ∧
      Filter.Tendsto (fun t : ℕ => F^[t] x') Filter.atTop (nhds x₁) ∧
      ∃ T : ℕ, ∀ t ≥ T, dist x₀ x₁ / 2 ≤ dist (F^[t] x) (F^[t] x') := by
  have ht₀ := basin_tendsto_attractor hb₀ hx
  have ht₁ := basin_tendsto_attractor hb₁ hx'
  refine ⟨ht₀, ht₁, ?_⟩
  have hd_pos : 0 < dist x₀ x₁ := dist_pos.mpr hne
  have hε : 0 < dist x₀ x₁ / 4 := by linarith
  have h0_ev := (Metric.tendsto_atTop.mp ht₀) (dist x₀ x₁ / 4) hε
  have h1_ev := (Metric.tendsto_atTop.mp ht₁) (dist x₀ x₁ / 4) hε
  obtain ⟨T₀, hT₀⟩ := h0_ev
  obtain ⟨T₁, hT₁⟩ := h1_ev
  refine ⟨max T₀ T₁, fun t ht => ?_⟩
  have h0t : dist (F^[t] x) x₀ < dist x₀ x₁ / 4 := hT₀ t (le_trans (le_max_left _ _) ht)
  have h1t : dist (F^[t] x') x₁ < dist x₀ x₁ / 4 := hT₁ t (le_trans (le_max_right _ _) ht)
  have htri1 : dist x₀ x₁ ≤ dist x₀ (F^[t] x) + dist (F^[t] x) x₁ := dist_triangle _ _ _
  have htri2 : dist (F^[t] x) x₁ ≤ dist (F^[t] x) (F^[t] x') + dist (F^[t] x') x₁ :=
    dist_triangle _ _ _
  rw [dist_comm x₀ (F^[t] x)] at htri1
  linarith

end DecisionAndBasinPreliminaries

/-! ## Section 1: Lawvere Diagonal Fixed-Point Theorem & Embedded Self-Model Limits -/

section LawvereSelfModelLimits

/-- Point-surjectivity of an internal model `M : A → (A → B)`: every map `A → B` is realized by
some internal representation `a : A`. -/
def IsPointSurjective {A B : Type*} (M : A → (A → B)) : Prop :=
  ∀ f : A → B, ∃ a : A, M a = f

/-- A fixed-point-free action flip `flip : B → B` (`∀ b, flip b ≠ b`). -/
def HasNoFixedPoint {B : Type*} (flip : B → B) : Prop :=
  ∀ b : B, flip b ≠ b

/-- Diagonal adversarial policy `s ↦ flip (M s s)` constructed against internal self-model `M`. -/
def diagPolicy {A B : Type*} (M : A → (A → B)) (flip : B → B) (a : A) : B :=
  flip (M a a)

/-- **Lawvere Fixed-Point Theorem (1969):**
If `M : A → (A → B)` is point-surjective, then every endomorphism `t : B → B` has a fixed point
`∃ b : B, t b = b`. -/
theorem lawvere_fixed_point_theorem {A B : Type*} {M : A → (A → B)}
    (hsurj : IsPointSurjective M) (t : B → B) :
    ∃ b : B, t b = b :=
  Function.exists_fixed_point_of_surjective M hsurj t

/-- **Lawvere Diagonal Impossibility (Contrapositive):**
Whenever action space `B` admits a fixed-point-free flip (`HasNoFixedPoint flip`), no internal
self-model `M : A → (A → B)` is point-surjective — every internal hypothesis `a : A` disagrees with
`diagPolicy M flip` at the explicit diagonal state `a`. -/
theorem lawvere_no_point_surjective_with_flip {A B : Type*} (M : A → (A → B))
    {flip : B → B} (hflip : HasNoFixedPoint flip) :
    ¬ IsPointSurjective M ∧
      (∀ a : A, M a ≠ diagPolicy M flip) ∧
      (∀ a : A, M a a ≠ diagPolicy M flip a) := by
  have hdiag : ∀ a : A, M a a ≠ diagPolicy M flip a := fun a h => hflip (M a a) h.symm
  have hne : ∀ a : A, M a ≠ diagPolicy M flip := fun a h => hdiag a (congrFun h a)
  have hnot : ¬ IsPointSurjective M := fun hsurj => by
    rcases lawvere_fixed_point_theorem hsurj flip with ⟨b, hb⟩
    exact hflip b hb
  exact ⟨hnot, hne, hdiag⟩

/-- **No Complete Internal Self-Decision-Model Theorem:**
For any embedded agent with state space `S`, action space `A` carrying a fixed-point-free flip, and
internal self-model `M : S → (S → A)`:
1. No internal state `s₀ : S` achieves `DecisionEquiv (M s₀) (diagPolicy M flip)`;
2. At the explicit diagonal state `s₀`, `s₀ ∉ DecisionCell (M s₀) (diagPolicy M flip s₀)`. -/
theorem no_complete_internal_self_decision_model {S A : Type*} (M : S → (S → A))
    {flip : A → A} (hflip : HasNoFixedPoint flip) (s₀ : S) :
    ¬ DecisionEquiv (M s₀) (diagPolicy M flip) ∧
      s₀ ∉ DecisionCell (M s₀) (diagPolicy M flip s₀) := by
  have hlaw := lawvere_no_point_surjective_with_flip M hflip
  refine ⟨fun hD => hlaw.2.1 s₀ ((decisionEquiv_iff_eq _ _).mp hD), fun hmem => ?_⟩
  exact hlaw.2.2 s₀ hmem

/-- **Unconditional Binary Embedded Self-Model Blindspot:**
Every binary embedded self-model `M : S → (S → Bool)` fails to represent its diagonal flip policy
`s ↦ !(M s s)` at every internal state `s₀ : S`, with zero extra hypotheses on `S`. -/
theorem binary_embedded_self_model_blindspot {S : Type*} (M : S → (S → Bool)) (s₀ : S) :
    ¬ DecisionEquiv (M s₀) (diagPolicy M (!·)) ∧
      s₀ ∉ DecisionCell (M s₀) (diagPolicy M (!·) s₀) :=
  no_complete_internal_self_decision_model M (fun b => by cases b <;> decide) s₀

/-- **Quantitative Finite Cantor Capacity Wall (`|S| < |A|^{|S|}`):**
For any finite state space `S` and any finite action space `A` with `2 ≤ |A|`, the policy space
`S → A` has strictly larger cardinality than `S`. -/
theorem internal_cantor_cardinality_wall {S A : Type*} [Fintype S] [DecidableEq S] [Fintype A]
    (hA : 2 ≤ Fintype.card A) :
    Fintype.card S < Fintype.card (S → A) := by
  rw [Fintype.card_fun]
  have h1 : Fintype.card S < 2 ^ Fintype.card S := Nat.lt_two_pow_self
  have h2 : 2 ^ Fintype.card S ≤ Fintype.card A ^ Fintype.card S := Nat.pow_le_pow_left hA _
  exact lt_of_lt_of_le h1 h2

/-- **Meta-Observer Capacity Escape (`Meta := Obj → Act` Breaks the Lawvere Wall):**
An external meta-observer whose state space indexes `Obj → Act` admits an exact complete external
world model `M_meta` capturing every object-level policy `D : Obj → Act` with both exact
`DecisionEquiv` and exact `DecisionTopologyEquiv`. -/
theorem meta_observer_capacity_escape {Obj Act : Type*} [TopologicalSpace Obj] :
    ∃ (M_meta : (Obj → Act) → (Obj → Act)),
      ∀ D : Obj → Act, ∃ m : Obj → Act,
        DecisionEquiv (M_meta m) D ∧ DecisionTopologyEquiv (M_meta m) D := by
  refine ⟨id, fun D => ⟨D, ?_, ?_⟩⟩
  · exact (decisionEquiv_iff_eq D D).mpr rfl
  · exact decisionEquiv_implies_decisionTopologyEquiv ((decisionEquiv_iff_eq D D).mpr rfl)

/-- **Strict Capacity Requirement for Complete Finite Meta-Observation (`|Obj| < |Meta|`):**
Any finite external meta-observer `M_meta : Meta → (Obj → Act)` capable of representing every
object-level policy (`∀ D, ∃ m, DecisionEquiv (M_meta m) D`) over `2 ≤ |Act|` must strictly exceed
object capacity: `Fintype.card Obj < Fintype.card Meta`. -/
theorem meta_observer_strict_cardinality_escape {Meta Obj Act : Type*}
    [Fintype Meta] [Fintype Obj] [Fintype Act] (hAct : 2 ≤ Fintype.card Act)
    (M_meta : Meta → (Obj → Act))
    (hcomp : ∀ D : Obj → Act, ∃ m : Meta, DecisionEquiv (M_meta m) D) :
    Fintype.card Obj < Fintype.card Meta := by
  classical
  have hsurj : Function.Surjective M_meta := fun D => by
    rcases hcomp D with ⟨m, hm⟩
    exact ⟨m, (decisionEquiv_iff_eq _ _).mp hm⟩
  have hle : Fintype.card (Obj → Act) ≤ Fintype.card Meta := Fintype.card_le_of_surjective M_meta hsurj
  exact lt_of_lt_of_le (internal_cantor_cardinality_wall hAct) hle

end LawvereSelfModelLimits

/-! ## Section 2: Reflexive Performative Fixed-Point Bifurcation (`p_{t+1} = F(p_t)`) -/

section ReflexivePerformativeBifurcation

/-- A performative equilibrium (self-consistent belief fixed point) of feedback map `F`. -/
def IsPerformativeEquilibrium {X : Type*} (F : X → X) (p : X) : Prop :=
  F p = p

/-- Parameterized smooth cubic reflexive performative feedback map `F_μ(p) = p + μ p (1 - p²)`:
- `μ = -1/2` (`F'(0) = 1/2 < 1`): contractive calibrated basin around `0`;
- `μ = +1/2` (`F'(0) = 3/2 > 1`): expansive center `0` bifurcates into dual attractors `{-1, +1}`. -/
def cubicReflexMap (μ : ℝ) (p : ℝ) : ℝ :=
  p + μ * (p * (1 - p ^ 2))

/-- **Contractive Performative Regime (`Lip(F) < 1` ⇒ Unique Globally Attracting Calibrated Equilibrium):**
For any globally `ρ`-contractive (`0 ≤ ρ < 1`) performative feedback map `F` on a complete metric
space `X`, there exists a unique performative equilibrium `p*`, every radius `r > 0` defines a
contractive basin `IsContractiveBasin F p* r ρ`, and every initial belief `p₀` converges
exponentially to `p*` (`dist (F^[t] p₀) p* ≤ ρ^t * dist p₀ p*`). -/
theorem contractive_performative_unique_calibrated_equilibrium {X : Type*} [MetricSpace X]
    [CompleteSpace X] [Nonempty X] (F : X → X) {ρ : ℝ} (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1)
    (hcontr : ∀ x y : X, dist (F x) (F y) ≤ ρ * dist x y) :
    ∃ pStar : X,
      IsPerformativeEquilibrium F pStar ∧
      (∀ q : X, IsPerformativeEquilibrium F q → q = pStar) ∧
      (∀ r : ℝ, 0 < r → IsContractiveBasin F pStar r ρ) ∧
      ∀ p₀ : X,
        (∀ t : ℕ, dist (F^[t] p₀) pStar ≤ ρ ^ t * dist p₀ pStar) ∧
        Tendsto (fun t : ℕ => F^[t] p₀) atTop (nhds pStar) := by
  have hLip : LipschitzWith ⟨ρ, hρ0⟩ F := LipschitzWith.of_dist_le_mul hcontr
  have hContr : ContractingWith ⟨ρ, hρ0⟩ F := ⟨hρ1, hLip⟩
  obtain ⟨x_init⟩ := ‹Nonempty X›
  obtain ⟨pStar, hfix, _, _⟩ := hContr.exists_fixedPoint x_init (edist_ne_top x_init (F x_init))
  have huniq : ∀ q : X, IsPerformativeEquilibrium F q → q = pStar := by
    intro q hq
    have hle := hcontr q pStar
    rw [hq, hfix] at hle
    have h0 : dist q pStar ≤ 0 := by nlinarith [dist_nonneg (x := q) (y := pStar)]
    exact dist_le_zero.mp h0
  have hbasin : ∀ r : ℝ, 0 < r → IsContractiveBasin F pStar r ρ := fun r hr =>
    { fix := hfix
      r_pos := hr
      rho_nonneg := hρ0
      rho_lt_one := hρ1
      contr := fun x _ => by
        have h := hcontr x pStar
        rwa [hfix] at h }
  refine ⟨pStar, hfix, huniq, hbasin, fun p₀ => ?_⟩
  let r₀ : ℝ := dist p₀ pStar + 1
  have hr₀ : 0 < r₀ := by linarith [dist_nonneg (x := p₀) (y := pStar)]
  have hx₀ : dist p₀ pStar ≤ r₀ := by dsimp only [r₀]; linarith
  exact ⟨exponential_basin_snapback (hbasin r₀ hr₀) hx₀,
    basin_tendsto_attractor (hbasin r₀ hr₀) hx₀⟩

/-- **Local Contractive Performative Snap-Back:**
Inside any local contractive basin `IsContractiveBasin F p* r ρ`, `p*` is the unique equilibrium
and every belief in `closedBall p* r` snaps back exponentially at rate `ρ^t`. -/
theorem local_contractive_performative_snapback {X : Type*} [MetricSpace X] {F : X → X}
    {pStar : X} {r ρ : ℝ} (hb : IsContractiveBasin F pStar r ρ) :
    IsPerformativeEquilibrium F pStar ∧
      (∀ q : X, dist q pStar ≤ r → IsPerformativeEquilibrium F q → q = pStar) ∧
      ∀ p₀ : X, dist p₀ pStar ≤ r →
        (∀ t : ℕ, dist (F^[t] p₀) pStar ≤ ρ ^ t * dist p₀ pStar) ∧
        Tendsto (fun t : ℕ => F^[t] p₀) atTop (nhds pStar) :=
  ⟨hb.fix, fun _ hq hfix => basin_unique_fixed_point hb hq hfix,
    fun _ hp => ⟨exponential_basin_snapback hb hp, basin_tendsto_attractor hb hp⟩⟩

/-- **Expansive Self-Reinforcing Instability (`F'(p*) > 1` Repels & Blocks Contractive Basin):**
For any smooth 1-D reflexive feedback map `F : ℝ → ℝ` with fixed point `F p* = p*` and derivative
`F'(p*) = d > 1`:
1. There exists `δ > 0` such that every `p ≠ p*` with `|p - p*| < δ` strictly moves away from `p*`
   (`|p - p*| < |F p - p*|`);
2. Consequently, `p*` cannot admit any `IsContractiveBasin F p* r ρ`. -/
theorem expansive_performative_repels_center (F : ℝ → ℝ) (pStar d : ℝ)
    (hfix : IsPerformativeEquilibrium F pStar) (hderiv : HasDerivAt F d pStar) (hd : 1 < d) :
    (∃ δ > 0, ∀ p : ℝ, p ≠ pStar → |p - pStar| < δ → |p - pStar| < |F p - pStar|) ∧
      ¬ ∃ (r ρ : ℝ), IsContractiveBasin F pStar r ρ := by
  have htend := hderiv.tendsto_slope_zero
  have hε : 0 < (d - 1) / 2 := by linarith
  rcases Metric.tendsto_nhdsWithin_nhds.mp htend ((d - 1) / 2) hε with ⟨δ, hδ_pos, hδ⟩
  have hrepel : ∀ p : ℝ, p ≠ pStar → |p - pStar| < δ → |p - pStar| < |F p - pStar| := by
    intro p hp_ne hp_lt
    set t : ℝ := p - pStar
    have ht_ne : t ≠ 0 := sub_ne_zero.mpr hp_ne
    have ht_mem : t ∈ ({0} : Set ℝ)ᶜ := ht_ne
    have ht_dist : dist t 0 < δ := by simpa [Real.dist_eq] using hp_lt
    have hslope := hδ ht_mem ht_dist
    rw [Real.dist_eq, smul_eq_mul, show pStar + t = p by dsimp only [t]; ring, hfix] at hslope
    have hgt1 : 1 < t⁻¹ * (F p - pStar) := by
      have h1 := (abs_lt.mp hslope).1
      linarith
    have habs_gt1 : 1 < |t⁻¹ * (F p - pStar)| := lt_of_lt_of_le hgt1 (le_abs_self _)
    rw [abs_mul, abs_inv] at habs_gt1
    have ht_abs_pos : 0 < |t| := abs_pos.mpr ht_ne
    have hmul := mul_lt_mul_of_pos_left habs_gt1 ht_abs_pos
    rw [mul_one, ← mul_assoc, mul_inv_cancel₀ ht_abs_pos.ne', one_mul] at hmul
    exact hmul
  refine ⟨⟨δ, hδ_pos, hrepel⟩, ?_⟩
  rintro ⟨r, ρ, hb⟩
  let step : ℝ := min (r / 2) (δ / 2)
  have hstep_pos : 0 < step := lt_min (by linarith [hb.r_pos]) (by linarith)
  let p : ℝ := pStar + step
  have hp_ne : p ≠ pStar := by intro h; linarith
  have hp_diff : p - pStar = step := by dsimp only [p]; ring
  have hp_lt_δ : |p - pStar| < δ := by
    rw [hp_diff, abs_of_pos hstep_pos]
    exact lt_of_le_of_lt (min_le_right _ _) (by linarith)
  have hp_le_r : dist p pStar ≤ r := by
    rw [Real.dist_eq, hp_diff, abs_of_pos hstep_pos]
    exact le_trans (min_le_left _ _) (by linarith [hb.r_pos])
  have haway := hrepel p hp_ne hp_lt_δ
  have hcontr := hb.contr p hp_le_r
  rw [Real.dist_eq, Real.dist_eq] at hcontr
  have hp_abs_pos : 0 < |p - pStar| := abs_pos.mpr (sub_ne_zero.mpr hp_ne)
  have hstrict : ρ * |p - pStar| < |p - pStar| := by
    have := mul_lt_mul_of_pos_right hb.rho_lt_one hp_abs_pos
    linarith
  linarith

theorem cubicReflexMap_fixed_points (μ : ℝ) :
    IsPerformativeEquilibrium (cubicReflexMap μ) (-1) ∧
    IsPerformativeEquilibrium (cubicReflexMap μ) 0 ∧
    IsPerformativeEquilibrium (cubicReflexMap μ) 1 := by
  unfold IsPerformativeEquilibrium cubicReflexMap
  refine ⟨by ring, by ring, by ring⟩

theorem cubicReflexMap_hasDerivAt (μ p : ℝ) :
    HasDerivAt (cubicReflexMap μ) (1 + μ * (1 - 3 * p ^ 2)) p := by
  have h1 : HasDerivAt (fun x : ℝ => x) 1 p := hasDerivAt_id p
  have h2 : HasDerivAt (fun x : ℝ => x ^ 3) (3 * p ^ 2) p := by
    simpa using hasDerivAt_pow 3 p
  have hpoly : HasDerivAt (fun x : ℝ => x - x ^ 3) (1 - 3 * p ^ 2) p := h1.sub h2
  have hscaled : HasDerivAt (fun x : ℝ => x + μ * (x - x ^ 3)) (1 + μ * (1 - 3 * p ^ 2)) p :=
    h1.add (hpoly.const_mul μ)
  have heq : (fun x : ℝ => x + μ * (x - x ^ 3)) = cubicReflexMap μ := by
    funext x; unfold cubicReflexMap; ring
  rwa [heq] at hscaled

/-- Subcritical contractive regime (`μ = -1/2`, `F'(0) = 1/2 < 1`): unique calibrated basin around `0`. -/
theorem cubicReflexMap_subcritical_basin :
    IsContractiveBasin (cubicReflexMap (-(1 / 2 : ℝ))) 0 (1 / 2) (5 / 8) := by
  refine
    { fix := (cubicReflexMap_fixed_points (-(1 / 2 : ℝ))).2.1
      r_pos := by norm_num
      rho_nonneg := by norm_num
      rho_lt_one := by norm_num
      contr := fun x hx => ?_ }
  simp only [Real.dist_eq, sub_zero] at hx ⊢
  have hfac : cubicReflexMap (-(1 / 2 : ℝ)) x = x * (1 / 2 + (1 / 2) * x ^ 2) := by
    unfold cubicReflexMap; ring
  rw [hfac, abs_mul]
  have hx2 : x ^ 2 ≤ 1 / 4 := by
    have h1 := abs_le.mp hx
    nlinarith
  have hcoeff_nn : 0 ≤ 1 / 2 + (1 / 2) * x ^ 2 := by positivity
  rw [abs_of_nonneg hcoeff_nn]
  have hcoeff_le : 1 / 2 + (1 / 2) * x ^ 2 ≤ 5 / 8 := by linarith
  have hmul := mul_le_mul_of_nonneg_left hcoeff_le (abs_nonneg x)
  linarith

/-- Supercritical center repulsion (`μ = 1/2`, `F'(0) = 3/2 > 1`): `0` repels every `0 < |p| ≤ 1/2`. -/
theorem cubicReflexMap_supercritical_center_repels :
    HasDerivAt (cubicReflexMap (1 / 2 : ℝ)) (3 / 2) 0 ∧
      (∀ p : ℝ, |p| ≤ 1 / 2 → (11 / 8 : ℝ) * |p| ≤ |cubicReflexMap (1 / 2 : ℝ) p|) ∧
      ¬ ∃ (r ρ : ℝ), IsContractiveBasin (cubicReflexMap (1 / 2 : ℝ)) 0 r ρ := by
  have hd : HasDerivAt (cubicReflexMap (1 / 2 : ℝ)) (3 / 2) 0 := by
    have h := cubicReflexMap_hasDerivAt (1 / 2 : ℝ) 0
    norm_num at h
    exact h
  have hrep : ∀ p : ℝ, |p| ≤ 1 / 2 → (11 / 8 : ℝ) * |p| ≤ |cubicReflexMap (1 / 2 : ℝ) p| := by
    intro p hp
    have hfac : cubicReflexMap (1 / 2 : ℝ) p = p * (3 / 2 - (1 / 2) * p ^ 2) := by
      unfold cubicReflexMap; ring
    rw [hfac, abs_mul]
    have hp2 : p ^ 2 ≤ 1 / 4 := by
      have h1 := abs_le.mp hp
      nlinarith
    have hcoeff_ge : 11 / 8 ≤ 3 / 2 - (1 / 2) * p ^ 2 := by linarith
    have hcoeff_nn : 0 ≤ 3 / 2 - (1 / 2) * p ^ 2 := by linarith
    rw [abs_of_nonneg hcoeff_nn]
    have hmul := mul_le_mul_of_nonneg_left hcoeff_ge (abs_nonneg p)
    linarith
  have hno := (expansive_performative_repels_center (cubicReflexMap (1 / 2 : ℝ)) 0 (3 / 2)
    (cubicReflexMap_fixed_points (1 / 2 : ℝ)).2.1 hd (by norm_num)).2
  exact ⟨hd, hrep, hno⟩

/-- Supercritical dual self-fulfilling contractive basins (`p_low = -1` and `p_high = +1`,
`r = 1/4`, `ρ = 1/2`). -/
theorem cubicReflexMap_supercritical_dual_basins :
    IsContractiveBasin (cubicReflexMap (1 / 2 : ℝ)) (-1) (1 / 4) (1 / 2) ∧
      IsContractiveBasin (cubicReflexMap (1 / 2 : ℝ)) 1 (1 / 4) (1 / 2) := by
  constructor
  · refine
      { fix := (cubicReflexMap_fixed_points (1 / 2 : ℝ)).1
        r_pos := by norm_num
        rho_nonneg := by norm_num
        rho_lt_one := by norm_num
        contr := fun x hx => ?_ }
    simp only [Real.dist_eq] at hx ⊢
    have hfac : cubicReflexMap (1 / 2 : ℝ) x - (-1) =
        -(1 / 2 : ℝ) * (x - (-1)) ^ 2 * (x - 2) := by
      unfold cubicReflexMap; ring
    rw [hfac, abs_mul, abs_mul, abs_neg, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2), abs_pow]
    have hx_b := abs_le.mp hx
    have hx2_abs : |x - 2| ≤ 13 / 4 := by
      rw [abs_le]; constructor <;> linarith
    have hprod : (1 / 2 : ℝ) * |x - (-1)| * |x - 2| ≤ 1 / 2 := by
      have h1 : |x - (-1)| * |x - 2| ≤ (1 / 4) * (13 / 4) :=
        mul_le_mul hx hx2_abs (abs_nonneg _) (by norm_num)
      linarith
    have hmul := mul_le_mul_of_nonneg_left hprod (abs_nonneg (x - (-1)))
    nlinarith
  · refine
      { fix := (cubicReflexMap_fixed_points (1 / 2 : ℝ)).2.2
        r_pos := by norm_num
        rho_nonneg := by norm_num
        rho_lt_one := by norm_num
        contr := fun x hx => ?_ }
    simp only [Real.dist_eq] at hx ⊢
    have hfac : cubicReflexMap (1 / 2 : ℝ) x - 1 =
        -(1 / 2 : ℝ) * (x - 1) ^ 2 * (x + 2) := by
      unfold cubicReflexMap; ring
    rw [hfac, abs_mul, abs_mul, abs_neg, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2), abs_pow]
    have hx_b := abs_le.mp hx
    have hx2_abs : |x + 2| ≤ 13 / 4 := by
      rw [abs_le]; constructor <;> linarith
    have hprod : (1 / 2 : ℝ) * |x - 1| * |x + 2| ≤ 1 / 2 := by
      have h1 : |x - 1| * |x + 2| ≤ (1 / 4) * (13 / 4) :=
        mul_le_mul hx hx2_abs (abs_nonneg _) (by norm_num)
      linarith
    have hmul := mul_le_mul_of_nonneg_left hprod (abs_nonneg (x - 1))
    nlinarith

/-- **Reflexive Performative Pitchfork Bifurcation Theorem:**
Crossing `F'(0) = 1` in the smooth reflexive family `cubicReflexMap μ`:
1. At `μ = -1/2` (`F'(0) = 1/2 < 1`), `0` is a unique contractive calibrated basin attractor;
2. At `μ = +1/2` (`F'(0) = 3/2 > 1`), `0` loses stability (`¬ ∃ r ρ, IsContractiveBasin ... 0 r ρ`)
   and bifurcates into two disjoint contractive self-fulfilling attractors `p_low = -1 < 0 < 1 = p_high`
   whose trajectories stay permanently separated by `≥ 1` after a finite horizon `T`. -/
theorem reflexive_pitchfork_multi_attractor_bifurcation :
    let F_sub := cubicReflexMap (-(1 / 2 : ℝ))
    let F_sup := cubicReflexMap (1 / 2 : ℝ)
    IsContractiveBasin F_sub 0 (1 / 2) (5 / 8) ∧
      (¬ ∃ (r ρ : ℝ), IsContractiveBasin F_sup 0 r ρ) ∧
      IsContractiveBasin F_sup (-1) (1 / 4) (1 / 2) ∧
      IsContractiveBasin F_sup 1 (1 / 4) (1 / 2) ∧
      ∀ x x' : ℝ, dist x (-1) ≤ 1 / 4 → dist x' 1 ≤ 1 / 4 →
        Tendsto (fun t : ℕ => F_sup^[t] x) atTop (nhds (-1)) ∧
        Tendsto (fun t : ℕ => F_sup^[t] x') atTop (nhds 1) ∧
        ∃ T : ℕ, ∀ t ≥ T, (1 : ℝ) ≤ dist (F_sup^[t] x) (F_sup^[t] x') := by
  intro F_sub F_sup
  have hdual := cubicReflexMap_supercritical_dual_basins
  refine ⟨cubicReflexMap_subcritical_basin,
    cubicReflexMap_supercritical_center_repels.2.2,
    hdual.1, hdual.2, fun x x' hx hx' => ?_⟩
  have hsep := two_basin_separatrix_flip (by norm_num : (-1 : ℝ) ≠ 1) hdual.1 hdual.2 hx hx'
  have hd : dist (-1 : ℝ) 1 / 2 = 1 := by rw [Real.dist_eq]; norm_num
  rw [hd] at hsep
  exact hsep

end ReflexivePerformativeBifurcation

end
end StandaloneProofs.CrossFieldBridges.LawvereFixedPointAndPerformativeEquilibriumLimits
