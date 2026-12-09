import Mathlib

/-!
# Slice-to-Global Decision Lifting, Hyperboloid Boundary Algebra, 2-D Quotient Collapse & Cover-Nerve Sheaf Gluing

Self-contained Lean 4 (`import Mathlib` only, `0 sorry`, standard axioms
`[Classical.choice, Quot.sound, propext]`) formalization uniting five connected pillars of
decision-region topology, normalized linear readouts, behavioral quotient collapse, and
cellular-sheaf gluing on certified covers:

1. **Part I — Decision Regions, Normalized Hyperboloid Readouts & Unconditional Slice-to-Global Lifting:**
   - Substrate-agnostic decision-region primitives (`DecisionRegion`, `LabelOccurs`,
     `BoundaryAdjacent`, `RegionJoined`, `separation_wall_disconnection`,
     `not_convex_region_of_disconnected`).
   - Exact unconditional lifting from any low-dimensional affine or continuous slice to ambient
     space `E`: non-convexity (`slice_nonconvex_lifts_global`), constructive segment flips
     (`slice_midpoint_flip_lifts_global`), label occurrence (`slice_labelOccurs_lifts_global`),
     boundary adjacency (`slice_boundaryAdjacent_lifts_global`), intra-region path-connectedness
     (`slice_regionJoined_lifts_global`), and 4-corner 2-face interaction curl floors (`L² ≥ R²/4`
     and `L∞ ≥ |R|/4` against every global affine functional via
     `slice_twoFaceCurl_global_affine_floors`).
   - Principal 2-D plane `span{w / ‖w‖, u}` exact invariance for normalized linear readouts
     (`principalPlane_prenormRead_eq`) and all two-sheeted hyperboloid geometric invariants
     (`apexRadius`, `vertexCurvature`, `asymptoticCosine`, `apexPoint`, `sheetPoint` via
     `principalPlane_hyperboloid_invariants_exact_match`).

2. **Part II — Sharp Converse: 3-D Parabolic Arch Disconnection Non-Lifting Counterexample:**
   - Exhibits the explicit predicate `archClassifier (x, y, z) := decide (0 < x² + z - 1/2)` on
     `ℝ³` whose `z = 0` slice is strictly disconnected across `x = 0` (`arch_slice_disconnected`),
     yet whose ambient 3-D positive region is globally path-connected via the explicit parabolic
     arch `(2s - 1, 0, 4s(1 - s))` (`arch_ambient_connected`, `slice_disconnection_does_not_lift`),
     proving that slice disconnection does not lift to ambient space without a codimension-1 wall.

3. **Part III — Normalized Hyperboloid Boundary Algebra & Radial Scaling Injectivity:**
   - Exact hyperboloid eccentricity `kappa`, critical radius `critRadius`, signed threshold
     `critThreshold`, and the exact decision equivalence `score_gt_iff_critThreshold` (lifted to
     arbitrary real inner-product spaces in `read_gt_iff_critThreshold`).
   - Bridge `apexRadius_eq_critRadius_zero` identifying the hyperboloid vertex radius of Part I
     with `critRadius` at `s = 0, c = 0`.
   - Strict global saturation bound `abs_read_sub_bias_lt`, unbiased scale invariance
     `read_gt_bias_iff`, radial scaling injectivity `sqrt_scale_diff_inj`, and coordinate
     equivalence `dot_perpNorm_eq_iff_dot_normSq_eq`.

4. **Part IV — Exact 2-D Behavioral Quotient Collapse & Ball-Certificate Descent:**
   - Self-contained deterministic transition systems and terminal behavioral quotient
     (`DeterministicSystem`, `FutureEquivalent`, `BehavioralState`,
     `behavioral_terminal_effective_quotient`).
   - Under slice-preserving affine-radial generators `x ↦ λ • x + α • e` (`λ > 0`) in the active
     biased regime `0 < |c - b| < A √D`, two states are future-equivalent if and only if their
     2-D cylindrical coordinates `(⟨e, x⟩, ‖x_⊥‖)`—equivalently `(⟨e, x⟩, ‖x‖²)`—coincide
     (`slice_futureEquivalent_iff_coords`, `slice_futureEquivalent_iff_dot_normSq`), proving 1-D
     projection insufficiency (`slice_1D_sufficiency_failure`) and yielding the canonical bijection
     `slice_behavioral_equiv_2d : BehavioralState ≃ SliceCoord`.
   - Exact invariance and well-defined quotient descent of Euclidean ball threshold certificates
     (`slice_futureEquivalent_ball_threshold_iff`, `slice_futureEquivalent_ball_strict_threshold_iff`,
     `quotientBallCertified`, `quotientBallCertified_mk_iff_envelope`).

5. **Part V — Cover-Nerve `H⁰`/`H¹` Cellular Sheaf Gluing, Hodge Floors & Low-Rank Edit Survival:**
   - Overlap graph `coverGraph` of any certified ball-cover nerve `CoverOverlapNerve`, equipped
     with any finite-dimensional real linear-restriction `CellularSheaf`.
   - Global consistent sections `= H⁰` (`coverSheaf_H0_iff_global_consistent`), vanishing gluing
     obstruction `dim H¹ = 0 ↔` every mismatch glues (`coverSheaf_H1_zero_iff_all_gluing_exact`),
     nonzero `[ω] ∈ H¹` forcing strictly positive irreducible harmonic `L²` energy
     (`coverSheaf_nonzero_H1_harmonic_energy_floor`), abelian Čech gluing equivalences and coupled
     `L²` + `L∞` cycle-residue floors (`coverSheaf_abelian_gluing_iff`,
     `coverSheaf_abelian_cycle_l2_linf_floors`), obstruction survival under every low-rank
     restriction edit `rank(Δδ₀) < dim H¹` (`coverSheaf_obstruction_survives_low_rank_edit`), and
     the Euler–Poincaré topological budget (`coverSheaf_euler_poincare`).

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Decision-Region Topology of Neural Networks:**
  - Gregory Naitzat, Andrey Zhitnikov, and Lek-Heng Lim (2020), *"Topology of Deep Neural
    Networks"*, *Journal of Machine Learning Research* 21(184), pp. 1–40 (`arXiv:2004.06093`).
  - J. Elisenda Grigsby and Kathryn Lindsey (2022), *"On transversality of bent hyperplane
    arrangements and the topological expressiveness of ReLU neural networks"*, *SIAM Journal on
    Applied Algebra and Geometry* 6(2), pp. 216–242 (`arXiv:2008.09052`).
- **Cellular Sheaf Hodge Theory & Graph Cohomology:**
  - Beno Eckmann (1944), *"Harmonische Funktionen und Randwertaufgaben in einem Komplex"*,
    *Commentarii Mathematici Helvetici* 17, pp. 240–255.
  - Xiaoye Jiang, Lek-Heng Lim, Yuan Yao, and Yinyu Ye (2011), *"Statistical ranking and
    combinatorial Hodge theory"*, *Mathematical Programming* 127(1), pp. 203–244.
  - Jakob Hansen and Robert Ghrist (2019), *"Toward a Spectral Theory of Cellular Sheaves"*,
    *Journal of Applied and Computational Topology* 3, pp. 315–358 (`arXiv:1808.01513`).
  - Lek-Heng Lim (2020), *"Hodge Laplacians on Graphs"*, *SIAM Review* 62(3), pp. 685–715.
- **Behavioral Equivalence & Minimal Deterministic Quotients:**
  - Edward F. Moore (1956), *"Gedanken-experiments on sequential machines"*, in *Automata
    Studies*, Princeton University Press, pp. 129–153.
  - John Myhill (1957) and Anil Nerode (1958) — minimal finite-state congruences; Jan J. M. M.
    Rutten (2000), *"Universal coalgebra: a theory of systems"*, *Theoretical Computer Science*
    249(1), pp. 3–80.
- **Exact Contribution Beyond Prior Art:**
  - Unifies unconditional slice-to-global lifting laws (including exact principal-plane hyperboloid
    matching and 4-corner affine curl floors) with a sharp 3-D parabolic-arch counterexample to
    slice-disconnection lifting, proves exact 2-D behavioral quotient collapse for biased normalized
    linear readouts under radial-shift generators with ball-certificate descent, and links
    certified ball-cover overlap nerves to cellular sheaf `H⁰`/`H¹` Hodge floors and rank-bounded
    restriction-edit survival in one self-contained Lean 4 module.

## Scope & Non-Claims

- **Part I–II (Slice Lifting & 3-D Arch Converse):** Affine lifting laws hold for arbitrary real
  vector/topological/inner-product spaces and arbitrary classifiers `D : E → L`; topological lifting
  (`slice_boundaryAdjacent_lifts_global`, `slice_regionJoined_lifts_global`) holds for any
  continuous map `ι`. As `slice_disconnection_does_not_lift` proves, observing disconnection on a
  low-dimensional slice does NOT certify ambient disconnection without an ambient codimension-1
  separation wall.
- **Part III–IV (Hyperboloid Algebra & 2-D Behavioral Quotient):** The exact hyperboloid decision
  law (`score_gt_iff_critThreshold`, `read_gt_iff_critThreshold`) and exact 2-D behavioral collapse
  (`slice_futureEquivalent_iff_coords`, `slice_behavioral_equiv_2d`) hold strictly in the active
  biased regime `D > 0`, `eps > 0`, `A > 0`, `0 < |c - b| < A √D` under the orthogonal-invariant
  slice generator family `x ↦ λ • x + α • e` (`λ > 0`). In the unbiased case `c = b` the readout
  collapses to a 1-D half-space (`read_gt_bias_iff`), and in the saturated regime `A √D ≤ |c - b|`
  the decision is globally constant (`abs_read_sub_bias_lt`). Ball-certificate descent requires a
  perpendicular unit witness `u ⊥ e` (`dim E ≥ 2`) and certifies enclosing Euclidean balls without
  claiming reachability from a specific upstream neural architecture.
- **Part V (Cover-Nerve Cellular Sheaf Gluing):** Applies to finite certified ball-cover overlap
  graphs with finite-dimensional real Euclidean stalks and linear restriction maps; does not
  formalize nonlinear sheaf morphisms, infinite covers, or higher-degree (`k ≥ 2`) cohomology.
-/

set_option autoImplicit false

namespace StandaloneProofs.SheafDescentAndTopology.SliceDecisionLiftingAndHyperboloidGluing

open scoped BigOperators
open Finset

/-! ## Part I: Decision Regions, Normalized Hyperboloid Readouts & Unconditional Slice-to-Global Lifting -/

section DecisionRegionCore

variable {X L : Type*} [TopologicalSpace X]

/-- Decision region `C_y = {x : X | D x = y}` of a classifier `D : X → L`. -/
def DecisionRegion (D : X → L) (y : L) : Set X :=
  {x : X | D x = y}

/-- Whether label `y` is realized at some point of `X`. -/
def LabelOccurs (D : X → L) (y : L) : Prop :=
  (DecisionRegion D y).Nonempty

/-- Boundary adjacency nerve edge between labels `y₁` and `y₂`: their closed decision regions meet
(`closure C_{y₁} ∩ closure C_{y₂} ≠ ∅`). -/
def BoundaryAdjacent (D : X → L) (y₁ y₂ : L) : Prop :=
  (closure (DecisionRegion D y₁) ∩ closure (DecisionRegion D y₂)).Nonempty

/-- Intra-region path-connectedness predicate: `x₁` and `x₂` are joined by a continuous path lying
entirely inside `DecisionRegion D y`. -/
def RegionJoined (D : X → L) (y : L) (x₁ x₂ : X) : Prop :=
  JoinedIn (DecisionRegion D y) x₁ x₂

theorem isPathConnected_decisionRegion_iff (D : X → L) (y : L) :
    IsPathConnected (DecisionRegion D y) ↔
      LabelOccurs D y ∧ ∀ x₁ ∈ DecisionRegion D y, ∀ x₂ ∈ DecisionRegion D y,
        RegionJoined D y x₁ x₂ := by
  constructor
  · rintro ⟨x₀, hx₀, hall⟩
    exact ⟨⟨x₀, hx₀⟩, fun x₁ hx₁ x₂ hx₂ => (hall hx₁).symm.trans (hall hx₂)⟩
  · rintro ⟨⟨x₀, hx₀⟩, hall⟩
    exact ⟨x₀, hx₀, fun x hx => hall x₀ hx₀ x hx⟩

/-- **Intermediate-Value Separation-Wall Disconnection Theorem:**
If a continuous scalar functional `φ : X → ℝ` strictly separates `x₁` and `x₂` (`φ x₁ < t < φ x₂`)
and the level wall `{x | φ x = t}` contains no point of `DecisionRegion D y`, then `x₁` and `x₂`
cannot be joined by any continuous path inside `DecisionRegion D y`. -/
theorem separation_wall_disconnection (D : X → L) (y : L) (φ : X → ℝ) (hφ : Continuous φ)
    (t : ℝ) {x₁ x₂ : X} (h1 : φ x₁ < t) (h2 : t < φ x₂)
    (hwall : ∀ x : X, φ x = t → D x ≠ y) :
    ¬ RegionJoined D y x₁ x₂ := by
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
  have hmem_cell : γ (Set.projIcc (0 : ℝ) 1 zero_le_one s) ∈ DecisionRegion D y :=
    hγ (Set.projIcc (0 : ℝ) 1 zero_le_one s)
  exact hwall (γ (Set.projIcc (0 : ℝ) 1 zero_le_one s)) hgs hmem_cell

/-- A disconnected pair in `DecisionRegion D y` certifies both non-path-connectedness and
non-convexity in any real topological vector space. -/
theorem not_convex_region_of_disconnected {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {D : E → L} {y : L} {x₁ x₂ : E}
    (hx₁ : x₁ ∈ DecisionRegion D y) (hx₂ : x₂ ∈ DecisionRegion D y)
    (hdisc : ¬ RegionJoined D y x₁ x₂) :
    ¬ IsPathConnected (DecisionRegion D y) ∧ ¬ Convex ℝ (DecisionRegion D y) := by
  have hnotpc : ¬ IsPathConnected (DecisionRegion D y) := by
    intro hpc
    exact hdisc (((isPathConnected_decisionRegion_iff D y).mp hpc).2 x₁ hx₁ x₂ hx₂)
  exact ⟨hnotpc, fun hconv => hnotpc (hconv.isPathConnected ⟨x₁, hx₁⟩)⟩

end DecisionRegionCore

/-! ### Normalized Readout & Hyperboloid Primitives -/

section NormalizedReadoutPrimitives

noncomputable section

/-- RMS/Pre-Norm normalization scale `σ(x) = √(ε + ‖x‖² / D)`. -/
def normScale {E : Type*} [NormedAddCommGroup E] (D eps : ℝ) (x : E) : ℝ :=
  Real.sqrt (eps + ‖x‖ ^ 2 / D)

/-- Pre-Norm normalized linear readout `b + ⟨w, x⟩ / √(ε + ‖x‖² / D)` on a real inner-product space. -/
def prenormRead {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps : ℝ) (w : E) (b : ℝ) (x : E) : ℝ :=
  b + inner ℝ w x / normScale D eps x

/-- Exact minimum-norm apex radius `r_min = |b| √(ε D) / √(D ‖w‖² - b²)` of the hyperboloid sheet. -/
def apexRadius {E : Type*} [NormedAddCommGroup E] (D eps : ℝ) (w : E) (b : ℝ) : ℝ :=
  |b| * Real.sqrt (eps * D) / Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)

/-- Exact unique minimum-norm apex point `x_min = -(b √(ε D) / (‖w‖ √(D ‖w‖² - b²))) • w`. -/
def apexPoint {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (D eps : ℝ) (w : E) (b : ℝ) : E :=
  (-(b * Real.sqrt (eps * D) / (‖w‖ * Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)))) • w

/-- Exact asymptotic cone half-angle cosine `cos θ = |b| / (‖w‖ √D)`. -/
def asymptoticCosine {E : Type*} [NormedAddCommGroup E] (D : ℝ) (w : E) (b : ℝ) : ℝ :=
  |b| / (‖w‖ * Real.sqrt D)

/-- Exact principal normal curvature at the vertex: `κ_vertex = |b| / √(ε D (D ‖w‖² - b²))`. -/
def vertexCurvature {E : Type*} [NormedAddCommGroup E] (D eps : ℝ) (w : E) (b : ℝ) : ℝ :=
  |b| / Real.sqrt (eps * D * (D * ‖w‖ ^ 2 - b ^ 2))

/-- Explicit meridian hyperbola parameterization along unit orthogonal direction `u ⊥ w`:
`sheetPoint D eps w b u s = -(b √(D ε + s²) / (‖w‖ √(D ‖w‖² - b²))) • w + s • u`. -/
def sheetPoint {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (D eps : ℝ) (w : E) (b : ℝ) (u : E) (s : ℝ) : E :=
  (-(b * Real.sqrt (D * eps + s ^ 2) / (‖w‖ * Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)))) • w + s • u

/-- 2-D cylindrical normalized linear score `b + A t / √(ε + (t² + s²) / D)`. -/
def sliceScore (D eps A b t s : ℝ) : ℝ :=
  b + A * t / Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)

/-- Slice circle half-chord radius `√(r² - (t - μ)²)` at axial coordinate `t`. -/
def sliceRadius (r mu t : ℝ) : ℝ := Real.sqrt (r ^ 2 - (t - mu) ^ 2)

/-- Lower admitted orthogonal norm at axial coordinate `t`. -/
def sliceLower (beta q : ℝ) : ℝ := max 0 (beta - q)

/-- Upper admitted orthogonal norm at axial coordinate `t`. -/
def sliceUpper (beta q : ℝ) : ℝ := beta + q

/-- Admissibility predicate for 2-D cylindrical projection of a ball of radius `r` centered at
`(μ, β)`. -/
def sliceAdmitted (r mu beta t s : ℝ) : Prop :=
  0 ≤ s ∧ (t - mu) ^ 2 + (s - beta) ^ 2 ≤ r ^ 2

/-- Worst-case minimizing orthogonal norm at axial coordinate `t`. -/
def sliceMinimizingNorm (beta q t : ℝ) : ℝ :=
  if 0 ≤ t then sliceUpper beta q else sliceLower beta q

/-- Exact 1-D lower envelope of `sliceScore` over the cylindrical ball slice at axial coordinate `t`. -/
def sliceEnvelope (D eps A b r mu beta t : ℝ) : ℝ :=
  sliceScore D eps A b t (sliceMinimizingNorm beta (sliceRadius r mu t) t)

/-- Normalized linear readout parameterized by amplitude `A`, bias `b`, and unit direction `e`:
`b + A ⟨e, x⟩ / √(ε + ‖x‖² / D)`. -/
def ballRead {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b : ℝ) (e x : E) : ℝ :=
  b + A * inner ℝ e x / Real.sqrt (eps + ‖x‖ ^ 2 / D)

theorem sliceRadius_sq (r mu t : ℝ) (h : (t - mu) ^ 2 ≤ r ^ 2) :
    (sliceRadius r mu t) ^ 2 = r ^ 2 - (t - mu) ^ 2 :=
  Real.sq_sqrt (sub_nonneg.mpr h)

theorem sliceRadius_nonneg (r mu t : ℝ) : 0 ≤ sliceRadius r mu t :=
  Real.sqrt_nonneg _

theorem sliceLower_nonneg (beta q : ℝ) : 0 ≤ sliceLower beta q :=
  le_max_left _ _

theorem slice_bounds (r mu beta t s : ℝ) (h : sliceAdmitted r mu beta t s) :
    (t - mu) ^ 2 ≤ r ^ 2 ∧ sliceLower beta (sliceRadius r mu t) ≤ s ∧
      s ≤ sliceUpper beta (sliceRadius r mu t) := by
  obtain ⟨hs, hd⟩ := h
  have ht : (t - mu) ^ 2 ≤ r ^ 2 := by nlinarith [sq_nonneg (s - beta)]
  have hq := sliceRadius_nonneg r mu t
  have hq2 := sliceRadius_sq r mu t ht
  have hleft : beta - sliceRadius r mu t ≤ s := by
    nlinarith [sq_nonneg (s - beta + sliceRadius r mu t)]
  have hright : s ≤ beta + sliceRadius r mu t := by
    nlinarith [sq_nonneg (s - beta - sliceRadius r mu t)]
  exact ⟨ht, max_le hs hleft, hright⟩

