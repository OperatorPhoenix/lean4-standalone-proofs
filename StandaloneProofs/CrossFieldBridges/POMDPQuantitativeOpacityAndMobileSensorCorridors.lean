import Mathlib

/-!
# POMDP Quantitative Opacity, Hardware Leakage Contracts & Mobile Sensor Coverage Corridors

Self-contained, `0 sorry` Lean 4 formalization of two cross-field bridges:

### Part I — Hardware Leakage Contracts & Stochastic DES / POMDP Quantitative Opacity
1. **Finite-State POMDP Belief-Marginalized Autoregressive Channel Bridge:**
   - `FinitePOMDP`, `IsValidPOMDP`, `forwardMass`, `prefixMass`, `stepObsMass`, `pomdpBelief`,
     `pomdpToARPolicy`, `pomdpToARPolicy_valid`, `trajProb_pomdpToARPolicy_eq_prefixMass`,
     `pomdpTraceChannel`, `pomdpTraceChannel_eq_prefixMass`.
2. **Hardware Leakage Contract Global `T`-Cycle Drift & Multi-Cycle Tightness:**
   - `hardware_leakage_contract_t_cycle_drift`, `pomdp_hardware_contract_t_cycle_drift`,
     `hardware_leakage_contract_t_cycle_drift_tight`.
3. **Stochastic DES / POMDP Quantitative Opacity & Optimal Lumpable Obfuscation:**
   - `liftTraceMask`, `MaskRefines`, `arPatternChannel_factor_of_refines`,
     `postGVuln_le_of_maskRefines`, `pomdp_lumpable_obfuscation_optimal_opacity`,
     `pomdp_belief_lumpable_implies_zero_loss`, `pomdp_non_lumpable_mask_tv_loss_floor`.
4. **Concrete Non-Vacuous 2-Secret, 2-State, 2-Cycle Hardware / POMDP Witness:**
   - `hwWitnessPOMDP`, `rtlWitnessPOMDP`, `hwWitnessPOMDP_valid`, `rtlWitnessPOMDP_valid`,
     `twoCycle_hardware_pomdp_contract_witness`.

### Part II — Mobile Sensor Coverage Corridors, Zero-Hole Drift & Untrusted-Proposer Repair
5. **Mobile Sensor Coverage Margin & Exact Spatial/Temporal Lipschitz Laws:**
   - `coverageMargin`, `coverageDecision`, `signedCoverageMargin`,
     `coverageMargin_pos_iff_strictlyCovered`, `coverageMargin_neg_iff_strictHole`,
     `coverageMargin_spatial_lipschitz`, `coverageMargin_temporal_lipschitz`,
     `signedCoverageMargin_spatial_lipschitz`, `signedCoverageMargin_temporal_lipschitz`.
6. **Certified Zero-Hole Temporal Drift Corridors, `π₀` Nerve Persistence & Morse Hole Birth:**
   - `mobile_sensor_mixed_corridor`, `mobile_sensor_zero_hole_corridor`,
     `mobile_sensor_pi0_nerve_persistence`, `mobile_sensor_interior_hole_birth_morse`.
7. **Untrusted-Proposer Coverage Repair & Footprint-Masked Worklist Verification Soundness:**
   - `mobileSensorCoverNativeVerifier`, `untrusted_proposer_mobile_atom_sound`,
     `acceptsRepair`, `untrusted_repair_proposer_certified_sound`.
8. **Sharp Non-Vacuous 2D Planar 2-Sensor Mobile Coverage Witness:**
   - `pt2`, `witnessPos`, `witnessRadius`, `witnessCover`, `witnessDomain`,
     `witnessPos_vel_bound`, `witness_2sensor_planar_corridor_exact_and_sharp`.

## Prior Art & Attribution

- **Provenance Badge:** `Conditional Reduction / Cross-Domain Bridge`
- **Verified Prior Art (Hardware Leakage Contracts & POMDP Quantitative Opacity):**
  - David Blackwell (1953) — channel garbling / experiment comparison.
  - John G. Kemeny and J. Laurie Snell (1960) — strong Markov lumpability.
  - Anooshiravan Saboori and Christoforos N. Hadjicostis (IEEE CDC 2007), *"Notions of security
    and opacity in discrete event systems"*, and (IEEE Trans. Automation Science and Engineering
    2011, 8(3), pp. 549–559), *"Verification of K-step opacity and analysis of its complexity"* —
    state-based opacity in discrete event systems.
  - Mário S. Alvim et al. (2020), *The Science of Quantitative Information Flow*, Springer — Bayes /
    `g`-vulnerability leakage quantification.
  - Gideon Mohr, Marco Guarnieri, and Jan Reineke (2024, `arXiv:2401.09383`), *"Synthesizing
    Hardware-Software Leakage Contracts for RISC-V Open-Source Processors"* (LeaSyn) —
    cycle-by-cycle hardware-software leakage contract semantics.
- **Verified Prior Art (Mobile Sensor Coverage Corridors & Untrusted-Proposer Repair):**
  - Jean Leray (1945) and Ulrich Bauer, Michael Kerber, Fabian Roll, and Alexander Rolle (2023) —
    nerve theorems for geometric ball covers.
  - Shunsaku Yadokoro and Subhrajit Bhattacharya (2024, `arXiv:2312.04825`), *"Weighted
    Combinatorial Laplacian and its Application to Coverage Repair in Sensor Networks"* —
    topological coverage hole detection and Laplacian gradient-based repair in mobile sensor
    networks.

## Scope & Non-Claims

- **POMDP Quantitative Opacity & Hardware Leakage Contracts:** Applies to finite-state,
  finite-observation discrete-time POMDPs and finite-horizon (`T`-cycle) deterministic/stochastic
  observation masks. Models abstract microarchitectural leakage contracts as stochastic trace
  channels rather than cycle-accurate RTL Verilog/SystemVerilog semantics or physical side-channel
  analog noise.
- **Mobile Sensor Coverage Corridors:** Applies to finite collections of Euclidean disk/ball
  sensors with known sensing radii `R_i` and bounded speeds `‖p_i(t) - p_i(t_0)‖ ≤ v_max |t - t_0|`
  over declared compact/finite check domains. Certifies *soundness* of any accepted repair
  configuration and its temporal persistence corridor; does not prove convergence or completeness of
  any specific repair optimization algorithm (e.g., Laplacian gradient descent).
-/

set_option autoImplicit false

namespace StandaloneProofs.CrossFieldBridges.POMDPQuantitativeOpacityAndMobileSensorCorridors

open scoped BigOperators
open Finset Metric

/-! ## Preliminaries A: Finite Distributions, Autoregressive TV Coupling & QIF Channels -/

section QIFAndAutoregressivePreliminaries

/-- A finite discrete probability distribution on `α`. -/
def IsProbDist {α : Type*} [Fintype α] (p : α → ℝ) : Prop :=
  (∀ a : α, 0 ≤ p a) ∧ (∑ a : α, p a) = 1

/-- Row-stochastic finite channel `K : X → Y → ℝ`. -/
def IsStochasticChannel {X Y : Type*} [Fintype Y] (K : X → Y → ℝ) : Prop :=
  ∀ x : X, IsProbDist (K x)

/-- Total variation distance `TV(p, q) = (1 / 2) ∑_a |p a - q a|` on a finite space `α`. -/
noncomputable def tvDist {α : Type*} [Fintype α] (p q : α → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ a : α, |p a - q a|

theorem tvDist_self {α : Type*} [Fintype α] (p : α → ℝ) : tvDist p p = 0 := by
  simp [tvDist]

theorem tvDist_symm {α : Type*} [Fintype α] (p q : α → ℝ) : tvDist p q = tvDist q p :=
  congrArg ((1 / 2 : ℝ) * ·) (Finset.sum_congr rfl fun a _ => abs_sub_comm (p a) (q a))

theorem tvDist_triangle {α : Type*} [Fintype α] (p q r : α → ℝ) :
    tvDist p r ≤ tvDist p q + tvDist q r := by
  unfold tvDist
  have hsum : ∑ a : α, |p a - r a| ≤ (∑ a : α, |p a - q a|) + (∑ a : α, |q a - r a|) := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_le_sum fun a _ => abs_sub_le (p a) (q a) (r a)
  linarith

/-- Finite-horizon autoregressive next-symbol transition kernel over alphabet `V`. -/
abbrev ARPolicy (V : Type*) := (t : ℕ) → (Fin t → V) → V → ℝ

/-- Validity predicate for an autoregressive policy. -/
def IsValidARPolicy {V : Type*} [Fintype V] (P : ARPolicy V) : Prop :=
  ∀ (t : ℕ) (h : Fin t → V), IsProbDist (P t h)

/-- Joint probability `P_{1:T}(y) = ∏_{t < T} P_t(y_t | y_{<t})` of a length-`T` trajectory `y`. -/
def trajProb {V : Type*} (P : ARPolicy V) : (T : ℕ) → (Fin T → V) → ℝ
  | 0, _ => 1
  | T + 1, y => trajProb P T (fun i => y i.castSucc) * P T (fun i => y i.castSucc) (y (Fin.last T))

/-- Canonical equivalence splitting a length-`(T + 1)` trajectory into `(prefix, last symbol)`. -/
def finSuccEquivProd (T : ℕ) (V : Type*) : (Fin (T + 1) → V) ≃ (Fin T → V) × V where
  toFun y := (fun i => y i.castSucc, y (Fin.last T))
  invFun p := Fin.snoc p.1 p.2
  left_inv y := funext fun i => Fin.lastCases (by simp [Fin.snoc]) (fun j => by simp [Fin.snoc]) i
  right_inv p := Prod.ext (funext fun j => by simp [Fin.snoc]) (by simp [Fin.snoc])

theorem trajProb_isProbDist {V : Type*} [Fintype V] {P : ARPolicy V}
    (hP : IsValidARPolicy P) : ∀ T : ℕ, IsProbDist (trajProb P T)
  | 0 => ⟨fun _ => by norm_num [trajProb], by simp [trajProb]⟩
  | T + 1 => by
    have ih := trajProb_isProbDist hP T
    refine ⟨fun y => mul_nonneg (ih.1 _) ((hP T _).1 _), ?_⟩
    rw [Fintype.sum_equiv (finSuccEquivProd T V) (trajProb P (T + 1))
        (fun p => trajProb P T p.1 * P T p.1 p.2) (fun _ => rfl), Fintype.sum_prod_type]
    have hinner : ∀ h : Fin T → V, ∑ v : V, trajProb P T h * P T h v = trajProb P T h := fun h => by
      rw [← Finset.mul_sum, (hP T h).2, mul_one]
    rw [Finset.sum_congr rfl (fun h _ => hinner h), ih.2]

theorem tvDist_trajProb_succ_le {V : Type*} [Fintype V] {P Q : ARPolicy V}
    (hP : IsValidARPolicy P) (hQ : IsValidARPolicy Q) (T : ℕ) :
    tvDist (trajProb P (T + 1)) (trajProb Q (T + 1)) ≤
      tvDist (trajProb P T) (trajProb Q T) +
      ∑ h : Fin T → V, trajProb P T h * tvDist (P T h) (Q T h) := by
  have hPdist := trajProb_isProbDist hP T
  unfold tvDist
  rw [Fintype.sum_equiv (finSuccEquivProd T V)
      (fun y => |trajProb P (T + 1) y - trajProb Q (T + 1) y|)
      (fun p => |trajProb P T p.1 * P T p.1 p.2 - trajProb Q T p.1 * Q T p.1 p.2|) (fun _ => rfl),
    Fintype.sum_prod_type]
  have hpt : ∀ (h : Fin T → V) (v : V),
      |trajProb P T h * P T h v - trajProb Q T h * Q T h v| ≤
        |trajProb P T h - trajProb Q T h| * Q T h v +
        trajProb P T h * |P T h v - Q T h v| := fun h v => by
    rw [show trajProb P T h * P T h v - trajProb Q T h * Q T h v =
        (trajProb P T h - trajProb Q T h) * Q T h v + trajProb P T h * (P T h v - Q T h v) by ring]
    exact (abs_add_le _ _).trans_eq (by
      rw [abs_mul, abs_mul, abs_of_nonneg ((hQ T h).1 v), abs_of_nonneg (hPdist.1 h)])
  have hsum_v : ∀ h : Fin T → V,
      ∑ v : V, |trajProb P T h * P T h v - trajProb Q T h * Q T h v| ≤
        |trajProb P T h - trajProb Q T h| + trajProb P T h * ∑ v : V, |P T h v - Q T h v| := fun h => by
    calc ∑ v : V, |trajProb P T h * P T h v - trajProb Q T h * Q T h v|
        ≤ ∑ v : V, (|trajProb P T h - trajProb Q T h| * Q T h v +
            trajProb P T h * |P T h v - Q T h v|) := Finset.sum_le_sum fun v _ => hpt h v
      _ = |trajProb P T h - trajProb Q T h| + trajProb P T h * ∑ v : V, |P T h v - Q T h v| := by
          rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum, (hQ T h).2, mul_one]
  have hsum_all := (Finset.sum_le_sum fun h (_ : h ∈ Finset.univ) => hsum_v h).trans_eq Finset.sum_add_distrib
  have hfactor : ∑ h : Fin T → V, trajProb P T h * ((1 / 2 : ℝ) * ∑ v : V, |P T h v - Q T h v|) =
      (1 / 2 : ℝ) * ∑ h : Fin T → V, trajProb P T h * ∑ v : V, |P T h v - Q T h v| := by
    rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hfactor]; linarith

theorem autoregressive_tv_telescoping_bound {V : Type*} [Fintype V] {P Q : ARPolicy V}
    (hP : IsValidARPolicy P) (hQ : IsValidARPolicy Q) :
    ∀ T : ℕ,
      tvDist (trajProb P T) (trajProb Q T) ≤
        ∑ t : Fin T, ∑ h : Fin t.val → V,
          trajProb P t.val h * tvDist (P t.val h) (Q t.val h)
  | 0 => by rw [show trajProb P 0 = trajProb Q 0 from rfl, tvDist_self]; simp
  | T + 1 => by
    rw [Fin.sum_univ_castSucc]; simp only [Fin.val_castSucc, Fin.val_last]
    exact (tvDist_trajProb_succ_le hP hQ T).trans
      (add_le_add (autoregressive_tv_telescoping_bound hP hQ T) le_rfl)

/-- Probabilistic dynamical lumpability predicate: continuation distributions are constant on
every fiber of `π : S → Q`. -/
def IsProbLumpable {S Q V : Type*} (π : S → Q) (K : S → V → ℝ) : Prop :=
  ∀ s₁ s₂ : S, π s₁ = π s₂ → ∀ v : V, K s₁ v = K s₂ v

theorem lumpable_iff_continuation_factors {S Q V : Type*} (π : S → Q) (K : S → V → ℝ) :
    IsProbLumpable π K ↔ ∃ Kbar : Q → V → ℝ, ∀ (s : S) (v : V), K s v = Kbar (π s) v := by
  refine ⟨fun hlump => ?_, fun ⟨Kbar, hfac⟩ s₁ s₂ hfib v => by rw [hfac, hfac, hfib]⟩
  classical
  refine ⟨fun q v => if h : ∃ s : S, π s = q then K (Classical.choose h) v else 0, fun s v => ?_⟩
  have hex : ∃ s' : S, π s' = π s := ⟨s, rfl⟩
  simp only [hex, ↓reduceDIte]
  exact hlump s (Classical.choose hex) (Classical.choose_spec hex).symm v

theorem non_lumpable_forces_positive_tv_loss {S Q V : Type*} [Fintype V]
    (π : S → Q) (K : S → V → ℝ) (Kbar : Q → V → ℝ)
    {s₁ s₂ : S} (hfib : π s₁ = π s₂) :
    (1 / 2 : ℝ) * tvDist (K s₁) (K s₂) ≤
      max (tvDist (K s₁) (Kbar (π s₁))) (tvDist (K s₂) (Kbar (π s₂))) := by
  have htri := tvDist_triangle (K s₁) (Kbar (π s₁)) (K s₂)
  rw [hfib] at htri ⊢
  rw [tvDist_symm (Kbar (π s₂)) (K s₂)] at htri
  linarith [le_max_left (tvDist (K s₁) (Kbar (π s₂))) (tvDist (K s₂) (Kbar (π s₂))),
    le_max_right (tvDist (K s₁) (Kbar (π s₂))) (tvDist (K s₂) (Kbar (π s₂)))]

/-- Matrix composition `(K * G)(x, z) = ∑_y K(x, y) G(y, z)` of two finite channels. -/
def channelComp {X Y Z : Type*} [Fintype Y] (K : X → Y → ℝ) (G : Y → Z → ℝ) (x : X) (z : Z) : ℝ :=
  ∑ y : Y, K x y * G y z

/-- Deterministic post-processing quotient `π : Y → Z` as a `0/1`-valued row-stochastic matrix. -/
def detGarbling {Y Z : Type*} [DecidableEq Z] (π : Y → Z) (y : Y) (z : Z) : ℝ :=
  if π y = z then 1 else 0

/-- Posterior `g`-vulnerability `V_g(μ, K) = ∑_y max_w ∑_x μ(x) K(x, y) g(w, x)`. -/
noncomputable def postGVuln {X Y W : Type*} [Fintype X] [Fintype Y] [Fintype W] [Nonempty W]
    (μ : X → ℝ) (K : X → Y → ℝ) (g : W → X → ℝ) : ℝ :=
  ∑ y : Y,
    (Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ x : X, μ x * K x y * g w x)

/-- Standard Bayes identity gain matrix `g(w, x) = 1_{w = x}`. -/
def bayesGain {X : Type*} [DecidableEq X] (w x : X) : ℝ :=
  if w = x then 1 else 0

theorem detGarbling_isStochasticChannel {Y Z : Type*} [Fintype Z] [DecidableEq Z] (π : Y → Z) :
    IsStochasticChannel (detGarbling π) := by
  intro y
  constructor
  · intro z; unfold detGarbling; split_ifs <;> norm_num
  · unfold detGarbling; simp

