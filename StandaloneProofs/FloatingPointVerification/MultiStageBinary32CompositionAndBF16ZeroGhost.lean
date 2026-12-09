import Mathlib

/-!
# Multi-Stage Binary32 Fiber Composition, BF16 Zero-Ghost Serialization & Chart-Nerve Stability

A self-contained Lean 4 formalization unifying:
1. Hahn–Jordan zero-cancellation fan splitting, order-independent floating-point sign exactness on
   nonnegative summation trees, coupled IEEE-754 `binary32` quantization + tree-rounding ball-cover
   strict-winner warranties, and unique greatest global sections for binary-`max` join-polymorphic
   finite-domain constraint presheaves.
2. Multi-stage forwarded ball-tube containment and heterogeneous suffix Lipschitz drift telescoping
   under purely local ball-bounded stage Lipschitz hypotheses, uniform `Pre-RMSNorm` Khatri–Rao
   `SwiGLU` pruning saturation, end-to-end multi-stage `binary32` ball-cover strict-winner
   certification, and a sharp 2-stage suffix amplification witness.
3. Exact `q(0) = 0` zero-ghost serialization preservation for disjoint-slot `SwiGLU` grafts
   (covering IEEE-754 `BF16`, `FP16`, `binary32`, `FP8`) vs. an explicit `u = 1/256` (`BF16`)
   orthogonality-breaking rounding-leakage witness for rotated subspace edits, plus multi-episode
   disjoint-slot continual consolidation with zero retroactive interference.
4. Ideal (`ℝ`) vs. native (`binary32`) chart-atlas margin-dominance strict-winner, Čech nerve,
   and arbitrary-degree simplicial Betti isomorphism, contrasted with two unconditional native
   `binary32` nerve-fracture witnesses (parenthesization sign flip and FMA-toggle argmax flip).

## Contents

1. **Section 1 — Self-Contained Preliminaries:**
   - Signed-fan cancellation primitives (`fanMargin`, `posMass`, `negMass`, `grossMass`, `kappa`,
     `flipRadius`, `kappa_eq_one_iff_nonneg`).
   - Higham `γ_n(u)` and binary summation tree rounding (`SumTree`, `RoundedEval`,
     `roundedEval_higham_bound`).
   - Native IEEE-754 `binary32` nearest-even projection (`Binary32.FiniteWord`, `Binary32.project`,
     `Binary32.project_positive_cell`, `flAdd32`, `flMul32`, `flFMA32`, `evalFl32`,
     `binary32_parenthesization_sign_flip`, `binary32_fma_toggle_argmax_flip`).
   - Certified ball covers, multi-class winner stability, local directional charts, simplicial Čech
     nerves, and real simplicial Betti numbers (`BallCover`, `IsStrictWinner`, `winnerMargin`,
     `coverStabilityRadius`, `multiclass_score_perturbation_stability`, `LocalDirectionalChart`,
     `CertifiedChartAtlas`, `nerveNonemptySimplices`, `simplicialBetti`).
   - Constraint presheaf polymorphism primitives (`IsPolymorphism`, `CSPGlobalSections`,
     `globalSections_closed_under_polymorphism`, `oneInThreeRel`).
   - `Pre-RMSNorm` saturation & Khatri–Rao `SwiGLU` pruning primitives (`siluReal`, `vecDot`,
     `khatriRao`, `rmsnorm_weighted_output_saturation`,
     `swiglu_khatriRao_hadamard_pruning_sq_bound`).
2. **Section 2 — Hahn–Jordan Zero-Cancellation Split, Nonnegative Trees, Binary32 Ball Warranty & Join Polymorphism:**
   - `posBranch`, `negBranch`, `fanMargin_eq_posBranch_sub_negBranch`, `posBranch_kappa_eq_one`,
     `negBranch_kappa_eq_one`, `posBranch_flipRadius_eq_one`, `negBranch_flipRadius_eq_one`.
   - `nonneg_tree_order_independent_float_pos`, `jordan_two_tree_rounded_diff_pos`.
   - `b32_quantized_tree_dot_error_envelope`, `b32_quantized_tree_cover_strictWinner`.
   - `binaryMaxOp`, `globalSections_closed_under_coordMax`,
     `join_polymorphism_exists_greatest_global_section`,
     `join_polymorphism_greatest_global_section_unique`, `oneInThreeRel_not_max_polymorphism`.
3. **Section 3 — Multi-Stage Local Ball-Tube Composition, Pre-RMSNorm Saturation & Suffix Sharpness:**
   - `stageChainEval`, `stageChainEval_ideal_mem_tube`, `stageChainEval_pert_mem_tube`,
     `stageChainEval_local_tube_drift_bound`.
   - `rmsnorm_swiglu_khatriRao_uniform_saturation_bound`.
   - `multistage_b32_pipeline_cover_strictWinner`, `multistage_suffix_amplification_sharp_witness`.
4. **Section 4 — Hardware `q(0) = 0` Zero-Ghost Serialization, BF16 Leakage & Continual Consolidation:**
   - `zero_preserving_quantizer_prune_and_graft_zero_ghost`,
     `rotated_subspace_edit_quantization_leakage_witness`,
     `continual_disjoint_slot_consolidation_zero_forgetting`.
5. **Section 5 — Ideal vs. Native `Binary32` Chart-Atlas Nerve Stability & Fracture Wall:**
   - `native_margin_dominance_strictWinner`, `native_margin_dominance_ball_subset_decisionCell`,
     `native_margin_dominance_nerve_eq`, `native_margin_dominance_betti_isomorphism`,
     `native_margin_dominance_dispatch_eq`.
   - `decidePositive`, `native_binary32_parenthesization_nerve_fracture`,
     `native_binary32_fma_toggle_nerve_fracture`.

## Prior Art & Attribution

- **Provenance Badge:** `Exact Sharpening / Boundary Counterexample` +
  `Conditional Reduction / Cross-Domain Bridge` + `Mechanization of Known Theorem`.
- **Verified Literature Citations:**
  - **IEEE Std 754-2019**, *IEEE Standard for Floating-Point Arithmetic*: defines `binary32`
    subnormal seam, round-to-nearest ties-to-even (RNE), and fused vs. unfused multiply-add.
  - **Nicholas J. Higham**, *Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM, 2002
    (Chapters 3–4, Lemma 3.1: `(1 + u)^n - 1 ≤ γ_n := n u / (1 - n u)` and order-independent
    summation bounds; error propagation for finite-precision stages).
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020 (`SwiGLU` gated
    MLP architecture); **Biao Zhang & Rico Sennrich**, "Root Mean Square Layer Normalization,"
    *NeurIPS 2019*; **C. G. Khatri & C. Radhakrishna Rao**, *Sankhyā* 30(2):167–180, 1968.
  - **Guangxuan Xiao, Ji Lin, Mickael Seznec, Hao Wu, Julien Demouth & Song Han**,
    "SmoothQuant: Accurate and Efficient Post-Training Quantization for Large Language Models,"
    *ICML 2023*.
  - **Thomas J. Schaefer**, *STOC* 1978, and **Peter Jeavons, David Cohen & Marc Gyssens**,
    "Closure properties of constraints," *Journal of the ACM* 44(4):527–548, 1997 (polymorphism
    closure of constraint satisfaction relations, including semilattice join polymorphisms and
    `1-in-3-SAT` barriers).
- **Exact Contribution Beyond Literature:**
  - Proves that any `q(0) = 0` quantizer (`BF16`, `FP8`, `binary32`) preserves exact zero
    cross-slot interference on disjoint-slot merges
    (`zero_preserving_quantizer_prune_and_graft_zero_ghost`), whereas rotated orthogonal subspace
    edits suffer `O(u_bf16)` rounding leakage (`rotated_subspace_edit_quantization_leakage_witness`).
  - Lifts local ball-bounded multi-stage pipelines to forwarded tube containment and heterogeneous
    suffix-product drift bounds (`stageChainEval_local_tube_drift_bound`), coupled with uniform
    `Pre-RMSNorm` Khatri–Rao `SwiGLU` pruning saturation and a sharp 2-stage suffix amplification
    witness (`multistage_suffix_amplification_sharp_witness`).
  - Pairs per-chart margin-dominance nerve and arbitrary-degree Betti isomorphism
    (`native_margin_dominance_betti_isomorphism`) with two unconditional native `binary32`
    chart-cell fracture witnesses (`native_binary32_parenthesization_nerve_fracture`,
    `native_binary32_fma_toggle_nerve_fracture`).

## Scope & Non-Claims

- All multi-stage tube, cover stability, and chart-nerve dominance theorems are **conditional** on
  caller-supplied stagewise local Lipschitz bounds `L_k`, stage discrepancies `η_k`, and per-chart
  margin / error envelopes `m_i, ε_i` on the declared closed balls.
- `Binary32.project` models IEEE-754 `binary32` RNE projection onto all finite `binary32` words
  (saturating outside finite range); signed zeros `+0.0` and `-0.0` map to real `0`, and `NaN`,
  `±Inf`, non-RNE rounding modes, and IEEE exception flags are not modeled.
- Disjoint-slot `q(0) = 0` zero-ghost serialization (`zero_preserving_quantizer_prune_and_graft_zero_ghost`)
  and continual consolidation (`continual_disjoint_slot_consolidation_zero_forgetting`) eliminate
  cross-slot interference **within the grafted layer**; they assume off-episode gating or
  disjoint slot allocation and do not certify upstream representation invariance across arbitrary
  out-of-cone inputs.
-/

set_option autoImplicit false

namespace StandaloneProofs.FloatingPointVerification.MultiStageBinary32CompositionAndBF16ZeroGhost

open scoped BigOperators Matrix
open Finset Matrix Metric

noncomputable section

/-! ## Section 1: Self-Contained Preliminaries -/

section FanAndHighamPreliminaries

variable {ι : Type*}