theorem sliceLower_admitted (r mu beta t : ℝ) (hb : 0 ≤ beta)
    (ht : (t - mu) ^ 2 ≤ r ^ 2) :
    sliceAdmitted r mu beta t (sliceLower beta (sliceRadius r mu t)) := by
  have hq := sliceRadius_nonneg r mu t
  have hq2 := sliceRadius_sq r mu t ht
  refine ⟨sliceLower_nonneg _ _, ?_⟩
  by_cases h : 0 ≤ beta - sliceRadius r mu t
  · rw [sliceLower, max_eq_right h]; nlinarith
  · rw [sliceLower, max_eq_left (le_of_not_ge h)]; nlinarith

theorem sliceUpper_admitted (r mu beta t : ℝ) (hb : 0 ≤ beta)
    (ht : (t - mu) ^ 2 ≤ r ^ 2) :
    sliceAdmitted r mu beta t (sliceUpper beta (sliceRadius r mu t)) := by
  have hq := sliceRadius_nonneg r mu t
  have hq2 := sliceRadius_sq r mu t ht
  exact ⟨add_nonneg hb hq, by dsimp [sliceUpper]; nlinarith⟩

theorem sliceMinimizing_admitted (r mu beta t : ℝ) (hb : 0 ≤ beta)
    (ht : (t - mu) ^ 2 ≤ r ^ 2) :
    sliceAdmitted r mu beta t (sliceMinimizingNorm beta (sliceRadius r mu t) t) := by
  by_cases h : 0 ≤ t
  · simpa [sliceMinimizingNorm, h] using sliceUpper_admitted r mu beta t hb ht
  · simpa [sliceMinimizingNorm, h] using sliceLower_admitted r mu beta t hb ht

theorem sliceScale_pos (D eps t s : ℝ) (hD : 0 < D) (he : 0 < eps) :
    0 < Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) := by
  apply Real.sqrt_pos.mpr
  have hn : 0 ≤ (t ^ 2 + s ^ 2) / D := div_nonneg (by positivity) (le_of_lt hD)
  linarith

theorem sliceScale_mono (D eps t s z : ℝ) (hD : 0 < D) (hs : 0 ≤ s) (hz : s ≤ z) :
    Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) ≤ Real.sqrt (eps + (t ^ 2 + z ^ 2) / D) := by
  apply Real.sqrt_le_sqrt
  apply add_le_add (le_refl eps)
  apply div_le_div_of_nonneg_right _ (le_of_lt hD)
  nlinarith

theorem sliceScore_antitone_of_nonneg (D eps A b t s z : ℝ)
    (hD : 0 < D) (he : 0 < eps) (hA : 0 ≤ A) (ht : 0 ≤ t)
    (hs : 0 ≤ s) (hz : s ≤ z) : sliceScore D eps A b t z ≤ sliceScore D eps A b t s := by
  unfold sliceScore
  apply add_le_add (le_refl b)
  exact div_le_div_of_nonneg_left (mul_nonneg hA ht)
    (sliceScale_pos D eps t s hD he) (sliceScale_mono D eps t s z hD hs hz)

theorem sliceScore_monotone_of_nonpos (D eps A b t s z : ℝ)
    (hD : 0 < D) (he : 0 < eps) (hA : 0 ≤ A) (ht : t ≤ 0)
    (hs : 0 ≤ s) (hz : s ≤ z) : sliceScore D eps A b t s ≤ sliceScore D eps A b t z := by
  have hp : 0 ≤ -(A * t) := neg_nonneg.mpr (mul_nonpos_of_nonneg_of_nonpos hA ht)
  have h := div_le_div_of_nonneg_left hp (sliceScale_pos D eps t s hD he)
    (sliceScale_mono D eps t s z hD hs hz)
  simp only [neg_div] at h
  dsimp [sliceScore]
  linarith

theorem sliceComplete_lower (D eps A b r mu beta t s : ℝ)
    (hD : 0 < D) (he : 0 < eps) (hA : 0 ≤ A)
    (h : sliceAdmitted r mu beta t s) :
    sliceEnvelope D eps A b r mu beta t ≤ sliceScore D eps A b t s := by
  obtain ⟨_, hlo, hhi⟩ := slice_bounds r mu beta t s h
  by_cases ht : 0 ≤ t
  · simpa [sliceEnvelope, sliceMinimizingNorm, ht] using
      sliceScore_antitone_of_nonneg D eps A b t s (sliceUpper beta (sliceRadius r mu t))
        hD he hA ht h.1 hhi
  · simpa [sliceEnvelope, sliceMinimizingNorm, ht] using
      sliceScore_monotone_of_nonpos D eps A b t (sliceLower beta (sliceRadius r mu t)) s
        hD he hA (le_of_not_ge ht) (sliceLower_nonneg _ _) hlo

theorem orthogonal_sq {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (e w : E) (t : ℝ) (he : ‖e‖ = 1) (hw : inner ℝ e w = 0) :
    ‖t • e + w‖ ^ 2 = t ^ 2 + ‖w‖ ^ 2 := by
  rw [norm_add_sq_real, real_inner_smul_left, hw, norm_smul, Real.norm_eq_abs, he, mul_one, sq_abs]
  ring

theorem source_admitted {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (e v w : E) (t mu r : ℝ) (he : ‖e‖ = 1)
    (hv : inner ℝ e v = 0) (hw : inner ℝ e w = 0)
    (h : ‖(t - mu) • e + (w - v)‖ ^ 2 ≤ r ^ 2) :
    sliceAdmitted r mu ‖v‖ t ‖w‖ := by
  have hvw : inner ℝ e (w - v) = 0 := by rw [inner_sub_right, hw, hv, sub_self]
  rw [orthogonal_sq e (w - v) (t - mu) he hvw] at h
  have h1 : ‖w‖ - ‖v‖ ≤ ‖w - v‖ := norm_sub_norm_le w v
  have h2 : ‖v‖ - ‖w‖ ≤ ‖w - v‖ := by
    simpa only [norm_sub_rev v w] using norm_sub_norm_le v w
  have hn := norm_nonneg (w - v)
  have hsq : (‖w‖ - ‖v‖) ^ 2 ≤ ‖w - v‖ ^ 2 := by nlinarith
  exact ⟨norm_nonneg w, by linarith⟩

theorem ballSub_chart {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (e v w : E) (t mu : ℝ) :
    (t • e + w) - (mu • e + v) = (t - mu) • e + (w - v) := by
  rw [sub_smul]; abel

theorem ballChart {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (e x : E) (he : ‖e‖ = 1) :
    inner ℝ e (x - (inner ℝ e x) • e) = 0 ∧
      (inner ℝ e x) • e + (x - (inner ℝ e x) • e) = x := by
  constructor
  · rw [inner_sub_right, real_inner_smul_right, real_inner_self_eq_norm_sq, he]; ring
  · abel

theorem ballRead_chart {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b t : ℝ) (e w : E) (he : ‖e‖ = 1) (hw : inner ℝ e w = 0) :
    ballRead D eps A b e (t • e + w) = sliceScore D eps A b t ‖w‖ := by
  unfold ballRead sliceScore
  rw [inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq, he, hw,
    orthogonal_sq e w t he hw]
  simp

theorem ballLift_slice {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (e v u : E) (t mu r s : ℝ) (he : ‖e‖ = 1)
    (hv : inner ℝ e v = 0) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0)
    (h : sliceAdmitted r mu ‖v‖ t s) :
    ∃ w : E, inner ℝ e w = 0 ∧ ‖w‖ = s ∧ ‖(t - mu) • e + (w - v)‖ ^ 2 ≤ r ^ 2 := by
  obtain ⟨hs, hd⟩ := h
  by_cases hz : ‖v‖ = 0
  · have hv0 : v = 0 := norm_eq_zero.mp hz
    refine ⟨s • u, ?_, ?_, ?_⟩
    · rw [real_inner_smul_right, heu, mul_zero]
    · rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg hs, hu, mul_one]
    · have ho : inner ℝ e (s • u - v) = 0 := by
        rw [hv0, sub_zero, real_inner_smul_right, heu, mul_zero]
      rw [orthogonal_sq e (s • u - v) (t - mu) he ho, hv0, sub_zero,
        norm_smul, Real.norm_eq_abs, abs_of_nonneg hs, hu, mul_one]
      simpa [hz] using hd
  · have hb : 0 < ‖v‖ := lt_of_le_of_ne (norm_nonneg _) (Ne.symm hz)
    let k := s / ‖v‖
    have hk : 0 ≤ k := div_nonneg hs (le_of_lt hb)
    have hn : ‖k • v‖ = s := by
      rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg hk]
      exact div_mul_cancel₀ s hz
    have ho : inner ℝ e (k • v) = 0 := by rw [real_inner_smul_right, hv, mul_zero]
    have hdif : ‖k • v - v‖ ^ 2 = (s - ‖v‖) ^ 2 := by
      have hvv : k • v - v = (k - 1) • v := by rw [sub_smul, one_smul]
      rw [hvv, norm_smul, Real.norm_eq_abs, mul_pow, sq_abs]
      dsimp [k]; field_simp
    refine ⟨k • v, ho, hn, ?_⟩
    have hsub : inner ℝ e (k • v - v) = 0 := by rw [inner_sub_right, ho, hv, sub_self]
    rw [orthogonal_sq e (k • v - v) (t - mu) he hsub, hdif]
    exact hd

/-- Exact ball-wide weak threshold equivalence reducing a `d`-dimensional ball certificate to the
1-D cylindrical envelope `sliceEnvelope` (requires perpendicular unit witness `u ⊥ e`). -/
theorem ballThreshold_iff {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b r mu c : ℝ) (e v u : E)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 ≤ A)
    (he : ‖e‖ = 1) (hv : inner ℝ e v = 0) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) :
    (∀ x : E, ‖x - (mu • e + v)‖ ^ 2 ≤ r ^ 2 → c ≤ ballRead D eps A b e x) ↔
      (∀ t, (t - mu) ^ 2 ≤ r ^ 2 → c ≤ sliceEnvelope D eps A b r mu ‖v‖ t) := by
  constructor
  · intro h t ht
    let s := sliceMinimizingNorm ‖v‖ (sliceRadius r mu t) t
    obtain ⟨w, hw, hn, hball⟩ := ballLift_slice e v u t mu r s he hv hu heu
      (sliceMinimizing_admitted r mu ‖v‖ t (norm_nonneg _) ht)
    have hc := h (t • e + w) (by simpa only [ballSub_chart] using hball)
    rw [ballRead_chart D eps A b t e w he hw, hn] at hc
    exact hc
  · intro h x hx
    let t := inner ℝ e x
    let w := x - t • e
    obtain ⟨hw, hrep⟩ := ballChart e x he
    have hball : ‖(t - mu) • e + (w - v)‖ ^ 2 ≤ r ^ 2 := by
      rw [← ballSub_chart, hrep]; exact hx
    have ha := source_admitted e v w t mu r he hv hw hball
    have hc := le_trans (h t (slice_bounds r mu ‖v‖ t ‖w‖ ha).1)
      (sliceComplete_lower D eps A b r mu ‖v‖ t ‖w‖ hD heps hA ha)
    rw [← hrep, ballRead_chart D eps A b t e w he hw]
    exact hc

/-- Exact ball-wide strict threshold equivalence reducing a `d`-dimensional strict ball certificate
to `sliceEnvelope`. -/
theorem ballStrictThreshold_iff {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b r mu c : ℝ) (e v u : E)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 ≤ A)
    (he : ‖e‖ = 1) (hv : inner ℝ e v = 0) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) :
    (∀ x : E, ‖x - (mu • e + v)‖ ^ 2 ≤ r ^ 2 → c < ballRead D eps A b e x) ↔
      (∀ t, (t - mu) ^ 2 ≤ r ^ 2 → c < sliceEnvelope D eps A b r mu ‖v‖ t) := by
  constructor
  · intro h t ht
    let s := sliceMinimizingNorm ‖v‖ (sliceRadius r mu t) t
    obtain ⟨w, hw, hn, hball⟩ := ballLift_slice e v u t mu r s he hv hu heu
      (sliceMinimizing_admitted r mu ‖v‖ t (norm_nonneg _) ht)
    have hc := h (t • e + w) (by simpa only [ballSub_chart] using hball)
    rw [ballRead_chart D eps A b t e w he hw, hn] at hc
    exact hc
  · intro h x hx
    let t := inner ℝ e x
    let w := x - t • e
    obtain ⟨hw, hrep⟩ := ballChart e x he
    have hball : ‖(t - mu) • e + (w - v)‖ ^ 2 ≤ r ^ 2 := by
      rw [← ballSub_chart, hrep]; exact hx
    have ha := source_admitted e v w t mu r he hv hw hball
    have hc := lt_of_lt_of_le (h t (slice_bounds r mu ‖v‖ t ‖w‖ ha).1)
      (sliceComplete_lower D eps A b r mu ‖v‖ t ‖w‖ hD heps hA ha)
    rw [← hrep, ballRead_chart D eps A b t e w he hw]
    exact hc

end

end NormalizedReadoutPrimitives

/-! ### Unconditional Slice-to-Global Decision Lifting Laws -/

section SliceLifting

/-- Affine slice embedding `ι(t) = x₀ + U t` from a low-dimensional parameter space `F` into an
ambient space `E`. -/
def affineSlice {F E : Type*} [AddCommGroup F] [Module ℝ F] [AddCommGroup E] [Module ℝ E]
    (x₀ : E) (U : F →ₗ[ℝ] E) (t : F) : E :=
  x₀ + U t

/-- Every affine slice preserves convex combinations identically. -/
theorem affineSlice_convex_comb {F E : Type*} [AddCommGroup F] [Module ℝ F]
    [AddCommGroup E] [Module ℝ E] (x₀ : E) (U : F →ₗ[ℝ] E)
    {s t : F} {α β : ℝ} (hαβ : α + β = 1) :
    affineSlice x₀ U (α • s + β • t) =
      α • affineSlice x₀ U s + β • affineSlice x₀ U t := by
  unfold affineSlice
  rw [map_add, map_smul, map_smul, smul_add, smul_add]
  have hx : α • x₀ + β • x₀ = x₀ := by rw [← add_smul, hαβ, one_smul]
  calc x₀ + (α • U s + β • U t)
      = (α • x₀ + β • x₀) + (α • U s + β • U t) := by rw [hx]
    _ = (α • x₀ + α • U s) + (β • x₀ + β • U t) := by abel

/-- Pulling back a globally convex decision region along any affine slice yields a convex slice
region. -/
theorem slice_convex_of_global_convex {F E L : Type*} [AddCommGroup F] [Module ℝ F]
    [AddCommGroup E] [Module ℝ E] (x₀ : E) (U : F →ₗ[ℝ] E) (D : E → L) (y : L)
    (hconv : Convex ℝ (DecisionRegion D y)) :
    Convex ℝ (DecisionRegion (D ∘ affineSlice x₀ U) y) := by
  intro s hs t ht α β hα hβ hαβ
  change D (affineSlice x₀ U (α • s + β • t)) = y
  rw [affineSlice_convex_comb x₀ U hαβ]
  exact hconv hs ht hα hβ hαβ

/-- **Slice-to-Global Non-Convexity Lifting:**
Certified non-convexity on any low-dimensional affine slice `D ∘ ι` lifts unconditionally to
global non-convexity of `DecisionRegion D y` in ambient space `E`. -/
theorem slice_nonconvex_lifts_global {F E L : Type*} [AddCommGroup F] [Module ℝ F]
    [AddCommGroup E] [Module ℝ E] (x₀ : E) (U : F →ₗ[ℝ] E) (D : E → L) (y : L)
    (hnc : ¬ Convex ℝ (DecisionRegion (D ∘ affineSlice x₀ U) y)) :
    ¬ Convex ℝ (DecisionRegion D y) :=
  fun hconv => hnc (slice_convex_of_global_convex x₀ U D y hconv)

/-- **Constructive Slice Midpoint-Flip Lifting:**
Any segment-flip witness `(s, t, r)` on an affine slice produces an explicit global segment-flip
witness `(ι s, ι t, r)` in ambient space `E` and proves `¬ Convex ℝ (DecisionRegion D y)`. -/
theorem slice_midpoint_flip_lifts_global {F E L : Type*} [AddCommGroup F] [Module ℝ F]
    [AddCommGroup E] [Module ℝ E] (x₀ : E) (U : F →ₗ[ℝ] E) (D : E → L) (y : L)
    {s t : F} {r : ℝ} (hr0 : 0 ≤ r) (hr1 : r ≤ 1)
    (hs : s ∈ DecisionRegion (D ∘ affineSlice x₀ U) y)
    (ht : t ∈ DecisionRegion (D ∘ affineSlice x₀ U) y)
    (hflip : (1 - r) • s + r • t ∉ DecisionRegion (D ∘ affineSlice x₀ U) y) :
    affineSlice x₀ U s ∈ DecisionRegion D y ∧
    affineSlice x₀ U t ∈ DecisionRegion D y ∧
    (1 - r) • affineSlice x₀ U s + r • affineSlice x₀ U t ∉ DecisionRegion D y ∧
    ¬ Convex ℝ (DecisionRegion D y) := by
  have hmid_eq : (1 - r) • affineSlice x₀ U s + r • affineSlice x₀ U t =
      affineSlice x₀ U ((1 - r) • s + r • t) :=
    (affineSlice_convex_comb x₀ U (by ring)).symm
  have hflip_global : (1 - r) • affineSlice x₀ U s + r • affineSlice x₀ U t ∉ DecisionRegion D y := by
    rw [hmid_eq]
    exact hflip
  refine ⟨hs, ht, hflip_global, fun hconv =>
    hflip_global (hconv hs ht (sub_nonneg.mpr hr1) hr0 (by ring))⟩

/-- **Slice-to-Global Label Occurrence Lifting** (holds for any map `ι : X → Y`). -/
theorem slice_labelOccurs_lifts_global {X Y L : Type*} (ι : X → Y) (D : Y → L) (y : L)
    (h : LabelOccurs (D ∘ ι) y) :
    LabelOccurs D y := by
  obtain ⟨x, hx⟩ := h
  exact ⟨ι x, hx⟩

