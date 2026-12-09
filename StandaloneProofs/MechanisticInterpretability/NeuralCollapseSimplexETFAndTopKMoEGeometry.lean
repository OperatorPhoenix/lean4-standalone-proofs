import Mathlib

/-!
# Neural Collapse Simplex ETF Optimality, Conservation-Indexed InfoNCE & Top-`k` MoE Router Geometry

Self-contained, `0 sorry` Lean 4 formalization of the exact Euclidean geometry uniting:
1. **Part I — Top-`k` Router Polytope & Zero-Slack Wall-Distance Ball:**
   Hypersimplex normal-fan characterization (`mem_topKCone_iff_hypersimplex_normal`), convexity,
   positive-cone invariance, pairwise disjointness, openness, and zero-slack open/closed Euclidean
   wall-distance `iff` ball theorems (`topk_ball_iff`, `topk_metric_ball_iff`, `topk_closed_ball_iff`,
   `topk_metric_closedBall_iff`) with constructive adversarial boundary and strict-flip witnesses.
2. **Part II — Exact Router-Mask Gauge Group `(ℝ_{>0} × O(V)) ⋉ V`:**
   Full semidirect-product gauge group `RouterGauge V` acting simultaneously on router weights and
   inputs, preserving both strict Top-`k` cones and exact Euclidean wall-distance radii
   (`RouterGauge.mem_topKCone_iff`, `RouterGauge.topKRadius_eq`), plus finite-dimensional orthogonal
   matrix corollaries.
3. **Part III — Batch Load-Bias Convex Polyhedron, Cycle Infeasibility & Farkas Duality:**
   Convexity and uniform-shift invariance of `BatchBiasPolyhedron`, telescoping directed-cycle and
   two-token-inversion impossibility theorems, and general Farkas circulation certificates
   (`farkas_rect`, `batchBiasPolyhedron_empty_of_farkas_circulation`,
   `batchBiasPolyhedron_empty_of_cycle_via_farkas`).
4. **Part IV — Regime-Switched Top-`k` MoE Input-Bridge & Shared-Expert Jump Invariance:**
   Tie-breaker-independent `NoGateOn` open-ball `iff` (`topk_selector_noGateOn_ball_iff`), exact
   shared-expert jump invariance `iff` (`topk_shared_expert_jump_invariant_iff_card_eq`), matched-swap
   jump bounds (`topk_matched_swap_jump_le`), regime-switched input-bridge composition bounds
   (`moe_regime_switched_input_bridge_jump_budget`, `moe_regime_switched_input_bridge_interior`), and
   constructive variable-cardinality and boundary tie-breaker separation witnesses.
5. **Part V — Tropical Softmax–Top-`k` Bridge & Intrinsic Temperature Scaling:**
   Exact LogSumExp–Max and hypersimplex `powersetCard k` tropical sandwiches and `β → ∞` limits,
   multiplicity-tight Top-1 `ℓ₁` and general Top-`k` mass concentration bounds with exact tie
   attainment, certified finite-`β` uniform-ball convergence on `Metric.closedBall x r`, and exact
   linear temperature scaling of doubly-centered log-attention and 2×2 4-cycles
   (`intrinsicInteraction_temp_eq_smul_logits`, `fourCorner_log_rowSoftmaxTemp_eq`).
6. **Part VI — Neural Collapse (`NC1–NC4`) Simplex ETF Geometry & Maximum Certified `topKRadius`:**
   Coherence/pairwise-distance optimality and complete `iff` characterizations of `IsSimplexETF`,
   Welch-bound bridge (`simplex_etf_matches_welchSq`), explicit `canonicalSimplexETF` realization,
   `NC3 ⇒ NC4` three-way equivalence (`StrictGreedyCell = TopKCone = NearestClassCenter`), unique
   global maximality of `worstClassRadius` (`nc_worstClassRadius_eq_iff_simplexETF`), zero-slack
   certified open-ball `iff`s, `NC1`–`NC3` classification (`nc1_nc2_nc3_collapsed_classified`), and
   explicit adversarial flip witnesses for every non-Simplex-ETF unit classifier
   (`nc_non_simplexETF_adversarial_flip`).
7. **Part VII — Conservation-Indexed InfoNCE / Neural-Collapse Continuum & Pre-RMSNorm Sink Removal:**
   Exact variance-dispersion split and conservation index `η = ‖unifMean v‖² ∈ [0, 1]`, strictly
   monotone conservation-indexed InfoNCE lower bound and equiangularity `iff`
   (`infonce_conservation_lower_bound`, `infonce_conservation_eq_iff`), nonnegative-orthant
   orthonormal minimizer `iff` (`infonce_nonneg_orthant_min_iff_orthonormal`), conservation-indexed
   certified radius ceiling `α √(1 - η) simplexRadius K`, Pre-RMSNorm common-mode sink removal margin
   amplification (`conserved_mean_sink_removal_prototype_gain`), and explicit continuum realization
   `conservedSimplexETF K η` for every `K ≥ 2` and `η ∈ [0, 1]`.
8. **Part VIII — Shared-Base + Delta-Slot MoE Upcycling & Softmax Router Margin Warranty:**
   Exact zero-error Shared-Base + Dormant-Slot SwiGLU MoE factorization
   (`dormant_slot_moe_upcycling_shared_base_exact`), general dense-diff simplex approximation bound
   (`general_diff_moe_shared_base_approximation_bound`), sequence-length-independent softmax
   perturbation bound (`attention_simplex_logit_perturbation_tv_bound`), and certified Top-`k`
   softmax router logit-perturbation margin warranty
   (`topk_softmax_router_perturbation_margin_warranty`).

## Prior Art & Attribution
- **Neural Collapse (`NC1–NC4`) Simplex ETF Geometry & Conservation-Indexed InfoNCE Continuum**
  *(Provenance: `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`)*:
  - **Vardan Papyan, X. Y. Han & David L. Donoho**, "Prevalence of neural collapse during the
    terminal phase of deep learning training," *Proceedings of the National Academy of Sciences
    (PNAS)* 117(40):24652–24663, 2020 (`NC1–NC4` phenomenology and Simplex Equiangular Tight Frame
    geometry).
  - **Tongzhou Wang & Phillip Isola**, "Understanding Contrastive Representation Learning through
    Alignment and Uniformity on the Hypersphere," *ICML 2020* (hyperspherical uniformity and InfoNCE
    lower bounds).
  - **Lloyd R. Welch**, "Lower bounds on the maximum cross correlation of signals," *IEEE
    Transactions on Information Theory* 20(3):397–399, 1974 (Welch coherence floor matching Simplex
    ETF coherence in the `(K - 1)`-dimensional centered subspace).
  - *Exact sharpening contributed here:* proves in arbitrary real inner-product spaces that
    `IsSimplexETF` is the unique global maximizer of worst-class certified Euclidean robustness radius
    `topKRadius` with an explicit strictly smaller adversarial flip witness for every non-ETF unit
    classifier, and unifies Simplex ETF (`η = 0`), nonnegative-orthant orthonormal (`η = 1/K`), and
    full collapse (`η = 1`) into a single strictly monotone conservation-indexed InfoNCE and radius
    continuum with exact equiangularity `iff` characterizations and Pre-RMSNorm sink-removal gain.
- **Top-`k` Router Polytope, Tropical Softmax–Top-`k` Convergence & Shared-Base Delta-Slot MoE
  Upcycling**
  *(Provenance: `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge`)*:
  - **Gyula (Julius) Farkas**, "Theorie der einfachen Ungleichungen," *Journal für die reine und
    angewandte Mathematik (Crelle)* 124:1–27, 1902 (Farkas duality for batch load-bias
    infeasibility).
  - **Guido Montúfar, Razvan Pascanu, Kyunghyun Cho & Yoshua Bengio**, "On the Number of Linear
    Regions of Deep Neural Networks," *NeurIPS 2014* (polyhedral linear-region geometry).
  - **Liwen Zhang, Gregory Naitzat & Lek-Heng Lim**, "Tropical Geometry of Deep Neural Networks,"
    *ICML 2018* (tropical LogSumExp / piecewise-linear geometry).
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020 (`SwiGLU` gated MLP
    expert formulation).
  - *Exact contribution here:* zero-slack open- and closed-ball membership `iff` for strict Top-`k`
    routing cones, exact router-mask gauge group `(ℝ_{>0} × O(V)) ⋉ V`, Farkas circulation
    infeasibility for batch load-balancing biases, tie-breaker-independent `NoGateOn` ball `iff` and
    shared-expert jump invariance for regime-switched MoE bridges, uniform-ball tropical convergence
    of temperature-scaled softmax onto Top-`k` cones, and exact zero-error Shared-Base + Dormant-Slot
    MoE factorization for arbitrary affine/simplex routers (`∑_e α_e = 1`).

## Scope & Non-Claims
- **Static geometry vs. training dynamics (`NC1–NC4` & InfoNCE):** Parts VI–VII prove exact static
  geometric optimality of unconstrained unit-norm class prototypes and classifier rows in arbitrary
  real inner-product spaces; they do **not** formalize gradient-flow or SGD training dynamics proving
  that neural network training converges to `NC1` collapse or a Simplex ETF.
- **Open-ball vs. closed-ball tie-breaking (`RegimeSwitchedMoEInputBridge`):** Tie-breaker-independent
  gate freedom (`topk_selector_noGateOn_ball_iff`) holds on the **open** Euclidean ball
  `Metric.ball x r`; on `Metric.closedBall x r` at exact boundary radius `r = topKRadius`, gate
  freedom depends on the boundary tie-breaking rule (explicitly witnessed by
  `admitPrefer0_noGateOn_closedBall_at_radius` vs. `admitPrefer1_not_noGateOn_closedBall_at_radius`).
- **Dormant-slot exactness vs. dense fine-tuning (`SharedBaseDeltaSlotMoEUpcycling`):**
  `dormant_slot_moe_upcycling_shared_base_exact` requires specialist experts to agree with the shared
  base trunk identically on all indices outside `S_exp`; dense fine-tunes that modify shared slots are
  governed instead by the approximate simplex bound `general_diff_moe_shared_base_approximation_bound`.
- **Perturbation envelopes:** `attention_simplex_logit_perturbation_tv_bound` and
  `topk_softmax_router_perturbation_margin_warranty` assume explicit entrywise logit perturbation
  bounds `|z'_s - z_s| ≤ ε_r` and bounded expert norms `‖ΔF_s‖ ≤ M_Δ`; upstream layer-to-logit
  Lipschitz propagation is supplied as an explicit hypothesis by the caller.
- **Batch load-bias duality:** `batchBiasPolyhedron_empty_of_farkas_circulation` certifies
  infeasibility given an explicit nonnegative dual circulation `lam`; finding such a dual ray is
  performed externally.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.NeuralCollapseSimplexETFAndTopKMoEGeometry

open scoped BigOperators Matrix
open Finset

/-! ## Part I — Top-`k` Router Polytope: Hypersimplex Normal-Fan Cone & Zero-Slack Wall-Distance Ball -/

section TopKCone

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
variable {ι : Type*}

/-- Strict Top-`k` routing region for router rows `W : ι → V` and active expert set `S`:
every selected expert `i ∈ S` strictly outscores every unselected expert `j ∉ S`. -/
def TopKCone (W : ι → V) (S : Finset ι) : Set V :=
  {x : V | ∀ i ∈ S, ∀ j ∉ S, 0 < inner ℝ (W i - W j) x}

theorem mem_topKCone_iff (W : ι → V) (S : Finset ι) (x : V) :
    x ∈ TopKCone W S ↔ ∀ i ∈ S, ∀ j ∉ S, 0 < inner ℝ (W i - W j) x :=
  Iff.rfl

/-- Strict Top-`k` cone membership expressed directly in terms of pairwise expert logits. -/
theorem mem_topKCone_iff_logit_lt (W : ι → V) (S : Finset ι) (x : V) :
    x ∈ TopKCone W S ↔ ∀ i ∈ S, ∀ j ∉ S, inner ℝ (W j) x < inner ℝ (W i) x := by
  constructor <;> intro h i hi j hj
  · have hpos := h i hi j hj; rw [inner_sub_left] at hpos; linarith
  · rw [inner_sub_left]; linarith [h i hi j hj]

/-- **Hypersimplex Normal-Fan Characterization:** `x ∈ TopKCone W S` if and only if the vertex
`1_S` of the hypersimplex `Δ(|S|, ι)` strictly maximizes the total selected logit `∑_{i ∈ T} ⟨W_i, x⟩`
over all other subsets `T` of the same cardinality `|T| = |S|`. -/
theorem mem_topKCone_iff_hypersimplex_normal [DecidableEq ι] (W : ι → V) (S : Finset ι) (x : V) :
    x ∈ TopKCone W S ↔
      ∀ T : Finset ι, T.card = S.card → T ≠ S →
        ∑ j ∈ T, inner ℝ (W j) x < ∑ i ∈ S, inner ℝ (W i) x := by
  rw [mem_topKCone_iff_logit_lt]
  constructor
  · intro hx T hcard hne
    have hST_ne : (S \ T).Nonempty := by
      by_contra h
      rw [Finset.not_nonempty_iff_eq_empty, Finset.sdiff_eq_empty_iff_subset] at h
      exact hne (Finset.eq_of_subset_of_card_le h hcard.le).symm
    have hS_split := Finset.card_sdiff_add_card_inter S T
    have hT_split := Finset.card_sdiff_add_card_inter T S
    have hcard_diff : (S \ T).card = (T \ S).card := by rw [Finset.inter_comm] at hT_split; omega
    have hTS_ne : (T \ S).Nonempty := Finset.card_pos.mp (hcard_diff ▸ Finset.card_pos.mpr hST_ne)
    let f : ι → ℝ := fun l => inner ℝ (W l) x
    obtain ⟨i₀, hi₀_mem, hi₀_eq⟩ := Finset.exists_mem_eq_inf' hST_ne f
    obtain ⟨j₀, hj₀_mem, hj₀_eq⟩ := Finset.exists_mem_eq_sup' hTS_ne f
    have hji_lt : f j₀ < f i₀ :=
      hx i₀ (Finset.mem_sdiff.mp hi₀_mem).1 j₀ (Finset.mem_sdiff.mp hj₀_mem).2
    have hT_le : ∑ j ∈ T \ S, f j ≤ ((T \ S).card : ℝ) * f j₀ := by
      have h := Finset.sum_le_sum fun j hj => hj₀_eq ▸ Finset.le_sup' f hj
      simpa using h
    have hS_ge : ((S \ T).card : ℝ) * f i₀ ≤ ∑ i ∈ S \ T, f i := by
      have h := Finset.sum_le_sum fun i hi => hi₀_eq ▸ Finset.inf'_le f hi
      simpa using h
    have hmul : ((S \ T).card : ℝ) * f j₀ < ((S \ T).card : ℝ) * f i₀ :=
      mul_lt_mul_of_pos_left hji_lt (Nat.cast_pos.mpr (Finset.card_pos.mpr hST_ne))
    have hsum_S : ∑ i ∈ S, f i = (∑ i ∈ S \ T, f i) + ∑ l ∈ S ∩ T, f l := by
      rw [← Finset.sum_union (Finset.disjoint_sdiff_inter S T), Finset.sdiff_union_inter]
    have hsum_T : ∑ j ∈ T, f j = (∑ j ∈ T \ S, f j) + ∑ l ∈ S ∩ T, f l := by
      rw [Finset.inter_comm S T, ← Finset.sum_union (Finset.disjoint_sdiff_inter T S),
        Finset.sdiff_union_inter]
    rw [← hcard_diff] at hT_le
    change ∑ j ∈ T, f j < ∑ i ∈ S, f i; linarith
  · intro hmax i hi j hj
    let T : Finset ι := insert j (S.erase i)
    have hj_not : j ∉ S.erase i := fun h => hj (Finset.mem_of_mem_erase h)
    have hlt := hmax T
      (by dsimp [T]; rw [Finset.card_insert_of_notMem hj_not, Finset.card_erase_add_one hi])
      (fun hEq => hj (hEq ▸ Finset.mem_insert_self j (S.erase i)))
    have hsum_T : ∑ l ∈ T, inner ℝ (W l) x = inner ℝ (W j) x + ∑ l ∈ S.erase i, inner ℝ (W l) x :=
      Finset.sum_insert hj_not
    have hsum_S : ∑ l ∈ S, inner ℝ (W l) x = inner ℝ (W i) x + ∑ l ∈ S.erase i, inner ℝ (W l) x :=
      (Finset.add_sum_erase S (fun l => inner ℝ (W l) x) hi).symm
    linarith

/-- Every strict Top-`k` routing region is convex. -/
theorem topKCone_convex (W : ι → V) (S : Finset ι) : Convex ℝ (TopKCone W S) := by
  intro x hx y hy a b ha hb hab i hi j hj
  rw [inner_add_right, real_inner_smul_right, real_inner_smul_right]
  have hxij := hx i hi j hj; have hyij := hy i hi j hj
  rcases eq_or_lt_of_le ha with rfl | ha_pos
  · rw [show b = 1 by linarith]; linarith
  · linarith [mul_pos ha_pos hxij, mul_nonneg hb hyij.le]

/-- Positive scaling invariance: `TopKCone W S` is a cone under `ℝ_{>0}`. -/
theorem topKCone_pos_smul_iff (W : ι → V) (S : Finset ι) {α : ℝ} (hα : 0 < α) (x : V) :
    α • x ∈ TopKCone W S ↔ x ∈ TopKCone W S := by
  simp only [TopKCone, Set.mem_setOf_eq, real_inner_smul_right]
  exact ⟨fun h i hi j hj => (mul_pos_iff_of_pos_left hα).mp (h i hi j hj),
    fun h i hi j hj => mul_pos hα (h i hi j hj)⟩

