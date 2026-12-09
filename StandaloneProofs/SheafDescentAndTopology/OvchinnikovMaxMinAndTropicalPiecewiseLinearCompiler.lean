import Mathlib

/-!
# Ovchinnikov Max-Min Representation, Zero-Slab Pure-ReLU Compiler & Tropical Piecewise-Linear Geometry

Self-contained Lean 4 (`import Mathlib` only, `0 sorry`, standard axioms
`[Classical.choice, Quot.sound, propext]`) formalization uniting tropical piecewise-linear neural
geometry, Zaslavsky hyperplane capacity bounds, chamberwise-affine and spectral-GLU compilation,
zero-skip pure-ReLU lattice trees, and Ovchinnikov's continuous-selection max-min theorem:

1. **Part I — Tropical Max-Affine Geometry, Normal-Fan Cones & LogSumExp Tropical Limit:**
   - Convexity, closed polyhedral greedy cells (`tropicalMaxAffine_eq_logit_iff`,
     `closedGreedyCell_iUnion_eq_univ`), exact global Lipschitz constant `max_i ‖w_i‖`
     (`tropicalMaxAffine_lipschitz`), affine-shift / positive-homogeneity / subadditivity laws,
     strict Top-1 normal-fan cone identification (`tropicalMaxAffine_unique_max_iff_topKCone`),
     and the exact LogSumExp tropical sandwich and `β → ∞` limit
     (`logSumExp_tropicalMaxAffine_sandwich`, `logSumExp_tendsto_tropicalMaxAffine`).

2. **Part II — Exact Difference-of-Convex (DC) Tropical Representation of ReLU, LeakyReLU & Maxout MLPs:**
   - Exact `2^|J|`-term tropical expansion of ReLU sums (`sum_relu_eq_tropicalMaxAffine`) and
     Minkowski-sum tropical product identity (`sum_tropicalMaxAffine_eq_tropicalMaxAffine`).
   - Constructive global difference-of-convex tropical decompositions (`f_+ - f_-`) and exact
     global Lipschitz bounds for 1-hidden-layer ReLU (`reluMLP_dc_tropical_decomposition`,
     `reluMLP_lipschitz`), LeakyReLU (`leakyReluMLP_dc_tropical_decomposition`), and Maxout
     (`maxoutMLP_dc_tropical_decomposition`, `maxoutMLP_lipschitz`) networks.

3. **Part III — Exact Zaslavsky Hyperplane-Arrangement Bound & Depth-`L` Bottleneck-Width Ceiling:**
   - Arbitrary finite-dimensional Zaslavsky deletion–restriction region bound
     `S.card ≤ ∑_{k=0}^d C(m, k)` (`zaslavsky_region_bound`, `zaslavsky_inner_product_bound`)
     with exact 1D tightness attainment `R(m, 1) = m + 1` (`zaslavsky_1d_tight_witness`).
   - Exact depth-`L` compositional ReLU activation-pattern ceiling
     `S.card ≤ ∏ ℓ, R(w_{ℓ+1}, bottleneckWidth w ℓ)` (`reluNet_activation_patterns_le`).

4. **Part IV — Flat Polyhedral ReLU Cells vs. Curved Pre-Norm Hyperboloid Contrast:**
   - Convexity and closedness/openness of closed and strict ReLU sign cells for arbitrary bias
     (`reluSignCell_convex`, `reluSignCell_isClosed`, `reluStrictSignCell_convex`,
     `reluStrictSignCell_isOpen`).
   - Exact flat-vs-hyperboloid contrast (`flat_vs_hyperboloid_contrast`) and non-vacuous `ℝ²`
     witness (`flat_vs_hyperboloid_contrast_euclidean2`) separating permanently convex flat ReLU
     half-spaces from strictly non-convex, positively curved Pre-Norm hyperboloid regions in the
     active biased regime `0 < b < ‖w‖ √D`.

5. **Part V — Chamberwise-Affine ReLU Wall-Jump Cocycle, Clipped-Ramp Compiler & Spectral Antipodal GLU:**
   - Rank-1 wall-jump cocycle laws for 1-layer ReLU networks (`relu1Layer_wall_slope_jump_rank1`,
     `relu1Layer_wall_bias_jump_rank1`, `relu1Layer_constructive_synthesis_exact`).
   - 4-chamber 2D quadrant-gating obstruction proving no 1-layer axis-aligned ReLU network realizes
     the quadrant gate for any biases (`quadrantGate_not_1layer_relu_any_axis_bias`,
     `quadrantGate_not_1layer_relu_on_axes`).
   - Exact `δ`-slab clipped-ramp chamber compiler (`chamberRampPatch_compiles_exact_outside_slab`)
     and `2k`-neuron antipodal-paired unit-sum GLU / Pre-Norm quadratic cone synthesis
     (`spectralAntipodalGLU_eq_quadratic`, `balancedAntipodalGLU_eq_quadratic`,
     `prenorm_spectralAntipodalGLU_pos_iff`).

6. **Part VI — Zero-Skip Pure-ReLU Lattice Trees & Global Zero-Slab Compiler:**
   - Zero-skip pure-ReLU realizations of `id`, `min`, and `max` (`reluId_eq_id`, `reluMin2_eq_min`,
     `reluMax2_eq_max`), exact zero-slab (`δ = 0`) equivalence for arbitrary-depth lattice trees
     (`evalReLULatticeTree_eq_exactLattice`), depth-independent `1`-Lipschitz `ℓ_∞` stability
     (`evalReLULatticeTree_nonexpansive`, `tropicalMaxMin_finset_nonexpansive`), Ovchinnikov
     global synthesis (`ovchinnikov_zero_slab_max_min_exact`,
     `ovchinnikov_zero_slab_reluLatticeTree_exact`), and the discontinuous step continuity wall
     (`evalReLULatticeTree_continuous`, `step_function_not_zero_slab_tropical_max_min`).

7. **Part VII — Ovchinnikov Continuous Selection, Crossing Lemma, Characterization & Boundary Witnesses:**
   - One-dimensional crossing lemma (`crossing_unitInterval`) with finiteness and continuity
     counterexamples (`crossing_unitInterval_fails_for_infinite_family`,
     `crossing_unitInterval_fails_for_step`), convex-domain crossing (`exists_piece_crossing`,
     `ovchinnikov_crossing`), Lipschitz bound (`lipschitzOnWith_of_isContinuousAffineSelection`),
     canonical max-min and dual min-max representations (`ovchinnikov_max_min_representation`,
     `ovchinnikov_min_max_representation`), exact iff characterization
     (`isContinuousAffineSelection_iff_exists_reluLatticeTree`), closed-cover and open-chamber
     bridges (`exists_reluLatticeTree_of_closed_affine_cover`, `relu1Layer_exists_reluLatticeTree`,
     `exists_reluLatticeTree_of_continuous_chamberwiseAffine`), and boundary witnesses proving
     non-degeneracy, convexity, continuity, and both lattice levels are indispensable
     (`degenerate_arrangement_square_not_reluLatticeTree`, `nonconvex_selection_not_reluLatticeTree`,
     `step_selection_not_reluLatticeTree`, `clamp_not_maxAffine_not_minAffine`).

## Prior Art & Attribution
- **Ovchinnikov Max-Min Representation & Continuous Piecewise-Linear Selections:**
  Sergei Ovchinnikov (2002), *"Max-min representation of piecewise linear functions"*, *Beiträge zur
  Algebra und Geometrie* 43(1), pp. 297–302 — every continuous piecewise-linear function on a closed
  convex domain in `ℝ^d` admits an exact finite `max-min` lattice representation over its component
  affine functions; S. G. Bartels, L. Kuntz & S. Scholtes (1995), *"Continuous selections of linear
  functions and nonsmooth critical point theory"*, *Nonlinear Analysis* 24, pp. 385–407;
  J. M. Tarela & M. V. Martínez (1999), *"Region configurations for realizability of lattice
  piecewise-linear models"*, *Mathematical and Computer Modelling* 30, pp. 17–27;
  R. Arora, A. Basu, P. Mianjy & A. Mukherjee (ICLR 2018), *"Understanding deep neural networks with
  rectified linear units"* (Theorem 2.1).
- **Hyperplane-Arrangement Capacity Bounds:**
  Thomas Zaslavsky (1975), *"Facing up to arrangements: Face-count formulas for partitions of space
  by hyperplanes"*, *Memoirs of the American Mathematical Society* No. 154 — exact region count
  `R(m, d) ≤ ∑_{i=0}^d C(m, i)` for `m` hyperplanes in `ℝ^d`.
- **Provenance:** **Mechanization of Known Theorem** + **Exact Sharpening / Boundary Counterexample**.

## Scope & Non-Claims
- Exact zero-slab (`δ = 0`) pure-ReLU lattice compilation applies strictly to *continuous*
  piecewise-affine functions formed as continuous selections of finitely many affine pieces on a
  nonempty convex domain. Discontinuous decision boundaries cannot be represented with `δ = 0` by
  any continuous ReLU network; circuit width/depth of the canonical Ovchinnikov max-min expression
  can be exponential (`≤ 2^|ι| - 1` min-terms) in the number of pieces in the worst case, and no
  minimality of tree size or depth is claimed.
- The single-layer Zaslavsky bound applies to 1-hidden-layer affine hyperplane arrangements in a
  finite-dimensional real vector space; the depth-`L` compositional bound bounds realizable strict
  open activation sign-pattern trajectories by the product of bottleneck-width Zaslavsky sums and
  does not claim tightness at depth `L ≥ 2`.
- Spectral antipodal GLU synthesis applies to bias-free unit-sum gates (`ψ(z) + ψ(-z) = 1`) and
  does not analyze biased gates or learned training dynamics.
-/

set_option autoImplicit false

namespace StandaloneProofs.SheafDescentAndTopology.OvchinnikovMaxMinAndTropicalPiecewiseLinearCompiler

open scoped BigOperators Topology
open Finset

noncomputable section

/-! ## Part I: Tropical Max-Affine Geometry, Normal Fan & LogSumExp Limit -/

section TropicalMaxAffine

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Affine logit `⟨w_i, x⟩ + b_i` for class/branch `i`. -/
def logit {ι : Type*} (w : ι → E) (b : ι → ℝ) (i : ι) (x : E) : ℝ :=
  inner ℝ (w i) x + b i

/-- Closed greedy activation cell `C̄_i = {x | ∀ j, ℓ_j(x) ≤ ℓ_i(x)}`. -/
def ClosedGreedyCell {ι : Type*} (w : ι → E) (b : ι → ℝ) (i : ι) : Set E :=
  {x : E | ∀ j : ι, logit w b j x ≤ logit w b i x}

/-- Strict Top-`k` normal-fan routing cone for router rows `W` and active subset `S`. -/
def TopKCone {ι : Type*} (W : ι → E) (S : Finset ι) : Set E :=
  {x : E | ∀ i ∈ S, ∀ j ∉ S, 0 < inner ℝ (W i - W j) x}

theorem mem_topKCone_iff_logit_lt {ι : Type*} (W : ι → E) (S : Finset ι) (x : E) :
    x ∈ TopKCone W S ↔ ∀ i ∈ S, ∀ j ∉ S, inner ℝ (W j) x < inner ℝ (W i) x := by
  constructor <;> intro h i hi j hj
  · have hpos := h i hi j hj; rw [inner_sub_left] at hpos; linarith
  · rw [inner_sub_left]; linarith [h i hi j hj]

theorem logit_convex_comb {ι : Type*} (w : ι → E) (b : ι → ℝ) (i : ι) {x y : E} {α β : ℝ}
    (hαβ : α + β = 1) :
    logit w b i (α • x + β • y) = α * logit w b i x + β * logit w b i y := by
  unfold logit
  rw [inner_add_right, real_inner_smul_right, real_inner_smul_right]
  have hc : b i = (α + β) * b i := by rw [hαβ, one_mul]
  linarith

theorem closedGreedyCell_convex {ι : Type*} (w : ι → E) (b : ι → ℝ) (i : ι) :
    Convex ℝ (ClosedGreedyCell w b i) := fun _ hx _ hy _ _ hα hβ hαβ j => by
  rw [logit_convex_comb w b j hαβ, logit_convex_comb w b i hαβ]
  exact add_le_add (mul_le_mul_of_nonneg_left (hx j) hα) (mul_le_mul_of_nonneg_left (hy j) hβ)

theorem closedGreedyCell_isClosed {ι : Type*} (w : ι → E) (b : ι → ℝ) (i : ι) :
    IsClosed (ClosedGreedyCell w b i) := by
  have hset : ClosedGreedyCell w b i = ⋂ j : ι, {x : E | logit w b j x ≤ logit w b i x} := by
    ext x; simp [ClosedGreedyCell]
  rw [hset]
  exact isClosed_iInter fun j => isClosed_le
    ((continuous_const.inner continuous_id).add continuous_const)
    ((continuous_const.inner continuous_id).add continuous_const)

/-- Inverse-temperature-`β` LogSumExp tropical smoothing `β⁻¹ * log (∑_i exp (β * z i))`. -/
def logSumExp {ι : Type*} [Fintype ι] (β : ℝ) (z : ι → ℝ) : ℝ :=
  β⁻¹ * Real.log (∑ i : ι, Real.exp (β * z i))