/-- **Slice-to-Global Boundary Adjacency Lifting:**
For any continuous embedding `ι : X → Y`, observing boundary adjacency on the slice `D ∘ ι` lifts
unconditionally to global boundary adjacency of `D` on `Y`. -/
theorem slice_boundaryAdjacent_lifts_global {X Y L : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    (ι : X → Y) (hι : Continuous ι) (D : Y → L) (y₁ y₂ : L)
    (hadj : BoundaryAdjacent (D ∘ ι) y₁ y₂) :
    BoundaryAdjacent D y₁ y₂ := by
  obtain ⟨x, hx1, hx2⟩ := hadj
  have hsub : ∀ y : L, ι '' closure (DecisionRegion (D ∘ ι) y) ⊆ closure (DecisionRegion D y) := by
    intro y
    refine Set.Subset.trans (image_closure_subset_closure_image hι) (closure_mono ?_)
    rintro _ ⟨z, hz, rfl⟩
    exact hz
  exact ⟨ι x, hsub y₁ ⟨x, hx1, rfl⟩, hsub y₂ ⟨x, hx2, rfl⟩⟩

/-- **Slice-to-Global Intra-Region Path-Connectedness Lifting:**
Any continuous path inside a slice decision region lifts to a continuous path in the ambient
decision region. (Part II proves the sharp converse fails.) -/
theorem slice_regionJoined_lifts_global {X Y L : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    (ι : X → Y) (hι : Continuous ι) (D : Y → L) (y : L) {a b : X}
    (hjoin : RegionJoined (D ∘ ι) y a b) :
    RegionJoined D y (ι a) (ι b) := by
  obtain ⟨γ, hγ⟩ := hjoin
  exact ⟨γ.map hι, fun t => hγ t⟩

/-- 4-corner affine parallelogram embedding `S ↦ x₀ + (0 ∈ S) v₀ + (1 ∈ S) v₁` inside `E`. -/
def sliceParallelogram {E : Type*} [AddCommGroup E] (x₀ v₀ v₁ : E) (S : Finset (Fin 2)) : E :=
  x₀ + (if (0 : Fin 2) ∈ S then v₀ else 0) + (if (1 : Fin 2) ∈ S then v₁ else 0)

/-- Alternating 2-face four-corner interaction curl on `(S, S ∪ {b}, S ∪ {a}, S ∪ {a, b})`:
`f(S ∪ {a, b}) - f(S ∪ {a}) - f(S ∪ {b}) + f(S)`. -/
def twoFaceCurl {ι : Type*} [DecidableEq ι] (f : Finset ι → ℝ) (S : Finset ι) (a b : ι) : ℝ :=
  f (insert a (insert b S)) - f (insert a S) - f (insert b S) + f S

/-- Sharp `L²` floor `R² / 4` for any additive function approximating a 2-face with curl `R`. -/
theorem additive_twoFace_l2_floor {ι : Type*} [DecidableEq ι]
    (f : Finset ι → ℝ) (c : ℝ) (a : ι → ℝ)
    (S : Finset ι) (x y : ι) (hx : x ∉ S) (hy : y ∉ S) (hxy : x ≠ y) :
    let R := twoFaceCurl f S x y
    let g : Finset ι → ℝ := fun U => c + ∑ k ∈ U, a k
    R ^ 2 / 4 ≤
      (f S - g S) ^ 2 + (f (insert y S) - g (insert y S)) ^ 2 +
      (f (insert x S) - g (insert x S)) ^ 2 +
      (f (insert x (insert y S)) - g (insert x (insert y S))) ^ 2 := by
  dsimp only
  have hx_ins : x ∉ insert y S := by simp [Finset.mem_insert, hxy, hx]
  set e00 := f S - (c + ∑ k ∈ S, a k)
  set e01 := f (insert y S) - (c + ∑ k ∈ insert y S, a k)
  set e10 := f (insert x S) - (c + ∑ k ∈ insert x S, a k)
  set e11 := f (insert x (insert y S)) - (c + ∑ k ∈ insert x (insert y S), a k)
  have hR : twoFaceCurl f S x y = e11 - e10 - e01 + e00 := by
    dsimp only [e00, e01, e10, e11, twoFaceCurl]
    rw [Finset.sum_insert hx_ins, Finset.sum_insert hy, Finset.sum_insert hx]
    ring
  rw [hR]
  nlinarith [sq_nonneg (e00 + e01), sq_nonneg (e00 + e10), sq_nonneg (e00 - e11),
    sq_nonneg (e01 - e10), sq_nonneg (e01 + e11), sq_nonneg (e10 + e11)]

/-- Sharp `L∞` worst-corner floor `|R| / 4` for any additive function approximating a 2-face with
curl `R`. -/
theorem additive_twoFace_linf_floor {ι : Type*} [DecidableEq ι]
    (f : Finset ι → ℝ) (c : ℝ) (a : ι → ℝ)
    (S : Finset ι) (x y : ι) (hx : x ∉ S) (hy : y ∉ S) (hxy : x ≠ y) :
    let R := twoFaceCurl f S x y
    let g : Finset ι → ℝ := fun U => c + ∑ k ∈ U, a k
    ∃ U ∈ ({S, insert y S, insert x S, insert x (insert y S)} : Finset (Finset ι)),
      |R| / 4 ≤ |f U - g U| := by
  dsimp only
  have hx_ins : x ∉ insert y S := by simp [Finset.mem_insert, hxy, hx]
  set e00 := f S - (c + ∑ k ∈ S, a k)
  set e01 := f (insert y S) - (c + ∑ k ∈ insert y S, a k)
  set e10 := f (insert x S) - (c + ∑ k ∈ insert x S, a k)
  set e11 := f (insert x (insert y S)) - (c + ∑ k ∈ insert x (insert y S), a k)
  have hR : twoFaceCurl f S x y = e11 - e10 - e01 + e00 := by
    dsimp only [e00, e01, e10, e11, twoFaceCurl]
    rw [Finset.sum_insert hx_ins, Finset.sum_insert hy, Finset.sum_insert hx]
    ring
  by_contra hnone
  push Not at hnone
  have h00 : |e00| < |twoFaceCurl f S x y| / 4 := hnone S (by simp)
  have h01 : |e01| < |twoFaceCurl f S x y| / 4 := hnone (insert y S) (by simp)
  have h10 : |e10| < |twoFaceCurl f S x y| / 4 := hnone (insert x S) (by simp)
  have h11 : |e11| < |twoFaceCurl f S x y| / 4 := hnone (insert x (insert y S)) (by simp)
  have htri : |e11 - e10 - e01 + e00| ≤ |e11| + |e10| + |e01| + |e00| := by
    have h1 := abs_add_le (e11 - e10 - e01) e00
    have h2 := abs_sub (e11 - e10) e01
    have h3 := abs_sub e11 e10
    linarith
  rw [← hR] at htri
  linarith

/-- **Slice-to-Global 2-Face Curl & Affine-Approximation Impossibility Lifting:**
For any global scalar function `f : E → ℝ` and any 2-D parallelogram `(x₀, v₀, v₁)` in ambient
inner-product space `E` carrying slice 2-face curl
`R = f(x₀ + v₀ + v₁) - f(x₀ + v₀) - f(x₀ + v₁) + f(x₀)`, every global affine function
`x ↦ c + ⟨w, x⟩` on `E` simultaneously incurs:
- global 4-corner `L²` floor `R² / 4`, and
- global worst-corner `L∞` floor `|R| / 4`. -/
theorem slice_twoFaceCurl_global_affine_floors
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (f : E → ℝ) (x₀ v₀ v₁ : E) (c : ℝ) (w : E) :
    let emb := sliceParallelogram x₀ v₀ v₁
    let R := twoFaceCurl (fun S => f (emb S)) ∅ (0 : Fin 2) (1 : Fin 2)
    R ^ 2 / 4 ≤
      (f (emb ∅) - (c + inner ℝ w (emb ∅))) ^ 2 +
      (f (emb {1}) - (c + inner ℝ w (emb {1}))) ^ 2 +
      (f (emb {0}) - (c + inner ℝ w (emb {0}))) ^ 2 +
      (f (emb {0, 1}) - (c + inner ℝ w (emb {0, 1}))) ^ 2 ∧
    ∃ U ∈ ({∅, {1}, {0}, {0, 1}} : Finset (Finset (Fin 2))),
      |R| / 4 ≤ |f (emb U) - (c + inner ℝ w (emb U))| := by
  intro emb R
  let cEff : ℝ := c + inner ℝ w x₀
  let aEff : Fin 2 → ℝ := fun k => if k = 0 then inner ℝ w v₀ else inner ℝ w v₁
  have hne01 : (0 : Fin 2) ≠ (1 : Fin 2) := by decide
  have haff_eq : ∀ S : Finset (Fin 2),
      c + inner ℝ w (emb S) = cEff + ∑ k ∈ S, aEff k := by
    intro S
    have hsum_split : ∑ k ∈ S, aEff k =
        (if (0 : Fin 2) ∈ S then aEff 0 else 0) + (if (1 : Fin 2) ∈ S then aEff 1 else 0) := by
      have hsub : S ⊆ ({0, 1} : Finset (Fin 2)) := by
        intro k _
        fin_cases k <;> simp
      have hpair : ∑ k ∈ ({0, 1} : Finset (Fin 2)), (if k ∈ S then aEff k else 0) =
          (if (0 : Fin 2) ∈ S then aEff 0 else 0) + (if (1 : Fin 2) ∈ S then aEff 1 else 0) :=
        Finset.sum_pair hne01
      calc ∑ k ∈ S, aEff k
          = ∑ k ∈ S, (if k ∈ S then aEff k else 0) :=
            Finset.sum_congr rfl fun k hk => by simp [hk]
        _ = ∑ k ∈ ({0, 1} : Finset (Fin 2)), (if k ∈ S then aEff k else 0) := by
            refine Finset.sum_subset hsub ?_
            intro k _ hkS
            simp [hkS]
        _ = (if (0 : Fin 2) ∈ S then aEff 0 else 0) + (if (1 : Fin 2) ∈ S then aEff 1 else 0) :=
            hpair
    rw [hsum_split]
    dsimp only [emb, sliceParallelogram, cEff, aEff]
    rw [inner_add_right, inner_add_right]
    by_cases h0 : (0 : Fin 2) ∈ S <;> by_cases h1 : (1 : Fin 2) ∈ S <;>
      simp [h0, h1] <;> ring
  have hl2 := additive_twoFace_l2_floor (fun S => f (emb S)) cEff aEff ∅ 0 1
    (by simp) (by simp) hne01
  have hlinf := additive_twoFace_linf_floor (fun S => f (emb S)) cEff aEff ∅ 0 1
    (by simp) (by simp) hne01
  dsimp only at hl2 hlinf
  have h1 : (insert (0 : Fin 2) (insert (1 : Fin 2) (∅ : Finset (Fin 2)))) = {0, 1} := rfl
  have h2 : (insert (0 : Fin 2) (∅ : Finset (Fin 2))) = {0} := rfl
  have h3 : (insert (1 : Fin 2) (∅ : Finset (Fin 2))) = {1} := rfl
  rw [h1, h2, h3] at hl2 hlinf
  refine ⟨?_, ?_⟩
  · rw [haff_eq ∅, haff_eq {1}, haff_eq {0}, haff_eq {0, 1}]
    exact hl2
  · obtain ⟨U, hU, hge⟩ := hlinf
    refine ⟨U, hU, ?_⟩
    rwa [haff_eq U]

/-! ### Principal 2-D Plane Exact Pre-Norm Hyperboloid Match -/

section PrincipalPlane

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Isometric 2-D principal-plane embedding `span{w / ‖w‖, u} ↪ E` for `w ≠ 0` and unit `u ⊥ w`. -/
noncomputable def principalPlane (w u : E) (p : EuclideanSpace ℝ (Fin 2)) : E :=
  (p.ofLp 0) • (‖w‖⁻¹ • w) + (p.ofLp 1) • u

/-- Reduced 2-D weight vector `(‖w‖, 0) ∈ ℝ²` on the principal plane. -/
noncomputable def principalPlaneWeight (w : E) : EuclideanSpace ℝ (Fin 2) :=
  ‖w‖ • EuclideanSpace.single 0 (1 : ℝ)

omit [InnerProductSpace ℝ E] in
theorem principalPlaneWeight_norm (w : E) :
    ‖principalPlaneWeight w‖ = ‖w‖ := by
  unfold principalPlaneWeight
  rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (norm_nonneg w)]
  have h1 : ‖EuclideanSpace.single (0 : Fin 2) (1 : ℝ)‖ = 1 := by
    simp [EuclideanSpace.single, PiLp.norm_single]
  rw [h1, mul_one]

theorem principalPlane_norm_sq {w u : E} (hw : w ≠ 0) (hu : ‖u‖ = 1) (hwu : inner ℝ w u = 0)
    (p : EuclideanSpace ℝ (Fin 2)) :
    ‖principalPlane w u p‖ ^ 2 = ‖p‖ ^ 2 := by
  have hwn : 0 < ‖w‖ := norm_pos_iff.mpr hw
  set e : E := ‖w‖⁻¹ • w
  have he_norm : ‖e‖ = 1 := by
    dsimp only [e]
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hwn), inv_mul_cancel₀ hwn.ne']
  have heu : inner ℝ e u = 0 := by
    dsimp only [e]
    rw [real_inner_smul_left, hwu, mul_zero]
  change ‖(p.ofLp 0) • e + (p.ofLp 1) • u‖ ^ 2 = ‖p‖ ^ 2
  rw [norm_add_sq_real, norm_smul (p.ofLp 0) e, norm_smul (p.ofLp 1) u,
    Real.norm_eq_abs, Real.norm_eq_abs, he_norm, hu, mul_one, mul_one, sq_abs, sq_abs,
    real_inner_smul_left, real_inner_smul_right, heu]
  rw [EuclideanSpace.norm_sq_eq, Fin.sum_univ_two]
  simp only [Real.norm_eq_abs, sq_abs]
  ring

theorem principalPlane_inner_eq {w u : E} (hw : w ≠ 0) (hwu : inner ℝ w u = 0)
    (p : EuclideanSpace ℝ (Fin 2)) :
    inner ℝ w (principalPlane w u p) = inner ℝ (principalPlaneWeight w) p := by
  have hwn : ‖w‖ ≠ 0 := norm_ne_zero_iff.mpr hw
  unfold principalPlane principalPlaneWeight
  rw [inner_add_right, real_inner_smul_right, real_inner_smul_right, real_inner_smul_right,
    real_inner_self_eq_norm_sq, hwu, mul_zero, add_zero,
    real_inner_smul_left, EuclideanSpace.inner_single_left]
  simp only [starRingEnd_apply, star_one]
  field_simp [hwn]

/-- **Exact Principal-Plane Pre-Norm Readout Identity:**
Evaluating the ambient `d`-dimensional Pre-Norm readout `prenormRead D eps w b` on the 2-D
principal plane `span{w, u}` equals the 2-D Pre-Norm readout with weight `(‖w‖, 0)` identically
at every point `p ∈ ℝ²`. -/
theorem principalPlane_prenormRead_eq (D eps b : ℝ) {w u : E}
    (hw : w ≠ 0) (hu : ‖u‖ = 1) (hwu : inner ℝ w u = 0) (p : EuclideanSpace ℝ (Fin 2)) :
    prenormRead D eps w b (principalPlane w u p) =
      prenormRead D eps (principalPlaneWeight w) b p := by
  unfold prenormRead normScale
  rw [principalPlane_inner_eq hw hwu p, principalPlane_norm_sq hw hu hwu p]

/-- **Exact Principal-Plane Hyperboloid Invariant Match:**
The 2-D principal plane `span{w, u}` preserves `apexRadius`, `vertexCurvature`, `asymptoticCosine`,
`apexPoint`, and every meridian curve `sheetPoint` of the ambient `d`-dimensional Pre-Norm
hyperboloid identically. -/
theorem principalPlane_hyperboloid_invariants_exact_match (D eps b : ℝ) {w u : E}
    (hw : w ≠ 0) (s : ℝ) :
    apexRadius D eps (principalPlaneWeight w) b = apexRadius D eps w b ∧
    vertexCurvature D eps (principalPlaneWeight w) b = vertexCurvature D eps w b ∧
    asymptoticCosine D (principalPlaneWeight w) b = asymptoticCosine D w b ∧
    principalPlane w u (apexPoint D eps (principalPlaneWeight w) b) = apexPoint D eps w b ∧
    principalPlane w u (sheetPoint D eps (principalPlaneWeight w) b (EuclideanSpace.single 1 1) s) =
      sheetPoint D eps w b u s := by
  have hwn : ‖w‖ ≠ 0 := norm_ne_zero_iff.mpr hw
  have hwn_eq : ‖principalPlaneWeight w‖ = ‖w‖ := principalPlaneWeight_norm w
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · unfold apexRadius; rw [hwn_eq]
  · unfold vertexCurvature; rw [hwn_eq]
  · unfold asymptoticCosine; rw [hwn_eq]
  · unfold apexPoint
    rw [hwn_eq]
    unfold principalPlane principalPlaneWeight
    have h0 : ((-(b * Real.sqrt (eps * D) / (‖w‖ * Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)))) •
        (‖w‖ • EuclideanSpace.single (0 : Fin 2) (1 : ℝ))).ofLp 0 =
        -(b * Real.sqrt (eps * D) / Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)) := by
      simp [EuclideanSpace.single]
      field_simp [hwn]
    have h1 : ((-(b * Real.sqrt (eps * D) / (‖w‖ * Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)))) •
        (‖w‖ • EuclideanSpace.single (0 : Fin 2) (1 : ℝ))).ofLp 1 = 0 := by
      simp [EuclideanSpace.single]
    rw [h0, h1, zero_smul, add_zero, smul_smul]
    congr 1
    field_simp [hwn]
  · unfold sheetPoint
    rw [hwn_eq]
    unfold principalPlane principalPlaneWeight
    have h0 : ((-(b * Real.sqrt (D * eps + s ^ 2) / (‖w‖ * Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)))) •
        (‖w‖ • EuclideanSpace.single (0 : Fin 2) (1 : ℝ)) +
        s • EuclideanSpace.single (1 : Fin 2) (1 : ℝ)).ofLp 0 =
        -(b * Real.sqrt (D * eps + s ^ 2) / Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)) := by
      simp [EuclideanSpace.single]
      field_simp [hwn]
    have h1 : ((-(b * Real.sqrt (D * eps + s ^ 2) / (‖w‖ * Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)))) •
        (‖w‖ • EuclideanSpace.single (0 : Fin 2) (1 : ℝ)) +
        s • EuclideanSpace.single (1 : Fin 2) (1 : ℝ)).ofLp 1 = s := by
      simp [EuclideanSpace.single]
    rw [h0, h1, smul_smul]
    congr 2
    field_simp [hwn]

end PrincipalPlane

end SliceLifting

/-! ## Part II: Sharp Converse — Concrete 3-D Parabolic Arch Disconnection Non-Lifting Counterexample -/

section ArchCounterexample

/-- Canonical `z = 0` plane embedding `ℝ² ↪ ℝ³`: `(x, y) ↦ (x, y, 0)`. -/
noncomputable def sliceXY (p : EuclideanSpace ℝ (Fin 2)) : EuclideanSpace ℝ (Fin 3) :=
  WithLp.toLp 2 (fun i : Fin 3 =>
    if i = 0 then p.ofLp 0 else if i = 1 then p.ofLp 1 else 0)

/-- Concrete 3-D parabolic-arch classifier on `ℝ³`: `true` iff `x² + z > 1 / 2`.
In the `z = 0` slice this splits into two disconnected islands `x < -1/√2` and `x > +1/√2`,
while in ambient `ℝ³` the region arches continuously over `z > 1/2`. -/
noncomputable def archClassifier (x : EuclideanSpace ℝ (Fin 3)) : Bool :=
  decide (0 < (x.ofLp 0) ^ 2 + x.ofLp 2 - (1 : ℝ) / 2)

/-- Left witness `(-1, 0) ∈ ℝ²` on the `z = 0` slice. -/
noncomputable def archSliceLeft : EuclideanSpace ℝ (Fin 2) :=
  WithLp.toLp 2 (fun i : Fin 2 => if i = 0 then (-1 : ℝ) else 0)

/-- Right witness `(+1, 0) ∈ ℝ²` on the `z = 0` slice. -/
noncomputable def archSliceRight : EuclideanSpace ℝ (Fin 2) :=
  WithLp.toLp 2 (fun i : Fin 2 => if i = 0 then (1 : ℝ) else 0)

/-- In the `z = 0` 2-D slice, `archSliceLeft` and `archSliceRight` both lie in the positive region
yet are strictly disconnected across the wall `x = 0` (via `separation_wall_disconnection`). -/
theorem arch_slice_disconnected :
    archSliceLeft ∈ DecisionRegion (archClassifier ∘ sliceXY) true ∧
    archSliceRight ∈ DecisionRegion (archClassifier ∘ sliceXY) true ∧
    ¬ RegionJoined (archClassifier ∘ sliceXY) true archSliceLeft archSliceRight ∧
    ¬ IsPathConnected (DecisionRegion (archClassifier ∘ sliceXY) true) := by
  have hL : archSliceLeft ∈ DecisionRegion (archClassifier ∘ sliceXY) true := by
    simp only [DecisionRegion, Function.comp_apply, Set.mem_setOf_eq, archClassifier, sliceXY,
      archSliceLeft, WithLp.ofLp_toLp, ↓reduceIte, Fin.isValue, Fin.reduceEq, decide_eq_true_eq]
    norm_num
  have hR : archSliceRight ∈ DecisionRegion (archClassifier ∘ sliceXY) true := by
    simp only [DecisionRegion, Function.comp_apply, Set.mem_setOf_eq, archClassifier, sliceXY,
      archSliceRight, WithLp.ofLp_toLp, ↓reduceIte, Fin.isValue, Fin.reduceEq, decide_eq_true_eq]
    norm_num
  have hdisc : ¬ RegionJoined (archClassifier ∘ sliceXY) true archSliceLeft archSliceRight := by
    refine separation_wall_disconnection (archClassifier ∘ sliceXY) true
      (fun p : EuclideanSpace ℝ (Fin 2) => p.ofLp 0)
      (PiLp.continuous_apply 2 (fun _ : Fin 2 => ℝ) 0) 0 ?_ ?_ ?_
    · simp [archSliceLeft]
    · simp [archSliceRight]
    · intro p hp0
      simp only [Function.comp_apply, archClassifier, sliceXY, WithLp.ofLp_toLp, ↓reduceIte,
        Fin.isValue, Fin.reduceEq, hp0, ne_eq, decide_eq_true_eq, not_lt]
      norm_num
  exact ⟨hL, hR, hdisc, (not_convex_region_of_disconnected hL hR hdisc).1⟩

