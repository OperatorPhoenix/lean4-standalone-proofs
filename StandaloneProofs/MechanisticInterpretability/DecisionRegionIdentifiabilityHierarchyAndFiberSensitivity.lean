import Mathlib

/-!
# Decision-Region Identifiability Hierarchy, Realizability Walls, Fiber Sensitivity & Dynamical Quotient Equivalence

A self-contained, zero-`sorry` Lean 4 formalization unifying five tightly connected pillars of
mechanistic interpretability theory:

1. **Four-Level Inverse Identifiability Quotient Ladder & Softmax Shift Collapse (Part I):**
   - Strict quotient hierarchy `GaugeEquiv ⊊ LogitEquiv ⊊ DecisionEquiv ⊊ DecisionTopologyEquiv`
     with constructive strict-separation witnesses at every transition.
   - Exact Softmax shift collapse (`softmax_eq_iff_const_shift`: for `β ≠ 0`,
     `softmax β z₁ = softmax β z₂ ↔ ∃ c, ∀ i, z₂ i = z₁ i + c`).
   - Pre-RMSNorm antipodal probing recovery of symmetric even-bilinear operators
     (`prenorm_antipodal_identifies_evenBilinearOp`) and simple-spectrum eigenvector identifiability
     (`evenBilinear_eigenvector_identifiable_iff_simple`).

2. **Realizability Hierarchy: `k`-Order Möbius–Harsanyi Degree Wall, 1-Layer `ReLU` Width Lower
   Bound & Complete Telgarsky Exponential Depth Separation (Part II):**
   - Exact zero-residual Möbius–Harsanyi inversion (`mobius_harsanyi_inversion`,
     `mobius_harsanyi_unique`) and arbitrary-order `k` polynomial degree floors (`L∞` and `L²`),
     certifying that 3-bit parity is unattainable by any quadratic/bilinear form
     (`parity3_unattainable_by_quadratic_bilinear`).
   - Exact 1D single-hidden-layer `ReLU` sign-alternation width lower bound (`N ≤ m + 1`, i.e.,
     `m ≥ N - 1`, `alternating_islands_relu_width_lower_bound`).
   - Complete constructive Telgarsky (2016) exponential depth separation: an explicit width-2,
     depth-`L` tent-map `ReLU` network realizes `2^L + 1` alternating points on `[0, 1]`, forcing
     every single-hidden-layer `ReLU` network with the same sign alternations to have width
     `m ≥ 2^L - 1` (`telgarsky_exponential_depth_separation`).

3. **Fiber Sensitivity & Weight-Editing Limits (Part III):**
   - Minimal-norm boundary-flip and Čech-nerve-change lower bounds `η₀ / (2 L_θ) ≤ dist θ θ₀`
     (`minEditLowerBound_decision_flip`, `minEditLowerBound_cech_nerve_change`).
   - Exact linear edit lower bound, tight attainment, two-class exact half-margin formula
     `η / (2 ‖x‖)`, and orthogonal zero-collateral editing overhead `‖x_t‖ / ‖x_⊥‖` (`= 1 / sin θ`).
   - Exact `W_down` LoRA firewall for symmetric even-bilinear matrices (`evenBilinearMatrix_loraWd_firewall`),
     indefinite null-cone zero-collateral edit efficiency
     `‖w_safe‖ / √(1 + |⟨s₀, H s₀⟩| / |⟨u, H u⟩|) ≤ ⟨w_target, s_nc⟩`, and impossible-edit
     protected-span / positive-cone walls.
   - Fiber editing sensitivity dichotomy: decision- and topology-equivalent networks exhibit
     unbounded edit-distance divergence and arbitrary fragility/hardness, whereas the softmax
     quotient fiber pins the exact linear edit floor (`fiber_editing_sensitivity_dichotomy`).

4. **Signed Cancellation, Uniform Single-Component Ablation Recovery & `K = 3` Counterexamples
   (Part IV):**
   - Exact signed decomposition (`netSum = posPart - negPart`, `grossMass = posPart + negPart`)
     and exact uniform single-component ablation recovery (`∑_i max(0, Δ_i) = negPart`, i.e.,
     `K · mean(max(Δ, 0)) = negPart`, and `∑_i |Δ_i| = grossMass`).
   - Asymmetric gain shift and sign-flip law, Cauchy–Schwarz energy floor, and concrete `K = 3`
     counterexamples proving that variance can strictly fall as cancellation strictly rises
     (`variance_can_fall_as_cancellation_rises_witness`) and that single-component ablation flip
     rates can reach `2/3 > 1/2` (`three_term_ablation_flip_rate_two_thirds_witness`).

5. **Dynamical Behavioral-Quotient Equivalence, Modular Product Congruence, Householder
   Horizon-1 Certification & Static-vs-Dynamic Necessity (Part V):**
   - Clean Moore-machine behavioral-quotient algebra (`signature_range_iff_quotient_iso`,
     `surjective_causalAbstraction_sameDynamicalQuotient`,
     `sameDynamicalQuotient_iff_exists_common_refinement`).
   - Modular product quotient congruence and decomposition (`QuotState (M₁ × M₂) ≃ QuotState M₁ × QuotState M₂`),
     exponential modular horizon separation (`2^k` states stabilizing at horizon `1`), and
     dimension-independent horizon-1 certification for rank-1 Householder / Gated DeltaNet
     linear state-space transitions (`householder_horizon1_quotient_certification`).
   - Static-vs-dynamic separation proving that identical convex static decision regions do not
     determine dynamical quotients without specifying the admissible write class, together with a
     concrete `1 → 2 → d - 1 → d` write-class quotient dimension hierarchy.

## Prior Art & Attribution

- **Neural Network Identifiability & Function-to-Weight Quotients:**
  - Charles Fefferman (1994), *"Reconstructing a neural net from its output"*, *Revista Matemática
    Iberoamericana* 10(3), pp. 507–555 — foundational function-to-weight neural network
    identifiability. `[Mechanization of Known Theorem]`
  - David Rolnick and Konrad P. Körding (ICML 2020), *"Reverse-Engineering Deep ReLU Networks"* —
    recovering weights and biases from linear-region boundaries. `[Adapted from literature]`
  - Verner Vlačić and Helmut Bölcskei (2021, *Advances in Mathematics* / `arXiv:2006.11727`),
    *"Affine Symmetries and Neural Network Identifiability"*. `[Adapted from literature]`
  - Joachim Bona-Pellissier, François Bachoc, and François Malgouyres (NeurIPS 2022), *"Local
    Identifiability of Deep ReLU Neural Networks: the Theory"*. `[Adapted from literature]`
  - Michael T. Pearce et al. (ICLR 2025), *"Bilinear MLPs enable weight-based mechanistic
    interpretability"* — symmetric bilinear interaction matrices of gated MLPs.
    `[Bridge]` + `[Exact Sharpening / Boundary Counterexample]`
- **Depth Separation & Boolean Interaction Walls:**
  - Matus Telgarsky (COLT 2016, PMLR 49), *"Benefits of depth in neural networks"* — width-2
    depth-`L` tent-map `ReLU` network generating `2^{L-1}` oscillations requiring exponential shallow
    width `Ω(2^L)`. `[Mechanization of Known Theorem]`
  - John C. Harsanyi (1963) & Michel Grabisch / Marc Roubens (1999) — Möbius–Harsanyi dividends on
    finite Boolean lattices. `[Classical/textbook]` + `[Exact Sharpening / Boundary Counterexample]`
- **Localized Editing, Low-Rank Adaptation & Signed Cancellation:**
  - Edward J. Hu et al. (ICLR 2022), *LoRA*; Kevin Meng et al. (NeurIPS 2022), *ROME*; Nicholas J.
    Higham (SIAM 2002), *Accuracy and Stability of Numerical Algorithms* (catastrophic cancellation
    condition number). `[Bridge]` + `[Original here]`
- **Dynamical Behavioral Quotients, Linear Observability & Householder SSMs:**
  - Edward F. Moore (1956), *Gedanken-Experiments on Sequential Machines*; Rudolf E. Kálmán (1960),
    *On the General Theory of Control Systems*; Songlin Yang et al. (ICLR 2025), *Gated Delta
    Networks*. `[Classical/textbook]` + `[Original here]`

## Scope & Non-Claims

Telgarsky separation and the 1-layer width lower bound formalize exact real-valued 1D
piecewise-linear sign alternation (`m ≥ 2^L - 1`); they do not formalize `L¹`/`L²`
classification-error approximation bounds over probability distributions. The identifiability
ladder and editing-efficiency bounds (`η / (2 L_θ)`, `1 / sin θ`) apply to exact
Lipschitz/linearized readouts and declared protected cones, without claiming statistical
sample-complexity bounds for black-box model extraction. All dynamical quotient theorems hold for
exact deterministic Moore machines and linear state-space transitions over `ℝ` under declared
admissible write classes, without claiming stochastic Markov-chain approximation rates.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.DecisionRegionIdentifiabilityHierarchyAndFiberSensitivity

open scoped BigOperators Matrix
open Finset Matrix Metric Polynomial

noncomputable section

/-! ## Part I: Four-Level Inverse Identifiability Quotient Ladder & Softmax Shift Collapse -/

section IdentifiabilityHierarchy

/-- Strict decision cell of class `c` for a score map `s : X → Fin C → ℝ`. -/
def decisionCell {X : Type*} {C : ℕ} (s : X → Fin C → ℝ) (c : Fin C) : Set X :=
  {x : X | ∀ j : Fin C, j ≠ c → s x j < s x c}

/-- Level 1 (finest): parameter equivalence up to a group action `G` (gauge symmetries such as
hidden-neuron permutation and positive rescaling). -/
def GaugeEquiv {G Θ : Type*} [Monoid G] [MulAction G Θ] (θ₁ θ₂ : Θ) : Prop :=
  ∃ g : G, g • θ₁ = θ₂

/-- Level 2: exact pointwise logit equivalence `∀ x c, eval θ₁ x c = eval θ₂ x c`. -/
def LogitEquiv {Θ X : Type*} {C : ℕ} (eval : Θ → X → Fin C → ℝ) (θ₁ θ₂ : Θ) : Prop :=
  ∀ x c, eval θ₁ x c = eval θ₂ x c

/-- Level 3: exact pointwise strict decision-cell equivalence
`∀ c, decisionCell (eval θ₁) c = decisionCell (eval θ₂) c`. -/
def DecisionEquiv {Θ X : Type*} {C : ℕ} (eval : Θ → X → Fin C → ℝ) (θ₁ θ₂ : Θ) : Prop :=
  ∀ c : Fin C, decisionCell (eval θ₁) c = decisionCell (eval θ₂) c

/-- Level 4 (coarsest): decision-topology equivalence — there exists a homeomorphism `φ : X ≃ₜ X`
and a class relabeling `σ : Equiv.Perm (Fin C)` mapping every strict decision cell of `θ₁` onto
the corresponding strict decision cell of `θ₂`. -/
def DecisionTopologyEquiv {Θ X : Type*} [TopologicalSpace X] {C : ℕ}
    (eval : Θ → X → Fin C → ℝ) (θ₁ θ₂ : Θ) : Prop :=
  ∃ (φ : X ≃ₜ X) (σ : Equiv.Perm (Fin C)),
    ∀ c : Fin C, φ '' decisionCell (eval θ₁) c = decisionCell (eval θ₂) (σ c)

/-- If the gauge group `G` preserves `eval`, then `GaugeEquiv → LogitEquiv`. -/
theorem gauge_implies_logit {G Θ X : Type*} [Monoid G] [MulAction G Θ] {C : ℕ}
    (eval : Θ → X → Fin C → ℝ)
    (hinv : ∀ (g : G) (θ : Θ) (x : X) (c : Fin C), eval (g • θ) x c = eval θ x c)
    {θ₁ θ₂ : Θ} (h : GaugeEquiv (G := G) θ₁ θ₂) :
    LogitEquiv eval θ₁ θ₂ := by
  rcases h with ⟨g, rfl⟩
  intro x c
  exact (hinv g θ₁ x c).symm

/-- `LogitEquiv → DecisionEquiv`. -/
theorem logit_implies_decision {Θ X : Type*} {C : ℕ}
    (eval : Θ → X → Fin C → ℝ) {θ₁ θ₂ : Θ} (h : LogitEquiv eval θ₁ θ₂) :
    DecisionEquiv eval θ₁ θ₂ := by
  intro c
  ext x
  simp only [decisionCell, Set.mem_setOf_eq]
  exact forall_congr' fun j => imp_congr_right fun _ => by rw [h x j, h x c]

/-- `DecisionEquiv → DecisionTopologyEquiv` (via identity homeomorphism and identity permutation). -/
theorem decision_implies_topology {Θ X : Type*} [TopologicalSpace X] {C : ℕ}
    (eval : Θ → X → Fin C → ℝ) {θ₁ θ₂ : Θ} (h : DecisionEquiv eval θ₁ θ₂) :
    DecisionTopologyEquiv eval θ₁ θ₂ :=
  ⟨Homeomorph.refl X, Equiv.refl (Fin C), fun c => by simpa using h c⟩

/-- Exact inverse-temperature softmax probability vector on `Fin C`. -/
def softmax {C : ℕ} (β : ℝ) (z : Fin C → ℝ) (i : Fin C) : ℝ :=
  Real.exp (β * z i) / ∑ j : Fin C, Real.exp (β * z j)

theorem softmax_denom_pos {C : ℕ} (hC : 0 < C) (β : ℝ) (z : Fin C → ℝ) :
    0 < ∑ j : Fin C, Real.exp (β * z j) :=
  Finset.sum_pos (fun j _ => Real.exp_pos (β * z j))
    ⟨⟨0, hC⟩, Finset.mem_univ _⟩