/-- Signed fan margin `M = ∑_{i ∈ s} f_i`. -/
def fanMargin (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, f i

/-- Positive contributing mass `P = ∑_{i ∈ s} max(f_i, 0)`. -/
def posMass (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, max (f i) 0

/-- Opposing (negative) mass `N = ∑_{i ∈ s} max(-f_i, 0)`. -/
def negMass (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, max (-f i) 0

/-- Gross fan mass `G = ∑_{i ∈ s} |f_i|`. -/
def grossMass (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, |f i|

/-- Gross-to-net condition number `κ = G / M`. -/
def kappa (s : Finset ι) (f : ι → ℝ) : ℝ :=
  grossMass s f / fanMargin s f

/-- Sharp coordinatewise-relative no-flip radius `r* = κ⁻¹ = M / G`. -/
def flipRadius (s : Finset ι) (f : ι → ℝ) : ℝ :=
  (kappa s f)⁻¹

private theorem max_zero_sub_max_neg_zero (x : ℝ) : max x 0 - max (-x) 0 = x := by
  rcases le_total 0 x with hx | hx
  · rw [max_eq_left hx, max_eq_right (neg_nonpos.mpr hx), sub_zero]
  · rw [max_eq_right hx, max_eq_left (neg_nonneg.mpr hx)]; ring

private theorem max_zero_add_max_neg_zero (x : ℝ) : max x 0 + max (-x) 0 = |x| := by
  rcases le_total 0 x with hx | hx
  · rw [max_eq_left hx, max_eq_right (neg_nonpos.mpr hx), add_zero, abs_of_nonneg hx]
  · rw [max_eq_right hx, max_eq_left (neg_nonneg.mpr hx), zero_add, abs_of_nonpos hx]

theorem posMass_sub_negMass (s : Finset ι) (f : ι → ℝ) :
    posMass s f - negMass s f = fanMargin s f := by
  unfold posMass negMass fanMargin
  rw [← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun i _ => max_zero_sub_max_neg_zero (f i)

theorem posMass_add_negMass (s : Finset ι) (f : ι → ℝ) :
    posMass s f + negMass s f = grossMass s f := by
  unfold posMass negMass grossMass
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun i _ => max_zero_add_max_neg_zero (f i)

theorem kappa_eq_one_iff_nonneg {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f) :
    kappa s f = 1 ↔ ∀ i ∈ s, 0 ≤ f i := by
  unfold kappa
  rw [div_eq_one_iff_eq hM.ne']
  have hdiff : grossMass s f - fanMargin s f = 2 * negMass s f := by
    linarith [posMass_sub_negMass s f, posMass_add_negMass s f]
  constructor
  · intro heq i hi
    have hN : negMass s f = 0 := by linarith
    have hzero : max (-f i) 0 = 0 :=
      (Finset.sum_eq_zero_iff_of_nonneg fun j _ => le_max_right (-f j) 0).mp hN i hi
    have hle : -f i ≤ 0 := by
      have := le_max_left (-f i) 0
      linarith
    linarith
  · intro hnn
    have hN : negMass s f = 0 := by
      unfold negMass
      exact Finset.sum_eq_zero fun i hi => max_eq_right (neg_nonpos.mpr (hnn i hi))
    linarith

theorem flipRadius_eq_one_iff_nonneg {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f) :
    flipRadius s f = 1 ↔ ∀ i ∈ s, 0 ≤ f i := by
  unfold flipRadius
  rw [inv_eq_one]
  exact kappa_eq_one_iff_nonneg hM

/-- Higham error factor `γ_n(u) = n u / (1 - n u)`. -/
def highamGamma (n : ℕ) (u : ℝ) : ℝ :=
  (n : ℝ) * u / (1 - (n : ℝ) * u)

theorem highamGamma_nonneg {n : ℕ} {u : ℝ} (hu : 0 ≤ u) (hnu : (n : ℝ) * u < 1) :
    0 ≤ highamGamma n u :=
  div_nonneg (mul_nonneg (Nat.cast_nonneg n) hu) (sub_pos.mpr hnu).le

private theorem higham_prod_bound : ∀ (n : ℕ) {u : ℝ}, 0 ≤ u → (n : ℝ) * u < 1 →
    (1 + u) ^ n * (1 - (n : ℝ) * u) ≤ 1
  | 0, _, _, _ => by simp
  | n + 1, u, hu, hnu => by
    have hnu_prev : (n : ℝ) * u < 1 := by
      have : ((n + 1 : ℕ) : ℝ) * u = (n : ℝ) * u + u := by push_cast; ring
      linarith
    have ih := higham_prod_bound n hu hnu_prev
    have hstep : (1 + u) * (1 - ((n + 1 : ℕ) : ℝ) * u) ≤ 1 - (n : ℝ) * u := by
      have hcast : ((n + 1 : ℕ) : ℝ) = (n : ℝ) + 1 := by push_cast; ring
      rw [hcast]
      have hsq : 0 ≤ ((n : ℝ) + 1) * u ^ 2 := by positivity
      nlinarith
    calc (1 + u) ^ (n + 1) * (1 - ((n + 1 : ℕ) : ℝ) * u)
        = (1 + u) ^ n * ((1 + u) * (1 - ((n + 1 : ℕ) : ℝ) * u)) := by rw [pow_succ]; ring
      _ ≤ (1 + u) ^ n * (1 - (n : ℝ) * u) :=
          mul_le_mul_of_nonneg_left hstep (pow_nonneg (by linarith) n)
      _ ≤ 1 := ih

theorem higham_lemma_3_1 (n : ℕ) {u : ℝ} (hu : 0 ≤ u) (hnu : (n : ℝ) * u < 1) :
    (1 + u) ^ n - 1 ≤ highamGamma n u := by
  have hd : 0 < 1 - (n : ℝ) * u := sub_pos.mpr hnu
  unfold highamGamma
  rw [le_div_iff₀ hd]
  linarith [higham_prod_bound n hu hnu]

/-- Arbitrary binary summation tree (covering sequential, pairwise, and parallel reduction orders). -/
inductive SumTree (α : Type*)
  | leaf (val : α)
  | add (left right : SumTree α)

/-- Maximum addition depth of a binary summation tree. -/
def SumTree.depth {α : Type*} : SumTree α → ℕ
  | .leaf _ => 0
  | .add l r => max l.depth r.depth + 1

/-- Exact real sum of all leaves of a summation tree. -/
def SumTree.exactSum : SumTree ℝ → ℝ
  | .leaf x => x
  | .add l r => l.exactSum + r.exactSum

/-- Sum of absolute leaf magnitudes of a summation tree. -/
def SumTree.absSum : SumTree ℝ → ℝ
  | .leaf x => |x|
  | .add l r => l.absSum + r.absSum

theorem SumTree.absSum_nonneg : ∀ t : SumTree ℝ, 0 ≤ t.absSum
  | .leaf x => abs_nonneg x
  | .add l r => add_nonneg l.absSum_nonneg r.absSum_nonneg

/-- IEEE-754 floating-point tree evaluation model with per-addition relative error at most `u`. -/
inductive RoundedEval (u : ℝ) : SumTree ℝ → ℝ → Prop
  | leaf (x : ℝ) : RoundedEval u (.leaf x) x
  | add {l r : SumTree ℝ} {vl vr v : ℝ}
      (hl : RoundedEval u l vl) (hr : RoundedEval u r vr)
      (hfl : |v - (vl + vr)| ≤ u * |vl + vr|) :
      RoundedEval u (.add l r) v

private theorem roundedEval_abs_le {u : ℝ} (hu : 0 ≤ u) :
    ∀ {t : SumTree ℝ} {v : ℝ}, RoundedEval u t v → |v| ≤ (1 + u) ^ t.depth * t.absSum
  | _, _, .leaf x => by simp [SumTree.depth, SumTree.absSum]
  | _, _, .add (l := l) (r := r) (vl := vl) (vr := vr) (v := v) hl hr hfl => by
    have ihl := roundedEval_abs_le hu hl
    have ihr := roundedEval_abs_le hu hr
    have h1u : 1 ≤ 1 + u := by linarith
    have hpl : (1 + u) ^ l.depth ≤ (1 + u) ^ max l.depth r.depth :=
      pow_le_pow_right₀ h1u (le_max_left _ _)
    have hpr : (1 + u) ^ r.depth ≤ (1 + u) ^ max l.depth r.depth :=
      pow_le_pow_right₀ h1u (le_max_right _ _)
    have hvl : |vl| ≤ (1 + u) ^ max l.depth r.depth * l.absSum :=
      le_trans ihl (mul_le_mul_of_nonneg_right hpl l.absSum_nonneg)
    have hvr : |vr| ≤ (1 + u) ^ max l.depth r.depth * r.absSum :=
      le_trans ihr (mul_le_mul_of_nonneg_right hpr r.absSum_nonneg)
    have hv : |v| ≤ (1 + u) * |vl + vr| := by
      have htri : |v| ≤ |v - (vl + vr)| + |vl + vr| := by
        simpa [sub_add_cancel] using abs_add_le (v - (vl + vr)) (vl + vr)
      linarith
    have habs : |vl + vr| ≤ |vl| + |vr| := abs_add_le vl vr
    simp only [SumTree.depth, SumTree.absSum, pow_succ]
    nlinarith

private theorem roundedEval_error_le_pow {u : ℝ} (hu : 0 ≤ u) :
    ∀ {t : SumTree ℝ} {v : ℝ}, RoundedEval u t v →
      |v - t.exactSum| ≤ ((1 + u) ^ t.depth - 1) * t.absSum
  | _, _, .leaf x => by simp [SumTree.depth, SumTree.exactSum, SumTree.absSum]
  | _, _, .add (l := l) (r := r) (vl := vl) (vr := vr) (v := v) hl hr hfl => by
    have ihl := roundedEval_error_le_pow hu hl
    have ihr := roundedEval_error_le_pow hu hr
    have habl := roundedEval_abs_le hu hl
    have habr := roundedEval_abs_le hu hr
    have h1u : 1 ≤ 1 + u := by linarith
    have hpl : (1 + u) ^ l.depth ≤ (1 + u) ^ max l.depth r.depth :=
      pow_le_pow_right₀ h1u (le_max_left _ _)
    have hpr : (1 + u) ^ r.depth ≤ (1 + u) ^ max l.depth r.depth :=
      pow_le_pow_right₀ h1u (le_max_right _ _)
    have hel : |vl - l.exactSum| ≤ ((1 + u) ^ max l.depth r.depth - 1) * l.absSum :=
      le_trans ihl (mul_le_mul_of_nonneg_right (by linarith) l.absSum_nonneg)
    have her : |vr - r.exactSum| ≤ ((1 + u) ^ max l.depth r.depth - 1) * r.absSum :=
      le_trans ihr (mul_le_mul_of_nonneg_right (by linarith) r.absSum_nonneg)
    have hvl : |vl| ≤ (1 + u) ^ max l.depth r.depth * l.absSum :=
      le_trans habl (mul_le_mul_of_nonneg_right hpl l.absSum_nonneg)
    have hvr : |vr| ≤ (1 + u) ^ max l.depth r.depth * r.absSum :=
      le_trans habr (mul_le_mul_of_nonneg_right hpr r.absSum_nonneg)
    have hsplit : |v - (l.exactSum + r.exactSum)| ≤
        |v - (vl + vr)| + |vl - l.exactSum| + |vr - r.exactSum| := by
      have h1 : v - (l.exactSum + r.exactSum) =
          (v - (vl + vr)) + ((vl - l.exactSum) + (vr - r.exactSum)) := by ring
      rw [h1]
      linarith [abs_add_le (v - (vl + vr)) ((vl - l.exactSum) + (vr - r.exactSum)),
        abs_add_le (vl - l.exactSum) (vr - r.exactSum)]
    have habs : |vl + vr| ≤ |vl| + |vr| := abs_add_le vl vr
    simp only [SumTree.depth, SumTree.exactSum, SumTree.absSum, pow_succ]
    nlinarith

/-- Order-independent Higham summation theorem for binary summation trees. -/
theorem roundedEval_higham_bound {u : ℝ} (hu : 0 ≤ u) {t : SumTree ℝ} {v : ℝ}
    (hdu : (t.depth : ℝ) * u < 1) (heval : RoundedEval u t v) :
    |v - t.exactSum| ≤ highamGamma t.depth u * t.absSum :=
  le_trans (roundedEval_error_le_pow hu heval)
    (mul_le_mul_of_nonneg_right (higham_lemma_3_1 t.depth hu hdu) t.absSum_nonneg)

end FanAndHighamPreliminaries

section Binary32Preliminaries

namespace Binary32

/-- IEEE-754 `binary32` biased exponent field. -/
def exponent (w : ℕ) : ℕ := w / 2 ^ 23 % 256

/-- IEEE-754 `binary32` significand (with implicit leading bit for normal numbers). -/
def significand (w : ℕ) : ℕ := (if exponent w = 0 then 0 else 2 ^ 23) + w % 2 ^ 23

/-- Magnitude in integer units of `2⁻¹⁴⁹` (least subnormal). -/
def magnitude (w : ℕ) : ℕ := significand w * 2 ^ (exponent w - 1)

/-- Signed magnitude in integer ticks. -/
def signedMagnitude (negative : Bool) (n : ℕ) : ℤ := if negative then -(n : ℤ) else n

/-- Sign and unsigned finite magnitude encoding (stopping immediately before `+∞`). -/
abbrev FiniteWord := Bool × Fin 0x7f800000

def wordTicks (w : FiniteWord) : ℤ := signedMagnitude w.1 (magnitude w.2.val)
def realValue (w : FiniteWord) : ℝ := (wordTicks w : ℝ) / 2 ^ 149
def evenSignificand (w : FiniteWord) : Prop := w.2.val % 2 = 0

def Nearest (x : ℝ) (w : FiniteWord) : Prop :=
  ∀ v, (realValue w - x) ^ 2 ≤ (realValue v - x) ^ 2

theorem nearest_exists (x : ℝ) : ∃ w, Nearest x w := by
  obtain ⟨w, _, hw⟩ := Finset.exists_min_image (Finset.univ : Finset FiniteWord)
    (fun w => (realValue w - x) ^ 2) Finset.univ_nonempty
  exact ⟨w, fun v => hw v (Finset.mem_univ v)⟩

theorem nearestEven_exists (x : ℝ) : ∃ w, Nearest x w ∧
    ((∃ v, Nearest x v ∧ evenSignificand v) → evenSignificand w) := by
  classical
  by_cases h : ∃ v, Nearest x v ∧ evenSignificand v
  · obtain ⟨v, hv, he⟩ := h
    exact ⟨v, hv, fun _ => he⟩
  · obtain ⟨w, hw⟩ := nearest_exists x
    exact ⟨w, hw, fun he => False.elim (h he)⟩

/-- Nearest-even finite `binary32` word. -/
def nearestWord (x : ℝ) : FiniteWord := Classical.choose (nearestEven_exists x)

/-- Real value of the nearest-even finite `binary32` projection. -/
def project (x : ℝ) : ℝ := realValue (nearestWord x)

theorem nearestWord_spec (x : ℝ) : Nearest x (nearestWord x) ∧
    ((∃ v, Nearest x v ∧ evenSignificand v) → evenSignificand (nearestWord x)) :=
  Classical.choose_spec (nearestEven_exists x)

theorem project_monotone : Monotone project := by
  intro x y hxy
  rcases hxy.lt_or_eq with h | rfl
  · by_contra! hrev
    have h₁ := (nearestWord_spec x).1 (nearestWord y)
    have h₂ := (nearestWord_spec y).1 (nearestWord x)
    change (project x - x) ^ 2 ≤ (project y - x) ^ 2 at h₁
    change (project y - y) ^ 2 ≤ (project x - y) ^ 2 at h₂
    nlinarith [mul_pos (sub_pos.mpr h) (sub_pos.mpr hrev)]
  · exact le_rfl

@[simp] theorem project_fixes_word (w : FiniteWord) : project (realValue w) = realValue w := by
  have h := (nearestWord_spec (realValue w)).1 w
  change (project (realValue w) - realValue w) ^ 2 ≤ (realValue w - realValue w) ^ 2 at h
  have hz : (project (realValue w) - realValue w) ^ 2 = 0 :=
    le_antisymm (by simpa using h) (sq_nonneg _)
  exact sub_eq_zero.mp (sq_eq_zero_iff.mp hz)

structure Adjacent (l r : FiniteWord) : Prop where
  lt : realValue l < realValue r
  outside : ∀ v, realValue v ≤ realValue l ∨ realValue r ≤ realValue v

private theorem nearest_midpoint_iff {l r : FiniteWord} (adj : Adjacent l r) (w : FiniteWord) :
    Nearest ((realValue l + realValue r) / 2) w ↔
      realValue w = realValue l ∨ realValue w = realValue r := by
  constructor
  · intro h
    have hw := h l
    rcases adj.outside w with hl | hr
    · left
      by_contra hne
      have hlt := lt_of_le_of_ne hl hne
      nlinarith [mul_pos (sub_pos.mpr hlt) (sub_pos.mpr (hlt.trans adj.lt))]
    · right
      by_contra hne
      have hlt := lt_of_le_of_ne hr (Ne.symm hne)
      nlinarith [mul_pos (sub_pos.mpr hlt) (sub_pos.mpr (adj.lt.trans hlt))]
  · intro h v
    rcases adj.outside v with hv | hv
    · have hp := mul_nonneg (sub_nonneg.mpr hv) (sub_nonneg.mpr (hv.trans adj.lt.le))
      rcases h with h | h <;> rw [h] <;> nlinarith
    · have hp := mul_nonneg (sub_nonneg.mpr hv) (sub_nonneg.mpr (adj.lt.le.trans hv))
      rcases h with h | h <;> rw [h] <;> nlinarith

private theorem project_midpoint_of_left_even {l r : FiniteWord} (adj : Adjacent l r)
    (hl : evenSignificand l) (hr : ∀ w, realValue w = realValue r → ¬ evenSignificand w) :
    project ((realValue l + realValue r) / 2) = realValue l := by
  let x := (realValue l + realValue r) / 2
  obtain ⟨hn, he⟩ := nearestWord_spec x
  have hlmin : Nearest x l := (nearest_midpoint_iff adj l).mpr (Or.inl rfl)
  rcases (nearest_midpoint_iff adj _).mp hn with h | h
  · exact h
  · exact False.elim ((hr _ h) (he ⟨l, hlmin, hl⟩))

private theorem project_midpoint_of_right_even {l r : FiniteWord} (adj : Adjacent l r)
    (hr : evenSignificand r) (hl : ∀ w, realValue w = realValue l → ¬ evenSignificand w) :
    project ((realValue l + realValue r) / 2) = realValue r := by
  let x := (realValue l + realValue r) / 2
  obtain ⟨hn, he⟩ := nearestWord_spec x
  have hrmin : Nearest x r := (nearest_midpoint_iff adj r).mpr (Or.inr rfl)
  rcases (nearest_midpoint_iff adj _).mp hn with h | h
  · exact False.elim ((hl _ h) (he ⟨r, hrmin, hr⟩))
  · exact h

private def extendedMagnitude (w : ℕ) : ℕ :=
  ((if w / 8388608 = 0 then 0 else 8388608) + w % 8388608) * 2 ^ (w / 8388608 - 1)

private theorem extended_eq {w : ℕ} (hw : w < 0x7f800000) :
    magnitude w = extendedMagnitude w := by
  have he : exponent w = w / 8388608 := by
    change w / 8388608 % 256 = _
    exact Nat.mod_eq_of_lt (by omega)
  simp only [magnitude, significand, he, extendedMagnitude]
  rfl

private theorem extended_strict : StrictMono extendedMagnitude := by
  apply strictMono_nat_of_lt_succ
  intro w
  by_cases h : w % 8388608 + 1 < 8388608
  · have he : (w + 1) / 8388608 = w / 8388608 := by omega
    have hf : (w + 1) % 8388608 = w % 8388608 + 1 := by omega
    simp only [extendedMagnitude, he, hf]
    exact Nat.mul_lt_mul_of_pos_right (by omega) (by positivity)
  · have he : (w + 1) / 8388608 = w / 8388608 + 1 := by omega
    have hf : (w + 1) % 8388608 = 0 := by omega
    have hf' : w % 8388608 = 8388607 := by omega
    by_cases he0 : w / 8388608 = 0
    · norm_num [extendedMagnitude, he, hf, hf', he0]
    · have hpow : (2 : ℕ) ^ (w / 8388608) = 2 ^ (w / 8388608 - 1) * 2 := by
        conv_lhs => rw [show w / 8388608 = (w / 8388608 - 1) + 1 by omega]
        rw [pow_succ]
      simp only [extendedMagnitude, he, hf, hf', he0, ↓reduceIte, Nat.add_one_ne_zero,
        Nat.add_sub_cancel, Nat.add_zero]
      rw [hpow]
      have hpos : 0 < (2 : ℕ) ^ (w / 8388608 - 1) := by positivity
      omega

private theorem positive_value_strict : StrictMono (fun i : Fin 0x7f800000 => realValue (false, i)) := by
  intro i j h
  have hm : magnitude i.val < magnitude j.val := by
    rw [extended_eq i.isLt, extended_eq j.isLt]
    exact extended_strict h
  change (magnitude i.val : ℝ) / 2 ^ 149 < (magnitude j.val : ℝ) / 2 ^ 149
  exact (div_lt_div_iff_of_pos_right (by positivity)).mpr (by exact_mod_cast hm)

private theorem positive_value_nonneg (i : Fin 0x7f800000) : 0 ≤ realValue (false, i) := by
  change 0 ≤ (magnitude i.val : ℝ) / 2 ^ 149
  positivity

private theorem negative_value (i : Fin 0x7f800000) : realValue (true, i) = -realValue (false, i) := by
  simp [realValue, wordTicks, signedMagnitude, neg_div]

private theorem abs_realValue (w : FiniteWord) : |realValue w| = realValue (false, w.2) := by
  obtain ⟨sign, i⟩ := w
  cases sign <;> simp [negative_value, abs_of_nonneg (positive_value_nonneg i)]

private theorem magnitude_rank_eq_of_value_eq {u v : FiniteWord} (h : realValue u = realValue v) :
    u.2 = v.2 :=
  positive_value_strict.injective (by simpa only [abs_realValue] using congrArg abs h)

private theorem positive_adjacent (i : ℕ) (hi : i + 1 < 0x7f800000) :
    Adjacent (false, ⟨i, by omega⟩) (false, ⟨i + 1, hi⟩) := by
  constructor
  · exact positive_value_strict (by change i < i + 1; omega)
  · rintro ⟨sign, k⟩
    cases sign with
    | true =>
      left
      rw [negative_value]
      exact (neg_nonpos.mpr (positive_value_nonneg k)).trans (positive_value_nonneg _)
    | false =>
      rcases le_or_gt k.val i with h | h
      · exact Or.inl (positive_value_strict.monotone h)
      · exact Or.inr (positive_value_strict.monotone (show i + 1 ≤ k.val by omega))

private theorem positive_midpoint (i : ℕ) (hi : i + 1 < 0x7f800000) :
    let lo : FiniteWord := (false, ⟨i, by omega⟩)
    let up : FiniteWord := (false, ⟨i + 1, hi⟩)
    project ((realValue lo + realValue up) / 2) = if i % 2 = 0 then realValue lo else realValue up := by
  dsimp only
  by_cases h : i % 2 = 0
  · rw [if_pos h]
    apply project_midpoint_of_left_even (positive_adjacent i hi) h
    intro w he
    have hw := congrArg Fin.val (magnitude_rank_eq_of_value_eq he)
    change w.2.val % 2 ≠ 0
    change w.2.val = i + 1 at hw
    omega
  · rw [if_neg h]
    apply project_midpoint_of_right_even (positive_adjacent i hi) (show (i + 1) % 2 = 0 by omega)
    intro w he
    have hw := congrArg Fin.val (magnitude_rank_eq_of_value_eq he)
    change w.2.val % 2 ≠ 0
    change w.2.val = i at hw
    omega

private theorem project_in_bracket {l r : FiniteWord} (adj : Adjacent l r) {x : ℝ}
    (lo : realValue l ≤ x) (hi : x ≤ realValue r) :
    project x = if 2 * x < realValue l + realValue r then realValue l
      else if realValue l + realValue r < 2 * x then realValue r
      else project ((realValue l + realValue r) / 2) := by
  have lp : realValue l ≤ project x := by simpa using project_monotone lo
  have pr : project x ≤ realValue r := by simpa using project_monotone hi
  have edge : project x = realValue l ∨ project x = realValue r := by
    rcases adj.outside (nearestWord x) with hl | hr
    · exact Or.inl (le_antisymm hl lp)
    · exact Or.inr (le_antisymm pr hr)
  split
  · rename_i hx
    rcases edge with h | h
    · exact h
    · have hn := (nearestWord_spec x).1 l
      change (project x - x) ^ 2 ≤ _ at hn
      rw [h] at hn
      nlinarith [mul_pos (sub_pos.mpr adj.lt) (sub_pos.mpr hx)]
  · split
    · rename_i hx
      rcases edge with h | h
      · have hn := (nearestWord_spec x).1 r
        change (project x - x) ^ 2 ≤ _ at hn
        rw [h] at hn
        nlinarith [mul_pos (sub_pos.mpr adj.lt) (sub_pos.mpr hx)]
      · exact h
    · congr 1
      linarith

theorem project_positive_cell (i : ℕ) (hi : i + 1 < 0x7f800000) (x : ℝ) :
    let lo : FiniteWord := (false, ⟨i, by omega⟩)
    let up : FiniteWord := (false, ⟨i + 1, hi⟩)
    realValue lo ≤ x → x ≤ realValue up →
    project x = if 2 * x < realValue lo + realValue up then realValue lo
      else if realValue lo + realValue up < 2 * x then realValue up
      else if i % 2 = 0 then realValue lo else realValue up := by
  intro lo up hl hu
  have h := project_in_bracket (positive_adjacent i hi) hl hu
  rw [positive_midpoint i hi] at h
  exact h

end Binary32

/-- Native IEEE-754 `binary32` RNE addition via `Binary32.project`. -/
def flAdd32 (x y : ℝ) : ℝ := Binary32.project (x + y)

/-- Native IEEE-754 `binary32` RNE multiplication via `Binary32.project`. -/
def flMul32 (x y : ℝ) : ℝ := Binary32.project (x * y)

/-- Native IEEE-754 `binary32` fused multiply-add (single rounding) via `Binary32.project`. -/
def flFMA32 (a b c : ℝ) : ℝ := Binary32.project (a * b + c)

/-- Evaluate a `SumTree ℝ` using native IEEE-754 `binary32` RNE addition. -/
def evalFl32 : SumTree ℝ → ℝ
  | .leaf a => a
  | .add l r => flAdd32 (evalFl32 l) (evalFl32 r)

private lemma realValue_word_zero : Binary32.realValue (false, ⟨0x00000000, by decide⟩) = 0 := by
  have ht : Binary32.wordTicks (false, ⟨0x00000000, by decide⟩) = 0 := by decide
  rw [Binary32.realValue, ht]; norm_num

private lemma realValue_word_one : Binary32.realValue (false, ⟨0x3f800000, by decide⟩) = 1 := by
  have ht : Binary32.wordTicks (false, ⟨0x3f800000, by decide⟩) = (2 ^ 149 : ℤ) := by decide
  rw [Binary32.realValue, ht]; norm_num

private lemma realValue_word_onePrev :
    Binary32.realValue (false, ⟨0x3f7fffff, by decide⟩) = 1 - (2 : ℝ) ^ (-24 : ℤ) := by
  have ht : Binary32.wordTicks (false, ⟨0x3f7fffff, by decide⟩) = ((2 ^ 24 - 1 : ℕ) * 2 ^ 125 : ℤ) := by
    decide
  rw [Binary32.realValue, ht]; norm_num

private lemma realValue_word_threeQuarters :
    Binary32.realValue (false, ⟨0x3f400000, by decide⟩) = (3 / 4 : ℝ) := by
  have ht : Binary32.wordTicks (false, ⟨0x3f400000, by decide⟩) = (3 * 2 ^ 147 : ℤ) := by decide
  rw [Binary32.realValue, ht]; norm_num

private lemma realValue_word_negQuarter :
    Binary32.realValue (true, ⟨0x3e800000, by decide⟩) = -(1 / 4 : ℝ) := by
  have ht : Binary32.wordTicks (true, ⟨0x3e800000, by decide⟩) = -(2 ^ 147 : ℤ) := by decide
  rw [Binary32.realValue, ht]; norm_num

private lemma realValue_word_2pow24 :
    Binary32.realValue (false, ⟨0x4b800000, by decide⟩) = (2 ^ 24 : ℝ) := by
  have ht : Binary32.wordTicks (false, ⟨0x4b800000, by decide⟩) = (2 ^ 173 : ℤ) := by decide
  rw [Binary32.realValue, ht]; norm_num

private lemma realValue_word_2pow24_next :
    Binary32.realValue (false, ⟨0x4b800001, by decide⟩) = (2 ^ 24 : ℝ) + 2 := by
  have ht : Binary32.wordTicks (false, ⟨0x4b800001, by decide⟩) = ((2 ^ 23 + 1 : ℕ) * 2 ^ 150 : ℤ) := by
    decide
  rw [Binary32.realValue, ht]; norm_num

private lemma realValue_word_neg2powNeg46 :
    Binary32.realValue (true, ⟨0x28800000, by decide⟩) = -((2 : ℝ) ^ (-46 : ℤ)) := by
  have ht : Binary32.wordTicks (true, ⟨0x28800000, by decide⟩) = -(2 ^ 103 : ℤ) := by decide
  rw [Binary32.realValue, ht]; norm_num

private lemma project_2pow24_add_half :
    Binary32.project ((2 ^ 24 : ℝ) + (1 / 2 : ℝ)) = (2 ^ 24 : ℝ) := by
  have hcell := Binary32.project_positive_cell 0x4b800000 (by decide) ((2 ^ 24 : ℝ) + 1 / 2)
  dsimp only at hcell
  rw [realValue_word_2pow24, realValue_word_2pow24_next] at hcell
  rw [hcell (by norm_num) (by norm_num)]
  norm_num

private lemma project_unfused_mul_eq_one :
    Binary32.project ((1 + (2 : ℝ) ^ (-23 : ℤ)) * (1 - (2 : ℝ) ^ (-23 : ℤ))) = 1 := by
  have hcell := Binary32.project_positive_cell 0x3f7fffff (by decide)
    ((1 + (2 : ℝ) ^ (-23 : ℤ)) * (1 - (2 : ℝ) ^ (-23 : ℤ)))
  dsimp only at hcell
  rw [realValue_word_onePrev, realValue_word_one] at hcell
  rw [hcell (by norm_num) (by norm_num)]
  norm_num

def flipTreeLTR : SumTree ℝ :=
  .add (.add (.add (.add (.leaf (2 ^ 24)) (.leaf (1 / 2))) (.leaf (1 / 2)))
    (.leaf (-(2 ^ 24)))) (.leaf (-(1 / 4)))

def flipTreeGrouped : SumTree ℝ :=
  .add (.add (.leaf (2 ^ 24)) (.leaf (-(2 ^ 24))))
    (.add (.add (.leaf (1 / 2)) (.leaf (1 / 2))) (.leaf (-(1 / 4))))

theorem binary32_parenthesization_sign_flip :
    flipTreeLTR.exactSum = 3 / 4 ∧
    flipTreeGrouped.exactSum = 3 / 4 ∧
    evalFl32 flipTreeGrouped = 3 / 4 ∧
    evalFl32 flipTreeLTR = -(1 / 4) ∧
    evalFl32 flipTreeLTR < 0 ∧
    0 < evalFl32 flipTreeGrouped := by
  have hp0 : Binary32.project 0 = 0 := by
    have h := Binary32.project_fixes_word (false, ⟨0x00000000, by decide⟩)
    rwa [realValue_word_zero] at h
  have hp1 : Binary32.project 1 = 1 := by
    have h := Binary32.project_fixes_word (false, ⟨0x3f800000, by decide⟩)
    rwa [realValue_word_one] at h
  have hp34 : Binary32.project (3 / 4 : ℝ) = 3 / 4 := by
    have h := Binary32.project_fixes_word (false, ⟨0x3f400000, by decide⟩)
    rwa [realValue_word_threeQuarters] at h
  have hpm14 : Binary32.project (-(1 / 4 : ℝ)) = -(1 / 4) := by
    have h := Binary32.project_fixes_word (true, ⟨0x3e800000, by decide⟩)
    rwa [realValue_word_negQuarter] at h
  have hgrp : evalFl32 flipTreeGrouped = 3 / 4 := by
    simp only [flipTreeGrouped, evalFl32, flAdd32]
    have h1 : (2 ^ 24 : ℝ) + -(2 ^ 24 : ℝ) = 0 := by ring
    have h2 : (1 / 2 : ℝ) + 1 / 2 = 1 := by norm_num
    have h3 : (1 : ℝ) + -(1 / 4 : ℝ) = 3 / 4 := by norm_num
    have h4 : (0 : ℝ) + 3 / 4 = 3 / 4 := by norm_num
    rw [h1, hp0, h2, hp1, h3, hp34, h4, hp34]
  have hltr : evalFl32 flipTreeLTR = -(1 / 4) := by
    simp only [flipTreeLTR, evalFl32, flAdd32]
    have h1 : (2 ^ 24 : ℝ) + -(2 ^ 24 : ℝ) = 0 := by ring
    have h2 : (0 : ℝ) + -(1 / 4 : ℝ) = -(1 / 4) := by norm_num
    rw [project_2pow24_add_half, project_2pow24_add_half, h1, hp0, h2, hpm14]
  refine ⟨by norm_num [flipTreeLTR, SumTree.exactSum],
    by norm_num [flipTreeGrouped, SumTree.exactSum], hgrp, hltr, by linarith, by linarith⟩

theorem binary32_fma_toggle_argmax_flip :
    let a : ℝ := 1 + (2 : ℝ) ^ (-23 : ℤ)
    let b : ℝ := 1 - (2 : ℝ) ^ (-23 : ℤ)
    let c : ℝ := -1
    let L2 : ℝ := -((2 : ℝ) ^ (-47 : ℤ))
    (a * b + c < L2) ∧
    (flFMA32 a b c < L2) ∧
    (L2 < flAdd32 (flMul32 a b) c) := by
  intro a b c L2
  have hp0 : Binary32.project 0 = 0 := by
    have h := Binary32.project_fixes_word (false, ⟨0x00000000, by decide⟩)
    rwa [realValue_word_zero] at h
  have hpm46 : Binary32.project (-((2 : ℝ) ^ (-46 : ℤ))) = -((2 : ℝ) ^ (-46 : ℤ)) := by
    have h := Binary32.project_fixes_word (true, ⟨0x28800000, by decide⟩)
    rwa [realValue_word_neg2powNeg46] at h
  have hexact : a * b + c = -((2 : ℝ) ^ (-46 : ℤ)) := by
    dsimp only [a, b, c]; norm_num
  have hfma : flFMA32 a b c = -((2 : ℝ) ^ (-46 : ℤ)) := by
    unfold flFMA32
    rw [hexact, hpm46]
  have hunf : flAdd32 (flMul32 a b) c = 0 := by
    unfold flAdd32 flMul32
    rw [show a * b = (1 + (2 : ℝ) ^ (-23 : ℤ)) * (1 - (2 : ℝ) ^ (-23 : ℤ)) from rfl,
      project_unfused_mul_eq_one]
    dsimp only [c]
    norm_num [hp0]
  have hpow : (2 : ℝ) ^ (-46 : ℤ) = 2 * (2 : ℝ) ^ (-47 : ℤ) := by norm_num
  have hpos : (0 : ℝ) < (2 : ℝ) ^ (-47 : ℤ) := by positivity
  refine ⟨?_, ?_, ?_⟩
  · rw [hexact]; dsimp only [L2]; linarith
  · rw [hfma]; dsimp only [L2]; linarith
  · rw [hunf]; dsimp only [L2]; linarith

end Binary32Preliminaries

section CoverChartNerveAndCSPPreliminaries

/-- Decision cell (preimage) of class `y` under decision function `D : E → Y`. -/
def decisionCell {E Y : Type*} (D : E → Y) (y : Y) : Set E :=
  {x : E | D x = y}

/-- Multi-class strict winner predicate: `s y x` strictly beats every rival `j ≠ y`. -/
def IsStrictWinner {E Y : Type*} (s : Y → E → ℝ) (y : Y) (x : E) : Prop :=
  ∀ j : Y, j ≠ y → s j x < s y x

/-- Multi-class winner margin `min_{j ≠ y} (s_y(x) - s_j(x))`. -/
def winnerMargin {E Y : Type*} [Fintype Y] [DecidableEq Y]
    (s : Y → E → ℝ) (y : Y) (hy : (Finset.univ.erase y).Nonempty) (x : E) : ℝ :=
  (Finset.univ.erase y).inf' hy (fun j => s y x - s j x)

/-- A labeled family of closed metric balls indexed by `I`. -/
structure BallCover (E : Type*) [NormedAddCommGroup E] (Y I : Type*) where
  center : I → E
  radius : I → ℝ
  label : I → Y

/-- Per-ball certified Lipschitz margin slack `M_i(c_i) - L r_i`. -/
def ballSlack {E Y I : Type*} [NormedAddCommGroup E]
    (M : I → E → ℝ) (L : ℝ) (C : BallCover E Y I) (i : I) : ℝ :=
  M i (C.center i) - L * C.radius i

/-- Topological perturbation stability radius `η* = min_{i ∈ S} (M_i(c_i) - L r_i)`. -/
def coverStabilityRadius {E Y I : Type*} [NormedAddCommGroup E]
    (M : I → E → ℝ) (L : ℝ) (C : BallCover E Y I)
    (S : Finset I) (hS : S.Nonempty) : ℝ :=
  S.inf' hS (ballSlack M L C)

private theorem multiclass_winnerMargin_pos_iff {E Y : Type*} [Fintype Y] [DecidableEq Y]
    (s : Y → E → ℝ) (y : Y) (hy : (Finset.univ.erase y).Nonempty) (x : E) :
    0 < winnerMargin s y hy x ↔ IsStrictWinner s y x := by
  unfold winnerMargin IsStrictWinner; rw [Finset.lt_inf'_iff]
  exact ⟨fun h j hj => by linarith [h j (Finset.mem_erase.mpr ⟨hj, Finset.mem_univ j⟩)],
    fun h j hj => by linarith [h j (Finset.mem_erase.mp hj).1]⟩

private theorem multiclass_winnerMargin_lipschitz {E Y : Type*} [NormedAddCommGroup E]
    [Fintype Y] [DecidableEq Y]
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

theorem multiclass_score_perturbation_stability {E Y I : Type*} [NormedAddCommGroup E]
    [Fintype Y] [DecidableEq Y]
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
        winnerMargin a (C.label i) (hy (C.label i)) x -
          winnerMargin b (C.label i) (hy (C.label i)) x < η :=
      fun a b hab => by
        obtain ⟨j₀, hj₀, hmin⟩ :=
          Finset.exists_mem_eq_inf' (hy (C.label i)) (fun j => b (C.label i) x - b j x)
        have hle_a : winnerMargin a (C.label i) (hy (C.label i)) x ≤ a (C.label i) x - a j₀ x :=
          Finset.inf'_le (fun j => a (C.label i) x - a j x) hj₀
        have hwb : winnerMargin b (C.label i) (hy (C.label i)) x = b (C.label i) x - b j₀ x := hmin
        linarith [(abs_lt.mp (hab (C.label i))).2, (abs_lt.mp (hab j₀)).1]
    rw [abs_lt]
    exact ⟨by linarith [hone s s' (fun c => by rw [abs_sub_comm]; exact hpert i hi x hx c)],
      hone s' s (hpert i hi x hx)⟩
  intro i hi x hx
  have hLipM := multiclass_winnerMargin_lipschitz s (C.label i) (hy (C.label i)) hLip x (C.center i)
  have hdist : ‖x - C.center i‖ ≤ C.radius i := by rwa [Metric.mem_closedBall, dist_eq_norm] at hx
  have hdev : |M i x - M i (C.center i)| ≤ (2 * L_s) * C.radius i :=
    le_trans hLipM (mul_le_mul_of_nonneg_left hdist (by linarith))
  have hη_le : coverStabilityRadius M (2 * L_s) C S hS ≤ M i (C.center i) - (2 * L_s) * C.radius i :=
    Finset.inf'_le (ballSlack M (2 * L_s) C) hi
  have hpos : 0 < M' i x := by linarith [(abs_le.mp hdev).1, (abs_lt.mp (hpertM i hi x hx)).1]
  exact (multiclass_winnerMargin_pos_iff s' (C.label i) (hy (C.label i)) x).mp hpos

/-- An operation `f : (ι → D) → D` is a polymorphism of a relation `R ⊆ (α → D)`. -/
def IsPolymorphism {ι α D : Type*} (f : (ι → D) → D) (R : Set (α → D)) : Prop :=
  ∀ s : ι → α → D, (∀ i : ι, s i ∈ R) → (fun a : α => f (fun i : ι => s i a)) ∈ R

/-- Global sections of a finite-arity constraint presheaf `(scope, allowed)`. -/
def CSPGlobalSections {V C D : Type*} {arity : ℕ}
    (scope : C → Fin arity → V) (allowed : C → Set (Fin arity → D)) : Set (V → D) :=
  {x | ∀ c : C, (fun j : Fin arity => x (scope c j)) ∈ allowed c}

theorem globalSections_closed_under_polymorphism {V C D ι : Type*} {arity : ℕ}
    (scope : C → Fin arity → V) (allowed : C → Set (Fin arity → D))
    (f : (ι → D) → D) (hpoly : ∀ c : C, IsPolymorphism f (allowed c)) :
    IsPolymorphism f (CSPGlobalSections scope allowed) :=
  fun s hs c => hpoly c (fun i j => s i (scope c j)) (fun i => hs i c)

/-- Positive `1-in-3-SAT` local relation: exactly one of the three Boolean coordinates is `true`. -/
def oneInThreeRel : Set (Fin 3 → Bool) :=
  {t | (if t 0 then 1 else 0) + (if t 1 then 1 else 0) + (if t 2 then 1 else 0) = (1 : ℕ)}

def basisTuple0 : Fin 3 → Bool := ![true, false, false]
def basisTuple1 : Fin 3 → Bool := ![false, true, false]

/-- A local directional affine-tube chart for a map `Φ_hat : E → F` on `closedBall center radius`. -/
structure LocalDirectionalChart (E F : Type*)
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F] where
  center : E
  radius : ℝ
  outCenter : F
  diff : E →L[ℝ] F
  slack : ℝ
  radius_nonneg : 0 ≤ radius
  slack_nonneg : 0 ≤ slack

def LocalDirectionalChart.SoundFor {E F : Type*}
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    (C : LocalDirectionalChart E F) (Φ_hat : E → F) : Prop :=
  ∀ x ∈ Metric.closedBall C.center C.radius,
    ‖Φ_hat x - C.outCenter - C.diff (x - C.center)‖ ≤ C.slack

/-- A certified atlas of overlapping local directional charts with strict local winner certificates. -/
structure CertifiedChartAtlas (E F Y ι : Type*)
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F] where
  chart : ι → LocalDirectionalChart E F
  win : ι → Y
  hostRep : E → F
  score : Y → E → ℝ
  decide : E → Y
  sound : ∀ i : ι, (chart i).SoundFor hostRep
  strictWin : ∀ i : ι, ∀ x ∈ Metric.closedBall (chart i).center (chart i).radius,
    IsStrictWinner score (win i) x
  decide_eq_of_strictWin : ∀ (x : E) (y : Y), IsStrictWinner score y x → decide x = y

def CertifiedChartAtlas.ballSet {E F Y ι : Type*}
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    (A : CertifiedChartAtlas E F Y ι) (i : ι) : Set E :=
  Metric.closedBall (A.chart i).center (A.chart i).radius

theorem CertifiedChartAtlas.mem_decisionCell {E F Y ι : Type*}
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    (A : CertifiedChartAtlas E F Y ι) (i : ι) :
    A.ballSet i ⊆ decisionCell A.decide (A.win i) := fun x hx =>
  A.decide_eq_of_strictWin x (A.win i) (A.strictWin i x hx)

/-- Čech nerve simplex predicate: the intersection over `S` is nonempty. -/
def CechSimplex {X ι : Type*} (U : ι → Set X) (S : Finset ι) : Prop :=
  (⋂ i ∈ S, U i).Nonempty

/-- All nonempty simplices in the Čech nerve of a finite cover `U`. -/
def nerveNonemptySimplices {X ι : Type*} [Fintype ι] [DecidableEq ι] (U : ι → Set X) :
    Finset (Finset ι) :=
  @Finset.filter (Finset ι) (fun S => S.Nonempty ∧ CechSimplex U S) (Classical.decPred _)
    Finset.univ

/-- Abstract finite simplicial complex predicate. -/
def IsSimplicialComplex {ι : Type*} (K : Finset (Finset ι)) : Prop :=
  ∅ ∉ K ∧ ∀ ⦃T S : Finset ι⦄, T ∈ K → S.Nonempty → S ⊆ T → S ∈ K

theorem nerve_isSimplicialComplex {X ι : Type*} [Fintype ι] [DecidableEq ι] (U : ι → Set X) :
    IsSimplicialComplex (nerveNonemptySimplices U) := by
  classical
  refine ⟨?_, fun T S hT hSne hST => ?_⟩
  · simp [nerveNonemptySimplices]
  · simp only [nerveNonemptySimplices, Finset.mem_filter, Finset.mem_univ, true_and] at hT ⊢
    obtain ⟨x, hx⟩ := hT.2
    exact ⟨hSne, x, Set.mem_iInter₂.mpr fun i hi => Set.mem_iInter₂.mp hx i (hST hi)⟩

abbrev SimplicialCochain {ι : Type*} (K : Finset (Finset ι)) (q : ℕ) : Type _ :=
  EuclideanSpace ℝ {S : Finset ι // S ∈ K ∧ S.card = q + 1}

def faceSimplex {ι : Type*} [LinearOrder ι] {K : Finset (Finset ι)}
    (hK : IsSimplicialComplex K) {q : ℕ}
    (τ : {S : Finset ι // S ∈ K ∧ S.card = q + 2}) (j : Fin (q + 2)) :
    {S : Finset ι // S ∈ K ∧ S.card = q + 1} :=
  let v := τ.1.orderEmbOfFin τ.2.2 j
  have hv : v ∈ τ.1 := Finset.orderEmbOfFin_mem τ.1 τ.2.2 j
  have hcard : (τ.1.erase v).card = q + 1 := by rw [Finset.card_erase_of_mem hv, τ.2.2]; omega
  ⟨τ.1.erase v, hK.2 τ.2.1 (Finset.card_pos.mp (by omega)) (Finset.erase_subset v τ.1), hcard⟩

def simplicialCoboundary {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K : Finset (Finset ι)) (hK : IsSimplicialComplex K) (q : ℕ) :
    SimplicialCochain K q →ₗ[ℝ] SimplicialCochain K (q + 1) where
  toFun ω := (EuclideanSpace.equiv _ ℝ).symm fun τ =>
    ∑ j : Fin (q + 2), (-1 : ℝ) ^ (j : ℕ) * ω (faceSimplex hK τ j)
  map_add' _ _ := by ext τ; simp [mul_add, Finset.sum_add_distrib]
  map_smul' _ _ := by ext τ; simp [mul_left_comm, Finset.mul_sum]

/-- Exact `q`-th real simplicial Betti number `β_q(K) = dim(ker d_q) - dim(range d_{q-1})`. -/
def simplicialBetti {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K : Finset (Finset ι)) (hK : IsSimplicialComplex K) : ℕ → ℕ
  | 0 => Module.finrank ℝ (LinearMap.ker (simplicialCoboundary K hK 0))
  | q + 1 =>
      Module.finrank ℝ (LinearMap.ker (simplicialCoboundary K hK (q + 1))) -
        Module.finrank ℝ (LinearMap.range (simplicialCoboundary K hK q))

end CoverChartNerveAndCSPPreliminaries

section SwiGLUAndRMSNormPreliminaries

/-- Exact real SiLU activation `z / (1 + exp(-z))`. -/
def siluReal (z : ℝ) : ℝ :=
  z / (1 + Real.exp (-z))

/-- Standard dot product `∑_j u_j v_j` on `Fin n → ℝ`. -/
def vecDot {n : ℕ} (u v : Fin n → ℝ) : ℝ :=
  ∑ j : Fin n, u j * v j

theorem siluReal_abs_le_abs (z : ℝ) : |siluReal z| ≤ |z| := by
  unfold siluReal
  have hexp : 0 < Real.exp (-z) := Real.exp_pos (-z)
  have hden_gt : 1 < 1 + Real.exp (-z) := by linarith
  have hden_pos : 0 < 1 + Real.exp (-z) := by linarith
  rw [abs_div, abs_of_pos hden_pos, div_le_iff₀ hden_pos]
  nlinarith [abs_nonneg z]

theorem siluReal_sq_le_sq (z : ℝ) : (siluReal z) ^ 2 ≤ z ^ 2 := by
  rw [← sq_abs, ← sq_abs z]
  exact pow_le_pow_left₀ (abs_nonneg _) (siluReal_abs_le_abs z) 2

/-- Columnwise Kronecker (Khatri–Rao) product `A ⊙ B`. -/
def khatriRao {d₁ d₂ k : Type*} (A : Matrix d₁ k ℝ) (B : Matrix d₂ k ℝ) :
    Matrix (d₁ × d₂) k ℝ :=
  Matrix.of fun pq i => A pq.1 i * B pq.2 i

@[simp] theorem khatriRao_apply {d₁ d₂ k : Type*} (A : Matrix d₁ k ℝ) (B : Matrix d₂ k ℝ)
    (pq : d₁ × d₂) (i : k) :
    khatriRao A B pq i = A pq.1 i * B pq.2 i := rfl

theorem khatriRao_gram_eq_hadamard {d₁ d₂ k : Type*} [Fintype d₁] [Fintype d₂]
    (A : Matrix d₁ k ℝ) (B : Matrix d₂ k ℝ) (i j : k) :
    ((khatriRao A B)ᵀ * khatriRao A B) i j = (Aᵀ * A) i j * (Bᵀ * B) i j := by
  simp only [Matrix.mul_apply, Matrix.transpose_apply, khatriRao_apply, Fintype.sum_prod_type]
  rw [Finset.sum_mul]
  refine Finset.sum_congr rfl fun p _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun q _ => by ring

private theorem kron_self_norm_sq {n : ℕ} (x : Fin n → ℝ) :
    (∑ a : Fin n, ∑ b : Fin n, (x a * x b) ^ 2) = (∑ a : Fin n, (x a) ^ 2) ^ 2 := by
  calc (∑ a : Fin n, ∑ b : Fin n, (x a * x b) ^ 2)
      = ∑ a : Fin n, ∑ b : Fin n, (x a) ^ 2 * (x b) ^ 2 := by
          refine Finset.sum_congr rfl fun a _ =>
            Finset.sum_congr rfl fun b _ => mul_pow (x a) (x b) 2
    _ = ∑ a : Fin n, (x a) ^ 2 * (∑ b : Fin n, (x b) ^ 2) := by
          refine Finset.sum_congr rfl fun a _ => (Finset.mul_sum _ _ _).symm
    _ = (∑ a : Fin n, (x a) ^ 2) * (∑ b : Fin n, (x b) ^ 2) := (Finset.sum_mul _ _ _).symm
    _ = (∑ a : Fin n, (x a) ^ 2) ^ 2 := (sq _).symm

private theorem transpose_op_norm_sq_le_of_gram_le {M p : Type*} [Fintype M] [Fintype p]
    (K : Matrix M p ℝ) (lam : ℝ) (hlam_nn : 0 ≤ lam)
    (hgram : ∀ z : p → ℝ,
      (∑ i : p, ∑ j : p, z i * (K.transpose * K) i j * z j) ≤ lam * (∑ i : p, (z i) ^ 2))
    (u : M → ℝ) :
    (∑ i : p, (∑ m : M, K m i * u m) ^ 2) ≤ lam * (∑ m : M, (u m) ^ 2) := by
  let z : p → ℝ := fun i => ∑ m : M, K m i * u m
  change (∑ i : p, (z i) ^ 2) ≤ lam * (∑ m : M, (u m) ^ 2)
  by_cases hz0 : (∑ i : p, (z i) ^ 2) = 0
  · rw [hz0]
    exact mul_nonneg hlam_nn (Finset.sum_nonneg fun _ _ => sq_nonneg _)
  · have hz_pos : 0 < ∑ i : p, (z i) ^ 2 :=
      lt_of_le_of_ne (Finset.sum_nonneg fun _ _ => sq_nonneg _) (Ne.symm hz0)
    have hinner : (∑ i : p, (z i) ^ 2) = ∑ m : M, (∑ i : p, K m i * z i) * u m := by
      calc (∑ i : p, (z i) ^ 2)
          = ∑ i : p, z i * (∑ m : M, K m i * u m) :=
              Finset.sum_congr rfl fun i _ => sq (z i)
        _ = ∑ i : p, ∑ m : M, z i * (K m i * u m) :=
              Finset.sum_congr rfl fun i _ => Finset.mul_sum _ _ _
        _ = ∑ m : M, ∑ i : p, z i * (K m i * u m) := Finset.sum_comm
        _ = ∑ m : M, (∑ i : p, K m i * z i) * u m := by
              refine Finset.sum_congr rfl fun m _ => ?_
              rw [Finset.sum_mul]
              refine Finset.sum_congr rfl fun i _ => by ring
    have hKz_sq :
        (∑ m : M, (∑ i : p, K m i * z i) ^ 2) =
          ∑ i : p, ∑ j : p, z i * (K.transpose * K) i j * z j := by
      simp only [Matrix.mul_apply, Matrix.transpose_apply, sq]
      calc (∑ m : M, (∑ i : p, K m i * z i) * (∑ j : p, K m j * z j))
          = ∑ m : M, ∑ i : p, ∑ j : p, (K m i * z i) * (K m j * z j) := by
              refine Finset.sum_congr rfl fun m _ => ?_
              rw [Finset.sum_mul]
              refine Finset.sum_congr rfl fun i _ => Finset.mul_sum _ _ _
        _ = ∑ i : p, ∑ m : M, ∑ j : p, (K m i * z i) * (K m j * z j) := Finset.sum_comm
        _ = ∑ i : p, ∑ j : p, ∑ m : M, (K m i * z i) * (K m j * z j) :=
              Finset.sum_congr rfl fun i _ => Finset.sum_comm
        _ = ∑ i : p, ∑ j : p, z i * (∑ m : M, K m i * K m j) * z j := by
              refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
              have hms := Finset.mul_sum (Finset.univ : Finset M) (fun m => K m i * K m j) (z i)
              have hsm := Finset.sum_mul (Finset.univ : Finset M)
                (fun m => z i * (K m i * K m j)) (z j)
              rw [hms, hsm]
              refine Finset.sum_congr rfl fun m _ => by ring
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
      (fun m : M => ∑ i : p, K m i * z i) u
    rw [← hinner, hKz_sq] at hcs
    have hstep : ((∑ i : p, (z i) ^ 2)) ^ 2 ≤
        (lam * (∑ i : p, (z i) ^ 2)) * (∑ m : M, (u m) ^ 2) :=
      hcs.trans (mul_le_mul_of_nonneg_right (hgram z) (Finset.sum_nonneg fun _ _ => sq_nonneg _))
    have hrewrite : (lam * (∑ i : p, (z i) ^ 2)) * (∑ m : M, (u m) ^ 2) =
        (∑ i : p, (z i) ^ 2) * (lam * (∑ m : M, (u m) ^ 2)) := by ring
    rw [sq, hrewrite] at hstep
    exact le_of_mul_le_mul_left hstep hz_pos

theorem swiglu_khatriRao_hadamard_pruning_sq_bound {p n m : ℕ}
    (Wg Wu : Matrix (Fin p) (Fin n) ℝ) (Wd : Fin m → Fin p → ℝ)
    (lam_kr lam_d R : ℝ) (hlkr : 0 ≤ lam_kr) (hld : 0 ≤ lam_d) (_hR : 0 ≤ R)
    (hkr_gram : ∀ z : Fin p → ℝ,
      (∑ i : Fin p, ∑ j : Fin p,
        z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j) ≤
        lam_kr * (∑ i : Fin p, (z i) ^ 2))
    (hd_op : ∀ v : Fin p → ℝ,
      (∑ k : Fin m, (∑ i : Fin p, Wd k i * v i) ^ 2) ≤ lam_d * (∑ i : Fin p, (v i) ^ 2))
    (x : Fin n → ℝ) (hx : (∑ j : Fin n, (x j) ^ 2) ≤ R ^ 2) :
    (∑ k : Fin m, (∑ i : Fin p,
      Wd k i * (siluReal (∑ j : Fin n, Wg i j * x j) * (∑ j : Fin n, Wu i j * x j))) ^ 2) ≤
      lam_d * lam_kr * R ^ 4 := by
  let K : Matrix (Fin n × Fin n) (Fin p) ℝ := khatriRao Wg.transpose Wu.transpose
  have hK_gram : ∀ z : Fin p → ℝ,
      (∑ i : Fin p, ∑ j : Fin p, z i * (K.transpose * K) i j * z j) ≤
        lam_kr * (∑ i : Fin p, (z i) ^ 2) := by
    intro z
    have hEq : (∑ i : Fin p, ∑ j : Fin p, z i * (K.transpose * K) i j * z j) =
        ∑ i : Fin p, ∑ j : Fin p,
          z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j := by
      refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
      have hkr := khatriRao_gram_eq_hadamard Wg.transpose Wu.transpose i j
      simp only [Matrix.transpose_transpose] at hkr
      rw [hkr]
    rw [hEq]
    exact hkr_gram z
  let u_xx : Fin n × Fin n → ℝ := fun ab => x ab.1 * x ab.2
  have hdual := transpose_op_norm_sq_le_of_gram_le K lam_kr hlkr hK_gram u_xx
  have hK_dot : ∀ i : Fin p,
      (∑ ab : Fin n × Fin n, K ab i * u_xx ab) =
        (∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b) := by
    intro i
    dsimp [K, u_xx]
    rw [Fintype.sum_prod_type, Finset.sum_mul]
    refine Finset.sum_congr rfl fun a _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun b _ => by ring
  let v : Fin p → ℝ := fun i =>
    siluReal (∑ j : Fin n, Wg i j * x j) * (∑ j : Fin n, Wu i j * x j)
  have hv_le_K : (∑ i : Fin p, (v i) ^ 2) ≤
      ∑ i : Fin p, (∑ ab : Fin n × Fin n, K ab i * u_xx ab) ^ 2 := by
    refine Finset.sum_le_sum fun i _ => ?_
    rw [hK_dot i]
    dsimp [v]
    rw [mul_pow, mul_pow]
    exact mul_le_mul_of_nonneg_right (siluReal_sq_le_sq _) (sq_nonneg _)
  have huxx_norm : (∑ ab : Fin n × Fin n, (u_xx ab) ^ 2) ≤ R ^ 4 := by
    dsimp [u_xx]
    rw [Fintype.sum_prod_type, kron_self_norm_sq x]
    have hsq_nn : 0 ≤ ∑ a : Fin n, (x a) ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
    calc ((∑ a : Fin n, (x a) ^ 2)) ^ 2
        ≤ (R ^ 2) ^ 2 := pow_le_pow_left₀ hsq_nn hx 2
      _ = R ^ 4 := by ring
  calc (∑ k : Fin m, (∑ i : Fin p, Wd k i * v i) ^ 2)
      ≤ lam_d * (∑ i : Fin p, (v i) ^ 2) := hd_op v
    _ ≤ lam_d * (∑ i : Fin p, (∑ ab : Fin n × Fin n, K ab i * u_xx ab) ^ 2) :=
        mul_le_mul_of_nonneg_left hv_le_K hld
    _ ≤ lam_d * (lam_kr * (∑ ab : Fin n × Fin n, (u_xx ab) ^ 2)) :=
        mul_le_mul_of_nonneg_left hdual hld
    _ ≤ lam_d * (lam_kr * R ^ 4) :=
        mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left huxx_norm hlkr) hld
    _ = lam_d * lam_kr * R ^ 4 := by ring

theorem rmsnorm_weighted_output_saturation {d : ℕ}
    (h γ : Fin d → ℝ) (Γ ε : ℝ)
    (hε : 0 < ε) (_hΓ : 0 ≤ Γ) (hγ : ∀ j : Fin d, |γ j| ≤ Γ) :
    (∑ j : Fin d, (γ j * h j) ^ 2 * ((d : ℝ) / ((∑ i : Fin d, (h i) ^ 2) + (d : ℝ) * ε))) ≤
      (d : ℝ) * Γ ^ 2 := by
  by_cases hd0 : d = 0
  · subst hd0
    simp
  · have hd_pos : 0 < (d : ℝ) := Nat.cast_pos.mpr (Nat.pos_of_ne_zero hd0)
    set S := ∑ i : Fin d, (h i) ^ 2
    have hS_nn : 0 ≤ S := Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hden_pos : 0 < S + (d : ℝ) * ε := by nlinarith
    have hratio_nn : 0 ≤ (d : ℝ) / (S + (d : ℝ) * ε) := div_nonneg hd_pos.le hden_pos.le
    have hsum_le : (∑ j : Fin d, (γ j * h j) ^ 2) ≤ Γ ^ 2 * S := by
      rw [Finset.mul_sum]
      refine Finset.sum_le_sum fun j _ => ?_
      rw [mul_pow]
      have hgj_sq : (γ j) ^ 2 ≤ Γ ^ 2 := by
        have hsq := pow_le_pow_left₀ (abs_nonneg (γ j)) (hγ j) 2
        rwa [sq_abs] at hsq
      exact mul_le_mul_of_nonneg_right hgj_sq (sq_nonneg (h j))
    rw [← Finset.sum_mul]
    calc (∑ j : Fin d, (γ j * h j) ^ 2) * ((d : ℝ) / (S + (d : ℝ) * ε))
        ≤ (Γ ^ 2 * S) * ((d : ℝ) / (S + (d : ℝ) * ε)) :=
          mul_le_mul_of_nonneg_right hsum_le hratio_nn
      _ ≤ (Γ ^ 2 * (S + (d : ℝ) * ε)) * ((d : ℝ) / (S + (d : ℝ) * ε)) := by
          refine mul_le_mul_of_nonneg_right ?_ hratio_nn
          exact mul_le_mul_of_nonneg_left (by nlinarith) (sq_nonneg Γ)
      _ = (d : ℝ) * Γ ^ 2 := by
          field_simp [hden_pos.ne']

end SwiGLUAndRMSNormPreliminaries

/-! ## Section 2: Hahn–Jordan Split, Nonnegative Trees, Binary32 Ball Warranty & Join Polymorphism -/

section HahnJordanSplit

variable {ι : Type*}

/-- Non-negative positive branch `f⁺(i) = max(f(i), 0)` of a contribution fan. -/
def posBranch (f : ι → ℝ) (i : ι) : ℝ :=
  max (f i) 0

/-- Non-negative opposing branch `f⁻(i) = max(-f(i), 0)` of a contribution fan. -/
def negBranch (f : ι → ℝ) (i : ι) : ℝ :=
  max (-f i) 0

/-- Exact margin conservation under Hahn–Jordan split: `M(f) = M(f⁺) - M(f⁻)`. -/
theorem fanMargin_eq_posBranch_sub_negBranch (s : Finset ι) (f : ι → ℝ) :
    fanMargin s f = fanMargin s (posBranch f) - fanMargin s (negBranch f) :=
  (posMass_sub_negMass s f).symm

/-- **Positive-Branch Zero-Cancellation Optimality:** whenever `0 < fanMargin s (posBranch f)`,
the positive branch achieves the universal minimum condition number `kappa = 1`. -/
theorem posBranch_kappa_eq_one {s : Finset ι} {f : ι → ℝ}
    (hpos : 0 < fanMargin s (posBranch f)) :
    kappa s (posBranch f) = 1 :=
  (kappa_eq_one_iff_nonneg hpos).mpr fun i _ => le_max_right (f i) 0

/-- **Negative-Branch Zero-Cancellation Optimality:** whenever `0 < fanMargin s (negBranch f)`,
the negative branch achieves the universal minimum condition number `kappa = 1`. -/
theorem negBranch_kappa_eq_one {s : Finset ι} {f : ι → ℝ}
    (hpos : 0 < fanMargin s (negBranch f)) :
    kappa s (negBranch f) = 1 :=
  (kappa_eq_one_iff_nonneg hpos).mpr fun i _ => le_max_right (-f i) 0

theorem posBranch_flipRadius_eq_one {s : Finset ι} {f : ι → ℝ}
    (hpos : 0 < fanMargin s (posBranch f)) :
    flipRadius s (posBranch f) = 1 :=
  (flipRadius_eq_one_iff_nonneg hpos).mpr fun i _ => le_max_right (f i) 0

theorem negBranch_flipRadius_eq_one {s : Finset ι} {f : ι → ℝ}
    (hpos : 0 < fanMargin s (negBranch f)) :
    flipRadius s (negBranch f) = 1 :=
  (flipRadius_eq_one_iff_nonneg hpos).mpr fun i _ => le_max_right (-f i) 0

end HahnJordanSplit

section NonnegTreeFloatExactness

/-- **Unconditional Floating-Point Sign Exactness of Zero-Cancellation Trees:**
for any binary summation tree `t` with `t.absSum = t.exactSum > 0` and `highamGamma t.depth u < 1`,
every IEEE-754 rounded tree evaluation `RoundedEval u t v` satisfies `0 < v` regardless of
reduction order. -/
theorem nonneg_tree_order_independent_float_pos (t : SumTree ℝ) (u v : ℝ)
    (ht_abs : t.absSum = t.exactSum) (hpos : 0 < t.exactSum)
    (hu : 0 ≤ u) (hnu : (t.depth : ℝ) * u < 1) (hgam : highamGamma t.depth u < 1)
    (heval : RoundedEval u t v) :
    0 < v := by
  have herr := roundedEval_higham_bound hu hnu heval
  rw [ht_abs] at herr
  have hlt : highamGamma t.depth u * t.exactSum < 1 * t.exactSum :=
    mul_lt_mul_of_pos_right hgam hpos
  linarith [(abs_le.mp herr).1]

/-- **Two-Branch Hahn–Jordan Tree Subtraction Positivity:**
evaluating `t_pos` and `t_neg` (`absSum = exactSum` on each) by arbitrary `RoundedEval u` trees
and rounding the single final subtraction `|v_tot - (v_pos - v_neg)| ≤ u * |v_pos - v_neg|` (`u < 1`)
guarantees `0 < v_tot` whenever `γ_p * P + γ_n * N < P - N`. -/
theorem jordan_two_tree_rounded_diff_pos (t_pos t_neg : SumTree ℝ)
    (u v_pos v_neg v_tot : ℝ)
    (hp_abs : t_pos.absSum = t_pos.exactSum) (hn_abs : t_neg.absSum = t_neg.exactSum)
    (hu0 : 0 ≤ u) (hu1 : u < 1)
    (hnp : (t_pos.depth : ℝ) * u < 1) (hnn : (t_neg.depth : ℝ) * u < 1)
    (hev_p : RoundedEval u t_pos v_pos) (hev_n : RoundedEval u t_neg v_neg)
    (hsub : |v_tot - (v_pos - v_neg)| ≤ u * |v_pos - v_neg|)
    (hmargin : highamGamma t_pos.depth u * t_pos.exactSum +
      highamGamma t_neg.depth u * t_neg.exactSum < t_pos.exactSum - t_neg.exactSum) :
    0 < v_tot := by
  have hp_err := roundedEval_higham_bound hu0 hnp hev_p
  have hn_err := roundedEval_higham_bound hu0 hnn hev_n
  rw [hp_abs] at hp_err
  rw [hn_abs] at hn_err
  have hdiff_pos : 0 < v_pos - v_neg := by
    linarith [(abs_le.mp hp_err).1, (abs_le.mp hn_err).2]
  rw [abs_of_pos hdiff_pos] at hsub
  have h1u : 0 < (1 - u) * (v_pos - v_neg) := mul_pos (by linarith) hdiff_pos
  linarith [(abs_le.mp hsub).1]

end NonnegTreeFloatExactness

section QuantizedTreeBallCoverWarranty

/-- **Coupled `Binary32.project` Quantization & Tree-Summation Dot-Product Envelope:**
quantizing weights via `Binary32.project` (`|project(w_j) - w_j| ≤ δ_q`) and summing products
`project(w_j) * x_j` on `|x_j| ≤ B` via any `RoundedEval u` tree obeys the total error bound
`d * B * δ_q + highamGamma t.depth u * B * ∑_j (|w_j| + δ_q)`. -/
theorem b32_quantized_tree_dot_error_envelope {d : ℕ} (w x : Fin d → ℝ)
    (B δ_q u v : ℝ) (_hB : 0 ≤ B) (hδ : 0 ≤ δ_q) (hu : 0 ≤ u)
    (hx : ∀ j : Fin d, |x j| ≤ B)
    (hq : ∀ j : Fin d, |Binary32.project (w j) - w j| ≤ δ_q)
    (t : SumTree ℝ) (hnu : (t.depth : ℝ) * u < 1)
    (ht_ex : t.exactSum = ∑ j : Fin d, Binary32.project (w j) * x j)
    (ht_abs : t.absSum = ∑ j : Fin d, |Binary32.project (w j) * x j|)
    (heval : RoundedEval u t v) :
    |v - ∑ j : Fin d, w j * x j| ≤
      (d : ℝ) * B * δ_q + highamGamma t.depth u * B * (∑ j : Fin d, (|w j| + δ_q)) := by
  have hq_sum : |∑ j : Fin d, Binary32.project (w j) * x j - ∑ j : Fin d, w j * x j| ≤
      (d : ℝ) * B * δ_q := by
    rw [← Finset.sum_sub_distrib]
    calc
      |∑ j : Fin d, (Binary32.project (w j) * x j - w j * x j)|
          ≤ ∑ j : Fin d, |Binary32.project (w j) * x j - w j * x j| := Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ _j : Fin d, (δ_q * B) := by
          refine Finset.sum_le_sum fun j _ => ?_
          have hrew : Binary32.project (w j) * x j - w j * x j =
              (Binary32.project (w j) - w j) * x j := by ring
          rw [hrew, abs_mul]
          exact mul_le_mul (hq j) (hx j) (abs_nonneg _) hδ
      _ = (d : ℝ) * B * δ_q := by
          simp [Finset.sum_const, nsmul_eq_mul]
          ring
  have habs_le : t.absSum ≤ B * (∑ j : Fin d, (|w j| + δ_q)) := by
    rw [ht_abs, Finset.mul_sum]
    refine Finset.sum_le_sum fun j _ => ?_
    rw [abs_mul, mul_comm B]
    have hw_abs : |Binary32.project (w j)| ≤ |w j| + δ_q := by
      have htri : |Binary32.project (w j)| ≤ |Binary32.project (w j) - w j| + |w j| := by
        simpa [sub_add_cancel] using abs_add_le (Binary32.project (w j) - w j) (w j)
      linarith [hq j]
    exact mul_le_mul hw_abs (hx j) (abs_nonneg _) (by positivity)
  have htree := roundedEval_higham_bound hu hnu heval
  have hgam_nn : 0 ≤ highamGamma t.depth u := highamGamma_nonneg hu hnu
  have htree' : |v - t.exactSum| ≤ highamGamma t.depth u * (B * ∑ j : Fin d, (|w j| + δ_q)) :=
    le_trans htree (mul_le_mul_of_nonneg_left habs_le hgam_nn)
  rw [ht_ex] at htree'
  have htri : |v - ∑ j : Fin d, w j * x j| ≤
      |v - ∑ j : Fin d, Binary32.project (w j) * x j| +
        |∑ j : Fin d, Binary32.project (w j) * x j - ∑ j : Fin d, w j * x j| := by
    simpa [sub_add_sub_cancel] using
      abs_add_le (v - ∑ j : Fin d, Binary32.project (w j) * x j)
        (∑ j : Fin d, Binary32.project (w j) * x j - ∑ j : Fin d, w j * x j)
  linarith

/-- **Global `BallCover` Preservation for `Binary32` Quantized + Tree-Rounded Classifiers:**
certifies `IsStrictWinner s_fl (C.label i) x` across every ball `i ∈ S` whenever the per-class
quantization + tree-rounding envelope clears `coverStabilityRadius / 2`. -/
theorem b32_quantized_tree_cover_strictWinner
    {E Y I : Type*} [NormedAddCommGroup E] [Fintype Y] [DecidableEq Y]
    {s_ideal s_fl : Y → E → ℝ} {C : BallCover E Y I} {S : Finset I} (hS : S.Nonempty)
    (hy : ∀ y : Y, (Finset.univ.erase y).Nonempty)
    {L_s ε_fl : ℝ} (hL : 0 ≤ L_s)
    (hLip : ∀ c : Y, ∀ x₁ x₂ : E, |s_ideal c x₁ - s_ideal c x₂| ≤ L_s * ‖x₁ - x₂‖)
    (herr : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ∀ c : Y,
      |s_fl c x - s_ideal c x| ≤ ε_fl)
    (hbudget : ε_fl <
      coverStabilityRadius (fun j => winnerMargin s_ideal (C.label j) (hy (C.label j)))
        (2 * L_s) C S hS / 2) :
    ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      IsStrictWinner s_fl (C.label i) x :=
  multiclass_score_perturbation_stability hS hy hL hLip
    (fun i hi x hx c => lt_of_le_of_lt (herr i hi x hx c) hbudget)

end QuantizedTreeBallCoverWarranty

section JoinPolymorphismGluing

/-- Binary supremum operation `(b₀, b₁) ↦ max b₀ b₁` on any linear order. -/
def binaryMaxOp {D : Type*} [LinearOrder D] (b : Fin 2 → D) : D :=
  max (b 0) (b 1)

/-- Coordinatewise `max` of two global sections remains a global section whenever every
local constraint admits `binaryMaxOp` as a polymorphism. -/
theorem globalSections_closed_under_coordMax {V C D : Type*} [LinearOrder D] {arity : ℕ}
    (scope : C → Fin arity → V) (allowed : C → Set (Fin arity → D))
    (hjoin : ∀ c : C, IsPolymorphism binaryMaxOp (allowed c))
    {x y : V → D} (hx : x ∈ CSPGlobalSections scope allowed)
    (hy : y ∈ CSPGlobalSections scope allowed) :
    (fun v : V => max (x v) (y v)) ∈ CSPGlobalSections scope allowed := by
  have hpoly := globalSections_closed_under_polymorphism scope allowed binaryMaxOp hjoin
  simpa [binaryMaxOp] using hpoly ![x, y] (fun i => by fin_cases i <;> assumption)

private lemma finset_sup'_mem_globalSections {V C D : Type*} [LinearOrder D] {arity : ℕ}
    (scope : C → Fin arity → V) (allowed : C → Set (Fin arity → D))
    (hjoin : ∀ c : C, IsPolymorphism binaryMaxOp (allowed c))
    (S : Finset (V → D)) (hS : S.Nonempty)
    (hmem : ∀ z ∈ S, z ∈ CSPGlobalSections scope allowed) :
    (S.sup' hS id) ∈ CSPGlobalSections scope allowed := by
  classical
  induction hS using Finset.Nonempty.cons_induction with
  | singleton a =>
    simpa using hmem a (Finset.mem_singleton_self a)
  | cons a T haT hTne ih =>
    rw [Finset.sup'_cons hTne]
    have ha : a ∈ CSPGlobalSections scope allowed := hmem a (Finset.mem_cons_self a T)
    have hT : (T.sup' hTne id) ∈ CSPGlobalSections scope allowed :=
      ih (fun z hz => hmem z (Finset.mem_cons_of_mem hz))
    exact globalSections_closed_under_coordMax scope allowed hjoin ha hT

/-- **Join-Polymorphism Greatest Global Section:**
every non-empty finite-domain constraint specification closed under binary `max`
possesses a componentwise-greatest global realization `z_star ∈ CSPGlobalSections`. -/
theorem join_polymorphism_exists_greatest_global_section
    {V C D : Type*} [Fintype V] [Fintype D] [LinearOrder D] {arity : ℕ}
    (scope : C → Fin arity → V) (allowed : C → Set (Fin arity → D))
    (hjoin : ∀ c : C, IsPolymorphism (fun b : Fin 2 → D => max (b 0) (b 1)) (allowed c))
    (hne : (CSPGlobalSections scope allowed).Nonempty) :
    ∃ z_star ∈ CSPGlobalSections scope allowed,
      ∀ z ∈ CSPGlobalSections scope allowed, ∀ v : V, z v ≤ z_star v := by
  classical
  let S : Finset (V → D) := Finset.univ.filter (fun z => z ∈ CSPGlobalSections scope allowed)
  obtain ⟨z₀, hz₀⟩ := hne
  have hS_ne : S.Nonempty := ⟨z₀, Finset.mem_filter.mpr ⟨Finset.mem_univ z₀, hz₀⟩⟩
  let z_star : V → D := S.sup' hS_ne id
  have hz_mem : z_star ∈ CSPGlobalSections scope allowed :=
    finset_sup'_mem_globalSections scope allowed hjoin S hS_ne
      (fun z hz => (Finset.mem_filter.mp hz).2)
  refine ⟨z_star, hz_mem, fun z hz v => ?_⟩
  have hzS : z ∈ S := Finset.mem_filter.mpr ⟨Finset.mem_univ z, hz⟩
  exact (Finset.le_sup' (f := id) hzS) v

/-- Componentwise-greatest global section is **unique** whenever it exists. -/
theorem join_polymorphism_greatest_global_section_unique
    {V C D : Type*} [LinearOrder D] {arity : ℕ}
    (scope : C → Fin arity → V) (allowed : C → Set (Fin arity → D))
    {z₁ z₂ : V → D}
    (h₁ : z₁ ∈ CSPGlobalSections scope allowed)
    (h₂ : z₂ ∈ CSPGlobalSections scope allowed)
    (hmax₁ : ∀ z ∈ CSPGlobalSections scope allowed, ∀ v : V, z v ≤ z₁ v)
    (hmax₂ : ∀ z ∈ CSPGlobalSections scope allowed, ∀ v : V, z v ≤ z₂ v) :
    z₁ = z₂ :=
  funext fun v => le_antisymm (hmax₂ z₁ h₁ v) (hmax₁ z₂ h₂ v)

/-- **Non-Join-Polymorphic Contrast:** `oneInThreeRel` violates binary `max` polymorphism
(`max ![true,false,false] ![false,true,false] = ![true,true,false] ∉ oneInThreeRel`). -/
theorem oneInThreeRel_not_max_polymorphism :
    ¬ IsPolymorphism (fun b : Fin 2 → Bool => max (b 0) (b 1)) oneInThreeRel := by
  intro hpoly
  let s : Fin 2 → Fin 3 → Bool := ![basisTuple0, basisTuple1]
  have hs : ∀ i : Fin 2, s i ∈ oneInThreeRel := by
    intro i
    fin_cases i <;> simp [s, oneInThreeRel, basisTuple0, basisTuple1]
  have hout := hpoly s hs
  simp [oneInThreeRel, s, basisTuple0, basisTuple1] at hout

end JoinPolymorphismGluing

/-! ## Section 3: Multi-Stage Local Ball-Tube Composition, Pre-RMSNorm Saturation & Sharpness -/

section LocalBallTubePipeline

/-- Sequential evaluation of a `K`-stage pipeline `g : Fin K → (E → E)` from input `x₀`. -/
def stageChainEval {E : Type*} : ∀ {K : ℕ}, (Fin K → (E → E)) → E → E
  | 0, _, x₀ => x₀
  | K + 1, g, x₀ =>
      g (Fin.last K) (stageChainEval (fun i : Fin K => g i.castSucc) x₀)

private lemma tube_radius_nonneg :
    ∀ {K : ℕ} (R : Fin (K + 1) → ℝ) (L η : Fin K → ℝ),
      0 ≤ R 0 →
      (∀ k : Fin K, 0 ≤ L k) →
      (∀ k : Fin K, 0 ≤ η k) →
      (∀ k : Fin K, R k.succ = L k * R k.castSucc + η k) →
      ∀ j : Fin (K + 1), 0 ≤ R j
  | 0, R, _, _, hR0, _, _, _, j => by
      have hj : j = 0 := Fin.ext (by omega)
      rwa [hj]
  | K + 1, R, L, η, hR0, hL, hη, hR_step, j => by
      refine Fin.lastCases ?_ (fun i => ?_) j
      · have hprev := tube_radius_nonneg
          (fun i : Fin (K + 1) => R i.castSucc)
          (fun i : Fin K => L i.castSucc)
          (fun i : Fin K => η i.castSucc)
          hR0 (fun i => hL i.castSucc) (fun i => hη i.castSucc)
          (fun i => by
            have hs := hR_step i.castSucc
            simpa only [Fin.succ_castSucc] using hs)
          (Fin.last K)
        have hlast : Fin.last (K + 1) = (Fin.last K).succ := (Fin.succ_last K).symm
        rw [hlast, hR_step (Fin.last K)]
        exact add_nonneg (mul_nonneg (hL (Fin.last K)) hprev) (hη (Fin.last K))
      · exact tube_radius_nonneg
          (fun m : Fin (K + 1) => R m.castSucc)
          (fun m : Fin K => L m.castSucc)
          (fun m : Fin K => η m.castSucc)
          hR0 (fun m => hL m.castSucc) (fun m => hη m.castSucc)
          (fun m => by
            have hs := hR_step m.castSucc
            simpa only [Fin.succ_castSucc] using hs)
          i

/-- **Forwarded Ball-Tube Containment for the Ideal Pipeline:**
every stage output `stageChainEval g x₀` stays inside `closedBall (c_K) (R_K)`. -/
theorem stageChainEval_ideal_mem_tube {E : Type*} [NormedAddCommGroup E] :
    ∀ {K : ℕ} (g : Fin K → E → E) (c : Fin (K + 1) → E) (R : Fin (K + 1) → ℝ)
      (L η : Fin K → ℝ),
      0 ≤ R 0 →
      (∀ k : Fin K, 0 ≤ L k) →
      (∀ k : Fin K, 0 ≤ η k) →
      (∀ k : Fin K, c k.succ = g k (c k.castSucc)) →
      (∀ k : Fin K, R k.succ = L k * R k.castSucc + η k) →
      (∀ k : Fin K, ∀ x y : E,
        x ∈ Metric.closedBall (c k.castSucc) (R k.castSucc) →
        y ∈ Metric.closedBall (c k.castSucc) (R k.castSucc) →
        ‖g k x - g k y‖ ≤ L k * ‖x - y‖) →
      ∀ {x₀ : E}, x₀ ∈ Metric.closedBall (c 0) (R 0) →
        stageChainEval g x₀ ∈ Metric.closedBall (c (Fin.last K)) (R (Fin.last K))
  | 0, _, _, _, _, _, _, _, _, _, _, _, _, hx₀ => hx₀
  | K + 1, g, c, R, L, η, hR0, hL, hη, hc_step, hR_step, hLip, x₀, hx₀ => by
      let g' : Fin K → E → E := fun i => g i.castSucc
      let c' : Fin (K + 1) → E := fun i => c i.castSucc
      let R' : Fin (K + 1) → ℝ := fun i => R i.castSucc
      let L' : Fin K → ℝ := fun i => L i.castSucc
      let η' : Fin K → ℝ := fun i => η i.castSucc
      have hc' : ∀ i : Fin K, c' i.succ = g' i (c' i.castSucc) := fun i => by
        dsimp only [c', g']
        rw [Fin.castSucc_succ]
        exact hc_step i.castSucc
      have hR' : ∀ i : Fin K, R' i.succ = L' i * R' i.castSucc + η' i := fun i => by
        dsimp only [R', L', η']
        rw [Fin.castSucc_succ]
        exact hR_step i.castSucc
      have hLip' : ∀ i : Fin K, ∀ x y : E,
          x ∈ Metric.closedBall (c' i.castSucc) (R' i.castSucc) →
          y ∈ Metric.closedBall (c' i.castSucc) (R' i.castSucc) →
          ‖g' i x - g' i y‖ ≤ L' i * ‖x - y‖ :=
        fun i x y hx hy => hLip i.castSucc x y hx hy
      have hz_mem : stageChainEval g' x₀ ∈
          Metric.closedBall (c (Fin.last K).castSucc) (R (Fin.last K).castSucc) :=
        stageChainEval_ideal_mem_tube g' c' R' L' η' hR0
          (fun i => hL i.castSucc) (fun i => hη i.castSucc) hc' hR' hLip' hx₀
      have hRK_nn : 0 ≤ R (Fin.last K).castSucc :=
        tube_radius_nonneg R L η hR0 hL hη hR_step (Fin.last K).castSucc
      have hc_mem : c (Fin.last K).castSucc ∈
          Metric.closedBall (c (Fin.last K).castSucc) (R (Fin.last K).castSucc) :=
        Metric.mem_closedBall_self hRK_nn
      rw [Metric.mem_closedBall, dist_eq_norm] at hz_mem ⊢
      have hlast_c : c (Fin.last (K + 1)) = g (Fin.last K) (c (Fin.last K).castSucc) := by
        rw [← Fin.succ_last K]
        exact hc_step (Fin.last K)
      have hlast_R : R (Fin.last (K + 1)) =
          L (Fin.last K) * R (Fin.last K).castSucc + η (Fin.last K) := by
        rw [← Fin.succ_last K]
        exact hR_step (Fin.last K)
      rw [stageChainEval, hlast_c, hlast_R]
      have hstep := hLip (Fin.last K) (stageChainEval g' x₀) (c (Fin.last K).castSucc)
        (by rwa [Metric.mem_closedBall, dist_eq_norm]) hc_mem
      have hmul := mul_le_mul_of_nonneg_left hz_mem (hL (Fin.last K))
      linarith [hη (Fin.last K)]

/-- **Forwarded Ball-Tube Containment for the Compiled `Binary32` Pipeline:**
every perturbed output `stageChainEval g_hat x₀` also remains inside `closedBall (c_K) (R_K)`. -/
theorem stageChainEval_pert_mem_tube {E : Type*} [NormedAddCommGroup E] :
    ∀ {K : ℕ} (g g_hat : Fin K → E → E) (c : Fin (K + 1) → E) (R : Fin (K + 1) → ℝ)
      (L η : Fin K → ℝ),
      0 ≤ R 0 →
      (∀ k : Fin K, 0 ≤ L k) →
      (∀ k : Fin K, 0 ≤ η k) →
      (∀ k : Fin K, c k.succ = g k (c k.castSucc)) →
      (∀ k : Fin K, R k.succ = L k * R k.castSucc + η k) →
      (∀ k : Fin K, ∀ x y : E,
        x ∈ Metric.closedBall (c k.castSucc) (R k.castSucc) →
        y ∈ Metric.closedBall (c k.castSucc) (R k.castSucc) →
        ‖g k x - g k y‖ ≤ L k * ‖x - y‖) →
      (∀ k : Fin K, ∀ x ∈ Metric.closedBall (c k.castSucc) (R k.castSucc),
        ‖g_hat k x - g k x‖ ≤ η k) →
      ∀ {x₀ : E}, x₀ ∈ Metric.closedBall (c 0) (R 0) →
        stageChainEval g_hat x₀ ∈ Metric.closedBall (c (Fin.last K)) (R (Fin.last K))
  | 0, _, _, _, _, _, _, _, _, _, _, _, _, _, _, hx₀ => hx₀
  | K + 1, g, g_hat, c, R, L, η, hR0, hL, hη, hc_step, hR_step, hLip, herr, x₀, hx₀ => by
      let g' : Fin K → E → E := fun i => g i.castSucc
      let gh' : Fin K → E → E := fun i => g_hat i.castSucc
      let c' : Fin (K + 1) → E := fun i => c i.castSucc
      let R' : Fin (K + 1) → ℝ := fun i => R i.castSucc
      let L' : Fin K → ℝ := fun i => L i.castSucc
      let η' : Fin K → ℝ := fun i => η i.castSucc
      have hc' : ∀ i : Fin K, c' i.succ = g' i (c' i.castSucc) := fun i => by
        dsimp only [c', g']
        rw [Fin.castSucc_succ]
        exact hc_step i.castSucc
      have hR' : ∀ i : Fin K, R' i.succ = L' i * R' i.castSucc + η' i := fun i => by
        dsimp only [R', L', η']
        rw [Fin.castSucc_succ]
        exact hR_step i.castSucc
      have hzh_mem : stageChainEval gh' x₀ ∈
          Metric.closedBall (c (Fin.last K).castSucc) (R (Fin.last K).castSucc) :=
        stageChainEval_pert_mem_tube g' gh' c' R' L' η' hR0
          (fun i => hL i.castSucc) (fun i => hη i.castSucc) hc' hR'
          (fun i x y hx hy => hLip i.castSucc x y hx hy)
          (fun i x hx => herr i.castSucc x hx) hx₀
      have hRK_nn : 0 ≤ R (Fin.last K).castSucc :=
        tube_radius_nonneg R L η hR0 hL hη hR_step (Fin.last K).castSucc
      have hc_mem : c (Fin.last K).castSucc ∈
          Metric.closedBall (c (Fin.last K).castSucc) (R (Fin.last K).castSucc) :=
        Metric.mem_closedBall_self hRK_nn
      have hlast_c : c (Fin.last (K + 1)) = g (Fin.last K) (c (Fin.last K).castSucc) := by
        rw [← Fin.succ_last K]
        exact hc_step (Fin.last K)
      have hlast_R : R (Fin.last (K + 1)) =
          L (Fin.last K) * R (Fin.last K).castSucc + η (Fin.last K) := by
        rw [← Fin.succ_last K]
        exact hR_step (Fin.last K)
      rw [Metric.mem_closedBall, dist_eq_norm, stageChainEval, hlast_c, hlast_R]
      have htri : ‖g_hat (Fin.last K) (stageChainEval gh' x₀) -
            g (Fin.last K) (c (Fin.last K).castSucc)‖ ≤
          ‖g_hat (Fin.last K) (stageChainEval gh' x₀) -
            g (Fin.last K) (stageChainEval gh' x₀)‖ +
          ‖g (Fin.last K) (stageChainEval gh' x₀) -
            g (Fin.last K) (c (Fin.last K).castSucc)‖ := by
        simpa only [sub_add_sub_cancel] using
          norm_add_le
            (g_hat (Fin.last K) (stageChainEval gh' x₀) - g (Fin.last K) (stageChainEval gh' x₀))
            (g (Fin.last K) (stageChainEval gh' x₀) - g (Fin.last K) (c (Fin.last K).castSucc))
      have he := herr (Fin.last K) (stageChainEval gh' x₀) hzh_mem
      have hl := hLip (Fin.last K) (stageChainEval gh' x₀) (c (Fin.last K).castSucc) hzh_mem hc_mem
      rw [Metric.mem_closedBall, dist_eq_norm] at hzh_mem
      have hmul := mul_le_mul_of_nonneg_left hzh_mem (hL (Fin.last K))
      linarith

/-- **Local Ball-Tube Heterogeneous Suffix Drift Telescope:**
bounds `‖stageChainEval g_hat x₀ - stageChainEval g x₀‖` using purely ball-local Lipschitz and
discrepancy bounds along the forwarded tube `(c_k, R_k)`. -/
theorem stageChainEval_local_tube_drift_bound {E : Type*} [NormedAddCommGroup E] :
    ∀ {K : ℕ} (g g_hat : Fin K → E → E) (c : Fin (K + 1) → E) (R : Fin (K + 1) → ℝ)
      (L η : Fin K → ℝ),
      0 ≤ R 0 →
      (∀ k : Fin K, 0 ≤ L k) →
      (∀ k : Fin K, 0 ≤ η k) →
      (∀ k : Fin K, c k.succ = g k (c k.castSucc)) →
      (∀ k : Fin K, R k.succ = L k * R k.castSucc + η k) →
      (∀ k : Fin K, ∀ x y : E,
        x ∈ Metric.closedBall (c k.castSucc) (R k.castSucc) →
        y ∈ Metric.closedBall (c k.castSucc) (R k.castSucc) →
        ‖g k x - g k y‖ ≤ L k * ‖x - y‖) →
      (∀ k : Fin K, ∀ x ∈ Metric.closedBall (c k.castSucc) (R k.castSucc),
        ‖g_hat k x - g k x‖ ≤ η k) →
      ∀ {x₀ : E}, x₀ ∈ Metric.closedBall (c 0) (R 0) →
        ‖stageChainEval g_hat x₀ - stageChainEval g x₀‖ ≤
          ∑ k : Fin K, η k * (∏ j ∈ Finset.univ.filter (fun j : Fin K => k < j), L j)
  | 0, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _ => by simp [stageChainEval]
  | K + 1, g, g_hat, c, R, L, η, hR0, hL, hη, hc_step, hR_step, hLip, herr, x₀, hx₀ => by
      let g' : Fin K → E → E := fun i => g i.castSucc
      let gh' : Fin K → E → E := fun i => g_hat i.castSucc
      let c' : Fin (K + 1) → E := fun i => c i.castSucc
      let R' : Fin (K + 1) → ℝ := fun i => R i.castSucc
      let L' : Fin K → ℝ := fun i => L i.castSucc
      let η' : Fin K → ℝ := fun i => η i.castSucc
      have hc' : ∀ i : Fin K, c' i.succ = g' i (c' i.castSucc) := fun i => by
        dsimp only [c', g']
        rw [Fin.castSucc_succ]
        exact hc_step i.castSucc
      have hR' : ∀ i : Fin K, R' i.succ = L' i * R' i.castSucc + η' i := fun i => by
        dsimp only [R', L', η']
        rw [Fin.castSucc_succ]
        exact hR_step i.castSucc
      have hz_mem : stageChainEval g' x₀ ∈
          Metric.closedBall (c (Fin.last K).castSucc) (R (Fin.last K).castSucc) :=
        stageChainEval_ideal_mem_tube g' c' R' L' η' hR0
          (fun i => hL i.castSucc) (fun i => hη i.castSucc) hc' hR'
          (fun i x y hx hy => hLip i.castSucc x y hx hy) hx₀
      have hzh_mem : stageChainEval gh' x₀ ∈
          Metric.closedBall (c (Fin.last K).castSucc) (R (Fin.last K).castSucc) :=
        stageChainEval_pert_mem_tube g' gh' c' R' L' η' hR0
          (fun i => hL i.castSucc) (fun i => hη i.castSucc) hc' hR'
          (fun i x y hx hy => hLip i.castSucc x y hx hy)
          (fun i x hx => herr i.castSucc x hx) hx₀
      have ih := stageChainEval_local_tube_drift_bound g' gh' c' R' L' η' hR0
        (fun i => hL i.castSucc) (fun i => hη i.castSucc) hc' hR'
        (fun i x y hx hy => hLip i.castSucc x y hx hy)
        (fun i x hx => herr i.castSucc x hx) hx₀
      have hstep : ‖stageChainEval g_hat x₀ - stageChainEval g x₀‖ ≤
          L (Fin.last K) * ‖stageChainEval gh' x₀ - stageChainEval g' x₀‖ + η (Fin.last K) := by
        rw [stageChainEval, stageChainEval]
        have htri : ‖g_hat (Fin.last K) (stageChainEval gh' x₀) -
              g (Fin.last K) (stageChainEval g' x₀)‖ ≤
            ‖g_hat (Fin.last K) (stageChainEval gh' x₀) -
              g (Fin.last K) (stageChainEval gh' x₀)‖ +
            ‖g (Fin.last K) (stageChainEval gh' x₀) -
              g (Fin.last K) (stageChainEval g' x₀)‖ := by
          simpa only [sub_add_sub_cancel] using
            norm_add_le
              (g_hat (Fin.last K) (stageChainEval gh' x₀) - g (Fin.last K) (stageChainEval gh' x₀))
              (g (Fin.last K) (stageChainEval gh' x₀) - g (Fin.last K) (stageChainEval g' x₀))
        linarith [herr (Fin.last K) (stageChainEval gh' x₀) hzh_mem,
          hLip (Fin.last K) (stageChainEval gh' x₀) (stageChainEval g' x₀) hzh_mem hz_mem]
      have hmul := mul_le_mul_of_nonneg_left ih (hL (Fin.last K))
      have hsum_eq :
          (∑ k : Fin (K + 1),
              η k * (∏ j ∈ Finset.univ.filter (fun j : Fin (K + 1) => k < j), L j)) =
            L (Fin.last K) *
              (∑ i : Fin K,
                η i.castSucc *
                  (∏ j ∈ Finset.univ.filter (fun j : Fin K => i < j), L j.castSucc)) +
              η (Fin.last K) := by
        rw [Fin.sum_univ_castSucc,
          show Finset.univ.filter (fun j : Fin (K + 1) => Fin.last K < j) = ∅ by
            ext j; simp [not_lt.mpr (Fin.le_last j)],
          Finset.prod_empty, mul_one, Finset.mul_sum]
        congr 1
        refine Finset.sum_congr rfl fun i _ => ?_
        have hfilt : Finset.univ.filter (fun j : Fin (K + 1) => i.castSucc < j) =
            insert (Fin.last K)
              ((Finset.univ.filter (fun j : Fin K => i < j)).map Fin.castSuccEmb) := by
          ext j
          refine Fin.lastCases ?_ (fun m => ?_) j
          · simp [Fin.castSucc_lt_last]
          · simp [Fin.castSucc_ne_last]
        rw [hfilt, Finset.prod_insert (by simp [Fin.castSucc_ne_last]), Finset.prod_map]
        simp only [Fin.castSuccEmb_apply]
        ring
      rw [hsum_eq]
      linarith

end LocalBallTubePipeline

section PreRMSNormStageSaturation

/-- **`Pre-RMSNorm` Stagewise Khatri–Rao `SwiGLU` Pruning Saturation:**
preceding a `SwiGLU` stage by `RMSNorm_{γ,ε}` (`|γ_j| ≤ Γ`) bounds its pruned-neuron write norm
squared by `lam_d * lam_kr * (d * Γ²)²` uniformly for every upstream vector `h ∈ ℝ^d`. -/
theorem rmsnorm_swiglu_khatriRao_uniform_saturation_bound {p d m : ℕ}
    (Wg Wu : Matrix (Fin p) (Fin d) ℝ) (Wd : Fin m → Fin p → ℝ)
    (h γ : Fin d → ℝ) (Γ ε lam_kr lam_d : ℝ)
    (hε : 0 < ε) (hΓ : 0 ≤ Γ) (hγ : ∀ j : Fin d, |γ j| ≤ Γ)
    (hlkr : 0 ≤ lam_kr) (hld : 0 ≤ lam_d)
    (hkr_gram : ∀ z : Fin p → ℝ,
      (∑ i : Fin p, ∑ j : Fin p,
        z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j) ≤
        lam_kr * (∑ i : Fin p, (z i) ^ 2))
    (hd_op : ∀ v : Fin p → ℝ,
      (∑ k : Fin m, (∑ i : Fin p, Wd k i * v i) ^ 2) ≤ lam_d * (∑ i : Fin p, (v i) ^ 2)) :
    let s := Real.sqrt ((d : ℝ) / ((∑ i : Fin d, (h i) ^ 2) + (d : ℝ) * ε))
    let h_norm : Fin d → ℝ := fun j => γ j * h j * s
    (∑ k : Fin m,
      (∑ i : Fin p, Wd k i *
        (siluReal (∑ j : Fin d, Wg i j * h_norm j) * (∑ j : Fin d, Wu i j * h_norm j))) ^ 2) ≤
      lam_d * lam_kr * ((d : ℝ) * Γ ^ 2) ^ 2 := by
  intro s h_norm
  set R_sat : ℝ := Real.sqrt (d : ℝ) * Γ
  have hR_nn : 0 ≤ R_sat := mul_nonneg (Real.sqrt_nonneg _) hΓ
  have hR_sq : R_sat ^ 2 = (d : ℝ) * Γ ^ 2 := by
    dsimp only [R_sat]
    rw [mul_pow, Real.sq_sqrt (Nat.cast_nonneg d)]
  have hden_nn : 0 ≤ (d : ℝ) / ((∑ i : Fin d, (h i) ^ 2) + (d : ℝ) * ε) := by
    by_cases hd0 : d = 0
    · subst hd0; simp
    · have hd_pos : 0 < (d : ℝ) := Nat.cast_pos.mpr (Nat.pos_of_ne_zero hd0)
      have hS_nn : 0 ≤ ∑ i : Fin d, (h i) ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
      exact div_nonneg hd_pos.le (by nlinarith)
  have hs_sq : s ^ 2 = (d : ℝ) / ((∑ i : Fin d, (h i) ^ 2) + (d : ℝ) * ε) :=
    Real.sq_sqrt hden_nn
  have hnorm_sq : (∑ j : Fin d, (h_norm j) ^ 2) ≤ R_sat ^ 2 := by
    have hrew : (∑ j : Fin d, (h_norm j) ^ 2) =
        ∑ j : Fin d, (γ j * h j) ^ 2 * ((d : ℝ) / ((∑ i : Fin d, (h i) ^ 2) + (d : ℝ) * ε)) := by
      refine Finset.sum_congr rfl fun j _ => ?_
      dsimp only [h_norm]
      rw [mul_pow, hs_sq]
    rw [hrew, hR_sq]
    exact rmsnorm_weighted_output_saturation h γ Γ ε hε hΓ hγ
  have hbound := swiglu_khatriRao_hadamard_pruning_sq_bound Wg Wu Wd lam_kr lam_d R_sat
    hlkr hld hR_nn hkr_gram hd_op h_norm hnorm_sq
  have hR4 : R_sat ^ 4 = ((d : ℝ) * Γ ^ 2) ^ 2 := by
    calc R_sat ^ 4 = (R_sat ^ 2) ^ 2 := by ring
      _ = ((d : ℝ) * Γ ^ 2) ^ 2 := by rw [hR_sq]
  rwa [hR4] at hbound

end PreRMSNormStageSaturation

section MultiStageCoverWarranty

/-- **End-to-End Multi-Stage `Binary32` `BallCover` Strict-Winner Certificate:**
couples multi-stage representation drift `Δ_pipe` with quantized `Binary32` readout error `Δ_head`
to certify `IsStrictWinner` across every ball of `(S, C)`. -/
theorem multistage_b32_pipeline_cover_strictWinner
    {E₀ E_K Y I : Type*} [NormedAddCommGroup E₀] [NormedAddCommGroup E_K]
    [Fintype Y] [DecidableEq Y]
    {F_ideal F_b32 : E₀ → E_K} {s_head s_fl : Y → E_K → ℝ}
    {C : BallCover E₀ Y I} {S : Finset I} (hS : S.Nonempty)
    (hy : ∀ y : Y, (Finset.univ.erase y).Nonempty)
    {L_pipe L_head Δ_pipe Δ_head : ℝ} (hLp : 0 ≤ L_pipe) (hLh : 0 ≤ L_head)
    (hLip_pipe : ∀ x₁ x₂ : E₀, ‖F_ideal x₁ - F_ideal x₂‖ ≤ L_pipe * ‖x₁ - x₂‖)
    (hLip_head : ∀ c : Y, ∀ z₁ z₂ : E_K, |s_head c z₁ - s_head c z₂| ≤ L_head * ‖z₁ - z₂‖)
    (herr_pipe : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      ‖F_b32 x - F_ideal x‖ ≤ Δ_pipe)
    (herr_head : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ∀ c : Y,
      |s_fl c (F_b32 x) - s_head c (F_b32 x)| ≤ Δ_head)
    (hbudget : L_head * Δ_pipe + Δ_head <
      coverStabilityRadius
        (fun j => winnerMargin (fun c x => s_head c (F_ideal x)) (C.label j) (hy (C.label j)))
        (2 * (L_head * L_pipe)) C S hS / 2) :
    ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      IsStrictWinner (fun c z => s_fl c (F_b32 z)) (C.label i) x := by
  have hLip_comp : ∀ c : Y, ∀ x₁ x₂ : E₀,
      |s_head c (F_ideal x₁) - s_head c (F_ideal x₂)| ≤ (L_head * L_pipe) * ‖x₁ - x₂‖ :=
    fun c x₁ x₂ => by
      calc |s_head c (F_ideal x₁) - s_head c (F_ideal x₂)|
          ≤ L_head * ‖F_ideal x₁ - F_ideal x₂‖ := hLip_head c (F_ideal x₁) (F_ideal x₂)
        _ ≤ L_head * (L_pipe * ‖x₁ - x₂‖) :=
            mul_le_mul_of_nonneg_left (hLip_pipe x₁ x₂) hLh
        _ = (L_head * L_pipe) * ‖x₁ - x₂‖ := by ring
  have herr_comp : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ∀ c : Y,
      |s_fl c (F_b32 x) - s_head c (F_ideal x)| ≤ L_head * Δ_pipe + Δ_head :=
    fun i hi x hx c => by
      have htri : |s_fl c (F_b32 x) - s_head c (F_ideal x)| ≤
          |s_fl c (F_b32 x) - s_head c (F_b32 x)| +
            |s_head c (F_b32 x) - s_head c (F_ideal x)| := by
        simpa only [sub_add_sub_cancel] using
          abs_add_le (s_fl c (F_b32 x) - s_head c (F_b32 x))
            (s_head c (F_b32 x) - s_head c (F_ideal x))
      have hh := herr_head i hi x hx c
      have hp := le_trans (hLip_head c (F_b32 x) (F_ideal x))
        (mul_le_mul_of_nonneg_left (herr_pipe i hi x hx) hLh)
      linarith
  exact b32_quantized_tree_cover_strictWinner hS hy (mul_nonneg hLh hLp) hLip_comp herr_comp hbudget

/-- **Tightness of Suffix Lipschitz Margin Amplification:**
at exact equality `margin = 2 * (L_head * Δ_pipe)` with zero head rounding (`Δ_head = 0`),
upstream stage perturbation `Δ_pipe` amplified by `L_head` ties the rival class and destroys
`IsStrictWinner`. -/
theorem multistage_suffix_amplification_sharp_witness :
    ∃ (F_ideal F_pert : ℝ → ℝ) (s_head : Fin 2 → ℝ → ℝ) (L_head Δ_pipe : ℝ),
      0 < L_head ∧ 0 < Δ_pipe ∧
      (∀ c : Fin 2, ∀ z₁ z₂ : ℝ, |s_head c z₁ - s_head c z₂| ≤ L_head * |z₁ - z₂|) ∧
      (∀ x : ℝ, |F_pert x - F_ideal x| ≤ Δ_pipe) ∧
      IsStrictWinner (fun c x => s_head c (F_ideal x)) 0 0 ∧
      (s_head 0 (F_ideal 0) - s_head 1 (F_ideal 0) = 2 * (L_head * Δ_pipe)) ∧
      ¬ IsStrictWinner (fun c x => s_head c (F_pert x)) 0 0 := by
  refine ⟨fun x => x, fun x => x - 1 / 2,
    fun c z => if c = 0 then 2 * z + 1 else -(2 * z + 1), 2, 1 / 2,
    by norm_num, by norm_num, ?_, ?_, ?_, by norm_num, ?_⟩
  · intro c z₁ z₂
    fin_cases c <;> simp only [Fin.isValue, Fin.zero_eta, ↓reduceIte, Fin.mk_one, one_ne_zero]
    · have h : (2 * z₁ + 1) - (2 * z₂ + 1) = 2 * (z₁ - z₂) := by ring
      rw [h, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
    · have h : -(2 * z₁ + 1) - -(2 * z₂ + 1) = -(2 * (z₁ - z₂)) := by ring
      rw [h, abs_neg, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
  · intro x
    norm_num
  · intro j hj
    fin_cases j
    · exact absurd rfl hj
    · norm_num
  · intro hwin
    have h1 : (1 : Fin 2) ≠ 0 := by decide
    have hlt := hwin 1 h1
    norm_num at hlt

end MultiStageCoverWarranty

/-! ## Section 4: Hardware `q(0) = 0` Zero-Ghost Survival, BF16 Leakage & Continual Consolidation -/

section BF16QuantizationSurvival

/-- **Zero-Preserving Hardware Quantization Preserves Zero Cross-Slot Ghosts:**
whenever `q 0 = 0` (`BF16`/`FP16`/`FP32`/`FP8`), quantizing every weight entry of a disjoint-slot
`SwiGLU` layer maintains exact additive separation `F_{S₁}(x) + F_{S₂}(x)`. -/
theorem zero_preserving_quantizer_prune_and_graft_zero_ghost {k n m : ℕ}
    (q : ℝ → ℝ) (hq0 : q 0 = 0)
    (S₁ S₂ : Finset (Fin k)) (hdisj : Disjoint S₁ S₂)
    (Wg Wu : Fin k → Fin n → ℝ) (Wd : Fin m → Fin k → ℝ)
    (hzero_out : ∀ i : Fin k, i ∉ S₁ ∪ S₂ →
      (∀ j, Wg i j = 0) ∧ (∀ j, Wu i j = 0) ∧ (∀ o, Wd o i = 0))
    (x : Fin n → ℝ) (o : Fin m) :
    (∑ i : Fin k,
      q (Wd o i) * (siluReal (vecDot (fun j => q (Wg i j)) x) * vecDot (fun j => q (Wu i j)) x)) =
      (∑ i ∈ S₁,
        q (Wd o i) * (siluReal (vecDot (fun j => q (Wg i j)) x) * vecDot (fun j => q (Wu i j)) x)) +
      (∑ i ∈ S₂,
        q (Wd o i) * (siluReal (vecDot (fun j => q (Wg i j)) x) * vecDot (fun j => q (Wu i j)) x)) := by
  let term : Fin k → ℝ := fun i =>
    q (Wd o i) * (siluReal (vecDot (fun j => q (Wg i j)) x) * vecDot (fun j => q (Wu i j)) x)
  have hsplit := (Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Fin k))
    (fun i : Fin k => i ∈ S₁ ∪ S₂) term).symm
  dsimp [term] at hsplit
  rw [hsplit]
  have hfilt : Finset.univ.filter (fun i : Fin k => i ∈ S₁ ∪ S₂) = S₁ ∪ S₂ := by
    ext i
    simp
  rw [hfilt, Finset.sum_union hdisj]
  have hrest0 :
      (∑ i ∈ Finset.univ.filter (fun i => ¬(i ∈ S₁ ∪ S₂)),
        q (Wd o i) * (siluReal (vecDot (fun j => q (Wg i j)) x) * vecDot (fun j => q (Wu i j)) x)) = 0 := by
    refine Finset.sum_eq_zero fun i hi => ?_
    have hnot : i ∉ S₁ ∪ S₂ := (Finset.mem_filter.mp hi).2
    rcases hzero_out i hnot with ⟨_, _, hd0⟩
    rw [hd0 o, hq0, zero_mul]
  linarith

/-- **Rotated Subspace-Edit `BF16` (`u = 1/256`) Quantization Leakage Witness:**
orthogonal vectors `w₁ = ![1, 2]` and `w₂ = ![2, -1]` satisfy `⟨w₁, w₂⟩ = 0` over `ℝ`, yet a
zero-preserving `1/256`-relative-error quantizer breaks orthogonality (`⟨q(w₁), w₂⟩ = 1/128 ≠ 0`). -/
theorem rotated_subspace_edit_quantization_leakage_witness :
    ∃ (q : ℝ → ℝ) (w₁ w₂ : Fin 2 → ℝ),
      q 0 = 0 ∧
      (∀ z : ℝ, |q z - z| ≤ (1 / 256 : ℝ) * |z|) ∧
      (∑ j : Fin 2, w₁ j * w₂ j = 0) ∧
      (∑ j : Fin 2, q (w₁ j) * w₂ j ≠ 0) := by
  refine ⟨fun z => if z = 1 then (257 / 256 : ℝ) else z, ![1, 2], ![2, -1], ?_, ?_, ?_, ?_⟩
  · norm_num
  · intro z
    by_cases hz : z = 1
    · subst hz; norm_num
    · simp only [hz, ↓reduceIte, sub_self, abs_zero]
      positivity
  · simp [Fin.sum_univ_two]
  · simp [Fin.sum_univ_two]
    norm_num

/-- **`T`-Episode Disjoint-Slot Continual Consolidation Zero-Forgetting Law:**
when episodes `t : Fin T` recruit pairwise-disjoint slot sets `S t` with unrecruited slots silent
(`Wd = 0`) and off-episode cones gated off (`Wg_i · x = 0 ∨ Wu_i · x = 0` for `i ∈ S t, t ≠ t₀`),
the full `T`-episode consolidated layer reproduces episode `t₀` identically. -/
theorem continual_disjoint_slot_consolidation_zero_forgetting {T k n m : ℕ}
    (S : Fin T → Finset (Fin k))
    (hpair : Pairwise (fun t₁ t₂ => Disjoint (S t₁) (S t₂)))
    (Wg Wu : Fin k → Fin n → ℝ) (Wd : Fin m → Fin k → ℝ)
    (hzero_rest : ∀ i : Fin k, (∀ t : Fin T, i ∉ S t) → ∀ o, Wd o i = 0)
    (t₀ : Fin T) (x : Fin n → ℝ)
    (hcone : ∀ t : Fin T, t ≠ t₀ → ∀ i ∈ S t, vecDot (Wg i) x = 0 ∨ vecDot (Wu i) x = 0)
    (o : Fin m) :
    (∑ i : Fin k, Wd o i * (siluReal (vecDot (Wg i) x) * vecDot (Wu i) x)) =
      ∑ i ∈ S t₀, Wd o i * (siluReal (vecDot (Wg i) x) * vecDot (Wu i) x) := by
  let f : Fin k → ℝ := fun i => Wd o i * (siluReal (vecDot (Wg i) x) * vecDot (Wu i) x)
  let U : Finset (Fin k) := Finset.univ.biUnion S
  have hsplit_U := (Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Fin k))
    (fun i : Fin k => i ∈ U) f).symm
  dsimp [f] at hsplit_U
  rw [hsplit_U]
  have hrest_zero :
      (∑ i ∈ Finset.univ.filter (fun i => ¬(i ∈ U)),
        Wd o i * (siluReal (vecDot (Wg i) x) * vecDot (Wu i) x)) = 0 := by
    refine Finset.sum_eq_zero fun i hi => ?_
    have hnotU : i ∉ U := (Finset.mem_filter.mp hi).2
    have hnot_all : ∀ t : Fin T, i ∉ S t := by
      intro t hmem
      apply hnotU
      exact Finset.mem_biUnion.mpr ⟨t, Finset.mem_univ t, hmem⟩
    rw [hzero_rest i hnot_all o, zero_mul]
  rw [hrest_zero, add_zero]
  have hfilt_U : Finset.univ.filter (fun i : Fin k => i ∈ U) = U := by
    ext i
    simp
  rw [hfilt_U]
  have hbiUnion :
      (∑ i ∈ U, Wd o i * (siluReal (vecDot (Wg i) x) * vecDot (Wu i) x)) =
        ∑ t : Fin T, ∑ i ∈ S t, Wd o i * (siluReal (vecDot (Wg i) x) * vecDot (Wu i) x) := by
    dsimp [U]
    exact Finset.sum_biUnion (fun t₁ _ t₂ _ hne => hpair hne)
  rw [hbiUnion]
  rw [← Finset.add_sum_erase Finset.univ _ (Finset.mem_univ t₀)]
  have hother_zero :
      (∑ t ∈ Finset.univ.erase t₀,
        ∑ i ∈ S t, Wd o i * (siluReal (vecDot (Wg i) x) * vecDot (Wu i) x)) = 0 := by
    refine Finset.sum_eq_zero fun t ht => ?_
    have hne : t ≠ t₀ := Finset.ne_of_mem_erase ht
    refine Finset.sum_eq_zero fun i hi => ?_
    rcases hcone t hne i hi with hg0 | hu0
    · rw [hg0]
      unfold siluReal
      simp
    · rw [hu0]
      ring
  rw [hother_zero, add_zero]

end BF16QuantizationSurvival

/-! ## Section 5: Ideal vs. Native `Binary32` Chart-Atlas Nerve Stability & Fracture Wall -/

section IdealVsNativeBinary32ChartStability

/-- **Native Margin-Dominance Strict Winner Preservation:**
if ideal winner margin `m i` strictly exceeds `2 * eps i`, any native score `s_nat` within
`eps i` of `A.score` preserves `IsStrictWinner s_nat (A.win i) x` across `A.ballSet i`. -/
theorem native_margin_dominance_strictWinner {E F Y ι : Type*}
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    (A : CertifiedChartAtlas E F Y ι) (s_nat : Y → E → ℝ)
    (m eps : ι → ℝ)
    (hm : ∀ i, ∀ x ∈ A.ballSet i, ∀ y, y ≠ A.win i →
      m i ≤ A.score (A.win i) x - A.score y x)
    (heps : ∀ i, ∀ x ∈ A.ballSet i, ∀ y, |s_nat y x - A.score y x| ≤ eps i)
    (hdom : ∀ i, 2 * eps i < m i)
    (i : ι) {x : E} (hx : x ∈ A.ballSet i) :
    IsStrictWinner s_nat (A.win i) x := by
  intro y hy
  have h1 := hm i x hx y hy
  have hw := (abs_le.mp (heps i x hx (A.win i))).1
  have hr := (abs_le.mp (heps i x hx y)).2
  have h2 := hdom i
  linarith

/-- Under margin dominance `2 * eps i < m i`, every chart ball lies inside the native decision
cell of `A.win i`. -/
theorem native_margin_dominance_ball_subset_decisionCell {E F Y ι : Type*}
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    (A : CertifiedChartAtlas E F Y ι) (s_nat : Y → E → ℝ) (D_nat : E → Y)
    (hD_nat : ∀ x y, IsStrictWinner s_nat y x → D_nat x = y)
    (m eps : ι → ℝ)
    (hm : ∀ i, ∀ x ∈ A.ballSet i, ∀ y, y ≠ A.win i →
      m i ≤ A.score (A.win i) x - A.score y x)
    (heps : ∀ i, ∀ x ∈ A.ballSet i, ∀ y, |s_nat y x - A.score y x| ≤ eps i)
    (hdom : ∀ i, 2 * eps i < m i) (i : ι) :
    A.ballSet i ⊆ decisionCell D_nat (A.win i) := fun x hx =>
  hD_nat x (A.win i) (native_margin_dominance_strictWinner A s_nat m eps hm heps hdom i hx)

/-- **Exact Ideal-vs-Native Čech Nerve Identity:**
under per-chart margin dominance `2 * eps i < m i`, the native decision-filtered Čech nerve
equals the ideal geometric chart nerve identically on every finite sub-atlas `S`. -/
theorem native_margin_dominance_nerve_eq {E F Y ι : Type*}
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    [Fintype ι] [DecidableEq ι]
    (A : CertifiedChartAtlas E F Y ι) (s_nat : Y → E → ℝ) (D_nat : E → Y)
    (hD_nat : ∀ x y, IsStrictWinner s_nat y x → D_nat x = y)
    (m eps : ι → ℝ)
    (hm : ∀ i, ∀ x ∈ A.ballSet i, ∀ y, y ≠ A.win i →
      m i ≤ A.score (A.win i) x - A.score y x)
    (heps : ∀ i, ∀ x ∈ A.ballSet i, ∀ y, |s_nat y x - A.score y x| ≤ eps i)
    (hdom : ∀ i, 2 * eps i < m i) (S : Finset ι) :
    nerveNonemptySimplices
      (fun i : {j : ι // j ∈ S} => A.ballSet i.1 ∩ decisionCell D_nat (A.win i.1)) =
    nerveNonemptySimplices (fun i : {j : ι // j ∈ S} => A.ballSet i.1) := by
  have hfun :
      (fun i : {j : ι // j ∈ S} => A.ballSet i.1 ∩ decisionCell D_nat (A.win i.1)) =
      (fun i : {j : ι // j ∈ S} => A.ballSet i.1) := by
    funext i
    exact Set.inter_eq_left.mpr
      (native_margin_dominance_ball_subset_decisionCell A s_nat D_nat hD_nat m eps hm heps hdom i.1)
  rw [hfun]

/-- **Ideal-vs-Native Full Simplicial Betti Isomorphism:**
under `2 * eps i < m i`, every degree-`q` simplicial Betti number `β_q` (`∀ q : ℕ`) of the
native decision-filtered atlas equals that of the ideal chart atlas identically. -/
theorem native_margin_dominance_betti_isomorphism {E F Y ι : Type*}
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    [Fintype ι] [LinearOrder ι]
    (A : CertifiedChartAtlas E F Y ι) (s_nat : Y → E → ℝ) (D_nat : E → Y)
    (hD_nat : ∀ x y, IsStrictWinner s_nat y x → D_nat x = y)
    (m eps : ι → ℝ)
    (hm : ∀ i, ∀ x ∈ A.ballSet i, ∀ y, y ≠ A.win i →
      m i ≤ A.score (A.win i) x - A.score y x)
    (heps : ∀ i, ∀ x ∈ A.ballSet i, ∀ y, |s_nat y x - A.score y x| ≤ eps i)
    (hdom : ∀ i, 2 * eps i < m i) (S : Finset ι) (q : ℕ) :
    simplicialBetti
      (nerveNonemptySimplices (fun i : {j : ι // j ∈ S} =>
        A.ballSet i.1 ∩ decisionCell D_nat (A.win i.1)))
      (nerve_isSimplicialComplex _) q =
    simplicialBetti
      (nerveNonemptySimplices (fun i : {j : ι // j ∈ S} => A.ballSet i.1))
      (nerve_isSimplicialComplex _) q := by
  have hfun :
      (fun i : {j : ι // j ∈ S} => A.ballSet i.1 ∩ decisionCell D_nat (A.win i.1)) =
      (fun i : {j : ι // j ∈ S} => A.ballSet i.1) := by
    funext i
    exact Set.inter_eq_left.mpr
      (native_margin_dominance_ball_subset_decisionCell A s_nat D_nat hD_nat m eps hm heps hdom i.1)
  simp only [hfun]

/-- **Ideal-vs-Native Speculative Dispatch Exactness:**
on every covered chart ball, native decision `D_nat x` equals the ideal chart winner `A.win i`
and ideal host decision `A.decide x`. -/
theorem native_margin_dominance_dispatch_eq {E F Y ι : Type*}
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    (A : CertifiedChartAtlas E F Y ι) (s_nat : Y → E → ℝ) (D_nat : E → Y)
    (hD_nat : ∀ x y, IsStrictWinner s_nat y x → D_nat x = y)
    (m eps : ι → ℝ)
    (hm : ∀ i, ∀ x ∈ A.ballSet i, ∀ y, y ≠ A.win i →
      m i ≤ A.score (A.win i) x - A.score y x)
    (heps : ∀ i, ∀ x ∈ A.ballSet i, ∀ y, |s_nat y x - A.score y x| ≤ eps i)
    (hdom : ∀ i, 2 * eps i < m i) (i : ι) {x : E} (hx : x ∈ A.ballSet i) :
    D_nat x = A.win i ∧ D_nat x = A.decide x := by
  have hnat : D_nat x = A.win i :=
    native_margin_dominance_ball_subset_decisionCell A s_nat D_nat hD_nat m eps hm heps hdom i hx
  have hideal : A.decide x = A.win i := A.mem_decisionCell i hx
  exact ⟨hnat, hnat.trans hideal.symm⟩

/-- Binary sign decision rule `decidePositive s := decide (0 < s)`. -/
def decidePositive (s : ℝ) : Bool := decide (0 < s)

/-- **Unconditional Native `Binary32` Parenthesization Chart-Cell Fracture Witness:**
evaluating the exact same 5-term ideal sum (`+3/4 > 0`) on `U = {0}`:
ideal `ℝ` and grouped `binary32` preserve `U ∩ decisionCell = U`, while left-to-right `binary32`
evaluates to `-1/4 < 0`, emptying its chart cell (`∅ ≠ U`) and fracturing the native nerve. -/
theorem native_binary32_parenthesization_nerve_fracture :
    let U : Set ℝ := Metric.closedBall 0 0
    let D_ideal : ℝ → Bool := fun _ => decidePositive flipTreeLTR.exactSum
    let D_grp : ℝ → Bool := fun _ => decidePositive (evalFl32 flipTreeGrouped)
    let D_ltr : ℝ → Bool := fun _ => decidePositive (evalFl32 flipTreeLTR)
    (U ∩ decisionCell D_ideal true = U) ∧
    (U ∩ decisionCell D_grp true = U) ∧
    (U ∩ decisionCell D_ltr true = ∅) ∧
    (U ∩ decisionCell D_ltr true ≠ U ∩ decisionCell D_ideal true) := by
  intro U D_ideal D_grp D_ltr
  rcases binary32_parenthesization_sign_flip with ⟨hexL, _, hgrp, hltr, hneg, hpos⟩
  have hdl : D_ltr 0 = false := by
    simp only [D_ltr, decidePositive, decide_eq_false_iff_not, not_lt]
    linarith
  have hU_eq : U = {0} := Metric.closedBall_zero
  have h1 : U ∩ decisionCell D_ideal true = U := by
    ext x; rw [hU_eq]; simp [decisionCell, D_ideal, decidePositive, hexL]
  have h2 : U ∩ decisionCell D_grp true = U := by
    ext x; rw [hU_eq]; simp [decisionCell, D_grp, decidePositive, hpos]
  have h3 : U ∩ decisionCell D_ltr true = ∅ := by
    ext x
    rw [hU_eq]
    simp only [Set.mem_inter_iff, Set.mem_singleton_iff, Set.mem_empty_iff_false, iff_false, not_and]
    intro hx
    subst hx
    change ¬ (D_ltr 0 = true)
    rw [hdl]
    exact Bool.false_ne_true
  have hne : U ∩ decisionCell D_ltr true ≠ U ∩ decisionCell D_ideal true := by
    rw [h3, h1, hU_eq]
    exact (Set.singleton_ne_empty 0).symm
  exact ⟨h1, h2, h3, hne⟩

/-- **Unconditional Native `Binary32` FMA-Toggle Chart-Cell Fracture Witness:**
comparing `a * b + c` against rival `L2 = -2⁻⁴⁷` on `U = {0}`: ideal `ℝ` and fused `flFMA32`
both preserve rival `L2` as winner (`U ∩ cell = U`), while unfused `flAdd32 (flMul32 a b) c`
flips the winner and empties the cell (`U ∩ cell = ∅`). -/
theorem native_binary32_fma_toggle_nerve_fracture :
    let a : ℝ := 1 + (2 : ℝ) ^ (-23 : ℤ)
    let b : ℝ := 1 - (2 : ℝ) ^ (-23 : ℤ)
    let c : ℝ := -1
    let L2 : ℝ := -((2 : ℝ) ^ (-47 : ℤ))
    let U : Set ℝ := Metric.closedBall 0 0
    let D_ideal : ℝ → Bool := fun _ => decide (a * b + c < L2)
    let D_fma : ℝ → Bool := fun _ => decide (flFMA32 a b c < L2)
    let D_unfused : ℝ → Bool := fun _ => decide (flAdd32 (flMul32 a b) c < L2)
    (U ∩ decisionCell D_ideal true = U) ∧
    (U ∩ decisionCell D_fma true = U) ∧
    (U ∩ decisionCell D_unfused true = ∅) := by
  intro a b c L2 U D_ideal D_fma D_unfused
  rcases binary32_fma_toggle_argmax_flip with ⟨hid, hfm, hunf⟩
  have hU_eq : U = {0} := Metric.closedBall_zero
  refine ⟨?_, ?_, ?_⟩
  · ext x; rw [hU_eq]; simp only [Set.mem_inter_iff, Set.mem_singleton_iff, and_iff_left_iff_imp]
    intro _; exact decide_eq_true hid
  · ext x; rw [hU_eq]; simp only [Set.mem_inter_iff, Set.mem_singleton_iff, and_iff_left_iff_imp]
    intro _; exact decide_eq_true hfm
  · ext x
    rw [hU_eq]
    simp only [Set.mem_inter_iff, Set.mem_singleton_iff, Set.mem_empty_iff_false, iff_false, not_and]
    intro hx
    subst hx
    change ¬ (decide (flAdd32 (flMul32 a b) c < L2) = true)
    rw [decide_eq_true_iff]
    linarith

end IdealVsNativeBinary32ChartStability

end

end StandaloneProofs.FloatingPointVerification.MultiStageBinary32CompositionAndBF16ZeroGhost