/-- In ambient `ℝ³`, the explicit parabolic arch `γ(s) = (2s - 1, 0, 4s(1 - s))` satisfies
`(2s - 1)² + 4s(1 - s) = 1` identically and joins `sliceXY archSliceLeft` to `sliceXY archSliceRight`
entirely inside `DecisionRegion archClassifier true`. -/
theorem arch_ambient_connected :
    RegionJoined archClassifier true (sliceXY archSliceLeft) (sliceXY archSliceRight) := by
  let γFun : unitInterval → EuclideanSpace ℝ (Fin 3) := fun s =>
    WithLp.toLp 2 (fun i : Fin 3 =>
      if i = 0 then 2 * (s : ℝ) - 1 else if i = 1 then 0 else 4 * (s : ℝ) * (1 - (s : ℝ)))
  have hcont : Continuous γFun := by
    refine (PiLp.continuous_toLp 2 (fun _ : Fin 3 => ℝ)).comp (continuous_pi fun i => ?_)
    fin_cases i
    · exact (continuous_const.mul continuous_subtype_val).sub continuous_const
    · exact continuous_const
    · exact (continuous_const.mul continuous_subtype_val).mul
        (continuous_const.sub continuous_subtype_val)
  refine ⟨{
    toFun := γFun
    continuous_toFun := hcont
    source' := by
      ext i
      fin_cases i <;> simp [γFun, sliceXY, archSliceLeft]
    target' := by
      ext i
      fin_cases i <;> simp [γFun, sliceXY, archSliceRight]
      norm_num }, fun s => ?_⟩
  change archClassifier (γFun s) = true
  simp only [archClassifier, γFun, ↓reduceIte, Fin.isValue, Fin.reduceEq, decide_eq_true_eq]
  have hid : (2 * (s : ℝ) - 1) ^ 2 + 4 * (s : ℝ) * (1 - (s : ℝ)) - (1 : ℝ) / 2 = (1 : ℝ) / 2 := by
    ring
  linarith

/-- **Sharp Converse — Slice Disconnection Does NOT Lift to Ambient Space:**
Even though `DecisionRegion (archClassifier ∘ sliceXY) true` is strictly disconnected in the `z = 0`
slice, the ambient 3-D region `DecisionRegion archClassifier true` is path-connected at the exact
same pair `(sliceXY archSliceLeft, sliceXY archSliceRight)` and is globally path-connected in `ℝ³`. -/
theorem slice_disconnection_does_not_lift :
    archSliceLeft ∈ DecisionRegion (archClassifier ∘ sliceXY) true ∧
    archSliceRight ∈ DecisionRegion (archClassifier ∘ sliceXY) true ∧
    ¬ RegionJoined (archClassifier ∘ sliceXY) true archSliceLeft archSliceRight ∧
    RegionJoined archClassifier true (sliceXY archSliceLeft) (sliceXY archSliceRight) ∧
    IsPathConnected (DecisionRegion archClassifier true) := by
  have hslice := arch_slice_disconnected
  have hamb := arch_ambient_connected
  have hpc : IsPathConnected (DecisionRegion archClassifier true) := by
    let base : EuclideanSpace ℝ (Fin 3) :=
      WithLp.toLp 2 (fun i : Fin 3 => if i = 2 then (1 : ℝ) else 0)
    have hbase : base ∈ DecisionRegion archClassifier true := by
      simp only [DecisionRegion, Set.mem_setOf_eq, archClassifier, base,
        Fin.isValue, Fin.reduceEq, ↓reduceIte, decide_eq_true_eq]
      norm_num
    refine ⟨base, hbase, fun x hx => ?_⟩
    let zHi : ℝ := max 1 (x.ofLp 2) + 1
    let xHi : EuclideanSpace ℝ (Fin 3) :=
      WithLp.toLp 2 (fun i : Fin 3 => if i = 0 then x.ofLp 0 else if i = 1 then x.ofLp 1 else zHi)
    have hx_ineq : (1 : ℝ) / 2 < (x.ofLp 0) ^ 2 + x.ofLp 2 := by
      simp only [DecisionRegion, Set.mem_setOf_eq, archClassifier, decide_eq_true_eq] at hx
      linarith
    have hzHi_ge_x : x.ofLp 2 ≤ zHi := by
      dsimp only [zHi]
      linarith [le_max_right (1 : ℝ) (x.ofLp 2)]
    have hzHi_gt1 : (1 : ℝ) < zHi := by
      dsimp only [zHi]
      linarith [le_max_left (1 : ℝ) (x.ofLp 2)]
    have hj1 : JoinedIn (DecisionRegion archClassifier true) base xHi := by
      refine ⟨{
        toFun := fun s => (1 - (s : ℝ)) • base + (s : ℝ) • xHi
        continuous_toFun := ((continuous_const.sub continuous_subtype_val).smul continuous_const).add
          (continuous_subtype_val.smul continuous_const)
        source' := by simp
        target' := by simp }, fun s => ?_⟩
      change archClassifier ((1 - (s : ℝ)) • base + (s : ℝ) • xHi) = true
      simp only [archClassifier, decide_eq_true_eq]
      have hz_val : ((1 - (s : ℝ)) • base + (s : ℝ) • xHi).ofLp 2 =
          (1 - (s : ℝ)) * 1 + (s : ℝ) * zHi := by
        simp [base, xHi]
      rw [hz_val]
      have hz_ge1 : (1 : ℝ) ≤ (1 - (s : ℝ)) * 1 + (s : ℝ) * zHi := by
        nlinarith [s.2.1, s.2.2, hzHi_gt1]
      nlinarith [sq_nonneg (((1 - (s : ℝ)) • base + (s : ℝ) • xHi).ofLp 0)]
    have hj2 : JoinedIn (DecisionRegion archClassifier true) xHi x := by
      refine ⟨{
        toFun := fun s => (1 - (s : ℝ)) • xHi + (s : ℝ) • x
        continuous_toFun := ((continuous_const.sub continuous_subtype_val).smul continuous_const).add
          (continuous_subtype_val.smul continuous_const)
        source' := by simp
        target' := by simp }, fun s => ?_⟩
      change archClassifier ((1 - (s : ℝ)) • xHi + (s : ℝ) • x) = true
      simp only [archClassifier, decide_eq_true_eq]
      have hx0_val : ((1 - (s : ℝ)) • xHi + (s : ℝ) • x).ofLp 0 = x.ofLp 0 := by
        simp [xHi]; ring
      have hz_val : ((1 - (s : ℝ)) • xHi + (s : ℝ) • x).ofLp 2 =
          (1 - (s : ℝ)) * zHi + (s : ℝ) * x.ofLp 2 := by
        simp [xHi]
      rw [hx0_val, hz_val]
      have hz_ge : x.ofLp 2 ≤ (1 - (s : ℝ)) * zHi + (s : ℝ) * x.ofLp 2 := by
        nlinarith [s.2.1, s.2.2, hzHi_ge_x]
      linarith
    exact hj1.trans hj2
  exact ⟨hslice.1, hslice.2.1, hslice.2.2.1, hamb, hpc⟩

end ArchCounterexample

/-! ## Part III: Normalized Hyperboloid Boundary Algebra & Radial Scaling Injectivity -/

section BoundaryAlgebra

noncomputable section

/-- Hyperboloid eccentricity parameter `κ = A² D / (c - b)² - 1`, strictly positive in the
active biased regime `0 < |c - b| < A √D`. -/
def kappa (D A b c : ℝ) : ℝ :=
  A ^ 2 * D / (c - b) ^ 2 - 1

/-- Positive critical axial radius `√((D ε + s²) / κ)`. -/
def critRadius (D eps A b c s : ℝ) : ℝ :=
  Real.sqrt ((D * eps + s ^ 2) / kappa D A b c)

/-- Signed critical linear-readout threshold as a function of orthogonal norm `s`:
`c < sliceScore D eps A b t s ↔ critThreshold D eps A b c s < t` in the active biased regime. -/
def critThreshold (D eps A b c s : ℝ) : ℝ :=
  if b < c then critRadius D eps A b c s else -critRadius D eps A b c s

theorem kappa_pos (D A b c : ℝ) (hD : 0 < D)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) :
    0 < kappa D A b c := by
  have hsq_pos : 0 < (c - b) ^ 2 := sq_pos_of_ne_zero (abs_pos.mp hgap)
  have hsq_lt : (c - b) ^ 2 < A ^ 2 * D := by
    have h1 : |c - b| ^ 2 < (A * Real.sqrt D) ^ 2 :=
      sq_lt_sq' (by linarith [abs_nonneg (c - b)]) hact
    rwa [sq_abs, mul_pow, Real.sq_sqrt (le_of_lt hD)] at h1
  unfold kappa
  rwa [sub_pos, one_lt_div hsq_pos]

theorem critRadius_pos (D eps A b c s : ℝ) (hD : 0 < D) (heps : 0 < eps)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) :
    0 < critRadius D eps A b c s :=
  Real.sqrt_pos.mpr (div_pos (by nlinarith [mul_pos hD heps, sq_nonneg s])
    (kappa_pos D A b c hD hgap hact))

theorem critRadius_sq (D eps A b c s : ℝ) (hD : 0 < D) (heps : 0 < eps)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) :
    (critRadius D eps A b c s) ^ 2 = (D * eps + s ^ 2) / kappa D A b c :=
  Real.sq_sqrt (div_nonneg (by nlinarith [mul_pos hD heps, sq_nonneg s])
    (le_of_lt (kappa_pos D A b c hD hgap hact)))

theorem critRadius_strictMono_nonneg (D eps A b c s₁ s₂ : ℝ)
    (hD : 0 < D) (heps : 0 < eps)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D)
    (hs₁ : 0 ≤ s₁) (hlt : s₁ < s₂) :
    critRadius D eps A b c s₁ < critRadius D eps A b c s₂ := by
  have hk := kappa_pos D A b c hD hgap hact
  exact Real.sqrt_lt_sqrt
    (div_nonneg (by nlinarith [mul_pos hD heps, sq_nonneg s₁]) (le_of_lt hk))
    (div_lt_div_of_pos_right (by nlinarith) hk)

theorem critThreshold_inj_nonneg (D eps A b c s₁ s₂ : ℝ)
    (hD : 0 < D) (heps : 0 < eps)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D)
    (hs₁ : 0 ≤ s₁) (hs₂ : 0 ≤ s₂)
    (heq : critThreshold D eps A b c s₁ = critThreshold D eps A b c s₂) :
    s₁ = s₂ := by
  have hrad : critRadius D eps A b c s₁ = critRadius D eps A b c s₂ := by
    unfold critThreshold at heq; split_ifs at heq <;> linarith
  by_contra hne
  rcases lt_or_gt_of_ne hne with hlt | hgt
  · exact ne_of_lt (critRadius_strictMono_nonneg D eps A b c s₁ s₂ hD heps hgap hact hs₁ hlt) hrad
  · exact ne_of_gt (critRadius_strictMono_nonneg D eps A b c s₂ s₁ hD heps hgap hact hs₂ hgt) hrad

/-- **Hyperboloid Apex Bridge:**
In the active biased regime `0 < |b| < ‖w‖ √D`, `apexRadius D eps w b` equals
`critRadius D eps ‖w‖ b 0 0` identically. -/
theorem apexRadius_eq_critRadius_zero {E : Type*} [NormedAddCommGroup E]
    {D eps b : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps) (hb0 : b ≠ 0) (hact : |b| < ‖w‖ * Real.sqrt D) :
    apexRadius D eps w b = critRadius D eps ‖w‖ b 0 0 := by
  have hden : 0 < D * ‖w‖ ^ 2 - b ^ 2 := by
    have h1 : |b| ^ 2 < (‖w‖ * Real.sqrt D) ^ 2 :=
      sq_lt_sq' (by linarith [abs_nonneg b]) hact
    rw [sq_abs, mul_pow, Real.sq_sqrt hD.le] at h1
    linarith
  have hb2 : 0 < b ^ 2 := sq_pos_of_ne_zero hb0
  unfold apexRadius critRadius kappa
  have hinner : (D * eps + 0 ^ 2) / (‖w‖ ^ 2 * D / (0 - b) ^ 2 - 1) =
      (b ^ 2 * (eps * D)) / (D * ‖w‖ ^ 2 - b ^ 2) := by
    have h0b : (0 - b) ^ 2 = b ^ 2 := by ring
    rw [h0b]
    field_simp [hb2.ne', hden.ne']
    ring
  rw [hinner, Real.sqrt_div (by positivity), Real.sqrt_mul (sq_nonneg b), Real.sqrt_sq_eq_abs]

/-- **Exact Hyperboloid Decision Law in `(t, s)` Cylindrical Coordinates:**
In the active biased regime `0 < |c - b| < A √D`, the normalized slice score `sliceScore D eps A b t s`
exceeds `c` if and only if `critThreshold D eps A b c s < t`. -/
theorem score_gt_iff_critThreshold (D eps A b c t s : ℝ)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) :
    c < sliceScore D eps A b t s ↔ critThreshold D eps A b c s < t := by
  have hscale_pos : 0 < Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) :=
    sliceScale_pos D eps t s hD heps
  have hrad_nonneg : 0 ≤ eps + (t ^ 2 + s ^ 2) / D :=
    by linarith [div_nonneg (show 0 ≤ t ^ 2 + s ^ 2 by positivity) (le_of_lt hD)]
  have hscale_sq : (Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)) ^ 2 = eps + (t ^ 2 + s ^ 2) / D :=
    Real.sq_sqrt hrad_nonneg
  have hk := kappa_pos D A b c hD hgap hact
  have hcr_pos := critRadius_pos D eps A b c s hD heps hgap hact
  have hcr_sq := critRadius_sq D eps A b c s hD heps hgap hact
  have hcb_ne : c - b ≠ 0 := abs_pos.mp hgap
  have hfac_pos : 0 < (c - b) ^ 2 / D := div_pos (sq_pos_of_ne_zero hcb_ne) hD
  have hident : (A * t) ^ 2 - (c - b) ^ 2 * (eps + (t ^ 2 + s ^ 2) / D) =
      ((c - b) ^ 2 / D) * (kappa D A b c * t ^ 2 - (D * eps + s ^ 2)) := by
    have hD_ne : D ≠ 0 := ne_of_gt hD
    unfold kappa; field_simp; ring
  have hquad_equiv : (c - b) ^ 2 * (eps + (t ^ 2 + s ^ 2) / D) < (A * t) ^ 2 ↔
      (D * eps + s ^ 2) / kappa D A b c < t ^ 2 := by
    rw [div_lt_iff₀ hk]; constructor <;> intro h <;> nlinarith only [hident, hfac_pos, h]
  have hquad_rev : (A * t) ^ 2 < (c - b) ^ 2 * (eps + (t ^ 2 + s ^ 2) / D) ↔
      t ^ 2 < (D * eps + s ^ 2) / kappa D A b c := by
    rw [lt_div_iff₀ hk]; constructor <;> intro h <;> nlinarith only [hident, hfac_pos, h]
  have hstep : c < sliceScore D eps A b t s ↔
      (c - b) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) < A * t := by
    unfold sliceScore; rw [← sub_lt_iff_lt_add', lt_div_iff₀ hscale_pos]
  rw [hstep]; unfold critThreshold
  by_cases hbc : b < c
  · rw [if_pos hbc]
    have hL_pos : 0 < (c - b) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) :=
      mul_pos (sub_pos.mpr hbc) hscale_pos
    constructor
    · intro hlt
      have ht_pos : 0 < t := (mul_pos_iff_of_pos_left hA).mp (lt_trans hL_pos hlt)
      have hsq : ((c - b) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)) ^ 2 < (A * t) ^ 2 :=
        sq_lt_sq' (by linarith) hlt
      rw [mul_pow, hscale_sq] at hsq
      have ht2 : (critRadius D eps A b c s) ^ 2 < t ^ 2 := hcr_sq ▸ hquad_equiv.mp hsq
      nlinarith only [ht2, ht_pos, hcr_pos, sq_nonneg (t - critRadius D eps A b c s)]
    · intro hlt
      have ht_pos : 0 < t := lt_trans hcr_pos hlt
      have hsq := hquad_equiv.mpr (hcr_sq ▸ sq_lt_sq' (by linarith) hlt)
      rw [← hscale_sq, ← mul_pow] at hsq
      have hAt_pos : 0 < A * t := mul_pos hA ht_pos
      nlinarith only [hsq, hAt_pos, hL_pos,
        sq_nonneg (A * t - (c - b) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D))]
  · rw [if_neg hbc]
    have hcb : c < b := lt_of_le_of_ne (not_lt.mp hbc) fun h => hcb_ne (sub_eq_zero.mpr h)
    have hR_pos : 0 < (b - c) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) :=
      mul_pos (sub_pos.mpr hcb) hscale_pos
    have hrewrite : (c - b) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) < A * t ↔
        -(A * t) < (b - c) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) := by
      constructor <;> intro h <;> linarith
    rw [hrewrite]
    by_cases ht : 0 ≤ t
    · exact ⟨fun _ => by linarith, fun _ => by nlinarith only [hR_pos, mul_nonneg (le_of_lt hA) ht]⟩
    · push Not at ht
      have hAu_pos : 0 < -(A * t) := by nlinarith only [hA, ht]
      have hRsq : ((b - c) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)) ^ 2 =
          (c - b) ^ 2 * (eps + (t ^ 2 + s ^ 2) / D) := by rw [mul_pow, hscale_sq]; ring
      constructor
      · intro hlt
        have hsq : (-(A * t)) ^ 2 < ((b - c) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)) ^ 2 :=
          sq_lt_sq' (by linarith) hlt
        rw [neg_sq, hRsq] at hsq
        have ht2 : t ^ 2 < (critRadius D eps A b c s) ^ 2 := hcr_sq ▸ hquad_rev.mp hsq
        nlinarith only [ht2, ht, hcr_pos, sq_nonneg (t + critRadius D eps A b c s)]
      · intro hlt
        have ht2 : t ^ 2 < (D * eps + s ^ 2) / kappa D A b c := by
          rw [← hcr_sq]
          have hneg : (-t) ^ 2 < (critRadius D eps A b c s) ^ 2 :=
            sq_lt_sq' (by linarith) (by linarith)
          simpa using hneg
        have hsq' : (-(A * t)) ^ 2 < ((b - c) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)) ^ 2 := by
          rw [neg_sq, hRsq]; exact hquad_rev.mpr ht2
        nlinarith only [hsq', hR_pos, hAu_pos,
          sq_nonneg ((b - c) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) - -(A * t))]

/-- Exact hyperboloid decision law directly on any real inner-product space `E`. -/
theorem read_gt_iff_critThreshold {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b c : ℝ) (e x : E)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) (he : ‖e‖ = 1)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) :
    c < ballRead D eps A b e x ↔
      critThreshold D eps A b c ‖x - (inner ℝ e x) • e‖ < inner ℝ e x := by
  obtain ⟨hw, hrep⟩ := ballChart e x he
  have hread : ballRead D eps A b e x =
      sliceScore D eps A b (inner ℝ e x) ‖x - (inner ℝ e x) • e‖ := by
    conv_lhs => rw [← hrep]
    exact ballRead_chart D eps A b (inner ℝ e x) e (x - (inner ℝ e x) • e) he hw
  rw [hread]
  exact score_gt_iff_critThreshold D eps A b c (inner ℝ e x) ‖x - (inner ℝ e x) • e‖
    hD heps hA hgap hact