private theorem finset_lse_sandwich {α : Type*} (s : Finset α) (f : α → ℝ) {a₀ : α}
    (ha₀ : a₀ ∈ s) (hmax : ∀ a ∈ s, f a ≤ f a₀) {β : ℝ} (hβ : 0 < β) :
    f a₀ ≤ β⁻¹ * Real.log (∑ a ∈ s, Real.exp (β * f a)) ∧
      β⁻¹ * Real.log (∑ a ∈ s, Real.exp (β * f a)) ≤ f a₀ + Real.log (s.card : ℝ) / β := by
  have hs_pos : (0 : ℝ) < (s.card : ℝ) := Nat.cast_pos.mpr (Finset.card_pos.mpr ⟨a₀, ha₀⟩)
  have hden_pos : 0 < ∑ a ∈ s, Real.exp (β * f a) :=
    Finset.sum_pos (fun _ _ => Real.exp_pos _) ⟨a₀, ha₀⟩
  constructor
  · have hle : Real.exp (β * f a₀) ≤ ∑ a ∈ s, Real.exp (β * f a) :=
      Finset.single_le_sum (f := fun a => Real.exp (β * f a)) (fun _ _ => (Real.exp_pos _).le) ha₀
    have hlog : β * f a₀ ≤ Real.log (∑ a ∈ s, Real.exp (β * f a)) := by
      rw [← Real.log_exp (β * f a₀)]; exact Real.log_le_log (Real.exp_pos _) hle
    calc f a₀ = β⁻¹ * (β * f a₀) := by field_simp [hβ.ne']
      _ ≤ β⁻¹ * Real.log (∑ a ∈ s, Real.exp (β * f a)) :=
          mul_le_mul_of_nonneg_left hlog (inv_nonneg.mpr hβ.le)
  · have hsum_le : ∑ a ∈ s, Real.exp (β * f a) ≤ (s.card : ℝ) * Real.exp (β * f a₀) := by
      calc ∑ a ∈ s, Real.exp (β * f a)
          ≤ ∑ _a ∈ s, Real.exp (β * f a₀) :=
            Finset.sum_le_sum fun a ha =>
              Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_left (hmax a ha) hβ.le)
        _ = (s.card : ℝ) * Real.exp (β * f a₀) := by simp
    have hlog : Real.log (∑ a ∈ s, Real.exp (β * f a)) ≤ Real.log (s.card : ℝ) + β * f a₀ := by
      calc Real.log (∑ a ∈ s, Real.exp (β * f a))
          ≤ Real.log ((s.card : ℝ) * Real.exp (β * f a₀)) := Real.log_le_log hden_pos hsum_le
        _ = Real.log (s.card : ℝ) + β * f a₀ := by
            rw [Real.log_mul hs_pos.ne' (Real.exp_pos _).ne', Real.log_exp]
    calc β⁻¹ * Real.log (∑ a ∈ s, Real.exp (β * f a))
        ≤ β⁻¹ * (Real.log (s.card : ℝ) + β * f a₀) :=
          mul_le_mul_of_nonneg_left hlog (inv_nonneg.mpr hβ.le)
      _ = f a₀ + Real.log (s.card : ℝ) / β := by field_simp [hβ.ne']; ring

/-- Exact LogSumExp–Max tropical sandwich: `M ≤ logSumExp β z ≤ M + log |ι| / β`. -/
theorem logSumExp_sandwich {ι : Type*} [Fintype ι] [Nonempty ι] {β : ℝ} (hβ : 0 < β) (z : ι → ℝ) :
    let M := Finset.univ.sup' Finset.univ_nonempty z
    M ≤ logSumExp β z ∧ logSumExp β z ≤ M + Real.log (Fintype.card ι : ℝ) / β := by
  intro M
  obtain ⟨i₀, hi₀_mem, hi₀⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty z
  have h := finset_lse_sandwich Finset.univ z hi₀_mem
    (fun i hi => hi₀ ▸ Finset.le_sup' z hi) hβ
  simpa [logSumExp, M, hi₀] using h

/-- Tropical limit: `logSumExp β z → max_i z_i` as `β → ∞`. -/
theorem logSumExp_tendsto_max {ι : Type*} [Fintype ι] [Nonempty ι] (z : ι → ℝ) :
    Filter.Tendsto (fun β : ℝ => logSumExp β z) Filter.atTop
      (nhds (Finset.univ.sup' Finset.univ_nonempty z)) := by
  let M := Finset.univ.sup' Finset.univ_nonempty z
  have hupper : Filter.Tendsto (fun β : ℝ => M + Real.log (Fintype.card ι : ℝ) / β)
      Filter.atTop (nhds M) := by
    simpa [add_zero] using (tendsto_const_nhds (x := M)).add
      ((tendsto_const_nhds (x := Real.log (Fintype.card ι : ℝ))).div_atTop Filter.tendsto_id)
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hupper ?_ ?_
  · filter_upwards [Filter.eventually_gt_atTop (0 : ℝ)] with β hβ; exact (logSumExp_sandwich hβ z).1
  · filter_upwards [Filter.eventually_gt_atTop (0 : ℝ)] with β hβ; exact (logSumExp_sandwich hβ z).2

variable {ι : Type*} [Fintype ι] [Nonempty ι]

/-- Tropical max-affine function `f(x) = max_{i ∈ ι} (⟨w_i, x⟩ + b_i)`. -/
def tropicalMaxAffine (w : ι → E) (b : ι → ℝ) (x : E) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty (fun i => logit w b i x)

theorem logit_le_tropicalMaxAffine (w : ι → E) (b : ι → ℝ) (i : ι) (x : E) :
    logit w b i x ≤ tropicalMaxAffine w b x :=
  Finset.le_sup' (fun j => logit w b j x) (Finset.mem_univ i)

theorem tropicalMaxAffine_le_iff (w : ι → E) (b : ι → ℝ) (x : E) (r : ℝ) :
    tropicalMaxAffine w b x ≤ r ↔ ∀ i : ι, logit w b i x ≤ r := by
  unfold tropicalMaxAffine
  simp [Finset.sup'_le_iff]

theorem exists_eq_tropicalMaxAffine (w : ι → E) (b : ι → ℝ) (x : E) :
    ∃ i : ι, tropicalMaxAffine w b x = logit w b i x := by
  obtain ⟨i, _, hi⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty (fun j => logit w b j x)
  exact ⟨i, hi⟩

/-- `f(x) = ℓ_i(x)` holds if and only if `x` lies in `ClosedGreedyCell w b i`. -/
theorem tropicalMaxAffine_eq_logit_iff (w : ι → E) (b : ι → ℝ) (i : ι) (x : E) :
    tropicalMaxAffine w b x = logit w b i x ↔ x ∈ ClosedGreedyCell w b i :=
  ⟨fun heq j => heq ▸ logit_le_tropicalMaxAffine w b j x,
   fun hmem => le_antisymm ((tropicalMaxAffine_le_iff w b x _).mpr hmem)
     (logit_le_tropicalMaxAffine w b i x)⟩

/-- The closed greedy activation cells cover the entire input space `E`. -/
theorem closedGreedyCell_iUnion_eq_univ (w : ι → E) (b : ι → ℝ) :
    (⋃ i : ι, ClosedGreedyCell w b i) = Set.univ := by
  ext x
  simp only [Set.mem_iUnion, Set.mem_univ, iff_true]
  obtain ⟨i, hi⟩ := exists_eq_tropicalMaxAffine w b x
  exact ⟨i, (tropicalMaxAffine_eq_logit_iff w b i x).mp hi⟩

omit [Fintype ι] [Nonempty ι] in
/-- Every linear activation cell of a tropical max-affine function is closed and convex. -/
theorem tropicalMaxAffine_cell_convex_and_closed (w : ι → E) (b : ι → ℝ) (i : ι) :
    Convex ℝ (ClosedGreedyCell w b i) ∧ IsClosed (ClosedGreedyCell w b i) :=
  ⟨closedGreedyCell_convex w b i, closedGreedyCell_isClosed w b i⟩

/-- Every tropical max-affine function is globally convex on `E`. -/
theorem tropicalMaxAffine_convex (w : ι → E) (b : ι → ℝ) :
    ConvexOn ℝ Set.univ (tropicalMaxAffine w b) := by
  refine ⟨convex_univ, fun x _ y _ α β hα hβ hαβ => ?_⟩
  change tropicalMaxAffine w b (α • x + β • y) ≤
    α * tropicalMaxAffine w b x + β * tropicalMaxAffine w b y
  rw [tropicalMaxAffine_le_iff]
  intro i
  rw [logit_convex_comb w b i hαβ]
  exact add_le_add
    (mul_le_mul_of_nonneg_left (logit_le_tropicalMaxAffine w b i x) hα)
    (mul_le_mul_of_nonneg_left (logit_le_tropicalMaxAffine w b i y) hβ)

/-- Exact global Lipschitz constant of a tropical max-affine function:
`|f(x) - f(y)| ≤ (max_i ‖w_i‖) * ‖x - y‖`. -/
theorem tropicalMaxAffine_lipschitz (w : ι → E) (b : ι → ℝ) (x y : E) :
    |tropicalMaxAffine w b x - tropicalMaxAffine w b y| ≤
      (Finset.univ.sup' Finset.univ_nonempty (fun i => ‖w i‖)) * ‖x - y‖ := by
  set L := Finset.univ.sup' Finset.univ_nonempty (fun i => ‖w i‖)
  have hstep : ∀ u v : E, tropicalMaxAffine w b u - tropicalMaxAffine w b v ≤ L * ‖u - v‖ := by
    intro u v
    obtain ⟨i, hi⟩ := exists_eq_tropicalMaxAffine w b u
    have hvi := logit_le_tropicalMaxAffine w b i v
    have hdiff : logit w b i u - logit w b i v = inner ℝ (w i) (u - v) := by
      unfold logit; rw [inner_sub_right]; ring
    have hcs := le_trans (le_abs_self _) (abs_real_inner_le_norm (w i) (u - v))
    have hwi : ‖w i‖ ≤ L := Finset.le_sup' (fun j => ‖w j‖) (Finset.mem_univ i)
    calc tropicalMaxAffine w b u - tropicalMaxAffine w b v
        ≤ logit w b i u - logit w b i v := by linarith
      _ = inner ℝ (w i) (u - v) := hdiff
      _ ≤ ‖w i‖ * ‖u - v‖ := hcs
      _ ≤ L * ‖u - v‖ := mul_le_mul_of_nonneg_right hwi (norm_nonneg _)
  rw [abs_sub_le_iff]
  exact ⟨hstep x y, by rw [norm_sub_rev]; exact hstep y x⟩

/-- Every tropical max-affine function is continuous on `E`. -/
theorem tropicalMaxAffine_continuous (w : ι → E) (b : ι → ℝ) :
    Continuous (tropicalMaxAffine w b) := by
  set L : ℝ := Finset.univ.sup' Finset.univ_nonempty (fun i => ‖w i‖)
  have hL_nn : 0 ≤ L := le_trans (norm_nonneg (w (Classical.arbitrary ι)))
    (Finset.le_sup' (fun j => ‖w j‖) (Finset.mem_univ (Classical.arbitrary ι)))
  exact (lipschitzWith_iff_dist_le_mul.mpr fun x y => by
    rw [Real.dist_eq, dist_eq_norm]; exact tropicalMaxAffine_lipschitz w b x y :
    LipschitzWith ⟨L, hL_nn⟩ (tropicalMaxAffine w b)).continuous

/-- Adding a common affine term `⟨u, x⟩ + c` to every branch adds `⟨u, x⟩ + c` to
`tropicalMaxAffine`. -/
theorem tropicalMaxAffine_add_affine (w : ι → E) (b : ι → ℝ) (u : E) (c : ℝ) (x : E) :
    tropicalMaxAffine (fun i => w i + u) (fun i => b i + c) x =
      tropicalMaxAffine w b x + (inner ℝ u x + c) := by
  apply le_antisymm
  · rw [tropicalMaxAffine_le_iff]; intro i
    have hle := logit_le_tropicalMaxAffine w b i x
    unfold logit at hle ⊢; rw [inner_add_left]; linarith
  · have hle : tropicalMaxAffine w b x ≤
        tropicalMaxAffine (fun i => w i + u) (fun i => b i + c) x - (inner ℝ u x + c) := by
      rw [tropicalMaxAffine_le_iff]; intro i
      have h := logit_le_tropicalMaxAffine (fun j => w j + u) (fun j => b j + c) i x
      unfold logit at h ⊢; rw [inner_add_left] at h; linarith
    linarith

/-- Shifting every bias by a constant `c` shifts `tropicalMaxAffine` by `+ c`. -/
theorem tropicalMaxAffine_add_const (w : ι → E) (b : ι → ℝ) (c : ℝ) (x : E) :
    tropicalMaxAffine w (fun i => b i + c) x = tropicalMaxAffine w b x + c := by
  simpa using tropicalMaxAffine_add_affine w b 0 c x

/-- Positive 1-homogeneity of zero-bias tropical max-affine maps: `f(c • x) = c * f(x)`. -/
theorem tropicalMaxAffine_pos_homog (w : ι → E) {c : ℝ} (hc : 0 ≤ c) (x : E) :
    tropicalMaxAffine w 0 (c • x) = c * tropicalMaxAffine w 0 x := by
  apply le_antisymm
  · rw [tropicalMaxAffine_le_iff]; intro i
    have hle := logit_le_tropicalMaxAffine w 0 i x
    unfold logit at hle ⊢; simp only [Pi.zero_apply, add_zero] at hle ⊢
    rw [real_inner_smul_right]; exact mul_le_mul_of_nonneg_left hle hc
  · obtain ⟨i, hi⟩ := exists_eq_tropicalMaxAffine w 0 x
    have hle := logit_le_tropicalMaxAffine w 0 i (c • x)
    unfold logit at hi hle; simp only [Pi.zero_apply, add_zero] at hi hle
    rw [hi, real_inner_smul_right] at *; exact hle

/-- Subadditivity of zero-bias tropical max-affine maps (support functions of convex hulls). -/
theorem tropicalMaxAffine_subadditive_zero_bias (w : ι → E) (x y : E) :
    tropicalMaxAffine w 0 (x + y) ≤ tropicalMaxAffine w 0 x + tropicalMaxAffine w 0 y := by
  rw [tropicalMaxAffine_le_iff]; intro i
  have hx := logit_le_tropicalMaxAffine w 0 i x
  have hy := logit_le_tropicalMaxAffine w 0 i y
  unfold logit at hx hy ⊢; simp only [Pi.zero_apply, add_zero] at hx hy ⊢
  rw [inner_add_right]; linarith

/-- **Normal-Fan / `TopKCone` Identification (`b = 0`):**
At zero bias, `i` is the unique strict maximizer of `tropicalMaxAffine w 0 x` if and only if
`x` lies in the strict Top-1 normal-fan cone `TopKCone w {i}`. -/
theorem tropicalMaxAffine_unique_max_iff_topKCone [DecidableEq ι] (w : ι → E) (i : ι) (x : E) :
    (∀ j : ι, j ≠ i → logit w 0 j x < tropicalMaxAffine w 0 x) ↔ x ∈ TopKCone w {i} := by
  rw [mem_topKCone_iff_logit_lt]
  constructor
  · intro hstrict k hk j hj
    obtain rfl : k = i := Finset.mem_singleton.mp hk
    have hji : j ≠ k := by simpa [Finset.mem_singleton] using hj
    obtain ⟨m, hm⟩ := exists_eq_tropicalMaxAffine w 0 x
    obtain rfl : m = k := by_contra fun hne => lt_irrefl _ (hm ▸ hstrict m hne)
    have hlt := hstrict j hji; rw [hm] at hlt
    unfold logit at hlt; simpa only [Pi.zero_apply, add_zero] using hlt
  · intro hcone j hji
    have hlt : inner ℝ (w j) x < inner ℝ (w i) x :=
      hcone i (Finset.mem_singleton_self i) j (by simpa [Finset.mem_singleton] using hji)
    have hle := logit_le_tropicalMaxAffine w 0 i x
    unfold logit at hle ⊢; simp only [Pi.zero_apply, add_zero] at hle ⊢; linarith

/-- **LogSumExp–Tropical Max-Affine Sandwich:**
For every `β > 0`, `f(x) ≤ logSumExp β (ℓ(x)) ≤ f(x) + log |ι| / β`. -/
theorem logSumExp_tropicalMaxAffine_sandwich (w : ι → E) (b : ι → ℝ) {β : ℝ} (hβ : 0 < β) (x : E) :
    tropicalMaxAffine w b x ≤ logSumExp β (fun i => logit w b i x) ∧
      logSumExp β (fun i => logit w b i x) ≤
        tropicalMaxAffine w b x + Real.log (Fintype.card ι : ℝ) / β :=
  logSumExp_sandwich hβ (fun i => logit w b i x)

/-- Exact tropical zero-temperature limit `logSumExp β (ℓ(x)) → tropicalMaxAffine w b x` as `β → ∞`. -/
theorem logSumExp_tendsto_tropicalMaxAffine (w : ι → E) (b : ι → ℝ) (x : E) :
    Filter.Tendsto (fun β : ℝ => logSumExp β (fun i => logit w b i x))
      Filter.atTop (nhds (tropicalMaxAffine w b x)) :=
  logSumExp_tendsto_max (fun i => logit w b i x)

end TropicalMaxAffine

/-! ## Part II: Exact Difference-of-Convex (DC) Tropical Representation of ReLU, LeakyReLU & Maxout MLPs -/

section DCTropicalMLP

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Subset-sum weights indexed by `S : Finset J` for the `2^|J|`-term tropical expansion of a
sum of ReLUs. -/
def dcWeights {J : Type*} (w : J → E) (S : Finset J) : E :=
  ∑ j ∈ S, w j

/-- Subset-sum biases indexed by `S : Finset J` for the `2^|J|`-term tropical expansion of a
sum of ReLUs. -/
def dcBiases {J : Type*} (b : J → ℝ) (S : Finset J) : ℝ :=
  ∑ j ∈ S, b j

private theorem split_pos_neg_part (t : ℝ) : t = max 0 t - max 0 (-t) := by
  rcases le_total 0 t with h | h
  · rw [max_eq_right h, max_eq_left (by linarith), sub_zero]
  · rw [max_eq_left h, max_eq_right (by linarith), zero_sub, neg_neg]

private theorem sum_weighted_split {J : Type*} [Fintype J] (a f : J → ℝ) :
    (∑ j : J, a j * f j) =
      (∑ j : J, max 0 (a j) * f j) - (∑ j : J, max 0 (-a j) * f j) := by
  rw [← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun j _ => by rw [← sub_mul, ← split_pos_neg_part (a j)]

/-- `1`-Lipschitzness of ReLU: `|max 0 u - max 0 v| ≤ |u - v|`. -/
theorem abs_relu_sub_relu_le (u v : ℝ) : |max 0 u - max 0 v| ≤ |u - v| := by
  rcases le_total 0 u with hu | hu <;> rcases le_total 0 v with hv | hv
  · rw [max_eq_right hu, max_eq_right hv]
  · rw [max_eq_right hu, max_eq_left hv, sub_zero, abs_of_nonneg hu, abs_of_nonneg (by linarith)]
    linarith
  · rw [max_eq_left hu, max_eq_right hv, zero_sub, abs_neg, abs_of_nonneg hv,
      abs_of_nonpos (by linarith)]
    linarith
  · rw [max_eq_left hu, max_eq_left hv, sub_self, abs_zero]; exact abs_nonneg _

/-- **Exact `2^|J|`-Term Tropical Expansion of a Sum of ReLUs:**
`∑_{j ∈ J} max(0, ⟨w_j, x⟩ + b_j) = max_{S ⊆ J} (⟨∑_{j ∈ S} w_j, x⟩ + ∑_{j ∈ S} b_j)`. -/
theorem sum_relu_eq_tropicalMaxAffine {J : Type*} [Fintype J]
    (w : J → E) (b : J → ℝ) (x : E) :
    (∑ j : J, max 0 (inner ℝ (w j) x + b j)) =
      tropicalMaxAffine (dcWeights w) (dcBiases b) x := by
  classical
  have hlogit_eq : ∀ S : Finset J,
      logit (dcWeights w) (dcBiases b) S x = ∑ j ∈ S, (inner ℝ (w j) x + b j) := fun S => by
    unfold logit dcWeights dcBiases; rw [sum_inner, ← Finset.sum_add_distrib]
  apply le_antisymm
  · let Sstar : Finset J := Finset.univ.filter (fun j => 0 ≤ inner ℝ (w j) x + b j)
    have hsum_eq : (∑ j : J, max 0 (inner ℝ (w j) x + b j)) =
        ∑ j ∈ Sstar, (inner ℝ (w j) x + b j) := by
      rw [← Finset.sum_filter_add_sum_filter_not (s := Finset.univ)
        (p := fun j => 0 ≤ inner ℝ (w j) x + b j)]
      rw [Finset.sum_congr rfl fun j hj => max_eq_right (Finset.mem_filter.mp hj).2,
        Finset.sum_eq_zero fun j hj => max_eq_left (not_le.mp (Finset.mem_filter.mp hj).2).le,
        add_zero]
    rw [hsum_eq, ← hlogit_eq Sstar]
    exact logit_le_tropicalMaxAffine (dcWeights w) (dcBiases b) Sstar x
  · rw [tropicalMaxAffine_le_iff]; intro S; rw [hlogit_eq S]
    exact (Finset.sum_le_sum fun j _ => le_max_right 0 _).trans
      (Finset.sum_le_univ_sum_of_nonneg fun _ => le_max_left 0 _)

/-- Exact tropical expansion of a nonnegative weighted sum of ReLUs. -/
theorem sum_nonneg_relu_eq_tropicalMaxAffine {J : Type*} [Fintype J]
    (a : J → ℝ) (ha : ∀ j : J, 0 ≤ a j) (w : J → E) (b : J → ℝ) (x : E) :
    (∑ j : J, a j * max 0 (inner ℝ (w j) x + b j)) =
      tropicalMaxAffine (dcWeights (fun j => a j • w j)) (dcBiases (fun j => a j * b j)) x := by
  have hterm : ∀ j : J,
      a j * max 0 (inner ℝ (w j) x + b j) = max 0 (inner ℝ (a j • w j) x + a j * b j) := fun j => by
    rw [mul_max_of_nonneg _ _ (ha j), mul_zero, real_inner_smul_left, mul_add]
  simp_rw [hterm]
  exact sum_relu_eq_tropicalMaxAffine (fun j => a j • w j) (fun j => a j * b j) x

/-- One-hidden-layer ReLU MLP `c + ∑_{j ∈ J} a_j max(0, ⟨w_j, x⟩ + b_j)`. -/
def reluMLP {J : Type*} [Fintype J]
    (a : J → ℝ) (w : J → E) (b : J → ℝ) (c : ℝ) (x : E) : ℝ :=
  c + ∑ j : J, a j * max 0 (inner ℝ (w j) x + b j)

/-- **Exact Difference-of-Convex (DC) Tropical Representation of Any 1-Hidden-Layer ReLU MLP:**
Every `reluMLP a w b c` decomposes identically as `f_+(x) - f_-(x)` where both `f_+` and `f_-`
are explicit `2^|J|`-term convex tropical max-affine functions. -/
theorem reluMLP_dc_tropical_decomposition {J : Type*} [Fintype J]
    (a : J → ℝ) (w : J → E) (b : J → ℝ) (c : ℝ) :
    let fPos : E → ℝ := tropicalMaxAffine
      (dcWeights (fun j => max 0 (a j) • w j))
      (fun S => dcBiases (fun j => max 0 (a j) * b j) S + c)
    let fNeg : E → ℝ := tropicalMaxAffine
      (dcWeights (fun j => max 0 (-a j) • w j))
      (dcBiases (fun j => max 0 (-a j) * b j))
    ConvexOn ℝ Set.univ fPos ∧ ConvexOn ℝ Set.univ fNeg ∧
      ∀ x : E, reluMLP a w b c x = fPos x - fNeg x := by
  intro fPos fNeg
  refine ⟨tropicalMaxAffine_convex _ _, tropicalMaxAffine_convex _ _, fun x => ?_⟩
  have hpos := sum_nonneg_relu_eq_tropicalMaxAffine (fun j => max 0 (a j))
    (fun _ => le_max_left 0 _) w b x
  have hneg := sum_nonneg_relu_eq_tropicalMaxAffine (fun j => max 0 (-a j))
    (fun _ => le_max_left 0 _) w b x
  unfold reluMLP; dsimp only [fPos, fNeg]
  rw [tropicalMaxAffine_add_const, sum_weighted_split a, hpos, hneg]; ring

/-- **Exact Global Lipschitz Bound for Any 1-Hidden-Layer ReLU MLP:**
`|reluMLP a w b c x - reluMLP a w b c y| ≤ (∑_j |a_j| ‖w_j‖) * ‖x - y‖`. -/
theorem reluMLP_lipschitz {J : Type*} [Fintype J]
    (a : J → ℝ) (w : J → E) (b : J → ℝ) (c : ℝ) (x y : E) :
    |reluMLP a w b c x - reluMLP a w b c y| ≤ (∑ j : J, |a j| * ‖w j‖) * ‖x - y‖ := by
  unfold reluMLP
  rw [add_sub_add_left_eq_sub, ← Finset.sum_sub_distrib, Finset.sum_mul]
  refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun j _ => ?_)
  rw [← mul_sub, abs_mul, mul_assoc]
  refine mul_le_mul_of_nonneg_left ?_ (abs_nonneg _)
  have h1 := abs_relu_sub_relu_le (inner ℝ (w j) x + b j) (inner ℝ (w j) y + b j)
  have h2 : (inner ℝ (w j) x + b j) - (inner ℝ (w j) y + b j) = inner ℝ (w j) (x - y) := by
    rw [inner_sub_right]; ring
  exact (h2 ▸ h1).trans (abs_real_inner_le_norm (w j) (x - y))

/-- LeakyReLU activation with negative-slope parameter `α : ℝ`. -/
def leakyRelu (α t : ℝ) : ℝ :=
  if 0 ≤ t then t else α * t

/-- Universal algebraic identity: `leakyRelu α t = α * t + (1 - α) * max 0 t`. -/
theorem leakyRelu_eq_linear_add_relu (α t : ℝ) :
    leakyRelu α t = α * t + (1 - α) * max 0 t := by
  unfold leakyRelu
  by_cases h : 0 ≤ t
  · rw [if_pos h, max_eq_right h]; ring
  · rw [if_neg h, max_eq_left (not_le.mp h).le]; ring

/-- One-hidden-layer LeakyReLU MLP `c + ∑_{j ∈ J} a_j leakyRelu α (⟨w_j, x⟩ + b_j)`. -/
def leakyReluMLP {J : Type*} [Fintype J]
    (α : ℝ) (a : J → ℝ) (w : J → E) (b : J → ℝ) (c : ℝ) (x : E) : ℝ :=
  c + ∑ j : J, a j * leakyRelu α (inner ℝ (w j) x + b j)

/-- **Exact DC Tropical Representation of Any 1-Hidden-Layer LeakyReLU MLP:**
Every `leakyReluMLP α a w b c` decomposes identically as `f_+(x) - f_-(x)` where both `f_+` and
`f_-` are explicit convex `tropicalMaxAffine` functions. -/
theorem leakyReluMLP_dc_tropical_decomposition {J : Type*} [Fintype J]
    (α : ℝ) (a : J → ℝ) (w : J → E) (b : J → ℝ) (c : ℝ) :
    let uLin : E := ∑ j : J, (α * a j) • w j
    let cLin : ℝ := c + ∑ j : J, α * a j * b j
    let aEff : J → ℝ := fun j => (1 - α) * a j
    let fPos : E → ℝ := tropicalMaxAffine
      (fun S => dcWeights (fun j => max 0 (aEff j) • w j) S + uLin)
      (fun S => dcBiases (fun j => max 0 (aEff j) * b j) S + cLin)
    let fNeg : E → ℝ := tropicalMaxAffine
      (dcWeights (fun j => max 0 (-aEff j) • w j))
      (dcBiases (fun j => max 0 (-aEff j) * b j))
    ConvexOn ℝ Set.univ fPos ∧ ConvexOn ℝ Set.univ fNeg ∧
      ∀ x : E, leakyReluMLP α a w b c x = fPos x - fNeg x := by
  intro uLin cLin aEff fPos fNeg
  refine ⟨tropicalMaxAffine_convex _ _, tropicalMaxAffine_convex _ _, fun x => ?_⟩
  have hdc := (reluMLP_dc_tropical_decomposition aEff w b cLin).2.2 x
  have hlin : inner ℝ uLin x = ∑ j : J, α * a j * inner ℝ (w j) x := by
    dsimp only [uLin]; rw [sum_inner]
    exact Finset.sum_congr rfl fun j _ => real_inner_smul_left _ _ _
  have hrewrite : leakyReluMLP α a w b c x = reluMLP aEff w b cLin x + inner ℝ uLin x := by
    unfold leakyReluMLP reluMLP; dsimp only [cLin, aEff]; rw [hlin]
    have hsum : (∑ j : J, a j * leakyRelu α (inner ℝ (w j) x + b j)) =
        (∑ j : J, α * a j * inner ℝ (w j) x) + (∑ j : J, α * a j * b j) +
        (∑ j : J, ((1 - α) * a j) * max 0 (inner ℝ (w j) x + b j)) := by
      rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
      exact Finset.sum_congr rfl fun j _ => by rw [leakyRelu_eq_linear_add_relu]; ring
    rw [hsum]; ring
  have hfpos : fPos x =
      tropicalMaxAffine (dcWeights (fun j => max 0 (aEff j) • w j))
        (fun S => dcBiases (fun j => max 0 (aEff j) * b j) S + cLin) x + inner ℝ uLin x := by
    dsimp only [fPos]; rw [tropicalMaxAffine_add_affine, tropicalMaxAffine_add_const]; ring
  rw [hrewrite, hdc, hfpos]; ring

/-- **Exact Tropical Sum Identity (Minkowski Sum of Newton Polytopes):**
A finite sum of tropical max-affine functions equals a single tropical max-affine function indexed
by choice tuples `σ : J → K`. -/
theorem sum_tropicalMaxAffine_eq_tropicalMaxAffine
    {J K : Type*} [Fintype J] [DecidableEq J] [Fintype K] [Nonempty K]
    (w : J → K → E) (b : J → K → ℝ) (x : E) :
    (∑ j : J, tropicalMaxAffine (w j) (b j) x) =
      tropicalMaxAffine (fun σ : J → K => ∑ j : J, w j (σ j))
        (fun σ : J → K => ∑ j : J, b j (σ j)) x := by
  have hlogit : ∀ σ : J → K,
      logit (fun τ : J → K => ∑ j : J, w j (τ j))
        (fun τ : J → K => ∑ j : J, b j (τ j)) σ x =
      ∑ j : J, logit (w j) (b j) (σ j) x := fun σ => by
    unfold logit; rw [sum_inner, ← Finset.sum_add_distrib]
  apply le_antisymm
  · let σstar : J → K := fun j => Classical.choose (exists_eq_tropicalMaxAffine (w j) (b j) x)
    calc (∑ j : J, tropicalMaxAffine (w j) (b j) x)
        = ∑ j : J, logit (w j) (b j) (σstar j) x :=
          Finset.sum_congr rfl fun j _ => Classical.choose_spec (exists_eq_tropicalMaxAffine (w j) (b j) x)
      _ = logit _ _ σstar x := (hlogit σstar).symm
      _ ≤ tropicalMaxAffine _ _ x := logit_le_tropicalMaxAffine _ _ σstar x
  · rw [tropicalMaxAffine_le_iff]; intro σ; rw [hlogit σ]
    exact Finset.sum_le_sum fun j _ => logit_le_tropicalMaxAffine (w j) (b j) (σ j) x

/-- One-hidden-layer Maxout MLP `c + ∑_{j ∈ J} a_j max_{k ∈ K} (⟨w_{j,k}, x⟩ + b_{j,k})`. -/
def maxoutMLP {J K : Type*} [Fintype J] [Fintype K] [Nonempty K]
    (a : J → ℝ) (w : J → K → E) (b : J → K → ℝ) (c : ℝ) (x : E) : ℝ :=
  c + ∑ j : J, a j * tropicalMaxAffine (w j) (b j) x

/-- Nonnegative scaling distributes into `tropicalMaxAffine`. -/
theorem mul_tropicalMaxAffine_of_nonneg {ι : Type*} [Fintype ι] [Nonempty ι]
    {α : ℝ} (hα : 0 ≤ α) (w : ι → E) (b : ι → ℝ) (x : E) :
    α * tropicalMaxAffine w b x =
      tropicalMaxAffine (fun i => α • w i) (fun i => α * b i) x := by
  apply le_antisymm
  · obtain ⟨i, hi⟩ := exists_eq_tropicalMaxAffine w b x
    have hle := logit_le_tropicalMaxAffine (fun j => α • w j) (fun j => α * b j) i x
    rw [hi]; unfold logit at hle ⊢; rw [real_inner_smul_left] at hle; linarith
  · rw [tropicalMaxAffine_le_iff]; intro i
    have hle := logit_le_tropicalMaxAffine w b i x
    unfold logit at hle ⊢; rw [real_inner_smul_left, ← mul_add]
    exact mul_le_mul_of_nonneg_left hle hα

/-- **Exact DC Tropical Representation of Any 1-Hidden-Layer Maxout MLP:**
Every `maxoutMLP a w b c` decomposes identically as `f_+(x) - f_-(x)` where both `f_+` and `f_-`
are explicit convex `tropicalMaxAffine` functions indexed by choice tuples `σ : J → K`. -/
theorem maxoutMLP_dc_tropical_decomposition
    {J K : Type*} [Fintype J] [DecidableEq J] [Fintype K] [Nonempty K]
    (a : J → ℝ) (w : J → K → E) (b : J → K → ℝ) (c : ℝ) :
    let fPos : E → ℝ := tropicalMaxAffine
      (fun σ : J → K => ∑ j : J, max 0 (a j) • w j (σ j))
      (fun σ : J → K => (∑ j : J, max 0 (a j) * b j (σ j)) + c)
    let fNeg : E → ℝ := tropicalMaxAffine
      (fun σ : J → K => ∑ j : J, max 0 (-a j) • w j (σ j))
      (fun σ : J → K => ∑ j : J, max 0 (-a j) * b j (σ j))
    ConvexOn ℝ Set.univ fPos ∧ ConvexOn ℝ Set.univ fNeg ∧
      ∀ x : E, maxoutMLP a w b c x = fPos x - fNeg x := by
  intro fPos fNeg
  refine ⟨tropicalMaxAffine_convex _ _, tropicalMaxAffine_convex _ _, fun x => ?_⟩
  have hpos : (∑ j : J, max 0 (a j) * tropicalMaxAffine (w j) (b j) x) =
      tropicalMaxAffine (fun σ : J → K => ∑ j : J, max 0 (a j) • w j (σ j))
        (fun σ : J → K => ∑ j : J, max 0 (a j) * b j (σ j)) x := by
    simp_rw [mul_tropicalMaxAffine_of_nonneg (le_max_left 0 _)]
    exact sum_tropicalMaxAffine_eq_tropicalMaxAffine _ _ x
  have hneg : (∑ j : J, max 0 (-a j) * tropicalMaxAffine (w j) (b j) x) =
      tropicalMaxAffine (fun σ : J → K => ∑ j : J, max 0 (-a j) • w j (σ j))
        (fun σ : J → K => ∑ j : J, max 0 (-a j) * b j (σ j)) x := by
    simp_rw [mul_tropicalMaxAffine_of_nonneg (le_max_left 0 _)]
    exact sum_tropicalMaxAffine_eq_tropicalMaxAffine _ _ x
  unfold maxoutMLP; dsimp only [fPos, fNeg]
  rw [tropicalMaxAffine_add_const, sum_weighted_split a, hpos, hneg]; ring

/-- **Exact Global Lipschitz Bound for Any 1-Hidden-Layer Maxout MLP:**
`|maxoutMLP a w b c x - maxoutMLP a w b c y| ≤ (∑_j |a_j| max_k ‖w_{j,k}‖) * ‖x - y‖`. -/
theorem maxoutMLP_lipschitz {J K : Type*} [Fintype J] [Fintype K] [Nonempty K]
    (a : J → ℝ) (w : J → K → E) (b : J → K → ℝ) (c : ℝ) (x y : E) :
    |maxoutMLP a w b c x - maxoutMLP a w b c y| ≤
      (∑ j : J, |a j| * Finset.univ.sup' Finset.univ_nonempty (fun k => ‖w j k‖)) * ‖x - y‖ := by
  unfold maxoutMLP
  rw [add_sub_add_left_eq_sub, ← Finset.sum_sub_distrib, Finset.sum_mul]
  refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun j _ => ?_)
  rw [← mul_sub, abs_mul, mul_assoc]
  exact mul_le_mul_of_nonneg_left (tropicalMaxAffine_lipschitz (w j) (b j) x y) (abs_nonneg _)

end DCTropicalMLP

/-! ## Part III: Exact Zaslavsky Hyperplane-Arrangement Bound & Depth-`L` ReLU-Network Ceiling -/

section ZaslavskyAndDepthL

/-- Zaslavsky's maximum region count for `m` affine hyperplanes in dimension `d`:
`R(m, d) = ∑_{k=0}^d C(m, k)`. -/
def zaslavskySum (m d : ℕ) : ℕ :=
  ∑ k ∈ Finset.range (d + 1), Nat.choose m k

theorem zaslavskySum_zero_left (d : ℕ) : zaslavskySum 0 d = 1 := by
  unfold zaslavskySum; rw [Finset.sum_range_succ']; simp [Nat.choose_zero_succ]

theorem zaslavskySum_zero_right (m : ℕ) : zaslavskySum m 0 = 1 := by
  unfold zaslavskySum; simp

theorem zaslavskySum_one_right (m : ℕ) : zaslavskySum m 1 = m + 1 := by
  unfold zaslavskySum; simp [Finset.sum_range_succ]; omega

/-- Exact Zaslavsky deletion–restriction Pascal recurrence:
`R(m + 1, d + 1) = R(m, d + 1) + R(m, d)`. -/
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

/-- Exact saturation at `d ≥ m`: `R(m, d) = 2^m`. -/
theorem zaslavskySum_eq_two_pow_of_le {m d : ℕ} (h : m ≤ d) :
    zaslavskySum m d = 2 ^ m := by
  unfold zaslavskySum; rw [← Nat.sum_range_choose m]; symm
  exact Finset.sum_subset (Finset.range_mono (Nat.succ_le_succ h)) fun k _ hk =>
    Nat.choose_eq_zero_of_lt (by rw [Finset.mem_range] at hk; omega)

/-- Global upper bound `R(m, d) ≤ 2^m`. -/
theorem zaslavskySum_le_two_pow (m d : ℕ) : zaslavskySum m d ≤ 2 ^ m := by
  rcases le_total m d with h | h
  · rw [zaslavskySum_eq_two_pow_of_le h]
  · unfold zaslavskySum; rw [← Nat.sum_range_choose m]
    exact Finset.sum_le_sum_of_subset (Finset.range_mono (Nat.succ_le_succ h))

/-- Strict open sign-pattern realization for `m` affine hyperplanes `(L_i, b_i)` on a real
vector space `V`. -/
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

/-- **Exact Zaslavsky Hyperplane-Arrangement Region Bound:**
In any finite-dimensional real vector space `V` with `dim V ≤ d`, any finite set `S` of
realizable strict open sign patterns of `m` affine hyperplanes `(L_i, b_i)` satisfies
`S.card ≤ ∑_{k=0}^d Nat.choose m k`. -/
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

/-- Inner-product specialization of `zaslavsky_region_bound`. -/
theorem zaslavsky_inner_product_bound (m d : ℕ)
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    (hdim : Module.finrank ℝ E ≤ d)
    (w : Fin m → E) (b : Fin m → ℝ)
    (S : Finset (Fin m → Bool))
    (hS : ∀ σ ∈ S, ∃ x : E,
      ∀ i : Fin m, if σ i then 0 < inner ℝ (w i) x + b i else inner ℝ (w i) x + b i < 0) :
    S.card ≤ zaslavskySum m d :=
  zaslavsky_region_bound m d hdim (fun i => innerSL ℝ (w i)) b S fun σ hσ =>
    let ⟨x, hx⟩ := hS σ hσ; ⟨x, fun i => by simpa using hx i⟩

/-- **Exact 1D Tightness Witness for Zaslavsky's Bound (`R(m, 1) = m + 1`):**
In `ℝ`, `m` distinct affine points realize exactly `m + 1 = zaslavskySum m 1` strict open sign patterns. -/
theorem zaslavsky_1d_tight_witness (m : ℕ) :
    ∃ (L : Fin m → ℝ →ₗ[ℝ] ℝ) (b : Fin m → ℝ) (S : Finset (Fin m → Bool)),
      S.card = zaslavskySum m 1 ∧
      ∀ σ ∈ S, ∃ x : ℝ, RealizesSign L b σ x := by
  let L : Fin m → ℝ →ₗ[ℝ] ℝ := fun _ => LinearMap.id
  let b : Fin m → ℝ := fun i => -(i.val : ℝ) - (1 / 2 : ℝ)
  let pat : Fin (m + 1) → (Fin m → Bool) := fun k i => decide (i.val < k.val)
  have hpat_inj : Function.Injective pat := fun k₁ k₂ hEq => by_contra fun hne => by
    rcases lt_or_gt_of_ne (fun h => hne (Fin.ext h)) with hlt | hlt
    · have hidx := congrFun hEq ⟨k₁.val, by omega⟩; simp [pat, hlt] at hidx
    · have hidx := congrFun hEq ⟨k₂.val, by omega⟩; simp [pat, hlt] at hidx
  refine ⟨L, b, Finset.univ.image pat, ?_, fun σ hσ => ?_⟩
  · rw [Finset.card_image_of_injective _ hpat_inj, Finset.card_univ, Fintype.card_fin,
      zaslavskySum_one_right]
  · obtain ⟨k, _, rfl⟩ := Finset.mem_image.mp hσ
    refine ⟨(k.val : ℝ), fun i => ?_⟩
    dsimp only [L, b, pat, LinearMap.id_apply]
    by_cases hik : i.val < k.val
    · simp only [hik, decide_true, ↓reduceIte]
      have : (i.val : ℝ) + 1 ≤ (k.val : ℝ) := by exact_mod_cast (hik : i.val + 1 ≤ k.val)
      linarith
    · simp only [hik, decide_false, Bool.false_eq_true, ↓reduceIte]
      have : (k.val : ℝ) ≤ (i.val : ℝ) := by exact_mod_cast not_lt.mp hik
      linarith

/-- A single affine + ReLU layer from `ℝ^{d_in}` to `ℝ^{d_out}`. -/
structure ReLULayer (d_in d_out : ℕ) where
  W : (Fin d_in → ℝ) →ₗ[ℝ] (Fin d_out → ℝ)
  b : Fin d_out → ℝ

/-- Affine pre-activation `W x + b` of a ReLU layer. -/
def ReLULayer.preact {d_in d_out : ℕ} (layer : ReLULayer d_in d_out) (x : Fin d_in → ℝ) :
    Fin d_out → ℝ :=
  layer.W x + layer.b

/-- Post-activation `max(0, W x + b)` of a ReLU layer. -/
def ReLULayer.apply {d_in d_out : ℕ} (layer : ReLULayer d_in d_out)
    (x : Fin d_in → ℝ) : Fin d_out → ℝ :=
  fun i => max 0 (layer.preact x i)

/-- A depth-`L` feedforward ReLU network with layer width sequence `w : ℕ → ℕ`. -/
def ReLUNet (w : ℕ → ℕ) (L : ℕ) : Type :=
  ∀ ℓ : Fin L, ReLULayer (w ℓ.val) (w (ℓ.val + 1))

/-- Hidden representation at layer `k ≤ L`. -/
def ReLUNet.hidden {w : ℕ → ℕ} {L : ℕ} (net : ReLUNet w L) :
    (k : ℕ) → (k ≤ L) → (Fin (w 0) → ℝ) → (Fin (w k) → ℝ)
  | 0, _, x => x
  | k + 1, hk, x => (net ⟨k, hk⟩).apply (net.hidden k (Nat.le_of_lt hk) x)

/-- Pre-activation at layer `ℓ : Fin L`. -/
def ReLUNet.preact {w : ℕ → ℕ} {L : ℕ} (net : ReLUNet w L)
    (ℓ : Fin L) (x : Fin (w 0) → ℝ) : Fin (w (ℓ.val + 1)) → ℝ :=
  (net ℓ).preact (net.hidden ℓ.val ℓ.isLt.le x)

/-- Strict open activation sign-pattern trajectory across all `L` layers of `net`. -/
def ReLUNet.RealizesPattern {w : ℕ → ℕ} {L : ℕ} (net : ReLUNet w L)
    (σ : ∀ ℓ : Fin L, Fin (w (ℓ.val + 1)) → Bool) (x : Fin (w 0) → ℝ) : Prop :=
  ∀ ℓ : Fin L, ∀ i : Fin (w (ℓ.val + 1)),
    if σ ℓ i then 0 < net.preact ℓ x i else net.preact ℓ x i < 0

/-- Cumulative bottleneck width `min_{0 ≤ j ≤ k} w j` up to layer `k`. -/
def bottleneckWidth (w : ℕ → ℕ) : ℕ → ℕ
  | 0 => w 0
  | k + 1 => min (bottleneckWidth w k) (w (k + 1))

theorem bottleneckWidth_zero (w : ℕ → ℕ) : bottleneckWidth w 0 = w 0 := rfl

theorem bottleneckWidth_succ (w : ℕ → ℕ) (k : ℕ) :
    bottleneckWidth w (k + 1) = min (bottleneckWidth w k) (w (k + 1)) := rfl

theorem bottleneckWidth_le (w : ℕ → ℕ) {j k : ℕ} (h : j ≤ k) :
    bottleneckWidth w k ≤ w j := by
  induction k with
  | zero => have hj : j = 0 := Nat.le_zero.mp h; subst hj; exact le_rfl
  | succ k ih =>
    rw [bottleneckWidth_succ]
    rcases Nat.eq_or_lt_of_le h with rfl | hlt
    · exact min_le_right _ _
    · exact le_trans (min_le_left _ _) (ih (Nat.le_of_lt_succ hlt))

/-- Diagonal 0/1 gate mask linear operator for a fixed layer sign pattern `s`. -/
def gateMask {m : ℕ} (s : Fin m → Bool) : (Fin m → ℝ) →ₗ[ℝ] (Fin m → ℝ) where
  toFun v i := if s i then v i else 0
  map_add' u v := funext fun i => by cases h : s i <;> simp [h]
  map_smul' c v := funext fun i => by cases h : s i <;> simp [h]

/-- Exact affine representation `(M_σ, c_σ)` of `net.hidden k` on a fixed strict sign trajectory `σ`. -/
def ReLUNet.maskedAffine {w : ℕ → ℕ} {L : ℕ} (net : ReLUNet w L) :
    (k : ℕ) → (k ≤ L) → (∀ ℓ : Fin k, Fin (w (ℓ.val + 1)) → Bool) →
      ((Fin (w 0) → ℝ) →ₗ[ℝ] (Fin (w k) → ℝ)) × (Fin (w k) → ℝ)
  | 0, _, _ => (LinearMap.id, 0)
  | k + 1, hk, σ =>
    let prev := net.maskedAffine k (Nat.le_of_lt hk) (fun ℓ => σ ⟨ℓ.val, Nat.lt_succ_of_lt ℓ.isLt⟩)
    let mask := gateMask (σ ⟨k, Nat.lt_succ_self k⟩)
    let layer := net ⟨k, hk⟩
    (mask.comp (layer.W.comp prev.1), mask (layer.W prev.2 + layer.b))

/-- On any point `x` realizing prefix sign pattern `σ`, layer `k` equals `M_σ x + c_σ`. -/
theorem ReLUNet.hidden_eq_maskedAffine {w : ℕ → ℕ} {L : ℕ} (net : ReLUNet w L) :
    ∀ (k : ℕ) (hk : k ≤ L) (σ : ∀ ℓ : Fin k, Fin (w (ℓ.val + 1)) → Bool) (x : Fin (w 0) → ℝ),
      (∀ ℓ : Fin k, ∀ i : Fin (w (ℓ.val + 1)),
        if σ ℓ i then 0 < net.preact ⟨ℓ.val, lt_of_lt_of_le ℓ.isLt hk⟩ x i
        else net.preact ⟨ℓ.val, lt_of_lt_of_le ℓ.isLt hk⟩ x i < 0) →
      net.hidden k hk x = (net.maskedAffine k hk σ).1 x + (net.maskedAffine k hk σ).2 := by
  intro k
  induction k with
  | zero => intro _ _ _ _; simp [ReLUNet.hidden, ReLUNet.maskedAffine]
  | succ k ih =>
    intro hk σ x hσ
    have hprev := ih (Nat.le_of_lt hk) (fun ℓ => σ ⟨ℓ.val, Nat.lt_succ_of_lt ℓ.isLt⟩) x
      fun ℓ i => hσ ⟨ℓ.val, Nat.lt_succ_of_lt ℓ.isLt⟩ i
    funext i
    have hlast := hσ ⟨k, Nat.lt_succ_self k⟩ i
    simp only [ReLUNet.hidden, ReLUNet.maskedAffine, ReLULayer.apply, ReLULayer.preact,
      LinearMap.comp_apply, Pi.add_apply, gateMask, LinearMap.coe_mk, AddHom.coe_mk]
    have hpre_eq :
        (net ⟨k, hk⟩).W (net.hidden k (Nat.le_of_lt hk) x) i + (net ⟨k, hk⟩).b i =
        (net ⟨k, hk⟩).W ((net.maskedAffine k (Nat.le_of_lt hk)
          (fun ℓ => σ ⟨ℓ.val, Nat.lt_succ_of_lt ℓ.isLt⟩)).1 x) i +
        ((net ⟨k, hk⟩).W ((net.maskedAffine k (Nat.le_of_lt hk)
          (fun ℓ => σ ⟨ℓ.val, Nat.lt_succ_of_lt ℓ.isLt⟩)).2) i + (net ⟨k, hk⟩).b i) := by
      rw [hprev, map_add, Pi.add_apply]; ring
    cases hs : σ ⟨k, Nat.lt_succ_self k⟩ i <;>
      simp only [hs, Bool.false_eq_true, ↓reduceIte] at hlast ⊢
    · have hlt : (net ⟨k, hk⟩).W (net.hidden k (Nat.le_of_lt hk) x) i + (net ⟨k, hk⟩).b i < 0 := hlast
      rw [max_eq_left hlt.le, add_zero]
    · have hgt : 0 < (net ⟨k, hk⟩).W (net.hidden k (Nat.le_of_lt hk) x) i + (net ⟨k, hk⟩).b i := hlast
      rw [max_eq_right hgt.le, hpre_eq]

/-- Linear range dimension of the masked affine map at layer `k` is bounded by `bottleneckWidth w k`. -/
theorem ReLUNet.finrank_range_maskedAffine_le {w : ℕ → ℕ} {L : ℕ} (net : ReLUNet w L) :
    ∀ (k : ℕ) (hk : k ≤ L) (σ : ∀ ℓ : Fin k, Fin (w (ℓ.val + 1)) → Bool),
      Module.finrank ℝ (LinearMap.range (net.maskedAffine k hk σ).1) ≤ bottleneckWidth w k := by
  intro k
  induction k with
  | zero =>
    intro _ _
    rw [bottleneckWidth_zero]
    change Module.finrank ℝ (LinearMap.range (LinearMap.id : (Fin (w 0) → ℝ) →ₗ[ℝ] _)) ≤ w 0
    rw [LinearMap.range_id, finrank_top, Module.finrank_fin_fun]
  | succ k ih =>
    intro hk σ
    rw [bottleneckWidth_succ]
    refine le_min ?_ ((Submodule.finrank_le _).trans_eq (Module.finrank_fin_fun ℝ))
    have hcomp : LinearMap.range (net.maskedAffine (k + 1) hk σ).1 =
        Submodule.map ((gateMask (σ ⟨k, Nat.lt_succ_self k⟩)).comp (net ⟨k, hk⟩).W)
          (LinearMap.range (net.maskedAffine k (Nat.le_of_lt hk)
            (fun ℓ => σ ⟨ℓ.val, Nat.lt_succ_of_lt ℓ.isLt⟩)).1) := by
      simp only [ReLUNet.maskedAffine, LinearMap.range_comp, Submodule.map_comp]
    rw [hcomp]
    exact (Submodule.finrank_map_le _ _).trans
      (ih (Nat.le_of_lt hk) (fun ℓ => σ ⟨ℓ.val, Nat.lt_succ_of_lt ℓ.isLt⟩))

private theorem hidden_prefix_eq {w : ℕ → ℕ} {L : ℕ} (net : ReLUNet w (L + 1))
    (x : Fin (w 0) → ℝ) :
    ∀ (k : ℕ) (hk : k ≤ L),
      ReLUNet.hidden (fun ℓ : Fin L => net ℓ.castSucc) k hk x =
        net.hidden k (Nat.le_succ_of_le hk) x := by
  intro k
  induction k with
  | zero => intro _; rfl
  | succ k ihk =>
    intro hk; simp only [ReLUNet.hidden]; rw [ihk (Nat.le_of_lt hk)]; rfl

private theorem fiber_card_le_zaslavsky {w : ℕ → ℕ} {L : ℕ} (net : ReLUNet w (L + 1))
    (S : Finset (∀ ℓ : Fin (L + 1), Fin (w (ℓ.val + 1)) → Bool))
    (hS : ∀ σ ∈ S, ∃ x : Fin (w 0) → ℝ, net.RealizesPattern σ x)
    (τ : ∀ ℓ : Fin L, Fin (w (ℓ.val + 1)) → Bool) :
    (S.filter (fun σ => (fun ℓ : Fin L => σ ℓ.castSucc) = τ)).card ≤
      zaslavskySum (w (L + 1)) (bottleneckWidth w L) := by
  let drop : (∀ ℓ : Fin (L + 1), Fin (w (ℓ.val + 1)) → Bool) →
      (∀ ℓ : Fin L, Fin (w (ℓ.val + 1)) → Bool) := fun σ ℓ => σ ℓ.castSucc
  let aff := net.maskedAffine L (Nat.le_succ L) τ
  let V := LinearMap.range aff.1
  let lastLayer := net (Fin.last L)
  let L_fib : Fin (w (L + 1)) → V →ₗ[ℝ] ℝ :=
    fun i => (LinearMap.proj i).comp (lastLayer.W.comp V.subtype)
  let b_fib : Fin (w (L + 1)) → ℝ := fun i => lastLayer.W aff.2 i + lastLayer.b i
  let lastProj : (∀ ℓ : Fin (L + 1), Fin (w (ℓ.val + 1)) → Bool) →
      (Fin (w (L + 1)) → Bool) := fun σ => σ (Fin.last L)
  let S_fib := (S.filter (fun σ => drop σ = τ)).image lastProj
  have hinj : Set.InjOn lastProj (S.filter (fun σ => drop σ = τ) : Set _) := by
    intro σ₁ hσ₁ σ₂ hσ₂ hlast
    have hd1 := (Finset.mem_filter.mp hσ₁).2; have hd2 := (Finset.mem_filter.mp hσ₂).2
    funext ℓ; refine Fin.lastCases hlast (fun j => ?_) ℓ
    have h1 : σ₁ j.castSucc = τ j := congrFun hd1 j
    have h2 : σ₂ j.castSucc = τ j := congrFun hd2 j
    rw [h1, h2]
  rw [(Finset.card_image_of_injOn hinj).symm]
  refine zaslavsky_region_bound (w (L + 1)) (bottleneckWidth w L)
    (net.finrank_range_maskedAffine_le L (Nat.le_succ L) τ) L_fib b_fib S_fib fun s hs => ?_
  obtain ⟨σ, hσ_fib, rfl⟩ := Finset.mem_image.mp hs
  obtain ⟨hσS, hdrop⟩ := Finset.mem_filter.mp hσ_fib
  obtain ⟨x, hx⟩ := hS σ hσS
  have hhid : net.hidden L (Nat.le_succ L) x = aff.1 x + aff.2 :=
    net.hidden_eq_maskedAffine L (Nat.le_succ L) τ x fun ℓ i => by
      rw [(congrFun hdrop ℓ).symm]; exact hx ℓ.castSucc i
  refine ⟨⟨aff.1 x, LinearMap.mem_range_self aff.1 x⟩, fun i => ?_⟩
  have hval : L_fib i ⟨aff.1 x, LinearMap.mem_range_self aff.1 x⟩ + b_fib i =
      net.preact (Fin.last L) x i := by
    have hWadd : (net (Fin.last L)).W (aff.1 x + aff.2) =
        (net (Fin.last L)).W (aff.1 x) + (net (Fin.last L)).W aff.2 :=
      (net (Fin.last L)).W.map_add (aff.1 x) aff.2
    change (net (Fin.last L)).W (aff.1 x) i + ((net (Fin.last L)).W aff.2 i + (net (Fin.last L)).b i) =
      (net (Fin.last L)).W (net.hidden L (Nat.le_succ L) x) i + (net (Fin.last L)).b i
    rw [hhid, hWadd, Pi.add_apply]; ring
  rw [hval]; exact hx (Fin.last L) i

/-- **Exact Depth-`L` Compositional ReLU-Network Region Ceiling:**
For any depth-`L` feedforward ReLU network `net` with width sequence `w : ℕ → ℕ`, the cardinality
of any finite set `S` of realizable strict open activation sign-pattern trajectories satisfies
`S.card ≤ ∏ ℓ : Fin L, zaslavskySum (w (ℓ.val + 1)) (bottleneckWidth w ℓ.val)`. -/
theorem reluNet_activation_patterns_le {w : ℕ → ℕ} :
    ∀ (L : ℕ) (net : ReLUNet w L)
      (S : Finset (∀ ℓ : Fin L, Fin (w (ℓ.val + 1)) → Bool)),
      (∀ σ ∈ S, ∃ x : Fin (w 0) → ℝ, net.RealizesPattern σ x) →
      S.card ≤ ∏ ℓ : Fin L, zaslavskySum (w (ℓ.val + 1)) (bottleneckWidth w ℓ.val) := by
  intro L
  induction L with
  | zero =>
    intro _ _ _
    rw [Fin.prod_univ_zero]
    exact Finset.card_le_one.mpr fun _ _ _ _ => funext fun ℓ => Fin.elim0 ℓ
  | succ L ih =>
    intro net S hS
    let netPrev : ReLUNet w L := fun ℓ => net ℓ.castSucc
    let drop : (∀ ℓ : Fin (L + 1), Fin (w (ℓ.val + 1)) → Bool) →
        (∀ ℓ : Fin L, Fin (w (ℓ.val + 1)) → Bool) := fun σ ℓ => σ ℓ.castSucc
    let S_prev := S.image drop
    have hprev_card : S_prev.card ≤
        ∏ ℓ : Fin L, zaslavskySum (w (ℓ.val + 1)) (bottleneckWidth w ℓ.val) :=
      ih netPrev S_prev fun τ hτ => by
        obtain ⟨σ, hσS, rfl⟩ := Finset.mem_image.mp hτ
        obtain ⟨x, hx⟩ := hS σ hσS
        refine ⟨x, fun ℓ i => ?_⟩
        have hpre : netPrev.preact ℓ x = net.preact ℓ.castSucc x := by
          unfold ReLUNet.preact; rw [hidden_prefix_eq net x ℓ.val ℓ.isLt.le]; rfl
        rw [hpre]; exact hx ℓ.castSucc i
    have hfib_sum : S.card = ∑ τ ∈ S_prev, (S.filter (fun σ => drop σ = τ)).card := by
      simpa [S_prev] using Finset.card_eq_sum_card_fiberwise (f := drop) (s := S) (t := S_prev)
        (fun σ hσ => Finset.mem_image_of_mem drop hσ)
    rw [Fin.prod_univ_castSucc]
    calc S.card = ∑ τ ∈ S_prev, (S.filter (fun σ => drop σ = τ)).card := hfib_sum
      _ ≤ ∑ _τ ∈ S_prev, zaslavskySum (w (L + 1)) (bottleneckWidth w L) :=
          Finset.sum_le_sum fun τ _ => fiber_card_le_zaslavsky net S hS τ
      _ = S_prev.card * zaslavskySum (w (L + 1)) (bottleneckWidth w L) := by
          rw [Finset.sum_const, smul_eq_mul]
      _ ≤ (∏ ℓ : Fin L, zaslavskySum (w (ℓ.val + 1)) (bottleneckWidth w ℓ.val)) *
            zaslavskySum (w (L + 1)) (bottleneckWidth w L) :=
          Nat.mul_le_mul_right _ hprev_card

end ZaslavskyAndDepthL

/-! ## Part IV: Flat Polyhedral ReLU Cells vs. Curved Pre-Norm Hyperboloid Contrast -/

section FlatVsHyperboloid

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Closed ReLU sign cell `{x : E | ∀ i, σ i ⇒ 0 ≤ ⟨w_i, x⟩ + b_i ∧ ¬σ i ⇒ ⟨w_i, x⟩ + b_i ≤ 0}`. -/
def reluSignCell {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) (σ : Fin m → Bool) : Set E :=
  {x : E | ∀ i : Fin m, if σ i then 0 ≤ inner ℝ (w i) x + b i else inner ℝ (w i) x + b i ≤ 0}

/-- Strict open ReLU sign cell `{x : E | ∀ i, σ i ⇒ 0 < ⟨w_i, x⟩ + b_i ∧ ¬σ i ⇒ ⟨w_i, x⟩ + b_i < 0}`. -/
def reluStrictSignCell {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) (σ : Fin m → Bool) : Set E :=
  {x : E | ∀ i : Fin m, if σ i then 0 < inner ℝ (w i) x + b i else inner ℝ (w i) x + b i < 0}

private theorem affine_convex_comb (w : E) (b : ℝ) {x y : E} {α β : ℝ} (hαβ : α + β = 1) :
    inner ℝ w (α • x + β • y) + b =
      α * (inner ℝ w x + b) + β * (inner ℝ w y + b) := by
  rw [inner_add_right, real_inner_smul_right, real_inner_smul_right]
  calc α * inner ℝ w x + β * inner ℝ w y + b
      = α * inner ℝ w x + β * inner ℝ w y + (α + β) * b := by rw [hαβ, one_mul]
    _ = α * (inner ℝ w x + b) + β * (inner ℝ w y + b) := by ring

/-- Every closed ReLU activation cell is convex for every bias vector `b`. -/
theorem reluSignCell_convex {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) (σ : Fin m → Bool) :
    Convex ℝ (reluSignCell w b σ) := fun x hx y hy α β hα hβ hαβ i => by
  have hxi := hx i; have hyi := hy i
  cases hσ : σ i <;> simp only [hσ, Bool.false_eq_true, ↓reduceIte] at hxi hyi ⊢ <;>
    (rw [affine_convex_comb (w i) (b i) hαβ]; nlinarith)

/-- Every closed ReLU activation cell is topologically closed for every bias vector `b`. -/
theorem reluSignCell_isClosed {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) (σ : Fin m → Bool) :
    IsClosed (reluSignCell w b σ) := by
  have hset : reluSignCell w b σ =
      ⋂ i : Fin m, {x : E | if σ i then 0 ≤ inner ℝ (w i) x + b i else inner ℝ (w i) x + b i ≤ 0} := by
    ext x; simp [reluSignCell]
  rw [hset]
  refine isClosed_iInter fun i => ?_
  have hcont : Continuous (fun x : E => inner ℝ (w i) x + b i) :=
    (continuous_const.inner continuous_id).add continuous_const
  cases σ i <;> simp only [Bool.false_eq_true, ↓reduceIte]
  · exact isClosed_le hcont continuous_const
  · exact isClosed_le continuous_const hcont

/-- Every strict open ReLU activation cell is convex for every bias vector `b`. -/
theorem reluStrictSignCell_convex {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) (σ : Fin m → Bool) :
    Convex ℝ (reluStrictSignCell w b σ) := fun x hx y hy α β hα hβ hαβ i => by
  have hxi := hx i; have hyi := hy i
  cases hσ : σ i <;> simp only [hσ, Bool.false_eq_true, ↓reduceIte] at hxi hyi ⊢
  · rw [affine_convex_comb (w i) (b i) hαβ]
    rcases eq_or_lt_of_le hα with rfl | hαp
    · rw [show β = 1 by linarith]; linarith
    · nlinarith
  · rw [affine_convex_comb (w i) (b i) hαβ]
    rcases eq_or_lt_of_le hα with rfl | hαp
    · rw [show β = 1 by linarith]; linarith
    · nlinarith

/-- Every strict open ReLU activation cell is topologically open for every bias vector `b`. -/
theorem reluStrictSignCell_isOpen {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) (σ : Fin m → Bool) :
    IsOpen (reluStrictSignCell w b σ) := by
  have hset : reluStrictSignCell w b σ =
      ⋂ i : Fin m, {x : E | if σ i then 0 < inner ℝ (w i) x + b i else inner ℝ (w i) x + b i < 0} := by
    ext x; simp [reluStrictSignCell]
  rw [hset]
  refine isOpen_iInter_of_finite fun i => ?_
  have hcont : Continuous (fun x : E => inner ℝ (w i) x + b i) :=
    (continuous_const.inner continuous_id).add continuous_const
  cases σ i <;> simp only [Bool.false_eq_true, ↓reduceIte]
  · exact isOpen_lt hcont continuous_const
  · exact isOpen_lt continuous_const hcont

/-- Every strict affine half-space `{x : E | 0 < ⟨w, x⟩ + b}` is convex for every bias `b`. -/
theorem affineHalfspace_convex (w : E) (b : ℝ) :
    Convex ℝ {x : E | 0 < inner ℝ w x + b} := by
  have heq : {x : E | 0 < inner ℝ w x + b} =
      reluStrictSignCell (fun _ : Fin 1 => w) (fun _ : Fin 1 => b) (fun _ => true) := by
    ext x; simp [reluStrictSignCell]
  rw [heq]; exact reluStrictSignCell_convex _ _ _

/-- RMSNorm / LayerNorm denominator scale `σ(x) = √(ε + ‖x‖² / D)`. -/
def normScale (D eps : ℝ) (x : E) : ℝ :=
  Real.sqrt (eps + ‖x‖ ^ 2 / D)

/-- Pre-Norm linear readout `b + ⟨w, x⟩ / √(ε + ‖x‖² / D)`. -/
def prenormRead (D eps : ℝ) (w : E) (b : ℝ) (x : E) : ℝ :=
  b + inner ℝ w x / normScale D eps x

/-- Minimum-norm apex radius `|b| √(ε D) / √(D ‖w‖² - b²)` of the Pre-Norm hyperboloid sheet. -/
def apexRadius (D eps : ℝ) (w : E) (b : ℝ) : ℝ :=
  |b| * Real.sqrt (eps * D) / Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)

/-- Principal normal curvature at the vertex: `|b| / √(ε D (D ‖w‖² - b²))`. -/
def vertexCurvature (D eps : ℝ) (w : E) (b : ℝ) : ℝ :=
  |b| / Real.sqrt (eps * D * (D * ‖w‖ ^ 2 - b ^ 2))

omit [InnerProductSpace ℝ E] in
theorem apexRadius_pos {D eps b : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps) (hb0 : b ≠ 0) (hact : |b| < ‖w‖ * Real.sqrt D) :
    0 < apexRadius D eps w b := by
  have hden : 0 < D * ‖w‖ ^ 2 - b ^ 2 := by
    have h1 := sq_lt_sq' (by linarith [abs_nonneg b]) hact
    rw [sq_abs, mul_pow, Real.sq_sqrt hD.le] at h1; linarith
  unfold apexRadius
  exact div_pos (mul_pos (abs_pos.mpr hb0) (Real.sqrt_pos.mpr (mul_pos heps hD)))
    (Real.sqrt_pos.mpr hden)

omit [InnerProductSpace ℝ E] in
/-- Positive vertex normal curvature in the active biased Pre-Norm regime `0 < |b| < ‖w‖ √D`. -/
theorem vertexCurvature_pos_of_active {D eps b : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps) (hb0 : b ≠ 0) (hact : |b| < ‖w‖ * Real.sqrt D) :
    0 < vertexCurvature D eps w b := by
  have hden : 0 < D * ‖w‖ ^ 2 - b ^ 2 := by
    have h1 := sq_lt_sq' (by linarith [abs_nonneg b]) hact
    rw [sq_abs, mul_pow, Real.sq_sqrt hD.le] at h1; linarith
  unfold vertexCurvature
  exact div_pos (abs_pos.mpr hb0) (Real.sqrt_pos.mpr (mul_pos (mul_pos heps hD) hden))

private theorem prenormRead_midpoint_flips_of_pos_bias {D eps b : ℝ} {w u : E}
    (hD : 0 < D) (heps : 0 < eps) (hb0 : 0 < b) (hb : b < ‖w‖ * Real.sqrt D)
    (hu : ‖u‖ = 1) (hwu : inner ℝ w u = 0) :
    ∃ x₁ x₂ : E,
      0 < prenormRead D eps w b x₁ ∧
      0 < prenormRead D eps w b x₂ ∧
      prenormRead D eps w b ((1 / 2 : ℝ) • x₁ + (1 / 2 : ℝ) • x₂) < 0 := by
  have hA : 0 < ‖w‖ := pos_of_mul_pos_left (lt_trans hb0 hb) (Real.sqrt_pos.mpr hD).le
  let e : E := ‖w‖⁻¹ • w
  have he : ‖e‖ = 1 := by
    dsimp only [e]
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hA), inv_mul_cancel₀ hA.ne']
  have heu : inner ℝ e u = 0 := by dsimp only [e]; rw [real_inner_smul_left, hwu, mul_zero]
  have hw_eq : w = ‖w‖ • e := by dsimp only [e]; rw [smul_smul, mul_inv_cancel₀ hA.ne', one_smul]
  have hread_eq : ∀ x : E, prenormRead D eps w b x =
      b + ‖w‖ * inner ℝ e x / Real.sqrt (eps + ‖x‖ ^ 2 / D) := fun x => by
    unfold prenormRead normScale; conv_lhs => rw [hw_eq]
    rw [real_inner_smul_left]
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
    have h1 : ‖(-t) • e‖ = |t| := by rw [norm_smul, Real.norm_eq_abs, abs_neg, he, mul_one]
    have h2 : ‖c • u‖ = |c| := by rw [norm_smul, Real.norm_eq_abs, hu, mul_one]
    have h3 : inner ℝ ((-t) • e) (c • u) = 0 := by
      rw [real_inner_smul_left, real_inner_smul_right, heu, mul_zero, mul_zero]
    rw [norm_add_sq_real, h1, h2, h3, sq_abs, sq_abs]; ring
  have hinner_orth : ∀ c : ℝ, inner ℝ e ((-t) • e + c • u) = -t := fun c => by
    have h1 : inner ℝ e ((-t) • e) = -t := by
      rw [real_inner_smul_right, real_inner_self_eq_norm_sq, he]; ring
    have h2 : inner ℝ e (c • u) = 0 := by rw [real_inner_smul_right, heu, mul_zero]
    rw [inner_add_right, h1, h2, add_zero]
  have hpos_end : ∀ c : ℝ, c ^ 2 = s ^ 2 →
      0 < prenormRead D eps w b ((-t) • e + c • u) := fun c hc2 => by
    rw [hread_eq, hinner_orth c, hnorm_orth c, hc2]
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
    rw [hread_eq, real_inner_smul_right, real_inner_self_eq_norm_sq, he,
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

/-- **Sharp Flat-Polyhedral vs. Curved-Hyperboloid Contrast:**
In any real inner-product space `E` of dimension `≥ 2` (`w ≠ 0`, unit `u ⊥ w`) with active
positive bias `0 < b < ‖w‖ √D`:
1. The unnormalized ReLU half-space `{x | 0 < ⟨w, x⟩ + b}` and its hyperplane boundary are convex.
2. The Pre-Norm active region `{x | 0 < prenormRead D eps w b x}` is strictly non-convex with an
   explicit midpoint-flip pair `(x₁, x₂)`.
3. Its boundary is not `{x | ⟨w, x⟩ = 0}`, with strictly positive apex radius and vertex curvature. -/
theorem flat_vs_hyperboloid_contrast {D eps b : ℝ} {w u : E}
    (hD : 0 < D) (heps : 0 < eps) (hb0 : 0 < b) (hb : b < ‖w‖ * Real.sqrt D)
    (hu : ‖u‖ = 1) (hwu : inner ℝ w u = 0) :
    Convex ℝ {x : E | 0 < inner ℝ w x + b} ∧
    Convex ℝ {x : E | inner ℝ w x + b = 0} ∧
    ¬ Convex ℝ {x : E | 0 < prenormRead D eps w b x} ∧
    (∃ x₁ x₂ : E,
      0 < prenormRead D eps w b x₁ ∧
      0 < prenormRead D eps w b x₂ ∧
      prenormRead D eps w b ((1 / 2 : ℝ) • x₁ + (1 / 2 : ℝ) • x₂) < 0) ∧
    {x : E | prenormRead D eps w b x = 0} ≠ {x : E | inner ℝ w x = 0} ∧
    0 < apexRadius D eps w b ∧
    0 < vertexCurvature D eps w b := by
  have hact : |b| < ‖w‖ * Real.sqrt D := by rwa [abs_of_pos hb0]
  have hflip := prenormRead_midpoint_flips_of_pos_bias hD heps hb0 hb hu hwu
  refine ⟨affineHalfspace_convex w b, ?_, ?_, hflip, ?_,
    apexRadius_pos hD heps hb0.ne' hact,
    vertexCurvature_pos_of_active hD heps hb0.ne' hact⟩
  · intro x hx y hy α β _ _ hαβ
    simp only [Set.mem_setOf_eq] at hx hy ⊢
    rw [affine_convex_comb w b hαβ, hx, hy]; ring
  · intro hconv
    obtain ⟨x₁, x₂, h1, h2, hmid⟩ := hflip
    have hm := hconv h1 h2 (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num)
    exact not_lt_of_gt hm hmid
  · intro heq
    have h0 : (0 : E) ∈ {x : E | prenormRead D eps w b x = 0} := by rw [heq]; simp
    simp only [Set.mem_setOf_eq, prenormRead, inner_zero_right, zero_div, add_zero] at h0
    linarith

/-- **Non-Vacuous Concrete `ℝ²` Witness:**
Instantiates `flat_vs_hyperboloid_contrast` on `EuclideanSpace ℝ (Fin 2)` with
`D = 2, ε = 1, b = 1, w = e₀, u = e₁`. -/
theorem flat_vs_hyperboloid_contrast_euclidean2 :
    let w : EuclideanSpace ℝ (Fin 2) := EuclideanSpace.single 0 1
    Convex ℝ {x : EuclideanSpace ℝ (Fin 2) | 0 < inner ℝ w x + 1} ∧
    ¬ Convex ℝ {x : EuclideanSpace ℝ (Fin 2) | 0 < prenormRead 2 1 w 1 x} ∧
    0 < apexRadius 2 1 w 1 ∧
    0 < vertexCurvature 2 1 w 1 := by
  let w : EuclideanSpace ℝ (Fin 2) := EuclideanSpace.single 0 1
  let u : EuclideanSpace ℝ (Fin 2) := EuclideanSpace.single 1 1
  have hw_norm : ‖w‖ = 1 := by simp [w, EuclideanSpace.single, PiLp.norm_single]
  have hu_norm : ‖u‖ = 1 := by simp [u, EuclideanSpace.single, PiLp.norm_single]
  have hwu : inner ℝ w u = 0 := by
    dsimp only [w, u]; rw [EuclideanSpace.inner_single_left]; simp [EuclideanSpace.single]
  have hb : (1 : ℝ) < ‖w‖ * Real.sqrt 2 := by
    rw [hw_norm, one_mul]
    have hsq : (1 : ℝ) ^ 2 < (Real.sqrt 2) ^ 2 := by
      rw [Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]; norm_num
    nlinarith [Real.sqrt_nonneg 2]
  have hmain := flat_vs_hyperboloid_contrast
    (D := 2) (eps := 1) (b := 1) (w := w) (u := u)
    (by norm_num) (by norm_num) (by norm_num) hb hu_norm hwu
  exact ⟨hmain.1, hmain.2.2.1, hmain.2.2.2.2.2.1, hmain.2.2.2.2.2.2⟩

end FlatVsHyperboloid

/-! ## Part V: Chamberwise-Affine ReLU Wall-Jump Cocycle, Clipped-Ramp & Spectral Antipodal GLU -/

section ChamberwiseAffineAndGLUCompiler

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- General 1-hidden-layer ReLU MLP with arbitrary linear skip `⟨u, x⟩` on `E`. -/
def relu1Layer {m : ℕ} (c : ℝ) (u : E) (a b : Fin m → ℝ) (w : Fin m → E) (x : E) : ℝ :=
  c + inner ℝ u x + ∑ i : Fin m, a i * max (inner ℝ (w i) x + b i) 0

/-- Closed hyperplane sign cell `C_σ`. -/
def ClosedSignCell {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) (σ : Fin m → Bool) : Set E :=
  {x : E | ∀ i : Fin m, if σ i then 0 ≤ inner ℝ (w i) x + b i else inner ℝ (w i) x + b i ≤ 0}

/-- Complement of the finite affine hyperplane arrangement `{⟨w_i, x⟩ + b_i = 0}_{i < m}` in `E`. -/
abbrev HyperplaneComplement {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) : Type _ :=
  {x : E // ∀ i : Fin m, inner ℝ (w i) x + b i ≠ 0}

/-- Exact strict sign profile of a point in `HyperplaneComplement w b`. -/
def signProfile {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ)
    (x : HyperplaneComplement w b) : Fin m → Bool :=
  fun i => @decide (0 < inner ℝ (w i) x.1 + b i) (Classical.propDecidable _)

theorem signProfile_strict_ineq {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ)
    (x : HyperplaneComplement w b) (i : Fin m) :
    if signProfile w b x i then 0 < inner ℝ (w i) x.1 + b i
    else inner ℝ (w i) x.1 + b i < 0 := by
  classical
  unfold signProfile
  by_cases h : 0 < inner ℝ (w i) x.1 + b i
  · simp [h]
  · simp only [h, decide_false, Bool.false_eq_true, ↓reduceIte]
    exact lt_of_le_of_ne (not_lt.mp h) (x.2 i)

/-- Functions on `HyperplaneComplement w b` that are affine on every strict hyperplane chamber
`{x | signProfile w b x = σ}`. -/
def ChamberwiseAffineSubmodule {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) :
    Submodule ℝ (HyperplaneComplement w b → ℝ) where
  carrier := {f | ∀ σ : Fin m → Bool,
    ∃ (c_σ : ℝ) (u_σ : E), ∀ x : HyperplaneComplement w b,
      signProfile w b x = σ → f x = c_σ + inner ℝ u_σ x.1}
  zero_mem' := fun _ => ⟨0, 0, fun _ _ => by simp⟩
  add_mem' := fun hf hg σ => by
    obtain ⟨c₁, u₁, h₁⟩ := hf σ
    obtain ⟨c₂, u₂, h₂⟩ := hg σ
    exact ⟨c₁ + c₂, u₁ + u₂, fun x hx => by
      simp [h₁ x hx, h₂ x hx, inner_add_left]; ring⟩
  smul_mem' := fun r f hf σ => by
    obtain ⟨c₁, u₁, h₁⟩ := hf σ
    exact ⟨r * c₁, r • u₁, fun x hx => by
      simp [h₁ x hx, real_inner_smul_left]; ring⟩

/-- Coordinate hyperplane normals `e_0, …, e_{d-1}` in `EuclideanSpace ℝ (Fin d)`. -/
def orthCoordNormals (d : ℕ) : Fin d → EuclideanSpace ℝ (Fin d) :=
  fun i => EuclideanSpace.single i 1

/-- Effective slope vector `u + ∑_{σ_i = true} a_i • w_i` of `relu1Layer` on sign chamber `σ`. -/
def relu1LayerEffectiveSlope {m : ℕ} (u : E) (a : Fin m → ℝ) (w : Fin m → E)
    (σ : Fin m → Bool) : E :=
  u + ∑ i : Fin m, if σ i then a i • w i else 0

/-- Effective scalar intercept `c + ∑_{σ_i = true} a_i b_i` of `relu1Layer` on sign chamber `σ`. -/
def relu1LayerEffectiveBias {m : ℕ} (c : ℝ) (a b : Fin m → ℝ) (σ : Fin m → Bool) : ℝ :=
  c + ∑ i : Fin m, if σ i then a i * b i else 0

/-- On every `ClosedSignCell w b σ`, `relu1Layer` equals its effective affine functional. -/
theorem relu1Layer_eq_effective_on_closedSignCell {m : ℕ} (c : ℝ) (u : E)
    (a b : Fin m → ℝ) (w : Fin m → E) (σ : Fin m → Bool) {x : E}
    (hx : x ∈ ClosedSignCell w b σ) :
    relu1Layer c u a b w x =
      relu1LayerEffectiveBias c a b σ + inner ℝ (relu1LayerEffectiveSlope u a w σ) x := by
  unfold relu1Layer relu1LayerEffectiveBias relu1LayerEffectiveSlope
  rw [inner_add_left, sum_inner]
  have hterm : ∀ i : Fin m,
      a i * max (inner ℝ (w i) x + b i) 0 =
        (if σ i then a i * b i else 0) + inner ℝ (if σ i then a i • w i else 0) x := fun i => by
    have hi := hx i
    cases hσ : σ i
    · simp only [hσ, Bool.false_eq_true, ↓reduceIte, inner_zero_left, add_zero] at hi ⊢
      rw [max_eq_right hi, mul_zero]
    · simp only [hσ, ↓reduceIte] at hi ⊢
      rw [max_eq_left hi, real_inner_smul_left]
      ring
  simp_rw [hterm, Finset.sum_add_distrib]
  ring

/-- **1-Layer ReLU Wall-Slope Jump Cocycle:**
Flipping hyperplane `i₀` from `false` to `true` jumps the effective slope by `a i₀ • w i₀`,
independently of all other sign coordinates. -/
theorem relu1Layer_wall_slope_jump_rank1 {m : ℕ} (u : E) (a : Fin m → ℝ) (w : Fin m → E)
    (σ : Fin m → Bool) (i₀ : Fin m) :
    relu1LayerEffectiveSlope u a w (Function.update σ i₀ true) -
      relu1LayerEffectiveSlope u a w (Function.update σ i₀ false) = a i₀ • w i₀ := by
  unfold relu1LayerEffectiveSlope
  rw [add_sub_add_left_eq_sub, ← Finset.sum_sub_distrib]
  rw [Finset.sum_eq_single i₀]
  · simp
  · intro j _ hji
    simp [Function.update_of_ne hji]
  · intro hi₀
    exact absurd (Finset.mem_univ i₀) hi₀

/-- **1-Layer ReLU Wall-Intercept Jump Cocycle:**
Flipping hyperplane `i₀` from `false` to `true` jumps the effective bias by `a i₀ * b i₀`,
independently of all other sign coordinates. -/
theorem relu1Layer_wall_bias_jump_rank1 {m : ℕ} (c : ℝ) (a b : Fin m → ℝ)
    (σ : Fin m → Bool) (i₀ : Fin m) :
    relu1LayerEffectiveBias c a b (Function.update σ i₀ true) -
      relu1LayerEffectiveBias c a b (Function.update σ i₀ false) = a i₀ * b i₀ := by
  unfold relu1LayerEffectiveBias
  rw [add_sub_add_left_eq_sub, ← Finset.sum_sub_distrib]
  rw [Finset.sum_eq_single i₀]
  · simp
  · intro j _ hji
    simp [Function.update_of_ne hji]
  · intro hi₀
    exact absurd (Finset.mem_univ i₀) hi₀

/-- **Constructive 1-Layer ReLU Synthesis Theorem:**
Whenever a chamberwise-affine specification `(C_spec, U_spec)` decomposes via rank-1 hyperplane
jumps from base `(c, u)`, `relu1Layer c u a b w` realizes it identically on every `ClosedSignCell`. -/
theorem relu1Layer_constructive_synthesis_exact {m : ℕ}
    (C_spec : (Fin m → Bool) → ℝ) (U_spec : (Fin m → Bool) → E)
    (c : ℝ) (u : E) (a b : Fin m → ℝ) (w : Fin m → E)
    (hC : ∀ σ, C_spec σ = relu1LayerEffectiveBias c a b σ)
    (hU : ∀ σ, U_spec σ = relu1LayerEffectiveSlope u a w σ)
    (σ : Fin m → Bool) {x : E} (hx : x ∈ ClosedSignCell w b σ) :
    relu1Layer c u a b w x = C_spec σ + inner ℝ (U_spec σ) x := by
  rw [hC σ, hU σ]
  exact relu1Layer_eq_effective_on_closedSignCell c u a b w σ hx

/-- 2-D gated quadrant specification: outputs `x 1` on `{0 < x 0 ∧ 0 < x 1}` and `0` elsewhere. -/
def quadrantGateDatasheet (x : EuclideanSpace ℝ (Fin 2)) : ℝ :=
  if 0 < x 0 ∧ 0 < x 1 then x 1 else 0

/-- `quadrantGateDatasheet` restricted to `HyperplaneComplement (orthCoordNormals 2) 0` belongs to
`ChamberwiseAffineSubmodule`. -/
theorem quadrantGateDatasheet_mem_chamberwiseAffine :
    (fun x : HyperplaneComplement (orthCoordNormals 2) (fun _ => (0 : ℝ)) =>
      quadrantGateDatasheet x.1) ∈
      ChamberwiseAffineSubmodule (orthCoordNormals 2) (fun _ => (0 : ℝ)) := by
  intro σ
  have hcoord : ∀ (z : EuclideanSpace ℝ (Fin 2)) (i : Fin 2),
      inner ℝ (orthCoordNormals 2 i) z + 0 = z i := fun z i => by
    rw [add_zero, orthCoordNormals, EuclideanSpace.inner_single_left]
    simp
  by_cases hpos : σ 0 = true ∧ σ 1 = true
  · refine ⟨0, orthCoordNormals 2 1, fun x hx => ?_⟩
    have h0 := signProfile_strict_ineq (orthCoordNormals 2) (fun _ => (0 : ℝ)) x 0
    have h1 := signProfile_strict_ineq (orthCoordNormals 2) (fun _ => (0 : ℝ)) x 1
    rw [hx, hpos.1] at h0; rw [hx, hpos.2] at h1
    simp only [↓reduceIte, hcoord x.1 0] at h0
    simp only [↓reduceIte, hcoord x.1 1] at h1
    have h1' := hcoord x.1 1; rw [add_zero] at h1'
    simp [quadrantGateDatasheet, h0, h1, h1']
  · refine ⟨0, 0, fun x hx => ?_⟩
    have hnot : ¬ (0 < x.1 0 ∧ 0 < x.1 1) := by
      rintro ⟨hx0, hx1⟩
      apply hpos
      constructor
      · by_contra h0f
        have h0 := signProfile_strict_ineq (orthCoordNormals 2) (fun _ => (0 : ℝ)) x 0
        have hb : σ 0 = false := Bool.eq_false_iff.mpr h0f
        rw [hx, hb] at h0
        simp only [Bool.false_eq_true, ↓reduceIte, hcoord x.1 0] at h0
        linarith
      · by_contra h1f
        have h1 := signProfile_strict_ineq (orthCoordNormals 2) (fun _ => (0 : ℝ)) x 1
        have hb : σ 1 = false := Bool.eq_false_iff.mpr h1f
        rw [hx, hb] at h1
        simp only [Bool.false_eq_true, ↓reduceIte, hcoord x.1 1] at h1
        linarith
    simp [quadrantGateDatasheet, hnot]

/-- Construct a 2-D `EuclideanSpace` point from explicit coordinates `(x₀, x₁)`. -/
def vec2 (x₀ x₁ : ℝ) : EuclideanSpace ℝ (Fin 2) :=
  (EuclideanSpace.equiv (Fin 2) ℝ).symm ![x₀, x₁]

@[simp] private lemma vec2_zero (x₀ x₁ : ℝ) : vec2 x₀ x₁ 0 = x₀ := rfl
@[simp] private lemma vec2_one (x₀ x₁ : ℝ) : vec2 x₀ x₁ 1 = x₁ := rfl

private lemma inner_orthCoord2 (i : Fin 2) (x : EuclideanSpace ℝ (Fin 2)) :
    inner ℝ (orthCoordNormals 2 i) x = x i := by
  rw [orthCoordNormals, EuclideanSpace.inner_single_left]
  simp

/-- **4-Chamber Quadrant Gating 1-Layer ReLU Obstruction (Arbitrary Axis Biases):**
For any biases `b : Fin 2 → ℝ`, no 1-layer ReLU network `relu1Layer c u a b (orthCoordNormals 2)`
can agree with `quadrantGateDatasheet` across `x 0 ≠ 0 ∧ x 1 ≠ 0`. -/
theorem quadrantGate_not_1layer_relu_any_axis_bias (b : Fin 2 → ℝ) :
    ¬ ∃ (c : ℝ) (u : EuclideanSpace ℝ (Fin 2)) (a : Fin 2 → ℝ),
      ∀ x : EuclideanSpace ℝ (Fin 2), x 0 ≠ 0 → x 1 ≠ 0 →
        relu1Layer c u a b (orthCoordNormals 2) x = quadrantGateDatasheet x := by
  rintro ⟨c, u, a, h⟩
  let R : ℝ := |b 0| + |b 1| + 1
  have hR_pos : 0 < R := by positivity
  have hR_ne : R ≠ 0 := ne_of_gt hR_pos
  have hmR_ne : -R ≠ 0 := neg_ne_zero.mpr hR_ne
  have hb0_pos : 0 ≤ R + b 0 := by linarith [neg_abs_le (b 0), abs_nonneg (b 1)]
  have hb0_neg : -R + b 0 ≤ 0 := by linarith [le_abs_self (b 0), abs_nonneg (b 1)]
  have hb1_pos : 0 ≤ R + b 1 := by linarith [abs_nonneg (b 0), neg_abs_le (b 1)]
  have hb1_neg : -R + b 1 ≤ 0 := by linarith [abs_nonneg (b 0), le_abs_self (b 1)]
  have heval : ∀ x₀ x₁ : ℝ,
      relu1Layer c u a b (orthCoordNormals 2) (vec2 x₀ x₁) =
        c + (u 0 * x₀ + u 1 * x₁) + (a 0 * max (x₀ + b 0) 0 + a 1 * max (x₁ + b 1) 0) := by
    intro x₀ x₁
    unfold relu1Layer
    have hin : inner ℝ u (vec2 x₀ x₁) = u 0 * x₀ + u 1 * x₁ := by
      simp only [EuclideanSpace.inner_eq_star_dotProduct, dotProduct, Fin.sum_univ_two,
        star_trivial, vec2_zero, vec2_one]
      ring
    rw [hin, Fin.sum_univ_two, inner_orthCoord2 0, inner_orthCoord2 1, vec2_zero, vec2_one]
  have hpp := h (vec2 R R) hR_ne hR_ne
  have hmp := h (vec2 (-R) R) hmR_ne hR_ne
  have hpm := h (vec2 R (-R)) hR_ne hmR_ne
  have hmm := h (vec2 (-R) (-R)) hmR_ne hmR_ne
  rw [heval, max_eq_left hb0_pos, max_eq_left hb1_pos] at hpp
  rw [heval, max_eq_right hb0_neg, max_eq_left hb1_pos] at hmp
  rw [heval, max_eq_left hb0_pos, max_eq_right hb1_neg] at hpm
  rw [heval, max_eq_right hb0_neg, max_eq_right hb1_neg] at hmm
  have hq_pp : quadrantGateDatasheet (vec2 R R) = R := by simp [quadrantGateDatasheet, hR_pos]
  have hq_mp : quadrantGateDatasheet (vec2 (-R) R) = 0 := by
    simp [quadrantGateDatasheet, not_lt.mpr (neg_nonpos.mpr hR_pos.le)]
  have hq_pm : quadrantGateDatasheet (vec2 R (-R)) = 0 := by
    simp [quadrantGateDatasheet, not_lt.mpr (neg_nonpos.mpr hR_pos.le)]
  have hq_mm : quadrantGateDatasheet (vec2 (-R) (-R)) = 0 := by
    simp [quadrantGateDatasheet, not_lt.mpr (neg_nonpos.mpr hR_pos.le)]
  rw [hq_pp] at hpp; rw [hq_mp] at hmp; rw [hq_pm] at hpm; rw [hq_mm] at hmm
  linarith

/-- Zero-bias axis specialization of the 4-chamber quadrant gating obstruction. -/
theorem quadrantGate_not_1layer_relu_on_axes :
    ¬ ∃ (c : ℝ) (u : EuclideanSpace ℝ (Fin 2)) (a : Fin 2 → ℝ),
      ∀ x : EuclideanSpace ℝ (Fin 2), x 0 ≠ 0 → x 1 ≠ 0 →
        relu1Layer c u a (fun _ => (0 : ℝ)) (orthCoordNormals 2) x =
          (if 0 < x 0 ∧ 0 < x 1 then x 1 else 0) :=
  quadrantGate_not_1layer_relu_any_axis_bias (fun _ => (0 : ℝ))

/-- 2-ReLU clipped indicator gate `(max(z + δ, 0) - max(z - δ, 0)) / (2 δ)`. -/
def rampGate (δ z : ℝ) : ℝ :=
  (max (z + δ) 0 - max (z - δ) 0) / (2 * δ)

theorem rampGate_eq_one_of_le {δ z : ℝ} (hδ : 0 < δ) (hz : δ ≤ z) :
    rampGate δ z = 1 := by
  unfold rampGate
  rw [max_eq_left (by linarith : 0 ≤ z + δ), max_eq_left (by linarith : 0 ≤ z - δ)]
  have hne : 2 * δ ≠ 0 := by positivity
  field_simp
  ring

theorem rampGate_eq_zero_of_le_neg {δ z : ℝ} (hδ : 0 < δ) (hz : z ≤ -δ) :
    rampGate δ z = 0 := by
  unfold rampGate
  rw [max_eq_right (by linarith : z + δ ≤ 0), max_eq_right (by linarith : z - δ ≤ 0)]
  simp

theorem rampGate_nonneg {δ : ℝ} (hδ : 0 < δ) (z : ℝ) : 0 ≤ rampGate δ z := by
  unfold rampGate
  apply div_nonneg _ (by positivity)
  have hle : max (z - δ) 0 ≤ max (z + δ) 0 := max_le_max (by linarith) le_rfl
  linarith

theorem rampGate_le_one {δ : ℝ} (hδ : 0 < δ) (z : ℝ) : rampGate δ z ≤ 1 := by
  unfold rampGate
  rw [div_le_one (by positivity : 0 < 2 * δ)]
  rcases le_total (z + δ) 0 with h1 | h1
  · rw [max_eq_right h1, max_eq_right (by linarith : z - δ ≤ 0)]; linarith
  · rw [max_eq_left h1]
    rcases le_total (z - δ) 0 with h2 | h2
    · rw [max_eq_right h2]; linarith
    · rw [max_eq_left h2]; linarith

/-- Product ramp indicator of sign chamber `σ` on hyperplane arrangement `(w, b)` at margin `δ`. -/
def chamberRampIndicator {m : ℕ} (δ : ℝ) (w : Fin m → E) (b : Fin m → ℝ)
    (σ : Fin m → Bool) (x : E) : ℝ :=
  ∏ i : Fin m,
    if σ i then rampGate δ (inner ℝ (w i) x + b i)
    else rampGate δ (-(inner ℝ (w i) x + b i))

/-- Constructive clipped-ramp chamberwise-affine compiler over chamber set `S`. -/
def chamberRampPatch {m : ℕ} (δ : ℝ) (w : Fin m → E) (b : Fin m → ℝ)
    (S : Finset (Fin m → Bool)) (C_spec : (Fin m → Bool) → ℝ) (U_spec : (Fin m → Bool) → E)
    (x : E) : ℝ :=
  ∑ σ ∈ S, chamberRampIndicator δ w b σ x * (C_spec σ + inner ℝ (U_spec σ) x)

/-- Point `x` lies in the `δ`-cleared interior of sign chamber `σ`. -/
def InSlabClearedChamber {m : ℕ} (δ : ℝ) (w : Fin m → E) (b : Fin m → ℝ)
    (σ : Fin m → Bool) (x : E) : Prop :=
  ∀ i : Fin m, if σ i then δ ≤ inner ℝ (w i) x + b i else inner ℝ (w i) x + b i ≤ -δ

theorem chamberRampIndicator_self_eq_one {m : ℕ} {δ : ℝ} (hδ : 0 < δ)
    (w : Fin m → E) (b : Fin m → ℝ) (σ : Fin m → Bool) {x : E}
    (hx : InSlabClearedChamber δ w b σ x) :
    chamberRampIndicator δ w b σ x = 1 := by
  unfold chamberRampIndicator
  apply Finset.prod_eq_one
  intro i _
  have hi := hx i
  cases hσ : σ i <;> simp only [hσ, Bool.false_eq_true, ↓reduceIte] at hi ⊢
  · exact rampGate_eq_one_of_le hδ (by linarith)
  · exact rampGate_eq_one_of_le hδ hi

theorem chamberRampIndicator_other_eq_zero {m : ℕ} {δ : ℝ} (hδ : 0 < δ)
    (w : Fin m → E) (b : Fin m → ℝ) {σ τ : Fin m → Bool} (hne : τ ≠ σ) {x : E}
    (hx : InSlabClearedChamber δ w b σ x) :
    chamberRampIndicator δ w b τ x = 0 := by
  have hex : ∃ i₀ : Fin m, τ i₀ ≠ σ i₀ := by
    by_contra hall
    push Not at hall
    exact hne (funext hall)
  obtain ⟨i₀, hi₀⟩ := hex
  unfold chamberRampIndicator
  apply Finset.prod_eq_zero (Finset.mem_univ i₀)
  have hx0 := hx i₀
  cases hσ : σ i₀ <;> cases hτ : τ i₀ <;>
    simp only [hσ, hτ, Bool.false_eq_true, ↓reduceIte, ne_eq, not_true_eq_false] at hi₀ hx0 ⊢
  · exact rampGate_eq_zero_of_le_neg hδ hx0
  · exact rampGate_eq_zero_of_le_neg hδ (by linarith)

/-- **Exact Clipped-Ramp Chamberwise-Affine Patch Compilation:**
On every `δ`-cleared interior point `x` of any chamber `σ ∈ S`, `chamberRampPatch` evaluates
with zero error to the target affine law `C_spec σ + ⟨U_spec σ, x⟩`. -/
theorem chamberRampPatch_compiles_exact_outside_slab {m : ℕ} {δ : ℝ} (hδ : 0 < δ)
    (w : Fin m → E) (b : Fin m → ℝ) (S : Finset (Fin m → Bool))
    (C_spec : (Fin m → Bool) → ℝ) (U_spec : (Fin m → Bool) → E)
    {σ : Fin m → Bool} (hσ : σ ∈ S) {x : E} (hx : InSlabClearedChamber δ w b σ x) :
    chamberRampPatch δ w b S C_spec U_spec x = C_spec σ + inner ℝ (U_spec σ) x := by
  unfold chamberRampPatch
  rw [Finset.sum_eq_single σ]
  · rw [chamberRampIndicator_self_eq_one hδ w b σ hx, one_mul]
  · intro τ _ hne
    rw [chamberRampIndicator_other_eq_zero hδ w b hne hx, zero_mul]
  · intro hnot
    exact absurd hσ hnot

/-! ### Spectral Antipodal-Paired GLU & Pre-Norm Quadratic Cone Compiler -/

/-- A gate function `ψ : ℝ → ℝ` satisfies the unit-sum parity law `ψ z + ψ (-z) = 1`. -/
def UnitSumGate (ψ : ℝ → ℝ) : Prop :=
  ∀ z : ℝ, ψ z + ψ (-z) = 1

/-- The gated activation `z ↦ z * ψ z` induced by a gate `ψ : ℝ → ℝ`. -/
def gatedAct (ψ : ℝ → ℝ) (z : ℝ) : ℝ :=
  z * ψ z

/-- Single gated linear unit neuron write `(act ⟨w, x⟩ * ⟨u, x⟩) • d`. -/
def gluWrite {U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (act : ℝ → ℝ) (w u : U) (d : D) (x : U) : D :=
  (act (inner ℝ w x) * inner ℝ u x) • d

/-- Pure bilinear neuron write `(⟨w, x⟩ * ⟨u, x⟩) • d`. -/
def bilinearUnit {U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (w u : U) (d : D) (x : U) : D :=
  (inner ℝ w x * inner ℝ u x) • d

/-- Antipodal-twin cancellation: pairing `(w, u)` with `(-w, -u)` collapses any unit-sum GLU
unit identically to the pure bilinear map `(⟨w, x⟩ * ⟨u, x⟩) • d`. -/
theorem antipodal_twin_eq_bilinear {U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (w u : U) (d : D) (x : U) :
    gluWrite (gatedAct ψ) w u d x + gluWrite (gatedAct ψ) (-w) (-u) d x =
      bilinearUnit w u d x := by
  unfold gluWrite gatedAct bilinearUnit
  rw [inner_neg_left, inner_neg_left, ← add_smul]
  congr 1
  linear_combination (inner ℝ w x * inner ℝ u x) * hψ (inner ℝ w x)

/-- `2k`-neuron antipodal-paired unit-sum GLU block synthesizing eigensystem `(lam, q)` along `d₀`. -/
def spectralAntipodalGLU {U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    {k : ℕ} (ψ : ℝ → ℝ) (lam : Fin k → ℝ) (q : Fin k → U) (d₀ : D) (x : U) : D :=
  ∑ r : Fin k,
    (gluWrite (gatedAct ψ) (q r) (lam r • q r) d₀ x +
      gluWrite (gatedAct ψ) (-(q r)) (-(lam r • q r)) d₀ x)

/-- Gauge-balanced `2k`-neuron antipodal-paired GLU block with per-mode scale `α_r`. -/
def balancedAntipodalGLU {U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    {k : ℕ} (ψ : ℝ → ℝ) (lam α : Fin k → ℝ) (q : Fin k → U) (d₀ : D) (x : U) : D :=
  ∑ r : Fin k,
    (gluWrite (gatedAct ψ) (q r) ((lam r / α r) • q r) (α r • d₀) x +
      gluWrite (gatedAct ψ) (-(q r)) (-((lam r / α r) • q r)) (α r • d₀) x)

/-- **Constructive Spectral Antipodal GLU Quadratic Synthesis:**
For any unit-sum gate `ψ` (`SwiGLU`, `GeGLU`, `ReGLU`), `spectralAntipodalGLU` evaluates globally
to `(∑_r λ_r ⟨q_r, x⟩²) • d₀` across all `x : U`, with zero odd-part residual. -/
theorem spectralAntipodalGLU_eq_quadratic {U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    {k : ℕ} {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (lam : Fin k → ℝ) (q : Fin k → U) (d₀ : D) (x : U) :
    spectralAntipodalGLU ψ lam q d₀ x =
      (∑ r : Fin k, lam r * (inner ℝ (q r) x) ^ 2) • d₀ := by
  unfold spectralAntipodalGLU
  rw [Finset.sum_smul]
  refine Finset.sum_congr rfl fun r _ => ?_
  rw [antipodal_twin_eq_bilinear hψ (q r) (lam r • q r) d₀ x]
  unfold bilinearUnit
  rw [real_inner_smul_left]
  congr 1
  ring

/-- Per-mode rescaling `α_r ≠ 0` preserves exact global quadratic synthesis verbatim. -/
theorem balancedAntipodalGLU_eq_quadratic {U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    {k : ℕ} {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (lam α : Fin k → ℝ) (hα : ∀ r : Fin k, α r ≠ 0) (q : Fin k → U) (d₀ : D) (x : U) :
    balancedAntipodalGLU ψ lam α q d₀ x =
      (∑ r : Fin k, lam r * (inner ℝ (q r) x) ^ 2) • d₀ := by
  unfold balancedAntipodalGLU
  rw [Finset.sum_smul]
  refine Finset.sum_congr rfl fun r _ => ?_
  rw [antipodal_twin_eq_bilinear hψ (q r) ((lam r / α r) • q r) (α r • d₀) x]
  unfold bilinearUnit
  rw [real_inner_smul_left, smul_smul]
  congr 1
  have hne := hα r
  field_simp

/-- **Pre-Norm Projective Quadratic Cone Realization:**
Evaluating scalar `spectralAntipodalGLU` after RMSNorm scaling has strictly positive output
if and only if `0 < ∑_r λ_r ⟨q_r, x⟩²`. -/
theorem prenorm_spectralAntipodalGLU_pos_iff {U : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    {k : ℕ} {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (lam : Fin k → ℝ) (q : Fin k → U) {ε dimScale : ℝ} (hε : 0 < ε) (hdim : 0 < dimScale)
    (x : U) :
    let scale := (Real.sqrt (ε + ‖x‖ ^ 2 / dimScale))⁻¹
    0 < spectralAntipodalGLU ψ lam q (1 : ℝ) (scale • x) ↔
      0 < ∑ r : Fin k, lam r * (inner ℝ (q r) x) ^ 2 := by
  intro scale
  have hden_pos : 0 < ε + ‖x‖ ^ 2 / dimScale := by positivity
  have hsqrt_pos : 0 < Real.sqrt (ε + ‖x‖ ^ 2 / dimScale) := Real.sqrt_pos.mpr hden_pos
  have hscale_pos : 0 < scale := inv_pos.mpr hsqrt_pos
  have hscale_sq_pos : 0 < scale ^ 2 := sq_pos_of_pos hscale_pos
  rw [spectralAntipodalGLU_eq_quadratic hψ lam q (1 : ℝ) (scale • x), smul_eq_mul, mul_one]
  have hrew : (∑ r : Fin k, lam r * (inner ℝ (q r) (scale • x)) ^ 2) =
      scale ^ 2 * (∑ r : Fin k, lam r * (inner ℝ (q r) x) ^ 2) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun r _ => ?_
    rw [real_inner_smul_right]
    ring
  rw [hrew]
  exact mul_pos_iff_of_pos_left hscale_sq_pos

end ChamberwiseAffineAndGLUCompiler

/-! ## Part VI: Zero-Skip Pure-ReLU Lattice Trees & Global Zero-Slab Compiler -/

section TropicalMaxMinZeroSlabCompiler

/-- Two-unit zero-skip ReLU linear pass-through `max(t, 0) - max(-t, 0)`. -/
def reluId (t : ℝ) : ℝ :=
  max t 0 - max (-t) 0

/-- Three-ReLU zero-skip binary meet `reluId(a) - max(a - b, 0)`. -/
def reluMin2 (a b : ℝ) : ℝ :=
  reluId a - max (a - b) 0

/-- Three-ReLU zero-skip binary join `reluId(a) + max(b - a, 0)`. -/
def reluMax2 (a b : ℝ) : ℝ :=
  reluId a + max (b - a) 0

/-- Exact identity realization without skip connections. -/
theorem reluId_eq_id (t : ℝ) : reluId t = t := by
  unfold reluId
  rcases le_total 0 t with ht | ht
  · rw [max_eq_left ht, max_eq_right (by linarith)]; ring
  · rw [max_eq_right ht, max_eq_left (by linarith)]; ring

/-- Exact pure-ReLU binary `min` synthesis: `reluMin2 a b = min a b` everywhere (`δ = 0`). -/
theorem reluMin2_eq_min (a b : ℝ) : reluMin2 a b = min a b := by
  unfold reluMin2
  rw [reluId_eq_id]
  rcases le_total a b with hab | hab
  · rw [max_eq_right (by linarith : a - b ≤ 0), min_eq_left hab]; ring
  · rw [max_eq_left (by linarith : 0 ≤ a - b), min_eq_right hab]; ring

/-- Exact pure-ReLU binary `max` synthesis: `reluMax2 a b = max a b` everywhere (`δ = 0`). -/
theorem reluMax2_eq_max (a b : ℝ) : reluMax2 a b = max a b := by
  unfold reluMax2
  rw [reluId_eq_id]
  rcases le_total a b with hab | hab
  · rw [max_eq_left (by linarith : 0 ≤ b - a), max_eq_right hab]; ring
  · rw [max_eq_right (by linarith : b - a ≤ 0), max_eq_left hab]; ring

/-- `ℓ_∞` non-expansiveness of `reluMin2`. -/
theorem reluMin2_nonexpansive {a₁ b₁ a₂ b₂ ε : ℝ}
    (ha : |a₁ - a₂| ≤ ε) (hb : |b₁ - b₂| ≤ ε) :
    |reluMin2 a₁ b₁ - reluMin2 a₂ b₂| ≤ ε := by
  rw [reluMin2_eq_min, reluMin2_eq_min, abs_le]
  have ha' := abs_le.mp ha
  have hb' := abs_le.mp hb
  constructor
  · rcases le_total a₁ b₁ with h1 | h1
    · rw [min_eq_left h1]; linarith [min_le_left a₂ b₂]
    · rw [min_eq_right h1]; linarith [min_le_right a₂ b₂]
  · rcases le_total a₂ b₂ with h2 | h2
    · rw [min_eq_left h2]; linarith [min_le_left a₁ b₁]
    · rw [min_eq_right h2]; linarith [min_le_right a₁ b₁]

/-- `ℓ_∞` non-expansiveness of `reluMax2`. -/
theorem reluMax2_nonexpansive {a₁ b₁ a₂ b₂ ε : ℝ}
    (ha : |a₁ - a₂| ≤ ε) (hb : |b₁ - b₂| ≤ ε) :
    |reluMax2 a₁ b₁ - reluMax2 a₂ b₂| ≤ ε := by
  rw [reluMax2_eq_max, reluMax2_eq_max, abs_le]
  have ha' := abs_le.mp ha
  have hb' := abs_le.mp hb
  constructor
  · rcases le_total a₂ b₂ with h2 | h2
    · rw [max_eq_right h2]; linarith [le_max_right a₁ b₁]
    · rw [max_eq_left h2]; linarith [le_max_left a₁ b₁]
  · rcases le_total a₁ b₁ with h1 | h1
    · rw [max_eq_right h1]; linarith [le_max_right a₂ b₂]
    · rw [max_eq_left h1]; linarith [le_max_left a₂ b₂]

/-- Binary tropical lattice expression tree over leaf index type `α`. -/
inductive LatticeTree (α : Type*)
  | leaf : α → LatticeTree α
  | minNode : LatticeTree α → LatticeTree α → LatticeTree α
  | maxNode : LatticeTree α → LatticeTree α → LatticeTree α

/-- Ideal exact lattice evaluation of `t : LatticeTree α` on leaf values `u : α → ℝ`. -/
def evalExactLattice {α : Type*} (u : α → ℝ) : LatticeTree α → ℝ
  | .leaf a => u a
  | .minNode l r => min (evalExactLattice u l) (evalExactLattice u r)
  | .maxNode l r => max (evalExactLattice u l) (evalExactLattice u r)

/-- Compiled zero-skip pure-ReLU network evaluation of `t : LatticeTree α`. -/
def evalReLULatticeTree {α : Type*} (u : α → ℝ) : LatticeTree α → ℝ
  | .leaf a => reluId (u a)
  | .minNode l r => reluMin2 (evalReLULatticeTree u l) (evalReLULatticeTree u r)
  | .maxNode l r => reluMax2 (evalReLULatticeTree u l) (evalReLULatticeTree u r)

/-- **Global Zero-Slab (`δ = 0`) Equivalence for Arbitrary-Depth ReLU Lattice Trees:**
Every compiled `LatticeTree` agrees identically with its exact tropical lattice semantics. -/
theorem evalReLULatticeTree_eq_exactLattice {α : Type*} (t : LatticeTree α) (u : α → ℝ) :
    evalReLULatticeTree u t = evalExactLattice u t := by
  induction t with
  | leaf a => exact reluId_eq_id (u a)
  | minNode l r ihl ihr =>
    simp only [evalReLULatticeTree, evalExactLattice, ihl, ihr, reluMin2_eq_min]
  | maxNode l r ihl ihr =>
    simp only [evalReLULatticeTree, evalExactLattice, ihl, ihr, reluMax2_eq_max]

/-- **Depth-Independent `1`-Lipschitz `ℓ_∞` Stability of Compiled ReLU Lattice Trees:**
Uniform leaf errors `|u a - v a| ≤ ε` never compound with tree depth. -/
theorem evalReLULatticeTree_nonexpansive {α : Type*} (t : LatticeTree α)
    {u v : α → ℝ} {ε : ℝ} (huv : ∀ a : α, |u a - v a| ≤ ε) :
    |evalReLULatticeTree u t - evalReLULatticeTree v t| ≤ ε := by
  induction t with
  | leaf a =>
    simpa only [evalReLULatticeTree, reluId_eq_id] using huv a
  | minNode l r ihl ihr =>
    exact reluMin2_nonexpansive ihl ihr
  | maxNode l r ihl ihr =>
    exact reluMax2_nonexpansive ihl ihr

private lemma finset_inf'_nonexpansive {J : Type*} (A : Finset J) (hA : A.Nonempty)
    {u v : J → ℝ} {ε : ℝ} (huv : ∀ j : J, |u j - v j| ≤ ε) :
    |A.inf' hA u - A.inf' hA v| ≤ ε := by
  have hstep : ∀ (f g : J → ℝ), (∀ j : J, f j - g j ≤ ε) → A.inf' hA f - A.inf' hA g ≤ ε := by
    intro f g hfg
    obtain ⟨j₀, hj₀, hmin⟩ := Finset.exists_mem_eq_inf' hA g
    have hle : A.inf' hA f ≤ f j₀ := Finset.inf'_le f hj₀
    linarith [hfg j₀]
  rw [abs_sub_le_iff]
  exact ⟨hstep u v (fun j => (abs_le.mp (huv j)).2),
    hstep v u (fun j => by linarith [(abs_le.mp (huv j)).1])⟩

private lemma finset_sup'_nonexpansive {I : Type*} (S : Finset I) (hS : S.Nonempty)
    {f g : I → ℝ} {ε : ℝ} (hfg : ∀ i ∈ S, |f i - g i| ≤ ε) :
    |S.sup' hS f - S.sup' hS g| ≤ ε := by
  have hstep : ∀ (p q : I → ℝ), (∀ i ∈ S, p i - q i ≤ ε) → S.sup' hS p - S.sup' hS q ≤ ε := by
    intro p q hpq
    obtain ⟨i₀, hi₀, hmax⟩ := Finset.exists_mem_eq_sup' hS p
    have hle : q i₀ ≤ S.sup' hS q := Finset.le_sup' q hi₀
    linarith [hpq i₀ hi₀]
  rw [abs_sub_le_iff]
  exact ⟨hstep f g (fun i hi => (abs_le.mp (hfg i hi)).2),
    hstep g f (fun i hi => by linarith [(abs_le.mp (hfg i hi)).1])⟩

/-- **Two-Level Tropical `Max-of-Mins` `ℓ_∞` Non-Expansiveness:**
Perturbing every affine leaf by at most `ε` perturbs `max_{i ∈ S} min_{j ∈ T_i} u_j` by at most `ε`. -/
theorem tropicalMaxMin_finset_nonexpansive {I J : Type*}
    (S : Finset I) (hS : S.Nonempty) (T : I → Finset J) (hT : ∀ i : I, (T i).Nonempty)
    {u v : J → ℝ} {ε : ℝ} (huv : ∀ j : J, |u j - v j| ≤ ε) :
    |S.sup' hS (fun i => (T i).inf' (hT i) u) -
      S.sup' hS (fun i => (T i).inf' (hT i) v)| ≤ ε :=
  finset_sup'_nonexpansive S hS fun i _ => finset_inf'_nonexpansive (T i) (hT i) huv

private lemma exists_minTree {α : Type*} (A : Finset α) (hA : A.Nonempty) :
    ∃ t : LatticeTree α, ∀ u : α → ℝ, evalExactLattice u t = A.inf' hA u := by
  classical
  induction hA using Finset.Nonempty.cons_induction with
  | singleton a =>
    exact ⟨.leaf a, fun u => by simp [evalExactLattice]⟩
  | cons a B _haB hBne ih =>
    obtain ⟨tB, htB⟩ := ih
    refine ⟨.minNode (.leaf a) tB, fun u => ?_⟩
    rw [Finset.inf'_cons hBne]
    simp only [evalExactLattice, htB u]

private lemma exists_maxOfTrees {I α : Type*} (S : Finset I) (hS : S.Nonempty)
    (sub : I → LatticeTree α) :
    ∃ t : LatticeTree α, ∀ u : α → ℝ,
      evalExactLattice u t = S.sup' hS (fun i => evalExactLattice u (sub i)) := by
  classical
  induction hS using Finset.Nonempty.cons_induction with
  | singleton i =>
    exact ⟨sub i, fun u => by simp⟩
  | cons i B _hiB hBne ih =>
    obtain ⟨tB, htB⟩ := ih
    refine ⟨.maxNode (sub i) tB, fun u => ?_⟩
    rw [Finset.sup'_cons hBne]
    simp only [evalExactLattice, htB u]

/-- **Ovchinnikov Global Zero-Slab (`δ = 0`) Synthesis Theorem:**
Given covering chambers `Ω c` and selector families `T c` dominating `f` on `Ω c` while separating
`f` globally, the tropical `max-of-mins` expression equals `f x` at every `x ∈ X`. -/
theorem ovchinnikov_zero_slab_max_min_exact {X C J : Type*}
    (Ω : C → Set X) (S_all : Finset C) (hS : S_all.Nonempty)
    (T : C → Finset J) (hT : ∀ c : C, (T c).Nonempty)
    (f : X → ℝ) (ℓ : J → X → ℝ)
    (hcov : ∀ x : X, ∃ c ∈ S_all, x ∈ Ω c)
    (hdom : ∀ c ∈ S_all, ∀ x ∈ Ω c, ∀ j ∈ T c, f x ≤ ℓ j x)
    (hsep : ∀ c ∈ S_all, ∀ x : X, ∃ j ∈ T c, ℓ j x ≤ f x) (x : X) :
    S_all.sup' hS (fun c => (T c).inf' (hT c) (fun j => ℓ j x)) = f x := by
  apply le_antisymm
  · rw [Finset.sup'_le_iff]
    intro c hc
    obtain ⟨j₀, hj₀, hle⟩ := hsep c hc x
    exact le_trans (Finset.inf'_le (fun j => ℓ j x) hj₀) hle
  · obtain ⟨c₀, hc₀, hx₀⟩ := hcov x
    have hge : f x ≤ (T c₀).inf' (hT c₀) (fun j => ℓ j x) := by
      rw [Finset.le_inf'_iff]
      intro j hj
      exact hdom c₀ hc₀ x hx₀ j hj
    exact le_trans hge (Finset.le_sup' (fun c => (T c).inf' (hT c) (fun j => ℓ j x)) hc₀)

/-- **Concrete Pure-ReLU `LatticeTree` Realization of Ovchinnikov Synthesis:**
Compiles any Ovchinnikov-admissible continuous specification into a single zero-skip `LatticeTree J`
evaluating identically to `f x` with `δ = 0`. -/
theorem ovchinnikov_zero_slab_reluLatticeTree_exact {X C J : Type*}
    (Ω : C → Set X) (S_all : Finset C) (hS : S_all.Nonempty)
    (T : C → Finset J) (hT : ∀ c : C, (T c).Nonempty)
    (f : X → ℝ) (ℓ : J → X → ℝ)
    (hcov : ∀ x : X, ∃ c ∈ S_all, x ∈ Ω c)
    (hdom : ∀ c ∈ S_all, ∀ x ∈ Ω c, ∀ j ∈ T c, f x ≤ ℓ j x)
    (hsep : ∀ c ∈ S_all, ∀ x : X, ∃ j ∈ T c, ℓ j x ≤ f x) :
    ∃ tree : LatticeTree J, ∀ x : X, evalReLULatticeTree (fun j => ℓ j x) tree = f x := by
  let sub : C → LatticeTree J := fun c => Classical.choose (exists_minTree (T c) (hT c))
  have hsub_spec : ∀ (c : C) (u : J → ℝ), evalExactLattice u (sub c) = (T c).inf' (hT c) u :=
    fun c => Classical.choose_spec (exists_minTree (T c) (hT c))
  obtain ⟨maxTree, hmaxTree⟩ := exists_maxOfTrees S_all hS sub
  refine ⟨maxTree, fun x => ?_⟩
  rw [evalReLULatticeTree_eq_exactLattice, hmaxTree]
  have hsub : (fun i => evalExactLattice (fun j => ℓ j x) (sub i)) =
      (fun i => (T i).inf' (hT i) (fun j => ℓ j x)) :=
    funext fun i => hsub_spec i (fun j => ℓ j x)
  rw [hsub]
  exact ovchinnikov_zero_slab_max_min_exact Ω S_all hS T hT f ℓ hcov hdom hsep x

private lemma evalExactLattice_continuous {X α : Type*} [TopologicalSpace X]
    (t : LatticeTree α) (ℓ : α → X → ℝ) (hcont : ∀ a : α, Continuous (ℓ a)) :
    Continuous (fun x => evalExactLattice (fun a => ℓ a x) t) := by
  induction t with
  | leaf a => exact hcont a
  | minNode l r ihl ihr => exact ihl.min ihr
  | maxNode l r ihl ihr => exact ihl.max ihr

/-- Every compiled pure-ReLU lattice tree over continuous leaf functionals is continuous. -/
theorem evalReLULatticeTree_continuous {X α : Type*} [TopologicalSpace X]
    (t : LatticeTree α) (ℓ : α → X → ℝ) (hcont : ∀ a : α, Continuous (ℓ a)) :
    Continuous (fun x => evalReLULatticeTree (fun a => ℓ a x) t) := by
  have heq : (fun x => evalReLULatticeTree (fun a => ℓ a x) t) =
      (fun x => evalExactLattice (fun a => ℓ a x) t) :=
    funext fun x => evalReLULatticeTree_eq_exactLattice t (fun a => ℓ a x)
  rw [heq]
  exact evalExactLattice_continuous t ℓ hcont

/-- **Discontinuous Step-Wall Obstruction:**
No finite tropical `max-of-mins` network over affine leaves realizes the discontinuous threshold
step `if 0 ≤ x then 1 else 0` globally with `δ = 0`. -/
theorem step_function_not_zero_slab_tropical_max_min :
    ¬ ∃ (I J : ℕ) (S : Finset (Fin I)) (hS : S.Nonempty)
        (T : Fin I → Finset (Fin J)) (hT : ∀ i : Fin I, (T i).Nonempty)
        (a b : Fin J → ℝ),
      ∀ x : ℝ,
        S.sup' hS (fun i => (T i).inf' (hT i) (fun j => a j * x + b j)) =
          (if 0 ≤ x then (1 : ℝ) else 0) := by
  rintro ⟨I, J, S, hS, T, hT, a, b, hEq⟩
  let sub : Fin I → LatticeTree (Fin J) := fun i => Classical.choose (exists_minTree (T i) (hT i))
  have hsub_spec : ∀ (i : Fin I) (u : Fin J → ℝ), evalExactLattice u (sub i) = (T i).inf' (hT i) u :=
    fun i => Classical.choose_spec (exists_minTree (T i) (hT i))
  obtain ⟨maxTree, hmaxTree⟩ := exists_maxOfTrees S hS sub
  have htree_eq : ∀ x : ℝ,
      evalReLULatticeTree (fun j => a j * x + b j) maxTree =
        (if 0 ≤ x then (1 : ℝ) else 0) := fun x => by
    rw [evalReLULatticeTree_eq_exactLattice, hmaxTree]
    have hsub : (fun i => evalExactLattice (fun j => a j * x + b j) (sub i)) =
        (fun i => (T i).inf' (hT i) (fun j => a j * x + b j)) :=
      funext fun i => hsub_spec i (fun j => a j * x + b j)
    rw [hsub, hEq x]
  have hleaf_cont : ∀ j : Fin J, Continuous (fun x : ℝ => a j * x + b j) :=
    fun j => (continuous_const.mul continuous_id).add continuous_const
  have hcont_tree := evalReLULatticeTree_continuous maxTree (fun j x => a j * x + b j) hleaf_cont
  have hcont_step : Continuous (fun x : ℝ => if 0 ≤ x then (1 : ℝ) else 0) := by
    have hfun : (fun x : ℝ => evalReLULatticeTree (fun j => a j * x + b j) maxTree) =
        (fun x : ℝ => if 0 ≤ x then (1 : ℝ) else 0) := funext htree_eq
    rwa [hfun] at hcont_tree
  obtain ⟨δ, hδ_pos, hδ⟩ := (Metric.continuous_iff.mp hcont_step) 0 (1 / 2) (by norm_num)
  have hdist_in : dist (-(δ / 2)) (0 : ℝ) < δ := by
    rw [Real.dist_eq, sub_zero, abs_neg, abs_of_pos (half_pos hδ_pos)]
    linarith
  have hout := hδ (-(δ / 2)) hdist_in
  have hneg : ¬ (0 ≤ -(δ / 2)) := by linarith
  simp only [le_refl, ↓reduceIte, hneg, Real.dist_eq] at hout
  norm_num at hout

end TropicalMaxMinZeroSlabCompiler

/-! ## Part VII: Ovchinnikov Continuous Selection, Crossing Lemma & Characterization -/

section OvchinnikovContinuousSelection

/-- **One-Dimensional Crossing Lemma:**
If `φ` is continuous on `[0, 1]` and equals one of finitely many affine functions `a j * s + b j`
at every `s ∈ [0, 1]`, then some piece `j` satisfies `b j ≤ φ 0` and `φ 1 ≤ a j + b j`. -/
theorem crossing_unitInterval {ι : Type*} [Finite ι] {φ : ℝ → ℝ} {a b : ι → ℝ}
    (hφ : ContinuousOn φ (Set.Icc 0 1))
    (hsel : ∀ s ∈ Set.Icc (0 : ℝ) 1, ∃ j, φ s = a j * s + b j) :
    ∃ j, b j ≤ φ 0 ∧ φ 1 ≤ a j + b j := by
  set T : Set ℝ := {s | ∃ j, b j ≤ φ 0 ∧ φ s ≤ a j * s + b j} with hT
  have hpiece : ∀ j, ContinuousOn (fun t : ℝ => φ t - (a j * t + b j)) (Set.Icc 0 1) :=
    fun j => hφ.sub ((continuousOn_const.mul continuousOn_id).add continuousOn_const)
  have hclosed : IsClosed (T ∩ Set.Icc 0 1) := by
    have hEq : T ∩ Set.Icc 0 1 =
        ⋃ j, (Set.Icc (0 : ℝ) 1 ∩ {s | b j ≤ φ 0 ∧ φ s ≤ a j * s + b j}) := by
      ext s
      simp only [hT, Set.mem_inter_iff, Set.mem_setOf_eq, Set.mem_iUnion]
      constructor
      · rintro ⟨⟨j, hj⟩, hs⟩; exact ⟨j, hs, hj⟩
      · rintro ⟨j, hs, hj⟩; exact ⟨⟨j, hj⟩, hs⟩
    rw [hEq]
    refine isClosed_iUnion_of_finite fun j => ?_
    by_cases hj : b j ≤ φ 0
    · have hc := (hpiece j).preimage_isClosed_of_isClosed isClosed_Icc (isClosed_Iic (a := (0 : ℝ)))
      convert hc using 1
      ext s
      simp only [Set.mem_inter_iff, Set.mem_setOf_eq, Set.mem_preimage, Set.mem_Iic, sub_nonpos]
      exact ⟨fun h => ⟨h.1, h.2.2⟩, fun h => ⟨h.1, hj, h.2⟩⟩
    · convert isClosed_empty
      ext s
      simp only [Set.mem_inter_iff, Set.mem_setOf_eq, Set.mem_empty_iff_false, iff_false, not_and]
      intro _ h
      exact absurd h hj
  have h0 : (0 : ℝ) ∈ T := by
    obtain ⟨j, hj⟩ := hsel 0 ⟨le_rfl, zero_le_one⟩
    refine ⟨j, ?_, ?_⟩
    · rw [hj]; simp
    · rw [hj]
  have hstep : ∀ s ∈ T ∩ Set.Ico (0 : ℝ) 1, T ∈ 𝓝[>] s := by
    rintro s ⟨⟨q, hq0, hqs⟩, hs0, hs1⟩
    by_contra hnot
    have hfreq : ∃ᶠ u in 𝓝[>] s, u ∉ T := Filter.not_eventually.mp hnot
    have hIoo : ∀ᶠ u in 𝓝[>] s, u ∈ Set.Ioo s 1 := Ioo_mem_nhdsGT hs1
    have hfreq2 : ∃ᶠ u in 𝓝[>] s, ∃ p, u ∉ T ∧ u ∈ Set.Ioo s 1 ∧ φ u = a p * u + b p := by
      refine (hfreq.and_eventually hIoo).mono ?_
      rintro u ⟨huT, hu⟩
      obtain ⟨p, hp⟩ := hsel u ⟨by linarith [hu.1], hu.2.le⟩
      exact ⟨p, huT, hu, hp⟩
    obtain ⟨p, hp⟩ := Filter.frequently_exists.mp hfreq2
    have hps : φ s = a p * s + b p := by
      have hcl : IsClosed (Set.Icc (0 : ℝ) 1 ∩ (fun t => φ t - (a p * t + b p)) ⁻¹' {0}) :=
        (hpiece p).preimage_isClosed_of_isClosed isClosed_Icc isClosed_singleton
      have hfr : ∃ᶠ u in 𝓝[>] s,
          u ∈ Set.Icc (0 : ℝ) 1 ∩ (fun t => φ t - (a p * t + b p)) ⁻¹' {0} := by
        refine hp.mono ?_
        rintro u ⟨_, hu, hpu⟩
        refine ⟨⟨by linarith [hu.1], hu.2.le⟩, ?_⟩
        simp only [Set.mem_preimage, Set.mem_singleton_iff]
        rw [hpu]; ring
      have hmem := hcl.mem_of_frequently_of_tendsto hfr
        (Filter.tendsto_id.mono_left nhdsWithin_le_nhds)
      have h2 := hmem.2
      simp only [Set.mem_preimage, Set.mem_singleton_iff] at h2
      linarith
    obtain ⟨u, huT, hu, hpu⟩ := hp.exists
    have hbp : φ 0 < b p := not_le.mp fun hle => huT ⟨p, hle, hpu.le⟩
    have hqu : a q * u + b q < φ u := not_le.mp fun hle => huT ⟨q, hq0, hle⟩
    have hsu : s < u := hu.1
    have hapq : a q < a p := by
      refine not_le.mp fun hle => ?_
      have hm : (a p - a q) * (u - s) ≤ 0 :=
        mul_nonpos_of_nonpos_of_nonneg (by linarith) (by linarith)
      nlinarith
    have hm : 0 ≤ (a p - a q) * s := mul_nonneg (by linarith) hs0
    nlinarith
  have hsub := IsClosed.Icc_subset_of_forall_mem_nhdsWithin hclosed h0 hstep
  obtain ⟨j, hj0, hj1⟩ := hsub ⟨zero_le_one, le_rfl⟩
  exact ⟨j, hj0, by simpa using hj1⟩

/-- Finiteness cannot be dropped in `crossing_unitInterval`. -/
theorem crossing_unitInterval_fails_for_infinite_family :
    ∃ (φ : ℝ → ℝ) (a b : ℝ → ℝ), ContinuousOn φ (Set.Icc 0 1) ∧
      (∀ s ∈ Set.Icc (0 : ℝ) 1, ∃ j, φ s = a j * s + b j) ∧
      ¬ ∃ j, b j ≤ φ 0 ∧ φ 1 ≤ a j + b j := by
  refine ⟨fun s => s, fun _ => 0, fun c => c, continuousOn_id, fun s _ => ⟨s, by ring⟩, ?_⟩
  rintro ⟨j, hj0, hj1⟩
  simp only at hj0 hj1
  linarith

/-- Continuity cannot be dropped in `crossing_unitInterval`. -/
theorem crossing_unitInterval_fails_for_step :
    ∃ (φ : ℝ → ℝ) (a b : Fin 2 → ℝ),
      (∀ s ∈ Set.Icc (0 : ℝ) 1, ∃ j, φ s = a j * s + b j) ∧
      ¬ ContinuousOn φ (Set.Icc 0 1) ∧
      ¬ ∃ j, b j ≤ φ 0 ∧ φ 1 ≤ a j + b j := by
  have hsel : ∀ s ∈ Set.Icc (0 : ℝ) 1, ∃ j, (fun s : ℝ => if 1 / 2 < s then (1 : ℝ) else 0) s =
      (fun _ : Fin 2 => (0 : ℝ)) j * s + (![0, 1] : Fin 2 → ℝ) j := by
    intro s _
    by_cases hs : 1 / 2 < s
    · refine ⟨1, ?_⟩
      show (if 1 / 2 < s then (1 : ℝ) else 0) = 0 * s + (![0, 1] : Fin 2 → ℝ) 1
      rw [if_pos hs]; simp
    · refine ⟨0, ?_⟩
      show (if 1 / 2 < s then (1 : ℝ) else 0) = 0 * s + (![0, 1] : Fin 2 → ℝ) 0
      rw [if_neg hs]; simp
  have hfail : ¬ ∃ j, (![0, 1] : Fin 2 → ℝ) j ≤
      (fun s : ℝ => if 1 / 2 < s then (1 : ℝ) else 0) 0 ∧
      (fun s : ℝ => if 1 / 2 < s then (1 : ℝ) else 0) 1 ≤
        (fun _ : Fin 2 => (0 : ℝ)) j + (![0, 1] : Fin 2 → ℝ) j := by
    rintro ⟨j, hj0, hj1⟩
    norm_num at hj0 hj1
    linarith
  exact ⟨_, _, _, hsel, fun hc => hfail (crossing_unitInterval hc hsel), hfail⟩

section Selection

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- `f` is a continuous selection of the affine pieces `g j` on `D`. -/
def IsContinuousAffineSelection {ι : Type*} (D : Set E) (f : E → ℝ) (g : ι → E →ᴬ[ℝ] ℝ) : Prop :=
  ContinuousOn f D ∧ ∀ x ∈ D, ∃ j, f x = g j x

/-- The selector set at `y`: the pieces lying weakly above `f` at `y`. -/
def ovSel {ι : Type*} [Fintype ι] (f : E → ℝ) (g : ι → E →ᴬ[ℝ] ℝ) (y : E) : Finset ι :=
  Finset.univ.filter fun j => f y ≤ g j y

theorem mem_ovSel {ι : Type*} [Fintype ι] {f : E → ℝ} {g : ι → E →ᴬ[ℝ] ℝ} {y : E} {j : ι} :
    j ∈ ovSel f g y ↔ f y ≤ g j y := by
  simp [ovSel]

theorem ovchinnikov_canonical_hdom {ι : Type*} [Fintype ι] (f : E → ℝ) (g : ι → E →ᴬ[ℝ] ℝ)
    (y : E) : ∀ j ∈ ovSel f g y, f y ≤ g j y :=
  fun _ hj => mem_ovSel.1 hj

/-- Crossing lemma for a continuous selection on a convex set `D`. -/
theorem exists_piece_crossing {ι : Type*} [Finite ι] {D : Set E} (hD : Convex ℝ D)
    {f : E → ℝ} {g : ι → E →ᴬ[ℝ] ℝ} (hsel : IsContinuousAffineSelection D f g)
    {x y : E} (hx : x ∈ D) (hy : y ∈ D) :
    ∃ j, f y ≤ g j y ∧ g j x ≤ f x := by
  have hmaps : Set.MapsTo (fun s : ℝ => AffineMap.lineMap x y s) (Set.Icc 0 1) D :=
    fun s hs => hD.lineMap_mem hx hy hs
  have hφ : ContinuousOn (fun s : ℝ => f (AffineMap.lineMap x y s)) (Set.Icc 0 1) :=
    hsel.1.comp AffineMap.lineMap_continuous.continuousOn hmaps
  have hsel1 : ∀ s ∈ Set.Icc (0 : ℝ) 1, ∃ j, f (AffineMap.lineMap x y s) =
      (fun j => g j y - g j x) j * s + (fun j => g j x) j := by
    intro s hs
    obtain ⟨j, hj⟩ := hsel.2 _ (hmaps hs)
    refine ⟨j, ?_⟩
    rw [hj, ContinuousAffineMap.apply_lineMap, AffineMap.lineMap_apply_ring']
    ring
  obtain ⟨j, hj0, hj1⟩ := crossing_unitInterval hφ hsel1
  refine ⟨j, ?_, ?_⟩
  · simp only [AffineMap.lineMap_apply_one] at hj1; linarith
  · simpa only [AffineMap.lineMap_apply_zero] using hj0

theorem ovchinnikov_crossing {ι : Type*} [Fintype ι] {D : Set E} (hD : Convex ℝ D)
    {f : E → ℝ} {g : ι → E →ᴬ[ℝ] ℝ} (hsel : IsContinuousAffineSelection D f g)
    {x y : E} (hx : x ∈ D) (hy : y ∈ D) :
    ∃ j ∈ ovSel f g y, g j x ≤ f x := by
  obtain ⟨j, hjy, hjx⟩ := exists_piece_crossing hD hsel hx hy
  exact ⟨j, mem_ovSel.2 hjy, hjx⟩

/-- A continuous selection of affine pieces on a convex set is `K`-Lipschitz whenever every
piece has linear part of operator norm at most `K`. -/
theorem lipschitzOnWith_of_isContinuousAffineSelection {ι : Type*} [Fintype ι]
    {D : Set E} (hD : Convex ℝ D) {f : E → ℝ} {g : ι → E →ᴬ[ℝ] ℝ}
    (hsel : IsContinuousAffineSelection D f g)
    {K : NNReal} (hK : ∀ j, ‖(g j).contLinear‖₊ ≤ K) :
    LipschitzOnWith K f D := by
  refine LipschitzOnWith.of_le_add_mul K fun x hx y hy => ?_
  obtain ⟨j, hjx, hjy⟩ := exists_piece_crossing hD hsel hy hx
  have hlin : g j x - g j y = (g j).contLinear (x - y) := by
    simpa only [vsub_eq_sub] using ((g j).contLinear_map_vsub x y).symm
  have hKj : ‖(g j).contLinear‖ ≤ (K : ℝ) := by exact_mod_cast hK j
  have hbound : (g j).contLinear (x - y) ≤ K * dist x y := by
    calc (g j).contLinear (x - y) ≤ ‖(g j).contLinear (x - y)‖ := Real.le_norm_self _
      _ ≤ ‖(g j).contLinear‖ * ‖x - y‖ := (g j).contLinear.le_opNorm _
      _ ≤ K * ‖x - y‖ := by gcongr
      _ = K * dist x y := by rw [dist_eq_norm]
  linarith

/-- **Ovchinnikov's Max-Min Representation Theorem:**
On a nonempty convex `D`, every continuous selection `f` of finitely many affine pieces equals
`max_{i ≤ k} min_{j ∈ T i} g j`, with `k + 1 ≤ 2 ^ card ι - 1`. -/
theorem ovchinnikov_max_min_representation {ι : Type*} [Fintype ι]
    {D : Set E} (hD : Convex ℝ D) (hne : D.Nonempty) {f : E → ℝ} {g : ι → E →ᴬ[ℝ] ℝ}
    (hsel : IsContinuousAffineSelection D f g) :
    ∃ (k : ℕ) (T : Fin (k + 1) → Finset ι) (hT : ∀ i, (T i).Nonempty),
      (∀ i, ∃ y ∈ D, T i = ovSel f g y) ∧
      (∀ y ∈ D, ∃ i, T i = ovSel f g y) ∧
      k + 1 ≤ 2 ^ Fintype.card ι - 1 ∧
      ∀ x ∈ D, f x = (Finset.univ : Finset (Fin (k + 1))).sup' Finset.univ_nonempty
        (fun i => (T i).inf' (hT i) (fun j => g j x)) := by
  classical
  set S : Finset (Finset ι) := Finset.univ.filter (fun U => ∃ y ∈ D, ovSel f g y = U) with hS
  have hmem : ∀ y ∈ D, ovSel f g y ∈ S := fun y hy => by
    simp only [hS, Finset.mem_filter, Finset.mem_univ, true_and]
    exact ⟨y, hy, rfl⟩
  have hsel_ne : ∀ y ∈ D, (ovSel f g y).Nonempty := fun y hy => by
    obtain ⟨j, hj⟩ := hsel.2 y hy
    exact ⟨j, mem_ovSel.2 hj.le⟩
  have hmem_ne : ∀ U ∈ S, U.Nonempty := by
    intro U hU
    simp only [hS, Finset.mem_filter, Finset.mem_univ, true_and] at hU
    obtain ⟨y, hy, rfl⟩ := hU
    exact hsel_ne y hy
  obtain ⟨y₀, hy₀⟩ := hne
  have hcard_pos : S.card ≠ 0 := Finset.card_ne_zero.2 ⟨_, hmem y₀ hy₀⟩
  obtain ⟨k, hk⟩ := Nat.exists_eq_add_one_of_ne_zero hcard_pos
  let e : S ≃ Fin (k + 1) := S.equivFin.trans (finCongr hk)
  let T : Fin (k + 1) → Finset ι := fun i => (e.symm i).1
  have hTmem : ∀ i, T i ∈ S := fun i => (e.symm i).2
  have hT : ∀ i, (T i).Nonempty := fun i => hmem_ne _ (hTmem i)
  have hTsel : ∀ i, ∃ y ∈ D, T i = ovSel f g y := by
    intro i
    have h := hTmem i
    simp only [hS, Finset.mem_filter, Finset.mem_univ, true_and] at h
    obtain ⟨y, hy, hyT⟩ := h
    exact ⟨y, hy, hyT.symm⟩
  have hTsurj : ∀ y ∈ D, ∃ i, T i = ovSel f g y := by
    intro y hy
    refine ⟨e ⟨ovSel f g y, hmem y hy⟩, ?_⟩
    simp [T]
  refine ⟨k, T, hT, hTsel, hTsurj, ?_, ?_⟩
  · have hsub : S ⊆ (Finset.univ : Finset (Finset ι)).erase ∅ := by
      intro U hU
      rw [Finset.mem_erase]
      exact ⟨(hmem_ne U hU).ne_empty, Finset.mem_univ _⟩
    have h1 := Finset.card_le_card hsub
    rw [Finset.card_erase_of_mem (Finset.mem_univ _), Finset.card_univ,
      Fintype.card_finset] at h1
    omega
  · intro x hx
    apply le_antisymm
    · obtain ⟨i, hi⟩ := hTsurj x hx
      refine le_trans ?_
        (Finset.le_sup' (fun i => (T i).inf' (hT i) (fun j => g j x)) (Finset.mem_univ i))
      rw [Finset.le_inf'_iff]
      intro j hj
      rw [hi] at hj
      exact mem_ovSel.1 hj
    · rw [Finset.sup'_le_iff]
      intro i _
      obtain ⟨y, hy, hTy⟩ := hTsel i
      obtain ⟨j, hj, hjx⟩ := ovchinnikov_crossing hD hsel hx hy
      rw [← hTy] at hj
      exact le_trans (Finset.inf'_le _ hj) hjx

private lemma inf'_neg_eq {α : Type*} (s : Finset α) (H : s.Nonempty) (u : α → ℝ) :
    s.inf' H (fun a => -u a) = -s.sup' H u := by
  apply le_antisymm
  · rw [le_neg, Finset.sup'_le_iff]; intro a ha; rw [le_neg]; exact Finset.inf'_le (fun a => -u a) ha
  · rw [Finset.le_inf'_iff]; intro a ha; rw [neg_le_neg_iff]; exact Finset.le_sup' u ha

private lemma sup'_neg_eq {α : Type*} (s : Finset α) (H : s.Nonempty) (u : α → ℝ) :
    s.sup' H (fun a => -u a) = -s.inf' H u := by
  apply le_antisymm
  · rw [Finset.sup'_le_iff]; intro a ha; rw [neg_le_neg_iff]; exact Finset.inf'_le u ha
  · rw [neg_le, Finset.le_inf'_iff]; intro a ha; rw [neg_le]; exact Finset.le_sup' (fun a => -u a) ha

theorem IsContinuousAffineSelection.neg {ι : Type*} {D : Set E} {f : E → ℝ}
    {g : ι → E →ᴬ[ℝ] ℝ} (hsel : IsContinuousAffineSelection D f g) :
    IsContinuousAffineSelection D (fun x => -f x) (fun j => -g j) := by
  refine ⟨hsel.1.neg, fun x hx => ?_⟩
  obtain ⟨j, hj⟩ := hsel.2 x hx
  exact ⟨j, by simp only [ContinuousAffineMap.neg_apply, hj]⟩

/-- Dual min-max representation on a nonempty convex domain `D`. -/
theorem ovchinnikov_min_max_representation {ι : Type*} [Fintype ι]
    {D : Set E} (hD : Convex ℝ D) (hne : D.Nonempty) {f : E → ℝ} {g : ι → E →ᴬ[ℝ] ℝ}
    (hsel : IsContinuousAffineSelection D f g) :
    ∃ (k : ℕ) (T : Fin (k + 1) → Finset ι) (hT : ∀ i, (T i).Nonempty),
      k + 1 ≤ 2 ^ Fintype.card ι - 1 ∧
      ∀ x ∈ D, f x = (Finset.univ : Finset (Fin (k + 1))).inf' Finset.univ_nonempty
        (fun i => (T i).sup' (hT i) (fun j => g j x)) := by
  obtain ⟨k, T, hT, -, -, hcard, hrep⟩ := ovchinnikov_max_min_representation hD hne hsel.neg
  refine ⟨k, T, hT, hcard, fun x hx => ?_⟩
  have h := hrep x hx
  simp only [ContinuousAffineMap.neg_apply, inf'_neg_eq, sup'_neg_eq] at h
  linarith

/-- An exact lattice expression evaluates to the value of one of its leaves. -/
theorem evalExactLattice_exists_leaf {α : Type*} (u : α → ℝ) (t : LatticeTree α) :
    ∃ a, evalExactLattice u t = u a := by
  induction t with
  | leaf a => exact ⟨a, rfl⟩
  | minNode l r ihl ihr =>
    rcases min_choice (evalExactLattice u l) (evalExactLattice u r) with h | h
    · obtain ⟨a, ha⟩ := ihl; exact ⟨a, by simp only [evalExactLattice]; rw [h, ha]⟩
    · obtain ⟨a, ha⟩ := ihr; exact ⟨a, by simp only [evalExactLattice]; rw [h, ha]⟩
  | maxNode l r ihl ihr =>
    rcases max_choice (evalExactLattice u l) (evalExactLattice u r) with h | h
    · obtain ⟨a, ha⟩ := ihl; exact ⟨a, by simp only [evalExactLattice]; rw [h, ha]⟩
    · obtain ⟨a, ha⟩ := ihr; exact ⟨a, by simp only [evalExactLattice]; rw [h, ha]⟩

/-- Converse direction: if a pure-ReLU lattice tree over `g` computes `f` on `D`, then `f` is a
continuous affine selection of `g` on `D`. -/
theorem isContinuousAffineSelection_of_reluLatticeTree {ι : Type*} {D : Set E} {f : E → ℝ}
    {g : ι → E →ᴬ[ℝ] ℝ} (tree : LatticeTree ι)
    (htree : ∀ x ∈ D, evalReLULatticeTree (fun j => g j x) tree = f x) :
    IsContinuousAffineSelection D f g := by
  refine ⟨?_, fun x hx => ?_⟩
  · exact (evalReLULatticeTree_continuous tree (fun j x => g j x)
      (fun j => (g j).continuous)).continuousOn.congr (fun x hx => (htree x hx).symm)
  · obtain ⟨j, hj⟩ := evalExactLattice_exists_leaf (fun j => g j x) tree
    refine ⟨j, ?_⟩
    rw [← htree x hx, evalReLULatticeTree_eq_exactLattice, hj]

/-- Canonical selector hypotheses feeding directly into `ovchinnikov_zero_slab_reluLatticeTree_exact`. -/
theorem ovchinnikov_canonical_hypotheses {ι : Type*} [Fintype ι]
    {D : Set E} (hD : Convex ℝ D) (hne : D.Nonempty) {f : E → ℝ} {g : ι → E →ᴬ[ℝ] ℝ}
    (hsel : IsContinuousAffineSelection D f g) :
    ∃ (k : ℕ) (T : Fin (k + 1) → Finset ι), (∀ i, (T i).Nonempty) ∧
      (∀ x : D, ∃ c ∈ (Finset.univ : Finset (Fin (k + 1))),
        x ∈ {y : D | ovSel f g y = T c}) ∧
      (∀ c ∈ (Finset.univ : Finset (Fin (k + 1))), ∀ x ∈ {y : D | ovSel f g y = T c},
        ∀ j ∈ T c, f x ≤ g j x) ∧
      (∀ c ∈ (Finset.univ : Finset (Fin (k + 1))), ∀ x : D, ∃ j ∈ T c, g j x ≤ f x) := by
  obtain ⟨k, T, hT, hTsel, hTsurj, -, -⟩ := ovchinnikov_max_min_representation hD hne hsel
  refine ⟨k, T, hT, fun x => ?_, fun c _ x hx j hj => ?_, fun c _ x => ?_⟩
  · obtain ⟨i, hi⟩ := hTsurj x x.2
    exact ⟨i, Finset.mem_univ _, hi.symm⟩
  · simp only [Set.mem_setOf_eq] at hx
    rw [← hx] at hj
    exact mem_ovSel.1 hj
  · obtain ⟨y, hy, hTy⟩ := hTsel c
    obtain ⟨j, hj, hjx⟩ := ovchinnikov_crossing hD hsel x.2 hy
    exact ⟨j, by rw [hTy]; exact hj, hjx⟩

/-- Forward direction: every continuous selection of finitely many affine pieces on a nonempty
convex `D` is computed exactly on `D` by a pure-ReLU lattice tree over the pieces. -/
theorem ovchinnikov_zero_slab_exact_of_continuousSelection {ι : Type*} [Fintype ι]
    {D : Set E} (hD : Convex ℝ D) (hne : D.Nonempty) {f : E → ℝ} {g : ι → E →ᴬ[ℝ] ℝ}
    (hsel : IsContinuousAffineSelection D f g) :
    ∃ tree : LatticeTree ι, ∀ x ∈ D, evalReLULatticeTree (fun j => g j x) tree = f x := by
  obtain ⟨k, T, hT, hcov, hdom, hsep⟩ := ovchinnikov_canonical_hypotheses hD hne hsel
  obtain ⟨tree, htree⟩ := ovchinnikov_zero_slab_reluLatticeTree_exact
    (fun c => {y : D | ovSel f g y = T c}) Finset.univ Finset.univ_nonempty T hT
    (fun x : D => f x) (fun j x => g j x) hcov hdom hsep
  exact ⟨tree, fun x hx => htree ⟨x, hx⟩⟩

/-- **Exact Characterization:** on a nonempty convex `D`, `f` is a continuous selection of the
affine pieces `g j` if and only if some pure-ReLU lattice tree over `g` computes `f` on `D`. -/
theorem isContinuousAffineSelection_iff_exists_reluLatticeTree {ι : Type*} [Fintype ι]
    {D : Set E} (hD : Convex ℝ D) (hne : D.Nonempty) (f : E → ℝ) (g : ι → E →ᴬ[ℝ] ℝ) :
    IsContinuousAffineSelection D f g ↔
      ∃ tree : LatticeTree ι, ∀ x ∈ D, evalReLULatticeTree (fun j => g j x) tree = f x :=
  ⟨ovchinnikov_zero_slab_exact_of_continuousSelection hD hne,
    fun ⟨tree, htree⟩ => isContinuousAffineSelection_of_reluLatticeTree tree htree⟩

/-- Global extension of a continuous affine selection from nonempty convex `D` to all of `E`. -/
theorem IsContinuousAffineSelection.exists_extension {ι : Type*} [Fintype ι]
    {D : Set E} (hD : Convex ℝ D) (hne : D.Nonempty) {f : E → ℝ} {g : ι → E →ᴬ[ℝ] ℝ}
    (hsel : IsContinuousAffineSelection D f g) :
    ∃ F : E → ℝ, IsContinuousAffineSelection Set.univ F g ∧ Set.EqOn F f D := by
  obtain ⟨tree, htree⟩ := ovchinnikov_zero_slab_exact_of_continuousSelection hD hne hsel
  exact ⟨fun x => evalReLULatticeTree (fun j => g j x) tree,
    isContinuousAffineSelection_of_reluLatticeTree tree (fun x _ => rfl), htree⟩

/-- Global `K`-Lipschitz extension of a continuous affine selection from nonempty convex `D`. -/
theorem IsContinuousAffineSelection.exists_lipschitz_extension {ι : Type*} [Fintype ι]
    {D : Set E} (hD : Convex ℝ D) (hne : D.Nonempty) {f : E → ℝ} {g : ι → E →ᴬ[ℝ] ℝ}
    (hsel : IsContinuousAffineSelection D f g)
    {K : NNReal} (hK : ∀ j, ‖(g j).contLinear‖₊ ≤ K) :
    ∃ F : E → ℝ, IsContinuousAffineSelection Set.univ F g ∧ Set.EqOn F f D ∧
      LipschitzWith K F := by
  obtain ⟨F, hF, hEq⟩ := hsel.exists_extension hD hne
  exact ⟨F, hF, hEq,
    lipschitzOnWith_univ.mp (lipschitzOnWith_of_isContinuousAffineSelection convex_univ hF hK)⟩

/-- Uniform approximation via pure-ReLU lattice trees for any function within `ε` of a continuous
selection on nonempty convex `D`. -/
theorem glued_reluLatticeTree_uniform_approx_of_continuousSelection {ι : Type*} [Fintype ι]
    {D : Set E} (hD : Convex ℝ D) (hne : D.Nonempty) {f₀ f : E → ℝ} {g : ι → E →ᴬ[ℝ] ℝ}
    (hsel : IsContinuousAffineSelection D f₀ g) {ε : ℝ} (hε : ∀ x ∈ D, |f₀ x - f x| ≤ ε) :
    ∃ tree : LatticeTree ι, ∀ x ∈ D,
      |evalReLULatticeTree (fun j => g j x) tree - f x| ≤ ε := by
  obtain ⟨tree, htree⟩ := ovchinnikov_zero_slab_exact_of_continuousSelection hD hne hsel
  exact ⟨tree, fun x hx => by rw [htree x hx]; exact hε x hx⟩

/-- A function agreeing with continuous affine maps on finitely many closed sets covering `D`
is continuous on `D`. -/
theorem continuousOn_of_closed_affine_cover {ι : Type*} [Finite ι]
    (C : ι → Set E) (hC : ∀ k, IsClosed (C k)) (A : ι → E →ᴬ[ℝ] ℝ)
    {D : Set E} (hcov : D ⊆ ⋃ k, C k)
    {f : E → ℝ} (haff : ∀ k, ∀ x ∈ D, x ∈ C k → f x = A k x) :
    ContinuousOn f D := by
  intro x hx
  rw [ContinuousWithinAt, tendsto_nhds]
  intro U hU hfx
  have h1 : ∀ᶠ y in 𝓝 x, ∀ k, x ∈ C k → A k y ∈ U := by
    refine Filter.eventually_all.2 fun k => ?_
    by_cases hk : x ∈ C k
    · have hAk : A k x ∈ U := by rw [← haff k x hx hk]; exact hfx
      exact Filter.mem_of_superset
        ((A k).continuous.continuousAt.preimage_mem_nhds (hU.mem_nhds hAk)) fun y hy _ => hy
    · exact Filter.Eventually.of_forall fun y h => absurd h hk
  have h2 : ∀ᶠ y in 𝓝 x, ∀ k, x ∉ C k → y ∉ C k := by
    refine Filter.eventually_all.2 fun k => ?_
    by_cases hk : x ∈ C k
    · exact Filter.Eventually.of_forall fun y h => absurd hk h
    · exact Filter.mem_of_superset ((hC k).isOpen_compl.mem_nhds hk) fun y hy _ => hy
  have h3 : ∀ᶠ y in 𝓝[D] x, y ∈ D := self_mem_nhdsWithin
  filter_upwards [nhdsWithin_le_nhds h1, nhdsWithin_le_nhds h2, h3] with y hy1 hy2 hy3
  obtain ⟨k, hk⟩ := Set.mem_iUnion.1 (hcov hy3)
  have hxk : x ∈ C k := by
    by_contra hxk
    exact hy2 k hxk hk
  show f y ∈ U
  rw [haff k y hy3 hk]
  exact hy1 k hxk

theorem isContinuousAffineSelection_of_closed_affine_cover {ι : Type*} [Finite ι]
    (C : ι → Set E) (hC : ∀ k, IsClosed (C k)) (A : ι → E →ᴬ[ℝ] ℝ)
    {D : Set E} (hcov : D ⊆ ⋃ k, C k)
    {f : E → ℝ} (haff : ∀ k, ∀ x ∈ D, x ∈ C k → f x = A k x) :
    IsContinuousAffineSelection D f A := by
  refine ⟨continuousOn_of_closed_affine_cover C hC A hcov haff, fun x hx => ?_⟩
  obtain ⟨k, hk⟩ := Set.mem_iUnion.1 (hcov hx)
  exact ⟨k, haff k x hx hk⟩

/-- Closed-cover pure-ReLU lattice tree realization without assuming continuity upfront. -/
theorem exists_reluLatticeTree_of_closed_affine_cover {ι : Type*} [Fintype ι]
    (C : ι → Set E) (hC : ∀ k, IsClosed (C k)) (A : ι → E →ᴬ[ℝ] ℝ)
    {D : Set E} (hD : Convex ℝ D) (hne : D.Nonempty) (hcov : D ⊆ ⋃ k, C k)
    {f : E → ℝ} (haff : ∀ k, ∀ x ∈ D, x ∈ C k → f x = A k x) :
    ∃ tree : LatticeTree ι, ∀ x ∈ D, evalReLULatticeTree (fun k => A k x) tree = f x :=
  ovchinnikov_zero_slab_exact_of_continuousSelection hD hne
    (isContinuousAffineSelection_of_closed_affine_cover C hC A hcov haff)

end Selection

section SignCellsAndOpenChambers

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Closed sign cells are closed. -/
theorem isClosed_closedSignCell {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) (σ : Fin m → Bool) :
    IsClosed (ClosedSignCell w b σ) := by
  have hEq : ClosedSignCell w b σ = ⋂ i, {x : E | if σ i then 0 ≤ inner ℝ (w i) x + b i
      else inner ℝ (w i) x + b i ≤ 0} := by
    ext x; simp only [ClosedSignCell, Set.mem_setOf_eq, Set.mem_iInter]
  rw [hEq]
  refine isClosed_iInter fun i => ?_
  have hc : Continuous fun x : E => inner ℝ (w i) x + b i :=
    (continuous_const.inner continuous_id).add continuous_const
  by_cases h : σ i = true
  · simp only [h, ↓reduceIte]; exact isClosed_le continuous_const hc
  · simp only [h, Bool.false_eq_true, ↓reduceIte]; exact isClosed_le hc continuous_const

/-- Every point lies in the closed sign cell of its own sign pattern. -/
theorem mem_closedSignCell_signs {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) (x : E) :
    x ∈ ClosedSignCell w b (fun i => decide (0 ≤ inner ℝ (w i) x + b i)) := by
  simp only [ClosedSignCell, Set.mem_setOf_eq]
  intro i
  by_cases h : 0 ≤ inner ℝ (w i) x + b i
  · simp [h]
  · simp only [h, decide_false, Bool.false_eq_true, ↓reduceIte]; exact (not_le.mp h).le

/-- Sign-cell form: every function affine on each closed sign cell over a nonempty convex `D`
is computed on `D` by a pure-ReLU lattice tree. -/
theorem exists_reluLatticeTree_of_closedSignCell_affine {m : ℕ} (w : Fin m → E)
    (b : Fin m → ℝ) (A : (Fin m → Bool) → E →ᴬ[ℝ] ℝ) {D : Set E} (hD : Convex ℝ D)
    (hne : D.Nonempty) {f : E → ℝ}
    (haff : ∀ σ, ∀ x ∈ D, x ∈ ClosedSignCell w b σ → f x = A σ x) :
    ∃ tree : LatticeTree (Fin m → Bool), ∀ x ∈ D,
      evalReLULatticeTree (fun σ => A σ x) tree = f x :=
  exists_reluLatticeTree_of_closed_affine_cover (ClosedSignCell w b)
    (isClosed_closedSignCell w b) A hD hne
    (fun x _ => Set.mem_iUnion.2 ⟨_, mem_closedSignCell_signs w b x⟩) haff

/-- The affine functional `x ↦ c + ⟪v, x⟫` as a continuous affine map. -/
def innerAffine (c : ℝ) (v : E) : E →ᴬ[ℝ] ℝ :=
  ContinuousAffineMap.const ℝ E c + (innerSL ℝ v).toContinuousAffineMap

theorem innerAffine_apply (c : ℝ) (v x : E) : innerAffine c v x = c + inner ℝ v x := by
  simp [innerAffine]

/-- Every one-hidden-layer network `relu1Layer c u a b w` equals on all of `E` a pure-ReLU
lattice tree (with no skip connection) over its `2^m` chamber pieces. -/
theorem relu1Layer_exists_reluLatticeTree {m : ℕ}
    (c : ℝ) (u : E) (a b : Fin m → ℝ) (w : Fin m → E) :
    ∃ tree : LatticeTree (Fin m → Bool), ∀ x : E,
      evalReLULatticeTree
        (fun σ => relu1LayerEffectiveBias c a b σ + inner ℝ (relu1LayerEffectiveSlope u a w σ) x)
        tree = relu1Layer c u a b w x := by
  obtain ⟨tree, htree⟩ := exists_reluLatticeTree_of_closedSignCell_affine w b
    (fun σ => innerAffine (relu1LayerEffectiveBias c a b σ) (relu1LayerEffectiveSlope u a w σ))
    convex_univ Set.univ_nonempty
    (fun σ x _ hx => by
      rw [innerAffine_apply]
      exact relu1Layer_eq_effective_on_closedSignCell c u a b w σ hx)
  refine ⟨tree, fun x => ?_⟩
  simpa only [innerAffine_apply] using htree x (Set.mem_univ x)

/-- The open sign cell of the arrangement `{⟪w i, x⟫ + b i = 0}` with strict signs `σ`. -/
def OpenSignCell {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) (σ : Fin m → Bool) : Set E :=
  {x : E | ∀ i : Fin m, if σ i then 0 < inner ℝ (w i) x + b i else inner ℝ (w i) x + b i < 0}

theorem ne_zero_of_mem_openSignCell {m : ℕ} {w : Fin m → E} {b : Fin m → ℝ}
    {σ : Fin m → Bool} {x : E} (hx : x ∈ OpenSignCell w b σ) (i : Fin m) :
    inner ℝ (w i) x + b i ≠ 0 := by
  have h := hx i
  cases hσ : σ i
  · simp only [hσ, Bool.false_eq_true, ↓reduceIte] at h; exact h.ne
  · simp only [hσ, ↓reduceIte] at h; exact h.ne'

theorem exists_affine_on_openSignCell_of_mem_chamberwiseAffine {m : ℕ} (w : Fin m → E)
    (b : Fin m → ℝ) {f : E → ℝ}
    (hcw : (fun x : HyperplaneComplement w b => f x.1) ∈ ChamberwiseAffineSubmodule w b)
    (σ : Fin m → Bool) :
    ∃ A : E →ᴬ[ℝ] ℝ, ∀ x ∈ OpenSignCell w b σ, f x = A x := by
  obtain ⟨c, u, hcu⟩ := hcw σ
  refine ⟨innerAffine c u, fun x hx => ?_⟩
  let px : HyperplaneComplement w b := ⟨x, ne_zero_of_mem_openSignCell hx⟩
  have hsig : signProfile w b px = σ := by
    funext i
    have h1 := signProfile_strict_ineq w b px i
    have h2 := hx i
    cases hs : signProfile w b px i <;> cases hσ : σ i <;>
      simp only [hs, hσ, Bool.false_eq_true, ↓reduceIte] at h1 h2 ⊢ <;> linarith
  rw [innerAffine_apply]
  exact hcu px hsig

private lemma dense_ne_hyperplane (v : E) (c : ℝ) (h : v ≠ 0 ∨ c ≠ 0) :
    Dense {x : E | inner ℝ v x + c ≠ 0} := by
  rcases eq_or_ne v 0 with hv | hv
  · have hc : c ≠ 0 := h.resolve_left (not_not.mpr hv)
    have hU : {x : E | inner ℝ v x + c ≠ 0} = Set.univ := by ext x; simp [hv, hc]
    rw [hU]; exact dense_univ
  · rw [← compl_compl {x : E | inner ℝ v x + c ≠ 0}, ← interior_eq_empty_iff_dense_compl,
      Set.eq_empty_iff_forall_notMem]
    intro x hx
    rw [mem_interior_iff_mem_nhds, Metric.mem_nhds_iff] at hx
    obtain ⟨ε, hε, hball⟩ := hx
    have hvpos : 0 < ‖v‖ := norm_pos_iff.mpr hv
    have htpos : 0 < ε / (2 * ‖v‖) := by positivity
    have hmem_x := hball (Metric.mem_ball_self hε)
    have hmem_y : x + (ε / (2 * ‖v‖)) • v ∈ {x : E | inner ℝ v x + c ≠ 0}ᶜ := by
      apply hball
      rw [Metric.mem_ball, dist_eq_norm, add_sub_cancel_left, norm_smul,
        Real.norm_of_nonneg htpos.le]
      have hcalc : ε / (2 * ‖v‖) * ‖v‖ = ε / 2 := by field_simp
      rw [hcalc]; linarith
    simp only [Set.mem_compl_iff, Set.mem_setOf_eq, not_not] at hmem_x hmem_y
    rw [inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq] at hmem_y
    have hzero : ε / (2 * ‖v‖) * ‖v‖ ^ 2 = 0 := by linarith
    have hpos : 0 < ε / (2 * ‖v‖) * ‖v‖ ^ 2 := by positivity
    linarith

/-- The complement of a finite non-degenerate hyperplane arrangement is dense in `E`. -/
theorem dense_hyperplaneComplement {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ)
    (hw : ∀ i, w i ≠ 0 ∨ b i ≠ 0) :
    Dense {x : E | ∀ i, inner ℝ (w i) x + b i ≠ 0} := by
  have key : ∀ s : Finset (Fin m),
      Dense (⋂ i ∈ s, {x : E | inner ℝ (w i) x + b i ≠ 0}) := by
    intro s
    induction s using Finset.induction_on with
    | empty => simp [dense_univ]
    | insert a s _ ih =>
      rw [Finset.set_biInter_insert]
      exact (dense_ne_hyperplane (w a) (b a) (hw a)).inter_of_isOpen_left ih
        (isOpen_ne_fun ((continuous_const.inner continuous_id).add continuous_const)
          continuous_const)
  have h := key Finset.univ
  convert h using 1
  ext x; simp

/-- **Open-Chamber Continuous Compilation:**
Every continuous `f : E → ℝ` whose restriction to `HyperplaneComplement w b` lies in
`ChamberwiseAffineSubmodule w b` (with no degenerate hyperplane) is computed on all of `E`
by a pure-ReLU lattice tree over continuous affine maps matching `f` on every open sign cell. -/
theorem exists_reluLatticeTree_of_continuous_chamberwiseAffine {m : ℕ} (w : Fin m → E)
    (b : Fin m → ℝ) (hw : ∀ i, w i ≠ 0 ∨ b i ≠ 0) {f : E → ℝ} (hf : Continuous f)
    (hcw : (fun x : HyperplaneComplement w b => f x.1) ∈ ChamberwiseAffineSubmodule w b) :
    ∃ (A : (Fin m → Bool) → E →ᴬ[ℝ] ℝ) (tree : LatticeTree (Fin m → Bool)),
      (∀ σ, ∀ x ∈ OpenSignCell w b σ, f x = A σ x) ∧
      ∀ x : E, evalReLULatticeTree (fun σ => A σ x) tree = f x := by
  choose A hA using exists_affine_on_openSignCell_of_mem_chamberwiseAffine w b hcw
  have hclosure : ∀ σ, ∀ x ∈ closure (OpenSignCell w b σ), f x = A σ x := fun σ =>
    Set.EqOn.closure (hA σ) hf (A σ).continuous
  have hcov : (Set.univ : Set E) ⊆ ⋃ σ, closure (OpenSignCell w b σ) := by
    intro x _
    rw [← closure_iUnion_of_finite]
    have hsub : {x : E | ∀ i, inner ℝ (w i) x + b i ≠ 0} ⊆ ⋃ σ, OpenSignCell w b σ := by
      intro y hy
      refine Set.mem_iUnion.2 ⟨fun i => decide (0 < inner ℝ (w i) y + b i), fun i => ?_⟩
      by_cases h : 0 < inner ℝ (w i) y + b i
      · simp [h]
      · simp only [h, decide_false, Bool.false_eq_true, ↓reduceIte]
        exact lt_of_le_of_ne (not_lt.mp h) (hy i)
    exact closure_mono hsub (dense_hyperplaneComplement w b hw x)
  obtain ⟨tree, htree⟩ := exists_reluLatticeTree_of_closed_affine_cover
    (fun σ => closure (OpenSignCell w b σ)) (fun _ => isClosed_closure) A convex_univ
    Set.univ_nonempty hcov (fun σ x _ hx => hclosure σ x hx)
  exact ⟨A, tree, hA, fun x => htree x (Set.mem_univ x)⟩

/-- Non-degeneracy cannot be dropped in `exists_reluLatticeTree_of_continuous_chamberwiseAffine`. -/
theorem degenerate_arrangement_square_not_reluLatticeTree :
    (fun x : HyperplaneComplement (fun _ : Fin 1 => (0 : ℝ)) (fun _ => (0 : ℝ)) => x.1 ^ 2) ∈
        ChamberwiseAffineSubmodule (fun _ : Fin 1 => (0 : ℝ)) (fun _ => (0 : ℝ)) ∧
      ¬ ∃ (A : (Fin 1 → Bool) → ℝ →ᴬ[ℝ] ℝ) (tree : LatticeTree (Fin 1 → Bool)),
        ∀ x : ℝ, evalReLULatticeTree (fun σ => A σ x) tree = x ^ 2 := by
  refine ⟨?_, ?_⟩
  · intro _
    exact ⟨0, 0, fun x _ => (x.2 0 (by simp)).elim⟩
  rintro ⟨A, tree, htree⟩
  have hpick : ∀ x : ℝ, ∃ σ, x ^ 2 = A σ x := fun x => by
    obtain ⟨σ, hσ⟩ := evalExactLattice_exists_leaf (fun σ => A σ x) tree
    exact ⟨σ, by rw [← htree x, evalReLULatticeTree_eq_exactLattice, hσ]⟩
  choose s hs using hpick
  have haff : ∀ σ (x : ℝ), A σ x = A σ 0 + (A σ 1 - A σ 0) * x := by
    intro σ x
    have h := (A σ).apply_lineMap (0 : ℝ) 1 x
    rw [AffineMap.lineMap_apply_ring', AffineMap.lineMap_apply_ring'] at h
    simp only [sub_zero, mul_one, add_zero] at h
    rw [h]; ring
  have hcard : Fintype.card (Fin 1 → Bool) * 2 < Fintype.card (Fin 5) := by simp
  obtain ⟨y, hy⟩ := Fintype.exists_lt_card_fiber_of_mul_lt_card
    (f := fun k : Fin 5 => s ((k : ℕ) : ℝ)) hcard
  obtain ⟨a, ha, b, hb, c, hc, hab, hac, hbc⟩ := Finset.two_lt_card.1 hy
  simp only [Finset.mem_filter, Finset.mem_univ, true_and] at ha hb hc
  have hroot : ∀ k : Fin 5, s ((k : ℕ) : ℝ) = y →
      ((k : ℕ) : ℝ) ^ 2 = A y 0 + (A y 1 - A y 0) * ((k : ℕ) : ℝ) := by
    intro k hk
    rw [hs ((k : ℕ) : ℝ), hk, haff y ((k : ℕ) : ℝ)]
  have hinj : ∀ k l : Fin 5, k ≠ l → ((k : ℕ) : ℝ) ≠ ((l : ℕ) : ℝ) := fun k l hkl h =>
    hkl (Fin.ext (by exact_mod_cast h))
  have ra := hroot a ha
  have rb := hroot b hb
  have rc := hroot c hc
  have h1 : (((a : ℕ) : ℝ) - ((b : ℕ) : ℝ)) *
      (((a : ℕ) : ℝ) + ((b : ℕ) : ℝ) - (A y 1 - A y 0)) = 0 := by
    linear_combination ra - rb
  have h2 : (((a : ℕ) : ℝ) - ((c : ℕ) : ℝ)) *
      (((a : ℕ) : ℝ) + ((c : ℕ) : ℝ) - (A y 1 - A y 0)) = 0 := by
    linear_combination ra - rc
  rcases mul_eq_zero.1 h1 with h1 | h1
  · exact hinj a b hab (sub_eq_zero.1 h1)
  rcases mul_eq_zero.1 h2 with h2 | h2
  · exact hinj a c hac (sub_eq_zero.1 h2)
  exact hinj b c hbc (by linarith)

end SignCellsAndOpenChambers

section BoundaryWitnesses

/-- Convexity cannot be dropped in `isContinuousAffineSelection_iff_exists_reluLatticeTree`. -/
theorem nonconvex_selection_not_reluLatticeTree :
    ¬ Convex ℝ ({0, 2} : Set ℝ) ∧
    IsContinuousAffineSelection ({0, 2} : Set ℝ) (fun x : ℝ => x / 2)
      (![ContinuousAffineMap.const ℝ ℝ (0 : ℝ), ContinuousAffineMap.const ℝ ℝ (1 : ℝ)] :
        Fin 2 → ℝ →ᴬ[ℝ] ℝ) ∧
    ¬ ∃ tree : LatticeTree (Fin 2), ∀ x ∈ ({0, 2} : Set ℝ),
      evalReLULatticeTree (fun j => (![ContinuousAffineMap.const ℝ ℝ (0 : ℝ),
        ContinuousAffineMap.const ℝ ℝ (1 : ℝ)] : Fin 2 → ℝ →ᴬ[ℝ] ℝ) j x) tree = x / 2 := by
  refine ⟨fun hconv => ?_, ⟨(continuous_id.div_const 2).continuousOn, fun x hx => ?_⟩, ?_⟩
  · have h := hconv (by simp : (0 : ℝ) ∈ ({0, 2} : Set ℝ)) (by simp : (2 : ℝ) ∈ ({0, 2} : Set ℝ))
      (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num)
    norm_num at h
  · rcases hx with rfl | rfl
    · exact ⟨0, by simp⟩
    · exact ⟨1, by norm_num⟩
  · rintro ⟨tree, htree⟩
    have hconst : (fun j => (![ContinuousAffineMap.const ℝ ℝ (0 : ℝ),
        ContinuousAffineMap.const ℝ ℝ (1 : ℝ)] : Fin 2 → ℝ →ᴬ[ℝ] ℝ) j (0 : ℝ)) =
        (fun j => (![ContinuousAffineMap.const ℝ ℝ (0 : ℝ),
        ContinuousAffineMap.const ℝ ℝ (1 : ℝ)] : Fin 2 → ℝ →ᴬ[ℝ] ℝ) j (2 : ℝ)) := by
      funext j; fin_cases j <;> simp
    have h0 := htree 0 (by simp)
    have h2 := htree 2 (by simp)
    rw [hconst] at h0
    rw [h0] at h2
    norm_num at h2

/-- Continuity cannot be dropped in `isContinuousAffineSelection_iff_exists_reluLatticeTree`. -/
theorem step_selection_not_reluLatticeTree :
    (∀ x ∈ (Set.univ : Set ℝ), ∃ j, (if 0 ≤ x then (1 : ℝ) else 0) =
      (![ContinuousAffineMap.const ℝ ℝ (0 : ℝ), ContinuousAffineMap.const ℝ ℝ (1 : ℝ)] :
        Fin 2 → ℝ →ᴬ[ℝ] ℝ) j x) ∧
    ¬ ContinuousOn (fun x : ℝ => if 0 ≤ x then (1 : ℝ) else 0) Set.univ ∧
    ¬ ∃ tree : LatticeTree (Fin 2), ∀ x ∈ (Set.univ : Set ℝ),
      evalReLULatticeTree (fun j => (![ContinuousAffineMap.const ℝ ℝ (0 : ℝ),
        ContinuousAffineMap.const ℝ ℝ (1 : ℝ)] : Fin 2 → ℝ →ᴬ[ℝ] ℝ) j x) tree =
        if 0 ≤ x then 1 else 0 := by
  refine ⟨fun x _ => ?_, fun hcont => ?_, ?_⟩
  · by_cases hx : 0 ≤ x
    · exact ⟨1, by simp [hx]⟩
    · exact ⟨0, by simp [hx]⟩
  · have hc : Continuous (fun x : ℝ => if 0 ≤ x then (1 : ℝ) else 0) :=
      continuousOn_univ.mp hcont
    have hhalf : (1 / 2 : ℝ) ∈ Set.Icc ((fun x : ℝ => if 0 ≤ x then (1 : ℝ) else 0) (-1))
        ((fun x : ℝ => if 0 ≤ x then (1 : ℝ) else 0) 0) := by norm_num
    obtain ⟨y, hy⟩ := intermediate_value_univ (-1 : ℝ) 0 hc hhalf
    simp only at hy
    split_ifs at hy <;> norm_num at hy
  · rintro ⟨tree, htree⟩
    have hconst : (fun j => (![ContinuousAffineMap.const ℝ ℝ (0 : ℝ),
        ContinuousAffineMap.const ℝ ℝ (1 : ℝ)] : Fin 2 → ℝ →ᴬ[ℝ] ℝ) j (-1 : ℝ)) =
        (fun j => (![ContinuousAffineMap.const ℝ ℝ (0 : ℝ),
        ContinuousAffineMap.const ℝ ℝ (1 : ℝ)] : Fin 2 → ℝ →ᴬ[ℝ] ℝ) j (0 : ℝ)) := by
      funext j; fin_cases j <;> simp
    have hm := htree (-1) (Set.mem_univ _)
    have h0 := htree 0 (Set.mem_univ _)
    rw [hconst, h0] at hm
    norm_num at hm

/-- Both levels of the max-min form are indispensable: `max 0 (min x 1)` is a continuous
selection of `0`, `x`, and `1` on `ℝ`, and is neither a finite max nor a finite min of affine maps. -/
theorem clamp_not_maxAffine_not_minAffine :
    IsContinuousAffineSelection (Set.univ : Set ℝ) (fun x : ℝ => max 0 (min x 1))
      ![ContinuousAffineMap.const ℝ ℝ (0 : ℝ), ContinuousAffineMap.id ℝ ℝ,
        ContinuousAffineMap.const ℝ ℝ (1 : ℝ)] ∧
    (¬ ∃ (m : ℕ) (a b : Fin (m + 1) → ℝ), ∀ x : ℝ, max 0 (min x 1) =
      (Finset.univ : Finset (Fin (m + 1))).sup' Finset.univ_nonempty (fun i => a i * x + b i)) ∧
    (¬ ∃ (m : ℕ) (a b : Fin (m + 1) → ℝ), ∀ x : ℝ, max 0 (min x 1) =
      (Finset.univ : Finset (Fin (m + 1))).inf' Finset.univ_nonempty (fun i => a i * x + b i)) := by
  refine ⟨⟨(continuous_const.max (continuous_id.min continuous_const)).continuousOn,
    fun x _ => ?_⟩, ?_, ?_⟩
  · rcases le_total x 0 with hx | hx
    · exact ⟨0, by
        show max 0 (min x 1) = _
        rw [min_eq_left (by linarith), max_eq_left hx]; simp⟩
    · rcases le_total x 1 with hx1 | hx1
      · exact ⟨1, by
          show max 0 (min x 1) = _
          rw [min_eq_left hx1, max_eq_right hx]; simp⟩
      · exact ⟨2, by
          show max 0 (min x 1) = _
          rw [min_eq_right hx1, max_eq_right zero_le_one]; simp⟩
  · rintro ⟨m, a, b, h⟩
    obtain ⟨i, -, hi⟩ :=
      Finset.exists_mem_eq_sup' Finset.univ_nonempty (fun i => a i * (1 : ℝ) + b i)
    have h1 := h 1
    rw [hi] at h1
    have hle : ∀ x : ℝ, a i * x + b i ≤ max 0 (min x 1) := fun x => by
      rw [h x]
      exact Finset.le_sup' (fun i => a i * x + b i) (Finset.mem_univ i)
    have h0 := hle 0
    have h2 := hle 2
    norm_num at h1 h0 h2
    linarith
  · rintro ⟨m, a, b, h⟩
    obtain ⟨i, -, hi⟩ :=
      Finset.exists_mem_eq_inf' Finset.univ_nonempty (fun i => a i * (0 : ℝ) + b i)
    have h0 := h 0
    rw [hi] at h0
    have hge : ∀ x : ℝ, max 0 (min x 1) ≤ a i * x + b i := fun x => by
      rw [h x]
      exact Finset.inf'_le (fun i => a i * x + b i) (Finset.mem_univ i)
    have hm1 := hge (-1)
    have hp1 := hge 1
    norm_num at h0 hm1 hp1
    linarith

end BoundaryWitnesses

end OvchinnikovContinuousSelection

end

end StandaloneProofs.SheafDescentAndTopology.OvchinnikovMaxMinAndTropicalPiecewiseLinearCompiler