/-- Pairwise disjointness of strict Top-`k` cones across distinct subsets of the same cardinality. -/
theorem topKCone_disjoint [DecidableEq ι] (W : ι → V) {S S' : Finset ι}
    (hcard : S.card = S'.card) (hne : S ≠ S') :
    Disjoint (TopKCone W S) (TopKCone W S') :=
  Set.disjoint_left.mpr fun x hx hx' => by
    have h1 := (mem_topKCone_iff_hypersimplex_normal W S x).mp hx S' hcard.symm hne.symm
    have h2 := (mem_topKCone_iff_hypersimplex_normal W S' x).mp hx' S hcard hne
    linarith

/-- Uniqueness of the strict Top-`k` active subset at any point `x`. -/
theorem topKCone_subset_unique [DecidableEq ι] (W : ι → V) {S S' : Finset ι} {x : V}
    (hx : x ∈ TopKCone W S) (hx' : x ∈ TopKCone W S') (hcard : S.card = S'.card) :
    S = S' :=
  by_contra fun hne => Set.disjoint_left.mp (topKCone_disjoint W hcard hne) hx hx'

/-- Every strict Top-`k` cone over a finite expert set is open in `V`. -/
theorem topKCone_isOpen [Fintype ι] [DecidableEq ι] (W : ι → V) (S : Finset ι) :
    IsOpen (TopKCone W S) := by
  have hEq : TopKCone W S = ⋂ p ∈ (S ×ˢ Sᶜ : Finset (ι × ι)), {x : V | 0 < inner ℝ (W p.1 - W p.2) x} := by
    ext x
    simp only [TopKCone, Set.mem_setOf_eq, Set.mem_iInter, Finset.mem_product, Finset.mem_compl,
      Prod.forall]
    exact ⟨fun h i j ⟨hi, hj⟩ => h i hi j hj, fun h i hi j hj => h i j ⟨hi, hj⟩⟩
  rw [hEq]
  exact (Finset.finite_toSet (S ×ˢ Sᶜ)).isOpen_biInter fun _ _ =>
    isOpen_lt continuous_const (continuous_const.inner continuous_id)

end TopKCone

section WallDistanceBall

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
variable {ι : Type*}

/-- Cross-boundary expert pairs `(i, j)` with `i ∈ S` and `j ∉ S`, indexing the walls of `TopKCone`. -/
def wallPairs [Fintype ι] [DecidableEq ι] (S : Finset ι) : Finset (ι × ι) :=
  S ×ˢ Sᶜ

theorem mem_wallPairs_iff [Fintype ι] [DecidableEq ι] (S : Finset ι) (p : ι × ι) :
    p ∈ wallPairs S ↔ p.1 ∈ S ∧ p.2 ∉ S := by
  simp [wallPairs]

theorem wallPairs_nonempty_iff [Fintype ι] [DecidableEq ι] (S : Finset ι) :
    (wallPairs S).Nonempty ↔ S.Nonempty ∧ Sᶜ.Nonempty :=
  ⟨fun ⟨⟨i, j⟩, hij⟩ => by
      rw [mem_wallPairs_iff] at hij; exact ⟨⟨i, hij.1⟩, ⟨j, Finset.mem_compl.mpr hij.2⟩⟩,
   fun ⟨⟨i, hi⟩, ⟨j, hj⟩⟩ => ⟨(i, j), (mem_wallPairs_iff S (i, j)).mpr ⟨hi, Finset.mem_compl.mp hj⟩⟩⟩

/-- Nontrivial routing cardinality (`0 < |S| < |ι|`) guarantees at least one cross-boundary wall. -/
theorem wallPairs_nonempty_of_card [Fintype ι] [DecidableEq ι] {S : Finset ι}
    (hpos : 0 < S.card) (hlt : S.card < Fintype.card ι) :
    (wallPairs S).Nonempty :=
  (wallPairs_nonempty_iff S).mpr ⟨Finset.card_pos.mp hpos,
    Finset.card_pos.mp (by rw [Finset.card_compl]; omega)⟩

/-- Signed Euclidean distance from `x` to the wall hyperplane `⟨W_{p.1} - W_{p.2}, ·⟩ = 0`. -/
noncomputable def wallDist (W : ι → V) (x : V) (p : ι × ι) : ℝ :=
  inner ℝ (W p.1 - W p.2) x / ‖W p.1 - W p.2‖

/-- Exact Euclidean margin radius `r*(x, S) = min_{i ∈ S, j ∉ S} ⟨W_i - W_j, x⟩ / ‖W_i - W_j‖`. -/
noncomputable def topKRadius [Fintype ι] [DecidableEq ι] (W : ι → V) (S : Finset ι)
    (hwall : (wallPairs S).Nonempty) (x : V) : ℝ :=
  (wallPairs S).inf' hwall (wallDist W x)

/-- Membership in `TopKCone W S` automatically forces every cross-boundary wall normal `W i - W j`
to be nonzero (no separate `W i ≠ W j` hypothesis is needed). -/
theorem wallNormal_ne_zero_of_mem_topKCone {W : ι → V} {S : Finset ι} {x : V}
    (hx : x ∈ TopKCone W S) {i j : ι} (hi : i ∈ S) (hj : j ∉ S) :
    W i - W j ≠ 0 := fun hzero => by
  have hpos := hx i hi j hj; rw [hzero, inner_zero_left] at hpos; exact lt_irrefl 0 hpos

theorem wallNormal_norm_pos_of_mem_topKCone {W : ι → V} {S : Finset ι} {x : V}
    (hx : x ∈ TopKCone W S) {i j : ι} (hi : i ∈ S) (hj : j ∉ S) :
    0 < ‖W i - W j‖ :=
  norm_pos_iff.mpr (wallNormal_ne_zero_of_mem_topKCone hx hi hj)

theorem wallDist_pos_of_mem_topKCone {W : ι → V} {S : Finset ι} {x : V}
    (hx : x ∈ TopKCone W S) {i j : ι} (hi : i ∈ S) (hj : j ∉ S) :
    0 < wallDist W x (i, j) :=
  div_pos (hx i hi j hj) (wallNormal_norm_pos_of_mem_topKCone hx hi hj)

/-- Every interior point `x ∈ TopKCone W S` has strictly positive Euclidean wall-distance radius. -/
theorem topKRadius_pos [Fintype ι] [DecidableEq ι] {W : ι → V} {S : Finset ι}
    (hwall : (wallPairs S).Nonempty) {x : V} (hx : x ∈ TopKCone W S) :
    0 < topKRadius W S hwall x := by
  rw [topKRadius, Finset.lt_inf'_iff]
  intro p hp; rw [mem_wallPairs_iff] at hp
  exact wallDist_pos_of_mem_topKCone hx hp.1 hp.2

/-- Positive homogeneity of the wall-distance radius in the input `x`. -/
theorem topKRadius_pos_smul [Fintype ι] [DecidableEq ι] (W : ι → V) (S : Finset ι)
    (hwall : (wallPairs S).Nonempty) {α : ℝ} (hα : 0 < α) (x : V) :
    topKRadius W S hwall (α • x) = α * topKRadius W S hwall x := by
  have hwd : ∀ p : ι × ι, wallDist W (α • x) p = α * wallDist W x p := fun p => by
    simp only [wallDist, real_inner_smul_right, mul_div_assoc]
  apply le_antisymm
  · obtain ⟨p, hp, hpeq⟩ := Finset.exists_mem_eq_inf' hwall (wallDist W x)
    calc topKRadius W S hwall (α • x)
        ≤ wallDist W (α • x) p := Finset.inf'_le _ hp
      _ = α * topKRadius W S hwall x := by rw [hwd p, ← hpeq]; rfl
  · simp only [topKRadius]; rw [Finset.le_inf'_iff]
    intro p hp; rw [hwd p]
    exact mul_le_mul_of_nonneg_left (Finset.inf'_le (wallDist W x) hp) hα.le

/-- **Sufficiency (Cauchy–Schwarz):** Every perturbation `δ` with `‖δ‖ < r*(x, S)` preserves strict
Top-`k` routing to `S`. -/
theorem mem_topKCone_of_norm_lt_topKRadius [Fintype ι] [DecidableEq ι] {W : ι → V} {S : Finset ι}
    (hwall : (wallPairs S).Nonempty) {x δ : V} (hx : x ∈ TopKCone W S)
    (hδ : ‖δ‖ < topKRadius W S hwall x) :
    x + δ ∈ TopKCone W S := by
  intro i hi j hj
  have hp : (i, j) ∈ wallPairs S := (mem_wallPairs_iff S (i, j)).mpr ⟨hi, hj⟩
  have hnorm : 0 < ‖W i - W j‖ := wallNormal_norm_pos_of_mem_topKCone hx hi hj
  have hlt_wall : ‖δ‖ < inner ℝ (W i - W j) x / ‖W i - W j‖ :=
    lt_of_lt_of_le hδ (Finset.inf'_le (wallDist W x) hp)
  have hmul := (lt_div_iff₀ hnorm).mp hlt_wall
  have hneg : -inner ℝ (W i - W j) δ ≤ ‖W i - W j‖ * ‖δ‖ :=
    le_trans (neg_le_abs _) (abs_real_inner_le_norm (W i - W j) δ)
  rw [inner_add_right]; linarith

/-- Explicit adversarial perturbation stepping distance `r` directly opposite the wall normal
`W_{p.1} - W_{p.2}`. -/
noncomputable def boundaryStep (W : ι → V) (p : ι × ι) (r : ℝ) : V :=
  -(r / ‖W p.1 - W p.2‖) • (W p.1 - W p.2)

theorem norm_boundaryStep {W : ι → V} {p : ι × ι} {r : ℝ} (hr : 0 ≤ r) (hn : W p.1 - W p.2 ≠ 0) :
    ‖boundaryStep W p r‖ = r := by
  have hnpos : 0 < ‖W p.1 - W p.2‖ := norm_pos_iff.mpr hn
  rw [boundaryStep, norm_smul, Real.norm_eq_abs, abs_neg,
    abs_of_nonneg (div_nonneg hr hnpos.le), div_mul_cancel₀ r hnpos.ne']

theorem inner_boundaryStep {W : ι → V} {p : ι × ι} {r : ℝ} (hn : W p.1 - W p.2 ≠ 0) :
    inner ℝ (W p.1 - W p.2) (boundaryStep W p r) = -r * ‖W p.1 - W p.2‖ := by
  have hnpos : 0 < ‖W p.1 - W p.2‖ := norm_pos_iff.mpr hn
  rw [boundaryStep, real_inner_smul_right, real_inner_self_eq_norm_sq]
  field_simp [hnpos.ne']

/-- **Exact Tightness / Adversarial Boundary Witness:** There exists an attaining wall pair
`p* = (i*, j*) ∈ S × Sᶜ` such that `δ* = boundaryStep W p* (r*(x, S))` has exact Euclidean norm
`r*(x, S)`, collapses the `(i*, j*)` margin identically to `0`, and exits `TopKCone W S`. -/
theorem exists_adversarial_boundary_witness [Fintype ι] [DecidableEq ι] {W : ι → V} {S : Finset ι}
    (hwall : (wallPairs S).Nonempty) {x : V} (hx : x ∈ TopKCone W S) :
    ∃ p ∈ wallPairs S,
      ‖boundaryStep W p (topKRadius W S hwall x)‖ = topKRadius W S hwall x ∧
      inner ℝ (W p.1 - W p.2) (x + boundaryStep W p (topKRadius W S hwall x)) = 0 ∧
      x + boundaryStep W p (topKRadius W S hwall x) ∉ TopKCone W S := by
  obtain ⟨p, hp, hpeq⟩ := Finset.exists_mem_eq_inf' hwall (wallDist W x)
  have hp' := (mem_wallPairs_iff S p).mp hp
  have hn := wallNormal_ne_zero_of_mem_topKCone hx hp'.1 hp'.2
  have hnpos : 0 < ‖W p.1 - W p.2‖ := norm_pos_iff.mpr hn
  have hzero : inner ℝ (W p.1 - W p.2) (x + boundaryStep W p (topKRadius W S hwall x)) = 0 := by
    rw [inner_add_right, inner_boundaryStep hn,
      show topKRadius W S hwall x = inner ℝ (W p.1 - W p.2) x / ‖W p.1 - W p.2‖ from hpeq]
    field_simp [hnpos.ne']; ring
  exact ⟨p, hp, norm_boundaryStep (topKRadius_pos hwall hx).le hn, hzero,
    fun hmem => by linarith [hmem p.1 hp'.1 p.2 hp'.2]⟩

/-- **Strict Flip Beyond the Wall-Distance Radius:** For every `r > r*(x, S)`, stepping distance `r`
along the attaining wall normal produces a strict routing inversion `⟨W_{i*} - W_{j*}, x + δ⟩ < 0`. -/
theorem exists_strict_flip_of_gt_topKRadius [Fintype ι] [DecidableEq ι] {W : ι → V} {S : Finset ι}
    (hwall : (wallPairs S).Nonempty) {x : V} (hx : x ∈ TopKCone W S) {r : ℝ}
    (hr : topKRadius W S hwall x < r) :
    ∃ p ∈ wallPairs S,
      ‖boundaryStep W p r‖ = r ∧
      inner ℝ (W p.1 - W p.2) (x + boundaryStep W p r) < 0 ∧
      x + boundaryStep W p r ∉ TopKCone W S := by
  obtain ⟨p, hp, hpeq⟩ := Finset.exists_mem_eq_inf' hwall (wallDist W x)
  have hp' := (mem_wallPairs_iff S p).mp hp
  have hn := wallNormal_ne_zero_of_mem_topKCone hx hp'.1 hp'.2
  have hnpos : 0 < ‖W p.1 - W p.2‖ := norm_pos_iff.mpr hn
  have hneg : inner ℝ (W p.1 - W p.2) (x + boundaryStep W p r) < 0 := by
    rw [inner_add_right, inner_boundaryStep hn]
    have hmul := (div_lt_iff₀ hnpos).mp (hpeq ▸ hr : wallDist W x p < r)
    linarith
  exact ⟨p, hp, norm_boundaryStep (lt_trans (topKRadius_pos hwall hx) hr).le hn, hneg,
    fun hmem => by linarith [hmem p.1 hp'.1 p.2 hp'.2]⟩

/-- **Zero-Slack Euclidean Wall-Distance `iff` Ball (`topk_ball_iff`):** Every open perturbation
`‖δ‖ < r` stays inside `TopKCone W S` if and only if `r ≤ r*(x, S)`. -/
theorem topk_ball_iff [Fintype ι] [DecidableEq ι] {W : ι → V} {S : Finset ι}
    (hwall : (wallPairs S).Nonempty) {x : V} (hx : x ∈ TopKCone W S) (r : ℝ) :
    (∀ δ : V, ‖δ‖ < r → x + δ ∈ TopKCone W S) ↔ r ≤ topKRadius W S hwall x :=
  ⟨fun hall => by_contra fun hnot => by
      obtain ⟨p, _, hnorm, _, hout⟩ := exists_adversarial_boundary_witness hwall hx
      exact hout (hall (boundaryStep W p (topKRadius W S hwall x)) (hnorm.symm ▸ not_le.mp hnot)),
   fun hr δ hδ => mem_topKCone_of_norm_lt_topKRadius hwall hx (lt_of_lt_of_le hδ hr)⟩

/-- Metric open-ball phrasing of `topk_ball_iff`. -/
theorem topk_metric_ball_iff [Fintype ι] [DecidableEq ι] {W : ι → V} {S : Finset ι}
    (hwall : (wallPairs S).Nonempty) {x : V} (hx : x ∈ TopKCone W S) (r : ℝ) :
    Metric.ball x r ⊆ TopKCone W S ↔ r ≤ topKRadius W S hwall x := by
  rw [← topk_ball_iff hwall hx r]
  exact ⟨fun hsub δ hδ => hsub (by simpa [Metric.mem_ball, dist_eq_norm] using hδ),
    fun hall y hy => by
      rw [Metric.mem_ball, dist_eq_norm] at hy
      simpa [add_sub_cancel] using hall (y - x) hy⟩

/-- Closed-ball counterpart: every perturbation `‖δ‖ ≤ r` stays in `TopKCone W S` if and only if
`r < r*(x, S)`. -/
theorem topk_closed_ball_iff [Fintype ι] [DecidableEq ι] {W : ι → V} {S : Finset ι}
    (hwall : (wallPairs S).Nonempty) {x : V} (hx : x ∈ TopKCone W S) (r : ℝ) :
    (∀ δ : V, ‖δ‖ ≤ r → x + δ ∈ TopKCone W S) ↔ r < topKRadius W S hwall x :=
  ⟨fun hall => by_contra fun hnot => by
      obtain ⟨p, _, hnorm, _, hout⟩ := exists_adversarial_boundary_witness hwall hx
      exact hout (hall (boundaryStep W p (topKRadius W S hwall x)) (hnorm.symm ▸ not_lt.mp hnot)),
   fun hr δ hδ => mem_topKCone_of_norm_lt_topKRadius hwall hx (lt_of_le_of_lt hδ hr)⟩

/-- Metric closed-ball phrasing of `topk_closed_ball_iff`. -/
theorem topk_metric_closedBall_iff [Fintype ι] [DecidableEq ι] {W : ι → V} {S : Finset ι}
    (hwall : (wallPairs S).Nonempty) {x : V} (hx : x ∈ TopKCone W S) (r : ℝ) :
    Metric.closedBall x r ⊆ TopKCone W S ↔ r < topKRadius W S hwall x := by
  rw [← topk_closed_ball_iff hwall hx r]
  exact ⟨fun hsub δ hδ => hsub (by simpa [Metric.mem_closedBall, dist_eq_norm] using hδ),
    fun hall y hy => by
      rw [Metric.mem_closedBall, dist_eq_norm] at hy
      simpa [add_sub_cancel] using hall (y - x) hy⟩

end WallDistanceBall

/-! ## Part II — Exact Router-Mask Gauge Group `(ℝ_{>0} × O(V)) ⋉ V` -/

section RouterGaugeGroup

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
variable {ι : Type*}

/-- Positive global scaling of router weights: `W_i ↦ α • W_i`. -/
def scaleRouter (α : ℝ) (W : ι → V) : ι → V :=
  fun i => α • W i

/-- Uniform per-input logit shift across all experts: `W_i ↦ W_i + c` (adds `⟨c, x⟩` to every
expert logit). -/
def shiftRouter (c : V) (W : ι → V) : ι → V :=
  fun i => W i + c

/-- Orthogonal transport of router rows: `W_i ↦ Q (W_i)` for `Q ∈ O(V)`. -/
def rotateRouter (Q : V ≃ₗᵢ[ℝ] V) (W : ι → V) : ι → V :=
  fun i => Q (W i)

theorem topKCone_scaleRouter (W : ι → V) (S : Finset ι) {α : ℝ} (hα : 0 < α) :
    TopKCone (scaleRouter α W) S = TopKCone W S := by
  ext x
  simp only [TopKCone, scaleRouter, Set.mem_setOf_eq, ← smul_sub, real_inner_smul_left]
  exact ⟨fun h i hi j hj => (mul_pos_iff_of_pos_left hα).mp (h i hi j hj),
    fun h i hi j hj => mul_pos hα (h i hi j hj)⟩

theorem wallDist_scaleRouter (W : ι → V) {α : ℝ} (hα : 0 < α) (x : V) (p : ι × ι) :
    wallDist (scaleRouter α W) x p = wallDist W x p := by
  simp only [wallDist, scaleRouter, ← smul_sub, real_inner_smul_left, norm_smul,
    Real.norm_eq_abs, abs_of_pos hα]
  exact mul_div_mul_left _ _ hα.ne'

theorem topKRadius_scaleRouter [Fintype ι] [DecidableEq ι] (W : ι → V) (S : Finset ι)
    (hwall : (wallPairs S).Nonempty) {α : ℝ} (hα : 0 < α) (x : V) :
    topKRadius (scaleRouter α W) S hwall x = topKRadius W S hwall x :=
  Finset.inf'_congr hwall rfl fun p _ => wallDist_scaleRouter W hα x p

theorem topKCone_shiftRouter (W : ι → V) (S : Finset ι) (c : V) :
    TopKCone (shiftRouter c W) S = TopKCone W S := by
  ext x; simp only [TopKCone, shiftRouter, Set.mem_setOf_eq, add_sub_add_right_eq_sub]

theorem wallDist_shiftRouter (W : ι → V) (c x : V) (p : ι × ι) :
    wallDist (shiftRouter c W) x p = wallDist W x p := by
  simp only [wallDist, shiftRouter, add_sub_add_right_eq_sub]

theorem topKRadius_shiftRouter [Fintype ι] [DecidableEq ι] (W : ι → V) (S : Finset ι)
    (hwall : (wallPairs S).Nonempty) (c x : V) :
    topKRadius (shiftRouter c W) S hwall x = topKRadius W S hwall x :=
  Finset.inf'_congr hwall rfl fun p _ => wallDist_shiftRouter W c x p

theorem mem_topKCone_rotateRouter_iff (W : ι → V) (S : Finset ι) (Q : V ≃ₗᵢ[ℝ] V) (x : V) :
    Q x ∈ TopKCone (rotateRouter Q W) S ↔ x ∈ TopKCone W S := by
  simp only [TopKCone, rotateRouter, Set.mem_setOf_eq, ← map_sub, Q.inner_map_map]

theorem topKCone_rotateRouter (W : ι → V) (S : Finset ι) (Q : V ≃ₗᵢ[ℝ] V) :
    TopKCone (rotateRouter Q W) S = Q '' TopKCone W S := by
  ext y
  exact ⟨fun hy => ⟨Q.symm y, by rwa [← mem_topKCone_rotateRouter_iff W S Q (Q.symm y), Q.apply_symm_apply],
      Q.apply_symm_apply y⟩,
    fun ⟨x, hx, hxy⟩ => hxy ▸ (mem_topKCone_rotateRouter_iff W S Q x).mpr hx⟩

theorem wallDist_rotateRouter (W : ι → V) (Q : V ≃ₗᵢ[ℝ] V) (x : V) (p : ι × ι) :
    wallDist (rotateRouter Q W) (Q x) p = wallDist W x p := by
  simp only [wallDist, rotateRouter, ← map_sub, Q.inner_map_map, Q.norm_map]

theorem topKRadius_rotateRouter [Fintype ι] [DecidableEq ι] (W : ι → V) (S : Finset ι)
    (hwall : (wallPairs S).Nonempty) (Q : V ≃ₗᵢ[ℝ] V) (x : V) :
    topKRadius (rotateRouter Q W) S hwall (Q x) = topKRadius W S hwall x :=
  Finset.inf'_congr hwall rfl fun p _ => wallDist_rotateRouter W Q x p

/-- The exact router-mask gauge group `(ℝ_{>0} × O(V)) ⋉ V`: an element `g = (α, c, Q)` acts on
router rows by `W_i ↦ α • Q (W_i) + c` and simultaneously on inputs by `x ↦ Q x`. -/
structure RouterGauge (V : Type*) [NormedAddCommGroup V] [InnerProductSpace ℝ V] where
  scale : ℝ
  scale_pos : 0 < scale
  shift : V
  orth : V ≃ₗᵢ[ℝ] V

namespace RouterGauge

@[ext]
theorem ext {g₁ g₂ : RouterGauge V} (hs : g₁.scale = g₂.scale) (hc : g₁.shift = g₂.shift)
    (ho : g₁.orth = g₂.orth) : g₁ = g₂ := by
  cases g₁; cases g₂; cases hs; cases hc; cases ho; rfl

/-- Gauge action on router rows: `(α, c, Q) · W := fun i => α • Q (W i) + c`. -/
def actW (g : RouterGauge V) (W : ι → V) : ι → V :=
  fun i => g.scale • g.orth (W i) + g.shift

/-- Simultaneous gauge action on inputs: `(α, c, Q) · x := Q x`. -/
def actX (g : RouterGauge V) (x : V) : V :=
  g.orth x

noncomputable instance : Group (RouterGauge V) where
  one := ⟨1, zero_lt_one, 0, LinearIsometryEquiv.refl ℝ V⟩
  mul g₁ g₂ :=
    ⟨g₁.scale * g₂.scale, mul_pos g₁.scale_pos g₂.scale_pos,
      g₁.scale • g₁.orth g₂.shift + g₁.shift, g₂.orth.trans g₁.orth⟩
  inv g :=
    ⟨g.scale⁻¹, inv_pos.mpr g.scale_pos, -(g.scale⁻¹ • g.orth.symm g.shift), g.orth.symm⟩
  mul_assoc g₁ g₂ g₃ := RouterGauge.ext (mul_assoc _ _ _) (by
    change (g₁.scale * g₂.scale) • g₁.orth (g₂.orth g₃.shift) +
        (g₁.scale • g₁.orth g₂.shift + g₁.shift) =
      g₁.scale • g₁.orth (g₂.scale • g₂.orth g₃.shift + g₂.shift) + g₁.shift
    simp only [map_add, map_smul, smul_add, smul_smul, add_assoc]) (by ext _; rfl)
  one_mul g := RouterGauge.ext (one_mul _) (by
    change (1 : ℝ) • (LinearIsometryEquiv.refl ℝ V) g.shift + 0 = g.shift; simp) (by ext _; rfl)
  mul_one g := RouterGauge.ext (mul_one _) (by
    change g.scale • g.orth 0 + g.shift = g.shift; simp) (by ext _; rfl)
  inv_mul_cancel g := RouterGauge.ext (inv_mul_cancel₀ g.scale_pos.ne') (by
    change g.scale⁻¹ • g.orth.symm g.shift + -(g.scale⁻¹ • g.orth.symm g.shift) = 0; simp)
    (by ext v; change g.orth.symm (g.orth v) = v; simp)

theorem actW_one (W : ι → V) : (1 : RouterGauge V).actW W = W := by
  ext i; change (1 : ℝ) • (LinearIsometryEquiv.refl ℝ V) (W i) + 0 = W i; simp

theorem actW_mul (g₁ g₂ : RouterGauge V) (W : ι → V) :
    (g₁ * g₂).actW W = g₁.actW (g₂.actW W) := by
  ext i
  change (g₁.scale * g₂.scale) • g₁.orth (g₂.orth (W i)) +
      (g₁.scale • g₁.orth g₂.shift + g₁.shift) =
    g₁.scale • g₁.orth (g₂.scale • g₂.orth (W i) + g₂.shift) + g₁.shift
  simp only [map_add, map_smul, smul_add, smul_smul, add_assoc]

theorem actX_one (x : V) : (1 : RouterGauge V).actX x = x := rfl

theorem actX_mul (g₁ g₂ : RouterGauge V) (x : V) :
    (g₁ * g₂).actX x = g₁.actX (g₂.actX x) := rfl

theorem actW_eq_comp (g : RouterGauge V) (W : ι → V) :
    g.actW W = shiftRouter g.shift (scaleRouter g.scale (rotateRouter g.orth W)) :=
  rfl

/-- **Full Router Gauge Invariance of Top-`k` Cones:** Simultaneous `(α > 0, shift c, orthogonal Q)`
gauge transport preserves strict Top-`k` routing membership identically. -/
theorem mem_topKCone_iff (g : RouterGauge V) (W : ι → V) (S : Finset ι) (x : V) :
    g.actX x ∈ TopKCone (g.actW W) S ↔ x ∈ TopKCone W S := by
  rw [actW_eq_comp, topKCone_shiftRouter, topKCone_scaleRouter _ _ g.scale_pos,
    actX, mem_topKCone_rotateRouter_iff]

/-- **Full Router Gauge Invariance of the Exact Wall-Distance Radius:** Even the Euclidean margin
ball radius `r*(x, S)` is strictly invariant under the entire gauge group `(α > 0, c, Q)`. -/
theorem topKRadius_eq [Fintype ι] [DecidableEq ι] (g : RouterGauge V) (W : ι → V) (S : Finset ι)
    (hwall : (wallPairs S).Nonempty) (x : V) :
    topKRadius (g.actW W) S hwall (g.actX x) = topKRadius W S hwall x := by
  rw [actW_eq_comp, topKRadius_shiftRouter, topKRadius_scaleRouter _ _ hwall g.scale_pos,
    actX, topKRadius_rotateRouter]

end RouterGauge

/-- Explicit finite-dimensional matrix form of simultaneous orthogonal transport: if `Qᵀ * Q = 1`
(so `Q ∈ O(d)`), then `(W * Qᵀ) *ᵥ (Q *ᵥ x) = W *ᵥ x`, leaving every router logit and Top-`k` cone
identically unchanged. -/
theorem matrix_orthogonal_router_invariant {E d : ℕ} (W : Matrix (Fin E) (Fin d) ℝ)
    (Q : Matrix (Fin d) (Fin d) ℝ) (hQ : Qᵀ * Q = 1) (x : Fin d → ℝ) :
    (W * Qᵀ).mulVec (Q.mulVec x) = W.mulVec x := by
  rw [Matrix.mulVec_mulVec, Matrix.mul_assoc, hQ, Matrix.mul_one]

/-- Companion matrix form `(W * Q) *ᵥ (Qᵀ *ᵥ x) = W *ᵥ x` when `Q * Qᵀ = 1`. -/
theorem matrix_orthogonal_router_invariant_right {E d : ℕ} (W : Matrix (Fin E) (Fin d) ℝ)
    (Q : Matrix (Fin d) (Fin d) ℝ) (hQ : Q * Qᵀ = 1) (x : Fin d → ℝ) :
    (W * Q).mulVec (Qᵀ.mulVec x) = W.mulVec x := by
  rw [Matrix.mulVec_mulVec, Matrix.mul_assoc, hQ, Matrix.mul_one]

end RouterGaugeGroup

/-! ## Part III — Batch Load-Bias Convex Polyhedron, Cycle Infeasibility & Farkas Duality -/

section BatchBiasPolyhedron

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
variable {ι τ : Type*}

/-- Feasible batch load-balancing bias polyhedron: all expert bias vectors `b : ι → ℝ` such that
every token `t : τ` strictly routes to its target expert subset `S t`. -/
def BatchBiasPolyhedron (W : ι → V) (X : τ → V) (S : τ → Finset ι) : Set (ι → ℝ) :=
  {b : ι → ℝ | ∀ t : τ, ∀ i ∈ S t, ∀ j ∉ S t, inner ℝ (W j - W i) (X t) < b i - b j}

/-- Equivalent biased-logit characterization: `⟨W_j, x_t⟩ + b_j < ⟨W_i, x_t⟩ + b_i`. -/
theorem mem_batchBiasPolyhedron_iff_biased_logit_lt (W : ι → V) (X : τ → V) (S : τ → Finset ι)
    (b : ι → ℝ) :
    b ∈ BatchBiasPolyhedron W X S ↔
      ∀ t : τ, ∀ i ∈ S t, ∀ j ∉ S t,
        inner ℝ (W j) (X t) + b j < inner ℝ (W i) (X t) + b i := by
  constructor <;> intro h t i hi j hj
  · have hlt := h t i hi j hj; rw [inner_sub_left] at hlt; linarith
  · rw [inner_sub_left]; linarith [h t i hi j hj]

/-- Equivalent difference-constraint form: `b_j - b_i < ⟨W_i - W_j, x_t⟩`. -/
theorem mem_batchBiasPolyhedron_iff_diff_lt (W : ι → V) (X : τ → V) (S : τ → Finset ι)
    (b : ι → ℝ) :
    b ∈ BatchBiasPolyhedron W X S ↔
      ∀ t : τ, ∀ i ∈ S t, ∀ j ∉ S t,
        b j - b i < inner ℝ (W i - W j) (X t) := by
  constructor <;> intro h t i hi j hj <;>
    (have hlt := h t i hi j hj; rw [inner_sub_left] at hlt ⊢; linarith)

/-- The feasible batch load-balancing bias set is a convex polyhedron. -/
theorem batchBiasPolyhedron_convex (W : ι → V) (X : τ → V) (S : τ → Finset ι) :
    Convex ℝ (BatchBiasPolyhedron W X S) := by
  intro b₁ hb₁ b₂ hb₂ u v hu hv huv t i hi j hj
  have h1 := hb₁ t i hi j hj; have h2 := hb₂ t i hi j hj
  change inner ℝ (W j - W i) (X t) < (u * b₁ i + v * b₂ i) - (u * b₁ j + v * b₂ j)
  have hcomb : u * inner ℝ (W j - W i) (X t) + v * inner ℝ (W j - W i) (X t) =
      inner ℝ (W j - W i) (X t) := by
    rw [← add_mul, huv, one_mul]
  rw [← hcomb]
  rcases eq_or_lt_of_le hu with rfl | hu_pos
  · rw [show v = 1 by linarith]; linarith
  · linarith [mul_lt_mul_of_pos_left h1 hu_pos, mul_le_mul_of_nonneg_left h2.le hv]

/-- Uniform additive shift of all expert biases leaves `BatchBiasPolyhedron` invariant. -/
theorem batchBiasPolyhedron_shift_invariant (W : ι → V) (X : τ → V) (S : τ → Finset ι)
    (b : ι → ℝ) (c : ℝ) :
    (fun i => b i + c) ∈ BatchBiasPolyhedron W X S ↔ b ∈ BatchBiasPolyhedron W X S := by
  simp only [BatchBiasPolyhedron, Set.mem_setOf_eq, add_sub_add_right_eq_sub]

/-- If every token already lies in its target unbiased Top-`k` cone, then `b = 0` is feasible. -/
theorem zero_mem_batchBiasPolyhedron_of_topKCone {W : ι → V} {X : τ → V} {S : τ → Finset ι}
    (h : ∀ t : τ, X t ∈ TopKCone W (S t)) :
    (0 : ι → ℝ) ∈ BatchBiasPolyhedron W X S := by
  rw [mem_batchBiasPolyhedron_iff_diff_lt]
  intro t i hi j hj; simpa using h t i hi j hj

/-- Telescoping identity along any directed cycle `v : Fin (m + 1) → ι` (indices modulo `m + 1`):
`∑_k (b (v (k + 1)) - b (v k)) = 0`. -/
theorem sum_cycle_diff_eq_zero (m : ℕ) (v : Fin (m + 1) → ι) (b : ι → ℝ) :
    ∑ k : Fin (m + 1), (b (v (k + 1)) - b (v k)) = 0 := by
  rw [Finset.sum_sub_distrib]
  have hshift : ∑ k : Fin (m + 1), b (v (k + 1)) = ∑ k : Fin (m + 1), b (v k) :=
    Equiv.sum_comp (Equiv.addRight (1 : Fin (m + 1))) (fun k => b (v k))
  linarith

/-- **Negative/Non-Positive Cycle Infeasibility Certificate (Strict Difference Constraints):**
If a directed cycle of strict constraints `b_{v_{k+1}} - b_{v_k} < c_k` has total capacity
`∑_k c_k ≤ 0`, no feasible potential vector `b : ι → ℝ` exists. -/
theorem strict_diff_cycle_infeasible (m : ℕ) (v : Fin (m + 1) → ι) (c : Fin (m + 1) → ℝ)
    (hsum : ∑ k : Fin (m + 1), c k ≤ 0) :
    ¬ ∃ b : ι → ℝ, ∀ k : Fin (m + 1), b (v (k + 1)) - b (v k) < c k := by
  rintro ⟨b, hb⟩
  have hlt := Finset.sum_lt_sum_of_nonempty Finset.univ_nonempty fun k _ => hb k
  rw [sum_cycle_diff_eq_zero] at hlt; linarith

/-- **Batch Load-Bias Impossibility Theorem:** Any directed cycle of experts `v_0 → v_1 → … → v_m → v_0`
witnessed by batch tokens `t_k` (with `v_k ∈ S(t_k)` and `v_{k+1} ∉ S(t_k)`) whose cumulative
unbiased logit gap is `≤ 0` certifies that NO batch load-balancing bias exists. -/
theorem batchBiasPolyhedron_empty_of_nonpos_cycle (m : ℕ) (W : ι → V) (X : τ → V)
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

/-- **Two-Token Inversion Corollary (`m = 1`):** If token `t₁` selects `i` over `j` while token `t₂`
selects `j` over `i`, yet `⟨W_i - W_j, X t₁ - X t₂⟩ ≤ 0`, then no load-balancing bias exists. -/
theorem batchBiasPolyhedron_empty_of_two_token_inversion (W : ι → V) (X : τ → V)
    (S : τ → Finset ι) {t₁ t₂ : τ} {i j : ι}
    (hi₁ : i ∈ S t₁) (hj₁ : j ∉ S t₁) (hj₂ : j ∈ S t₂) (hi₂ : i ∉ S t₂)
    (hgap : inner ℝ (W i - W j) (X t₁ - X t₂) ≤ 0) :
    BatchBiasPolyhedron W X S = ∅ := by
  let v : Fin 2 → ι := ![i, j]
  let t : Fin 2 → τ := ![t₁, t₂]
  refine batchBiasPolyhedron_empty_of_nonpos_cycle 1 W X S v t
    (fun k => by fin_cases k <;> simp [v, t, hi₁, hj₂])
    (fun k => by fin_cases k <;> simp [v, t, hj₁, hi₂]) ?_
  rw [Fin.sum_univ_two]
  change inner ℝ (W i - W j) (X t₁) + inner ℝ (W j - W i) (X t₂) ≤ 0
  rw [show W j - W i = -(W i - W j) by abel, inner_neg_left]
  rw [inner_sub_right] at hgap; linarith

end BatchBiasPolyhedron

section FarkasBridge

/-- **Rectangular Farkas Infeasibility Certificate:** Nonnegative dual weights `lam ≥ 0` on the
`K` affine rows `G z + b ≥ 0` satisfying `lam G = 0` and `lam · b < 0` certify that no `z : Fin n → ℝ`
meets all `K` rows simultaneously. -/
theorem farkas_rect (K n : ℕ) (G : Matrix (Fin K) (Fin n) ℝ) (b lam : Fin K → ℝ)
    (hpos : ∀ k, 0 ≤ lam k) (hker : Matrix.vecMul lam G = 0) (hneg : lam ⬝ᵥ b < 0) :
    ¬ ∃ z : Fin n → ℝ, ∀ k, 0 ≤ G.mulVec z k + b k := by
  rintro ⟨z, hz⟩
  have hnonneg : 0 ≤ ∑ k : Fin K, lam k * (G.mulVec z k + b k) :=
    Finset.sum_nonneg fun k _ => mul_nonneg (hpos k) (hz k)
  have hcancel : lam ⬝ᵥ G.mulVec z = 0 := by
    rw [Matrix.dotProduct_mulVec, hker, zero_dotProduct]
  have hsplit : ∑ k : Fin K, lam k * (G.mulVec z k + b k) = lam ⬝ᵥ G.mulVec z + lam ⬝ᵥ b := by
    simp only [dotProduct, mul_add, Finset.sum_add_distrib]
  linarith

/-- Row-wise incidence matrix for `K` difference constraints `b (dst k) - b (src k) ≤ c k` on
`Fin E`: row `k` puts `+1` at `src k` and `-1` at `dst k`, so `(G *ᵥ b)_k = b (src k) - b (dst k)`. -/
def diffIncidenceMatrix {K E : ℕ} (src dst : Fin K → Fin E) : Matrix (Fin K) (Fin E) ℝ :=
  Matrix.of fun k e => (if e = src k then (1 : ℝ) else 0) - (if e = dst k then (1 : ℝ) else 0)

theorem diffIncidenceMatrix_mulVec {K E : ℕ} (src dst : Fin K → Fin E) (b : Fin E → ℝ) (k : Fin K) :
    (diffIncidenceMatrix src dst).mulVec b k = b (src k) - b (dst k) := by
  simp [Matrix.mulVec, dotProduct, diffIncidenceMatrix, sub_mul, Finset.sum_sub_distrib]

theorem diffIncidenceMatrix_row_nonneg_iff {K E : ℕ} (src dst : Fin K → Fin E) (c : Fin K → ℝ)
    (b : Fin E → ℝ) (k : Fin K) :
    0 ≤ (diffIncidenceMatrix src dst).mulVec b k + c k ↔ b (dst k) - b (src k) ≤ c k := by
  rw [diffIncidenceMatrix_mulVec]; constructor <;> intro h <;> linarith

/-- Incidence matrix specialized to a directed `(m + 1)`-cycle `v k → v (k + 1)`. -/
def cycleIncidenceMatrix {m E : ℕ} (v : Fin (m + 1) → Fin E) : Matrix (Fin (m + 1)) (Fin E) ℝ :=
  diffIncidenceMatrix v (fun k => v (k + 1))

/-- **Exact Farkas Left-Null Annihilation:** The cycle indicator `lam = 1` lies identically in the
left null space of `cycleIncidenceMatrix v` (`1ᵀ G = 0`, discrete flow conservation `∂γ = 0`). -/
theorem cycle_indicator_in_left_null (m E : ℕ) (v : Fin (m + 1) → Fin E) :
    Matrix.vecMul (fun _ : Fin (m + 1) => (1 : ℝ)) (cycleIncidenceMatrix v) = 0 := by
  ext e
  simp only [Matrix.vecMul, dotProduct, cycleIncidenceMatrix, diffIncidenceMatrix,
    Matrix.of_apply, one_mul, Pi.zero_apply, Finset.sum_sub_distrib]
  have hshift : ∑ k : Fin (m + 1), (if e = v (k + 1) then (1 : ℝ) else 0) =
      ∑ k : Fin (m + 1), (if e = v k then (1 : ℝ) else 0) :=
    Equiv.sum_comp (Equiv.addRight (1 : Fin (m + 1))) (fun k => if e = v k then (1 : ℝ) else 0)
  linarith

/-- **Non-Strict Negative-Cycle Infeasibility via `farkas_rect`:** Any cycle with strictly negative
weight sum `∑ c_k < 0` is directly refuted by `farkas_rect` with dual ray `1`. -/
theorem cycle_infeasible_nonstrict_via_farkas (m E : ℕ) (v : Fin (m + 1) → Fin E)
    (c : Fin (m + 1) → ℝ) (hneg : ∑ k : Fin (m + 1), c k < 0) :
    ¬ ∃ b : Fin E → ℝ, ∀ k : Fin (m + 1), b (v (k + 1)) - b (v k) ≤ c k := by
  have hfarkas := farkas_rect (m + 1) E
    (cycleIncidenceMatrix v) c (fun _ => (1 : ℝ)) (fun _ => zero_le_one)
    (cycle_indicator_in_left_null m E v) (by simpa [dotProduct] using hneg)
  rintro ⟨b, hb⟩
  exact hfarkas ⟨b, fun k => (diffIncidenceMatrix_row_nonneg_iff v (fun j => v (j + 1)) c b k).mpr (hb k)⟩

/-- **General Circulation Farkas Infeasibility (Strict Difference Constraints):** Any nonnegative
dual circulation `lam ≥ 0` with `0 < ∑ lam`, flow conservation `lam G = 0`, and `lam · c ≤ 0`
directly discharges strict infeasibility through `farkas_rect` by absorbing the positive minimum
slack `ε > 0` into `c' = c - ε`. -/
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
  refine farkas_rect K E
    (diffIncidenceMatrix src dst) c' lam hpos hker hdot' ⟨b, fun k => ?_⟩
  rw [diffIncidenceMatrix_row_nonneg_iff]
  have hε_le : ε ≤ slack k := Finset.inf'_le slack (Finset.mem_univ k)
  dsimp [c', slack] at hε_le ⊢; linarith

/-- **Strict Non-Positive Cycle Infeasibility via `farkas_rect`:** Specializes
`circulation_infeasible_strict_via_farkas` to the cycle indicator `lam = 1`. -/
theorem cycle_infeasible_strict_via_farkas (m E : ℕ) (v : Fin (m + 1) → Fin E)
    (c : Fin (m + 1) → ℝ) (hnonpos : ∑ k : Fin (m + 1), c k ≤ 0) :
    ¬ ∃ b : Fin E → ℝ, ∀ k : Fin (m + 1), b (v (k + 1)) - b (v k) < c k :=
  circulation_infeasible_strict_via_farkas (m + 1) E v (fun k => v (k + 1)) c (fun _ => (1 : ℝ))
    (fun _ => zero_le_one) (by simp; positivity) (cycle_indicator_in_left_null m E v)
    (by simpa [dotProduct] using hnonpos)

/-- **Batch Load-Bias Polyhedron Empty via General Farkas Circulation:** Any nonnegative dual
circulation on `K` active batch constraints `(src k ∈ S (t k), dst k ∉ S (t k))` with
`lam G = 0` and `lam · gap ≤ 0` certifies `BatchBiasPolyhedron W X S = ∅` via `farkas_rect`. -/
theorem batchBiasPolyhedron_empty_of_farkas_circulation {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] {τ : Type*} (K E : ℕ) (W : Fin E → V) (X : τ → V)
    (S : τ → Finset (Fin E)) (src dst : Fin K → Fin E) (t : Fin K → τ) (lam : Fin K → ℝ)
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

/-- **Batch Load-Bias Polyhedron Empty via Cycle Farkas Certificate:** Discharges batch bias
impossibility for a non-positive directed cycle directly through `farkas_rect`. -/
theorem batchBiasPolyhedron_empty_of_cycle_via_farkas {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] {τ : Type*} (m E : ℕ) (W : Fin E → V) (X : τ → V)
    (S : τ → Finset (Fin E)) (v : Fin (m + 1) → Fin E) (t : Fin (m + 1) → τ)
    (hin : ∀ k : Fin (m + 1), v k ∈ S (t k))
    (hout : ∀ k : Fin (m + 1), v (k + 1) ∉ S (t k))
    (hcyc : ∑ k : Fin (m + 1), inner ℝ (W (v k) - W (v (k + 1))) (X (t k)) ≤ 0) :
    BatchBiasPolyhedron W X S = ∅ :=
  batchBiasPolyhedron_empty_of_farkas_circulation (m + 1) E W X S v (fun k => v (k + 1)) t
    (fun _ => (1 : ℝ)) hin hout (fun _ => zero_le_one) (by simp; positivity)
    (cycle_indicator_in_left_null m E v) (by simpa [dotProduct] using hcyc)

end FarkasBridge

/-! ## Part IV — Regime-Switched Top-`k` MoE Input-Bridge & Shared-Expert Jump Invariance -/

section ModeSystemPrimitives

/-- A mode-switched deterministic step system: `selector` reads the active mode of a state, and
`step m` applies the fixed dynamics of mode `m`. -/
structure ModeSystem (S : Type*) (E : Type*) (M : Type*) where
  selector : S → M
  step : M → S → E → S

/-- Single-step transition of a mode system using the mode selected at state `s`. -/
def ModeSystem.next {S E M : Type*} (A : ModeSystem S E M) (s : S) (e : E) : S :=
  A.step (A.selector s) s e

/-- Absence of a mode switch on a neighborhood `N` around `p`: `read` is constant on `N`. -/
def NoGateOn {P M : Type*} (read : P → M) (p : P) (N : Set P) : Prop :=
  ∀ q ∈ N, read q = read p

/-- Set-valued mode system summing the outputs of all admitted expert maps `j ∈ sel z`. -/
def setModes {α ι : Type*} [AddCommMonoid α] (sel : α → Finset ι) (F : ι → α → α) :
    ModeSystem α Unit (Finset ι) where
  selector := sel
  step := fun m z _ => ∑ j ∈ m, F j z

/-- Exact switching-jump decomposition of `setModes` into entering minus leaving experts. -/
theorem set_jump_eq {α ι : Type*} [AddCommGroup α] [DecidableEq ι] (sel : α → Finset ι)
    (F : ι → α → α) (i z x : α) :
    (setModes sel F).step ((setModes sel F).selector z) x () -
        (setModes sel F).step ((setModes sel F).selector i) x () =
      ∑ j ∈ sel z \ sel i, F j x - ∑ j ∈ sel i \ sel z, F j x :=
  (Finset.sum_sdiff_sub_sum_sdiff (s₁ := sel i) (s₂ := sel z) (f := fun j => F j x)).symm

/-- Variable-cardinality threshold bank admitting `false` above `0` and `true` above `1/2`. -/
noncomputable def bankAdmit (z : ℝ) : Finset Bool :=
  (if (0 : ℝ) < z then {false} else ∅) ∪ (if (1 / 2 : ℝ) < z then {true} else ∅)

/-- **Input-Side Bridge Composition Inequality:** A bridge `b` between a realized producer `fh`
(`‖f x - fh x‖ ≤ ρp`) and an `L`-Lipschitz consumer `g` (realized by `gh` within `ρc`) amplifies
both `ρp` and the bridge shift `ε` by `L`: `‖g (f x) - gh (b (fh x))‖ ≤ L * (ρp + ε) + ρc`. -/
theorem input_bridge {X Y Z : Type*} [NormedAddCommGroup Y] [NormedAddCommGroup Z]
    (f fh : X → Y) (g gh : Y → Z) (b : Y → Y) (L ρp ρc ε : ℝ) (hL : 0 ≤ L)
    (hg : ∀ y y', ‖g y - g y'‖ ≤ L * ‖y - y'‖) (hf : ∀ x, ‖f x - fh x‖ ≤ ρp)
    (hb : ∀ y, ‖b y - y‖ ≤ ε) (hgc : ∀ y, ‖g y - gh y‖ ≤ ρc) (x : X) :
    ‖g (f x) - gh (b (fh x))‖ ≤ L * (ρp + ε) + ρc := by
  have h1 := hg (f x) (b (fh x))
  have h2 := hgc (b (fh x))
  have e1 : f x - b (fh x) = (f x - fh x) - (b (fh x) - fh x) := by abel
  have n0 := norm_sub_le (f x - fh x) (b (fh x) - fh x)
  have h5 : ‖f x - b (fh x)‖ ≤ ρp + ε := by rw [e1]; linarith [hf x, hb (fh x)]
  have h6 := mul_le_mul_of_nonneg_left h5 hL
  have e : g (f x) - gh (b (fh x)) = (g (f x) - g (b (fh x))) + (g (b (fh x)) - gh (b (fh x))) := by abel
  have n1 := norm_add_le (g (f x) - g (b (fh x))) (g (b (fh x)) - gh (b (fh x)))
  rw [e]
  linarith

end ModeSystemPrimitives

section TopKSelectorNoGate

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
variable {ι : Type*}

/-- Any tie-breaking-free Top-`k` selector for router rows `W : ι → V`: outputs a `k`-element
expert subset maximizing the total selected logit `∑_{i ∈ T} ⟨W_i, y⟩`. -/
def IsValidTopKSelector (W : ι → V) (k : ℕ) (sel : V → Finset ι) : Prop :=
  ∀ y : V, (sel y).card = k ∧
    ∀ T : Finset ι, T.card = k → ∑ j ∈ T, inner ℝ (W j) y ≤ ∑ i ∈ sel y, inner ℝ (W i) y

/-- Non-vacuity: whenever `k ≤ |ι|`, there exists a valid Top-`k` selector for any router `W`. -/
theorem exists_valid_topK_selector [Fintype ι] [DecidableEq ι] (W : ι → V) {k : ℕ}
    (hk : k ≤ Fintype.card ι) :
    ∃ sel : V → Finset ι, IsValidTopKSelector W k sel := by
  classical
  let 𝒞 : Finset (Finset ι) := (Finset.univ : Finset ι).powersetCard k
  have h𝒞 : 𝒞.Nonempty := by
    obtain ⟨T₀, hT₀sub, hT₀card⟩ := Finset.exists_subset_card_eq (s := (Finset.univ : Finset ι))
      (by simpa using hk)
    exact ⟨T₀, Finset.mem_powersetCard.mpr ⟨hT₀sub, hT₀card⟩⟩
  refine ⟨fun y => Classical.choose (Finset.exists_max_image 𝒞
    (fun T => ∑ j ∈ T, inner ℝ (W j) y) h𝒞), fun y => ?_⟩
  have hspec := Classical.choose_spec
    (Finset.exists_max_image 𝒞 (fun T => ∑ j ∈ T, inner ℝ (W j) y) h𝒞)
  refine ⟨(Finset.mem_powersetCard.mp hspec.1).2, fun T hTcard => ?_⟩
  exact hspec.2 T (Finset.mem_powersetCard.mpr ⟨Finset.subset_univ T, hTcard⟩)

/-- Every valid Top-`k` selector outputs a subset of constant cardinality `k`. -/
theorem IsValidTopKSelector.card_eq {W : ι → V} {k : ℕ} {sel : V → Finset ι}
    (hadm : IsValidTopKSelector W k sel) (y : V) :
    (sel y).card = k :=
  (hadm y).1

/-- Inside `TopKCone W S`, every valid Top-`|S|` selector agrees identically with `S`,
regardless of tie-breaking. -/
theorem IsValidTopKSelector.eq_of_mem_topKCone [DecidableEq ι] {W : ι → V} {S : Finset ι}
    {sel : V → Finset ι} (hadm : IsValidTopKSelector W S.card sel) {y : V}
    (hy : y ∈ TopKCone W S) :
    sel y = S := by
  by_contra hne
  have hlt := (mem_topKCone_iff_hypersimplex_normal W S y).mp hy (sel y) (hadm y).1 hne
  have hge := (hadm y).2 S rfl
  linarith

/-- Any strict cross-wall logit inversion `⟨W_i - W_j, y⟩ < 0` with `i ∈ S`, `j ∉ S` forces
every valid Top-`|S|` selector away from `S`. -/
theorem IsValidTopKSelector.ne_of_strict_wall_inversion [DecidableEq ι] {W : ι → V}
    {S : Finset ι} {sel : V → Finset ι} (hadm : IsValidTopKSelector W S.card sel)
    {y : V} {i j : ι} (hi : i ∈ S) (hj : j ∉ S) (hinv : inner ℝ (W i - W j) y < 0) :
    sel y ≠ S := by
  intro heq
  let T : Finset ι := insert j (S.erase i)
  have hj_not : j ∉ S.erase i := fun h => hj (Finset.mem_of_mem_erase h)
  have hTcard : T.card = S.card := by
    dsimp [T]
    rw [Finset.card_insert_of_notMem hj_not, Finset.card_erase_add_one hi]
  have hle := (hadm y).2 T hTcard
  rw [heq] at hle
  have hsum_T : ∑ l ∈ T, inner ℝ (W l) y =
      inner ℝ (W j) y + ∑ l ∈ S.erase i, inner ℝ (W l) y :=
    Finset.sum_insert hj_not
  have hsum_S : ∑ l ∈ S, inner ℝ (W l) y =
      inner ℝ (W i) y + ∑ l ∈ S.erase i, inner ℝ (W l) y :=
    (Finset.add_sum_erase S (fun l => inner ℝ (W l) y) hi).symm
  rw [inner_sub_left] at hinv
  linarith

/-- **Tie-Breaker-Independent `NoGateOn` Ball `iff`:** For an interior point `x ∈ TopKCone W S`
and any valid Top-`|S|` selector `sel`, `sel` is gate-free on `Metric.ball x r` if and only
if `r ≤ topKRadius W S hwall x`. -/
theorem topk_selector_noGateOn_ball_iff [Fintype ι] [DecidableEq ι]
    {W : ι → V} {S : Finset ι} (hwall : (wallPairs S).Nonempty)
    {x : V} (hx : x ∈ TopKCone W S) {sel : V → Finset ι}
    (hadm : IsValidTopKSelector W S.card sel) (r : ℝ) :
    NoGateOn sel x (Metric.ball x r) ↔ r ≤ topKRadius W S hwall x := by
  have hx_adm : sel x = S := hadm.eq_of_mem_topKCone hx
  constructor
  · intro hno
    by_contra hnot
    have hgt : topKRadius W S hwall x < r := not_le.mp hnot
    let r_mid : ℝ := (topKRadius W S hwall x + r) / 2
    have hmid_gt : topKRadius W S hwall x < r_mid := by dsimp [r_mid]; linarith
    have hmid_lt : r_mid < r := by dsimp [r_mid]; linarith
    obtain ⟨p, hp, hnorm, hinv, _⟩ := exists_strict_flip_of_gt_topKRadius hwall hx hmid_gt
    have hp' := (mem_wallPairs_iff S p).mp hp
    let y : V := x + boundaryStep W p r_mid
    have hy_ball : y ∈ Metric.ball x r := by
      rw [Metric.mem_ball, dist_eq_norm]
      simpa [y, add_sub_cancel_left, hnorm] using hmid_lt
    have hy_eq : sel y = S := (hno y hy_ball).trans hx_adm
    exact hadm.ne_of_strict_wall_inversion hp'.1 hp'.2 hinv hy_eq
  · intro hr y hy
    have hsub : Metric.ball x r ⊆ TopKCone W S := (topk_metric_ball_iff hwall hx r).mpr hr
    rw [hadm.eq_of_mem_topKCone (hsub hy), hx_adm]

/-- Strictly inside the wall-distance radius (`r < topKRadius`), every valid Top-`|S|` selector
is gate-free on the closed ball `Metric.closedBall x r`. -/
theorem topk_selector_noGateOn_closedBall_of_lt [Fintype ι] [DecidableEq ι]
    {W : ι → V} {S : Finset ι} (hwall : (wallPairs S).Nonempty)
    {x : V} (hx : x ∈ TopKCone W S) {sel : V → Finset ι}
    (hadm : IsValidTopKSelector W S.card sel) {r : ℝ}
    (hr : r < topKRadius W S hwall x) :
    NoGateOn sel x (Metric.closedBall x r) := by
  intro y hy
  have hsub : Metric.closedBall x r ⊆ TopKCone W S :=
    (topk_metric_closedBall_iff hwall hx r).mpr hr
  rw [hadm.eq_of_mem_topKCone (hsub hy), hadm.eq_of_mem_topKCone hx]

/-- Necessity on the closed ball: gate-freedom on `Metric.closedBall x r` implies
`r ≤ topKRadius W S hwall x`. (Equality at `r = topKRadius` is tie-breaker-dependent; see
`admitPrefer0_noGateOn_closedBall_at_radius` and `admitPrefer1_not_noGateOn_closedBall_at_radius`.) -/
theorem topk_selector_le_topKRadius_of_noGateOn_closedBall [Fintype ι] [DecidableEq ι]
    {W : ι → V} {S : Finset ι} (hwall : (wallPairs S).Nonempty)
    {x : V} (hx : x ∈ TopKCone W S) {sel : V → Finset ι}
    (hadm : IsValidTopKSelector W S.card sel) {r : ℝ}
    (hno : NoGateOn sel x (Metric.closedBall x r)) :
    r ≤ topKRadius W S hwall x :=
  (topk_selector_noGateOn_ball_iff hwall hx hadm r).mp fun y hy =>
    hno y (Metric.ball_subset_closedBall hy)

end TopKSelectorNoGate

section SharedExpertAndMatchedSwap

/-- Exact algebraic shift of a `setModes` switching jump under adding a shared expert map
`h : α → α` to every expert: the jump shifts by `(|sel z| - |sel i|) • h x`. -/
theorem setModes_step_shared_expert_jump_eq {α ι : Type*} [AddCommGroup α]
    (sel : α → Finset ι) (F : ι → α → α) (h : α → α) (i z x : α) :
    let F' : ι → α → α := fun j y => F j y + h y
    (setModes sel F').step (sel z) x () - (setModes sel F').step (sel i) x () =
      ((setModes sel F).step (sel z) x () - (setModes sel F).step (sel i) x ()) +
        (((sel z).card : ℤ) - ((sel i).card : ℤ)) • h x := by
  dsimp only [setModes]
  rw [Finset.sum_add_distrib, Finset.sum_add_distrib, Finset.sum_const, Finset.sum_const,
    sub_zsmul, natCast_zsmul, natCast_zsmul]
  abel

/-- **Exact Shared-Expert Jump Invariance `iff`:** Adding a shared expert `h` to every expert
leaves the `setModes` jump between `sel z` and `sel i` at `x` unchanged if and only if
`(|sel z| - |sel i|) • h x = 0`. -/
theorem topk_shared_expert_jump_invariant_iff {α ι : Type*} [AddCommGroup α] [DecidableEq ι]
    (sel : α → Finset ι) (F : ι → α → α) (h : α → α) (i z x : α) :
    let F' : ι → α → α := fun j y => F j y + h y
    (setModes sel F').step (sel z) x () - (setModes sel F').step (sel i) x () =
      (setModes sel F).step (sel z) x () - (setModes sel F).step (sel i) x () ↔
    (((sel z).card : ℤ) - ((sel i).card : ℤ)) • h x = 0 := by
  dsimp only
  rw [setModes_step_shared_expert_jump_eq sel F h i z x]
  exact add_eq_left

/-- In any real vector space, when the shared expert value `h x` is nonzero, exact jump
invariance holds if and only if the two admitted sets have equal cardinality. -/
theorem topk_shared_expert_jump_invariant_iff_card_eq {α ι : Type*} [AddCommGroup α]
    [Module ℝ α] [DecidableEq ι]
    (sel : α → Finset ι) (F : ι → α → α) (h : α → α) {i z x : α} (hhx : h x ≠ 0) :
    let F' : ι → α → α := fun j y => F j y + h y
    (setModes sel F').step (sel z) x () - (setModes sel F').step (sel i) x () =
      (setModes sel F).step (sel z) x () - (setModes sel F).step (sel i) x () ↔
    (sel z).card = (sel i).card := by
  dsimp only
  have hiff := topk_shared_expert_jump_invariant_iff sel F h i z x
  dsimp only at hiff
  rw [hiff,
    ← Int.cast_smul_eq_zsmul ℝ (((sel z).card : ℤ) - ((sel i).card : ℤ)) (h x),
    smul_eq_zero]
  constructor
  · intro hor
    rcases hor with hzero | hzero
    · have hint : ((sel z).card : ℤ) - ((sel i).card : ℤ) = 0 := Int.cast_eq_zero.mp hzero
      omega
    · exact absurd hzero hhx
  · intro hcard
    left
    rw [hcard, sub_self, Int.cast_zero]

/-- Equal-cardinality specialization: any fixed-`k` selector has exact shared-expert jump
invariance for every shared map `h`. -/
theorem topk_shared_expert_jump_invariant_of_card_eq {α ι : Type*} [AddCommGroup α]
    [DecidableEq ι] (sel : α → Finset ι) (F : ι → α → α) (h : α → α) {i z x : α}
    (hcard : (sel z).card = (sel i).card) :
    let F' : ι → α → α := fun j y => F j y + h y
    (setModes sel F').step (sel z) x () - (setModes sel F').step (sel i) x () =
      (setModes sel F).step (sel z) x () - (setModes sel F).step (sel i) x () :=
  (topk_shared_expert_jump_invariant_iff sel F h i z x).mpr (by rw [hcard, sub_self, zero_zsmul])

/-- **Matched-Swap Jump Bound:** Whenever `|sel z| = |sel i|`, entering and leaving experts
match one-for-one, bounding the `setModes` switching jump at `x` by
`|sel z \ sel i| * D_exp` using only pairwise cross-swap differences `‖F a x - F c x‖`. -/
theorem topk_matched_swap_jump_le {α ι : Type*} [SeminormedAddCommGroup α] [DecidableEq ι]
    (sel : α → Finset ι) (F : ι → α → α) {i z x : α}
    (hcard : (sel z).card = (sel i).card) {D_exp : ℝ}
    (hpair : ∀ a ∈ sel z \ sel i, ∀ c ∈ sel i \ sel z, ‖F a x - F c x‖ ≤ D_exp) :
    ‖(setModes sel F).step (sel z) x () - (setModes sel F).step (sel i) x ()‖ ≤
      ((sel z \ sel i).card : ℝ) * D_exp := by
  have hjump :
      (setModes sel F).step (sel z) x () - (setModes sel F).step (sel i) x () =
        ∑ a ∈ sel z \ sel i, F a x - ∑ c ∈ sel i \ sel z, F c x :=
    set_jump_eq sel F i z x
  rw [hjump]
  have hz_split := Finset.card_sdiff_add_card_inter (sel z) (sel i)
  have hi_split := Finset.card_sdiff_add_card_inter (sel i) (sel z)
  have hdiff_card : (sel z \ sel i).card = (sel i \ sel z).card := by
    rw [Finset.inter_comm] at hi_split
    omega
  have hft_card :
      Fintype.card {a : ι // a ∈ sel z \ sel i} =
        Fintype.card {c : ι // c ∈ sel i \ sel z} := by
    simpa [Fintype.card_coe] using hdiff_card
  let e : {a : ι // a ∈ sel z \ sel i} ≃ {c : ι // c ∈ sel i \ sel z} :=
    Fintype.equivOfCardEq hft_card
  have hsum_left :
      ∑ a ∈ sel z \ sel i, F a x =
        ∑ a : {a : ι // a ∈ sel z \ sel i}, F a.1 x := by
    rw [← Finset.sum_attach (sel z \ sel i) (fun a => F a x)]
    rfl
  have hsum_right :
      ∑ c ∈ sel i \ sel z, F c x =
        ∑ a : {a : ι // a ∈ sel z \ sel i}, F (e a).1 x := by
    rw [← Finset.sum_attach (sel i \ sel z) (fun c => F c x)]
    exact (Fintype.sum_equiv e (fun a => F (e a).1 x) (fun c => F c.1 x) (fun _ => rfl)).symm
  rw [hsum_left, hsum_right, ← Finset.sum_sub_distrib]
  calc
    ‖∑ a : {a : ι // a ∈ sel z \ sel i}, (F a.1 x - F (e a).1 x)‖
        ≤ ∑ a : {a : ι // a ∈ sel z \ sel i}, ‖F a.1 x - F (e a).1 x‖ := norm_sum_le _ _
    _ ≤ ∑ _a : {a : ι // a ∈ sel z \ sel i}, D_exp :=
        Finset.sum_le_sum fun a _ => hpair a.1 a.2 (e a).1 (e a).2
    _ = ((sel z \ sel i).card : ℝ) * D_exp := by
        simp [Finset.sum_const, nsmul_eq_mul]

/-- **Shared-Expert-Invariant Matched-Swap Bound:** Adding an arbitrary shared trunk `h` to every
expert map preserves the matched-swap bound `|sel z \ sel i| * D_exp` with the original
unshifted pairwise diameter `D_exp` (independent of `‖h x‖`). -/
theorem topk_matched_swap_jump_shared_expert_le {α ι : Type*} [SeminormedAddCommGroup α]
    [DecidableEq ι] (sel : α → Finset ι) (F : ι → α → α) (h : α → α) {i z x : α}
    (hcard : (sel z).card = (sel i).card) {D_exp : ℝ}
    (hpair : ∀ a ∈ sel z \ sel i, ∀ c ∈ sel i \ sel z, ‖F a x - F c x‖ ≤ D_exp) :
    let F' : ι → α → α := fun j y => F j y + h y
    ‖(setModes sel F').step (sel z) x () - (setModes sel F').step (sel i) x ()‖ ≤
      ((sel z \ sel i).card : ℝ) * D_exp := by
  dsimp only
  rw [topk_shared_expert_jump_invariant_of_card_eq sel F h hcard]
  exact topk_matched_swap_jump_le sel F hcard hpair

end SharedExpertAndMatchedSwap

section RegimeSwitchedInputBridge

variable {X V : Type*} [NormedAddCommGroup V]
variable {ι : Type*}

/-- Frozen-regime Lipschitz bound: summing `L j`-Lipschitz experts over a fixed active set `S`
gives a `(∑ j ∈ S, L j)`-Lipschitz map. -/
theorem setModes_step_lipschitz (sel : V → Finset ι) (F : ι → V → V) (S : Finset ι)
    (L : ι → ℝ) (hLip : ∀ j ∈ S, ∀ y y', ‖F j y - F j y'‖ ≤ L j * ‖y - y'‖) (y y' : V) :
    ‖(setModes sel F).step S y () - (setModes sel F).step S y' ()‖ ≤
      (∑ j ∈ S, L j) * ‖y - y'‖ := by
  dsimp only [setModes]
  rw [← Finset.sum_sub_distrib, Finset.sum_mul]
  calc
    ‖∑ j ∈ S, (F j y - F j y')‖ ≤ ∑ j ∈ S, ‖F j y - F j y'‖ := norm_sum_le _ _
    _ ≤ ∑ j ∈ S, L j * ‖y - y'‖ := Finset.sum_le_sum fun j hj => hLip j hj y y'

variable [InnerProductSpace ℝ V]

/-- **Regime-Switched Top-`k` MoE Input-Bridge (General Jump-Budgeted Bound):** Composing a
realized producer `fh` (`‖f x - fh x‖ ≤ ρp`), an input-side bridge `b` (`‖b y - y‖ ≤ ε`), and a
realized Top-`k` MoE consumer `gh` (`‖next y - gh y‖ ≤ ρc`) via `input_bridge` and
`topk_matched_swap_jump_le` yields
`(∑ j ∈ S, L j) * (ρp + ε) + ρc + |sel (b (fh x)) \ S| * D_exp`. -/
theorem moe_regime_switched_input_bridge_jump_budget [Fintype ι] [DecidableEq ι]
    (W : ι → V) (S : Finset ι)
    (sel : V → Finset ι) (hadm : IsValidTopKSelector W S.card sel)
    (F : ι → V → V) (f fh : X → V) (b gh : V → V)
    (L : ι → ℝ) (ρp ρc ε D_exp : ℝ) (x : X)
    (hx : f x ∈ TopKCone W S) (hL0 : ∀ j ∈ S, 0 ≤ L j)
    (hLip : ∀ j ∈ S, ∀ y y', ‖F j y - F j y'‖ ≤ L j * ‖y - y'‖)
    (hf : ‖f x - fh x‖ ≤ ρp) (hb : ∀ y, ‖b y - y‖ ≤ ε)
    (hgc : ∀ y, ‖(setModes sel F).next y () - gh y‖ ≤ ρc)
    (hpair : ∀ a ∈ sel (b (fh x)) \ S, ∀ c ∈ S \ sel (b (fh x)),
      ‖F a (b (fh x)) - F c (b (fh x))‖ ≤ D_exp) :
    ‖(setModes sel F).next (f x) () - gh (b (fh x))‖ ≤
      (∑ j ∈ S, L j) * (ρp + ε) + ρc + ((sel (b (fh x)) \ S).card : ℝ) * D_exp := by
  classical
  let z : V := b (fh x)
  have hfx_adm : sel (f x) = S := hadm.eq_of_mem_topKCone hx
  have hcard : (sel z).card = (sel (f x)).card := by
    rw [hadm.card_eq z, hadm.card_eq (f x)]
  have hpair' :
      ∀ a ∈ sel z \ sel (f x), ∀ c ∈ sel (f x) \ sel z, ‖F a z - F c z‖ ≤ D_exp := by
    simpa [hfx_adm, z] using hpair
  have hjump :
      ‖(setModes sel F).step (sel z) z () - (setModes sel F).step S z ()‖ ≤
        ((sel z \ S).card : ℝ) * D_exp := by
    simpa [hfx_adm] using topk_matched_swap_jump_le sel F (x := z) hcard hpair'
  let g_S : V → V := fun y => (setModes sel F).step S y ()
  let gh_pt : V → V := fun y => if y = z then gh y else g_S y
  have hdiff_z : ‖g_S z - gh z‖ ≤ ρc + ((sel z \ S).card : ℝ) * D_exp := by
    have hsplit : g_S z - gh z =
        ((setModes sel F).next z () - gh z) -
          ((setModes sel F).step (sel z) z () - (setModes sel F).step S z ()) := by
      dsimp only [g_S, ModeSystem.next, setModes]
      abel
    rw [hsplit]
    exact (norm_sub_le _ _).trans (add_le_add (hgc z) hjump)
  have hrho_nonneg : 0 ≤ ρc + ((sel z \ S).card : ℝ) * D_exp :=
    (norm_nonneg (g_S z - gh z)).trans hdiff_z
  have hgc_pt : ∀ y : V, ‖g_S y - gh_pt y‖ ≤ ρc + ((sel z \ S).card : ℝ) * D_exp := by
    intro y
    by_cases hy : y = z
    · subst hy
      simpa [gh_pt] using hdiff_z
    · simp [gh_pt, hy, hrho_nonneg]
  have hbridge :=
    input_bridge (X := Unit)
      (fun _ => f x) (fun _ => fh x) g_S gh_pt b
      (∑ j ∈ S, L j) ρp (ρc + ((sel z \ S).card : ℝ) * D_exp) ε
      (Finset.sum_nonneg hL0)
      (setModes_step_lipschitz sel F S L hLip)
      (fun _ => hf) hb hgc_pt ()
  have hnext_fx : (setModes sel F).next (f x) () = g_S (f x) := by
    show (setModes sel F).step (sel (f x)) (f x) () = g_S (f x)
    rw [hfx_adm]
  have hgh_z : gh_pt (b (fh x)) = gh (b (fh x)) := by
    dsimp [gh_pt, z]
    rw [if_pos rfl]
  rw [hnext_fx, ← hgh_z]
  linarith

/-- **Regime-Switched Top-`k` MoE Input-Bridge (Interior Zero-Jump Bound):** Whenever the combined
producer-plus-bridge perturbation stays strictly inside the Euclidean wall-distance radius
`ρp + ε < topKRadius W S hwall (f x)`, no routing switch occurs (`NoGateOn`) and the switching
jump vanishes identically. -/
theorem moe_regime_switched_input_bridge_interior [Fintype ι] [DecidableEq ι]
    (W : ι → V) (S : Finset ι) (hwall : (wallPairs S).Nonempty)
    (sel : V → Finset ι) (hadm : IsValidTopKSelector W S.card sel)
    (F : ι → V → V) (f fh : X → V) (b gh : V → V)
    (L : ι → ℝ) (ρp ρc ε : ℝ) (x : X)
    (hx : f x ∈ TopKCone W S) (hL0 : ∀ j ∈ S, 0 ≤ L j)
    (hLip : ∀ j ∈ S, ∀ y y', ‖F j y - F j y'‖ ≤ L j * ‖y - y'‖)
    (hf : ‖f x - fh x‖ ≤ ρp) (hb : ∀ y, ‖b y - y‖ ≤ ε)
    (hgc : ∀ y, ‖(setModes sel F).next y () - gh y‖ ≤ ρc)
    (hint : ρp + ε < topKRadius W S hwall (f x)) :
    ‖(setModes sel F).next (f x) () - gh (b (fh x))‖ ≤
      (∑ j ∈ S, L j) * (ρp + ε) + ρc := by
  have hdist : dist (b (fh x)) (f x) < topKRadius W S hwall (f x) := by
    rw [dist_eq_norm]
    have hsplit : b (fh x) - f x = (b (fh x) - fh x) - (f x - fh x) := by abel
    have hnorm : ‖b (fh x) - f x‖ ≤ ε + ρp := by
      rw [hsplit]
      exact (norm_sub_le _ _).trans (add_le_add (hb (fh x)) hf)
    linarith
  have hno : NoGateOn sel (f x) (Metric.ball (f x) (topKRadius W S hwall (f x))) :=
    (topk_selector_noGateOn_ball_iff hwall hx hadm (topKRadius W S hwall (f x))).mpr le_rfl
  have hadm_eq : sel (b (fh x)) = S :=
    (hno (b (fh x)) hdist).trans (hadm.eq_of_mem_topKCone hx)
  have hsdiff_empty : sel (b (fh x)) \ S = ∅ := by rw [hadm_eq, Finset.sdiff_self]
  have hmain :=
    moe_regime_switched_input_bridge_jump_budget W S sel hadm F f fh b gh L ρp ρc ε 0 x
      hx hL0 hLip hf hb hgc (by simp [hsdiff_empty])
  simpa [hsdiff_empty] using hmain

/-- **Shared-Expert Regime-Switched MoE Input-Bridge:** Adding an `Lh`-Lipschitz shared expert
`h` to every routed expert contributes `|S| * Lh` to the continuous slope while leaving the
discontinuous swap diameter `D_exp` completely unchanged (independent of `‖h (b (fh x))‖`). -/
theorem moe_regime_switched_input_bridge_shared_expert_jump_budget [Fintype ι] [DecidableEq ι]
    (W : ι → V) (S : Finset ι)
    (sel : V → Finset ι) (hadm : IsValidTopKSelector W S.card sel)
    (F : ι → V → V) (h : V → V) (f fh : X → V) (b gh : V → V)
    (L : ι → ℝ) (Lh ρp ρc ε D_exp : ℝ) (x : X)
    (hx : f x ∈ TopKCone W S) (hL0 : ∀ j ∈ S, 0 ≤ L j) (hLh0 : 0 ≤ Lh)
    (hLip : ∀ j ∈ S, ∀ y y', ‖F j y - F j y'‖ ≤ L j * ‖y - y'‖)
    (hLiph : ∀ y y', ‖h y - h y'‖ ≤ Lh * ‖y - y'‖)
    (hf : ‖f x - fh x‖ ≤ ρp) (hb : ∀ y, ‖b y - y‖ ≤ ε)
    (hgc : ∀ y, ‖(setModes sel (fun j y => F j y + h y)).next y () - gh y‖ ≤ ρc)
    (hpair : ∀ a ∈ sel (b (fh x)) \ S, ∀ c ∈ S \ sel (b (fh x)),
      ‖F a (b (fh x)) - F c (b (fh x))‖ ≤ D_exp) :
    ‖(setModes sel (fun j y => F j y + h y)).next (f x) () - gh (b (fh x))‖ ≤
      ((∑ j ∈ S, L j) + (S.card : ℝ) * Lh) * (ρp + ε) + ρc +
        ((sel (b (fh x)) \ S).card : ℝ) * D_exp := by
  have hLip' : ∀ j ∈ S, ∀ y y',
      ‖(F j y + h y) - (F j y' + h y')‖ ≤ (L j + Lh) * ‖y - y'‖ := by
    intro j hj y y'
    have hsplit : (F j y + h y) - (F j y' + h y') = (F j y - F j y') + (h y - h y') := by abel
    rw [hsplit, add_mul]
    exact (norm_add_le _ _).trans (add_le_add (hLip j hj y y') (hLiph y y'))
  have hpair' : ∀ a ∈ sel (b (fh x)) \ S, ∀ c ∈ S \ sel (b (fh x)),
      ‖(F a (b (fh x)) + h (b (fh x))) - (F c (b (fh x)) + h (b (fh x)))‖ ≤ D_exp := by
    intro a ha c hc
    simpa [add_sub_add_right_eq_sub] using hpair a ha c hc
  have hsumL : ∑ j ∈ S, (L j + Lh) = (∑ j ∈ S, L j) + (S.card : ℝ) * Lh := by
    rw [Finset.sum_add_distrib, Finset.sum_const, nsmul_eq_mul]
  have hmain :=
    moe_regime_switched_input_bridge_jump_budget W S sel hadm (fun j y => F j y + h y)
      f fh b gh (fun j => L j + Lh) ρp ρc ε D_exp x hx
      (fun j hj => add_nonneg (hL0 j hj) hLh0) hLip' hf hb hgc hpair'
  simpa [hsumL] using hmain

end RegimeSwitchedInputBridge

section SharpnessAndNonVacuityWitnesses

/-- **Variable-Cardinality Counter-Witness (`bankAdmit`):** On the variable-cardinality threshold
bank `bankAdmit` (`|bankAdmit (9/16)| = 2 ≠ 1 = |bankAdmit (7/16)|`), adding any nonzero constant
shared expert `c` strictly breaks switching-jump invariance. -/
theorem bankAdmit_shared_expert_jump_not_invariant (F : Bool → ℝ → ℝ) {c : ℝ} (hc : c ≠ 0)
    (x : ℝ) :
    let F' : Bool → ℝ → ℝ := fun j y => F j y + c
    (setModes bankAdmit F').step (bankAdmit (7 / 16)) x () -
        (setModes bankAdmit F').step (bankAdmit (9 / 16)) x () ≠
      (setModes bankAdmit F).step (bankAdmit (7 / 16)) x () -
        (setModes bankAdmit F).step (bankAdmit (9 / 16)) x () := by
  dsimp only
  have hiff := topk_shared_expert_jump_invariant_iff_card_eq bankAdmit F (fun _ => c)
    (i := (9 / 16 : ℝ)) (z := (7 / 16 : ℝ)) (x := x) hc
  dsimp only at hiff
  rw [ne_eq, hiff]
  have a9 : bankAdmit (9 / 16) = {false, true} := by
    unfold bankAdmit
    rw [if_pos (by norm_num), if_pos (by norm_num)]
    rfl
  have a7 : bankAdmit (7 / 16) = {false} := by
    unfold bankAdmit
    rw [if_pos (by norm_num), if_neg (by norm_num)]
    rfl
  rw [a7, a9]
  decide

/-- 1-D two-expert router `W(0) = 1`, `W(1) = -1` witnessing boundary tie-breaker dependence on
`Metric.closedBall`. -/
def signRouter1D (i : Fin 2) : ℝ :=
  if i = 0 then 1 else -1

/-- Top-1 selector for `signRouter1D` breaking the tie at `y = 0` in favor of expert `0`. -/
noncomputable def admitPrefer0 (y : ℝ) : Finset (Fin 2) :=
  if (0 : ℝ) ≤ y then {0} else {1}

/-- Top-1 selector for `signRouter1D` breaking the tie at `y = 0` in favor of expert `1`. -/
noncomputable def admitPrefer1 (y : ℝ) : Finset (Fin 2) :=
  if (0 : ℝ) < y then {0} else {1}

theorem admitPrefer0_isValidTopKSelector :
    IsValidTopKSelector signRouter1D 1 admitPrefer0 := by
  intro y
  unfold admitPrefer0
  split_ifs with hy
  · refine ⟨Finset.card_singleton 0, fun T hT => ?_⟩
    obtain ⟨j, rfl⟩ := Finset.card_eq_one.mp hT
    fin_cases j
    · simp
    · simp only [Finset.sum_singleton, signRouter1D, RCLike.inner_apply, conj_trivial]
      norm_num
      linarith
  · refine ⟨Finset.card_singleton 1, fun T hT => ?_⟩
    obtain ⟨j, rfl⟩ := Finset.card_eq_one.mp hT
    fin_cases j
    · simp only [Finset.sum_singleton, signRouter1D, RCLike.inner_apply, conj_trivial]
      norm_num
      linarith
    · simp

theorem admitPrefer1_isValidTopKSelector :
    IsValidTopKSelector signRouter1D 1 admitPrefer1 := by
  intro y
  unfold admitPrefer1
  split_ifs with hy
  · refine ⟨Finset.card_singleton 0, fun T hT => ?_⟩
    obtain ⟨j, rfl⟩ := Finset.card_eq_one.mp hT
    fin_cases j
    · simp
    · simp only [Finset.sum_singleton, signRouter1D, RCLike.inner_apply, conj_trivial]
      norm_num
      linarith
  · refine ⟨Finset.card_singleton 1, fun T hT => ?_⟩
    obtain ⟨j, rfl⟩ := Finset.card_eq_one.mp hT
    fin_cases j
    · simp only [Finset.sum_singleton, signRouter1D, RCLike.inner_apply, conj_trivial]
      norm_num
      linarith
    · simp

theorem signRouter1D_one_mem_topKCone :
    (1 : ℝ) ∈ TopKCone signRouter1D ({0} : Finset (Fin 2)) := by
  intro i hi j hj
  have hi0 : i = 0 := Finset.mem_singleton.mp hi
  have hj1 : j = 1 := by
    fin_cases j
    · exact absurd (Finset.mem_singleton_self 0) hj
    · rfl
  subst hi0; subst hj1
  simp [signRouter1D, RCLike.inner_apply]

theorem signRouter1D_topKRadius_one :
    topKRadius signRouter1D ({0} : Finset (Fin 2))
      (wallPairs_nonempty_of_card (by decide) (by decide)) (1 : ℝ) = 1 := by
  have hwp : wallPairs ({0} : Finset (Fin 2)) = {(0, 1)} := by decide
  unfold topKRadius
  simp only [hwp, Finset.inf'_singleton, wallDist, signRouter1D]
  norm_num [RCLike.inner_apply, Real.norm_eq_abs]

/-- **Boundary Tie-Breaker Witness (Holds):** `admitPrefer0` IS gate-free on the closed ball of
exact radius `topKRadius = 1` around `x = 1`. -/
theorem admitPrefer0_noGateOn_closedBall_at_radius :
    NoGateOn admitPrefer0 (1 : ℝ) (Metric.closedBall (1 : ℝ) 1) := by
  intro y hy
  rw [Metric.mem_closedBall, Real.dist_eq, abs_le] at hy
  unfold admitPrefer0
  rw [if_pos (by linarith), if_pos (by norm_num)]

/-- **Boundary Tie-Breaker Witness (Fails):** `admitPrefer1` is NOT gate-free on the closed ball
of exact radius `topKRadius = 1` around `x = 1` (it flips at the boundary point `y = 0`),
demonstrating why `topk_selector_noGateOn_ball_iff` requires `Metric.ball` for exact
tie-breaker independence. -/
theorem admitPrefer1_not_noGateOn_closedBall_at_radius :
    ¬ NoGateOn admitPrefer1 (1 : ℝ) (Metric.closedBall (1 : ℝ) 1) := by
  intro hno
  have h0 : (0 : ℝ) ∈ Metric.closedBall (1 : ℝ) 1 := by
    rw [Metric.mem_closedBall, Real.dist_eq]
    norm_num
  have heq := hno 0 h0
  unfold admitPrefer1 at heq
  rw [if_neg (by norm_num), if_pos (by norm_num)] at heq
  exact absurd heq (by decide)

end SharpnessAndNonVacuityWitnesses

/-! ## Part V — Tropical Softmax–Top-`k` Bridge, Uniform-Ball Convergence & Intrinsic Temperature Scaling -/

section SoftmaxAndLSE

variable {ι : Type*} [Fintype ι]

/-- Inverse-temperature-`β` softmax distribution on a finite index set `ι`. -/
noncomputable def softmax (β : ℝ) (z : ι → ℝ) (i : ι) : ℝ :=
  Real.exp (β * z i) / ∑ j : ι, Real.exp (β * z j)

/-- Inverse-temperature-`β` LogSumExp tropical smoothing `β⁻¹ * log (∑_i exp (β * z i))`. -/
noncomputable def logSumExp (β : ℝ) (z : ι → ℝ) : ℝ :=
  β⁻¹ * Real.log (∑ i : ι, Real.exp (β * z i))

/-- Inverse-temperature-`β` `k`-th elementary symmetric tropical smoothing over the hypersimplex
`Δ(k, ι)`: `β⁻¹ * log (∑_{|T| = k} exp (β * ∑_{i ∈ T} z i))`. -/
noncomputable def hypersimplexLSE [DecidableEq ι] (k : ℕ) (β : ℝ) (z : ι → ℝ) : ℝ :=
  β⁻¹ * Real.log (∑ T ∈ (Finset.univ : Finset ι).powersetCard k, Real.exp (β * ∑ i ∈ T, z i))

theorem softmax_denom_pos [Nonempty ι] (β : ℝ) (z : ι → ℝ) :
    0 < ∑ j : ι, Real.exp (β * z j) :=
  Finset.sum_pos (fun j _ => Real.exp_pos (β * z j)) Finset.univ_nonempty

theorem softmax_pos [Nonempty ι] (β : ℝ) (z : ι → ℝ) (i : ι) :
    0 < softmax β z i :=
  div_pos (Real.exp_pos (β * z i)) (softmax_denom_pos β z)

theorem softmax_sum_one [Nonempty ι] (β : ℝ) (z : ι → ℝ) :
    ∑ i : ι, softmax β z i = 1 := by
  unfold softmax; rw [← Finset.sum_div]; exact div_self (softmax_denom_pos β z).ne'

theorem softmax_le_one [Nonempty ι] (β : ℝ) (z : ι → ℝ) (i : ι) :
    softmax β z i ≤ 1 := by
  unfold softmax; rw [div_le_one (softmax_denom_pos β z)]
  exact Finset.single_le_sum (fun j _ => (Real.exp_pos (β * z j)).le) (Finset.mem_univ i)

theorem softmax_shift_invariant [Nonempty ι] (β c : ℝ) (z : ι → ℝ) (i : ι) :
    softmax β (fun j => z j + c) i = softmax β z i := by
  unfold softmax
  have hterm : ∀ j : ι, Real.exp (β * (z j + c)) = Real.exp (β * z j) * Real.exp (β * c) :=
    fun j => by rw [mul_add, Real.exp_add]
  simp_rw [hterm, ← Finset.sum_mul]
  exact mul_div_mul_right _ _ (Real.exp_pos (β * c)).ne'

theorem log_softmax [Nonempty ι] (β : ℝ) (z : ι → ℝ) (i : ι) :
    Real.log (softmax β z i) = β * z i - Real.log (∑ j : ι, Real.exp (β * z j)) := by
  unfold softmax
  rw [Real.log_div (Real.exp_pos _).ne' (softmax_denom_pos β z).ne', Real.log_exp]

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
            Finset.sum_le_sum fun a ha => Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_left (hmax a ha) hβ.le)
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

/-- **Exact LogSumExp–Max Tropical Sandwich:**
For `β > 0` and `M = max_i z_i`, `M ≤ logSumExp β z ≤ M + log |ι| / β`. -/
theorem logSumExp_sandwich [Nonempty ι] {β : ℝ} (hβ : 0 < β) (z : ι → ℝ) :
    let M := Finset.univ.sup' Finset.univ_nonempty z
    M ≤ logSumExp β z ∧ logSumExp β z ≤ M + Real.log (Fintype.card ι : ℝ) / β := by
  intro M
  obtain ⟨i₀, hi₀_mem, hi₀⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty z
  have h := finset_lse_sandwich Finset.univ z hi₀_mem
    (fun i hi => hi₀ ▸ Finset.le_sup' z hi) hβ
  simpa [logSumExp, M, hi₀] using h

/-- **Exact Upper-Bound Equality Characterization:**
`logSumExp β z = M + log |ι| / β` if and only if `z` is constant (`∀ i, z i = M`). -/
theorem logSumExp_eq_upper_iff_const [Nonempty ι] {β : ℝ} (hβ : 0 < β) (z : ι → ℝ) :
    let M := Finset.univ.sup' Finset.univ_nonempty z
    logSumExp β z = M + Real.log (Fintype.card ι : ℝ) / β ↔ ∀ i : ι, z i = M := by
  intro M
  have hden_pos : 0 < ∑ i : ι, Real.exp (β * z i) := softmax_denom_pos β z
  have hN_pos : (0 : ℝ) < (Fintype.card ι : ℝ) := Nat.cast_pos.mpr Fintype.card_pos
  constructor
  · intro heq
    have hlog_eq : Real.log (∑ i : ι, Real.exp (β * z i)) =
        Real.log ((Fintype.card ι : ℝ) * Real.exp (β * M)) := by
      rw [Real.log_mul hN_pos.ne' (Real.exp_pos _).ne', Real.log_exp]
      unfold logSumExp at heq
      have hmul := congrArg (fun t => β * t) heq
      have h1 : β * (β⁻¹ * Real.log (∑ i : ι, Real.exp (β * z i))) =
          Real.log (∑ i : ι, Real.exp (β * z i)) := by field_simp [hβ.ne']
      have h2 : β * (M + Real.log (Fintype.card ι : ℝ) / β) =
          Real.log (Fintype.card ι : ℝ) + β * M := by field_simp [hβ.ne']; ring
      linarith
    have hsum_eq : ∑ i : ι, Real.exp (β * z i) = ∑ _i : ι, Real.exp (β * M) := by
      simpa using Real.log_injOn_pos (Set.mem_Ioi.mpr hden_pos)
        (Set.mem_Ioi.mpr (mul_pos hN_pos (Real.exp_pos _))) hlog_eq
    have hpt := (Finset.sum_eq_sum_iff_of_le fun i _ =>
      Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_left (Finset.le_sup' z (Finset.mem_univ i)) hβ.le)).mp hsum_eq
    exact fun i => mul_left_cancel₀ hβ.ne' (Real.exp_injective (hpt i (Finset.mem_univ i)))
  · intro hconst
    unfold logSumExp
    have hsum : ∑ i : ι, Real.exp (β * z i) = (Fintype.card ι : ℝ) * Real.exp (β * M) := by simp [hconst]
    rw [hsum, Real.log_mul hN_pos.ne' (Real.exp_pos _).ne', Real.log_exp]
    field_simp [hβ.ne']; ring

/-- Tropical limit: `logSumExp β z → max_i z_i` as `β → ∞`. -/
theorem logSumExp_tendsto_max [Nonempty ι] (z : ι → ℝ) :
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

/-- **Hypersimplex `powersetCard k` Tropical Sandwich on `TopKCone W S`:**
For any `x ∈ TopKCone W S` and `β > 0`, the `k`-th elementary symmetric LogSumExp
`hypersimplexLSE S.card β (⟨W ·, x⟩)` sandwiches the exact Top-`k` sum `∑_{i ∈ S} ⟨W_i, x⟩`
with additive slack at most `log (|ι|.choose |S|) / β`. -/
theorem hypersimplexLSE_sandwich [DecidableEq ι] {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] (W : ι → V) (S : Finset ι) {x : V} (hx : x ∈ TopKCone W S)
    {β : ℝ} (hβ : 0 < β) :
    let z : ι → ℝ := fun i => inner ℝ (W i) x
    (∑ i ∈ S, z i) ≤ hypersimplexLSE S.card β z ∧
      hypersimplexLSE S.card β z ≤
        (∑ i ∈ S, z i) + Real.log ((Fintype.card ι).choose S.card : ℝ) / β := by
  intro z
  let P : Finset (Finset ι) := (Finset.univ : Finset ι).powersetCard S.card
  have hS_mem : S ∈ P := Finset.mem_powersetCard.mpr ⟨Finset.subset_univ S, rfl⟩
  have hmax : ∀ T ∈ P, ∑ j ∈ T, z j ≤ ∑ i ∈ S, z i := fun T hT => by
    by_cases hEq : T = S
    · subst hEq; exact le_rfl
    · exact ((mem_topKCone_iff_hypersimplex_normal W S x).mp hx T (Finset.mem_powersetCard.mp hT).2 hEq).le
  have h := finset_lse_sandwich P (fun T => ∑ i ∈ T, z i) hS_mem hmax hβ
  simpa [hypersimplexLSE, P, Finset.card_powersetCard] using h

/-- Tropical limit of the hypersimplex smoothing on `TopKCone W S` as `β → ∞`. -/
theorem hypersimplexLSE_tendsto [DecidableEq ι] {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] (W : ι → V) (S : Finset ι) {x : V} (hx : x ∈ TopKCone W S) :
    Filter.Tendsto (fun β : ℝ => hypersimplexLSE S.card β (fun i => inner ℝ (W i) x))
      Filter.atTop (nhds (∑ i ∈ S, inner ℝ (W i) x)) := by
  let M := ∑ i ∈ S, inner ℝ (W i) x
  have hupper : Filter.Tendsto
      (fun β : ℝ => M + Real.log ((Fintype.card ι).choose S.card : ℝ) / β)
      Filter.atTop (nhds M) := by
    simpa [add_zero] using (tendsto_const_nhds (x := M)).add
      ((tendsto_const_nhds (x := Real.log ((Fintype.card ι).choose S.card : ℝ))).div_atTop
        Filter.tendsto_id)
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hupper ?_ ?_
  · filter_upwards [Filter.eventually_gt_atTop (0 : ℝ)] with β hβ; exact (hypersimplexLSE_sandwich W S hx hβ).1
  · filter_upwards [Filter.eventually_gt_atTop (0 : ℝ)] with β hβ; exact (hypersimplexLSE_sandwich W S hx hβ).2

end SoftmaxAndLSE

section MassConcentration

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- Grouping `m > 0` equal runner-up logits `s` against a top logit `u` yields exact softmax share
`1 / (1 + m * exp(s - u))`. -/
theorem multiplicity_softmax_share (s u m : ℝ) (_hm : 0 < m) :
    Real.exp u / (m * Real.exp s + Real.exp u) = 1 / (1 + m * Real.exp (s - u)) := by
  rw [Real.exp_sub]
  have hu := Real.exp_pos u
  have hs := Real.exp_pos s
  field_simp
  ring

/-- Standard basis one-hot vector `e_{i₀}` on `ι`. -/
def oneHot (i₀ i : ι) : ℝ :=
  if i = i₀ then 1 else 0

/-- `ℓ₁` distance `∑_i |p i - q i|` on `ι → ℝ`. -/
def l1Dist (p q : ι → ℝ) : ℝ :=
  ∑ i : ι, |p i - q i|

omit [DecidableEq ι] in
theorem l1Dist_nonneg (p q : ι → ℝ) : 0 ≤ l1Dist p q :=
  Finset.sum_nonneg fun _ _ => abs_nonneg _

/-- **Exact Top-1 `ℓ₁` Identity:** For any softmax vector `p = softmax β z`,
`‖p - e_{i₀}‖₁ = 2 (1 - p i₀)`. -/
theorem softmax_l1_oneHot_eq [Nonempty ι] (β : ℝ) (z : ι → ℝ) (i₀ : ι) :
    l1Dist (softmax β z) (oneHot i₀) = 2 * (1 - softmax β z i₀) := by
  unfold l1Dist
  rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i₀)]
  have hi₀ : |softmax β z i₀ - oneHot i₀ i₀| = 1 - softmax β z i₀ := by
    simp only [oneHot, ↓reduceIte]
    rw [abs_of_nonpos (sub_nonpos.mpr (softmax_le_one β z i₀))]; ring
  have hrest : ∑ j ∈ Finset.univ.erase i₀, |softmax β z j - oneHot i₀ j| =
      ∑ j ∈ Finset.univ.erase i₀, softmax β z j :=
    Finset.sum_congr rfl fun j hj => by
      simp only [oneHot, (Finset.mem_erase.mp hj).1, ↓reduceIte, sub_zero]
      exact abs_of_pos (softmax_pos β z j)
  have hsum_rest : ∑ j ∈ Finset.univ.erase i₀, softmax β z j = 1 - softmax β z i₀ := by
    have htot := softmax_sum_one β z
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i₀)] at htot; linarith
  rw [hi₀, hrest, hsum_rest]; ring

/-- **Multiplicity-Tight Top-1 Probability Lower Bound:**
If `Δ ≤ z i₀ - z j` for every `j ≠ i₀` and `0 ≤ β`, then
`exp (β * Δ) / ((N - 1) + exp (β * Δ)) ≤ softmax β z i₀`. -/
theorem softmax_top1_ge [Nonempty ι] {β Δ : ℝ} (hβ : 0 ≤ β) (z : ι → ℝ) (i₀ : ι)
    (hgap : ∀ j : ι, j ≠ i₀ → Δ ≤ z i₀ - z j) :
    Real.exp (β * Δ) / (((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ)) ≤ softmax β z i₀ := by
  have hN1_nonneg : (0 : ℝ) ≤ (Fintype.card ι : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (Fintype.card ι : ℝ) := Nat.one_le_cast.mpr Fintype.card_pos; linarith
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
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i₀)]; linarith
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

/-- **Multiplicity-Tight Top-1 `ℓ₁` Upper Bound:**
`‖A_β(z) - e_{i₀}‖₁ ≤ 2 (N - 1) / ((N - 1) + exp (β * Δ))`. -/
theorem softmax_l1_oneHot_le [Nonempty ι] {β Δ : ℝ} (hβ : 0 ≤ β) (z : ι → ℝ) (i₀ : ι)
    (hgap : ∀ j : ι, j ≠ i₀ → Δ ≤ z i₀ - z j) :
    l1Dist (softmax β z) (oneHot i₀) ≤
      2 * ((Fintype.card ι : ℝ) - 1) / (((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ)) := by
  rw [softmax_l1_oneHot_eq]
  have hge := softmax_top1_ge hβ z i₀ hgap
  have hN1_nonneg : (0 : ℝ) ≤ (Fintype.card ι : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (Fintype.card ι : ℝ) := Nat.one_le_cast.mpr Fintype.card_pos; linarith
  have hrhs_pos : 0 < ((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ) := by
    linarith [Real.exp_pos (β * Δ)]
  have hsub : 2 * (1 - Real.exp (β * Δ) / (((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ))) =
      2 * ((Fintype.card ι : ℝ) - 1) / (((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ)) := by
    field_simp [hrhs_pos.ne']; ring
  linarith

/-- Uniform runner-up tie configuration: `z i₀ = u` and `z j = u - Δ` for all `j ≠ i₀`. -/
def uniformTieLogits (i₀ : ι) (u Δ : ℝ) (j : ι) : ℝ :=
  if j = i₀ then u else u - Δ

/-- **Exact Tie Attainment via `multiplicity_softmax_share`:**
At `uniformTieLogits i₀ u Δ` with `1 < |ι|`, `softmax β z i₀` equals the exact closed form
`1 / (1 + (N - 1) exp(-β Δ)) = exp(β Δ) / ((N - 1) + exp(β Δ))`. -/
theorem softmax_top1_tie_eq (hcard : 1 < Fintype.card ι) (β u Δ : ℝ) (i₀ : ι) :
    softmax β (uniformTieLogits i₀ u Δ) i₀ =
      1 / (1 + ((Fintype.card ι : ℝ) - 1) * Real.exp (-(β * Δ))) ∧
    softmax β (uniformTieLogits i₀ u Δ) i₀ =
      Real.exp (β * Δ) / (((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ)) := by
  have hN1_pos : (0 : ℝ) < (Fintype.card ι : ℝ) - 1 := by
    have : (1 : ℝ) < (Fintype.card ι : ℝ) := by exact_mod_cast hcard
    linarith
  have hcard_erase : ((Finset.univ.erase i₀).card : ℝ) = (Fintype.card ι : ℝ) - 1 := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ i₀), Finset.card_univ,
      Nat.cast_sub (Nat.le_of_lt hcard), Nat.cast_one]
  have hden : ∑ j : ι, Real.exp (β * uniformTieLogits i₀ u Δ j) =
      ((Fintype.card ι : ℝ) - 1) * Real.exp (β * (u - Δ)) + Real.exp (β * u) := by
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i₀)]
    have hrest : ∑ j ∈ Finset.univ.erase i₀, Real.exp (β * uniformTieLogits i₀ u Δ j) =
        ((Fintype.card ι : ℝ) - 1) * Real.exp (β * (u - Δ)) := by
      rw [Finset.sum_congr rfl (g := fun _ => Real.exp (β * (u - Δ)))
        fun j hj => by simp [uniformTieLogits, (Finset.mem_erase.mp hj).1],
        Finset.sum_const, nsmul_eq_mul, hcard_erase]
    rw [hrest]; simp only [uniformTieLogits, ↓reduceIte]; ring
  have hshare := multiplicity_softmax_share
    (β * (u - Δ)) (β * u) ((Fintype.card ι : ℝ) - 1) hN1_pos
  rw [show β * (u - Δ) - β * u = -(β * Δ) by ring] at hshare
  have h1 : softmax β (uniformTieLogits i₀ u Δ) i₀ =
      1 / (1 + ((Fintype.card ι : ℝ) - 1) * Real.exp (-(β * Δ))) := by
    unfold softmax; rw [hden]; simpa [uniformTieLogits] using hshare
  refine ⟨h1, ?_⟩
  rw [h1, div_eq_div_iff (by positivity : (0 : ℝ) < 1 + ((Fintype.card ι : ℝ) - 1) * Real.exp (-(β * Δ))).ne'
    (by positivity : (0 : ℝ) < ((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ)).ne']
  have hexp_mul : Real.exp (-(β * Δ)) * Real.exp (β * Δ) = 1 := by rw [← Real.exp_add]; simp
  linear_combination ((Fintype.card ι : ℝ) - 1) * hexp_mul.symm

/-- **Exact `ℓ₁` Bound Attainment at Uniform Runner-Up Tie:**
`‖A_β(z_tie) - e_{i₀}‖₁ = 2 (N - 1) / ((N - 1) + exp (β * Δ))` with zero slack. -/
theorem softmax_l1_oneHot_tie_eq (hcard : 1 < Fintype.card ι) (β u Δ : ℝ) (i₀ : ι) :
    l1Dist (softmax β (uniformTieLogits i₀ u Δ)) (oneHot i₀) =
      2 * ((Fintype.card ι : ℝ) - 1) / (((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ)) := by
  haveI : Nonempty ι := Fintype.card_pos_iff.mp (Nat.zero_lt_of_lt hcard)
  rw [softmax_l1_oneHot_eq, (softmax_top1_tie_eq hcard β u Δ i₀).2]
  have hN1_pos : (0 : ℝ) < (Fintype.card ι : ℝ) - 1 := by
    have : (1 : ℝ) < (Fintype.card ι : ℝ) := by exact_mod_cast hcard
    linarith
  field_simp [(by positivity : (0 : ℝ) < ((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ)).ne']; ring

/-- **Generalized Top-`k` Softmax Mass Concentration:**
For any nonempty subset `S` with margin `Δ ≤ z i - z j` (`i ∈ S, j ∉ S`) and `0 ≤ β`,
`∑_{i ∈ S} softmax β z i ≥ k / (k + (N - k) exp(-β Δ))`. -/
theorem softmax_topk_mass_ge {β Δ : ℝ} (hβ : 0 ≤ β) (z : ι → ℝ) (S : Finset ι)
    (hS : S.Nonempty) (hgap : ∀ i ∈ S, ∀ j ∉ S, Δ ≤ z i - z j) :
    (S.card : ℝ) / ((S.card : ℝ) + (Sᶜ.card : ℝ) * Real.exp (-(β * Δ))) ≤
      ∑ i ∈ S, softmax β z i := by
  obtain ⟨i_min, hi_min_mem, hi_min_eq⟩ := Finset.exists_mem_eq_inf' hS z
  let A : ℝ := ∑ i ∈ S, Real.exp (β * z i)
  let B : ℝ := ∑ j ∈ Sᶜ, Real.exp (β * z j)
  let E : ℝ := Real.exp (β * z i_min)
  have hE_pos : 0 < E := Real.exp_pos _
  have hA_ge : (S.card : ℝ) * E ≤ A := by
    calc (S.card : ℝ) * E = ∑ _i ∈ S, E := by simp
      _ ≤ ∑ i ∈ S, Real.exp (β * z i) := Finset.sum_le_sum fun i hi =>
          Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_left (hi_min_eq ▸ Finset.inf'_le z hi) hβ)
  have hB_le : B ≤ (Sᶜ.card : ℝ) * E * Real.exp (-(β * Δ)) := by
    calc B ≤ ∑ _j ∈ Sᶜ, E * Real.exp (-(β * Δ)) := Finset.sum_le_sum fun j hj => by
          have hle : z j ≤ z i_min - Δ := by linarith [hgap i_min hi_min_mem j (Finset.mem_compl.mp hj)]
          have hmul : β * z j ≤ β * z i_min + -(β * Δ) := by
            linarith [mul_le_mul_of_nonneg_left hle hβ]
          rw [← Real.exp_add]; exact Real.exp_le_exp.mpr hmul
      _ = (Sᶜ.card : ℝ) * E * Real.exp (-(β * Δ)) := by simp [mul_assoc]
  have hA_pos : 0 < A := Finset.sum_pos (fun _ _ => Real.exp_pos _) hS
  have hB_nonneg : 0 ≤ B := Finset.sum_nonneg fun _ _ => (Real.exp_pos _).le
  have hS_pos : (0 : ℝ) < (S.card : ℝ) := Nat.cast_pos.mpr (Finset.card_pos.mpr hS)
  have hmass_eq : ∑ i ∈ S, softmax β z i = A / (A + B) := by
    unfold softmax; rw [← Finset.sum_div, ← Finset.sum_add_sum_compl S]
  rw [hmass_eq, div_le_div_iff₀ (by positivity) (by linarith)]
  have hcross := mul_le_mul hA_ge hB_le hB_nonneg (by positivity)
  have hcancel : (S.card : ℝ) * B ≤ A * ((Sᶜ.card : ℝ) * Real.exp (-(β * Δ))) :=
    le_of_mul_le_mul_left (by linarith) hE_pos
  linarith

/-- **Generalized Top-`k` Tail Upper Bound:**
`1 - ∑_{i ∈ S} softmax β z i ≤ (N - k) exp(-β Δ) / (k + (N - k) exp(-β Δ))`. -/
theorem softmax_topk_tail_le {β Δ : ℝ} (hβ : 0 ≤ β) (z : ι → ℝ) (S : Finset ι)
    (hS : S.Nonempty) (hgap : ∀ i ∈ S, ∀ j ∉ S, Δ ≤ z i - z j) :
    1 - ∑ i ∈ S, softmax β z i ≤
      ((Sᶜ.card : ℝ) * Real.exp (-(β * Δ))) /
        ((S.card : ℝ) + (Sᶜ.card : ℝ) * Real.exp (-(β * Δ))) := by
  have hge := softmax_topk_mass_ge hβ z S hS hgap
  have hS_pos : (0 : ℝ) < (S.card : ℝ) := Nat.cast_pos.mpr (Finset.card_pos.mpr hS)
  have hden_pos : 0 < (S.card : ℝ) + (Sᶜ.card : ℝ) * Real.exp (-(β * Δ)) := by positivity
  have hsub : 1 - (S.card : ℝ) / ((S.card : ℝ) + (Sᶜ.card : ℝ) * Real.exp (-(β * Δ))) =
      ((Sᶜ.card : ℝ) * Real.exp (-(β * Δ))) /
        ((S.card : ℝ) + (Sᶜ.card : ℝ) * Real.exp (-(β * Δ))) := by
    field_simp [hden_pos.ne']; ring
  linarith

/-- Two-level Top-`k` uniform split: `z i = u` for `i ∈ S` and `z j = u - Δ` for `j ∉ S`. -/
def uniformTopKLogits (S : Finset ι) (u Δ : ℝ) (i : ι) : ℝ :=
  if i ∈ S then u else u - Δ

/-- **Exact Attainment of Top-`k` Mass & Tail Bounds at `uniformTopKLogits`:**
Both `softmax_topk_mass_ge` and `softmax_topk_tail_le` hold with exact equality. -/
theorem softmax_topk_tie_eq (S : Finset ι) (hS : S.Nonempty) (β u Δ : ℝ) :
    ∑ i ∈ S, softmax β (uniformTopKLogits S u Δ) i =
      (S.card : ℝ) / ((S.card : ℝ) + (Sᶜ.card : ℝ) * Real.exp (-(β * Δ))) := by
  have hA : ∑ i ∈ S, Real.exp (β * uniformTopKLogits S u Δ i) = (S.card : ℝ) * Real.exp (β * u) := by
    rw [Finset.sum_congr rfl (g := fun _ => Real.exp (β * u))
      fun i hi => by simp [uniformTopKLogits, hi]]; simp
  have hB : ∑ j ∈ Sᶜ, Real.exp (β * uniformTopKLogits S u Δ j) =
      (Sᶜ.card : ℝ) * Real.exp (β * u) * Real.exp (-(β * Δ)) := by
    rw [Finset.sum_congr rfl (g := fun _ => Real.exp (β * u) * Real.exp (-(β * Δ))) fun j hj => by
      simp only [uniformTopKLogits, Finset.mem_compl.mp hj, ↓reduceIte]
      rw [← Real.exp_add]; congr 1; ring]
    simp [mul_assoc]
  have hden : ∑ j : ι, Real.exp (β * uniformTopKLogits S u Δ j) =
      ((S.card : ℝ) + (Sᶜ.card : ℝ) * Real.exp (-(β * Δ))) * Real.exp (β * u) := by
    rw [← Finset.sum_add_sum_compl S, hA, hB]; ring
  unfold softmax
  rw [← Finset.sum_div, hA, hden]
  have hS_pos : (0 : ℝ) < (S.card : ℝ) := Nat.cast_pos.mpr (Finset.card_pos.mpr hS)
  field_simp [(by positivity : 0 < (S.card : ℝ) + (Sᶜ.card : ℝ) * Real.exp (-(β * Δ))).ne',
    (Real.exp_pos (β * u)).ne']

end MassConcentration

section UniformBallConvergence

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- Minimum cross-boundary wall-normal norm `m_min = min_{i ∈ S, j ∉ S} ‖W_i - W_j‖`. -/
noncomputable def minWallNorm (W : ι → V) (S : Finset ι) (hwall : (wallPairs S).Nonempty) : ℝ :=
  (wallPairs S).inf' hwall (fun p => ‖W p.1 - W p.2‖)

theorem minWallNorm_pos {W : ι → V} {S : Finset ι} (hwall : (wallPairs S).Nonempty)
    {x : V} (hx : x ∈ TopKCone W S) :
    0 < minWallNorm W S hwall := by
  rw [minWallNorm, Finset.lt_inf'_iff]
  intro p hp; rw [mem_wallPairs_iff] at hp
  exact wallNormal_norm_pos_of_mem_topKCone hx hp.1 hp.2

/-- **Uniform Closed-Ball Margin Lower Bound:**
Inside any closed Euclidean ball `‖δ‖ ≤ r < r*(x, S)`, every cross-boundary logit gap
`⟨W_i - W_j, x + δ⟩` is uniformly bounded below by `(r*(x, S) - r) * m_min > 0`. -/
theorem closedBall_margin_lower {W : ι → V} {S : Finset ι} (hwall : (wallPairs S).Nonempty)
    {x δ : V} (hx : x ∈ TopKCone W S) {r : ℝ} (hr : r < topKRadius W S hwall x) (hδ : ‖δ‖ ≤ r)
    {i j : ι} (hi : i ∈ S) (hj : j ∉ S) :
    (topKRadius W S hwall x - r) * minWallNorm W S hwall ≤
      inner ℝ (W i) (x + δ) - inner ℝ (W j) (x + δ) := by
  have hp : (i, j) ∈ wallPairs S := (mem_wallPairs_iff S (i, j)).mpr ⟨hi, hj⟩
  have hnorm_pos := wallNormal_norm_pos_of_mem_topKCone hx hi hj
  have hrad_le : topKRadius W S hwall x ≤ wallDist W x (i, j) := Finset.inf'_le (wallDist W x) hp
  have hinner_x : ‖W i - W j‖ * topKRadius W S hwall x ≤ inner ℝ (W i - W j) x := by
    have h := (le_div_iff₀ hnorm_pos).mp hrad_le; linarith
  have hcs : -inner ℝ (W i - W j) δ ≤ ‖W i - W j‖ * ‖δ‖ :=
    le_trans (neg_le_abs _) (abs_real_inner_le_norm (W i - W j) δ)
  have hnorm_δ := mul_le_mul_of_nonneg_left hδ hnorm_pos.le
  have hstep1 : (topKRadius W S hwall x - r) * ‖W i - W j‖ ≤ inner ℝ (W i - W j) (x + δ) := by
    rw [inner_add_right]; linarith
  have hstep2 := mul_le_mul_of_nonneg_left
    (Finset.inf'_le (fun p : ι × ι => ‖W p.1 - W p.2‖) hp) (by linarith : 0 ≤ topKRadius W S hwall x - r)
  rw [← inner_sub_left]; exact le_trans hstep2 hstep1

private theorem exp_ge_of_inv_mul_log_le {Δ a β : ℝ} (hΔ : 0 < Δ) (ha : 0 < a)
    (hβ : Δ⁻¹ * Real.log a ≤ β) : a ≤ Real.exp (β * Δ) := by
  have hlog : Real.log a ≤ β * Δ := by
    have hmul := mul_le_mul_of_nonneg_left hβ hΔ.le
    have hsimp : Δ * (Δ⁻¹ * Real.log a) = Real.log a := by field_simp [hΔ.ne']
    linarith
  calc a = Real.exp (Real.log a) := (Real.exp_log ha).symm
    _ ≤ Real.exp (β * Δ) := Real.exp_le_exp.mpr hlog

/-- **Certified Uniform-Ball Top-1 Tropical Convergence:**
For `x ∈ TopKCone W {i₀}` (`1 < |ι|`), any closed ball radius `r < r*(x, {i₀})`, any target `ℓ₁`
error `0 < ε < 2`, and any `β ≥ 0` above the explicit logarithmic threshold
`((r* - r) * m_min)⁻¹ * log ((N - 1) * (2 - ε) / ε)`, EVERY point `x + δ` with `‖δ‖ ≤ r` satisfies
`‖softmax β (W (x + δ)) - e_{i₀}‖₁ ≤ ε` uniformly. -/
theorem certified_uniform_ball_top1_l1 {W : ι → V} {i₀ : ι} (hcard : 1 < Fintype.card ι)
    (hwall : (wallPairs ({i₀} : Finset ι)).Nonempty)
    {x : V} (hx : x ∈ TopKCone W {i₀}) {r ε β : ℝ}
    (hr : r < topKRadius W {i₀} hwall x) (hε0 : 0 < ε) (hε2 : ε < 2) (hβ0 : 0 ≤ β)
    (hβ : ((topKRadius W {i₀} hwall x - r) * minWallNorm W {i₀} hwall)⁻¹ *
      Real.log ((((Fintype.card ι : ℝ) - 1) * (2 - ε)) / ε) ≤ β) :
    ∀ δ : V, ‖δ‖ ≤ r →
      l1Dist (softmax β (fun j => inner ℝ (W j) (x + δ))) (oneHot i₀) ≤ ε := by
  haveI : Nonempty ι := Fintype.card_pos_iff.mp (Nat.zero_lt_of_lt hcard)
  let Δ : ℝ := (topKRadius W {i₀} hwall x - r) * minWallNorm W {i₀} hwall
  have hΔ_pos : 0 < Δ := mul_pos (by linarith) (minWallNorm_pos hwall hx)
  have hN1_pos : (0 : ℝ) < (Fintype.card ι : ℝ) - 1 := by
    have : (1 : ℝ) < (Fintype.card ι : ℝ) := by exact_mod_cast hcard
    linarith
  have hexp_ge := exp_ge_of_inv_mul_log_le hΔ_pos
    (div_pos (mul_pos hN1_pos (by linarith)) hε0) hβ
  have hbound_ε :
      2 * ((Fintype.card ι : ℝ) - 1) / (((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ)) ≤ ε := by
    rw [div_le_iff₀ (by positivity)]
    linarith [(div_le_iff₀ hε0).mp hexp_ge]
  intro δ hδ
  exact le_trans (softmax_l1_oneHot_le hβ0 _ i₀ fun j hj =>
    closedBall_margin_lower hwall hx hr hδ (Finset.mem_singleton_self i₀) (by simp [hj])) hbound_ε

/-- Uniform convergence over `Metric.closedBall x r`: for every `ε > 0`, there is a single finite
inverse temperature `β₀` making `‖softmax β (W y) - e_{i₀}‖₁ ≤ ε` across the ENTIRE closed ball. -/
theorem top1_softmax_closedBall_uniform_converges {W : ι → V} {i₀ : ι}
    (hcard : 1 < Fintype.card ι) (hwall : (wallPairs ({i₀} : Finset ι)).Nonempty)
    {x : V} (hx : x ∈ TopKCone W {i₀}) {r : ℝ} (hr : r < topKRadius W {i₀} hwall x) :
    ∀ ε : ℝ, 0 < ε →
      ∃ β₀ : ℝ, ∀ β : ℝ, β₀ ≤ β → ∀ y ∈ Metric.closedBall x r,
        l1Dist (softmax β (fun j => inner ℝ (W j) y)) (oneHot i₀) ≤ ε := by
  intro ε hε
  let ε' : ℝ := min ε 1
  refine ⟨max 0 (((topKRadius W {i₀} hwall x - r) * minWallNorm W {i₀} hwall)⁻¹ *
    Real.log ((((Fintype.card ι : ℝ) - 1) * (2 - ε')) / ε')), fun β hβ y hy => ?_⟩
  have hle := certified_uniform_ball_top1_l1 hcard hwall hx hr (lt_min hε zero_lt_one)
    (lt_of_le_of_lt (min_le_right ε 1) (by norm_num)) (le_trans (le_max_left _ _) hβ)
    (le_trans (le_max_right _ _) hβ) (y - x) (by simpa [Metric.mem_closedBall, dist_eq_norm] using hy)
  rw [add_sub_cancel] at hle
  exact le_trans hle (min_le_left ε 1)

/-- Pointwise `Filter.Tendsto` tropical convergence to `e_{i₀}` at every point in `Metric.closedBall x r`. -/
theorem top1_softmax_tendsto_oneHot {W : ι → V} {i₀ : ι} (hcard : 1 < Fintype.card ι)
    (hwall : (wallPairs ({i₀} : Finset ι)).Nonempty) {x : V} (hx : x ∈ TopKCone W {i₀})
    {r : ℝ} (hr : r < topKRadius W {i₀} hwall x) {y : V} (hy : y ∈ Metric.closedBall x r) :
    Filter.Tendsto (fun β : ℝ => l1Dist (softmax β (fun j => inner ℝ (W j) y)) (oneHot i₀))
      Filter.atTop (nhds 0) := by
  rw [Metric.tendsto_atTop]
  intro ε hε
  obtain ⟨β₀, hβ₀⟩ := top1_softmax_closedBall_uniform_converges hcard hwall hx hr (ε / 2) (half_pos hε)
  refine ⟨β₀, fun β hβ => ?_⟩
  rw [Real.dist_eq, sub_zero, abs_of_nonneg (l1Dist_nonneg _ _)]
  linarith [hβ₀ β hβ y hy]

/-- **Certified Uniform-Ball General Top-`k` Tail Concentration:**
For any nontrivial `S` (`(wallPairs S).Nonempty`), `x ∈ TopKCone W S`, `r < r*(x, S)`, `0 < ε < 1`,
and `β ≥ 0` above `((r* - r) * m_min)⁻¹ * log ((|Sᶜ| * (1 - ε)) / (|S| * ε))`, EVERY `x + δ`
with `‖δ‖ ≤ r` has Top-`k` probability tail `1 - ∑_{i ∈ S} softmax β (W (x + δ)) i ≤ ε`. -/
theorem certified_uniform_ball_topk_tail {W : ι → V} {S : Finset ι}
    (hwall : (wallPairs S).Nonempty) {x : V} (hx : x ∈ TopKCone W S) {r ε β : ℝ}
    (hr : r < topKRadius W S hwall x) (hε0 : 0 < ε) (hε1 : ε < 1) (hβ0 : 0 ≤ β)
    (hβ : ((topKRadius W S hwall x - r) * minWallNorm W S hwall)⁻¹ *
      Real.log (((Sᶜ.card : ℝ) * (1 - ε)) / ((S.card : ℝ) * ε)) ≤ β) :
    ∀ δ : V, ‖δ‖ ≤ r →
      1 - ∑ i ∈ S, softmax β (fun j => inner ℝ (W j) (x + δ)) i ≤ ε := by
  have hS := ((wallPairs_nonempty_iff S).mp hwall).1
  have hSc := ((wallPairs_nonempty_iff S).mp hwall).2
  have hS_pos : (0 : ℝ) < (S.card : ℝ) := Nat.cast_pos.mpr (Finset.card_pos.mpr hS)
  have hSc_pos : (0 : ℝ) < (Sᶜ.card : ℝ) := Nat.cast_pos.mpr (Finset.card_pos.mpr hSc)
  let Δ : ℝ := (topKRadius W S hwall x - r) * minWallNorm W S hwall
  have hΔ_pos : 0 < Δ := mul_pos (by linarith) (minWallNorm_pos hwall hx)
  have hexp_ge := exp_ge_of_inv_mul_log_le hΔ_pos
    (div_pos (mul_pos hSc_pos (by linarith)) (mul_pos hS_pos hε0)) hβ
  have hbound_ε :
      ((Sᶜ.card : ℝ) * Real.exp (-(β * Δ))) /
        ((S.card : ℝ) + (Sᶜ.card : ℝ) * Real.exp (-(β * Δ))) ≤ ε := by
    rw [div_le_iff₀ (by positivity)]
    have hmul : (Sᶜ.card : ℝ) * (1 - ε) ≤ (S.card : ℝ) * ε * Real.exp (β * Δ) := by
      linarith [(div_le_iff₀ (mul_pos hS_pos hε0)).mp hexp_ge]
    have hmul_neg := mul_le_mul_of_nonneg_right hmul (Real.exp_pos (-(β * Δ))).le
    have hexp_cancel : Real.exp (β * Δ) * Real.exp (-(β * Δ)) = 1 := by rw [← Real.exp_add]; simp
    have hsimp : (S.card : ℝ) * ε * Real.exp (β * Δ) * Real.exp (-(β * Δ)) = (S.card : ℝ) * ε := by
      linear_combination ((S.card : ℝ) * ε) * hexp_cancel
    linarith
  intro δ hδ
  exact le_trans (softmax_topk_tail_le hβ0 _ S hS fun i hi j hj =>
    closedBall_margin_lower hwall hx hr hδ hi hj) hbound_ε

/-- Uniform Top-`k` tail convergence across the entire closed ball `Metric.closedBall x r`. -/
theorem topk_softmax_closedBall_uniform_converges {W : ι → V} {S : Finset ι}
    (hwall : (wallPairs S).Nonempty) {x : V} (hx : x ∈ TopKCone W S)
    {r : ℝ} (hr : r < topKRadius W S hwall x) :
    ∀ ε : ℝ, 0 < ε →
      ∃ β₀ : ℝ, ∀ β : ℝ, β₀ ≤ β → ∀ y ∈ Metric.closedBall x r,
        1 - ∑ i ∈ S, softmax β (fun j => inner ℝ (W j) y) i ≤ ε := by
  intro ε hε
  let ε' : ℝ := min ε (1 / 2)
  refine ⟨max 0 (((topKRadius W S hwall x - r) * minWallNorm W S hwall)⁻¹ *
    Real.log (((Sᶜ.card : ℝ) * (1 - ε')) / ((S.card : ℝ) * ε'))), fun β hβ y hy => ?_⟩
  have hle := certified_uniform_ball_topk_tail hwall hx hr (lt_min hε (by norm_num))
    (lt_of_le_of_lt (min_le_right ε (1 / 2)) (by norm_num)) (le_trans (le_max_left _ _) hβ)
    (le_trans (le_max_right _ _) hβ) (y - x) (by simpa [Metric.mem_closedBall, dist_eq_norm] using hy)
  rw [add_sub_cancel] at hle
  exact le_trans hle (min_le_left ε (1 / 2))

/-- Pointwise `Filter.Tendsto`: total Top-`k` softmax mass converges to `1` at every point in
`Metric.closedBall x r` as `β → ∞`. -/
theorem topk_softmax_mass_tendsto_one {W : ι → V} {S : Finset ι}
    (hwall : (wallPairs S).Nonempty) {x : V} (hx : x ∈ TopKCone W S)
    {r : ℝ} (hr : r < topKRadius W S hwall x) {y : V} (hy : y ∈ Metric.closedBall x r) :
    Filter.Tendsto (fun β : ℝ => ∑ i ∈ S, softmax β (fun j => inner ℝ (W j) y) i)
      Filter.atTop (nhds 1) := by
  haveI : Nonempty ι := let ⟨i, _⟩ := ((wallPairs_nonempty_iff S).mp hwall).1; ⟨i⟩
  rw [Metric.tendsto_atTop]
  intro ε hε
  obtain ⟨β₀, hβ₀⟩ := topk_softmax_closedBall_uniform_converges hwall hx hr (ε / 2) (half_pos hε)
  refine ⟨β₀, fun β hβ => ?_⟩
  have hsum_le_one : ∑ i ∈ S, softmax β (fun j => inner ℝ (W j) y) i ≤ 1 :=
    (Finset.sum_le_univ_sum_of_nonneg fun j => (softmax_pos β _ j).le).trans_eq (softmax_sum_one β _)
  rw [Real.dist_eq, abs_of_nonpos (sub_nonpos.mpr hsum_le_one)]
  linarith [hβ₀ β hβ y hy]

end UniformBallConvergence

section IntrinsicInteractionTemperature

variable {Q K : Type*}

/-- Temperature-`β` row-wise softmax `A_β(L)_{ij} = exp(β L_{ij}) / ∑_k exp(β L_{ik})`. -/
noncomputable def rowSoftmaxTemp [Fintype K] (β : ℝ) (L : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  softmax β (L i) j

/-- Row-centering operator `(M P_K)_{ij} = M_{ij} - (1/|K|) ∑_k M_{ik}`. -/
noncomputable def rowCenter [Fintype K] (M : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  M i j - (∑ k : K, M i k) / (Fintype.card K : ℝ)

/-- Column-centering operator `(P_Q M)_{ij} = M_{ij} - (1/|Q|) ∑_q M_{qj}`. -/
noncomputable def colCenter [Fintype Q] (M : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  M i j - (∑ q : Q, M q j) / (Fintype.card Q : ℝ)

/-- Double-centering operator `(P_Q M P_K)_{ij} = colCenter (rowCenter M) i j`. -/
noncomputable def doubleCenter [Fintype Q] [Fintype K] (M : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  colCenter (rowCenter M) i j

/-- Doubly-centered log-attention intrinsic interaction `C(A) = P_Q (log A) P_K`. -/
noncomputable def intrinsicInteraction [Fintype Q] [Fintype K] (A : Q → K → ℝ) : Q → K → ℝ :=
  doubleCenter (fun i j => Real.log (A i j))

/-- Alternating 2×2 four-corner interaction (discrete 4-cycle) of a matrix `M`. -/
def fourCorner (M : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) : ℝ :=
  M i₁ j₁ - M i₁ j₂ - M i₂ j₁ + M i₂ j₂

theorem rowCenter_log_rowSoftmaxTemp [Fintype K] [Nonempty K] (β : ℝ) (L : Q → K → ℝ)
    (i : Q) (j : K) :
    rowCenter (fun q k => Real.log (rowSoftmaxTemp β L q k)) i j = β * rowCenter L i j := by
  have hK : (Fintype.card K : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr Fintype.card_ne_zero
  unfold rowCenter rowSoftmaxTemp
  simp_rw [log_softmax]
  rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul, ← Finset.mul_sum]
  field_simp [hK]; ring

/-- **Exact Linear Temperature Scaling of Intrinsic Interaction:**
`C(A_β) = P_Q (log A_β) P_K = β • (P_Q L P_K)` identically for ALL `β : ℝ` (zero higher-order
temperature distortion). -/
theorem intrinsicInteraction_temp_eq_smul_logits [Fintype Q] [Fintype K] [Nonempty K]
    (β : ℝ) (L : Q → K → ℝ) (i : Q) (j : K) :
    intrinsicInteraction (rowSoftmaxTemp β L) i j = β * doubleCenter L i j := by
  unfold intrinsicInteraction doubleCenter colCenter
  simp_rw [rowCenter_log_rowSoftmaxTemp]
  rw [← Finset.mul_sum]; ring

/-- **Exact Scaling Relative to Unit Temperature (`C(A_β) = β • C(A_1)`).** -/
theorem intrinsicInteraction_temp_eq_smul_one [Fintype Q] [Fintype K] [Nonempty K]
    (β : ℝ) (L : Q → K → ℝ) (i : Q) (j : K) :
    intrinsicInteraction (rowSoftmaxTemp β L) i j =
      β * intrinsicInteraction (rowSoftmaxTemp 1 L) i j := by
  rw [intrinsicInteraction_temp_eq_smul_logits β L i j,
    intrinsicInteraction_temp_eq_smul_logits 1 L i j, one_mul]

/-- **Shift Invariance of Temperature-Scaled Intrinsic Interaction:**
Adding arbitrary query row shifts `r i` and key/sink column shifts `c j` leaves
`intrinsicInteraction (rowSoftmaxTemp β L)` identically unchanged. -/
theorem intrinsicInteraction_temp_shift_invariant [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    (β : ℝ) (L : Q → K → ℝ) (r : Q → ℝ) (c : K → ℝ) (i : Q) (j : K) :
    intrinsicInteraction (rowSoftmaxTemp β (fun q k => L q k + r q + c k)) i j =
      intrinsicInteraction (rowSoftmaxTemp β L) i j := by
  rw [intrinsicInteraction_temp_eq_smul_logits, intrinsicInteraction_temp_eq_smul_logits]
  congr 1
  have hK : (Fintype.card K : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr Fintype.card_ne_zero
  have hQ : (Fintype.card Q : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr Fintype.card_ne_zero
  have hrow : ∀ q k, rowCenter (fun q' k' => L q' k' + r q' + c k') q k =
      rowCenter L q k + (c k - (∑ l : K, c l) / (Fintype.card K : ℝ)) := fun q k => by
    unfold rowCenter
    simp only [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
    field_simp [hK]; ring
  unfold doubleCenter colCenter
  simp_rw [hrow]
  rw [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  field_simp [hQ]; ring

/-- **Exact Linear Temperature Scaling of 2×2 Log-Attention 4-Cycles:**
`fourCorner (log A_β) i₁ i₂ j₁ j₂ = β * fourCorner L i₁ i₂ j₁ j₂` identically for ALL `β : ℝ`. -/
theorem fourCorner_log_rowSoftmaxTemp_eq [Fintype K] [Nonempty K] (β : ℝ) (L : Q → K → ℝ)
    (i₁ i₂ : Q) (j₁ j₂ : K) :
    fourCorner (fun q k => Real.log (rowSoftmaxTemp β L q k)) i₁ i₂ j₁ j₂ =
      β * fourCorner L i₁ i₂ j₁ j₂ := by
  unfold fourCorner rowSoftmaxTemp; simp_rw [log_softmax]; ring

end IntrinsicInteractionTemperature

/-! ## Part VI — Neural Collapse (`NC1–NC4`): Simplex ETF Geometry & Maximum Certified `topKRadius` -/

section SimplexETF

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Folded linear readout logit `ℓ_k(ν) = ⟨a_k, ν⟩ + c_k`. -/
noncomputable def linearLogit {ι : Type*} (a : ι → E) (c : ι → ℝ) (k : ι) (ν : E) : ℝ :=
  inner ℝ (a k) ν + c k

/-- Strict linear greedy cell `G_k`: points where `k` strictly beats every rival `j ≠ k`. -/
def StrictGreedyCell {ι : Type*} (a : ι → E) (c : ι → ℝ) (k : ι) : Set E :=
  {ν : E | ∀ j : ι, j ≠ k → linearLogit a c j ν < linearLogit a c k ν}

/-- Closed linear greedy cell `C̄_k`: points where `k` achieves maximal logit (ties allowed). -/
def ClosedGreedyCell {ι : Type*} (a : ι → E) (c : ι → ℝ) (k : ι) : Set E :=
  {ν : E | ∀ j : ι, linearLogit a c j ν ≤ linearLogit a c k ν}

/-- Squared Welch coherence threshold `μ_W² = (M - d) / (d * (M - 1))`. -/
noncomputable def welchSq (d M : ℕ) : ℝ :=
  ((M : ℝ) - (d : ℝ)) / ((d : ℝ) * ((M : ℝ) - 1))

/-- A `K`-class family of unit-norm vectors in `E`. -/
def IsUnitFamily {K : ℕ} (w : Fin K → E) : Prop :=
  ∀ i : Fin K, ‖w i‖ = 1

/-- The Simplex Equiangular Tight Frame (`NC2`) off-diagonal inner product `-1 / (K - 1)`. -/
noncomputable def simplexCoherence (K : ℕ) : ℝ :=
  -(1 / ((K : ℝ) - 1))

/-- The Simplex ETF squared pairwise distance `2K / (K - 1)`. -/
noncomputable def simplexDistSq (K : ℕ) : ℝ :=
  2 * (K : ℝ) / ((K : ℝ) - 1)

/-- The unit-scale Simplex ETF certified wall-distance radius `√(K / (2(K - 1)))`. -/
noncomputable def simplexRadius (K : ℕ) : ℝ :=
  Real.sqrt ((K : ℝ) / (2 * ((K : ℝ) - 1)))

/-- A unit family `w : Fin K → E` forms a Simplex Equiangular Tight Frame (`NC2`):
every vector has unit norm and every distinct pair has inner product `-1 / (K - 1)`. -/
def IsSimplexETF {K : ℕ} (w : Fin K → E) : Prop :=
  IsUnitFamily w ∧ ∀ i j : Fin K, i ≠ j → inner ℝ (w i) (w j) = simplexCoherence K

private theorem cast_pos_of_one_le {K : ℕ} (hK : 1 ≤ K) : (0 : ℝ) < (K : ℝ) := by
  exact_mod_cast (show 0 < K by omega)

private theorem cast_sub_one_pos {K : ℕ} (hK : 2 ≤ K) : (0 : ℝ) < (K : ℝ) - 1 := by
  have h1 : (2 : ℝ) ≤ (K : ℝ) := by exact_mod_cast hK
  linarith

private theorem cast_pos_of_two_le {K : ℕ} (hK : 2 ≤ K) : (0 : ℝ) < (K : ℝ) := by
  have h1 : (2 : ℝ) ≤ (K : ℝ) := by exact_mod_cast hK
  linarith

theorem simplexRadius_pos {K : ℕ} (hK : 2 ≤ K) : 0 < simplexRadius K := by
  unfold simplexRadius
  exact Real.sqrt_pos.mpr
    (div_pos (cast_pos_of_two_le hK) (mul_pos two_pos (cast_sub_one_pos hK)))

theorem simplexRadius_sq {K : ℕ} (hK : 2 ≤ K) :
    (simplexRadius K) ^ 2 = (K : ℝ) / (2 * ((K : ℝ) - 1)) := by
  unfold simplexRadius
  exact Real.sq_sqrt (div_nonneg (cast_pos_of_two_le hK).le
    (mul_pos two_pos (cast_sub_one_pos hK)).le)

theorem norm_sub_sq_unit {u v : E} (hu : ‖u‖ = 1) (hv : ‖v‖ = 1) :
    ‖u - v‖ ^ 2 = 2 * (1 - inner ℝ u v) := by
  rw [norm_sub_sq_real, hu, hv]
  ring

theorem inner_lt_one_of_unit_ne {u v : E} (hu : ‖u‖ = 1) (hv : ‖v‖ = 1) (hne : u ≠ v) :
    inner ℝ u v < 1 := by
  have hpos : 0 < ‖u - v‖ ^ 2 := sq_pos_of_pos (norm_pos_iff.mpr (sub_ne_zero.mpr hne))
  rw [norm_sub_sq_unit hu hv] at hpos
  linarith

theorem inner_eq_one_iff_eq_of_unit {u v : E} (hu : ‖u‖ = 1) (hv : ‖v‖ = 1) :
    inner ℝ u v = 1 ↔ u = v := by
  constructor
  · intro h
    have hsq : ‖u - v‖ ^ 2 = 0 := by
      rw [norm_sub_sq_unit hu hv, h]
      ring
    have hnorm : ‖u - v‖ = 0 := by nlinarith [norm_nonneg (u - v)]
    exact sub_eq_zero.mp (norm_eq_zero.mp hnorm)
  · rintro rfl
    rw [real_inner_self_eq_norm_sq, hu]
    norm_num

/-- Exact expansion of `‖∑_i w_i‖²` into diagonal norms `K` plus off-diagonal inner products. -/
theorem sum_unit_norm_sq_eq {K : ℕ} {w : Fin K → E} (hunit : IsUnitFamily w) :
    ‖∑ i : Fin K, w i‖ ^ 2 =
      (K : ℝ) + ∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, inner ℝ (w i) (w j) := by
  rw [← real_inner_self_eq_norm_sq, sum_inner]
  have hsplit : ∀ i : Fin K,
      inner ℝ (w i) (∑ j : Fin K, w j) =
        1 + ∑ j ∈ Finset.univ.erase i, inner ℝ (w i) (w j) := by
    intro i
    rw [inner_sum, ← Finset.add_sum_erase Finset.univ (fun j => inner ℝ (w i) (w j))
      (Finset.mem_univ i), real_inner_self_eq_norm_sq, hunit i]
    norm_num
  simp_rw [hsplit, Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
    nsmul_eq_mul, mul_one]

/-- Off-diagonal Gram sum lower bound `∑_{i ≠ j} ⟨w_i, w_j⟩ ≥ -K`. -/
theorem sum_offdiag_inner_ge {K : ℕ} {w : Fin K → E} (hunit : IsUnitFamily w) :
    -(K : ℝ) ≤ ∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, inner ℝ (w i) (w j) := by
  have h0 : 0 ≤ ‖∑ i : Fin K, w i‖ ^ 2 := sq_nonneg _
  rw [sum_unit_norm_sq_eq hunit] at h0
  linarith

/-- Off-diagonal Gram sum equals `-K` if and only if the family is centered (`∑_i w_i = 0`). -/
theorem sum_offdiag_inner_eq_neg_iff {K : ℕ} {w : Fin K → E} (hunit : IsUnitFamily w) :
    (∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, inner ℝ (w i) (w j) = -(K : ℝ)) ↔
      ∑ i : Fin K, w i = 0 := by
  constructor
  · intro h
    have hsq : ‖∑ i : Fin K, w i‖ ^ 2 = 0 := by
      rw [sum_unit_norm_sq_eq hunit, h]
      ring
    exact norm_eq_zero.mp (by nlinarith [norm_nonneg (∑ i : Fin K, w i)])
  · intro hzero
    have hsq := sum_unit_norm_sq_eq hunit
    rw [hzero, norm_zero] at hsq
    linarith

private theorem erase_univ_nonempty_local {K : ℕ} (hK : 2 ≤ K) (i : Fin K) :
    (Finset.univ.erase i : Finset (Fin K)).Nonempty :=
  Finset.card_pos.mp (by
    rw [Finset.card_erase_of_mem (Finset.mem_univ i), Finset.card_univ, Fintype.card_fin]
    omega)

private theorem erase_univ_card_real_local {K : ℕ} (hK : 2 ≤ K) (i : Fin K) :
    ((Finset.univ.erase i : Finset (Fin K)).card : ℝ) = (K : ℝ) - 1 := by
  rw [Finset.card_erase_of_mem (Finset.mem_univ i), Finset.card_univ, Fintype.card_fin,
    Nat.cast_sub (by omega), Nat.cast_one]

private theorem sum_offdiag_const {K : ℕ} (hK : 2 ≤ K) (c : ℝ) :
    ∑ i : Fin K, ∑ _j ∈ Finset.univ.erase i, c = (K : ℝ) * ((K : ℝ) - 1) * c := by
  simp only [Finset.sum_const, nsmul_eq_mul, erase_univ_card_real_local hK, Finset.card_univ,
    Fintype.card_fin]
  ring

/-- Exact pairwise squared-distance identity:
`∑_{i ≠ j} ‖w_i - w_j‖² = 2K² - 2‖∑_i w_i‖²`. -/
theorem sum_offdiag_dist_sq_eq {K : ℕ} (hK : 2 ≤ K) {w : Fin K → E} (hunit : IsUnitFamily w) :
    ∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, ‖w i - w j‖ ^ 2 =
      2 * (K : ℝ) ^ 2 - 2 * ‖∑ i : Fin K, w i‖ ^ 2 := by
  have hterm : ∀ i j : Fin K, ‖w i - w j‖ ^ 2 = 2 - 2 * inner ℝ (w i) (w j) := by
    intro i j
    rw [norm_sub_sq_unit (hunit i) (hunit j)]
    ring
  simp_rw [hterm, Finset.sum_sub_distrib, ← Finset.mul_sum, sum_offdiag_const hK (2 : ℝ)]
  rw [sum_unit_norm_sq_eq hunit]
  ring

/-- **Simplex ETF Coherence Floor (`NC2`):** For every `K ≥ 2` unit family, there exists a distinct
pair `i ≠ j` with inner product at least `-1 / (K - 1)`. -/
theorem simplex_etf_coherence_floor {K : ℕ} (hK : 2 ≤ K) {w : Fin K → E} (hunit : IsUnitFamily w) :
    ∃ i j : Fin K, i ≠ j ∧ simplexCoherence K ≤ inner ℝ (w i) (w j) := by
  by_contra hnot
  have hlt : ∀ i : Fin K, ∀ j ∈ Finset.univ.erase i, inner ℝ (w i) (w j) < simplexCoherence K := by
    intro i j hj
    have hne : i ≠ j := (Finset.mem_erase.mp hj).1.symm
    exact lt_of_not_ge (fun hle => hnot ⟨i, j, hne, hle⟩)
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  have hne_i : (Finset.univ : Finset (Fin K)).Nonempty :=
    Finset.univ_nonempty_iff.mpr (Fin.pos_iff_nonempty.mp (by omega))
  have hsum_lt :
      ∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, inner ℝ (w i) (w j) <
        ∑ i : Fin K, ∑ _j ∈ Finset.univ.erase i, simplexCoherence K := by
    refine Finset.sum_lt_sum_of_nonempty hne_i (fun i _ => ?_)
    exact Finset.sum_lt_sum_of_nonempty (erase_univ_nonempty_local hK i) (fun j hj => hlt i j hj)
  rw [sum_offdiag_const hK (simplexCoherence K)] at hsum_lt
  have hrhs : (K : ℝ) * ((K : ℝ) - 1) * simplexCoherence K = -(K : ℝ) := by
    unfold simplexCoherence
    field_simp [hKm1.ne']
  have hge := sum_offdiag_inner_ge hunit
  linarith

/-- **Simplex ETF Max-Min Pairwise Distance Ceiling (`NC2`):** For every `K ≥ 2` unit family, there
exists a distinct pair `i ≠ j` with `‖w_i - w_j‖² ≤ 2K / (K - 1)`. -/
theorem simplex_etf_max_min_dist_sq {K : ℕ} (hK : 2 ≤ K) {w : Fin K → E} (hunit : IsUnitFamily w) :
    ∃ i j : Fin K, i ≠ j ∧ ‖w i - w j‖ ^ 2 ≤ simplexDistSq K := by
  obtain ⟨i, j, hne, hle⟩ := simplex_etf_coherence_floor hK hunit
  refine ⟨i, j, hne, ?_⟩
  rw [norm_sub_sq_unit (hunit i) (hunit j)]
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  have htarget : 2 * (1 - simplexCoherence K) = simplexDistSq K := by
    unfold simplexCoherence simplexDistSq
    field_simp [hKm1.ne']
    ring
  linarith

/-- Every Simplex ETF (`K ≥ 2`) is automatically centered: `∑_i w_i = 0`. -/
theorem simplex_etf_sum_zero {K : ℕ} (hK : 2 ≤ K) {w : Fin K → E} (hetf : IsSimplexETF w) :
    ∑ i : Fin K, w i = 0 := by
  rw [← sum_offdiag_inner_eq_neg_iff hetf.1]
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  have hsum :
      ∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, inner ℝ (w i) (w j) =
        ∑ i : Fin K, ∑ _j ∈ Finset.univ.erase i, simplexCoherence K := by
    refine Finset.sum_congr rfl (fun i _ => Finset.sum_congr rfl (fun j hj => ?_))
    exact hetf.2 i j (Finset.mem_erase.mp hj).1.symm
  rw [hsum, sum_offdiag_const hK (simplexCoherence K)]
  unfold simplexCoherence
  field_simp [hKm1.ne']

/-- Every Simplex ETF (`K ≥ 2`) consists of pairwise distinct vectors. -/
theorem simplex_etf_injective {K : ℕ} (hK : 2 ≤ K) {w : Fin K → E} (hetf : IsSimplexETF w) :
    Function.Injective w := by
  intro i j hij
  by_contra hne
  have h1 : inner ℝ (w i) (w j) = 1 :=
    (inner_eq_one_iff_eq_of_unit (hetf.1 i) (hetf.1 j)).mpr hij
  have h2 : inner ℝ (w i) (w j) = simplexCoherence K := hetf.2 i j hne
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  have hneg : simplexCoherence K < 0 := by
    unfold simplexCoherence
    exact neg_lt_zero.mpr (div_pos one_pos hKm1)
  linarith

/-- **Exact Coherence-Bound `iff` Characterization of `IsSimplexETF`:** A unit family achieves
`⟨w_i, w_j⟩ ≤ -1 / (K - 1)` for all `i ≠ j` if and only if it is a Simplex ETF. -/
theorem simplex_etf_iff_all_coherence_le {K : ℕ} (hK : 2 ≤ K) {w : Fin K → E}
    (hunit : IsUnitFamily w) :
    (∀ i j : Fin K, i ≠ j → inner ℝ (w i) (w j) ≤ simplexCoherence K) ↔ IsSimplexETF w := by
  constructor
  · intro hall
    refine ⟨hunit, ?_⟩
    have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
    have hconst :
        ∑ i : Fin K, ∑ _j ∈ Finset.univ.erase i, simplexCoherence K = -(K : ℝ) := by
      rw [sum_offdiag_const hK (simplexCoherence K)]
      unfold simplexCoherence
      field_simp [hKm1.ne']
    have hsum_le :
        ∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, inner ℝ (w i) (w j) ≤ -(K : ℝ) := by
      rw [← hconst]
      refine Finset.sum_le_sum (fun i _ => Finset.sum_le_sum (fun j hj => ?_))
      exact hall i j (Finset.mem_erase.mp hj).1.symm
    have hsum_eq :
        ∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, inner ℝ (w i) (w j) =
          ∑ i : Fin K, ∑ _j ∈ Finset.univ.erase i, simplexCoherence K := by
      linarith [sum_offdiag_inner_ge hunit]
    have houter : ∀ i : Fin K,
        ∑ j ∈ Finset.univ.erase i, inner ℝ (w i) (w j) =
          ∑ _j ∈ Finset.univ.erase i, simplexCoherence K := by
      have hle_row : ∀ i ∈ (Finset.univ : Finset (Fin K)),
          ∑ j ∈ Finset.univ.erase i, inner ℝ (w i) (w j) ≤
            ∑ _j ∈ Finset.univ.erase i, simplexCoherence K := fun i _ =>
        Finset.sum_le_sum (fun j hj => hall i j (Finset.mem_erase.mp hj).1.symm)
      intro i
      exact (Finset.sum_eq_sum_iff_of_le hle_row).mp hsum_eq i (Finset.mem_univ i)
    intro i j hne
    have hle_entry : ∀ l ∈ Finset.univ.erase i, inner ℝ (w i) (w l) ≤ simplexCoherence K :=
      fun l hl => hall i l (Finset.mem_erase.mp hl).1.symm
    exact (Finset.sum_eq_sum_iff_of_le hle_entry).mp (houter i) j
      (Finset.mem_erase.mpr ⟨hne.symm, Finset.mem_univ j⟩)
  · intro hetf i j hne
    exact (hetf.2 i j hne).le

/-- **Exact Pairwise-Distance `iff` Characterization of `IsSimplexETF`:** A unit family achieves
`‖w_i - w_j‖² ≥ 2K / (K - 1)` for all `i ≠ j` if and only if it is a Simplex ETF. -/
theorem simplex_etf_iff_all_dist_sq_ge {K : ℕ} (hK : 2 ≤ K) {w : Fin K → E}
    (hunit : IsUnitFamily w) :
    (∀ i j : Fin K, i ≠ j → simplexDistSq K ≤ ‖w i - w j‖ ^ 2) ↔ IsSimplexETF w := by
  rw [← simplex_etf_iff_all_coherence_le hK hunit]
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  have htarget : 2 * (1 - simplexCoherence K) = simplexDistSq K := by
    unfold simplexCoherence simplexDistSq
    field_simp [hKm1.ne']
    ring
  constructor <;> intro h i j hne
  · have hdist := h i j hne
    rw [norm_sub_sq_unit (hunit i) (hunit j)] at hdist
    linarith
  · have hcoh := h i j hne
    rw [norm_sub_sq_unit (hunit i) (hunit j)]
    linarith

/-- **Centered + Equiangular `iff` Simplex ETF (`NC2`):** A unit family is a Simplex ETF if and
only if it is centered (`∑_i w_i = 0`) and equiangular (`∃ c, ∀ i ≠ j, ⟨w_i, w_j⟩ = c`). -/
theorem simplex_etf_iff_centered_and_equiangular {K : ℕ} (hK : 2 ≤ K) {w : Fin K → E}
    (hunit : IsUnitFamily w) :
    IsSimplexETF w ↔
      (∑ i : Fin K, w i = 0) ∧ ∃ c : ℝ, ∀ i j : Fin K, i ≠ j → inner ℝ (w i) (w j) = c := by
  constructor
  · intro hetf
    exact ⟨simplex_etf_sum_zero hK hetf, simplexCoherence K, hetf.2⟩
  · rintro ⟨hzero, c, hequi⟩
    have hsum : ∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, inner ℝ (w i) (w j) = -(K : ℝ) :=
      (sum_offdiag_inner_eq_neg_iff hunit).mpr hzero
    have hsum_c :
        ∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, inner ℝ (w i) (w j) =
          (K : ℝ) * ((K : ℝ) - 1) * c := by
      rw [← sum_offdiag_const hK c]
      refine Finset.sum_congr rfl (fun i _ => Finset.sum_congr rfl (fun j hj => ?_))
      exact hequi i j (Finset.mem_erase.mp hj).1.symm
    have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_two_le hK
    have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
    have hc : c = simplexCoherence K := by
      unfold simplexCoherence
      have hmul : (K : ℝ) * ((K : ℝ) - 1) * c = -(K : ℝ) := by linarith
      field_simp [hKm1.ne']
      nlinarith
    exact ⟨hunit, fun i j hne => (hequi i j hne).trans hc⟩

/-- **Direct Bridge to the Welch Bound:** In the `(K - 1)`-dimensional centered subspace, the
squared Simplex ETF coherence `(-1 / (K - 1))²` equals the exact Welch bound `welchSq (K - 1) K`. -/
theorem simplex_etf_matches_welchSq {K : ℕ} (hK : 2 ≤ K) :
    (simplexCoherence K) ^ 2 = welchSq (K - 1) K := by
  unfold simplexCoherence welchSq
  have h1 : 1 ≤ K := by omega
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  rw [Nat.cast_sub h1, Nat.cast_one]
  field_simp [hKm1.ne']
  ring

/-- Explicit canonical Simplex ETF realization in `ℝ^K` (living in the `(K - 1)`-dimensional
zero-sum hyperplane): `v_i = √(K / (K - 1)) (e_i - (1/K) ∑_j e_j)`. -/
noncomputable def canonicalSimplexETF (K : ℕ) (i : Fin K) : EuclideanSpace ℝ (Fin K) :=
  Real.sqrt ((K : ℝ) / ((K : ℝ) - 1)) •
    (EuclideanSpace.single i (1 : ℝ) -
      ((K : ℝ)⁻¹) • ∑ j : Fin K, EuclideanSpace.single j (1 : ℝ))

private theorem inner_single_one {K : ℕ} (i j : Fin K) :
    inner ℝ (EuclideanSpace.single i (1 : ℝ)) (EuclideanSpace.single j (1 : ℝ)) =
      if i = j then (1 : ℝ) else 0 := by
  rw [EuclideanSpace.inner_single_left]
  simp [PiLp.single_apply]

private theorem inner_single_sum_ones {K : ℕ} (i : Fin K) :
    inner ℝ (EuclideanSpace.single i (1 : ℝ)) (∑ j : Fin K, EuclideanSpace.single j (1 : ℝ)) = 1 := by
  rw [inner_sum]
  simp_rw [inner_single_one]
  simp

private theorem inner_sum_ones_self (K : ℕ) :
    inner ℝ (∑ j : Fin K, EuclideanSpace.single j (1 : ℝ))
      (∑ l : Fin K, EuclideanSpace.single l (1 : ℝ)) = (K : ℝ) := by
  rw [sum_inner]
  simp_rw [inner_single_sum_ones]
  simp

/-- Exact Gram matrix of `canonicalSimplexETF K`: `1` on the diagonal and `-1 / (K - 1)` off it. -/
theorem canonicalSimplexETF_inner {K : ℕ} (hK : 2 ≤ K) (i j : Fin K) :
    inner ℝ (canonicalSimplexETF K i) (canonicalSimplexETF K j) =
      if i = j then 1 else simplexCoherence K := by
  unfold canonicalSimplexETF simplexCoherence
  have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_two_le hK
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  let s : EuclideanSpace ℝ (Fin K) := ∑ l : Fin K, EuclideanSpace.single l (1 : ℝ)
  have h1 : inner ℝ (EuclideanSpace.single i (1 : ℝ)) s = 1 := inner_single_sum_ones i
  have h2 : inner ℝ s (EuclideanSpace.single j (1 : ℝ)) = 1 := by
    rw [real_inner_comm]
    exact inner_single_sum_ones j
  have h3 : inner ℝ s s = (K : ℝ) := inner_sum_ones_self K
  rw [real_inner_smul_left, real_inner_smul_right]
  have hscale :
      Real.sqrt ((K : ℝ) / ((K : ℝ) - 1)) * Real.sqrt ((K : ℝ) / ((K : ℝ) - 1)) =
        (K : ℝ) / ((K : ℝ) - 1) :=
    Real.mul_self_sqrt (div_nonneg hKpos.le hKm1.le)
  have hexp :
      inner ℝ (EuclideanSpace.single i (1 : ℝ) - (K : ℝ)⁻¹ • s)
        (EuclideanSpace.single j (1 : ℝ) - (K : ℝ)⁻¹ • s) =
        (if i = j then (1 : ℝ) else 0) - (K : ℝ)⁻¹ := by
    rw [inner_sub_left, inner_sub_right, inner_sub_right,
      real_inner_smul_left, real_inner_smul_right, real_inner_smul_left, real_inner_smul_right,
      inner_single_one, h1, h2, h3]
    field_simp [hKpos.ne']
    ring
  change Real.sqrt ((K : ℝ) / ((K : ℝ) - 1)) *
      (Real.sqrt ((K : ℝ) / ((K : ℝ) - 1)) *
        inner ℝ (EuclideanSpace.single i (1 : ℝ) - (K : ℝ)⁻¹ • s)
          (EuclideanSpace.single j (1 : ℝ) - (K : ℝ)⁻¹ • s)) = _
  rw [← mul_assoc, hscale, hexp]
  split_ifs with hij
  · field_simp [hKpos.ne', hKm1.ne']
  · field_simp [hKpos.ne', hKm1.ne']
    ring

/-- Non-vacuous realization: `canonicalSimplexETF K` is a Simplex ETF for every `K ≥ 2`. -/
theorem canonicalSimplexETF_isSimplexETF {K : ℕ} (hK : 2 ≤ K) :
    IsSimplexETF (canonicalSimplexETF K) := by
  refine ⟨?_, ?_⟩
  · intro i
    have hsq : ‖canonicalSimplexETF K i‖ ^ 2 = 1 := by
      rw [← real_inner_self_eq_norm_sq, canonicalSimplexETF_inner hK i i, if_pos rfl]
    nlinarith [norm_nonneg (canonicalSimplexETF K i)]
  · intro i j hne
    rw [canonicalSimplexETF_inner hK i j, if_neg hne]

theorem canonicalSimplexETF_sum_zero {K : ℕ} (hK : 2 ≤ K) :
    ∑ i : Fin K, canonicalSimplexETF K i = 0 :=
  simplex_etf_sum_zero hK (canonicalSimplexETF_isSimplexETF hK)

/-- Explicit existence of a centered Simplex ETF for every number of classes `K ≥ 2`. -/
theorem exists_simplexETF {K : ℕ} (hK : 2 ≤ K) :
    ∃ w : Fin K → EuclideanSpace ℝ (Fin K),
      IsSimplexETF w ∧ ∑ i : Fin K, w i = 0 :=
  ⟨canonicalSimplexETF K, canonicalSimplexETF_isSimplexETF hK, canonicalSimplexETF_sum_zero hK⟩

end SimplexETF

section SelfDualityNCC

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
variable {ι : Type*}

/-- Strict Nearest-Class-Center (Voronoi) cell of prototype `μ i`. -/
def NearestClassCenter (μ : ι → E) (i : ι) : Set E :=
  {x : E | ∀ j : ι, j ≠ i → ‖x - μ i‖ < ‖x - μ j‖}

/-- Closed Nearest-Class-Center (Voronoi) cell of prototype `μ i`. -/
def ClosedNearestClassCenter (μ : ι → E) (i : ι) : Set E :=
  {x : E | ∀ j : ι, ‖x - μ i‖ ≤ ‖x - μ j‖}

/-- `NC1` exact within-class variability collapse: every sample representation `h c n` of class `c`
collapses onto the class prototype `μ c`. -/
def IsNC1Collapsed {K m : ℕ} (h : Fin K → Fin m → E) (μ : Fin K → E) : Prop :=
  ∀ c : Fin K, ∀ n : Fin m, h c n = μ c

/-- `NC3` self-duality: class prototypes are a positive scalar multiple `α • w i` of the classifier
rows `w i`. -/
def IsNC3SelfDual (w μ : ι → E) (α : ℝ) : Prop :=
  0 < α ∧ ∀ i : ι, μ i = α • w i

theorem norm_sub_lt_iff_inner_gt {x u v : E} (hnorm : ‖u‖ = ‖v‖) :
    ‖x - u‖ < ‖x - v‖ ↔ inner ℝ v x < inner ℝ u x := by
  have hsq : ‖x - u‖ < ‖x - v‖ ↔ ‖x - u‖ ^ 2 < ‖x - v‖ ^ 2 := by
    constructor
    · intro h
      nlinarith [norm_nonneg (x - u), norm_nonneg (x - v)]
    · intro h
      nlinarith [norm_nonneg (x - u), norm_nonneg (x - v)]
  rw [hsq, norm_sub_sq_real, norm_sub_sq_real, hnorm, real_inner_comm x u, real_inner_comm x v]
  constructor <;> intro h <;> linarith

theorem norm_sub_le_iff_inner_ge {x u v : E} (hnorm : ‖u‖ = ‖v‖) :
    ‖x - u‖ ≤ ‖x - v‖ ↔ inner ℝ v x ≤ inner ℝ u x := by
  have hsq : ‖x - u‖ ≤ ‖x - v‖ ↔ ‖x - u‖ ^ 2 ≤ ‖x - v‖ ^ 2 := by
    constructor
    · intro h
      nlinarith [norm_nonneg (x - u), norm_nonneg (x - v)]
    · intro h
      nlinarith [norm_nonneg (x - u), norm_nonneg (x - v)]
  rw [hsq, norm_sub_sq_real, norm_sub_sq_real, hnorm, real_inner_comm x u, real_inner_comm x v]
  constructor <;> intro h <;> linarith

/-- **`NC3 ⇒ NC4` (Strict Equivalence with `StrictGreedyCell`):**
Under equal-norm classifier rows `‖w_i‖ = R`, uniform bias `b`, and self-dual prototypes
`μ_i = α • w_i` (`α > 0`), the strict linear classifier cell is identically the strict
Nearest-Class-Center Voronoi cell. -/
theorem nc3_implies_nc4_strict (w : ι → E) (R b α : ℝ)
    (hnorm : ∀ i : ι, ‖w i‖ = R) (hα : 0 < α) (i : ι) :
    StrictGreedyCell w (fun _ => b) i =
      NearestClassCenter (fun j => α • w j) i := by
  ext x
  simp only [StrictGreedyCell, linearLogit, NearestClassCenter,
    Set.mem_setOf_eq]
  refine forall₂_congr (fun j _ => ?_)
  have hne : ‖α • w i‖ = ‖α • w j‖ := by
    simp only [norm_smul, hnorm i, hnorm j]
  rw [norm_sub_lt_iff_inner_gt hne, real_inner_smul_left, real_inner_smul_left]
  constructor <;> intro h
  · exact mul_lt_mul_of_pos_left (by linarith) hα
  · have hlt := (mul_lt_mul_iff_right₀ hα).mp h
    linarith

/-- **`NC3 ⇒ NC4` (Closed Equivalence with `ClosedGreedyCell`):**
Under equal-norm classifier rows, uniform bias, and self-dual prototypes, the closed linear greedy
cell is identically the closed Nearest-Class-Center Voronoi cell. -/
theorem nc3_implies_nc4_closed (w : ι → E) (R b α : ℝ)
    (hnorm : ∀ i : ι, ‖w i‖ = R) (hα : 0 < α) (i : ι) :
    ClosedGreedyCell w (fun _ => b) i =
      ClosedNearestClassCenter (fun j => α • w j) i := by
  ext x
  simp only [ClosedGreedyCell, linearLogit, ClosedNearestClassCenter,
    Set.mem_setOf_eq]
  refine forall_congr' (fun j => ?_)
  have hne : ‖α • w i‖ = ‖α • w j‖ := by
    simp only [norm_smul, hnorm i, hnorm j]
  rw [norm_sub_le_iff_inner_ge hne, real_inner_smul_left, real_inner_smul_left]
  constructor <;> intro h
  · exact mul_le_mul_of_nonneg_left (by linarith) hα.le
  · have hle := (mul_le_mul_iff_right₀ hα).mp h
    linarith

/-- Uniform-bias `StrictGreedyCell` equals the Top-1 `TopKCone`. -/
theorem nc3_strictGreedyCell_eq_topKCone (w : ι → E) (b : ℝ) (i : ι) :
    StrictGreedyCell w (fun _ => b) i = TopKCone w {i} := by
  ext x
  simp only [StrictGreedyCell, linearLogit,
    TopKCone, Set.mem_setOf_eq, Finset.mem_singleton]
  constructor
  · intro h a ha j hj
    subst ha
    rw [inner_sub_left]
    have := h j hj
    linarith
  · intro h j hj
    have := h i rfl j hj
    rw [inner_sub_left] at this
    linarith

/-- Under equal-norm rows and self-duality (`α > 0`), the Top-1 `TopKCone` equals `NearestClassCenter`. -/
theorem nc3_topKCone_eq_nearestClassCenter (w : ι → E) (R α : ℝ)
    (hnorm : ∀ i : ι, ‖w i‖ = R) (hα : 0 < α) (i : ι) :
    TopKCone w {i} = NearestClassCenter (fun j => α • w j) i := by
  rw [← nc3_strictGreedyCell_eq_topKCone w 0 i]
  exact nc3_implies_nc4_strict w R 0 α hnorm hα i

end SelfDualityNCC

section TopKRadiusOptimality

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- For `K ≥ 2`, every singleton Top-1 subset `{c} ⊆ Fin K` has at least one rival wall pair. -/
theorem singleton_wallPairs_nonempty {K : ℕ} (hK : 2 ≤ K) (c : Fin K) :
    (wallPairs ({c} : Finset (Fin K))).Nonempty := by
  apply wallPairs_nonempty_of_card
  · simp
  · simp only [Finset.card_singleton, Fintype.card_fin]
    omega

/-- A self-dual prototype `α • w c` (`α > 0`, unit `w`) lies in `TopKCone w {c}` if and only if
no other class row collides with `w c`. -/
theorem nc_prototype_mem_topKCone_iff {K : ℕ} {w : Fin K → E} (hunit : IsUnitFamily w)
    {α : ℝ} (hα : 0 < α) (c : Fin K) :
    α • w c ∈ TopKCone w {c} ↔ ∀ j : Fin K, j ≠ c → w j ≠ w c := by
  simp only [TopKCone, Set.mem_setOf_eq, Finset.mem_singleton]
  constructor
  · intro h j hj hEq
    have hpos := h c rfl j hj
    rw [hEq, sub_self, inner_zero_left] at hpos
    exact lt_irrefl 0 hpos
  · intro hne a ha j hj
    rw [ha]
    rw [real_inner_smul_right, inner_sub_left, real_inner_self_eq_norm_sq, hunit c, one_pow]
    have hlt : inner ℝ (w j) (w c) < 1 :=
      inner_lt_one_of_unit_ne (hunit j) (hunit c) (hne j hj)
    exact mul_pos hα (by linarith)

/-- Exact closed form for the Euclidean wall distance from a self-dual prototype `α • w c` to the
`(c, j)` decision boundary: `wallDist w (α • w c) (c, j) = α √((1 - ⟨w_c, w_j⟩) / 2)`. -/
theorem nc_wallDist_eq {K : ℕ} {w : Fin K → E} (hunit : IsUnitFamily w)
    (α : ℝ) {c j : Fin K} (hne : w c ≠ w j) :
    wallDist w (α • w c) (c, j) =
      α * Real.sqrt ((1 - inner ℝ (w c) (w j)) / 2) := by
  unfold wallDist
  have hlt : inner ℝ (w c) (w j) < 1 := inner_lt_one_of_unit_ne (hunit c) (hunit j) hne
  have hgap_pos : 0 < 1 - inner ℝ (w c) (w j) := by linarith
  have hnum : inner ℝ (w c - w j) (α • w c) = α * (1 - inner ℝ (w c) (w j)) := by
    rw [real_inner_smul_right, inner_sub_left, real_inner_self_eq_norm_sq, hunit c,
      real_inner_comm (w j) (w c)]
    ring
  have hden : ‖w c - w j‖ = Real.sqrt (2 * (1 - inner ℝ (w c) (w j))) := by
    rw [← norm_sub_sq_unit (hunit c) (hunit j), Real.sqrt_sq (norm_nonneg _)]
  have hden_pos : 0 < Real.sqrt (2 * (1 - inner ℝ (w c) (w j))) :=
    Real.sqrt_pos.mpr (by linarith)
  rw [hnum, hden, mul_div_assoc]
  congr 1
  have hlhs_nn : 0 ≤ (1 - inner ℝ (w c) (w j)) / Real.sqrt (2 * (1 - inner ℝ (w c) (w j))) :=
    div_nonneg hgap_pos.le hden_pos.le
  have hrhs_nn : 0 ≤ Real.sqrt ((1 - inner ℝ (w c) (w j)) / 2) := Real.sqrt_nonneg _
  have hsq :
      ((1 - inner ℝ (w c) (w j)) / Real.sqrt (2 * (1 - inner ℝ (w c) (w j)))) ^ 2 =
        (Real.sqrt ((1 - inner ℝ (w c) (w j)) / 2)) ^ 2 := by
    rw [div_pow, Real.sq_sqrt (by linarith), Real.sq_sqrt (by linarith)]
    field_simp [hgap_pos.ne']
  nlinarith

/-- If two class rows collide (`w c = w j`), the wall distance degenerates to `0`. -/
theorem nc_wallDist_eq_zero_of_eq {K : ℕ} {w : Fin K → E} {α : ℝ} {c j : Fin K}
    (heq : w c = w j) :
    wallDist w (α • w c) (c, j) = 0 := by
  unfold wallDist
  simp [heq]

/-- Worst-class certified Euclidean robustness radius across all `K` self-dual prototypes:
`min_{c : Fin K} topKRadius w {c} _ (α • w c)`. -/
noncomputable def worstClassRadius {K : ℕ} (hK : 2 ≤ K) (w : Fin K → E) (α : ℝ) : ℝ :=
  Finset.univ.inf'
    (Finset.univ_nonempty_iff.mpr (Fin.pos_iff_nonempty.mp (by omega)))
    (fun c : Fin K =>
      topKRadius w {c} (singleton_wallPairs_nonempty hK c) (α • w c))

/-- Every wall distance `wallDist w (α • w c) (c, j)` (`j ≠ c`) upper-bounds `worstClassRadius`. -/
theorem worstClassRadius_le_wallDist {K : ℕ} (hK : 2 ≤ K) (w : Fin K → E) (α : ℝ)
    {c j : Fin K} (hne : j ≠ c) :
    worstClassRadius hK w α ≤ wallDist w (α • w c) (c, j) := by
  have h1 : worstClassRadius hK w α ≤
      topKRadius w {c} (singleton_wallPairs_nonempty hK c) (α • w c) :=
    Finset.inf'_le _ (Finset.mem_univ c)
  have hp : (c, j) ∈ wallPairs ({c} : Finset (Fin K)) := by
    rw [mem_wallPairs_iff]
    exact ⟨Finset.mem_singleton_self c, fun h => hne (Finset.mem_singleton.mp h)⟩
  have h2 : topKRadius w {c} (singleton_wallPairs_nonempty hK c) (α • w c) ≤
      wallDist w (α • w c) (c, j) :=
    Finset.inf'_le (wallDist w (α • w c)) hp
  exact le_trans h1 h2

/-- **Universal Certified-Radius Ceiling (`NC2 × Top-k Wall Distance`):**
For EVERY `K ≥ 2` unit classifier family `w : Fin K → E` and scale `α > 0`, the worst-class
certified `topKRadius` cannot exceed the Simplex ETF radius `α * √(K / (2(K - 1)))`. -/
theorem nc_worstClassRadius_le {K : ℕ} (hK : 2 ≤ K) {w : Fin K → E} (hunit : IsUnitFamily w)
    {α : ℝ} (hα : 0 < α) :
    worstClassRadius hK w α ≤ α * simplexRadius K := by
  obtain ⟨i, j, hne, hcoh⟩ := simplex_etf_coherence_floor hK hunit
  have hle_wd := worstClassRadius_le_wallDist hK w α hne.symm
  by_cases heq : w i = w j
  · rw [nc_wallDist_eq_zero_of_eq heq] at hle_wd
    exact le_trans hle_wd (mul_pos hα (simplexRadius_pos hK)).le
  · rw [nc_wallDist_eq hunit α heq] at hle_wd
    refine le_trans hle_wd (mul_le_mul_of_nonneg_left ?_ hα.le)
    unfold simplexRadius
    apply Real.sqrt_le_sqrt
    have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
    have htarget : (1 - simplexCoherence K) / 2 = (K : ℝ) / (2 * ((K : ℝ) - 1)) := by
      unfold simplexCoherence
      field_simp [hKm1.ne']
      ring
    linarith

/-- For a Simplex ETF, every single class `c` achieves the exact certified radius
`α * √(K / (2(K - 1)))`. -/
theorem nc_simplexETF_topKRadius_eq {K : ℕ} (hK : 2 ≤ K) {w : Fin K → E} (hetf : IsSimplexETF w)
    (α : ℝ) (c : Fin K) :
    topKRadius w {c} (singleton_wallPairs_nonempty hK c) (α • w c) =
      α * simplexRadius K := by
  have hinj := simplex_etf_injective hK hetf
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  have htarget : (1 - simplexCoherence K) / 2 = (K : ℝ) / (2 * ((K : ℝ) - 1)) := by
    unfold simplexCoherence
    field_simp [hKm1.ne']
    ring
  have hwd : ∀ p ∈ wallPairs ({c} : Finset (Fin K)),
      wallDist w (α • w c) p = α * simplexRadius K := by
    intro p hp
    rw [mem_wallPairs_iff, Finset.mem_singleton, Finset.mem_singleton] at hp
    rcases p with ⟨a, j⟩
    dsimp only at hp
    rcases hp with ⟨hac, hjc⟩
    rw [hac]
    have hne_w : w c ≠ w j := fun h => hjc (hinj h).symm
    rw [nc_wallDist_eq hetf.1 α hne_w, hetf.2 c j (Ne.symm hjc), htarget]
    rfl
  apply le_antisymm
  · obtain ⟨p, hp⟩ := singleton_wallPairs_nonempty hK c
    calc topKRadius w {c} (singleton_wallPairs_nonempty hK c) (α • w c)
        ≤ wallDist w (α • w c) p := Finset.inf'_le _ hp
      _ = α * simplexRadius K := hwd p hp
  · unfold topKRadius
    rw [Finset.le_inf'_iff]
    intro p hp
    exact (hwd p hp).ge

/-- **Unique Global Maximality of Simplex ETF (`iff`):**
A unit classifier family `w : Fin K → E` (`K ≥ 2`, `α > 0`) achieves the maximum possible
worst-class certified `topKRadius` `α * √(K / (2(K - 1)))` **if and only if** `w` is a
Simplex ETF (`NC2`). -/
theorem nc_worstClassRadius_eq_iff_simplexETF {K : ℕ} (hK : 2 ≤ K) {w : Fin K → E}
    (hunit : IsUnitFamily w) {α : ℝ} (hα : 0 < α) :
    worstClassRadius hK w α = α * simplexRadius K ↔ IsSimplexETF w := by
  constructor
  · intro heq
    rw [← simplex_etf_iff_all_coherence_le hK hunit]
    intro i j hne
    have hle : α * simplexRadius K ≤ wallDist w (α • w i) (i, j) := by
      rw [← heq]
      exact worstClassRadius_le_wallDist hK w α hne.symm
    have hpos : 0 < α * simplexRadius K := mul_pos hα (simplexRadius_pos hK)
    have hne_w : w i ≠ w j := by
      intro hw
      rw [nc_wallDist_eq_zero_of_eq hw] at hle
      linarith
    rw [nc_wallDist_eq hunit α hne_w] at hle
    have hsqrt_le : simplexRadius K ≤ Real.sqrt ((1 - inner ℝ (w i) (w j)) / 2) :=
      (mul_le_mul_iff_right₀ hα).mp hle
    have hsq_le : (simplexRadius K) ^ 2 ≤ (Real.sqrt ((1 - inner ℝ (w i) (w j)) / 2)) ^ 2 := by
      nlinarith [simplexRadius_pos hK, Real.sqrt_nonneg ((1 - inner ℝ (w i) (w j)) / 2)]
    have hgap_nn : 0 ≤ (1 - inner ℝ (w i) (w j)) / 2 := by
      have hlt := inner_lt_one_of_unit_ne (hunit i) (hunit j) hne_w
      linarith
    rw [simplexRadius_sq hK, Real.sq_sqrt hgap_nn] at hsq_le
    have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
    have htarget : (1 - simplexCoherence K) / 2 = (K : ℝ) / (2 * ((K : ℝ) - 1)) := by
      unfold simplexCoherence
      field_simp [hKm1.ne']
      ring
    linarith
  · intro hetf
    apply le_antisymm (nc_worstClassRadius_le hK hunit hα)
    unfold worstClassRadius
    rw [Finset.le_inf'_iff]
    intro c _
    exact (nc_simplexETF_topKRadius_eq hK hetf α c).ge

/-- **Zero-Slack Certified Open-Ball `iff` for Simplex ETF (`TopKCone`):**
Every open perturbation ball `Metric.ball (α • w c) r` stays inside `TopKCone w {c}` if and only if
`r ≤ α * √(K / (2(K - 1)))`. -/
theorem nc_simplexETF_exact_certified_ball_topKCone {K : ℕ} (hK : 2 ≤ K) {w : Fin K → E}
    (hetf : IsSimplexETF w) {α : ℝ} (hα : 0 < α) (c : Fin K) (r : ℝ) :
    Metric.ball (α • w c) r ⊆ TopKCone w {c} ↔ r ≤ α * simplexRadius K := by
  have hmem : α • w c ∈ TopKCone w {c} :=
    (nc_prototype_mem_topKCone_iff hetf.1 hα c).mpr
      (fun j hj hEq => hj (simplex_etf_injective hK hetf hEq))
  rw [topk_metric_ball_iff (singleton_wallPairs_nonempty hK c) hmem r,
    nc_simplexETF_topKRadius_eq hK hetf α c]

/-- **Zero-Slack Certified Open-Ball `iff` for Simplex ETF (`StrictGreedyCell`):** -/
theorem nc_simplexETF_exact_certified_ball_greedy {K : ℕ} (hK : 2 ≤ K) {w : Fin K → E}
    (hetf : IsSimplexETF w) {α : ℝ} (hα : 0 < α) (b : ℝ) (c : Fin K) (r : ℝ) :
    Metric.ball (α • w c) r ⊆ StrictGreedyCell w (fun _ => b) c ↔
      r ≤ α * simplexRadius K := by
  rw [nc3_strictGreedyCell_eq_topKCone w b c]
  exact nc_simplexETF_exact_certified_ball_topKCone hK hetf hα c r

/-- **Zero-Slack Certified Open-Ball `iff` for Simplex ETF (`NearestClassCenter`):** -/
theorem nc_simplexETF_exact_certified_ball_ncc {K : ℕ} (hK : 2 ≤ K) {w : Fin K → E}
    (hetf : IsSimplexETF w) {α : ℝ} (hα : 0 < α) (c : Fin K) (r : ℝ) :
    Metric.ball (α • w c) r ⊆ NearestClassCenter (fun j => α • w j) c ↔
      r ≤ α * simplexRadius K := by
  rw [← nc3_topKCone_eq_nearestClassCenter w 1 α hetf.1 hα c]
  exact nc_simplexETF_exact_certified_ball_topKCone hK hetf hα c r

/-- **Approximate `NC1` Collapse Certification:** Under `NC2` (Simplex ETF) + `NC3` (self-duality),
any sample feature `h` whose distance to its class prototype `μ c = α • w c` is strictly less than
`α * √(K / (2(K - 1)))` is strictly classified as class `c` by the linear classifier, the Top-1
router, and the Nearest-Class-Center rule simultaneously. -/
theorem nc1_approximate_collapse_certified {K : ℕ} (hK : 2 ≤ K) {w μ : Fin K → E}
    (hetf : IsSimplexETF w) {α : ℝ} (hnc3 : IsNC3SelfDual w μ α) (b : ℝ)
    (c : Fin K) {h : E} (hdist : ‖h - μ c‖ < α * simplexRadius K) :
    h ∈ StrictGreedyCell w (fun _ => b) c ∧
      h ∈ TopKCone w {c} ∧
      h ∈ NearestClassCenter μ c := by
  have hball : h ∈ Metric.ball (α • w c) (α * simplexRadius K) := by
    rw [Metric.mem_ball, dist_eq_norm, ← hnc3.2 c]
    exact hdist
  have htop : h ∈ TopKCone w {c} :=
    ((nc_simplexETF_exact_certified_ball_topKCone hK hetf hnc3.1 c (α * simplexRadius K)).mpr
      le_rfl) hball
  have hgreedy : h ∈ StrictGreedyCell w (fun _ => b) c := by
    rwa [nc3_strictGreedyCell_eq_topKCone w b c]
  have hμeq : μ = fun j => α • w j := funext hnc3.2
  have hncc : h ∈ NearestClassCenter μ c := by
    rw [hμeq, ← nc3_topKCone_eq_nearestClassCenter w 1 α hetf.1 hnc3.1 c]
    exact htop
  exact ⟨hgreedy, htop, hncc⟩

/-- **Exact `NC1` + `NC2` + `NC3` Zero-Error Sample Classification:** Every exactly collapsed sample
`h c n = μ c` is strictly classified into class `c` under all three equivalent decision rules. -/
theorem nc1_nc2_nc3_collapsed_classified {K m : ℕ} (hK : 2 ≤ K) {w μ : Fin K → E}
    {h : Fin K → Fin m → E} (hnc1 : IsNC1Collapsed h μ) (hetf : IsSimplexETF w)
    {α : ℝ} (hnc3 : IsNC3SelfDual w μ α) (b : ℝ) (c : Fin K) (n : Fin m) :
    h c n ∈ StrictGreedyCell w (fun _ => b) c ∧
      h c n ∈ TopKCone w {c} ∧
      h c n ∈ NearestClassCenter μ c := by
  apply nc1_approximate_collapse_certified hK hetf hnc3 b c
  rw [hnc1 c n, sub_self, norm_zero]
  exact mul_pos hnc3.1 (simplexRadius_pos hK)

/-- **Strict Suboptimality Obstruction for Non-Simplex-ETF Classifiers:**
For EVERY `K ≥ 2` unit classifier family `w` that is NOT a Simplex ETF and every scale `α > 0`,
there exists a class `c` and an explicit perturbation `δ` of norm strictly smaller than the
Simplex ETF radius `α * √(K / (2(K - 1)))` that forces `α • w c + δ ∉ TopKCone w {c}`. -/
theorem nc_non_simplexETF_adversarial_flip {K : ℕ} (hK : 2 ≤ K) {w : Fin K → E}
    (hunit : IsUnitFamily w) (hnot : ¬ IsSimplexETF w) {α : ℝ} (hα : 0 < α) :
    ∃ c : Fin K, ∃ δ : E,
      ‖δ‖ < α * simplexRadius K ∧ α • w c + δ ∉ TopKCone w {c} := by
  have hlt_worst : worstClassRadius hK w α < α * simplexRadius K :=
    lt_of_le_of_ne (nc_worstClassRadius_le hK hunit hα)
      (fun heq => hnot ((nc_worstClassRadius_eq_iff_simplexETF hK hunit hα).mp heq))
  have hne : (Finset.univ : Finset (Fin K)).Nonempty :=
    Finset.univ_nonempty_iff.mpr (Fin.pos_iff_nonempty.mp (by omega))
  obtain ⟨c, _, hceq⟩ := Finset.exists_mem_eq_inf' hne
    (fun c : Fin K =>
      topKRadius w {c} (singleton_wallPairs_nonempty hK c) (α • w c))
  by_cases hmem : α • w c ∈ TopKCone w {c}
  · obtain ⟨p, _, hnorm, _, hout⟩ :=
      exists_adversarial_boundary_witness
        (singleton_wallPairs_nonempty hK c) hmem
    refine ⟨c, boundaryStep w p
      (topKRadius w {c} (singleton_wallPairs_nonempty hK c) (α • w c)),
      ?_, hout⟩
    rw [hnorm, ← hceq]
    exact hlt_worst
  · refine ⟨c, 0, ?_, ?_⟩
    · rw [norm_zero]
      exact mul_pos hα (simplexRadius_pos hK)
    · simpa using hmem

end TopKRadiusOptimality

/-! ## Part VII — Conservation-Indexed InfoNCE / Neural-Collapse Continuum & Pre-RMSNorm Sink Removal -/

section ConservationAndInfoNCEPrimitives

variable {I : Type*} [Fintype I]
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Weighted vector mean `∑_i a_i • x_i`. -/
noncomputable def weightedMean (a : I → ℝ) (x : I → E) : E :=
  ∑ i : I, a i • x i

/-- Weighted squared-norm energy `∑_i a_i ‖x_i‖²`. -/
noncomputable def weightedEnergy (a : I → ℝ) (x : I → E) : ℝ :=
  ∑ i : I, a i * ‖x i‖ ^ 2

/-- Exact variance-dispersion identity: `energy a x - ‖mean a x‖² = ∑_i a_i ‖x_i - mean a x‖²`. -/
theorem weighted_variance_gap (a : I → ℝ) (x : I → E) (ha : ∑ i : I, a i = 1) :
    weightedEnergy a x - ‖weightedMean a x‖ ^ 2 = ∑ i : I, a i * ‖x i - weightedMean a x‖ ^ 2 := by
  let m := weightedMean a x
  have cross : (∑ i : I, a i * inner ℝ (x i) m) = ‖m‖ ^ 2 := by
    calc
      _ = inner ℝ (weightedMean a x) m := by simp [weightedMean, sum_inner, real_inner_smul_left]
      _ = _ := real_inner_self_eq_norm_sq _
  change weightedEnergy a x - ‖m‖ ^ 2 = _
  calc
    _ = (∑ i : I, a i * ‖x i‖ ^ 2) - 2 * (∑ i : I, a i * inner ℝ (x i) m) +
        (∑ i : I, a i) * ‖m‖ ^ 2 := by rw [cross, ha]; unfold weightedEnergy; ring
    _ = ∑ i : I, a i * ‖x i - m‖ ^ 2 := by
      rw [Finset.mul_sum, Finset.sum_mul, ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
      apply Finset.sum_congr rfl
      intro i _
      rw [norm_sub_sq_real]
      ring

theorem weighted_jensen (a : I → ℝ) (x : I → E) (ha : ∑ i : I, a i = 1) (hn : ∀ i, 0 ≤ a i) :
    ‖weightedMean a x‖ ^ 2 ≤ weightedEnergy a x := by
  apply sub_nonneg.mp
  rw [weighted_variance_gap a x ha]
  exact Finset.sum_nonneg fun i _ => mul_nonneg (hn i) (sq_nonneg _)

theorem weighted_strict_iff (a : I → ℝ) (x : I → E) (ha : ∑ i : I, a i = 1) (hn : ∀ i, 0 ≤ a i) :
    ‖weightedMean a x‖ ^ 2 < weightedEnergy a x ↔ ∃ i, 0 < a i ∧ x i ≠ weightedMean a x := by
  rw [← sub_pos, weighted_variance_gap a x ha, Finset.sum_pos_iff_of_nonneg
    (fun i _ => mul_nonneg (hn i) (sq_nonneg _))]
  simp only [Finset.mem_univ, true_and]
  apply exists_congr
  intro i
  constructor
  · intro h
    rcases (hn i).eq_or_lt with hz | hp
    · simp [← hz] at h
    · exact ⟨hp, fun he => by simp [he] at h⟩
  · rintro ⟨hp, hv⟩
    exact mul_pos hp (pow_pos (norm_pos_iff.mpr (sub_ne_zero.mpr hv)) _)

private theorem uniform_weights_sum {n : ℕ} [NeZero n] : (∑ _ : Fin n, (n : ℝ)⁻¹) = 1 := by
  have hp : (n : ℝ) ≠ 0 := by exact_mod_cast NeZero.ne n
  simp [hp]

theorem uniform_sample_split {n : ℕ} [NeZero n] (x : Fin n → E) :
    let w := (n : ℝ)⁻¹
    let m := weightedMean (fun _ => w) x
    w * (∑ i : Fin n, ‖x i‖ ^ 2) = ‖m‖ ^ 2 + w * (∑ i : Fin n, ‖x i - m‖ ^ 2) := by
  dsimp only
  have h := weighted_variance_gap (fun _ : Fin n => (n : ℝ)⁻¹) x uniform_weights_sum
  simp only [weightedEnergy, ← Finset.mul_sum] at h
  linarith

theorem uniform_conservation_index {n : ℕ} [NeZero n] (x : Fin n → E) :
    let a := fun _ : Fin n => (n : ℝ)⁻¹
    let m := weightedMean a x
    let e := weightedEnergy a x
    0 < e → 0 ≤ ‖m‖ ^ 2 / e ∧ ‖m‖ ^ 2 / e ≤ 1 ∧ (‖m‖ ^ 2 / e = 1 ↔ ∀ i, x i = m) := by
  let a := fun _ : Fin n => (n : ℝ)⁻¹
  have hp (i : Fin n) : 0 < a i := inv_pos.mpr (by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne n))
  have le := weighted_jensen a x uniform_weights_sum fun i => (hp i).le
  have strict := weighted_strict_iff a x uniform_weights_sum fun i => (hp i).le
  change 0 < weightedEnergy a x → _
  intro he
  refine ⟨div_nonneg (sq_nonneg _) he.le, (div_le_one he).mpr le, ?_⟩
  rw [div_eq_one_iff_eq he.ne']
  change ‖weightedMean a x‖ ^ 2 = weightedEnergy a x ↔ ∀ i, x i = weightedMean a x
  rw [le_antisymm_iff, and_iff_right le, ← not_lt, strict]
  simp [hp]

/-- RMSNorm denominator `σ(x) = √(ε + ‖x‖² / D)`. -/
noncomputable def rmsScale (D eps : ℝ) (x : E) : ℝ :=
  Real.sqrt (eps + ‖x‖ ^ 2 / D)

/-- Bias-free Pre-RMSNorm linear readout `⟨a, x⟩ / √(ε + ‖x‖² / D)`. -/
noncomputable def rmsPureRead (D eps : ℝ) (a x : E) : ℝ :=
  inner ℝ a x / rmsScale D eps x

omit [InnerProductSpace ℝ E] in
theorem rmsScale_pos (D eps : ℝ) (x : E) (hD : 0 < D) (heps : 0 < eps) :
    0 < rmsScale D eps x :=
  Real.sqrt_pos.mpr (by positivity)

omit [InnerProductSpace ℝ E] in
theorem rmsScale_sq (D eps : ℝ) (x : E) (hD : 0 < D) (heps : 0 < eps) :
    (rmsScale D eps x) ^ 2 = eps + ‖x‖ ^ 2 / D :=
  Real.sq_sqrt (by positivity)

/-- Orthogonal projection residual removing the span of a frame `u : I → E`. -/
noncomputable def orthResidual (u : I → E) (x : E) : E :=
  x - ∑ i : I, inner ℝ (u i) x • u i

theorem orthResidual_energy (u : I → E) (hu : Orthonormal ℝ u) (x : E) :
    ‖orthResidual u x‖ ^ 2 = ‖x‖ ^ 2 - ∑ i : I, (inner ℝ (u i) x) ^ 2 := by
  let b := fun i => inner ℝ (u i) x
  let w := ∑ i : I, b i • u i
  have hw : ‖w‖ ^ 2 = ∑ i : I, (b i) ^ 2 := by
    rw [← real_inner_self_eq_norm_sq]
    calc
      inner ℝ w w = ∑ i : I, b i * inner ℝ (u i) w := by
        conv_lhs => arg 2; change ∑ i : I, b i • u i
        rw [sum_inner]
        simp only [real_inner_smul_left]
      _ = _ := by simp only [w, hu.inner_right_fintype, pow_two]
  have cross : inner ℝ x w = ∑ i : I, (b i) ^ 2 := by
    rw [real_inner_comm w x, sum_inner]
    simp only [real_inner_smul_left, b, pow_two]
  change ‖x - w‖ ^ 2 = _
  rw [norm_sub_sq_real, hw, cross]
  dsimp only [b]
  ring

theorem orthResidual_retained_read (u : I → E) (x v : E) (hv : ∀ i, inner ℝ v (u i) = 0) :
    inner ℝ v (orthResidual u x) = inner ℝ v x := by
  simp [orthResidual, inner_sub_right, inner_sum, real_inner_smul_right, hv]

theorem rmsPureRead_margin_factor (D eps : ℝ) (x p v : E) (hD : 0 < D) (he : 0 < eps)
    (hv : inner ℝ v p = inner ℝ v x) :
    rmsPureRead D eps v p = (rmsScale D eps x / rmsScale D eps p) * rmsPureRead D eps v x := by
  unfold rmsPureRead
  rw [hv]
  field_simp [(rmsScale_pos D eps p hD he).ne', (rmsScale_pos D eps x hD he).ne']

omit [InnerProductSpace ℝ E] in
theorem rmsScale_ratio (D eps : ℝ) (x p : E) (hD : 0 < D) (he : 0 < eps) :
    rmsScale D eps x / rmsScale D eps p = Real.sqrt ((‖x‖ ^ 2 + D * eps) / (‖p‖ ^ 2 + D * eps)) := by
  have hp := rmsScale_pos D eps p hD he
  have hx := rmsScale_pos D eps x hD he
  rw [← Real.sqrt_sq (div_nonneg hx.le hp.le), div_pow, rmsScale_sq D eps x hD he,
    rmsScale_sq D eps p hD he]
  congr 1
  have hden : 0 < ‖p‖ ^ 2 + D * eps := by positivity
  have hden' : 0 < eps + ‖p‖ ^ 2 / D := by positivity
  field_simp
  ring

theorem rmsPureRead_margin_ratio (D eps : ℝ) (x p v : E) (hD : 0 < D) (he : 0 < eps)
    (hn : ‖p‖ ^ 2 ≤ ‖x‖ ^ 2) (hv : inner ℝ v p = inner ℝ v x) (hm : inner ℝ v x ≠ 0) :
    rmsPureRead D eps v p / rmsPureRead D eps v x =
      Real.sqrt ((‖x‖ ^ 2 + D * eps) / (‖p‖ ^ 2 + D * eps)) ∧
    1 ≤ rmsPureRead D eps v p / rmsPureRead D eps v x := by
  have hm' : rmsPureRead D eps v x ≠ 0 := div_ne_zero hm (rmsScale_pos D eps x hD he).ne'
  rw [rmsPureRead_margin_factor D eps x p v hD he hv, mul_div_cancel_right₀ _ hm']
  refine ⟨rmsScale_ratio D eps x p hD he, (one_le_div (rmsScale_pos D eps p hD he)).mpr ?_⟩
  apply Real.sqrt_le_sqrt
  exact add_le_add le_rfl (div_le_div_of_nonneg_right hn hD.le)

theorem orthResidual_projected_margin (u : I → E) (hu : Orthonormal ℝ u) (D eps : ℝ) (x v : E)
    (hD : 0 < D) (he : 0 < eps) (hv : ∀ i, inner ℝ v (u i) = 0) (hm : inner ℝ v x ≠ 0) :
    rmsPureRead D eps v (orthResidual u x) / rmsPureRead D eps v x =
      Real.sqrt ((‖x‖ ^ 2 + D * eps) / (‖orthResidual u x‖ ^ 2 + D * eps)) ∧
    1 ≤ rmsPureRead D eps v (orthResidual u x) / rmsPureRead D eps v x := by
  apply rmsPureRead_margin_ratio D eps x _ v hD he _ (orthResidual_retained_read u x v hv) hm
  rw [orthResidual_energy u hu]
  exact sub_le_self _ (Finset.sum_nonneg fun _ _ => sq_nonneg _)

/-- Per-anchor InfoNCE contrastive cross-entropy loss `-log softmax_β(⟨u_i, v_·⟩)_i`. -/
noncomputable def infoNCEAnchor {K : ℕ} (β : ℝ) (u v : Fin K → E) (i : Fin K) : ℝ :=
  -Real.log (softmax β (fun j => inner ℝ (u i) (v j)) i)

/-- Batch-averaged InfoNCE contrastive loss `(1 / K) ∑_i infoNCEAnchor β u v i`. -/
noncomputable def infoNCELoss {K : ℕ} (β : ℝ) (u v : Fin K → E) : ℝ :=
  (1 / (K : ℝ)) * ∑ i : Fin K, infoNCEAnchor β u v i

/-- Exact Simplex-ETF InfoNCE global lower-bound constant
`log (1 + (K - 1) * exp (-β * (K / (K - 1))))`. -/
noncomputable def infoNCEETFFloor (K : ℕ) (β : ℝ) : ℝ :=
  Real.log (1 + ((K : ℝ) - 1) * Real.exp (-β * ((K : ℝ) / ((K : ℝ) - 1))))

theorem infoNCEAnchor_eq {K : ℕ} (hK : 1 ≤ K) (β : ℝ) (u v : Fin K → E) (i : Fin K) :
    infoNCEAnchor β u v i =
      -β * inner ℝ (u i) (v i) + Real.log (∑ j : Fin K, Real.exp (β * inner ℝ (u i) (v j))) := by
  haveI : Nonempty (Fin K) := Fin.pos_iff_nonempty.mp (by omega)
  unfold infoNCEAnchor; rw [log_softmax]; ring

theorem infoNCEAnchor_eq_log_one_add {K : ℕ} (hK : 1 ≤ K) (β : ℝ) (u v : Fin K → E) (i : Fin K) :
    infoNCEAnchor β u v i =
      Real.log (1 + ∑ j ∈ Finset.univ.erase i,
        Real.exp (β * (inner ℝ (u i) (v j) - inner ℝ (u i) (v i)))) := by
  rw [infoNCEAnchor_eq hK]
  have hsplit : ∑ j : Fin K, Real.exp (β * inner ℝ (u i) (v j)) =
      Real.exp (β * inner ℝ (u i) (v i)) *
        (1 + ∑ j ∈ Finset.univ.erase i,
          Real.exp (β * (inner ℝ (u i) (v j) - inner ℝ (u i) (v i)))) := by
    rw [← Finset.add_sum_erase Finset.univ (fun j => Real.exp (β * inner ℝ (u i) (v j)))
      (Finset.mem_univ i), mul_add, mul_one, Finset.mul_sum]
    congr 1; refine Finset.sum_congr rfl fun j _ => ?_
    rw [← Real.exp_add]; congr 1; ring
  have hpos_s : 0 < 1 + ∑ j ∈ Finset.univ.erase i,
      Real.exp (β * (inner ℝ (u i) (v j) - inner ℝ (u i) (v i))) :=
    add_pos_of_pos_of_nonneg zero_lt_one (Finset.sum_nonneg fun _ _ => (Real.exp_pos _).le)
  rw [hsplit, Real.log_mul (Real.exp_pos _).ne' hpos_s.ne', Real.log_exp]; ring

/-- **Derivative-Free Strict Exponential Jensen Inequality:**
For any nonempty `S : Finset ι`, `β > 0`, and `f : ι → ℝ`, letting `μ = (∑_S f) / |S|`,
`|S| * exp (β * μ) ≤ ∑_{j ∈ S} exp (β * f j)`, with equality **iff** `∀ j ∈ S, f j = μ`. -/
theorem sum_exp_ge_card_mul_exp_avg {ι : Type*} (S : Finset ι) (hS : S.Nonempty)
    {β : ℝ} (hβ : 0 < β) (f : ι → ℝ) :
    let μ := (∑ j ∈ S, f j) / (S.card : ℝ)
    (S.card : ℝ) * Real.exp (β * μ) ≤ ∑ j ∈ S, Real.exp (β * f j) ∧
      ((S.card : ℝ) * Real.exp (β * μ) = ∑ j ∈ S, Real.exp (β * f j) ↔
        ∀ j ∈ S, f j = μ) := by
  intro μ
  have hScard : (0 : ℝ) < (S.card : ℝ) := Nat.cast_pos.mpr hS.card_pos
  have hsum_zero : ∑ j ∈ S, (1 + β * (f j - μ)) = (S.card : ℝ) := by
    rw [Finset.sum_add_distrib, Finset.sum_const, nsmul_eq_mul, mul_one, ← Finset.mul_sum,
      Finset.sum_sub_distrib, Finset.sum_const, nsmul_eq_mul,
      mul_div_cancel₀ _ hScard.ne', sub_self, mul_zero, add_zero]
  have hterm : ∀ j ∈ S, 1 + β * (f j - μ) ≤ Real.exp (β * (f j - μ)) := fun j _ => by
    linarith [Real.add_one_le_exp (β * (f j - μ))]
  have hscale : ∑ j ∈ S, Real.exp (β * f j) =
      Real.exp (β * μ) * ∑ j ∈ S, Real.exp (β * (f j - μ)) := by
    rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun j _ => ?_
    rw [← Real.exp_add]; congr 1; ring
  have hexp_pos : 0 < Real.exp (β * μ) := Real.exp_pos _
  refine ⟨?_, ?_, ?_⟩
  · rw [hscale, mul_comm (S.card : ℝ)]
    exact mul_le_mul_of_nonneg_left (hsum_zero ▸ Finset.sum_le_sum hterm) hexp_pos.le
  · intro heq
    rw [hscale, mul_comm (S.card : ℝ)] at heq
    have hall := (Finset.sum_eq_sum_iff_of_le hterm).mp
      (hsum_zero.trans (mul_left_cancel₀ hexp_pos.ne' heq))
    intro j hj; by_contra hne
    have hlt := Real.add_one_lt_exp (mul_ne_zero hβ.ne' (sub_ne_zero.mpr hne))
    linarith [hall j hj]
  · intro hall
    rw [Finset.sum_congr rfl fun j hj => by rw [hall j hj], Finset.sum_const, nsmul_eq_mul]

/-- **Derivative-Free Strict Tangent Inequality for `t ↦ log (1 + c * exp (β * t))`:**
For `c > 0`, `β > 0`, and any base point `t₀ : ℝ`, letting `p = (c exp(β t₀)) / (1 + c exp(β t₀))`,
`log (1 + c exp(β t₀)) + β p (t - t₀) ≤ log (1 + c exp(β t))`, with equality **iff** `t = t₀`. -/
theorem logOneAddExp_strict_tangent {c β : ℝ} (hc : 0 < c) (hβ : 0 < β) (t₀ t : ℝ) :
    let a := c * Real.exp (β * t₀)
    let p := a / (1 + a)
    Real.log (1 + c * Real.exp (β * t₀)) + β * p * (t - t₀) ≤
      Real.log (1 + c * Real.exp (β * t)) ∧
      (Real.log (1 + c * Real.exp (β * t₀)) + β * p * (t - t₀) =
        Real.log (1 + c * Real.exp (β * t)) ↔ t = t₀) := by
  intro a p
  have ha : 0 < a := mul_pos hc (Real.exp_pos _)
  have h1a : 0 < 1 + a := by linarith
  have hp_pos : 0 < p := div_pos ha h1a
  have h1mp : 0 < 1 - p := by linarith [(div_lt_one h1a).mpr (by linarith : a < 1 + a)]
  set u := β * (t - t₀)
  have hexp_ident : (1 + c * Real.exp (β * t)) / ((1 + a) * Real.exp (p * u)) =
      (1 - p) * Real.exp (-p * u) + p * Real.exp ((1 - p) * u) := by
    have h1 : c * Real.exp (β * t) = a * Real.exp u := by
      dsimp only [a, u]; rw [mul_assoc, ← Real.exp_add]; congr 2; ring
    have h2 : 1 - p = 1 / (1 + a) := by dsimp only [p]; field_simp [h1a.ne']; ring
    have he1 : Real.exp u / Real.exp (p * u) = Real.exp ((1 - p) * u) := by
      rw [← Real.exp_sub]; congr 1; ring
    have he2 : 1 / Real.exp (p * u) = Real.exp (-p * u) := by
      rw [one_div, ← Real.exp_neg]; congr 1; ring
    rw [h1]
    calc (1 + a * Real.exp u) / ((1 + a) * Real.exp (p * u))
        = (1 / (1 + a)) * (1 / Real.exp (p * u)) +
            (a / (1 + a)) * (Real.exp u / Real.exp (p * u)) := by
            field_simp [h1a.ne', (Real.exp_pos (p * u)).ne']
      _ = (1 - p) * Real.exp (-p * u) + p * Real.exp ((1 - p) * u) := by rw [he1, he2, ← h2]
  have hlog_diff : Real.log (1 + c * Real.exp (β * t)) -
      (Real.log (1 + c * Real.exp (β * t₀)) + β * p * (t - t₀)) =
      Real.log ((1 - p) * Real.exp (-p * u) + p * Real.exp ((1 - p) * u)) := by
    rw [← hexp_ident, Real.log_div (by positivity) (mul_pos h1a (Real.exp_pos _)).ne',
      Real.log_mul h1a.ne' (Real.exp_pos _).ne', Real.log_exp]
    dsimp only [a, u]; ring
  refine ⟨?_, ?_, ?_⟩
  · have hge : 1 ≤ (1 - p) * Real.exp (-p * u) + p * Real.exp ((1 - p) * u) := by
      nlinarith [Real.add_one_le_exp (-p * u), Real.add_one_le_exp ((1 - p) * u)]
    linarith [Real.log_nonneg hge, hlog_diff]
  · intro heq; by_contra hne
    have h1 := Real.add_one_lt_exp
      (mul_ne_zero (neg_ne_zero.mpr hp_pos.ne') (mul_ne_zero hβ.ne' (sub_ne_zero.mpr hne)))
    have hgt : 1 < (1 - p) * Real.exp (-p * u) + p * Real.exp ((1 - p) * u) := by
      nlinarith [Real.add_one_le_exp ((1 - p) * u)]
    linarith [Real.log_pos hgt, hlog_diff]
  · rintro rfl; ring

end ConservationAndInfoNCEPrimitives

section ConservationBridge

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Uniform sample mean `(1 / K) ∑_i v_i`. -/
noncomputable def unifMean {K : ℕ} (v : Fin K → E) : E :=
  weightedMean (fun _ : Fin K => (K : ℝ)⁻¹) v

/-- Conservation-indexed InfoNCE lower bound floor:
`log (1 + (K - 1) * exp (-β * (K * (1 - η) / (K - 1))))`,
interpolating continuously from the Simplex ETF floor at `η = 0`, through the nonnegative-orthant
orthonormal floor at `η = 1 / K`, to complete collapse `log K` at `η = 1`. -/
noncomputable def infoNCEConservationFloor (K : ℕ) (β η : ℝ) : ℝ :=
  Real.log (1 + ((K : ℝ) - 1) * Real.exp (-β * ((K : ℝ) * (1 - η) / ((K : ℝ) - 1))))

/-- `unifMean v` equals `(K : ℝ)⁻¹ • ∑ i, v i`. -/
theorem unifMean_eq_inv_smul_sum {K : ℕ} (v : Fin K → E) :
    unifMean v = (K : ℝ)⁻¹ • ∑ i : Fin K, v i := by
  unfold unifMean weightedMean
  rw [Finset.smul_sum]

omit [InnerProductSpace ℝ E] in
/-- For any unit family (`K ≥ 1`), the uniform energy equals `1`. -/
theorem unifMean_energy_eq_one {K : ℕ} (hK : 1 ≤ K) {v : Fin K → E} (hv : IsUnitFamily v) :
    weightedEnergy (fun _ : Fin K => (K : ℝ)⁻¹) v = 1 := by
  have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_one_le hK
  unfold weightedEnergy
  have hcongr : ∑ i : Fin K, (K : ℝ)⁻¹ * ‖v i‖ ^ 2 = ∑ _i : Fin K, (K : ℝ)⁻¹ :=
    Finset.sum_congr rfl fun i _ => by rw [hv i, one_pow, mul_one]
  rw [hcongr, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  exact mul_inv_cancel₀ hKpos.ne'

/-- **Exact Variance-Dispersion Split:**
For any unit family (`K ≥ 1`), `1 - ‖unifMean v‖² = (1 / K) ∑_i ‖v_i - unifMean v‖²`. -/
theorem unifMean_sample_split {K : ℕ} (hK : 1 ≤ K) {v : Fin K → E} (hv : IsUnitFamily v) :
    1 - ‖unifMean v‖ ^ 2 = (K : ℝ)⁻¹ * ∑ i : Fin K, ‖v i - unifMean v‖ ^ 2 := by
  haveI : NeZero K := ⟨by omega⟩
  have hsplit := uniform_sample_split v
  dsimp only at hsplit
  have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_one_le hK
  have hsum : (K : ℝ)⁻¹ * ∑ i : Fin K, ‖v i‖ ^ 2 = 1 := by
    have hcongr : ∑ i : Fin K, ‖v i‖ ^ 2 = ∑ _i : Fin K, (1 : ℝ) :=
      Finset.sum_congr rfl fun i _ => by rw [hv i, one_pow]
    rw [hcongr, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one]
    exact inv_mul_cancel₀ hKpos.ne'
  rw [hsum] at hsplit
  change 1 = ‖unifMean v‖ ^ 2 + (K : ℝ)⁻¹ * ∑ i : Fin K, ‖v i - unifMean v‖ ^ 2 at hsplit
  linarith

/-- Nonnegativity of the conservation index `η = ‖unifMean v‖²`. -/
theorem unifMean_norm_sq_nonneg {K : ℕ} (v : Fin K → E) :
    0 ≤ ‖unifMean v‖ ^ 2 :=
  sq_nonneg _

/-- Upper bound `‖unifMean v‖² ≤ 1` for every unit family (`K ≥ 1`). -/
theorem unifMean_norm_sq_le_one {K : ℕ} (hK : 1 ≤ K) {v : Fin K → E} (hv : IsUnitFamily v) :
    ‖unifMean v‖ ^ 2 ≤ 1 := by
  haveI : NeZero K := ⟨by omega⟩
  have he := unifMean_energy_eq_one hK hv
  have hc := uniform_conservation_index v
  dsimp only at hc
  have h := (hc (by rw [he]; exact zero_lt_one)).2.1
  simpa only [he, div_one, unifMean] using h

/-- **Exact Collapse Characterization:**
For a unit family (`K ≥ 1`), `‖unifMean v‖² = 1` if and only if all vectors collapse to `unifMean v`. -/
theorem unifMean_norm_sq_eq_one_iff {K : ℕ} (hK : 1 ≤ K) {v : Fin K → E} (hv : IsUnitFamily v) :
    ‖unifMean v‖ ^ 2 = 1 ↔ ∀ i : Fin K, v i = unifMean v := by
  haveI : NeZero K := ⟨by omega⟩
  have he := unifMean_energy_eq_one hK hv
  have hc := uniform_conservation_index v
  dsimp only at hc
  have h := (hc (by rw [he]; exact zero_lt_one)).2.2
  simpa only [he, div_one, unifMean] using h

/-- Exact centering characterization: `‖unifMean v‖² = 0 ↔ ∑_i v_i = 0`. -/
theorem unifMean_norm_sq_eq_zero_iff {K : ℕ} (hK : 1 ≤ K) (v : Fin K → E) :
    ‖unifMean v‖ ^ 2 = 0 ↔ ∑ i : Fin K, v i = 0 := by
  have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_one_le hK
  rw [sq_eq_zero_iff, norm_eq_zero, unifMean_eq_inv_smul_sum, smul_eq_zero]
  simp [inv_ne_zero hKpos.ne']

/-- **Exact Conservation-Gram Identity:**
For every unit family `v : Fin K → E` (`K ≥ 1`),
`∑_{i ≠ j} ⟨v_i, v_j⟩ = K² ‖unifMean v‖² - K`. -/
theorem sum_offdiag_inner_eq_conservation {K : ℕ} (hK : 1 ≤ K) {v : Fin K → E}
    (hv : IsUnitFamily v) :
    ∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, inner ℝ (v i) (v j) =
      (K : ℝ) ^ 2 * ‖unifMean v‖ ^ 2 - (K : ℝ) := by
  have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_one_le hK
  have hsum_norm : ‖unifMean v‖ ^ 2 = ((K : ℝ)⁻¹) ^ 2 * ‖∑ i : Fin K, v i‖ ^ 2 := by
    rw [unifMean_eq_inv_smul_sum, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hKpos),
      mul_pow]
  have hK2 : (K : ℝ) ^ 2 * ‖unifMean v‖ ^ 2 = ‖∑ i : Fin K, v i‖ ^ 2 := by
    rw [hsum_norm]
    field_simp [hKpos.ne']
  rw [hK2, sum_unit_norm_sq_eq hv]
  ring

/-- **Conservation-Indexed Coherence Floor:**
For every unit family (`K ≥ 2`), there exists a distinct pair `i ≠ j` with
`((K * ‖unifMean v‖² - 1) / (K - 1)) ≤ ⟨v_i, v_j⟩`. -/
theorem conservation_coherence_floor {K : ℕ} (hK : 2 ≤ K) {v : Fin K → E} (hv : IsUnitFamily v) :
    ∃ i j : Fin K, i ≠ j ∧
      ((K : ℝ) * ‖unifMean v‖ ^ 2 - 1) / ((K : ℝ) - 1) ≤ inner ℝ (v i) (v j) := by
  by_contra hnot
  set c := ((K : ℝ) * ‖unifMean v‖ ^ 2 - 1) / ((K : ℝ) - 1)
  have hlt : ∀ i : Fin K, ∀ j ∈ Finset.univ.erase i, inner ℝ (v i) (v j) < c := fun i j hj =>
    lt_of_not_ge fun hle => hnot ⟨i, j, (Finset.mem_erase.mp hj).1.symm, hle⟩
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  have hne_i : (Finset.univ : Finset (Fin K)).Nonempty :=
    Finset.univ_nonempty_iff.mpr (Fin.pos_iff_nonempty.mp (by omega))
  have hsum_lt :
      ∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, inner ℝ (v i) (v j) <
        ∑ i : Fin K, ∑ _j ∈ Finset.univ.erase i, c :=
    Finset.sum_lt_sum_of_nonempty hne_i fun i _ =>
      Finset.sum_lt_sum_of_nonempty (erase_univ_nonempty_local hK i) fun j hj => hlt i j hj
  rw [sum_offdiag_const hK c, sum_offdiag_inner_eq_conservation (by omega) hv] at hsum_lt
  have hrhs : (K : ℝ) * ((K : ℝ) - 1) * c = (K : ℝ) ^ 2 * ‖unifMean v‖ ^ 2 - (K : ℝ) := by
    dsimp only [c]
    field_simp [hKm1.ne']
  linarith

/-- **Conservation-Equiangularity Upper-Bound `iff`:**
A unit family (`K ≥ 2`) satisfies `⟨v_i, v_j⟩ ≤ (K η - 1) / (K - 1)` for all `i ≠ j`
if and only if every distinct pair equals `(K η - 1) / (K - 1)` identically. -/
theorem conservation_equiangular_iff_all_le {K : ℕ} (hK : 2 ≤ K) {v : Fin K → E}
    (hv : IsUnitFamily v) :
    (∀ i j : Fin K, i ≠ j →
        inner ℝ (v i) (v j) ≤ ((K : ℝ) * ‖unifMean v‖ ^ 2 - 1) / ((K : ℝ) - 1)) ↔
      ∀ i j : Fin K, i ≠ j →
        inner ℝ (v i) (v j) = ((K : ℝ) * ‖unifMean v‖ ^ 2 - 1) / ((K : ℝ) - 1) := by
  set c := ((K : ℝ) * ‖unifMean v‖ ^ 2 - 1) / ((K : ℝ) - 1)
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  constructor
  · intro hall
    have hsum_eq :
        ∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, inner ℝ (v i) (v j) =
          ∑ i : Fin K, ∑ _j ∈ Finset.univ.erase i, c := by
      rw [sum_offdiag_inner_eq_conservation (by omega) hv, sum_offdiag_const hK c]
      dsimp only [c]
      field_simp [hKm1.ne']
    have hle_row : ∀ i ∈ (Finset.univ : Finset (Fin K)),
        ∑ j ∈ Finset.univ.erase i, inner ℝ (v i) (v j) ≤ ∑ _j ∈ Finset.univ.erase i, c :=
      fun i _ => Finset.sum_le_sum fun j hj => hall i j (Finset.mem_erase.mp hj).1.symm
    have houter := (Finset.sum_eq_sum_iff_of_le hle_row).mp hsum_eq
    intro i j hij
    have hle_entry : ∀ l ∈ Finset.univ.erase i, inner ℝ (v i) (v l) ≤ c :=
      fun l hl => hall i l (Finset.mem_erase.mp hl).1.symm
    exact (Finset.sum_eq_sum_iff_of_le hle_entry).mp (houter i (Finset.mem_univ i)) j
      (Finset.mem_erase.mpr ⟨hij.symm, Finset.mem_univ j⟩)
  · intro heq i j hij
    exact (heq i j hij).le

end ConservationBridge

section InfoNCEContinuum

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- At `η = 0` (centered), `infoNCEConservationFloor` reduces identically to `infoNCEETFFloor`. -/
theorem infoNCEConservationFloor_zero (K : ℕ) (β : ℝ) :
    infoNCEConservationFloor K β 0 = infoNCEETFFloor K β := by
  unfold infoNCEConservationFloor infoNCEETFFloor
  ring_nf

/-- At `η = 1` (full collapse), `infoNCEConservationFloor` equals `log K`. -/
theorem infoNCEConservationFloor_one (K : ℕ) (β : ℝ) :
    infoNCEConservationFloor K β 1 = Real.log (K : ℝ) := by
  unfold infoNCEConservationFloor
  simp

/-- At `η = 1 / K` (orthonormal / nonnegative-orthant boundary), `infoNCEConservationFloor` equals
`log (1 + (K - 1) * exp (-β))`. -/
theorem infoNCEConservationFloor_inv_card {K : ℕ} (hK : 2 ≤ K) (β : ℝ) :
    infoNCEConservationFloor K β (K : ℝ)⁻¹ = Real.log (1 + ((K : ℝ) - 1) * Real.exp (-β)) := by
  have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_one_le (by omega)
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  unfold infoNCEConservationFloor
  have hfrac : (K : ℝ) * (1 - (K : ℝ)⁻¹) / ((K : ℝ) - 1) = 1 := by
    field_simp [hKpos.ne', hKm1.ne']
  rw [hfrac, mul_one]

/-- `infoNCEConservationFloor K β` is strictly increasing in the conservation index `η`. -/
theorem infoNCEConservationFloor_strictMono {K : ℕ} (hK : 2 ≤ K) {β : ℝ} (hβ : 0 < β) :
    StrictMono (infoNCEConservationFloor K β) := by
  intro η₁ η₂ hlt
  have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_one_le (by omega)
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  unfold infoNCEConservationFloor
  apply Real.log_lt_log (by positivity)
  apply add_lt_add_of_le_of_lt le_rfl
  apply mul_lt_mul_of_pos_left _ hKm1
  apply Real.exp_lt_exp.mpr
  have hfrac_lt : (K : ℝ) * (1 - η₂) / ((K : ℝ) - 1) < (K : ℝ) * (1 - η₁) / ((K : ℝ) - 1) := by
    apply div_lt_div_of_pos_right _ hKm1
    exact mul_lt_mul_of_pos_left (by linarith) hKpos
  nlinarith

private noncomputable def selfOffDiagAvg {K : ℕ} (v : Fin K → E) (i : Fin K) : ℝ :=
  (∑ j ∈ Finset.univ.erase i, (inner ℝ (v i) (v j) - inner ℝ (v i) (v i))) / ((K : ℝ) - 1)

private theorem self_anchor_jensen {K : ℕ} (hK : 2 ≤ K) {β : ℝ} (hβ : 0 < β)
    (v : Fin K → E) (i : Fin K) :
    Real.log (1 + ((K : ℝ) - 1) * Real.exp (β * selfOffDiagAvg v i)) ≤ infoNCEAnchor β v v i ∧
      (Real.log (1 + ((K : ℝ) - 1) * Real.exp (β * selfOffDiagAvg v i)) = infoNCEAnchor β v v i →
        ∀ j ∈ Finset.univ.erase i,
          inner ℝ (v i) (v j) - inner ℝ (v i) (v i) = selfOffDiagAvg v i) := by
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  have hj := sum_exp_ge_card_mul_exp_avg (Finset.univ.erase i) (erase_univ_nonempty_local hK i) hβ
    (fun j => inner ℝ (v i) (v j) - inner ℝ (v i) (v i))
  rw [erase_univ_card_real_local hK i] at hj
  rw [infoNCEAnchor_eq_log_one_add (by omega)]
  have hpos_lhs : (0 : ℝ) < 1 + ((K : ℝ) - 1) * Real.exp (β * selfOffDiagAvg v i) := by positivity
  have hpos_rhs : 0 < 1 + ∑ j ∈ Finset.univ.erase i,
      Real.exp (β * (inner ℝ (v i) (v j) - inner ℝ (v i) (v i))) :=
    add_pos_of_pos_of_nonneg zero_lt_one (Finset.sum_nonneg fun _ _ => (Real.exp_pos _).le)
  unfold selfOffDiagAvg at hpos_lhs ⊢
  refine ⟨Real.log_le_log hpos_lhs (by linarith [hj.1]), fun heq => ?_⟩
  have hinj := Real.log_injOn_pos hpos_lhs hpos_rhs heq
  exact hj.2.mp (by linarith)

private theorem sum_selfOffDiagAvg_eq {K : ℕ} (hK : 2 ≤ K) {v : Fin K → E} (hv : IsUnitFamily v) :
    ∑ i : Fin K, selfOffDiagAvg v i =
      (K : ℝ) * -((K : ℝ) * (1 - ‖unifMean v‖ ^ 2) / ((K : ℝ) - 1)) := by
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  have hdiag : ∀ i : Fin K, inner ℝ (v i) (v i) = 1 := fun i => by
    rw [real_inner_self_eq_norm_sq, hv i, one_pow]
  unfold selfOffDiagAvg
  rw [← Finset.sum_div]
  simp_rw [hdiag, Finset.sum_sub_distrib]
  rw [sum_offdiag_inner_eq_conservation (by omega) hv, sum_offdiag_const hK (1 : ℝ)]
  field_simp [hKm1.ne']
  ring

/-- **Conservation-Indexed InfoNCE Lower Bound:**
For every unit family `v : Fin K → E` (`K ≥ 2`, `β > 0`), letting `η = ‖unifMean v‖²`,
`infoNCEConservationFloor K β η ≤ infoNCELoss β v v`. -/
theorem infonce_conservation_lower_bound {K : ℕ} (hK : 2 ≤ K) {β : ℝ} (hβ : 0 < β)
    {v : Fin K → E} (hv : IsUnitFamily v) :
    infoNCEConservationFloor K β (‖unifMean v‖ ^ 2) ≤ infoNCELoss β v v := by
  have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_one_le (by omega)
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  set η : ℝ := ‖unifMean v‖ ^ 2
  set t₀ : ℝ := -((K : ℝ) * (1 - η) / ((K : ℝ) - 1))
  set a : ℝ := ((K : ℝ) - 1) * Real.exp (β * t₀)
  set p : ℝ := a / (1 + a)
  have hfloor : Real.log (1 + ((K : ℝ) - 1) * Real.exp (β * t₀)) = infoNCEConservationFloor K β η := by
    unfold infoNCEConservationFloor
    rw [show β * t₀ = -β * ((K : ℝ) * (1 - η) / ((K : ℝ) - 1)) by dsimp only [t₀]; ring]
  have hstep : ∀ i : Fin K,
      infoNCEConservationFloor K β η + β * p * (selfOffDiagAvg v i - t₀) ≤ infoNCEAnchor β v v i :=
    fun i => by
      have ht := (logOneAddExp_strict_tangent hKm1 hβ t₀ (selfOffDiagAvg v i)).1
      rw [hfloor] at ht
      exact le_trans ht (self_anchor_jensen hK hβ v i).1
  have hsum_le :
      ∑ i : Fin K, (infoNCEConservationFloor K β η + β * p * (selfOffDiagAvg v i - t₀)) ≤
        ∑ i : Fin K, infoNCEAnchor β v v i :=
    Finset.sum_le_sum fun i _ => hstep i
  rw [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
    ← Finset.mul_sum, Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
    nsmul_eq_mul, sum_selfOffDiagAvg_eq hK hv] at hsum_le
  have hcancel : (K : ℝ) * infoNCEConservationFloor K β η ≤ ∑ i : Fin K, infoNCEAnchor β v v i := by
    dsimp only [η, t₀] at hsum_le
    linarith
  unfold infoNCELoss
  calc infoNCEConservationFloor K β η
      = (1 / (K : ℝ)) * ((K : ℝ) * infoNCEConservationFloor K β η) := by field_simp [hKpos.ne']
    _ ≤ (1 / (K : ℝ)) * ∑ i : Fin K, infoNCEAnchor β v v i :=
        mul_le_mul_of_nonneg_left hcancel (by positivity)

/-- **Conservation-Indexed InfoNCE Exact Equality `iff`:**
A unit family `v : Fin K → E` (`K ≥ 2`, `β > 0`) attains the conservation-indexed floor
`infoNCEConservationFloor K β ‖unifMean v‖²` **if and only if** it is equiangular at
`⟨v_i, v_j⟩ = (K ‖unifMean v‖² - 1) / (K - 1)` for all `i ≠ j`. -/
theorem infonce_conservation_eq_iff {K : ℕ} (hK : 2 ≤ K) {β : ℝ} (hβ : 0 < β)
    {v : Fin K → E} (hv : IsUnitFamily v) :
    infoNCELoss β v v = infoNCEConservationFloor K β (‖unifMean v‖ ^ 2) ↔
      ∀ i j : Fin K, i ≠ j →
        inner ℝ (v i) (v j) = ((K : ℝ) * ‖unifMean v‖ ^ 2 - 1) / ((K : ℝ) - 1) := by
  have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_one_le (by omega)
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  set η : ℝ := ‖unifMean v‖ ^ 2
  set t₀ : ℝ := -((K : ℝ) * (1 - η) / ((K : ℝ) - 1))
  set a : ℝ := ((K : ℝ) - 1) * Real.exp (β * t₀)
  set p : ℝ := a / (1 + a)
  have hfloor : Real.log (1 + ((K : ℝ) - 1) * Real.exp (β * t₀)) = infoNCEConservationFloor K β η := by
    unfold infoNCEConservationFloor
    rw [show β * t₀ = -β * ((K : ℝ) * (1 - η) / ((K : ℝ) - 1)) by dsimp only [t₀]; ring]
  constructor
  · intro heq
    have hstep1 := fun i => self_anchor_jensen hK hβ v i
    have hstep2 := fun i => logOneAddExp_strict_tangent hKm1 hβ t₀ (selfOffDiagAvg v i)
    have hstep : ∀ i ∈ (Finset.univ : Finset (Fin K)),
        infoNCEConservationFloor K β η + β * p * (selfOffDiagAvg v i - t₀) ≤ infoNCEAnchor β v v i :=
      fun i _ => by
        have ht := (hstep2 i).1
        rw [hfloor] at ht
        exact le_trans ht (hstep1 i).1
    have hsum_anchor : ∑ i : Fin K, infoNCEAnchor β v v i =
        (K : ℝ) * infoNCEConservationFloor K β η := by
      unfold infoNCELoss at heq
      field_simp [hKpos.ne'] at heq
      linarith
    have hsum_eq :
        ∑ i : Fin K, (infoNCEConservationFloor K β η + β * p * (selfOffDiagAvg v i - t₀)) =
          ∑ i : Fin K, infoNCEAnchor β v v i := by
      rw [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
        nsmul_eq_mul, ← Finset.mul_sum, Finset.sum_sub_distrib, Finset.sum_const,
        Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, sum_selfOffDiagAvg_eq hK hv, hsum_anchor]
      dsimp only [η, t₀]
      ring
    have hall := (Finset.sum_eq_sum_iff_of_le hstep).mp hsum_eq
    intro i j hij
    have hi_eq := hall i (Finset.mem_univ i)
    have ht_le := (hstep2 i).1
    rw [hfloor] at ht_le
    have ht_eq : Real.log (1 + ((K : ℝ) - 1) * Real.exp (β * t₀)) +
        β * p * (selfOffDiagAvg v i - t₀) =
        Real.log (1 + ((K : ℝ) - 1) * Real.exp (β * selfOffDiagAvg v i)) := by
      rw [hfloor]
      exact le_antisymm ht_le (by linarith [(hstep1 i).1])
    have hd_eq : selfOffDiagAvg v i = t₀ := (hstep2 i).2.mp ht_eq
    have hj_eq : Real.log (1 + ((K : ℝ) - 1) * Real.exp (β * selfOffDiagAvg v i)) =
        infoNCEAnchor β v v i :=
      le_antisymm (hstep1 i).1 (by linarith [ht_le])
    have hdiff := (hstep1 i).2 hj_eq j (Finset.mem_erase.mpr ⟨hij.symm, Finset.mem_univ j⟩)
    rw [hd_eq, real_inner_self_eq_norm_sq, hv i, one_pow] at hdiff
    dsimp only [t₀] at hdiff
    have hval : inner ℝ (v i) (v j) = 1 - (K : ℝ) * (1 - η) / ((K : ℝ) - 1) := by linarith
    rw [hval]
    field_simp [hKm1.ne']
    ring
  · intro hequi
    have hanchor : ∀ i : Fin K, infoNCEAnchor β v v i = infoNCEConservationFloor K β η := fun i => by
      rw [infoNCEAnchor_eq_log_one_add (by omega)]
      unfold infoNCEConservationFloor
      congr 1
      have hterm : ∀ j ∈ Finset.univ.erase i,
          Real.exp (β * (inner ℝ (v i) (v j) - inner ℝ (v i) (v i))) =
            Real.exp (-β * ((K : ℝ) * (1 - η) / ((K : ℝ) - 1))) := fun j hj => by
        rw [hequi i j (Finset.mem_erase.mp hj).1.symm, real_inner_self_eq_norm_sq, hv i, one_pow]
        congr 1
        dsimp only [η]
        field_simp [hKm1.ne']
        ring
      rw [Finset.sum_congr rfl hterm, Finset.sum_const, nsmul_eq_mul, erase_univ_card_real_local hK i]
    unfold infoNCELoss
    simp_rw [hanchor, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    field_simp [hKpos.ne']

end InfoNCEContinuum

section NonnegOrthant

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Any unit family in a nonnegative inner-product cone (`∀ i j, 0 ≤ ⟨v_i, v_j⟩`) satisfies
`‖unifMean v‖² ≥ 1 / K`. -/
theorem unifMean_norm_sq_ge_inv_of_nonneg_inner {K : ℕ} (hK : 1 ≤ K) {v : Fin K → E}
    (hv : IsUnitFamily v) (hnn : ∀ i j : Fin K, 0 ≤ inner ℝ (v i) (v j)) :
    (K : ℝ)⁻¹ ≤ ‖unifMean v‖ ^ 2 := by
  have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_one_le hK
  have hoff_nn : 0 ≤ ∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, inner ℝ (v i) (v j) :=
    Finset.sum_nonneg fun i _ => Finset.sum_nonneg fun j _ => hnn i j
  rw [sum_offdiag_inner_eq_conservation hK hv] at hoff_nn
  have hmul : (K : ℝ) ≤ (K : ℝ) ^ 2 * ‖unifMean v‖ ^ 2 := by linarith
  have hinv_le : (K : ℝ)⁻¹ * (K : ℝ) ≤ (K : ℝ)⁻¹ * ((K : ℝ) ^ 2 * ‖unifMean v‖ ^ 2) :=
    mul_le_mul_of_nonneg_left hmul (inv_nonneg.mpr hKpos.le)
  have h1 : (K : ℝ)⁻¹ * (K : ℝ) = 1 := inv_mul_cancel₀ hKpos.ne'
  have h2 : (K : ℝ)⁻¹ * ((K : ℝ) ^ 2 * ‖unifMean v‖ ^ 2) = (K : ℝ) * ‖unifMean v‖ ^ 2 := by
    field_simp [hKpos.ne']
  rw [h1, h2] at hinv_le
  exact (inv_le_iff_one_le_mul₀' hKpos).mpr hinv_le

/-- **Nonnegative-Orthant InfoNCE Lower Bound:**
For any unit family `v : Fin K → E` (`K ≥ 2`, `β > 0`) with nonnegative pairwise inner products
`0 ≤ ⟨v_i, v_j⟩` (e.g., ReLU-gated embeddings), `log (1 + (K - 1) exp (-β)) ≤ infoNCELoss β v v`. -/
theorem infonce_nonneg_orthant_lower_bound {K : ℕ} (hK : 2 ≤ K) {β : ℝ} (hβ : 0 < β)
    {v : Fin K → E} (hv : IsUnitFamily v) (hnn : ∀ i j : Fin K, 0 ≤ inner ℝ (v i) (v j)) :
    Real.log (1 + ((K : ℝ) - 1) * Real.exp (-β)) ≤ infoNCELoss β v v := by
  rw [← infoNCEConservationFloor_inv_card hK β]
  exact le_trans
    ((infoNCEConservationFloor_strictMono hK hβ).monotone
      (unifMean_norm_sq_ge_inv_of_nonneg_inner (by omega) hv hnn))
    (infonce_conservation_lower_bound hK hβ hv)

/-- **Nonnegative-Orthant Orthonormal Minimizer `iff`:**
Among unit families with nonnegative pairwise inner products (`K ≥ 2`, `β > 0`), InfoNCE attains
its nonnegative-orthant floor `log (1 + (K - 1) exp (-β))` **if and only if** `Orthonormal ℝ v`. -/
theorem infonce_nonneg_orthant_min_iff_orthonormal {K : ℕ} (hK : 2 ≤ K) {β : ℝ} (hβ : 0 < β)
    {v : Fin K → E} (hv : IsUnitFamily v) (hnn : ∀ i j : Fin K, 0 ≤ inner ℝ (v i) (v j)) :
    infoNCELoss β v v = Real.log (1 + ((K : ℝ) - 1) * Real.exp (-β)) ↔ Orthonormal ℝ v := by
  have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_one_le (by omega)
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  constructor
  · intro heq
    have hη_ge := unifMean_norm_sq_ge_inv_of_nonneg_inner (by omega) hv hnn
    have hmono := (infoNCEConservationFloor_strictMono hK hβ).monotone hη_ge
    have hlb := infonce_conservation_lower_bound hK hβ hv
    rw [← infoNCEConservationFloor_inv_card hK β] at heq
    have hfloor_eq : infoNCEConservationFloor K β (K : ℝ)⁻¹ =
        infoNCEConservationFloor K β (‖unifMean v‖ ^ 2) := by linarith
    have hη_eq : ‖unifMean v‖ ^ 2 = (K : ℝ)⁻¹ :=
      ((infoNCEConservationFloor_strictMono hK hβ).injective hfloor_eq).symm
    have hequi := (infonce_conservation_eq_iff hK hβ hv).mp (by linarith)
    refine ⟨hv, fun {i j} hij => ?_⟩
    dsimp only
    rw [hequi i j hij, hη_eq, mul_inv_cancel₀ hKpos.ne', sub_self, zero_div]
  · intro horth
    have hη_eq : ‖unifMean v‖ ^ 2 = (K : ℝ)⁻¹ := by
      have hsum := sum_offdiag_inner_eq_conservation (by omega) hv
      have hzero : ∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, inner ℝ (v i) (v j) = 0 :=
        Finset.sum_eq_zero fun i _ => Finset.sum_eq_zero fun j hj =>
          horth.2 (Finset.mem_erase.mp hj).1.symm
      rw [hzero] at hsum
      have hmul : (K : ℝ) ^ 2 * ‖unifMean v‖ ^ 2 = (K : ℝ) := by linarith
      field_simp [hKpos.ne']
      nlinarith
    rw [← infoNCEConservationFloor_inv_card hK β, ← hη_eq]
    refine (infonce_conservation_eq_iff hK hβ hv).mpr fun i j hij => ?_
    rw [horth.2 hij, hη_eq, mul_inv_cancel₀ hKpos.ne', sub_self, zero_div]

end NonnegOrthant

section RadiusContinuum

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

private theorem conservation_gap_div_two {K : ℕ} (hK : 2 ≤ K) (η : ℝ) :
    (1 - ((K : ℝ) * η - 1) / ((K : ℝ) - 1)) / 2 =
      (1 - η) * ((K : ℝ) / (2 * ((K : ℝ) - 1))) := by
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  field_simp [hKm1.ne']
  ring

private theorem conservation_radius_sqrt_eq {K : ℕ} (hK : 2 ≤ K) {η : ℝ} (hη1 : η ≤ 1) :
    Real.sqrt ((1 - ((K : ℝ) * η - 1) / ((K : ℝ) - 1)) / 2) =
      Real.sqrt (1 - η) * simplexRadius K := by
  rw [conservation_gap_div_two hK η, Real.sqrt_mul (sub_nonneg.mpr hη1)]
  rfl

/-- **Conservation-Indexed Worst-Class Certified Radius Ceiling:**
For every `K ≥ 2` unit family `v` and scale `α > 0`, letting `η = ‖unifMean v‖²`,
`worstClassRadius hK v α ≤ α * √(1 - η) * simplexRadius K`. -/
theorem worstClassRadius_conservation_ceiling {K : ℕ} (hK : 2 ≤ K) {v : Fin K → E}
    (hv : IsUnitFamily v) {α : ℝ} (hα : 0 < α) :
    worstClassRadius hK v α ≤ α * Real.sqrt (1 - ‖unifMean v‖ ^ 2) * simplexRadius K := by
  set η : ℝ := ‖unifMean v‖ ^ 2
  have hη1 : η ≤ 1 := unifMean_norm_sq_le_one (by omega) hv
  obtain ⟨i, j, hne, hcoh⟩ := conservation_coherence_floor hK hv
  have hle_wd := worstClassRadius_le_wallDist hK v α hne.symm
  by_cases heq : v i = v j
  · rw [nc_wallDist_eq_zero_of_eq heq] at hle_wd
    have hrhs_nn : 0 ≤ α * Real.sqrt (1 - η) * simplexRadius K :=
      mul_nonneg (mul_nonneg hα.le (Real.sqrt_nonneg _)) (simplexRadius_pos hK).le
    exact le_trans hle_wd hrhs_nn
  · rw [nc_wallDist_eq hv α heq] at hle_wd
    rw [mul_assoc]
    refine le_trans hle_wd (mul_le_mul_of_nonneg_left ?_ hα.le)
    rw [← conservation_radius_sqrt_eq hK hη1]
    exact Real.sqrt_le_sqrt (by linarith)

/-- **Conservation-Indexed Worst-Class Radius Ceiling Exact Equality `iff`:**
A unit family `v : Fin K → E` (`K ≥ 2`, `α > 0`) achieves the conservation-indexed radius ceiling
`α * √(1 - ‖unifMean v‖²) * simplexRadius K` **if and only if** it is equiangular at
`⟨v_i, v_j⟩ = (K ‖unifMean v‖² - 1) / (K - 1)` for all `i ≠ j`. -/
theorem worstClassRadius_conservation_ceiling_eq_iff {K : ℕ} (hK : 2 ≤ K) {v : Fin K → E}
    (hv : IsUnitFamily v) {α : ℝ} (hα : 0 < α) :
    worstClassRadius hK v α = α * Real.sqrt (1 - ‖unifMean v‖ ^ 2) * simplexRadius K ↔
      ∀ i j : Fin K, i ≠ j →
        inner ℝ (v i) (v j) = ((K : ℝ) * ‖unifMean v‖ ^ 2 - 1) / ((K : ℝ) - 1) := by
  set η : ℝ := ‖unifMean v‖ ^ 2
  have hη1 : η ≤ 1 := unifMean_norm_sq_le_one (by omega) hv
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  rcases hη1.eq_or_lt with hη_eq1 | hη_lt1
  · have hcoll : ∀ i : Fin K, v i = unifMean v :=
      (unifMean_norm_sq_eq_one_iff (by omega) hv).mp hη_eq1
    have hall_eq : ∀ i j : Fin K, v i = v j := fun i j => (hcoll i).trans (hcoll j).symm
    have hlhs : worstClassRadius hK v α = α * Real.sqrt (1 - η) * simplexRadius K := by
      rw [hη_eq1, sub_self, Real.sqrt_zero, mul_zero, zero_mul]
      have htop_zero : ∀ c : Fin K,
          topKRadius v {c} (singleton_wallPairs_nonempty hK c) (α • v c) = 0 := fun c => by
        have hwd_zero : ∀ p ∈ wallPairs ({c} : Finset (Fin K)), wallDist v (α • v c) p = 0 := by
          intro p hp
          rw [mem_wallPairs_iff, Finset.mem_singleton, Finset.mem_singleton] at hp
          rcases p with ⟨a, j⟩
          dsimp only at hp
          rw [hp.1]
          exact nc_wallDist_eq_zero_of_eq (hall_eq c j)
        apply le_antisymm
        · obtain ⟨p, hp⟩ := singleton_wallPairs_nonempty hK c
          exact (Finset.inf'_le _ hp).trans (hwd_zero p hp).le
        · unfold topKRadius
          rw [Finset.le_inf'_iff]
          exact fun p hp => (hwd_zero p hp).ge
      apply le_antisymm
      · have hne : (Finset.univ : Finset (Fin K)).Nonempty :=
          Finset.univ_nonempty_iff.mpr (Fin.pos_iff_nonempty.mp (by omega))
        obtain ⟨c, hc⟩ := hne
        exact (Finset.inf'_le _ hc).trans (htop_zero c).le
      · unfold worstClassRadius
        rw [Finset.le_inf'_iff]
        exact fun c _ => (htop_zero c).ge
    have hrhs : ∀ i j : Fin K, i ≠ j →
        inner ℝ (v i) (v j) = ((K : ℝ) * η - 1) / ((K : ℝ) - 1) := fun i j _ => by
      rw [hall_eq i j, real_inner_self_eq_norm_sq, hv j, one_pow, hη_eq1, mul_one,
        div_self hKm1.ne']
    exact iff_of_true hlhs hrhs
  · have htarget_pos : 0 < α * Real.sqrt (1 - η) * simplexRadius K :=
      mul_pos (mul_pos hα (Real.sqrt_pos.mpr (sub_pos.mpr hη_lt1))) (simplexRadius_pos hK)
    constructor
    · intro heq
      rw [← conservation_equiangular_iff_all_le hK hv]
      intro i j hij
      have hle : α * Real.sqrt (1 - η) * simplexRadius K ≤ wallDist v (α • v i) (i, j) := by
        rw [← heq]
        exact worstClassRadius_le_wallDist hK v α hij.symm
      have hne_v : v i ≠ v j := by
        intro hvij
        rw [nc_wallDist_eq_zero_of_eq hvij] at hle
        linarith
      rw [nc_wallDist_eq hv α hne_v, mul_assoc] at hle
      have hsqrt_le : Real.sqrt (1 - η) * simplexRadius K ≤
          Real.sqrt ((1 - inner ℝ (v i) (v j)) / 2) :=
        (mul_le_mul_iff_right₀ hα).mp hle
      rw [← conservation_radius_sqrt_eq hK hη1] at hsqrt_le
      have h1_nn : 0 ≤ (1 - ((K : ℝ) * η - 1) / ((K : ℝ) - 1)) / 2 := by
        rw [conservation_gap_div_two hK η]
        exact mul_nonneg (sub_nonneg.mpr hη1)
          (div_nonneg (cast_pos_of_one_le (by omega)).le (mul_pos two_pos hKm1).le)
      have h2_nn : 0 ≤ (1 - inner ℝ (v i) (v j)) / 2 := by
        have hlt := inner_lt_one_of_unit_ne (hv i) (hv j) hne_v
        linarith
      have hsq : (Real.sqrt ((1 - ((K : ℝ) * η - 1) / ((K : ℝ) - 1)) / 2)) ^ 2 ≤
          (Real.sqrt ((1 - inner ℝ (v i) (v j)) / 2)) ^ 2 := by
        nlinarith [Real.sqrt_nonneg ((1 - ((K : ℝ) * η - 1) / ((K : ℝ) - 1)) / 2),
          Real.sqrt_nonneg ((1 - inner ℝ (v i) (v j)) / 2)]
      rw [Real.sq_sqrt h1_nn, Real.sq_sqrt h2_nn] at hsq
      linarith
    · intro hequi
      have hc_lt1 : ((K : ℝ) * η - 1) / ((K : ℝ) - 1) < 1 := by
        rw [div_lt_one hKm1]
        have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_one_le (by omega)
        nlinarith
      have hinj : Function.Injective v := by
        intro i j hvij
        by_contra hne
        have h1 : inner ℝ (v i) (v j) = 1 :=
          (inner_eq_one_iff_eq_of_unit (hv i) (hv j)).mpr hvij
        have h2 := hequi i j hne
        linarith
      apply le_antisymm (worstClassRadius_conservation_ceiling hK hv hα)
      unfold worstClassRadius
      rw [Finset.le_inf'_iff]
      intro c _
      unfold topKRadius
      rw [Finset.le_inf'_iff]
      intro p hp
      rw [mem_wallPairs_iff, Finset.mem_singleton, Finset.mem_singleton] at hp
      rcases p with ⟨a, j⟩
      dsimp only at hp
      rw [hp.1]
      have hne_v : v c ≠ v j := fun hvEq => hp.2 (hinj hvEq).symm
      rw [nc_wallDist_eq hv α hne_v, hequi c j (Ne.symm hp.2), conservation_radius_sqrt_eq hK hη1,
        mul_assoc]

end RadiusContinuum

section PreRMSNormSinkRemoval

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

private theorem common_mode_diff_orth {I : Type*} {K : ℕ} (u : I → E) (v : Fin K → E)
    (hcomm : ∀ k : I, ∃ γ : ℝ, ∀ i : Fin K, inner ℝ (u k) (v i) = γ) (c j : Fin K) (k : I) :
    inner ℝ (v c - v j) (u k) = 0 := by
  obtain ⟨γ, hγ⟩ := hcomm k
  rw [real_inner_comm, inner_sub_right, hγ c, hγ j, sub_self]

/-- **Multiplicative Pre-RMSNorm Common-Mode Sink Removal Law (Unconditional on Margin Sign):**
Removing any orthonormal common-mode sink family `u` (`∀ k, ∃ γ, ∀ i, ⟨u_k, v_i⟩ = γ`) multiplies
every Pre-RMSNorm pairwise class margin `rmsPureRead D eps (v_c - v_j)` by the exact factor
`√((‖x‖² + D ε) / (‖orthResidual u x‖² + D ε))`. -/
theorem conservedProjection_common_mode_margin_mul {I : Type*} [Fintype I] {K : ℕ}
    (u : I → E) (v : Fin K → E)
    (hcomm : ∀ k : I, ∃ γ : ℝ, ∀ i : Fin K, inner ℝ (u k) (v i) = γ)
    (D eps : ℝ) (hD : 0 < D) (heps : 0 < eps) (c j : Fin K) (x : E) :
    rmsPureRead D eps (v c - v j) (orthResidual u x) =
      Real.sqrt ((‖x‖ ^ 2 + D * eps) / (‖orthResidual u x‖ ^ 2 + D * eps)) *
        rmsPureRead D eps (v c - v j) x := by
  have hret := orthResidual_retained_read u x (v c - v j)
    (common_mode_diff_orth u v hcomm c j)
  rw [rmsPureRead_margin_factor D eps x (orthResidual u x) (v c - v j)
    hD heps hret, rmsScale_ratio D eps x (orthResidual u x) hD heps]

/-- **Exact Pre-RMSNorm Common-Mode Sink Removal Margin Amplification Ratio:**
Whenever `⟨v_c - v_j, x⟩ ≠ 0`, removing orthonormal common-mode sink directions `u` amplifies the
Pre-RMSNorm pairwise margin by exact factor `√((‖x‖² + D ε) / (‖orthResidual u x‖² + D ε))`. -/
theorem conservedProjection_common_mode_margin_gain {I : Type*} [Fintype I] {K : ℕ}
    (u : I → E) (hu : Orthonormal ℝ u) (v : Fin K → E)
    (hcomm : ∀ k : I, ∃ γ : ℝ, ∀ i : Fin K, inner ℝ (u k) (v i) = γ)
    (D eps : ℝ) (hD : 0 < D) (heps : 0 < eps) (c j : Fin K) (x : E)
    (hm : inner ℝ (v c - v j) x ≠ 0) :
    rmsPureRead D eps (v c - v j) (orthResidual u x) /
      rmsPureRead D eps (v c - v j) x =
        Real.sqrt ((‖x‖ ^ 2 + D * eps) / (‖orthResidual u x‖ ^ 2 + D * eps)) :=
  (orthResidual_projected_margin u hu D eps x (v c - v j) hD heps
    (common_mode_diff_orth u v hcomm c j) hm).1

/-- **Monotonic Pre-RMSNorm Sink Removal Gain (`≥ 1`):**
Removing orthonormal common-mode sink directions never shrinks any nonzero Pre-RMSNorm class margin. -/
theorem conservedProjection_common_mode_margin_gain_ge_one {I : Type*} [Fintype I] {K : ℕ}
    (u : I → E) (hu : Orthonormal ℝ u) (v : Fin K → E)
    (hcomm : ∀ k : I, ∃ γ : ℝ, ∀ i : Fin K, inner ℝ (u k) (v i) = γ)
    (D eps : ℝ) (hD : 0 < D) (heps : 0 < eps) (c j : Fin K) (x : E)
    (hm : inner ℝ (v c - v j) x ≠ 0) :
    1 ≤ rmsPureRead D eps (v c - v j) (orthResidual u x) /
      rmsPureRead D eps (v c - v j) x :=
  (orthResidual_projected_margin u hu D eps x (v c - v j) hD heps
    (common_mode_diff_orth u v hcomm c j) hm).2

/-- **Strict Pre-RMSNorm Sink Removal Amplification `iff`:**
The Pre-RMSNorm margin gain strictly exceeds `1` **if and only if** `x` has a nonzero component
along at least one sink direction `u k`. -/
theorem conservedProjection_common_mode_margin_gain_gt_one_iff {I : Type*} [Fintype I] {K : ℕ}
    (u : I → E) (hu : Orthonormal ℝ u) (v : Fin K → E)
    (hcomm : ∀ k : I, ∃ γ : ℝ, ∀ i : Fin K, inner ℝ (u k) (v i) = γ)
    (D eps : ℝ) (hD : 0 < D) (heps : 0 < eps) (c j : Fin K) (x : E)
    (hm : inner ℝ (v c - v j) x ≠ 0) :
    1 < rmsPureRead D eps (v c - v j) (orthResidual u x) /
        rmsPureRead D eps (v c - v j) x ↔
      ∃ k : I, inner ℝ (u k) x ≠ 0 := by
  rw [conservedProjection_common_mode_margin_gain u hu v hcomm D eps hD heps c j x hm]
  have hden : 0 < ‖orthResidual u x‖ ^ 2 + D * eps := by positivity
  have hnum : 0 ≤ ‖x‖ ^ 2 + D * eps := by positivity
  have hres := orthResidual_energy u hu x
  constructor
  · intro hgt
    have h1 : (1 : ℝ) < (‖x‖ ^ 2 + D * eps) / (‖orthResidual u x‖ ^ 2 + D * eps) := by
      have hsq : (1 : ℝ) ^ 2 <
          (Real.sqrt ((‖x‖ ^ 2 + D * eps) / (‖orthResidual u x‖ ^ 2 + D * eps))) ^ 2 := by
        nlinarith [Real.sqrt_nonneg ((‖x‖ ^ 2 + D * eps) / (‖orthResidual u x‖ ^ 2 + D * eps))]
      rwa [one_pow, Real.sq_sqrt (div_nonneg hnum hden.le)] at hsq
    have hlt_sq : ‖orthResidual u x‖ ^ 2 < ‖x‖ ^ 2 := by
      have := (one_lt_div hden).mp h1
      linarith
    have hsum_pos : 0 < ∑ k : I, (inner ℝ (u k) x) ^ 2 := by linarith
    obtain ⟨k, _, hk⟩ := Finset.sum_pos_iff_of_nonneg (fun k _ => sq_nonneg (inner ℝ (u k) x)) |>.mp hsum_pos
    exact ⟨k, fun h0 => by simp [h0] at hk⟩
  · rintro ⟨k, hk⟩
    have hsum_pos : 0 < ∑ l : I, (inner ℝ (u l) x) ^ 2 :=
      Finset.sum_pos_iff_of_nonneg (fun l _ => sq_nonneg (inner ℝ (u l) x)) |>.mpr
        ⟨k, Finset.mem_univ k, sq_pos_of_ne_zero hk⟩
    have hlt_sq : ‖orthResidual u x‖ ^ 2 < ‖x‖ ^ 2 := by linarith
    have hgt1 : (1 : ℝ) < (‖x‖ ^ 2 + D * eps) / (‖orthResidual u x‖ ^ 2 + D * eps) :=
      (one_lt_div hden).mpr (by linarith)
    calc (1 : ℝ) = Real.sqrt 1 := Real.sqrt_one.symm
      _ < Real.sqrt ((‖x‖ ^ 2 + D * eps) / (‖orthResidual u x‖ ^ 2 + D * eps)) :=
          Real.sqrt_lt_sqrt zero_le_one hgt1

/-- **Common-Mode Property of Conservation-Optimal Families:**
Whenever a unit family `v` attains the conservation-indexed equiangular optimum
`∀ i ≠ j, ⟨v_i, v_j⟩ = (K ‖unifMean v‖² - 1) / (K - 1)`, its uniform mean `unifMean v` has
constant inner product `‖unifMean v‖²` with every class vector `v_i`. -/
theorem conservation_equiangular_mean_inner {K : ℕ} (hK : 2 ≤ K) {v : Fin K → E}
    (hv : IsUnitFamily v)
    (hequi : ∀ i j : Fin K, i ≠ j →
      inner ℝ (v i) (v j) = ((K : ℝ) * ‖unifMean v‖ ^ 2 - 1) / ((K : ℝ) - 1))
    (i : Fin K) :
    inner ℝ (unifMean v) (v i) = ‖unifMean v‖ ^ 2 := by
  have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_one_le (by omega)
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  conv_lhs => rw [unifMean_eq_inv_smul_sum]
  rw [real_inner_smul_left, sum_inner,
    ← Finset.add_sum_erase Finset.univ (fun j => inner ℝ (v j) (v i)) (Finset.mem_univ i),
    real_inner_self_eq_norm_sq, hv i, one_pow]
  have hoff : ∑ j ∈ Finset.univ.erase i, inner ℝ (v j) (v i) =
      ((K : ℝ) - 1) * (((K : ℝ) * ‖unifMean v‖ ^ 2 - 1) / ((K : ℝ) - 1)) := by
    have hcongr : ∑ j ∈ Finset.univ.erase i, inner ℝ (v j) (v i) =
        ∑ _j ∈ Finset.univ.erase i, (((K : ℝ) * ‖unifMean v‖ ^ 2 - 1) / ((K : ℝ) - 1)) :=
      Finset.sum_congr rfl fun j hj => hequi j i (Finset.mem_erase.mp hj).1
    rw [hcongr, Finset.sum_const, nsmul_eq_mul, erase_univ_card_real_local hK i]
  rw [hoff]
  field_simp [hKpos.ne', hKm1.ne']
  ring

/-- **Mean-Sink Removal on Conservation-Optimal Prototypes (`η ∈ (0, 1)`):**
For any conservation-optimal equiangular unit family with `0 < ‖unifMean v‖` and `‖unifMean v‖² < 1`,
removing the rank-1 normalized mean sink `u₀ = ‖unifMean v‖⁻¹ • unifMean v` from the self-dual
prototype `x = α • v_c` (`α > 0`, `c ≠ j`) amplifies its Pre-RMSNorm margin by exact factor
`√((α² + D ε) / (α² (1 - ‖unifMean v‖²) + D ε))` (recovering `1 / √(1 - η)` as `ε → 0⁺`). -/
theorem conserved_mean_sink_removal_prototype_gain {K : ℕ} (hK : 2 ≤ K) {v : Fin K → E}
    (hv : IsUnitFamily v)
    (hequi : ∀ i j : Fin K, i ≠ j →
      inner ℝ (v i) (v j) = ((K : ℝ) * ‖unifMean v‖ ^ 2 - 1) / ((K : ℝ) - 1))
    (hm_pos : 0 < ‖unifMean v‖) (hη_lt1 : ‖unifMean v‖ ^ 2 < 1)
    {D eps α : ℝ} (hD : 0 < D) (heps : 0 < eps) (hα : 0 < α) {c j : Fin K} (hcj : c ≠ j) :
    let u₀ : Unit → E := fun _ => (‖unifMean v‖)⁻¹ • unifMean v
    rmsPureRead D eps (v c - v j) (orthResidual u₀ (α • v c)) /
      rmsPureRead D eps (v c - v j) (α • v c) =
        Real.sqrt ((α ^ 2 + D * eps) / (α ^ 2 * (1 - ‖unifMean v‖ ^ 2) + D * eps)) := by
  intro u₀
  have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_one_le (by omega)
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  have hu₀_norm : ‖u₀ ()‖ = 1 := by
    dsimp only [u₀]
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hm_pos), inv_mul_cancel₀ hm_pos.ne']
  have hu₀_orth : Orthonormal ℝ u₀ :=
    ⟨fun k => by cases k; exact hu₀_norm, fun {a b} hab => by cases a; cases b; exact absurd rfl hab⟩
  have hu₀_inner : ∀ i : Fin K, inner ℝ (u₀ ()) (v i) = ‖unifMean v‖ := fun i => by
    dsimp only [u₀]
    rw [real_inner_smul_left, conservation_equiangular_mean_inner hK hv hequi i]
    field_simp [hm_pos.ne']
  have hcomm : ∀ k : Unit, ∃ γ : ℝ, ∀ i : Fin K, inner ℝ (u₀ k) (v i) = γ := fun k => by
    cases k; exact ⟨‖unifMean v‖, hu₀_inner⟩
  have hm_ne : inner ℝ (v c - v j) (α • v c) ≠ 0 := by
    rw [real_inner_smul_right, inner_sub_left, real_inner_self_eq_norm_sq, hv c, one_pow,
      hequi j c hcj.symm]
    have hgap_pos : 0 < 1 - ((K : ℝ) * ‖unifMean v‖ ^ 2 - 1) / ((K : ℝ) - 1) := by
      have hdiv : ((K : ℝ) * ‖unifMean v‖ ^ 2 - 1) / ((K : ℝ) - 1) < 1 := by
        rw [div_lt_one hKm1]; nlinarith
      linarith
    exact (mul_pos hα hgap_pos).ne'
  rw [conservedProjection_common_mode_margin_gain u₀ hu₀_orth v hcomm D eps hD heps c j (α • v c) hm_ne]
  have hx_norm : ‖α • v c‖ ^ 2 = α ^ 2 := by
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos hα, hv c, mul_one]
  have hres_norm : ‖orthResidual u₀ (α • v c)‖ ^ 2 =
      α ^ 2 * (1 - ‖unifMean v‖ ^ 2) := by
    rw [orthResidual_energy u₀ hu₀_orth (α • v c), hx_norm,
      Fintype.sum_unique, real_inner_smul_right, hu₀_inner c]
    ring
  rw [hx_norm, hres_norm]

end PreRMSNormSinkRemoval

section ContinuumRealization

/-- Unit all-ones axis `(1 / √K) ∑_j e_j` in `ℝ^K`, orthogonal to `canonicalSimplexETF K`. -/
noncomputable def uniformUnitAxis (K : ℕ) : EuclideanSpace ℝ (Fin K) :=
  (Real.sqrt (K : ℝ))⁻¹ • ∑ j : Fin K, EuclideanSpace.single j (1 : ℝ)

/-- Explicit conservation-indexed Simplex ETF family in `ℝ^K`:
`v_i(η) = √η • uniformUnitAxis K + √(1 - η) • canonicalSimplexETF K i`,
realizing every conservation index `η ∈ [0, 1]` for every `K ≥ 2`. -/
noncomputable def conservedSimplexETF (K : ℕ) (η : ℝ) (i : Fin K) : EuclideanSpace ℝ (Fin K) :=
  Real.sqrt η • uniformUnitAxis K + Real.sqrt (1 - η) • canonicalSimplexETF K i

private theorem uniformUnitAxis_norm_sq {K : ℕ} (hK : 1 ≤ K) :
    ‖uniformUnitAxis K‖ ^ 2 = 1 := by
  have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_one_le hK
  rw [← real_inner_self_eq_norm_sq]
  unfold uniformUnitAxis
  rw [real_inner_smul_left, real_inner_smul_right, sum_inner]
  simp_rw [inner_single_sum_ones]
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one]
  have hsq : Real.sqrt (K : ℝ) * Real.sqrt (K : ℝ) = (K : ℝ) := Real.mul_self_sqrt hKpos.le
  field_simp [(Real.sqrt_pos.mpr hKpos).ne']
  linarith

private theorem uniformUnitAxis_inner_canonical {K : ℕ} (hK : 2 ≤ K) (i : Fin K) :
    inner ℝ (uniformUnitAxis K) (canonicalSimplexETF K i) = 0 := by
  have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_one_le (by omega)
  unfold uniformUnitAxis canonicalSimplexETF
  rw [real_inner_smul_left, real_inner_smul_right, inner_sub_right, real_inner_smul_right,
    sum_inner, sum_inner]
  have hsum_single : ∑ x : Fin K,
      inner ℝ (EuclideanSpace.single x (1 : ℝ)) (EuclideanSpace.single i (1 : ℝ)) = 1 := by
    rw [Finset.sum_congr rfl fun x _ => inner_single_one x i]
    simp
  have hsum_ones : ∑ x : Fin K,
      inner ℝ (EuclideanSpace.single x (1 : ℝ))
        (∑ j : Fin K, EuclideanSpace.single j (1 : ℝ)) = (K : ℝ) := by
    rw [Finset.sum_congr rfl fun x _ => inner_single_sum_ones x,
      Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one]
  rw [hsum_single, hsum_ones, inv_mul_cancel₀ hKpos.ne', sub_self, mul_zero, mul_zero]

/-- For every `K ≥ 2` and `η ∈ [0, 1]`, `conservedSimplexETF K η` is a unit family. -/
theorem conservedSimplexETF_isUnitFamily {K : ℕ} (hK : 2 ≤ K) {η : ℝ} (hη0 : 0 ≤ η)
    (hη1 : η ≤ 1) :
    IsUnitFamily (conservedSimplexETF K η) := by
  intro i
  have hsq : ‖conservedSimplexETF K η i‖ ^ 2 = 1 := by
    unfold conservedSimplexETF
    rw [norm_add_sq_real, real_inner_smul_left, real_inner_smul_right,
      uniformUnitAxis_inner_canonical hK i, norm_smul, norm_smul, Real.norm_eq_abs,
      Real.norm_eq_abs, mul_pow, mul_pow, sq_abs, sq_abs, Real.sq_sqrt hη0,
      Real.sq_sqrt (sub_nonneg.mpr hη1), uniformUnitAxis_norm_sq (by omega),
      (canonicalSimplexETF_isSimplexETF hK).1 i]
    ring
  nlinarith [norm_nonneg (conservedSimplexETF K η i)]

/-- For every `K ≥ 2` and `0 ≤ η`, `conservedSimplexETF K η` has exact conservation index `η`. -/
theorem conservedSimplexETF_unifMean_norm_sq {K : ℕ} (hK : 2 ≤ K) {η : ℝ} (hη0 : 0 ≤ η) :
    ‖unifMean (conservedSimplexETF K η)‖ ^ 2 = η := by
  have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_one_le (by omega)
  have hmean : unifMean (conservedSimplexETF K η) = Real.sqrt η • uniformUnitAxis K := by
    rw [unifMean_eq_inv_smul_sum]
    unfold conservedSimplexETF
    rw [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
      ← Finset.smul_sum, canonicalSimplexETF_sum_zero hK, smul_zero, add_zero,
      ← Nat.cast_smul_eq_nsmul ℝ, smul_smul, smul_smul,
      inv_mul_cancel₀ hKpos.ne', one_mul]
  rw [hmean, norm_smul, Real.norm_eq_abs, mul_pow, sq_abs, Real.sq_sqrt hη0,
    uniformUnitAxis_norm_sq (by omega), mul_one]

/-- Exact off-diagonal Gram entry of `conservedSimplexETF K η`: `(K η - 1) / (K - 1)`. -/
theorem conservedSimplexETF_inner_offdiag {K : ℕ} (hK : 2 ≤ K) {η : ℝ} (hη0 : 0 ≤ η)
    (hη1 : η ≤ 1) {i j : Fin K} (hij : i ≠ j) :
    inner ℝ (conservedSimplexETF K η i) (conservedSimplexETF K η j) =
      ((K : ℝ) * η - 1) / ((K : ℝ) - 1) := by
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := cast_sub_one_pos hK
  unfold conservedSimplexETF
  rw [inner_add_left, inner_add_right, inner_add_right,
    real_inner_smul_left, real_inner_smul_right,
    real_inner_smul_left, real_inner_smul_right,
    real_inner_smul_left, real_inner_smul_right,
    real_inner_smul_left, real_inner_smul_right,
    uniformUnitAxis_inner_canonical hK j,
    real_inner_comm (uniformUnitAxis K) (canonicalSimplexETF K i),
    uniformUnitAxis_inner_canonical hK i,
    real_inner_self_eq_norm_sq, uniformUnitAxis_norm_sq (by omega),
    (canonicalSimplexETF_isSimplexETF hK).2 i j hij]
  have h1 : Real.sqrt η * (Real.sqrt η * 1) = η := by
    rw [mul_one, Real.mul_self_sqrt hη0]
  have h2 : Real.sqrt (1 - η) * (Real.sqrt (1 - η) * simplexCoherence K) =
      (1 - η) * simplexCoherence K := by
    rw [← mul_assoc, Real.mul_self_sqrt (sub_nonneg.mpr hη1)]
  rw [h1, h2]
  unfold simplexCoherence
  field_simp [hKm1.ne']
  ring

/-- **Non-Vacuous Continuum Attainment (InfoNCE):**
For every `K ≥ 2`, `β > 0`, and `η ∈ [0, 1]`, `conservedSimplexETF K η` attains
`infoNCEConservationFloor K β η` identically. -/
theorem conservedSimplexETF_attains_infonce_floor {K : ℕ} (hK : 2 ≤ K) {β η : ℝ}
    (hβ : 0 < β) (hη0 : 0 ≤ η) (hη1 : η ≤ 1) :
    infoNCELoss β (conservedSimplexETF K η) (conservedSimplexETF K η) =
      infoNCEConservationFloor K β η := by
  have hunit := conservedSimplexETF_isUnitFamily hK hη0 hη1
  have hmean := conservedSimplexETF_unifMean_norm_sq hK hη0
  have h := (infonce_conservation_eq_iff hK hβ hunit).mpr fun i j hij => by
    rw [hmean]
    exact conservedSimplexETF_inner_offdiag hK hη0 hη1 hij
  rwa [hmean] at h

/-- **Non-Vacuous Continuum Attainment (Certified Radius):**
For every `K ≥ 2`, `α > 0`, and `η ∈ [0, 1]`, `conservedSimplexETF K η` attains the exact
conservation-indexed worst-class radius ceiling `α √(1 - η) simplexRadius K`. -/
theorem conservedSimplexETF_attains_radius_ceiling {K : ℕ} (hK : 2 ≤ K) {α η : ℝ}
    (hα : 0 < α) (hη0 : 0 ≤ η) (hη1 : η ≤ 1) :
    worstClassRadius hK (conservedSimplexETF K η) α =
      α * Real.sqrt (1 - η) * simplexRadius K := by
  have hunit := conservedSimplexETF_isUnitFamily hK hη0 hη1
  have hmean := conservedSimplexETF_unifMean_norm_sq hK hη0
  have h := (worstClassRadius_conservation_ceiling_eq_iff hK hunit hα).mpr fun i j hij => by
    rw [hmean]
    exact conservedSimplexETF_inner_offdiag hK hη0 hη1 hij
  rwa [hmean] at h

/-- At `η = 1 / K`, `conservedSimplexETF K (1 / K)` is an explicit orthonormal basis in `ℝ^K`,
certifying non-vacuous attainment of the nonnegative-orthant InfoNCE floor. -/
theorem conservedSimplexETF_orthonormal_at_inv_card {K : ℕ} (hK : 2 ≤ K) :
    Orthonormal ℝ (conservedSimplexETF K (K : ℝ)⁻¹) := by
  have hKpos : (0 : ℝ) < (K : ℝ) := cast_pos_of_one_le (by omega)
  have hη0 : (0 : ℝ) ≤ (K : ℝ)⁻¹ := inv_nonneg.mpr hKpos.le
  have hη1 : (K : ℝ)⁻¹ ≤ 1 := inv_le_one_of_one_le₀ (by exact_mod_cast (show 1 ≤ K by omega))
  refine ⟨conservedSimplexETF_isUnitFamily hK hη0 hη1, fun {i j} hij => ?_⟩
  dsimp only
  rw [conservedSimplexETF_inner_offdiag hK hη0 hη1 hij, mul_inv_cancel₀ hKpos.ne', sub_self,
    zero_div]

end ContinuumRealization

/-! ## Part VIII — Shared-Base + Delta-Slot MoE Upcycling & Softmax Router Margin Stability -/

section SharedBaseMoEUpcycling

/-- Exact real `silu` activation `z / (1 + exp(-z))`. -/
noncomputable def siluReal (z : ℝ) : ℝ :=
  z / (1 + Real.exp (-z))

/-- Standard dot product `∑_j u_j v_j` on `Fin n → ℝ`. -/
def vecDot {n : ℕ} (u v : Fin n → ℝ) : ℝ :=
  ∑ j : Fin n, u j * v j

/-- **Exact Shared-Base + Dormant-Slot `MoE` Equivalence:**
When `E_cnt` specialist `SwiGLU` fine-tunes agree with the shared base trunk on all slots outside
`S_exp`, evaluating the `S_expᶜ` trunk once plus the weighted `S_exp` delta-slots reproduces the
full `E_cnt`-expert `MoE` identically whenever `∑_e α_e = 1`. -/
theorem dormant_slot_moe_upcycling_shared_base_exact {E_cnt k n m : ℕ}
    (S_exp : Finset (Fin k))
    (α : Fin E_cnt → ℝ) (hsum : (∑ e : Fin E_cnt, α e) = 1)
    (Wg₀ Wu₀ : Fin k → Fin n → ℝ) (Wd₀ : Fin m → Fin k → ℝ)
    (Wg_e Wu_e : Fin E_cnt → Fin k → Fin n → ℝ) (Wd_e : Fin E_cnt → Fin m → Fin k → ℝ)
    (_hdorm : ∀ i ∈ S_exp, ∀ o : Fin m, Wd₀ o i = 0)
    (hshared : ∀ e : Fin E_cnt, ∀ i ∉ S_exp,
      Wg_e e i = Wg₀ i ∧ Wu_e e i = Wu₀ i ∧ ∀ o : Fin m, Wd_e e o i = Wd₀ o i)
    (x : Fin n → ℝ) (o : Fin m) :
    (∑ e : Fin E_cnt, α e *
      (∑ i : Fin k, Wd_e e o i * (siluReal (vecDot (Wg_e e i) x) * vecDot (Wu_e e i) x))) =
    (∑ i ∈ Finset.univ.filter (fun i => i ∉ S_exp),
      Wd₀ o i * (siluReal (vecDot (Wg₀ i) x) * vecDot (Wu₀ i) x)) +
      ∑ e : Fin E_cnt, α e *
        (∑ i ∈ S_exp, Wd_e e o i * (siluReal (vecDot (Wg_e e i) x) * vecDot (Wu_e e i) x)) := by
  let trunk_val : ℝ :=
    ∑ i ∈ Finset.univ.filter (fun i => i ∉ S_exp),
      Wd₀ o i * (siluReal (vecDot (Wg₀ i) x) * vecDot (Wu₀ i) x)
  have hexp_split : ∀ e : Fin E_cnt,
      (∑ i : Fin k, Wd_e e o i * (siluReal (vecDot (Wg_e e i) x) * vecDot (Wu_e e i) x)) =
        trunk_val +
          ∑ i ∈ S_exp, Wd_e e o i * (siluReal (vecDot (Wg_e e i) x) * vecDot (Wu_e e i) x) := by
    intro e
    have hsp := (Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Fin k))
      (fun i : Fin k => i ∉ S_exp)
      (fun i => Wd_e e o i * (siluReal (vecDot (Wg_e e i) x) * vecDot (Wu_e e i) x))).symm
    rw [hsp]
    congr 1
    · refine Finset.sum_congr rfl fun i hi => ?_
      have hnot : i ∉ S_exp := (Finset.mem_filter.mp hi).2
      rcases hshared e i hnot with ⟨hg, hu, hd⟩
      rw [hg, hu, hd o]
    · have hfilt : Finset.univ.filter (fun i : Fin k => ¬(i ∉ S_exp)) = S_exp := by
        ext i; simp
      rw [hfilt]
  simp_rw [hexp_split, mul_add, Finset.sum_add_distrib, ← Finset.sum_mul, hsum, one_mul]
  rfl

/-- **General Dense-Diff `MoE` Simplex Approximation Bound:**
Convex-combination error across `E_cnt` approximated experts never exceeds the per-expert bound `ε`. -/
theorem general_diff_moe_shared_base_approximation_bound
    {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] {E_cnt : ℕ}
    (α : Fin E_cnt → ℝ)
    (hα_nn : ∀ e : Fin E_cnt, 0 ≤ α e)
    (hα_sum : (∑ e : Fin E_cnt, α e) = 1)
    (F_full F_shared ΔF : Fin E_cnt → V) (f_trunk : V)
    (hsh : ∀ e : Fin E_cnt, F_shared e = f_trunk + ΔF e)
    (ε : ℝ) (herr : ∀ e : Fin E_cnt, ‖F_full e - F_shared e‖ ≤ ε) :
    ‖(∑ e : Fin E_cnt, α e • F_full e) - (f_trunk + ∑ e : Fin E_cnt, α e • ΔF e)‖ ≤ ε := by
  have htrunk_sum : f_trunk + ∑ e : Fin E_cnt, α e • ΔF e = ∑ e : Fin E_cnt, α e • F_shared e := by
    have hf1 : f_trunk = (∑ e : Fin E_cnt, α e) • f_trunk := by rw [hα_sum, one_smul]
    rw [hf1, Finset.sum_smul, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun e _ => ?_
    rw [hsh e, smul_add]
  rw [htrunk_sum, ← Finset.sum_sub_distrib]
  have hsmul_sub :
      (∑ e : Fin E_cnt, (α e • F_full e - α e • F_shared e)) =
        ∑ e : Fin E_cnt, α e • (F_full e - F_shared e) := by
    refine Finset.sum_congr rfl fun e _ => (smul_sub _ _ _).symm
  rw [hsmul_sub]
  calc ‖∑ e : Fin E_cnt, α e • (F_full e - F_shared e)‖
      ≤ ∑ e : Fin E_cnt, ‖α e • (F_full e - F_shared e)‖ := norm_sum_le _ _
    _ = ∑ e : Fin E_cnt, α e * ‖F_full e - F_shared e‖ := by
        refine Finset.sum_congr rfl fun e _ => ?_
        rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (hα_nn e)]
    _ ≤ ∑ e : Fin E_cnt, α e * ε :=
        Finset.sum_le_sum fun e _ => mul_le_mul_of_nonneg_left (herr e) (hα_nn e)
    _ = (∑ e : Fin E_cnt, α e) * ε := (Finset.sum_mul _ _ _).symm
    _ = ε := by rw [hα_sum, one_mul]

end SharedBaseMoEUpcycling

section TopKRouterMarginStability

/-- **Sequence-Length-Independent Softmax Perturbation Bound (Calculus-Free):**
For every `T > 0`, uniform entrywise logit perturbation `|z'_s - z_s| ≤ ε` shifts the
`Softmax`-weighted value sum by at most `(exp(2ε) - 1) * M_v` with zero `T` dependence. -/
theorem attention_simplex_logit_perturbation_tv_bound
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {T : ℕ} (hT : 0 < T)
    (z z' : Fin T → ℝ) (v : Fin T → E)
    (ε M_v : ℝ) (hε : 0 ≤ ε) (_hM : 0 ≤ M_v)
    (hshift : ∀ s : Fin T, |z' s - z s| ≤ ε)
    (hv : ∀ s : Fin T, ‖v s‖ ≤ M_v) :
    let Z := ∑ t : Fin T, Real.exp (z t)
    let Z' := ∑ t : Fin T, Real.exp (z' t)
    ‖(∑ s : Fin T, (Real.exp (z' s) / Z') • v s) -
      (∑ s : Fin T, (Real.exp (z s) / Z) • v s)‖ ≤
      (Real.exp (2 * ε) - 1) * M_v := by
  intro Z Z'
  haveI : Nonempty (Fin T) := Fin.pos_iff_nonempty.mp hT
  have hZ_pos : 0 < Z :=
    Finset.sum_pos (fun t _ => Real.exp_pos (z t)) Finset.univ_nonempty
  have hZ'_pos : 0 < Z' :=
    Finset.sum_pos (fun t _ => Real.exp_pos (z' t)) Finset.univ_nonempty
  have hexp_lo : ∀ s : Fin T, Real.exp (-ε) * Real.exp (z s) ≤ Real.exp (z' s) := by
    intro s
    rw [← Real.exp_add]
    exact Real.exp_le_exp.mpr (by linarith [(abs_le.mp (hshift s)).1])
  have hexp_hi : ∀ s : Fin T, Real.exp (z' s) ≤ Real.exp ε * Real.exp (z s) := by
    intro s
    rw [← Real.exp_add]
    exact Real.exp_le_exp.mpr (by linarith [(abs_le.mp (hshift s)).2])
  have hZ_lo : Real.exp (-ε) * Z ≤ Z' := by
    dsimp [Z, Z']
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum fun t _ => hexp_lo t
  have hZ_hi : Z' ≤ Real.exp ε * Z := by
    dsimp [Z, Z']
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum fun t _ => hexp_hi t
  have hweight_diff : ∀ s : Fin T,
      |Real.exp (z' s) / Z' - Real.exp (z s) / Z| ≤
        (Real.exp (2 * ε) - 1) * (Real.exp (z s) / Z) := by
    intro s
    have hα_pos : 0 < Real.exp (z s) / Z := div_pos (Real.exp_pos (z s)) hZ_pos
    have he_neg_pos : 0 < Real.exp (-ε) := Real.exp_pos (-ε)
    have he_pos : 0 < Real.exp ε := Real.exp_pos ε
    have h_upper : Real.exp (z' s) / Z' ≤ Real.exp (2 * ε) * (Real.exp (z s) / Z) := by
      have h1 : Real.exp (z' s) / Z' ≤ (Real.exp ε * Real.exp (z s)) / (Real.exp (-ε) * Z) := by
        exact div_le_div₀ (mul_nonneg he_pos.le (Real.exp_pos (z s)).le)
          (hexp_hi s) (mul_pos he_neg_pos hZ_pos) hZ_lo
      have h2 : (Real.exp ε * Real.exp (z s)) / (Real.exp (-ε) * Z) =
          Real.exp (2 * ε) * (Real.exp (z s) / Z) := by
        have hexp2 : Real.exp ε / Real.exp (-ε) = Real.exp (2 * ε) := by
          rw [← Real.exp_sub]
          congr 1
          ring
        calc (Real.exp ε * Real.exp (z s)) / (Real.exp (-ε) * Z)
            = (Real.exp ε / Real.exp (-ε)) * (Real.exp (z s) / Z) := (div_mul_div_comm _ _ _ _).symm
          _ = Real.exp (2 * ε) * (Real.exp (z s) / Z) := by rw [hexp2]
      exact h1.trans_eq h2
    have h_lower : Real.exp (-(2 * ε)) * (Real.exp (z s) / Z) ≤ Real.exp (z' s) / Z' := by
      have h1 : (Real.exp (-ε) * Real.exp (z s)) / (Real.exp ε * Z) ≤ Real.exp (z' s) / Z' := by
        exact div_le_div₀ (Real.exp_pos (z' s)).le (hexp_lo s) hZ'_pos hZ_hi
      have h2 : (Real.exp (-ε) * Real.exp (z s)) / (Real.exp ε * Z) =
          Real.exp (-(2 * ε)) * (Real.exp (z s) / Z) := by
        have hexp2 : Real.exp (-ε) / Real.exp ε = Real.exp (-(2 * ε)) := by
          rw [← Real.exp_sub]
          congr 1
          ring
        calc (Real.exp (-ε) * Real.exp (z s)) / (Real.exp ε * Z)
            = (Real.exp (-ε) / Real.exp ε) * (Real.exp (z s) / Z) := (div_mul_div_comm _ _ _ _).symm
          _ = Real.exp (-(2 * ε)) * (Real.exp (z s) / Z) := by rw [hexp2]
      exact h2.symm.trans_le h1
    have hsym_exp : 1 - Real.exp (-(2 * ε)) ≤ Real.exp (2 * ε) - 1 := by
      have hprod : Real.exp ε * Real.exp (-ε) = 1 := by
        rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
      have he2_pos : Real.exp (2 * ε) = (Real.exp ε) ^ 2 := by
        rw [sq, ← Real.exp_add]
        congr 1; ring
      have he2_neg : Real.exp (-(2 * ε)) = (Real.exp (-ε)) ^ 2 := by
        rw [sq, ← Real.exp_add]
        congr 1; ring
      have hsos : 0 ≤ (Real.exp ε - Real.exp (-ε)) ^ 2 := sq_nonneg _
      nlinarith
    refine abs_le.mpr ⟨?_, ?_⟩
    · have hmul := mul_le_mul_of_nonneg_right hsym_exp hα_pos.le
      linarith
    · linarith
  have hsum_sub :
      (∑ s : Fin T, (Real.exp (z' s) / Z') • v s) -
        (∑ s : Fin T, (Real.exp (z s) / Z) • v s) =
        ∑ s : Fin T, ((Real.exp (z' s) / Z' - Real.exp (z s) / Z) • v s) := by
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun s _ => (sub_smul _ _ _).symm
  rw [hsum_sub]
  have hsum_alpha : (∑ s : Fin T, Real.exp (z s) / Z) = 1 := by
    rw [← Finset.sum_div]
    exact div_self hZ_pos.ne'
  have hexp2_ge_one : 0 ≤ Real.exp (2 * ε) - 1 := by
    have h1 : (1 : ℝ) ≤ Real.exp (2 * ε) := Real.one_le_exp (by linarith)
    linarith
  calc ‖∑ s : Fin T, ((Real.exp (z' s) / Z' - Real.exp (z s) / Z) • v s)‖
      ≤ ∑ s : Fin T, ‖(Real.exp (z' s) / Z' - Real.exp (z s) / Z) • v s‖ := norm_sum_le _ _
    _ = ∑ s : Fin T, |Real.exp (z' s) / Z' - Real.exp (z s) / Z| * ‖v s‖ := by
        refine Finset.sum_congr rfl fun s _ => ?_
        rw [norm_smul, Real.norm_eq_abs]
    _ ≤ ∑ s : Fin T, ((Real.exp (2 * ε) - 1) * (Real.exp (z s) / Z)) * M_v := by
        refine Finset.sum_le_sum fun s _ => ?_
        exact mul_le_mul (hweight_diff s) (hv s) (norm_nonneg _)
          (mul_nonneg hexp2_ge_one (div_nonneg (Real.exp_pos _).le hZ_pos.le))
    _ = (Real.exp (2 * ε) - 1) * (∑ s : Fin T, Real.exp (z s) / Z) * M_v := by
        rw [← Finset.sum_mul, ← Finset.mul_sum]
    _ = (Real.exp (2 * ε) - 1) * M_v := by
        rw [hsum_alpha, mul_one]

/-- **`Top-K` Softmax Router Logit-Perturbation Margin Warranty:**
When active `Top-K` router logits shift by `|z'_s - z_s| ≤ ε_r` and delta-experts satisfy
`‖ΔF_s‖ ≤ M_Δ`, strict readout margin `0 < ⟨w_margin, f_shared + ∑_s Softmax(z')_s ΔF_s⟩` is
guaranteed whenever `‖w_margin‖ * ((exp(2ε_r) - 1) * M_Δ) < margin_0`. -/
theorem topk_softmax_router_perturbation_margin_warranty
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {K : ℕ} (hK : 0 < K)
    (z z' : Fin K → ℝ) (ΔF : Fin K → E)
    (f_shared w_margin : E)
    (ε_r M_Δ margin_0 : ℝ)
    (hε : 0 ≤ ε_r) (hM : 0 ≤ M_Δ)
    (hshift : ∀ s : Fin K, |z' s - z s| ≤ ε_r)
    (hΔ : ∀ s : Fin K, ‖ΔF s‖ ≤ M_Δ)
    (hbase : margin_0 ≤ inner ℝ w_margin
      (f_shared + ∑ s : Fin K, (Real.exp (z s) / (∑ t : Fin K, Real.exp (z t))) • ΔF s))
    (hbudget : ‖w_margin‖ * ((Real.exp (2 * ε_r) - 1) * M_Δ) < margin_0) :
    0 < inner ℝ w_margin
      (f_shared + ∑ s : Fin K, (Real.exp (z' s) / (∑ t : Fin K, Real.exp (z' t))) • ΔF s) := by
  let S_orig : E := ∑ s : Fin K, (Real.exp (z s) / (∑ t : Fin K, Real.exp (z t))) • ΔF s
  let S_pert : E := ∑ s : Fin K, (Real.exp (z' s) / (∑ t : Fin K, Real.exp (z' t))) • ΔF s
  have hdiff_norm : ‖S_pert - S_orig‖ ≤ (Real.exp (2 * ε_r) - 1) * M_Δ :=
    attention_simplex_logit_perturbation_tv_bound hK z z' ΔF ε_r M_Δ hε hM hshift hΔ
  have hcs : |inner ℝ w_margin (S_pert - S_orig)| ≤ ‖w_margin‖ * ‖S_pert - S_orig‖ :=
    abs_real_inner_le_norm w_margin (S_pert - S_orig)
  have hinner_diff :
      -(‖w_margin‖ * ((Real.exp (2 * ε_r) - 1) * M_Δ)) ≤ inner ℝ w_margin (S_pert - S_orig) := by
    have h1 : -(‖w_margin‖ * ‖S_pert - S_orig‖) ≤ inner ℝ w_margin (S_pert - S_orig) :=
      (abs_le.mp hcs).1
    have h2 : ‖w_margin‖ * ‖S_pert - S_orig‖ ≤ ‖w_margin‖ * ((Real.exp (2 * ε_r) - 1) * M_Δ) :=
      mul_le_mul_of_nonneg_left hdiff_norm (norm_nonneg w_margin)
    linarith
  have hlin :
      inner ℝ w_margin (f_shared + S_pert) =
        inner ℝ w_margin (f_shared + S_orig) + inner ℝ w_margin (S_pert - S_orig) := by
    have heq : f_shared + S_pert = (f_shared + S_orig) + (S_pert - S_orig) := by abel
    rw [heq, inner_add_right]
  dsimp [S_orig] at hbase hlin
  dsimp [S_pert] at hlin
  linarith

end TopKRouterMarginStability

end StandaloneProofs.MechanisticInterpretability.NeuralCollapseSimplexETFAndTopKMoEGeometry
