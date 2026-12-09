import Mathlib

/-!
# Birkhoff–Dobrushin–Hodge Markov Contraction, Two-Face Curl Bridges & Monotone Cycle Certificates

Self-contained Lean 4 (`import Mathlib`-only, `0 sorry`) formalization uniting:

1. **Birkhoff–Hopf–Seneta TV Contraction & Gauge-Invariant Softmax Rank Collapse:**
   - Elementary `0 sorry` proof of Birkhoff–Hopf–Seneta TV contraction `d_TV(p, q) ≤ tanh(Ω / 4)`
     whenever `log(p_j/q_j) - log(p_k/q_k) ≤ Ω`.
   - `hodgeOscillation L`: the `GL(d_k)`- and shift-invariant max 4-cycle discrete Hodge oscillation
     `Ω(L) = max_{i₁,i₂,j₁,j₂} fourCorner L i₁ i₂ j₁ j₂`, shown identical to the supremum of
     2×2 square-cycle residues.
   - `dobrushin_rowSoftmaxTemp_le_tanh_hodge`: `τ(rowSoftmaxTemp β L) ≤ tanh(β · Ω(L) / 4) < 1`
     for all `β ≥ 0` and logit matrices `L`, with exact zero-slack `2 × 2` equality witness
     `dobrushin_hodge_sharp_2x2` and 4-way rank-1 collapse equivalence `dobrushin_eq_zero_iff`.
   - Banach-space depth-`d` contraction `hodge_depth_rank_collapse_contraction` and coordinatewise
     logit-quantization stability (`dobrushin_quant_softmax_le`, `hodge_quant_depth_contraction`).
2. **Zero-Synergy Additivity, Flat 2-Face Discrete Hodge Curl & Intervention Content Bridge:**
   - Exact Möbius–Harsanyi inversion on `Finset ι`, 2-face curl equivalence
     `twoFaceCurl_eq_squareCycle_residue` and `twoFace_exact_iff_curl_zero`,
     4-way equivalence `synergy_zero_iff_all_2faces_flat`, and the circuit-patching mixed-response
     curl identity `mib_twoFaceCurl_eq_mixed_curl`.
3. **Monotone Policy Lattice, Complete Finite-Step Box Dichotomy & Difference-Cycle Trinity:**
   - Downward monotone edge relaxation, unique greatest feasible solution, finite termination bound
     `relax_trace_length_le_box_span`, and exact finite-step box dichotomy
     (`box_dichotomy_complete`, `feasible_iff_iterate_ge_lo`, `infeasible_iff_exists_replay_below_lo`).
   - Pigeonhole bounded-cycle extraction and unified Bellman–Ford potential theorem over any
     linearly ordered additive commutative group (covering both `ℝ` and `ℤ`).
   - Three-way difference-cycle trinity (`diff_infeasible_iff_neg_cycle`,
     `diff_infeasible_iff_farkas_ray`, `neg_cycle_iff_farkas_ray`), integer shift-monotone
     feasibility (`int_shift_feasible_iff_no_neg_cycle`, `shift_neg_cycle_implies_replay_below_lo`).
   - Strict difference-constraint completeness (`strict_diff_feasible_iff_pos_cycles`) and exact
     `BatchBiasPolyhedron` characterizations via directed cycles and Farkas circulations.
   - Zero-imprecision Galois rank transfer (`galois_zero_imprecision_iff`,
     `galois_real_feasible_iff_lattice_feasible`, `galois_box_dichotomy_complete`).

## Prior Art & Attribution

- **Birkhoff–Dobrushin–Hodge Softmax Rank-Collapse Contraction** (`Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`):
  - Roland L. Dobrushin (1956), *"Central Limit Theorem for Nonstationary Markov Chains. I & II"*,
    *Theory of Probability and Its Applications* 1(1), pp. 65–80 and 1(4), pp. 329–383 — Dobrushin
    ergodicity/TV contraction coefficient `τ₁`.
  - Garrett Birkhoff (1957), *"Extensions of Jentzsch's theorem"*, *Transactions of the American
    Mathematical Society* 85(1), pp. 219–227 — Hilbert projective metric contraction `tanh(Δ / 4)`
    for positive linear operators.
  - Eberhard Hopf (1963), *"An inequality for positive linear integral operators"*, *Journal of
    Mathematics and Mechanics* 12(5), pp. 683–692 — independent oscillation contraction inequality.
  - Eugene Seneta (1981; 2nd ed. 2006), *Non-negative Matrices and Markov Chains*, Springer —
    synthesis linking Dobrushin's ergodicity coefficient with Birkhoff–Hopf projective contraction.
- **Monotone Cycle Certificates, Monotone Policy Lattice, Difference-Constraint Trinity & Galois Rank Transfer** (`Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge`):
  - Alfred Tarski (1955), *"A lattice-theoretical fixpoint theorem and its applications"*, *Pacific
    Journal of Mathematics* 5(2), pp. 285–309 — existence of unique greatest/least fixed points for
    monotone operators on complete/finite lattices.
  - Richard Bellman (1958) / Lester R. Ford Jr. (1956) — difference-constraint system feasibility
    iff no negative directed cycle.
  - Danny Chazan and Willard Miranker (1969), *"Chaotic relaxation"*, *Linear Algebra and its
    Applications* 2(2), pp. 199–222 — convergence and order invariance of asynchronous/trace-replayed
    monotone relaxations.
  - Gyula Farkas (1902) — Farkas' Lemma / linear infeasibility certificates (nonnegative cycle
    circulations in the left nullspace of the incidence matrix).
- **Harsanyi–Möbius Inversion & Flat 2-Face Discrete Hodge Curl Bridge** (`Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`):
  - John C. Harsanyi (1963), *"A Simplified Bargaining Model for the n-Person Cooperative Game"*,
    *International Economic Review* 4(2), pp. 194–220 — Harsanyi dividends (Möbius transform on the
    Boolean subset lattice `2^N`).
  - Michel Grabisch and Marc Roubens (1999), *"An axiomatic approach to the concept of interaction
    among players in cooperative games"*, *International Journal of Game Theory* 28, pp. 547–565 —
    axiomatic coalition interaction indices via Möbius inversion.
  - Beno Eckmann (1944) and Lek-Heng Lim (2020) — combinatorial Hodge theory on graphs.

## Scope & Non-Claims

- **Dobrushin–Birkhoff–Hodge Contraction:** Applies to strictly positive finite probability vectors
  and row-stochastic softmax matrices over finite index sets. The `tanh(Ω / 4)` contraction bound
  is exact for linear row-stochastic mixing without residual connections or LayerNorm/RMSNorm
  rescaling; multi-layer transformer rank-collapse bounds require separate accounting for skip
  connections and value-matrix norms.
- **Monotone Cycle Certificates & Galois Transfer:** Applies to finite systems of unary monotone
  constraints `x_j ≤ f_{ij}(x_i)` on finite boxes or real difference constraints
  `x_j - x_i ≤ w_{ij}`. Zero-imprecision Galois transfer requires the explicit closure condition
  `galois_zero_imprecision_iff`; arbitrary nonlinear multi-variable constraints outside the
  monotone/difference class are not covered.
- **Flat 2-Face Harsanyi Curl Bridge:** Applies to arbitrary finite set functions
  `f : Finset ι → ℝ` (e.g., intervention/ablation readouts on finite component rosters). The
  additivity equivalence characterizes purely additive set functions `g(U) = c + ∑_{i∈U} a_i`;
  higher-order (`k ≥ 2`) polynomial or interaction-index surrogates and Monte Carlo estimator
  sampling variance are outside scope.
-/

namespace StandaloneProofs.DiscreteHodgeAndTransport.DobrushinMarkovContractionAndHodgeRankCollapse

open scoped BigOperators Matrix
open Finset

/-! ## 1. Foundational Discrete Graph, Square 4-Cycle & Softmax Gauge Preliminaries -/

section Preliminaries

/-- A finite directed multigraph with vertex type `V`, edge type `E`, and incidence maps `src`, `tgt`. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

/-- Discrete 0-to-1 coboundary (graph gradient): `(d₀ φ)(e) = φ(tgt e) - φ(src e)`. -/
def d0 {V E : Type*} (G : DirGraph V E) (φ : V → ℝ) (e : E) : ℝ :=
  φ (G.tgt e) - φ (G.src e)

/-- A 1-cochain `ω : E → ℝ` is exact if it is the coboundary of some 0-cochain `φ : V → ℝ`. -/
def IsExact {V E : Type*} (G : DirGraph V E) (ω : E → ℝ) : Prop :=
  ∃ φ : V → ℝ, ω = d0 G φ