/-- Strict global saturation bound: because `eps > 0`, `|ballRead x - b| < A √D` strictly for
every `x : E`. -/
theorem abs_read_sub_bias_lt {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b : ℝ) (e x : E)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) (he : ‖e‖ = 1) :
    |ballRead D eps A b e x - b| < A * Real.sqrt D := by
  have hrad_pos : 0 < eps + ‖x‖ ^ 2 / D := by linarith [div_nonneg (sq_nonneg ‖x‖) (le_of_lt hD)]
  have hscale_pos : 0 < Real.sqrt (eps + ‖x‖ ^ 2 / D) := Real.sqrt_pos.mpr hrad_pos
  have hcs : |inner ℝ e x| ≤ ‖x‖ := by simpa [he] using abs_real_inner_le_norm e x
  have hsq : (inner ℝ e x) ^ 2 < D * (eps + ‖x‖ ^ 2 / D) := by
    have hcs2 : (inner ℝ e x) ^ 2 ≤ ‖x‖ ^ 2 := by
      rw [← sq_abs]; exact sq_le_sq' (by linarith [abs_nonneg (inner ℝ e x), norm_nonneg x]) hcs
    have hD_ne : D ≠ 0 := ne_of_gt hD
    have hmul : D * (eps + ‖x‖ ^ 2 / D) = D * eps + ‖x‖ ^ 2 := by field_simp
    linarith [mul_pos hD heps]
  have habs_lt : |inner ℝ e x| < Real.sqrt D * Real.sqrt (eps + ‖x‖ ^ 2 / D) := by
    have hprod : (Real.sqrt D * Real.sqrt (eps + ‖x‖ ^ 2 / D)) ^ 2 = D * (eps + ‖x‖ ^ 2 / D) := by
      rw [mul_pow, Real.sq_sqrt (le_of_lt hD), Real.sq_sqrt (le_of_lt hrad_pos)]
    have hpos : 0 < Real.sqrt D * Real.sqrt (eps + ‖x‖ ^ 2 / D) :=
      mul_pos (Real.sqrt_pos.mpr hD) hscale_pos
    have hsq' : |inner ℝ e x| ^ 2 < (Real.sqrt D * Real.sqrt (eps + ‖x‖ ^ 2 / D)) ^ 2 := by
      rw [sq_abs, hprod]; exact hsq
    nlinarith [sq_nonneg (Real.sqrt D * Real.sqrt (eps + ‖x‖ ^ 2 / D) - |inner ℝ e x|),
      abs_nonneg (inner ℝ e x)]
  unfold ballRead
  rw [add_sub_cancel_left, abs_div, abs_mul, abs_of_pos hA, abs_of_pos hscale_pos,
    div_lt_iff₀ hscale_pos]
  linarith [mul_lt_mul_of_pos_left habs_lt hA]

/-- Scale-invariance at zero bias-threshold gap (`c = b`): the positive denominator cancels out. -/
theorem read_gt_bias_iff {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b : ℝ) (e x : E) (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) :
    b < ballRead D eps A b e x ↔ 0 < inner ℝ e x := by
  have hscale_pos : 0 < Real.sqrt (eps + ‖x‖ ^ 2 / D) :=
    Real.sqrt_pos.mpr (by linarith [div_nonneg (sq_nonneg ‖x‖) (le_of_lt hD)])
  unfold ballRead
  rw [lt_add_iff_pos_right, div_pos_iff_of_pos_right hscale_pos, mul_pos_iff_of_pos_left hA]

/-- Exact algebraic lemma powering 2-D behavioral quotient collapse under radial scaling:
if `√(a + u) - √(a + v) = √(4a + u) - √(4a + v)` with `a > 0` and `u, v ≥ 0`, then `u = v`. -/
theorem sqrt_scale_diff_inj {a u v : ℝ} (ha : 0 < a) (hu : 0 ≤ u) (hv : 0 ≤ v)
    (heq : Real.sqrt (a + u) - Real.sqrt (a + v) =
      Real.sqrt (4 * a + u) - Real.sqrt (4 * a + v)) :
    u = v := by
  have hsum_lt : Real.sqrt (a + u) + Real.sqrt (a + v) <
      Real.sqrt (4 * a + u) + Real.sqrt (4 * a + v) :=
    add_lt_add (Real.sqrt_lt_sqrt (by linarith) (by linarith))
      (Real.sqrt_lt_sqrt (by linarith) (by linarith))
  have hprod1 : (Real.sqrt (a + u) - Real.sqrt (a + v)) *
      (Real.sqrt (a + u) + Real.sqrt (a + v)) = u - v := by
    nlinarith [Real.sq_sqrt (show 0 ≤ a + u by linarith),
      Real.sq_sqrt (show 0 ≤ a + v by linarith)]
  have hprod4 : (Real.sqrt (4 * a + u) - Real.sqrt (4 * a + v)) *
      (Real.sqrt (4 * a + u) + Real.sqrt (4 * a + v)) = u - v := by
    nlinarith [Real.sq_sqrt (show 0 ≤ 4 * a + u by linarith),
      Real.sq_sqrt (show 0 ≤ 4 * a + v by linarith)]
  rw [← heq] at hprod4
  by_contra hne
  rcases lt_or_gt_of_ne hne with hlt | hgt
  · have := Real.sqrt_lt_sqrt (show 0 ≤ a + u by linarith) (show a + u < a + v by linarith)
    nlinarith
  · have := Real.sqrt_lt_sqrt (show 0 ≤ a + v by linarith) (show a + v < a + u by linarith)
    nlinarith

