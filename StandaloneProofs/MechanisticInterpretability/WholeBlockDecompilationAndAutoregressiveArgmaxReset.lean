import Mathlib

/-!
# Whole-Block Decompilation, Multi-Chart Micro-Atlases & Autoregressive Argmax Reset

A self-contained, zero-`sorry` Lean 4 formalization establishing exact algebraic, geometric, and
topological certificates for:

1. **Semantic Circuit Recompilation & `(r + 1)`-Width Standard `RMSNorm` Distillation (Part I):**
   - Exact pullback preservation of compiled decision regions, multi-site canonical adapter
     residual telescoping, and the exact Pythagorean subspace-plus-complement norm decomposition
     `‖x‖² = ∑_{j < r} ⟨q_j, x⟩² + ‖x - ∑_{j < r} ⟨q_j, x⟩ q_j‖²`.
   - Exact `(r + 1)`-width `RMSNorm` distillation: appending the single non-negative orthogonal
     complement scalar channel `z_r = ‖x - ∑_{j < r} ⟨q_j, x⟩ q_j‖` with rescaled gain
     `√(D / (r + 1))` and stabilization `ε' = (D / (r + 1)) ε` reproduces the ambient `D`-wide
     `RMSNorm` denominator and every in-subspace linear readout identically, whereas omitting the
     complement channel introduces a strict positive scale distortion whenever the complement is
     nonzero.
   - Exact three-term certified decision-region cover and nerve Betti-spectrum preservation for
     distilled `SwiGLU` subcircuit micro-nets.

2. **Whole-Block `GQA + SwiGLU` Decompilation (Part II):**
   - Exact simplex-convex head-pruning error bound for grouped-query attention (`GQA`), exact
     `(r + 1)`-width `RMSNorm` query-key score preservation (with or without relative/RoPE bias),
     softmax shift-invariance of pairwise logit margins, and whole-block certified cover and
     simplicial nerve Betti-spectrum preservation.

3. **Directional Affine Tubes, Low-Rank Jacobian Folding, Path-Cover Gluing & Full-Depth
   Vocabulary Pullback (Part III):**
   - Directional affine-tube propagation (`‖δ_{k+1}‖ ≤ α_k ‖δ_k‖ + β_k + ρ_k ‖v_k‖`), strict
     separation witness over worst-case scalar-Lipschitz tubes, anchor-contained orthogonal residual
     contraction (`‖x - Π_q x‖ ≤ r₀` on `closedBall c₀ r₀`), low-rank Jacobian folded-stage
     discrepancy and subspace-split directional curvature bounds, finite segment-grid ball covers
     with adjacent nerve overlap, glued tropical `ReLU` lattice-tree uniform approximation, and
     full-depth final-`RMSNorm` vocabulary pullback with two-tier Cauchy frontier certification.

4. **Multi-Chart Micro-Atlases, Speculative Guards, Isometric Transplants & Autoregressive
   Argmax Reset / Causal KV-Horizon Rollouts (Part IV):**
   - Exact online speculative micro-atlas guard (fast micro-net dispatch inside certified balls,
     provable fallback to the host network when the complement norm exceeds any ball radius),
     dual-target `Binary32` micro-net and `BF16` host active-cone flips, cross-checkpoint
     isometric subspace transplant commutativity, exact discrete argmax quotient reset eliminating
     residual drift between autoregressive steps, causal KV-cache weighted step propagation, and
     inductive multi-step autoregressive sequence certification and protected-trajectory invariance.

## Prior Art & Attribution

- **RMSNorm & Pre-Norm Normalization:** Biao Zhang & Rico Sennrich, *Root Mean Square Layer
  Normalization* (NeurIPS 2019). The ambient `RMSNorm` formula and scale normalization are
  `[Classical/textbook]`; the exact `(r + 1)`-width complement-channel reduction
  (`standard_rmsnorm_width_reduction_scale_eq`, `standard_rmsnorm_width_reduction_readout_exact`)
  and missing-complement distortion lower bound (`rmsnorm_missing_complement_scale_distortion`) are
  `[Original here]`.
- **Grouped-Query Attention & SwiGLU Blocks:** Joshua Ainslie et al., *GQA: Training Generalized
  Multi-Query Transformer Models from Multi-Head Checkpoints* (EMNLP 2023); Noam Shazeer, *GLU
  Variants Improve Transformer* (2020). Block definitions are `[Classical/textbook]`; the exact
  head-pruning simplex bound, `(r + 1)`-width QK-score equivalence, and whole-block certified
  cover/Betti preservation are `[Original here]`.
- **Interval / Linear-Relaxation Verification Tubes & Tropical ReLU Compilation:** Huan Zhang et
  al., *Efficient Neural Network Robustness Certification with General Activation Functions*
  (CROWN, NeurIPS 2018); Sven Gowal et al., *On the Effectiveness of Interval Bound Propagation*
  (2018); Gagandeep Singh et al., *An Abstract Domain for Certifying Neural Networks* (DeepPoly,
  POPL 2019); Liwen Zhang, Gregory Naitzat & Lek-Heng Lim, *Tropical Geometry of Deep Neural
  Networks* (ICML 2018). Tube certification and tropical lattice compilation are
  `[Adapted from literature]`; directional affine-tube separation, low-rank Jacobian folding,
  glued tropical chart covers, and two-tier vocabulary pullback are `[Original here]`.
- **Simplicial Nerve Topology & Hodge–Betti Numbers:** Paul Alexandroff (1928) / Jean Leray
  (1945) nerve complexes; Beno Eckmann, *Harmonische Funktionen und Randwertaufgaben in einem
  Komplex* (1944); Lek-Heng Lim, *Hodge Laplacians on Graphs* (SIAM Review 2020). Simplicial
  cochains, coboundaries, and Betti numbers are `[Classical/textbook]`; cover-induced nerve Betti
  constancy across compiled micro-nets is `[Bridge]`.
- **Knowledge Distillation, Speculative Decoding & Localized Model Editing:** Cristian Buciluǎ,
  Rich Caruana & Alexandru Niculescu-Mizil, *Model Compression* (KDD 2006); Geoffrey Hinton,
  Oriol Vinyals & Jeff Dean, *Distilling the Knowledge in a Neural Network* (2015); Yaniv
  Leviathan, Matan Kalman & Yossi Matias, *Fast Inference from Transformers via Speculative
  Decoding* (ICML 2023); Kevin Meng et al., *Locating and Editing Factual Associations in GPT*
  (ROME, NeurIPS 2022) & *MEMIT* (ICLR 2023). The exact speculative micro-atlas guard, isometric
  transplant commutativity, discrete argmax quotient reset, and multi-step causal KV-horizon
  rollout certificates are `[Original here]`.

## Scope & Non-Claims

- All theorems are proved in pure real analysis, finite-dimensional linear algebra, and finite
  combinatorics over `ℝ` (`[Classical.choice, Quot.sound, propext]` only).
- Numerical quantization budgets (`ε_b32`, `ε_bf16`, `Δ_head`, `η_k`) are parameterized as
  explicit real upper bounds rather than bit-level IEEE-754 hardware rounding semantics; concrete
  hardware deployments must discharge those scalar error hypotheses externally.
- The `(r + 1)`-width `RMSNorm` reduction is exact only when the single scalar orthogonal
  complement channel `‖x - Π_q x‖` is retained; dropping that channel alters the normalization
  denominator strictly whenever `x ∉ span(q)`.
- The speculative micro-atlas guard certifies exact token agreement inside the certified ball
  union and proves deterministic fallback outside it; it makes no claim about micro-net accuracy
  when the guard triggers fallback.
- Autoregressive argmax reset eliminates representation drift between consecutive discrete tokens
  only under exact argmax winner preservation at each step (`argmax = y_t`), not under stochastic
  sampling or beam search.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.WholeBlockDecompilationAndAutoregressiveArgmaxReset

open scoped BigOperators Matrix
open Finset Matrix Metric

noncomputable section

/-! ## Part 0: Self-Contained Decision-Cover, Simplicial Nerve, `SiLU` & Tropical Primitives -/

section CorePrimitives

/-- Strict winner predicate: class `y` strictly beats every alternative class `y' ≠ y` at `x`. -/
def IsStrictWinner {X Y : Type*} (s : Y → X → ℝ) (y : Y) (x : X) : Prop :=
  ∀ y' : Y, y' ≠ y → s y' x < s y x

/-- Exact multiclass winner margin `min_{y' ≠ y} (s y x - s y' x)`. -/
def winnerMargin {X Y : Type*} [Fintype Y] [DecidableEq Y]
    (s : Y → X → ℝ) (y : Y) (hy : (Finset.univ.erase y).Nonempty) (x : X) : ℝ :=
  (Finset.univ.erase y).inf' hy (fun y' => s y x - s y' x)

/-- A finite-index family of closed Euclidean margin balls labeled by classes in `Y`. -/
structure BallCover (E Y I : Type*) [NormedAddCommGroup E] where
  center : I → E
  radius : I → ℝ
  label : I → Y
  radius_nonneg : ∀ i, 0 ≤ radius i

/-- A ball cover `(C, S)` is certified for classifier `s` when every ball in `S` has strict
winner `C.label i` at every point in `closedBall (C.center i) (C.radius i)`. -/
def IsCertifiedCover {E Y I : Type*} [NormedAddCommGroup E]
    (s : Y → E → ℝ) (C : BallCover E Y I) (S : Finset I) : Prop :=
  ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
    IsStrictWinner s (C.label i) x

/-- Worst-case stability radius `min_{i ∈ S} (m i (center i) - L * radius i)` over a nonempty
cover `S`. -/
def coverStabilityRadius {E Y I : Type*} [NormedAddCommGroup E]
    (m : I → E → ℝ) (L : ℝ) (C : BallCover E Y I)
    (S : Finset I) (hS : S.Nonempty) : ℝ :=
  S.inf' hS (fun i => m i (C.center i) - L * C.radius i)

theorem winnerMargin_lipschitz {E Y : Type*} [NormedAddCommGroup E]
    [Fintype Y] [DecidableEq Y]
    {s : Y → E → ℝ} {L_s : ℝ}
    (hLip : ∀ c : Y, ∀ x₁ x₂ : E, |s c x₁ - s c x₂| ≤ L_s * ‖x₁ - x₂‖)
    (y : Y) (hy : (Finset.univ.erase y).Nonempty) (x₁ x₂ : E) :
    |winnerMargin s y hy x₁ - winnerMargin s y hy x₂| ≤ 2 * L_s * ‖x₁ - x₂‖ := by
  have hpoint : ∀ y' ∈ Finset.univ.erase y,
      |(s y x₁ - s y' x₁) - (s y x₂ - s y' x₂)| ≤ 2 * L_s * ‖x₁ - x₂‖ := fun y' _ => by
    have h1 := hLip y x₁ x₂
    have h2 := hLip y' x₁ x₂
    have hrew : (s y x₁ - s y' x₁) - (s y x₂ - s y' x₂) =
        (s y x₁ - s y x₂) - (s y' x₁ - s y' x₂) := by ring
    rw [hrew]
    calc |(s y x₁ - s y x₂) - (s y' x₁ - s y' x₂)|
        ≤ |s y x₁ - s y x₂| + |s y' x₁ - s y' x₂| := abs_sub _ _
      _ ≤ L_s * ‖x₁ - x₂‖ + L_s * ‖x₁ - x₂‖ := add_le_add h1 h2
      _ = 2 * L_s * ‖x₁ - x₂‖ := by ring
  have hle1 : winnerMargin s y hy x₁ - winnerMargin s y hy x₂ ≤ 2 * L_s * ‖x₁ - x₂‖ := by
    obtain ⟨y', hy', hmin⟩ :=
      Finset.exists_mem_eq_inf' hy (fun c => s y x₂ - s c x₂)
    have h2 : winnerMargin s y hy x₂ = s y x₂ - s y' x₂ := hmin
    have h1 : winnerMargin s y hy x₁ ≤ s y x₁ - s y' x₁ :=
      Finset.inf'_le (f := fun c => s y x₁ - s c x₁) hy'
    have hp := (abs_le.mp (hpoint y' hy')).2
    linarith
  have hle2 : winnerMargin s y hy x₂ - winnerMargin s y hy x₁ ≤ 2 * L_s * ‖x₁ - x₂‖ := by
    obtain ⟨y', hy', hmin⟩ :=
      Finset.exists_mem_eq_inf' hy (fun c => s y x₁ - s c x₁)
    have h1 : winnerMargin s y hy x₁ = s y x₁ - s y' x₁ := hmin
    have h2 : winnerMargin s y hy x₂ ≤ s y x₂ - s y' x₂ :=
      Finset.inf'_le (f := fun c => s y x₂ - s c x₂) hy'
    have hp := (abs_le.mp (hpoint y' hy')).1
    linarith
  exact abs_le.mpr ⟨by linarith, hle1⟩