/-- Start vertex of an oriented edge step `(e, dir)`. -/
def stepStart {V E : Type*} (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.src s.1 else G.tgt s.1

/-- End vertex of an oriented edge step `(e, dir)`. -/
def stepEnd {V E : Type*} (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.tgt s.1 else G.src s.1

/-- Signed evaluation of a 1-cochain `ω` on an oriented edge step. -/
def stepEval {E : Type*} (ω : E → ℝ) (s : E × Bool) : ℝ :=
  if s.2 then ω s.1 else -ω s.1

/-- Oriented walk validity from vertex `u` to vertex `v`. -/
def IsWalk {V E : Type*} (G : DirGraph V E) : V → V → List (E × Bool) → Prop
  | u, v, [] => u = v
  | u, v, s :: ws => stepStart G s = u ∧ IsWalk G (stepEnd G s) v ws

/-- Line integral (circulation) of a 1-cochain `ω` along an oriented walk. -/
def walkSum {E : Type*} (ω : E → ℝ) : List (E × Bool) → ℝ
  | [] => 0
  | s :: ws => stepEval ω s + walkSum ω ws

/-- Canonical 4-edge directed square graph on `Fin 2 × Fin 2` (2×2 interaction square). -/
def squareGraph : DirGraph (Fin 2 × Fin 2) (Fin 4) where
  src
    | ⟨0, _⟩ => (0, 0)
    | ⟨1, _⟩ => (0, 1)
    | ⟨2, _⟩ => (1, 1)
    | ⟨3, _⟩ => (1, 0)
  tgt
    | ⟨0, _⟩ => (0, 1)
    | ⟨1, _⟩ => (1, 1)
    | ⟨2, _⟩ => (1, 0)
    | ⟨3, _⟩ => (0, 0)

/-- The canonical closed 4-cycle walk around `squareGraph`. -/
def squareCycle : List (Fin 4 × Bool) :=
  [(0, true), (1, true), (2, true), (3, true)]

/-- Alternating 1-cochain on `squareGraph` associated to a 2×2 table `F : Fin 2 → Fin 2 → ℝ`. -/
def squareCochain (F : Fin 2 → Fin 2 → ℝ) : Fin 4 → ℝ
  | ⟨0, _⟩ => F 0 0
  | ⟨1, _⟩ => -F 0 1
  | ⟨2, _⟩ => F 1 1
  | ⟨3, _⟩ => -F 1 0

theorem squareCycle_residue_eq_four_corner (F : Fin 2 → Fin 2 → ℝ) :
    walkSum (squareCochain F) squareCycle = F 1 1 - F 0 1 - F 1 0 + F 0 0 := by
  simp only [walkSum, squareCycle, stepEval, squareCochain, ↓reduceIte]
  ring

theorem square_additive_iff_exact_iff_zero_residue (F : Fin 2 → Fin 2 → ℝ) :
    ((∃ l r : Fin 2 → ℝ, ∀ i j : Fin 2, F i j = l i + r j) ↔
      IsExact squareGraph (squareCochain F)) ∧
    (IsExact squareGraph (squareCochain F) ↔ F 1 1 - F 0 1 - F 1 0 + F 0 0 = 0) := by
  have h1 : (∃ l r : Fin 2 → ℝ, ∀ i j : Fin 2, F i j = l i + r j) →
      IsExact squareGraph (squareCochain F) := by
    rintro ⟨l, r, hlr⟩
    refine ⟨fun p => match p with
      | (0, 0) => 0
      | (0, 1) => l 0 + r 0
      | (1, 1) => r 0 - r 1
      | (1, 0) => l 1 + r 0, ?_⟩
    funext e
    fin_cases e <;> simp [squareCochain, d0, squareGraph, hlr] <;> ring
  have h2 : IsExact squareGraph (squareCochain F) → F 1 1 - F 0 1 - F 1 0 + F 0 0 = 0 := by
    rintro ⟨φ, hφ⟩
    have h0 := congrFun hφ 0
    have h1 := congrFun hφ 1
    have h2 := congrFun hφ 2
    have h3 := congrFun hφ 3
    simp only [squareCochain, d0, squareGraph] at h0 h1 h2 h3
    linarith
  have h3 : F 1 1 - F 0 1 - F 1 0 + F 0 0 = 0 →
      ∃ l r : Fin 2 → ℝ, ∀ i j : Fin 2, F i j = l i + r j := by
    intro hzero
    refine ⟨fun i => if i = 0 then F 0 0 else F 1 0,
      fun j => if j = 0 then 0 else F 0 1 - F 0 0, ?_⟩
    intro i j
    fin_cases i <;> fin_cases j <;> (simp; try linarith)
  exact ⟨⟨h1, fun h => h3 (h2 h)⟩, ⟨h2, fun h => h1 (h3 h)⟩⟩

/-- Four-corner cross-difference of a table `L : Q → K → ℝ`. -/
def fourCorner {Q K : Type*} (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) : ℝ :=
  L i₁ j₁ - L i₁ j₂ - L i₂ j₁ + L i₂ j₂

/-- Restriction of `L : Q → K → ℝ` to a 2×2 sub-square indexed by `Fin 2 → Fin 2 → ℝ`. -/
def subSquare {Q K : Type*} (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) (a b : Fin 2) : ℝ :=
  L (if a = 0 then i₂ else i₁) (if b = 0 then j₂ else j₁)

theorem subSquare_residue_eq_fourCorner {Q K : Type*} (L : Q → K → ℝ)
    (i₁ i₂ : Q) (j₁ j₂ : K) :
    walkSum (squareCochain (subSquare L i₁ i₂ j₁ j₂)) squareCycle =
      fourCorner L i₁ i₂ j₁ j₂ := by
  rw [squareCycle_residue_eq_four_corner]
  simp [subSquare, fourCorner]; ring

/-- `GL(d_k)` invariance of `Q Kᵀ` bilinear logit matrices. -/
theorem qkLogits_gl_gauge_invariant {Q K D : Type*} [Fintype D] [DecidableEq D]
    (M_Q : Matrix Q D ℝ) (M_K : Matrix K D ℝ)
    (G Ginv : Matrix D D ℝ) (hG : G * Ginv = 1) :
    (M_Q * G) * (M_K * Ginvᵀ)ᵀ = M_Q * M_Kᵀ := by
  rw [Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.mul_assoc,
    ← Matrix.mul_assoc G Ginv M_Kᵀ, hG, Matrix.one_mul]

/-- Row-wise softmax of a logit matrix `L : Q → K → ℝ`. -/
noncomputable def rowSoftmax {Q K : Type*} [Fintype K] (L : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  Real.exp (L i j) / ∑ k : K, Real.exp (L i k)

/-- Temperature-`β` row-wise softmax: `rowSoftmaxTemp β L = rowSoftmax (β • L)`. -/
noncomputable def rowSoftmaxTemp {Q K : Type*} [Fintype K] (β : ℝ) (L : Q → K → ℝ)
    (i : Q) (j : K) : ℝ :=
  rowSoftmax (fun r c => β * L r c) i j

theorem rowSoftmax_pos {Q K : Type*} [Fintype K] [Nonempty K] (L : Q → K → ℝ) (i : Q) (j : K) :
    0 < rowSoftmax L i j :=
  div_pos (Real.exp_pos _) (Finset.sum_pos (fun _ _ => Real.exp_pos _) Finset.univ_nonempty)

theorem rowSoftmax_sum_one {Q K : Type*} [Fintype K] [Nonempty K] (L : Q → K → ℝ) (i : Q) :
    ∑ j : K, rowSoftmax L i j = 1 := by
  unfold rowSoftmax
  rw [← Finset.sum_div]
  exact div_self (Finset.sum_pos (fun _ _ => Real.exp_pos _) Finset.univ_nonempty).ne'

theorem log_rowSoftmax_fourCorner_eq {Q K : Type*} [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) :
    fourCorner (fun i j => Real.log (rowSoftmax L i j)) i₁ i₂ j₁ j₂ =
      fourCorner L i₁ i₂ j₁ j₂ := by
  have hlog : ∀ i j, Real.log (rowSoftmax L i j) =
      L i j - Real.log (∑ k : K, Real.exp (L i k)) := by
    intro i j
    unfold rowSoftmax
    rw [Real.log_div (Real.exp_pos _).ne'
        (Finset.sum_pos (fun _ _ => Real.exp_pos _) Finset.univ_nonempty).ne', Real.log_exp]
  unfold fourCorner
  simp_rw [hlog]
  ring

theorem fourCorner_log_rowSoftmaxTemp_eq {Q K : Type*} [Fintype K] [Nonempty K]
    (β : ℝ) (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) :
    fourCorner (fun i j => Real.log (rowSoftmaxTemp β L i j)) i₁ i₂ j₁ j₂ =
      β * fourCorner L i₁ i₂ j₁ j₂ := by
  unfold rowSoftmaxTemp
  rw [log_rowSoftmax_fourCorner_eq]
  unfold fourCorner
  ring

/-- A matrix `A : Q → K → ℝ` has identical rows (rank-1 collapse for row-stochastic matrices). -/
def HasIdenticalRows {Q K : Type*} (A : Q → K → ℝ) : Prop :=
  ∀ i₁ i₂ : Q, ∀ j : K, A i₁ j = A i₂ j

/-- Double-centered table `L - rowMean - colMean + grandMean`. -/
noncomputable def doubleCenter {Q K : Type*} [Fintype Q] [Fintype K]
    (L : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  L i j
    - (∑ k : K, L i k) / (Fintype.card K : ℝ)
    - (∑ q : Q, L q j) / (Fintype.card Q : ℝ)
    + (∑ q : Q, ∑ k : K, L q k) / ((Fintype.card Q : ℝ) * (Fintype.card K : ℝ))

/-- Gauge-invariant intrinsic interaction `doubleCenter (log A)` of a positive attention matrix. -/
noncomputable def intrinsicInteraction {Q K : Type*} [Fintype Q] [Fintype K]
    (A : Q → K → ℝ) : Q → K → ℝ :=
  doubleCenter (fun i j => Real.log (A i j))

theorem doubleCenter_eq_avg_fourCorner {Q K : Type*} [Fintype Q] [Nonempty Q]
    [Fintype K] [Nonempty K] (L : Q → K → ℝ) (i : Q) (j : K) :
    doubleCenter L i j =
      (∑ q : Q, ∑ k : K, fourCorner L i q j k) /
        ((Fintype.card Q : ℝ) * (Fintype.card K : ℝ)) := by
  have hQ : (Fintype.card Q : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr Fintype.card_ne_zero
  have hK : (Fintype.card K : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr Fintype.card_ne_zero
  unfold doubleCenter fourCorner
  have hsum :
      ∑ q : Q, ∑ k : K, (L i j - L i k - L q j + L q k) =
        (Fintype.card Q : ℝ) * (Fintype.card K : ℝ) * L i j
        - (Fintype.card Q : ℝ) * (∑ k : K, L i k)
        - (Fintype.card K : ℝ) * (∑ q : Q, L q j)
        + ∑ q : Q, ∑ k : K, L q k := by
    simp only [Finset.sum_add_distrib, Finset.sum_sub_distrib, Finset.sum_const,
      Finset.card_univ, nsmul_eq_mul]
    rw [← Finset.mul_sum]
    ring
  rw [hsum]
  field_simp [hQ, hK]

theorem intrinsicInteraction_eq_centered_logits {Q K : Type*} [Fintype Q] [Nonempty Q]
    [Fintype K] [Nonempty K] (L : Q → K → ℝ) :
    intrinsicInteraction (rowSoftmax L) = doubleCenter L := by
  funext i j
  unfold intrinsicInteraction
  rw [doubleCenter_eq_avg_fourCorner, doubleCenter_eq_avg_fourCorner]
  congr 1
  exact Finset.sum_congr rfl fun q _ => Finset.sum_congr rfl fun k _ =>
    log_rowSoftmax_fourCorner_eq L i q j k

/-- Five-way equivalence characterizing rank-1 attention collapse. -/
theorem rankOne_collapse_tfae {Q K : Type*} [Fintype Q] [Nonempty Q]
    [Fintype K] [Nonempty K] (L : Q → K → ℝ) :
    List.TFAE [
      HasIdenticalRows (rowSoftmax L),
      ∃ (r : Q → ℝ) (c : K → ℝ), ∀ i j, L i j = r i + c j,
      ∀ i₁ i₂ j₁ j₂, fourCorner (fun i j => Real.log (rowSoftmax L i j)) i₁ i₂ j₁ j₂ = 0,
      ∀ i₁ i₂ j₁ j₂, IsExact squareGraph
        (squareCochain (subSquare (fun i j => Real.log (rowSoftmax L i j)) i₁ i₂ j₁ j₂)),
      intrinsicInteraction (rowSoftmax L) = 0
    ] := by
  have hlog_sq_exact : ∀ i₁ i₂ j₁ j₂,
      IsExact squareGraph
          (squareCochain (subSquare (fun i j => Real.log (rowSoftmax L i j)) i₁ i₂ j₁ j₂)) ↔
        fourCorner L i₁ i₂ j₁ j₂ = 0 := by
    intro i₁ i₂ j₁ j₂
    rw [(square_additive_iff_exact_iff_zero_residue _).2,
      ← squareCycle_residue_eq_four_corner,
      subSquare_residue_eq_fourCorner, log_rowSoftmax_fourCorner_eq]
  tfae_have 1 → 3 := by
    intro hrows i₁ i₂ j₁ j₂
    unfold fourCorner
    dsimp only
    rw [hrows i₁ i₂ j₁, hrows i₁ i₂ j₂]
    ring
  tfae_have 3 → 4 := by
    intro h4 i₁ i₂ j₁ j₂
    rw [hlog_sq_exact, ← log_rowSoftmax_fourCorner_eq]
    exact h4 i₁ i₂ j₁ j₂
  tfae_have 4 → 5 := by
    intro hex
    rw [intrinsicInteraction_eq_centered_logits]
    funext i j
    rw [doubleCenter_eq_avg_fourCorner]
    have hzero : ∀ q k, fourCorner L i q j k = 0 := fun q k => (hlog_sq_exact i q j k).mp (hex i q j k)
    simp [hzero]
  tfae_have 5 → 2 := by
    intro hC
    rw [intrinsicInteraction_eq_centered_logits] at hC
    refine ⟨fun i => (∑ k : K, L i k) / (Fintype.card K : ℝ),
      fun j => (∑ q : Q, L q j) / (Fintype.card Q : ℝ) -
        (∑ q : Q, ∑ k : K, L q k) / ((Fintype.card Q : ℝ) * (Fintype.card K : ℝ)), ?_⟩
    intro i j
    have hij : doubleCenter L i j = 0 := congrFun (congrFun hC i) j
    unfold doubleCenter at hij
    linarith
  tfae_have 2 → 1 := by
    rintro ⟨r, c, hrc⟩ i₁ i₂ j
    have hconst : ∀ i : Q, rowSoftmax L i j =
        Real.exp (c j) / ∑ k : K, Real.exp (c k) := by
      intro i
      unfold rowSoftmax
      simp_rw [hrc, Real.exp_add, ← Finset.mul_sum]
      rw [mul_div_mul_left _ _ (Real.exp_pos (r i)).ne']
    rw [hconst i₁, hconst i₂]
  tfae_finish

theorem rankOne_collapse_iff_intrinsicInteraction_zero
    {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K] (L : Q → K → ℝ) :
    HasIdenticalRows (rowSoftmax L) ↔ intrinsicInteraction (rowSoftmax L) = 0 :=
  (rankOne_collapse_tfae L).out 0 4

/-- Elementary finite-dimensional Farkas infeasibility certificate for `0 ≤ G *ᵥ z + b`. -/
theorem farkas_rect (K n : ℕ) (G : Matrix (Fin K) (Fin n) ℝ) (b lam : Fin K → ℝ)
    (hpos : ∀ k, 0 ≤ lam k) (hker : Matrix.vecMul lam G = 0) (hneg : lam ⬝ᵥ b < 0) :
    ¬ ∃ z : Fin n → ℝ, ∀ k, 0 ≤ G.mulVec z k + b k := by
  rintro ⟨z, hz⟩
  have hnn : 0 ≤ ∑ k : Fin K, lam k * (G.mulVec z k + b k) :=
    Finset.sum_nonneg fun k _ => mul_nonneg (hpos k) (hz k)
  have hmul : lam ⬝ᵥ (G.mulVec z) = 0 := by
    rw [Matrix.dotProduct_mulVec, hker, zero_dotProduct]
  have hsplit : ∑ k : Fin K, lam k * (G.mulVec z k + b k) = lam ⬝ᵥ (G.mulVec z) + lam ⬝ᵥ b := by
    simp only [dotProduct, mul_add, Finset.sum_add_distrib]
  linarith

end Preliminaries

/-! ## 2. Exact Birkhoff–Hopf–Seneta TV Contraction -/

section BirkhoffHopfSeneta

variable {K : Type*} [Fintype K]

/-- Total variation distance `d_TV(p, q) = (1/2) ∑_j |p_j - q_j|`. -/
noncomputable def tvDist (p q : K → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ j : K, |p j - q j|

theorem tvDist_nonneg (p q : K → ℝ) : 0 ≤ tvDist p q :=
  mul_nonneg (by norm_num) (Finset.sum_nonneg fun _ _ => abs_nonneg _)

theorem tvDist_symm (p q : K → ℝ) : tvDist p q = tvDist q p := by
  unfold tvDist
  congr 1
  exact Finset.sum_congr rfl fun j _ => abs_sub_comm (p j) (q j)

theorem tvDist_self (p : K → ℝ) : tvDist p p = 0 := by
  simp [tvDist]

theorem tvDist_eq_zero_iff (p q : K → ℝ) : tvDist p q = 0 ↔ p = q := by
  unfold tvDist
  constructor
  · intro h
    have hsum : ∑ j : K, |p j - q j| = 0 := by linarith
    have hall := (Finset.sum_eq_zero_iff_of_nonneg fun j _ => abs_nonneg (p j - q j)).mp hsum
    funext j
    exact sub_eq_zero.mp (abs_eq_zero.mp (hall j (Finset.mem_univ j)))
  · rintro rfl; simp

/-- Positive-part and negative-part representations of total variation distance for any two
vectors with equal sum (`∑ p = ∑ q`). -/
theorem tvDist_eq_sum_posPart (p q : K → ℝ) (heq : ∑ j : K, p j = ∑ j : K, q j) :
    tvDist p q = ∑ j : K, max (p j - q j) 0 ∧ tvDist p q = ∑ j : K, max (q j - p j) 0 := by
  have hdiff_zero : ∑ j : K, (p j - q j) = 0 := by
    rw [Finset.sum_sub_distrib, heq, sub_self]
  have hpos_id : ∀ x : ℝ, x + |x| = 2 * max x 0 := by
    intro x
    rcases le_total 0 x with hx | hx
    · rw [abs_of_nonneg hx, max_eq_left hx]; ring
    · rw [abs_of_nonpos hx, max_eq_right hx]; ring
  have hneg_id : ∀ x : ℝ, |x| - x = 2 * max (-x) 0 := by
    intro x
    rcases le_total 0 x with hx | hx
    · rw [abs_of_nonneg hx, max_eq_right (neg_nonpos.mpr hx)]; ring
    · rw [abs_of_nonpos hx, max_eq_left (neg_nonneg.mpr hx)]; ring
  have h1 : 2 * ∑ j : K, max (p j - q j) 0 = ∑ j : K, |p j - q j| := by
    rw [Finset.mul_sum]
    have hs : ∑ j : K, 2 * max (p j - q j) 0 = ∑ j : K, ((p j - q j) + |p j - q j|) :=
      Finset.sum_congr rfl fun j _ => (hpos_id (p j - q j)).symm
    rw [hs, Finset.sum_add_distrib, hdiff_zero, zero_add]
  have h2 : 2 * ∑ j : K, max (q j - p j) 0 = ∑ j : K, |p j - q j| := by
    rw [Finset.mul_sum]
    have hs : ∑ j : K, 2 * max (q j - p j) 0 = ∑ j : K, (|p j - q j| - (p j - q j)) :=
      Finset.sum_congr rfl fun j _ => by
        have : q j - p j = -(p j - q j) := by ring
        rw [this, ← hneg_id (p j - q j)]
    rw [hs, Finset.sum_sub_distrib, hdiff_zero, sub_zero]
  unfold tvDist
  exact ⟨by linarith, by linarith⟩

/-- **Birkhoff–Seneta Linear Ratio TV Bound:**
for probability vectors `p, q` (`∑ p = ∑ q = 1`) satisfying `m q_j ≤ p_j ≤ M q_j` with `m < M`,
`d_TV(p, q) ≤ (M - 1) * (1 - m) / (M - m)`. -/
theorem birkhoff_tv_ratio_bound (p q : K → ℝ) {m M : ℝ} (hmM : m < M)
    (hp : ∑ j : K, p j = 1) (hq : ∑ j : K, q j = 1)
    (hlo : ∀ j : K, m * q j ≤ p j) (hhi : ∀ j : K, p j ≤ M * q j) :
    tvDist p q ≤ (M - 1) * (1 - m) / (M - m) := by
  classical
  have hm1 : m ≤ 1 := by
    have hs : ∑ j : K, m * q j ≤ ∑ j : K, p j := Finset.sum_le_sum fun j _ => hlo j
    rw [← Finset.mul_sum, hq, hp, mul_one] at hs
    exact hs
  have h1M : 1 ≤ M := by
    have hs : ∑ j : K, p j ≤ ∑ j : K, M * q j := Finset.sum_le_sum fun j _ => hhi j
    rw [← Finset.mul_sum, hq, hp, mul_one] at hs
    exact hs
  let S : Finset K := Finset.univ.filter (fun j => q j ≤ p j)
  let a : ℝ := ∑ j ∈ S, q j
  have hcompl : ∑ j ∈ Sᶜ, q j = 1 - a := by
    have hadd := Finset.sum_add_sum_compl S q
    rw [hq] at hadd
    dsimp [a]
    linarith
  have htv_S : tvDist p q ≤ (M - 1) * a := by
    rw [(tvDist_eq_sum_posPart p q (hp.trans hq.symm)).1]
    have hsplit : ∑ j : K, max (p j - q j) 0 = ∑ j ∈ S, (p j - q j) := by
      rw [← Finset.sum_add_sum_compl S]
      have hS : ∑ j ∈ S, max (p j - q j) 0 = ∑ j ∈ S, (p j - q j) :=
        Finset.sum_congr rfl fun j hj =>
          max_eq_left (sub_nonneg.mpr (Finset.mem_filter.mp hj).2)
      have hSc : ∑ j ∈ Sᶜ, max (p j - q j) 0 = 0 :=
        Finset.sum_eq_zero fun j hj => by
          have hlt : p j < q j := by
            have := Finset.mem_compl.mp hj
            simp only [S, Finset.mem_filter, Finset.mem_univ, true_and, not_le] at this
            exact this
          exact max_eq_right (sub_nonpos.mpr hlt.le)
      rw [hS, hSc, add_zero]
    rw [hsplit]
    dsimp [a]
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum fun j _ => by linarith [hhi j]
  have htv_Sc : tvDist p q ≤ (1 - m) * (1 - a) := by
    rw [(tvDist_eq_sum_posPart p q (hp.trans hq.symm)).2]
    have hsplit : ∑ j : K, max (q j - p j) 0 = ∑ j ∈ Sᶜ, (q j - p j) := by
      rw [← Finset.sum_add_sum_compl S]
      have hS : ∑ j ∈ S, max (q j - p j) 0 = 0 :=
        Finset.sum_eq_zero fun j hj =>
          max_eq_right (sub_nonpos.mpr (Finset.mem_filter.mp hj).2)
      have hSc : ∑ j ∈ Sᶜ, max (q j - p j) 0 = ∑ j ∈ Sᶜ, (q j - p j) :=
        Finset.sum_congr rfl fun j hj => by
          have hlt : p j < q j := by
            have := Finset.mem_compl.mp hj
            simp only [S, Finset.mem_filter, Finset.mem_univ, true_and, not_le] at this
            exact this
          exact max_eq_left (sub_nonneg.mpr hlt.le)
      rw [hS, hSc, zero_add]
    rw [hsplit, ← hcompl, Finset.mul_sum]
    exact Finset.sum_le_sum fun j _ => by linarith [hlo j]
  have hcomb : (M - m) * tvDist p q ≤ (M - 1) * (1 - m) := by
    have h1 := mul_le_mul_of_nonneg_left htv_S (sub_nonneg.mpr hm1)
    have h2 := mul_le_mul_of_nonneg_left htv_Sc (sub_nonneg.mpr h1M)
    linarith
  exact (le_div_iff₀ (sub_pos.mpr hmM)).mpr (by linarith)

/-- **Sharp AM-GM Step of Birkhoff–Hopf–Seneta:**
for `0 < m < M`, `(M - 1)(1 - m) / (M - m) ≤ (√(M / m) - 1) / (√(M / m) + 1)` via the exact
square excess `(√M - √m)² - (M - 1)(1 - m) = (√(M * m) - 1)² ≥ 0`. -/
theorem birkhoff_amgm_ratio {m M : ℝ} (hm : 0 < m) (hmM : m < M) :
    (M - 1) * (1 - m) / (M - m) ≤ (Real.sqrt (M / m) - 1) / (Real.sqrt (M / m) + 1) := by
  have hM : 0 < M := lt_trans hm hmM
  have hsm : 0 < Real.sqrt m := Real.sqrt_pos.mpr hm
  have hsM : 0 < Real.sqrt M := Real.sqrt_pos.mpr hM
  have hsqrt_div : Real.sqrt (M / m) = Real.sqrt M / Real.sqrt m := Real.sqrt_div hM.le m
  have hrhs_eq : (Real.sqrt (M / m) - 1) / (Real.sqrt (M / m) + 1) =
      (Real.sqrt M - Real.sqrt m) ^ 2 / (M - m) := by
    rw [hsqrt_div]
    have hsum_pos : 0 < Real.sqrt M + Real.sqrt m := add_pos hsM hsm
    have hdiff_sq : (Real.sqrt M - Real.sqrt m) * (Real.sqrt M + Real.sqrt m) = M - m := by
      have : (Real.sqrt M) ^ 2 - (Real.sqrt m) ^ 2 = M - m := by
        rw [Real.sq_sqrt hM.le, Real.sq_sqrt hm.le]
      linarith
    have h1 : (Real.sqrt M / Real.sqrt m - 1) / (Real.sqrt M / Real.sqrt m + 1) =
        (Real.sqrt M - Real.sqrt m) / (Real.sqrt M + Real.sqrt m) := by
      field_simp [hsm.ne', hsum_pos.ne']
    rw [h1, div_eq_div_iff hsum_pos.ne' (sub_pos.mpr hmM).ne']
    nlinarith
  rw [hrhs_eq]
  apply div_le_div_of_nonneg_right _ (sub_pos.mpr hmM).le
  have hexcess : (Real.sqrt M - Real.sqrt m) ^ 2 - (M - 1) * (1 - m) =
      (Real.sqrt M * Real.sqrt m - 1) ^ 2 := by
    have hsqM : Real.sqrt M ^ 2 = M := Real.sq_sqrt hM.le
    have hsqm : Real.sqrt m ^ 2 = m := Real.sq_sqrt hm.le
    nlinarith
  nlinarith [sq_nonneg (Real.sqrt M * Real.sqrt m - 1)]

/-- **Exact `Real.tanh` Identity:** for every `R > 0`,
`(√R - 1) / (√R + 1) = Real.tanh (Real.log R / 4)`. -/
theorem sqrt_ratio_eq_tanh_log {R : ℝ} (hR : 0 < R) :
    (Real.sqrt R - 1) / (Real.sqrt R + 1) = Real.tanh (Real.log R / 4) := by
  set t := Real.log R / 4
  have het_pos : 0 < Real.exp t := Real.exp_pos t
  have hsqrt_eq : Real.sqrt R = Real.exp (2 * t) := by
    have h2t : 2 * t = Real.log R / 2 := by dsimp [t]; ring
    rw [h2t]
    have hsq : Real.exp (Real.log R / 2) ^ 2 = R := by
      rw [← Real.exp_nat_mul]
      have : (2 : ℕ) * (Real.log R / 2) = Real.log R := by push_cast; ring
      rw [this, Real.exp_log hR]
    have hnn : 0 ≤ Real.exp (Real.log R / 2) := (Real.exp_pos _).le
    exact (Real.sqrt_eq_iff_eq_sq hR.le hnn).mpr hsq.symm
  rw [hsqrt_eq, Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
  have hexp2 : Real.exp (2 * t) = Real.exp t * Real.exp t := by
    rw [← Real.exp_add]; congr 1; ring
  have hexpneg : Real.exp (-t) = (Real.exp t)⁻¹ := Real.exp_neg t
  rw [hexp2, hexpneg]
  field_simp [het_pos.ne']

/-- Monotonicity of `Real.tanh` on `ℝ`. -/
theorem tanh_mono {x y : ℝ} (hxy : x ≤ y) : Real.tanh x ≤ Real.tanh y := by
  rw [Real.tanh_eq_sinh_div_cosh, Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq,
    Real.sinh_eq, Real.cosh_eq]
  have hcx : 0 < (Real.exp x + Real.exp (-x)) / 2 := by positivity
  have hcy : 0 < (Real.exp y + Real.exp (-y)) / 2 := by positivity
  rw [div_le_div_iff₀ hcx hcy]
  have h1 : Real.exp x ≤ Real.exp y := Real.exp_le_exp.mpr hxy
  have h2 : Real.exp (-y) ≤ Real.exp (-x) := Real.exp_le_exp.mpr (by linarith)
  have hprod : Real.exp x * Real.exp (-y) ≤ Real.exp y * Real.exp (-x) :=
    mul_le_mul h1 h2 (Real.exp_pos _).le (Real.exp_pos _).le
  linarith

/-- Strict `< 1` bound for `Real.tanh` on all of `ℝ`. -/
theorem tanh_lt_one (x : ℝ) : Real.tanh x < 1 := by
  rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
  have hc : 0 < (Real.exp x + Real.exp (-x)) / 2 := by positivity
  rw [div_lt_one hc]
  linarith [Real.exp_pos (-x)]

/-- **Birkhoff–Hopf–Seneta TV Contraction Theorem (`birkhoff_hopf_tv_le_tanh`):**
for any positive probability distributions `p, q` on finite nonempty `K` whose log-ratio
oscillation satisfies `∀ j k, log (p_j / q_j) - log (p_k / q_k) ≤ Ω`,
`d_TV(p, q) ≤ Real.tanh (Ω / 4)`. -/
theorem birkhoff_hopf_tv_le_tanh [Nonempty K] (p q : K → ℝ) {Ω : ℝ}
    (hp0 : ∀ j : K, 0 < p j) (hq0 : ∀ j : K, 0 < q j)
    (hp : ∑ j : K, p j = 1) (hq : ∑ j : K, q j = 1)
    (hosc : ∀ j k : K, Real.log (p j / q j) - Real.log (p k / q k) ≤ Ω) :
    tvDist p q ≤ Real.tanh (Ω / 4) := by
  obtain ⟨j_min, _, hj_min⟩ := Finset.exists_min_image Finset.univ (fun j => p j / q j)
    Finset.univ_nonempty
  obtain ⟨j_max, _, hj_max⟩ := Finset.exists_max_image Finset.univ (fun j => p j / q j)
    Finset.univ_nonempty
  set m := p j_min / q j_min
  set M := p j_max / q j_max
  have hm : 0 < m := div_pos (hp0 j_min) (hq0 j_min)
  have hM : 0 < M := div_pos (hp0 j_max) (hq0 j_max)
  have hlo : ∀ j : K, m * q j ≤ p j := fun j =>
    (le_div_iff₀ (hq0 j)).mp (hj_min j (Finset.mem_univ j))
  have hhi : ∀ j : K, p j ≤ M * q j := fun j =>
    (div_le_iff₀ (hq0 j)).mp (hj_max j (Finset.mem_univ j))
  have hmM_le : m ≤ M := hj_min j_max (Finset.mem_univ j_max)
  have hlogR : Real.log (M / m) ≤ Ω := by
    rw [Real.log_div hM.ne' hm.ne']
    exact hosc j_max j_min
  rcases eq_or_lt_of_le hmM_le with heq | hmM
  · have hΩ0 : 0 ≤ Ω := by
      have := hosc j_min j_min
      linarith
    have hm1 : m = 1 := by
      have hs1 : ∑ j : K, m * q j ≤ ∑ j : K, p j := Finset.sum_le_sum fun j _ => hlo j
      have hs2 : ∑ j : K, p j ≤ ∑ j : K, M * q j := Finset.sum_le_sum fun j _ => hhi j
      rw [← Finset.mul_sum, hq, hp, mul_one] at hs1 hs2
      linarith
    have hpq : p = q := by
      funext j
      have h1 := hlo j
      have h2 := hhi j
      rw [← heq] at h2
      rw [hm1, one_mul] at h1 h2
      linarith
    rw [hpq, tvDist_self]
    have h0 : Real.tanh 0 = 0 := by simp [Real.tanh_eq_sinh_div_cosh]
    rw [← h0]
    exact tanh_mono (by linarith)
  · have h1 := birkhoff_tv_ratio_bound p q hmM hp hq hlo hhi
    have h2 := birkhoff_amgm_ratio hm hmM
    have h3 := sqrt_ratio_eq_tanh_log (div_pos hM hm)
    have h4 := tanh_mono (div_le_div_of_nonneg_right hlogR (by norm_num : (0 : ℝ) ≤ 4))
    linarith

end BirkhoffHopfSeneta

/-! ## 3. Birkhoff–Dobrushin–Hodge Softmax Contraction & Rank Collapse -/

section DobrushinHodgeSoftmax

variable {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]

/-- Dobrushin ergodicity coefficient `τ(A) = max_{i₁, i₂} d_TV(A_{i₁}, A_{i₂})`. -/
noncomputable def dobrushinCoeff (A : Q → K → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty (fun p : Q × Q => tvDist (A p.1) (A p.2))

/-- **Max 4-Cycle Hodge Oscillation** `Ω(L) = max_{i₁, i₂, j₁, j₂} fourCorner L i₁ i₂ j₁ j₂`. -/
def hodgeOscillation (L : Q → K → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty
    (fun t : (Q × Q) × (K × K) => fourCorner L t.1.1 t.1.2 t.2.1 t.2.2)

omit [Nonempty K] in
theorem tvDist_le_dobrushinCoeff (A : Q → K → ℝ) (i₁ i₂ : Q) :
    tvDist (A i₁) (A i₂) ≤ dobrushinCoeff A :=
  Finset.le_sup' (fun p : Q × Q => tvDist (A p.1) (A p.2)) (Finset.mem_univ (i₁, i₂))

omit [Nonempty K] in
theorem dobrushinCoeff_le_iff (A : Q → K → ℝ) (c : ℝ) :
    dobrushinCoeff A ≤ c ↔ ∀ i₁ i₂ : Q, tvDist (A i₁) (A i₂) ≤ c := by
  unfold dobrushinCoeff
  rw [Finset.sup'_le_iff]
  constructor
  · intro h i₁ i₂; exact h (i₁, i₂) (Finset.mem_univ _)
  · intro h ⟨i₁, i₂⟩ _; exact h i₁ i₂

omit [Nonempty K] in
theorem dobrushinCoeff_nonneg (A : Q → K → ℝ) : 0 ≤ dobrushinCoeff A := by
  obtain ⟨i₀⟩ := ‹Nonempty Q›
  exact le_trans (tvDist_nonneg (A i₀) (A i₀)) (tvDist_le_dobrushinCoeff A i₀ i₀)

theorem fourCorner_le_hodgeOscillation (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) :
    fourCorner L i₁ i₂ j₁ j₂ ≤ hodgeOscillation L :=
  Finset.le_sup'
    (fun t : (Q × Q) × (K × K) => fourCorner L t.1.1 t.1.2 t.2.1 t.2.2)
    (Finset.mem_univ ((i₁, i₂), (j₁, j₂)))

theorem abs_fourCorner_le_hodgeOscillation (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) :
    |fourCorner L i₁ i₂ j₁ j₂| ≤ hodgeOscillation L := by
  rw [abs_le]
  refine ⟨?_, fourCorner_le_hodgeOscillation L i₁ i₂ j₁ j₂⟩
  have hswap : fourCorner L i₁ i₂ j₂ j₁ = -fourCorner L i₁ i₂ j₁ j₂ := by
    unfold fourCorner; ring
  linarith [fourCorner_le_hodgeOscillation L i₁ i₂ j₂ j₁]

theorem hodgeOscillation_nonneg (L : Q → K → ℝ) : 0 ≤ hodgeOscillation L := by
  obtain ⟨i₀⟩ := ‹Nonempty Q›
  obtain ⟨j₀⟩ := ‹Nonempty K›
  have h0 : fourCorner L i₀ i₀ j₀ j₀ = 0 := by
    unfold fourCorner; ring
  linarith [fourCorner_le_hodgeOscillation L i₀ i₀ j₀ j₀]

/-- `hodgeOscillation L` is identically the supremum of 4-cycle residues across all 2×2 sub-squares. -/
theorem hodgeOscillation_eq_sup_squareCycle (L : Q → K → ℝ) :
    hodgeOscillation L =
      Finset.univ.sup' Finset.univ_nonempty
        (fun t : (Q × Q) × (K × K) =>
          walkSum (squareCochain (subSquare L t.1.1 t.1.2 t.2.1 t.2.2)) squareCycle) := by
  unfold hodgeOscillation
  refine le_antisymm ?_ ?_ <;> rw [Finset.sup'_le_iff] <;> intro t ht
  · rw [← subSquare_residue_eq_fourCorner L t.1.1 t.1.2 t.2.1 t.2.2]
    exact Finset.le_sup' (f := fun t : (Q × Q) × (K × K) =>
      walkSum (squareCochain (subSquare L t.1.1 t.1.2 t.2.1 t.2.2)) squareCycle) ht
  · rw [subSquare_residue_eq_fourCorner L t.1.1 t.1.2 t.2.1 t.2.2]
    exact Finset.le_sup' (f := fun t : (Q × Q) × (K × K) =>
      fourCorner L t.1.1 t.1.2 t.2.1 t.2.2) ht

/-- Arbitrary query row-shifts `r_i` and key column-shifts `b_j` leave `hodgeOscillation L` invariant. -/
theorem hodgeOscillation_shift_invariant (L : Q → K → ℝ) (r : Q → ℝ) (b : K → ℝ) :
    hodgeOscillation (fun i j => L i j + r i + b j) = hodgeOscillation L := by
  unfold hodgeOscillation
  have heq : (fun t : (Q × Q) × (K × K) =>
      fourCorner (fun i j => L i j + r i + b j) t.1.1 t.1.2 t.2.1 t.2.2) =
      (fun t : (Q × Q) × (K × K) =>
        fourCorner L t.1.1 t.1.2 t.2.1 t.2.2) := by
    funext ⟨⟨i₁, i₂⟩, ⟨j₁, j₂⟩⟩
    unfold fourCorner
    ring
  rw [heq]

/-- `GL(d_k)` `QK` gauge invariance of `hodgeOscillation`. -/
theorem hodgeOscillation_gl_gauge_invariant {D : Type*} [Fintype D] [DecidableEq D]
    (M_Q : Matrix Q D ℝ) (M_K : Matrix K D ℝ)
    (G Ginv : Matrix D D ℝ) (hG : G * Ginv = 1) :
    hodgeOscillation ((M_Q * G) * (M_K * Ginvᵀ)ᵀ) = hodgeOscillation (M_Q * M_Kᵀ) := by
  rw [qkLogits_gl_gauge_invariant M_Q M_K G Ginv hG]

/-- `hodgeOscillation L = 0` iff all 2×2 four-corner interactions vanish iff `rowSoftmax L`
collapses to rank 1 iff `intrinsicInteraction (rowSoftmax L) = 0`. -/
theorem hodgeOscillation_eq_zero_iff (L : Q → K → ℝ) :
    (hodgeOscillation L = 0 ↔ ∀ i₁ i₂ j₁ j₂, fourCorner L i₁ i₂ j₁ j₂ = 0) ∧
    (hodgeOscillation L = 0 ↔ HasIdenticalRows (rowSoftmax L)) ∧
    (hodgeOscillation L = 0 ↔ intrinsicInteraction (rowSoftmax L) = 0) := by
  have h1 : hodgeOscillation L = 0 ↔
      ∀ i₁ i₂ j₁ j₂, fourCorner L i₁ i₂ j₁ j₂ = 0 := by
    constructor
    · intro h0 i₁ i₂ j₁ j₂
      have habs := abs_fourCorner_le_hodgeOscillation L i₁ i₂ j₁ j₂
      rw [h0] at habs
      exact abs_nonpos_iff.mp habs
    · intro hall
      refine le_antisymm ?_ (hodgeOscillation_nonneg L)
      unfold hodgeOscillation
      rw [Finset.sup'_le_iff]
      intro ⟨⟨i₁, i₂⟩, ⟨j₁, j₂⟩⟩ _
      rw [hall i₁ i₂ j₁ j₂]
  have h2 : (∀ i₁ i₂ j₁ j₂, fourCorner L i₁ i₂ j₁ j₂ = 0) ↔
      HasIdenticalRows (rowSoftmax L) := by
    have htfae := (rankOne_collapse_tfae L).out 0 2
    rw [htfae]
    constructor <;> intro h i₁ i₂ j₁ j₂
    · rw [log_rowSoftmax_fourCorner_eq]; exact h i₁ i₂ j₁ j₂
    · rw [← log_rowSoftmax_fourCorner_eq L i₁ i₂ j₁ j₂]; exact h i₁ i₂ j₁ j₂
  have h3 := rankOne_collapse_iff_intrinsicInteraction_zero L
  exact ⟨h1, h1.trans h2, h1.trans (h2.trans h3)⟩

/-- **Birkhoff–Dobrushin–Hodge Softmax Contraction:**
for every inverse temperature `β ≥ 0` and real logit matrix `L : Q → K → ℝ`,
`τ(rowSoftmaxTemp β L) ≤ Real.tanh (β * Ω(L) / 4) < 1`. -/
theorem dobrushin_rowSoftmaxTemp_le_tanh_hodge (β : ℝ) (hβ : 0 ≤ β) (L : Q → K → ℝ) :
    dobrushinCoeff (rowSoftmaxTemp β L) ≤ Real.tanh (β * hodgeOscillation L / 4) ∧
      dobrushinCoeff (rowSoftmaxTemp β L) < 1 := by
  have hbound : dobrushinCoeff (rowSoftmaxTemp β L) ≤ Real.tanh (β * hodgeOscillation L / 4) := by
    rw [dobrushinCoeff_le_iff]
    intro i₁ i₂
    have hp0 : ∀ j : K, 0 < rowSoftmaxTemp β L i₁ j :=
      fun j => rowSoftmax_pos (fun i k => β * L i k) i₁ j
    have hq0 : ∀ j : K, 0 < rowSoftmaxTemp β L i₂ j :=
      fun j => rowSoftmax_pos (fun i k => β * L i k) i₂ j
    have hp1 : ∑ j : K, rowSoftmaxTemp β L i₁ j = 1 :=
      rowSoftmax_sum_one (fun i k => β * L i k) i₁
    have hq1 : ∑ j : K, rowSoftmaxTemp β L i₂ j = 1 :=
      rowSoftmax_sum_one (fun i k => β * L i k) i₂
    refine birkhoff_hopf_tv_le_tanh (rowSoftmaxTemp β L i₁) (rowSoftmaxTemp β L i₂)
      hp0 hq0 hp1 hq1 ?_
    intro j₁ j₂
    rw [Real.log_div (hp0 j₁).ne' (hq0 j₁).ne', Real.log_div (hp0 j₂).ne' (hq0 j₂).ne']
    have hfc := fourCorner_log_rowSoftmaxTemp_eq β L i₁ i₂ j₁ j₂
    have hlog_eq : Real.log (rowSoftmaxTemp β L i₁ j₁) - Real.log (rowSoftmaxTemp β L i₂ j₁) -
        (Real.log (rowSoftmaxTemp β L i₁ j₂) - Real.log (rowSoftmaxTemp β L i₂ j₂)) =
        β * fourCorner L i₁ i₂ j₁ j₂ := by
      unfold fourCorner at hfc ⊢
      linarith
    rw [hlog_eq]
    exact mul_le_mul_of_nonneg_left (fourCorner_le_hodgeOscillation L i₁ i₂ j₁ j₂) hβ
  exact ⟨hbound, lt_of_le_of_lt hbound (tanh_lt_one _)⟩

/-- **Exact Zero-Slack Equality Witness on `2 × 2` Diagonal Logits `L = [[a, 0], [0, a]]`:**
for every `a ≥ 0`, `Ω(L) = 2 a` and `τ(rowSoftmax L) = Real.tanh (a / 2) = Real.tanh (Ω(L) / 4)`. -/
theorem dobrushin_hodge_sharp_2x2 {a : ℝ} (ha : 0 ≤ a) :
    let L : Fin 2 → Fin 2 → ℝ := fun i j => if i = j then a else 0
    hodgeOscillation L = 2 * a ∧
      dobrushinCoeff (rowSoftmax L) = Real.tanh (a / 2) ∧
      dobrushinCoeff (rowSoftmax L) = Real.tanh (1 * hodgeOscillation L / 4) := by
  intro L
  have hΩ : hodgeOscillation L = 2 * a := by
    refine le_antisymm ?_ ?_
    · unfold hodgeOscillation
      rw [Finset.sup'_le_iff]
      intro ⟨⟨i₁, i₂⟩, ⟨j₁, j₂⟩⟩ _
      fin_cases i₁ <;> fin_cases i₂ <;> fin_cases j₁ <;> fin_cases j₂ <;>
        simp [L, fourCorner] <;> linarith
    · have h01 := fourCorner_le_hodgeOscillation L 0 1 0 1
      have hval : fourCorner L 0 1 0 1 = 2 * a := by
        simp [L, fourCorner]; ring
      linarith
  have htv01 : tvDist (rowSoftmax L 0) (rowSoftmax L 1) = Real.tanh (a / 2) := by
    unfold tvDist rowSoftmax
    rw [Fin.sum_univ_two, Fin.sum_univ_two, Fin.sum_univ_two]
    simp only [L, ↓reduceIte, zero_ne_one, one_ne_zero, Real.exp_zero]
    have hden_pos : 0 < Real.exp a + 1 := by positivity
    have hge1 : 1 ≤ Real.exp a := Real.one_le_exp ha
    have h1 : Real.exp a / (Real.exp a + 1) - 1 / (1 + Real.exp a) =
        (Real.exp a - 1) / (Real.exp a + 1) := by
      rw [add_comm (1 : ℝ) (Real.exp a), ← sub_div]
    have h2 : 1 / (Real.exp a + 1) - Real.exp a / (1 + Real.exp a) =
        -((Real.exp a - 1) / (Real.exp a + 1)) := by
      rw [add_comm (1 : ℝ) (Real.exp a), ← sub_div]; ring
    rw [h1, h2, abs_neg, abs_of_nonneg (div_nonneg (sub_nonneg.mpr hge1) hden_pos.le)]
    have htanh : Real.tanh (a / 2) = (Real.exp a - 1) / (Real.exp a + 1) := by
      have hsqrt := sqrt_ratio_eq_tanh_log (Real.exp_pos (2 * a))
      rw [Real.log_exp] at hsqrt
      have hsq : Real.sqrt (Real.exp (2 * a)) = Real.exp a := by
        have hmul : Real.exp (2 * a) = Real.exp a ^ 2 := by
          rw [← Real.exp_nat_mul]; norm_num
        rw [hmul, Real.sqrt_sq (Real.exp_pos a).le]
      rw [hsq] at hsqrt
      have hdiv : 2 * a / 4 = a / 2 := by ring
      rw [hdiv] at hsqrt
      exact hsqrt.symm
    rw [htanh]
    ring
  have hτ : dobrushinCoeff (rowSoftmax L) = Real.tanh (a / 2) := by
    refine le_antisymm ?_ ?_
    · rw [dobrushinCoeff_le_iff]
      intro i₁ i₂
      fin_cases i₁ <;> fin_cases i₂
      · rw [tvDist_self]; rw [← htv01]; exact tvDist_nonneg _ _
      · exact htv01.le
      · rw [tvDist_symm]; exact htv01.le
      · rw [tvDist_self]; rw [← htv01]; exact tvDist_nonneg _ _
    · rw [← htv01]
      exact tvDist_le_dobrushinCoeff (rowSoftmax L) 0 1
  refine ⟨hΩ, hτ, ?_⟩
  rw [hτ, hΩ]
  congr 1
  ring

/-- **Exact 4-Way Rank-1 Collapse Equivalence with Dobrushin Coefficient (`β > 0`):**
`τ(rowSoftmaxTemp β L) = 0 ↔ Ω(L) = 0 ↔ HasIdenticalRows (rowSoftmax L) ↔
 intrinsicInteraction (rowSoftmax L) = 0`. -/
theorem dobrushin_eq_zero_iff {β : ℝ} (hβ : 0 < β) (L : Q → K → ℝ) :
    (dobrushinCoeff (rowSoftmaxTemp β L) = 0 ↔ hodgeOscillation L = 0) ∧
    (dobrushinCoeff (rowSoftmaxTemp β L) = 0 ↔ HasIdenticalRows (rowSoftmax L)) ∧
    (dobrushinCoeff (rowSoftmaxTemp β L) = 0 ↔
      intrinsicInteraction (rowSoftmax L) = 0) := by
  have h1 : dobrushinCoeff (rowSoftmaxTemp β L) = 0 ↔ hodgeOscillation L = 0 := by
    constructor
    · intro hτ0
      have hrows : HasIdenticalRows (rowSoftmaxTemp β L) := by
        intro i₁ i₂ j
        have hle := tvDist_le_dobrushinCoeff (rowSoftmaxTemp β L) i₁ i₂
        rw [hτ0] at hle
        have htv0 : tvDist (rowSoftmaxTemp β L i₁) (rowSoftmaxTemp β L i₂) = 0 :=
          le_antisymm hle (tvDist_nonneg _ _)
        exact congrFun ((tvDist_eq_zero_iff _ _).mp htv0) j
      have hβ_zero : hodgeOscillation (fun i j => β * L i j) = 0 :=
        (hodgeOscillation_eq_zero_iff (fun i j => β * L i j)).2.1.mpr hrows
      rw [(hodgeOscillation_eq_zero_iff L).1]
      intro i₁ i₂ j₁ j₂
      have h0 := (hodgeOscillation_eq_zero_iff (fun i j => β * L i j)).1.mp hβ_zero i₁ i₂ j₁ j₂
      have hfac : fourCorner (fun i j => β * L i j) i₁ i₂ j₁ j₂ =
          β * fourCorner L i₁ i₂ j₁ j₂ := by
        unfold fourCorner; ring
      rw [hfac] at h0
      exact (mul_eq_zero.mp h0).resolve_left hβ.ne'
    · intro hΩ0
      have hle := (dobrushin_rowSoftmaxTemp_le_tanh_hodge β hβ.le L).1
      rw [hΩ0, mul_zero, zero_div] at hle
      have ht0 : Real.tanh 0 = 0 := by simp [Real.tanh_eq_sinh_div_cosh]
      rw [ht0] at hle
      exact le_antisymm hle (dobrushinCoeff_nonneg _)
  have hΩ := hodgeOscillation_eq_zero_iff L
  exact ⟨h1, h1.trans hΩ.2.1, h1.trans hΩ.2.2⟩

end DobrushinHodgeSoftmax

/-! ## 4. Gauge-Invariant Depth-`d` Contraction & Logit-Quantization Stability -/

section DepthContractionAndQuantization

variable {Q E : Type*} [Fintype Q] [Nonempty Q]

/-- Linear mixing action `(A V)_i = ∑_j A_{ij} • V_j`. -/
def matAction [AddCommGroup E] [Module ℝ E] (A : Q → Q → ℝ) (V : Q → E) (i : Q) : E :=
  ∑ j : Q, A i j • V j

/-- Depth-`d` iterated linear mixing rollout `A^d V`. -/
def iterAction [AddCommGroup E] [Module ℝ E] (A : Q → Q → ℝ) : ℕ → (Q → E) → (Q → E)
  | 0, V => V
  | d + 1, V => matAction A (iterAction A d V)

/-- Norm diameter of a vector table `V : Q → E`: `max_{i, j} ‖V_i - V_j‖`. -/
noncomputable def vecDiam [NormedAddCommGroup E] (V : Q → E) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty (fun p : Q × Q => ‖V p.1 - V p.2‖)

theorem norm_sub_le_vecDiam [NormedAddCommGroup E] (V : Q → E) (i j : Q) :
    ‖V i - V j‖ ≤ vecDiam V :=
  Finset.le_sup' (fun p : Q × Q => ‖V p.1 - V p.2‖) (Finset.mem_univ (i, j))

theorem vecDiam_nonneg [NormedAddCommGroup E] (V : Q → E) : 0 ≤ vecDiam V := by
  obtain ⟨i₀⟩ := ‹Nonempty Q›
  exact le_trans (norm_nonneg _) (norm_sub_le_vecDiam V i₀ i₀)

/-- **Elementary Banach-Space TV-Coupling Contraction:**
for any two vectors `p, q : Q → ℝ` with equal sum `∑ p = ∑ q` and any `V : Q → E` in any real
normed space, `‖∑_j p_j • V_j - ∑_j q_j • V_j‖ ≤ d_TV(p, q) * vecDiam V`. -/
theorem tvDist_vec_diff_le [NormedAddCommGroup E] [NormedSpace ℝ E]
    (p q : Q → ℝ) (heq : ∑ j : Q, p j = ∑ j : Q, q j) (V : Q → E) :
    ‖∑ j : Q, p j • V j - ∑ j : Q, q j • V j‖ ≤ tvDist p q * vecDiam V := by
  set T := tvDist p q
  have hT0 : 0 ≤ T := tvDist_nonneg p q
  rcases eq_or_lt_of_le hT0 with hTzero | hTpos
  · have hpq : p = q := (tvDist_eq_zero_iff p q).mp hTzero.symm
    rw [hpq, sub_self, norm_zero, ← hTzero, zero_mul]
  · let dp : Q → ℝ := fun j => max (p j - q j) 0
    let dm : Q → ℝ := fun j => max (q j - p j) 0
    have hdp_nn : ∀ j, 0 ≤ dp j := fun j => le_max_right _ _
    have hdm_nn : ∀ j, 0 ≤ dm j := fun j => le_max_right _ _
    have hdp_sum : ∑ j : Q, dp j = T := (tvDist_eq_sum_posPart p q heq).1.symm
    have hdm_sum : ∑ j : Q, dm j = T := (tvDist_eq_sum_posPart p q heq).2.symm
    have hsplit_pt : ∀ j, p j - q j = dp j - dm j := by
      intro j
      dsimp [dp, dm]
      rcases le_total (q j) (p j) with h | h
      · rw [max_eq_left (sub_nonneg.mpr h), max_eq_right (sub_nonpos.mpr h), sub_zero]
      · rw [max_eq_right (sub_nonpos.mpr h), max_eq_left (sub_nonneg.mpr h)]; ring
    have hvec_id : ∑ j : Q, p j • V j - ∑ j : Q, q j • V j =
        T⁻¹ • ∑ j : Q, ∑ k : Q, (dp j * dm k) • (V j - V k) := by
      have h1 : ∑ j : Q, p j • V j - ∑ j : Q, q j • V j =
          ∑ j : Q, dp j • V j - ∑ k : Q, dm k • V k := by
        rw [← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib]
        exact Finset.sum_congr rfl fun j _ => by rw [← sub_smul, hsplit_pt j, sub_smul]
      have h2 : ∑ j : Q, ∑ k : Q, (dp j * dm k) • (V j - V k) =
          T • (∑ j : Q, dp j • V j - ∑ k : Q, dm k • V k) := by
        simp_rw [smul_sub, Finset.sum_sub_distrib]
        have hleft : ∑ j : Q, ∑ k : Q, (dp j * dm k) • V j = T • ∑ j : Q, dp j • V j := by
          have hinner : ∀ j : Q, ∑ k : Q, (dp j * dm k) • V j = (dp j * T) • V j := by
            intro j
            rw [← Finset.sum_smul, ← Finset.mul_sum, hdm_sum]
          simp_rw [hinner, mul_comm _ T, mul_smul, ← Finset.smul_sum]
        have hright : ∑ j : Q, ∑ k : Q, (dp j * dm k) • V k = T • ∑ k : Q, dm k • V k := by
          rw [Finset.sum_comm]
          have hinner : ∀ k : Q, ∑ j : Q, (dp j * dm k) • V k = (T * dm k) • V k := by
            intro k
            rw [← Finset.sum_smul, ← Finset.sum_mul, hdp_sum]
          simp_rw [hinner, mul_smul, ← Finset.smul_sum]
        rw [hleft, hright]
      rw [h1, h2, inv_smul_smul₀ hTpos.ne']
    rw [hvec_id, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hTpos)]
    have hnorm_le : ‖∑ j : Q, ∑ k : Q, (dp j * dm k) • (V j - V k)‖ ≤
        ∑ j : Q, ∑ k : Q, (dp j * dm k) * vecDiam V := by
      calc ‖∑ j : Q, ∑ k : Q, (dp j * dm k) • (V j - V k)‖
          ≤ ∑ j : Q, ‖∑ k : Q, (dp j * dm k) • (V j - V k)‖ := norm_sum_le _ _
        _ ≤ ∑ j : Q, ∑ k : Q, ‖(dp j * dm k) • (V j - V k)‖ :=
            Finset.sum_le_sum fun j _ => norm_sum_le _ _
        _ = ∑ j : Q, ∑ k : Q, (dp j * dm k) * ‖V j - V k‖ := by
            refine Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun k _ => ?_
            rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (mul_nonneg (hdp_nn j) (hdm_nn k))]
        _ ≤ ∑ j : Q, ∑ k : Q, (dp j * dm k) * vecDiam V :=
            Finset.sum_le_sum fun j _ => Finset.sum_le_sum fun k _ =>
              mul_le_mul_of_nonneg_left (norm_sub_le_vecDiam V j k)
                (mul_nonneg (hdp_nn j) (hdm_nn k))
    have hsum_prod : ∑ j : Q, ∑ k : Q, (dp j * dm k) * vecDiam V = T * T * vecDiam V := by
      simp_rw [← Finset.sum_mul, ← Finset.mul_sum, hdm_sum, ← Finset.sum_mul, hdp_sum]
    rw [hsum_prod] at hnorm_le
    calc T⁻¹ * ‖∑ j : Q, ∑ k : Q, (dp j * dm k) • (V j - V k)‖
        ≤ T⁻¹ * (T * T * vecDiam V) := mul_le_mul_of_nonneg_left hnorm_le (inv_pos.mpr hTpos).le
      _ = T * vecDiam V := by field_simp [hTpos.ne']

/-- **One-Step Dobrushin Diameter Contraction:**
for any row-sum-1 matrix `A : Q → Q → ℝ`, `vecDiam (matAction A V) ≤ τ(A) * vecDiam V`. -/
theorem dobrushin_diam_contraction [NormedAddCommGroup E] [NormedSpace ℝ E]
    (A : Q → Q → ℝ) (hsum : ∀ i : Q, ∑ j : Q, A i j = 1) (V : Q → E) :
    vecDiam (matAction A V) ≤ dobrushinCoeff A * vecDiam V := by
  unfold vecDiam
  rw [Finset.sup'_le_iff]
  intro ⟨i₁, i₂⟩ _
  calc ‖matAction A V i₁ - matAction A V i₂‖
      ≤ tvDist (A i₁) (A i₂) * vecDiam V :=
        tvDist_vec_diff_le (A i₁) (A i₂) ((hsum i₁).trans (hsum i₂).symm) V
    _ ≤ dobrushinCoeff A * vecDiam V :=
        mul_le_mul_of_nonneg_right (tvDist_le_dobrushinCoeff A i₁ i₂) (vecDiam_nonneg V)

/-- **Depth-`d` Iterated Dobrushin Contraction:** `vecDiam (A^d V) ≤ τ(A)^d * vecDiam V`. -/
theorem dobrushin_depth_contraction [NormedAddCommGroup E] [NormedSpace ℝ E]
    (A : Q → Q → ℝ) (hsum : ∀ i : Q, ∑ j : Q, A i j = 1) (d : ℕ) (V : Q → E) :
    vecDiam (iterAction A d V) ≤ (dobrushinCoeff A) ^ d * vecDiam V := by
  induction d with
  | zero => simp [iterAction]
  | succ n ih =>
    simp only [iterAction, pow_succ']
    calc vecDiam (matAction A (iterAction A n V))
        ≤ dobrushinCoeff A * vecDiam (iterAction A n V) := dobrushin_diam_contraction A hsum _
      _ ≤ dobrushinCoeff A * ((dobrushinCoeff A) ^ n * vecDiam V) :=
          mul_le_mul_of_nonneg_left ih (dobrushinCoeff_nonneg A)
      _ = dobrushinCoeff A * (dobrushinCoeff A) ^ n * vecDiam V := by ring

/-- **Gauge-Invariant Depth-`d` Hodge Rank-Collapse Contraction:**
pure-attention rollout of depth `d` with logit matrix `L` and inverse temperature `β ≥ 0`
contracts representation diameter exponentially at rate `Real.tanh (β * Ω(L) / 4) < 1`. -/
theorem hodge_depth_rank_collapse_contraction [NormedAddCommGroup E] [NormedSpace ℝ E]
    (β : ℝ) (hβ : 0 ≤ β) (L : Q → Q → ℝ) (d : ℕ) (V : Q → E) :
    vecDiam (iterAction (rowSoftmaxTemp β L) d V) ≤
      (Real.tanh (β * hodgeOscillation L / 4)) ^ d * vecDiam V := by
  have h1 := dobrushin_depth_contraction (rowSoftmaxTemp β L)
    (fun i => rowSoftmax_sum_one (fun p q => β * L p q) i) d V
  have hτ := (dobrushin_rowSoftmaxTemp_le_tanh_hodge β hβ L).1
  have hpow : (dobrushinCoeff (rowSoftmaxTemp β L)) ^ d ≤
      (Real.tanh (β * hodgeOscillation L / 4)) ^ d :=
    pow_le_pow_left₀ (dobrushinCoeff_nonneg _) hτ d
  exact le_trans h1 (mul_le_mul_of_nonneg_right hpow (vecDiam_nonneg V))

section LogitQuantization

variable {K : Type*} [Fintype K] [Nonempty K]

omit [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K] in
/-- Coordinatewise logit quantization `|qL i j - L i j| ≤ Δ / 2` perturbs every 2×2 four-corner
Hodge residue by at most `2 * Δ`. -/
theorem fourCorner_quant_le (L qL : Q → K → ℝ) {Δ : ℝ}
    (hq : ∀ i j, |qL i j - L i j| ≤ Δ / 2) (i₁ i₂ : Q) (j₁ j₂ : K) :
    |fourCorner qL i₁ i₂ j₁ j₂ - fourCorner L i₁ i₂ j₁ j₂| ≤ 2 * Δ := by
  unfold fourCorner
  have hrew : (qL i₁ j₁ - qL i₁ j₂ - qL i₂ j₁ + qL i₂ j₂) -
      (L i₁ j₁ - L i₁ j₂ - L i₂ j₁ + L i₂ j₂) =
      (qL i₁ j₁ - L i₁ j₁) + (-(qL i₁ j₂ - L i₁ j₂)) +
        (-(qL i₂ j₁ - L i₂ j₁)) + (qL i₂ j₂ - L i₂ j₂) := by ring
  rw [hrew]
  have htri :
      |(qL i₁ j₁ - L i₁ j₁) + -(qL i₁ j₂ - L i₁ j₂) + -(qL i₂ j₁ - L i₂ j₁) +
          (qL i₂ j₂ - L i₂ j₂)| ≤
        |qL i₁ j₁ - L i₁ j₁| + |qL i₁ j₂ - L i₁ j₂| + |qL i₂ j₁ - L i₂ j₁| +
          |qL i₂ j₂ - L i₂ j₂| := by
    have t1 := abs_add_le
      ((qL i₁ j₁ - L i₁ j₁) + -(qL i₁ j₂ - L i₁ j₂) + -(qL i₂ j₁ - L i₂ j₁))
      (qL i₂ j₂ - L i₂ j₂)
    have t2 := abs_add_le
      ((qL i₁ j₁ - L i₁ j₁) + -(qL i₁ j₂ - L i₁ j₂))
      (-(qL i₂ j₁ - L i₂ j₁))
    have t3 := abs_add_le (qL i₁ j₁ - L i₁ j₁) (-(qL i₁ j₂ - L i₁ j₂))
    rw [abs_neg] at t2 t3
    linarith
  linarith [hq i₁ j₁, hq i₁ j₂, hq i₂ j₁, hq i₂ j₂]

/-- **Quantized Hodge-Oscillation Bound:** `Ω(q(L)) ≤ Ω(L) + 2 Δ`. -/
theorem hodgeOscillation_quant_le (L qL : Q → K → ℝ) {Δ : ℝ}
    (hq : ∀ i j, |qL i j - L i j| ≤ Δ / 2) :
    hodgeOscillation qL ≤ hodgeOscillation L + 2 * Δ := by
  change Finset.univ.sup' Finset.univ_nonempty
      (fun t : (Q × Q) × (K × K) => fourCorner qL t.1.1 t.1.2 t.2.1 t.2.2) ≤
    hodgeOscillation L + 2 * Δ
  rw [Finset.sup'_le_iff]
  intro ⟨⟨i₁, i₂⟩, ⟨j₁, j₂⟩⟩ _
  have hdiff := fourCorner_quant_le L qL hq i₁ i₂ j₁ j₂
  have hle := fourCorner_le_hodgeOscillation L i₁ i₂ j₁ j₂
  linarith [le_of_abs_le hdiff]

/-- **Quantized Birkhoff–Dobrushin–Hodge Softmax Contraction:**
under coordinatewise logit quantization `|qL i j - L i j| ≤ Δ / 2` and `β ≥ 0`,
`τ(rowSoftmaxTemp β qL) ≤ Real.tanh (β * (Ω(L) + 2 Δ) / 4)`. -/
theorem dobrushin_quant_softmax_le (β : ℝ) (hβ : 0 ≤ β) (L qL : Q → K → ℝ) {Δ : ℝ}
    (hq : ∀ i j, |qL i j - L i j| ≤ Δ / 2) :
    dobrushinCoeff (rowSoftmaxTemp β qL) ≤
      Real.tanh (β * (hodgeOscillation L + 2 * Δ) / 4) := by
  have h1 := (dobrushin_rowSoftmaxTemp_le_tanh_hodge β hβ qL).1
  have h2 := hodgeOscillation_quant_le L qL hq
  have harg : β * hodgeOscillation qL / 4 ≤ β * (hodgeOscillation L + 2 * Δ) / 4 :=
    div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left h2 hβ) (by norm_num)
  exact le_trans h1 (tanh_mono harg)

/-- **Quantized Depth-`d` Rank-Collapse Contraction:**
coordinatewise logit quantization shifts the depth-`d` contraction base by at most `+2 Δ`
inside the 4-cycle Hodge oscillation. -/
theorem hodge_quant_depth_contraction [NormedAddCommGroup E] [NormedSpace ℝ E]
    (β : ℝ) (hβ : 0 ≤ β) (L qL : Q → Q → ℝ) {Δ : ℝ}
    (hq : ∀ i j, |qL i j - L i j| ≤ Δ / 2) (d : ℕ) (V : Q → E) :
    vecDiam (iterAction (rowSoftmaxTemp β qL) d V) ≤
      (Real.tanh (β * (hodgeOscillation L + 2 * Δ) / 4)) ^ d * vecDiam V := by
  have h1 := dobrushin_depth_contraction (rowSoftmaxTemp β qL)
    (fun i => rowSoftmax_sum_one (fun p q => β * qL p q) i) d V
  have hτ := dobrushin_quant_softmax_le β hβ L qL hq
  have hpow : (dobrushinCoeff (rowSoftmaxTemp β qL)) ^ d ≤
      (Real.tanh (β * (hodgeOscillation L + 2 * Δ) / 4)) ^ d :=
    pow_le_pow_left₀ (dobrushinCoeff_nonneg _) hτ d
  exact le_trans h1 (mul_le_mul_of_nonneg_right hpow (vecDiam_nonneg V))

end LogitQuantization

end DepthContractionAndQuantization

/-! ## 5. Zero-Synergy Additivity, Flat 2-Face Discrete Hodge Curl & Mixed-Response Bridge -/

section FlatTwoFaceBridge

variable {ι : Type*} [DecidableEq ι]

/-- The four subsets forming a hypercube 2-face `(S, S ∪ {b}, S ∪ {a}, S ∪ {a, b})`. -/
def faceSet (S : Finset ι) (a b : ι) : Fin 2 → Fin 2 → Finset ι
  | ⟨0, _⟩, ⟨0, _⟩ => S
  | ⟨0, _⟩, ⟨1, _⟩ => insert b S
  | ⟨1, _⟩, ⟨0, _⟩ => insert a S
  | ⟨1, _⟩, ⟨1, _⟩ => insert a (insert b S)

/-- Harsanyi dividend (Möbius synergy) of a set function `f : Finset ι → ℝ` on subset `T`. -/
def mobiusSynergy (f : Finset ι → ℝ) (T : Finset ι) : ℝ :=
  ∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * f U

/-- Alternating 2-face four-corner Harsanyi curl on `(S, S ∪ {b}, S ∪ {a}, S ∪ {a, b})`. -/
def twoFaceCurl (f : Finset ι → ℝ) (S : Finset ι) (a b : ι) : ℝ :=
  f (insert a (insert b S)) - f (insert a S) - f (insert b S) + f S

/-- Four-corner `Fin 2 → Fin 2 → ℝ` restriction of `f` to `faceSet S a b`. -/
def faceField (f : Finset ι → ℝ) (S : Finset ι) (a b : ι) (i j : Fin 2) : ℝ :=
  f (faceSet S a b i j)

/-- A set function `f : Finset ι → ℝ` is purely additive if `f S = c + ∑_{i ∈ S} a_i`. -/
def IsAdditiveSetFn (f : Finset ι → ℝ) : Prop :=
  ∃ (c : ℝ) (a : ι → ℝ), ∀ S : Finset ι, f S = c + ∑ i ∈ S, a i

private lemma sum_powerset_insert {x : ι} {s : Finset ι} (hx : x ∉ s) (g : Finset ι → ℝ) :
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

theorem sum_powerset_neg_one_pow (A : Finset ι) :
    ∑ V ∈ A.powerset, (-1 : ℝ) ^ V.card = if A = ∅ then 1 else 0 := by
  induction A using Finset.induction_on with
  | empty => simp
  | insert x s hx _ =>
    rw [sum_powerset_insert hx, if_neg (Finset.insert_ne_empty x s)]
    have hneg : ∑ U ∈ s.powerset, (-1 : ℝ) ^ (insert x U).card =
        - ∑ U ∈ s.powerset, (-1 : ℝ) ^ U.card := by
      rw [← Finset.sum_neg_distrib]
      refine Finset.sum_congr rfl fun U hU => ?_
      rw [Finset.card_insert_of_notMem (fun h => hx (Finset.mem_powerset.mp hU h)), pow_succ]; ring
    rw [hneg]; ring

omit [DecidableEq ι] in
theorem mobiusSynergy_empty (f : Finset ι → ℝ) :
    mobiusSynergy f ∅ = f ∅ := by
  simp [mobiusSynergy]

theorem mobiusSynergy_singleton (f : Finset ι → ℝ) (a : ι) :
    mobiusSynergy f {a} = f {a} - f ∅ := by
  unfold mobiusSynergy
  have hpow : ({a} : Finset ι).powerset = {∅, {a}} := by
    ext U; simp [Finset.mem_powerset, Finset.subset_singleton_iff]
  rw [hpow, Finset.sum_pair (Finset.singleton_ne_empty a).symm]; simp; ring

theorem mobiusSynergy_insert_recurrence (f : Finset ι → ℝ) {a : ι} {T : Finset ι} (ha : a ∉ T) :
    mobiusSynergy f (insert a T) = mobiusSynergy (fun U => f (insert a U) - f U) T := by
  unfold mobiusSynergy
  rw [sum_powerset_insert ha, add_comm, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun U hU => ?_
  have hUT : U ⊆ T := Finset.mem_powerset.mp hU
  have hle : U.card ≤ T.card := Finset.card_le_card hUT
  have hcT : (insert a T).card = T.card + 1 := Finset.card_insert_of_notMem ha
  have hcU : (insert a U).card = U.card + 1 := Finset.card_insert_of_notMem (fun h => ha (hUT h))
  rw [show (insert a T).card - (insert a U).card = T.card - U.card by omega,
    show (insert a T).card - U.card = (T.card - U.card) + 1 by omega, pow_succ]; ring

theorem mobiusSynergy_twoFaceCurl_expansion (f : Finset ι → ℝ) {a b : ι} {T : Finset ι}
    (ha : a ∉ T) (hb : b ∉ T) (hab : a ≠ b) :
    mobiusSynergy f (insert a (insert b T)) = mobiusSynergy (fun U => twoFaceCurl f U a b) T := by
  rw [mobiusSynergy_insert_recurrence f (by simp [Finset.mem_insert, hab, ha]),
    mobiusSynergy_insert_recurrence _ hb]
  unfold mobiusSynergy twoFaceCurl; exact Finset.sum_congr rfl fun _ _ => by ring

theorem mobius_harsanyi_inversion (f : Finset ι → ℝ) (S : Finset ι) :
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
            Finset.subset_union_right⟩,
          Finset.union_sdiff_cancel_right
            (Finset.disjoint_of_subset_left (Finset.mem_powerset.mp hV) Finset.sdiff_disjoint)⟩)
        (fun T hT => by
          have := Finset.card_sdiff_add_card_eq_card (Finset.mem_filter.mp hT).2
          rw [show T.card - U.card = (T \ U).card by omega])
    rw [hbij, sum_powerset_neg_one_pow]
    have hiff : S \ U = ∅ ↔ U = S := by
      rw [Finset.sdiff_eq_empty_iff_subset]
      exact ⟨fun h => Finset.Subset.antisymm hUS h, fun h => h ▸ Subset.rfl⟩
    by_cases hEq : U = S <;> simp [hiff, hEq]
  rw [Finset.sum_congr rfl hcoef, Finset.sum_ite_eq']; simp

/-- The alternating 4-cycle residue of `faceField f S a b` on `squareGraph` equals `twoFaceCurl f S a b`. -/
theorem twoFaceCurl_eq_squareCycle_residue (f : Finset ι → ℝ) (S : Finset ι) (a b : ι) :
    walkSum (squareCochain (faceField f S a b)) squareCycle = twoFaceCurl f S a b := by
  rw [squareCycle_residue_eq_four_corner]
  simp only [faceField, faceSet, twoFaceCurl]; ring

/-- A hypercube 2-face 1-cochain is exact on `squareGraph` iff its Harsanyi curl vanishes. -/
theorem twoFace_exact_iff_curl_zero (f : Finset ι → ℝ) (S : Finset ι) (a b : ι) :
    IsExact squareGraph (squareCochain (faceField f S a b)) ↔ twoFaceCurl f S a b = 0 := by
  rw [(square_additive_iff_exact_iff_zero_residue _).2, ← squareCycle_residue_eq_four_corner,
    twoFaceCurl_eq_squareCycle_residue]

omit [DecidableEq ι] in
theorem additive_eq_empty_add_sum_singletons {f : Finset ι → ℝ} (hadd : IsAdditiveSetFn f)
    (S : Finset ι) :
    f S = f ∅ + ∑ i ∈ S, (f {i} - f ∅) := by
  rcases hadd with ⟨c, a, hf⟩
  have h0 : f ∅ = c := by simpa using hf ∅
  have h1 : ∀ i : ι, f {i} - f ∅ = a i := fun i => by rw [hf {i}, h0]; simp
  simp_rw [h1, h0]; exact hf S

/-- **Complete 4-Way Equivalence (`synergy_zero_iff_all_2faces_flat`):**
for every set function `f : Finset ι → ℝ`, additivity, vanishing of all order `≥ 2` Harsanyi
synergies, vanishing of all disjoint 2-face curls, and discrete Hodge exactness of every
disjoint 2-face 1-cochain are mutually equivalent. -/
theorem synergy_zero_iff_all_2faces_flat (f : Finset ι → ℝ) :
    (IsAdditiveSetFn f ↔ ∀ T : Finset ι, 2 ≤ T.card → mobiusSynergy f T = 0) ∧
    (IsAdditiveSetFn f ↔
      ∀ (S : Finset ι) (a b : ι), a ∉ S → b ∉ S → a ≠ b → twoFaceCurl f S a b = 0) ∧
    (IsAdditiveSetFn f ↔
      ∀ (S : Finset ι) (a b : ι), a ∉ S → b ∉ S → a ≠ b →
        IsExact squareGraph (squareCochain (faceField f S a b))) := by
  have h13 : IsAdditiveSetFn f →
      ∀ (S : Finset ι) (a b : ι), a ∉ S → b ∉ S → a ≠ b → twoFaceCurl f S a b = 0 := by
    rintro ⟨c, a_wt, hf⟩ S x y hx hy hxy
    unfold twoFaceCurl
    rw [hf (insert x (insert y S)), hf (insert x S), hf (insert y S), hf S,
      Finset.sum_insert (by simp [Finset.mem_insert, hxy, hx]),
      Finset.sum_insert hy, Finset.sum_insert hx]; ring
  have h32 : (∀ (S : Finset ι) (a b : ι), a ∉ S → b ∉ S → a ≠ b → twoFaceCurl f S a b = 0) →
      ∀ T : Finset ι, 2 ≤ T.card → mobiusSynergy f T = 0 := fun hflat T hcard => by
    obtain ⟨a, haT⟩ := Finset.card_pos.mp (by omega : 0 < T.card)
    obtain ⟨b, hbTa⟩ := Finset.card_pos.mp
      (by rw [Finset.card_erase_of_mem haT]; omega : 0 < (T.erase a).card)
    have hba : b ≠ a := (Finset.mem_erase.mp hbTa).1
    let T' : Finset ι := (T.erase a).erase b
    have haT' : a ∉ T' := fun h => (Finset.mem_erase.mp (Finset.mem_erase.mp h).2).1 rfl
    have hbT' : b ∉ T' := fun h => (Finset.mem_erase.mp h).1 rfl
    have hTeq : T = insert a (insert b T') := by
      dsimp [T']; rw [Finset.insert_erase hbTa, Finset.insert_erase haT]
    rw [hTeq, mobiusSynergy_twoFaceCurl_expansion f haT' hbT' hba.symm]
    refine Finset.sum_eq_zero fun U hU => ?_
    have hUT' := Finset.mem_powerset.mp hU
    dsimp only; rw [hflat U a b (fun h => haT' (hUT' h)) (fun h => hbT' (hUT' h)) hba.symm, mul_zero]
  have h21 : (∀ T : Finset ι, 2 ≤ T.card → mobiusSynergy f T = 0) → IsAdditiveSetFn f := fun hzero => by
    refine ⟨f ∅, fun i => f {i} - f ∅, fun S => ?_⟩
    rw [← mobius_harsanyi_inversion f S,
      ← Finset.add_sum_erase S.powerset (mobiusSynergy f) (Finset.empty_mem_powerset S),
      mobiusSynergy_empty]
    congr 1
    have hsing : ∑ T ∈ S.powerset.erase ∅, mobiusSynergy f T =
        ∑ T ∈ S.image (fun i => ({i} : Finset ι)), mobiusSynergy f T := by
      refine (Finset.sum_subset (fun T hT => by
        rcases Finset.mem_image.mp hT with ⟨i, hiS, rfl⟩
        exact Finset.mem_erase.mpr ⟨Finset.singleton_ne_empty i,
          Finset.mem_powerset.mpr (Finset.singleton_subset_iff.mpr hiS)⟩)
        fun T hT hnot => ?_).symm
      have hpos : 1 ≤ T.card := Finset.card_pos.mpr
        (Finset.nonempty_iff_ne_empty.mpr (Finset.mem_erase.mp hT).1)
      by_cases h1 : T.card = 1
      · obtain ⟨i, rfl⟩ := Finset.card_eq_one.mp h1
        exact False.elim (hnot (Finset.mem_image.mpr
          ⟨i, Finset.mem_powerset.mp (Finset.mem_erase.mp hT).2 (Finset.mem_singleton_self i), rfl⟩))
      · exact hzero T (by omega)
    rw [hsing, Finset.sum_image (fun _ _ _ _ h => Finset.singleton_injective h)]
    exact Finset.sum_congr rfl fun i _ => mobiusSynergy_singleton f i
  have h34 : (∀ (S : Finset ι) (a b : ι), a ∉ S → b ∉ S → a ≠ b → twoFaceCurl f S a b = 0) ↔
      (∀ (S : Finset ι) (a b : ι), a ∉ S → b ∉ S → a ≠ b →
        IsExact squareGraph (squareCochain (faceField f S a b))) :=
    ⟨fun h S a b ha hb hab => (twoFace_exact_iff_curl_zero f S a b).mpr (h S a b ha hb hab),
     fun h S a b ha hb hab => (twoFace_exact_iff_curl_zero f S a b).mp (h S a b ha hb hab)⟩
  have hiff13 : IsAdditiveSetFn f ↔
      ∀ (S : Finset ι) (a b : ι), a ∉ S → b ∉ S → a ≠ b → twoFaceCurl f S a b = 0 :=
    ⟨h13, fun h => h21 (h32 h)⟩
  exact ⟨⟨fun h => h32 (h13 h), h21⟩, hiff13, hiff13.trans h34⟩

/-- Per-source restoration term: clean-vs-corrupted delivery at base gauge `σ₀`. -/
noncomputable def restoration {V : Type*} [AddCommGroup V] (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_clean w_cor : ι → V) (s : ι) : ℝ :=
  proj (w_clean s - w_cor s) / σ₀

/-- Per-source mixed-state response: live-vs-clean delivery at base gauge `σ₀`. -/
noncomputable def mixedResponse {V : Type*} [AddCommGroup V] (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_live w_clean : ι → V) (s : ι) : ℝ :=
  proj (w_live s - w_clean s) / σ₀

/-- Per-source total content term: live-vs-corrupted delivery at base gauge `σ₀`. -/
noncomputable def content {V : Type*} [AddCommGroup V] (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_live w_cor : ι → V) (s : ι) : ℝ :=
  proj (w_live s - w_cor s) / σ₀

omit [DecidableEq ι] in
theorem content_eq_restoration_add_mixed {V : Type*} [AddCommGroup V] (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_clean w_cor w_live : ι → V) (s : ι) :
    content proj σ₀ w_live w_cor s =
      restoration proj σ₀ w_clean w_cor s + mixedResponse proj σ₀ w_live w_clean s := by
  unfold content restoration mixedResponse
  rw [← add_div, ← map_add]
  congr 2
  abel

/-- Total fixed-gauge content summed over a hypercube 2-face corner. -/
noncomputable def faceContent {V : Type*} [AddCommGroup V] (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_cor : ι → V) (w_live : Fin 2 → Fin 2 → ι → V)
    (S : Finset ι) (a b : ι) (i j : Fin 2) : ℝ :=
  ∑ s ∈ faceSet S a b i j, content proj σ₀ (w_live i j) w_cor s

/-- Total restoration summed over a hypercube 2-face corner. -/
noncomputable def faceRestoration {V : Type*} [AddCommGroup V] (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_clean w_cor : ι → V) (S : Finset ι) (a b : ι) (i j : Fin 2) : ℝ :=
  ∑ s ∈ faceSet S a b i j, restoration proj σ₀ w_clean w_cor s

/-- Total mixed-state response summed over a hypercube 2-face corner. -/
noncomputable def faceMixed {V : Type*} [AddCommGroup V] (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_clean : ι → V) (w_live : Fin 2 → Fin 2 → ι → V)
    (S : Finset ι) (a b : ι) (i j : Fin 2) : ℝ :=
  ∑ s ∈ faceSet S a b i j, mixedResponse proj σ₀ (w_live i j) w_clean s

theorem faceContent_eq_add {V : Type*} [AddCommGroup V] (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_clean w_cor : ι → V) (w_live : Fin 2 → Fin 2 → ι → V)
    (S : Finset ι) (a b : ι) (i j : Fin 2) :
    faceContent proj σ₀ w_cor w_live S a b i j =
      faceRestoration proj σ₀ w_clean w_cor S a b i j +
        faceMixed proj σ₀ w_clean w_live S a b i j := by
  unfold faceContent faceRestoration faceMixed
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun s _ =>
    content_eq_restoration_add_mixed proj σ₀ w_clean w_cor (w_live i j) s

theorem mib_2face_restoration_additive {V : Type*} [AddCommGroup V] (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_clean w_cor : ι → V) (S : Finset ι) (a b : ι)
    (ha : a ∉ S) (hb : b ∉ S) (hab : a ≠ b) :
    ∃ l r : Fin 2 → ℝ, ∀ i j : Fin 2,
      faceRestoration proj σ₀ w_clean w_cor S a b i j = l i + r j := by
  let base := ∑ s ∈ S, restoration proj σ₀ w_clean w_cor s
  let ra := restoration proj σ₀ w_clean w_cor a
  let rb := restoration proj σ₀ w_clean w_cor b
  refine ⟨fun i => if i = 0 then base else base + ra,
    fun j => if j = 0 then 0 else rb, ?_⟩
  have ha_ins : a ∉ insert b S := by simp [Finset.mem_insert, hab, ha]
  intro i j
  fin_cases i <;> fin_cases j
  · simp [faceRestoration, faceSet, base]
  · simp [faceRestoration, faceSet, Finset.sum_insert hb, base, rb]; ring
  · simp [faceRestoration, faceSet, Finset.sum_insert ha, base, ra]; ring
  · simp [faceRestoration, faceSet, Finset.sum_insert ha_ins, Finset.sum_insert hb, base, ra, rb]
    ring

theorem mib_2face_content_residue_eq_mixed {V : Type*} [AddCommGroup V] (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_clean w_cor : ι → V) (w_live : Fin 2 → Fin 2 → ι → V)
    (S : Finset ι) (a b : ι) (ha : a ∉ S) (hb : b ∉ S) (hab : a ≠ b) :
    walkSum (squareCochain (faceContent proj σ₀ w_cor w_live S a b)) squareCycle =
      walkSum (squareCochain (faceMixed proj σ₀ w_clean w_live S a b)) squareCycle := by
  rcases mib_2face_restoration_additive proj σ₀ w_clean w_cor S a b ha hb hab with ⟨l, r, hlr⟩
  have hrest_zero :
      faceRestoration proj σ₀ w_clean w_cor S a b 1 1 -
        faceRestoration proj σ₀ w_clean w_cor S a b 0 1 -
        faceRestoration proj σ₀ w_clean w_cor S a b 1 0 +
        faceRestoration proj σ₀ w_clean w_cor S a b 0 0 = 0 := by
    rw [hlr 1 1, hlr 0 1, hlr 1 0, hlr 0 0]; ring
  rw [squareCycle_residue_eq_four_corner, squareCycle_residue_eq_four_corner]
  rw [faceContent_eq_add proj σ₀ w_clean w_cor w_live S a b 1 1,
    faceContent_eq_add proj σ₀ w_clean w_cor w_live S a b 0 1,
    faceContent_eq_add proj σ₀ w_clean w_cor w_live S a b 1 0,
    faceContent_eq_add proj σ₀ w_clean w_cor w_live S a b 0 0]
  linarith

theorem mib_2face_content_exact_iff_mixed_zero {V : Type*} [AddCommGroup V]
    (proj : V →+ ℝ) (σ₀ : ℝ) (w_clean w_cor : ι → V) (w_live : Fin 2 → Fin 2 → ι → V)
    (S : Finset ι) (a b : ι) (ha : a ∉ S) (hb : b ∉ S) (hab : a ≠ b) :
    IsExact squareGraph (squareCochain (faceContent proj σ₀ w_cor w_live S a b)) ↔
      walkSum (squareCochain (faceMixed proj σ₀ w_clean w_live S a b)) squareCycle = 0 := by
  rw [(square_additive_iff_exact_iff_zero_residue _).2,
    ← squareCycle_residue_eq_four_corner,
    mib_2face_content_residue_eq_mixed proj σ₀ w_clean w_cor w_live S a b ha hb hab]

/-- For any circuit-patching content readout `f(U) = ∑_{s ∈ U} content(w_live U, w_cor, s)`, the
2-face Harsanyi curl of `content` equals the 4-cycle residue of `mixedResponse`, and the 2-face
is exact on `squareGraph` iff the `mixedResponse` 4-cycle vanishes. -/
theorem mib_twoFaceCurl_eq_mixed_curl {V : Type*} [AddCommGroup V]
    (proj : V →+ ℝ) (σ₀ : ℝ) (w_clean w_cor : ι → V) (w_live : Finset ι → ι → V)
    (S : Finset ι) (a b : ι) (ha : a ∉ S) (hb : b ∉ S) (hab : a ≠ b) :
    let fContent : Finset ι → ℝ := fun U => ∑ s ∈ U, content proj σ₀ (w_live U) w_cor s
    let w_face : Fin 2 → Fin 2 → ι → V := fun i j => w_live (faceSet S a b i j)
    twoFaceCurl fContent S a b =
        walkSum (squareCochain (faceMixed proj σ₀ w_clean w_face S a b)) squareCycle ∧
      (twoFaceCurl fContent S a b = 0 ↔
        IsExact squareGraph (squareCochain (faceContent proj σ₀ w_cor w_face S a b))) := by
  dsimp only
  have hres : twoFaceCurl (fun U => ∑ s ∈ U, content proj σ₀ (w_live U) w_cor s) S a b =
      walkSum (squareCochain (faceMixed proj σ₀ w_clean
        (fun i j => w_live (faceSet S a b i j)) S a b)) squareCycle := by
    rw [← twoFaceCurl_eq_squareCycle_residue]
    exact mib_2face_content_residue_eq_mixed proj σ₀ w_clean w_cor
      (fun i j => w_live (faceSet S a b i j)) S a b ha hb hab
  exact ⟨hres, by rw [hres, mib_2face_content_exact_iff_mixed_zero proj σ₀ w_clean w_cor
    (fun i j => w_live (faceSet S a b i j)) S a b ha hb hab]⟩

end FlatTwoFaceBridge

/-! ## 6. Monotone Policy Lattice & Complete Finite-Step Box Dichotomy -/

section MonotoneBoxDichotomy

/-- A directed monotone upper-bound constraint `r dst ≤ cap (r src)` on `n` integer channels. -/
structure MonotoneEdge (n : ℕ) where
  src : Fin n
  dst : Fin n
  cap : ℤ → ℤ
  mono : Monotone cap

/-- Pointwise order `a ≤ b` on integer vectors `Fin n → ℤ`. -/
def LeVec {n : ℕ} (a b : Fin n → ℤ) : Prop :=
  ∀ i : Fin n, a i ≤ b i

/-- A vector `r` satisfies edge `e` iff `r e.dst ≤ e.cap (r e.src)`. -/
def Satisfies {n : ℕ} (e : MonotoneEdge n) (r : Fin n → ℤ) : Prop :=
  r e.dst ≤ e.cap (r e.src)

/-- A vector `r` satisfies every edge in list `E`. -/
def SatisfiesAll {n : ℕ} (E : List (MonotoneEdge n)) (r : Fin n → ℤ) : Prop :=
  ∀ e ∈ E, Satisfies e r

/-- Box feasibility inside `[lo, hi]`. -/
def Feasible {n : ℕ} (E : List (MonotoneEdge n)) (lo hi r : Fin n → ℤ) : Prop :=
  LeVec lo r ∧ LeVec r hi ∧ SatisfiesAll E r

/-- Edge `a` Pareto-dominates edge `b`: same endpoints and everywhere tighter cap. -/
def Dominates {n : ℕ} (a b : MonotoneEdge n) : Prop :=
  a.src = b.src ∧ a.dst = b.dst ∧ ∀ z : ℤ, a.cap z ≤ b.cap z

theorem satisfies_of_dominates {n : ℕ} {a b : MonotoneEdge n} (hd : Dominates a b)
    {r : Fin n → ℤ} (ha : Satisfies a r) : Satisfies b r := by
  rcases hd with ⟨hsrc, hdst, hcap⟩
  unfold Satisfies at ha ⊢
  rw [← hdst, ← hsrc]
  exact le_trans ha (hcap (r a.src))

/-- Replacing a full edge set `E` by a Pareto-dominating subset `K ⊆ E` preserves solutions. -/
theorem pareto_cover_sound {n : ℕ} (E K : List (MonotoneEdge n))
    (hsub : ∀ e ∈ K, e ∈ E)
    (hcov : ∀ e ∈ E, ∃ e' ∈ K, Dominates e' e)
    (r : Fin n → ℤ) :
    SatisfiesAll E r ↔ SatisfiesAll K r := by
  constructor
  · intro hE e heK; exact hE e (hsub e heK)
  · intro hK e heE
    rcases hcov e heE with ⟨e', he'K, hdom⟩
    exact satisfies_of_dominates hdom (hK e' he'K)

/-- Single-edge downward relaxation `r[dst ↦ min (r dst) (e.cap (r src))]`. -/
def relaxEdge {n : ℕ} (e : MonotoneEdge n) (r : Fin n → ℤ) : Fin n → ℤ :=
  Function.update r e.dst (min (r e.dst) (e.cap (r e.src)))

theorem relaxEdge_le {n : ℕ} (e : MonotoneEdge n) (r : Fin n → ℤ) :
    LeVec (relaxEdge e r) r := by
  intro i; unfold relaxEdge
  by_cases hi : i = e.dst
  · subst hi; simp
  · simp [Function.update_of_ne hi]

theorem relaxEdge_monotone {n : ℕ} (e : MonotoneEdge n) {a b : Fin n → ℤ} (hab : LeVec a b) :
    LeVec (relaxEdge e a) (relaxEdge e b) := by
  intro i; unfold relaxEdge
  by_cases hi : i = e.dst
  · subst hi; simp only [Function.update_self]; exact min_le_min (hab e.dst) (e.mono (hab e.src))
  · simp only [Function.update_of_ne hi]; exact hab i

theorem feasible_le_relaxEdge {n : ℕ} (e : MonotoneEdge n) {x r : Fin n → ℤ}
    (hx : Satisfies e x) (hle : LeVec x r) :
    LeVec x (relaxEdge e r) := by
  intro i; unfold relaxEdge
  by_cases hi : i = e.dst
  · subst hi; simp only [Function.update_self]
    exact le_min (hle e.dst) (le_trans hx (e.mono (hle e.src)))
  · simp only [Function.update_of_ne hi]; exact hle i

theorem relaxEdge_eq_self_iff {n : ℕ} (e : MonotoneEdge n) (r : Fin n → ℤ) :
    relaxEdge e r = r ↔ Satisfies e r := by
  constructor
  · intro h
    have hval := congrFun h e.dst
    unfold relaxEdge at hval
    simp only [Function.update_self, min_eq_left_iff] at hval
    exact hval
  · intro h; funext i; unfold relaxEdge
    by_cases hi : i = e.dst
    · subst hi; simp [min_eq_left h]
    · simp [Function.update_of_ne hi]

/-- One-pass relaxation across all edges in `E`. -/
def stepAll {n : ℕ} : List (MonotoneEdge n) → (Fin n → ℤ) → (Fin n → ℤ)
  | [], r => r
  | e :: es, r => stepAll es (relaxEdge e r)

theorem stepAll_le {n : ℕ} : ∀ (E : List (MonotoneEdge n)) (r : Fin n → ℤ),
    LeVec (stepAll E r) r
  | [], _, _ => le_rfl
  | e :: es, r, i => le_trans (stepAll_le es (relaxEdge e r) i) (relaxEdge_le e r i)

theorem feasible_le_stepAll {n : ℕ} : ∀ (E : List (MonotoneEdge n)) {x r : Fin n → ℤ},
    SatisfiesAll E x → LeVec x r → LeVec x (stepAll E r)
  | [], _, _, _, hle => hle
  | e :: es, _, _, hsat, hle =>
      feasible_le_stepAll es
        (fun e' he' => hsat e' (List.mem_cons_of_mem e he'))
        (feasible_le_relaxEdge e (hsat e (List.mem_cons_self ..)) hle)

theorem stepAll_eq_self_iff {n : ℕ} : ∀ (E : List (MonotoneEdge n)) (r : Fin n → ℤ),
    stepAll E r = r ↔ SatisfiesAll E r
  | [], _ => ⟨fun _ _ he => (by cases he), fun _ => rfl⟩
  | e :: es, r => by
      constructor
      · intro h
        change stepAll es (relaxEdge e r) = r at h
        have hrel_eq : relaxEdge e r = r := by
          funext i
          have h1 : r i ≤ relaxEdge e r i := by
            have := stepAll_le es (relaxEdge e r) i; rw [h] at this; exact this
          exact le_antisymm (relaxEdge_le e r i) h1
        have he : Satisfies e r := (relaxEdge_eq_self_iff e r).mp hrel_eq
        have hes : SatisfiesAll es r := by rw [hrel_eq] at h; exact (stepAll_eq_self_iff es r).mp h
        intro e' he'
        rcases List.mem_cons.mp he' with rfl | htail
        · exact he
        · exact hes e' htail
      · intro hsat
        have hrel : relaxEdge e r = r := (relaxEdge_eq_self_iff e r).mpr (hsat e (List.mem_cons_self ..))
        simp only [stepAll, hrel]
        exact (stepAll_eq_self_iff es r).mpr (fun e' he' => hsat e' (List.mem_cons_of_mem e he'))

theorem feasible_le_iterate {n : ℕ} (E : List (MonotoneEdge n)) (lo hi x : Fin n → ℤ)
    (hx : Feasible E lo hi x) :
    ∀ k : ℕ, LeVec x (((stepAll E)^[k]) hi)
  | 0 => hx.2.1
  | k + 1 => by
      rw [Function.iterate_succ_apply']
      exact feasible_le_stepAll E hx.2.2 (feasible_le_iterate E lo hi x hx k)

theorem greatest_solution_of_fixed_point {n : ℕ} (E : List (MonotoneEdge n)) (lo hi : Fin n → ℤ)
    (k : ℕ) (hfix : stepAll E (((stepAll E)^[k]) hi) = ((stepAll E)^[k]) hi)
    (hlo : LeVec lo (((stepAll E)^[k]) hi)) :
    Feasible E lo hi (((stepAll E)^[k]) hi) ∧
      ∀ x : Fin n → ℤ, Feasible E lo hi x → LeVec x (((stepAll E)^[k]) hi) := by
  have hle_hi : ∀ m : ℕ, LeVec (((stepAll E)^[m]) hi) hi := by
    intro m; induction m with
    | zero => exact fun _ => le_rfl
    | succ m ih => rw [Function.iterate_succ_apply']; exact fun i => le_trans (stepAll_le E _ i) (ih i)
  exact ⟨⟨hlo, hle_hi k, (stepAll_eq_self_iff E _).mp hfix⟩,
    fun x hx => feasible_le_iterate E lo hi x hx k⟩

/-- Arbitrary worklist relaxation trace. -/
def replayTrace {n : ℕ} : List (MonotoneEdge n) → (Fin n → ℤ) → (Fin n → ℤ)
  | [], r => r
  | e :: trace, r => replayTrace trace (relaxEdge e r)

theorem feasible_le_replay {n : ℕ} (E : List (MonotoneEdge n)) (lo hi x : Fin n → ℤ)
    (hx : Feasible E lo hi x) :
    ∀ (trace : List (MonotoneEdge n)), (∀ e ∈ trace, e ∈ E) →
      ∀ r, LeVec x r → LeVec x (replayTrace trace r)
  | [], _, _, hle => hle
  | e :: trace, hsub, r, hle =>
      feasible_le_replay E lo hi x hx trace
        (fun e' he' => hsub e' (List.mem_cons_of_mem e he'))
        (relaxEdge e r)
        (feasible_le_relaxEdge e (hx.2.2 e (hsub e (List.mem_cons_self ..))) hle)

theorem infeasible_of_replay_below_lo {n : ℕ} (E : List (MonotoneEdge n)) (lo hi : Fin n → ℤ)
    (trace : List (MonotoneEdge n)) (hsub : ∀ e ∈ trace, e ∈ E)
    (j : Fin n) (hviol : replayTrace trace hi j < lo j) :
    ¬ ∃ x : Fin n → ℤ, Feasible E lo hi x := by
  rintro ⟨x, hx⟩
  have hle := feasible_le_replay E lo hi x hx trace hsub hi hx.2.1 j
  have hlo := hx.1 j
  linarith

/-- Total nonnegative slack of `r` above `lo`: `∑ i, (r i - lo i).toNat`. -/
def boxPotential {n : ℕ} (lo r : Fin n → ℤ) : ℕ :=
  ∑ i : Fin n, (r i - lo i).toNat

theorem boxPotential_lt_of_strict_step {n : ℕ} (lo a b : Fin n → ℤ)
    (hle : LeVec a b) (hlo : LeVec lo a) (j : Fin n) (hlt : a j < b j) :
    boxPotential lo a < boxPotential lo b := by
  unfold boxPotential
  refine Finset.sum_lt_sum ?_ ⟨j, Finset.mem_univ j, ?_⟩
  · intro i _
    exact Int.toNat_le_toNat (sub_le_sub_right (hle i) (lo i))
  · have hpos : 0 < b j - lo j := by have := hlo j; linarith
    have hlt_sub : a j - lo j < b j - lo j := sub_lt_sub_right hlt (lo j)
    omega

theorem satisfies_le_iterate {n : ℕ} (E : List (MonotoneEdge n)) (hi x : Fin n → ℤ)
    (hsat : SatisfiesAll E x) (hhi : LeVec x hi) :
    ∀ k : ℕ, LeVec x (((stepAll E)^[k]) hi)
  | 0 => hhi
  | k + 1 => by
      rw [Function.iterate_succ_apply']
      exact feasible_le_stepAll E hsat (satisfies_le_iterate E hi x hsat hhi k)

theorem satisfies_le_replay {n : ℕ} (E : List (MonotoneEdge n)) (x : Fin n → ℤ)
    (hsat : SatisfiesAll E x) :
    ∀ (trace : List (MonotoneEdge n)), (∀ e ∈ trace, e ∈ E) →
      ∀ r, LeVec x r → LeVec x (replayTrace trace r)
  | [], _, _, hle => hle
  | e :: trace, hsub, r, hle =>
      satisfies_le_replay E x hsat trace
        (fun e' he' => hsub e' (List.mem_cons_of_mem e he'))
        (relaxEdge e r)
        (feasible_le_relaxEdge e (hsat e (hsub e (List.mem_cons_self ..))) hle)

theorem stepAll_eq_replayTrace {n : ℕ} :
    ∀ (E : List (MonotoneEdge n)) (r : Fin n → ℤ), stepAll E r = replayTrace E r
  | [], _ => rfl
  | e :: es, r => stepAll_eq_replayTrace es (relaxEdge e r)

theorem replayTrace_append {n : ℕ} :
    ∀ (tr₁ tr₂ : List (MonotoneEdge n)) (r : Fin n → ℤ),
      replayTrace (tr₁ ++ tr₂) r = replayTrace tr₂ (replayTrace tr₁ r)
  | [], _, _ => rfl
  | e :: tl, tr₂, r => replayTrace_append tl tr₂ (relaxEdge e r)

theorem iterate_stepAll_eq_replayTrace {n : ℕ} (E : List (MonotoneEdge n)) (r : Fin n → ℤ) :
    ∀ k : ℕ, ((stepAll E)^[k]) r = replayTrace ((List.replicate k E).flatten) r
  | 0 => rfl
  | k + 1 => by
      rw [Function.iterate_succ_apply, List.replicate_succ, List.flatten_cons, replayTrace_append,
        stepAll_eq_replayTrace, iterate_stepAll_eq_replayTrace E (replayTrace E r) k]

theorem mem_flatten_replicate {α : Type*} (k : ℕ) (E : List α) {e : α}
    (he : e ∈ (List.replicate k E).flatten) : e ∈ E := by
  rw [List.mem_flatten] at he
  rcases he with ⟨L, hL, heL⟩
  rw [List.mem_replicate] at hL
  exact hL.2 ▸ heL

/-- A strictly descending valid relaxation trace staying inside `[lo, ·]`. -/
def IsStrictRelaxTrace {n : ℕ} (lo : Fin n → ℤ) : List (MonotoneEdge n) → (Fin n → ℤ) → Prop
  | [], _ => True
  | e :: tr, r =>
      (∃ j : Fin n, relaxEdge e r j < r j) ∧
      LeVec lo (relaxEdge e r) ∧
      IsStrictRelaxTrace lo tr (relaxEdge e r)

/-- **Finite Termination Bound:** Any strictly descending valid relaxation trace staying `≥ lo`
has length bounded by `boxPotential lo hi`. -/
theorem relax_trace_length_le_box_span {n : ℕ} (lo : Fin n → ℤ) :
    ∀ (tr : List (MonotoneEdge n)) (hi : Fin n → ℤ),
      IsStrictRelaxTrace lo tr hi → tr.length ≤ boxPotential lo hi
  | [], _, _ => Nat.zero_le _
  | e :: tr, hi, ⟨⟨j, hlt⟩, hlo, htr⟩ => by
      have hdrop : boxPotential lo (relaxEdge e hi) < boxPotential lo hi :=
        boxPotential_lt_of_strict_step lo (relaxEdge e hi) hi (relaxEdge_le e hi) hlo j hlt
      have hih : tr.length ≤ boxPotential lo (relaxEdge e hi) :=
        relax_trace_length_le_box_span lo tr (relaxEdge e hi) htr
      simp only [List.length_cons]
      omega

theorem iterate_stepAll_le {n : ℕ} (E : List (MonotoneEdge n)) (r : Fin n → ℤ) :
    ∀ k : ℕ, LeVec (((stepAll E)^[k]) r) r
  | 0 => fun _ => le_rfl
  | k + 1 => by
      rw [Function.iterate_succ_apply']
      exact fun i => le_trans (stepAll_le E _ i) (iterate_stepAll_le E r k i)

theorem iterate_stepAll_anti {n : ℕ} (E : List (MonotoneEdge n)) (r : Fin n → ℤ)
    {m k : ℕ} (hmk : m ≤ k) :
    LeVec (((stepAll E)^[k]) r) (((stepAll E)^[m]) r) := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hmk
  rw [Nat.add_comm, Function.iterate_add_apply]
  exact iterate_stepAll_le E _ d

theorem iterate_stepAll_fixed {n : ℕ} (E : List (MonotoneEdge n)) (r : Fin n → ℤ) (k : ℕ)
    (hfix : stepAll E (((stepAll E)^[k]) r) = ((stepAll E)^[k]) r) :
    ∀ d : ℕ, ((stepAll E)^[k + d]) r = ((stepAll E)^[k]) r
  | 0 => rfl
  | d + 1 => by
      rw [← Nat.add_assoc, Function.iterate_succ_apply', iterate_stepAll_fixed E r k hfix d, hfix]

private theorem exists_strict_coord_of_stepAll_ne {n : ℕ} (E : List (MonotoneEdge n)) (r : Fin n → ℤ)
    (hne : stepAll E r ≠ r) : ∃ j : Fin n, stepAll E r j < r j := by
  by_contra h
  apply hne
  funext i
  exact le_antisymm (stepAll_le E r i) (not_lt.mp (fun hlt => h ⟨i, hlt⟩))

private theorem boxPotential_strict_iterate_drop {n : ℕ} (E : List (MonotoneEdge n))
    (lo hi : Fin n → ℤ) :
    ∀ k : ℕ,
      (∀ m < k, stepAll E (((stepAll E)^[m]) hi) ≠ ((stepAll E)^[m]) hi) →
      LeVec lo (((stepAll E)^[k]) hi) →
      boxPotential lo (((stepAll E)^[k]) hi) + k ≤ boxPotential lo hi
  | 0, _, _ => by simp
  | k + 1, hne, hlo => by
      have hlo_k : LeVec lo (((stepAll E)^[k]) hi) := fun i =>
        le_trans (hlo i) (iterate_stepAll_anti E hi (Nat.le_succ k) i)
      have hih := boxPotential_strict_iterate_drop E lo hi k
        (fun m hm => hne m (Nat.lt_succ_of_lt hm)) hlo_k
      obtain ⟨j, hj⟩ := exists_strict_coord_of_stepAll_ne E (((stepAll E)^[k]) hi)
        (hne k (Nat.lt_succ_self k))
      have hlt : boxPotential lo (((stepAll E)^[k + 1]) hi) <
          boxPotential lo (((stepAll E)^[k]) hi) := by
        rw [Function.iterate_succ_apply'] at hlo ⊢
        exact boxPotential_lt_of_strict_step lo _ _ (stepAll_le E _) hlo j hj
      omega

theorem stepAll_fixed_at_box_horizon {n : ℕ} (E : List (MonotoneEdge n)) (lo hi : Fin n → ℤ)
    (hlo : LeVec lo (((stepAll E)^[boxPotential lo hi + 1]) hi)) :
    stepAll E (((stepAll E)^[boxPotential lo hi + 1]) hi) =
      ((stepAll E)^[boxPotential lo hi + 1]) hi := by
  have hex : ∃ k < boxPotential lo hi + 1,
      stepAll E (((stepAll E)^[k]) hi) = ((stepAll E)^[k]) hi := by
    by_contra hall
    have hne : ∀ m < boxPotential lo hi + 1,
        stepAll E (((stepAll E)^[m]) hi) ≠ ((stepAll E)^[m]) hi :=
      fun m hm h => hall ⟨m, hm, h⟩
    have hbound := boxPotential_strict_iterate_drop E lo hi (boxPotential lo hi + 1) hne hlo
    omega
  rcases hex with ⟨k, hk, hfix⟩
  obtain ⟨d, hd⟩ := Nat.exists_eq_add_of_le hk.le
  rw [hd, iterate_stepAll_fixed E hi k hfix d, hfix]

/-- **Complete Finite-Step Box Dichotomy (`box_dichotomy_complete`):**
at deterministic horizon `K = boxPotential lo hi + 1`, let `r = (stepAll E)^[K] hi`. Then either
some coordinate drops strictly below `lo j` and no feasible solution exists in `[lo, hi]`, or
`lo ≤ r`, `stepAll E r = r`, and `r` is the unique greatest feasible solution in `[lo, hi]`. -/
theorem box_dichotomy_complete {n : ℕ} (E : List (MonotoneEdge n)) (lo hi : Fin n → ℤ) :
    let r := ((stepAll E)^[boxPotential lo hi + 1]) hi
    ((∃ j : Fin n, r j < lo j) ∧ ¬ ∃ x : Fin n → ℤ, Feasible E lo hi x) ∨
      (LeVec lo r ∧ stepAll E r = r ∧ Feasible E lo hi r ∧
        ∀ x : Fin n → ℤ, Feasible E lo hi x → LeVec x r) := by
  intro r
  by_cases hlo : LeVec lo r
  · right
    have hfix : stepAll E r = r := stepAll_fixed_at_box_horizon E lo hi hlo
    have hgr := greatest_solution_of_fixed_point E lo hi (boxPotential lo hi + 1) hfix hlo
    exact ⟨hlo, hfix, hgr.1, hgr.2⟩
  · left
    have hex : ∃ j : Fin n, r j < lo j := by
      by_contra h
      apply hlo; intro i; exact not_lt.mp (fun hlt => h ⟨i, hlt⟩)
    refine ⟨hex, ?_⟩
    rcases hex with ⟨j, hj⟩
    rintro ⟨x, hx⟩
    have hle := feasible_le_iterate E lo hi x hx (boxPotential lo hi + 1) j
    have hxlo := hx.1 j
    linarith

/-- **Exact Decision Equivalence:** a feasible rank vector exists in `[lo, hi]` iff
`(stepAll E)^[boxPotential lo hi + 1] hi ≥ lo`. -/
theorem feasible_iff_iterate_ge_lo {n : ℕ} (E : List (MonotoneEdge n)) (lo hi : Fin n → ℤ) :
    (∃ x : Fin n → ℤ, Feasible E lo hi x) ↔
      LeVec lo (((stepAll E)^[boxPotential lo hi + 1]) hi) := by
  rcases box_dichotomy_complete E lo hi with ⟨⟨j, hj⟩, hno⟩ | ⟨hlo, _, hfeas, _⟩
  · exact ⟨fun h => (hno h).elim, fun hlo => by linarith [hlo j]⟩
  · exact ⟨fun _ => hlo, fun _ => ⟨_, hfeas⟩⟩

/-- **Completeness of Replay-Trace Infeasibility:** `[lo, hi]` has no feasible solution iff there
exists a valid edge-relaxation trace from `hi` pushing some coordinate strictly below `lo j`. -/
theorem infeasible_iff_exists_replay_below_lo {n : ℕ} (E : List (MonotoneEdge n))
    (lo hi : Fin n → ℤ) :
    (¬ ∃ x : Fin n → ℤ, Feasible E lo hi x) ↔
      ∃ trace : List (MonotoneEdge n), (∀ e ∈ trace, e ∈ E) ∧
        ∃ j : Fin n, replayTrace trace hi j < lo j := by
  constructor
  · intro hno
    rcases box_dichotomy_complete E lo hi with ⟨⟨j, hj⟩, _⟩ | ⟨_, _, hfeas, _⟩
    · refine ⟨(List.replicate (boxPotential lo hi + 1) E).flatten,
        fun e he => mem_flatten_replicate _ E he, j, ?_⟩
      rw [← iterate_stepAll_eq_replayTrace]
      exact hj
    · exact (hno ⟨_, hfeas⟩).elim
  · rintro ⟨trace, hsub, j, hj⟩
    exact infeasible_of_replay_below_lo E lo hi trace hsub j hj

end MonotoneBoxDichotomy

/-! ## 7. Forward Walks, Cycle Extraction & Unified Bellman–Ford -/

section WalkExtractionAndBellmanFord

/-- Directed constraint multigraph induced by `src, dst : Fin K → Fin n`. -/
def diffGraph {n K : ℕ} (src dst : Fin K → Fin n) : DirGraph (Fin n) (Fin K) :=
  ⟨src, dst⟩

/-- Lift a directed edge list `γ : List (Fin K)` to an all-forward oriented walk. -/
def fwdWalk {K : ℕ} (γ : List (Fin K)) : List (Fin K × Bool) :=
  γ.map (fun e => (e, true))

/-- Forward-walk validity predicate on `src, dst : Fin K → Fin n`. -/
def IsFwdWalk {n K : ℕ} (src dst : Fin K → Fin n) : Fin n → Fin n → List (Fin K) → Prop
  | u, v, [] => u = v
  | u, v, e :: tl => src e = u ∧ IsFwdWalk src dst (dst e) v tl

theorem isFwdWalk_iff_hodge_isWalk {n K : ℕ} (src dst : Fin K → Fin n) :
    ∀ (u v : Fin n) (γ : List (Fin K)),
      IsFwdWalk src dst u v γ ↔ IsWalk (diffGraph src dst) u v (fwdWalk γ)
  | _, _, [] => Iff.rfl
  | _, v, e :: tl => by
      simp only [IsFwdWalk, fwdWalk, List.map_cons, IsWalk, stepStart, stepEnd, diffGraph, ↓reduceIte]
      exact and_congr Iff.rfl (isFwdWalk_iff_hodge_isWalk src dst (dst e) v tl)

theorem isFwdWalk_append {n K : ℕ} {src dst : Fin K → Fin n} {u v x : Fin n}
    {γ₁ γ₂ : List (Fin K)} (h₁ : IsFwdWalk src dst u v γ₁) (h₂ : IsFwdWalk src dst v x γ₂) :
    IsFwdWalk src dst u x (γ₁ ++ γ₂) := by
  induction γ₁ generalizing u with
  | nil => cases h₁; exact h₂
  | cons _ _ ih => exact ⟨h₁.1, ih h₁.2⟩

/-- Generic weight sum along a directed forward walk (over any `AddCommMonoid α`). -/
def dirWalkSum {K : ℕ} {α : Type*} [AddCommMonoid α] (w : Fin K → α) (γ : List (Fin K)) : α :=
  (γ.map w).sum

theorem dirWalkSum_nil {K : ℕ} {α : Type*} [AddCommMonoid α] (w : Fin K → α) :
    dirWalkSum w [] = 0 := rfl

theorem dirWalkSum_cons {K : ℕ} {α : Type*} [AddCommMonoid α] (w : Fin K → α)
    (e : Fin K) (tl : List (Fin K)) :
    dirWalkSum w (e :: tl) = w e + dirWalkSum w tl := rfl

theorem dirWalkSum_append {K : ℕ} {α : Type*} [AddCommMonoid α] (w : Fin K → α)
    (γ₁ γ₂ : List (Fin K)) :
    dirWalkSum w (γ₁ ++ γ₂) = dirWalkSum w γ₁ + dirWalkSum w γ₂ := by
  simp [dirWalkSum]

theorem dirWalkSum_eq_hodge_walkSum {K : ℕ} (w : Fin K → ℝ) :
    ∀ γ : List (Fin K), dirWalkSum w γ = walkSum w (fwdWalk γ)
  | [] => rfl
  | e :: tl => by
      simp only [dirWalkSum_cons, fwdWalk, List.map_cons, walkSum, stepEval, ↓reduceIte]
      rw [dirWalkSum_eq_hodge_walkSum w tl]; rfl

/-- Sequence of vertices visited along a forward walk `γ` starting at `u`. -/
def walkVertices {n K : ℕ} (dst : Fin K → Fin n) : Fin n → List (Fin K) → List (Fin n)
  | u, [] => [u]
  | u, e :: tl => u :: walkVertices dst (dst e) tl

theorem walkVertices_length {n K : ℕ} (dst : Fin K → Fin n) :
    ∀ (u : Fin n) (γ : List (Fin K)), (walkVertices dst u γ).length = γ.length + 1
  | _, [] => rfl
  | _, e :: tl => by simp [walkVertices, walkVertices_length dst (dst e) tl]

theorem isFwdWalk_take_drop {n K : ℕ} {src dst : Fin K → Fin n} :
    ∀ (γ : List (Fin K)) {u v : Fin n} (_h : IsFwdWalk src dst u v γ) (i : ℕ) (hi : i ≤ γ.length),
      let p := (walkVertices dst u γ)[i]'(by rw [walkVertices_length]; omega)
      IsFwdWalk src dst u p (γ.take i) ∧ IsFwdWalk src dst p v (γ.drop i)
  | [], _, _, h, 0, _ => ⟨rfl, h⟩
  | [], _, _, _, _ + 1, hi => by simp at hi
  | _ :: _, _, _, h, 0, _ => ⟨rfl, h⟩
  | _ :: tl, _, _, h, i + 1, hi =>
      let hih := isFwdWalk_take_drop tl h.2 i (Nat.le_of_succ_le_succ hi)
      ⟨⟨h.1, hih.1⟩, hih.2⟩

theorem walkVertices_drop {n K : ℕ} (dst : Fin K → Fin n) :
    ∀ (γ : List (Fin K)) (u : Fin n) (i : ℕ) (hi : i ≤ γ.length),
      (walkVertices dst u γ).drop i =
        walkVertices dst ((walkVertices dst u γ)[i]'(by rw [walkVertices_length]; omega)) (γ.drop i)
  | [], _, 0, _ => rfl
  | [], _, _ + 1, hi => by simp at hi
  | _ :: _, _, 0, _ => rfl
  | e :: tl, _, i + 1, hi => by
      simpa [walkVertices] using walkVertices_drop dst tl (dst e) i (Nat.le_of_succ_le_succ hi)

/-- **Pigeonhole Bounded-Cycle Extraction:** any forward walk `γ` of length `≥ n` on `Fin n` splits
as `γ = γ₁ ++ γ_cyc ++ γ₂` where `γ_cyc` is a nonempty closed walk of length `1 ≤ γ_cyc.length ≤ n`. -/
theorem extract_bounded_cycle_of_length_ge {n K : ℕ} {src dst : Fin K → Fin n}
    {u v : Fin n} {γ : List (Fin K)} (h : IsFwdWalk src dst u v γ) (hlen : n ≤ γ.length) :
    ∃ (p : Fin n) (γ₁ γ_cyc γ₂ : List (Fin K)),
      γ = γ₁ ++ γ_cyc ++ γ₂ ∧
      IsFwdWalk src dst u p γ₁ ∧
      IsFwdWalk src dst p p γ_cyc ∧
      IsFwdWalk src dst p v γ₂ ∧
      0 < γ_cyc.length ∧ γ_cyc.length ≤ n := by
  let f : Fin (n + 1) → Fin n := fun k =>
    (walkVertices dst u γ)[k.1]'(by rw [walkVertices_length]; omega)
  obtain ⟨a, b, hab, hfab⟩ := Fintype.exists_ne_map_eq_of_card_lt f (by simp)
  obtain ⟨i, j, hij, hj_le, hveq⟩ :
      ∃ (i j : ℕ) (_hij : i < j) (_hj_le : j ≤ n),
        (walkVertices dst u γ)[i]'(by rw [walkVertices_length]; omega) =
        (walkVertices dst u γ)[j]'(by rw [walkVertices_length]; omega) := by
    rcases Nat.lt_or_gt.mp (Fin.val_ne_of_ne hab) with hlt | hlt
    · exact ⟨a.1, b.1, hlt, Nat.le_of_lt_succ b.2, hfab⟩
    · exact ⟨b.1, a.1, hlt, Nat.le_of_lt_succ a.2, hfab.symm⟩
  have hi_le : i ≤ γ.length := by omega
  let p : Fin n := (walkVertices dst u γ)[i]'(by rw [walkVertices_length]; omega)
  have hsplit1 := isFwdWalk_take_drop γ h i hi_le
  have hji_le : j - i ≤ (γ.drop i).length := by simp; omega
  have hsplit2 := isFwdWalk_take_drop (γ.drop i) hsplit1.2 (j - i) hji_le
  have hq_eq :
      (walkVertices dst p (γ.drop i))[j - i]'(by rw [walkVertices_length]; omega) = p := by
    have hidx : (walkVertices dst p (γ.drop i))[j - i]'(by rw [walkVertices_length]; omega) =
        ((walkVertices dst u γ).drop i)[j - i]'(by rw [List.length_drop, walkVertices_length]; omega) := by
      simp [p, walkVertices_drop dst γ u i hi_le]
    rw [hidx, List.getElem_drop]
    convert hveq.symm using 1
    simp [Nat.add_sub_of_le hij.le]
  refine ⟨p, γ.take i, (γ.drop i).take (j - i), (γ.drop i).drop (j - i),
    by rw [List.append_assoc, List.take_append_drop, List.take_append_drop],
    hsplit1.1, ?_, ?_, by simp; omega, by simp; omega⟩
  · have htmp := hsplit2.1; rwa [hq_eq] at htmp
  · have htmp := hsplit2.2; rwa [hq_eq] at htmp

theorem exists_short_walk_le {n K : ℕ} {α : Type*} [AddCommGroup α] [LinearOrder α]
    [IsOrderedAddMonoid α] {src dst : Fin K → Fin n} (w : Fin K → α)
    (hcyc : ∀ (p : Fin n) (c : List (Fin K)),
      0 < c.length → c.length ≤ n → IsFwdWalk src dst p p c → 0 ≤ dirWalkSum w c) :
    ∀ (L : ℕ) (u v : Fin n) (γ : List (Fin K)),
      γ.length = L → IsFwdWalk src dst u v γ →
      ∃ γ' : List (Fin K), γ'.length < n ∧ IsFwdWalk src dst u v γ' ∧
        dirWalkSum w γ' ≤ dirWalkSum w γ := by
  intro L
  induction L using Nat.strong_induction_on with
  | h L ih =>
    intro u v γ hlen hwalk
    by_cases hlt : L < n
    · exact ⟨γ, hlen ▸ hlt, hwalk, le_rfl⟩
    · obtain ⟨p, γ₁, γ_cyc, γ₂, hEq, h1, hc, h2, hc_pos, hc_le⟩ :=
        extract_bounded_cycle_of_length_ge hwalk (hlen ▸ Nat.le_of_not_lt hlt)
      have hshort_len : (γ₁ ++ γ₂).length < L := by
        have := congrArg List.length hEq; simp only [List.length_append] at this ⊢; omega
      have hsum_le : dirWalkSum w (γ₁ ++ γ₂) ≤ dirWalkSum w γ := by
        rw [hEq, dirWalkSum_append, dirWalkSum_append, dirWalkSum_append]
        have hstep := add_le_add_right (hcyc p γ_cyc hc_pos hc_le hc) (dirWalkSum w γ₁)
        rw [add_zero] at hstep
        exact add_le_add_left hstep (dirWalkSum w γ₂)
      obtain ⟨γ', hlen', hwalk', hle'⟩ :=
        ih (γ₁ ++ γ₂).length hshort_len u v (γ₁ ++ γ₂) rfl (isFwdWalk_append h1 h2)
      exact ⟨γ', hlen', hwalk', le_trans hle' hsum_le⟩

theorem all_cycles_nonneg_of_bounded {n K : ℕ} {α : Type*} [AddCommGroup α] [LinearOrder α]
    [IsOrderedAddMonoid α] {src dst : Fin K → Fin n} (w : Fin K → α)
    (hcyc : ∀ (p : Fin n) (c : List (Fin K)),
      0 < c.length → c.length ≤ n → IsFwdWalk src dst p p c → 0 ≤ dirWalkSum w c) :
    ∀ (u : Fin n) (γ : List (Fin K)), IsFwdWalk src dst u u γ → 0 ≤ dirWalkSum w γ := by
  intro u γ
  generalize hL : γ.length = L
  induction L using Nat.strong_induction_on generalizing u γ with
  | h L ih =>
    intro hwalk
    by_cases h0 : L = 0
    · cases γ with
      | nil => simp [dirWalkSum]
      | cons _ _ => simp at hL; omega
    · by_cases hle : L ≤ n
      · exact hcyc u γ (hL ▸ Nat.pos_of_ne_zero h0) (hL ▸ hle) hwalk
      · obtain ⟨p, γ₁, γ_cyc, γ₂, hEq, h1, hc, h2, hc_pos, hc_le⟩ :=
          extract_bounded_cycle_of_length_ge hwalk (by omega)
        have hshort_len : (γ₁ ++ γ₂).length < L := by
          have := congrArg List.length hEq; simp only [List.length_append] at this ⊢; omega
        have hsum : dirWalkSum w γ = dirWalkSum w (γ₁ ++ γ₂) + dirWalkSum w γ_cyc := by
          rw [hEq, dirWalkSum_append, dirWalkSum_append, dirWalkSum_append]; abel
        rw [hsum]
        exact add_nonneg
          (ih (γ₁ ++ γ₂).length hshort_len u (γ₁ ++ γ₂) rfl (isFwdWalk_append h1 h2))
          (hcyc p γ_cyc hc_pos hc_le hc)

/-- One-step Bellman–Ford dynamic-programming relaxation over any `LinearOrder` + `AddCommGroup`. -/
def bfStep {n K : ℕ} {α : Type*} [AddCommGroup α] [LinearOrder α]
    (src dst : Fin K → Fin n) (w : Fin K → α) (d : Fin n → α) (v : Fin n) : α :=
  (Finset.univ : Finset (Option (Fin K))).inf' Finset.univ_nonempty (fun o =>
    match o with
    | none => d v
    | some e => if dst e = v then d (src e) + w e else d v)

/-- `k`-step Bellman–Ford distance table starting from virtual supersource potential `0`. -/
def bfIter {n K : ℕ} {α : Type*} [AddCommGroup α] [LinearOrder α]
    (src dst : Fin K → Fin n) (w : Fin K → α) (k : ℕ) : Fin n → α :=
  ((bfStep src dst w)^[k]) 0

theorem bfStep_le_self {n K : ℕ} {α : Type*} [AddCommGroup α] [LinearOrder α]
    (src dst : Fin K → Fin n) (w : Fin K → α) (d : Fin n → α) (v : Fin n) :
    bfStep src dst w d v ≤ d v :=
  Finset.inf'_le _ (Finset.mem_univ (none : Option (Fin K)))

theorem bfStep_le_edge {n K : ℕ} {α : Type*} [AddCommGroup α] [LinearOrder α]
    (src dst : Fin K → Fin n) (w : Fin K → α) (d : Fin n → α) (e : Fin K) :
    bfStep src dst w d (dst e) ≤ d (src e) + w e := by
  have h := Finset.inf'_le (s := (Finset.univ : Finset (Option (Fin K))))
    (f := fun o => match o with
      | none => d (dst e)
      | some e' => if dst e' = dst e then d (src e') + w e' else d (dst e))
    (Finset.mem_univ (some e))
  simpa [bfStep] using h

theorem bfStep_attained {n K : ℕ} {α : Type*} [AddCommGroup α] [LinearOrder α]
    (src dst : Fin K → Fin n) (w : Fin K → α) (d : Fin n → α) (v : Fin n) :
    bfStep src dst w d v = d v ∨ ∃ e : Fin K, dst e = v ∧ bfStep src dst w d v = d (src e) + w e := by
  obtain ⟨o, _, ho⟩ := Finset.exists_mem_eq_inf' (s := (Finset.univ : Finset (Option (Fin K))))
    Finset.univ_nonempty (fun o => match o with
      | none => d v
      | some e => if dst e = v then d (src e) + w e else d v)
  cases o with
  | none => left; exact ho
  | some e =>
      by_cases he : dst e = v
      · right; exact ⟨e, he, by simpa [bfStep, he] using ho⟩
      · left; simpa [bfStep, he] using ho

theorem bfIter_anti {n K : ℕ} {α : Type*} [AddCommGroup α] [LinearOrder α]
    (src dst : Fin K → Fin n) (w : Fin K → α) {m k : ℕ} (hmk : m ≤ k) (v : Fin n) :
    bfIter src dst w k v ≤ bfIter src dst w m v := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hmk
  clear hmk
  induction d with
  | zero => exact le_rfl
  | succ d ih =>
      exact le_trans (by
        rw [← Nat.add_assoc, bfIter, Function.iterate_succ_apply']
        exact bfStep_le_self src dst w _ v) ih

theorem bfIter_realized_by_walk {n K : ℕ} {α : Type*} [AddCommGroup α] [LinearOrder α]
    (src dst : Fin K → Fin n) (w : Fin K → α) :
    ∀ (k : ℕ) (v : Fin n),
      ∃ (u : Fin n) (γ : List (Fin K)),
        γ.length ≤ k ∧ IsFwdWalk src dst u v γ ∧ dirWalkSum w γ = bfIter src dst w k v
  | 0, v => ⟨v, [], Nat.le_refl 0, rfl, rfl⟩
  | k + 1, v => by
      have hstep : bfIter src dst w (k + 1) v = bfStep src dst w (bfIter src dst w k) v := by
        rw [bfIter, Function.iterate_succ_apply']; rfl
      rcases bfStep_attained src dst w (bfIter src dst w k) v with hsame | ⟨e, he, hedge⟩
      · obtain ⟨u, γ, hlen, hwalk, hsum⟩ := bfIter_realized_by_walk src dst w k v
        exact ⟨u, γ, Nat.le_succ_of_le hlen, hwalk, by rw [hsum, hstep, hsame]⟩
      · obtain ⟨u, γ, hlen, hwalk, hsum⟩ := bfIter_realized_by_walk src dst w k (src e)
        refine ⟨u, γ ++ [e], by simp; omega, isFwdWalk_append hwalk ⟨rfl, he⟩, ?_⟩
        rw [dirWalkSum_append, hsum, hstep, hedge]; simp [dirWalkSum]

theorem bfIter_le_dirWalkSum {n K : ℕ} {α : Type*} [AddCommGroup α] [LinearOrder α]
    [IsOrderedAddMonoid α] (src dst : Fin K → Fin n) (w : Fin K → α) :
    ∀ (γ : List (Fin K)) (u v : Fin n) (k : ℕ),
      γ.length ≤ k → IsFwdWalk src dst u v γ → bfIter src dst w k v ≤ dirWalkSum w γ := by
  intro γ
  induction γ using List.reverseRecOn with
  | nil =>
      intro _ v k _ _
      simpa [bfIter, dirWalkSum] using bfIter_anti src dst w (Nat.zero_le k) v
  | append_singleton γ e ih =>
      intro u v k hlen hwalk
      have hlen' : γ.length + 1 ≤ k := by simpa using hlen
      cases k with
      | zero => omega
      | succ k' =>
          have hs := isFwdWalk_take_drop (γ ++ [e]) hwalk γ.length (by simp)
          simp only [List.take_left, List.drop_left] at hs
          have hih := ih u (src e) k' (Nat.le_of_succ_le_succ hlen') (hs.2.1 ▸ hs.1)
          have hstep : bfIter src dst w (k' + 1) (dst e) ≤ bfIter src dst w k' (src e) + w e := by
            rw [bfIter, Function.iterate_succ_apply']; exact bfStep_le_edge src dst w _ e
          rw [← hs.2.2, dirWalkSum_append]
          simp only [dirWalkSum, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, add_zero]
          exact le_trans hstep (add_le_add_left hih (w e))

/-- **Unified Bellman–Ford Potential Existence Theorem (over `ℝ`, `ℤ`, or any ordered group):**
if every nonempty closed forward walk of length `≤ n` has nonnegative weight, then `x = bfIter n`
satisfies `x (dst e) - x (src e) ≤ w e` for every edge `e : Fin K`. -/
theorem bellmanFord_potential {n K : ℕ} {α : Type*} [AddCommGroup α] [LinearOrder α]
    [IsOrderedAddMonoid α] (src dst : Fin K → Fin n) (w : Fin K → α)
    (hcyc : ∀ (p : Fin n) (c : List (Fin K)),
      0 < c.length → c.length ≤ n → IsFwdWalk src dst p p c → 0 ≤ dirWalkSum w c) :
    ∀ e : Fin K, bfIter src dst w n (dst e) - bfIter src dst w n (src e) ≤ w e := by
  intro e
  obtain ⟨u, γ, _, hwalk, hsum⟩ := bfIter_realized_by_walk src dst w n (src e)
  obtain ⟨γ', hlen', hwalk', hle'⟩ := exists_short_walk_le w hcyc (γ ++ [e]).length u (dst e)
    (γ ++ [e]) rfl (isFwdWalk_append hwalk ⟨rfl, rfl⟩)
  have hbf := bfIter_le_dirWalkSum src dst w γ' u (dst e) n hlen'.le hwalk'
  have hsum_ext : dirWalkSum w (γ ++ [e]) = bfIter src dst w n (src e) + w e := by
    rw [dirWalkSum_append, hsum]; simp [dirWalkSum]
  exact sub_le_iff_le_add'.mpr (le_trans hbf (hsum_ext ▸ hle'))

end WalkExtractionAndBellmanFord

/-! ## 8. Three-Way Difference-Cycle Trinity & Integer Shift-Monotone Feasibility -/

section DifferenceCycleTrinity

/-- Row-wise incidence matrix for `K` difference constraints `b (dst k) - b (src k) ≤ c k`. -/
def diffIncidenceMatrix {K E : ℕ} (src dst : Fin K → Fin E) : Matrix (Fin K) (Fin E) ℝ :=
  Matrix.of fun k e => (if e = src k then (1 : ℝ) else 0) - (if e = dst k then (1 : ℝ) else 0)

theorem diffIncidenceMatrix_mulVec {K E : ℕ} (src dst : Fin K → Fin E) (b : Fin E → ℝ) (k : Fin K) :
    (diffIncidenceMatrix src dst).mulVec b k = b (src k) - b (dst k) := by
  simp [Matrix.mulVec, dotProduct, diffIncidenceMatrix, sub_mul, Finset.sum_sub_distrib]

theorem diffIncidenceMatrix_row_nonneg_iff {K E : ℕ} (src dst : Fin K → Fin E) (c : Fin K → ℝ)
    (b : Fin E → ℝ) (k : Fin K) :
    0 ≤ (diffIncidenceMatrix src dst).mulVec b k + c k ↔ b (dst k) - b (src k) ≤ c k := by
  rw [diffIncidenceMatrix_mulVec]; constructor <;> intro h <;> linarith

/-- Edge-multiplicity vector `lam e = (γ.count e : ℝ)` of a walk `γ : List (Fin K)`. -/
def walkMultiplicity {K : ℕ} (γ : List (Fin K)) : Fin K → ℝ :=
  fun e => (γ.count e : ℝ)

theorem walkMultiplicity_nonneg {K : ℕ} (γ : List (Fin K)) (e : Fin K) :
    0 ≤ walkMultiplicity γ e :=
  Nat.cast_nonneg _

private theorem walkMultiplicity_cons {K : ℕ} (e : Fin K) (tl : List (Fin K)) (k : Fin K) :
    walkMultiplicity (e :: tl) k = (if k = e then (1 : ℝ) else 0) + walkMultiplicity tl k := by
  simp only [walkMultiplicity, List.count_cons, beq_iff_eq]
  by_cases hk : e = k
  · subst hk; simp; ring
  · simp [hk, Ne.symm hk]

theorem walkMultiplicity_dot {K : ℕ} (w : Fin K → ℝ) :
    ∀ γ : List (Fin K), walkMultiplicity γ ⬝ᵥ w = dirWalkSum w γ
  | [] => by simp [walkMultiplicity, dotProduct, dirWalkSum]
  | e :: tl => by
      simp only [dotProduct, walkMultiplicity_cons, add_mul, Finset.sum_add_distrib,
        ite_mul, one_mul, zero_mul, Finset.sum_ite_eq', Finset.mem_univ, ↓reduceIte]
      exact congrArg (w e + ·) (walkMultiplicity_dot w tl)

/-- Boundary identity: `(walkMultiplicity γ) * G = e_u - e_v` for any forward walk `u → v`. -/
theorem walkMultiplicity_vecMul_diffIncidence {n K : ℕ} (src dst : Fin K → Fin n) :
    ∀ (γ : List (Fin K)) {u v : Fin n}, IsFwdWalk src dst u v γ →
      ∀ a : Fin n,
        Matrix.vecMul (walkMultiplicity γ) (diffIncidenceMatrix src dst) a =
          (if a = u then (1 : ℝ) else 0) - (if a = v then (1 : ℝ) else 0)
  | [], _, _, h, _ => by cases h; simp [walkMultiplicity, Matrix.vecMul, dotProduct]
  | e :: tl, _, _, h, a => by
      have hih := walkMultiplicity_vecMul_diffIncidence src dst tl h.2 a
      have hcalc :
          Matrix.vecMul (walkMultiplicity (e :: tl)) (diffIncidenceMatrix src dst) a =
            diffIncidenceMatrix src dst e a +
            Matrix.vecMul (walkMultiplicity tl) (diffIncidenceMatrix src dst) a := by
        simp only [Matrix.vecMul, dotProduct, walkMultiplicity_cons, add_mul,
          Finset.sum_add_distrib, ite_mul, one_mul, zero_mul, Finset.sum_ite_eq',
          Finset.mem_univ, ↓reduceIte]
      rw [hcalc, hih, diffIncidenceMatrix, Matrix.of_apply, h.1]
      ring

theorem walkMultiplicity_closed_left_null {n K : ℕ} (src dst : Fin K → Fin n)
    {u : Fin n} {γ : List (Fin K)} (h : IsFwdWalk src dst u u γ) :
    Matrix.vecMul (walkMultiplicity γ) (diffIncidenceMatrix src dst) = 0 := by
  ext a; rw [walkMultiplicity_vecMul_diffIncidence src dst γ h a]; simp

theorem walkMultiplicity_sum_eq_length {K : ℕ} :
    ∀ γ : List (Fin K), ∑ e : Fin K, walkMultiplicity γ e = (γ.length : ℝ)
  | [] => by simp [walkMultiplicity]
  | e :: tl => by
      simp only [walkMultiplicity_cons, Finset.sum_add_distrib, Finset.sum_ite_eq',
        Finset.mem_univ, ↓reduceIte, walkMultiplicity_sum_eq_length tl, List.length_cons,
        Nat.cast_add, Nat.cast_one]
      ring

/-- **Three-Way Difference-Cycle Trinity (Part 1: Infeasibility ↔ Negative Cycle):**
`x (dst e) - x (src e) ≤ w e` is infeasible iff there exists a closed forward walk with negative
circulation `walkSum w (fwdWalk γ) < 0`. -/
theorem diff_infeasible_iff_neg_cycle {n K : ℕ} (src dst : Fin K → Fin n) (w : Fin K → ℝ) :
    (¬ ∃ x : Fin n → ℝ, ∀ e : Fin K, x (dst e) - x (src e) ≤ w e) ↔
      ∃ (u : Fin n) (γ : List (Fin K)),
        IsWalk (diffGraph src dst) u u (fwdWalk γ) ∧
        walkSum w (fwdWalk γ) < 0 := by
  constructor
  · intro hno
    by_contra hnoneg
    exact hno ⟨bfIter src dst w n, bellmanFord_potential src dst w fun p c _ _ hc => by
      by_contra hlt
      exact hnoneg ⟨p, c, (isFwdWalk_iff_hodge_isWalk src dst p p c).mp hc,
        (dirWalkSum_eq_hodge_walkSum w c) ▸ not_le.mp hlt⟩⟩
  · rintro ⟨u, γ, hwalk, hneg⟩ ⟨x, hx⟩
    have hfwd := (isFwdWalk_iff_hodge_isWalk src dst u u γ).mpr hwalk
    have hdot : walkMultiplicity γ ⬝ᵥ w < 0 := by
      rw [walkMultiplicity_dot, dirWalkSum_eq_hodge_walkSum]; exact hneg
    exact farkas_rect K n (diffIncidenceMatrix src dst) w (walkMultiplicity γ)
      (walkMultiplicity_nonneg γ) (walkMultiplicity_closed_left_null src dst hfwd) hdot
      ⟨x, fun e => (diffIncidenceMatrix_row_nonneg_iff src dst w x e).mpr (hx e)⟩

/-- **Three-Way Difference-Cycle Trinity (Part 2: Infeasibility ↔ Farkas Dual Ray).** -/
theorem diff_infeasible_iff_farkas_ray {n K : ℕ} (src dst : Fin K → Fin n) (w : Fin K → ℝ) :
    (¬ ∃ x : Fin n → ℝ, ∀ e : Fin K, x (dst e) - x (src e) ≤ w e) ↔
      ∃ lam : Fin K → ℝ,
        (∀ e : Fin K, 0 ≤ lam e) ∧
        Matrix.vecMul lam (diffIncidenceMatrix src dst) = 0 ∧
        lam ⬝ᵥ w < 0 := by
  constructor
  · intro hno
    obtain ⟨u, γ, hwalk, hneg⟩ := (diff_infeasible_iff_neg_cycle src dst w).mp hno
    have hfwd := (isFwdWalk_iff_hodge_isWalk src dst u u γ).mpr hwalk
    refine ⟨walkMultiplicity γ, walkMultiplicity_nonneg γ,
      walkMultiplicity_closed_left_null src dst hfwd, ?_⟩
    rw [walkMultiplicity_dot, dirWalkSum_eq_hodge_walkSum]; exact hneg
  · rintro ⟨lam, hpos, hker, hneg⟩ ⟨x, hx⟩
    exact farkas_rect K n (diffIncidenceMatrix src dst) w lam hpos hker hneg
      ⟨x, fun e => (diffIncidenceMatrix_row_nonneg_iff src dst w x e).mpr (hx e)⟩

/-- **Three-Way Difference-Cycle Trinity (Part 3: Negative Cycle ↔ Farkas Dual Ray).** -/
theorem neg_cycle_iff_farkas_ray {n K : ℕ} (src dst : Fin K → Fin n) (w : Fin K → ℝ) :
    (∃ (u : Fin n) (γ : List (Fin K)),
        IsWalk (diffGraph src dst) u u (fwdWalk γ) ∧
        walkSum w (fwdWalk γ) < 0) ↔
      ∃ lam : Fin K → ℝ,
        (∀ e : Fin K, 0 ≤ lam e) ∧
        Matrix.vecMul lam (diffIncidenceMatrix src dst) = 0 ∧
        lam ⬝ᵥ w < 0 :=
  (diff_infeasible_iff_neg_cycle src dst w).symm.trans (diff_infeasible_iff_farkas_ray src dst w)

/-- Shift-monotone edge encoding `r dst ≤ r src + c`. -/
def shiftEdge {n : ℕ} (src dst : Fin n) (c : ℤ) : MonotoneEdge n :=
  ⟨src, dst, fun z => z + c, fun _ _ h => add_le_add h le_rfl⟩

/-- Finite list of `K` shift-monotone edges. -/
def shiftEdgeList {n K : ℕ} (src dst : Fin K → Fin n) (c : Fin K → ℤ) : List (MonotoneEdge n) :=
  (List.finRange K).map (fun e => shiftEdge (src e) (dst e) (c e))

theorem satisfiesAll_shiftEdgeList_iff {n K : ℕ} (src dst : Fin K → Fin n) (c : Fin K → ℤ)
    (r : Fin n → ℤ) :
    SatisfiesAll (shiftEdgeList src dst c) r ↔ ∀ e : Fin K, r (dst e) - r (src e) ≤ c e := by
  constructor
  · intro hsat e
    have h := hsat _ (List.mem_map.mpr ⟨e, List.mem_finRange e, rfl⟩)
    dsimp [Satisfies, shiftEdge] at h; omega
  · intro h e he
    rcases List.mem_map.mp he with ⟨k, _, rfl⟩
    dsimp [Satisfies, shiftEdge]; have hk := h k; omega

private theorem dirWalkSum_int_le_of_satisfies {n K : ℕ} {src dst : Fin K → Fin n}
    {c : Fin K → ℤ} {r : Fin n → ℤ} (hr : ∀ e : Fin K, r (dst e) - r (src e) ≤ c e) :
    ∀ (γ : List (Fin K)) {u v : Fin n}, IsFwdWalk src dst u v γ →
      r v - r u ≤ dirWalkSum c γ
  | [], _, _, h => by cases h; simp [dirWalkSum]
  | e :: tl, _, _, h => by
      have hih := dirWalkSum_int_le_of_satisfies hr tl h.2
      have he := hr e
      rw [dirWalkSum_cons, ← h.1]; omega

/-- **Integer Shift-Monotone Feasibility `iff` No Negative Directed Cycle.** -/
theorem int_shift_feasible_iff_no_neg_cycle {n K : ℕ} (src dst : Fin K → Fin n) (c : Fin K → ℤ) :
    (∃ r : Fin n → ℤ, SatisfiesAll (shiftEdgeList src dst c) r) ↔
      ∀ (u : Fin n) (γ : List (Fin K)),
        IsWalk (diffGraph src dst) u u (fwdWalk γ) →
        0 ≤ dirWalkSum c γ := by
  constructor
  · rintro ⟨r, hr⟩ u γ hwalk
    have h := dirWalkSum_int_le_of_satisfies ((satisfiesAll_shiftEdgeList_iff src dst c r).mp hr) γ
      ((isFwdWalk_iff_hodge_isWalk src dst u u γ).mpr hwalk)
    omega
  · intro hno
    refine ⟨bfIter src dst c n, (satisfiesAll_shiftEdgeList_iff src dst c _).mpr ?_⟩
    exact bellmanFord_potential src dst c fun p γ _ _ hfwd =>
      hno p γ ((isFwdWalk_iff_hodge_isWalk src dst p p γ).mp hfwd)

/-- **Negative-Cycle Replay-Trace Extraction:** whenever a shift-monotone system has a negative
directed cycle, for every box `[lo, hi]` there exists a relaxation trace pushing some coordinate
strictly below `lo j`. -/
theorem shift_neg_cycle_implies_replay_below_lo {n K : ℕ} (src dst : Fin K → Fin n)
    (c : Fin K → ℤ) (lo hi : Fin n → ℤ) {u : Fin n} {γ : List (Fin K)}
    (hwalk : IsWalk (diffGraph src dst) u u (fwdWalk γ))
    (hneg : walkSum (fun e => (c e : ℝ)) (fwdWalk γ) < 0) :
    ∃ trace : List (MonotoneEdge n),
      (∀ e ∈ trace, e ∈ shiftEdgeList src dst c) ∧
      ∃ j : Fin n, replayTrace trace hi j < lo j := by
  rw [← infeasible_iff_exists_replay_below_lo]
  rintro ⟨r, hr⟩
  have hnonneg : 0 ≤ dirWalkSum c γ :=
    (int_shift_feasible_iff_no_neg_cycle src dst c).mp ⟨r, hr.2.2⟩ u γ hwalk
  have hcast : ((dirWalkSum c γ : ℤ) : ℝ) = dirWalkSum (fun e => (c e : ℝ)) γ := by
    simp [dirWalkSum]; rfl
  rw [← dirWalkSum_eq_hodge_walkSum (fun e => (c e : ℝ)) γ, ← hcast] at hneg
  have h0 : (0 : ℝ) ≤ ((dirWalkSum c γ : ℤ) : ℝ) := by exact_mod_cast hnonneg
  linarith

end DifferenceCycleTrinity

/-! ## 9. Exact Top-`k` Batch-Bias Polyhedron Completeness -/

section TopKBatchBiasCompleteness

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

/-- Feasible batch load-balancing bias polyhedron: expert bias vectors `b : ι → ℝ` such that
every token `t : τ` strictly routes to its target expert subset `S t`. -/
def BatchBiasPolyhedron {ι τ : Type*} (W : ι → V) (X : τ → V) (S : τ → Finset ι) : Set (ι → ℝ) :=
  {b : ι → ℝ | ∀ t : τ, ∀ i ∈ S t, ∀ j ∉ S t, inner ℝ (W j - W i) (X t) < b i - b j}

theorem mem_batchBiasPolyhedron_iff_diff_lt {ι τ : Type*} (W : ι → V) (X : τ → V)
    (S : τ → Finset ι) (b : ι → ℝ) :
    b ∈ BatchBiasPolyhedron W X S ↔
      ∀ t : τ, ∀ i ∈ S t, ∀ j ∉ S t, b j - b i < inner ℝ (W i - W j) (X t) := by
  constructor <;> intro h t i hi j hj <;>
    (have hlt := h t i hi j hj; rw [inner_sub_left] at hlt ⊢; linarith)

theorem sum_cycle_diff_eq_zero {ι : Type*} (m : ℕ) (v : Fin (m + 1) → ι) (b : ι → ℝ) :
    ∑ k : Fin (m + 1), (b (v (k + 1)) - b (v k)) = 0 := by
  rw [Finset.sum_sub_distrib]
  have hshift : ∑ k : Fin (m + 1), b (v (k + 1)) = ∑ k : Fin (m + 1), b (v k) :=
    Equiv.sum_comp (Equiv.addRight (1 : Fin (m + 1))) (fun k => b (v k))
  linarith

theorem strict_diff_cycle_infeasible {ι : Type*} (m : ℕ) (v : Fin (m + 1) → ι)
    (c : Fin (m + 1) → ℝ) (hsum : ∑ k : Fin (m + 1), c k ≤ 0) :
    ¬ ∃ b : ι → ℝ, ∀ k : Fin (m + 1), b (v (k + 1)) - b (v k) < c k := by
  rintro ⟨b, hb⟩
  have hlt := Finset.sum_lt_sum_of_nonempty Finset.univ_nonempty fun k _ => hb k
  rw [sum_cycle_diff_eq_zero] at hlt; linarith

theorem batchBiasPolyhedron_empty_of_nonpos_cycle {ι τ : Type*} (m : ℕ) (W : ι → V) (X : τ → V)
    (S : τ → Finset ι) (v : Fin (m + 1) → ι) (t : Fin (m + 1) → τ)
    (hin : ∀ k : Fin (m + 1), v k ∈ S (t k))
    (hout : ∀ k : Fin (m + 1), v (k + 1) ∉ S (t k))
    (hcyc : ∑ k : Fin (m + 1), inner ℝ (W (v k) - W (v (k + 1))) (X (t k)) ≤ 0) :
    BatchBiasPolyhedron W X S = ∅ := by
  rw [Set.eq_empty_iff_forall_notMem]
  intro b hb; rw [mem_batchBiasPolyhedron_iff_diff_lt] at hb
  exact strict_diff_cycle_infeasible m v
    (fun k => inner ℝ (W (v k) - W (v (k + 1))) (X (t k))) hcyc
    ⟨b, fun k => hb (t k) (v k) (hin k) (v (k + 1)) (hout k)⟩

theorem circulation_infeasible_strict_via_farkas (K E : ℕ) (src dst : Fin K → Fin E)
    (c lam : Fin K → ℝ) (hpos : ∀ k, 0 ≤ lam k) (hsum_pos : 0 < ∑ k : Fin K, lam k)
    (hker : Matrix.vecMul lam (diffIncidenceMatrix src dst) = 0) (hnonpos : lam ⬝ᵥ c ≤ 0) :
    ¬ ∃ b : Fin E → ℝ, ∀ k : Fin K, b (dst k) - b (src k) < c k := by
  have hne : (Finset.univ : Finset (Fin K)).Nonempty := by_contra fun h => by
    rw [Finset.not_nonempty_iff_eq_empty] at h; rw [h, Finset.sum_empty] at hsum_pos
    exact lt_irrefl 0 hsum_pos
  rintro ⟨b, hb⟩
  let slack : Fin K → ℝ := fun k => c k - (b (dst k) - b (src k))
  let ε : ℝ := Finset.univ.inf' hne slack
  have hε_pos : 0 < ε := by
    rw [Finset.lt_inf'_iff]; intro k _; dsimp [slack]; linarith [hb k]
  let c' : Fin K → ℝ := fun k => c k - ε
  have hdot' : lam ⬝ᵥ c' < 0 := by
    have hcalc : lam ⬝ᵥ c' = lam ⬝ᵥ c - ε * ∑ k : Fin K, lam k := by
      simp only [dotProduct, c', mul_sub, Finset.sum_sub_distrib, Finset.mul_sum]
      congr 1; exact Finset.sum_congr rfl fun _ _ => mul_comm _ _
    linarith [mul_pos hε_pos hsum_pos]
  refine farkas_rect K E (diffIncidenceMatrix src dst) c' lam hpos hker hdot' ⟨b, fun k => ?_⟩
  rw [diffIncidenceMatrix_row_nonneg_iff]
  have hε_le : ε ≤ slack k := Finset.inf'_le slack (Finset.mem_univ k)
  dsimp [c', slack] at hε_le ⊢; linarith

theorem batchBiasPolyhedron_empty_of_farkas_circulation {τ : Type*} (K E : ℕ)
    (W : Fin E → V) (X : τ → V) (S : τ → Finset (Fin E))
    (src dst : Fin K → Fin E) (t : Fin K → τ) (lam : Fin K → ℝ)
    (hin : ∀ k : Fin K, src k ∈ S (t k))
    (hout : ∀ k : Fin K, dst k ∉ S (t k))
    (hpos : ∀ k : Fin K, 0 ≤ lam k)
    (hsum_pos : 0 < ∑ k : Fin K, lam k)
    (hker : Matrix.vecMul lam (diffIncidenceMatrix src dst) = 0)
    (hnonpos : lam ⬝ᵥ (fun k => inner ℝ (W (src k) - W (dst k)) (X (t k))) ≤ 0) :
    BatchBiasPolyhedron W X S = ∅ := by
  rw [Set.eq_empty_iff_forall_notMem]
  intro b hb; rw [mem_batchBiasPolyhedron_iff_diff_lt] at hb
  exact circulation_infeasible_strict_via_farkas K E src dst
    (fun k => inner ℝ (W (src k) - W (dst k)) (X (t k))) lam hpos hsum_pos hker hnonpos
    ⟨b, fun k => hb (t k) (src k) (hin k) (dst k) (hout k)⟩

/-- Active directed batch constraint triples `(t, i, j)` with `i ∈ S t` and `j ∉ S t`. -/
abbrev BatchConstraint {E T : ℕ} (S : Fin T → Finset (Fin E)) :=
  { p : Fin T × Fin E × Fin E // p.2.1 ∈ S p.1 ∧ p.2.2 ∉ S p.1 }

private theorem getElem_walkVertices_succ {n K : ℕ} (dst : Fin K → Fin n) :
    ∀ (γ : List (Fin K)) (u : Fin n) (i : ℕ) (hi : i < γ.length),
      (walkVertices dst u γ)[i + 1]'(by rw [walkVertices_length]; omega) = dst (γ[i]'hi)
  | [], _, _, hi => by simp at hi
  | _ :: tl, _, 0, _ => by cases tl <;> rfl
  | e :: tl, _, i + 1, hi => getElem_walkVertices_succ dst tl (dst e) i (Nat.lt_of_succ_lt_succ hi)

private theorem fin_cycle_of_nonempty_closed_walk {n K : ℕ} {src dst : Fin K → Fin n}
    {u : Fin n} {γ : List (Fin K)} (hne : γ ≠ []) (h : IsFwdWalk src dst u u γ) :
    ∃ (m : ℕ) (c : Fin (m + 1) → Fin K),
      m + 1 = γ.length ∧
      (∀ k : Fin (m + 1), dst (c k) = src (c (k + 1))) ∧
      ∀ (w : Fin K → ℝ), ∑ k : Fin (m + 1), w (c k) = dirWalkSum w γ := by
  let m := γ.length - 1
  have hm : m + 1 = γ.length := Nat.sub_add_cancel (List.length_pos_of_ne_nil hne)
  let c : Fin (m + 1) → Fin K := fun k => γ[k.1]'(by omega)
  have hget_src : ∀ (i : ℕ) (hi : i < γ.length),
      src (γ[i]'hi) = (walkVertices dst u γ)[i]'(by rw [walkVertices_length]; omega) := by
    intro i hi
    have hs := isFwdWalk_take_drop γ h i hi.le
    rw [List.drop_eq_getElem_cons hi] at hs; exact hs.2.1
  have hlast_v :
      (walkVertices dst u γ)[γ.length]'(by rw [walkVertices_length]; omega) = u := by
    have hs := isFwdWalk_take_drop γ h γ.length le_rfl
    rw [List.drop_length] at hs; exact hs.2
  have hfirst_v :
      (walkVertices dst u γ)[0]'(by rw [walkVertices_length]; omega) = u := by
    cases γ with | nil => exact (hne rfl).elim | cons _ _ => rfl
  refine ⟨m, c, hm, ?_, ?_⟩
  · intro k
    have hk_lt : k.1 < γ.length := by have := k.isLt; omega
    have hk1_lt : (k + 1).1 < γ.length := by have := (k + 1).isLt; omega
    dsimp only [c]
    rw [← getElem_walkVertices_succ dst γ u k.1 hk_lt, hget_src (k + 1).1 hk1_lt]
    by_cases hlt : k.1 + 1 < m + 1
    · have hval : (k + 1).1 = k.1 + 1 := by
        rw [Fin.val_add_one]; split_ifs with hmax
        · have : k.1 = m := by rw [hmax]; exact Fin.val_last m
          omega
        · rfl
      simp only [hval]
    · have hk_eq : k.1 = m := by omega
      have hval : (k + 1).1 = 0 := by
        rw [Fin.val_add_one]; split_ifs with hmax
        · rfl
        · exfalso; exact hmax (Fin.ext hk_eq)
      have hlen_eq : k.1 + 1 = γ.length := by omega
      simp only [hval, hfirst_v, hlen_eq]; exact hlast_v
  · intro w
    have hfn : List.ofFn (fun k : Fin (m + 1) => w (c k)) = γ.map w :=
      List.ext_getElem (by simp [hm]) fun _ _ _ => by simp only [List.getElem_ofFn, List.getElem_map, c]
    rw [← List.sum_ofFn, hfn]; rfl

private theorem closed_walk_of_fin_cycle {n K : ℕ} {src dst : Fin K → Fin n}
    (m : ℕ) (c : Fin (m + 1) → Fin K) (hlink : ∀ k : Fin (m + 1), dst (c k) = src (c (k + 1))) :
    IsFwdWalk src dst (src (c 0)) (src (c 0)) (List.ofFn c) ∧
      (List.ofFn c).length = m + 1 ∧
      ∀ (w : Fin K → ℝ), dirWalkSum w (List.ofFn c) = ∑ k : Fin (m + 1), w (c k) := by
  have hwalk_seg : ∀ (j : ℕ) (hj : j ≤ m + 1),
      let v_end := if h : j < m + 1 then src (c ⟨j, h⟩) else src (c 0)
      IsFwdWalk src dst (src (c 0)) v_end ((List.ofFn c).take j) := by
    intro j hj
    induction j with
    | zero => simp [IsFwdWalk]
    | succ j ih =>
        have hj_lt : j < m + 1 := Nat.lt_of_succ_le hj
        have hih := ih hj_lt.le
        simp only [hj_lt, ↓reduceDIte] at hih
        rw [List.take_succ_eq_append_getElem (by rw [List.length_ofFn]; omega), List.getElem_ofFn]
        refine isFwdWalk_append hih ⟨rfl, ?_⟩
        by_cases hj1 : j + 1 < m + 1
        · simp only [hj1, ↓reduceDIte]
          have hadd : (⟨j, hj_lt⟩ : Fin (m + 1)) + 1 = ⟨j + 1, hj1⟩ := by
            ext; rw [Fin.val_add_one]; split_ifs with hmax
            · have : j = m := congrArg Fin.val hmax; omega
            · rfl
          exact hadd ▸ hlink ⟨j, hj_lt⟩
        · simp only [hj1, ↓reduceDIte]
          have hjm : j = m := by omega
          have hadd : (⟨j, hj_lt⟩ : Fin (m + 1)) + 1 = 0 := by
            ext; rw [Fin.val_add_one]; split_ifs with hmax
            · rfl
            · exfalso; exact hmax (Fin.ext hjm)
          exact hadd ▸ hlink ⟨j, hj_lt⟩
  have hfull := hwalk_seg (m + 1) le_rfl
  simp only [lt_irrefl, ↓reduceDIte,
    List.take_of_length_le (by simp : (List.ofFn c).length ≤ m + 1)] at hfull
  refine ⟨hfull, List.length_ofFn, fun w => ?_⟩
  rw [dirWalkSum, List.map_ofFn, List.sum_ofFn]; rfl

/-- **Strict Difference-Constraint Completeness:**
`x (dst e) - x (src e) < w e` has a solution `x : Fin n → ℝ` iff every nonempty closed forward
walk has strictly positive circulation `walkSum w (fwdWalk γ) > 0`. -/
theorem strict_diff_feasible_iff_pos_cycles {n K : ℕ} (src dst : Fin K → Fin n) (w : Fin K → ℝ) :
    (∃ x : Fin n → ℝ, ∀ e : Fin K, x (dst e) - x (src e) < w e) ↔
      ∀ (u : Fin n) (γ : List (Fin K)), γ ≠ [] →
        IsWalk (diffGraph src dst) u u (fwdWalk γ) →
        0 < walkSum w (fwdWalk γ) := by
  constructor
  · rintro ⟨x, hx⟩ u γ hne hwalk
    obtain ⟨m, c, _, hlink, hsum⟩ :=
      fin_cycle_of_nonempty_closed_walk hne ((isFwdWalk_iff_hodge_isWalk src dst u u γ).mpr hwalk)
    rw [← dirWalkSum_eq_hodge_walkSum, ← hsum]
    have hlt := Finset.sum_lt_sum_of_nonempty Finset.univ_nonempty (fun k _ => hx (c k))
    have hzero : ∑ k : Fin (m + 1), (x (dst (c k)) - x (src (c k))) = 0 := by
      simp only [hlink]
      exact sum_cycle_diff_eq_zero m (fun k => src (c k)) x
    linarith
  · intro hpos
    let CycSpace :=
      Σ m : Fin n, { c : Fin (m.1 + 1) → Fin K // ∀ k : Fin (m.1 + 1), dst (c k) = src (c (k + 1)) }
    have hcyc_pos : ∀ z : CycSpace, 0 < ∑ k : Fin (z.1.1 + 1), w (z.2.1 k) := by
      intro ⟨m, c, hlink⟩
      obtain ⟨hwalk, hlen, hsum⟩ := closed_walk_of_fin_cycle m.1 c hlink
      have hne : List.ofFn c ≠ [] := fun hnil => by rw [hnil] at hlen; simp at hlen
      have h := hpos (src (c 0)) (List.ofFn c) hne ((isFwdWalk_iff_hodge_isWalk src dst _ _ _).mp hwalk)
      rwa [← dirWalkSum_eq_hodge_walkSum, hsum] at h
    obtain ⟨δ, hδ_pos, hδ_bound⟩ :
        ∃ δ : ℝ, 0 < δ ∧
          ∀ z : CycSpace, ((z.1.1 + 1 : ℕ) : ℝ) * δ ≤ ∑ k : Fin (z.1.1 + 1), w (z.2.1 k) := by
      by_cases hne : (Finset.univ : Finset CycSpace).Nonempty
      · let avg : CycSpace → ℝ := fun z => (∑ k : Fin (z.1.1 + 1), w (z.2.1 k)) / ((z.1.1 + 1 : ℕ) : ℝ)
        let M := Finset.univ.inf' hne avg
        have hM_pos : 0 < M :=
          (Finset.lt_inf'_iff hne).mpr fun z _ => div_pos (hcyc_pos z) (Nat.cast_pos.mpr (Nat.succ_pos _))
        refine ⟨M / 2, half_pos hM_pos, fun z => ?_⟩
        have hL_pos : (0 : ℝ) < ((z.1.1 + 1 : ℕ) : ℝ) := Nat.cast_pos.mpr (Nat.succ_pos _)
        have hmul := (le_div_iff₀ hL_pos).mp (Finset.inf'_le avg (Finset.mem_univ z))
        nlinarith
      · exact ⟨1, zero_lt_one, fun z => (hne ⟨z, Finset.mem_univ z⟩).elim⟩
    let w' : Fin K → ℝ := fun e => w e - δ
    have hnonneg_bounded : ∀ (p : Fin n) (c : List (Fin K)),
        0 < c.length → c.length ≤ n → IsFwdWalk src dst p p c → 0 ≤ dirWalkSum w' c := by
      intro p γ hc_pos hc_le hfwd
      obtain ⟨m, c, hm, hlink, hsum⟩ :=
        fin_cycle_of_nonempty_closed_walk (List.ne_nil_of_length_pos hc_pos) hfwd
      have hbd := hδ_bound ⟨⟨m, by omega⟩, ⟨c, hlink⟩⟩
      rw [← hsum w']
      simp only [w', Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
        nsmul_eq_mul]
      linarith
    refine ⟨bfIter src dst w' n, fun e => ?_⟩
    have hle := bellmanFord_potential src dst w' hnonneg_bounded e
    dsimp only [w'] at hle; linarith

noncomputable def batchEdgeCard {E T : ℕ} (S : Fin T → Finset (Fin E)) : ℕ :=
  Fintype.card (BatchConstraint S)

noncomputable def batchEdgeEquiv {E T : ℕ} (S : Fin T → Finset (Fin E)) :
    Fin (batchEdgeCard S) ≃ BatchConstraint S :=
  (Fintype.equivFin (BatchConstraint S)).symm

noncomputable def batchSrc {E T : ℕ} (S : Fin T → Finset (Fin E)) (k : Fin (batchEdgeCard S)) : Fin E :=
  (batchEdgeEquiv S k).1.2.1

noncomputable def batchDst {E T : ℕ} (S : Fin T → Finset (Fin E)) (k : Fin (batchEdgeCard S)) : Fin E :=
  (batchEdgeEquiv S k).1.2.2

noncomputable def batchTok {E T : ℕ} (S : Fin T → Finset (Fin E)) (k : Fin (batchEdgeCard S)) : Fin T :=
  (batchEdgeEquiv S k).1.1

noncomputable def batchGap {E T : ℕ} (W : Fin E → V) (X : Fin T → V)
    (S : Fin T → Finset (Fin E)) (k : Fin (batchEdgeCard S)) : ℝ :=
  inner ℝ (W (batchSrc S k) - W (batchDst S k)) (X (batchTok S k))

/-- **Exact `BatchBiasPolyhedron` Completeness (Walk Form).** -/
theorem batchBiasPolyhedron_nonempty_iff_pos_hodge_cycles {E T : ℕ} (W : Fin E → V)
    (X : Fin T → V) (S : Fin T → Finset (Fin E)) :
    (BatchBiasPolyhedron W X S).Nonempty ↔
      ∀ (u : Fin E) (γ : List (Fin (batchEdgeCard S))), γ ≠ [] →
        IsWalk (diffGraph (batchSrc S) (batchDst S)) u u (fwdWalk γ) →
        0 < walkSum (batchGap W X S) (fwdWalk γ) := by
  have hmem_iff : ∀ b : Fin E → ℝ,
      b ∈ BatchBiasPolyhedron W X S ↔
        ∀ k : Fin (batchEdgeCard S), b (batchDst S k) - b (batchSrc S k) < batchGap W X S k := by
    intro b
    rw [mem_batchBiasPolyhedron_iff_diff_lt]
    exact ⟨fun hb k => hb (batchTok S k) (batchSrc S k) (batchEdgeEquiv S k).2.1
        (batchDst S k) (batchEdgeEquiv S k).2.2,
      fun hk t i hi j hj => by
        simpa [batchSrc, batchDst, batchTok, batchGap] using
          hk ((batchEdgeEquiv S).symm ⟨(t, i, j), ⟨hi, hj⟩⟩)⟩
  exact (exists_congr hmem_iff).trans
    (strict_diff_feasible_iff_pos_cycles (batchSrc S) (batchDst S) (batchGap W X S))

/-- **Exact `BatchBiasPolyhedron` Completeness (Explicit Cycle Form).** -/
theorem batchBiasPolyhedron_nonempty_iff_pos_fin_cycles {E T : ℕ} (W : Fin E → V)
    (X : Fin T → V) (S : Fin T → Finset (Fin E)) :
    (BatchBiasPolyhedron W X S).Nonempty ↔
      ∀ (m : ℕ) (v : Fin (m + 1) → Fin E) (t : Fin (m + 1) → Fin T),
        (∀ k : Fin (m + 1), v k ∈ S (t k)) →
        (∀ k : Fin (m + 1), v (k + 1) ∉ S (t k)) →
        0 < ∑ k : Fin (m + 1), inner ℝ (W (v k) - W (v (k + 1))) (X (t k)) := by
  constructor
  · rintro ⟨b, hb⟩ m v t hin hout
    by_contra hle
    have hempty := batchBiasPolyhedron_empty_of_nonpos_cycle m W X S v t hin hout (not_lt.mp hle)
    rw [hempty] at hb; exact hb
  · intro hall
    rw [batchBiasPolyhedron_nonempty_iff_pos_hodge_cycles]
    intro u γ hne hwalk
    obtain ⟨m, c, _, hlink, hsum⟩ :=
      fin_cycle_of_nonempty_closed_walk hne
        ((isFwdWalk_iff_hodge_isWalk (batchSrc S) (batchDst S) u u γ).mpr hwalk)
    have hpos := hall m (fun k => batchSrc S (c k)) (fun k => batchTok S (c k))
      (fun k => (batchEdgeEquiv S (c k)).2.1)
      (fun k => by rw [← hlink k]; exact (batchEdgeEquiv S (c k)).2.2)
    have hsum_eq : ∑ k : Fin (m + 1), batchGap W X S (c k) =
        ∑ k : Fin (m + 1), inner ℝ (W (batchSrc S (c k)) - W (batchSrc S (c (k + 1)))) (X (batchTok S (c k))) :=
      Finset.sum_congr rfl fun k _ => by simp only [batchGap, hlink k]
    rw [← dirWalkSum_eq_hodge_walkSum, ← hsum, hsum_eq]; exact hpos

/-- **Exact `BatchBiasPolyhedron` Completeness (Farkas Circulation Form).** -/
theorem batchBiasPolyhedron_empty_iff_farkas_circulation {E T : ℕ} (W : Fin E → V)
    (X : Fin T → V) (S : Fin T → Finset (Fin E)) :
    BatchBiasPolyhedron W X S = ∅ ↔
      ∃ lam : Fin (batchEdgeCard S) → ℝ,
        (∀ k : Fin (batchEdgeCard S), 0 ≤ lam k) ∧
        0 < ∑ k : Fin (batchEdgeCard S), lam k ∧
        Matrix.vecMul lam (diffIncidenceMatrix (batchSrc S) (batchDst S)) = 0 ∧
        lam ⬝ᵥ batchGap W X S ≤ 0 := by
  constructor
  · intro hempty
    have hnot : ¬ (BatchBiasPolyhedron W X S).Nonempty := by
      rw [hempty]; exact Set.not_nonempty_empty
    rw [batchBiasPolyhedron_nonempty_iff_pos_hodge_cycles] at hnot
    by_contra hno
    apply hnot
    intro u γ hne hwalk
    by_contra hle
    have hfwd := (isFwdWalk_iff_hodge_isWalk (batchSrc S) (batchDst S) u u γ).mpr hwalk
    exact hno ⟨walkMultiplicity γ, walkMultiplicity_nonneg γ,
      by rw [walkMultiplicity_sum_eq_length]; exact Nat.cast_pos.mpr (List.length_pos_of_ne_nil hne),
      walkMultiplicity_closed_left_null (batchSrc S) (batchDst S) hfwd,
      by rw [walkMultiplicity_dot, dirWalkSum_eq_hodge_walkSum]; exact not_lt.mp hle⟩
  · rintro ⟨lam, hpos, hsum_pos, hker, hnonpos⟩
    exact batchBiasPolyhedron_empty_of_farkas_circulation
      (batchEdgeCard S) E W X S (batchSrc S) (batchDst S) (batchTok S) lam
      (fun k => (batchEdgeEquiv S k).2.1) (fun k => (batchEdgeEquiv S k).2.2)
      hpos hsum_pos hker hnonpos

end TopKBatchBiasCompleteness

/-! ## 10. Zero-Imprecision Galois Rank Transfer -/

section GaloisRankTransfer

/-- A directed monotone upper-bound constraint over an arbitrary ordered carrier `α`. -/
structure GenMonotoneEdge (n : ℕ) (α : Type*) [Preorder α] where
  src : Fin n
  dst : Fin n
  cap : α → α
  mono : Monotone cap

def SatisfiesGen {n : ℕ} {α : Type*} [Preorder α] (e : GenMonotoneEdge n α) (x : Fin n → α) : Prop :=
  x e.dst ≤ e.cap (x e.src)

def SatisfiesAllGen {n : ℕ} {α : Type*} [Preorder α] (E : List (GenMonotoneEdge n α))
    (x : Fin n → α) : Prop :=
  ∀ e ∈ E, SatisfiesGen e x

def FeasibleGen {n : ℕ} {α : Type*} [Preorder α] (E : List (GenMonotoneEdge n α))
    (lo hi x : Fin n → α) : Prop :=
  (∀ i : Fin n, lo i ≤ x i) ∧ (∀ i : Fin n, x i ≤ hi i) ∧ SatisfiesAllGen E x

def IsGreatestGen {n : ℕ} {α : Type*} [Preorder α] (E : List (GenMonotoneEdge n α))
    (lo hi x : Fin n → α) : Prop :=
  FeasibleGen E lo hi x ∧ ∀ y : Fin n → α, FeasibleGen E lo hi y → ∀ i : Fin n, y i ≤ x i

def transferEdge {n : ℕ} {F I : Type*} [Preorder F] [Preorder I]
    (rank : F ≃o I) (e : GenMonotoneEdge n F) : GenMonotoneEdge n I where
  src := e.src
  dst := e.dst
  cap := fun z => rank (e.cap (rank.symm z))
  mono := fun _ _ h => rank.monotone (e.mono (rank.symm.monotone h))

theorem satisfiesGen_transferEdge_iff {n : ℕ} {F I : Type*} [Preorder F] [Preorder I]
    (rank : F ≃o I) (e : GenMonotoneEdge n F) (x : Fin n → F) :
    SatisfiesGen (transferEdge rank e) (rank ∘ x) ↔ SatisfiesGen e x := by
  simp [SatisfiesGen, transferEdge]

theorem satisfiesAllGen_transfer_iff {n : ℕ} {F I : Type*} [Preorder F] [Preorder I]
    (rank : F ≃o I) (E : List (GenMonotoneEdge n F)) (x : Fin n → F) :
    SatisfiesAllGen (E.map (transferEdge rank)) (rank ∘ x) ↔ SatisfiesAllGen E x := by
  constructor
  · intro h e he
    exact (satisfiesGen_transferEdge_iff rank e x).mp
      (h (transferEdge rank e) (List.mem_map.mpr ⟨e, he, rfl⟩))
  · intro h e' he'
    rcases List.mem_map.mp he' with ⟨e, he, rfl⟩
    exact (satisfiesGen_transferEdge_iff rank e x).mpr (h e he)

theorem feasibleGen_transfer_iff {n : ℕ} {F I : Type*} [Preorder F] [Preorder I]
    (rank : F ≃o I) (E : List (GenMonotoneEdge n F)) (lo hi x : Fin n → F) :
    FeasibleGen (E.map (transferEdge rank)) (rank ∘ lo) (rank ∘ hi) (rank ∘ x) ↔
      FeasibleGen E lo hi x := by
  simp only [FeasibleGen, Function.comp_apply, rank.le_iff_le, satisfiesAllGen_transfer_iff]

theorem exists_feasibleGen_transfer_iff {n : ℕ} {F I : Type*} [Preorder F] [Preorder I]
    (rank : F ≃o I) (E : List (GenMonotoneEdge n F)) (lo hi : Fin n → F) :
    (∃ x : Fin n → F, FeasibleGen E lo hi x) ↔
      ∃ r : Fin n → I, FeasibleGen (E.map (transferEdge rank)) (rank ∘ lo) (rank ∘ hi) r := by
  constructor
  · rintro ⟨x, hx⟩
    exact ⟨rank ∘ x, (feasibleGen_transfer_iff rank E lo hi x).mpr hx⟩
  · rintro ⟨r, hr⟩
    refine ⟨rank.symm ∘ r, (feasibleGen_transfer_iff rank E lo hi (rank.symm ∘ r)).mp ?_⟩
    have hcomp : rank ∘ (rank.symm ∘ r) = r := by funext i; simp
    simpa [hcomp] using hr

theorem isGreatestGen_transfer_iff {n : ℕ} {F I : Type*} [Preorder F] [Preorder I]
    (rank : F ≃o I) (E : List (GenMonotoneEdge n F)) (lo hi x : Fin n → F) :
    IsGreatestGen E lo hi x ↔
      IsGreatestGen (E.map (transferEdge rank)) (rank ∘ lo) (rank ∘ hi) (rank ∘ x) := by
  constructor
  · rintro ⟨hx, hmax⟩
    refine ⟨(feasibleGen_transfer_iff rank E lo hi x).mpr hx, fun r hr i => ?_⟩
    have hcomp : rank ∘ (rank.symm ∘ r) = r := by funext j; simp
    have hfeas : FeasibleGen E lo hi (rank.symm ∘ r) :=
      (feasibleGen_transfer_iff rank E lo hi (rank.symm ∘ r)).mp (by simpa [hcomp] using hr)
    have hle' := rank.monotone (hmax (rank.symm ∘ r) hfeas i)
    simpa using hle'
  · rintro ⟨hr, hmax⟩
    refine ⟨(feasibleGen_transfer_iff rank E lo hi x).mp hr, fun y hy i => ?_⟩
    exact (rank.le_iff_le).mp (hmax (rank ∘ y) ((feasibleGen_transfer_iff rank E lo hi y).mpr hy) i)

theorem galois_cap_monotone {I : Type*} [Preorder I] {val : I → ℝ} {floorRank : ℝ → I}
    (hgc : GaloisConnection val floorRank) {f : ℝ → ℝ} (hf : Monotone f) :
    Monotone (fun k : I => floorRank (f (val k))) :=
  fun _ _ h => hgc.monotone_u (hf (hgc.monotone_l h))

/-- **Zero-Imprecision Galois Equivalence:** on every grid point `r : Fin n → I`, the discretized
rank inequality `r dst ≤ floorRank (f (val (r src)))` is exact relative to `val (r dst) ≤ f (val (r src))`. -/
theorem galois_zero_imprecision_iff {n : ℕ} {I : Type*} [Preorder I] {val : I → ℝ}
    {floorRank : ℝ → I} (hgc : GaloisConnection val floorRank) (src dst : Fin n)
    (f : ℝ → ℝ) (r : Fin n → I) :
    val (r dst) ≤ f (val (r src)) ↔ r dst ≤ floorRank (f (val (r src))) :=
  hgc (r dst) (f (val (r src)))

def galoisEdgeList {n K : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (src dst : Fin K → Fin n)
    (f : Fin K → ℝ → ℝ) (hf : ∀ k : Fin K, Monotone (f k)) : List (MonotoneEdge n) :=
  (List.finRange K).map (fun k =>
    ⟨src k, dst k, fun z => floorRank (f k (val z)), galois_cap_monotone hgc (hf k)⟩)

/-- **Exact Real-to-Lattice Feasibility Transfer.** -/
theorem galois_real_feasible_iff_lattice_feasible {n K : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (hstrict : StrictMono val)
    (src dst : Fin K → Fin n) (f : Fin K → ℝ → ℝ) (hf : ∀ k : Fin K, Monotone (f k))
    (lo hi r : Fin n → ℤ) :
    ((∀ i : Fin n, val (lo i) ≤ val (r i)) ∧
      (∀ i : Fin n, val (r i) ≤ val (hi i)) ∧
      (∀ k : Fin K, val (r (dst k)) ≤ f k (val (r (src k))))) ↔
    Feasible (galoisEdgeList hgc src dst f hf) lo hi r := by
  have hsat_iff :
      (∀ k : Fin K, val (r (dst k)) ≤ f k (val (r (src k)))) ↔
        SatisfiesAll (galoisEdgeList hgc src dst f hf) r := by
    constructor
    · intro h e he
      rcases List.mem_map.mp he with ⟨k, _, rfl⟩
      exact (galois_zero_imprecision_iff hgc (src k) (dst k) (f k) r).mp (h k)
    · intro h k
      have hmem :
          (⟨src k, dst k, fun z => floorRank (f k (val z)), galois_cap_monotone hgc (hf k)⟩ :
            MonotoneEdge n) ∈ galoisEdgeList hgc src dst f hf :=
        List.mem_map.mpr ⟨k, List.mem_finRange k, rfl⟩
      exact (galois_zero_imprecision_iff hgc (src k) (dst k) (f k) r).mpr (h _ hmem)
  simp only [Feasible, LeVec, hstrict.le_iff_le, hsat_iff]

/-- **Exact Greatest-Solution Galois Transfer.** -/
theorem galois_greatest_real_iff_greatest_lattice {n K : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (hstrict : StrictMono val)
    (src dst : Fin K → Fin n) (f : Fin K → ℝ → ℝ) (hf : ∀ k : Fin K, Monotone (f k))
    (lo hi r : Fin n → ℤ) :
    (((∀ i, val (lo i) ≤ val (r i)) ∧ (∀ i, val (r i) ≤ val (hi i)) ∧
        (∀ k, val (r (dst k)) ≤ f k (val (r (src k))))) ∧
      ∀ y : Fin n → ℤ,
        ((∀ i, val (lo i) ≤ val (y i)) ∧ (∀ i, val (y i) ≤ val (hi i)) ∧
          (∀ k, val (y (dst k)) ≤ f k (val (y (src k))))) →
        ∀ i, val (y i) ≤ val (r i)) ↔
    (Feasible (galoisEdgeList hgc src dst f hf) lo hi r ∧
      ∀ y : Fin n → ℤ, Feasible (galoisEdgeList hgc src dst f hf) lo hi y → LeVec y r) := by
  have hiff := galois_real_feasible_iff_lattice_feasible hgc hstrict src dst f hf lo hi
  constructor
  · rintro ⟨hr, hmax⟩
    exact ⟨(hiff r).mp hr, fun y hy i => hstrict.le_iff_le.mp (hmax y ((hiff y).mpr hy) i)⟩
  · rintro ⟨hr, hmax⟩
    exact ⟨(hiff r).mpr hr, fun y hy i => hstrict.le_iff_le.mpr (hmax y ((hiff y).mp hy) i)⟩

/-- **End-to-End Zero-Imprecision Finite-Step Decision Theorem.** -/
theorem galois_box_dichotomy_complete {n K : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (hstrict : StrictMono val)
    (src dst : Fin K → Fin n) (f : Fin K → ℝ → ℝ) (hf : ∀ k : Fin K, Monotone (f k))
    (lo hi : Fin n → ℤ) :
    (∃ r : Fin n → ℤ,
      (∀ i : Fin n, val (lo i) ≤ val (r i)) ∧
      (∀ i : Fin n, val (r i) ≤ val (hi i)) ∧
      (∀ k : Fin K, val (r (dst k)) ≤ f k (val (r (src k))))) ↔
    LeVec lo (((stepAll (galoisEdgeList hgc src dst f hf))^[boxPotential lo hi + 1]) hi) := by
  calc (∃ r : Fin n → ℤ,
        (∀ i : Fin n, val (lo i) ≤ val (r i)) ∧
        (∀ i : Fin n, val (r i) ≤ val (hi i)) ∧
        (∀ k : Fin K, val (r (dst k)) ≤ f k (val (r (src k)))))
      ↔ ∃ r : Fin n → ℤ, Feasible (galoisEdgeList hgc src dst f hf) lo hi r :=
        exists_congr (fun r => galois_real_feasible_iff_lattice_feasible hgc hstrict src dst f hf lo hi r)
    _ ↔ LeVec lo (((stepAll (galoisEdgeList hgc src dst f hf))^[boxPotential lo hi + 1]) hi) :=
        feasible_iff_iterate_ge_lo (galoisEdgeList hgc src dst f hf) lo hi

end GaloisRankTransfer

end StandaloneProofs.DiscreteHodgeAndTransport.DobrushinMarkovContractionAndHodgeRankCollapse