theorem blackwell_qif_data_processing {X Y Z W : Type*}
    [Fintype X] [Fintype Y] [Fintype Z] [Fintype W] [Nonempty W]
    (μ : X → ℝ) (K : X → Y → ℝ) {G : Y → Z → ℝ} (hG : IsStochasticChannel G) (g : W → X → ℝ) :
    postGVuln μ (channelComp K G) g ≤ postGVuln μ K g := by
  unfold postGVuln channelComp
  have hterm : ∀ z : Z,
      (Finset.univ : Finset W).sup' Finset.univ_nonempty
        (fun w => ∑ x : X, μ x * (∑ y : Y, K x y * G y z) * g w x) ≤
      ∑ y : Y, G y z *
        (Finset.univ : Finset W).sup' Finset.univ_nonempty
          (fun w => ∑ x : X, μ x * K x y * g w x) := by
    intro z
    rw [Finset.sup'_le_iff]
    intro w _
    have hrew : ∑ x : X, μ x * (∑ y : Y, K x y * G y z) * g w x =
        ∑ y : Y, G y z * ∑ x : X, μ x * K x y * g w x := by
      have h1 : ∀ x : X, μ x * (∑ y : Y, K x y * G y z) * g w x =
          ∑ y : Y, G y z * (μ x * K x y * g w x) := fun x => by
        rw [Finset.mul_sum, Finset.sum_mul]
        refine Finset.sum_congr rfl fun y _ => by ring
      rw [Finset.sum_congr rfl (fun x _ => h1 x), Finset.sum_comm]
      refine Finset.sum_congr rfl fun y _ => (Finset.mul_sum _ _ _).symm
    rw [hrew]
    refine Finset.sum_le_sum fun y _ => ?_
    exact mul_le_mul_of_nonneg_left
      (Finset.le_sup' (fun w' => ∑ x : X, μ x * K x y * g w' x) (Finset.mem_univ w))
      ((hG y).1 z)
  calc ∑ z : Z, (Finset.univ : Finset W).sup' Finset.univ_nonempty
        (fun w => ∑ x : X, μ x * (∑ y : Y, K x y * G y z) * g w x)
      ≤ ∑ z : Z, ∑ y : Y, G y z *
          (Finset.univ : Finset W).sup' Finset.univ_nonempty
            (fun w => ∑ x : X, μ x * K x y * g w x) := Finset.sum_le_sum fun z _ => hterm z
    _ = ∑ y : Y, (∑ z : Z, G y z) *
          (Finset.univ : Finset W).sup' Finset.univ_nonempty
            (fun w => ∑ x : X, μ x * K x y * g w x) := by
        rw [Finset.sum_comm]
        refine Finset.sum_congr rfl fun y _ => (Finset.sum_mul _ _ _).symm
    _ = ∑ y : Y, (Finset.univ : Finset W).sup' Finset.univ_nonempty
          (fun w => ∑ x : X, μ x * K x y * g w x) := by
        refine Finset.sum_congr rfl fun y _ => by rw [(hG y).2, one_mul]

theorem postGVuln_detQuotient_le {X Y Z W : Type*}
    [Fintype X] [Fintype Y] [Fintype Z] [Fintype W] [Nonempty W] [DecidableEq Z]
    (μ : X → ℝ) (K : X → Y → ℝ) (π : Y → Z) (g : W → X → ℝ) :
    postGVuln μ (channelComp K (detGarbling π)) g ≤ postGVuln μ K g :=
  blackwell_qif_data_processing μ K (detGarbling_isStochasticChannel π) g

theorem tvDist_channelComp_le {X Y Z : Type*} [Fintype Y] [Fintype Z]
    (K₁ K₂ : X → Y → ℝ) {G : Y → Z → ℝ} (hG : IsStochasticChannel G) (x : X) :
    tvDist (channelComp K₁ G x) (channelComp K₂ G x) ≤ tvDist (K₁ x) (K₂ x) := by
  unfold tvDist channelComp
  have hsum : ∑ z : Z, |(∑ y : Y, K₁ x y * G y z) - (∑ y : Y, K₂ x y * G y z)| ≤
      ∑ y : Y, |K₁ x y - K₂ x y| := by
    calc ∑ z : Z, |(∑ y : Y, K₁ x y * G y z) - (∑ y : Y, K₂ x y * G y z)|
        = ∑ z : Z, |∑ y : Y, (K₁ x y - K₂ x y) * G y z| := by
          refine Finset.sum_congr rfl fun z _ => ?_
          rw [← Finset.sum_sub_distrib]
          congr 1
          refine Finset.sum_congr rfl fun y _ => by ring
      _ ≤ ∑ z : Z, ∑ y : Y, |(K₁ x y - K₂ x y) * G y z| :=
          Finset.sum_le_sum fun z _ => Finset.abs_sum_le_sum_abs _ _
      _ = ∑ z : Z, ∑ y : Y, |K₁ x y - K₂ x y| * G y z := by
          refine Finset.sum_congr rfl fun z _ => Finset.sum_congr rfl fun y _ => ?_
          rw [abs_mul, abs_of_nonneg ((hG y).1 z)]
      _ = ∑ y : Y, |K₁ x y - K₂ x y| * ∑ z : Z, G y z := by
          rw [Finset.sum_comm]
          refine Finset.sum_congr rfl fun y _ => (Finset.mul_sum _ _ _).symm
      _ = ∑ y : Y, |K₁ x y - K₂ x y| := by
          refine Finset.sum_congr rfl fun y _ => by rw [(hG y).2, mul_one]
  linarith

private theorem abs_sup'_sub_sup'_le {α : Type*} (s : Finset α) (hs : s.Nonempty)
    (f g : α → ℝ) {B : ℝ} (hB : ∀ a ∈ s, |f a - g a| ≤ B) :
    |s.sup' hs f - s.sup' hs g| ≤ B := by
  rw [abs_le]
  constructor
  · have h2 : s.sup' hs g ≤ s.sup' hs f + B := by
      rw [Finset.sup'_le_iff]
      intro a ha
      have h1 : f a ≤ s.sup' hs f := Finset.le_sup' f ha
      have hd : -B ≤ f a - g a := (abs_le.mp (hB a ha)).1
      linarith
    linarith
  · have h1 : s.sup' hs f ≤ s.sup' hs g + B := by
      rw [Finset.sup'_le_iff]
      intro a ha
      have h2 : g a ≤ s.sup' hs g := Finset.le_sup' g ha
      have hd : f a - g a ≤ B := (abs_le.mp (hB a ha)).2
      linarith
    linarith

theorem postGVuln_tv_stability {X Y W : Type*}
    [Fintype X] [Fintype Y] [Fintype W] [Nonempty W]
    {μ : X → ℝ} (hμ : ∀ x : X, 0 ≤ μ x)
    (K₁ K₂ : X → Y → ℝ) (g : W → X → ℝ) {Mg : ℝ} (hMg : ∀ w x, |g w x| ≤ Mg) :
    |postGVuln μ K₁ g - postGVuln μ K₂ g| ≤
      Mg * ∑ x : X, μ x * (2 * tvDist (K₁ x) (K₂ x)) := by
  unfold postGVuln
  rw [← Finset.sum_sub_distrib]
  have hterm : ∀ y : Y,
      |(Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ x : X, μ x * K₁ x y * g w x) -
       (Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ x : X, μ x * K₂ x y * g w x)| ≤
      ∑ x : X, μ x * |K₁ x y - K₂ x y| * Mg := by
    intro y
    refine abs_sup'_sub_sup'_le Finset.univ Finset.univ_nonempty _ _ (fun w _ => ?_)
    rw [← Finset.sum_sub_distrib]
    calc |∑ x : X, (μ x * K₁ x y * g w x - μ x * K₂ x y * g w x)|
        ≤ ∑ x : X, |μ x * K₁ x y * g w x - μ x * K₂ x y * g w x| :=
          Finset.abs_sum_le_sum_abs _ _
      _ = ∑ x : X, μ x * |K₁ x y - K₂ x y| * |g w x| := by
          refine Finset.sum_congr rfl fun x _ => ?_
          rw [show μ x * K₁ x y * g w x - μ x * K₂ x y * g w x =
            μ x * (K₁ x y - K₂ x y) * g w x by ring,
            abs_mul, abs_mul, abs_of_nonneg (hμ x)]
      _ ≤ ∑ x : X, μ x * |K₁ x y - K₂ x y| * Mg := by
          refine Finset.sum_le_sum fun x _ => ?_
          exact mul_le_mul_of_nonneg_left (hMg w x) (mul_nonneg (hμ x) (abs_nonneg _))
  calc |∑ y : Y, ((Finset.univ : Finset W).sup' Finset.univ_nonempty
          (fun w => ∑ x : X, μ x * K₁ x y * g w x) -
        (Finset.univ : Finset W).sup' Finset.univ_nonempty
          (fun w => ∑ x : X, μ x * K₂ x y * g w x))|
      ≤ ∑ y : Y, |(Finset.univ : Finset W).sup' Finset.univ_nonempty
          (fun w => ∑ x : X, μ x * K₁ x y * g w x) -
        (Finset.univ : Finset W).sup' Finset.univ_nonempty
          (fun w => ∑ x : X, μ x * K₂ x y * g w x)| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ y : Y, ∑ x : X, μ x * |K₁ x y - K₂ x y| * Mg := Finset.sum_le_sum fun y _ => hterm y
    _ = Mg * ∑ x : X, μ x * (2 * tvDist (K₁ x) (K₂ x)) := by
        rw [Finset.sum_comm, Finset.mul_sum]
        refine Finset.sum_congr rfl fun x _ => ?_
        unfold tvDist
        rw [show 2 * ((1 / 2 : ℝ) * ∑ y : Y, |K₁ x y - K₂ x y|) = ∑ y : Y, |K₁ x y - K₂ x y| by ring,
          Finset.mul_sum, Finset.mul_sum]
        refine Finset.sum_congr rfl fun y _ => by ring

/-- Horizon-`T` autoregressive secret-to-trajectory stochastic channel `x ↦ trajProb (P x) T`. -/
def arTrajChannel {X V : Type*} (P : X → ARPolicy V) (T : ℕ) (x : X) (y : Fin T → V) : ℝ :=
  trajProb (P x) T y

/-- Coarse observation-pattern channel obtained by deterministic post-processing `π`. -/
def arPatternChannel {X V Q : Type*} [Fintype V] [DecidableEq Q]
    (P : X → ARPolicy V) (T : ℕ) (π : (Fin T → V) → Q) : X → Q → ℝ :=
  channelComp (arTrajChannel P T) (detGarbling π)

theorem patternChannel_gVuln_le_trajChannel {X V Q W : Type*}
    [Fintype X] [Fintype V] [Fintype Q] [Fintype W] [Nonempty W] [DecidableEq Q]
    (μ : X → ℝ) (P : X → ARPolicy V) (T : ℕ) (π : (Fin T → V) → Q) (g : W → X → ℝ) :
    postGVuln μ (arPatternChannel P T π) g ≤ postGVuln μ (arTrajChannel P T) g :=
  postGVuln_detQuotient_le μ (arTrajChannel P T) π g

theorem lumpable_quotient_optimal_qif_and_zero_loss {X V Q W : Type*}
    [Fintype X] [Fintype V] [Fintype Q] [Fintype W] [Nonempty W] [DecidableEq Q]
    (P : X → ARPolicy V) (T : ℕ) (π : (Fin T → V) → Q)
    (K_cont : (Fin T → V) → V → ℝ) (hlump : IsProbLumpable π K_cont) :
    (∃ Kbar : Q → V → ℝ, ∀ (y : Fin T → V) (v : V), K_cont y v = Kbar (π y) v) ∧
    (∀ (μ : X → ℝ) (g : W → X → ℝ),
      postGVuln μ (arPatternChannel P T π) g ≤ postGVuln μ (arTrajChannel P T) g) :=
  ⟨(lumpable_iff_continuation_factors π K_cont).mp hlump,
   fun μ g => patternChannel_gVuln_le_trajChannel μ P T π g⟩

theorem autoregressive_qif_telescoping_drift_bound {X V W : Type*}
    [Fintype X] [Fintype V] [Fintype W] [Nonempty W]
    {μ : X → ℝ} (hμ : ∀ x : X, 0 ≤ μ x)
    {P Q : X → ARPolicy V}
    (hP : ∀ x : X, IsValidARPolicy (P x)) (hQ : ∀ x : X, IsValidARPolicy (Q x))
    (g : W → X → ℝ) {Mg : ℝ} (hMg0 : 0 ≤ Mg) (hMg : ∀ w x, |g w x| ≤ Mg) (T : ℕ) :
    |postGVuln μ (arTrajChannel P T) g - postGVuln μ (arTrajChannel Q T) g| ≤
      2 * Mg * ∑ x : X, μ x *
        ∑ t : Fin T, ∑ h : Fin t.val → V,
          trajProb (P x) t.val h * tvDist (P x t.val h) (Q x t.val h) := by
  have hst := postGVuln_tv_stability hμ (arTrajChannel P T) (arTrajChannel Q T) g hMg
  have hsum_le :
      (∑ x : X, μ x * (2 * tvDist (arTrajChannel P T x) (arTrajChannel Q T x))) ≤
        2 * ∑ x : X, μ x *
          ∑ t : Fin T, ∑ h : Fin t.val → V,
            trajProb (P x) t.val h * tvDist (P x t.val h) (Q x t.val h) := by
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum fun x _ => ?_
    have htel := autoregressive_tv_telescoping_bound (hP x) (hQ x) T
    have hmul : μ x * tvDist (arTrajChannel P T x) (arTrajChannel Q T x) ≤
        μ x * ∑ t : Fin T, ∑ h : Fin t.val → V,
          trajProb (P x) t.val h * tvDist (P x t.val h) (Q x t.val h) :=
      mul_le_mul_of_nonneg_left htel (hμ x)
    linarith
  have hmul_mg := mul_le_mul_of_nonneg_left hsum_le hMg0
  linarith

theorem autoregressive_pattern_qif_telescoping_drift_bound {X V Q_pat W : Type*}
    [Fintype X] [Fintype V] [Fintype Q_pat] [Fintype W] [Nonempty W] [DecidableEq Q_pat]
    {μ : X → ℝ} (hμ : ∀ x : X, 0 ≤ μ x)
    {P Q : X → ARPolicy V}
    (hP : ∀ x : X, IsValidARPolicy (P x)) (hQ : ∀ x : X, IsValidARPolicy (Q x))
    {T : ℕ} (π : (Fin T → V) → Q_pat)
    (g : W → X → ℝ) {Mg : ℝ} (hMg0 : 0 ≤ Mg) (hMg : ∀ w x, |g w x| ≤ Mg) :
    |postGVuln μ (arPatternChannel P T π) g - postGVuln μ (arPatternChannel Q T π) g| ≤
      2 * Mg * ∑ x : X, μ x *
        ∑ t : Fin T, ∑ h : Fin t.val → V,
          trajProb (P x) t.val h * tvDist (P x t.val h) (Q x t.val h) := by
  have hst := postGVuln_tv_stability hμ (arPatternChannel P T π) (arPatternChannel Q T π) g hMg
  have hsum_le :
      (∑ x : X, μ x * (2 * tvDist (arPatternChannel P T π x) (arPatternChannel Q T π x))) ≤
        2 * ∑ x : X, μ x *
          ∑ t : Fin T, ∑ h : Fin t.val → V,
            trajProb (P x) t.val h * tvDist (P x t.val h) (Q x t.val h) := by
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum fun x _ => ?_
    have hcontr : tvDist (arPatternChannel P T π x) (arPatternChannel Q T π x) ≤
        tvDist (arTrajChannel P T x) (arTrajChannel Q T x) :=
      tvDist_channelComp_le (arTrajChannel P T) (arTrajChannel Q T)
        (detGarbling_isStochasticChannel π) x
    have htel := le_trans hcontr (autoregressive_tv_telescoping_bound (hP x) (hQ x) T)
    have hmul := mul_le_mul_of_nonneg_left htel (hμ x)
    linarith
  have hmul_mg := mul_le_mul_of_nonneg_left hsum_le hMg0
  linarith

end QIFAndAutoregressivePreliminaries

/-! ## Section 1: Finite-State POMDP / Stochastic DES Exact Belief-Marginalized `ARPolicy` Bridge -/

section POMDPToARPolicy

/-- A finite-state discrete-time partially observable Markov system (POMDP / HMM / Stochastic DES)
over hidden states `S` and observation alphabet `V`. -/
structure FinitePOMDP (S V : Type*) where
  init : S → ℝ
  trans : S → S → ℝ
  emit : S → V → ℝ

/-- Stochastic validity predicate for a `FinitePOMDP`. -/
def IsValidPOMDP {S V : Type*} [Fintype S] [Fintype V] (M : FinitePOMDP S V) : Prop :=
  IsProbDist M.init ∧ (∀ s : S, IsProbDist (M.trans s)) ∧ (∀ s : S, IsProbDist (M.emit s))

/-- Exact unnormalized forward-filtering belief `α_t(h, s) = P(Y_{<t} = h, S_t = s)`. -/
def forwardMass {S V : Type*} [Fintype S] (M : FinitePOMDP S V) :
    (t : ℕ) → (Fin t → V) → S → ℝ
  | 0, _, s => M.init s
  | t + 1, h, s' =>
      ∑ s : S, forwardMass M t (fun i => h i.castSucc) s * M.emit s (h (Fin.last t)) * M.trans s s'

/-- Total observation prefix probability `Z_t(h) = ∑_s α_t(h, s) = P(Y_{<t} = h)`. -/
def prefixMass {S V : Type*} [Fintype S] (M : FinitePOMDP S V) (t : ℕ) (h : Fin t → V) : ℝ :=
  ∑ s : S, forwardMass M t h s

/-- Joint unnormalized mass `β_t(h, v) = ∑_s α_t(h, s) O(s, v) = P(Y_{<t} = h, Y_t = v)`. -/
def stepObsMass {S V : Type*} [Fintype S] (M : FinitePOMDP S V) (t : ℕ) (h : Fin t → V) (v : V) : ℝ :=
  ∑ s : S, forwardMass M t h s * M.emit s v

/-- Normalized Bayesian posterior belief `b_t(h, s) = α_t(h, s) / Z_t(h)` (fallback `M.init`). -/
noncomputable def pomdpBelief {S V : Type*} [Fintype S] (M : FinitePOMDP S V)
    (t : ℕ) (h : Fin t → V) (s : S) : ℝ :=
  if 0 < prefixMass M t h then forwardMass M t h s / prefixMass M t h else M.init s

/-- History-conditioned predictive observation policy `P_t(v | h)` induced by forward filtering. -/
noncomputable def pomdpToARPolicy {S V : Type*} [Fintype S] [Fintype V]
    (M : FinitePOMDP S V) : ARPolicy V :=
  fun t h v =>
    if 0 < prefixMass M t h then stepObsMass M t h v / prefixMass M t h
    else (1 : ℝ) / (Fintype.card V : ℝ)

theorem forwardMass_nonneg {S V : Type*} [Fintype S] [Fintype V]
    {M : FinitePOMDP S V} (hM : IsValidPOMDP M) :
    ∀ (t : ℕ) (h : Fin t → V) (s : S), 0 ≤ forwardMass M t h s := by
  intro t
  induction t with
  | zero => exact fun _ s => hM.1.1 s
  | succ t ih =>
    intro h s'
    exact Finset.sum_nonneg fun s _ =>
      mul_nonneg (mul_nonneg (ih _ s) ((hM.2.2 s).1 _)) ((hM.2.1 s).1 s')

theorem prefixMass_nonneg {S V : Type*} [Fintype S] [Fintype V]
    {M : FinitePOMDP S V} (hM : IsValidPOMDP M) (t : ℕ) (h : Fin t → V) :
    0 ≤ prefixMass M t h :=
  Finset.sum_nonneg fun s _ => forwardMass_nonneg hM t h s

theorem stepObsMass_nonneg {S V : Type*} [Fintype S] [Fintype V]
    {M : FinitePOMDP S V} (hM : IsValidPOMDP M) (t : ℕ) (h : Fin t → V) (v : V) :
    0 ≤ stepObsMass M t h v :=
  Finset.sum_nonneg fun s _ => mul_nonneg (forwardMass_nonneg hM t h s) ((hM.2.2 s).1 v)

theorem sum_stepObsMass_eq_prefixMass {S V : Type*} [Fintype S] [Fintype V]
    {M : FinitePOMDP S V} (hM : IsValidPOMDP M) (t : ℕ) (h : Fin t → V) :
    ∑ v : V, stepObsMass M t h v = prefixMass M t h := by
  unfold stepObsMass prefixMass
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun s _ => by rw [← Finset.mul_sum, (hM.2.2 s).2, mul_one]

theorem prefixMass_succ_eq_stepObsMass {S V : Type*} [Fintype S] [Fintype V]
    {M : FinitePOMDP S V} (hM : IsValidPOMDP M) (t : ℕ) (y : Fin (t + 1) → V) :
    prefixMass M (t + 1) y = stepObsMass M t (fun i => y i.castSucc) (y (Fin.last t)) := by
  unfold prefixMass forwardMass stepObsMass
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun s _ => by rw [← Finset.mul_sum, (hM.2.1 s).2, mul_one]

theorem pomdpBelief_isProbDist {S V : Type*} [Fintype S] [Fintype V]
    {M : FinitePOMDP S V} (hM : IsValidPOMDP M) (t : ℕ) (h : Fin t → V) :
    IsProbDist (pomdpBelief M t h) := by
  by_cases hpos : 0 < prefixMass M t h
  · refine ⟨fun s => ?_, ?_⟩
    · simp only [pomdpBelief, hpos, ↓reduceIte]
      exact div_nonneg (forwardMass_nonneg hM t h s) hpos.le
    · simp only [pomdpBelief, hpos, ↓reduceIte, ← Finset.sum_div]
      exact div_self hpos.ne'
  · have heq : pomdpBelief M t h = M.init := funext fun s => by simp [pomdpBelief, hpos]
    rw [heq]; exact hM.1

theorem pomdpToARPolicy_eq_belief_emit {S V : Type*} [Fintype S] [Fintype V]
    (M : FinitePOMDP S V) (t : ℕ) (h : Fin t → V) (v : V)
    (hpos : 0 < prefixMass M t h) :
    pomdpToARPolicy M t h v = ∑ s : S, pomdpBelief M t h s * M.emit s v := by
  simp only [pomdpToARPolicy, pomdpBelief, hpos, ↓reduceIte, stepObsMass, Finset.sum_div]
  exact Finset.sum_congr rfl fun s _ => by ring

theorem pomdpToARPolicy_valid {S V : Type*} [Fintype S] [Fintype V] [Nonempty V]
    {M : FinitePOMDP S V} (hM : IsValidPOMDP M) :
    IsValidARPolicy (pomdpToARPolicy M) := by
  intro t h
  by_cases hpos : 0 < prefixMass M t h
  · refine ⟨fun v => ?_, ?_⟩
    · simp only [pomdpToARPolicy, hpos, ↓reduceIte]
      exact div_nonneg (stepObsMass_nonneg hM t h v) hpos.le
    · simp only [pomdpToARPolicy, hpos, ↓reduceIte, ← Finset.sum_div,
        sum_stepObsMass_eq_prefixMass hM t h]
      exact div_self hpos.ne'
  · have hcard : (0 : ℝ) < (Fintype.card V : ℝ) := Nat.cast_pos.mpr Fintype.card_pos
    refine ⟨fun _ => ?_, ?_⟩
    · simp only [pomdpToARPolicy, hpos, ↓reduceIte]; positivity
    · simp only [pomdpToARPolicy, hpos, ↓reduceIte, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
      field_simp [hcard.ne']

theorem trajProb_pomdpToARPolicy_eq_prefixMass {S V : Type*} [Fintype S] [Fintype V]
    {M : FinitePOMDP S V} (hM : IsValidPOMDP M) :
    ∀ (T : ℕ) (y : Fin T → V), trajProb (pomdpToARPolicy M) T y = prefixMass M T y := by
  intro T
  induction T with
  | zero => intro y; simp only [trajProb, prefixMass, forwardMass, hM.1.2]
  | succ T ih =>
    intro y
    unfold trajProb
    rw [ih (fun i => y i.castSucc), prefixMass_succ_eq_stepObsMass hM T y]
    set h : Fin T → V := fun i => y i.castSucc
    set v : V := y (Fin.last T)
    by_cases hpos : 0 < prefixMass M T h
    · simp only [pomdpToARPolicy, hpos, ↓reduceIte]; field_simp [hpos.ne']
    · have hzero : prefixMass M T h = 0 :=
        le_antisymm (not_lt.mp hpos) (prefixMass_nonneg hM T h)
      have hstep_zero : stepObsMass M T h v = 0 :=
        Finset.sum_eq_zero fun s _ => by
          have hs0 : forwardMass M T h s = 0 := le_antisymm
            (hzero ▸ Finset.single_le_sum (fun s' _ => forwardMass_nonneg hM T h s') (mem_univ s))
            (forwardMass_nonneg hM T h s)
          rw [hs0, zero_mul]
      rw [hzero, zero_mul, hstep_zero]

/-- Secret-indexed POMDP observation trace channel `x ↦ P_M(Y_{0..T-1} = y | X = x)`. -/
noncomputable def pomdpTraceChannel {X S V : Type*} [Fintype S] [Fintype V]
    (M : X → FinitePOMDP S V) (T : ℕ) : X → (Fin T → V) → ℝ :=
  arTrajChannel (fun x => pomdpToARPolicy (M x)) T

theorem pomdpTraceChannel_eq_prefixMass {X S V : Type*} [Fintype S] [Fintype V]
    {M : X → FinitePOMDP S V} (hM : ∀ x : X, IsValidPOMDP (M x))
    (T : ℕ) (x : X) (y : Fin T → V) :
    pomdpTraceChannel M T x y = prefixMass (M x) T y :=
  trajProb_pomdpToARPolicy_eq_prefixMass (hM x) T y

end POMDPToARPolicy

/-! ## Section 2: Hardware Leakage Contract Global `T`-Cycle Drift & Multi-Cycle Tightness -/

section HardwareLeakageContractDrift

private lemma sup'_bool (f : Bool → ℝ) :
    (Finset.univ : Finset Bool).sup' Finset.univ_nonempty f = max (f true) (f false) :=
  le_antisymm (Finset.sup'_le _ _ fun b _ => by cases b <;> simp)
    (max_le (Finset.le_sup' f (mem_univ true)) (Finset.le_sup' f (mem_univ false)))

private def singleCyclePolicy (t₀ : ℕ) (p : ℝ) (x : Bool) : ARPolicy Bool :=
  fun t _ v => if t = t₀ then (if v = x then p else 1 - p) else (if v then 1 else 0)

private lemma singleCyclePolicy_valid (t₀ : ℕ) {p : ℝ} (hp0 : 0 ≤ p) (hp1 : p ≤ 1) (x : Bool) :
    IsValidARPolicy (singleCyclePolicy t₀ p x) := fun t _ => by
  by_cases ht : t = t₀
  · refine ⟨fun v => ?_, ?_⟩
    · cases x <;> cases v <;> simp [singleCyclePolicy, ht] <;> linarith
    · cases x <;> simp [singleCyclePolicy, ht]
  · refine ⟨fun v => ?_, ?_⟩
    · cases v <;> simp [singleCyclePolicy, ht]
    · simp [singleCyclePolicy, ht]

private lemma trajProb_singleCyclePolicy (t₀ : ℕ) (p : ℝ) (x : Bool) :
    ∀ (k : ℕ) (y : Fin k → Bool),
      trajProb (singleCyclePolicy t₀ p x) k y =
        if (∀ i : Fin k, i.val ≠ t₀ → y i = true) then
          (if hk : t₀ < k then (if y ⟨t₀, hk⟩ = x then p else 1 - p) else 1)
        else 0 := by
  intro k
  induction k with
  | zero => intro y; simp [trajProb]
  | succ k ih =>
    intro y
    unfold trajProb
    rw [ih (fun i => y i.castSucc)]
    by_cases hall : ∀ i : Fin (k + 1), i.val ≠ t₀ → y i = true
    · have hprev : ∀ i : Fin k, i.val ≠ t₀ → y i.castSucc = true := fun i hi => hall i.castSucc hi
      rw [if_pos hall, if_pos hprev]
      by_cases hk_eq : k = t₀
      · have hnotlt : ¬ t₀ < k := by omega
        have hlt : t₀ < k + 1 := by omega
        have hidx : (⟨t₀, hlt⟩ : Fin (k + 1)) = Fin.last k := Fin.ext (by simp [hk_eq])
        rw [dif_neg hnotlt, dif_pos hlt]
        simp [singleCyclePolicy, hk_eq, hidx]
      · have hlast : y (Fin.last k) = true := hall (Fin.last k) (by simpa using hk_eq)
        by_cases hk_lt : t₀ < k
        · have hk_lt1 : t₀ < k + 1 := by omega
          rw [dif_pos hk_lt, dif_pos hk_lt1]
          simp only [singleCyclePolicy, hk_eq, ↓reduceIte, hlast, mul_one]
          rfl
        · have hnotlt1 : ¬ t₀ < k + 1 := by omega
          rw [dif_neg hk_lt, dif_neg hnotlt1]
          simp [singleCyclePolicy, hk_eq, hlast]
    · rw [if_neg hall]
      by_cases hprev : ∀ i : Fin k, i.val ≠ t₀ → y i.castSucc = true
      · have hne : k ≠ t₀ ∧ y (Fin.last k) = false := by
          by_contra h
          apply hall; intro i
          refine Fin.lastCases (fun hi => ?_) hprev i
          by_contra hf
          exact h ⟨by simpa using hi, by cases hv : y (Fin.last k) <;> simp_all⟩
        simp [singleCyclePolicy, hne.1, hne.2]
      · simp [hprev]

private lemma postGVuln_singleCyclePolicy {T : ℕ} (t₀ : Fin T) {p Mg : ℝ}
    (hp : 1 / 2 ≤ p) (hMg : 0 ≤ Mg) :
    postGVuln (fun _ : Bool => (1 : ℝ) / 2)
      (arTrajChannel (singleCyclePolicy t₀.val p) T)
      (fun w x : Bool => if w = x then Mg else -Mg) = (2 * p - 1) * Mg := by
  let yT : Fin T → Bool := fun _ => true
  let yF : Fin T → Bool := fun i => decide (i.val ≠ t₀.val)
  have hne_y : yT ≠ yF := fun h => by have h0 := congrFun h t₀; simp [yT, yF] at h0
  have hF_other : ∀ i : Fin T, i.val ≠ t₀.val → yF i = true := fun i hi => by simp [yF, hi]
  have hother : ∀ y : Fin T → Bool, y ≠ yT → y ≠ yF →
      ¬ (∀ i : Fin T, i.val ≠ t₀.val → y i = true) := fun y hyT hyF hall => by
    cases hat : y t₀
    · exact hyF (funext fun i => by
        by_cases hi : i.val = t₀.val
        · have hEq : i = t₀ := Fin.ext hi; subst hEq; simp [yF, hat]
        · simp [yF, hi, hall i hi])
    · exact hyT (funext fun i => by
        by_cases hi : i.val = t₀.val
        · have hEq : i = t₀ := Fin.ext hi; subst hEq; exact hat
        · exact hall i hi)
  unfold postGVuln arTrajChannel
  rw [← Finset.sum_subset (Finset.subset_univ ({yT, yF} : Finset (Fin T → Bool))) (fun y _ hy => by
    simp only [mem_insert, mem_singleton, not_or] at hy
    simp [trajProb_singleCyclePolicy, hother y hy.1 hy.2])]
  rw [Finset.sum_pair hne_y]
  have htermT : (Finset.univ : Finset Bool).sup' Finset.univ_nonempty
      (fun w => ∑ x : Bool, (1 / 2 : ℝ) * trajProb (singleCyclePolicy t₀.val p x) T yT *
        (if w = x then Mg else -Mg)) = (2 * p - 1) * Mg / 2 := by
    simp only [sup'_bool, Fintype.sum_bool, trajProb_singleCyclePolicy, yT, t₀.isLt,
      ↓reduceIte, ↓reduceDIte, implies_true, Bool.true_eq_false, Bool.false_eq_true]
    rw [max_eq_left (by nlinarith)]; ring
  have htermF : (Finset.univ : Finset Bool).sup' Finset.univ_nonempty
      (fun w => ∑ x : Bool, (1 / 2 : ℝ) * trajProb (singleCyclePolicy t₀.val p x) T yF *
        (if w = x then Mg else -Mg)) = (2 * p - 1) * Mg / 2 := by
    have hF_at : yF t₀ = false := by simp [yF]
    simp only [sup'_bool, Fintype.sum_bool, trajProb_singleCyclePolicy, t₀.isLt, ↓reduceDIte,
      Fin.eta, hF_at, if_pos hF_other, Bool.true_eq_false, Bool.false_eq_true, ↓reduceIte]
    rw [max_eq_right (by nlinarith)]; ring
  rw [htermT, htermF]; ring

/-- **Hardware Leakage Contract Global `T`-Cycle Drift Theorem:**
Time-varying per-cycle conditional TV bounds `ε : Fin T → ℝ` imply `2 * Mg * ∑ t, ε t` global
`g`-vulnerability drift for both raw `T`-cycle traces and any coarse contract projection `π`. -/
theorem hardware_leakage_contract_t_cycle_drift {X V Q_pat W : Type*}
    [Fintype X] [Fintype V] [Fintype Q_pat] [Fintype W] [Nonempty W] [DecidableEq Q_pat]
    {μ : X → ℝ} (hμ : IsProbDist μ)
    {P_hw P_rtl : X → ARPolicy V}
    (hHw : ∀ x : X, IsValidARPolicy (P_hw x))
    (hRtl : ∀ x : X, IsValidARPolicy (P_rtl x))
    {T : ℕ} (π : (Fin T → V) → Q_pat)
    (g : W → X → ℝ) {Mg : ℝ} (hMg0 : 0 ≤ Mg) (hMg : ∀ w x, |g w x| ≤ Mg)
    (ε : Fin T → ℝ)
    (hε : ∀ (x : X) (t : Fin T) (h : Fin t.val → V),
      tvDist (P_hw x t.val h) (P_rtl x t.val h) ≤ ε t) :
    |postGVuln μ (arTrajChannel P_hw T) g - postGVuln μ (arTrajChannel P_rtl T) g| ≤
      2 * Mg * ∑ t : Fin T, ε t ∧
    |postGVuln μ (arPatternChannel P_hw T π) g - postGVuln μ (arPatternChannel P_rtl T π) g| ≤
      2 * Mg * ∑ t : Fin T, ε t := by
  have hsum_x : ∀ x : X,
      (∑ t : Fin T, ∑ h : Fin t.val → V,
        trajProb (P_hw x) t.val h * tvDist (P_hw x t.val h) (P_rtl x t.val h)) ≤
      ∑ t : Fin T, ε t := fun x =>
    Finset.sum_le_sum fun t _ => by
      have hdist := trajProb_isProbDist (hHw x) t.val
      calc ∑ h : Fin t.val → V, trajProb (P_hw x) t.val h * tvDist (P_hw x t.val h) (P_rtl x t.val h)
          ≤ ∑ h : Fin t.val → V, trajProb (P_hw x) t.val h * ε t :=
            Finset.sum_le_sum fun h _ => mul_le_mul_of_nonneg_left (hε x t h) (hdist.1 h)
        _ = ε t := by rw [← Finset.sum_mul, hdist.2, one_mul]
  have houter :
      (∑ x : X, μ x * ∑ t : Fin T, ∑ h : Fin t.val → V,
        trajProb (P_hw x) t.val h * tvDist (P_hw x t.val h) (P_rtl x t.val h)) ≤
      ∑ t : Fin T, ε t :=
    calc _ ≤ ∑ x : X, μ x * ∑ t : Fin T, ε t :=
          Finset.sum_le_sum fun x _ => mul_le_mul_of_nonneg_left (hsum_x x) (hμ.1 x)
      _ = ∑ t : Fin T, ε t := by rw [← Finset.sum_mul, hμ.2, one_mul]
  have hmul := mul_le_mul_of_nonneg_left houter (by linarith : (0 : ℝ) ≤ 2 * Mg)
  exact ⟨le_trans (autoregressive_qif_telescoping_drift_bound hμ.1 hHw hRtl g hMg0 hMg T) hmul,
    le_trans (autoregressive_pattern_qif_telescoping_drift_bound hμ.1 hHw hRtl π g hMg0 hMg) hmul⟩

/-- Direct specialization of `hardware_leakage_contract_t_cycle_drift` to secret-indexed POMDPs. -/
theorem pomdp_hardware_contract_t_cycle_drift {X S V Q_pat W : Type*}
    [Fintype X] [Fintype S] [Fintype V] [Nonempty V]
    [Fintype Q_pat] [Fintype W] [Nonempty W] [DecidableEq Q_pat]
    {μ : X → ℝ} (hμ : IsProbDist μ)
    {M_hw M_rtl : X → FinitePOMDP S V}
    (hHw : ∀ x : X, IsValidPOMDP (M_hw x))
    (hRtl : ∀ x : X, IsValidPOMDP (M_rtl x))
    {T : ℕ} (π : (Fin T → V) → Q_pat)
    (g : W → X → ℝ) {Mg : ℝ} (hMg0 : 0 ≤ Mg) (hMg : ∀ w x, |g w x| ≤ Mg)
    (ε : Fin T → ℝ)
    (hε : ∀ (x : X) (t : Fin T) (h : Fin t.val → V),
      tvDist (pomdpToARPolicy (M_hw x) t.val h) (pomdpToARPolicy (M_rtl x) t.val h) ≤ ε t) :
    |postGVuln μ (pomdpTraceChannel M_hw T) g - postGVuln μ (pomdpTraceChannel M_rtl T) g| ≤
      2 * Mg * ∑ t : Fin T, ε t ∧
    |postGVuln μ (arPatternChannel (fun x => pomdpToARPolicy (M_hw x)) T π) g -
      postGVuln μ (arPatternChannel (fun x => pomdpToARPolicy (M_rtl x)) T π) g| ≤
      2 * Mg * ∑ t : Fin T, ε t :=
  hardware_leakage_contract_t_cycle_drift hμ
    (fun x => pomdpToARPolicy_valid (hHw x)) (fun x => pomdpToARPolicy_valid (hRtl x))
    π g hMg0 hMg ε hε

/-- **Exact Multi-Cycle Tightness Witness for Hardware Leakage Contract Drift:**
Constructs valid `T`-cycle policies achieving exact equality `2 * Mg * ∑ t, ε t = 2 * Mg * δ`
for every `T ≥ 1`, leak cycle `t₀ : Fin T`, `Mg ≥ 0`, and `δ ∈ [0, 1 / 2]`. -/
theorem hardware_leakage_contract_t_cycle_drift_tight {T : ℕ} (t₀ : Fin T) {Mg δ : ℝ}
    (hMg : 0 ≤ Mg) (hδ0 : 0 ≤ δ) (hδ1 : δ ≤ 1 / 2) :
    ∃ (μ : Bool → ℝ) (P_hw P_rtl : Bool → ARPolicy Bool) (g : Bool → Bool → ℝ) (ε : Fin T → ℝ),
      IsProbDist μ ∧
      (∀ x, IsValidARPolicy (P_hw x)) ∧
      (∀ x, IsValidARPolicy (P_rtl x)) ∧
      (∀ w x, |g w x| ≤ Mg) ∧
      (∀ x (t : Fin T) (h : Fin t.val → Bool),
        tvDist (P_hw x t.val h) (P_rtl x t.val h) = ε t) ∧
      (∑ t : Fin T, ε t) = δ ∧
      |postGVuln μ (arTrajChannel P_hw T) g - postGVuln μ (arTrajChannel P_rtl T) g| =
        2 * Mg * ∑ t : Fin T, ε t := by
  let μ : Bool → ℝ := fun _ => (1 : ℝ) / 2
  let P_hw := singleCyclePolicy t₀.val 1
  let P_rtl := singleCyclePolicy t₀.val (1 - δ)
  let g : Bool → Bool → ℝ := fun w x => if w = x then Mg else -Mg
  let ε : Fin T → ℝ := fun t => if t = t₀ then δ else 0
  have hsum_ε : ∑ t : Fin T, ε t = δ := by simp [ε]
  have htv : ∀ x (t : Fin T) (h : Fin t.val → Bool),
      tvDist (P_hw x t.val h) (P_rtl x t.val h) = ε t := fun x t _ => by
    by_cases ht : t = t₀
    · subst ht; unfold tvDist
      cases x <;> simp only [P_hw, P_rtl, singleCyclePolicy, ε, Fintype.sum_bool, ↓reduceIte,
        Bool.true_eq_false, Bool.false_eq_true, sub_self, sub_sub_cancel, zero_sub, abs_neg,
        abs_of_nonneg hδ0] <;> ring
    · have hne : t.val ≠ t₀.val := fun hv => ht (Fin.ext hv)
      unfold tvDist; simp [P_hw, P_rtl, singleCyclePolicy, ε, hne, ht]
  refine ⟨μ, P_hw, P_rtl, g, ε, ⟨fun _ => by norm_num [μ], by simp [μ]⟩,
    singleCyclePolicy_valid t₀.val (by norm_num) (by norm_num),
    singleCyclePolicy_valid t₀.val (by linarith) (by linarith),
    fun w x => by cases w <;> cases x <;> simp [g, abs_of_nonneg hMg],
    htv, hsum_ε, ?_⟩
  rw [postGVuln_singleCyclePolicy t₀ (by norm_num) hMg,
    postGVuln_singleCyclePolicy t₀ (by linarith) hMg, hsum_ε,
    show (2 * (1 : ℝ) - 1) * Mg - (2 * (1 - δ) - 1) * Mg = 2 * Mg * δ by ring,
    abs_of_nonneg (by positivity)]

end HardwareLeakageContractDrift

/-! ## Section 3: Stochastic DES / POMDP Quantitative Opacity & Optimal Lumpable Obfuscation -/

section POMDPOpacityLumpableObfuscation

/-- Coordinatewise lifting of a per-step observation mask `π : V → Q` to `T`-step traces. -/
def liftTraceMask {T : ℕ} {V Q : Type*} (π : V → Q) (y : Fin T → V) : Fin T → Q :=
  fun t => π (y t)

/-- Refinement ordering on deterministic trace masks: `π_coarse = f ∘ π_fine` for some `f`. -/
def MaskRefines {Y Q_fine Q_coarse : Type*}
    (π_fine : Y → Q_fine) (π_coarse : Y → Q_coarse) : Prop :=
  ∃ f : Q_fine → Q_coarse, ∀ y : Y, π_coarse y = f (π_fine y)

theorem maskRefines_refl {Y Q : Type*} (π : Y → Q) : MaskRefines π π := ⟨id, fun _ => rfl⟩

theorem id_maskRefines {Y Q : Type*} (π : Y → Q) : MaskRefines id π := ⟨π, fun _ => rfl⟩

theorem arPatternChannel_factor_of_refines {X V Q_fine Q_coarse : Type*}
    [Fintype V] [Fintype Q_fine] [DecidableEq Q_fine] [DecidableEq Q_coarse]
    (P : X → ARPolicy V) (T : ℕ)
    (π_fine : (Fin T → V) → Q_fine) (π_coarse : (Fin T → V) → Q_coarse)
    (f : Q_fine → Q_coarse) (hf : ∀ y, π_coarse y = f (π_fine y)) :
    arPatternChannel P T π_coarse =
      channelComp (arPatternChannel P T π_fine) (detGarbling f) := by
  funext x q_c
  unfold arPatternChannel channelComp detGarbling
  trans ∑ y : Fin T → V, arTrajChannel P T x y *
      ∑ q_f : Q_fine, (if π_fine y = q_f then (1 : ℝ) else 0) * (if f q_f = q_c then (1 : ℝ) else 0)
  · refine Finset.sum_congr rfl fun y _ => congrArg (arTrajChannel P T x y * ·) ?_
    have hsum : (∑ q_f : Q_fine,
        (if π_fine y = q_f then (1 : ℝ) else 0) * (if f q_f = q_c then (1 : ℝ) else 0)) =
        ∑ q_f : Q_fine, if q_f = π_fine y then (if f q_f = q_c then (1 : ℝ) else 0) else 0 :=
      Finset.sum_congr rfl fun q_f _ => by
        by_cases hq : q_f = π_fine y
        · subst hq; simp
        · simp [hq, Ne.symm hq]
    rw [hsum, Finset.sum_ite_eq']; simp [hf y]
  · simp_rw [Finset.mul_sum]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun q_f _ => ?_
    rw [Finset.sum_mul]
    exact Finset.sum_congr rfl fun y _ => by ring

theorem postGVuln_le_of_maskRefines {X V Q_fine Q_coarse W : Type*}
    [Fintype X] [Fintype V] [Fintype Q_fine] [Fintype Q_coarse] [Fintype W]
    [Nonempty W] [DecidableEq Q_fine] [DecidableEq Q_coarse]
    (μ : X → ℝ) (P : X → ARPolicy V) (T : ℕ)
    {π_fine : (Fin T → V) → Q_fine} {π_coarse : (Fin T → V) → Q_coarse}
    (href : MaskRefines π_fine π_coarse) (g : W → X → ℝ) :
    postGVuln μ (arPatternChannel P T π_coarse) g ≤
      postGVuln μ (arPatternChannel P T π_fine) g := by
  rcases href with ⟨f, hf⟩
  rw [arPatternChannel_factor_of_refines P T π_fine π_coarse f hf]
  exact postGVuln_detQuotient_le μ (arPatternChannel P T π_fine) f g

theorem pomdp_lumpable_obfuscation_optimal_opacity {X S V Q W : Type*}
    [Fintype X] [Fintype S] [Fintype V] [Fintype Q] [Fintype W]
    [Nonempty W] [DecidableEq Q]
    (M : X → FinitePOMDP S V) (T : ℕ) (π_obs : V → Q)
    (K_cont : (Fin T → V) → V → ℝ)
    (hlump : IsProbLumpable (liftTraceMask (T := T) π_obs) K_cont) :
    (∃ Kbar : (Fin T → Q) → V → ℝ,
      (∀ (y : Fin T → V) (v : V), K_cont y v = Kbar (liftTraceMask π_obs y) v) ∧
      (∀ y : Fin T → V, tvDist (K_cont y) (Kbar (liftTraceMask π_obs y)) = 0)) ∧
    (∀ (μ : X → ℝ) (g : W → X → ℝ),
      postGVuln μ (arPatternChannel (fun x => pomdpToARPolicy (M x)) T (liftTraceMask π_obs)) g ≤
        postGVuln μ (pomdpTraceChannel M T) g) ∧
    (∀ {Q_fine : Type} [Fintype Q_fine] [DecidableEq Q_fine]
      (π_fine : (Fin T → V) → Q_fine),
      MaskRefines π_fine (liftTraceMask π_obs) →
      ∀ (μ : X → ℝ) (g : W → X → ℝ),
        postGVuln μ (arPatternChannel (fun x => pomdpToARPolicy (M x)) T (liftTraceMask π_obs)) g ≤
          postGVuln μ (arPatternChannel (fun x => pomdpToARPolicy (M x)) T π_fine) g) := by
  have hl := lumpable_quotient_optimal_qif_and_zero_loss (W := W)
    (fun x => pomdpToARPolicy (M x)) T (liftTraceMask π_obs) K_cont hlump
  rcases hl.1 with ⟨Kbar, hfac⟩
  exact ⟨⟨Kbar, hfac, fun y => by rw [funext (hfac y), tvDist_self]⟩, hl.2,
    fun _ href μ g => postGVuln_le_of_maskRefines μ (fun x => pomdpToARPolicy (M x)) T href g⟩

theorem pomdp_belief_lumpable_implies_zero_loss {S V Q : Type*}
    [Fintype S] [Fintype V]
    (M : FinitePOMDP S V) (T : ℕ) (π_obs : V → Q)
    (hreach : ∀ y₁ y₂ : Fin T → V,
      liftTraceMask π_obs y₁ = liftTraceMask π_obs y₂ →
      (0 < prefixMass M T y₁ ↔ 0 < prefixMass M T y₂))
    (hbel : ∀ y₁ y₂ : Fin T → V,
      liftTraceMask π_obs y₁ = liftTraceMask π_obs y₂ →
      0 < prefixMass M T y₁ →
      pomdpBelief M T y₁ = pomdpBelief M T y₂) :
    IsProbLumpable (liftTraceMask (T := T) π_obs) (pomdpToARPolicy M T) := by
  intro y₁ y₂ hfib v
  by_cases hpos₁ : 0 < prefixMass M T y₁
  · have hpos₂ := (hreach y₁ y₂ hfib).mp hpos₁
    rw [pomdpToARPolicy_eq_belief_emit M T y₁ v hpos₁,
      pomdpToARPolicy_eq_belief_emit M T y₂ v hpos₂, hbel y₁ y₂ hfib hpos₁]
  · have hpos₂ : ¬ 0 < prefixMass M T y₂ := mt (hreach y₁ y₂ hfib).mpr hpos₁
    simp only [pomdpToARPolicy, hpos₁, hpos₂, ↓reduceIte]

theorem pomdp_non_lumpable_mask_tv_loss_floor {V Q : Type*} [Fintype V]
    {T : ℕ} (π_obs : V → Q) (K_cont : (Fin T → V) → V → ℝ)
    (Kbar : (Fin T → Q) → V → ℝ)
    {y₁ y₂ : Fin T → V} (hfib : liftTraceMask π_obs y₁ = liftTraceMask π_obs y₂)
    (hdist_pos : 0 < tvDist (K_cont y₁) (K_cont y₂)) :
    0 < (1 / 2 : ℝ) * tvDist (K_cont y₁) (K_cont y₂) ∧
    (1 / 2 : ℝ) * tvDist (K_cont y₁) (K_cont y₂) ≤
      max (tvDist (K_cont y₁) (Kbar (liftTraceMask π_obs y₁)))
          (tvDist (K_cont y₂) (Kbar (liftTraceMask π_obs y₂))) :=
  ⟨by linarith, non_lumpable_forces_positive_tv_loss (liftTraceMask π_obs) K_cont Kbar hfib⟩

end POMDPOpacityLumpableObfuscation

/-! ## Section 4: Concrete Non-Vacuous 2-Secret, 2-State, 2-Cycle Hardware / POMDP Witness -/

section ConcreteTwoCycleWitness

private noncomputable def togglePOMDP (p : ℝ) (x : Bool) : FinitePOMDP Bool (Bool × Bool) where
  init s := if s = x then 1 else 0
  trans s s' := if s' = !s then 1 else 0
  emit s v := (1 / 2 : ℝ) * (if v.2 = s then p else 1 - p)

private lemma togglePOMDP_valid {p : ℝ} (hp0 : 0 ≤ p) (hp1 : p ≤ 1) (x : Bool) :
    IsValidPOMDP (togglePOMDP p x) := by
  refine ⟨⟨?_, ?_⟩, fun s => ⟨?_, ?_⟩, fun s => ⟨?_, ?_⟩⟩
  · intro s; cases x <;> cases s <;> norm_num [togglePOMDP]
  · cases x <;> simp [togglePOMDP]
  · intro s'; cases s <;> cases s' <;> norm_num [togglePOMDP]
  · cases s <;> simp [togglePOMDP]
  · rintro ⟨_, b₂⟩; cases s <;> cases b₂ <;> simp [togglePOMDP] <;> linarith
  · cases s <;> simp [togglePOMDP, Fintype.sum_prod_type]

private lemma togglePOMDP_forward_1 (p : ℝ) (x s' : Bool) (h : Fin 1 → Bool × Bool) :
    forwardMass (togglePOMDP p x) 1 h s' =
      (1 / 2 : ℝ) * (if (h 0).2 = x then p else 1 - p) * (if s' = !x then 1 else 0) := by
  have hl : h (Fin.last 0) = h 0 := rfl
  simp only [forwardMass, Fintype.sum_bool, togglePOMDP, hl]
  cases (h 0).2 <;> cases x <;> cases s' <;> simp

private lemma togglePOMDP_prefix_0 (p : ℝ) (x : Bool) (h : Fin 0 → Bool × Bool) :
    prefixMass (togglePOMDP p x) 0 h = 1 := by
  unfold prefixMass forwardMass; simp only [Fintype.sum_bool, togglePOMDP]; cases x <;> norm_num

private lemma togglePOMDP_prefix_1 (p : ℝ) (x : Bool) (h : Fin 1 → Bool × Bool) :
    prefixMass (togglePOMDP p x) 1 h = (1 / 2 : ℝ) * (if (h 0).2 = x then p else 1 - p) := by
  unfold prefixMass; simp only [togglePOMDP_forward_1, Fintype.sum_bool]
  cases (h 0).2 <;> cases x <;> simp

private lemma togglePOMDP_prefix_2 {p : ℝ} (hp0 : 0 ≤ p) (hp1 : p ≤ 1) (x : Bool)
    (y : Fin 2 → Bool × Bool) :
    prefixMass (togglePOMDP p x) 2 y =
      (1 / 4 : ℝ) * (if (y 0).2 = x then p else 1 - p) * (if (y 1).2 = !x then p else 1 - p) := by
  rw [prefixMass_succ_eq_stepObsMass (togglePOMDP_valid hp0 hp1 x) 1 y]
  unfold stepObsMass
  simp only [Fintype.sum_bool, togglePOMDP_forward_1]
  simp only [togglePOMDP]
  have h0 : y (Fin.castSucc 0) = y 0 := rfl
  have h1 : y (Fin.last 1) = y 1 := rfl
  rw [h0, h1]
  cases (y 0).2 <;> cases (y 1).2 <;> cases x <;> simp <;> ring

/-- Noise-free leaky hardware 2-state toggling POMDP (`p = 1`). -/
noncomputable def hwWitnessPOMDP (x : Bool) : FinitePOMDP Bool (Bool × Bool) :=
  togglePOMDP 1 x

/-- Noisy RTL leakage-contract 2-state toggling POMDP (`p = 3 / 4`). -/
noncomputable def rtlWitnessPOMDP (x : Bool) : FinitePOMDP Bool (Bool × Bool) :=
  togglePOMDP (3 / 4) x

/-- Public-output downstream continuation kernel depending only on the last public bit `(y 1).1`. -/
noncomputable def pubWitnessContinuation (y : Fin 2 → Bool × Bool) (v : Bool × Bool) : ℝ :=
  if v.1 = (y 1).1 then (1 / 2 : ℝ) else 0

theorem hwWitnessPOMDP_valid (x : Bool) : IsValidPOMDP (hwWitnessPOMDP x) :=
  togglePOMDP_valid (by norm_num) (by norm_num) x

theorem rtlWitnessPOMDP_valid (x : Bool) : IsValidPOMDP (rtlWitnessPOMDP x) :=
  togglePOMDP_valid (by norm_num) (by norm_num) x

private lemma hwWitness_step_tv_eq (x : Bool) (t : Fin 2) (h : Fin t.val → Bool × Bool) :
    tvDist (pomdpToARPolicy (hwWitnessPOMDP x) t.val h)
      (pomdpToARPolicy (rtlWitnessPOMDP x) t.val h) = (1 / 4 : ℝ) := by
  fin_cases t
  · unfold tvDist pomdpToARPolicy stepObsMass hwWitnessPOMDP rtlWitnessPOMDP
    simp only [togglePOMDP_prefix_0]
    simp only [Fintype.sum_prod_type, Fintype.sum_bool, forwardMass, togglePOMDP]
    cases x <;> norm_num
  · unfold tvDist pomdpToARPolicy stepObsMass hwWitnessPOMDP rtlWitnessPOMDP
    simp only [togglePOMDP_prefix_1, togglePOMDP_forward_1]
    simp only [Fintype.sum_prod_type, Fintype.sum_bool, Fintype.card_prod, Fintype.card_bool, togglePOMDP]
    cases (h 0).2 <;> cases x <;> norm_num

private def equivFin2 (α : Type*) : (Fin 2 → α) ≃ α × α where
  toFun y := (y 0, y 1)
  invFun p i := if i = 0 then p.1 else p.2
  left_inv y := by funext i; fin_cases i <;> rfl
  right_inv := fun ⟨_, _⟩ => rfl

private lemma togglePOMDP_bayesVuln_eq {p : ℝ} (hp0 : 0 ≤ p) (hp1 : p ≤ 1) :
    postGVuln (fun _ : Bool => (1 : ℝ) / 2) (pomdpTraceChannel (togglePOMDP p) 2) bayesGain =
      max (p * p) ((1 - p) * (1 - p)) + p * (1 - p) := by
  unfold postGVuln
  rw [← (equivFin2 (Bool × Bool)).symm.sum_comp]
  have hterm : ∀ v : (Bool × Bool) × (Bool × Bool),
      (Finset.univ : Finset Bool).sup' Finset.univ_nonempty
        (fun w => ∑ x : Bool, (1 / 2 : ℝ) *
          pomdpTraceChannel (togglePOMDP p) 2 x ((equivFin2 (Bool × Bool)).symm v) *
          bayesGain w x) =
      (1 / 8 : ℝ) * max
        ((if v.1.2 = true then p else 1 - p) * (if v.2.2 = false then p else 1 - p))
        ((if v.1.2 = false then p else 1 - p) * (if v.2.2 = true then p else 1 - p)) := by
    intro v
    have h0 : (equivFin2 (Bool × Bool)).symm v 0 = v.1 := rfl
    have h1 : (equivFin2 (Bool × Bool)).symm v 1 = v.2 := rfl
    simp only [pomdpTraceChannel_eq_prefixMass (togglePOMDP_valid hp0 hp1),
      togglePOMDP_prefix_2 hp0 hp1, h0, h1, sup'_bool, Fintype.sum_bool, bayesGain,
      Bool.not_true, Bool.not_false, Bool.true_eq_false, Bool.false_eq_true, ↓reduceIte,
      mul_one, mul_zero, add_zero, zero_add]
    simp_rw [show ∀ a b : ℝ, (1 / 2 : ℝ) * ((1 / 4 : ℝ) * a * b) = (1 / 8 : ℝ) * (a * b) from
      fun _ _ => by ring]
    rw [← mul_max_of_nonneg _ _ (by norm_num : (0 : ℝ) ≤ 1 / 8)]
  simp_rw [hterm]
  simp only [Fintype.sum_prod_type, Fintype.sum_bool,
    Bool.true_eq_false, Bool.false_eq_true, ↓reduceIte]
  rw [max_comm ((1 - p) * (1 - p)) (p * p), show (1 - p) * p = p * (1 - p) by ring, max_self]
  ring

/-- **Concrete Non-Vacuous 2-Secret, 2-State, 2-Cycle Hardware / POMDP Contract Witness:**
Certifies per-cycle TV `1/4`, raw Bayes vulnerabilities `1` vs `3/4`, lumpable public-only
obfuscation dropping vulnerability to `1/2` with `0` predictive TV loss, and over-coarse
constant-mask TV loss floor `≥ 1/2`. -/
theorem twoCycle_hardware_pomdp_contract_witness :
    let μ : Bool → ℝ := fun _ => (1 : ℝ) / 2
    let π_obs : Bool × Bool → Bool := Prod.fst
    let π_bad : Bool × Bool → Unit := fun _ => ()
    IsProbDist μ ∧
    (∀ x, IsValidPOMDP (hwWitnessPOMDP x) ∧ IsValidPOMDP (rtlWitnessPOMDP x)) ∧
    (∀ x (t : Fin 2) (h : Fin t.val → Bool × Bool),
      tvDist (pomdpToARPolicy (hwWitnessPOMDP x) t.val h)
        (pomdpToARPolicy (rtlWitnessPOMDP x) t.val h) = (1 / 4 : ℝ)) ∧
    postGVuln μ (pomdpTraceChannel hwWitnessPOMDP 2) bayesGain = 1 ∧
    postGVuln μ (pomdpTraceChannel rtlWitnessPOMDP 2) bayesGain = (3 / 4 : ℝ) ∧
    postGVuln μ
      (arPatternChannel (fun x => pomdpToARPolicy (hwWitnessPOMDP x)) 2
        (liftTraceMask π_obs)) bayesGain = (1 / 2 : ℝ) ∧
    (∃ Kbar : (Fin 2 → Bool) → (Bool × Bool) → ℝ,
      ∀ y : Fin 2 → Bool × Bool,
        tvDist (pubWitnessContinuation y) (Kbar (liftTraceMask π_obs y)) = 0) ∧
    (∀ Kbar : (Fin 2 → Unit) → (Bool × Bool) → ℝ,
      ∃ y₁ y₂ : Fin 2 → Bool × Bool,
        liftTraceMask π_bad y₁ = liftTraceMask π_bad y₂ ∧
        (1 / 2 : ℝ) ≤
          max (tvDist (pubWitnessContinuation y₁) (Kbar (liftTraceMask π_bad y₁)))
              (tvDist (pubWitnessContinuation y₂) (Kbar (liftTraceMask π_bad y₂)))) := by
  intro μ π_obs π_bad
  have hV_hw : postGVuln μ (pomdpTraceChannel hwWitnessPOMDP 2) bayesGain = 1 := by
    change postGVuln _ (pomdpTraceChannel (togglePOMDP 1) 2) _ = 1
    rw [togglePOMDP_bayesVuln_eq (by norm_num) (by norm_num)]; norm_num
  have hV_rtl : postGVuln μ (pomdpTraceChannel rtlWitnessPOMDP 2) bayesGain = (3 / 4 : ℝ) := by
    change postGVuln _ (pomdpTraceChannel (togglePOMDP (3 / 4)) 2) _ = 3 / 4
    rw [togglePOMDP_bayesVuln_eq (by norm_num) (by norm_num)]; norm_num
  have hpat_unif : ∀ (x : Bool) (q : Fin 2 → Bool),
      arPatternChannel (fun z => pomdpToARPolicy (hwWitnessPOMDP z)) 2 (liftTraceMask π_obs) x q =
        (1 / 4 : ℝ) := fun x q => by
    unfold arPatternChannel channelComp detGarbling arTrajChannel
    rw [← (equivFin2 (Bool × Bool)).symm.sum_comp]
    have hiff : ∀ v : (Bool × Bool) × (Bool × Bool),
        liftTraceMask π_obs ((equivFin2 (Bool × Bool)).symm v) = q ↔
          v.1.1 = q 0 ∧ v.2.1 = q 1 := fun v =>
      ⟨fun h => ⟨congrFun h 0, congrFun h 1⟩, fun ⟨h0, h1⟩ => funext fun i => by
        fin_cases i; exact h0; exact h1⟩
    simp_rw [trajProb_pomdpToARPolicy_eq_prefixMass (hwWitnessPOMDP_valid x), hiff]
    simp_rw [hwWitnessPOMDP, togglePOMDP_prefix_2 (p := 1) (by norm_num) (by norm_num) x]
    have h0 : ∀ v : (Bool × Bool) × (Bool × Bool), (equivFin2 (Bool × Bool)).symm v 0 = v.1 := fun _ => rfl
    have h1 : ∀ v : (Bool × Bool) × (Bool × Bool), (equivFin2 (Bool × Bool)).symm v 1 = v.2 := fun _ => rfl
    simp only [h0, h1, Fintype.sum_prod_type, Fintype.sum_bool]
    cases x <;> cases (q 0) <;> cases (q 1) <;> norm_num
  have hV_masked :
      postGVuln μ (arPatternChannel (fun x => pomdpToARPolicy (hwWitnessPOMDP x)) 2
        (liftTraceMask π_obs)) bayesGain = (1 / 2 : ℝ) := by
    unfold postGVuln
    rw [← (equivFin2 Bool).symm.sum_comp]
    simp only [hpat_unif, Fintype.sum_prod_type, Fintype.sum_bool, sup'_bool, μ, bayesGain,
      Bool.true_eq_false, Bool.false_eq_true, ↓reduceIte]
    norm_num
  have hlump : IsProbLumpable (liftTraceMask (T := 2) π_obs) pubWitnessContinuation :=
    fun y₁ y₂ hfib v => by
      have h1 : (y₁ 1).1 = (y₂ 1).1 := congrFun hfib 1
      simp [pubWitnessContinuation, h1]
  obtain ⟨Kbar, _, htv0⟩ := (pomdp_lumpable_obfuscation_optimal_opacity (W := Bool)
    hwWitnessPOMDP 2 π_obs pubWitnessContinuation hlump).1
  refine ⟨⟨fun _ => by norm_num [μ], by simp [μ]⟩,
    fun x => ⟨hwWitnessPOMDP_valid x, rtlWitnessPOMDP_valid x⟩,
    hwWitness_step_tv_eq, hV_hw, hV_rtl, hV_masked, ⟨Kbar, htv0⟩, fun Kbar => ?_⟩
  let y₁ : Fin 2 → Bool × Bool := fun _ => (true, true)
  let y₂ : Fin 2 → Bool × Bool := fun _ => (false, true)
  have hfib : liftTraceMask π_bad y₁ = liftTraceMask π_bad y₂ := funext fun _ => rfl
  have htv_eq : tvDist (pubWitnessContinuation y₁) (pubWitnessContinuation y₂) = 1 := by
    unfold tvDist pubWitnessContinuation
    simp only [y₁, y₂, Fintype.sum_prod_type, Fintype.sum_bool,
      Bool.true_eq_false, Bool.false_eq_true, ↓reduceIte]; norm_num
  have hfl := (pomdp_non_lumpable_mask_tv_loss_floor π_bad pubWitnessContinuation Kbar hfib
    (by linarith)).2
  rw [htv_eq, mul_one] at hfl
  exact ⟨y₁, y₂, hfib, hfl⟩

end ConcreteTwoCycleWitness

/-! ## Preliminaries B: Certified Ball Covers, Leray `π₀` Bijection, Morse Birth & Masked Worklist -/

section CertifiedCoverAndNervePreliminaries

/-- Decision cell (preimage) of class `y` under decision function `D : E → Y`. -/
def DecisionCell {E Y : Type*} (D : E → Y) (y : Y) : Set E :=
  {x : E | D x = y}

/-- A labeled family of closed metric balls indexed by `I`. -/
structure BallCover (E : Type*) [NormedAddCommGroup E] (Y I : Type*) where
  center : I → E
  radius : I → ℝ
  label : I → Y

/-- A finite subcollection `S : Finset I` of `C` is a certified cover of domain `K` for
decision function `D` if `K` is covered by the closed balls in `S` and every ball in `S` has
constant decision equal to its declared label. -/
def IsCertifiedCover {E Y I : Type*} [NormedAddCommGroup E]
    (D : E → Y) (K : Set E) (S : Finset I) (C : BallCover E Y I) : Prop :=
  (K ⊆ ⋃ i ∈ S, Metric.closedBall (C.center i) (C.radius i)) ∧
    (∀ i ∈ S, Metric.closedBall (C.center i) (C.radius i) ⊆ DecisionCell D (C.label i))

theorem lipschitz_margin_ball_slack {E : Type*} [NormedAddCommGroup E]
    {M : E → ℝ} {L r : ℝ} {x₀ : E}
    (hL : 0 ≤ L) (hLip : ∀ x y : E, |M x - M y| ≤ L * ‖x - y‖) :
    ∀ x ∈ Metric.closedBall x₀ r, |M x - M x₀| ≤ L * r ∧ M x₀ - L * r ≤ M x := fun x hx => by
  rw [Metric.mem_closedBall, dist_eq_norm] at hx
  have hdev := le_trans (hLip x x₀) (mul_le_mul_of_nonneg_left hx hL)
  exact ⟨hdev, by linarith [(abs_le.mp hdev).1]⟩

theorem lipschitz_margin_ball_slack_and_pos {E : Type*} [NormedAddCommGroup E]
    {M : E → ℝ} {L r : ℝ} {x₀ : E}
    (hL : 0 ≤ L) (hLip : ∀ x y : E, |M x - M y| ≤ L * ‖x - y‖)
    (hcert : L * r < M x₀) :
    ∀ x ∈ Metric.closedBall x₀ r, M x₀ - L * r ≤ M x ∧ 0 < M x := fun x hx =>
  let hsl := (lipschitz_margin_ball_slack hL hLip x hx).2
  ⟨hsl, by linarith⟩

theorem zero_missed_island_of_finite_cover {E Y I : Type*} [NormedAddCommGroup E]
    {D : E → Y} {K : Set E} {S : Finset I}
    {C : BallCover E Y I} (hcert : IsCertifiedCover D K S C) :
    ∀ x ∈ K, ∃ i ∈ S, x ∈ Metric.closedBall (C.center i) (C.radius i) ∧ D x = C.label i := fun x hx => by
  have hmem := hcert.1 hx; simp only [Set.mem_iUnion, exists_prop] at hmem
  rcases hmem with ⟨i, hi, hball⟩; exact ⟨i, hi, hball, hcert.2 i hi hball⟩

/-- Cover overlap graph adjacency: two balls `i, j ∈ S` carry the same label and intersect. -/
def OverlapAdj {E Y I : Type*} [NormedAddCommGroup E]
    (C : BallCover E Y I) (S : Finset I) (i j : I) : Prop :=
  i ∈ S ∧ j ∈ S ∧ C.label i = C.label j ∧
    (Metric.closedBall (C.center i) (C.radius i) ∩
      Metric.closedBall (C.center j) (C.radius j)).Nonempty

/-- Finite walk in the Cover Overlap Graph on `S`. -/
inductive CoverWalk {E Y I : Type*} [NormedAddCommGroup E]
    (C : BallCover E Y I) (S : Finset I) : I → I → Prop
  | refl {i : I} (hi : i ∈ S) : CoverWalk C S i i
  | step {i j k : I} (hadj : OverlapAdj C S i j) (hrest : CoverWalk C S j k) :
      CoverWalk C S i k

theorem overlapAdj_symm {E Y I : Type*} [NormedAddCommGroup E]
    {C : BallCover E Y I} {S : Finset I} {i j : I}
    (h : OverlapAdj C S i j) : OverlapAdj C S j i :=
  ⟨h.2.1, h.1, h.2.2.1.symm, by rw [Set.inter_comm]; exact h.2.2.2⟩

theorem overlap_of_dist_le_sum_radii {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {c₁ c₂ : E} {r₁ r₂ : ℝ} (hr₁ : 0 ≤ r₁) (hr₂ : 0 ≤ r₂) (hdist : ‖c₁ - c₂‖ ≤ r₁ + r₂) :
    (Metric.closedBall c₁ r₁ ∩ Metric.closedBall c₂ r₂).Nonempty := by
  rcases eq_or_lt_of_le (add_nonneg hr₁ hr₂) with hsum0 | hsum_pos
  · have hr10 : r₁ = 0 := by linarith
    have hr20 : r₂ = 0 := by linarith
    have heq : c₁ = c₂ := sub_eq_zero.mp (norm_eq_zero.mp (le_antisymm (by linarith) (norm_nonneg _)))
    exact ⟨c₁, by simp [hr10], by simp [heq, hr20]⟩
  · set α : ℝ := r₂ / (r₁ + r₂); set β : ℝ := r₁ / (r₁ + r₂)
    have hα_nn : 0 ≤ α := div_nonneg hr₂ hsum_pos.le
    have hβ_nn : 0 ≤ β := div_nonneg hr₁ hsum_pos.le
    have hαβ : α + β = 1 := by dsimp only [α, β]; field_simp [hsum_pos.ne']; ring
    set p : E := α • c₁ + β • c₂
    have hp1 : p - c₁ = β • (c₂ - c₁) := by
      calc p - c₁ = (α • c₁ + β • c₂) - (α + β) • c₁ := by rw [hαβ, one_smul]
        _ = β • (c₂ - c₁) := by rw [add_smul, smul_sub]; abel
    have hp2 : p - c₂ = α • (c₁ - c₂) := by
      calc p - c₂ = (α • c₁ + β • c₂) - (α + β) • c₂ := by rw [hαβ, one_smul]
        _ = α • (c₁ - c₂) := by rw [add_smul, smul_sub]; abel
    refine ⟨p, ?_, ?_⟩
    · rw [Metric.mem_closedBall, dist_eq_norm, hp1, norm_smul, Real.norm_eq_abs, abs_of_nonneg hβ_nn, norm_sub_rev]
      exact (mul_le_mul_of_nonneg_left hdist hβ_nn).trans_eq (by dsimp only [β]; field_simp [hsum_pos.ne'])
    · rw [Metric.mem_closedBall, dist_eq_norm, hp2, norm_smul, Real.norm_eq_abs, abs_of_nonneg hα_nn]
      exact (mul_le_mul_of_nonneg_left hdist hα_nn).trans_eq (by dsimp only [α]; field_simp [hsum_pos.ne'])

theorem overlapAdj_of_dist_le_sum_radii {E Y I : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {C : BallCover E Y I} {S : Finset I} {i j : I}
    (hi : i ∈ S) (hj : j ∈ S) (hlab : C.label i = C.label j)
    (hri : 0 ≤ C.radius i) (hrj : 0 ≤ C.radius j)
    (hdist : ‖C.center i - C.center j‖ ≤ C.radius i + C.radius j) :
    OverlapAdj C S i j :=
  ⟨hi, hj, hlab, overlap_of_dist_le_sum_radii hri hrj hdist⟩

theorem coverWalk_trans {E Y I : Type*} [NormedAddCommGroup E]
    {C : BallCover E Y I} {S : Finset I} {i j k : I}
    (h1 : CoverWalk C S i j) (h2 : CoverWalk C S j k) : CoverWalk C S i k := by
  induction h1 with
  | refl _ => exact h2
  | step hadj _ ih => exact CoverWalk.step hadj (ih h2)

theorem coverWalk_label_eq {E Y I : Type*} [NormedAddCommGroup E]
    {C : BallCover E Y I} {S : Finset I} {i j : I}
    (h : CoverWalk C S i j) : C.label i = C.label j := by
  induction h with
  | refl _ => rfl
  | step hadj _ ih => exact hadj.2.2.1.trans ih

theorem joinedIn_closedBall {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (c : E) (r : ℝ) {x₁ x₂ : E}
    (hx₁ : x₁ ∈ Metric.closedBall c r) (hx₂ : x₂ ∈ Metric.closedBall c r) :
    JoinedIn (Metric.closedBall c r) x₁ x₂ :=
  ((convex_closedBall c r).isPathConnected ⟨x₁, hx₁⟩).joinedIn x₁ hx₁ x₂ hx₂

theorem certified_path_connected_in_cover_union {E Y I : Type*} [NormedAddCommGroup E]
    [NormedSpace ℝ E] {D : E → Y} {C : BallCover E Y I} {S : Finset I}
    (hsound : ∀ k ∈ S, Metric.closedBall (C.center k) (C.radius k) ⊆ DecisionCell D (C.label k))
    {i j : I} (hwalk : CoverWalk C S i j) :
    ∀ {x₁ x₂ : E},
      x₁ ∈ Metric.closedBall (C.center i) (C.radius i) →
      x₂ ∈ Metric.closedBall (C.center j) (C.radius j) →
      JoinedIn (DecisionCell D (C.label i) ∩
        ⋃ k ∈ S, Metric.closedBall (C.center k) (C.radius k)) x₁ x₂ := by
  have hball_sub : ∀ k ∈ S, Metric.closedBall (C.center k) (C.radius k) ⊆
      DecisionCell D (C.label k) ∩ ⋃ m ∈ S, Metric.closedBall (C.center m) (C.radius m) :=
    fun k hk _ hx => ⟨hsound k hk hx, Set.mem_biUnion hk hx⟩
  induction hwalk with
  | refl hi => intro x₁ x₂ hx₁ hx₂; exact (joinedIn_closedBall _ _ hx₁ hx₂).mono (hball_sub _ hi)
  | @step i j k hadj _ ih =>
    intro x₁ x₂ hx₁ hx₂; rcases hadj.2.2.2 with ⟨p, hpi, hpj⟩
    exact ((joinedIn_closedBall _ _ hx₁ hpi).mono (hball_sub i hadj.1)).trans (hadj.2.2.1 ▸ ih hpj hx₂)

theorem certified_path_connected_of_coverWalk {E Y I : Type*} [NormedAddCommGroup E]
    [NormedSpace ℝ E] {D : E → Y} {C : BallCover E Y I} {S : Finset I}
    (hsound : ∀ k ∈ S, Metric.closedBall (C.center k) (C.radius k) ⊆ DecisionCell D (C.label k))
    {i j : I} (hwalk : CoverWalk C S i j) :
    ∀ {x₁ x₂ : E},
      x₁ ∈ Metric.closedBall (C.center i) (C.radius i) →
      x₂ ∈ Metric.closedBall (C.center j) (C.radius j) →
      JoinedIn (DecisionCell D (C.label i)) x₁ x₂ := fun hx₁ hx₂ =>
  (certified_path_connected_in_cover_union hsound hwalk hx₁ hx₂).mono Set.inter_subset_left

theorem certified_separation_wall_disconnection {E Y I : Type*} [NormedAddCommGroup E]
    {D : E → Y} {y : Y} {K : Set E} {W : Finset I}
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

/-- Per-ball certified Lipschitz margin slack `M_i(c_i) - L r_i`. -/
def ballSlack {E Y I : Type*} [NormedAddCommGroup E]
    (M : I → E → ℝ) (L : ℝ) (C : BallCover E Y I) (i : I) : ℝ :=
  M i (C.center i) - L * C.radius i

/-- Topological perturbation stability radius `η* = min_{i ∈ S} (M_i(c_i) - L r_i)`. -/
noncomputable def coverStabilityRadius {E Y I : Type*} [NormedAddCommGroup E]
    (M : I → E → ℝ) (L : ℝ) (C : BallCover E Y I) (S : Finset I) (hS : S.Nonempty) : ℝ :=
  S.inf' hS (ballSlack M L C)

theorem coverStabilityRadius_le_ballSlack {E Y I : Type*} [NormedAddCommGroup E]
    (M : I → E → ℝ) (L : ℝ) (C : BallCover E Y I)
    (S : Finset I) (hS : S.Nonempty) {i : I} (hi : i ∈ S) :
    coverStabilityRadius M L C S hS ≤ ballSlack M L C i :=
  Finset.inf'_le (ballSlack M L C) hi

theorem perturbed_ball_margin_pos {E Y I : Type*} [NormedAddCommGroup E]
    {M M' : I → E → ℝ} {C : BallCover E Y I}
    {S : Finset I} (hS : S.Nonempty) {L : ℝ} (hL : 0 ≤ L)
    (hLip : ∀ i ∈ S, ∀ x y : E, |M i x - M i y| ≤ L * ‖x - y‖)
    (hpert : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      |M' i x - M i x| < coverStabilityRadius M L C S hS) :
    ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), 0 < M' i x := fun i hi x hx => by
  have hslack := lipschitz_margin_ball_slack hL (hLip i hi) x hx
  have hη_le : coverStabilityRadius M L C S hS ≤ M i (C.center i) - L * C.radius i :=
    coverStabilityRadius_le_ballSlack M L C S hS hi
  linarith [(abs_lt.mp (hpert i hi x hx)).1]

theorem certified_cover_topological_stability {E Y I : Type*} [NormedAddCommGroup E]
    [NormedSpace ℝ E] {M M' : I → E → ℝ} {D' : E → Y} {K : Set E} {C : BallCover E Y I}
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

theorem safe_trajectory_corridor {E Y I : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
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

/-- Overlap-graph adjacency on a family of sets `B : I → Set X`. -/
def CoverAdj {X I : Type*} (B : I → Set X) (i j : I) : Prop :=
  (B i ∩ B j).Nonempty

/-- Connected-component equivalence relation of the cover overlap graph. -/
def CoverRel {X I : Type*} (B : I → Set X) : I → I → Prop :=
  Relation.ReflTransGen (CoverAdj B)

/-- Total union covered by the family `B : I → Set X`. -/
def coverUnion {X I : Type*} (B : I → Set X) : Set X :=
  ⋃ i : I, B i

/-- Path-connectedness equivalence relation on the subtype `{x : X // x ∈ U}`. -/
def PathRel {X : Type*} [TopologicalSpace X] (U : Set X)
    (p q : {x : X // x ∈ U}) : Prop :=
  JoinedIn U p.1 q.1

theorem coverRel_sound_joinedIn {X I : Type*} [TopologicalSpace X]
    {B : I → Set X} (hpc : ∀ k : I, IsPathConnected (B k))
    {i j : I} (hrel : CoverRel B i j) :
    ∀ {x y : X}, x ∈ B i → y ∈ B j → JoinedIn (coverUnion B) x y := by
  induction hrel with
  | refl => intro x y hx hy; exact ((hpc i).joinedIn x hx y hy).mono (Set.subset_iUnion B i)
  | @tail b c _ hab ih =>
    intro x y hx hy; rcases hab with ⟨p, hpb, hpc'⟩
    exact (ih hx hpb).trans (((hpc c).joinedIn p hpc' y hy).mono (Set.subset_iUnion B c))

theorem closed_cover_completeness {X I : Type*} [TopologicalSpace X] [Fintype I]
    (B : I → Set X) (hclosed : ∀ k : I, IsClosed (B k))
    {i j : I} {x y : X} (hx : x ∈ B i) (hy : y ∈ B j)
    (hjoin : JoinedIn (coverUnion B) x y) :
    CoverRel B i j := by
  rcases hjoin with ⟨γ, hγ⟩
  let C : Set I := {k : I | CoverRel B i k}
  let U_C : Set X := ⋃ k ∈ C, B k
  let U_rest : Set X := ⋃ k ∈ Cᶜ, B k
  have hdisj : Disjoint U_C U_rest := Set.disjoint_left.mpr fun z hzC hzR => by
    simp only [U_C, U_rest, Set.mem_iUnion, exists_prop] at hzC hzR
    rcases hzC with ⟨k₁, hk₁, hzk₁⟩; rcases hzR with ⟨k₂, hk₂, hzk₂⟩
    exact hk₂ (Relation.ReflTransGen.tail hk₁ ⟨z, hzk₁, hzk₂⟩)
  let A : Set unitInterval := γ ⁻¹' U_C
  let A' : Set unitInterval := γ ⁻¹' U_rest
  have hA_compl : Aᶜ = A' := by
    ext t; simp only [Set.mem_compl_iff, Set.mem_preimage, A, A']
    refine ⟨fun hnot => ?_, fun hrest hC => Set.disjoint_left.mp hdisj hC hrest⟩
    rcases Set.mem_iUnion.mp (hγ t) with ⟨k, hkt⟩
    by_cases hk : k ∈ C
    · exact absurd (Set.mem_biUnion hk hkt) hnot
    · exact Set.mem_biUnion hk hkt
  have hA_eq : A = A'ᶜ := by rw [← hA_compl, compl_compl]
  have hc1 : IsClosed U_C := (Set.toFinite _).isClosed_biUnion fun k _ => hclosed k
  have hc2 : IsClosed U_rest := (Set.toFinite _).isClosed_biUnion fun k _ => hclosed k
  have hA_clopen : IsClopen A :=
    ⟨hc1.preimage γ.continuous, hA_eq ▸ (hc2.preimage γ.continuous).isOpen_compl⟩
  have h0_mem : (0 : unitInterval) ∈ A := by
    show γ 0 ∈ U_C; rw [γ.source]
    exact Set.mem_biUnion (Relation.ReflTransGen.refl : CoverRel B i i) hx
  have h1_mem : (1 : unitInterval) ∈ A := by rw [hA_clopen.eq_univ ⟨0, h0_mem⟩]; trivial
  have hy_mem : y ∈ U_C := by have h1' : γ 1 ∈ U_C := h1_mem; rwa [γ.target] at h1'
  simp only [U_C, Set.mem_iUnion, exists_prop] at hy_mem
  rcases hy_mem with ⟨k, hkC, hyk⟩
  exact Relation.ReflTransGen.tail hkC ⟨y, hyk, hy⟩

noncomputable def closedBall_cover_components_equiv_pathComponents
    {E I : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [Fintype I]
    (c : I → E) (r : I → ℝ) (hr : ∀ i : I, 0 ≤ r i) :
    Quot (CoverRel (fun i => Metric.closedBall (c i) (r i))) ≃
      Quot (PathRel (coverUnion (fun i => Metric.closedBall (c i) (r i)))) := by
  let B : I → Set E := fun i => Metric.closedBall (c i) (r i)
  have hne : ∀ i : I, (B i).Nonempty := fun i => ⟨c i, Metric.mem_closedBall_self (hr i)⟩
  have hpc : ∀ i : I, IsPathConnected (B i) := fun i =>
    (convex_closedBall (c i) (r i)).isPathConnected (hne i)
  exact
    { toFun := Quot.lift
        (fun i => Quot.mk (PathRel (coverUnion B))
          ⟨(hne i).choose, Set.mem_iUnion.mpr ⟨i, (hne i).choose_spec⟩⟩)
        (fun i j hij => Quot.sound
          (coverRel_sound_joinedIn hpc hij (hne i).choose_spec (hne j).choose_spec))
      invFun := Quot.lift
        (fun p => Quot.mk (CoverRel B) (Set.mem_iUnion.mp p.2).choose)
        (fun p q hpq => Quot.sound (closed_cover_completeness B (fun _ => Metric.isClosed_closedBall)
          (Set.mem_iUnion.mp p.2).choose_spec (Set.mem_iUnion.mp q.2).choose_spec hpq))
      left_inv := fun q => Quot.inductionOn q fun i =>
        Quot.sound (Relation.ReflTransGen.single ⟨(hne i).choose,
          (Set.mem_iUnion.mp (Set.mem_iUnion.mpr ⟨i, (hne i).choose_spec⟩)).choose_spec,
          (hne i).choose_spec⟩)
      right_inv := fun q => Quot.inductionOn q fun p =>
        let i := (Set.mem_iUnion.mp p.2).choose
        Quot.sound (((hpc i).joinedIn (hne i).choose (hne i).choose_spec p.1
          (Set.mem_iUnion.mp p.2).choose_spec).mono (Set.subset_iUnion B i)) }

private lemma certified_label_union_eq
    {E Y I : Type*} [NormedAddCommGroup E] [DecidableEq Y]
    {D : E → Y} {K : Set E} {S : Finset I} {C : BallCover E Y I} (y : Y)
    (hcert : IsCertifiedCover D K S C)
    (hsub : ∀ k ∈ S, Metric.closedBall (C.center k) (C.radius k) ⊆ K) :
    coverUnion (fun k : {k : I // k ∈ S.filter (fun m => C.label m = y)} =>
      Metric.closedBall (C.center k.1) (C.radius k.1)) = DecisionCell D y ∩ K := by
  ext z
  simp only [coverUnion, Set.mem_iUnion, Set.mem_inter_iff, DecisionCell, Set.mem_setOf_eq]
  constructor
  · rintro ⟨⟨k, hk⟩, hzk⟩
    rw [Finset.mem_filter] at hk
    exact ⟨(hcert.2 k hk.1 hzk).trans hk.2, hsub k hk.1 hzk⟩
  · rintro ⟨hDz, hzK⟩
    rcases zero_missed_island_of_finite_cover hcert z hzK with ⟨k, hkS, hzk, hDk⟩
    exact ⟨⟨k, Finset.mem_filter.mpr ⟨hkS, hDk.symm.trans hDz⟩⟩, hzk⟩

theorem certified_ballCover_coverWalk_iff_joinedIn
    {E Y I : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [DecidableEq Y]
    {D : E → Y} {K : Set E} {S : Finset I} {C : BallCover E Y I}
    (hcert : IsCertifiedCover D K S C)
    (hsub : ∀ k ∈ S, Metric.closedBall (C.center k) (C.radius k) ⊆ K)
    {i j : I} (hi : i ∈ S) (hj : j ∈ S)
    {x y : E} (hx : x ∈ Metric.closedBall (C.center i) (C.radius i))
    (hy : y ∈ Metric.closedBall (C.center j) (C.radius j)) :
    CoverWalk C S i j ↔ JoinedIn (DecisionCell D (C.label i) ∩ K) x y ∧ C.label i = C.label j := by
  let Sy : Finset I := S.filter (fun k => C.label k = C.label i)
  let By : {k : I // k ∈ Sy} → Set E := fun k => Metric.closedBall (C.center k.1) (C.radius k.1)
  have hU_eq : coverUnion By = DecisionCell D (C.label i) ∩ K :=
    certified_label_union_eq (C.label i) hcert hsub
  refine ⟨fun hwalk => ⟨(certified_path_connected_in_cover_union hcert.2 hwalk hx hy).mono ?_,
      coverWalk_label_eq hwalk⟩, fun ⟨hjoin, hlab⟩ => ?_⟩
  · rintro z ⟨hDz, hzU⟩
    simp only [Set.mem_iUnion, exists_prop] at hzU
    rcases hzU with ⟨k, hk, hzk⟩; exact ⟨hDz, hsub k hk hzk⟩
  · rw [← hU_eq] at hjoin
    have hrel : CoverRel By ⟨i, Finset.mem_filter.mpr ⟨hi, rfl⟩⟩
        ⟨j, Finset.mem_filter.mpr ⟨hj, hlab.symm⟩⟩ :=
      closed_cover_completeness By (fun _ => Metric.isClosed_closedBall) hx hy hjoin
    have hlift : ∀ {a b : {k : I // k ∈ Sy}}, CoverRel By a b → CoverWalk C S a.1 b.1 := by
      intro a b h; induction h with
      | refl => exact CoverWalk.refl (Finset.mem_filter.mp a.2).1
      | @tail u v _ huv ih =>
        have hu := Finset.mem_filter.mp u.2; have hv := Finset.mem_filter.mp v.2
        exact coverWalk_trans ih (CoverWalk.step ⟨hu.1, hv.1, hu.2.trans hv.2.symm, huv⟩ (CoverWalk.refl hv.1))
    exact hlift hrel

noncomputable def certified_cover_decisionCell_pi0_equiv
    {E Y I : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [DecidableEq Y]
    {D : E → Y} {K : Set E} {S : Finset I} {C : BallCover E Y I} (y : Y)
    (hcert : IsCertifiedCover D K S C)
    (hsub : ∀ k ∈ S, Metric.closedBall (C.center k) (C.radius k) ⊆ K)
    (hr : ∀ k ∈ S, 0 ≤ C.radius k) :
    Quot (fun a b : {k : I // k ∈ S.filter (fun m => C.label m = y)} =>
        CoverWalk C S a.1 b.1) ≃
      Quot (PathRel (DecisionCell D y ∩ K)) := by
  let Sy : Finset I := S.filter (fun m => C.label m = y)
  let By : {k : I // k ∈ Sy} → Set E := fun k => Metric.closedBall (C.center k.1) (C.radius k.1)
  have hU_eq : coverUnion By = DecisionCell D y ∩ K := certified_label_union_eq y hcert hsub
  have hrel_iff : ∀ a b : {k : I // k ∈ Sy}, CoverWalk C S a.1 b.1 ↔ CoverRel By a b := fun a b => by
    have ha := Finset.mem_filter.mp a.2; have hb := Finset.mem_filter.mp b.2
    have hca : C.center a.1 ∈ By a := Metric.mem_closedBall_self (hr a.1 ha.1)
    have hcb : C.center b.1 ∈ By b := Metric.mem_closedBall_self (hr b.1 hb.1)
    have hcw := certified_ballCover_coverWalk_iff_joinedIn hcert hsub ha.1 hb.1 hca hcb
    rw [ha.2, hb.2, ← hU_eq] at hcw
    have hcr : JoinedIn (coverUnion By) (C.center a.1) (C.center b.1) ↔ CoverRel By a b :=
      ⟨closed_cover_completeness By (fun _ => Metric.isClosed_closedBall) hca hcb,
       fun h => coverRel_sound_joinedIn
         (fun (k : {k : I // k ∈ Sy}) => (convex_closedBall _ _).isPathConnected
           ⟨C.center k.1, Metric.mem_closedBall_self (hr k.1 (Finset.mem_filter.mp k.2).1)⟩)
         h hca hcb⟩
    exact ⟨fun hw => hcr.mp (hcw.mp hw).1, fun hr' => hcw.mpr ⟨hcr.mpr hr', rfl⟩⟩
  refine Equiv.trans
    { toFun := Quot.lift (Quot.mk (CoverRel By)) (fun _ _ h => Quot.sound ((hrel_iff _ _).mp h))
      invFun := Quot.lift (Quot.mk _) (fun _ _ h => Quot.sound ((hrel_iff _ _).mpr h))
      left_inv := fun q => Quot.inductionOn q fun _ => rfl
      right_inv := fun q => Quot.inductionOn q fun _ => rfl }
    ((closedBall_cover_components_equiv_pathComponents
      (fun k : {k : I // k ∈ Sy} => C.center k.1) (fun k : {k : I // k ∈ Sy} => C.radius k.1)
      (fun k => hr k.1 (Finset.mem_filter.mp k.2).1)).trans (Equiv.cast (by rw [hU_eq])))

theorem certified_cover_decisionCell_isPathConnected_iff
    {E Y I : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [DecidableEq Y]
    {D : E → Y} {K : Set E} {S : Finset I} {C : BallCover E Y I} (y : Y)
    (hcert : IsCertifiedCover D K S C)
    (hsub : ∀ k ∈ S, Metric.closedBall (C.center k) (C.radius k) ⊆ K)
    (hr : ∀ k ∈ S, 0 ≤ C.radius k) :
    IsPathConnected (DecisionCell D y ∩ K) ↔
      (S.filter (fun m => C.label m = y)).Nonempty ∧
        ∀ i ∈ S.filter (fun m => C.label m = y),
          ∀ j ∈ S.filter (fun m => C.label m = y), CoverWalk C S i j := by
  constructor
  · rintro ⟨x₀, hx₀, hjoin⟩
    rcases zero_missed_island_of_finite_cover hcert x₀ hx₀.2 with ⟨i₀, hi₀, _, hlab₀⟩
    refine ⟨⟨i₀, Finset.mem_filter.mpr ⟨hi₀, hlab₀.symm.trans hx₀.1⟩⟩, fun i hi j hj => ?_⟩
    have hi' := Finset.mem_filter.mp hi; have hj' := Finset.mem_filter.mp hj
    have hci := Metric.mem_closedBall_self (x := C.center i) (hr i hi'.1)
    have hcj := Metric.mem_closedBall_self (x := C.center j) (hr j hj'.1)
    have hji : JoinedIn (DecisionCell D (C.label i) ∩ K) (C.center i) (C.center j) := by
      rw [hi'.2]
      exact (hjoin ⟨(hcert.2 i hi'.1 hci).trans hi'.2, hsub i hi'.1 hci⟩).symm.trans
        (hjoin ⟨(hcert.2 j hj'.1 hcj).trans hj'.2, hsub j hj'.1 hcj⟩)
    exact (certified_ballCover_coverWalk_iff_joinedIn hcert hsub hi'.1 hj'.1 hci hcj).mpr
      ⟨hji, hi'.2.trans hj'.2.symm⟩
  · rintro ⟨⟨i₀, hi₀⟩, hall⟩
    have hi₀' := Finset.mem_filter.mp hi₀
    have hc₀ := Metric.mem_closedBall_self (x := C.center i₀) (hr i₀ hi₀'.1)
    refine ⟨C.center i₀, ⟨(hcert.2 i₀ hi₀'.1 hc₀).trans hi₀'.2, hsub i₀ hi₀'.1 hc₀⟩, fun x hx => ?_⟩
    rcases zero_missed_island_of_finite_cover hcert x hx.2 with ⟨j, hjS, hxj, hlabj⟩
    have hj_in := (certified_ballCover_coverWalk_iff_joinedIn hcert hsub hi₀'.1 hjS hc₀ hxj).mp
      (hall i₀ hi₀ j (Finset.mem_filter.mpr ⟨hjS, hlabj.symm.trans hx.1⟩))
    rw [hi₀'.2] at hj_in; exact hj_in.1

private lemma exists_left_in_ball {a c δ : ℝ} (hac : a < c) (hδ : 0 < δ) :
    ∃ t ∈ Set.Ico a c, t ∈ Metric.ball c δ := by
  have hlt : max a (c - δ / 2) < c := max_lt hac (by linarith)
  refine ⟨max a (c - δ / 2), ⟨le_max_left _ _, hlt⟩, ?_⟩
  rw [Metric.mem_ball, Real.dist_eq, abs_lt]
  have := le_max_right a (c - δ / 2); constructor <;> linarith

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
  have hzero : M tStar xStar = 0 := le_antisymm (hle_at_tStar xStar hxStarK) hM_ge0
  have hle_upto : ∀ t ∈ Set.Icc a tStar, ∀ x ∈ K, M t x ≤ 0 := fun t ht x hx => by
    rcases eq_or_lt_of_le ht.2 with rfl | hlt
    · exact hle_at_tStar x hx
    · exact (hstrict_before t ⟨ht.1, hlt⟩ x hx).le
  have hx_int : xStar ∈ interior K := by
    by_contra hnot_int
    linarith [hbdy tStar ⟨ha_lt_tStar.le, htStar_lt_b.le⟩ xStar ⟨subset_closure hxStarK, hnot_int⟩]
  refine ⟨tStar, ⟨ha_lt_tStar, htStar_lt_b⟩, xStar, hx_int, hzero, hle_upto, fun L hfderiv => ?_,
    fun d_t hderiv => ?_⟩
  · have hmax : IsLocalMax (M tStar) xStar :=
      Filter.eventually_of_mem (mem_interior_iff_mem_nhds.mp hx_int) fun x hx =>
        hzero.symm ▸ hle_upto tStar ⟨ha_lt_tStar.le, le_rfl⟩ x hx
    exact hmax.hasFDerivAt_eq_zero hfderiv
  · by_contra hneg
    have hmem := (hasDerivAt_iff_tendsto_slope.mp hderiv) (Iio_mem_nhds (not_le.mp hneg))
    rcases Metric.mem_nhdsWithin_iff.mp hmem with ⟨δ, hδ_pos, hball⟩
    rcases exists_left_in_ball ha_lt_tStar hδ_pos with ⟨t1, ⟨ht1_a, ht1_lt⟩, ht1_ball⟩
    have hslope_neg : slope (fun t => M t xStar) tStar t1 < 0 :=
      hball ⟨ht1_ball, Set.mem_compl_singleton_iff.mpr ht1_lt.ne⟩
    rw [slope_def_field, hzero, sub_zero] at hslope_neg
    have hdiv := div_nonneg_of_nonpos (hle_upto t1 ⟨ht1_a, ht1_lt.le⟩ xStar hxStarK)
      (sub_neg.mpr ht1_lt).le
    linarith

/-! ### Minimal Footprint-Masked Worklist Verification Kernel -/

inductive RefusalCause
  | variation
  deriving DecidableEq

private def qw {O : Type} (size : O → ℕ) (q : List O) : ℕ :=
  (q.map fun o => 2 * size o + 1).sum

private theorem qw_cons {O : Type} (size : O → ℕ) (o : O) (q : List O) :
    qw size (o :: q) = 2 * size o + 1 + qw size q := by
  simp [qw]

private theorem qw_append {O : Type} (size : O → ℕ) (p q : List O) :
    qw size (p ++ q) = qw size p + qw size q := by
  simp [qw, List.sum_append]

private theorem sum_two_mul_add_one {O : Type} (size : O → ℕ) (cs : List O) :
    (cs.map fun c => 2 * size c + 1).sum = 2 * (cs.map size).sum + cs.length := by
  induction cs with
  | nil => simp
  | cons c cs ih => simp only [List.map_cons, List.sum_cons, List.length_cons, ih]; ring

private theorem sum_add_one {O : Type} (size : O → ℕ) (cs : List O) :
    (cs.map fun c => size c + 1).sum = (cs.map size).sum + cs.length := by
  induction cs with
  | nil => simp
  | cons c cs ih => simp only [List.map_cons, List.sum_cons, List.length_cons, ih]; ring

private theorem split_lowers {O : Type} (size : O → ℕ) (o : O) (cs : List O) (h2 : 2 ≤ cs.length)
    (hsz : (cs.map fun c => size c + 1).sum ≤ size o + 1) :
    qw size cs < 2 * size o + 1 := by
  unfold qw
  rw [sum_two_mul_add_one]
  rw [sum_add_one] at hsz
  omega

inductive LOutcome {O F X : Type} (region : O → Finset X) (size : O → ℕ) (R : ℕ)
    (Claim : O → X → Prop) (Fails : Finset RefusalCause → O → Finset F → Prop)
    (K : Finset F) (o : O) : Type
  | discharge (law : ℕ) (hc : ∀ x ∈ region o, Claim o x)
  | refute (x : X) (hx : x ∈ region o) (hn : ¬ Claim o x)
  | refuse (cs : Finset RefusalCause) (hne : cs.Nonempty) (w : Fails cs o K)
  | split (ch : List O) (h2 : 2 ≤ ch.length)
      (hsz : (ch.map fun c => size c + 1).sum ≤ size o + 1)
      (hcover : ∀ x ∈ region o, ∃ c ∈ ch, x ∈ region c ∧ (Claim c x → Claim o x))
  | learn (f : F) (hf : f ∉ K) (requeue : List O) (hmem : o ∈ requeue) (hR : qw size requeue ≤ R)
  | exhaust

inductive LResult {O X : Type} (region : O → Finset X) (Claim : O → X → Prop) (o : O) : Type
  | discharged (law : ℕ) (hc : ∀ x ∈ region o, Claim o x)
  | refuted (x : X) (hx : x ∈ region o) (hn : ¬ Claim o x)
  | exhausted

structure LProblem (O F X : Type) [DecidableEq F] [Fintype F] where
  region : O → Finset X
  size : O → ℕ
  hsize : ∀ o, size o + 1 ≤ (region o).card
  Claim : O → X → Prop
  Fails : Finset RefusalCause → O → Finset F → Prop
  cert : Finset F → O → Prop
  cert_sound : ∀ K o, cert K o → ∀ x ∈ region o, Claim o x
  honest : ∀ cs o K, Fails cs o K → ¬ cert K o
  fp : O → Finset F
  R : ℕ
  attempt : (K : Finset F) → (o : O) → LOutcome region size R Claim Fails K o

def IsRefuse {O F X : Type} {region : O → Finset X} {size : O → ℕ} {R : ℕ}
    {Claim : O → X → Prop} {Fails : Finset RefusalCause → O → Finset F → Prop}
    {K : Finset F} {o : O} : LOutcome region size R Claim Fails K o → Prop
  | .refuse _ _ _ => True
  | _ => False

def IsExhaust {O F X : Type} {region : O → Finset X} {size : O → ℕ} {R : ℕ}
    {Claim : O → X → Prop} {Fails : Finset RefusalCause → O → Finset F → Prop}
    {K : Finset F} {o : O} : LOutcome region size R Claim Fails K o → Prop
  | .exhaust => True
  | _ => False

def aff {O F X : Type} [DecidableEq F] [Fintype F] (P : LProblem O F X) (f : F) (o : O) : Bool :=
  decide (f ∈ P.fp o)

def keepAff {O F X : Type} [DecidableEq F] [Fintype F] (P : LProblem O F X) (f : F)
    (l : List O) : List O := l.filter (aff P f)

def dropAff {O F X : Type} [DecidableEq F] [Fintype F] (P : LProblem O F X) (f : F)
    (l : List O) : List O := l.filter (fun o' => !aff P f o')

def Local {O F X : Type} [DecidableEq F] [Fintype F] (P : LProblem O F X) : Prop :=
  ∀ (K : Finset F) (o : O) (f : F), f ∉ P.fp o → IsRefuse (P.attempt K o) →
    IsRefuse (P.attempt (insert f K) o)

def lrun {O F X : Type} [DecidableEq F] [Fintype F] (P : LProblem O F X) :
    (K : Finset F) → (q : List O) → (pend : List O) →
    Finset F × List (Σ o : O, LResult P.region P.Claim o) × List O × ℕ
  | K, [], pend => (K, [], pend, 0)
  | K, o :: rest, pend =>
    match P.attempt K o with
    | .discharge l hc =>
        let r := lrun P K rest pend
        (r.1, ⟨o, .discharged l hc⟩ :: r.2.1, r.2.2.1, r.2.2.2 + 1)
    | .refute x hx hn =>
        let r := lrun P K rest pend
        (r.1, ⟨o, .refuted x hx hn⟩ :: r.2.1, r.2.2.1, r.2.2.2 + 1)
    | .refuse _ _ _ =>
        let r := lrun P K rest (o :: pend)
        (r.1, r.2.1, r.2.2.1, r.2.2.2 + 1)
    | .split ch h2 hsz _ =>
        let r := lrun P K (ch ++ rest) pend
        (r.1, r.2.1, r.2.2.1, r.2.2.2 + 1)
    | .learn f hf req _ _ =>
        let r := lrun P (insert f K) (req ++ keepAff P f pend ++ rest) (dropAff P f pend)
        (r.1, r.2.1, r.2.2.1, r.2.2.2 + 1)
    | .exhaust =>
        let r := lrun P K rest pend
        (r.1, ⟨o, .exhausted⟩ :: r.2.1, r.2.2.1, r.2.2.2 + 1)
termination_by K q _ => (Fintype.card F - K.card, qw P.size q)
decreasing_by
  all_goals first
    | exact Prod.Lex.right _ (by rw [qw_cons]; omega)
    | exact Prod.Lex.right _ (by
        rw [qw_cons, qw_append]
        have := split_lowers P.size o ch h2 hsz
        omega)
    | exact Prod.Lex.left _ _ (by
        have h1 := Finset.card_lt_univ_of_notMem hf
        rw [Finset.card_insert_of_notMem hf]
        omega)

theorem lrun_covers {O F X : Type} [DecidableEq F] [Fintype F]
    (P : LProblem O F X) (K : Finset F) (q pend : List O) :
    ∀ o, (o ∈ q ∨ o ∈ pend) → ∀ x ∈ P.region o,
      (∃ e ∈ (lrun P K q pend).2.1, x ∈ P.region e.1 ∧ (P.Claim e.1 x → P.Claim o x)) ∨
      (∃ o' ∈ (lrun P K q pend).2.2.1, x ∈ P.region o' ∧ (P.Claim o' x → P.Claim o x)) := by
  fun_induction lrun P K q pend with
  | case1 K pend =>
    intro o ho x hx
    rcases ho with h | h
    · simp at h
    · exact Or.inr ⟨o, h, hx, id⟩
  | case2 K o rest pend l hc hA r ih =>
    intro o' ho' x hx
    have lift : ∀ o₀, (o₀ ∈ rest ∨ o₀ ∈ pend) → x ∈ P.region o₀ →
        (∃ e ∈ (⟨o, .discharged l hc⟩ :: r.2.1 : List (Σ o : O, LResult P.region P.Claim o)),
          x ∈ P.region e.1 ∧ (P.Claim e.1 x → P.Claim o₀ x)) ∨
        (∃ o'' ∈ r.2.2.1, x ∈ P.region o'' ∧ (P.Claim o'' x → P.Claim o₀ x)) := by
      intro o₀ h₀ hx₀
      rcases ih o₀ h₀ x hx₀ with ⟨e, he, h1, h2⟩ | ⟨o'', he, h1, h2⟩
      · exact Or.inl ⟨e, List.mem_cons_of_mem _ he, h1, h2⟩
      · exact Or.inr ⟨o'', he, h1, h2⟩
    rcases ho' with h | h
    · rcases List.mem_cons.mp h with h | h
      · subst h; exact Or.inl ⟨⟨_, .discharged l hc⟩, List.mem_cons_self .., hx, id⟩
      · exact lift o' (Or.inl h) hx
    · exact lift o' (Or.inr h) hx
  | case3 K o rest pend y hy hn hA r ih =>
    intro o' ho' x hx
    have lift : ∀ o₀, (o₀ ∈ rest ∨ o₀ ∈ pend) → x ∈ P.region o₀ →
        (∃ e ∈ (⟨o, .refuted y hy hn⟩ :: r.2.1 : List (Σ o : O, LResult P.region P.Claim o)),
          x ∈ P.region e.1 ∧ (P.Claim e.1 x → P.Claim o₀ x)) ∨
        (∃ o'' ∈ r.2.2.1, x ∈ P.region o'' ∧ (P.Claim o'' x → P.Claim o₀ x)) := by
      intro o₀ h₀ hx₀
      rcases ih o₀ h₀ x hx₀ with ⟨e, he, h1, h2⟩ | ⟨o'', he, h1, h2⟩
      · exact Or.inl ⟨e, List.mem_cons_of_mem _ he, h1, h2⟩
      · exact Or.inr ⟨o'', he, h1, h2⟩
    rcases ho' with h | h
    · rcases List.mem_cons.mp h with h | h
      · subst h; exact Or.inl ⟨⟨_, .refuted y hy hn⟩, List.mem_cons_self .., hx, id⟩
      · exact lift o' (Or.inl h) hx
    · exact lift o' (Or.inr h) hx
  | case4 K o rest pend cs hne wf hA r ih =>
    intro o' ho' x hx
    rcases ho' with h | h
    · rcases List.mem_cons.mp h with h | h
      · subst h; exact ih _ (Or.inr (List.mem_cons_self ..)) x hx
      · exact ih o' (Or.inl h) x hx
    · exact ih o' (Or.inr (List.mem_cons_of_mem _ h)) x hx
  | case5 K o rest pend ch h2 hsz hcover hA r ih =>
    intro o' ho' x hx
    rcases ho' with h | h
    · rcases List.mem_cons.mp h with h | h
      · subst h
        obtain ⟨c, hc, hxc, hcl⟩ := hcover x hx
        rcases ih c (Or.inl (List.mem_append_left _ hc)) x hxc with ⟨e, he, h1, h2⟩ | ⟨o'', he, h1, h2⟩
        · exact Or.inl ⟨e, he, h1, fun h => hcl (h2 h)⟩
        · exact Or.inr ⟨o'', he, h1, fun h => hcl (h2 h)⟩
      · exact ih o' (Or.inl (List.mem_append_right _ h)) x hx
    · exact ih o' (Or.inr h) x hx
  | case6 K o rest pend f hf req hmem hR hA r ih =>
    intro o' ho' x hx
    rcases ho' with h | h
    · rcases List.mem_cons.mp h with h | h
      · subst h; exact ih _ (Or.inl (List.mem_append_left _ (List.mem_append_left _ hmem))) x hx
      · exact ih o' (Or.inl (List.mem_append_right _ h)) x hx
    · by_cases ha : aff P f o' = true
      · have hk : o' ∈ keepAff P f pend := List.mem_filter.mpr ⟨h, ha⟩
        exact ih o' (Or.inl (List.mem_append_left _ (List.mem_append_right _ hk))) x hx
      · have ha' : (!aff P f o') = true := by simpa using ha
        have hd : o' ∈ dropAff P f pend := List.mem_filter.mpr ⟨h, ha'⟩
        exact ih o' (Or.inr hd) x hx
  | case7 K o rest pend hA r ih =>
    intro o' ho' x hx
    have lift : ∀ o₀, (o₀ ∈ rest ∨ o₀ ∈ pend) → x ∈ P.region o₀ →
        (∃ e ∈ (⟨o, .exhausted⟩ :: r.2.1 : List (Σ o : O, LResult P.region P.Claim o)),
          x ∈ P.region e.1 ∧ (P.Claim e.1 x → P.Claim o₀ x)) ∨
        (∃ o'' ∈ r.2.2.1, x ∈ P.region o'' ∧ (P.Claim o'' x → P.Claim o₀ x)) := by
      intro o₀ h₀ hx₀
      rcases ih o₀ h₀ x hx₀ with ⟨e, he, h1, h2⟩ | ⟨o'', he, h1, h2⟩
      · exact Or.inl ⟨e, List.mem_cons_of_mem _ he, h1, h2⟩
      · exact Or.inr ⟨o'', he, h1, h2⟩
    rcases ho' with h | h
    · rcases List.mem_cons.mp h with h | h
      · subst h; exact Or.inl ⟨⟨_, .exhausted⟩, List.mem_cons_self .., hx, id⟩
      · exact lift o' (Or.inl h) hx
    · exact lift o' (Or.inr h) hx

abbrev ExternalProposer (O F : Type) := Finset F → O → Option (List O)

def AdmissibleSplit {O X : Type} (region : O → Finset X) (size : O → ℕ)
    (Claim : O → X → Prop) (o : O) (ch : List O) : Prop :=
  2 ≤ ch.length ∧
  (ch.map fun c => size c + 1).sum ≤ size o + 1 ∧
  (∀ x ∈ region o, ∃ c ∈ ch, x ∈ region c ∧ (Claim c x → Claim o x))

structure NativeVerifier (O F X : Type) [DecidableEq F] [Fintype F] where
  region : O → Finset X
  size : O → ℕ
  hsize : ∀ o, size o + 1 ≤ (region o).card
  Claim : O → X → Prop
  Fails : Finset RefusalCause → O → Finset F → Prop
  cert : Finset F → O → Prop
  cert_sound : ∀ K o, cert K o → ∀ x ∈ region o, Claim o x
  honest : ∀ cs o K, Fails cs o K → ¬ cert K o
  fp : O → Finset F
  R : ℕ
  nativeAttempt : ∀ K o, LOutcome region size R Claim Fails K o

def nativeProblem {O F X : Type} [DecidableEq F] [Fintype F]
    (V : NativeVerifier O F X) : LProblem O F X where
  region := V.region
  size := V.size
  hsize := V.hsize
  Claim := V.Claim
  Fails := V.Fails
  cert := V.cert
  cert_sound := V.cert_sound
  honest := V.honest
  fp := V.fp
  R := V.R
  attempt := V.nativeAttempt

def NativeLocal {O F X : Type} [DecidableEq F] [Fintype F] (V : NativeVerifier O F X) : Prop :=
  Local (nativeProblem V)

def NativeTotal {O F X : Type} [DecidableEq F] [Fintype F] (V : NativeVerifier O F X) : Prop :=
  ∀ K o, ¬ IsExhaust (V.nativeAttempt K o)

def maskedProposer {O F X : Type} [DecidableEq F] [Fintype F]
    (V : NativeVerifier O F X) (proposer : ExternalProposer O F) : ExternalProposer O F :=
  fun K o => proposer (K ∩ V.fp o) o

noncomputable def maskedGuidedAttempt {O F X : Type} [DecidableEq F] [Fintype F]
    (V : NativeVerifier O F X) (proposer : ExternalProposer O F)
    (K : Finset F) (o : O) : LOutcome V.region V.size V.R V.Claim V.Fails K o :=
  match maskedProposer V proposer K o with
  | some ch =>
      letI := Classical.propDecidable (AdmissibleSplit V.region V.size V.Claim o ch)
      if h : AdmissibleSplit V.region V.size V.Claim o ch then
        LOutcome.split ch h.1 h.2.1 h.2.2
      else
        V.nativeAttempt K o
  | none =>
      V.nativeAttempt K o

noncomputable def maskedGuidedProblem {O F X : Type} [DecidableEq F] [Fintype F]
    (V : NativeVerifier O F X) (proposer : ExternalProposer O F) : LProblem O F X where
  region := V.region
  size := V.size
  hsize := V.hsize
  Claim := V.Claim
  Fails := V.Fails
  cert := V.cert
  cert_sound := V.cert_sound
  honest := V.honest
  fp := V.fp
  R := V.R
  attempt := maskedGuidedAttempt V proposer

private theorem insert_inter_eq_of_notMem {F : Type} [DecidableEq F]
    {K S : Finset F} {f : F} (hf : f ∉ S) : (insert f K) ∩ S = K ∩ S := by
  ext x; simp only [Finset.mem_inter, Finset.mem_insert]
  exact ⟨fun ⟨hx, hxS⟩ => ⟨hx.resolve_left (fun h => hf (h ▸ hxS)), hxS⟩,
    fun ⟨hxK, hxS⟩ => ⟨Or.inr hxK, hxS⟩⟩

theorem maskedGuidedProblem_local {O F X : Type} [DecidableEq F] [Fintype F]
    (V : NativeVerifier O F X) (proposer : ExternalProposer O F) (hloc : NativeLocal V) :
    Local (maskedGuidedProblem V proposer) := by
  intro K o f hf href
  change IsRefuse (maskedGuidedAttempt V proposer K o) at href
  change IsRefuse (maskedGuidedAttempt V proposer (insert f K) o)
  have hfp : f ∉ V.fp o := hf
  have hmask : maskedProposer V proposer (insert f K) o = maskedProposer V proposer K o := by
    unfold maskedProposer; rw [insert_inter_eq_of_notMem hfp]
  unfold maskedGuidedAttempt at href ⊢
  rw [hmask]
  cases hp : maskedProposer V proposer K o with
  | none => rw [hp] at href; exact hloc K o f hf href
  | some ch =>
      rw [hp] at href
      by_cases hadm : AdmissibleSplit V.region V.size V.Claim o ch
      · simp only [hadm, ↓reduceDIte, IsRefuse] at href
      · simp only [hadm, ↓reduceDIte] at href ⊢; exact hloc K o f hf href

theorem maskedGuidedAttempt_total {O F X : Type} [DecidableEq F] [Fintype F]
    (V : NativeVerifier O F X) (proposer : ExternalProposer O F) (htot : NativeTotal V) :
    ∀ K o, ¬ IsExhaust (maskedGuidedAttempt V proposer K o) := by
  intro K o; unfold maskedGuidedAttempt
  cases maskedProposer V proposer K o with
  | none => exact htot K o
  | some ch =>
      by_cases hadm : AdmissibleSplit V.region V.size V.Claim o ch
      · simp only [hadm, ↓reduceDIte, IsExhaust]; exact id
      · simp only [hadm, ↓reduceDIte]; exact htot K o

theorem masked_lrun_all_discharged_sound {O F X : Type} [DecidableEq F] [Fintype F]
    (V : NativeVerifier O F X) (proposer : ExternalProposer O F) (K : Finset F) (q : List O)
    (hpend : (lrun (maskedGuidedProblem V proposer) K q []).2.2.1 = [])
    (hdis : ∀ e ∈ (lrun (maskedGuidedProblem V proposer) K q []).2.1,
      ∃ l hc, e.2 = LResult.discharged l hc) :
    ∀ o ∈ q, ∀ x ∈ V.region o, V.Claim o x := by
  intro o ho x hx
  rcases lrun_covers (maskedGuidedProblem V proposer) K q [] o (Or.inl ho) x hx with
    ⟨e, he, hxe, hcl⟩ | ⟨o', ho', _, _⟩
  · rcases hdis e he with ⟨l, hc, hEq⟩
    exact hcl (hc x hxe)
  · rw [hpend] at ho'; simp at ho'

structure CoverOblig (X E Y : Type) [NormedAddCommGroup E] (embed : X → E) where
  atoms : Finset X
  hne : atoms.Nonempty
  center : E
  radius : ℝ
  hball : ∀ x ∈ atoms, embed x ∈ Metric.closedBall center radius
  targetLabel : Y

private lemma coverOblig_cert_sound
    {X E Y F : Type} [NormedAddCommGroup E] [DecidableEq F]
    {embed : X → E} {D : E → Y} {M : Y → E → ℝ}
    (hD : ∀ y : Y, ∀ z : E, 0 < M y z → D z = y)
    {lipBound : F → ℝ} (hlip_nn : ∀ f : F, 0 ≤ lipBound f)
    {validLip : F → CoverOblig X E Y embed → Prop}
    (hvalid_sound : ∀ f o, validLip f o →
      ∀ z ∈ Metric.closedBall o.center o.radius,
        |M o.targetLabel z - M o.targetLabel o.center| ≤ lipBound f * ‖z - o.center‖)
    {S : Finset F} {o : CoverOblig X E Y embed}
    (h : ∃ f ∈ S, validLip f o ∧ lipBound f * o.radius < M o.targetLabel o.center) :
    ∀ x ∈ o.atoms, D (embed x) = o.targetLabel := fun x hx => by
  rcases h with ⟨f, _, hv, hcert⟩
  have hball := o.hball x hx
  have hnorm : ‖embed x - o.center‖ ≤ o.radius := by simpa [Metric.mem_closedBall, dist_eq_norm] using hball
  have hdev := le_trans (hvalid_sound f o hv (embed x) hball) (mul_le_mul_of_nonneg_left hnorm (hlip_nn f))
  exact hD o.targetLabel (embed x) (by linarith [(abs_le.mp hdev).1])

noncomputable def coverNativeVerifier
    {X E Y F : Type} [NormedAddCommGroup E] [DecidableEq F] [Fintype F]
    (embed : X → E) (D : E → Y) (M : Y → E → ℝ)
    (hD : ∀ y : Y, ∀ z : E, 0 < M y z → D z = y)
    (lipBound : F → ℝ) (hlip_nn : ∀ f : F, 0 ≤ lipBound f)
    (validLip : F → CoverOblig X E Y embed → Prop)
    (hvalid_sound : ∀ f o, validLip f o →
      ∀ z ∈ Metric.closedBall o.center o.radius,
        |M o.targetLabel z - M o.targetLabel o.center| ≤ lipBound f * ‖z - o.center‖)
    (fp : CoverOblig X E Y embed → Finset F) :
    NativeVerifier (CoverOblig X E Y embed) F X where
  region := fun o => o.atoms
  size := fun o => o.atoms.card - 1
  hsize := fun o => by have hpos : 1 ≤ o.atoms.card := o.hne.card_pos; omega
  Claim := fun o x => D (embed x) = o.targetLabel
  Fails := fun cs o K =>
    cs = {RefusalCause.variation} ∧
      ¬ (∃ f ∈ K ∩ fp o, validLip f o ∧ lipBound f * o.radius < M o.targetLabel o.center)
  cert := fun K o =>
    ∃ f ∈ K ∩ fp o, validLip f o ∧ lipBound f * o.radius < M o.targetLabel o.center
  cert_sound := fun _ _ h => coverOblig_cert_sound hD hlip_nn hvalid_sound h
  honest := fun _ _ _ hF => hF.2
  fp := fp
  R := 0
  nativeAttempt := fun K o =>
    letI := Classical.propDecidable
      (∃ f ∈ K ∩ fp o, validLip f o ∧ lipBound f * o.radius < M o.targetLabel o.center)
    if h : ∃ f ∈ K ∩ fp o, validLip f o ∧ lipBound f * o.radius < M o.targetLabel o.center then
      LOutcome.discharge 0 (coverOblig_cert_sound hD hlip_nn hvalid_sound h)
    else
      LOutcome.refuse {RefusalCause.variation} (Finset.singleton_nonempty RefusalCause.variation) ⟨rfl, h⟩

theorem coverNativeVerifier_local
    {X E Y F : Type} [NormedAddCommGroup E] [DecidableEq F] [Fintype F]
    (embed : X → E) (D : E → Y) (M : Y → E → ℝ)
    (hD : ∀ y : Y, ∀ z : E, 0 < M y z → D z = y)
    (lipBound : F → ℝ) (hlip_nn : ∀ f : F, 0 ≤ lipBound f)
    (validLip : F → CoverOblig X E Y embed → Prop)
    (hvalid_sound : ∀ f o, validLip f o →
      ∀ z ∈ Metric.closedBall o.center o.radius,
        |M o.targetLabel z - M o.targetLabel o.center| ≤ lipBound f * ‖z - o.center‖)
    (fp : CoverOblig X E Y embed → Finset F) :
    NativeLocal (coverNativeVerifier embed D M hD lipBound hlip_nn validLip hvalid_sound fp) := by
  intro K o f hf href
  have hmem : (insert f K) ∩ fp o = K ∩ fp o := insert_inter_eq_of_notMem hf
  change IsRefuse ((coverNativeVerifier embed D M hD lipBound hlip_nn validLip hvalid_sound fp).nativeAttempt K o) at href
  change IsRefuse ((coverNativeVerifier embed D M hD lipBound hlip_nn validLip hvalid_sound fp).nativeAttempt (insert f K) o)
  unfold coverNativeVerifier at href ⊢; dsimp only at href ⊢
  by_cases hK : ∃ f ∈ K ∩ fp o, validLip f o ∧ lipBound f * o.radius < M o.targetLabel o.center
  · simp only [hK, ↓reduceDIte, IsRefuse] at href
  · have hK' : ¬ (∃ f_1 ∈ insert f K ∩ fp o, validLip f_1 o ∧ lipBound f_1 * o.radius < M o.targetLabel o.center) := by
      rwa [hmem]
    simp only [hK', ↓reduceDIte, IsRefuse]

theorem coverNativeVerifier_total
    {X E Y F : Type} [NormedAddCommGroup E] [DecidableEq F] [Fintype F]
    (embed : X → E) (D : E → Y) (M : Y → E → ℝ)
    (hD : ∀ y : Y, ∀ z : E, 0 < M y z → D z = y)
    (lipBound : F → ℝ) (hlip_nn : ∀ f : F, 0 ≤ lipBound f)
    (validLip : F → CoverOblig X E Y embed → Prop)
    (hvalid_sound : ∀ f o, validLip f o →
      ∀ z ∈ Metric.closedBall o.center o.radius,
        |M o.targetLabel z - M o.targetLabel o.center| ≤ lipBound f * ‖z - o.center‖)
    (fp : CoverOblig X E Y embed → Finset F) :
    NativeTotal (coverNativeVerifier embed D M hD lipBound hlip_nn validLip hvalid_sound fp) := by
  intro K o; unfold coverNativeVerifier; dsimp only; split_ifs <;> simp [IsExhaust]

end CertifiedCoverAndNervePreliminaries

/-! ## Section 5: Mobile Sensor Coverage Margin & Exact Spatial/Temporal Lipschitz Laws -/

section MobileSensorLipschitz

variable {E : Type*} [NormedAddCommGroup E]

/-- Nonemptiness of `Finset.univ : Finset (Fin m)` from `0 < m`. -/
theorem fin_univ_nonempty {m : ℕ} (hm : 0 < m) :
    (Finset.univ : Finset (Fin m)).Nonempty :=
  Finset.univ_nonempty_iff.mpr ⟨⟨0, hm⟩⟩

/-- **Mobile Sensor Coverage Margin (`coverageMargin`):**
Given `m > 0` mobile sensors with trajectories `p : Fin m → ℝ → E` and sensing radii
`R : Fin m → ℝ`, the coverage margin at time `t` and spatial point `x` is
`max_{k : Fin m} (R k - ‖x - p k t‖)`. -/
noncomputable def coverageMargin {m : ℕ} (hm : 0 < m)
    (p : Fin m → ℝ → E) (R : Fin m → ℝ) (t : ℝ) (x : E) : ℝ :=
  (Finset.univ : Finset (Fin m)).sup' (fin_univ_nonempty hm) (fun k => R k - ‖x - p k t‖)

/-- Binary coverage decision field: `true` when strictly covered (`0 < coverageMargin`), `false`
when on the boundary or inside a coverage hole (`coverageMargin ≤ 0`). -/
noncomputable def coverageDecision {m : ℕ} (hm : 0 < m)
    (p : Fin m → ℝ → E) (R : Fin m → ℝ) (t : ℝ) (x : E) : Bool :=
  letI := Classical.propDecidable (0 < coverageMargin hm p R t x)
  if 0 < coverageMargin hm p R t x then true else false

/-- Signed per-ball coverage margin for mixed `Bool` covers. -/
noncomputable def signedCoverageMargin {I : Type*} {m : ℕ} (hm : 0 < m)
    (p : Fin m → ℝ → E) (R : Fin m → ℝ) (C : BallCover E Bool I)
    (t : ℝ) (i : I) (x : E) : ℝ :=
  if C.label i then coverageMargin hm p R t x else -(coverageMargin hm p R t x)

theorem coverageMargin_pos_iff_strictlyCovered {m : ℕ} (hm : 0 < m)
    (p : Fin m → ℝ → E) (R : Fin m → ℝ) (t : ℝ) (x : E) :
    0 < coverageMargin hm p R t x ↔ ∃ k : Fin m, ‖x - p k t‖ < R k := by
  unfold coverageMargin
  rw [Finset.lt_sup'_iff]
  constructor
  · rintro ⟨k, _, hk⟩; exact ⟨k, by linarith⟩
  · rintro ⟨k, hk⟩; exact ⟨k, Finset.mem_univ k, by linarith⟩

theorem coverageMargin_neg_iff_strictHole {m : ℕ} (hm : 0 < m)
    (p : Fin m → ℝ → E) (R : Fin m → ℝ) (t : ℝ) (x : E) :
    coverageMargin hm p R t x < 0 ↔ ∀ k : Fin m, R k < ‖x - p k t‖ := by
  unfold coverageMargin
  rw [Finset.sup'_lt_iff]
  constructor
  · intro h k; linarith [h k (Finset.mem_univ k)]
  · intro h k _; linarith [h k]

theorem coverageDecision_eq_true_iff {m : ℕ} (hm : 0 < m)
    (p : Fin m → ℝ → E) (R : Fin m → ℝ) (t : ℝ) (x : E) :
    coverageDecision hm p R t x = true ↔ 0 < coverageMargin hm p R t x := by
  unfold coverageDecision; split_ifs with h <;> simp [h]

theorem coverageDecision_eq_false_iff {m : ℕ} (hm : 0 < m)
    (p : Fin m → ℝ → E) (R : Fin m → ℝ) (t : ℝ) (x : E) :
    coverageDecision hm p R t x = false ↔ coverageMargin hm p R t x ≤ 0 := by
  unfold coverageDecision
  split_ifs with h
  · simp [not_le.mpr h]
  · simp [not_lt.mp h]

theorem signedCoverageMargin_pos_implies_decision {I : Type*} {m : ℕ} (hm : 0 < m)
    (p : Fin m → ℝ → E) (R : Fin m → ℝ) (C : BallCover E Bool I)
    (t : ℝ) (i : I) (x : E)
    (hpos : 0 < signedCoverageMargin hm p R C t i x) :
    coverageDecision hm p R t x = C.label i := by
  unfold signedCoverageMargin at hpos
  cases hlab : C.label i
  · simp only [hlab, Bool.false_eq_true, ↓reduceIte] at hpos
    exact (coverageDecision_eq_false_iff hm p R t x).mpr (by linarith)
  · simp only [hlab, ↓reduceIte] at hpos
    exact (coverageDecision_eq_true_iff hm p R t x).mpr hpos

/-- **Exact `1`-Spatial Lipschitz Law for Mobile Sensor Coverage Margin:**
`|coverageMargin hm p R t x₁ - coverageMargin hm p R t x₂| ≤ 1 * ‖x₁ - x₂‖`. -/
theorem coverageMargin_spatial_lipschitz {m : ℕ} (hm : 0 < m)
    (p : Fin m → ℝ → E) (R : Fin m → ℝ) (t : ℝ) (x₁ x₂ : E) :
    |coverageMargin hm p R t x₁ - coverageMargin hm p R t x₂| ≤ 1 * ‖x₁ - x₂‖ := by
  unfold coverageMargin
  refine abs_sup'_sub_sup'_le Finset.univ (fin_univ_nonempty hm) _ _ (fun k _ => ?_)
  have hrew : (R k - ‖x₁ - p k t‖) - (R k - ‖x₂ - p k t‖) = ‖x₂ - p k t‖ - ‖x₁ - p k t‖ := by ring
  rw [hrew, one_mul]
  have htri : |‖x₂ - p k t‖ - ‖x₁ - p k t‖| ≤ ‖(x₂ - p k t) - (x₁ - p k t)‖ :=
    abs_norm_sub_norm_le (x₂ - p k t) (x₁ - p k t)
  have hsub : (x₂ - p k t) - (x₁ - p k t) = x₂ - x₁ := by abel
  rw [hsub, norm_sub_rev x₂ x₁] at htri
  exact htri

/-- **Exact `v_max`-Temporal Lipschitz Law for Mobile Sensor Coverage Margin:**
`|coverageMargin hm p R t₁ x - coverageMargin hm p R t₂ x| ≤ v_max * |t₁ - t₂|`. -/
theorem coverageMargin_temporal_lipschitz {m : ℕ} (hm : 0 < m)
    (p : Fin m → ℝ → E) (R : Fin m → ℝ) {v_max : ℝ}
    (hvel : ∀ (k : Fin m) (t₁ t₂ : ℝ), ‖p k t₁ - p k t₂‖ ≤ v_max * |t₁ - t₂|)
    (x : E) (t₁ t₂ : ℝ) :
    |coverageMargin hm p R t₁ x - coverageMargin hm p R t₂ x| ≤ v_max * |t₁ - t₂| := by
  unfold coverageMargin
  refine abs_sup'_sub_sup'_le Finset.univ (fin_univ_nonempty hm) _ _ (fun k _ => ?_)
  have hrew : (R k - ‖x - p k t₁‖) - (R k - ‖x - p k t₂‖) = ‖x - p k t₂‖ - ‖x - p k t₁‖ := by ring
  rw [hrew]
  have htri : |‖x - p k t₂‖ - ‖x - p k t₁‖| ≤ ‖(x - p k t₂) - (x - p k t₁)‖ :=
    abs_norm_sub_norm_le (x - p k t₂) (x - p k t₁)
  have hsub : (x - p k t₂) - (x - p k t₁) = p k t₁ - p k t₂ := by abel
  rw [hsub] at htri
  exact le_trans htri (hvel k t₁ t₂)

theorem signedCoverageMargin_spatial_lipschitz {I : Type*} {m : ℕ} (hm : 0 < m)
    (p : Fin m → ℝ → E) (R : Fin m → ℝ) (C : BallCover E Bool I)
    (t : ℝ) (i : I) (x₁ x₂ : E) :
    |signedCoverageMargin hm p R C t i x₁ - signedCoverageMargin hm p R C t i x₂| ≤
      1 * ‖x₁ - x₂‖ := by
  unfold signedCoverageMargin
  cases hlab : C.label i
  · simp only [Bool.false_eq_true, ↓reduceIte]
    rw [show -coverageMargin hm p R t x₁ - -coverageMargin hm p R t x₂ =
      -(coverageMargin hm p R t x₁ - coverageMargin hm p R t x₂) by ring, abs_neg]
    exact coverageMargin_spatial_lipschitz hm p R t x₁ x₂
  · simp only [↓reduceIte]
    exact coverageMargin_spatial_lipschitz hm p R t x₁ x₂

theorem signedCoverageMargin_temporal_lipschitz {I : Type*} {m : ℕ} (hm : 0 < m)
    (p : Fin m → ℝ → E) (R : Fin m → ℝ) (C : BallCover E Bool I) {v_max : ℝ}
    (hvel : ∀ (k : Fin m) (t₁ t₂ : ℝ), ‖p k t₁ - p k t₂‖ ≤ v_max * |t₁ - t₂|)
    (i : I) (x : E) (t₁ t₂ : ℝ) :
    |signedCoverageMargin hm p R C t₁ i x - signedCoverageMargin hm p R C t₂ i x| ≤
      v_max * |t₁ - t₂| := by
  unfold signedCoverageMargin
  cases hlab : C.label i
  · simp only [Bool.false_eq_true, ↓reduceIte]
    rw [show -coverageMargin hm p R t₁ x - -coverageMargin hm p R t₂ x =
      -(coverageMargin hm p R t₁ x - coverageMargin hm p R t₂ x) by ring, abs_neg]
    exact coverageMargin_temporal_lipschitz hm p R hvel x t₁ t₂
  · simp only [↓reduceIte]
    exact coverageMargin_temporal_lipschitz hm p R hvel x t₁ t₂

end MobileSensorLipschitz

/-! ## Section 6: Certified Zero-Hole Temporal Drift Corridors, `π₀` Persistence & Morse Hole Birth -/

section CertifiedDriftCorridors

variable {E I : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- **Certified Mixed-Cover Mobile Sensor Corridor:**
Across `|t - t₀| < η*(t₀) / v_max`, every ball retains strictly positive signed coverage margin,
decisions stay pointwise constant on `K`, overlap walks preserve path-connectedness, and
opposite-label separation walls transfer verbatim. -/
theorem mobile_sensor_mixed_corridor {m : ℕ} (hm : 0 < m)
    (p : Fin m → ℝ → E) (R : Fin m → ℝ) {v_max t₀ : ℝ} (hv : 0 < v_max)
    (hvel : ∀ (k : Fin m) (t₁ t₂ : ℝ), ‖p k t₁ - p k t₂‖ ≤ v_max * |t₁ - t₂|)
    {K : Set E} {C : BallCover E Bool I} {S : Finset I} (hS : S.Nonempty)
    (hcov : K ⊆ ⋃ i ∈ S, Metric.closedBall (C.center i) (C.radius i)) :
    ∀ t : ℝ,
      |t - t₀| < coverStabilityRadius (signedCoverageMargin hm p R C t₀) 1 C S hS / v_max →
      (∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
        0 < signedCoverageMargin hm p R C t i x) ∧
      IsCertifiedCover (coverageDecision hm p R t) K S C ∧
      (∀ x ∈ K, coverageDecision hm p R t x = coverageDecision hm p R t₀ x) ∧
      (∀ {i j : I}, CoverWalk C S i j → ∀ {x₁ x₂ : E},
        x₁ ∈ Metric.closedBall (C.center i) (C.radius i) →
        x₂ ∈ Metric.closedBall (C.center j) (C.radius j) →
        JoinedIn (DecisionCell (coverageDecision hm p R t) (C.label i)) x₁ x₂) ∧
      (∀ (y : Bool) (W : Finset I), W ⊆ S → (∀ i ∈ W, C.label i ≠ y) →
        ∀ (φ : E → ℝ), Continuous φ → ∀ {r : ℝ} {x₁ x₂ : E},
          φ x₁ < r → r < φ x₂ →
          (∀ x ∈ K, φ x = r → ∃ i ∈ W, x ∈ Metric.closedBall (C.center i) (C.radius i)) →
          ¬ JoinedIn (DecisionCell (coverageDecision hm p R t) y ∩ K) x₁ x₂) :=
  safe_trajectory_corridor hS (by norm_num : (0 : ℝ) ≤ 1) hv hcov
    (fun i _ x₁ x₂ => signedCoverageMargin_spatial_lipschitz hm p R C t₀ i x₁ x₂)
    (fun t i _ x hpos => signedCoverageMargin_pos_implies_decision hm p R C t i x hpos)
    (fun t i _ x _ => signedCoverageMargin_temporal_lipschitz hm p R C hvel i x t t₀)

/-- **Certified Zero-Hole Temporal Drift Corridor for Mobile Sensor Networks:**
For every `t` in `|t - t₀| < η*(t₀) / v_max`, every `x ∈ K` is strictly covered (zero holes),
`IsCertifiedCover (coverageDecision hm p R t) K S C`, and overlap walks certify paths inside the
covered region. -/
theorem mobile_sensor_zero_hole_corridor {m : ℕ} (hm : 0 < m)
    (p : Fin m → ℝ → E) (R : Fin m → ℝ) {v_max t₀ : ℝ} (hv : 0 < v_max)
    (hvel : ∀ (k : Fin m) (t₁ t₂ : ℝ), ‖p k t₁ - p k t₂‖ ≤ v_max * |t₁ - t₂|)
    {K : Set E} {C : BallCover E Bool I} {S : Finset I} (hS : S.Nonempty)
    (hcov : K ⊆ ⋃ i ∈ S, Metric.closedBall (C.center i) (C.radius i))
    (hlab : ∀ i ∈ S, C.label i = true) :
    ∀ t : ℝ,
      |t - t₀| < coverStabilityRadius (fun _ => coverageMargin hm p R t₀) 1 C S hS / v_max →
      (∀ x ∈ K, 0 < coverageMargin hm p R t x ∧ ∃ k : Fin m, ‖x - p k t‖ < R k) ∧
      IsCertifiedCover (coverageDecision hm p R t) K S C ∧
      (∀ x ∈ K, coverageDecision hm p R t x = true) ∧
      (∀ {i j : I}, CoverWalk C S i j → ∀ {x₁ x₂ : E},
        x₁ ∈ Metric.closedBall (C.center i) (C.radius i) →
        x₂ ∈ Metric.closedBall (C.center j) (C.radius j) →
        JoinedIn (DecisionCell (coverageDecision hm p R t) true) x₁ x₂) := by
  have hrad_eq :
      coverStabilityRadius (signedCoverageMargin hm p R C t₀) 1 C S hS =
        coverStabilityRadius (fun _ => coverageMargin hm p R t₀) 1 C S hS := by
    unfold coverStabilityRadius ballSlack signedCoverageMargin
    refine Finset.inf'_congr hS rfl fun i hi => ?_
    simp [hlab i hi]
  intro t ht
  rw [← hrad_eq] at ht
  have hmix := mobile_sensor_mixed_corridor hm p R hv hvel hS hcov t ht
  refine ⟨?_, hmix.2.1, ?_, ?_⟩
  · intro x hx
    rcases zero_missed_island_of_finite_cover hmix.2.1 x hx with ⟨i, hi, hball, _⟩
    have hpos_s := hmix.1 i hi x hball
    unfold signedCoverageMargin at hpos_s
    simp only [hlab i hi, ↓reduceIte] at hpos_s
    exact ⟨hpos_s, (coverageMargin_pos_iff_strictlyCovered hm p R t x).mp hpos_s⟩
  · intro x hx
    rcases zero_missed_island_of_finite_cover hmix.2.1 x hx with ⟨i, hi, _, hdec⟩
    exact hdec.trans (hlab i hi)
  · intro i j hwalk x₁ x₂ hx₁ hx₂
    have hj := hmix.2.2.2.1 hwalk hx₁ hx₂
    have hi : i ∈ S := by
      cases hwalk with
      | refl h => exact h
      | step hadj _ => exact hadj.1
    rwa [hlab i hi] at hj

/-- **Exact `π₀` Coverage-Nerve Persistence Across the Temporal Drift Corridor.** -/
theorem mobile_sensor_pi0_nerve_persistence {m : ℕ} (hm : 0 < m)
    (p : Fin m → ℝ → E) (R : Fin m → ℝ) {v_max t₀ : ℝ} (hv : 0 < v_max)
    (hvel : ∀ (k : Fin m) (t₁ t₂ : ℝ), ‖p k t₁ - p k t₂‖ ≤ v_max * |t₁ - t₂|)
    {K : Set E} {C : BallCover E Bool I} {S : Finset I} (hS : S.Nonempty)
    (hcov : K ⊆ ⋃ i ∈ S, Metric.closedBall (C.center i) (C.radius i))
    (hsub : ∀ k ∈ S, Metric.closedBall (C.center k) (C.radius k) ⊆ K)
    (hr : ∀ k ∈ S, 0 ≤ C.radius k)
    (y : Bool) (t : ℝ)
    (ht : |t - t₀| < coverStabilityRadius (signedCoverageMargin hm p R C t₀) 1 C S hS / v_max) :
    Nonempty
      (Quot (fun a b : {k : I // k ∈ S.filter (fun j => C.label j = y)} => CoverWalk C S a.1 b.1) ≃
        Quot (PathRel (DecisionCell (coverageDecision hm p R t) y ∩ K))) ∧
    Nonempty
      (Quot (PathRel (DecisionCell (coverageDecision hm p R t) y ∩ K)) ≃
        Quot (PathRel (DecisionCell (coverageDecision hm p R t₀) y ∩ K))) ∧
    (IsPathConnected (DecisionCell (coverageDecision hm p R t) y ∩ K) ↔
      IsPathConnected (DecisionCell (coverageDecision hm p R t₀) y ∩ K)) := by
  have ht0 : |t₀ - t₀| <
      coverStabilityRadius (signedCoverageMargin hm p R C t₀) 1 C S hS / v_max := by
    rw [sub_self, abs_zero]
    exact lt_of_le_of_lt (abs_nonneg (t - t₀)) ht
  have hcert_t : IsCertifiedCover (coverageDecision hm p R t) K S C :=
    (mobile_sensor_mixed_corridor hm p R hv hvel hS hcov t ht).2.1
  have hcert_t0 : IsCertifiedCover (coverageDecision hm p R t₀) K S C :=
    (mobile_sensor_mixed_corridor hm p R hv hvel hS hcov t₀ ht0).2.1
  let e_t := certified_cover_decisionCell_pi0_equiv y hcert_t hsub hr
  let e_t0 := certified_cover_decisionCell_pi0_equiv y hcert_t0 hsub hr
  refine ⟨⟨e_t⟩, ⟨e_t.symm.trans e_t0⟩, ?_⟩
  rw [certified_cover_decisionCell_isPathConnected_iff y hcert_t hsub hr,
      certified_cover_decisionCell_isPathConnected_iff y hcert_t0 hsub hr]

/-- **Interior Coverage-Hole Birth Requires Simultaneous Morse Criticality.** -/
theorem mobile_sensor_interior_hole_birth_morse {m : ℕ} (hm : 0 < m)
    (p : Fin m → ℝ → E) (R : Fin m → ℝ) {v_max a b : ℝ} (hv : 0 ≤ v_max) (hab : a < b)
    (hvel : ∀ (k : Fin m) (t₁ t₂ : ℝ), ‖p k t₁ - p k t₂‖ ≤ v_max * |t₁ - t₂|)
    {K : Set E} (hK_comp : IsCompact K)
    (ha : ∀ x ∈ K, 0 < coverageMargin hm p R a x)
    (hb : ∃ x ∈ K, coverageMargin hm p R b x < 0)
    (hbdy : ∀ t ∈ Set.Icc a b, ∀ x ∈ frontier K, 0 < coverageMargin hm p R t x) :
    ∃ tStar ∈ Set.Ioo a b, ∃ xStar ∈ interior K,
      coverageMargin hm p R tStar xStar = 0 ∧
      (∀ t ∈ Set.Icc a tStar, ∀ x ∈ K, 0 ≤ coverageMargin hm p R t x) ∧
      (∀ L : E →L[ℝ] ℝ, HasFDerivAt (coverageMargin hm p R tStar) L xStar → L = 0) ∧
      (∀ d_t : ℝ, HasDerivAt (fun t => coverageMargin hm p R t xStar) d_t tStar → d_t ≤ 0) := by
  let M : ℝ → E → ℝ := fun t x => -(coverageMargin hm p R t x)
  have hM_cont : ContinuousOn (Function.uncurry M) (Set.Icc a b ×ˢ K) := by
    have hcont_all : Continuous (Function.uncurry M) := by
      rw [Metric.continuous_iff]
      intro q ε hε
      let C_lip : ℝ := 1 + v_max
      have hC_pos : 0 < C_lip := by linarith
      refine ⟨ε / C_lip, div_pos hε hC_pos, fun q' hq' => ?_⟩
      rw [Prod.dist_eq] at hq'
      have ht_lt : |q'.1 - q.1| < ε / C_lip := by
        simpa [Real.dist_eq] using lt_of_le_of_lt (le_max_left _ _) hq'
      have hx_lt : ‖q'.2 - q.2‖ < ε / C_lip := by
        simpa [dist_eq_norm] using lt_of_le_of_lt (le_max_right _ _) hq'
      rw [Real.dist_eq]
      have hsplit : M q'.1 q'.2 - M q.1 q.2 =
          -(coverageMargin hm p R q'.1 q'.2 - coverageMargin hm p R q'.1 q.2) -
          (coverageMargin hm p R q'.1 q.2 - coverageMargin hm p R q.1 q.2) := by
        dsimp only [M]; ring
      have hsp := coverageMargin_spatial_lipschitz hm p R q'.1 q'.2 q.2
      have htm := coverageMargin_temporal_lipschitz hm p R hvel q.2 q'.1 q.1
      have hbound : |M q'.1 q'.2 - M q.1 q.2| ≤ 1 * ‖q'.2 - q.2‖ + v_max * |q'.1 - q.1| := by
        calc |M q'.1 q'.2 - M q.1 q.2|
            = |(-(coverageMargin hm p R q'.1 q'.2 - coverageMargin hm p R q'.1 q.2)) +
                (-(coverageMargin hm p R q'.1 q.2 - coverageMargin hm p R q.1 q.2))| := by
              rw [hsplit]; ring_nf
          _ ≤ |-(coverageMargin hm p R q'.1 q'.2 - coverageMargin hm p R q'.1 q.2)| +
                |-(coverageMargin hm p R q'.1 q.2 - coverageMargin hm p R q.1 q.2)| :=
              abs_add_le _ _
          _ = |coverageMargin hm p R q'.1 q'.2 - coverageMargin hm p R q'.1 q.2| +
                |coverageMargin hm p R q'.1 q.2 - coverageMargin hm p R q.1 q.2| := by
              rw [abs_neg, abs_neg]
          _ ≤ 1 * ‖q'.2 - q.2‖ + v_max * |q'.1 - q.1| := add_le_add hsp htm
      have hstrict : 1 * ‖q'.2 - q.2‖ + v_max * |q'.1 - q.1| < C_lip * (ε / C_lip) := by
        dsimp only [C_lip]
        nlinarith [mul_le_mul_of_nonneg_left ht_lt.le hv]
      have hcancel : C_lip * (ε / C_lip) = ε := mul_div_cancel₀ ε hC_pos.ne'
      change |M q'.1 q'.2 - M q.1 q.2| < ε
      linarith
    exact hcont_all.continuousOn
  have ha' : ∀ x ∈ K, M a x < 0 := fun x hx => by dsimp only [M]; linarith [ha x hx]
  have hb' : ∃ x ∈ K, 0 < M b x := by
    rcases hb with ⟨x, hx, hneg⟩
    exact ⟨x, hx, by dsimp only [M]; linarith⟩
  have hbdy' : ∀ t ∈ Set.Icc a b, ∀ x ∈ frontier K, M t x < 0 :=
    fun t ht x hx => by dsimp only [M]; linarith [hbdy t ht x hx]
  rcases compact_island_birth_morse_criticality hab hK_comp hM_cont ha' hb' hbdy' with
    ⟨tStar, htStar, xStar, hxStar, hzero, hle, hL0, hdt0⟩
  refine ⟨tStar, htStar, xStar, hxStar, ?_, ?_, ?_, ?_⟩
  · dsimp only [M] at hzero; linarith
  · intro t ht x hx
    have h := hle t ht x hx
    dsimp only [M] at h; linarith
  · intro L hL
    have hnegL : -L = 0 := hL0 (-L) hL.neg
    exact neg_eq_zero.mp hnegL
  · intro d_t hd
    have hneg_dt : 0 ≤ -d_t := hdt0 (-d_t) hd.neg
    linarith

end CertifiedDriftCorridors

/-! ## Section 7: Untrusted-Proposer Coverage Repair & Footprint-Masked Worklist Soundness -/

section UntrustedRepairProposer

/-- Concrete footprint-local `NativeVerifier` for mobile sensor coverage at time `t₀`. -/
noncomputable def mobileSensorCoverNativeVerifier
    {X E F : Type} [NormedAddCommGroup E] [DecidableEq F] [Fintype F]
    {m : ℕ} (hm : 0 < m) (p : Fin m → ℝ → E) (R : Fin m → ℝ) (t₀ : ℝ)
    (embed : X → E)
    (fp : CoverOblig X E Bool embed → Finset F) :
    NativeVerifier (CoverOblig X E Bool embed) F X :=
  coverNativeVerifier embed
    (coverageDecision hm p R t₀)
    (fun b z => if b then coverageMargin hm p R t₀ z else -(coverageMargin hm p R t₀ z))
    (fun b z hpos => by
      cases b
      · simp only [Bool.false_eq_true, ↓reduceIte] at hpos
        exact (coverageDecision_eq_false_iff hm p R t₀ z).mpr (by linarith)
      · simp only [↓reduceIte] at hpos
        exact (coverageDecision_eq_true_iff hm p R t₀ z).mpr hpos)
    (fun _ => (1 : ℝ))
    (fun _ => zero_le_one)
    (fun _ _ => True)
    (fun _ o _ z _ => by
      cases hlab : o.targetLabel
      · simp only [Bool.false_eq_true, ↓reduceIte]
        rw [show -coverageMargin hm p R t₀ z - -coverageMargin hm p R t₀ o.center =
          -(coverageMargin hm p R t₀ z - coverageMargin hm p R t₀ o.center) by ring, abs_neg]
        exact coverageMargin_spatial_lipschitz hm p R t₀ z o.center
      · simp only [↓reduceIte]
        exact coverageMargin_spatial_lipschitz hm p R t₀ z o.center)
    fp

/-- **Unconditional Soundness of Masked-Oracle Mobile-Sensor Cover Refinement:**
For every untrusted or adversarial cover-refinement `proposer`, wrapping
`mobileSensorCoverNativeVerifier` in `maskedGuidedProblem` is unconditionally `Local` and total,
and discharged worklist runs certify every embedded atom `x ∈ o.atoms`. -/
theorem untrusted_proposer_mobile_atom_sound
    {X E F : Type} [NormedAddCommGroup E] [DecidableEq F] [Fintype F]
    {m : ℕ} (hm : 0 < m) (p : Fin m → ℝ → E) (R : Fin m → ℝ) (t₀ : ℝ)
    (embed : X → E)
    (fp : CoverOblig X E Bool embed → Finset F)
    (proposer : ExternalProposer (CoverOblig X E Bool embed) F)
    (K_facts : Finset F) (q : List (CoverOblig X E Bool embed))
    (hpend : (lrun (maskedGuidedProblem
      (mobileSensorCoverNativeVerifier hm p R t₀ embed fp) proposer) K_facts q []).2.2.1 = [])
    (hdis : ∀ e ∈ (lrun (maskedGuidedProblem
      (mobileSensorCoverNativeVerifier hm p R t₀ embed fp) proposer) K_facts q []).2.1,
      ∃ l hc, e.2 = LResult.discharged l hc) :
    Local (maskedGuidedProblem (mobileSensorCoverNativeVerifier hm p R t₀ embed fp) proposer) ∧
    (∀ K o, ¬ IsExhaust (maskedGuidedAttempt
      (mobileSensorCoverNativeVerifier hm p R t₀ embed fp) proposer K o)) ∧
    (∀ o ∈ q, ∀ x ∈ o.atoms, coverageDecision hm p R t₀ (embed x) = o.targetLabel) := by
  unfold mobileSensorCoverNativeVerifier at hpend hdis ⊢
  exact ⟨maskedGuidedProblem_local _ proposer (coverNativeVerifier_local _ _ _ _ _ _ _ _ _),
    maskedGuidedAttempt_total _ proposer (coverNativeVerifier_total _ _ _ _ _ _ _ _ _),
    masked_lrun_all_discharged_sound _ proposer K_facts q hpend hdis⟩

/-- **Computable Repair-Acceptance Gate (`acceptsRepair`):**
Accepts a proposed sensor waypoint configuration `q : Fin m → E` iff every cover ball is labeled
`true` and every cover center `c_i` enjoys static coverage margin at least `r_i + η_req`. -/
def acceptsRepair {E I : Type*} [NormedAddCommGroup E] {m : ℕ} (hm : 0 < m)
    (R : Fin m → ℝ) (C : BallCover E Bool I) (S : Finset I)
    (q : Fin m → E) (η_req : ℝ) : Prop :=
  (∀ i ∈ S, C.label i = true) ∧
  (∀ i ∈ S, C.radius i + η_req ≤ coverageMargin hm (fun k _ => q k) R 0 (C.center i))

/-- **End-to-End Untrusted Waypoint-Repair Proposer Soundness with Certified Drift Corridor:**
Any arbitrary untrusted coverage-repair oracle whose proposed configuration passes `acceptsRepair`
with `η_req > 0` yields a guaranteed hole-free configuration with certified temporal drift corridor
`|t - t₀| < η_req / v_max` and invariant `π₀` coverage-nerve topology. -/
theorem untrusted_repair_proposer_certified_sound
    {E I RepairState : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {m : ℕ} (hm : 0 < m)
    (R : Fin m → ℝ) {K : Set E} {C : BallCover E Bool I} {S : Finset I} (hS : S.Nonempty)
    (hcov : K ⊆ ⋃ i ∈ S, Metric.closedBall (C.center i) (C.radius i))
    (hsub : ∀ k ∈ S, Metric.closedBall (C.center k) (C.radius k) ⊆ K)
    (hr : ∀ k ∈ S, 0 ≤ C.radius k)
    (proposer : RepairState → (Fin m → E)) (st : RepairState)
    {η_req v_max t₀ : ℝ} (hv : 0 < v_max)
    (hacc : acceptsRepair hm R C S (proposer st) η_req)
    (p : Fin m → ℝ → E)
    (hinit : ∀ k : Fin m, p k t₀ = proposer st k)
    (hvel : ∀ (k : Fin m) (t₁ t₂ : ℝ), ‖p k t₁ - p k t₂‖ ≤ v_max * |t₁ - t₂|) :
    η_req ≤ coverStabilityRadius (fun _ => coverageMargin hm p R t₀) 1 C S hS ∧
    ∀ t : ℝ, |t - t₀| < η_req / v_max →
      (∀ x ∈ K, 0 < coverageMargin hm p R t x ∧ ∃ k : Fin m, ‖x - p k t‖ < R k) ∧
      IsCertifiedCover (coverageDecision hm p R t) K S C ∧
      Nonempty
        (Quot (PathRel (DecisionCell (coverageDecision hm p R t) true ∩ K)) ≃
          Quot (PathRel (DecisionCell (coverageDecision hm p R t₀) true ∩ K))) ∧
      (IsPathConnected (DecisionCell (coverageDecision hm p R t) true ∩ K) ↔
        IsPathConnected (DecisionCell (coverageDecision hm p R t₀) true ∩ K)) := by
  have hmargin_eq : ∀ x : E,
      coverageMargin hm p R t₀ x = coverageMargin hm (fun k _ => proposer st k) R 0 x := by
    intro x
    unfold coverageMargin
    refine Finset.sup'_congr (fin_univ_nonempty hm) rfl fun k _ => ?_
    rw [hinit k]
  have hη_le : η_req ≤ coverStabilityRadius (fun _ => coverageMargin hm p R t₀) 1 C S hS := by
    unfold coverStabilityRadius ballSlack
    rw [Finset.le_inf'_iff]
    intro i hi
    have hgi := hacc.2 i hi
    dsimp only
    rw [hmargin_eq (C.center i)]
    linarith
  have hrad_signed :
      coverStabilityRadius (signedCoverageMargin hm p R C t₀) 1 C S hS =
        coverStabilityRadius (fun _ => coverageMargin hm p R t₀) 1 C S hS := by
    unfold coverStabilityRadius ballSlack signedCoverageMargin
    refine Finset.inf'_congr hS rfl fun i hi => ?_
    simp [hacc.1 i hi]
  refine ⟨hη_le, fun t ht => ?_⟩
  have ht_corr :
      |t - t₀| < coverStabilityRadius (fun _ => coverageMargin hm p R t₀) 1 C S hS / v_max :=
    lt_of_lt_of_le ht (div_le_div_of_nonneg_right hη_le hv.le)
  have hzero := mobile_sensor_zero_hole_corridor hm p R hv hvel hS hcov hacc.1 t ht_corr
  have ht_signed :
      |t - t₀| < coverStabilityRadius (signedCoverageMargin hm p R C t₀) 1 C S hS / v_max := by
    rwa [hrad_signed]
  have hpi0 := mobile_sensor_pi0_nerve_persistence hm p R hv hvel hS hcov hsub hr true t ht_signed
  exact ⟨hzero.1, hzero.2.1, hpi0.2.1, hpi0.2.2⟩

end UntrustedRepairProposer

/-! ## Section 8: Sharp Non-Vacuous 2D Planar 2-Sensor Mobile Coverage Witness -/

section ConcretePlanarWitness

/-- Construct a planar point `(x, y)` in `EuclideanSpace ℝ (Fin 2)`. -/
noncomputable def pt2 (x y : ℝ) : EuclideanSpace ℝ (Fin 2) :=
  (EuclideanSpace.equiv (Fin 2) ℝ).symm ![x, y]

private theorem norm_pt2_sub (x₁ y₁ x₂ y₂ : ℝ) :
    ‖pt2 x₁ y₁ - pt2 x₂ y₂‖ = Real.sqrt ((x₁ - x₂) ^ 2 + (y₁ - y₂) ^ 2) := by
  rw [EuclideanSpace.norm_eq]
  simp [pt2, Fin.sum_univ_two, Real.norm_eq_abs, sq_abs]

private theorem norm_pt2_x_sub (x₁ x₂ : ℝ) :
    ‖pt2 x₁ 0 - pt2 x₂ 0‖ = |x₁ - x₂| := by
  rw [norm_pt2_sub]
  simp only [sub_self, zero_pow two_ne_zero, add_zero, Real.sqrt_sq_eq_abs]

/-- Concrete 2-sensor planar network drifting rightward at unit velocity `v_max = 1`. -/
noncomputable def witnessPos : Fin 2 → ℝ → EuclideanSpace ℝ (Fin 2)
  | ⟨0, _⟩, t => pt2 (-1 + t) 0
  | ⟨1, _⟩, t => pt2 (1 + t) 0

/-- Uniform sensing radius `R = 3` for both planar sensors. -/
def witnessRadius : Fin 2 → ℝ := fun _ => 3

/-- 2-ball certified cover of `witnessDomain` with centers `(-1, 0)`, `(1, 0)`, radii `1`. -/
noncomputable def witnessCover : BallCover (EuclideanSpace ℝ (Fin 2)) Bool (Fin 2) where
  center
    | ⟨0, _⟩ => pt2 (-1) 0
    | ⟨1, _⟩ => pt2 1 0
  radius := fun _ => 1
  label := fun _ => true

/-- Monitored compact 2D domain `K := B̄((-1, 0), 1) ∪ B̄((1, 0), 1)`. -/
def witnessDomain : Set (EuclideanSpace ℝ (Fin 2)) :=
  ⋃ i ∈ (Finset.univ : Finset (Fin 2)),
    Metric.closedBall (witnessCover.center i) (witnessCover.radius i)

/-- Exact velocity bound `‖witnessPos k t₁ - witnessPos k t₂‖ ≤ 1 * |t₁ - t₂|`. -/
theorem witnessPos_vel_bound (k : Fin 2) (t₁ t₂ : ℝ) :
    ‖witnessPos k t₁ - witnessPos k t₂‖ ≤ 1 * |t₁ - t₂| := by
  fin_cases k
  · simp only [witnessPos, norm_pt2_x_sub, one_mul]
    rw [show (-1 + t₁) - (-1 + t₂) = t₁ - t₂ by ring]
  · simp only [witnessPos, norm_pt2_x_sub, one_mul]
    rw [show (1 + t₁) - (1 + t₂) = t₁ - t₂ by ring]

/-- **Sharp Non-Vacuous 2D 2-Sensor Mobile Coverage Corridor & Exact Breakdown Witness:**
Certifies `η*(0) = 2`, hole-free path-connected coverage across `|t| < 2`, and exact sharpness
(a coverage hole at `pt2 (-2) 0 ∈ witnessDomain` for every `t > 2`). -/
theorem witness_2sensor_planar_corridor_exact_and_sharp :
    let hm : 0 < 2 := by decide
    let S : Finset (Fin 2) := Finset.univ
    let hS : S.Nonempty := Finset.univ_nonempty
    coverStabilityRadius (fun _ => coverageMargin hm witnessPos witnessRadius 0) 1 witnessCover S hS = 2 ∧
    (∀ t : ℝ, |t| < 2 →
      (∀ x ∈ witnessDomain,
        0 < coverageMargin hm witnessPos witnessRadius t x ∧
        ∃ k : Fin 2, ‖x - witnessPos k t‖ < witnessRadius k) ∧
      IsPathConnected
        (DecisionCell (coverageDecision hm witnessPos witnessRadius t) true ∩ witnessDomain)) ∧
    (∀ t : ℝ, 2 < t →
      pt2 (-2) 0 ∈ witnessDomain ∧
      coverageMargin hm witnessPos witnessRadius t (pt2 (-2) 0) < 0 ∧
      coverageDecision hm witnessPos witnessRadius t (pt2 (-2) 0) = false) := by
  intro hm S hS
  have hsup2 : ∀ f : Fin 2 → ℝ,
      (Finset.univ : Finset (Fin 2)).sup' (fin_univ_nonempty hm) f = max (f 0) (f 1) := fun f =>
    le_antisymm
      (Finset.sup'_le _ _ fun i _ => by fin_cases i <;> [exact le_max_left _ _; exact le_max_right _ _])
      (max_le (Finset.le_sup' f (Finset.mem_univ 0)) (Finset.le_sup' f (Finset.mem_univ 1)))
  have hinf2 : ∀ f : Fin 2 → ℝ,
      S.inf' hS f = min (f 0) (f 1) := fun f =>
    le_antisymm
      (le_min (Finset.inf'_le f (Finset.mem_univ 0)) (Finset.inf'_le f (Finset.mem_univ 1)))
      (Finset.le_inf' _ _ fun i _ => by fin_cases i <;> [exact min_le_left _ _; exact min_le_right _ _])
  have hM0 : coverageMargin hm witnessPos witnessRadius 0 (witnessCover.center 0) = 3 := by
    unfold coverageMargin
    rw [hsup2]
    change max (3 - ‖pt2 (-1) 0 - pt2 (-1 + 0) 0‖) (3 - ‖pt2 (-1) 0 - pt2 (1 + 0) 0‖) = 3
    rw [norm_pt2_x_sub, norm_pt2_x_sub]
    norm_num
  have hM1 : coverageMargin hm witnessPos witnessRadius 0 (witnessCover.center 1) = 3 := by
    unfold coverageMargin
    rw [hsup2]
    change max (3 - ‖pt2 1 0 - pt2 (-1 + 0) 0‖) (3 - ‖pt2 1 0 - pt2 (1 + 0) 0‖) = 3
    rw [norm_pt2_x_sub, norm_pt2_x_sub]
    norm_num
  have hη : coverStabilityRadius (fun _ => coverageMargin hm witnessPos witnessRadius 0) 1
      witnessCover S hS = 2 := by
    unfold coverStabilityRadius ballSlack
    rw [hinf2]
    dsimp only
    rw [hM0, hM1]
    change min (3 - 1 * 1) (3 - 1 * 1) = 2
    norm_num
  have hcov : witnessDomain ⊆ ⋃ i ∈ S, Metric.closedBall (witnessCover.center i) (witnessCover.radius i) :=
    Set.Subset.rfl
  have hsub : ∀ k ∈ S, Metric.closedBall (witnessCover.center k) (witnessCover.radius k) ⊆ witnessDomain :=
    fun k hk x hx => Set.mem_biUnion hk hx
  have hr : ∀ k ∈ S, 0 ≤ witnessCover.radius k := fun _ _ => by norm_num [witnessCover]
  have hlab : ∀ i ∈ S, witnessCover.label i = true := fun _ _ => rfl
  have hadj01 : OverlapAdj witnessCover S 0 1 := by
    refine overlapAdj_of_dist_le_sum_radii (Finset.mem_univ 0) (Finset.mem_univ 1) rfl
      (by norm_num [witnessCover]) (by norm_num [witnessCover]) ?_
    change ‖pt2 (-1) 0 - pt2 1 0‖ ≤ 1 + 1
    rw [norm_pt2_x_sub]
    norm_num
  have hwalk_all : ∀ i ∈ S.filter (fun m => witnessCover.label m = true),
      ∀ j ∈ S.filter (fun m => witnessCover.label m = true), CoverWalk witnessCover S i j := by
    intro i _ j _
    fin_cases i <;> fin_cases j
    · exact CoverWalk.refl (Finset.mem_univ 0)
    · exact CoverWalk.step hadj01 (CoverWalk.refl (Finset.mem_univ 1))
    · exact CoverWalk.step (overlapAdj_symm hadj01) (CoverWalk.refl (Finset.mem_univ 0))
    · exact CoverWalk.refl (Finset.mem_univ 1)
  refine ⟨hη, ?_, ?_⟩
  · intro t ht
    have ht' : |t - 0| <
        coverStabilityRadius (fun _ => coverageMargin hm witnessPos witnessRadius 0) 1
          witnessCover S hS / 1 := by
      rw [hη, sub_zero, div_one]
      exact ht
    have hcorr := mobile_sensor_zero_hole_corridor hm witnessPos witnessRadius
      (v_max := 1) (t₀ := 0) zero_lt_one witnessPos_vel_bound hS hcov hlab t ht'
    have hpc : IsPathConnected
        (DecisionCell (coverageDecision hm witnessPos witnessRadius t) true ∩ witnessDomain) := by
      rw [certified_cover_decisionCell_isPathConnected_iff true hcorr.2.1 hsub hr]
      exact ⟨⟨0, Finset.mem_filter.mpr ⟨Finset.mem_univ 0, rfl⟩⟩, hwalk_all⟩
    exact ⟨hcorr.1, hpc⟩
  · intro t ht
    have hmem : pt2 (-2) 0 ∈ witnessDomain := by
      refine Set.mem_biUnion (Finset.mem_univ (0 : Fin 2)) ?_
      rw [Metric.mem_closedBall, dist_eq_norm]
      change ‖pt2 (-2) 0 - pt2 (-1) 0‖ ≤ 1
      rw [norm_pt2_x_sub]
      norm_num
    have hneg : coverageMargin hm witnessPos witnessRadius t (pt2 (-2) 0) < 0 := by
      unfold coverageMargin
      rw [hsup2]
      change max (3 - ‖pt2 (-2) 0 - pt2 (-1 + t) 0‖) (3 - ‖pt2 (-2) 0 - pt2 (1 + t) 0‖) < 0
      rw [norm_pt2_x_sub, norm_pt2_x_sub]
      have h1 : |(-2 : ℝ) - (-1 + t)| = t + 1 := by
        rw [show (-2 : ℝ) - (-1 + t) = -(t + 1) by ring, abs_neg, abs_of_pos (by linarith)]
      have h2 : |(-2 : ℝ) - (1 + t)| = t + 3 := by
        rw [show (-2 : ℝ) - (1 + t) = -(t + 3) by ring, abs_neg, abs_of_pos (by linarith)]
      rw [h1, h2]
      exact max_lt (by linarith) (by linarith)
    exact ⟨hmem, hneg, (coverageDecision_eq_false_iff hm witnessPos witnessRadius t (pt2 (-2) 0)).mpr hneg.le⟩

end ConcretePlanarWitness

end StandaloneProofs.CrossFieldBridges.POMDPQuantitativeOpacityAndMobileSensorCorridors