/-- Equivalence between `(⟨e, x⟩, ‖x_⊥‖)` equality and `(⟨e, x⟩, ‖x‖²)` equality. -/
theorem dot_perpNorm_eq_iff_dot_normSq_eq {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (e x y : E) (he : ‖e‖ = 1) :
    (inner ℝ e x = inner ℝ e y ∧ ‖x - (inner ℝ e x) • e‖ = ‖y - (inner ℝ e y) • e‖) ↔
      (inner ℝ e x = inner ℝ e y ∧ ‖x‖ ^ 2 = ‖y‖ ^ 2) := by
  obtain ⟨hwx, hrepx⟩ := ballChart e x he
  obtain ⟨hwy, hrepy⟩ := ballChart e y he
  have hxsq : ‖x‖ ^ 2 = (inner ℝ e x) ^ 2 + ‖x - (inner ℝ e x) • e‖ ^ 2 := by
    conv_lhs => rw [← hrepx]
    exact orthogonal_sq e (x - (inner ℝ e x) • e) (inner ℝ e x) he hwx
  have hysq : ‖y‖ ^ 2 = (inner ℝ e y) ^ 2 + ‖y - (inner ℝ e y) • e‖ ^ 2 := by
    conv_lhs => rw [← hrepy]
    exact orthogonal_sq e (y - (inner ℝ e y) • e) (inner ℝ e y) he hwy
  constructor
  · rintro ⟨hdot, hperp⟩; exact ⟨hdot, by rw [hxsq, hysq, hperp, hdot]⟩
  · rintro ⟨hdot, hnsq⟩
    have hpsq : ‖x - (inner ℝ e x) • e‖ ^ 2 = ‖y - (inner ℝ e y) • e‖ ^ 2 := by
      linarith [hxsq, hysq, congrArg (· ^ 2) hdot]
    refine ⟨hdot, ?_⟩
    nlinarith [sq_nonneg (‖x - (inner ℝ e x) • e‖ - ‖y - (inner ℝ e y) • e‖),
      norm_nonneg (x - (inner ℝ e x) • e), norm_nonneg (y - (inner ℝ e y) • e)]

end

end BoundaryAlgebra

/-! ## Part IV: Exact 2-D Behavioral Quotient Collapse & Ball-Certificate Descent -/

section BehavioralQuotientCore

/-- Typed outcome doctrine for deterministic transition systems. -/
structure OutcomeDoctrine where
  Color : Type
  Generator : Color → Type
  LiveTag : {c : Color} → Generator c → Type
  target : {c : Color} → (a : Generator c) → LiveTag a → Color
  LiveLabel : {c : Color} → (a : Generator c) → LiveTag a → Type
  NonliveTag : {c : Color} → Generator c → Type
  NonlivePayload : {c : Color} → (a : Generator c) → NonliveTag a → Type
  hasExclusion : {c : Color} → Generator c → Bool

/-- Totalized transition outcome of one primitive generator on a color-indexed state carrier. -/
inductive Outcome (D : OutcomeDoctrine) (X : D.Color → Type)
    {c : D.Color} (a : D.Generator c) : Type where
  | live (tag : D.LiveTag a) (label : D.LiveLabel a tag) (next : X (D.target a tag))
  | nonlive (tag : D.NonliveTag a) (payload : D.NonlivePayload a tag)
  | excluded (witness : D.hasExclusion a = true)

namespace Outcome

variable {D : OutcomeDoctrine} {X Y : D.Color → Type} {c : D.Color} {a : D.Generator c}

def map (f : (d : D.Color) → X d → Y d) : Outcome D X a → Outcome D Y a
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

@[simp] theorem map_id (u : Outcome D X a) : map (fun _ x => x) u = u := by
  cases u <;> rfl

@[simp] theorem map_comp {Z : D.Color → Type} (f : (d : D.Color) → X d → Y d)
    (g : (d : D.Color) → Y d → Z d) (u : Outcome D X a) :
    map (fun d x => g d (f d x)) u = map g (map f u) := by
  cases u <;> rfl

inductive Rel (R : (d : D.Color) → X d → Y d → Prop) :
    Outcome D X a → Outcome D Y a → Prop where
  | live (tag : D.LiveTag a) (label : D.LiveLabel a tag)
      {x : X (D.target a tag)} {y : Y (D.target a tag)} (related : R _ x y) :
      Rel R (.live tag label x) (.live tag label y)
  | nonlive (tag : D.NonliveTag a) (payload : D.NonlivePayload a tag) :
      Rel R (.nonlive tag payload) (.nonlive tag payload)
  | excluded (left right : D.hasExclusion a = true) :
      Rel R (.excluded left) (.excluded right)

theorem Rel.mono {R S : (d : D.Color) → X d → Y d → Prop}
    (h : ∀ d x y, R d x y → S d x y) {u : Outcome D X a} {v : Outcome D Y a} :
    Rel R u v → Rel S u v
  | .live tag label related => .live tag label (h _ _ _ related)
  | .nonlive tag payload => .nonlive tag payload
  | .excluded left right => .excluded left right

theorem rel_kernel_iff_map_eq (f : (d : D.Color) → X d → Y d) (u v : Outcome D X a) :
    Rel (fun d x y => f d x = f d y) u v ↔ map f u = map f v := by
  constructor
  · intro huv
    cases huv with
    | live tag label related =>
        exact congrArg (fun next => (.live tag label next : Outcome D Y a)) related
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

theorem rel_forall_iff {ι : Type} (i0 : ι)
    (R : ι → (c : D.Color) → X c → Y c → Prop)
    (u : Outcome D X a) (v : Outcome D Y a) :
    Rel (fun d x y => ∀ i, R i d x y) u v ↔ ∀ i, Rel (R i) u v := by
  refine ⟨fun huv i => Rel.mono (fun _ _ _ hxy => hxy i) huv, fun h => ?_⟩
  cases h0 : h i0 with
  | live tag label _ => exact .live tag label fun i => by cases h i with | live _ _ hi => exact hi
  | nonlive tag payload => exact .nonlive tag payload
  | excluded left right => exact .excluded left right

end Outcome

/-- Admitted generator subset inside an outcome doctrine. -/
structure GeneratorRoster (D : OutcomeDoctrine) where
  Admitted : {c : D.Color} → D.Generator c → Prop

abbrev GeneratorRoster.Generator {D : OutcomeDoctrine} (G : GeneratorRoster D) (c : D.Color) :=
  {a : D.Generator c // G.Admitted a}

/-- Observation signature attached to an outcome doctrine. -/
structure ObservationDoctrine (D : OutcomeDoctrine) where
  Name : D.Color → Type
  Value : {c : D.Color} → Name c → Type

/-- Deterministic transition system over an outcome, generator, and observation doctrine. -/
structure DeterministicSystem (D : OutcomeDoctrine) (G : GeneratorRoster D)
    (O : ObservationDoctrine D) where
  State : D.Color → Type
  observe : {c : D.Color} → (i : O.Name c) → State c → O.Value i
  evaluate : {c : D.Color} → (a : G.Generator c) → State c → Outcome D State a.1

section SystemTheory

variable {D : OutcomeDoctrine} {G : GeneratorRoster D} {O : ObservationDoctrine D}

/-- Structure-preserving morphism between deterministic systems. -/
structure SystemHom (X Y : DeterministicSystem D G O) where
  toState : (c : D.Color) → X.State c → Y.State c
  observe_naturality : ∀ {c : D.Color} (i : O.Name c) (x : X.State c),
    Y.observe i (toState c x) = X.observe i x
  evaluate_naturality : ∀ {c : D.Color} (a : G.Generator c) (x : X.State c),
    Outcome.map toState (X.evaluate a x) = Y.evaluate a (toState c x)

theorem SystemHom.ext {X Y : DeterministicSystem D G O} {f g : SystemHom X Y}
    (h : ∀ c x, f.toState c x = g.toState c x) : f = g := by
  cases f with | mk f _ _ =>
  cases g with | mk g _ _ =>
  have hfg : f = g := funext fun c => funext (h c)
  cases hfg; rfl

def SystemHom.comp {X Y Z : DeterministicSystem D G O}
    (g : SystemHom Y Z) (f : SystemHom X Y) : SystemHom X Z where
  toState := fun c x => g.toState c (f.toState c x)
  observe_naturality := fun i x => (g.observe_naturality i _).trans (f.observe_naturality i x)
  evaluate_naturality := fun a x => by
    rw [Outcome.map_comp, f.evaluate_naturality, g.evaluate_naturality]

abbrev RelationFamily (X : DeterministicSystem D G O) :=
  (c : D.Color) → X.State c → X.State c → Prop

def PresentEquivalent (X : DeterministicSystem D G O) (c : D.Color) (x y : X.State c) : Prop :=
  ∀ i : O.Name c, X.observe i x = X.observe i y

def FutureStep (X : DeterministicSystem D G O) (R : RelationFamily X) : RelationFamily X :=
  fun c x y =>
    PresentEquivalent X c x y ∧
      ∀ a : G.Generator c, Outcome.Rel R (X.evaluate a x) (X.evaluate a y)

def DepthRelation (X : DeterministicSystem D G O) : Nat → RelationFamily X
  | 0 => PresentEquivalent X
  | Nat.succ n => FutureStep X (DepthRelation X n)

/-- Complete finite-horizon behavioral equivalence: agreement on observations across all finite
generator sequences. -/
def FutureEquivalent (X : DeterministicSystem D G O) : RelationFamily X :=
  fun c x y => ∀ n, DepthRelation X n c x y

theorem depthRelation_refl (X : DeterministicSystem D G O) (n : Nat) (c : D.Color)
    (x : X.State c) : DepthRelation X n c x x := by
  induction n generalizing c x with
  | zero => intro _; rfl
  | succ n ih =>
    refine ⟨fun _ => rfl, fun a => ?_⟩
    cases X.evaluate a x with
    | live tag label next => exact .live tag label (ih _ next)
    | nonlive tag payload => exact .nonlive tag payload
    | excluded witness => exact .excluded witness witness

theorem depthRelation_symm (X : DeterministicSystem D G O) (n : Nat) {c : D.Color}
    {x y : X.State c} (h : DepthRelation X n c x y) : DepthRelation X n c y x := by
  induction n generalizing c x y with
  | zero => intro i; exact (h i).symm
  | succ n ih =>
    refine ⟨fun i => (h.1 i).symm, fun a => ?_⟩
    have ha := h.2 a
    generalize X.evaluate a x = u at ha ⊢
    generalize X.evaluate a y = v at ha ⊢
    cases ha with
    | live tag label rel => exact .live tag label (ih rel)
    | nonlive tag payload => exact .nonlive tag payload
    | excluded l r => exact .excluded r l

theorem depthRelation_trans (X : DeterministicSystem D G O) (n : Nat) {c : D.Color}
    {x y z : X.State c} (hxy : DepthRelation X n c x y) (hyz : DepthRelation X n c y z) :
    DepthRelation X n c x z := by
  induction n generalizing c x y z with
  | zero => intro i; exact (hxy i).trans (hyz i)
  | succ n ih =>
    refine ⟨fun i => (hxy.1 i).trans (hyz.1 i), fun a => ?_⟩
    have h1 := hxy.2 a
    have h2 := hyz.2 a
    generalize X.evaluate a x = u at h1 ⊢
    generalize X.evaluate a y = v at h1 h2
    generalize X.evaluate a z = w at h2 ⊢
    cases h1 with
    | live tag label r1 =>
      cases h2 with
      | live _ _ r2 => exact .live tag label (ih r1 r2)
    | nonlive tag payload =>
      cases h2 with
      | nonlive _ _ => exact .nonlive tag payload
    | excluded l _ =>
      cases h2 with
      | excluded _ r => exact .excluded l r

theorem futureEquivalent_refl (X : DeterministicSystem D G O) (c : D.Color) (x : X.State c) :
    FutureEquivalent X c x x := fun n => depthRelation_refl X n c x

theorem futureEquivalent_symm (X : DeterministicSystem D G O) {c : D.Color} {x y : X.State c}
    (h : FutureEquivalent X c x y) : FutureEquivalent X c y x :=
  fun n => depthRelation_symm X n (h n)

theorem futureEquivalent_trans (X : DeterministicSystem D G O) {c : D.Color} {x y z : X.State c}
    (hxy : FutureEquivalent X c x y) (hyz : FutureEquivalent X c y z) :
    FutureEquivalent X c x z :=
  fun n => depthRelation_trans X n (hxy n) (hyz n)

theorem futureEquivalent_step (X : DeterministicSystem D G O) {c : D.Color} {x y : X.State c}
    (h : FutureEquivalent X c x y) (a : G.Generator c) :
    Outcome.Rel (FutureEquivalent X) (X.evaluate a x) (X.evaluate a y) :=
  (Outcome.rel_forall_iff 0 (fun n => DepthRelation X n) (X.evaluate a x) (X.evaluate a y)).2
    fun n => (h (Nat.succ n)).2 a

/-- Sound behavioral congruence: an equivalence relation preserved by all generators and refining
present observations. -/
structure IsSoundFutureCongruence (X : DeterministicSystem D G O) (R : RelationFamily X) : Prop where
  refl : ∀ c x, R c x x
  symm : ∀ c x y, R c x y → R c y x
  trans : ∀ c x y z, R c x y → R c y z → R c x z
  stable : ∀ {c : D.Color} (a : G.Generator c) {x y : X.State c},
    R c x y → Outcome.Rel R (X.evaluate a x) (X.evaluate a y)
  observes : ∀ {c : D.Color} {x y : X.State c}, R c x y → PresentEquivalent X c x y

theorem soundCongruence_le_futureEquivalent {X : DeterministicSystem D G O} {R : RelationFamily X}
    (hR : IsSoundFutureCongruence X R) :
    ∀ c x y, R c x y → FutureEquivalent X c x y := by
  intro c x y hxy n
  induction n generalizing c x y with
  | zero => exact hR.observes hxy
  | succ n ih =>
      exact ⟨hR.observes hxy, fun a => Outcome.Rel.mono (fun d u v => ih d u v) (hR.stable a hxy)⟩

theorem homKernel_sound {X Y : DeterministicSystem D G O} (f : SystemHom X Y) :
    IsSoundFutureCongruence X (fun c x y => f.toState c x = f.toState c y) where
  refl := fun _ _ => rfl
  symm := fun _ _ _ h => h.symm
  trans := fun _ _ _ _ h1 h2 => h1.trans h2
  stable := fun a _ _ hxy =>
    (Outcome.rel_kernel_iff_map_eq f.toState (X.evaluate a _) (X.evaluate a _)).2
      (by rw [f.evaluate_naturality, f.evaluate_naturality, hxy])
  observes := fun hxy i => by
    rw [← f.observe_naturality i _, ← f.observe_naturality i _]
    exact congrArg (Y.observe i) hxy

def futureSetoid (X : DeterministicSystem D G O) (c : D.Color) : Setoid (X.State c) where
  r := FutureEquivalent X c
  iseqv := ⟨futureEquivalent_refl X c, futureEquivalent_symm X, futureEquivalent_trans X⟩

/-- Terminal behavioral-quotient state space `X_c / FutureEquivalent`. -/
def BehavioralState (X : DeterministicSystem D G O) (c : D.Color) : Type :=
  Quotient (futureSetoid X c)

/-- Canonical projection onto the behavioral quotient. -/
def behavioralQuotient (X : DeterministicSystem D G O) (c : D.Color) :
    X.State c → BehavioralState X c :=
  Quotient.mk (futureSetoid X c)

theorem behavioralQuotient_eq_iff (X : DeterministicSystem D G O) (c : D.Color)
    (x y : X.State c) :
    behavioralQuotient X c x = behavioralQuotient X c y ↔ FutureEquivalent X c x y :=
  ⟨Quotient.exact, fun h => Quotient.sound h⟩

def behavioralObserve (X : DeterministicSystem D G O) {c : D.Color} (i : O.Name c) :
    BehavioralState X c → O.Value i :=
  Quotient.lift (X.observe i) (fun _ _ hxy => hxy 0 i)

def behavioralEvaluate (X : DeterministicSystem D G O) {c : D.Color} (a : G.Generator c) :
    BehavioralState X c → Outcome D (BehavioralState X) a.1 :=
  Quotient.lift
    (fun x => Outcome.map (behavioralQuotient X) (X.evaluate a x))
    (fun x y hxy =>
      (Outcome.rel_kernel_iff_map_eq (behavioralQuotient X) (X.evaluate a x) (X.evaluate a y)).1
        (Outcome.Rel.mono (fun _ _ _ huv => Quotient.sound huv) (futureEquivalent_step X hxy a)))

def behavioralSystem (X : DeterministicSystem D G O) : DeterministicSystem D G O where
  State := BehavioralState X
  observe := behavioralObserve X
  evaluate := behavioralEvaluate X

def behavioralProjection (X : DeterministicSystem D G O) : SystemHom X (behavioralSystem X) where
  toState := behavioralQuotient X
  observe_naturality := fun _ _ => rfl
  evaluate_naturality := fun _ _ => rfl

/-- Universal quotient elimination interface (without choosing sections). -/
structure EffectiveQuotientMap (Source Target : D.Color → Type)
    (q : (c : D.Color) → Source c → Target c) where
  surjective : ∀ c, Function.Surjective (q c)
  descend :
    ∀ (P : D.Color → Type) (f : (c : D.Color) → Source c → P c),
      (∀ c x y, q c x = q c y → f c x = f c y) → (c : D.Color) → Target c → P c
  descend_comp :
    ∀ (P : D.Color → Type) (f : (c : D.Color) → Source c → P c)
      (h : ∀ c x y, q c x = q c y → f c x = f c y) (c : D.Color) (x : Source c),
      descend P f h c (q c x) = f c x

/-- Realized effective quotient of a fixed deterministic system `X`. -/
structure RealizedQuotient (X : DeterministicSystem D G O) where
  target : DeterministicSystem D G O
  projection : SystemHom X target
  effective : EffectiveQuotientMap X.State target.State projection.toState

/-- **Terminality of the Behavioral Quotient:**
Every effective realized quotient of `X` factors uniquely onto `behavioralSystem X`. -/
theorem behavioral_terminal_effective_quotient {X : DeterministicSystem D G O}
    (Z : RealizedQuotient X) :
    ∃ h : SystemHom Z.target (behavioralSystem X),
      SystemHom.comp h Z.projection = behavioralProjection X ∧
      ∀ h' : SystemHom Z.target (behavioralSystem X),
        SystemHom.comp h' Z.projection = behavioralProjection X → h' = h := by
  let toSt : (c : D.Color) → Z.target.State c → BehavioralState X c :=
    Z.effective.descend (BehavioralState X) (behavioralQuotient X)
      (fun c x y hxy => Quotient.sound
        (soundCongruence_le_futureEquivalent (homKernel_sound Z.projection) c x y hxy))
  have hcomp_pt : ∀ c x, toSt c (Z.projection.toState c x) = behavioralQuotient X c x :=
    fun c x => Z.effective.descend_comp _ _ _ c x
  let factor : SystemHom Z.target (behavioralSystem X) :=
    { toState := toSt
      observe_naturality := fun {c} i z => by
        rcases Z.effective.surjective c z with ⟨x, rfl⟩
        rw [hcomp_pt]
        exact (Z.projection.observe_naturality i x).symm
      evaluate_naturality := fun {c} a z => by
        rcases Z.effective.surjective c z with ⟨x, rfl⟩
        change Outcome.map toSt (Z.target.evaluate a (Z.projection.toState c x)) =
          behavioralEvaluate X a (toSt c (Z.projection.toState c x))
        rw [hcomp_pt, ← Z.projection.evaluate_naturality a x, ← Outcome.map_comp]
        change Outcome.map (fun d y => toSt d (Z.projection.toState d y)) (X.evaluate a x) =
          Outcome.map (behavioralQuotient X) (X.evaluate a x)
        have hfn : (fun d y => toSt d (Z.projection.toState d y)) = behavioralQuotient X :=
          funext fun d => funext fun y => hcomp_pt d y
        rw [hfn] }
  refine ⟨factor, SystemHom.ext hcomp_pt, fun h' hh' => SystemHom.ext fun c z => ?_⟩
  rcases Z.effective.surjective c z with ⟨x, rfl⟩
  have hx := congrArg (fun k : SystemHom X (behavioralSystem X) => k.toState c x) hh'
  exact hx.trans (hcomp_pt c x).symm

end SystemTheory

end BehavioralQuotientCore

/-! ### Exact 2-D Slice Behavioral Quotient Collapse & Ball-Certificate Descent -/

section Slice2DSystem

noncomputable section

/-- Generators of the orthogonal-invariant / slice-preserving affine-radial semigroup:
`(α, lam)` acts by `x ↦ lam • x + α • e` (readout-axis shift + positive radial scaling). -/
def sliceDoctrine : OutcomeDoctrine where
  Color := Unit
  Generator := fun _ => ℝ × {lam : ℝ // 0 < lam}
  LiveTag := fun _ => Unit
  target := fun _ _ => ()
  LiveLabel := fun _ _ => Unit
  NonliveTag := fun _ => PEmpty
  NonlivePayload := fun _ t => PEmpty.elim t
  hasExclusion := fun _ => false

def sliceRoster : GeneratorRoster sliceDoctrine where
  Admitted := fun _ => True

def sliceObs : ObservationDoctrine sliceDoctrine where
  Name := fun _ => Unit
  Value := fun _ => Bool

open Classical in
/-- Normalized linear-readout deterministic system under slice-preserving generators
`x ↦ lam • x + α • e` (`lam > 0`). -/
def sliceNormalizedSystem {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b c : ℝ) (e : E) :
    DeterministicSystem sliceDoctrine sliceRoster sliceObs where
  State := fun _ => E
  observe := fun _ x => decide (c < ballRead D eps A b e x)
  evaluate := fun {_} a x =>
    Outcome.live () () (a.1.2.1 • x + a.1.1 • e)

/-- The 2-D cylindrical coordinate carrier `ℝ × {s : ℝ // 0 ≤ s}`. -/
abbrev SliceCoord : Type := ℝ × {s : ℝ // 0 ≤ s}

open Classical in
/-- Realized 2-D coordinate system directly observing `sliceScore D eps A b t s`. -/
def sliceCoordinateSystem (D eps A b c : ℝ) :
    DeterministicSystem sliceDoctrine sliceRoster sliceObs where
  State := fun _ => SliceCoord
  observe := fun _ p => decide (c < sliceScore D eps A b p.1 p.2.1)
  evaluate := fun {_} a p =>
    Outcome.live () ()
      (a.1.2.1 * p.1 + a.1.1, ⟨a.1.2.1 * p.2.1, mul_nonneg (le_of_lt a.1.2.2) p.2.2⟩)

/-- Canonical 2-D cylindrical projection `x ↦ (⟨e, x⟩, ‖x - ⟨e, x⟩ • e‖)`. -/
def sliceCoords {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E] (e : E) (x : E) :
    SliceCoord :=
  (inner ℝ e x, ⟨‖x - (inner ℝ e x) • e‖, norm_nonneg _⟩)

private theorem slice_affine_coords {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (e z : E) (he : ‖e‖ = 1) (α lam : ℝ) (hlam : 0 < lam) :
    inner ℝ e (lam • z + α • e) = lam * inner ℝ e z + α ∧
      ‖(lam • z + α • e) - (inner ℝ e (lam • z + α • e)) • e‖ =
        lam * ‖z - (inner ℝ e z) • e‖ := by
  have hdot : inner ℝ e (lam • z + α • e) = lam * inner ℝ e z + α := by
    rw [inner_add_right, real_inner_smul_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq, he]
    ring
  refine ⟨hdot, ?_⟩
  have hsub : (lam • z + α • e) - (inner ℝ e (lam • z + α • e)) • e =
      lam • (z - (inner ℝ e z) • e) := by
    rw [hdot, add_smul, mul_smul, smul_sub]; abel
  rw [hsub, norm_smul, Real.norm_eq_abs, abs_of_pos hlam]

/-- System morphism from `sliceNormalizedSystem` onto `sliceCoordinateSystem`. -/
def sliceProjection {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b c : ℝ) (e : E) (he : ‖e‖ = 1) :
    SystemHom (sliceNormalizedSystem D eps A b c e) (sliceCoordinateSystem D eps A b c) where
  toState := fun _ x => sliceCoords e x
  observe_naturality := by
    intro _ _ x
    let x' : E := x
    simp only [sliceNormalizedSystem, sliceCoordinateSystem, sliceCoords]
    obtain ⟨hw, hrep⟩ := ballChart e x' he
    have hread : ballRead D eps A b e x' =
        sliceScore D eps A b (inner ℝ e x') ‖x' - (inner ℝ e x') • e‖ := by
      conv_lhs => rw [← hrep]
      exact ballRead_chart D eps A b (inner ℝ e x') e (x' - (inner ℝ e x') • e) he hw
    rw [hread]
  evaluate_naturality := by
    intro _ a x
    let x' : E := x
    obtain ⟨hdot, hperp⟩ := slice_affine_coords e x' he a.1.1 a.1.2.1 a.1.2.2
    change Outcome.live (D := sliceDoctrine)
        (X := (sliceCoordinateSystem D eps A b c).State) (a := a.1) () ()
        (sliceCoords e (a.1.2.1 • x' + a.1.1 • e)) =
      Outcome.live (D := sliceDoctrine)
        (X := (sliceCoordinateSystem D eps A b c).State) (a := a.1) () ()
        (a.1.2.1 * (sliceCoords e x').1 + a.1.1,
          ⟨a.1.2.1 * (sliceCoords e x').2.1, mul_nonneg (le_of_lt a.1.2.2) (sliceCoords e x').2.2⟩)
    exact congrArg _ (Prod.ext hdot (Subtype.ext hperp))

/-- Explicit right-inverse lifting `(t, s) ↦ t • e + s • u` using a perpendicular unit witness `u`. -/
theorem sliceCoords_lift {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (e u : E) (he : ‖e‖ = 1) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) (p : SliceCoord) :
    sliceCoords e (p.1 • e + p.2.1 • u) = p := by
  have hdot : inner ℝ e (p.1 • e + p.2.1 • u) = p.1 := by
    rw [inner_add_right, real_inner_smul_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq, he, heu]
    ring
  refine Prod.ext hdot (Subtype.ext ?_)
  change ‖(p.1 • e + p.2.1 • u) - (inner ℝ e (p.1 • e + p.2.1 • u)) • e‖ = p.2.1
  rw [hdot, add_sub_cancel_left, norm_smul, Real.norm_eq_abs, abs_of_nonneg p.2.2, hu, mul_one]

/-- When `E` has a perpendicular unit witness `u` (`dim E ≥ 2`), `sliceProjection` is an
`EffectiveQuotientMap` onto `SliceCoord`. -/
def sliceEffectiveQuotient {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b c : ℝ) (e u : E)
    (he : ‖e‖ = 1) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) :
    EffectiveQuotientMap (sliceNormalizedSystem D eps A b c e).State
      (sliceCoordinateSystem D eps A b c).State
      (sliceProjection D eps A b c e he).toState where
  surjective := fun _ (p : SliceCoord) => ⟨p.1 • e + p.2.1 • u, sliceCoords_lift e u he hu heu p⟩
  descend := fun _ f _ k (p : SliceCoord) => f k (p.1 • e + p.2.1 • u)
  descend_comp := fun _ _ h k (x : E) => h k _ x (sliceCoords_lift e u he hu heu (sliceCoords e x))

/-- The 2-D `(t, s)` coordinate system as a `RealizedQuotient` of `sliceNormalizedSystem`. -/
def sliceRealizedQuotient {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b c : ℝ) (e u : E)
    (he : ‖e‖ = 1) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) :
    RealizedQuotient (sliceNormalizedSystem D eps A b c e) where
  target := sliceCoordinateSystem D eps A b c
  projection := sliceProjection D eps A b c e he
  effective := sliceEffectiveQuotient D eps A b c e u he hu heu

/-- Unique factorization of the realized 2-D quotient onto the terminal behavioral quotient. -/
theorem slice_behavioral_terminal {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b c : ℝ) (e u : E)
    (he : ‖e‖ = 1) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) :
    ∃ h : SystemHom (sliceCoordinateSystem D eps A b c)
        (behavioralSystem (sliceNormalizedSystem D eps A b c e)),
      SystemHom.comp h (sliceProjection D eps A b c e he) =
        behavioralProjection (sliceNormalizedSystem D eps A b c e) ∧
      ∀ h' : SystemHom (sliceCoordinateSystem D eps A b c)
          (behavioralSystem (sliceNormalizedSystem D eps A b c e)),
        SystemHom.comp h' (sliceProjection D eps A b c e he) =
          behavioralProjection (sliceNormalizedSystem D eps A b c e) →
          h' = h :=
  behavioral_terminal_effective_quotient (sliceRealizedQuotient D eps A b c e u he hu heu)

/-- **Exact 2-D Behavioral Quotient Collapse (`(⟨e, x⟩, ‖x_⊥‖)` Form):**
Under slice-preserving generators (`x ↦ lam • x + α • e`, `lam > 0`) in the active biased regime
`0 < |c - b| < A √D`, two states are `FutureEquivalent` if and only if their 2-D cylindrical
coordinates `(⟨e, x⟩, ‖x_⊥‖)` are identical. -/
theorem slice_futureEquivalent_iff_coords {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b c : ℝ) (e x y : E)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) (he : ‖e‖ = 1)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) :
    FutureEquivalent (sliceNormalizedSystem D eps A b c e) () x y ↔
      sliceCoords e x = sliceCoords e y := by
  constructor
  · intro hfe
    let tx := inner ℝ e x; let sx := ‖x - tx • e‖
    let ty := inner ℝ e y; let sy := ‖y - ty • e‖
    have hshift : ∀ lam : ℝ, 0 < lam →
        critThreshold D eps A b c (lam * sx) - lam * tx =
          critThreshold D eps A b c (lam * sy) - lam * ty := by
      intro lam hlam; by_contra hne
      let α := ((critThreshold D eps A b c (lam * sx) - lam * tx) +
        (critThreshold D eps A b c (lam * sy) - lam * ty)) / 2
      cases (hfe 1).2 ⟨(α, ⟨lam, hlam⟩), trivial⟩ with
      | live _ _ hrel =>
        have hiff : (c < ballRead D eps A b e (lam • x + α • e)) ↔
            (c < ballRead D eps A b e (lam • y + α • e)) := by
          simpa [sliceNormalizedSystem] using congrArg (· = true) (hrel ())
        rw [read_gt_iff_critThreshold D eps A b c e _ hD heps hA he hgap hact,
          read_gt_iff_critThreshold D eps A b c e _ hD heps hA he hgap hact] at hiff
        obtain ⟨hdx, hpx⟩ := slice_affine_coords e x he α lam hlam
        obtain ⟨hdy, hpy⟩ := slice_affine_coords e y he α lam hlam
        rw [hpx, hdx, hpy, hdy] at hiff
        rcases lt_or_gt_of_ne hne with hlt | hgt
        · exact (show ¬ (critThreshold D eps A b c (lam * sy) < lam * ty + α) by dsimp [α]; linarith)
            (hiff.mp (by dsimp [α]; linarith))
        · exact (show ¬ (critThreshold D eps A b c (lam * sx) < lam * tx + α) by dsimp [α]; linarith)
            (hiff.mpr (by dsimp [α]; linarith))
    have h1 := hshift 1 (by norm_num); simp only [one_mul] at h1
    have h2 := hshift 2 (by norm_num)
    have hrad_rel : critRadius D eps A b c (2 * sx) - critRadius D eps A b c (2 * sy) =
        2 * (critRadius D eps A b c sx - critRadius D eps A b c sy) := by
      unfold critThreshold at h1 h2; split_ifs at h1 h2 <;> linarith
    have hk := kappa_pos D A b c hD hgap hact
    have h2r : ∀ s : ℝ, 2 * critRadius D eps A b c s =
        Real.sqrt (4 * (D * eps / kappa D A b c) + 4 * s ^ 2 / kappa D A b c) := fun s => by
      unfold critRadius
      rw [show 4 * (D * eps / kappa D A b c) + 4 * s ^ 2 / kappa D A b c =
        2 ^ 2 * ((D * eps + s ^ 2) / kappa D A b c) by ring,
        Real.sqrt_mul (by norm_num), Real.sqrt_sq (by norm_num)]
    have hr2 : ∀ s : ℝ, critRadius D eps A b c (2 * s) =
        Real.sqrt (D * eps / kappa D A b c + 4 * s ^ 2 / kappa D A b c) := fun s => by
      unfold critRadius; congr 1; ring
    have huv : 4 * sx ^ 2 / kappa D A b c = 4 * sy ^ 2 / kappa D A b c :=
      sqrt_scale_diff_inj (div_pos (mul_pos hD heps) hk) (by positivity) (by positivity)
        (by rw [← hr2 sx, ← hr2 sy, ← h2r sx, ← h2r sy]; linarith)
    have hsx_sq : sx ^ 2 = sy ^ 2 := by
      have hmul := congrArg (· * kappa D A b c) huv
      simp only [div_mul_cancel₀ _ (ne_of_gt hk)] at hmul; linarith
    have hs_eq : sx = sy := by
      nlinarith [sq_nonneg (sx - sy), norm_nonneg (x - tx • e), norm_nonneg (y - ty • e)]
    have ht_eq : tx = ty := by rw [hs_eq] at h1; linarith
    exact Prod.ext ht_eq (Subtype.ext hs_eq)
  · intro heq
    exact soundCongruence_le_futureEquivalent
      (homKernel_sound (sliceProjection D eps A b c e he)) () x y heq

/-- **Exact 2-D Behavioral Quotient Collapse (`(⟨e, x⟩, ‖x‖²)` Form):**
`FutureEquivalent x y ↔ ⟨e, x⟩ = ⟨e, y⟩ ∧ ‖x‖² = ‖y‖²`. -/
theorem slice_futureEquivalent_iff_dot_normSq {E : Type}
    [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b c : ℝ) (e x y : E)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) (he : ‖e‖ = 1)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) :
    FutureEquivalent (sliceNormalizedSystem D eps A b c e) () x y ↔
      inner ℝ e x = inner ℝ e y ∧ ‖x‖ ^ 2 = ‖y‖ ^ 2 := by
  rw [slice_futureEquivalent_iff_coords D eps A b c e x y hD heps hA he hgap hact]
  have hprod : sliceCoords e x = sliceCoords e y ↔
      inner ℝ e x = inner ℝ e y ∧ ‖x - (inner ℝ e x) • e‖ = ‖y - (inner ℝ e y) • e‖ :=
    ⟨fun h => ⟨congrArg Prod.fst h, congrArg (fun p => p.2.1) h⟩,
     fun ⟨h1, h2⟩ => Prod.ext h1 (Subtype.ext h2)⟩
  rw [hprod]
  exact dot_perpNorm_eq_iff_dot_normSq_eq e x y he

/-- **1-D Sufficiency Failure under Slice-Preserving Generators:**
Any two states with distinct squared norms fail behavioral equivalence even when their 1-D axial
projections `⟨e, x⟩ = ⟨e, y⟩` agree. -/
theorem slice_1D_sufficiency_failure {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b c : ℝ) (e x y : E)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) (he : ‖e‖ = 1)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D)
    (hnorm : ‖x‖ ^ 2 ≠ ‖y‖ ^ 2) :
    ¬ FutureEquivalent (sliceNormalizedSystem D eps A b c e) () x y := fun hfe =>
  hnorm ((slice_futureEquivalent_iff_dot_normSq D eps A b c e x y hD heps hA he hgap hact).mp hfe).2

/-- **Exact 2-D Behavioral Quotient Equivalence (`BehavioralState ≃ ℝ × {s : ℝ // 0 ≤ s}`):**
With any perpendicular unit witness `u` (`dim E ≥ 2`), the terminal behavioral quotient of
`sliceNormalizedSystem` is canonically bijective to the 2-D cylindrical half-plane `SliceCoord`. -/
def slice_behavioral_equiv_2d {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b c : ℝ) (e u : E)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A)
    (he : ‖e‖ = 1) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) :
    BehavioralState (sliceNormalizedSystem D eps A b c e) () ≃ SliceCoord where
  toFun := Quotient.lift (fun (x : E) => sliceCoords e x) (fun x y hfe =>
    (slice_futureEquivalent_iff_coords D eps A b c e x y hD heps hA he hgap hact).mp hfe)
  invFun := fun p => behavioralQuotient (sliceNormalizedSystem D eps A b c e) () (p.1 • e + p.2.1 • u)
  left_inv := fun q => Quotient.inductionOn q fun (x : E) =>
    (behavioralQuotient_eq_iff (sliceNormalizedSystem D eps A b c e) ()
      ((sliceCoords e x).1 • e + (sliceCoords e x).2.1 • u) x).mpr
      ((slice_futureEquivalent_iff_coords D eps A b c e _ x hD heps hA he hgap hact).mpr
        (sliceCoords_lift e u he hu heu (sliceCoords e x)))
  right_inv := fun p => sliceCoords_lift e u he hu heu p

/-- **Weak Ball-Certificate Invariance across Behavioral Equivalence:**
Two future-equivalent states share identical ball-wide weak normalized-readout certifications for
every radius `r` and every threshold `c'`. -/
theorem slice_futureEquivalent_ball_threshold_iff {E : Type}
    [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b c r c' : ℝ) (e u x y : E)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A)
    (he : ‖e‖ = 1) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D)
    (hfe : FutureEquivalent (sliceNormalizedSystem D eps A b c e) () x y) :
    (∀ z : E, ‖z - x‖ ^ 2 ≤ r ^ 2 → c' ≤ ballRead D eps A b e z) ↔
      (∀ z : E, ‖z - y‖ ^ 2 ≤ r ^ 2 → c' ≤ ballRead D eps A b e z) := by
  have hcoords := (slice_futureEquivalent_iff_coords D eps A b c e x y hD heps hA he hgap hact).mp hfe
  have hdot : inner ℝ e x = inner ℝ e y := congrArg Prod.fst hcoords
  have hperp : ‖x - (inner ℝ e x) • e‖ = ‖y - (inner ℝ e y) • e‖ := congrArg (fun p => p.2.1) hcoords
  obtain ⟨hwx, hrepx⟩ := ballChart e x he
  obtain ⟨hwy, hrepy⟩ := ballChart e y he
  have hx := ballThreshold_iff D eps A b r (inner ℝ e x) c'
    e (x - (inner ℝ e x) • e) u hD heps (le_of_lt hA) he hwx hu heu
  have hy := ballThreshold_iff D eps A b r (inner ℝ e y) c'
    e (y - (inner ℝ e y) • e) u hD heps (le_of_lt hA) he hwy hu heu
  rw [hrepx] at hx; rw [hrepy] at hy; rw [hx, hy, hperp, hdot]

/-- **Strict Ball-Certificate Invariance across Behavioral Equivalence.** -/
theorem slice_futureEquivalent_ball_strict_threshold_iff {E : Type}
    [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b c r c' : ℝ) (e u x y : E)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A)
    (he : ‖e‖ = 1) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D)
    (hfe : FutureEquivalent (sliceNormalizedSystem D eps A b c e) () x y) :
    (∀ z : E, ‖z - x‖ ^ 2 ≤ r ^ 2 → c' < ballRead D eps A b e z) ↔
      (∀ z : E, ‖z - y‖ ^ 2 ≤ r ^ 2 → c' < ballRead D eps A b e z) := by
  have hcoords := (slice_futureEquivalent_iff_coords D eps A b c e x y hD heps hA he hgap hact).mp hfe
  have hdot : inner ℝ e x = inner ℝ e y := congrArg Prod.fst hcoords
  have hperp : ‖x - (inner ℝ e x) • e‖ = ‖y - (inner ℝ e y) • e‖ := congrArg (fun p => p.2.1) hcoords
  obtain ⟨hwx, hrepx⟩ := ballChart e x he
  obtain ⟨hwy, hrepy⟩ := ballChart e y he
  have hx := ballStrictThreshold_iff D eps A b r (inner ℝ e x) c'
    e (x - (inner ℝ e x) • e) u hD heps (le_of_lt hA) he hwx hu heu
  have hy := ballStrictThreshold_iff D eps A b r (inner ℝ e y) c'
    e (y - (inner ℝ e y) • e) u hD heps (le_of_lt hA) he hwy hu heu
  rw [hrepx] at hx; rw [hrepy] at hy; rw [hx, hy, hperp, hdot]

/-- Well-defined descent of the Euclidean ball-certification predicate onto the 2-D
`BehavioralState` quotient. -/
def quotientBallCertified {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b c r c' : ℝ) (e u : E)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A)
    (he : ‖e‖ = 1) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) :
    BehavioralState (sliceNormalizedSystem D eps A b c e) () → Prop :=
  Quotient.lift
    (fun (x : E) => ∀ z : E, ‖z - x‖ ^ 2 ≤ r ^ 2 → c' ≤ ballRead D eps A b e z)
    (fun x y hfe => propext (slice_futureEquivalent_ball_threshold_iff
      D eps A b c r c' e u x y hD heps hA he hu heu hgap hact hfe))

/-- Evaluating the descended quotient ball certificate at `behavioralQuotient x` equals the exact
1-D `sliceEnvelope` criterion. -/
theorem quotientBallCertified_mk_iff_envelope {E : Type}
    [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b c r c' : ℝ) (e u x : E)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A)
    (he : ‖e‖ = 1) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) :
    quotientBallCertified D eps A b c r c' e u hD heps hA he hu heu hgap hact
        (behavioralQuotient (sliceNormalizedSystem D eps A b c e) () x) ↔
      (∀ t : ℝ, (t - inner ℝ e x) ^ 2 ≤ r ^ 2 →
        c' ≤ sliceEnvelope D eps A b r (inner ℝ e x) ‖x - (inner ℝ e x) • e‖ t) := by
  change (∀ z : E, ‖z - x‖ ^ 2 ≤ r ^ 2 → c' ≤ ballRead D eps A b e z) ↔ _
  obtain ⟨hw, hrep⟩ := ballChart e x he
  have h := ballThreshold_iff D eps A b r (inner ℝ e x) c'
    e (x - (inner ℝ e x) • e) u hD heps (le_of_lt hA) he hw hu heu
  rwa [hrep] at h

end

end Slice2DSystem

/-! ## Part V: Cover-Nerve `H⁰`/`H¹` Cellular Sheaf Gluing, Hodge Floors & Low-Rank Edit Survival -/

section DiscreteGraphHodgeCore

/-- A directed multigraph with vertex type `V`, edge type `E`, and incidence maps `src`, `tgt`. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

section GraphWalks

variable {V E : Type*}

/-- Discrete graph gradient (0-to-1 coboundary): `(d₀ φ)(e) = φ(tgt e) - φ(src e)`. -/
def d0 (G : DirGraph V E) (φ : V → ℝ) (e : E) : ℝ :=
  φ (G.tgt e) - φ (G.src e)

/-- A 1-cochain `ω : E → ℝ` is exact if `ω = d₀ φ` for some vertex potential `φ`. -/
def IsExact (G : DirGraph V E) (ω : E → ℝ) : Prop :=
  ∃ φ : V → ℝ, ω = d0 G φ

theorem d0_add (G : DirGraph V E) (φ ψ : V → ℝ) : d0 G (φ + ψ) = d0 G φ + d0 G ψ := by
  funext e; simp [d0]; ring

theorem d0_smul (G : DirGraph V E) (c : ℝ) (φ : V → ℝ) : d0 G (c • φ) = c • d0 G φ := by
  funext e; simp [d0]; ring

def stepStart (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.src s.1 else G.tgt s.1

def stepEnd (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.tgt s.1 else G.src s.1

def stepRev (s : E × Bool) : E × Bool := (s.1, !s.2)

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

theorem stepEval_add (ω η : E → ℝ) (s : E × Bool) :
    stepEval (ω + η) s = stepEval ω s + stepEval η s := by
  cases h : s.2
  · simp [stepEval, h]; ring
  · simp [stepEval, h]

theorem stepEval_sub (ω η : E → ℝ) (s : E × Bool) :
    stepEval (ω - η) s = stepEval ω s - stepEval η s := by
  cases h : s.2
  · simp [stepEval, h]; ring
  · simp [stepEval, h]

/-- Oriented walk predicate `IsWalk G u v w` from `u` to `v`. -/
def IsWalk (G : DirGraph V E) : V → V → List (E × Bool) → Prop
  | u, v, [] => u = v
  | u, v, s :: ws => stepStart G s = u ∧ IsWalk G (stepEnd G s) v ws

/-- Oriented line integral / circulation `∮_w ω` along walk `w`. -/
def walkSum (ω : E → ℝ) : List (E × Bool) → ℝ
  | [] => 0
  | s :: ws => stepEval ω s + walkSum ω ws

def revWalk (w : List (E × Bool)) : List (E × Bool) :=
  (w.map stepRev).reverse

theorem isWalk_append (G : DirGraph V E) {u v x : V} {w₁ w₂ : List (E × Bool)}
    (h₁ : IsWalk G u v w₁) (h₂ : IsWalk G v x w₂) : IsWalk G u x (w₁ ++ w₂) := by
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

theorem walkSum_add (ω η : E → ℝ) (w : List (E × Bool)) :
    walkSum (ω + η) w = walkSum ω w + walkSum η w := by
  induction w with
  | nil => simp [walkSum]
  | cons s ws ih => simp only [walkSum, stepEval_add, ih]; ring

theorem walkSum_sub (ω η : E → ℝ) (w : List (E × Bool)) :
    walkSum (ω - η) w = walkSum ω w - walkSum η w := by
  induction w with
  | nil => simp [walkSum]
  | cons s ws ih => simp only [walkSum, stepEval_sub, ih]; ring

theorem walkSum_d0 (G : DirGraph V E) (φ : V → ℝ) {u v : V} {w : List (E × Bool)}
    (hw : IsWalk G u v w) : walkSum (d0 G φ) w = φ v - φ u := by
  induction w generalizing u with
  | nil => cases hw; simp [walkSum]
  | cons s ws ih => rcases hw with ⟨hs, hws⟩; rw [walkSum, stepEval_d0, hs, ih hws]; ring

theorem d0_cycleSum_zero (G : DirGraph V E) (φ : V → ℝ) {u : V} {γ : List (E × Bool)}
    (hγ : IsWalk G u u γ) : walkSum (d0 G φ) γ = 0 := by
  rw [walkSum_d0 G φ hγ, sub_self]

def Reachable (G : DirGraph V E) (u v : V) : Prop :=
  ∃ w : List (E × Bool), IsWalk G u v w

theorem reachable_equivalence (G : DirGraph V E) : Equivalence (Reachable G) where
  refl _ := ⟨[], rfl⟩
  symm := fun ⟨w, hw⟩ => ⟨revWalk w, isWalk_rev G hw⟩
  trans := fun ⟨w₁, h₁⟩ ⟨w₂, h₂⟩ => ⟨w₁ ++ w₂, isWalk_append G h₁ h₂⟩

/-- **Discrete Poincaré Theorem:** `ω` is exact iff its circulation vanishes on every closed walk. -/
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
    have hrel : Reachable G (G.src e) (G.tgt e) := ⟨[(e, true)], ⟨rfl, rfl⟩⟩
    have hroot_eq : root (G.src e) = root (G.tgt e) :=
      congrArg (@Quotient.out V S) (Quotient.sound hrel)
    have hwalk_src : IsWalk G (root (G.src e)) (G.src e) (path (G.src e)) := hpath (G.src e)
    have hwalk_tgt : IsWalk G (root (G.src e)) (G.tgt e) (path (G.tgt e)) := by
      simpa only [hroot_eq] using hpath (G.tgt e)
    let γ : List (E × Bool) := path (G.src e) ++ [(e, true)] ++ revWalk (path (G.tgt e))
    have hclosed : IsWalk G (root (G.src e)) (root (G.src e)) γ :=
      isWalk_append G (isWalk_append G hwalk_src ⟨rfl, rfl⟩) (isWalk_rev G hwalk_tgt)
    have hsum := hzero (root (G.src e)) γ hclosed
    simp only [γ, walkSum_append, walkSum, stepEval, ↓reduceIte, add_zero, walkSum_rev] at hsum
    dsimp only [d0]; linarith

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
    have htri := abs_add_le (stepEval η s) (walkSum η ws)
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
    have htri := abs_add_le (stepEval η s) (walkSum η ws)
    simp only [walkSum, List.length_cons, Nat.cast_add, Nat.cast_one]
    linarith

/-- **Sharp `L∞` Cycle-Residue Impossibility Floor:**
Every nonempty closed walk `γ` forces some edge `s ∈ γ` to suffer error at least `|∮_γ ω| / |γ|`. -/
theorem cycle_residue_linf_lower (G : DirGraph V E) (ω : E → ℝ) (φ : V → ℝ)
    {u : V} {γ : List (E × Bool)} (hγ : IsWalk G u u γ) (hne : γ ≠ []) :
    ∃ s ∈ γ, |walkSum ω γ| / (γ.length : ℝ) ≤ |ω s.1 - d0 G φ s.1| := by
  by_contra hnone
  push Not at hnone
  have hlen_pos : (0 : ℝ) < (γ.length : ℝ) := Nat.cast_pos.mpr (List.length_pos_of_ne_nil hne)
  have hlt := abs_walkSum_lt_length_mul_bound (ω - d0 G φ) γ hne
    (|walkSum ω γ| / (γ.length : ℝ)) (fun s hs => hnone s hs)
  have hres : walkSum (ω - d0 G φ) γ = walkSum ω γ := by
    rw [walkSum_sub, d0_cycleSum_zero G φ hγ, sub_zero]
  rw [hres, mul_div_cancel₀ _ (ne_of_gt hlen_pos)] at hlt
  exact lt_irrefl _ hlt

end GraphWalks

section WeightedHodge

variable {V E : Type*} [DecidableEq V] [Fintype V] [Fintype E]

def inner1 (W : E → ℝ) (ω η : E → ℝ) : ℝ := ∑ e : E, W e * ω e * η e

def energy (W : E → ℝ) (ω : E → ℝ) : ℝ := inner1 W ω ω

def wdiv (G : DirGraph V E) (W : E → ℝ) (η : E → ℝ) (v : V) : ℝ :=
  (∑ e : E, if G.tgt e = v then W e * η e else 0) -
    (∑ e : E, if G.src e = v then W e * η e else 0)

/-- Unit-weight boundary operator `B c`: net inflow minus outflow at vertex `v`. -/
def boundary (G : DirGraph V E) (c : E → ℝ) (v : V) : ℝ :=
  wdiv G (fun _ => 1) c v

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
theorem energy_eq_sum_sq (W ω : E → ℝ) : energy W ω = ∑ e : E, W e * (ω e) ^ 2 :=
  Finset.sum_congr rfl fun _ _ => by ring

omit [DecidableEq V] [Fintype V] in
theorem energy_eq_zero_iff (W : E → ℝ) (hW : ∀ e, 0 < W e) (ω : E → ℝ) :
    energy W ω = 0 ↔ ω = 0 := by
  rw [energy_eq_sum_sq]
  constructor
  · intro hzero
    have hall := (Finset.sum_eq_zero_iff_of_nonneg fun e _ =>
      mul_nonneg (hW e).le (sq_nonneg _)).mp hzero
    funext e
    exact sq_eq_zero_iff.mp ((mul_eq_zero.mp (hall e (Finset.mem_univ e))).resolve_left (ne_of_gt (hW e)))
  · rintro rfl; simp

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

theorem isHarmonic_iff_ortho_d0 (G : DirGraph V E) (W : E → ℝ) (h : E → ℝ) :
    IsHarmonic G W h ↔ ∀ φ : V → ℝ, inner1 W (d0 G φ) h = 0 := by
  constructor
  · intro hh φ; rw [inner1_d0_eq_sum_wdiv, hh]; simp
  · intro hortho
    funext v
    have hv := hortho (fun u => if u = v then 1 else 0)
    rw [inner1_d0_eq_sum_wdiv] at hv; simpa using hv

theorem hodge_decomposition (G : DirGraph V E) (W : E → ℝ) (hW : ∀ e, 0 < W e) (ω : E → ℝ) :
    ∃ (φ : V → ℝ) (h : E → ℝ),
      ω = d0 G φ + h ∧ IsHarmonic G W h ∧ inner1 W (d0 G φ) h = 0 := by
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
  exact ⟨φ, h, hdecomp, hharm, (isHarmonic_iff_ortho_d0 G W h).mp hharm φ⟩

/-- Signed edge multiplicity of edge `e` along an oriented walk `γ`. -/
def walkCount [DecidableEq E] : List (E × Bool) → E → ℝ
  | [], _ => 0
  | s :: ws, e => (if s.1 = e then (if s.2 then 1 else -1) else 0) + walkCount ws e

omit [DecidableEq V] [Fintype V] in
theorem walkSum_eq_sum_walkCount [DecidableEq E] (ω : E → ℝ) (γ : List (E × Bool)) :
    walkSum ω γ = ∑ e : E, walkCount γ e * ω e := by
  induction γ with
  | nil => simp [walkSum, walkCount]
  | cons s ws ih =>
    rw [walkSum, ih]; simp only [walkCount, add_mul, Finset.sum_add_distrib]
    congr 1
    rw [Finset.sum_eq_single s.1 (fun _ _ hne => by simp [Ne.symm hne])
      (fun h => absurd (Finset.mem_univ s.1) h)]
    cases hb : s.2 <;> simp [stepEval, hb]

/-- Effective weighted resistance of a closed walk `γ`: `R_W(γ) = ∑ e, (count_γ(e))² / W(e)`. -/
noncomputable def cycleResistance [DecidableEq E] (W : E → ℝ) (γ : List (E × Bool)) : ℝ :=
  ∑ e : E, (walkCount γ e) ^ 2 / W e

omit [DecidableEq V] [Fintype V] in
theorem cycle_residue_sq_le_resistance_mul_energy [DecidableEq E]
    (G : DirGraph V E) (W : E → ℝ) (hW : ∀ e, 0 < W e)
    {ω : E → ℝ} {φ : V → ℝ} {h : E → ℝ} (hdecomp : ω = d0 G φ + h)
    {u : V} {γ : List (E × Bool)} (hγ : IsWalk G u u γ) :
    (walkSum ω γ) ^ 2 ≤ cycleResistance W γ * energy W h := by
  have hw_eq : walkSum ω γ = walkSum h γ := by
    rw [hdecomp, walkSum_add, d0_cycleSum_zero G φ hγ, zero_add]
  rw [hw_eq, walkSum_eq_sum_walkCount]
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset E)
    (fun e => walkCount γ e / Real.sqrt (W e)) (fun e => Real.sqrt (W e) * h e)
  have h1 : (∑ e : E, walkCount γ e / Real.sqrt (W e) * (Real.sqrt (W e) * h e)) =
      ∑ e : E, walkCount γ e * h e :=
    Finset.sum_congr rfl fun e _ => by
      have hs : Real.sqrt (W e) ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr (hW e)); field_simp [hs]
  have h2 : (∑ e : E, (walkCount γ e / Real.sqrt (W e)) ^ 2) = cycleResistance W γ :=
    Finset.sum_congr rfl fun e _ => by rw [div_pow, Real.sq_sqrt (hW e).le]
  have h3 : (∑ e : E, (Real.sqrt (W e) * h e) ^ 2) = energy W h := by
    rw [energy_eq_sum_sq]; exact Finset.sum_congr rfl fun e _ => by rw [mul_pow, Real.sq_sqrt (hW e).le]
  rwa [h1, h2, h3] at hcs

/-- **Algebraic Cycle-Space Exactness Law:** `ω` is exact iff `ω ⊥ ker B`. -/
theorem exact_iff_cycleSpace_ortho (G : DirGraph V E) (ω : E → ℝ) :
    IsExact G ω ↔ ∀ c : E → ℝ, boundary G c = 0 → (∑ e : E, ω e * c e) = 0 := by
  constructor
  · rintro ⟨φ, rfl⟩ c hc
    have h := inner1_d0_eq_sum_wdiv G (fun _ => 1) φ c
    have h1 : inner1 (fun _ => 1) (d0 G φ) c = ∑ e : E, d0 G φ e * c e :=
      Finset.sum_congr rfl fun _ _ => by ring
    have hb : wdiv G (fun _ => 1) c = 0 := hc
    rw [h1, hb] at h; simpa using h
  · intro hortho
    rcases hodge_decomposition G (fun _ => 1) (fun _ => zero_lt_one) ω with
      ⟨φ, h, hdecomp, hharm, hinner⟩
    have hzero := hortho h hharm
    have hsum : inner1 (fun _ => 1) ω h = ∑ e : E, ω e * h e :=
      Finset.sum_congr rfl fun _ _ => by ring
    have h2 : inner1 (fun _ => 1) ω h = inner1 (fun _ => 1) (d0 G φ) h + energy (fun _ => 1) h := by
      rw [hdecomp, inner1_add_left]; rfl
    have hh0 : h = 0 := (energy_eq_zero_iff (fun _ => 1) (fun _ => zero_lt_one) h).mp (by linarith)
    exact ⟨φ, by rw [hdecomp, hh0, add_zero]⟩

end WeightedHodge

/-- Directed overlap graph of a cover indexed by `I` with overlaps `O`. -/
def overlapGraph {I O : Type*} (left right : O → I) : DirGraph I O where
  src := left
  tgt := right

theorem cech_1cocycle_gluing_iff {I O : Type*} [DecidableEq I] [Fintype I] [Fintype O]
    (left right : O → I) (c : O → ℝ) :
    ((∃ s : I → ℝ, ∀ o : O, c o = s (right o) - s (left o)) ↔
      (∀ (i : I) (γ : List (O × Bool)),
        IsWalk (overlapGraph left right) i i γ → walkSum c γ = 0)) ∧
    ((∃ s : I → ℝ, ∀ o : O, c o = s (right o) - s (left o)) ↔
      (∀ z : O → ℝ, boundary (overlapGraph left right) z = 0 → (∑ o : O, c o * z o) = 0)) := by
  have hex_iff : (∃ s : I → ℝ, ∀ o : O, c o = s (right o) - s (left o)) ↔
      IsExact (overlapGraph left right) c :=
    ⟨fun ⟨s, hs⟩ => ⟨s, funext hs⟩, fun ⟨s, hs⟩ => ⟨s, fun o => congrFun hs o⟩⟩
  exact ⟨hex_iff.trans (exact_iff_zero_cycle_residue (overlapGraph left right) c),
    hex_iff.trans (exact_iff_cycleSpace_ortho (overlapGraph left right) c)⟩

theorem cech_1cocycle_obstruction_bounds {I O : Type*}
    [DecidableEq I] [Fintype I] [DecidableEq O] [Fintype O]
    (left right : O → I) (W : O → ℝ) (hW : ∀ o, 0 < W o) (c : O → ℝ) (s : I → ℝ)
    {i : I} {γ : List (O × Bool)} (hγ : IsWalk (overlapGraph left right) i i γ) (hne : γ ≠ []) :
    (walkSum c γ) ^ 2 ≤
      cycleResistance W γ * energy W (c - d0 (overlapGraph left right) s) ∧
    (∃ e ∈ γ, |walkSum c γ| / (γ.length : ℝ) ≤ |c e.1 - (s (right e.1) - s (left e.1))|) := by
  have hdecomp : c = d0 (overlapGraph left right) s + (c - d0 (overlapGraph left right) s) := by
    funext o; simp
  exact ⟨cycle_residue_sq_le_resistance_mul_energy (overlapGraph left right) W hW hdecomp hγ,
    cycle_residue_linf_lower (overlapGraph left right) c s hγ hne⟩

end DiscreteGraphHodgeCore

/-! ### Cellular Sheaf Hodge Theory & Edit Rank-Change Core -/

section CellularSheafCore

section LinearRankCore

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
    (Δ : E₀ →ₗ[ℝ] E₁) : LinearMap.range (-Δ) = LinearMap.range Δ := by
  ext y
  constructor <;> (rintro ⟨x, rfl⟩; exact ⟨-x, by simp⟩)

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

theorem linear_euler_poincare
    [AddCommGroup E₀] [Module ℝ E₀] [FiniteDimensional ℝ E₀]
    [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (δ : E₀ →ₗ[ℝ] E₁) :
    Module.finrank ℝ E₀ + Module.finrank ℝ (E₁ ⧸ LinearMap.range δ) =
      Module.finrank ℝ E₁ + Module.finrank ℝ (LinearMap.ker δ) := by
  have h1 := LinearMap.finrank_range_add_finrank_ker δ
  have h2 := Submodule.finrank_quotient_add_finrank (LinearMap.range δ)
  omega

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
        (Module.finrank ℝ (LinearMap.range δ) : ℤ)) := by
    omega
  rw [hdiff, abs_neg]
  exact hrc

end LinearRankCore

/-- A finite-dimensional real linear-restriction cellular sheaf on a directed graph `G`. -/
structure CellularSheaf {V E : Type*} (G : DirGraph V E) where
  vDim : V → ℕ
  eDim : E → ℕ
  resSrc : ∀ e : E, (Fin (vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (eDim e) → ℝ)
  resTgt : ∀ e : E, (Fin (vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (eDim e) → ℝ)

section SheafOps

variable {V E : Type*} {G : DirGraph V E}

/-- Total vertex-stalk 0-cochain Hilbert space `C⁰(G; F) = ⨁_v ℝ^{vDim v}`. -/
abbrev C0 (F : CellularSheaf G) := EuclideanSpace ℝ (Σ v : V, Fin (F.vDim v))

/-- Total edge-stalk 1-cochain Hilbert space `C¹(G; F) = ⨁_e ℝ^{eDim e}`. -/
abbrev C1 (F : CellularSheaf G) := EuclideanSpace ℝ (Σ e : E, Fin (F.eDim e))

/-- Extract the local vertex stalk vector of a 0-cochain `φ` at vertex `v`. -/
def stalkAt (F : CellularSheaf G) (φ : C0 F) (v : V) : Fin (F.vDim v) → ℝ :=
  fun i => φ ⟨v, i⟩

/-- Sheaf coboundary operator `δ₀ : C⁰(G; F) →ₗ[ℝ] C¹(G; F)`. -/
noncomputable def δ0 (F : CellularSheaf G) : C0 F →ₗ[ℝ] C1 F where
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
noncomputable def H0 (F : CellularSheaf G) : Submodule ℝ (C0 F) :=
  LinearMap.ker (δ0 F)

/-- First cohomology / gluing obstruction space `H¹(G; F) = C¹(G; F) ⧸ im δ₀`. -/
abbrev H1 (F : CellularSheaf G) := C1 F ⧸ LinearMap.range (δ0 F)

theorem mem_H0_iff_agree (F : CellularSheaf G) (φ : C0 F) :
    φ ∈ H0 F ↔ ∀ e : E, F.resTgt e (stalkAt F φ (G.tgt e)) = F.resSrc e (stalkAt F φ (G.src e)) := by
  rw [H0, LinearMap.mem_ker]
  constructor
  · intro h e
    funext i
    have hi := congrArg (fun z : C1 F => z ⟨e, i⟩) h
    change F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i = 0 at hi
    linarith
  · intro h
    ext ⟨e, i⟩
    change F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i = 0
    rw [h e, sub_self]

/-- Edited cellular sheaf keeping stalk dimensions fixed while replacing restriction maps. -/
noncomputable abbrev editedSheaf (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ)) :
    CellularSheaf G where
  vDim := F.vDim
  eDim := F.eDim
  resSrc := resSrc'
  resTgt := resTgt'

end SheafOps

section SheafHodgeCore

variable {V E : Type*} [Fintype V] [Fintype E] {G : DirGraph V E}

noncomputable def δ0Adjoint (F : CellularSheaf G) : C1 F →ₗ[ℝ] C0 F :=
  LinearMap.adjoint (δ0 F)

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

theorem sheaf_euler_poincare (F : CellularSheaf G) :
    Module.finrank ℝ (C0 F) + Module.finrank ℝ (H1 F) =
      Module.finrank ℝ (C1 F) + Module.finrank ℝ (H0 F) :=
  linear_euler_poincare (δ0 F)

omit [Fintype V] in
theorem sheaf_H1_rank_change_bound (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ)) :
    let F' := editedSheaf F resSrc' resTgt'
    |(Module.finrank ℝ (H1 F') : ℤ) - (Module.finrank ℝ (H1 F) : ℤ)| ≤
      (Module.finrank ℝ (LinearMap.range (δ0 F' - δ0 F)) : ℤ) :=
  linear_cokernel_rank_change_le (δ0 F) (δ0 (editedSheaf F resSrc' resTgt'))

omit [Fintype V] in
theorem obstruction_survives_low_rank_edit (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (hlt : Module.finrank ℝ (LinearMap.range (δ0 (editedSheaf F resSrc' resTgt') - δ0 F)) <
      Module.finrank ℝ (H1 F)) :
    let F' := editedSheaf F resSrc' resTgt'
    0 < Module.finrank ℝ (H1 F') ∧
      Module.finrank ℝ (H1 F) - Module.finrank ℝ (LinearMap.range (δ0 F' - δ0 F)) ≤
        Module.finrank ℝ (H1 F') := by
  intro F'
  have h1 := (abs_le.mp (sheaf_H1_rank_change_bound F resSrc' resTgt')).1
  dsimp only [F'] at h1 ⊢
  omega

end SheafHodgeCore

end CellularSheafCore

/-! ### Certified Cover-Nerve `H⁰`/`H¹` Local-Surrogate Sheaf Gluing Unification -/

section CoverNerveSheafGluing

variable {E Y I O : Type*} [NormedAddCommGroup E]

/-- A labeled family of closed metric balls indexed by `I`. -/
structure BallCover (E : Type*) [NormedAddCommGroup E] (Y I : Type*) where
  center : I → E
  radius : I → ℝ
  label : I → Y

/-- Same-label overlap adjacency between two balls in a finite subcollection `S : Finset I`. -/
def OverlapAdj (C : BallCover E Y I) (S : Finset I) (i j : I) : Prop :=
  i ∈ S ∧ j ∈ S ∧ C.label i = C.label j ∧
    (Metric.closedBall (C.center i) (C.radius i) ∩
      Metric.closedBall (C.center j) (C.radius j)).Nonempty

/-- **Certified Cover Overlap Nerve (`CoverOverlapNerve C S O`):**
Bundles a finite index set `O` of certified same-label overlaps on a `BallCover` `C` over ball
collection `S : Finset I`, where every edge `o : O` connects two certified balls
`left o, right o ∈ S` witnessing `OverlapAdj C S (left o).1 (right o).1`. -/
structure CoverOverlapNerve (C : BallCover E Y I) (S : Finset I) (O : Type*) where
  left : O → {i : I // i ∈ S}
  right : O → {i : I // i ∈ S}
  adj : ∀ o : O, OverlapAdj C S (left o).1 (right o).1

/-- Directed overlap graph `coverGraph nerve : DirGraph {i // i ∈ S} O` of a certified ball cover. -/
def coverGraph {C : BallCover E Y I} {S : Finset I} (nerve : CoverOverlapNerve C S O) :
    DirGraph {i : I // i ∈ S} O :=
  overlapGraph nerve.left nerve.right

/-- **Global Consistent Local-Surrogate Sections = `H⁰(coverGraph; F)`:**
A family of local sections `φ : C0 F` over the certified balls `S` agrees across every overlap
edge `o : O` if and only if `φ ∈ H0 F`. -/
theorem coverSheaf_H0_iff_global_consistent [Fintype O]
    {C : BallCover E Y I} {S : Finset I} (nerve : CoverOverlapNerve C S O)
    (F : CellularSheaf (coverGraph nerve)) (φ : C0 F) :
    φ ∈ H0 F ↔
      ∀ o : O, F.resTgt o (stalkAt F φ (nerve.right o)) = F.resSrc o (stalkAt F φ (nerve.left o)) :=
  mem_H0_iff_agree F φ

/-- **Zero Gluing Obstruction `dim H¹ = 0 ↔` Every Overlap Mismatch Glues Globally:**
A cellular sheaf `F` on `coverGraph nerve` has vanishing first cohomology
`Module.finrank ℝ (H1 F) = 0` if and only if every overlap mismatch 1-cochain `ω : C1 F`
is exact (`∃ φ : C0 F, δ0 F φ = ω`). -/
theorem coverSheaf_H1_zero_iff_all_gluing_exact [Fintype O]
    {C : BallCover E Y I} {S : Finset I} (nerve : CoverOverlapNerve C S O)
    (F : CellularSheaf (coverGraph nerve)) :
    Module.finrank ℝ (H1 F) = 0 ↔ ∀ ω : C1 F, ∃ φ : C0 F, δ0 F φ = ω := by
  constructor
  · intro h0 ω
    have hsub : Subsingleton (H1 F) := Module.finrank_zero_iff.mp h0
    have hmk : (Submodule.Quotient.mk ω : H1 F) = 0 := Subsingleton.elim _ 0
    rw [Submodule.Quotient.mk_eq_zero] at hmk
    exact hmk
  · intro hall
    have htop : LinearMap.range (δ0 F) = ⊤ := by
      rw [Submodule.eq_top_iff']
      exact hall
    have htop_dim : Module.finrank ℝ (LinearMap.range (δ0 F)) = Module.finrank ℝ (C1 F) := by
      rw [htop, finrank_top]
    have hq := Submodule.finrank_quotient_add_finrank (LinearMap.range (δ0 F))
    rw [htop_dim] at hq
    change Module.finrank ℝ (C1 F ⧸ LinearMap.range (δ0 F)) = 0
    omega

/-- **Nonzero `H¹` Forces Strictly Positive Irreducible `L²` Harmonic Energy Floor:**
Whenever an overlap mismatch `ω : C1 F` represents a nonzero cohomology class `[ω] ≠ 0 ∈ H¹`,
its Hodge decomposition `ω = δ₀ φ* + h` (`h ∈ Harmonic1 F`) has strictly positive harmonic energy
`0 < ‖h‖²` that lower-bounds every global section assignment `φ : C0 F` (`‖h‖² ≤ ‖ω - δ₀ φ‖²`). -/
theorem coverSheaf_nonzero_H1_harmonic_energy_floor [Fintype O]
    {C : BallCover E Y I} {S : Finset I} (nerve : CoverOverlapNerve C S O)
    (F : CellularSheaf (coverGraph nerve)) {ω : C1 F}
    (hne : (Submodule.Quotient.mk ω : H1 F) ≠ 0) :
    ∃ (φstar : C0 F) (h : C1 F),
      ω = δ0 F φstar + h ∧
      h ∈ Harmonic1 F ∧
      0 < ‖h‖ ^ 2 ∧
      ∀ φ : C0 F, ‖h‖ ^ 2 ≤ ‖ω - δ0 F φ‖ ^ 2 := by
  obtain ⟨φstar, h, hdecomp, hh, _, _⟩ := sheaf_hodge_decomposition F ω
  have hh_ne : h ≠ 0 := by
    intro h0
    apply hne
    rw [Submodule.Quotient.mk_eq_zero]
    exact ⟨φstar, by rw [hdecomp, h0, add_zero]⟩
  have hpos : 0 < ‖h‖ ^ 2 := sq_pos_of_pos (norm_pos_iff.mpr hh_ne)
  exact ⟨φstar, h, hdecomp, hh, hpos, fun φ => (sheaf_hodge_min_l2 F hdecomp hh φ).2.1⟩

/-- **Abelian Overlap-Nerve Gluing Equivalence:**
Scalar overlap mismatches `c : O → ℝ` on a certified cover nerve glue globally
(`∃ s, ∀ o, c o = s (right o) - s (left o)`) iff every closed overlap cycle has zero residue
iff `c` is orthogonal to the overlap cycle space `ker B`. -/
theorem coverSheaf_abelian_gluing_iff [DecidableEq I] [Fintype O]
    {C : BallCover E Y I} {S : Finset I} (nerve : CoverOverlapNerve C S O) (c : O → ℝ) :
    ((∃ s : {i : I // i ∈ S} → ℝ, ∀ o : O, c o = s (nerve.right o) - s (nerve.left o)) ↔
      (∀ (i : {i : I // i ∈ S}) (γ : List (O × Bool)),
        IsWalk (coverGraph nerve) i i γ → walkSum c γ = 0)) ∧
    ((∃ s : {i : I // i ∈ S} → ℝ, ∀ o : O, c o = s (nerve.right o) - s (nerve.left o)) ↔
      (∀ z : O → ℝ, boundary (coverGraph nerve) z = 0 → (∑ o : O, c o * z o) = 0)) :=
  cech_1cocycle_gluing_iff nerve.left nerve.right c

/-- **Coupled `L²` + `L∞` Cycle-Residue Obstruction Floors on Certified Cover Overlaps:**
Any nonempty closed overlap cycle `γ` carrying residue `R = walkSum c γ` forces every global
scalar section assignment `s` to pay both the weighted `L²` resistance bound and the `L∞`
worst-overlap floor `|R| / |γ|`. -/
theorem coverSheaf_abelian_cycle_l2_linf_floors [DecidableEq I] [DecidableEq O] [Fintype O]
    {C : BallCover E Y I} {S : Finset I} (nerve : CoverOverlapNerve C S O)
    (W : O → ℝ) (hW : ∀ o, 0 < W o) (c : O → ℝ) (s : {i : I // i ∈ S} → ℝ)
    {i : {i : I // i ∈ S}} {γ : List (O × Bool)}
    (hγ : IsWalk (coverGraph nerve) i i γ) (hne : γ ≠ []) :
    (walkSum c γ) ^ 2 ≤
      cycleResistance W γ * energy W (c - d0 (coverGraph nerve) s) ∧
    (∃ e ∈ γ, |walkSum c γ| / (γ.length : ℝ) ≤ |c e.1 - (s (nerve.right e.1) - s (nerve.left e.1))|) :=
  cech_1cocycle_obstruction_bounds nerve.left nerve.right W hW c s hγ hne

/-- **Low-Rank Edit Obstruction Survival on Certified Cover Nerves:**
Any restriction-map edit `F → F'` on `coverGraph nerve` with `rank (δ₀(F') - δ₀(F)) < dim H¹(F)`
cannot eliminate the gluing obstruction (`0 < dim H¹(F')`). -/
theorem coverSheaf_obstruction_survives_low_rank_edit [Fintype O]
    {C : BallCover E Y I} {S : Finset I} (nerve : CoverOverlapNerve C S O)
    (F : CellularSheaf (coverGraph nerve))
    (resSrc' : ∀ o : O, (Fin (F.vDim (nerve.left o)) → ℝ) →ₗ[ℝ] (Fin (F.eDim o) → ℝ))
    (resTgt' : ∀ o : O, (Fin (F.vDim (nerve.right o)) → ℝ) →ₗ[ℝ] (Fin (F.eDim o) → ℝ))
    (hlt : Module.finrank ℝ (LinearMap.range (δ0 (editedSheaf F resSrc' resTgt') - δ0 F)) <
      Module.finrank ℝ (H1 F)) :
    let F' := editedSheaf F resSrc' resTgt'
    0 < Module.finrank ℝ (H1 F') ∧
      Module.finrank ℝ (H1 F) - Module.finrank ℝ (LinearMap.range (δ0 F' - δ0 F)) ≤
        Module.finrank ℝ (H1 F') :=
  obstruction_survives_low_rank_edit F resSrc' resTgt' hlt

/-- Exact Euler–Poincaré topological budget of a cellular sheaf on a certified cover nerve:
`dim C⁰ + dim H¹ = dim C¹ + dim H⁰`. -/
theorem coverSheaf_euler_poincare [Fintype O]
    {C : BallCover E Y I} {S : Finset I} (nerve : CoverOverlapNerve C S O)
    (F : CellularSheaf (coverGraph nerve)) :
    Module.finrank ℝ (C0 F) + Module.finrank ℝ (H1 F) =
      Module.finrank ℝ (C1 F) + Module.finrank ℝ (H0 F) :=
  sheaf_euler_poincare F

end CoverNerveSheafGluing

end StandaloneProofs.SheafDescentAndTopology.SliceDecisionLiftingAndHyperboloidGluing