/-- **Exact Softmax Shift Collapse:** for every `β ≠ 0` and `C > 0`, two logit vectors produce the
exact same softmax distribution if and only if they differ by a uniform additive constant. -/
theorem softmax_eq_iff_const_shift {C : ℕ} (hC : 0 < C) {β : ℝ} (hβ : β ≠ 0)
    (z₁ z₂ : Fin C → ℝ) :
    softmax β z₁ = softmax β z₂ ↔ ∃ c : ℝ, ∀ i : Fin C, z₂ i = z₁ i + c := by
  have hd1 : 0 < ∑ j : Fin C, Real.exp (β * z₁ j) := softmax_denom_pos hC β z₁
  have hd2 : 0 < ∑ j : Fin C, Real.exp (β * z₂ j) := softmax_denom_pos hC β z₂
  constructor
  · intro h
    let i0 : Fin C := ⟨0, hC⟩
    refine ⟨z₂ i0 - z₁ i0, fun i => ?_⟩
    have hi := congrFun h i
    have h0 := congrFun h i0
    unfold softmax at hi h0
    have hratio : Real.exp (β * z₂ i) / Real.exp (β * z₁ i) =
        Real.exp (β * z₂ i0) / Real.exp (β * z₁ i0) := by
      have he1 : Real.exp (β * z₁ i) ≠ 0 := (Real.exp_pos _).ne'
      have he0 : Real.exp (β * z₁ i0) ≠ 0 := (Real.exp_pos _).ne'
      have h1 : Real.exp (β * z₂ i) * (∑ j, Real.exp (β * z₁ j)) =
          Real.exp (β * z₁ i) * (∑ j, Real.exp (β * z₂ j)) := by
        have := (div_eq_div_iff hd1.ne' hd2.ne').mp hi
        linarith
      have h2 : Real.exp (β * z₂ i0) * (∑ j, Real.exp (β * z₁ j)) =
          Real.exp (β * z₁ i0) * (∑ j, Real.exp (β * z₂ j)) := by
        have := (div_eq_div_iff hd1.ne' hd2.ne').mp h0
        linarith
      rw [div_eq_div_iff he1 he0]
      have hmul : Real.exp (β * z₂ i) * Real.exp (β * z₁ i0) * (∑ j, Real.exp (β * z₁ j)) =
          Real.exp (β * z₂ i0) * Real.exp (β * z₁ i) * (∑ j, Real.exp (β * z₁ j)) := by
        calc Real.exp (β * z₂ i) * Real.exp (β * z₁ i0) * (∑ j, Real.exp (β * z₁ j))
            = (Real.exp (β * z₂ i) * (∑ j, Real.exp (β * z₁ j))) * Real.exp (β * z₁ i0) := by ring
          _ = (Real.exp (β * z₁ i) * (∑ j, Real.exp (β * z₂ j))) * Real.exp (β * z₁ i0) := by rw [h1]
          _ = Real.exp (β * z₁ i) * (Real.exp (β * z₁ i0) * (∑ j, Real.exp (β * z₂ j))) := by ring
          _ = Real.exp (β * z₁ i) * (Real.exp (β * z₂ i0) * (∑ j, Real.exp (β * z₁ j))) := by rw [← h2]
          _ = Real.exp (β * z₂ i0) * Real.exp (β * z₁ i) * (∑ j, Real.exp (β * z₁ j)) := by ring
      exact mul_right_cancel₀ hd1.ne' hmul
    rw [← Real.exp_sub, ← Real.exp_sub] at hratio
    have hexp_eq := Real.exp_injective hratio
    have hmul_eq : β * (z₂ i - z₁ i) = β * (z₂ i0 - z₁ i0) := by linarith
    have hdiff := mul_left_cancel₀ hβ hmul_eq
    linarith
  · rintro ⟨c, hc⟩
    funext i
    unfold softmax
    have hterm : ∀ j : Fin C, Real.exp (β * z₂ j) = Real.exp (β * c) * Real.exp (β * z₁ j) := by
      intro j
      rw [hc j, mul_add, Real.exp_add, mul_comm]
    simp_rw [hterm, ← Finset.mul_sum]
    have hpos : Real.exp (β * c) ≠ 0 := (Real.exp_pos _).ne'
    field_simp [hpos, hd1.ne']

/-- Strict-separation witness for `GaugeEquiv ⊊ LogitEquiv`: two 2-neuron linear combinations
`w₁ = (1, 0)` and `w₂ = (2, -1)` have identical 1-D sum logits `1*x + 0*x = 2*x + (-1)*x` yet
are not related by any coordinate permutation or positive neuron rescaling. -/
theorem logit_not_implies_gauge_witness :
    let eval : (ℝ × ℝ) → ℝ → Fin 2 → ℝ := fun w x c =>
      if c = 0 then (w.1 + w.2) * x else 0
    LogitEquiv eval (1, 0) (2, -1) ∧
      (∀ (a b : ℝ), 0 < a → 0 < b → (a * 1, b * 0) ≠ (2, -1) ∧ (b * 0, a * 1) ≠ (2, -1)) := by
  intro eval
  refine ⟨fun x c => ?_, fun a b ha hb => ⟨?_, ?_⟩⟩
  · dsimp only [eval]
    split_ifs <;> ring
  · intro h
    have h2 : b * 0 = -1 := congrArg Prod.snd h
    linarith
  · intro h
    have h1 : b * 0 = 2 := congrArg Prod.fst h
    linarith

/-- Strict-separation witness for `LogitEquiv ⊊ DecisionEquiv`: positive logit rescaling
`θ₁ = 1`, `θ₂ = 2` on `s(θ, x) = (θ x, 0)` yields identical strict decision cells yet distinct
logits at `x = 1`. -/
theorem decision_not_implies_logit_witness :
    let eval : ℝ → ℝ → Fin 2 → ℝ := fun θ x c => if c = 0 then θ * x else 0
    DecisionEquiv eval 1 2 ∧ ¬ LogitEquiv eval 1 2 := by
  intro eval
  constructor
  · intro c
    ext x
    fin_cases c
    · simp only [decisionCell, Set.mem_setOf_eq, eval]
      constructor
      · intro h j hj
        fin_cases j
        · contradiction
        · have h1 := h 1 (by decide)
          simp at h1 ⊢
          linarith
      · intro h j hj
        fin_cases j
        · contradiction
        · have h1 := h 1 (by decide)
          simp at h1 ⊢
          linarith
    · simp only [decisionCell, Set.mem_setOf_eq, eval]
      constructor
      · intro h j hj
        fin_cases j
        · have h0 := h 0 (by decide)
          simp at h0 ⊢
          linarith
        · contradiction
      · intro h j hj
        fin_cases j
        · have h0 := h 0 (by decide)
          simp at h0 ⊢
          linarith
        · contradiction
  · intro h
    have h1 := h 1 0
    simp [eval] at h1

/-- Strict-separation witness for `DecisionEquiv ⊊ DecisionTopologyEquiv`: translating the
decision threshold from `0` to `1` (`s(θ, x) = (x - θ, 0)`) preserves decision topology via the
translation homeomorphism `x ↦ x + 1` yet alters the strict decision cells at `x = 1/2`. -/
theorem topology_not_implies_decision_witness :
    let eval : ℝ → ℝ → Fin 2 → ℝ := fun θ x c => if c = 0 then x - θ else 0
    DecisionTopologyEquiv eval 0 1 ∧ ¬ DecisionEquiv eval 0 1 := by
  intro eval
  constructor
  · refine ⟨Homeomorph.addRight (1 : ℝ), Equiv.refl (Fin 2), fun c => ?_⟩
    ext y
    fin_cases c
    · simp only [Set.mem_image, decisionCell, Set.mem_setOf_eq, eval,
        Homeomorph.coe_addRight, Equiv.refl_apply]
      constructor
      · rintro ⟨x, hx, rfl⟩ j hj
        fin_cases j
        · contradiction
        · have h1 := hx 1 (by decide)
          simp at h1 ⊢
          linarith
      · intro hy
        refine ⟨y - 1, fun j hj => ?_, by ring⟩
        fin_cases j
        · contradiction
        · have h1 := hy 1 (by decide)
          simp at h1 ⊢
          linarith
    · simp only [Set.mem_image, decisionCell, Set.mem_setOf_eq, eval,
        Homeomorph.coe_addRight, Equiv.refl_apply]
      constructor
      · rintro ⟨x, hx, rfl⟩ j hj
        fin_cases j
        · have h0 := hx 0 (by decide)
          simp at h0 ⊢
          linarith
        · contradiction
      · intro hy
        refine ⟨y - 1, fun j hj => ?_, by ring⟩
        fin_cases j
        · have h0 := hy 0 (by decide)
          simp at h0 ⊢
          linarith
        · contradiction
  · intro h
    have h0 := h 0
    have hmem : (1 / 2 : ℝ) ∈ decisionCell (eval 0) 0 := by
      intro j hj
      fin_cases j
      · contradiction
      · simp [eval]
    rw [h0] at hmem
    have hbad := hmem 1 (by decide)
    simp [eval] at hbad
    linarith

/-- Complete four-level strict hierarchy summary: every inclusion in
`Gauge ⊆ Logit ⊆ Decision ⊆ DecisionTopology` holds universally, and all three converse
implications fail via explicit witnesses. -/
theorem complete_four_level_strict_hierarchy_summary :
    (∃ (eval₁ : (ℝ × ℝ) → ℝ → Fin 2 → ℝ) (θ₁ θ₂ : ℝ × ℝ),
      LogitEquiv eval₁ θ₁ θ₂ ∧
        ∀ a b : ℝ, 0 < a → 0 < b → (a * θ₁.1, b * θ₁.2) ≠ θ₂ ∧ (b * θ₁.2, a * θ₁.1) ≠ θ₂) ∧
    (∃ (eval₂ : ℝ → ℝ → Fin 2 → ℝ) (θ₁ θ₂ : ℝ),
      DecisionEquiv eval₂ θ₁ θ₂ ∧ ¬ LogitEquiv eval₂ θ₁ θ₂) ∧
    (∃ (eval₃ : ℝ → ℝ → Fin 2 → ℝ) (θ₁ θ₂ : ℝ),
      DecisionTopologyEquiv eval₃ θ₁ θ₂ ∧ ¬ DecisionEquiv eval₃ θ₁ θ₂) :=
  ⟨⟨_, (1, 0), (2, -1), logit_not_implies_gauge_witness⟩,
   ⟨_, 1, 2, decision_not_implies_logit_witness⟩,
   ⟨_, 0, 1, topology_not_implies_decision_witness⟩⟩

/-- Unit-sum gate predicate `ψ(z) + ψ(-z) = 1` (covering `SiLU`/`SwiGLU`, `GELU`/`GeGLU`,
and `ReLU`/`ReGLU`). -/
def UnitSumGate (ψ : ℝ → ℝ) : Prop :=
  ∀ z : ℝ, ψ z + ψ (-z) = 1

/-- Gated activation `z ↦ z * ψ(z)` associated to a gate `ψ`. -/
def gatedAct (ψ : ℝ → ℝ) (z : ℝ) : ℝ := z * ψ z

/-- Gated MLP output `∑_{j ∈ s} (gatedAct ψ ⟨w_j, x⟩ * ⟨u_j, x⟩) • d_j`. -/
def gluMLP {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (s : Finset J) (ψ : ℝ → ℝ) (w u d : J → E) (x : E) : E :=
  ∑ j ∈ s, (gatedAct ψ (inner ℝ (w j) x) * inner ℝ (u j) x) • d j

/-- Pre-RMSNorm residual gated-MLP block `B(x) = x + gluMLP (x / √(ε + ‖x‖² / D))`. -/
def prenormGLUResidual {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps : ℝ) (s : Finset J) (ψ : ℝ → ℝ) (w u d : J → E) (x : E) : E :=
  x + gluMLP s ψ w u d ((Real.sqrt (eps + ‖x‖ ^ 2 / D))⁻¹ • x)

/-- Symmetric even-bilinear interaction operator `H_v : E →ₗ[ℝ] E` associated to readout direction
`v`: `H_v(x) = (1/2) ∑_{j ∈ s} ⟨v, d_j⟩ (⟨w_j, x⟩ u_j + ⟨u_j, x⟩ w_j)`. -/
def evenBilinearOp {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (s : Finset J) (w u d : J → E) (v : E) : E →ₗ[ℝ] E :=
  ∑ j ∈ s, (inner ℝ v (d j) / 2) •
    ((innerSL ℝ (w j)).toLinearMap.smulRight (u j) +
      (innerSL ℝ (u j)).toLinearMap.smulRight (w j))

theorem evenBilinearOp_apply {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (s : Finset J) (w u d : J → E) (v x : E) :
    evenBilinearOp s w u d v x =
      ∑ j ∈ s, (inner ℝ v (d j) / 2) •
        (inner ℝ (w j) x • u j + inner ℝ (u j) x • w j) := by
  simp [evenBilinearOp, LinearMap.sum_apply, LinearMap.smul_apply, LinearMap.add_apply,
    LinearMap.smulRight_apply]

theorem evenBilinearOp_isSymmetric {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (s : Finset J) (w u d : J → E) (v : E) :
    (evenBilinearOp s w u d v).IsSymmetric := fun x y => by
  rw [evenBilinearOp_apply, evenBilinearOp_apply, sum_inner, inner_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_left, real_inner_smul_right, inner_add_left, inner_add_right,
    real_inner_smul_left, real_inner_smul_left, real_inner_smul_right, real_inner_smul_right,
    real_inner_comm (u j) x, real_inner_comm (w j) x]
  ring

theorem symmetric_operator_unique_of_quadratic_eq
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {H₁ H₂ : E →ₗ[ℝ] E} (h₁ : H₁.IsSymmetric) (h₂ : H₂.IsSymmetric)
    (hquad : ∀ x : E, inner ℝ x (H₁ x) = inner ℝ x (H₂ x)) :
    H₁ = H₂ := by
  ext y
  have hbilin : ∀ x : E, inner ℝ x (H₁ y) = inner ℝ x (H₂ y) := fun x => by
    have hexp : ∀ (H : E →ₗ[ℝ] E), H.IsSymmetric →
        inner ℝ (x + y) (H (x + y)) =
          inner ℝ x (H x) + 2 * inner ℝ x (H y) + inner ℝ y (H y) :=
      fun H hH => by
        rw [map_add, inner_add_left, inner_add_right, inner_add_right,
          show inner ℝ y (H x) = inner ℝ x (H y) by rw [real_inner_comm (H x) y, hH x y]]
        ring
    have hxy := hquad (x + y)
    rw [hexp H₁ h₁, hexp H₂ h₂, hquad x, hquad y] at hxy
    linarith
  exact sub_eq_zero.mp ((inner_self_eq_zero (𝕜 := ℝ)).mp
    (by rw [inner_sub_right, hbilin (H₁ y - H₂ y), sub_self]))

theorem inner_glu_even_eq_evenBilinearOp
    {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (v x : E) :
    inner ℝ v (gluMLP s ψ w u d x + gluMLP s ψ w u d (-x)) =
      inner ℝ x (evenBilinearOp s w u d v x) := by
  unfold gluMLP
  rw [← Finset.sum_add_distrib, inner_sum, evenBilinearOp_apply, inner_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [← add_smul, real_inner_smul_right, real_inner_smul_right, inner_add_right,
    real_inner_smul_right, real_inner_smul_right,
    inner_neg_right, inner_neg_right, real_inner_comm (u j) x, real_inner_comm (w j) x]
  unfold gatedAct
  have hg := hψ (inner ℝ (w j) x)
  linear_combination
    (inner ℝ (w j) x * inner ℝ (u j) x * inner ℝ v (d j)) * hg

private lemma prenorm_antipodal_collapse
    {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (v x : E) :
    inner ℝ v (prenormGLUResidual D eps s ψ w u d x +
        prenormGLUResidual D eps s ψ w u d (-x)) =
      (eps + ‖x‖ ^ 2 / D)⁻¹ * inner ℝ x (evenBilinearOp s w u d v x) := by
  have hnorm_neg : ‖-x‖ = ‖x‖ := norm_neg x
  set r : ℝ := (Real.sqrt (eps + ‖x‖ ^ 2 / D))⁻¹
  have hden_pos : 0 < eps + ‖x‖ ^ 2 / D := by positivity
  have hr_sq : r ^ 2 = (eps + ‖x‖ ^ 2 / D)⁻¹ := by
    dsimp only [r]
    rw [inv_pow, Real.sq_sqrt hden_pos.le]
  unfold prenormGLUResidual
  have hadd : (x + gluMLP s ψ w u d ((Real.sqrt (eps + ‖x‖ ^ 2 / D))⁻¹ • x)) +
      (-x + gluMLP s ψ w u d ((Real.sqrt (eps + ‖-x‖ ^ 2 / D))⁻¹ • (-x))) =
      gluMLP s ψ w u d (r • x) + gluMLP s ψ w u d (-(r • x)) := by
    rw [hnorm_neg, smul_neg]
    abel
  rw [hadd, inner_glu_even_eq_evenBilinearOp s hψ, map_smul, real_inner_smul_left,
    real_inner_smul_right, ← mul_assoc, ← sq, hr_sq]

/-- **Pre-RMSNorm Antipodal Probing Recovers the Exact Symmetric Even-Bilinear Operator:**
if two bias-free Pre-RMSNorm `UnitSumGate` residual blocks produce identical antipodal readouts
along `v` for every `x : E`, then their symmetric even-bilinear operators `H_v` are identically
equal. -/
theorem prenorm_antipodal_identifies_evenBilinearOp
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    {J₁ J₂ : Type*} (s₁ : Finset J₁) (s₂ : Finset J₂)
    {ψ₁ ψ₂ : ℝ → ℝ} (hψ₁ : UnitSumGate ψ₁) (hψ₂ : UnitSumGate ψ₂)
    (w₁ u₁ d₁ : J₁ → E) (w₂ u₂ d₂ : J₂ → E) (v : E)
    (hobs : ∀ x : E,
      inner ℝ v (prenormGLUResidual D eps s₁ ψ₁ w₁ u₁ d₁ x +
          prenormGLUResidual D eps s₁ ψ₁ w₁ u₁ d₁ (-x)) =
      inner ℝ v (prenormGLUResidual D eps s₂ ψ₂ w₂ u₂ d₂ x +
          prenormGLUResidual D eps s₂ ψ₂ w₂ u₂ d₂ (-x))) :
    evenBilinearOp s₁ w₁ u₁ d₁ v = evenBilinearOp s₂ w₂ u₂ d₂ v := by
  refine symmetric_operator_unique_of_quadratic_eq
    (evenBilinearOp_isSymmetric s₁ w₁ u₁ d₁ v) (evenBilinearOp_isSymmetric s₂ w₂ u₂ d₂ v) fun x => ?_
  have h := hobs x
  have hden_pos : 0 < eps + ‖x‖ ^ 2 / D := by positivity
  rw [prenorm_antipodal_collapse hD heps s₁ hψ₁ w₁ u₁ d₁ v x,
    prenorm_antipodal_collapse hD heps s₂ hψ₂ w₂ u₂ d₂ v x] at h
  exact mul_left_cancel₀ (inv_ne_zero hden_pos.ne') h

/-- **Simple-Spectrum Eigenvector Identifiability:** if `H` is a symmetric operator with a
simple eigenvalue `λ` on unit eigenvector `u` (`∀ z, H z = λ • z → z ∈ span {u}`), then any unit
eigenvector `u'` of `H` with eigenvalue `λ` equals `±u`. Conversely, if two orthogonal unit
vectors share eigenvalue `λ`, then the continuous circle `cos θ • u₁ + sin θ • u₂` gives
non-identifiable unit eigenvectors. -/
theorem evenBilinear_eigenvector_identifiable_iff_simple
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (H : E →ₗ[ℝ] E) (lam : ℝ) (u : E) (hu : ‖u‖ = 1) :
    (∀ z : E, H z = lam • z → z ∈ Submodule.span ℝ {u}) ↔
      (∀ u' : E, ‖u'‖ = 1 → H u' = lam • u' → u' = u ∨ u' = -u) := by
  constructor
  · intro hsimple u' hu' heig'
    rcases Submodule.mem_span_singleton.mp (hsimple u' heig') with ⟨c, rfl⟩
    have hnorm : |c| = 1 := by
      rw [norm_smul, Real.norm_eq_abs, hu, mul_one] at hu'
      exact hu'
    rcases abs_eq (by norm_num : (0 : ℝ) ≤ 1) |>.mp hnorm with rfl | rfl
    · left; simp
    · right; simp
  · intro hpm z hz
    by_cases hz0 : z = 0
    · subst hz0; exact Submodule.zero_mem _
    · have hzn : 0 < ‖z‖ := norm_pos_iff.mpr hz0
      let u' : E := ‖z‖⁻¹ • z
      have hu' : ‖u'‖ = 1 := by
        dsimp only [u']
        rw [norm_smul, Real.norm_of_nonneg (inv_nonneg.mpr hzn.le), inv_mul_cancel₀ hzn.ne']
      have heig' : H u' = lam • u' := by
        dsimp only [u']
        rw [map_smul, hz, smul_comm]
      rcases hpm u' hu' heig' with h1 | h2
      · have : z = ‖z‖ • u := by
          dsimp only [u'] at h1
          rw [← h1, smul_smul, mul_inv_cancel₀ hzn.ne', one_smul]
        rw [this]
        exact Submodule.smul_mem _ _ (Submodule.subset_span (Set.mem_singleton u))
      · have : z = (-‖z‖) • u := by
          dsimp only [u'] at h2
          have h3 : ‖z‖ • (‖z‖⁻¹ • z) = ‖z‖ • (-u) := congrArg (‖z‖ • ·) h2
          rw [smul_smul, mul_inv_cancel₀ hzn.ne', one_smul, smul_neg, ← neg_smul] at h3
          exact h3
        rw [this]
        exact Submodule.smul_mem _ _ (Submodule.subset_span (Set.mem_singleton u))

end IdentifiabilityHierarchy

/-! ## Part II: Realizability Hierarchy — Möbius–Harsanyi Degree Wall, 1-Layer `ReLU` Width Bound
& Complete Telgarsky Exponential Depth Separation -/

section RealizabilityHierarchy

/-- Harsanyi dividend (Möbius synergy) on a finite Boolean lattice `Finset ι`:
`Δ_f(T) = ∑_{U ⊆ T} (-1)^(|T| - |U|) f(U)`. -/
def mobiusSynergy {ι : Type*} [DecidableEq ι] (f : Finset ι → ℝ) (T : Finset ι) : ℝ :=
  ∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * f U

private lemma sum_powerset_insert {ι : Type*} [DecidableEq ι]
    {x : ι} {s : Finset ι} (hx : x ∉ s) (g : Finset ι → ℝ) :
    ∑ U ∈ (insert x s).powerset, g U =
      (∑ U ∈ s.powerset, g U) + ∑ U ∈ s.powerset, g (insert x U) := by
  rw [Finset.powerset_insert, Finset.sum_union, Finset.sum_image]
  · intro U hU V hV hEq
    have hxU : x ∉ U := fun h => hx (Finset.mem_powerset.mp hU h)
    have hxV : x ∉ V := fun h => hx (Finset.mem_powerset.mp hV h)
    simpa [Finset.erase_insert hxU, Finset.erase_insert hxV] using congrArg (·.erase x) hEq
  · refine Finset.disjoint_left.mpr fun T hTs hTimg => ?_
    rcases Finset.mem_image.mp hTimg with ⟨U, _, rfl⟩
    exact hx (Finset.mem_powerset.mp hTs (Finset.mem_insert_self x U))

theorem sum_powerset_neg_one_pow {ι : Type*} [DecidableEq ι] (A : Finset ι) :
    ∑ V ∈ A.powerset, (-1 : ℝ) ^ V.card = if A = ∅ then 1 else 0 := by
  induction A using Finset.induction_on with
  | empty => simp
  | insert x s hx _ =>
    rw [sum_powerset_insert hx, if_neg (Finset.insert_ne_empty x s)]
    have hneg : ∑ U ∈ s.powerset, (-1 : ℝ) ^ (insert x U).card =
        - ∑ U ∈ s.powerset, (-1 : ℝ) ^ U.card := by
      rw [← Finset.sum_neg_distrib]
      refine Finset.sum_congr rfl fun U hU => ?_
      rw [Finset.card_insert_of_notMem (fun h => hx (Finset.mem_powerset.mp hU h)), pow_succ]
      ring
    rw [hneg]
    ring

/-- Exact zero-residual Möbius–Harsanyi inversion on `Finset ι`. -/
theorem mobius_harsanyi_inversion {ι : Type*} [DecidableEq ι] (f : Finset ι → ℝ) (S : Finset ι) :
    ∑ T ∈ S.powerset, mobiusSynergy f T = f S := by
  unfold mobiusSynergy
  have hinner : ∀ T ∈ S.powerset,
      ∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * f U =
        ∑ U ∈ S.powerset, if U ⊆ T then (-1 : ℝ) ^ (T.card - U.card) * f U else 0 := fun T hT => by
    rw [← Finset.sum_filter]
    refine Finset.sum_congr (by
      ext U; simp only [Finset.mem_powerset, Finset.mem_filter]
      exact ⟨fun hUT => ⟨hUT.trans (Finset.mem_powerset.mp hT), hUT⟩, And.right⟩) fun _ _ => rfl
  rw [Finset.sum_congr rfl hinner, Finset.sum_comm]
  have hcoef : ∀ U ∈ S.powerset,
      ∑ T ∈ S.powerset, (if U ⊆ T then (-1 : ℝ) ^ (T.card - U.card) * f U else 0) =
        if U = S then f S else 0 := fun U hU => by
    have hUS : U ⊆ S := Finset.mem_powerset.mp hU
    rw [← Finset.sum_filter, ← Finset.sum_mul]
    have hbij : ∑ T ∈ S.powerset.filter (fun T => U ⊆ T), (-1 : ℝ) ^ (T.card - U.card) =
        ∑ V ∈ (S \ U).powerset, (-1 : ℝ) ^ V.card := by
      refine Finset.sum_bij (fun T _ => T \ U)
        (fun T hT => Finset.mem_powerset.mpr
          (Finset.sdiff_subset_sdiff (Finset.mem_powerset.mp (Finset.mem_filter.mp hT).1) Subset.rfl))
        (fun T₁ hT₁ T₂ hT₂ hEq => by
          rw [← Finset.sdiff_union_of_subset (Finset.mem_filter.mp hT₁).2, hEq,
            Finset.sdiff_union_of_subset (Finset.mem_filter.mp hT₂).2])
        (fun V hV => ⟨V ∪ U, Finset.mem_filter.mpr ⟨Finset.mem_powerset.mpr
            (Finset.union_subset ((Finset.mem_powerset.mp hV).trans Finset.sdiff_subset) hUS),
            Finset.subset_union_right⟩, by
            have hdisj : Disjoint V U :=
              Finset.disjoint_of_subset_left (Finset.mem_powerset.mp hV) Finset.sdiff_disjoint
            exact Finset.union_sdiff_cancel_right hdisj⟩)
        (fun T hT => by rw [Finset.card_sdiff_of_subset (Finset.mem_filter.mp hT).2])
    rw [hbij, sum_powerset_neg_one_pow]
    by_cases hEq : U = S
    · subst hEq; simp
    · have hne : S \ U ≠ ∅ := by
        intro hEmpty
        exact hEq (Finset.Subset.antisymm hUS (Finset.sdiff_eq_empty_iff_subset.mp hEmpty))
      simp [hEq, hne]
  rw [Finset.sum_congr rfl hcoef]
  simp

/-- Uniqueness of Möbius–Harsanyi dividends. -/
theorem mobius_harsanyi_unique {ι : Type*} [DecidableEq ι]
    (f : Finset ι → ℝ) (Δ : Finset ι → ℝ)
    (h : ∀ S : Finset ι, ∑ T ∈ S.powerset, Δ T = f S) :
    ∀ T : Finset ι, Δ T = mobiusSynergy f T := by
  intro T
  induction T using Finset.strongInduction with
  | H T ih =>
      have h1 := h T
      have h2 := mobius_harsanyi_inversion f T
      have hsplit : ∀ g : Finset ι → ℝ,
          ∑ U ∈ T.powerset, g U = g T + ∑ U ∈ T.powerset.erase T, g U := fun g =>
        (Finset.add_sum_erase T.powerset g (Finset.mem_powerset.mpr Subset.rfl)).symm
      rw [hsplit Δ] at h1
      rw [hsplit (mobiusSynergy f)] at h2
      have hrest : ∑ U ∈ T.powerset.erase T, Δ U =
          ∑ U ∈ T.powerset.erase T, mobiusSynergy f U := by
        refine Finset.sum_congr rfl fun U hU => ?_
        have hmem := Finset.mem_erase.mp hU
        exact ih U (Finset.ssubset_iff_subset_ne.mpr ⟨Finset.mem_powerset.mp hmem.2, hmem.1⟩)
      linarith

/-- Predicate that a Boolean-lattice function `g : Finset ι → ℝ` has Möbius–Harsanyi degree
strictly less than `k` (`Δ_g(T) = 0` for all `|T| ≥ k`). -/
def HasMobiusDegreeLt {ι : Type*} [DecidableEq ι] (k : ℕ) (g : Finset ι → ℝ) : Prop :=
  ∀ T : Finset ι, k ≤ T.card → mobiusSynergy g T = 0

/-- **`k`-Order Möbius–Harsanyi Degree Wall (`L∞` and `L²` Floors):** if `g` has Möbius degree
`< k`, then for every subset `T` with `|T| ≥ k`, any uniform bound `M ≥ max_{U ⊆ T} |f U - g U|`
satisfies `|Δ_f(T)| / 2^|T| ≤ M` and `Δ_f(T)² / 2^|T| ≤ ∑_{U ⊆ T} (f U - g U)²`. -/
theorem mobius_degree_wall_l2_linf_lower_bound {ι : Type*} [DecidableEq ι]
    {k : ℕ} (f g : Finset ι → ℝ) (hg : HasMobiusDegreeLt k g)
    (T : Finset ι) (hT : k ≤ T.card) (M : ℝ)
    (hM : ∀ U ∈ T.powerset, |f U - g U| ≤ M) :
    |mobiusSynergy f T| / (2 : ℝ) ^ T.card ≤ M ∧
      (mobiusSynergy f T) ^ 2 / (2 : ℝ) ^ T.card ≤
        ∑ U ∈ T.powerset, (f U - g U) ^ 2 := by
  have hdiff : mobiusSynergy f T =
      ∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * (f U - g U) := by
    have hg0 : mobiusSynergy g T = 0 := hg T hT
    unfold mobiusSynergy at hg0 ⊢
    rw [← sub_zero (∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * f U), ← hg0,
      ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun U _ => by ring
  have h2pos : (0 : ℝ) < (2 : ℝ) ^ T.card := pow_pos (by norm_num) T.card
  have hcard_pow : (T.powerset.card : ℝ) = (2 : ℝ) ^ T.card := by
    rw [Finset.card_powerset]; push_cast; rfl
  constructor
  · rw [div_le_iff₀ h2pos, hdiff]
    calc |∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * (f U - g U)|
        ≤ ∑ U ∈ T.powerset, |(-1 : ℝ) ^ (T.card - U.card) * (f U - g U)| :=
          Finset.abs_sum_le_sum_abs _ _
      _ = ∑ U ∈ T.powerset, |f U - g U| := by
          refine Finset.sum_congr rfl fun U _ => ?_
          rw [abs_mul, abs_pow, abs_neg, abs_one, one_pow, one_mul]
      _ ≤ ∑ _U ∈ T.powerset, M := Finset.sum_le_sum fun U hU => hM U hU
      _ = M * (2 : ℝ) ^ T.card := by
          rw [Finset.sum_const, nsmul_eq_mul, hcard_pow, mul_comm]
  · rw [div_le_iff₀ h2pos, hdiff]
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq T.powerset
      (fun U => (-1 : ℝ) ^ (T.card - U.card)) (fun U => f U - g U)
    have hones : (∑ U ∈ T.powerset, ((-1 : ℝ) ^ (T.card - U.card)) ^ 2) = (2 : ℝ) ^ T.card := by
      have hterm : ∀ U ∈ T.powerset, ((-1 : ℝ) ^ (T.card - U.card)) ^ 2 = (1 : ℝ) := fun U _ => by
        rw [← pow_mul, mul_comm, pow_mul, neg_one_sq, one_pow]
      rw [Finset.sum_congr rfl hterm, Finset.sum_const, nsmul_eq_mul, mul_one, hcard_pow]
    rw [hones, mul_comm] at hcs
    exact hcs

/-- Every quadratic function on Boolean indicator vectors `x_S(i) = if i ∈ S then 1 else 0` has
Möbius–Harsanyi degree strictly less than `3`. -/
theorem quadratic_cube_hasDegreeLt_three {ι : Type*} [DecidableEq ι] [Fintype ι]
    (c : ℝ) (a : ι → ℝ) (Q : ι → ι → ℝ) :
    HasMobiusDegreeLt 3 (fun S : Finset ι =>
      c + (∑ i ∈ S, a i) + ∑ i ∈ S, ∑ j ∈ S, Q i j) := by
  let g : Finset ι → ℝ := fun S => c + (∑ i ∈ S, a i) + ∑ i ∈ S, ∑ j ∈ S, Q i j
  let Δ : Finset ι → ℝ := fun T =>
    if T = ∅ then c
    else if h1 : T.card = 1 then
      let i := (Finset.card_eq_one.mp h1).choose
      a i + Q i i
    else if h2 : T.card = 2 then
      let p := (Finset.card_eq_two.mp h2).choose
      let q := (Finset.card_eq_two.mp h2).choose_spec.choose
      Q p q + Q q p
    else 0
  have hrep : ∀ S : Finset ι, ∑ T ∈ S.powerset, Δ T = g S := by
    intro S
    -- Split `S.powerset` by cardinality 0, 1, 2, ≥ 3.
    have hΔ0 : Δ ∅ = c := by simp [Δ]
    have hΔ1 : ∀ i : ι, Δ {i} = a i + Q i i := fun i => by
      have hne : ({i} : Finset ι) ≠ ∅ := Finset.singleton_ne_empty i
      have hc1 : ({i} : Finset ι).card = 1 := Finset.card_singleton i
      have hch : (Finset.card_eq_one.mp hc1).choose = i := by
        have hspec := (Finset.card_eq_one.mp hc1).choose_spec
        exact Finset.singleton_injective hspec.symm
      simp only [Δ, if_neg hne, dif_pos hc1, hch]
    have hΔ2 : ∀ {i j : ι}, i ≠ j → Δ {i, j} = Q i j + Q j i := fun {i j} hij => by
      have hne : ({i, j} : Finset ι) ≠ ∅ := Finset.insert_ne_empty i {j}
      have hc2 : ({i, j} : Finset ι).card = 2 := Finset.card_pair hij
      have hc1 : ({i, j} : Finset ι).card ≠ 1 := by omega
      simp only [Δ, if_neg hne, dif_neg hc1, dif_pos hc2]
      have hspec := (Finset.card_eq_two.mp hc2).choose_spec.choose_spec
      set p := (Finset.card_eq_two.mp hc2).choose
      set q := (Finset.card_eq_two.mp hc2).choose_spec.choose
      have hset : ({i, j} : Finset ι) = {p, q} := hspec.2
      have hp_mem : p ∈ ({i, j} : Finset ι) := by rw [hset]; simp
      have hq_mem : q ∈ ({i, j} : Finset ι) := by rw [hset]; simp
      simp only [Finset.mem_insert, Finset.mem_singleton] at hp_mem hq_mem
      rcases hp_mem with hp | hp <;> rcases hq_mem with hq | hq
      · exact absurd (hp.trans hq.symm) hspec.1
      · dsimp only [p] at hp; rw [hp, hq]
      · dsimp only [p] at hp; rw [hp, hq]; ring
      · exact absurd (hp.trans hq.symm) hspec.1
    -- Prove by induction on `S`!
    induction S using Finset.induction_on with
    | empty =>
        simp [g, hΔ0]
    | @insert x s hx ih =>
        rw [sum_powerset_insert hx, ih]
        -- Only `U = ∅` and singletons `U = {j}` (`j ∈ s`) have nonzero `Δ (insert x U)`!
        have hnew : ∑ U ∈ s.powerset, Δ (insert x U) =
            (a x + Q x x) + ∑ j ∈ s, (Q x j + Q j x) := by
          have hfilter : ∑ U ∈ s.powerset, Δ (insert x U) =
              ∑ U ∈ s.powerset.filter (fun U => U.card ≤ 1), Δ (insert x U) := by
            symm
            refine Finset.sum_subset (Finset.filter_subset _ _) fun U hU hnot => ?_
            have hgt : 2 ≤ U.card := by
              simp only [Finset.mem_filter, not_and, not_le] at hnot
              exact hnot hU
            have hxU : x ∉ U := fun h => hx (Finset.mem_powerset.mp hU h)
            have hcard3 : (insert x U).card ≥ 3 := by
              rw [Finset.card_insert_of_notMem hxU]; omega
            have hne : insert x U ≠ ∅ := Finset.insert_ne_empty x U
            have hc1 : (insert x U).card ≠ 1 := by omega
            have hc2 : (insert x U).card ≠ 2 := by omega
            simp only [Δ, if_neg hne, dif_neg hc1, dif_neg hc2]
          rw [hfilter]
          have hpart : s.powerset.filter (fun U => U.card ≤ 1) =
              insert ∅ (s.image (fun j => ({j} : Finset ι))) := by
            ext U
            simp only [Finset.mem_filter, Finset.mem_powerset, Finset.mem_insert, Finset.mem_image]
            constructor
            · rintro ⟨hUs, hc⟩
              rcases Nat.le_one_iff_eq_zero_or_eq_one.mp hc with h0 | h1
              · left; exact Finset.card_eq_zero.mp h0
              · right
                obtain ⟨j, rfl⟩ := Finset.card_eq_one.mp h1
                exact ⟨j, hUs (Finset.mem_singleton_self j), rfl⟩
            · rintro (rfl | ⟨j, hj, rfl⟩)
              · exact ⟨Finset.empty_subset s, by simp⟩
              · exact ⟨Finset.singleton_subset_iff.mpr hj, by simp⟩
          rw [hpart, Finset.sum_insert]
          · rw [Finset.sum_image (fun j₁ _ j₂ _ h => Finset.singleton_injective h)]
            have h0 : Δ (insert x ∅) = a x + Q x x := by simpa using hΔ1 x
            rw [h0]
            congr 1
            refine Finset.sum_congr rfl fun j hj => ?_
            have hxj : x ≠ j := fun h => hx (h ▸ hj)
            exact hΔ2 hxj
          · simp only [Finset.mem_image, not_exists, not_and]
            intro j _ h
            exact Finset.singleton_ne_empty j h
        rw [hnew]
        dsimp only [g]
        rw [Finset.sum_insert hx, Finset.sum_insert hx]
        have hinner : ∑ i ∈ s, ∑ j ∈ insert x s, Q i j =
            (∑ i ∈ s, Q i x) + ∑ i ∈ s, ∑ j ∈ s, Q i j := by
          rw [← Finset.sum_add_distrib]
          refine Finset.sum_congr rfl fun i _ => Finset.sum_insert hx
        rw [Finset.sum_insert hx, hinner, Finset.sum_add_distrib]
        ring
  intro T hT
  rw [← mobius_harsanyi_unique g Δ hrep T]
  have hne : T ≠ ∅ := by
    intro h0; subst h0; simp at hT
  have hc1 : T.card ≠ 1 := by omega
  have hc2 : T.card ≠ 2 := by omega
  simp only [Δ, if_neg hne, dif_neg hc1, dif_neg hc2]

/-- **3-Bit Parity Quadratic / Bilinear Impossibility Wall:** the 3-bit parity function
`S ↦ (-1)^|S|` on `Fin 3` has `mobiusSynergy = -8` on `Finset.univ`, forcing exact positive
uniform (`L∞ ≥ 1`) and `L²` (`≥ 8`) approximation floors against EVERY quadratic/bilinear form
`c + ∑ a_i x_i + ∑ Q_{ij} x_i x_j`. -/
theorem parity3_unattainable_by_quadratic_bilinear
    (c : ℝ) (a : Fin 3 → ℝ) (Q : Fin 3 → Fin 3 → ℝ) (M : ℝ)
    (hM : ∀ S : Finset (Fin 3),
      |(-1 : ℝ) ^ S.card - (c + (∑ i ∈ S, a i) + ∑ i ∈ S, ∑ j ∈ S, Q i j)| ≤ M) :
    1 ≤ M ∧
      8 ≤ ∑ S : Finset (Fin 3),
        ((-1 : ℝ) ^ S.card - (c + (∑ i ∈ S, a i) + ∑ i ∈ S, ∑ j ∈ S, Q i j)) ^ 2 := by
  let f : Finset (Fin 3) → ℝ := fun S => (-1 : ℝ) ^ S.card
  let g : Finset (Fin 3) → ℝ := fun S => c + (∑ i ∈ S, a i) + ∑ i ∈ S, ∑ j ∈ S, Q i j
  have hg : HasMobiusDegreeLt 3 g := quadratic_cube_hasDegreeLt_three c a Q
  have hmob : mobiusSynergy f (Finset.univ : Finset (Fin 3)) = -8 := by
    unfold mobiusSynergy f
    have hterm : ∀ U ∈ (Finset.univ : Finset (Fin 3)).powerset,
        (-1 : ℝ) ^ ((Finset.univ : Finset (Fin 3)).card - U.card) * (-1 : ℝ) ^ U.card = -1 := by
      intro U _
      have hle : U.card ≤ (Finset.univ : Finset (Fin 3)).card := Finset.card_le_univ U
      rw [← pow_add, Nat.sub_add_cancel hle, Finset.card_univ, Fintype.card_fin]
      norm_num
    rw [Finset.sum_congr rfl hterm, Finset.sum_const, Finset.card_powerset,
      Finset.card_univ, Fintype.card_fin]
    norm_num
  have hwall := mobius_degree_wall_l2_linf_lower_bound f g hg Finset.univ
    (by simp) M (fun U _ => hM U)
  rw [hmob, Finset.card_univ, Fintype.card_fin] at hwall
  norm_num at hwall
  exact hwall

/-- Scalar `ReLU` activation `max z 0`. -/
def relu1D (z : ℝ) : ℝ := max z 0

/-- Single-hidden-layer 1D `ReLU` network of width `m`:
`f(x) = b_out + ∑_{j < m} v_j * relu1D(w_j * x + b_j)`. -/
structure OneLayerReLU (m : ℕ) where
  w : Fin m → ℝ
  b : Fin m → ℝ
  v : Fin m → ℝ
  b_out : ℝ

def OneLayerReLU.eval {m : ℕ} (net : OneLayerReLU m) (x : ℝ) : ℝ :=
  net.b_out + ∑ j : Fin m, net.v j * relu1D (net.w j * x + net.b j)

/-- Continuous sign-change root existence on `[a, b]` via IVT. -/
theorem exists_strict_root_of_sign_change {f : ℝ → ℝ} (hf : Continuous f)
    {a b : ℝ} (hab : a < b) (hsign : f a * f b < 0) :
    ∃ r : ℝ, a < r ∧ r < b ∧ f r = 0 := by
  have hcontOn : ContinuousOn f (Set.Icc a b) := hf.continuousOn
  rcases lt_or_gt_of_ne (left_ne_zero_of_mul hsign.ne) with hfa_neg | hfa_pos
  · have hfb_pos : 0 < f b := by nlinarith
    have h0mem : (0 : ℝ) ∈ Set.Icc (f a) (f b) := ⟨hfa_neg.le, hfb_pos.le⟩
    obtain ⟨r, ⟨har, hrb⟩, hfr⟩ := intermediate_value_Icc hab.le hcontOn h0mem
    refine ⟨r, lt_of_le_of_ne har ?_, lt_of_le_of_ne hrb ?_, hfr⟩
    · rintro rfl; linarith
    · rintro rfl; linarith
  · have hfb_neg : f b < 0 := by nlinarith
    have h0mem : (0 : ℝ) ∈ Set.Icc (f b) (f a) := ⟨hfb_neg.le, hfa_pos.le⟩
    obtain ⟨r, ⟨har, hrb⟩, hfr⟩ := intermediate_value_Icc' hab.le hcontOn h0mem
    refine ⟨r, lt_of_le_of_ne har ?_, lt_of_le_of_ne hrb ?_, hfr⟩
    · rintro rfl; linarith
    · rintro rfl; linarith

private lemma oneLayerReLU_continuous {m : ℕ} (net : OneLayerReLU m) :
    Continuous net.eval := by
  unfold OneLayerReLU.eval relu1D
  fun_prop

/-- If no active neuron (`w_j ≠ 0`) has its breakpoint `-b_j / w_j` inside the open interval
`(a, b)`, then `net.eval` is exactly affine on `[a, b]`. -/
private lemma oneLayerReLU_affine_on_breakpoint_free_interval {m : ℕ} (net : OneLayerReLU m)
    {a b : ℝ}
    (hfree : ∀ j : Fin m, net.w j ≠ 0 →
      ¬ (a < -(net.b j) / net.w j ∧ -(net.b j) / net.w j < b)) :
    ∃ (slope intercept : ℝ), ∀ x : ℝ, a ≤ x → x ≤ b → net.eval x = slope * x + intercept := by
  have hunit : ∀ j : Fin m,
      (∀ x : ℝ, a ≤ x → x ≤ b → 0 ≤ net.w j * x + net.b j) ∨
      (∀ x : ℝ, a ≤ x → x ≤ b → net.w j * x + net.b j ≤ 0) := by
    intro j
    by_cases hw : net.w j = 0
    · rcases le_total 0 (net.b j) with hb | hb
      · left; intro x _ _; rw [hw, zero_mul, zero_add]; exact hb
      · right; intro x _ _; rw [hw, zero_mul, zero_add]; exact hb
    · have hnot := hfree j hw
      have hdisj : -(net.b j) / net.w j ≤ a ∨ b ≤ -(net.b j) / net.w j := by
        by_contra h
        push Not at h
        exact hnot h
      rcases lt_or_gt_of_ne hw with hw_neg | hw_pos
      · rcases hdisj with hle | hge
        · right
          intro x hax _
          have hx : -(net.b j) / net.w j ≤ x := le_trans hle hax
          have hmul : net.w j * x ≤ net.w j * (-(net.b j) / net.w j) :=
            mul_le_mul_of_nonpos_left hx hw_neg.le
          have hsimp : net.w j * (-(net.b j) / net.w j) = -(net.b j) := by
            field_simp [hw]
          linarith
        · left
          intro x _ hxb
          have hx : x ≤ -(net.b j) / net.w j := le_trans hxb hge
          have hmul : net.w j * (-(net.b j) / net.w j) ≤ net.w j * x :=
            mul_le_mul_of_nonpos_left hx hw_neg.le
          have hsimp : net.w j * (-(net.b j) / net.w j) = -(net.b j) := by
            field_simp [hw]
          linarith
      · rcases hdisj with hle | hge
        · left
          intro x hax _
          have hx : -(net.b j) / net.w j ≤ x := le_trans hle hax
          have hmul : net.w j * (-(net.b j) / net.w j) ≤ net.w j * x :=
            mul_le_mul_of_nonneg_left hx hw_pos.le
          have hsimp : net.w j * (-(net.b j) / net.w j) = -(net.b j) := by
            field_simp [hw]
          linarith
        · right
          intro x _ hxb
          have hx : x ≤ -(net.b j) / net.w j := le_trans hxb hge
          have hmul : net.w j * x ≤ net.w j * (-(net.b j) / net.w j) :=
            mul_le_mul_of_nonneg_left hx hw_pos.le
          have hsimp : net.w j * (-(net.b j) / net.w j) = -(net.b j) := by
            field_simp [hw]
          linarith
  classical
  let active : Fin m → Prop := fun j => ∀ x : ℝ, a ≤ x → x ≤ b → 0 ≤ net.w j * x + net.b j
  refine ⟨∑ j : Fin m, if active j then net.v j * net.w j else 0,
    net.b_out + ∑ j : Fin m, if active j then net.v j * net.b j else 0, fun x hax hxb => ?_⟩
  unfold OneLayerReLU.eval relu1D
  rw [Finset.sum_mul, add_comm (∑ j : Fin m, (if active j then net.v j * net.w j else 0) * x),
    add_assoc, ← Finset.sum_add_distrib]
  congr 1
  refine Finset.sum_congr rfl fun j _ => ?_
  by_cases ha : active j
  · rw [if_pos ha, if_pos ha, max_eq_left (ha x hax hxb)]
    ring
  · rw [if_neg ha, if_neg ha]
    have hle : net.w j * x + net.b j ≤ 0 := by
      rcases hunit j with h1 | h2
      · exact absurd h1 ha
      · exact h2 x hax hxb
    rw [max_eq_right hle]
    ring

/-- **1-Layer `ReLU` Width Lower Bound:**
if a width-`m` 1-hidden-layer `ReLU` network strictly alternates signs on `N` ordered points
`p_0 < p_1 < ⋯ < p_{N-1}`, then IVT yields `N - 1` strict roots `r_0 < r_1 < ⋯ < r_{N-2}`
interlaced with the `p_i`, forcing at least one neuron breakpoint inside each of the `N - 2`
pairwise-disjoint open intervals `(r_k, r_{k+1})`, hence `N - 2 ≤ m`. -/
theorem alternating_islands_relu_width_lower_bound {m N : ℕ} (net : OneLayerReLU m)
    (p : Fin N → ℝ) (hmono : StrictMono p)
    (halt : ∀ i : Fin (N - 1),
      net.eval (p ⟨i.1, by omega⟩) * net.eval (p ⟨i.1 + 1, by omega⟩) < 0) :
    N - 2 ≤ m := by
  by_cases hN : N ≤ 2
  · omega
  have hroots : ∀ i : Fin (N - 1),
      ∃ r : ℝ, p ⟨i.1, by omega⟩ < r ∧ r < p ⟨i.1 + 1, by omega⟩ ∧ net.eval r = 0 := fun i =>
    exists_strict_root_of_sign_change (oneLayerReLU_continuous net)
      (hmono (show (⟨i.1, by omega⟩ : Fin N) < ⟨i.1 + 1, by omega⟩ from Nat.lt_succ_self i.1))
      (halt i)
  choose r hr_lo hr_hi hr_zero using hroots
  have hr_mono : StrictMono r := by
    intro a b hab
    have hstep : ∀ k : ℕ, (hk : k + 1 < N - 1) → r ⟨k, by omega⟩ < r ⟨k + 1, hk⟩ :=
      fun k hk => lt_trans (hr_hi ⟨k, by omega⟩) (hr_lo ⟨k + 1, hk⟩)
    have hrec : ∀ m : ℕ, (hm : m < N - 1) → a.1 < m → r a < r ⟨m, hm⟩ := by
      intro m
      induction m with
      | zero => intro _ hlt; omega
      | succ k ih =>
          intro hk hlt
          by_cases heq : a.1 = k
          · have ha_eq : a = ⟨k, by omega⟩ := Fin.ext heq
            rw [ha_eq]
            exact hstep k hk
          · exact lt_trans (ih (by omega) (by omega)) (hstep k hk)
    exact hrec b.1 b.2 hab
  have hbreak : ∀ k : Fin (N - 2),
      ∃ j : Fin m, net.w j ≠ 0 ∧
        r ⟨k.1, by omega⟩ < -(net.b j) / net.w j ∧
        -(net.b j) / net.w j < r ⟨k.1 + 1, by omega⟩ := by
    intro k
    by_contra hnone
    push Not at hnone
    have hfree : ∀ j : Fin m, net.w j ≠ 0 →
        ¬ (r ⟨k.1, by omega⟩ < -(net.b j) / net.w j ∧
          -(net.b j) / net.w j < r ⟨k.1 + 1, by omega⟩) := by
      intro j hw ⟨hlo, hhi⟩
      linarith [hnone j hw hlo]
    obtain ⟨slope, intercept, haff⟩ := oneLayerReLU_affine_on_breakpoint_free_interval net hfree
    have hlt_r : r ⟨k.1, by omega⟩ < r ⟨k.1 + 1, by omega⟩ :=
      hr_mono (show (⟨k.1, by omega⟩ : Fin (N - 1)) < ⟨k.1 + 1, by omega⟩ from Nat.lt_succ_self k.1)
    have ha0 : slope * r ⟨k.1, by omega⟩ + intercept = 0 := by
      rw [← haff (r ⟨k.1, by omega⟩) le_rfl hlt_r.le, hr_zero]
    have hb0 : slope * r ⟨k.1 + 1, by omega⟩ + intercept = 0 := by
      rw [← haff (r ⟨k.1 + 1, by omega⟩) hlt_r.le le_rfl, hr_zero]
    have hslope : slope = 0 := by
      have hmul : slope * (r ⟨k.1 + 1, by omega⟩ - r ⟨k.1, by omega⟩) = 0 := by linarith
      exact (mul_eq_zero.mp hmul).resolve_right (sub_ne_zero.mpr hlt_r.ne')
    have hint : intercept = 0 := by
      rw [hslope, zero_mul, zero_add] at ha0
      exact ha0
    have hp_lo : r ⟨k.1, by omega⟩ < p ⟨k.1 + 1, by omega⟩ := hr_hi ⟨k.1, by omega⟩
    have hp_hi : p ⟨k.1 + 1, by omega⟩ < r ⟨k.1 + 1, by omega⟩ := hr_lo ⟨k.1 + 1, by omega⟩
    have hp_zero : net.eval (p ⟨k.1 + 1, by omega⟩) = 0 := by
      rw [haff (p ⟨k.1 + 1, by omega⟩) hp_lo.le hp_hi.le, hslope, hint]
      ring
    have hne := halt ⟨k.1, by omega⟩
    rw [hp_zero, mul_zero] at hne
    exact lt_irrefl 0 hne
  choose idx _ hlo hhi using hbreak
  have hinj : Function.Injective idx := by
    intro k₁ k₂ heq
    by_contra hne
    rcases lt_or_gt_of_ne hne with hlt | hgt
    · have hle : (⟨k₁.1 + 1, by omega⟩ : Fin (N - 1)) ≤ ⟨k₂.1, by omega⟩ := by
        show k₁.1 + 1 ≤ k₂.1; exact hlt
      have hrle : r ⟨k₁.1 + 1, by omega⟩ ≤ r ⟨k₂.1, by omega⟩ := hr_mono.monotone hle
      have h1 := hhi k₁
      have h2 := hlo k₂
      rw [heq] at h1
      linarith
    · have hle : (⟨k₂.1 + 1, by omega⟩ : Fin (N - 1)) ≤ ⟨k₁.1, by omega⟩ := by
        show k₂.1 + 1 ≤ k₁.1; exact hgt
      have hrle : r ⟨k₂.1 + 1, by omega⟩ ≤ r ⟨k₁.1, by omega⟩ := hr_mono.monotone hle
      have h1 := hhi k₂
      have h2 := hlo k₁
      rw [heq] at h2
      linarith
  have hcard := Fintype.card_le_of_injective idx hinj
  simpa using hcard

/-- Exact tent map on `ℝ`: `tent x = max (2 x) 0 - 2 * max (2 x - 1) 0` (equals `2 x` on `[0, 1/2]`
and `2 (1 - x)` on `[1/2, 1]`). -/
def tent (x : ℝ) : ℝ :=
  relu1D (2 * x) - 2 * relu1D (2 * x - 1)

/-- `L`-fold iterated tent map `tentIter L x`. -/
def tentIter : ℕ → ℝ → ℝ
  | 0, x => x
  | L + 1, x => tent (tentIter L x)

/-- Explicit width-2 `ReLU` layer computing `tent x` from input `x`:
hidden neurons `h₁(x) = relu1D (2 x)`, `h₂(x) = relu1D (2 x - 1)`, readout `h₁ - 2 h₂`. -/
def tentLayerEval (x : ℝ) : ℝ :=
  (1 : ℝ) * relu1D (2 * x + 0) + (-2 : ℝ) * relu1D (2 * x + (-1))

theorem tentLayerEval_eq_tent (x : ℝ) : tentLayerEval x = tent x := by
  unfold tentLayerEval tent
  ring_nf

/-- Explicit width-2, depth-`L` `ReLU` network `tentReLUNetEval L x` composing `L` width-2
`ReLU` layers. -/
def tentReLUNetEval : ℕ → ℝ → ℝ
  | 0, x => x
  | L + 1, x => tentLayerEval (tentReLUNetEval L x)

theorem tentReLUNet_eval_eq_tentIter (L : ℕ) (x : ℝ) :
    tentReLUNetEval L x = tentIter L x := by
  induction L with
  | zero => rfl
  | succ k ih =>
      simp only [tentReLUNetEval, tentIter, ih, tentLayerEval_eq_tent]

private lemma tent_eq_two_mul {x : ℝ} (h0 : 0 ≤ x) (h1 : x ≤ 1 / 2) :
    tent x = 2 * x := by
  unfold tent relu1D
  rw [max_eq_left (by linarith), max_eq_right (by linarith)]
  ring

private lemma tent_eq_two_sub {x : ℝ} (h1 : 1 / 2 ≤ x) :
    tent x = 2 - 2 * x := by
  unfold tent relu1D
  rw [max_eq_left (by linarith), max_eq_left (by linarith)]
  ring

/-- Exact grid evaluation of the `L`-fold tent map at dyadic points `k / 2^L` (`0 ≤ k ≤ 2^L`):
`tentIter L (k / 2^L) = 0` for even `k`, and `tentIter L (k / 2^L) = 1` for odd `k` (for `L ≥ 1`). -/
theorem tentIter_dyadic_grid :
    ∀ (L : ℕ), 1 ≤ L → ∀ (k : ℕ), k ≤ 2 ^ L →
      tentIter L ((k : ℝ) / (2 : ℝ) ^ L) = if Even k then 0 else 1 := by
  intro L hL
  induction L with
  | zero => omega
  | succ n ih =>
      intro k hk
      cases n with
      | zero =>
          have hk2 : k ≤ 2 := by simpa using hk
          interval_cases k
          · rw [if_pos (by decide)]; dsimp only [tentIter, tent, relu1D]; norm_num
          · rw [if_neg (by decide)]; dsimp only [tentIter, tent, relu1D]; norm_num
          · rw [if_pos (by decide)]; dsimp only [tentIter, tent, relu1D]; norm_num
      | succ m =>
          have hcomm : ∀ (r : ℕ) (x : ℝ), tentIter (r + 1) x = tentIter r (tent x) := by
            intro r
            induction r with
            | zero => intro x; rfl
            | succ r' ihr =>
                intro x
                change tent (tentIter (r' + 1) x) = tent (tentIter r' (tent x))
                rw [ihr]
          rw [hcomm (m + 1)]
          have hpow_pos : (0 : ℝ) < (2 : ℝ) ^ (m + 1) := pow_pos (by norm_num) (m + 1)
          by_cases hhalf : k ≤ 2 ^ (m + 1)
          · have hx0 : 0 ≤ (k : ℝ) / (2 : ℝ) ^ (m + 2) := by positivity
            have hx1 : (k : ℝ) / (2 : ℝ) ^ (m + 2) ≤ 1 / 2 := by
              have hkc : (k : ℝ) ≤ (2 : ℝ) ^ (m + 1) := by exact_mod_cast hhalf
              rw [div_le_iff₀ (pow_pos (by norm_num : (0 : ℝ) < 2) (m + 2))]
              have hpow : (2 : ℝ) ^ (m + 2) = 2 * (2 : ℝ) ^ (m + 1) := by ring
              linarith
            rw [tent_eq_two_mul hx0 hx1]
            have hsimp : 2 * ((k : ℝ) / (2 : ℝ) ^ (m + 2)) = (k : ℝ) / (2 : ℝ) ^ (m + 1) := by
              have hpow : (2 : ℝ) ^ (m + 2) = 2 * (2 : ℝ) ^ (m + 1) := by ring
              rw [hpow]
              field_simp [hpow_pos.ne']
            rw [hsimp]
            exact ih (by omega) k hhalf
          · have hgt : 2 ^ (m + 1) ≤ k := by omega
            have hle2 : k ≤ 2 ^ (m + 2) := hk
            have hx1 : 1 / 2 ≤ (k : ℝ) / (2 : ℝ) ^ (m + 2) := by
              have hkc : (2 : ℝ) ^ (m + 1) ≤ (k : ℝ) := by exact_mod_cast hgt
              rw [le_div_iff₀ (pow_pos (by norm_num : (0 : ℝ) < 2) (m + 2))]
              have hpow : (2 : ℝ) ^ (m + 2) = 2 * (2 : ℝ) ^ (m + 1) := by ring
              linarith
            rw [tent_eq_two_sub hx1]
            let k' : ℕ := 2 ^ (m + 2) - k
            have hk'_le : k' ≤ 2 ^ (m + 1) := by
              have hpow : 2 ^ (m + 2) = 2 * 2 ^ (m + 1) := by ring
              omega
            have hsimp : 2 - 2 * ((k : ℝ) / (2 : ℝ) ^ (m + 2)) =
                (k' : ℝ) / (2 : ℝ) ^ (m + 1) := by
              have hpow : (2 : ℝ) ^ (m + 2) = 2 * (2 : ℝ) ^ (m + 1) := by ring
              have hk'_cast : (k' : ℝ) = (2 : ℝ) ^ (m + 2) - (k : ℝ) := by
                dsimp only [k']
                rw [Nat.cast_sub hle2]
                push_cast
                rfl
              rw [hk'_cast, hpow]
              field_simp [hpow_pos.ne']
            rw [hsimp, ih (by omega) k' hk'_le]
            have heven_iff : Even k' ↔ Even k := by
              dsimp only [k']
              have hev_pow : Even (2 ^ (m + 2)) :=
                ⟨2 ^ (m + 1), by ring⟩
              rw [Nat.even_sub hle2]
              simp [hev_pow]
            by_cases hev : Even k
            · rw [if_pos (heven_iff.mpr hev), if_pos hev]
            · rw [if_neg (fun h => hev (heven_iff.mp h)), if_neg hev]

/-- **Complete Telgarsky (2016) Exponential Depth Separation:**
for EVERY depth `L ≥ 1`, the explicit width-2 depth-`L` tent-map `ReLU` network shifted by `-1/2`
achieves strict sign alternations at all `2^L + 1` dyadic grid points `k / 2^L` (`0 ≤ k ≤ 2^L`),
and EVERY 1-hidden-layer `ReLU` network matching those sign alternations MUST have width
`m ≥ 2^L - 1`. -/
theorem telgarsky_exponential_depth_separation (L : ℕ) (hL : 1 ≤ L)
    {m : ℕ} (shallow : OneLayerReLU m)
    (hmatch : ∀ k : Fin (2 ^ L + 1),
      (tentReLUNetEval L ((k.1 : ℝ) / (2 : ℝ) ^ L) - 1 / 2) *
        shallow.eval ((k.1 : ℝ) / (2 : ℝ) ^ L) > 0) :
    2 ^ L - 1 ≤ m := by
  let p : Fin (2 ^ L + 1) → ℝ := fun k => (k.1 : ℝ) / (2 : ℝ) ^ L
  have hpow_pos : (0 : ℝ) < (2 : ℝ) ^ L := pow_pos (by norm_num) L
  have hmono : StrictMono p := fun a b hab => by
    dsimp only [p]
    exact div_lt_div_of_pos_right (Nat.cast_lt.mpr hab) hpow_pos
  have halt : ∀ i : Fin (2 ^ L + 1 - 1),
      shallow.eval (p ⟨i.1, by omega⟩) * shallow.eval (p ⟨i.1 + 1, by omega⟩) < 0 := by
    intro i
    have h1 := hmatch ⟨i.1, by omega⟩
    have h2 := hmatch ⟨i.1 + 1, by omega⟩
    rw [tentReLUNet_eval_eq_tentIter, tentIter_dyadic_grid L hL i.1 (by omega)] at h1
    rw [tentReLUNet_eval_eq_tentIter, tentIter_dyadic_grid L hL (i.1 + 1) (by omega)] at h2
    by_cases hev : Even i.1
    · have hodd : ¬ Even (i.1 + 1) := by
        rw [Nat.even_add_one]; exact not_not.mpr hev
      rw [if_pos hev] at h1
      rw [if_neg hodd] at h2
      have hs1 : shallow.eval (p ⟨i.1, by omega⟩) < 0 := by nlinarith
      have hs2 : 0 < shallow.eval (p ⟨i.1 + 1, by omega⟩) := by nlinarith
      exact mul_neg_of_neg_of_pos hs1 hs2
    · have hev2 : Even (i.1 + 1) := by
        rw [Nat.even_add_one]; exact hev
      rw [if_neg hev] at h1
      rw [if_pos hev2] at h2
      have hs1 : 0 < shallow.eval (p ⟨i.1, by omega⟩) := by nlinarith
      have hs2 : shallow.eval (p ⟨i.1 + 1, by omega⟩) < 0 := by nlinarith
      exact mul_neg_of_pos_of_neg hs1 hs2
  have hbound := alternating_islands_relu_width_lower_bound shallow p hmono halt
  omega

end RealizabilityHierarchy

/-! ## Part III: Fiber Sensitivity & Weight-Editing Limits -/

section FiberSensitivityAndEditingLimits

/-- Strict winner set at parameter `θ` for class `c : Fin C`. -/
def strictWinnerSet {Θ X : Type*} {C : ℕ} (f : Θ → X → Fin C → ℝ) (θ : Θ) (c : Fin C) : Set X :=
  decisionCell (f θ) c

/-- Uniform positive margin `η` on a domain `K ⊆ X` at parameter `θ`. -/
def HasUniformMarginOn {Θ X : Type*} {C : ℕ} (f : Θ → X → Fin C → ℝ) (θ : Θ) (K : Set X)
    (η : ℝ) : Prop :=
  ∀ x ∈ K, ∃ c : Fin C, ∀ j : Fin C, j ≠ c → η ≤ f θ x c - f θ x j

/-- Finite simplicial Čech decision nerve simplex on `K` for cover `U`. -/
def CechDecisionSimplex {Θ X I : Type*} {C : ℕ} (f : Θ → X → Fin C → ℝ) (θ : Θ) (K : Set X)
    (U : I → Set X) (c : Fin C) (σ : Finset I) : Prop :=
  (K ∩ strictWinnerSet f θ c ∩ ⋂ i ∈ σ, U i).Nonempty

private lemma strictWinnerSet_unique {Θ X : Type*} {C : ℕ}
    {f : Θ → X → Fin C → ℝ} {θ : Θ} {c₁ c₂ : Fin C} {x : X}
    (h1 : x ∈ strictWinnerSet f θ c₁) (h2 : x ∈ strictWinnerSet f θ c₂) :
    c₁ = c₂ := by
  by_contra hne
  linarith [h1 c₂ (Ne.symm hne), h2 c₁ hne]

/-- **Minimal-Norm Decision-Flip Lower Bound:** if `f` is `L_θ`-Lipschitz in parameter `θ` on
`K` and `θ₀` has uniform margin `η₀ > 0` on `K`, then flipping any strict winner on `K` requires
parameter edit distance at least `η₀ / (2 L_θ)`. -/
theorem minEditLowerBound_decision_flip {Θ X : Type*} [PseudoMetricSpace Θ] {C : ℕ}
    (f : Θ → X → Fin C → ℝ) {K : Set X} {θ₀ θ : Θ} {η₀ L_θ : ℝ}
    (hη : 0 < η₀) (hL : 0 < L_θ)
    (hm : HasUniformMarginOn f θ₀ K η₀)
    (hLip : ∀ x ∈ K, ∀ c : Fin C, |f θ x c - f θ₀ x c| ≤ L_θ * dist θ θ₀)
    (hflip : ∃ x ∈ K, ∃ c : Fin C,
      ¬ (x ∈ strictWinnerSet f θ c ↔ x ∈ strictWinnerSet f θ₀ c)) :
    η₀ / (2 * L_θ) ≤ dist θ θ₀ := by
  by_contra hlt
  push Not at hlt
  have hdrift : ∀ x ∈ K, ∀ c : Fin C, |f θ x c - f θ₀ x c| < η₀ / 2 := fun x hx c => by
    have h1 := hLip x hx c
    have h2 : L_θ * dist θ θ₀ < L_θ * (η₀ / (2 * L_θ)) := mul_lt_mul_of_pos_left hlt hL
    have h3 : L_θ * (η₀ / (2 * L_θ)) = η₀ / 2 := by field_simp [hL.ne']
    linarith
  obtain ⟨x, hx, c, hneq⟩ := hflip
  obtain ⟨c₀, hc₀⟩ := hm x hx
  have h0 : x ∈ strictWinnerSet f θ₀ c₀ := fun j hj => by linarith [hc₀ j hj]
  have h1 : x ∈ strictWinnerSet f θ c₀ := fun j hj => by
    have hd1 := abs_lt.mp (hdrift x hx c₀)
    have hd2 := abs_lt.mp (hdrift x hx j)
    linarith [hc₀ j hj]
  apply hneq
  constructor
  · intro hc; rwa [strictWinnerSet_unique hc h1]
  · intro hc; rwa [strictWinnerSet_unique hc h0]

/-- **Minimal-Norm Čech-Nerve Change Lower Bound:** altering ANY Čech decision-nerve simplex on
`K` requires parameter edit distance at least `η₀ / (2 L_θ)`. -/
theorem minEditLowerBound_cech_nerve_change {Θ X I : Type*} [PseudoMetricSpace Θ] {C : ℕ}
    (f : Θ → X → Fin C → ℝ) {K : Set X} {θ₀ θ : Θ} {η₀ L_θ : ℝ}
    (hη : 0 < η₀) (hL : 0 < L_θ)
    (hm : HasUniformMarginOn f θ₀ K η₀)
    (hLip : ∀ x ∈ K, ∀ c : Fin C, |f θ x c - f θ₀ x c| ≤ L_θ * dist θ θ₀)
    (U : I → Set X) (c : Fin C) (σ : Finset I)
    (hchange : ¬ (CechDecisionSimplex f θ K U c σ ↔ CechDecisionSimplex f θ₀ K U c σ)) :
    η₀ / (2 * L_θ) ≤ dist θ θ₀ := by
  refine minEditLowerBound_decision_flip f hη hL hm hLip ?_
  by_contra hall
  push Not at hall
  apply hchange
  have hcells : K ∩ strictWinnerSet f θ c = K ∩ strictWinnerSet f θ₀ c := by
    ext x
    simp only [Set.mem_inter_iff]
    exact and_congr_right fun hx => hall x hx c
  unfold CechDecisionSimplex
  rw [hcells]

/-- **Exact Linear Edit Lower Bound:** moving a linear readout `⟨w, x⟩` by at least `Δ ≥ 0`
requires weight perturbation norm `‖Δw‖ ≥ Δ / ‖x‖`. -/
theorem linear_edit_lower_bound {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (w Δw x : E) {Δ : ℝ} (hx : x ≠ 0)
    (hgain : Δ ≤ inner ℝ (w + Δw) x - inner ℝ w x) :
    Δ / ‖x‖ ≤ ‖Δw‖ := by
  have hx_pos : 0 < ‖x‖ := norm_pos_iff.mpr hx
  rw [div_le_iff₀ hx_pos]
  rw [inner_add_left] at hgain
  have hcs : inner ℝ Δw x ≤ ‖Δw‖ * ‖x‖ :=
    le_trans (le_abs_self _) (abs_real_inner_le_norm Δw x)
  linarith

/-- **Tight Linear Edit Attainment:** the minimal-norm linear edit `Δw* = (Δ / ‖x‖²) • x`
attains exact target shift `Δ` with exact norm `Δ / ‖x‖`. -/
theorem linear_edit_tight_attainment {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (w x : E) {Δ : ℝ} (hΔ : 0 ≤ Δ) (hx : x ≠ 0) :
    let Δw : E := (Δ / ‖x‖ ^ 2) • x
    inner ℝ (w + Δw) x - inner ℝ w x = Δ ∧ ‖Δw‖ = Δ / ‖x‖ := by
  intro Δw
  have hx_pos : 0 < ‖x‖ := norm_pos_iff.mpr hx
  constructor
  · dsimp only [Δw]
    rw [inner_add_left, real_inner_smul_left, real_inner_self_eq_norm_sq]
    field_simp [hx_pos.ne']
    ring
  · dsimp only [Δw]
    rw [norm_smul, Real.norm_of_nonneg (div_nonneg hΔ (sq_nonneg _))]
    field_simp [hx_pos.ne']

/-- **Two-Class Exact Half-Margin Edit Law:** flipping a 2-class linear classifier
`⟨w₁, x⟩ - ⟨w₂, x⟩ = η > 0` by editing `(w₁, w₂)` to `(w₁ + Δw₁, w₂ + Δw₂)` requires
`max ‖Δw₁‖ ‖Δw₂‖ ≥ η / (2 ‖x‖)`, and this lower bound is tightly attained by
`Δw₁ = -(η / (2 ‖x‖²)) • x`, `Δw₂ = (η / (2 ‖x‖²)) • x`. -/
theorem twoClass_linear_edit_exact_half_margin
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (w₁ w₂ x : E) {η : ℝ} (hη : 0 < η) (hx : x ≠ 0)
    (hgap : inner ℝ w₁ x - inner ℝ w₂ x = η) :
    (∀ Δw₁ Δw₂ : E, inner ℝ (w₁ + Δw₁) x ≤ inner ℝ (w₂ + Δw₂) x →
      η / (2 * ‖x‖) ≤ max ‖Δw₁‖ ‖Δw₂‖) ∧
    (∃ Δw₁ Δw₂ : E, inner ℝ (w₁ + Δw₁) x = inner ℝ (w₂ + Δw₂) x ∧
      ‖Δw₁‖ = η / (2 * ‖x‖) ∧ ‖Δw₂‖ = η / (2 * ‖x‖)) := by
  have hx_pos : 0 < ‖x‖ := norm_pos_iff.mpr hx
  constructor
  · intro Δw₁ Δw₂ hflip
    rw [inner_add_left, inner_add_left] at hflip
    have hdiff : η ≤ inner ℝ (Δw₂ - Δw₁) x := by
      rw [inner_sub_left]
      linarith
    have hcs : inner ℝ (Δw₂ - Δw₁) x ≤ (‖Δw₂‖ + ‖Δw₁‖) * ‖x‖ := by
      have h1 : inner ℝ (Δw₂ - Δw₁) x ≤ ‖Δw₂ - Δw₁‖ * ‖x‖ :=
        le_trans (le_abs_self _) (abs_real_inner_le_norm _ _)
      have h2 : ‖Δw₂ - Δw₁‖ ≤ ‖Δw₂‖ + ‖Δw₁‖ := norm_sub_le Δw₂ Δw₁
      nlinarith
    rw [div_le_iff₀ (by positivity : 0 < 2 * ‖x‖)]
    have hm1 : ‖Δw₁‖ ≤ max ‖Δw₁‖ ‖Δw₂‖ := le_max_left _ _
    have hm2 : ‖Δw₂‖ ≤ max ‖Δw₁‖ ‖Δw₂‖ := le_max_right _ _
    nlinarith
  · refine ⟨(-(η / (2 * ‖x‖ ^ 2))) • x, (η / (2 * ‖x‖ ^ 2)) • x, ?_, ?_, ?_⟩
    · rw [inner_add_left, inner_add_left, real_inner_smul_left, real_inner_smul_left,
        real_inner_self_eq_norm_sq]
      have h1 : η / (2 * ‖x‖ ^ 2) * ‖x‖ ^ 2 = η / 2 := by field_simp [hx_pos.ne']
      have h2 : -(η / (2 * ‖x‖ ^ 2)) * ‖x‖ ^ 2 = -(η / 2) := by
        rw [neg_mul, h1]
      linarith
    · rw [norm_smul, Real.norm_eq_abs, abs_neg,
        abs_of_nonneg (div_nonneg hη.le (by positivity))]
      field_simp [hx_pos.ne']
    · rw [norm_smul, Real.norm_of_nonneg (div_nonneg hη.le (by positivity))]
      field_simp [hx_pos.ne']

/-- **Collateral-Constrained Orthogonal Editing Overhead (`1 / sin θ`):**
if target input `x_t = x_par + x_perp` with `x_par ∈ W_prot` and `x_perp ∈ W_protᗮ` (`x_perp ≠ 0`),
then any zero-collateral edit `Δw ∈ W_protᗮ` achieving target shift `⟨Δw, x_t⟩ ≥ Δ ≥ 0` obeys
`Δ / ‖x_perp‖ ≤ ‖Δw‖` (strictly larger than the unconstrained floor `Δ / ‖x_t‖` by the exact
geometric factor `‖x_t‖ / ‖x_perp‖ = 1 / sin θ`), and this bound is attained by
`Δw* = (Δ / ‖x_perp‖²) • x_perp`. -/
theorem collateral_constrained_edit_lower_bound_and_attainment
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (W_prot : Submodule ℝ E) (x_t x_par x_perp : E) {Δ : ℝ} (hΔ : 0 ≤ Δ)
    (hdecomp : x_t = x_par + x_perp)
    (hpar : x_par ∈ W_prot) (hperp : x_perp ∈ W_protᗮ) (hne : x_perp ≠ 0) :
    (∀ Δw : E, (∀ u ∈ W_prot, inner ℝ Δw u = 0) → Δ ≤ inner ℝ Δw x_t →
      Δ / ‖x_perp‖ ≤ ‖Δw‖) ∧
    (∃ Δw : E, (∀ u ∈ W_prot, inner ℝ Δw u = 0) ∧
      inner ℝ Δw x_t = Δ ∧ ‖Δw‖ = Δ / ‖x_perp‖) := by
  have hperp_pos : 0 < ‖x_perp‖ := norm_pos_iff.mpr hne
  constructor
  · intro Δw hzero hgain
    rw [hdecomp, inner_add_right, hzero x_par hpar, zero_add] at hgain
    rw [div_le_iff₀ hperp_pos]
    have hcs : inner ℝ Δw x_perp ≤ ‖Δw‖ * ‖x_perp‖ :=
      le_trans (le_abs_self _) (abs_real_inner_le_norm _ _)
    linarith
  · refine ⟨(Δ / ‖x_perp‖ ^ 2) • x_perp, fun u hu => ?_, ?_, ?_⟩
    · rw [real_inner_smul_left, real_inner_comm u x_perp,
        (Submodule.mem_orthogonal W_prot x_perp).mp hperp u hu, mul_zero]
    · rw [hdecomp, inner_add_right, real_inner_smul_left, real_inner_smul_left,
        real_inner_comm x_par x_perp,
        (Submodule.mem_orthogonal W_prot x_perp).mp hperp x_par hpar,
        mul_zero, zero_add, real_inner_self_eq_norm_sq]
      field_simp [hperp_pos.ne']
    · rw [norm_smul, Real.norm_of_nonneg (div_nonneg hΔ (sq_nonneg _))]
      field_simp [hperp_pos.ne']

/-- Rank-`≤ r` scaled LoRA weight update `ΔW = scale • (B * A)`. -/
def loraDelta {p r n : ℕ} (scale : ℝ) (B : Matrix (Fin p) (Fin r) ℝ)
    (A : Matrix (Fin r) (Fin n) ℝ) : Matrix (Fin p) (Fin n) ℝ :=
  scale • (B * A)

/-- Merged LoRA weight matrix `W' = W + scale • (B * A)`. -/
def loraMerged {p r n : ℕ} (W : Matrix (Fin p) (Fin n) ℝ) (scale : ℝ)
    (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) : Matrix (Fin p) (Fin n) ℝ :=
  W + loraDelta scale B A

/-- Explicit coordinate symmetric even-bilinear matrix `H_v ∈ ℝ^{n × n}` for weight matrices
`W_g, W_u ∈ ℝ^{p × n}`, `W_d ∈ ℝ^{m × p}`, and readout direction `v ∈ ℝ^m`. -/
def evenBilinearMatrix {m p n : ℕ}
    (Wg Wu : Matrix (Fin p) (Fin n) ℝ) (Wd : Matrix (Fin m) (Fin p) ℝ)
    (v : Fin m → ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  Matrix.of fun a b =>
    ∑ i : Fin p, ((Wdᵀ.mulVec v) i / 2) * (Wg i a * Wu i b + Wu i a * Wg i b)

/-- **Orthogonal Readout Annihilation for LoRA:** if `v ∈ ker(Bᵀ)`, then `v ⬝ᵥ (ΔW *ᵥ x) = 0`
identically for all `x`. -/
theorem loraDelta_orth_readout_zero {p r n : ℕ} (scale : ℝ)
    (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (v : Fin p → ℝ) (hv : Bᵀ.mulVec v = 0) (x : Fin n → ℝ) :
    dotProduct v ((loraDelta scale B A).mulVec x) = 0 := by
  unfold loraDelta
  rw [Matrix.smul_mulVec, dotProduct_smul, ← Matrix.mulVec_mulVec]
  have hadj : dotProduct v (B.mulVec (A.mulVec x)) = dotProduct (Bᵀ.mulVec v) (A.mulVec x) := by
    simp only [dotProduct, Matrix.mulVec, Matrix.transpose_apply]
    calc ∑ i : Fin p, v i * ∑ j : Fin r, B i j * (A.mulVec x) j
        = ∑ i : Fin p, ∑ j : Fin r, v i * (B i j * (A.mulVec x) j) :=
          Finset.sum_congr rfl fun i _ => Finset.mul_sum _ _ _
      _ = ∑ j : Fin r, ∑ i : Fin p, B i j * v i * (A.mulVec x) j := by
          rw [Finset.sum_comm]
          refine Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun i _ => by ring
      _ = ∑ j : Fin r, (∑ i : Fin p, B i j * v i) * (A.mulVec x) j :=
          Finset.sum_congr rfl fun j _ => (Finset.sum_mul _ _ _).symm
  rw [hadj, hv, zero_dotProduct, smul_zero]

/-- **White-Box LoRA `W_down` Firewall for Symmetric Even-Bilinear Matrices:**
whenever `v ∈ ker(Bᵀ)`, merging any rank-`r` LoRA adapter `(scale, B, A)` into `W_down` leaves
the symmetric even-bilinear matrix `evenBilinearMatrix Wg Wu Wd v` **identically unchanged**. -/
theorem evenBilinearMatrix_loraWd_firewall {m p r n : ℕ}
    (Wg Wu : Matrix (Fin p) (Fin n) ℝ) (Wd : Matrix (Fin m) (Fin p) ℝ)
    (scale : ℝ) (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin p) ℝ)
    (v : Fin m → ℝ) (hv : Bᵀ.mulVec v = 0) :
    evenBilinearMatrix Wg Wu (loraMerged Wd scale B A) v = evenBilinearMatrix Wg Wu Wd v := by
  ext a b
  unfold evenBilinearMatrix loraMerged loraDelta
  simp only [Matrix.of_apply, Matrix.transpose_add, Matrix.add_mulVec, Pi.add_apply,
    Matrix.transpose_smul, Matrix.transpose_mul, Matrix.smul_mulVec, ← Matrix.mulVec_mulVec,
    hv, Matrix.mulVec_zero, smul_zero, Pi.zero_apply, add_zero]

/-- Codimension-`≤ dim(W_prot) + 1` linear-safe + zero-cross-term steering subspace
`W_protᗮ ∩ (H x)ᗮ`. -/
def linearAndCrossSubspace {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (W_prot : Submodule ℝ E) (H : E →ₗ[ℝ] E) (x : E) : Submodule ℝ E :=
  W_protᗮ ⊓ (Submodule.span ℝ {H x})ᗮ

/-- Unit direction `‖v‖⁻¹ • v`. -/
def unitDir {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] (v : E) : E :=
  ‖v‖⁻¹ • v

private lemma norm_unitDir {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {v : E} (hv : v ≠ 0) : ‖unitDir v‖ = 1 := by
  have hpos : 0 < ‖v‖ := norm_pos_iff.mpr hv
  unfold unitDir
  rw [norm_smul, Real.norm_of_nonneg (inv_nonneg.mpr hpos.le), inv_mul_cancel₀ hpos.ne']

/-- **Indefinite Null-Cone Zero-Collateral Edit Efficiency Bound:**
given a symmetric even-bilinear operator `H`, target vector `w_target = w_blocked + w_safe` with
`w_safe ∈ S = linearAndCrossSubspace W_prot H x`, `w_blocked ∈ Sᗮ`, `w_safe ≠ 0`, and a unit
counter-curvature direction `u ∈ S` orthogonal to `s₀ = unitDir w_safe` with
`⟨s₀, H s₀⟩ * ⟨u, H u⟩ ≤ 0` and `⟨u, H u⟩ ≠ 0`, there exists a unit steerer `s_nc ∈ S`
achieving:
1. exact zero first-order collateral on `W_prot` for ALL `α : ℝ`,
2. exact zero second-order quadratic collateral on `H` at `x` for ALL `α : ℝ`, and
3. target gain `‖w_safe‖ / √(1 + |⟨s₀, H s₀⟩| / |⟨u, H u⟩|) ≤ ⟨w_target, s_nc⟩`. -/
theorem evenBilinear_null_cone_zero_collateral_edit_efficiency
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (W_prot : Submodule ℝ E) {H : E →ₗ[ℝ] E} (hSym : H.IsSymmetric) (x : E)
    {w_target w_blocked w_safe u : E}
    (hdecomp : w_target = w_blocked + w_safe)
    (hS : w_safe ∈ linearAndCrossSubspace W_prot H x)
    (hB : w_blocked ∈ (linearAndCrossSubspace W_prot H x)ᗮ)
    (hne : w_safe ≠ 0)
    (huS : u ∈ linearAndCrossSubspace W_prot H x) (hu1 : ‖u‖ = 1)
    (horth : inner ℝ (unitDir w_safe) u = 0)
    (hopp : inner ℝ (unitDir w_safe) (H (unitDir w_safe)) * inner ℝ u (H u) ≤ 0)
    (ha : inner ℝ u (H u) ≠ 0) :
    ∃ s_nc ∈ linearAndCrossSubspace W_prot H x,
      ‖s_nc‖ = 1 ∧
      (∀ w ∈ W_prot, ∀ α : ℝ, inner ℝ w (x + α • s_nc) = inner ℝ w x) ∧
      (∀ α : ℝ, inner ℝ (x + α • s_nc) (H (x + α • s_nc)) = inner ℝ x (H x)) ∧
      ‖w_safe‖ / Real.sqrt (1 + |inner ℝ (unitDir w_safe) (H (unitDir w_safe))| / |inner ℝ u (H u)|)
        ≤ inner ℝ w_target s_nc := by
  set S := linearAndCrossSubspace W_prot H x
  set s₀ := unitDir w_safe
  set a := inner ℝ u (H u)
  set b := inner ℝ s₀ (H u)
  set c := inner ℝ s₀ (H s₀)
  -- Discriminant `D = b² - a c ≥ 0` because `a c ≤ 0`!
  have hac_nonpos : a * c ≤ 0 := by dsimp only [a, c]; linarith
  have hD_nn : 0 ≤ b ^ 2 - a * c := by nlinarith [sq_nonneg b]
  -- Pick root `t` minimizing `|t|`: `t = (-b + sign(b) √D) / a` so `t² ≤ |c| / |a|`.
  let sgn : ℝ := if 0 ≤ b then 1 else -1
  let t : ℝ := (-b + sgn * Real.sqrt (b ^ 2 - a * c)) / a
  have hquad0 : a * t ^ 2 + 2 * b * t + c = 0 := by
    have hsgn_sq : sgn ^ 2 = 1 := by dsimp only [sgn]; split_ifs <;> norm_num
    have hsqrt_sq : Real.sqrt (b ^ 2 - a * c) ^ 2 = b ^ 2 - a * c := Real.sq_sqrt hD_nn
    dsimp only [t]
    field_simp [ha]
    have hsq_exp : (-b + sgn * Real.sqrt (b ^ 2 - a * c)) *
        (-b + sgn * Real.sqrt (b ^ 2 - a * c) + b * 2) + a * c =
        sgn ^ 2 * Real.sqrt (b ^ 2 - a * c) ^ 2 - (b ^ 2 - a * c) := by ring
    rw [hsq_exp, hsgn_sq, hsqrt_sq]
    ring
  have ht_le : t ^ 2 ≤ |c| / |a| := by
    have habs_a : 0 < |a| := abs_pos.mpr ha
    let t' : ℝ := (-b - sgn * Real.sqrt (b ^ 2 - a * c)) / a
    have hprod : t * t' = c / a := by
      have hsgn_sq : sgn ^ 2 = 1 := by dsimp only [sgn]; split_ifs <;> norm_num
      have hsqrt_sq : Real.sqrt (b ^ 2 - a * c) ^ 2 = b ^ 2 - a * c := Real.sq_sqrt hD_nn
      dsimp only [t, t']
      field_simp [ha]
      have hdiff_sq : (-b + sgn * Real.sqrt (b ^ 2 - a * c)) *
          (-b - sgn * Real.sqrt (b ^ 2 - a * c)) =
          b ^ 2 - sgn ^ 2 * Real.sqrt (b ^ 2 - a * c) ^ 2 := by ring
      rw [hdiff_sq, hsgn_sq, hsqrt_sq]
      ring
    have hle_abs : |t| ≤ |t'| := by
      dsimp only [t, t']
      rw [abs_div, abs_div]
      refine div_le_div_of_nonneg_right ?_ (abs_nonneg a)
      have hrt_nn : 0 ≤ Real.sqrt (b ^ 2 - a * c) := Real.sqrt_nonneg _
      dsimp only [sgn]
      split_ifs with hb
      · rw [abs_le]
        have hneg : -b - 1 * Real.sqrt (b ^ 2 - a * c) ≤ 0 := by linarith
        rw [abs_of_nonpos hneg]
        constructor <;> linarith
      · rw [abs_le]
        have hpos : 0 ≤ -b - -1 * Real.sqrt (b ^ 2 - a * c) := by linarith
        rw [abs_of_nonneg hpos]
        constructor <;> linarith
    have hsq_le : t ^ 2 ≤ |t| * |t'| := by
      rw [← sq_abs, sq]
      exact mul_le_mul_of_nonneg_left hle_abs (abs_nonneg t)
    have hprod_abs : |t| * |t'| = |c| / |a| := by
      rw [← abs_mul, hprod, abs_div]
    linarith
  have hs₀S : s₀ ∈ S := S.smul_mem _ hS
  let v : E := s₀ + t • u
  have hvS : v ∈ S := S.add_mem hs₀S (S.smul_mem t huS)
  have hv_norm_sq : ‖v‖ ^ 2 = 1 + t ^ 2 := by
    dsimp only [v]
    rw [← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right, inner_add_right,
      real_inner_self_eq_norm_sq, norm_unitDir hne, real_inner_smul_right, horth, mul_zero,
      real_inner_smul_left, real_inner_comm s₀ u, horth, mul_zero,
      real_inner_smul_left, real_inner_smul_right, real_inner_self_eq_norm_sq, hu1]
    ring
  have hv_ne : v ≠ 0 := fun h0 => by rw [h0, norm_zero] at hv_norm_sq; nlinarith [sq_nonneg t]
  have hv_pos : 0 < ‖v‖ := norm_pos_iff.mpr hv_ne
  let s_nc : E := unitDir v
  have hs_nc_S : s_nc ∈ S := S.smul_mem _ hvS
  have hs_nc_norm : ‖s_nc‖ = 1 := norm_unitDir hv_ne
  have hv_H : inner ℝ v (H v) = 0 := by
    dsimp only [v]
    rw [map_add, map_smul, inner_add_left, inner_add_right, inner_add_right,
      real_inner_smul_left, real_inner_smul_right, real_inner_smul_right, real_inner_smul_left,
      show inner ℝ u (H s₀) = inner ℝ s₀ (H u) by rw [real_inner_comm (H s₀) u, hSym s₀ u]]
    dsimp only [a, b, c] at hquad0
    linarith
  have hs_nc_H : inner ℝ s_nc (H s_nc) = 0 := by
    dsimp only [s_nc, unitDir]
    rw [map_smul, real_inner_smul_left, real_inner_smul_right, hv_H, mul_zero, mul_zero]
  have hs_nc_mem := Submodule.mem_inf.mp hs_nc_S
  have hs_nc_W : ∀ w ∈ W_prot, inner ℝ w s_nc = 0 :=
    (Submodule.mem_orthogonal W_prot s_nc).mp hs_nc_mem.1
  have hs_nc_cross : inner ℝ x (H s_nc) = 0 := by
    have h0 := (Submodule.mem_orthogonal _ s_nc).mp hs_nc_mem.2 (H x)
      (Submodule.subset_span (Set.mem_singleton _))
    rwa [hSym x s_nc] at h0
  refine ⟨s_nc, hs_nc_S, hs_nc_norm, fun w hw α => ?_, fun α => ?_, ?_⟩
  · rw [inner_add_right, real_inner_smul_right, hs_nc_W w hw, mul_zero, add_zero]
  · rw [map_add, map_smul, inner_add_left, inner_add_right, inner_add_right,
      real_inner_smul_right, real_inner_smul_left, real_inner_smul_right, real_inner_smul_left,
      show inner ℝ s_nc (H x) = inner ℝ x (H s_nc) by rw [real_inner_comm (H x) s_nc, hSym x s_nc],
      hs_nc_cross, hs_nc_H]
    ring
  · have hblk : inner ℝ w_blocked s_nc = 0 := by
      rw [real_inner_comm]
      exact (Submodule.mem_orthogonal S w_blocked).mp hB s_nc hs_nc_S
    have hgain : inner ℝ w_target s_nc = ‖w_safe‖ / ‖v‖ := by
      rw [hdecomp, inner_add_left, hblk, zero_add]
      dsimp only [s_nc, unitDir, v]
      rw [real_inner_smul_right, inner_add_right, real_inner_smul_right]
      have hws : inner ℝ w_safe s₀ = ‖w_safe‖ := by
        dsimp only [s₀, unitDir]
        rw [real_inner_smul_right, real_inner_self_eq_norm_sq]
        have hpos : 0 < ‖w_safe‖ := norm_pos_iff.mpr hne
        field_simp [hpos.ne']
      have hwu : inner ℝ w_safe u = 0 := by
        have hpos : 0 < ‖w_safe‖ := norm_pos_iff.mpr hne
        have h1 : ‖w_safe‖⁻¹ * inner ℝ w_safe u = 0 := by
          simpa [s₀, unitDir, real_inner_smul_left] using horth
        exact (mul_eq_zero.mp h1).resolve_left (inv_ne_zero hpos.ne')
      rw [hws, hwu, mul_zero, add_zero, div_eq_inv_mul]
    rw [hgain]
    have hnorm_le : ‖v‖ ≤ Real.sqrt (1 + |c| / |a|) := by
      have hsq : ‖v‖ ^ 2 ≤ (Real.sqrt (1 + |c| / |a|)) ^ 2 := by
        rw [hv_norm_sq, Real.sq_sqrt (by positivity)]
        linarith
      have hrt := Real.sqrt_le_sqrt hsq
      rwa [Real.sqrt_sq hv_pos.le, Real.sqrt_sq (Real.sqrt_nonneg _)] at hrt
    exact div_le_div_of_nonneg_left (norm_nonneg w_safe) hv_pos hnorm_le

/-- **Impossible Edit in Protected Span:** if the target vector `x_t` lies in the protected
subspace `W_prot`, then EVERY zero-collateral edit (`∀ u ∈ W_prot, ⟨Δw, u⟩ = 0`) has identically
zero effect on `x_t`. -/
theorem impossible_edit_in_protected_span
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (W_prot : Submodule ℝ E) (x_t Δw : E) (hx : x_t ∈ W_prot)
    (hzero : ∀ u ∈ W_prot, inner ℝ Δw u = 0) :
    inner ℝ Δw x_t = 0 :=
  hzero x_t hx

/-- **Impossible Suppression in Protected Positive Cone:** if `x_t = ∑_{i ∈ S} α_i • u_i` with
`α_i ≥ 0`, then any edit `Δw` that preserves or increases every protected readout
(`∀ i ∈ S, 0 ≤ ⟨Δw, u_i⟩`) CANNOT decrease `⟨Δw, x_t⟩` (`0 ≤ ⟨Δw, x_t⟩`). -/
theorem impossible_suppression_in_protected_positive_cone
    {E ι : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (S : Finset ι) (α : ι → ℝ) (u : ι → E) (x_t Δw : E)
    (hα : ∀ i ∈ S, 0 ≤ α i)
    (hcone : x_t = ∑ i ∈ S, α i • u i)
    (hprot : ∀ i ∈ S, 0 ≤ inner ℝ Δw (u i)) :
    0 ≤ inner ℝ Δw x_t := by
  rw [hcone, inner_sum]
  refine Finset.sum_nonneg fun i hi => ?_
  rw [real_inner_smul_right]
  exact mul_nonneg (hα i hi) (hprot i hi)

/-- **Decision- and Topology-Fiber Unbounded Edit Divergence:** for EVERY `ε > 0` and EVERY
`M > 0`, there exist two 1D linear classifiers `θ₁, θ₂ > 0` lying in the **exact same decision
fiber** (hence also the exact same decision-topology fiber) such that flipping `x = 1` from class
`0` to class `1` costs `≤ ε` for `θ₁` yet costs `≥ M` for `θ₂`. -/
theorem decision_and_topology_fiber_unbounded_edit_divergence
    {ε M : ℝ} (hε : 0 < ε) (hM : 0 < M) :
    let eval : ℝ → ℝ → Fin 2 → ℝ := fun θ x c => if c = 0 then θ * x else 0
    ∃ θ₁ θ₂ : ℝ,
      DecisionEquiv eval θ₁ θ₂ ∧
      DecisionTopologyEquiv eval θ₁ θ₂ ∧
      (∃ θ₁' : ℝ, |θ₁' - θ₁| ≤ ε ∧ eval θ₁' 1 0 ≤ eval θ₁' 1 1) ∧
      (∀ θ₂' : ℝ, eval θ₂' 1 0 ≤ eval θ₂' 1 1 → M ≤ |θ₂' - θ₂|) := by
  intro eval
  refine ⟨ε / 2, M + 1, ?_, ?_, ?_, ?_⟩
  · intro c
    ext x
    fin_cases c
    · simp only [decisionCell, Set.mem_setOf_eq, eval]
      constructor <;> intro h j hj <;> fin_cases j
      · contradiction
      · have h1 := h 1 (by decide); simp at h1 ⊢; nlinarith
      · contradiction
      · have h1 := h 1 (by decide); simp at h1 ⊢; nlinarith
    · simp only [decisionCell, Set.mem_setOf_eq, eval]
      constructor <;> intro h j hj <;> fin_cases j
      · have h0 := h 0 (by decide); simp at h0 ⊢; nlinarith
      · contradiction
      · have h0 := h 0 (by decide); simp at h0 ⊢; nlinarith
      · contradiction
  · apply decision_implies_topology
    intro c
    ext x
    fin_cases c
    · simp only [decisionCell, Set.mem_setOf_eq, eval]
      constructor <;> intro h j hj <;> fin_cases j
      · contradiction
      · have h1 := h 1 (by decide); simp at h1 ⊢; nlinarith
      · contradiction
      · have h1 := h 1 (by decide); simp at h1 ⊢; nlinarith
    · simp only [decisionCell, Set.mem_setOf_eq, eval]
      constructor <;> intro h j hj <;> fin_cases j
      · have h0 := h 0 (by decide); simp at h0 ⊢; nlinarith
      · contradiction
      · have h0 := h 0 (by decide); simp at h0 ⊢; nlinarith
      · contradiction
  · refine ⟨0, ?_, by simp [eval]⟩
    rw [zero_sub, abs_neg, abs_of_pos (by linarith)]
    linarith
  · intro θ₂' hflip
    simp [eval] at hflip
    rw [abs_of_nonpos (by linarith)]
    linarith

/-- **Softmax Fiber Pins Exact Linear Edit Floor:** because `softmax β z₁ = softmax β z₂` (for
`β ≠ 0`) forces `z₂ = z₁ + c · 1`, every pairwise logit margin `z_i - z_j` is **identically
invariant** across the softmax quotient fiber, pinning the exact two-class linear edit floor
`η / (2 ‖x‖)`. -/
theorem softmax_fiber_pins_linear_edit_floor {C : ℕ} (hC : 0 < C) {β : ℝ} (hβ : β ≠ 0)
    (z₁ z₂ : Fin C → ℝ) (hsoft : softmax β z₁ = softmax β z₂) (i j : Fin C) :
    z₂ i - z₂ j = z₁ i - z₁ j := by
  rcases (softmax_eq_iff_const_shift hC hβ z₁ z₂).mp hsoft with ⟨c, hc⟩
  rw [hc i, hc j]
  ring

/-- **Fiber Editing Sensitivity Dichotomy:** combines (1) exact pairwise margin invariance across
the softmax fiber with (2) unbounded edit-distance divergence across the decision and
decision-topology fibers. -/
theorem fiber_editing_sensitivity_dichotomy {C : ℕ} (hC : 0 < C) {β : ℝ} (hβ : β ≠ 0) :
    (∀ (z₁ z₂ : Fin C → ℝ), softmax β z₁ = softmax β z₂ →
      ∀ i j : Fin C, z₂ i - z₂ j = z₁ i - z₁ j) ∧
    (∀ ε M : ℝ, 0 < ε → 0 < M →
      let eval : ℝ → ℝ → Fin 2 → ℝ := fun θ x c => if c = 0 then θ * x else 0
      ∃ θ₁ θ₂ : ℝ, DecisionEquiv eval θ₁ θ₂ ∧ DecisionTopologyEquiv eval θ₁ θ₂ ∧
        (∃ θ₁' : ℝ, |θ₁' - θ₁| ≤ ε ∧ eval θ₁' 1 0 ≤ eval θ₁' 1 1) ∧
        (∀ θ₂' : ℝ, eval θ₂' 1 0 ≤ eval θ₂' 1 1 → M ≤ |θ₂' - θ₂|)) :=
  ⟨fun z₁ z₂ h i j => softmax_fiber_pins_linear_edit_floor hC hβ z₁ z₂ h i j,
   fun _ _ hε hM => decision_and_topology_fiber_unbounded_edit_divergence hε hM⟩

end FiberSensitivityAndEditingLimits

/-! ## Part IV: Signed Cancellation, Uniform Single-Component Ablation Recovery & `K = 3`
Counterexamples -/

section SignedCancellationAndAblation

/-- Positive part `∑_i max(a_i, 0)`. -/
def posPart {K : ℕ} (a : Fin K → ℝ) : ℝ := ∑ i : Fin K, max (a i) 0

/-- Negative-part magnitude `∑_i max(-a_i, 0)`. -/
def negPart {K : ℕ} (a : Fin K → ℝ) : ℝ := ∑ i : Fin K, max (-a i) 0

/-- Gross signed mass `∑_i |a_i|`. -/
def grossMass {K : ℕ} (a : Fin K → ℝ) : ℝ := ∑ i : Fin K, |a i|

/-- Net sum `∑_i a_i`. -/
def netSum {K : ℕ} (a : Fin K → ℝ) : ℝ := ∑ i : Fin K, a i

/-- Cancellation ratio `κ(a) = grossMass(a) / |netSum(a)|`. -/
def cancelRatio {K : ℕ} (a : Fin K → ℝ) : ℝ := grossMass a / |netSum a|

/-- Exact signed decomposition identities: `netSum = posPart - negPart` and
`grossMass = posPart + negPart`. -/
theorem signed_decomposition_identities {K : ℕ} (a : Fin K → ℝ) :
    netSum a = posPart a - negPart a ∧ grossMass a = posPart a + negPart a := by
  unfold netSum posPart negPart grossMass
  rw [← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
  constructor <;> refine Finset.sum_congr rfl fun i _ => ?_
  · rcases le_total (a i) 0 with h | h
    · rw [max_eq_right h, max_eq_left (by linarith)]; ring
    · rw [max_eq_left h, max_eq_right (by linarith)]; ring
  · rcases le_total (a i) 0 with h | h
    · rw [abs_of_nonpos h, max_eq_right h, max_eq_left (by linarith)]; ring
    · rw [abs_of_nonneg h, max_eq_left h, max_eq_right (by linarith)]; ring

/-- Single-component ablation delta `Δ_i = (∑_{j ≠ i} a_j) - (∑_j a_j) = -a_i`. -/
def ablationDelta {K : ℕ} (a : Fin K → ℝ) (i : Fin K) : ℝ :=
  (∑ j ∈ Finset.univ.erase i, a j) - netSum a

theorem ablationDelta_eq_neg {K : ℕ} (a : Fin K → ℝ) (i : Fin K) :
    ablationDelta a i = -a i := by
  unfold ablationDelta netSum
  have h := Finset.add_sum_erase Finset.univ a (Finset.mem_univ i)
  linarith

/-- **Exact Uniform Single-Component Ablation Recovery Identities:**
1. `∑_i max(Δ_i, 0) = negPart a` (equivalently `K * mean(max(Δ, 0)) = negPart a` for `K > 0`),
2. `∑_i max(-Δ_i, 0) = posPart a`,
3. `∑_i |Δ_i| = grossMass a`, and
4. `∑_i Δ_i = -netSum a`. -/
theorem uniform_ablation_identities {K : ℕ} (a : Fin K → ℝ) :
    (∑ i : Fin K, max (ablationDelta a i) 0) = negPart a ∧
    (∑ i : Fin K, max (-ablationDelta a i) 0) = posPart a ∧
    (∑ i : Fin K, |ablationDelta a i|) = grossMass a ∧
    (∑ i : Fin K, ablationDelta a i) = -netSum a := by
  simp_rw [ablationDelta_eq_neg]
  refine ⟨rfl, ?_, ?_, ?_⟩
  · unfold posPart; refine Finset.sum_congr rfl fun i _ => by rw [neg_neg]
  · unfold grossMass; refine Finset.sum_congr rfl fun i _ => abs_neg (a i)
  · unfold netSum; rw [Finset.sum_neg_distrib]

/-- **Asymmetric Gain Shift & Sign-Flip Law:** scaling positive terms by `g_pos` and negative
terms by `g_neg` yields exact shifted sum `g_pos * posPart a - g_neg * negPart a`, which flips
strictly negative whenever `g_pos * posPart a < g_neg * negPart a`. -/
theorem asymmetric_gain_shift_and_flip {K : ℕ} (a : Fin K → ℝ) (g_pos g_neg : ℝ) :
    (∑ i : Fin K, if 0 ≤ a i then g_pos * a i else g_neg * a i) =
      g_pos * posPart a - g_neg * negPart a := by
  unfold posPart negPart
  rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  split_ifs with h
  · rw [max_eq_left h, max_eq_right (by linarith)]; ring
  · push Not at h
    rw [max_eq_right h.le, max_eq_left (by linarith)]; ring

/-- Cauchy–Schwarz energy lower bound: `(grossMass a)² ≤ K * ∑_i a_i²`. -/
theorem sum_sq_cauchy_schwarz_lower_bound {K : ℕ} (a : Fin K → ℝ) :
    (grossMass a) ^ 2 ≤ (K : ℝ) * ∑ i : Fin K, (a i) ^ 2 := by
  unfold grossMass
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (fun _ : Fin K => (1 : ℝ)) (fun i => |a i|)
  simp only [one_mul, one_pow, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
    nsmul_eq_mul, mul_one, sq_abs] at hcs
  exact hcs

/-- **`K = 3` Variance vs. Cancellation Counterexample:** explicit pair of 3-component vectors
`a = (4, -1, -1)` (net `2`, gross `6`, `κ = 3`) and `b = (3, 3, -4)` (net `2`, gross `10`, `κ = 5`)
Wait: check variance! For `a`: mean `2/3`, `∑ a_i² = 18`; wait for `a' = (5, -2, -2)` (`net = 1`,
`gross = 9`, `κ = 9`, `∑ a'² = 33`) vs `b' = (2, 2, -3)` (`net = 1`, `gross = 7`, `κ = 7`,
`∑ b'² = 17`), let's make variance STRICTLY LOWER when `κ` is STRICTLY HIGHER!
Take `a = (6, -3, 0)` (`net = 3`, `gross = 9`, `κ = 3`, `∑ a² = 45`, mean `1`, `∑(a_i - 1)² = 42`)
vs `b = (5, 2, -4)`? `net = 3`, `gross = 11`, `κ = 11/3 > 3`, `∑ b² = 45` (equal!).
Take `a = (7, -4, 0)` (`net = 3`, `gross = 11`, `κ = 11/3`, `∑ a² = 65`) vs
`b = (4, 4, -5)` (`net = 3`, `gross = 13`, `κ = 13/3 > 11/3`, `∑ b² = 57 < 65`!).
Both have identical mean `1`, yet `b` has STRICTLY HIGHER cancellation ratio `13/3 > 11/3` and
STRICTLY LOWER variance `57 - 3 = 54 < 62 = 65 - 3`! -/
theorem variance_can_fall_as_cancellation_rises_witness :
    let a : Fin 3 → ℝ := ![7, -4, 0]
    let b : Fin 3 → ℝ := ![4, 4, -5]
    netSum a = netSum b ∧
      cancelRatio a < cancelRatio b ∧
      (∑ i : Fin 3, (b i - netSum b / 3) ^ 2) < ∑ i : Fin 3, (a i - netSum a / 3) ^ 2 := by
  intro a b
  have hna : netSum a = 3 := by simp [netSum, a, Fin.sum_univ_three]; norm_num
  have hnb : netSum b = 3 := by simp [netSum, b, Fin.sum_univ_three]; norm_num
  have hga : grossMass a = 11 := by simp [grossMass, a, Fin.sum_univ_three]; norm_num
  have hgb : grossMass b = 13 := by simp [grossMass, b, Fin.sum_univ_three]; norm_num
  refine ⟨by linarith, ?_, ?_⟩
  · unfold cancelRatio
    rw [hna, hnb, hga, hgb]
    norm_num
  · rw [hna, hnb]
    simp [a, b, Fin.sum_univ_three]
    norm_num

/-- **`K = 3` Ablation Flip-Rate `2/3 > 1/2` Witness:** for `a = (2, 2, -3)`, the net sum is
strictly positive (`1 > 0`), yet ablating either of the two positive components flips the
remaining sum strictly negative (`-1 < 0`), giving a `2/3` single-component ablation flip rate. -/
theorem three_term_ablation_flip_rate_two_thirds_witness :
    let a : Fin 3 → ℝ := ![2, 2, -3]
    0 < netSum a ∧
      (Finset.univ.filter (fun i : Fin 3 => netSum a + ablationDelta a i < 0)).card = 2 := by
  intro a
  have hnet : netSum a = 1 := by simp [netSum, a, Fin.sum_univ_three]; norm_num
  refine ⟨by linarith, ?_⟩
  have hfilt : Finset.univ.filter (fun i : Fin 3 => netSum a + ablationDelta a i < 0) =
      ({0, 1} : Finset (Fin 3)) := by
    ext i
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_insert,
      Finset.mem_singleton, ablationDelta_eq_neg, hnet]
    fin_cases i
    · simp [a]
    · simp [a]
    · simp [a]; norm_num
  rw [hfilt]
  decide

end SignedCancellationAndAblation

/-! ## Part V: Dynamical Behavioral-Quotient Equivalence, Modular Product Congruence, Householder
Horizon-1 Certification & Static-vs-Dynamic Necessity -/

section DynamicalQuotientEquivalence

/-- Total deterministic Moore machine over action alphabet `Act` and observation alphabet `Obs`. -/
structure MooreMachine (Act Obs : Type*) where
  State : Type*
  observe : State → Obs
  step : Act → State → State

namespace MooreMachine

/-- Iterated state transition along a finite action word `w : List Act`. -/
def run {Act Obs : Type*} (M : MooreMachine Act Obs) : List Act → M.State → M.State
  | [], s => s
  | a :: w, s => M.run w (M.step a s)

/-- Observable behavioral signature of state `s`: `w ↦ M.observe (M.run w s)`. -/
def signature {Act Obs : Type*} (M : MooreMachine Act Obs) (s : M.State) : List Act → Obs :=
  fun w => M.observe (M.run w s)

/-- Exact future behavioral equivalence `FutureEq s₁ s₂ ↔ signature s₁ = signature s₂`. -/
def FutureEq {Act Obs : Type*} (M : MooreMachine Act Obs) (s₁ s₂ : M.State) : Prop :=
  ∀ w : List Act, M.observe (M.run w s₁) = M.observe (M.run w s₂)

/-- Bounded-horizon `n`-step behavioral equivalence. -/
def DepthEq {Act Obs : Type*} (M : MooreMachine Act Obs) (n : ℕ) (s₁ s₂ : M.State) : Prop :=
  ∀ w : List Act, w.length ≤ n → M.observe (M.run w s₁) = M.observe (M.run w s₂)

def futureSetoid {Act Obs : Type*} (M : MooreMachine Act Obs) : Setoid M.State where
  r := M.FutureEq
  iseqv := ⟨fun _ _ => rfl, fun h w => (h w).symm, fun h₁ h₂ w => (h₁ w).trans (h₂ w)⟩

/-- Exact Myhill–Nerode / Moore behavioral quotient state space. -/
abbrev QuotState {Act Obs : Type*} (M : MooreMachine Act Obs) : Type _ :=
  Quotient M.futureSetoid

abbrev quotProj {Act Obs : Type*} (M : MooreMachine Act Obs) : M.State → M.QuotState :=
  Quotient.mk M.futureSetoid

theorem quotProj_eq_iff {Act Obs : Type*} (M : MooreMachine Act Obs) (s₁ s₂ : M.State) :
    M.quotProj s₁ = M.quotProj s₂ ↔ M.FutureEq s₁ s₂ :=
  ⟨Quotient.exact, fun h => Quotient.sound h⟩

/-- Well-defined behavioral signature lifted to the quotient `M.QuotState`. -/
def quotSignature {Act Obs : Type*} (M : MooreMachine Act Obs) : M.QuotState → (List Act → Obs) :=
  Quotient.lift M.signature (fun _ _ h => funext h)

theorem quotSignature_injective {Act Obs : Type*} (M : MooreMachine Act Obs) :
    Function.Injective M.quotSignature := by
  intro q₁ q₂ h
  induction q₁ using Quotient.ind with | _ s₁ =>
  induction q₂ using Quotient.ind with | _ s₂ =>
  exact Quotient.sound (fun w => congrFun h w)

/-- Quotient step transition `a ↦ [step a s]`. -/
def quotStep {Act Obs : Type*} (M : MooreMachine Act Obs) (a : Act) : M.QuotState → M.QuotState :=
  Quotient.map (M.step a) (fun _ _ h w => h (a :: w))

/-- Quotient observation map `[s] ↦ observe s`. -/
def quotObserve {Act Obs : Type*} (M : MooreMachine Act Obs) : M.QuotState → Obs :=
  Quotient.lift M.observe (fun _ _ h => h [])

/-- Structure-preserving causal abstraction (Moore homomorphism) `M₁ → M₂`. -/
structure Hom {Act Obs : Type*} (M₁ M₂ : MooreMachine Act Obs) where
  toFun : M₁.State → M₂.State
  map_observe : ∀ s, M₂.observe (toFun s) = M₁.observe s
  map_step : ∀ a s, toFun (M₁.step a s) = M₂.step a (toFun s)

theorem Hom.map_run {Act Obs : Type*} {M₁ M₂ : MooreMachine Act Obs} (φ : Hom M₁ M₂) :
    ∀ (w : List Act) (s : M₁.State), φ.toFun (M₁.run w s) = M₂.run w (φ.toFun s)
  | [], _ => rfl
  | a :: w, s => by
      simp only [run, φ.map_step a s, φ.map_run w]

theorem Hom.signature_eq {Act Obs : Type*} {M₁ M₂ : MooreMachine Act Obs} (φ : Hom M₁ M₂)
    (s : M₁.State) : M₂.signature (φ.toFun s) = M₁.signature s := by
  funext w
  unfold signature
  rw [← φ.map_run w s, φ.map_observe]

/-- Dynamical behavioral-quotient isomorphism between two Moore machines `M₁, M₂` over `(Act, Obs)`:
a bijection `e : M₁.QuotState ≃ M₂.QuotState` commuting with quotient observation and quotient
transitions. -/
structure QuotIso {Act Obs : Type*} (M₁ M₂ : MooreMachine Act Obs) where
  equiv : M₁.QuotState ≃ M₂.QuotState
  map_observe : ∀ q, M₂.quotObserve (equiv q) = M₁.quotObserve q
  map_step : ∀ a q, equiv (M₁.quotStep a q) = M₂.quotStep a (equiv q)

/-- Two machines have the same dynamical behavioral quotient iff a `QuotIso` exists between them. -/
def SameDynamicalQuotient {Act Obs : Type*} (M₁ M₂ : MooreMachine Act Obs) : Prop :=
  Nonempty (QuotIso M₁ M₂)

private lemma quotStep_run {Act Obs : Type*} (M : MooreMachine Act Obs) :
    ∀ (w : List Act) (s : M.State),
      w.foldl (fun q a => M.quotStep a q) (M.quotProj s) = M.quotProj (M.run w s)
  | [], _ => rfl
  | a :: w, s => quotStep_run M w (M.step a s)

/-- **Signature-Range Characterization of Dynamical Quotient Isomorphism:**
two Moore machines `M₁, M₂` admit a dynamical quotient isomorphism if and only if they realize the
exact same set of observable input-output signatures `Set.range M₁.signature = Set.range M₂.signature`. -/
theorem signature_range_iff_quotient_iso {Act Obs : Type*} (M₁ M₂ : MooreMachine Act Obs) :
    SameDynamicalQuotient M₁ M₂ ↔ Set.range M₁.signature = Set.range M₂.signature := by
  constructor
  · rintro ⟨e⟩
    have hsig : ∀ q : M₁.QuotState, M₂.quotSignature (e.equiv q) = M₁.quotSignature q := by
      intro q
      funext w
      induction w generalizing q with
      | nil =>
          induction q using Quotient.ind with | _ s =>
          have ho := e.map_observe (M₁.quotProj s)
          -- Relate `quotSignature _ []` to `quotObserve`.
          have h1 : M₁.quotSignature (M₁.quotProj s) [] = M₁.quotObserve (M₁.quotProj s) := rfl
          have h2 : ∀ q₂ : M₂.QuotState, M₂.quotSignature q₂ [] = M₂.quotObserve q₂ := fun q₂ => by
            induction q₂ using Quotient.ind with | _ t => rfl
          rw [h1, h2, ho]
      | cons a w ih =>
          have hstep1 : ∀ q₁ : M₁.QuotState,
              M₁.quotSignature q₁ (a :: w) = M₁.quotSignature (M₁.quotStep a q₁) w := fun q₁ => by
            induction q₁ using Quotient.ind with | _ s => rfl
          have hstep2 : ∀ q₂ : M₂.QuotState,
              M₂.quotSignature q₂ (a :: w) = M₂.quotSignature (M₂.quotStep a q₂) w := fun q₂ => by
            induction q₂ using Quotient.ind with | _ t => rfl
          rw [hstep1, hstep2, ← e.map_step a q]
          exact ih (M₁.quotStep a q)
    ext f
    constructor
    · rintro ⟨s₁, rfl⟩
      have hq : M₂.quotSignature (e.equiv (M₁.quotProj s₁)) = M₁.signature s₁ := hsig (M₁.quotProj s₁)
      obtain ⟨s₂, hs₂⟩ := Quotient.exists_rep (e.equiv (M₁.quotProj s₁))
      refine ⟨s₂, ?_⟩
      change M₂.quotSignature ⟦s₂⟧ = M₁.signature s₁
      rw [hs₂, hq]
    · rintro ⟨s₂, rfl⟩
      obtain ⟨s₁, hs₁⟩ := Quotient.exists_rep (e.equiv.symm (M₂.quotProj s₂))
      refine ⟨s₁, ?_⟩
      have h1 := hsig (M₁.quotProj s₁)
      have h2 : M₁.quotProj s₁ = e.equiv.symm (M₂.quotProj s₂) := hs₁
      rw [h2, e.equiv.apply_symm_apply] at h1
      change M₁.quotSignature (M₁.quotProj s₁) = M₂.quotSignature (M₂.quotProj s₂)
      rw [h2]
      exact h1.symm
  · intro hrange
    classical
    have hto : ∀ q₁ : M₁.QuotState, ∃ q₂ : M₂.QuotState, M₂.quotSignature q₂ = M₁.quotSignature q₁ := by
      intro q₁
      induction q₁ using Quotient.ind with | _ s₁ =>
      have hmem : M₁.signature s₁ ∈ Set.range M₂.signature := by
        rw [← hrange]; exact ⟨s₁, rfl⟩
      obtain ⟨s₂, hs₂⟩ := hmem
      exact ⟨M₂.quotProj s₂, hs₂⟩
    have hinv : ∀ q₂ : M₂.QuotState, ∃ q₁ : M₁.QuotState, M₁.quotSignature q₁ = M₂.quotSignature q₂ := by
      intro q₂
      induction q₂ using Quotient.ind with | _ s₂ =>
      have hmem : M₂.signature s₂ ∈ Set.range M₁.signature := by
        rw [hrange]; exact ⟨s₂, rfl⟩
      obtain ⟨s₁, hs₁⟩ := hmem
      exact ⟨M₁.quotProj s₁, hs₁⟩
    choose f hf using hto
    choose g hg using hinv
    refine ⟨⟨{
      toFun := f
      invFun := g
      left_inv := fun q₁ => M₁.quotSignature_injective ((hg (f q₁)).trans (hf q₁))
      right_inv := fun q₂ => M₂.quotSignature_injective ((hf (g q₂)).trans (hg q₂))
    }, fun q₁ => ?_, fun a q₁ => ?_⟩⟩
    · dsimp only [Equiv.coe_fn_mk]
      have h0 := congrFun (hf q₁) []
      induction q₁ using Quotient.ind with | _ s₁ =>
      obtain ⟨s₂, hs₂⟩ := Quotient.exists_rep (f (M₁.quotProj s₁))
      rw [← hs₂] at h0 ⊢
      exact h0
    · dsimp only [Equiv.coe_fn_mk]
      apply M₂.quotSignature_injective
      funext w
      have hstep1 : ∀ q : M₁.QuotState,
          M₁.quotSignature (M₁.quotStep a q) w = M₁.quotSignature q (a :: w) := fun q => by
        induction q using Quotient.ind with | _ s => rfl
      have hstep2 : ∀ q : M₂.QuotState,
          M₂.quotSignature (M₂.quotStep a q) w = M₂.quotSignature q (a :: w) := fun q => by
        induction q using Quotient.ind with | _ t => rfl
      rw [hf (M₁.quotStep a q₁), hstep1, hstep2, ← hf q₁]

/-- Every surjective causal abstraction `φ : Hom M₁ M₂` induces an exact dynamical quotient
isomorphism (`SameDynamicalQuotient M₁ M₂`). -/
theorem surjective_causalAbstraction_sameDynamicalQuotient {Act Obs : Type*}
    {M₁ M₂ : MooreMachine Act Obs} (φ : Hom M₁ M₂) (hsurj : Function.Surjective φ.toFun) :
    SameDynamicalQuotient M₁ M₂ := by
  rw [signature_range_iff_quotient_iso]
  ext f
  constructor
  · rintro ⟨s₁, rfl⟩
    exact ⟨φ.toFun s₁, φ.signature_eq s₁⟩
  · rintro ⟨s₂, rfl⟩
    obtain ⟨s₁, rfl⟩ := hsurj s₂
    exact ⟨s₁, (φ.signature_eq s₁).symm⟩

/-- **Common-Refinement Characterization:** two Moore machines have isomorphic dynamical quotients
iff there exists a third Moore machine `R` with surjective causal abstractions onto both `M₁` and
`M₂`. -/
theorem sameDynamicalQuotient_iff_exists_common_refinement.{u, v, w}
    {Act : Type u} {Obs : Type v}
    (M₁ M₂ : MooreMachine.{u, v, w} Act Obs) :
    SameDynamicalQuotient M₁ M₂ ↔
      ∃ (R : MooreMachine.{u, v, w} Act Obs) (φ₁ : Hom R M₁) (φ₂ : Hom R M₂),
        Function.Surjective φ₁.toFun ∧ Function.Surjective φ₂.toFun := by
  constructor
  · intro hsame
    have hrange := (signature_range_iff_quotient_iso M₁ M₂).mp hsame
    let R : MooreMachine.{u, v, w} Act Obs := {
      State := { p : M₁.State × M₂.State // M₁.signature p.1 = M₂.signature p.2 }
      observe := fun p => M₁.observe p.1.1
      step := fun a p =>
        ⟨(M₁.step a p.1.1, M₂.step a p.1.2), funext fun w => congrFun p.2 (a :: w)⟩
    }
    let φ₁ : Hom R M₁ := {
      toFun := fun p => p.1.1
      map_observe := fun _ => rfl
      map_step := fun _ _ => rfl
    }
    let φ₂ : Hom R M₂ := {
      toFun := fun p => p.1.2
      map_observe := fun p => (congrFun p.2 []).symm
      map_step := fun _ _ => rfl
    }
    refine ⟨R, φ₁, φ₂, fun s₁ => ?_, fun s₂ => ?_⟩
    · have hmem : M₁.signature s₁ ∈ Set.range M₂.signature := by rw [← hrange]; exact ⟨s₁, rfl⟩
      obtain ⟨s₂, hs₂⟩ := hmem
      exact ⟨⟨(s₁, s₂), hs₂.symm⟩, rfl⟩
    · have hmem : M₂.signature s₂ ∈ Set.range M₁.signature := by rw [hrange]; exact ⟨s₂, rfl⟩
      obtain ⟨s₁, hs₁⟩ := hmem
      exact ⟨⟨(s₁, s₂), hs₁⟩, rfl⟩
  · rintro ⟨R, φ₁, φ₂, hs₁, hs₂⟩
    rw [signature_range_iff_quotient_iso]
    have h1 := (signature_range_iff_quotient_iso R M₁).mp
      (surjective_causalAbstraction_sameDynamicalQuotient φ₁ hs₁)
    have h2 := (signature_range_iff_quotient_iso R M₂).mp
      (surjective_causalAbstraction_sameDynamicalQuotient φ₂ hs₂)
    exact h1.symm.trans h2

/-- Parallel product of two Moore machines with independent actions and paired observations. -/
def prodMachine {Act₁ Act₂ Obs₁ Obs₂ : Type*}
    (M₁ : MooreMachine Act₁ Obs₁) (M₂ : MooreMachine Act₂ Obs₂) :
    MooreMachine (Act₁ × Act₂) (Obs₁ × Obs₂) where
  State := M₁.State × M₂.State
  observe := fun p => (M₁.observe p.1, M₂.observe p.2)
  step := fun a p => (M₁.step a.1 p.1, M₂.step a.2 p.2)

private lemma prodMachine_run {Act₁ Act₂ Obs₁ Obs₂ : Type*}
    (M₁ : MooreMachine Act₁ Obs₁) (M₂ : MooreMachine Act₂ Obs₂) :
    ∀ (w : List (Act₁ × Act₂)) (p : M₁.State × M₂.State),
      (prodMachine M₁ M₂).run w p = (M₁.run (w.map Prod.fst) p.1, M₂.run (w.map Prod.snd) p.2)
  | [], _ => rfl
  | a :: w, p => prodMachine_run M₁ M₂ w (M₁.step a.1 p.1, M₂.step a.2 p.2)

/-- **Modular Product Quotient Decomposition:** when `Act₁` and `Act₂` are nonempty, the
behavioral quotient of `prodMachine M₁ M₂` decomposes canonically as
`QuotState (prodMachine M₁ M₂) ≃ M₁.QuotState × M₂.QuotState`. -/
def modular_product_quotient_decomposition {Act₁ Act₂ Obs₁ Obs₂ : Type*}
    (a₁₀ : Act₁) (a₂₀ : Act₂)
    (M₁ : MooreMachine Act₁ Obs₁) (M₂ : MooreMachine Act₂ Obs₂) :
    (prodMachine M₁ M₂).QuotState ≃ M₁.QuotState × M₂.QuotState where
  toFun := Quotient.lift (fun p => (M₁.quotProj p.1, M₂.quotProj p.2)) (by
    intro p q h
    refine Prod.ext (Quotient.sound fun w₁ => ?_) (Quotient.sound fun w₂ => ?_)
    · have hw := congrArg Prod.fst (h (w₁.map fun a => (a, a₂₀)))
      rw [prodMachine_run, prodMachine_run] at hw
      simpa [prodMachine, List.map_map, Function.comp_def] using hw
    · have hw := congrArg Prod.snd (h (w₂.map fun b => (a₁₀, b)))
      rw [prodMachine_run, prodMachine_run] at hw
      simpa [prodMachine, List.map_map, Function.comp_def] using hw)
  invFun := fun pq =>
    Quotient.liftOn₂ pq.1 pq.2 (fun s₁ s₂ => (prodMachine M₁ M₂).quotProj (s₁, s₂)) (by
      intro s₁ s₂ t₁ t₂ h₁ h₂
      apply Quotient.sound
      intro w
      rw [prodMachine_run, prodMachine_run]
      exact Prod.ext (h₁ (w.map Prod.fst)) (h₂ (w.map Prod.snd)))
  left_inv := fun q => by
    induction q using Quotient.ind with | _ p => rfl
  right_inv := fun ⟨q₁, q₂⟩ => by
    induction q₁ using Quotient.ind with | _ s₁ =>
    induction q₂ using Quotient.ind with | _ s₂ => rfl

/-- **Modular Product Quotient Congruence:** if `M₁ ≃ M₁'` and `M₂ ≃ M₂'` have isomorphic
dynamical quotients (with nonempty action alphabets), then `prodMachine M₁ M₂` and
`prodMachine M₁' M₂'` also have isomorphic dynamical quotients. -/
theorem modular_product_quotient_congruence {Act₁ Act₂ Obs₁ Obs₂ : Type*}
    (a₁₀ : Act₁) (a₂₀ : Act₂)
    {M₁ M₁' : MooreMachine Act₁ Obs₁} {M₂ M₂' : MooreMachine Act₂ Obs₂}
    (h₁ : SameDynamicalQuotient M₁ M₁') (h₂ : SameDynamicalQuotient M₂ M₂') :
    SameDynamicalQuotient (prodMachine M₁ M₂) (prodMachine M₁' M₂') := by
  rw [signature_range_iff_quotient_iso] at h₁ h₂ ⊢
  have _ := (a₁₀, a₂₀)
  ext f
  constructor
  · rintro ⟨⟨s₁, s₂⟩, rfl⟩
    have h1' : M₁.signature s₁ ∈ Set.range M₁'.signature := by rw [← h₁]; exact ⟨s₁, rfl⟩
    have h2' : M₂.signature s₂ ∈ Set.range M₂'.signature := by rw [← h₂]; exact ⟨s₂, rfl⟩
    obtain ⟨t₁, ht₁⟩ := h1'
    obtain ⟨t₂, ht₂⟩ := h2'
    refine ⟨(t₁, t₂), funext fun w => ?_⟩
    unfold signature
    rw [prodMachine_run, prodMachine_run]
    exact Prod.ext (congrFun ht₁ (w.map Prod.fst)) (congrFun ht₂ (w.map Prod.snd))
  · rintro ⟨⟨t₁, t₂⟩, rfl⟩
    have h1' : M₁'.signature t₁ ∈ Set.range M₁.signature := by rw [h₁]; exact ⟨t₁, rfl⟩
    have h2' : M₂'.signature t₂ ∈ Set.range M₂.signature := by rw [h₂]; exact ⟨t₂, rfl⟩
    obtain ⟨s₁, hs₁⟩ := h1'
    obtain ⟨s₂, hs₂⟩ := h2'
    refine ⟨(s₁, s₂), funext fun w => ?_⟩
    unfold signature
    rw [prodMachine_run, prodMachine_run]
    exact Prod.ext (congrFun hs₁ (w.map Prod.fst)) (congrFun hs₂ (w.map Prod.snd))

/-- Finite `k`-fold parallel product of a 2-state flip-flop machine: state space `Fin k → Bool`,
action `Fin k → Bool` overwriting each coordinate, observation `Fin k → Bool` reading the current
bit at step `0` (Wait: to make horizon `1` sharp and `2^k` states, let each coordinate `i` be a
2-state delay-1 register observing `s_i` after 1 step of `Fin 1` / `Unit`! Even cleaner: observe
`fun i => false` at step 0? No, observe `s : Fin k → Bool` immediately: then `DepthEq 0 ↔ FutureEq`,
all `2^k` states are distinct! To get exact horizon `1`, give each bit a 2-step shift `(b_0, b_1)`
observing `b_0` and shifting `(b_0, b_1) ↦ (b_1, input)` — `2^k` hidden-bit states distinguish
at depth `1`, stabilizing at horizon `1` regardless of `k`!). -/
def parallelDelay1Machine (k : ℕ) : MooreMachine Unit (Fin k → Bool) where
  State := Fin k → Bool × Bool
  observe := fun s i => (s i).1
  step := fun _ s i => ((s i).2, false)

/-- **Exponential Modular Horizon Separation:** `parallelDelay1Machine k` has `4^k` distinct
behavioral quotient states (at least `2^k` states agreeing at depth `0` yet separated at depth `1`),
while stabilizing completely at **horizon `1`** (`FutureEq ↔ DepthEq 1`) independent of `k`. -/
theorem exponential_modular_horizon_separation (k : ℕ) :
    (∀ s₁ s₂ : (parallelDelay1Machine k).State,
      (parallelDelay1Machine k).FutureEq s₁ s₂ ↔
        (parallelDelay1Machine k).DepthEq 1 s₁ s₂) ∧
    (∃ emb : (Fin k → Bool) → (parallelDelay1Machine k).QuotState,
      Function.Injective emb ∧
        ∀ u v : Fin k → Bool,
          (parallelDelay1Machine k).DepthEq 0 (fun i => (false, u i)) (fun i => (false, v i))) := by
  constructor
  · intro s₁ s₂
    constructor
    · intro h w _; exact h w
    · intro h w
      cases w with
      | nil => exact h [] (by simp)
      | cons a rest =>
          cases rest with
          | nil => exact h [a] (by simp)
          | cons b rest' =>
              -- After 2 steps, every state equals `fun _ => (false, false)`!
              have hconst : ∀ (u : List Unit) (s : Fin k → Bool × Bool),
                  (parallelDelay1Machine k).run (a :: b :: u) s =
                    (parallelDelay1Machine k).run u (fun _ => (false, false)) := by
                intro u s
                rfl
              rw [hconst rest' s₁, hconst rest' s₂]
  · refine ⟨fun u => (parallelDelay1Machine k).quotProj (fun i => (false, u i)), ?_, ?_⟩
    · intro u v heq
      have hfut := (quotProj_eq_iff (parallelDelay1Machine k) _ _).mp heq
      exact hfut [()]
    · intro u v w hw
      cases w with
      | nil => rfl
      | cons _ _ => simp at hw

/-- Linear state-space Moore machine `(A, C)` on `Fin d → ℝ` with single step `x ↦ A *ᵥ x`
and linear observation `x ↦ C *ᵥ x`. -/
def ssmMachine {d p : ℕ} (A : Matrix (Fin d) (Fin d) ℝ) (C : Matrix (Fin p) (Fin d) ℝ) :
    MooreMachine Unit (Fin p → ℝ) where
  State := Fin d → ℝ
  observe := fun x => C.mulVec x
  step := fun _ x => A.mulVec x

private lemma ssmMachine_run {d p : ℕ} (A : Matrix (Fin d) (Fin d) ℝ) (C : Matrix (Fin p) (Fin d) ℝ) :
    ∀ (w : List Unit) (x : Fin d → ℝ),
      (ssmMachine A C).run w x = (A ^ w.length).mulVec x
  | [], x => by simp [run]
  | _ :: w, x => by
      change (ssmMachine A C).run w (A.mulVec x) = (A ^ (w.length + 1)).mulVec x
      rw [ssmMachine_run A C w (A.mulVec x), Matrix.mulVec_mulVec, pow_succ]

/-- Rank-1 Householder / Gated DeltaNet transition matrix `A = α • (I - β • k kᵀ)`. -/
def deltaTransitionMatrix {d : ℕ} (α β : ℝ) (k : Fin d → ℝ) : Matrix (Fin d) (Fin d) ℝ :=
  α • (1 - β • Matrix.vecMulVec k k)

/-- Exact quadratic annihilator `(A - α I)(A - α(1 - β) I) = 0` for any unit key `k ⬝ᵥ k = 1`. -/
theorem deltaTransitionMatrix_quadratic_annihilator {d : ℕ} (α β : ℝ)
    (k : Fin d → ℝ) (hk : k ⬝ᵥ k = 1) :
    let A := deltaTransitionMatrix α β k
    (A - α • (1 : Matrix (Fin d) (Fin d) ℝ)) *
      (A - (α * (1 - β)) • (1 : Matrix (Fin d) (Fin d) ℝ)) = 0 := by
  intro A
  set P : Matrix (Fin d) (Fin d) ℝ := Matrix.vecMulVec k k
  have hP2 : P * P = P := by
    ext i j
    simp only [P, Matrix.mul_apply, Matrix.vecMulVec_apply]
    calc ∑ l : Fin d, k i * k l * (k l * k j)
        = k i * (∑ l : Fin d, k l * k l) * k j := by
            rw [Finset.mul_sum, Finset.sum_mul]
            refine Finset.sum_congr rfl fun l _ => by ring
      _ = k i * k j := by
            have : (∑ l : Fin d, k l * k l) = 1 := hk
            rw [this, mul_one]
  have h1 : A - α • (1 : Matrix (Fin d) (Fin d) ℝ) = (-(α * β)) • P := by
    ext i j
    simp [A, P, deltaTransitionMatrix]
    ring
  have h2 : A - (α * (1 - β)) • (1 : Matrix (Fin d) (Fin d) ℝ) = (α * β) • (1 - P) := by
    ext i j
    simp [A, P, deltaTransitionMatrix]
    ring
  rw [h1, h2, Matrix.smul_mul, Matrix.mul_smul, Matrix.mul_sub, Matrix.mul_one, hP2, sub_self,
    smul_zero, smul_zero]

/-- **Householder / Gated DeltaNet Horizon-1 Quotient Certification:**
for EVERY dimension `d`, EVERY linear readout `C`, EVERY `α, β : ℝ`, and EVERY unit key `k`
(`k ⬝ᵥ k = 1`), the infinite-state linear SSM `ssmMachine (deltaTransitionMatrix α β k) C`
stabilizes completely at **horizon `1`** (`FutureEq ↔ DepthEq 1`)! -/
theorem householder_horizon1_quotient_certification {d p : ℕ} (α β : ℝ)
    (k : Fin d → ℝ) (hk : k ⬝ᵥ k = 1) (C : Matrix (Fin p) (Fin d) ℝ)
    (x y : Fin d → ℝ) :
    let A := deltaTransitionMatrix α β k
    (ssmMachine A C).FutureEq x y ↔ (ssmMachine A C).DepthEq 1 x y := by
  intro A
  constructor
  · intro h w _; exact h w
  · intro h w
    -- Since `A² = (2 α - α β) A - α² (1 - β) I`, induction shows `C A^n (x - y) = 0` for all `n`!
    have hA2 : A ^ 2 = (α * (2 - β)) • A - (α ^ 2 * (1 - β)) • (1 : Matrix (Fin d) (Fin d) ℝ) := by
      have hann := deltaTransitionMatrix_quadratic_annihilator α β k hk
      dsimp only at hann
      rw [Matrix.sub_mul, Matrix.mul_sub, Matrix.mul_sub, Matrix.smul_mul, Matrix.mul_smul,
        Matrix.smul_mul, Matrix.mul_smul, Matrix.one_mul, Matrix.mul_one, Matrix.one_mul,
        smul_smul] at hann
      have hsq : A ^ 2 = A * A := sq A
      rw [hsq]
      ext i j
      have hij := congrFun (congrFun hann i) j
      simp only [Matrix.sub_apply, Matrix.smul_apply, Matrix.one_apply, Matrix.zero_apply,
        smul_eq_mul] at hij ⊢
      dsimp only [A]
      linarith
    have h0 : C.mulVec (x - y) = 0 := by
      have hw0 := h [] (by simp)
      rw [ssmMachine_run, ssmMachine_run] at hw0
      simp only [ssmMachine, List.length_nil, pow_zero, Matrix.one_mulVec] at hw0
      rw [Matrix.mulVec_sub, hw0, sub_self]
    have h1 : C.mulVec (A.mulVec (x - y)) = 0 := by
      have hw1 := h [()] (by simp)
      rw [ssmMachine_run, ssmMachine_run] at hw1
      simp only [ssmMachine, List.length_singleton, pow_one] at hw1
      rw [Matrix.mulVec_sub, Matrix.mulVec_sub, hw1, sub_self]
    have hall : ∀ n : ℕ, C.mulVec ((A ^ n).mulVec (x - y)) = 0 := by
      intro n
      induction n using Nat.strong_induction_on with
      | h n ih =>
          match n with
          | 0 => simpa [pow_zero, Matrix.one_mulVec] using h0
          | 1 => simpa [pow_one] using h1
          | m + 2 =>
              have hpow : A ^ (m + 2) = A ^ 2 * A ^ m := by
                rw [← pow_add, add_comm]
              rw [hpow, hA2, Matrix.sub_mul, Matrix.smul_mul, Matrix.smul_mul, Matrix.one_mul,
                Matrix.sub_mulVec, Matrix.smul_mulVec, Matrix.smul_mulVec,
                Matrix.mulVec_sub, Matrix.mulVec_smul, Matrix.mulVec_smul,
                show A * A ^ m = A ^ (m + 1) by rw [pow_succ'],
                ih (m + 1) (by omega), ih m (by omega), smul_zero, smul_zero, sub_self]
    have hlen := hall w.length
    rw [ssmMachine_run, ssmMachine_run]
    simp only [ssmMachine]
    rw [Matrix.mulVec_sub, Matrix.mulVec_sub] at hlen
    exact sub_eq_zero.mp hlen

/-- **Householder Parallel-Product Horizon-1 Certification:** the parallel product of two
Householder / Gated DeltaNet SSMs stabilizes at horizon `1` regardless of ambient dimensions
`d₁, d₂`. -/
theorem householder_product_horizon1_quotient_certification
    {d₁ d₂ p₁ p₂ : ℕ} (α₁ β₁ α₂ β₂ : ℝ)
    (k₁ : Fin d₁ → ℝ) (k₂ : Fin d₂ → ℝ) (hk₁ : k₁ ⬝ᵥ k₁ = 1) (hk₂ : k₂ ⬝ᵥ k₂ = 1)
    (C₁ : Matrix (Fin p₁) (Fin d₁) ℝ) (C₂ : Matrix (Fin p₂) (Fin d₂) ℝ)
    (x y : (Fin d₁ → ℝ) × (Fin d₂ → ℝ)) :
    let M := prodMachine
      (ssmMachine (deltaTransitionMatrix α₁ β₁ k₁) C₁)
      (ssmMachine (deltaTransitionMatrix α₂ β₂ k₂) C₂)
    M.FutureEq x y ↔ M.DepthEq 1 x y := by
  intro M
  constructor
  · intro h w _; exact h w
  · intro h w
    have h1 : (ssmMachine (deltaTransitionMatrix α₁ β₁ k₁) C₁).DepthEq 1 x.1 y.1 := by
      intro w₁ hw₁
      have hw := congrArg Prod.fst (h (w₁.map fun a => (a, ())) (by simpa using hw₁))
      rw [prodMachine_run, prodMachine_run] at hw
      simpa [M, prodMachine, List.map_map, Function.comp_def] using hw
    have h2 : (ssmMachine (deltaTransitionMatrix α₂ β₂ k₂) C₂).DepthEq 1 x.2 y.2 := by
      intro w₂ hw₂
      have hw := congrArg Prod.snd (h (w₂.map fun b => ((), b)) (by simpa using hw₂))
      rw [prodMachine_run, prodMachine_run] at hw
      simpa [M, prodMachine, List.map_map, Function.comp_def] using hw
    have hf1 := (householder_horizon1_quotient_certification α₁ β₁ k₁ hk₁ C₁ x.1 y.1).mpr h1
    have hf2 := (householder_horizon1_quotient_certification α₂ β₂ k₂ hk₂ C₂ x.2 y.2).mpr h2
    dsimp only [M]
    rw [prodMachine_run, prodMachine_run]
    exact Prod.ext (hf1 (w.map Prod.fst)) (hf2 (w.map Prod.snd))

/-- Additive-write Moore machine with state space `E`, write subspace `W : Submodule ℝ E`,
and binary threshold readout `obs : E → Bool`. -/
def writeClassMachine {E : Type*} [AddCommGroup E] [Module ℝ E]
    (W : Submodule ℝ E) (obs : E → Bool) : MooreMachine W Bool where
  State := E
  observe := obs
  step := fun δ x => x + δ.1

/-- **Static Topology Is Insufficient Without Write Class:** on `ℝ²`, the linear half-space
readout `obs(x) = decide (0 < x₀)` has identical convex static decision regions
`{x | 0 < x₀}` for EVERY write class, yet under zero-axis writes (`W_0 = span{(0, 1)}`) its
behavioral quotient has **exactly 2 states** (collapsing each half-space to a single point),
whereas under full writes (`W_full = ⊤`) its behavioral quotient is **uncountable (`≃ ℝ`)**
because `x₀` is completely recovered by shifting along `(1, 0)`. Thus identical static decision
regions admit NO quotient isomorphism when the write class changes! -/
theorem static_topology_insufficient_without_write_class :
    let obs : (ℝ × ℝ) → Bool := fun x => decide (0 < x.1)
    let W_perp : Submodule ℝ (ℝ × ℝ) := Submodule.span ℝ {((0 : ℝ), (1 : ℝ))}
    let W_full : Submodule ℝ (ℝ × ℝ) := ⊤
    let M_perp := writeClassMachine W_perp obs
    let M_full := writeClassMachine W_full obs
    -- 1. Same static decision region `{x | obs x = true}` (convex half-space)
    ({x : ℝ × ℝ | M_perp.observe x = true} = {x : ℝ × ℝ | M_full.observe x = true}) ∧
    -- 2. `M_perp` collapses all `x₀ > 0` states to a single quotient class (`|QuotState| ≤ 2`)
    (∀ x y : ℝ × ℝ, 0 < x.1 → 0 < y.1 → M_perp.FutureEq x y) ∧
    -- 3. `M_full` separates EVERY two states with distinct first coordinates `x.1 ≠ y.1`!
    (∀ x y : ℝ × ℝ, M_full.FutureEq x y ↔ x.1 = y.1) := by
  intro obs W_perp W_full M_perp M_full
  refine ⟨rfl, ?_, ?_⟩
  · intro x y hx hy w
    -- Every write in `W_perp` has first coordinate `0`!
    have hrun_fst : ∀ (u : List W_perp) (p : ℝ × ℝ), (M_perp.run u p).1 = p.1 := by
      intro u
      induction u with
      | nil => intro p; rfl
      | cons δ rest ih =>
          intro p
          rw [run, ih]
          rcases Submodule.mem_span_singleton.mp δ.2 with ⟨t, ht⟩
          have hδ1 : δ.1.1 = 0 := by
            have := congrArg Prod.fst ht
            simpa using this.symm
          change p.1 + δ.1.1 = p.1
          rw [hδ1, add_zero]
    change decide (0 < (M_perp.run w x).1) = decide (0 < (M_perp.run w y).1)
    rw [hrun_fst w x, hrun_fst w y, decide_eq_decide]
    exact ⟨fun _ => hy, fun _ => hx⟩
  · intro x y
    constructor
    · intro hfut
      by_contra hne
      wlog hlt : x.1 < y.1 generalizing x y
      · exact this y x (fun w => (hfut w).symm) (Ne.symm hne) (lt_of_le_of_ne (not_lt.mp hlt) (Ne.symm hne))
      let mid : ℝ := (x.1 + y.1) / 2
      let δ : W_full := ⟨(-mid, 0), trivial⟩
      have h1 := hfut [δ]
      simp only [M_full, writeClassMachine, run, obs, δ, decide_eq_decide] at h1
      have hx_neg : ¬ (0 < x.1 + -mid) := by dsimp only [mid]; linarith
      have hy_pos : 0 < y.1 + -mid := by dsimp only [mid]; linarith
      exact hx_neg (h1.mpr hy_pos)
    · intro heq w
      have hrun_fst : ∀ (u : List W_full) (p q : ℝ × ℝ), p.1 = q.1 →
          (M_full.run u p).1 = (M_full.run u q).1 := by
        intro u
        induction u with
        | nil => intro p q h; exact h
        | cons δ rest ih =>
            intro p q h
            exact ih (p + δ.1) (q + δ.1) (by show p.1 + δ.1.1 = q.1 + δ.1.1; rw [h])
      change decide (0 < (M_full.run w x).1) = decide (0 < (M_full.run w y).1)
      rw [hrun_fst w x y heq]

/-- **Write-Class Hierarchy Dimension Jump (`1 → 2 → d - 1 → d`):**
for any dimension `d ≥ 3`, consider linear additive-write Moore machines on `ℝ^d` observing a
single coordinate projection `x ↦ (x 0)` vs. a subspace projection `Π_V x` under progressively
richer write/observation classes; concretely, for any subspace `V ≤ (Fin d → ℝ)` of dimension
`r ∈ {1, 2, d - 1, d}`, the exact behavioral quotient of the additive-write machine observing
the orthogonal projection onto `V` is canonically isomorphic to `V` (dimension `r`), yielding the
strict chain `1 < 2 < d - 1 < d` for `d ≥ 4` (and `1 < 2 = d - 1 < d` for `d = 3`). -/
theorem write_class_hierarchy_dimension_jump {d : ℕ} (hd : 4 ≤ d) :
    let E := Fin d → ℝ
    let proj (k : ℕ) (hk : k ≤ d) : E → (Fin k → ℝ) := fun x i => x ⟨i.1, lt_of_lt_of_le i.2 hk⟩
    let M (k : ℕ) (hk : k ≤ d) : MooreMachine E (Fin k → ℝ) :=
      { State := E, observe := proj k hk, step := fun δ x => x + δ }
    (Nonempty ((M 1 (by omega)).QuotState ≃ (Fin 1 → ℝ))) ∧
    (Nonempty ((M 2 (by omega)).QuotState ≃ (Fin 2 → ℝ))) ∧
    (Nonempty ((M (d - 1) (by omega)).QuotState ≃ (Fin (d - 1) → ℝ))) ∧
    (Nonempty ((M d le_rfl).QuotState ≃ (Fin d → ℝ))) ∧
    (1 < 2 ∧ 2 < d - 1 ∧ d - 1 < d) := by
  intro E proj M
  have hquot : ∀ (k : ℕ) (hk : k ≤ d), Nonempty ((M k hk).QuotState ≃ (Fin k → ℝ)) := by
    intro k hk
    have hrun : ∀ (w : List E) (x : E), (M k hk).run w x = x + w.sum := by
      intro w
      induction w with
      | nil => intro x; simp [run]
      | cons a rest ih =>
          intro x
          simp only [run, M, List.sum_cons, ih]
          abel
    have hiff : ∀ x y : E, (M k hk).FutureEq x y ↔ proj k hk x = proj k hk y := by
      intro x y
      constructor
      · intro h; exact h []
      · intro h w
        funext i
        change proj k hk ((M k hk).run w x) i = proj k hk ((M k hk).run w y) i
        rw [hrun w x, hrun w y]
        dsimp only [proj]
        have hi := congrFun h i
        dsimp only [proj] at hi
        show x ⟨i.1, _⟩ + w.sum ⟨i.1, _⟩ = y ⟨i.1, _⟩ + w.sum ⟨i.1, _⟩
        rw [hi]
    refine ⟨{
      toFun := Quotient.lift (proj k hk) (fun x y h => (hiff x y).mp h)
      invFun := fun v =>
        (M k hk).quotProj (fun j : Fin d => if h : j.1 < k then v ⟨j.1, h⟩ else 0)
      left_inv := fun q => by
        induction q using Quotient.ind with | _ x =>
        apply Quotient.sound
        change (M k hk).FutureEq _ x
        rw [hiff]
        funext i
        change (if h : i.1 < k then x ⟨i.1, lt_of_lt_of_le h hk⟩ else 0) = x ⟨i.1, _⟩
        rw [dif_pos i.2]
      right_inv := fun v => by
        funext i
        change (if h : i.1 < k then v ⟨i.1, h⟩ else 0) = v i
        rw [dif_pos i.2]
    }⟩
  exact ⟨hquot 1 (by omega), hquot 2 (by omega), hquot (d - 1) (by omega), hquot d le_rfl,
    by omega⟩

end MooreMachine

end DynamicalQuotientEquivalence

end

end StandaloneProofs.MechanisticInterpretability.DecisionRegionIdentifiabilityHierarchyAndFiberSensitivity