/-- If every class score of `s_hat` approximates `s` within `ε_err < coverStabilityRadius / 2`
across every ball of `(S, C)`, then `s_hat` preserves `IsStrictWinner` across every ball. -/
theorem perturbed_score_cover_strictWinner
    {E Y I : Type*} [NormedAddCommGroup E] [Fintype Y] [DecidableEq Y]
    {s s_hat : Y → E → ℝ} {C : BallCover E Y I} {S : Finset I} (hS : S.Nonempty)
    (hy : ∀ y : Y, (Finset.univ.erase y).Nonempty)
    {L_s ε_err : ℝ} (hL : 0 ≤ L_s)
    (hLip : ∀ c : Y, ∀ x₁ x₂ : E, |s c x₁ - s c x₂| ≤ L_s * ‖x₁ - x₂‖)
    (herr : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ∀ c : Y,
      |s_hat c x - s c x| ≤ ε_err)
    (hbudget : ε_err <
      coverStabilityRadius (fun j => winnerMargin s (C.label j) (hy (C.label j)))
        (2 * L_s) C S hS / 2) :
    IsCertifiedCover s_hat C S := by
  intro i hi x hx y' hy'
  have hrad_le : coverStabilityRadius (fun j => winnerMargin s (C.label j) (hy (C.label j)))
      (2 * L_s) C S hS ≤
      winnerMargin s (C.label i) (hy (C.label i)) (C.center i) - 2 * L_s * C.radius i :=
    Finset.inf'_le (f := fun j =>
      winnerMargin s (C.label j) (hy (C.label j)) (C.center j) - 2 * L_s * C.radius j) hi
  have hdist : ‖x - C.center i‖ ≤ C.radius i := by
    simpa only [Metric.mem_closedBall, dist_eq_norm] using hx
  have hmlip := winnerMargin_lipschitz hLip (C.label i) (hy (C.label i)) x (C.center i)
  have hmargin_x : 2 * ε_err < winnerMargin s (C.label i) (hy (C.label i)) x := by
    have h1 : winnerMargin s (C.label i) (hy (C.label i)) (C.center i) -
        winnerMargin s (C.label i) (hy (C.label i)) x ≤ 2 * L_s * ‖x - C.center i‖ := by
      have := (abs_le.mp hmlip).1
      linarith
    have h2 : 2 * L_s * ‖x - C.center i‖ ≤ 2 * L_s * C.radius i := by nlinarith
    linarith
  have hgap : winnerMargin s (C.label i) (hy (C.label i)) x ≤
      s (C.label i) x - s y' x :=
    Finset.inf'_le (f := fun c => s (C.label i) x - s c x)
      (Finset.mem_erase.mpr ⟨hy', Finset.mem_univ y'⟩)
  have he1 := (abs_le.mp (herr i hi x hx (C.label i))).1
  have he2 := (abs_le.mp (herr i hi x hx y')).2
  linarith

open Classical in
/-- Nonempty simplices of the Čech nerve of a finite family of subsets `U : ι → Set X`. -/
def nerveNonemptySimplices {ι X : Type*} [Fintype ι] [DecidableEq ι]
    (U : ι → Set X) : Finset (Finset ι) :=
  Finset.univ.filter (fun S : Finset ι => S.Nonempty ∧ (⋂ i ∈ S, U i).Nonempty)

/-- Downward-closed finite abstract simplicial complex predicate. -/
def IsSimplicialComplex {V : Type*} (K : Finset (Finset V)) : Prop :=
  ∀ σ ∈ K, σ.Nonempty ∧ ∀ τ : Finset V, τ.Nonempty → τ ⊆ σ → τ ∈ K

/-- The Čech nerve of any finite family of sets is a finite abstract simplicial complex. -/
theorem nerve_isSimplicialComplex {ι X : Type*} [Fintype ι] [DecidableEq ι]
    (U : ι → Set X) : IsSimplicialComplex (nerveNonemptySimplices U) := by
  classical
  intro σ hσ
  have hmem : σ.Nonempty ∧ (⋂ i ∈ σ, U i).Nonempty := by
    unfold nerveNonemptySimplices at hσ
    exact (Finset.mem_filter.mp hσ).2
  refine ⟨hmem.1, fun τ hτ hsub => ?_⟩
  unfold nerveNonemptySimplices
  refine Finset.mem_filter.mpr ⟨Finset.mem_univ τ, hτ, ?_⟩
  obtain ⟨x, hx⟩ := hmem.2
  refine ⟨x, Set.mem_iInter.mpr fun i => Set.mem_iInter.mpr fun hi => ?_⟩
  exact Set.mem_iInter.mp (Set.mem_iInter.mp hx i) (hsub hi)

/-- Real `k`-cochains on a finite simplicial complex `K`: functions on `(k + 1)`-vertex simplices
in `K`. -/
abbrev SimplicialCochain {V : Type*} (K : Finset (Finset V)) (k : ℕ) :=
  { σ : Finset V // σ ∈ K ∧ σ.card = k + 1 } → ℝ

/-- The `i`-th boundary face `σ \ {v_i}` of a linearly ordered simplex `σ`. -/
def faceSimplex {V : Type*} [LinearOrder V] (σ : Finset V) (i : Fin σ.card) : Finset V :=
  σ.erase ((σ.sort (· ≤ ·)).get ⟨i.1, by simp⟩)

private lemma faceSimplex_mem_of_isSimplicialComplex {V : Type*} [LinearOrder V]
    {K : Finset (Finset V)} (hK : IsSimplicialComplex K)
    {k : ℕ} {σ : Finset V} (hσ : σ ∈ K) (hcard : σ.card = k + 2)
    (i : Fin σ.card) :
    faceSimplex σ i ∈ K ∧ (faceSimplex σ i).card = k + 1 := by
  let v : V := (σ.sort (· ≤ ·)).get ⟨i.1, by simp⟩
  have hv_mem : v ∈ σ := (Finset.mem_sort (r := (· ≤ ·))).mp (List.get_mem _ _)
  have hcard_face : (faceSimplex σ i).card = k + 1 := by
    unfold faceSimplex
    rw [Finset.card_erase_of_mem hv_mem, hcard]
    omega
  have hne : (faceSimplex σ i).Nonempty := Finset.card_pos.mp (by omega)
  have hsub : faceSimplex σ i ⊆ σ := Finset.erase_subset v σ
  exact ⟨(hK σ hσ).2 (faceSimplex σ i) hne hsub, hcard_face⟩

/-- Alternating simplicial coboundary operator `d_k : C^k(K; ℝ) →ₗ[ℝ] C^{k+1}(K; ℝ)`. -/
def simplicialCoboundary {V : Type*} [LinearOrder V]
    {K : Finset (Finset V)} (hK : IsSimplicialComplex K) (k : ℕ) :
    SimplicialCochain K k →ₗ[ℝ] SimplicialCochain K (k + 1) where
  toFun f σ :=
    ∑ i : Fin σ.1.card,
      ((-1 : ℝ) ^ i.1) *
        f ⟨faceSimplex σ.1 i, faceSimplex_mem_of_isSimplicialComplex hK σ.2.1 σ.2.2 i⟩
  map_add' f g := by
    ext σ
    simp [mul_add, Finset.sum_add_distrib]
  map_smul' c f := by
    ext σ
    simp [Finset.mul_sum, mul_left_comm]

/-- The `k`-th real simplicial Betti number `β_k(K) = dim ker(d_k) - dim im(d_{k-1})`
(with `β_0(K) = dim ker(d_0)`). -/
def simplicialBetti {V : Type*} [LinearOrder V]
    {K : Finset (Finset V)} (hK : IsSimplicialComplex K) : ℕ → ℕ
  | 0 => Module.finrank ℝ (LinearMap.ker (simplicialCoboundary hK 0))
  | k + 1 =>
      Module.finrank ℝ (LinearMap.ker (simplicialCoboundary hK (k + 1))) -
        Module.finrank ℝ (LinearMap.range (simplicialCoboundary hK k))

/-- Identical simplicial nerves have identical Betti spectra in every homological degree `k`. -/
theorem nerve_identical_betti_eq {V : Type*} [LinearOrder V]
    {K₁ K₂ : Finset (Finset V)}
    (hK₁ : IsSimplicialComplex K₁) (hK₂ : IsSimplicialComplex K₂)
    (heq : K₁ = K₂) :
    ∀ k : ℕ, simplicialBetti hK₁ k = simplicialBetti hK₂ k := by
  subst heq
  intro k
  rfl

/-- Exact real `SiLU` activation `siluReal z = z / (1 + exp(-z))`. -/
def siluReal (z : ℝ) : ℝ :=
  z / (1 + Real.exp (-z))

/-- Global `SiLU` magnitude envelope: `|siluReal z| ≤ |z|` for every `z ∈ ℝ`. -/
theorem siluReal_abs_le_abs (z : ℝ) : |siluReal z| ≤ |z| := by
  unfold siluReal
  have hexp : 0 < Real.exp (-z) := Real.exp_pos (-z)
  have hden_pos : 0 < 1 + Real.exp (-z) := by linarith
  rw [abs_div, abs_of_pos hden_pos, div_le_iff₀ hden_pos]
  nlinarith [abs_nonneg z]

theorem siluReal_sq_le_sq (z : ℝ) : (siluReal z) ^ 2 ≤ z ^ 2 := by
  rw [← sq_abs, ← sq_abs z]
  exact pow_le_pow_left₀ (abs_nonneg _) (siluReal_abs_le_abs z) 2

/-- Antipodal `SiLU` identity: `siluReal z - siluReal (-z) = z` for every `z ∈ ℝ`. -/
theorem siluReal_antipodal_sub (z : ℝ) : siluReal z - siluReal (-z) = z := by
  unfold siluReal
  have h1 : 0 < 1 + Real.exp (-z) := by linarith [Real.exp_pos (-z)]
  have h2 : 0 < 1 + Real.exp z := by linarith [Real.exp_pos z]
  have hmul : Real.exp (-z) * Real.exp z = 1 := by
    rw [← Real.exp_add, neg_add_cancel, Real.exp_zero]
  rw [neg_neg]
  field_simp [h1.ne', h2.ne']
  linear_combination -z * hmul

private lemma siluReal_sub_bounds_nonneg {a b : ℝ} (hb0 : 0 ≤ b) (hba : b ≤ a) :
    0 ≤ siluReal a - siluReal b ∧ siluReal a - siluReal b ≤ 2 * (a - b) := by
  unfold siluReal
  set ea := Real.exp (-a)
  set eb := Real.exp (-b)
  have hea_pos : 0 < ea := Real.exp_pos (-a)
  have heb_pos : 0 < eb := Real.exp_pos (-b)
  have hda_pos : 0 < 1 + ea := by linarith
  have hdb_pos : 0 < 1 + eb := by linarith
  have hsplit : a / (1 + ea) - b / (1 + eb) =
      (a - b) / (1 + ea) + b * (eb - ea) / ((1 + ea) * (1 + eb)) := by
    field_simp [hda_pos.ne', hdb_pos.ne']
    ring
  rw [hsplit]
  have hea_le_eb : ea ≤ eb := Real.exp_le_exp.mpr (by linarith)
  have hterm1_nn : 0 ≤ (a - b) / (1 + ea) := div_nonneg (by linarith) hda_pos.le
  have hterm2_nn : 0 ≤ b * (eb - ea) / ((1 + ea) * (1 + eb)) :=
    div_nonneg (mul_nonneg hb0 (by linarith)) (mul_pos hda_pos hdb_pos).le
  refine ⟨by linarith, ?_⟩
  have hterm1_le : (a - b) / (1 + ea) ≤ a - b := by
    rw [div_le_iff₀ hda_pos]
    nlinarith
  have hexp_diff : eb - ea ≤ eb * (a - b) := by
    have hmul : ea = eb * Real.exp (-(a - b)) := by
      dsimp [ea, eb]
      rw [← Real.exp_add]
      congr 1
      ring
    have h1 : 1 - (a - b) ≤ Real.exp (-(a - b)) := by
      have h := Real.add_one_le_exp (-(a - b))
      linarith
    rw [hmul]
    nlinarith
  have hbeb_le : b * eb ≤ (1 + ea) * (1 + eb) := by
    have hb_le_expb : b ≤ Real.exp b := by
      have h := Real.add_one_le_exp b
      linarith
    have hprod1 : Real.exp b * eb = 1 := by
      dsimp [eb]
      rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
    have hbeb_le_one : b * eb ≤ 1 := by nlinarith
    nlinarith
  have hterm2_le : b * (eb - ea) / ((1 + ea) * (1 + eb)) ≤ a - b := by
    rw [div_le_iff₀ (mul_pos hda_pos hdb_pos)]
    have hstep1 : b * (eb - ea) ≤ (b * eb) * (a - b) := by nlinarith
    have hstep2 : (b * eb) * (a - b) ≤ ((1 + ea) * (1 + eb)) * (a - b) :=
      mul_le_mul_of_nonneg_right hbeb_le (by linarith)
    linarith
  linarith

private lemma siluReal_lip_ordered {a b : ℝ} (hba : b ≤ a) :
    |siluReal a - siluReal b| ≤ 2 * (a - b) := by
  rcases le_or_gt 0 b with hb0 | hb_neg
  · have hbnd := siluReal_sub_bounds_nonneg hb0 hba
    rw [abs_of_nonneg hbnd.1]
    exact hbnd.2
  · rcases le_or_gt a 0 with ha0 | ha_pos
    · have hbnd := siluReal_sub_bounds_nonneg (a := -b) (b := -a) (by linarith) (by linarith)
      have ha_anti := siluReal_antipodal_sub (-a)
      have hb_anti := siluReal_antipodal_sub (-b)
      rw [neg_neg] at ha_anti hb_anti
      have hrew : siluReal a - siluReal b = (a - b) - (siluReal (-b) - siluReal (-a)) := by
        linarith
      rw [hrew, abs_le]
      constructor <;> linarith [hbnd.1, hbnd.2]
    · have ha_abs := siluReal_abs_le_abs a
      have hb_abs := siluReal_abs_le_abs b
      rw [abs_of_pos ha_pos] at ha_abs
      rw [abs_of_neg hb_neg] at hb_abs
      calc |siluReal a - siluReal b|
          ≤ |siluReal a| + |siluReal b| := abs_sub _ _
        _ ≤ a + (-b) := add_le_add ha_abs hb_abs
        _ ≤ 2 * (a - b) := by linarith

/-- Global `2`-Lipschitz bound on `SiLU`: `|siluReal a - siluReal b| ≤ 2 |a - b|`. -/
theorem siluReal_global_two_lipschitz (a b : ℝ) :
    |siluReal a - siluReal b| ≤ 2 * |a - b| := by
  rcases le_total b a with hba | hab
  · rw [abs_of_nonneg (sub_nonneg.mpr hba)]
    exact siluReal_lip_ordered hba
  · rw [abs_sub_comm (siluReal a), abs_sub_comm a]
    rw [abs_of_nonneg (sub_nonneg.mpr hab)]
    exact siluReal_lip_ordered hab

/-- Pure-`ReLU` identity gadget `max(a, 0) - max(-a, 0) = a`. -/
def reluId (a : ℝ) : ℝ := max a 0 - max (-a) 0

/-- Pure-`ReLU` binary minimum gadget `reluId a - max(a - b, 0) = min a b`. -/
def reluMin2 (a b : ℝ) : ℝ := reluId a - max (a - b) 0

/-- Pure-`ReLU` binary maximum gadget `reluId a + max(b - a, 0) = max a b`. -/
def reluMax2 (a b : ℝ) : ℝ := reluId a + max (b - a) 0

theorem reluId_eq (a : ℝ) : reluId a = a := by
  unfold reluId
  rcases le_total a 0 with h | h
  · rw [max_eq_right h, max_eq_left (by linarith)]; ring
  · rw [max_eq_left h, max_eq_right (by linarith)]; ring

theorem reluMin2_eq_min (a b : ℝ) : reluMin2 a b = min a b := by
  unfold reluMin2
  rw [reluId_eq]
  rcases le_total a b with h | h
  · rw [max_eq_right (by linarith), min_eq_left h]; ring
  · rw [max_eq_left (by linarith), min_eq_right h]; ring

theorem reluMax2_eq_max (a b : ℝ) : reluMax2 a b = max a b := by
  unfold reluMax2
  rw [reluId_eq]
  rcases le_total a b with h | h
  · rw [max_eq_left (by linarith), max_eq_right h]; ring
  · rw [max_eq_right (by linarith), max_eq_left h]; ring

/-- Abstract binary `max`/`min` lattice tree over affine leaves `E → ℝ`. -/
inductive LatticeTree (E : Type*)
  | leaf (f : E → ℝ) : LatticeTree E
  | maxNode (l r : LatticeTree E) : LatticeTree E
  | minNode (l r : LatticeTree E) : LatticeTree E

/-- Exact semantic evaluation of a `LatticeTree`. -/
def evalExactLattice {E : Type*} : LatticeTree E → E → ℝ
  | .leaf f, x => f x
  | .maxNode l r, x => max (evalExactLattice l x) (evalExactLattice r x)
  | .minNode l r, x => min (evalExactLattice l x) (evalExactLattice r x)

/-- Pure-`ReLU` compiled evaluation of a `LatticeTree` via `reluMax2` and `reluMin2`. -/
def evalReLULatticeTree {E : Type*} : LatticeTree E → E → ℝ
  | .leaf f, x => f x
  | .maxNode l r, x => reluMax2 (evalReLULatticeTree l x) (evalReLULatticeTree r x)
  | .minNode l r, x => reluMin2 (evalReLULatticeTree l x) (evalReLULatticeTree r x)

/-- Exact zero-error compilation of any finite `max`/`min` lattice tree into pure `ReLU` gadgets. -/
theorem evalReLULatticeTree_eq_evalExactLattice {E : Type*} (T : LatticeTree E) (x : E) :
    evalReLULatticeTree T x = evalExactLattice T x := by
  induction T with
  | leaf f => rfl
  | maxNode l r ihl ihr =>
      simp only [evalReLULatticeTree, evalExactLattice, ihl, ihr, reluMax2_eq_max]
  | minNode l r ihl ihr =>
      simp only [evalReLULatticeTree, evalExactLattice, ihl, ihr, reluMin2_eq_min]

/-- Sequential evaluation of a `K`-stage pipeline `g : Fin K → (E → E)` from input `x₀`. -/
def stageChainEval {E : Type*} : ∀ {K : ℕ}, (Fin K → (E → E)) → E → E
  | 0, _, x₀ => x₀
  | K + 1, g, x₀ =>
      g (Fin.last K) (stageChainEval (fun i : Fin K => g i.castSucc) x₀)

/-- End-to-end multi-stage representation drift plus readout approximation strict-winner cover
certificate. -/
theorem multistage_pipeline_cover_strictWinner
    {E₀ E_K Y I : Type*} [NormedAddCommGroup E₀] [NormedAddCommGroup E_K]
    [Fintype Y] [DecidableEq Y]
    {F_ideal F_comp : E₀ → E_K} {s_head s_fl : Y → E_K → ℝ}
    {C : BallCover E₀ Y I} {S : Finset I} (hS : S.Nonempty)
    (hy : ∀ y : Y, (Finset.univ.erase y).Nonempty)
    {L_pipe L_head Δ_pipe Δ_head : ℝ} (hLp : 0 ≤ L_pipe) (hLh : 0 ≤ L_head)
    (hLip_pipe : ∀ x₁ x₂ : E₀, ‖F_ideal x₁ - F_ideal x₂‖ ≤ L_pipe * ‖x₁ - x₂‖)
    (hLip_head : ∀ c : Y, ∀ z₁ z₂ : E_K, |s_head c z₁ - s_head c z₂| ≤ L_head * ‖z₁ - z₂‖)
    (herr_pipe : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      ‖F_comp x - F_ideal x‖ ≤ Δ_pipe)
    (herr_head : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ∀ c : Y,
      |s_fl c (F_comp x) - s_head c (F_comp x)| ≤ Δ_head)
    (hbudget : L_head * Δ_pipe + Δ_head <
      coverStabilityRadius
        (fun j => winnerMargin (fun c x => s_head c (F_ideal x)) (C.label j) (hy (C.label j)))
        (2 * (L_head * L_pipe)) C S hS / 2) :
    IsCertifiedCover (fun c z => s_fl c (F_comp z)) C S := by
  have hLip_comp : ∀ c : Y, ∀ x₁ x₂ : E₀,
      |s_head c (F_ideal x₁) - s_head c (F_ideal x₂)| ≤ (L_head * L_pipe) * ‖x₁ - x₂‖ :=
    fun c x₁ x₂ => by
      calc |s_head c (F_ideal x₁) - s_head c (F_ideal x₂)|
          ≤ L_head * ‖F_ideal x₁ - F_ideal x₂‖ := hLip_head c (F_ideal x₁) (F_ideal x₂)
        _ ≤ L_head * (L_pipe * ‖x₁ - x₂‖) :=
            mul_le_mul_of_nonneg_left (hLip_pipe x₁ x₂) hLh
        _ = (L_head * L_pipe) * ‖x₁ - x₂‖ := by ring
  have herr_comp : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ∀ c : Y,
      |s_fl c (F_comp x) - s_head c (F_ideal x)| ≤ L_head * Δ_pipe + Δ_head :=
    fun i hi x hx c => by
      have htri : |s_fl c (F_comp x) - s_head c (F_ideal x)| ≤
          |s_fl c (F_comp x) - s_head c (F_comp x)| +
            |s_head c (F_comp x) - s_head c (F_ideal x)| := by
        simpa only [sub_add_sub_cancel] using
          abs_add_le (s_fl c (F_comp x) - s_head c (F_comp x))
            (s_head c (F_comp x) - s_head c (F_ideal x))
      have hh := herr_head i hi x hx c
      have hp : |s_head c (F_comp x) - s_head c (F_ideal x)| ≤ L_head * Δ_pipe :=
        le_trans (hLip_head c (F_comp x) (F_ideal x))
          (mul_le_mul_of_nonneg_left (herr_pipe i hi x hx) hLh)
      linarith
  exact perturbed_score_cover_strictWinner hS hy (mul_nonneg hLh hLp) hLip_comp herr_comp hbudget

/-- Active-cone certified target winner flip: inside `closedBall c_act r_act` where the edit
gate satisfies `Q x ≥ τ > 0`, contrast satisfies `d_patch y_new - d_patch y ≥ α > 0` for all
`y ≠ y_new`, base deficit is at most `B_def`, and `B_def + 2 * ε_err < τ * α`, the deployed
network strictly selects `y_new`. -/
theorem active_cone_certified_flip
    {E Y : Type*} [NormedAddCommGroup E]
    {s_base s_patched : Y → E → ℝ} {Q : E → ℝ} {d_patch : Y → ℝ}
    {c_act : E} {r_act τ α B_def ε_err : ℝ} {y_new : Y}
    (hτ : 0 < τ) (hα : 0 < α)
    (hcone : ∀ x ∈ Metric.closedBall c_act r_act, τ ≤ Q x)
    (hpatch : ∀ y : Y, y ≠ y_new → α ≤ d_patch y_new - d_patch y)
    (hdef : ∀ x ∈ Metric.closedBall c_act r_act, ∀ y : Y, y ≠ y_new →
      s_base y x - s_base y_new x ≤ B_def)
    (herr : ∀ x ∈ Metric.closedBall c_act r_act, ∀ c : Y,
      |s_patched c x - (s_base c x + Q x * d_patch c)| ≤ ε_err)
    (hbudget : B_def + 2 * ε_err < τ * α) :
    ∀ x ∈ Metric.closedBall c_act r_act, IsStrictWinner s_patched y_new x := by
  intro x hx y hy
  have hQ : τ ≤ Q x := hcone x hx
  have hdp : α ≤ d_patch y_new - d_patch y := hpatch y hy
  have hbd : s_base y x - s_base y_new x ≤ B_def := hdef x hx y hy
  have he_new := (abs_le.mp (herr x hx y_new)).1
  have he_y := (abs_le.mp (herr x hx y)).2
  have hprod : τ * α ≤ Q x * (d_patch y_new - d_patch y) := by
    have h1 : τ * α ≤ τ * (d_patch y_new - d_patch y) :=
      mul_le_mul_of_nonneg_left hdp hτ.le
    have h2 : τ * (d_patch y_new - d_patch y) ≤ Q x * (d_patch y_new - d_patch y) :=
      mul_le_mul_of_nonneg_right hQ (le_trans hα.le hdp)
    exact le_trans h1 h2
  linarith

end CorePrimitives

/-! ## Part I: Semantic Circuit Recompilation & `(r + 1)`-Width Standard `RMSNorm` Distillation -/

section SemanticCircuitRecompilation

/-- Exact decision-region pullback: a representation map `φ : X → Z` composed with a compiled
readout `g : Z → Y` induces the exact preimage decision regions `φ ⁻¹' {z | g z = y}`. -/
theorem compiled_pullback_decision_region_eq {X Z Y : Type*}
    (φ : X → Z) (g : Z → Y) (y : Y) :
    {x : X | g (φ x) = y} = φ ⁻¹' {z : Z | g z = y} := rfl

/-- Multi-site canonical adapter residual telescope: if `K` residual sites each satisfy
`‖u_k - v_k‖ ≤ ε_k`, then the end-to-end difference of their sum is bounded by `∑_k ε_k`. -/
theorem multi_site_canonical_adapter_residual_telescope
    {E : Type*} [NormedAddCommGroup E] {K : ℕ}
    (u v : Fin K → E) (ε : Fin K → ℝ)
    (hstep : ∀ k : Fin K, ‖u k - v k‖ ≤ ε k) :
    ‖(∑ k : Fin K, u k) - (∑ k : Fin K, v k)‖ ≤ ∑ k : Fin K, ε k := by
  have hsub : (∑ k : Fin K, u k) - (∑ k : Fin K, v k) = ∑ k : Fin K, (u k - v k) := by
    rw [Finset.sum_sub_distrib]
  rw [hsub]
  exact le_trans (norm_sum_le Finset.univ (fun k => u k - v k))
    (Finset.sum_le_sum fun k _ => hstep k)

/-- Exact Pythagorean subspace-plus-complement norm decomposition for any orthonormal system
`q : Fin r → E`. -/
theorem pythagorean_subspace_complement_norm_exact
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {r : ℕ} (q : Fin r → E) (horth : Orthonormal ℝ q) (x : E) :
    ‖x‖ ^ 2 = (∑ j : Fin r, (inner ℝ (q j) x) ^ 2) +
      ‖x - ∑ j : Fin r, inner ℝ (q j) x • q j‖ ^ 2 := by
  set p : E := ∑ j : Fin r, inner ℝ (q j) x • q j
  have hite := orthonormal_iff_ite.mp horth
  have hinner_px : inner ℝ p x = ∑ j : Fin r, (inner ℝ (q j) x) ^ 2 := by
    dsimp only [p]
    rw [sum_inner]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [real_inner_smul_left]
    ring
  have hnorm_p_sq : ‖p‖ ^ 2 = ∑ j : Fin r, (inner ℝ (q j) x) ^ 2 := by
    rw [← real_inner_self_eq_norm_sq]
    dsimp only [p]
    rw [sum_inner]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [inner_sum]
    have hterm : ∀ s : Fin r,
        inner ℝ (inner ℝ (q j) x • q j) (inner ℝ (q s) x • q s) =
          if j = s then (inner ℝ (q j) x) ^ 2 else 0 := fun s => by
      rw [real_inner_smul_left, real_inner_smul_right, hite j s]
      split_ifs with h
      · subst h; ring
      · ring
    simp_rw [hterm]
    simp
  have horth_diff : inner ℝ p (x - p) = 0 := by
    rw [inner_sub_right, real_inner_self_eq_norm_sq, hinner_px, hnorm_p_sq, sub_self]
  have hx_split : x = p + (x - p) := by abel
  have hnorm_sum : ‖p + (x - p)‖ ^ 2 = ‖p‖ ^ 2 + 2 * inner ℝ p (x - p) + ‖x - p‖ ^ 2 := by
    rw [← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right, inner_add_right,
      real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq, real_inner_comm (x - p) p]
    ring
  conv_lhs => rw [hx_split]
  rw [hnorm_sum, horth_diff, hnorm_p_sq]
  ring

/-- The `(r + 1)`-dimensional compressed vector `z(x)` whose first `r` coordinates are
`⟨q_j, x⟩` and whose final coordinate is the exact orthogonal complement norm `‖x - Π_q x‖`. -/
def compressedRMSVec {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {r : ℕ} (q : Fin r → E) (x : E) : Fin (r + 1) → ℝ :=
  Fin.snoc (fun j : Fin r => inner ℝ (q j) x)
    ‖x - ∑ j : Fin r, inner ℝ (q j) x • q j‖

/-- Exact Euclidean squared-norm preservation of the `(r + 1)`-dimensional compressed vector. -/
theorem compressedRMSVec_sq_sum_eq_norm_sq
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {r : ℕ} (q : Fin r → E) (horth : Orthonormal ℝ q) (x : E) :
    (∑ k : Fin (r + 1), (compressedRMSVec q x k) ^ 2) = ‖x‖ ^ 2 := by
  rw [Fin.sum_univ_castSucc]
  simp only [compressedRMSVec, Fin.snoc_castSucc, Fin.snoc_last]
  exact (pythagorean_subspace_complement_norm_exact q horth x).symm

/-- Exact post-`RMSNorm` linear readout preservation on `span(q)` via `compressedRMSVec`. -/
theorem compressedRMSNorm_readout_exact
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {r : ℕ} (q : Fin r → E) (horth : Orthonormal ℝ q)
    (α : Fin r → ℝ) (D ε : ℝ) (x : E) :
    let z := compressedRMSVec q x
    let rms_comp := Real.sqrt (ε + (∑ k : Fin (r + 1), (z k) ^ 2) / D)
    let rms_amb := Real.sqrt (ε + ‖x‖ ^ 2 / D)
    let w_comp : Fin (r + 1) → ℝ := Fin.snoc α 0
    let w_amb : E := ∑ j : Fin r, α j • q j
    (∑ k : Fin (r + 1), w_comp k * (z k / rms_comp)) =
      inner ℝ w_amb ((1 / rms_amb) • x) := by
  intro z rms_comp rms_amb w_comp w_amb
  have hrms : rms_comp = rms_amb := by
    dsimp only [rms_comp, rms_amb, z]
    rw [compressedRMSVec_sq_sum_eq_norm_sq q horth x]
  rw [hrms, Fin.sum_univ_castSucc]
  simp only [w_comp, z, compressedRMSVec, Fin.snoc_castSucc, Fin.snoc_last, zero_mul, add_zero]
  dsimp only [w_amb]
  rw [sum_inner]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_left, real_inner_smul_right]
  ring

/-- Exact standard `(r + 1)`-width `RMSNorm` denominator reduction: rescaling gain by
`√(D / (r + 1))` and `ε` by `D / (r + 1)` matches the ambient `D`-wide `RMSNorm` inverse scale
identically. -/
theorem standard_rmsnorm_width_reduction_scale_eq
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {D r : ℕ} (hD : 0 < D) (q : Fin r → E) (horth : Orthonormal ℝ q)
    (ε : ℝ) (hε : 0 < ε) (x : E) :
    let z := compressedRMSVec q x
    let ratio := (D : ℝ) / ((r + 1 : ℕ) : ℝ)
    let gain_comp := Real.sqrt ratio
    let eps_comp := ratio * ε
    let rms_comp := Real.sqrt (eps_comp + (∑ k : Fin (r + 1), (z k) ^ 2) / ((r + 1 : ℕ) : ℝ))
    let rms_amb := Real.sqrt (ε + ‖x‖ ^ 2 / (D : ℝ))
    gain_comp / rms_comp = 1 / rms_amb := by
  intro z ratio gain_comp eps_comp rms_comp rms_amb
  have hD_pos : (0 : ℝ) < (D : ℝ) := Nat.cast_pos.mpr hD
  have hr1_pos : (0 : ℝ) < ((r + 1 : ℕ) : ℝ) := Nat.cast_pos.mpr (Nat.succ_pos r)
  have hratio_pos : 0 < ratio := div_pos hD_pos hr1_pos
  have hsum_eq : (∑ k : Fin (r + 1), (z k) ^ 2) = ‖x‖ ^ 2 :=
    compressedRMSVec_sq_sum_eq_norm_sq q horth x
  have hamb_inner_pos : 0 < ε + ‖x‖ ^ 2 / (D : ℝ) := by
    have hnn : 0 ≤ ‖x‖ ^ 2 / (D : ℝ) := div_nonneg (sq_nonneg _) hD_pos.le
    linarith
  have hinner_eq : eps_comp + (∑ k : Fin (r + 1), (z k) ^ 2) / ((r + 1 : ℕ) : ℝ) =
      ratio * (ε + ‖x‖ ^ 2 / (D : ℝ)) := by
    rw [hsum_eq]
    dsimp only [eps_comp, ratio]
    field_simp [hD_pos.ne', hr1_pos.ne']
  have hrms_comp_eq : rms_comp = gain_comp * rms_amb := by
    dsimp only [rms_comp, gain_comp, rms_amb]
    rw [hinner_eq, Real.sqrt_mul hratio_pos.le]
  have hgain_pos : 0 < gain_comp := Real.sqrt_pos.mpr hratio_pos
  have hrms_amb_pos : 0 < rms_amb := Real.sqrt_pos.mpr hamb_inner_pos
  rw [hrms_comp_eq]
  field_simp [hgain_pos.ne', hrms_amb_pos.ne']

/-- Exact standard `(r + 1)`-width `RMSNorm` linear readout preservation on `span(q)`. -/
theorem standard_rmsnorm_width_reduction_readout_exact
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {D r : ℕ} (hD : 0 < D) (q : Fin r → E) (horth : Orthonormal ℝ q)
    (α : Fin r → ℝ) (ε : ℝ) (hε : 0 < ε) (x : E) :
    let z := compressedRMSVec q x
    let ratio := (D : ℝ) / ((r + 1 : ℕ) : ℝ)
    let gain_comp := Real.sqrt ratio
    let eps_comp := ratio * ε
    let rms_comp := Real.sqrt (eps_comp + (∑ k : Fin (r + 1), (z k) ^ 2) / ((r + 1 : ℕ) : ℝ))
    let rms_amb := Real.sqrt (ε + ‖x‖ ^ 2 / (D : ℝ))
    let w_comp : Fin (r + 1) → ℝ := Fin.snoc α 0
    let w_amb : E := ∑ j : Fin r, α j • q j
    (∑ k : Fin (r + 1), w_comp k * (gain_comp * z k / rms_comp)) =
      inner ℝ w_amb ((1 / rms_amb) • x) := by
  intro z ratio gain_comp eps_comp rms_comp rms_amb w_comp w_amb
  have hscale := standard_rmsnorm_width_reduction_scale_eq hD q horth ε hε x
  dsimp only at hscale
  rw [Fin.sum_univ_castSucc]
  simp only [w_comp, z, compressedRMSVec, Fin.snoc_castSucc, Fin.snoc_last, zero_mul, add_zero]
  dsimp only [w_amb]
  rw [sum_inner]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_left, real_inner_smul_right]
  have hterm : gain_comp * inner ℝ (q j) x / rms_comp =
      (gain_comp / rms_comp) * inner ℝ (q j) x := by ring
  rw [hterm, hscale]

/-- Dropping the orthogonal complement norm channel strictly distorts the `RMSNorm` denominator
whenever `x ∉ span(q)`. -/
theorem rmsnorm_missing_complement_scale_distortion
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {r : ℕ} (q : Fin r → E) (horth : Orthonormal ℝ q)
    {D ε : ℝ} (hD : 0 < D) (hε : 0 < ε) (x : E)
    (hperp : 0 < ‖x - ∑ j : Fin r, inner ℝ (q j) x • q j‖) :
    Real.sqrt (ε + (∑ j : Fin r, (inner ℝ (q j) x) ^ 2) / D) <
      Real.sqrt (ε + ‖x‖ ^ 2 / D) := by
  have hpyth := pythagorean_subspace_complement_norm_exact q horth x
  have hperp_sq : 0 < ‖x - ∑ j : Fin r, inner ℝ (q j) x • q j‖ ^ 2 := pow_pos hperp 2
  have hlt : ε + (∑ j : Fin r, (inner ℝ (q j) x) ^ 2) / D < ε + ‖x‖ ^ 2 / D := by
    rw [hpyth, add_div]
    have hdiv_pos : 0 < ‖x - ∑ j : Fin r, inner ℝ (q j) x • q j‖ ^ 2 / D := div_pos hperp_sq hD
    linarith
  have hnn : 0 ≤ ε + (∑ j : Fin r, (inner ℝ (q j) x) ^ 2) / D := by
    have hsum_nn : 0 ≤ (∑ j : Fin r, (inner ℝ (q j) x) ^ 2) / D :=
      div_nonneg (Finset.sum_nonneg fun _ _ => sq_nonneg _) hD.le
    linarith
  exact Real.sqrt_lt_sqrt hnn hlt

/-- `SwiGLU` subspace truncation squared-norm error bound for a single neuron when inputs are
projected to a low-rank subspace with residual norm at most `η_perp`. -/
theorem swiglu_subspace_truncation_sq_bound
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (wg wu : E) (x x_proj : E) (R_x η_perp : ℝ)
    (hx : ‖x‖ ≤ R_x) (hxp : ‖x_proj‖ ≤ R_x) (hdiff : ‖x - x_proj‖ ≤ η_perp) :
    |siluReal (inner ℝ wg x) * inner ℝ wu x -
        siluReal (inner ℝ wg x_proj) * inner ℝ wu x_proj| ≤
      3 * ‖wg‖ * ‖wu‖ * R_x * η_perp := by
  set a := inner ℝ wg x
  set a' := inner ℝ wg x_proj
  set b := inner ℝ wu x
  set b' := inner ℝ wu x_proj
  have hsplit : siluReal a * b - siluReal a' * b' =
      (siluReal a - siluReal a') * b + siluReal a' * (b - b') := by ring
  rw [hsplit]
  have ha_diff : |a - a'| ≤ ‖wg‖ * η_perp := by
    have hsub : a - a' = inner ℝ wg (x - x_proj) := by
      dsimp only [a, a']; rw [inner_sub_right]
    rw [hsub]
    exact le_trans (abs_real_inner_le_norm wg (x - x_proj))
      (mul_le_mul_of_nonneg_left hdiff (norm_nonneg wg))
  have hb_diff : |b - b'| ≤ ‖wu‖ * η_perp := by
    have hsub : b - b' = inner ℝ wu (x - x_proj) := by
      dsimp only [b, b']; rw [inner_sub_right]
    rw [hsub]
    exact le_trans (abs_real_inner_le_norm wu (x - x_proj))
      (mul_le_mul_of_nonneg_left hdiff (norm_nonneg wu))
  have hb_abs : |b| ≤ ‖wu‖ * R_x :=
    le_trans (abs_real_inner_le_norm wu x) (mul_le_mul_of_nonneg_left hx (norm_nonneg wu))
  have ha'_abs : |a'| ≤ ‖wg‖ * R_x :=
    le_trans (abs_real_inner_le_norm wg x_proj) (mul_le_mul_of_nonneg_left hxp (norm_nonneg wg))
  have hsilu_diff : |siluReal a - siluReal a'| ≤ 2 * (‖wg‖ * η_perp) :=
    le_trans (siluReal_global_two_lipschitz a a') (mul_le_mul_of_nonneg_left ha_diff (by norm_num))
  have hsilu_a' : |siluReal a'| ≤ ‖wg‖ * R_x :=
    le_trans (siluReal_abs_le_abs a') ha'_abs
  have hterm1 : |(siluReal a - siluReal a') * b| ≤ 2 * ‖wg‖ * ‖wu‖ * R_x * η_perp := by
    rw [abs_mul]
    have hprod := mul_le_mul hsilu_diff hb_abs (abs_nonneg _)
      (mul_nonneg (by norm_num) (mul_nonneg (norm_nonneg wg) (le_trans (norm_nonneg _) hdiff)))
    linarith
  have hterm2 : |siluReal a' * (b - b')| ≤ ‖wg‖ * ‖wu‖ * R_x * η_perp := by
    rw [abs_mul]
    have hprod := mul_le_mul hsilu_a' hb_diff (abs_nonneg _)
      (mul_nonneg (norm_nonneg wg) (le_trans (norm_nonneg _) hxp))
    linarith
  have htri := abs_add_le ((siluReal a - siluReal a') * b) (siluReal a' * (b - b'))
  linarith

/-- Certified cover preservation for a reconstructed circuit `F_comp` composed with readout `s_fl`. -/
theorem construct_readback_isCertifiedCover
    {E₀ E_K Y I : Type*} [NormedAddCommGroup E₀] [NormedAddCommGroup E_K]
    [Fintype Y] [DecidableEq Y]
    {F_ideal F_comp : E₀ → E_K} {s_head s_fl : Y → E_K → ℝ}
    {C : BallCover E₀ Y I} {S : Finset I} (hS : S.Nonempty)
    (hy : ∀ y : Y, (Finset.univ.erase y).Nonempty)
    {L_pipe L_head Δ_pipe Δ_head : ℝ} (hLp : 0 ≤ L_pipe) (hLh : 0 ≤ L_head)
    (hLip_pipe : ∀ x₁ x₂ : E₀, ‖F_ideal x₁ - F_ideal x₂‖ ≤ L_pipe * ‖x₁ - x₂‖)
    (hLip_head : ∀ c : Y, ∀ z₁ z₂ : E_K, |s_head c z₁ - s_head c z₂| ≤ L_head * ‖z₁ - z₂‖)
    (herr_pipe : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      ‖F_comp x - F_ideal x‖ ≤ Δ_pipe)
    (herr_head : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ∀ c : Y,
      |s_fl c (F_comp x) - s_head c (F_comp x)| ≤ Δ_head)
    (hbudget : L_head * Δ_pipe + Δ_head <
      coverStabilityRadius
        (fun j => winnerMargin (fun c x => s_head c (F_ideal x)) (C.label j) (hy (C.label j)))
        (2 * (L_head * L_pipe)) C S hS / 2) :
    IsCertifiedCover (fun c z => s_fl c (F_comp z)) C S :=
  multistage_pipeline_cover_strictWinner hS hy hLp hLh hLip_pipe hLip_head herr_pipe herr_head hbudget

/-- Identical decision-region nerve Betti spectrum for a reconstructed circuit over certified
cover balls. -/
theorem construct_readback_identical_betti_spectrum
    {E₀ E_K Y I : Type*} [NormedAddCommGroup E₀] [NormedAddCommGroup E_K]
    [Fintype Y] [DecidableEq Y] [Fintype I] [LinearOrder I]
    {F_ideal F_comp : E₀ → E_K} {s_head s_fl : Y → E_K → ℝ}
    {C : BallCover E₀ Y I} {S : Finset I} (hS : S.Nonempty)
    (hy : ∀ y : Y, (Finset.univ.erase y).Nonempty)
    {L_pipe L_head Δ_pipe Δ_head : ℝ} (hLp : 0 ≤ L_pipe) (hLh : 0 ≤ L_head)
    (hLip_pipe : ∀ x₁ x₂ : E₀, ‖F_ideal x₁ - F_ideal x₂‖ ≤ L_pipe * ‖x₁ - x₂‖)
    (hLip_head : ∀ c : Y, ∀ z₁ z₂ : E_K, |s_head c z₁ - s_head c z₂| ≤ L_head * ‖z₁ - z₂‖)
    (herr_pipe : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      ‖F_comp x - F_ideal x‖ ≤ Δ_pipe)
    (herr_head : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ∀ c : Y,
      |s_fl c (F_comp x) - s_head c (F_comp x)| ≤ Δ_head)
    (hbudget : L_head * Δ_pipe + Δ_head <
      coverStabilityRadius
        (fun j => winnerMargin (fun c x => s_head c (F_ideal x)) (C.label j) (hy (C.label j)))
        (2 * (L_head * L_pipe)) C S hS / 2)
    (hcert_ideal : IsCertifiedCover (fun c z => s_head c (F_ideal z)) C S) :
    let U_ideal : {i // i ∈ S} → Set E₀ := fun i =>
      Metric.closedBall (C.center i.1) (C.radius i.1) ∩
        {x | IsStrictWinner (fun c z => s_head c (F_ideal z)) (C.label i.1) x}
    let U_comp : {i // i ∈ S} → Set E₀ := fun i =>
      Metric.closedBall (C.center i.1) (C.radius i.1) ∩
        {x | IsStrictWinner (fun c z => s_fl c (F_comp z)) (C.label i.1) x}
    ∀ k : ℕ,
      simplicialBetti (nerve_isSimplicialComplex U_comp) k =
        simplicialBetti (nerve_isSimplicialComplex U_ideal) k := by
  intro U_ideal U_comp
  have hcert_comp :=
    construct_readback_isCertifiedCover hS hy hLp hLh hLip_pipe hLip_head herr_pipe herr_head hbudget
  have hU_eq : U_comp = U_ideal := by
    funext i
    ext x
    constructor
    · intro ⟨hx, _⟩
      exact ⟨hx, hcert_ideal i.1 i.2 x hx⟩
    · intro ⟨hx, _⟩
      exact ⟨hx, hcert_comp i.1 i.2 x hx⟩
  refine nerve_identical_betti_eq (nerve_isSimplicialComplex U_comp)
    (nerve_isSimplicialComplex U_ideal) ?_
  rw [hU_eq]

/-- Three-term subcircuit micro-net distillation certified cover theorem: combines neuron pruning
error `η_prune`, subspace truncation error `η_sub`, and quantization error `ε_quant`. -/
theorem subcircuit_micronet_three_term_isCertifiedCover
    {E₀ E_K Y I : Type*} [NormedAddCommGroup E₀] [NormedAddCommGroup E_K]
    [Fintype Y] [DecidableEq Y]
    {F_full F_pruned F_sub F_micro : E₀ → E_K} {s_head : Y → E_K → ℝ}
    {C : BallCover E₀ Y I} {S : Finset I} (hS : S.Nonempty)
    (hy : ∀ y : Y, (Finset.univ.erase y).Nonempty)
    {L_pipe L_head η_prune η_sub ε_quant : ℝ} (hLp : 0 ≤ L_pipe) (hLh : 0 ≤ L_head)
    (hLip_pipe : ∀ x₁ x₂ : E₀, ‖F_full x₁ - F_full x₂‖ ≤ L_pipe * ‖x₁ - x₂‖)
    (hLip_head : ∀ c : Y, ∀ z₁ z₂ : E_K, |s_head c z₁ - s_head c z₂| ≤ L_head * ‖z₁ - z₂‖)
    (hprune : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      ‖F_pruned x - F_full x‖ ≤ η_prune)
    (hsub : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      ‖F_sub x - F_pruned x‖ ≤ η_sub)
    (hquant : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      ‖F_micro x - F_sub x‖ ≤ ε_quant)
    (hbudget : L_head * (η_prune + η_sub + ε_quant) <
      coverStabilityRadius
        (fun j => winnerMargin (fun c x => s_head c (F_full x)) (C.label j) (hy (C.label j)))
        (2 * (L_head * L_pipe)) C S hS / 2) :
    IsCertifiedCover (fun c z => s_head c (F_micro z)) C S := by
  have herr_pipe : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      ‖F_micro x - F_full x‖ ≤ η_prune + η_sub + ε_quant := fun i hi x hx => by
    have hsplit : F_micro x - F_full x =
        (F_micro x - F_sub x) + ((F_sub x - F_pruned x) + (F_pruned x - F_full x)) := by abel
    rw [hsplit]
    have h1 := norm_add_le (F_micro x - F_sub x)
      ((F_sub x - F_pruned x) + (F_pruned x - F_full x))
    have h2 := norm_add_le (F_sub x - F_pruned x) (F_pruned x - F_full x)
    linarith [hprune i hi x hx, hsub i hi x hx, hquant i hi x hx]
  have herr_head : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ∀ c : Y,
      |s_head c (F_micro x) - s_head c (F_micro x)| ≤ 0 := fun _ _ _ _ _ => by simp
  have hbud : L_head * (η_prune + η_sub + ε_quant) + 0 <
      coverStabilityRadius
        (fun j => winnerMargin (fun c x => s_head c (F_full x)) (C.label j) (hy (C.label j)))
        (2 * (L_head * L_pipe)) C S hS / 2 := by linarith
  exact multistage_pipeline_cover_strictWinner hS hy hLp hLh hLip_pipe hLip_head
    herr_pipe herr_head hbud

/-- Exact simplicial Betti-spectrum preservation under three-term subcircuit micro-net
distillation. -/
theorem subcircuit_micronet_three_term_betti_eq
    {E₀ E_K Y I : Type*} [NormedAddCommGroup E₀] [NormedAddCommGroup E_K]
    [Fintype Y] [DecidableEq Y] [Fintype I] [LinearOrder I]
    {F_full F_pruned F_sub F_micro : E₀ → E_K} {s_head : Y → E_K → ℝ}
    {C : BallCover E₀ Y I} {S : Finset I} (hS : S.Nonempty)
    (hy : ∀ y : Y, (Finset.univ.erase y).Nonempty)
    {L_pipe L_head η_prune η_sub ε_quant : ℝ} (hLp : 0 ≤ L_pipe) (hLh : 0 ≤ L_head)
    (hLip_pipe : ∀ x₁ x₂ : E₀, ‖F_full x₁ - F_full x₂‖ ≤ L_pipe * ‖x₁ - x₂‖)
    (hLip_head : ∀ c : Y, ∀ z₁ z₂ : E_K, |s_head c z₁ - s_head c z₂| ≤ L_head * ‖z₁ - z₂‖)
    (hprune : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      ‖F_pruned x - F_full x‖ ≤ η_prune)
    (hsub : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      ‖F_sub x - F_pruned x‖ ≤ η_sub)
    (hquant : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      ‖F_micro x - F_sub x‖ ≤ ε_quant)
    (hbudget : L_head * (η_prune + η_sub + ε_quant) <
      coverStabilityRadius
        (fun j => winnerMargin (fun c x => s_head c (F_full x)) (C.label j) (hy (C.label j)))
        (2 * (L_head * L_pipe)) C S hS / 2)
    (hcert_full : IsCertifiedCover (fun c z => s_head c (F_full z)) C S) :
    let U_full : {i // i ∈ S} → Set E₀ := fun i =>
      Metric.closedBall (C.center i.1) (C.radius i.1) ∩
        {x | IsStrictWinner (fun c z => s_head c (F_full z)) (C.label i.1) x}
    let U_micro : {i // i ∈ S} → Set E₀ := fun i =>
      Metric.closedBall (C.center i.1) (C.radius i.1) ∩
        {x | IsStrictWinner (fun c z => s_head c (F_micro z)) (C.label i.1) x}
    ∀ k : ℕ,
      simplicialBetti (nerve_isSimplicialComplex U_micro) k =
        simplicialBetti (nerve_isSimplicialComplex U_full) k := by
  intro U_full U_micro
  have hcert_micro :=
    subcircuit_micronet_three_term_isCertifiedCover hS hy hLp hLh hLip_pipe hLip_head
      hprune hsub hquant hbudget
  have hU_eq : U_micro = U_full := by
    funext i
    ext x
    constructor
    · intro ⟨hx, _⟩; exact ⟨hx, hcert_full i.1 i.2 x hx⟩
    · intro ⟨hx, _⟩; exact ⟨hx, hcert_micro i.1 i.2 x hx⟩
  refine nerve_identical_betti_eq (nerve_isSimplicialComplex U_micro)
    (nerve_isSimplicialComplex U_full) ?_
  rw [hU_eq]

end SemanticCircuitRecompilation

/-! ## Part II: Whole-Block `GQA + SwiGLU` Decompilation -/

section WholeBlockGQASwiGLU

/-- Simplex-convex head-pruning norm bound for grouped-query attention (`GQA`): pruning any
subset `P` of attention heads introduces error at most `∑_{h ∈ P} ‖V_h‖_op * R_x` whenever
each head's attention weights lie in the probability simplex and context norms are bounded by
`R_x`. -/
theorem gqa_attention_simplex_head_pruning_bound
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {H T : ℕ} (P : Finset (Fin H))
    (attn : Fin H → Fin T → ℝ)
    (v : Fin H → Fin T → E)
    (M : Fin H → ℝ) (R_x : ℝ)
    (hattn_nn : ∀ h t, 0 ≤ attn h t)
    (hattn_sum : ∀ h, (∑ t : Fin T, attn h t) = 1)
    (hv_bound : ∀ h t, ‖v h t‖ ≤ M h * R_x) :
    ‖∑ h ∈ P, ∑ t : Fin T, attn h t • v h t‖ ≤ ∑ h ∈ P, M h * R_x := by
  refine le_trans (norm_sum_le P _) (Finset.sum_le_sum fun h _ => ?_)
  calc ‖∑ t : Fin T, attn h t • v h t‖
      ≤ ∑ t : Fin T, ‖attn h t • v h t‖ := norm_sum_le Finset.univ _
    _ = ∑ t : Fin T, attn h t * ‖v h t‖ := by
        refine Finset.sum_congr rfl fun t _ => ?_
        rw [norm_smul, Real.norm_of_nonneg (hattn_nn h t)]
    _ ≤ ∑ t : Fin T, attn h t * (M h * R_x) :=
        Finset.sum_le_sum fun t _ => mul_le_mul_of_nonneg_left (hv_bound h t) (hattn_nn h t)
    _ = (∑ t : Fin T, attn h t) * (M h * R_x) := by rw [← Finset.sum_mul]
    _ = M h * R_x := by rw [hattn_sum h, one_mul]

/-- Exact `(r + 1)`-width `RMSNorm` query-key bilinear attention score preservation: whenever
every query and key projection row lies in `span(q)`, the `(r + 1)`-width `RMSNorm` micro-net
computes the exact same pre-softmax attention logit `⟨Q(RMSNorm x), K(RMSNorm y)⟩ / √d_h` as the
ambient `D`-wide block. -/
theorem gqa_compressed_rmsnorm_qk_score_exact
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {D r d_h : ℕ} (hD : 0 < D) (q : Fin r → E) (horth : Orthonormal ℝ q)
    (α_Q α_K : Fin d_h → Fin r → ℝ) (ε scale : ℝ) (hε : 0 < ε) (x y : E) :
    let zx := compressedRMSVec q x
    let zy := compressedRMSVec q y
    let ratio := (D : ℝ) / ((r + 1 : ℕ) : ℝ)
    let gain := Real.sqrt ratio
    let eps_c := ratio * ε
    let rms_cx := Real.sqrt (eps_c + (∑ k : Fin (r + 1), (zx k) ^ 2) / ((r + 1 : ℕ) : ℝ))
    let rms_cy := Real.sqrt (eps_c + (∑ k : Fin (r + 1), (zy k) ^ 2) / ((r + 1 : ℕ) : ℝ))
    let rms_ax := Real.sqrt (ε + ‖x‖ ^ 2 / (D : ℝ))
    let rms_ay := Real.sqrt (ε + ‖y‖ ^ 2 / (D : ℝ))
    let q_comp : Fin d_h → ℝ := fun c =>
      ∑ k : Fin (r + 1), (Fin.snoc (α_Q c) (0 : ℝ) : Fin (r + 1) → ℝ) k * (gain * zx k / rms_cx)
    let k_comp : Fin d_h → ℝ := fun c =>
      ∑ k : Fin (r + 1), (Fin.snoc (α_K c) (0 : ℝ) : Fin (r + 1) → ℝ) k * (gain * zy k / rms_cy)
    let q_amb : Fin d_h → ℝ := fun c =>
      inner ℝ (∑ j : Fin r, α_Q c j • q j) ((1 / rms_ax) • x)
    let k_amb : Fin d_h → ℝ := fun c =>
      inner ℝ (∑ j : Fin r, α_K c j • q j) ((1 / rms_ay) • y)
    scale * (∑ c : Fin d_h, q_comp c * k_comp c) =
      scale * (∑ c : Fin d_h, q_amb c * k_amb c) := by
  intro zx zy ratio gain eps_c rms_cx rms_cy rms_ax rms_ay q_comp k_comp q_amb k_amb
  congr 1
  refine Finset.sum_congr rfl fun c _ => ?_
  have hq := standard_rmsnorm_width_reduction_readout_exact hD q horth (α_Q c) ε hε x
  have hk := standard_rmsnorm_width_reduction_readout_exact hD q horth (α_K c) ε hε y
  dsimp only [q_comp, k_comp, q_amb, k_amb, zx, zy, ratio, gain, eps_c, rms_cx, rms_cy,
    rms_ax, rms_ay] at hq hk ⊢
  rw [hq, hk]

/-- Exact `(r + 1)`-width `RMSNorm` query-key score preservation with arbitrary additive
positional/relative bias `B_pos` (covering ALiBi, relative biases, or causal masks). -/
theorem gqa_compressed_rmsnorm_qk_biased_score_exact
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {D r d_h : ℕ} (hD : 0 < D) (q : Fin r → E) (horth : Orthonormal ℝ q)
    (α_Q α_K : Fin d_h → Fin r → ℝ) (ε scale B_pos : ℝ) (hε : 0 < ε) (x y : E) :
    let zx := compressedRMSVec q x
    let zy := compressedRMSVec q y
    let ratio := (D : ℝ) / ((r + 1 : ℕ) : ℝ)
    let gain := Real.sqrt ratio
    let eps_c := ratio * ε
    let rms_cx := Real.sqrt (eps_c + (∑ k : Fin (r + 1), (zx k) ^ 2) / ((r + 1 : ℕ) : ℝ))
    let rms_cy := Real.sqrt (eps_c + (∑ k : Fin (r + 1), (zy k) ^ 2) / ((r + 1 : ℕ) : ℝ))
    let rms_ax := Real.sqrt (ε + ‖x‖ ^ 2 / (D : ℝ))
    let rms_ay := Real.sqrt (ε + ‖y‖ ^ 2 / (D : ℝ))
    let q_comp : Fin d_h → ℝ := fun c =>
      ∑ k : Fin (r + 1), (Fin.snoc (α_Q c) (0 : ℝ) : Fin (r + 1) → ℝ) k * (gain * zx k / rms_cx)
    let k_comp : Fin d_h → ℝ := fun c =>
      ∑ k : Fin (r + 1), (Fin.snoc (α_K c) (0 : ℝ) : Fin (r + 1) → ℝ) k * (gain * zy k / rms_cy)
    let q_amb : Fin d_h → ℝ := fun c =>
      inner ℝ (∑ j : Fin r, α_Q c j • q j) ((1 / rms_ax) • x)
    let k_amb : Fin d_h → ℝ := fun c =>
      inner ℝ (∑ j : Fin r, α_K c j • q j) ((1 / rms_ay) • y)
    scale * (∑ c : Fin d_h, q_comp c * k_comp c) + B_pos =
      scale * (∑ c : Fin d_h, q_amb c * k_amb c) + B_pos := by
  intro zx zy ratio gain eps_c rms_cx rms_cy rms_ax rms_ay q_comp k_comp q_amb k_amb
  have hqk := gqa_compressed_rmsnorm_qk_score_exact hD q horth α_Q α_K ε scale hε x y
  dsimp only at hqk
  rw [hqk]

/-- Softmax shift-invariance quotient law for whole-block residual readouts: shifting every logit
by any class-independent scalar `c(x)` leaves every pairwise logit margin unchanged. -/
theorem whole_block_residual_softmax_quotient_margin_eq
    {X Y : Type*} (s : Y → X → ℝ) (shift : X → ℝ) (y₁ y₂ : Y) (x : X) :
    (s y₁ x + shift x) - (s y₂ x + shift x) = s y₁ x - s y₂ x := by
  ring

/-- Whole-block `GQA + SwiGLU` decompiled micro-net certified cover theorem: combines attention
sub-block drift `Δ_attn` propagated through a `L_mlp`-Lipschitz `SwiGLU` block with MLP
decompilation drift `Δ_mlp` and readout quantization drift `Δ_head`. -/
theorem whole_block_decompiled_micronet_isCertifiedCover
    {E₀ E_mid E_out Y I : Type*}
    [NormedAddCommGroup E₀] [NormedAddCommGroup E_mid] [NormedAddCommGroup E_out]
    [Fintype Y] [DecidableEq Y]
    {A_full A_micro : E₀ → E_mid} {M_full M_micro : E_mid → E_out}
    {s_head s_fl : Y → E_out → ℝ}
    {C : BallCover E₀ Y I} {S : Finset I} (hS : S.Nonempty)
    (hy : ∀ y : Y, (Finset.univ.erase y).Nonempty)
    {L_attn L_mlp L_head Δ_attn Δ_mlp Δ_head : ℝ}
    (hLa : 0 ≤ L_attn) (hLm : 0 ≤ L_mlp) (hLh : 0 ≤ L_head)
    (hLip_A : ∀ x₁ x₂ : E₀, ‖A_full x₁ - A_full x₂‖ ≤ L_attn * ‖x₁ - x₂‖)
    (hLip_M : ∀ z₁ z₂ : E_mid, ‖M_full z₁ - M_full z₂‖ ≤ L_mlp * ‖z₁ - z₂‖)
    (hLip_head : ∀ c : Y, ∀ u₁ u₂ : E_out, |s_head c u₁ - s_head c u₂| ≤ L_head * ‖u₁ - u₂‖)
    (herr_A : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      ‖A_micro x - A_full x‖ ≤ Δ_attn)
    (herr_M : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      ‖M_micro (A_micro x) - M_full (A_micro x)‖ ≤ Δ_mlp)
    (herr_head : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ∀ c : Y,
      |s_fl c (M_micro (A_micro x)) - s_head c (M_micro (A_micro x))| ≤ Δ_head)
    (hbudget : L_head * (L_mlp * Δ_attn + Δ_mlp) + Δ_head <
      coverStabilityRadius
        (fun j => winnerMargin (fun c x => s_head c (M_full (A_full x))) (C.label j) (hy (C.label j)))
        (2 * (L_head * (L_mlp * L_attn))) C S hS / 2) :
    IsCertifiedCover (fun c z => s_fl c (M_micro (A_micro z))) C S := by
  have hLip_pipe : ∀ x₁ x₂ : E₀,
      ‖M_full (A_full x₁) - M_full (A_full x₂)‖ ≤ (L_mlp * L_attn) * ‖x₁ - x₂‖ :=
    fun x₁ x₂ => by
      calc ‖M_full (A_full x₁) - M_full (A_full x₂)‖
          ≤ L_mlp * ‖A_full x₁ - A_full x₂‖ := hLip_M (A_full x₁) (A_full x₂)
        _ ≤ L_mlp * (L_attn * ‖x₁ - x₂‖) :=
            mul_le_mul_of_nonneg_left (hLip_A x₁ x₂) hLm
        _ = (L_mlp * L_attn) * ‖x₁ - x₂‖ := by ring
  have herr_pipe : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      ‖M_micro (A_micro x) - M_full (A_full x)‖ ≤ L_mlp * Δ_attn + Δ_mlp :=
    fun i hi x hx => by
      have hsplit : M_micro (A_micro x) - M_full (A_full x) =
          (M_micro (A_micro x) - M_full (A_micro x)) +
            (M_full (A_micro x) - M_full (A_full x)) := by abel
      rw [hsplit]
      have h1 := norm_add_le (M_micro (A_micro x) - M_full (A_micro x))
        (M_full (A_micro x) - M_full (A_full x))
      have h2 := herr_M i hi x hx
      have h3 : ‖M_full (A_micro x) - M_full (A_full x)‖ ≤ L_mlp * Δ_attn :=
        le_trans (hLip_M (A_micro x) (A_full x))
          (mul_le_mul_of_nonneg_left (herr_A i hi x hx) hLm)
      linarith
  exact multistage_pipeline_cover_strictWinner hS hy (mul_nonneg hLm hLa) hLh hLip_pipe hLip_head
    herr_pipe herr_head hbudget

/-- Whole-block `GQA + SwiGLU` decompiled micro-net exact Betti-spectrum preservation. -/
theorem whole_block_decompiled_micronet_betti_eq
    {E₀ E_mid E_out Y I : Type*}
    [NormedAddCommGroup E₀] [NormedAddCommGroup E_mid] [NormedAddCommGroup E_out]
    [Fintype Y] [DecidableEq Y] [Fintype I] [LinearOrder I]
    {A_full A_micro : E₀ → E_mid} {M_full M_micro : E_mid → E_out}
    {s_head s_fl : Y → E_out → ℝ}
    {C : BallCover E₀ Y I} {S : Finset I} (hS : S.Nonempty)
    (hy : ∀ y : Y, (Finset.univ.erase y).Nonempty)
    {L_attn L_mlp L_head Δ_attn Δ_mlp Δ_head : ℝ}
    (hLa : 0 ≤ L_attn) (hLm : 0 ≤ L_mlp) (hLh : 0 ≤ L_head)
    (hLip_A : ∀ x₁ x₂ : E₀, ‖A_full x₁ - A_full x₂‖ ≤ L_attn * ‖x₁ - x₂‖)
    (hLip_M : ∀ z₁ z₂ : E_mid, ‖M_full z₁ - M_full z₂‖ ≤ L_mlp * ‖z₁ - z₂‖)
    (hLip_head : ∀ c : Y, ∀ u₁ u₂ : E_out, |s_head c u₁ - s_head c u₂| ≤ L_head * ‖u₁ - u₂‖)
    (herr_A : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      ‖A_micro x - A_full x‖ ≤ Δ_attn)
    (herr_M : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      ‖M_micro (A_micro x) - M_full (A_micro x)‖ ≤ Δ_mlp)
    (herr_head : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ∀ c : Y,
      |s_fl c (M_micro (A_micro x)) - s_head c (M_micro (A_micro x))| ≤ Δ_head)
    (hbudget : L_head * (L_mlp * Δ_attn + Δ_mlp) + Δ_head <
      coverStabilityRadius
        (fun j => winnerMargin (fun c x => s_head c (M_full (A_full x))) (C.label j) (hy (C.label j)))
        (2 * (L_head * (L_mlp * L_attn))) C S hS / 2)
    (hcert_full : IsCertifiedCover (fun c z => s_head c (M_full (A_full z))) C S) :
    let U_full : {i // i ∈ S} → Set E₀ := fun i =>
      Metric.closedBall (C.center i.1) (C.radius i.1) ∩
        {x | IsStrictWinner (fun c z => s_head c (M_full (A_full z))) (C.label i.1) x}
    let U_micro : {i // i ∈ S} → Set E₀ := fun i =>
      Metric.closedBall (C.center i.1) (C.radius i.1) ∩
        {x | IsStrictWinner (fun c z => s_fl c (M_micro (A_micro z))) (C.label i.1) x}
    ∀ k : ℕ,
      simplicialBetti (nerve_isSimplicialComplex U_micro) k =
        simplicialBetti (nerve_isSimplicialComplex U_full) k := by
  intro U_full U_micro
  have hcert_micro :=
    whole_block_decompiled_micronet_isCertifiedCover hS hy hLa hLm hLh hLip_A hLip_M hLip_head
      herr_A herr_M herr_head hbudget
  have hU_eq : U_micro = U_full := by
    funext i
    ext x
    constructor
    · intro ⟨hx, _⟩; exact ⟨hx, hcert_full i.1 i.2 x hx⟩
    · intro ⟨hx, _⟩; exact ⟨hx, hcert_micro i.1 i.2 x hx⟩
  refine nerve_identical_betti_eq (nerve_isSimplicialComplex U_micro)
    (nerve_isSimplicialComplex U_full) ?_
  rw [hU_eq]

end WholeBlockGQASwiGLU

/-! ## Part III: Directional Affine Tubes, Low-Rank Jacobian Folding, Path-Cover Gluing &
Full-Depth Vocabulary Pullback -/

section DirectionalAffineTubesAndPullback

/-- Sequential linear operator composition `J_{K-1} ∘ ⋯ ∘ J_0`. -/
def linearChainComp {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] :
    ∀ {K : ℕ}, (Fin K → (E →ₗ[ℝ] E)) → (E →ₗ[ℝ] E)
  | 0, _ => LinearMap.id
  | K + 1, J =>
      (J (Fin.last K)).comp (linearChainComp (fun i : Fin K => J i.castSucc))

/-- Sequential evaluation of a `K`-stage affine-plus-remainder tube: if each stage `g_k` splits
at anchor `c_k` as `g_k(x) - g_k(c_k) = J_k (x - c_k) + rem_k(x)` with `‖rem_k(x)‖ ≤ ρ_k`, and
each compiled stage satisfies `‖g_hat_k(x) - g_k(x)‖ ≤ η_k`, then end-to-end deviation from the
exact composed linearization `linearChainComp J (x₀ - c₀)` is bounded by the exact suffix-weighted
nonlinear + approximation remainder. -/
theorem directional_affine_tube_pert_decomposition
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] :
    ∀ {K : ℕ} (g g_hat : Fin K → E → E) (J : Fin K → E →ₗ[ℝ] E)
      (c : Fin (K + 1) → E) (R : Fin (K + 1) → ℝ)
      (L_J ρ η : Fin K → ℝ),
      0 ≤ R 0 →
      (∀ k : Fin K, 0 ≤ L_J k) →
      (∀ k : Fin K, 0 ≤ ρ k) →
      (∀ k : Fin K, 0 ≤ η k) →
      (∀ k : Fin K, c k.succ = g k (c k.castSucc)) →
      (∀ k : Fin K, R k.succ = L_J k * R k.castSucc + ρ k + η k) →
      (∀ k : Fin K, ∀ v : E, ‖J k v‖ ≤ L_J k * ‖v‖) →
      (∀ k : Fin K, ∀ x ∈ Metric.closedBall (c k.castSucc) (R k.castSucc),
        ‖(g k x - g k (c k.castSucc)) - J k (x - c k.castSucc)‖ ≤ ρ k) →
      (∀ k : Fin K, ∀ x ∈ Metric.closedBall (c k.castSucc) (R k.castSucc),
        ‖g_hat k x - g k x‖ ≤ η k) →
      ∀ {x₀ : E}, x₀ ∈ Metric.closedBall (c 0) (R 0) →
        stageChainEval g_hat x₀ ∈ Metric.closedBall (c (Fin.last K)) (R (Fin.last K)) ∧
        ‖(stageChainEval g_hat x₀ - c (Fin.last K)) - linearChainComp J (x₀ - c 0)‖ ≤
          ∑ k : Fin K,
            (ρ k + η k) * ∏ j ∈ Finset.univ.filter (fun j : Fin K => k < j), L_J j
  | 0, _, _, _, c, R, _, _, _, _, _, _, _, _, _, _, _, _, x₀, hx₀ => by
      refine ⟨hx₀, ?_⟩
      simp [stageChainEval, linearChainComp]
  | K + 1, g, g_hat, J, c, R, L_J, ρ, η, hR0, hLJ, hρ, hη, hc, hR, hJop, hrem, herr, x₀, hx₀ => by
      let g' : Fin K → E → E := fun i => g i.castSucc
      let gh' : Fin K → E → E := fun i => g_hat i.castSucc
      let J' : Fin K → E →ₗ[ℝ] E := fun i => J i.castSucc
      let c' : Fin (K + 1) → E := fun i => c i.castSucc
      let R' : Fin (K + 1) → ℝ := fun i => R i.castSucc
      let LJ' : Fin K → ℝ := fun i => L_J i.castSucc
      let ρ' : Fin K → ℝ := fun i => ρ i.castSucc
      let η' : Fin K → ℝ := fun i => η i.castSucc
      have hc' : ∀ i : Fin K, c' i.succ = g' i (c' i.castSucc) := fun i => by
        dsimp only [c', g']; rw [Fin.castSucc_succ]; exact hc i.castSucc
      have hR' : ∀ i : Fin K, R' i.succ = LJ' i * R' i.castSucc + ρ' i + η' i := fun i => by
        dsimp only [R', LJ', ρ', η']; rw [Fin.castSucc_succ]; exact hR i.castSucc
      have ih := directional_affine_tube_pert_decomposition g' gh' J' c' R' LJ' ρ' η'
        hR0 (fun i => hLJ i.castSucc) (fun i => hρ i.castSucc) (fun i => hη i.castSucc)
        hc' hR' (fun i => hJop i.castSucc) (fun i => hrem i.castSucc) (fun i => herr i.castSucc)
        hx₀
      have hprev_mem : stageChainEval gh' x₀ ∈
          Metric.closedBall (c (Fin.last K).castSucc) (R (Fin.last K).castSucc) := ih.1
      have hprev_norm : ‖stageChainEval gh' x₀ - c (Fin.last K).castSucc‖ ≤
          R (Fin.last K).castSucc := by
        simpa only [Metric.mem_closedBall, dist_eq_norm] using hprev_mem
      have hlast_c : c (Fin.last (K + 1)) = g (Fin.last K) (c (Fin.last K).castSucc) := by
        rw [← Fin.succ_last K]; exact hc (Fin.last K)
      have hlast_R : R (Fin.last (K + 1)) =
          L_J (Fin.last K) * R (Fin.last K).castSucc + ρ (Fin.last K) + η (Fin.last K) := by
        rw [← Fin.succ_last K]; exact hR (Fin.last K)
      have hstep_rem := hrem (Fin.last K) (stageChainEval gh' x₀) hprev_mem
      have hstep_err := herr (Fin.last K) (stageChainEval gh' x₀) hprev_mem
      have hmem_next : stageChainEval g_hat x₀ ∈
          Metric.closedBall (c (Fin.last (K + 1))) (R (Fin.last (K + 1))) := by
        rw [Metric.mem_closedBall, dist_eq_norm, stageChainEval, hlast_c, hlast_R]
        set z := stageChainEval gh' x₀
        set cK := c (Fin.last K).castSucc
        have hsplit : g_hat (Fin.last K) z - g (Fin.last K) cK =
            (g_hat (Fin.last K) z - g (Fin.last K) z) +
              (((g (Fin.last K) z - g (Fin.last K) cK) - J (Fin.last K) (z - cK)) +
                J (Fin.last K) (z - cK)) := by abel
        rw [hsplit]
        have h1 := norm_add_le (g_hat (Fin.last K) z - g (Fin.last K) z)
          (((g (Fin.last K) z - g (Fin.last K) cK) - J (Fin.last K) (z - cK)) +
            J (Fin.last K) (z - cK))
        have h2 := norm_add_le ((g (Fin.last K) z - g (Fin.last K) cK) - J (Fin.last K) (z - cK))
          (J (Fin.last K) (z - cK))
        have h3 : ‖J (Fin.last K) (z - cK)‖ ≤ L_J (Fin.last K) * R (Fin.last K).castSucc :=
          le_trans (hJop (Fin.last K) (z - cK))
            (mul_le_mul_of_nonneg_left hprev_norm (hLJ (Fin.last K)))
        linarith
      refine ⟨hmem_next, ?_⟩
      rw [stageChainEval, hlast_c, linearChainComp, LinearMap.comp_apply]
      set z := stageChainEval gh' x₀
      set cK := c (Fin.last K).castSucc
      set linPrev := linearChainComp J' (x₀ - c 0)
      have hsplit : (g_hat (Fin.last K) z - g (Fin.last K) cK) - J (Fin.last K) linPrev =
          (g_hat (Fin.last K) z - g (Fin.last K) z) +
            (((g (Fin.last K) z - g (Fin.last K) cK) - J (Fin.last K) (z - cK)) +
              J (Fin.last K) ((z - cK) - linPrev)) := by
        rw [map_sub, map_sub, map_sub]
        abel
      rw [hsplit]
      have h1 := norm_add_le (g_hat (Fin.last K) z - g (Fin.last K) z)
        (((g (Fin.last K) z - g (Fin.last K) cK) - J (Fin.last K) (z - cK)) +
          J (Fin.last K) ((z - cK) - linPrev))
      have h2 := norm_add_le ((g (Fin.last K) z - g (Fin.last K) cK) - J (Fin.last K) (z - cK))
        (J (Fin.last K) ((z - cK) - linPrev))
      have h3 : ‖J (Fin.last K) ((z - cK) - linPrev)‖ ≤
          L_J (Fin.last K) *
            ∑ k : Fin K,
              (ρ' k + η' k) * ∏ j ∈ Finset.univ.filter (fun j : Fin K => k < j), LJ' j :=
        le_trans (hJop (Fin.last K) _) (mul_le_mul_of_nonneg_left ih.2 (hLJ (Fin.last K)))
      have hsum_eq :
          (∑ k : Fin (K + 1),
            (ρ k + η k) * ∏ j ∈ Finset.univ.filter (fun j : Fin (K + 1) => k < j), L_J j) =
            (ρ (Fin.last K) + η (Fin.last K)) +
              L_J (Fin.last K) *
                ∑ k : Fin K,
                  (ρ' k + η' k) * ∏ j ∈ Finset.univ.filter (fun j : Fin K => k < j), LJ' j := by
        rw [Fin.sum_univ_castSucc]
        have hlast_empty :
            Finset.univ.filter (fun j : Fin (K + 1) => Fin.last K < j) = ∅ := by
          ext j
          simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.notMem_empty, iff_false]
          exact not_lt.mpr (Fin.le_last j)
        rw [hlast_empty, Finset.prod_empty, mul_one, add_comm, Finset.mul_sum]
        congr 1
        refine Finset.sum_congr rfl fun k _ => ?_
        have hfilt :
            Finset.univ.filter (fun j : Fin (K + 1) => k.castSucc < j) =
              insert (Fin.last K)
                ((Finset.univ.filter (fun j : Fin K => k < j)).map Fin.castSuccEmb) := by
          ext j
          simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_insert,
            Finset.mem_map, Fin.castSuccEmb_apply]
          refine Fin.lastCases ?_ (fun m => ?_) j
          · simp [Fin.castSucc_lt_last]
          · simp [Fin.castSucc_ne_last]
        rw [hfilt, Finset.prod_insert (by simp [Fin.castSucc_ne_last]), Finset.prod_map]
        simp only [Fin.castSuccEmb_apply]
        dsimp only [ρ', η', LJ']
        ring
      rw [hsum_eq]
      linarith

/-- Directional vs. scalar Lipschitz tube strict separation witness: for an `M`-fold rotation /
shear diagonal stack `J = diag(2, 0)` on `ℝ²` (`‖J‖_op = 2`), the scalar worst-case tube grows
exponentially as `2^K * r₀`, whereas along the null direction `e₂ = (0, 1)` the composed
directional Jacobian norm is `0` for every depth `K ≥ 1`. -/
theorem directional_vs_scalar_tube_separation_witness (K : ℕ) (hK : 1 ≤ K) (r₀ : ℝ) (hr₀ : 0 < r₀) :
    let J : (ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ) :=
      { toFun := fun p => (2 * p.1, 0)
        map_add' := fun p q => by ext <;> simp [mul_add]
        map_smul' := fun c p => by ext <;> simp [mul_left_comm] }
    ‖linearChainComp (fun _ : Fin K => J) ((0 : ℝ), r₀)‖ = 0 ∧
      0 < (2 : ℝ) ^ K * r₀ := by
  intro J
  have hzero : ∀ {m : ℕ}, 1 ≤ m → linearChainComp (fun _ : Fin m => J) ((0 : ℝ), r₀) = (0, 0) := by
    intro m hm
    induction m with
    | zero => omega
    | succ k ih =>
        cases k with
        | zero =>
            simp [linearChainComp, J]
        | succ k' =>
            rw [linearChainComp, LinearMap.comp_apply, ih (by omega)]
            simp [J]
  refine ⟨?_, mul_pos (pow_pos (by norm_num) K) hr₀⟩
  rw [hzero hK]
  simp

/-- Directional pullback strict-winner margin ball: if every class logit approximates the affine
expansion `s c c₀ + ⟨g_c, x - c₀⟩` within `δ_nl`, and at `c₀` the winning class `y` beats every
`y' ≠ y` by strictly more than `‖g_y - g_y'‖ * r₀ + 2 * δ_nl`, then `y` is the strict winner
across the entire ball `closedBall c₀ r₀`. -/
theorem directional_pullback_margin_ball_strictWinner
    {E Y : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {s : Y → E → ℝ} {g : Y → E} {c₀ : E} {r₀ δ_nl : ℝ} {y : Y}
    (happrox : ∀ c : Y, ∀ x ∈ Metric.closedBall c₀ r₀,
      |s c x - (s c c₀ + inner ℝ (g c) (x - c₀))| ≤ δ_nl)
    (hmargin : ∀ y' : Y, y' ≠ y →
      ‖g y - g y'‖ * r₀ + 2 * δ_nl < s y c₀ - s y' c₀) :
    ∀ x ∈ Metric.closedBall c₀ r₀, IsStrictWinner s y x := by
  intro x hx y' hy'
  have hdist : ‖x - c₀‖ ≤ r₀ := by
    simpa only [Metric.mem_closedBall, dist_eq_norm] using hx
  have h1 := (abs_le.mp (happrox y x hx)).1
  have h2 := (abs_le.mp (happrox y' x hx)).2
  have hcs : |inner ℝ (g y - g y') (x - c₀)| ≤ ‖g y - g y'‖ * r₀ :=
    le_trans (abs_real_inner_le_norm (g y - g y') (x - c₀))
      (mul_le_mul_of_nonneg_left hdist (norm_nonneg _))
  have hlin : inner ℝ (g y) (x - c₀) - inner ℝ (g y') (x - c₀) =
      inner ℝ (g y - g y') (x - c₀) := by
    rw [inner_sub_left]
  have hcs_lo := (abs_le.mp hcs).1
  have hm := hmargin y' hy'
  linarith

/-- Multi-block directional affine-tube certified cover and nerve Betti-spectrum preservation. -/
theorem multiblock_directional_cover_isCertifiedCover_and_betti_eq
    {E Y I : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [Fintype I] [LinearOrder I]
    {s_full s_comp : Y → E → ℝ} {g : I → Y → E} {δ_nl : I → ℝ}
    {C : BallCover E Y I} {S : Finset I}
    (happrox_full : ∀ i ∈ S, ∀ c : Y, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      |s_full c x - (s_full c (C.center i) + inner ℝ (g i c) (x - C.center i))| ≤ δ_nl i)
    (happrox_comp : ∀ i ∈ S, ∀ c : Y, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      |s_comp c x - (s_full c (C.center i) + inner ℝ (g i c) (x - C.center i))| ≤ δ_nl i)
    (hmargin : ∀ i ∈ S, ∀ y' : Y, y' ≠ C.label i →
      ‖g i (C.label i) - g i y'‖ * C.radius i + 2 * δ_nl i <
        s_full (C.label i) (C.center i) - s_full y' (C.center i)) :
    IsCertifiedCover s_full C S ∧
      IsCertifiedCover s_comp C S ∧
      let U_full : {i // i ∈ S} → Set E := fun i =>
        Metric.closedBall (C.center i.1) (C.radius i.1) ∩
          {x | IsStrictWinner s_full (C.label i.1) x}
      let U_comp : {i // i ∈ S} → Set E := fun i =>
        Metric.closedBall (C.center i.1) (C.radius i.1) ∩
          {x | IsStrictWinner s_comp (C.label i.1) x}
      ∀ k : ℕ,
        simplicialBetti (nerve_isSimplicialComplex U_comp) k =
          simplicialBetti (nerve_isSimplicialComplex U_full) k := by
  have hcert_full : IsCertifiedCover s_full C S := fun i hi x hx =>
    directional_pullback_margin_ball_strictWinner (happrox_full i hi) (hmargin i hi) x hx
  have hcert_comp : IsCertifiedCover s_comp C S := fun i hi x hx => by
    -- Reuse the same proof directly against `s_full c (C.center i)`.
    intro y' hy'
    have hdist : ‖x - C.center i‖ ≤ C.radius i := by
      simpa only [Metric.mem_closedBall, dist_eq_norm] using hx
    have h1 := (abs_le.mp (happrox_comp i hi (C.label i) x hx)).1
    have h2 := (abs_le.mp (happrox_comp i hi y' x hx)).2
    have hcs : |inner ℝ (g i (C.label i) - g i y') (x - C.center i)| ≤
        ‖g i (C.label i) - g i y'‖ * C.radius i :=
      le_trans (abs_real_inner_le_norm _ _)
        (mul_le_mul_of_nonneg_left hdist (norm_nonneg _))
    have hlin : inner ℝ (g i (C.label i)) (x - C.center i) -
        inner ℝ (g i y') (x - C.center i) =
        inner ℝ (g i (C.label i) - g i y') (x - C.center i) := by
      rw [inner_sub_left]
    have hcs_lo := (abs_le.mp hcs).1
    have hm := hmargin i hi y' hy'
    linarith
  refine ⟨hcert_full, hcert_comp, ?_⟩
  intro U_full U_comp
  have hU_eq : U_comp = U_full := by
    funext i
    ext x
    constructor
    · intro ⟨hx, _⟩; exact ⟨hx, hcert_full i.1 i.2 x hx⟩
    · intro ⟨hx, _⟩; exact ⟨hx, hcert_comp i.1 i.2 x hx⟩
  refine nerve_identical_betti_eq (nerve_isSimplicialComplex U_comp)
    (nerve_isSimplicialComplex U_full) ?_
  rw [hU_eq]

private lemma orth_proj_mem_span_eq {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {r : ℕ} (q : Fin r → E) (horth : Orthonormal ℝ q) (α : Fin r → ℝ) :
    (∑ j : Fin r, inner ℝ (q j) (∑ s : Fin r, α s • q s) • q j) =
      ∑ j : Fin r, α j • q j := by
  have hite := orthonormal_iff_ite.mp horth
  refine Finset.sum_congr rfl fun j _ => ?_
  have hcoeff : inner ℝ (q j) (∑ s : Fin r, α s • q s) = α j := by
    rw [inner_sum]
    have hterm : ∀ s : Fin r, inner ℝ (q j) (α s • q s) = if j = s then α s else 0 := fun s => by
      rw [real_inner_smul_right, hite j s]
      split_ifs <;> ring
    simp_rw [hterm]
    simp
  rw [hcoeff]

/-- Exact zero orthogonal residual at an anchor-contained center `c₀ ∈ span(q)`. -/
theorem anchor_subspace_orth_residual_at_center_zero
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {r : ℕ} (q : Fin r → E) (horth : Orthonormal ℝ q)
    (α : Fin r → ℝ) (c₀ : E) (hc₀ : c₀ = ∑ j : Fin r, α j • q j) :
    ‖c₀ - ∑ j : Fin r, inner ℝ (q j) c₀ • q j‖ = 0 := by
  subst hc₀
  rw [orth_proj_mem_span_eq q horth α, sub_self, norm_zero]

/-- Anchor-contained subspace orthogonal residual contraction: whenever `c₀ ∈ span(q)`, every
`x ∈ closedBall c₀ r₀` satisfies `‖x - Π_q x‖ ≤ r₀`. -/
theorem anchor_subspace_orth_residual_le_radius
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {r : ℕ} (q : Fin r → E) (horth : Orthonormal ℝ q)
    (α : Fin r → ℝ) (c₀ x : E) (r₀ : ℝ) (hr₀ : 0 ≤ r₀)
    (hc₀ : c₀ = ∑ j : Fin r, α j • q j)
    (hx : x ∈ Metric.closedBall c₀ r₀) :
    ‖x - ∑ j : Fin r, inner ℝ (q j) x • q j‖ ≤ r₀ := by
  set d : E := x - c₀
  have hd_norm : ‖d‖ ≤ r₀ := by
    simpa only [Metric.mem_closedBall, dist_eq_norm, d] using hx
  have hc₀_proj : (∑ j : Fin r, inner ℝ (q j) c₀ • q j) = c₀ := by
    rw [hc₀]
    exact orth_proj_mem_span_eq q horth α
  have hres_eq : x - ∑ j : Fin r, inner ℝ (q j) x • q j =
      d - ∑ j : Fin r, inner ℝ (q j) d • q j := by
    have hx_split : x = d + c₀ := by dsimp only [d]; abel
    conv_lhs => rw [hx_split]
    have hsum_add : (∑ j : Fin r, inner ℝ (q j) (d + c₀) • q j) =
        (∑ j : Fin r, inner ℝ (q j) d • q j) + (∑ j : Fin r, inner ℝ (q j) c₀ • q j) := by
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun j _ => by
        rw [inner_add_right, add_smul]
    rw [hsum_add, hc₀_proj]
    abel
  rw [hres_eq]
  have hpyth := pythagorean_subspace_complement_norm_exact q horth d
  have hproj_nn : 0 ≤ ∑ j : Fin r, (inner ℝ (q j) d) ^ 2 :=
    Finset.sum_nonneg fun _ _ => sq_nonneg _
  have hsq_le : ‖d - ∑ j : Fin r, inner ℝ (q j) d • q j‖ ^ 2 ≤ r₀ ^ 2 := by
    have hd_sq : ‖d‖ ^ 2 ≤ r₀ ^ 2 := pow_le_pow_left₀ (norm_nonneg d) hd_norm 2
    linarith
  have hrt := Real.sqrt_le_sqrt hsq_le
  rwa [Real.sqrt_sq (norm_nonneg _), Real.sqrt_sq hr₀] at hrt

/-- Low-rank Jacobian folded-stage discrepancy bound: replacing a stage Jacobian `J` by a
rank-`r` factor `J_r` plus center anchor `g(c₀)` incurs discrepancy at most
`ρ_nl + σ_tail * r₀` across `closedBall c₀ r₀`. -/
theorem low_rank_jacobian_folded_stage_discrepancy_bound
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (g : E → E) (J J_r : E →ₗ[ℝ] E) (c₀ x : E) (r₀ ρ_nl σ_tail : ℝ)
    (hσ : 0 ≤ σ_tail)
    (hx : x ∈ Metric.closedBall c₀ r₀)
    (hrem : ‖(g x - g c₀) - J (x - c₀)‖ ≤ ρ_nl)
    (htail : ∀ v : E, ‖(J - J_r) v‖ ≤ σ_tail * ‖v‖) :
    ‖g x - (g c₀ + J_r (x - c₀))‖ ≤ ρ_nl + σ_tail * r₀ := by
  have hdist : ‖x - c₀‖ ≤ r₀ := by
    simpa only [Metric.mem_closedBall, dist_eq_norm] using hx
  have hsplit : g x - (g c₀ + J_r (x - c₀)) =
      ((g x - g c₀) - J (x - c₀)) + (J - J_r) (x - c₀) := by
    simp only [LinearMap.sub_apply]
    abel
  rw [hsplit]
  have h1 := norm_add_le ((g x - g c₀) - J (x - c₀)) ((J - J_r) (x - c₀))
  have h2 : ‖(J - J_r) (x - c₀)‖ ≤ σ_tail * r₀ :=
    le_trans (htail (x - c₀)) (mul_le_mul_of_nonneg_left hdist hσ)
  linarith

/-- Subspace-split directional curvature bound: decomposing displacement `d = d_∥ + d_⊥` into a
tangent subspace and its orthogonal complement separates curvature into
`C_∥ ‖d_∥‖² + C_cross ‖d_∥‖ ‖d_⊥‖ + C_⊥ ‖d_⊥‖²`. -/
theorem subspace_split_directional_curvature_bound
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {r : ℕ} (q : Fin r → E) (horth : Orthonormal ℝ q)
    (c₀ x : E) (r₀ ρ_par ρ_perp C_par C_cross C_perp : ℝ)
    (hCp : 0 ≤ C_par) (hCc : 0 ≤ C_cross) (hCo : 0 ≤ C_perp)
    (hpar : ‖∑ j : Fin r, inner ℝ (q j) (x - c₀) • q j‖ ≤ ρ_par)
    (hperp : ‖(x - c₀) - ∑ j : Fin r, inner ℝ (q j) (x - c₀) • q j‖ ≤ ρ_perp)
    (hr_sq : ‖x - c₀‖ ≤ r₀)
    (hquad : ∀ d_par d_perp : E,
      (C_par * ‖d_par‖ ^ 2 + C_cross * ‖d_par‖ * ‖d_perp‖ + C_perp * ‖d_perp‖ ^ 2) ≥ 0) :
    let d := x - c₀
    let d_par := ∑ j : Fin r, inner ℝ (q j) d • q j
    let d_perp := d - d_par
    C_par * ‖d_par‖ ^ 2 + C_cross * ‖d_par‖ * ‖d_perp‖ + C_perp * ‖d_perp‖ ^ 2 ≤
      C_par * ρ_par ^ 2 + C_cross * ρ_par * ρ_perp + C_perp * ρ_perp ^ 2 ∧
      ‖d_par‖ ^ 2 + ‖d_perp‖ ^ 2 ≤ r₀ ^ 2 := by
  intro d d_par d_perp
  have h1 : ‖d_par‖ ^ 2 ≤ ρ_par ^ 2 := pow_le_pow_left₀ (norm_nonneg d_par) hpar 2
  have h2 : ‖d_perp‖ ^ 2 ≤ ρ_perp ^ 2 := pow_le_pow_left₀ (norm_nonneg d_perp) hperp 2
  have h3 : ‖d_par‖ * ‖d_perp‖ ≤ ρ_par * ρ_perp :=
    mul_le_mul hpar hperp (norm_nonneg d_perp) (le_trans (norm_nonneg d_par) hpar)
  have hite := orthonormal_iff_ite.mp horth
  have hpar_sq : ‖d_par‖ ^ 2 = ∑ j : Fin r, (inner ℝ (q j) d) ^ 2 := by
    rw [← real_inner_self_eq_norm_sq]
    dsimp only [d_par]
    rw [sum_inner]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [inner_sum]
    have hterm : ∀ s : Fin r,
        inner ℝ (inner ℝ (q j) d • q j) (inner ℝ (q s) d • q s) =
          if j = s then (inner ℝ (q j) d) ^ 2 else 0 := fun s => by
      rw [real_inner_smul_left, real_inner_smul_right, hite j s]
      split_ifs with h
      · subst h; ring
      · ring
    simp_rw [hterm]
    simp
  have hpyth := pythagorean_subspace_complement_norm_exact q horth d
  have _ := hquad d_par d_perp
  refine ⟨?_, ?_⟩
  · have ha : C_par * ‖d_par‖ ^ 2 ≤ C_par * ρ_par ^ 2 := mul_le_mul_of_nonneg_left h1 hCp
    have hb : C_cross * ‖d_par‖ * ‖d_perp‖ ≤ C_cross * ρ_par * ρ_perp := by
      have := mul_le_mul_of_nonneg_left h3 hCc
      linarith
    have hc : C_perp * ‖d_perp‖ ^ 2 ≤ C_perp * ρ_perp ^ 2 := mul_le_mul_of_nonneg_left h2 hCo
    linarith
  · have hd_sq : ‖d‖ ^ 2 ≤ r₀ ^ 2 := pow_le_pow_left₀ (norm_nonneg d) hr_sq 2
    rw [hpar_sq]
    linarith

/-- Uniform segment-grid ball cover and adjacent nerve overlap: covering the segment
`[x₀, x₁]` by `N + 1` evenly spaced balls of radius `r ≥ ‖x₁ - x₀‖ / (2 N)` covers every point
`(1 - t) x₀ + t x₁` (`t ∈ [0, 1]`) and guarantees nonempty pairwise intersection between every
adjacent pair `(k, k + 1)`. -/
theorem segment_grid_ball_cover_and_adjacent_nerve_overlap
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (x₀ x₁ : E) (N : ℕ) (hN : 0 < N) (r : ℝ)
    (hr : ‖x₁ - x₀‖ / (2 * (N : ℝ)) ≤ r) :
    let grid : Fin (N + 1) → E := fun k =>
      x₀ + ((k.1 : ℝ) / (N : ℝ)) • (x₁ - x₀)
    (∀ t : ℝ, 0 ≤ t → t ≤ 1 →
      ∃ k : Fin (N + 1), x₀ + t • (x₁ - x₀) ∈ Metric.closedBall (grid k) r) ∧
    (∀ k : Fin N,
      (Metric.closedBall (grid k.castSucc) r ∩
        Metric.closedBall (grid k.succ) r).Nonempty) := by
  intro grid
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN
  have h2N_pos : (0 : ℝ) < 2 * (N : ℝ) := by linarith
  constructor
  · intro t ht0 ht1
    -- Choose `k = Nat.floor (t * N + 1 / 2)` capped at `N`.
    let m : ℕ := min N (Nat.floor (t * (N : ℝ) + 1 / 2))
    have hm_le : m ≤ N := Nat.min_le_left N _
    refine ⟨⟨m, Nat.lt_succ_of_le hm_le⟩, ?_⟩
    rw [Metric.mem_closedBall, dist_eq_norm]
    dsimp only [grid]
    have hsub : (x₀ + t • (x₁ - x₀)) - (x₀ + ((m : ℝ) / (N : ℝ)) • (x₁ - x₀)) =
        (t - (m : ℝ) / (N : ℝ)) • (x₁ - x₀) := by
      rw [add_sub_add_left_eq_sub, ← sub_smul]
    rw [hsub, norm_smul, Real.norm_eq_abs]
    have habs_diff : |t - (m : ℝ) / (N : ℝ)| ≤ 1 / (2 * (N : ℝ)) := by
      have hfloor_nn : 0 ≤ t * (N : ℝ) + 1 / 2 := by nlinarith
      have hfl_le : (Nat.floor (t * (N : ℝ) + 1 / 2) : ℝ) ≤ t * (N : ℝ) + 1 / 2 :=
        Nat.floor_le hfloor_nn
      have hlt_fl : t * (N : ℝ) + 1 / 2 < (Nat.floor (t * (N : ℝ) + 1 / 2) : ℝ) + 1 :=
        Nat.lt_floor_add_one _
      have hm_bounds : |(m : ℝ) - t * (N : ℝ)| ≤ 1 / 2 := by
        dsimp only [m]
        rcases le_total N (Nat.floor (t * (N : ℝ) + 1 / 2)) with hge | hle
        · rw [Nat.min_eq_left hge]
          have hN_le : (N : ℝ) ≤ (Nat.floor (t * (N : ℝ) + 1 / 2) : ℝ) := Nat.cast_le.mpr hge
          have htN_le : t * (N : ℝ) ≤ (N : ℝ) := by nlinarith
          rw [abs_le]
          constructor <;> linarith
        · rw [Nat.min_eq_right hle, abs_le]
          constructor <;> linarith
      have hrew : t - (m : ℝ) / (N : ℝ) = -(((m : ℝ) - t * (N : ℝ)) / (N : ℝ)) := by
        field_simp [hN_pos.ne']
        ring
      rw [hrew, abs_neg, abs_div, abs_of_pos hN_pos, div_le_iff₀ hN_pos]
      have : 1 / (2 * (N : ℝ)) * (N : ℝ) = 1 / 2 := by field_simp [hN_pos.ne']
      linarith
    calc |t - (m : ℝ) / (N : ℝ)| * ‖x₁ - x₀‖
        ≤ (1 / (2 * (N : ℝ))) * ‖x₁ - x₀‖ :=
          mul_le_mul_of_nonneg_right habs_diff (norm_nonneg _)
      _ = ‖x₁ - x₀‖ / (2 * (N : ℝ)) := by ring
      _ ≤ r := hr
  · intro k
    -- Midpoint between `grid k.castSucc` and `grid k.succ`.
    let mid : E := x₀ + (((k.1 : ℝ) + 1 / 2) / (N : ℝ)) • (x₁ - x₀)
    refine ⟨mid, ?_, ?_⟩
    · rw [Metric.mem_closedBall, dist_eq_norm]
      dsimp only [mid, grid]
      simp only [Fin.val_castSucc]
      have hsub : (x₀ + (((k.1 : ℝ) + 1 / 2) / (N : ℝ)) • (x₁ - x₀)) -
          (x₀ + ((k.1 : ℝ) / (N : ℝ)) • (x₁ - x₀)) =
          (1 / (2 * (N : ℝ))) • (x₁ - x₀) := by
        rw [add_sub_add_left_eq_sub, ← sub_smul]
        congr 1
        field_simp [hN_pos.ne']
        ring
      rw [hsub, norm_smul, Real.norm_of_nonneg (div_nonneg (by norm_num) h2N_pos.le)]
      calc 1 / (2 * (N : ℝ)) * ‖x₁ - x₀‖ = ‖x₁ - x₀‖ / (2 * (N : ℝ)) := by ring
        _ ≤ r := hr
    · rw [Metric.mem_closedBall, dist_eq_norm]
      dsimp only [mid, grid]
      simp only [Fin.val_succ]
      have hsub : (x₀ + (((k.1 : ℝ) + 1 / 2) / (N : ℝ)) • (x₁ - x₀)) -
          (x₀ + ((((k.1 + 1 : ℕ) : ℝ)) / (N : ℝ)) • (x₁ - x₀)) =
          (-(1 / (2 * (N : ℝ)))) • (x₁ - x₀) := by
        rw [add_sub_add_left_eq_sub, ← sub_smul]
        congr 1
        push_cast
        field_simp [hN_pos.ne']
        ring
      rw [hsub, norm_smul, Real.norm_eq_abs, abs_neg,
        abs_of_nonneg (div_nonneg (by norm_num) h2N_pos.le)]
      calc 1 / (2 * (N : ℝ)) * ‖x₁ - x₀‖ = ‖x₁ - x₀‖ / (2 * (N : ℝ)) := by ring
        _ ≤ r := hr

/-- Glued tropical chart-cover uniform approximation: if a finite family of local affine charts
`ℓ_i` approximates a scalar function `f` within `ε` on each ball `B_i` and satisfies global
dominance `f x ≤ ℓ_i x + ε` across the whole cover union, then the tropical minimum
`min_{i ∈ S} ℓ_i(x)` approximates `f(x)` uniformly within `ε` across `⋃_{i ∈ S} B_i`. -/
theorem glued_tropical_chart_cover_uniform_approx
    {E I : Type*} [NormedAddCommGroup E]
    (f : E → ℝ) (ℓ : I → E → ℝ) (c : I → E) (r : I → ℝ)
    (S : Finset I) (hS : S.Nonempty) (ε : ℝ)
    (hlocal : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (c i) (r i), |ℓ i x - f x| ≤ ε)
    (hdom : ∀ j ∈ S, ∀ i ∈ S, ∀ x ∈ Metric.closedBall (c j) (r j), f x - ε ≤ ℓ i x) :
    ∀ j ∈ S, ∀ x ∈ Metric.closedBall (c j) (r j),
      |S.inf' hS (fun i => ℓ i x) - f x| ≤ ε := by
  intro j hj x hx
  rw [abs_le]
  constructor
  · have hge : f x - ε ≤ S.inf' hS (fun i => ℓ i x) :=
      (Finset.le_inf'_iff hS _).mpr fun i hi => hdom j hj i hi x hx
    linarith
  · have hle : S.inf' hS (fun i => ℓ i x) ≤ ℓ j x := Finset.inf'_le (f := fun i => ℓ i x) hj
    have hloc := (abs_le.mp (hlocal j hj x hx)).2
    linarith

/-- Compile any finite list of charts into a pure-`ReLU` `LatticeTree` realizing their minimum. -/
def minLatticeTree {E : Type*} : (f₀ : E → ℝ) → List (E → ℝ) → LatticeTree E
  | f₀, [] => .leaf f₀
  | f₀, f₁ :: fs => .minNode (.leaf f₀) (minLatticeTree f₁ fs)

theorem evalExactLattice_minLatticeTree_le {E : Type*} (f₀ : E → ℝ) (fs : List (E → ℝ)) (x : E) :
    evalExactLattice (minLatticeTree f₀ fs) x ≤ f₀ x ∧
      ∀ g ∈ fs, evalExactLattice (minLatticeTree f₀ fs) x ≤ g x := by
  induction fs generalizing f₀ with
  | nil =>
      exact ⟨le_rfl, fun _ h => by cases h⟩
  | cons f₁ rest ih =>
      simp only [minLatticeTree, evalExactLattice]
      have hrest := ih f₁
      refine ⟨min_le_left _ _, fun g hg => ?_⟩
      rcases List.mem_cons.mp hg with rfl | hmem
      · exact le_trans (min_le_right _ _) hrest.1
      · exact le_trans (min_le_right _ _) (hrest.2 g hmem)

theorem le_evalExactLattice_minLatticeTree {E : Type*} (f₀ : E → ℝ) (fs : List (E → ℝ))
    (x : E) (a : ℝ) (h0 : a ≤ f₀ x) (hs : ∀ g ∈ fs, a ≤ g x) :
    a ≤ evalExactLattice (minLatticeTree f₀ fs) x := by
  induction fs generalizing f₀ with
  | nil => exact h0
  | cons f₁ rest ih =>
      simp only [minLatticeTree, evalExactLattice]
      exact le_min h0 (ih f₁ (hs f₁ (List.mem_cons_self ..))
        (fun g hg => hs g (List.mem_cons_of_mem f₁ hg)))

/-- Glued tropical `ReLU` lattice-tree uniform approximation: the pure-`ReLU` compiled tree
`evalReLULatticeTree (minLatticeTree f₀ fs)` uniformly approximates `f` within `ε` across the
entire union of chart balls. -/
theorem glued_tropical_reluLatticeTree_uniform_approx
    {E : Type*} [NormedAddCommGroup E]
    (f : E → ℝ) (f₀ : E → ℝ) (fs : List (E → ℝ))
    (U : Set E) (ε : ℝ)
    (hcover : ∀ x ∈ U, |f₀ x - f x| ≤ ε ∨ ∃ g ∈ fs, |g x - f x| ≤ ε)
    (hdom0 : ∀ x ∈ U, f x - ε ≤ f₀ x)
    (hdoms : ∀ g ∈ fs, ∀ x ∈ U, f x - ε ≤ g x) :
    ∀ x ∈ U, |evalReLULatticeTree (minLatticeTree f₀ fs) x - f x| ≤ ε := by
  intro x hx
  rw [evalReLULatticeTree_eq_evalExactLattice, abs_le]
  have hbounds := evalExactLattice_minLatticeTree_le f₀ fs x
  constructor
  · have hlo := le_evalExactLattice_minLatticeTree f₀ fs x (f x - ε) (hdom0 x hx)
      (fun g hg => hdoms g hg x hx)
    linarith
  · rcases hcover x hx with h0 | ⟨g, hg, hgx⟩
    · have h0' := (abs_le.mp h0).2
      linarith [hbounds.1]
    · have hg' := (abs_le.mp hgx).2
      linarith [hbounds.2 g hg]

/-- Composed final `RMSNorm` directional tube: if upstream hidden-state error satisfies
`‖h_hat - h‖ ≤ Δ_h` and the `RMSNorm` operator is `L_rms`-Lipschitz on the ambient ball, then
the post-`RMSNorm` state differs by at most `L_rms * Δ_h`. -/
theorem composed_final_rmsnorm_directional_tube
    {E : Type*} [NormedAddCommGroup E]
    (rmsNorm : E → E) (h h_hat : E) (L_rms Δ_h : ℝ)
    (hL : 0 ≤ L_rms)
    (hLip : ‖rmsNorm h_hat - rmsNorm h‖ ≤ L_rms * ‖h_hat - h‖)
    (hΔ : ‖h_hat - h‖ ≤ Δ_h) :
    ‖rmsNorm h_hat - rmsNorm h‖ ≤ L_rms * Δ_h :=
  le_trans hLip (mul_le_mul_of_nonneg_left hΔ hL)

/-- Full-vocabulary quotient pullback strict-winner theorem: if the unembedding difference vectors
`u_y - u_{y'}` satisfy `‖u_y - u_{y'}‖ * Δ_out < ⟨u_y - u_{y'}, z_ideal⟩` for every competing
token `y' ≠ y`, then any perturbed post-`RMSNorm` vector `z_hat` with `‖z_hat - z_ideal‖ ≤ Δ_out`
strictly preserves token `y` as the argmax across the entire vocabulary. -/
theorem full_vocab_quotient_pullback_strictWinner
    {E Y : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (u : Y → E) (z_ideal z_hat : E) (Δ_out : ℝ) (y : Y)
    (hΔ : ‖z_hat - z_ideal‖ ≤ Δ_out)
    (hmargin : ∀ y' : Y, y' ≠ y →
      ‖u y - u y'‖ * Δ_out < inner ℝ (u y) z_ideal - inner ℝ (u y') z_ideal) :
    IsStrictWinner (fun c z => inner ℝ (u c) z) y z_hat := by
  intro y' hy'
  have hdiff : (inner ℝ (u y) z_hat - inner ℝ (u y') z_hat) -
      (inner ℝ (u y) z_ideal - inner ℝ (u y') z_ideal) =
      inner ℝ (u y - u y') (z_hat - z_ideal) := by
    rw [inner_sub_left, inner_sub_right, inner_sub_right]
    ring
  have hcs : |inner ℝ (u y - u y') (z_hat - z_ideal)| ≤ ‖u y - u y'‖ * Δ_out :=
    le_trans (abs_real_inner_le_norm (u y - u y') (z_hat - z_ideal))
      (mul_le_mul_of_nonneg_left hΔ (norm_nonneg _))
  have hlo := (abs_le.mp hcs).1
  have hm := hmargin y' hy'
  linarith

/-- Two-tier Cauchy vocabulary frontier certification: separates exact pairwise certification on
a shortlisted top-`k` frontier `F` from a uniform Cauchy–Schwarz norm ceiling `2 U_tail * Δ_out`
on the remaining vocabulary `y' ∉ F`, certifying full-vocabulary strict-winner preservation without
materializing all `|V|` pairwise Jacobians. -/
theorem two_tier_cauchy_vocab_frontier_strictWinner
    {E Y : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (u : Y → E) (F : Finset Y) (z_ideal z_hat : E) (Δ_out U_tail : ℝ) (y : Y)
    (hΔ : ‖z_hat - z_ideal‖ ≤ Δ_out)
    (hΔ_nn : 0 ≤ Δ_out)
    (hfrontier : ∀ y' ∈ F, y' ≠ y →
      ‖u y - u y'‖ * Δ_out < inner ℝ (u y) z_ideal - inner ℝ (u y') z_ideal)
    (htail_norm : ∀ y' : Y, y' ∉ F → ‖u y‖ ≤ U_tail ∧ ‖u y'‖ ≤ U_tail)
    (htail_margin : ∀ y' : Y, y' ∉ F → y' ≠ y →
      2 * U_tail * Δ_out < inner ℝ (u y) z_ideal - inner ℝ (u y') z_ideal) :
    IsStrictWinner (fun c z => inner ℝ (u c) z) y z_hat := by
  refine full_vocab_quotient_pullback_strictWinner u z_ideal z_hat Δ_out y hΔ ?_
  intro y' hy'
  by_cases hmem : y' ∈ F
  · exact hfrontier y' hmem hy'
  · have htn := htail_norm y' hmem
    have htri : ‖u y - u y'‖ ≤ 2 * U_tail := by
      have h1 := norm_sub_le (u y) (u y')
      linarith
    have hmul : ‖u y - u y'‖ * Δ_out ≤ 2 * U_tail * Δ_out :=
      mul_le_mul_of_nonneg_right htri hΔ_nn
    exact lt_of_le_of_lt hmul (htail_margin y' hmem hy')

/-- Low-rank multi-block parameter count and cumulative tail-error bound: `L` folded rank-`r`
blocks over dimension `D` use at most `2 * L * r * D` rank-factor parameters and accumulate tail
error bounded by `∑_k σ_k * R_k * ∏_{j > k} L_j`. -/
theorem lowrank_multiblock_param_and_tail_bound
    {L : ℕ} (r D : ℕ) (σ R L_op : Fin L → ℝ)
    (hσ : ∀ k, 0 ≤ σ k) (hR : ∀ k, 0 ≤ R k) (hL : ∀ k, 0 ≤ L_op k)
    (tail_err : Fin L → ℝ)
    (htail : ∀ k, tail_err k ≤ σ k * R k) :
    (∑ _k : Fin L, (r * D + D * r)) = 2 * L * r * D ∧
      (∑ k : Fin L, tail_err k * ∏ j ∈ Finset.univ.filter (fun j : Fin L => k < j), L_op j) ≤
        ∑ k : Fin L, (σ k * R k) * ∏ j ∈ Finset.univ.filter (fun j : Fin L => k < j), L_op j := by
  constructor
  · simp [Finset.sum_const, Finset.card_univ]
    ring
  · refine Finset.sum_le_sum fun k _ => ?_
    have hprod_nn : 0 ≤ ∏ j ∈ Finset.univ.filter (fun j : Fin L => k < j), L_op j :=
      Finset.prod_nonneg fun j _ => hL j
    have _ := hσ k
    have _ := hR k
    exact mul_le_mul_of_nonneg_right (htail k) hprod_nn

end DirectionalAffineTubesAndPullback

/-! ## Part IV: Multi-Chart Micro-Atlas, Speculative Guard, Isometric Transplant &
Autoregressive Argmax Reset / Causal KV-Horizon Rollouts -/

section MultiChartSpeculativeAndAutoregressive

/-- Complement-norm rejection certificate: whenever `c₀ ∈ span(q)` and the orthogonal complement
norm of `x` strictly exceeds `r₀`, `x` is guaranteed to lie outside `closedBall c₀ r₀`. -/
theorem complement_norm_exceeds_implies_outside_ball
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {r : ℕ} (q : Fin r → E) (horth : Orthonormal ℝ q)
    (α : Fin r → ℝ) (c₀ x : E) (r₀ : ℝ) (hr₀ : 0 ≤ r₀)
    (hc₀ : c₀ = ∑ j : Fin r, α j • q j)
    (hexceed : r₀ < ‖x - ∑ j : Fin r, inner ℝ (q j) x • q j‖) :
    x ∉ Metric.closedBall c₀ r₀ := by
  intro hx
  have hle := anchor_subspace_orth_residual_le_radius q horth α c₀ x r₀ hr₀ hc₀ hx
  linarith

open Classical in
/-- Online speculative micro-atlas dispatch: executes the fast micro-net chart `i` whenever
`x ∈ closedBall (C.center i) (C.radius i)` for some certified chart `i ∈ S`, and falls back to
the exact host classifier `f_host` otherwise. -/
def speculativeAtlasDispatch {E Y I : Type*} [NormedAddCommGroup E]
    (f_host : E → Y) (f_micro : I → E → Y)
    (C : BallCover E Y I) (S : Finset I) (x : E) : Y :=
  if h : ∃ i : I, i ∈ S ∧ x ∈ Metric.closedBall (C.center i) (C.radius i) then
    f_micro h.choose x
  else
    f_host x

/-- Exact online speculative micro-atlas guard: if every certified chart `i ∈ S` agrees with
`f_host` on its closed ball, then `speculativeAtlasDispatch` equals `f_host` identically across
the entire ambient space `E` (zero silent errors on or off the chart union). -/
theorem speculative_atlas_guard_exact
    {E Y I : Type*} [NormedAddCommGroup E]
    (f_host : E → Y) (f_micro : I → E → Y)
    (C : BallCover E Y I) (S : Finset I)
    (hchart : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      f_micro i x = f_host x) :
    ∀ x : E, speculativeAtlasDispatch f_host f_micro C S x = f_host x := by
  intro x
  unfold speculativeAtlasDispatch
  split_ifs with h
  · exact hchart h.choose h.choose_spec.1 x h.choose_spec.2
  · rfl

/-- Multi-chart micro-atlas certified cover and exact nerve Betti-spectrum preservation: when each
chart `i ∈ S` has its own local micro-net `s_chart i` approximating `s_host` within
`ε_i < (winnerMargin s_host (C.label i) (C.center i) - 2 L_s r_i) / 2`, every chart certifies
its ball and preserves the full simplicial nerve Betti spectrum. -/
theorem multichart_micro_atlas_isCertifiedCover_and_betti_eq
    {E Y I : Type*} [NormedAddCommGroup E] [Fintype Y] [DecidableEq Y]
    [Fintype I] [LinearOrder I]
    {s_host : Y → E → ℝ} {s_chart : I → Y → E → ℝ}
    {C : BallCover E Y I} {S : Finset I}
    (hy : ∀ y : Y, (Finset.univ.erase y).Nonempty)
    {L_s : ℝ} (hL : 0 ≤ L_s)
    (hLip : ∀ c : Y, ∀ x₁ x₂ : E, |s_host c x₁ - s_host c x₂| ≤ L_s * ‖x₁ - x₂‖)
    {ε : I → ℝ}
    (herr : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ∀ c : Y,
      |s_chart i c x - s_host c x| ≤ ε i)
    (hbudget : ∀ i ∈ S,
      2 * ε i < winnerMargin s_host (C.label i) (hy (C.label i)) (C.center i) -
        2 * L_s * C.radius i)
    (hcert_host : IsCertifiedCover s_host C S) :
    (∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      IsStrictWinner (s_chart i) (C.label i) x) ∧
      let U_host : {i // i ∈ S} → Set E := fun i =>
        Metric.closedBall (C.center i.1) (C.radius i.1) ∩
          {x | IsStrictWinner s_host (C.label i.1) x}
      let U_atlas : {i // i ∈ S} → Set E := fun i =>
        Metric.closedBall (C.center i.1) (C.radius i.1) ∩
          {x | IsStrictWinner (s_chart i.1) (C.label i.1) x}
      ∀ k : ℕ,
        simplicialBetti (nerve_isSimplicialComplex U_atlas) k =
          simplicialBetti (nerve_isSimplicialComplex U_host) k := by
  have hcert_atlas : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      IsStrictWinner (s_chart i) (C.label i) x := by
    intro i hi x hx y' hy'
    have hdist : ‖x - C.center i‖ ≤ C.radius i := by
      simpa only [Metric.mem_closedBall, dist_eq_norm] using hx
    have hmlip := winnerMargin_lipschitz hLip (C.label i) (hy (C.label i)) x (C.center i)
    have h1 : winnerMargin s_host (C.label i) (hy (C.label i)) (C.center i) -
        winnerMargin s_host (C.label i) (hy (C.label i)) x ≤ 2 * L_s * ‖x - C.center i‖ := by
      have := (abs_le.mp hmlip).1
      linarith
    have h2 : 2 * L_s * ‖x - C.center i‖ ≤ 2 * L_s * C.radius i := by nlinarith
    have hgap : winnerMargin s_host (C.label i) (hy (C.label i)) x ≤
        s_host (C.label i) x - s_host y' x :=
      Finset.inf'_le (f := fun c => s_host (C.label i) x - s_host c x)
        (Finset.mem_erase.mpr ⟨hy', Finset.mem_univ y'⟩)
    have he1 := (abs_le.mp (herr i hi x hx (C.label i))).1
    have he2 := (abs_le.mp (herr i hi x hx y')).2
    have hbud := hbudget i hi
    linarith
  refine ⟨hcert_atlas, ?_⟩
  intro U_host U_atlas
  have hU_eq : U_atlas = U_host := by
    funext i
    ext x
    constructor
    · intro ⟨hx, _⟩; exact ⟨hx, hcert_host i.1 i.2 x hx⟩
    · intro ⟨hx, _⟩; exact ⟨hx, hcert_atlas i.1 i.2 x hx⟩
  refine nerve_identical_betti_eq (nerve_isSimplicialComplex U_atlas)
    (nerve_isSimplicialComplex U_host) ?_
  rw [hU_eq]

/-- Dual-target `Binary32` micro-net active-cone flip certification. -/
theorem dual_target_b32_micro_active_flip
    {E Y : Type*} [NormedAddCommGroup E]
    {s_base s_b32 : Y → E → ℝ} {Q : E → ℝ} {d_patch : Y → ℝ}
    {c_act : E} {r_act τ α B_def ε_b32 : ℝ} {y_new : Y}
    (hτ : 0 < τ) (hα : 0 < α)
    (hcone : ∀ x ∈ Metric.closedBall c_act r_act, τ ≤ Q x)
    (hpatch : ∀ y : Y, y ≠ y_new → α ≤ d_patch y_new - d_patch y)
    (hdef : ∀ x ∈ Metric.closedBall c_act r_act, ∀ y : Y, y ≠ y_new →
      s_base y x - s_base y_new x ≤ B_def)
    (herr : ∀ x ∈ Metric.closedBall c_act r_act, ∀ c : Y,
      |s_b32 c x - (s_base c x + Q x * d_patch c)| ≤ ε_b32)
    (hbudget : B_def + 2 * ε_b32 < τ * α) :
    ∀ x ∈ Metric.closedBall c_act r_act, IsStrictWinner s_b32 y_new x :=
  active_cone_certified_flip hτ hα hcone hpatch hdef herr hbudget

/-- Dual-target `BF16` host-graft active-cone flip certification. -/
theorem dual_target_bf16_host_active_flip
    {E Y : Type*} [NormedAddCommGroup E]
    {s_base s_bf16 : Y → E → ℝ} {Q : E → ℝ} {d_patch : Y → ℝ}
    {c_act : E} {r_act τ α B_def ε_bf16 : ℝ} {y_new : Y}
    (hτ : 0 < τ) (hα : 0 < α)
    (hcone : ∀ x ∈ Metric.closedBall c_act r_act, τ ≤ Q x)
    (hpatch : ∀ y : Y, y ≠ y_new → α ≤ d_patch y_new - d_patch y)
    (hdef : ∀ x ∈ Metric.closedBall c_act r_act, ∀ y : Y, y ≠ y_new →
      s_base y x - s_base y_new x ≤ B_def)
    (herr : ∀ x ∈ Metric.closedBall c_act r_act, ∀ c : Y,
      |s_bf16 c x - (s_base c x + Q x * d_patch c)| ≤ ε_bf16)
    (hbudget : B_def + 2 * ε_bf16 < τ * α) :
    ∀ x ∈ Metric.closedBall c_act r_act, IsStrictWinner s_bf16 y_new x :=
  active_cone_certified_flip hτ hα hcone hpatch hdef herr hbudget

/-- Cross-checkpoint isometric invariance of `compressedRMSVec`: any linear isometry `U : E₁ ≃ₗᵢ[ℝ] E₂`
mapping an orthonormal basis `q` to `U ∘ q` leaves the entire `(r + 1)`-dimensional compressed
vector (including the orthogonal complement norm channel) identically unchanged. -/
theorem cross_checkpoint_isometric_compressedRMSVec_eq
    {E₁ E₂ : Type*} [NormedAddCommGroup E₁] [InnerProductSpace ℝ E₁]
    [NormedAddCommGroup E₂] [InnerProductSpace ℝ E₂]
    {r : ℕ} (U : E₁ ≃ₗᵢ[ℝ] E₂) (q : Fin r → E₁) (x : E₁) :
    compressedRMSVec (fun j => U (q j)) (U x) = compressedRMSVec q x := by
  ext k
  refine Fin.lastCases ?_ (fun j => ?_) k
  · simp only [compressedRMSVec, Fin.snoc_last]
    have hinner : ∀ j : Fin r, inner ℝ (U (q j)) (U x) = inner ℝ (q j) x :=
      fun j => U.inner_map_map (q j) x
    simp_rw [hinner]
    have hmap : U (x - ∑ j : Fin r, inner ℝ (q j) x • q j) =
        U x - ∑ j : Fin r, inner ℝ (q j) x • U (q j) := by
      rw [map_sub, map_sum]
      congr 1
      refine Finset.sum_congr rfl fun j _ => map_smul U _ _
    rw [← hmap, U.norm_map]
  · simp only [compressedRMSVec, Fin.snoc_castSucc]
    exact U.inner_map_map (q j) x

/-- Cross-checkpoint isometric transplant commutativity: applying any downstream micro-net readout
`M : (Fin (r + 1) → ℝ) → Out` on checkpoint `E₂` with transported basis `U ∘ q` at `U x` equals
evaluating the exact same micro-net on checkpoint `E₁` with basis `q` at `x`. -/
theorem cross_checkpoint_isometric_transplant_commutes
    {E₁ E₂ Out : Type*} [NormedAddCommGroup E₁] [InnerProductSpace ℝ E₁]
    [NormedAddCommGroup E₂] [InnerProductSpace ℝ E₂]
    {r : ℕ} (U : E₁ ≃ₗᵢ[ℝ] E₂) (q : Fin r → E₁)
    (M : (Fin (r + 1) → ℝ) → Out) (x : E₁) :
    M (compressedRMSVec (fun j => U (q j)) (U x)) = M (compressedRMSVec q x) := by
  rw [cross_checkpoint_isometric_compressedRMSVec_eq U q x]

/-- **Discrete Argmax Quotient Reset:** whenever the micro-net and host select the exact same
strict winning token `y_star` at step `t`, the next-step token embedding `embed y_star` enters the
autoregressive loop with **identically zero** representation perturbation (`‖embed y_micro - embed y_host‖ = 0`),
resetting residual-stream drift to zero at every token boundary. -/
theorem discrete_argmax_quotient_reset_zero_perturbation
    {E Y : Type*} [NormedAddCommGroup E]
    (embed : Y → E) (y_host y_micro : Y)
    (s_host s_micro : Y → E → ℝ) (x_host x_micro : E)
    (hwin_host : IsStrictWinner s_host y_host x_host)
    (hwin_micro : IsStrictWinner s_micro y_micro x_micro)
    (hsame : y_micro = y_host) :
    ‖embed y_micro - embed y_host‖ = 0 := by
  have _ := hwin_host
  have _ := hwin_micro
  rw [hsame, sub_self, norm_zero]

/-- Causal KV-cache weighted step propagation bound: at autoregressive step `t`, if past cached
key-value states `k_0, …, k_{t-1}` have perturbation `‖kv_micro j - kv_host j‖ ≤ δ_j` and the
current causal attention weights `α_j ≥ 0` satisfy `∑_{j < t} α_j ≤ 1`, then the causal
attention write discrepancy from the cached KV history is bounded by `∑_{j < t} α_j * δ_j`
(and at most `max_j δ_j`). -/
theorem causal_kv_weighted_step_propagation_bound
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {t : ℕ} (α : Fin t → ℝ) (kv_host kv_micro : Fin t → E) (δ : Fin t → ℝ) (δ_max : ℝ)
    (hα_nn : ∀ j, 0 ≤ α j)
    (hα_sum : (∑ j : Fin t, α j) ≤ 1)
    (hδ_nn : 0 ≤ δ_max)
    (hkv : ∀ j, ‖kv_micro j - kv_host j‖ ≤ δ j)
    (hδ_le : ∀ j, δ j ≤ δ_max) :
    ‖(∑ j : Fin t, α j • kv_micro j) - (∑ j : Fin t, α j • kv_host j)‖ ≤
      ∑ j : Fin t, α j * δ j ∧
      (∑ j : Fin t, α j * δ j) ≤ δ_max := by
  have hsub : (∑ j : Fin t, α j • kv_micro j) - (∑ j : Fin t, α j • kv_host j) =
      ∑ j : Fin t, α j • (kv_micro j - kv_host j) := by
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun j _ => (smul_sub (α j) (kv_micro j) (kv_host j)).symm
  constructor
  · rw [hsub]
    calc ‖∑ j : Fin t, α j • (kv_micro j - kv_host j)‖
        ≤ ∑ j : Fin t, ‖α j • (kv_micro j - kv_host j)‖ := norm_sum_le Finset.univ _
      _ = ∑ j : Fin t, α j * ‖kv_micro j - kv_host j‖ := by
          refine Finset.sum_congr rfl fun j _ => ?_
          rw [norm_smul, Real.norm_of_nonneg (hα_nn j)]
      _ ≤ ∑ j : Fin t, α j * δ j :=
          Finset.sum_le_sum fun j _ => mul_le_mul_of_nonneg_left (hkv j) (hα_nn j)
  · calc ∑ j : Fin t, α j * δ j
        ≤ ∑ j : Fin t, α j * δ_max :=
          Finset.sum_le_sum fun j _ => mul_le_mul_of_nonneg_left (hδ_le j) (hα_nn j)
      _ = (∑ j : Fin t, α j) * δ_max := by rw [← Finset.sum_mul]
      _ ≤ 1 * δ_max := mul_le_mul_of_nonneg_right hα_sum hδ_nn
      _ = δ_max := one_mul δ_max

/-- Deterministic autoregressive rollout state `(prefix_tokens, kv_state)` updated for `T` steps. -/
def arRollout {Tok State : Type*}
    (nextTok : State → Tok) (updateState : State → Tok → State) :
    ℕ → State → List Tok
  | 0, _ => []
  | T + 1, st =>
      let y := nextTok st
      y :: arRollout nextTok updateState T (updateState st y)

/-- State trajectory produced by `T` autoregressive rollout steps. -/
def arStateAt {Tok State : Type*}
    (nextTok : State → Tok) (updateState : State → Tok → State) :
    ℕ → State → State
  | 0, st => st
  | T + 1, st => arStateAt nextTok updateState T (updateState st (nextTok st))

/-- **Inductive Multi-Step Autoregressive Rollout Exact Sequence Theorem:** if two autoregressive
models `(nextTok_H, upd_H)` and `(nextTok_M, upd_M)` preserve a state invariant `Inv st_H st_M`
across identical emitted tokens and emit identical tokens whenever `Inv st_H st_M` holds, then
they generate the **exact same `T`-token sequence** for every horizon `T : ℕ`. -/
theorem inductive_multistep_autoregressive_rollout_exact_sequence
    {Tok StateH StateM : Type*}
    (nextTokH : StateH → Tok) (updH : StateH → Tok → StateH)
    (nextTokM : StateM → Tok) (updM : StateM → Tok → StateM)
    (Inv : StateH → StateM → Prop)
    (hagree : ∀ sH sM, Inv sH sM → nextTokM sM = nextTokH sH)
    (hstep : ∀ sH sM, Inv sH sM → Inv (updH sH (nextTokH sH)) (updM sM (nextTokH sH))) :
    ∀ (T : ℕ) (sH : StateH) (sM : StateM), Inv sH sM →
      arRollout nextTokM updM T sM = arRollout nextTokH updH T sH := by
  intro T
  induction T with
  | zero =>
      intro sH sM _
      rfl
  | succ n ih =>
      intro sH sM hInv
      simp only [arRollout]
      have hy : nextTokM sM = nextTokH sH := hagree sH sM hInv
      rw [hy]
      congr 1
      exact ih (updH sH (nextTokH sH)) (updM sM (nextTokH sH)) (hstep sH sM hInv)

/-- Speculative multi-step automaton guard: combining `speculativeAtlasDispatch` at every step
with host state evolution produces the **exact same `T`-token rollout** as the full host across
any horizon `T : ℕ`, with zero silent drift even when some steps fall back to the host. -/
theorem speculative_multistep_automaton_guard_exact
    {E Tok I : Type*} [NormedAddCommGroup E]
    (feat : E → E) (f_host : E → Tok) (f_micro : I → E → Tok)
    (upd : E → Tok → E) (C : BallCover E Tok I) (S : Finset I)
    (hchart : ∀ i ∈ S, ∀ z ∈ Metric.closedBall (C.center i) (C.radius i),
      f_micro i z = f_host z) :
    ∀ (T : ℕ) (st₀ : E),
      arRollout (fun st => speculativeAtlasDispatch f_host f_micro C S (feat st)) upd T st₀ =
        arRollout (fun st => f_host (feat st)) upd T st₀ := by
  intro T st₀
  refine inductive_multistep_autoregressive_rollout_exact_sequence
    (fun st => f_host (feat st)) upd
    (fun st => speculativeAtlasDispatch f_host f_micro C S (feat st)) upd
    (fun sH sM => sH = sM)
    (fun sH sM h => by
      subst h
      exact speculative_atlas_guard_exact f_host f_micro C S hchart (feat sH))
    (fun sH sM h => by subst h; rfl)
    T st₀ st₀ rfl

/-- Multi-step causal trajectory flip and protected-trajectory invariance: if a clean-room edit
alters the next-token map exclusively on an active set `Active` (flipping `s₀ ∈ Active` to
`y_new ≠ nextTok_base s₀`) while preserving `nextTok_edit st = nextTok_base st` on a
forward-invariant protected region `Prot`, then:
1. the edited trajectory strictly flips its first emitted token from `s₀`, and
2. every protected trajectory starting in `Prot` produces the **exact same `T`-token sequence**
   for every horizon `T : ℕ`. -/
theorem multistep_causal_trajectory_flip_and_protected_invariance
    {Tok State : Type*}
    (nextTok_base nextTok_edit : State → Tok)
    (upd : State → Tok → State)
    (Prot : Set State)
    (s_act : State) (y_new : Tok)
    (hflip : nextTok_edit s_act = y_new ∧ y_new ≠ nextTok_base s_act)
    (hprot_eq : ∀ st ∈ Prot, nextTok_edit st = nextTok_base st)
    (hprot_inv : ∀ st ∈ Prot, upd st (nextTok_base st) ∈ Prot) :
    (∀ T : ℕ, arRollout nextTok_edit upd (T + 1) s_act ≠
        arRollout nextTok_base upd (T + 1) s_act) ∧
      (∀ (T : ℕ) (st₀ : State), st₀ ∈ Prot →
        arRollout nextTok_edit upd T st₀ = arRollout nextTok_base upd T st₀) := by
  constructor
  · intro T heq
    simp only [arRollout, List.cons.injEq] at heq
    exact hflip.2 (hflip.1.symm.trans heq.1)
  · intro T st₀ hst₀
    exact inductive_multistep_autoregressive_rollout_exact_sequence
      nextTok_base upd nextTok_edit upd
      (fun sB sE => sB = sE ∧ sB ∈ Prot)
      (fun sB sE ⟨heq, hp⟩ => by subst heq; exact hprot_eq sB hp)
      (fun sB sE ⟨heq, hp⟩ => by subst heq; exact ⟨rfl, hprot_inv sB hp⟩)
      T st₀ st₀ ⟨rfl, hst₀⟩

end MultiChartSpeculativeAndAutoregressive

end

end StandaloneProofs.MechanisticInterpretability.WholeBlockDecompilationAndAutoregressiveArgmaxReset
