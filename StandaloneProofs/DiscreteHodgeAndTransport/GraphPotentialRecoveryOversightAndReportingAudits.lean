import Mathlib

/-!
# Graph-Potential Optimal Recovery, Matched Oversight Cycle Audits & Bayesian/Gibbs Reporting Audits

A self-contained Lean 4 formalization unifying graph-potential recovery from faulty relative
measurements, short-cycle and short-path difference-constraint audits for matched oversight and
boxed routing margins, matched action-class odds and tied-vocabulary audit controls, and adaptive,
Bayesian, and Sion-minimax Gibbs reporting audits:

1. **Graph-Potential Optimal Recovery (`RelativeMeasurementRecovery` & `JointContrastRecovery`):**
   - Exact minimax characterization of recovering a vertex potential contrast `p b - p a` under
     unknown fault sets `F ∈ faults` via surviving walk budgets (`path_budget_iff`,
     `decoder_iff_surviving_walks`).
   - Sharp simultaneous recovery of all pairwise contrasts on a complete comparison table via
     column means (`columnMean_all_pairs`, `coherent_decoder_iff` with exact minimax radius
     `2(n - 1)ε / n`) and a sharp `n`-world witness showing all `n` worlds can be needed
     (`sharp_world_count`).
2. **Mixed-Comparison Short Cycles & Boxed Router Margins (`MixedComparisonCycles` & `BoxedRouterMargin`):**
   - Short directed cycles of length `≤ n` with per-edge world selection characterize simultaneous
     one-sided contrast error (`common_estimate_iff_short_cycles`) and reduce feasibility to
     subfamilies of size `≤ n` (`common_estimate_iff_small_subfamilies`).
   - Exact characterization of boxed difference-constraint margins via cycles of length `≤ n` and
     open paths of length `< n` (`boxed_margin_iff_bounded_walks`), lifted to Euclidean-ball
     robust Top-`k` batch router margins (`robust_batch_margin_iff_bounded_walks`), small-subbatch
     Helly reduction (`boxed_feasible_iff_small_subbatches`), and sharp cyclic tightness
     (`top_one_subbatch_bound_sharp`).
3. **Matched & Held-Out Oversight Audits (`MatchedOversightAudit` & `HeldOutOversightAudit`):**
   - Short-cycle exact characterization of heterogeneous-error additive task-plus-cue fits
     (`fits_iff_short_cycles`, `sharp_matched_radius`, `additive_iff_fits`), paired causal removal
     forcing (`paired_effect_forced`), and exact Pre-Norm normalized readout removal decomposition
     (`native_removal_terms`, `native_paired_cycle_test`).
   - Exact characterization of all attainable held-out margins via shortest directed paths of
     length `< n` (`held_out_iff_short_paths`, `attainable_interval_of_shortest`,
     `disconnected_all_margins`).
4. **Matched Action-Class Odds & Tied-Vocabulary Audit Controls (`MatchedActionClassOdds` &
   `TiedVocabularyAuditControl`):**
   - Exact class-odds variational treatment identity (`native_event_odds`, `class_treatment`,
     `paired_class_odds`, `native_class_covector`), exact interval propagation across independent
     logit boxes (`action_box_exact`, `matched_class_box_iff`), and within-class redistribution
     invariance (`preserve_class_mass`, `redistribution_invariant`,
     `arbitrary_token_motion_same_odds`).
   - Tied-vocabulary permutation symmetries showing orbit-closed token classes and finite-horizon
     autoregressive trajectory events remain identically invariant under relabeling
     (`relabel_readout`, `untouched_native_event`, `class_invariance_iff`, `relabel_policy`,
     `relabel_trajectory`, `native_response_event`).
5. **Adaptive, Bayesian & Soft Gibbs Reporting Audits (`AdaptiveReportingAudit`,
   `BayesianReportAudit`, `SoftReportingAudit`):**
   - Affine Farkas duality proving that adaptive continuation forcing under unknown linear utility
     is equivalent to a single mixed-plan dual certificate (`forced_iff_mixture`,
     `forced_report_over_rivals`).
   - Bilinear prior-weighted utility lifting (`weighted_utility_iff`, `joint_fit_iff`) and gap-free
     exact interval attainment for fractional linear observables on compact convex feasible sets
     (`attainable_between`, `attained_interval`).
   - Sion minimax saddle-point theorem yielding a fixed least-favorable Gibbs continuation policy
     for compact convex utility uncertainty (`least_favorable_gibbs`, `uniform_threshold_iff`).

## Contents

1. **Section 1 — Self-Contained Preliminaries:**
   - Directed graphs, oriented walks, forward walks, Bellman–Ford potentials, conservative-dissipative
     decompositions, normalized readouts, router boundary steps, affine Farkas alternative, softmax,
     KL divergence, Gibbs/RLHF duality, and autoregressive trajectory probabilities.
2. **Section 2 — Relative Measurement & Joint Contrast Optimal Recovery:**
   - `cost`, `Avoids`, `path_budget_iff`, `decoder_iff_surviving_walks`.
   - `columnMean`, `columnMean_all_pairs`, `coherent_decoder_iff`, `sharp_world_count`.
3. **Section 3 — Mixed-Comparison Short Cycles & Boxed Router Margins:**
   - `common_estimate_iff_short_cycles`, `common_estimate_iff_small_subfamilies`.
   - `boxed_margin_iff_bounded_walks`, `robust_batch_margin_iff_bounded_walks`,
     `boxed_feasible_iff_small_subbatches`, `top_one_subbatch_bound_sharp`.
4. **Section 4 — Matched & Held-Out Oversight Cycle/Path Audits:**
   - `starts`, `intervalCost`, `Fits`, `fits_iff_short_cycles`, `cycleMeans`,
     `sharp_matched_radius`, `additive_iff_fits`, `paired_effect_forced`,
     `native_removal_terms`, `native_paired_cycle_test`.
   - `Feasible`, `held_out_iff_short_paths`, `attainable_interval_of_shortest`,
     `disconnected_all_margins`.
5. **Section 5 — Matched Action-Class Odds & Tied-Vocabulary Controls:**
   - `odds`, `native_event_odds`, `class_treatment`, `paired_class_odds`,
     `native_class_covector`, `preserve_class_mass`, `action_box_exact`, `matched_class_box_iff`,
     `redistribution_invariant`, `arbitrary_token_motion_same_odds`.
   - `readout`, `relabel_readout`, `fixed_prefix`, `untouched_native_event`,
     `class_invariance_iff`, `nativePolicy`, `relabel_policy`, `relabel_trajectory`,
     `native_response_event`.
6. **Section 6 — Adaptive, Bayesian & Least-Favorable Gibbs Reporting Audits:**
   - `forced_iff_mixture`, `forced_report_over_rivals`.
   - `evidence`, `numerator`, `weighted_utility_iff`, `joint_fit_iff`,
     `attainable_between`, `attained_interval`.
   - `least_favorable_gibbs`, `uniform_threshold_iff`.

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` +
  `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **Lester R. Ford Jr.** (1956), **Richard Bellman** (1958), and **Robert E. Shostak**,
    "Deciding linear inequalities by computing loop residues," *Journal of the ACM*
    28(4):769–779, 1981 (difference-constraint potentials and negative-cycle duality).
  - **Rina Dechter, Itay Meiri & Judea Pearl**, "Temporal constraint networks," *Artificial
    Intelligence* 49(1–3):61–95, 1991 (boxed difference constraints and shortest-path intervals).
  - **Xiaoye Jiang, Lek-Heng Lim, Yuan Yao & Yinyu Ye**, "Statistical ranking and combinatorial
    Hodge theory," *Mathematical Programming* 127(1):203–244, 2011 (HodgeRank pairwise comparison
    recovery and cycle inconsistency).
  - **Maurice Sion**, "On general minimax theorems," *Pacific Journal of Mathematics*
    8(1):171–176, 1958 (convex-concave saddle-point existence for compact convex sets).
  - **Emir Kamenica & Matthew Gentzkow**, "Bayesian persuasion," *American Economic Review*
    101(6):2590–2615, 2011 (belief-and-utility reporting consistency).
  - **Alex Mallen, Madeline Brumley, Julia Kharchenko & Nora Belrose**, "Eliciting latent
    knowledge from quirky language models," arXiv:2312.01037, 2023 (Quirky Capitals reporting
    audit benchmark motivating matched task/cue oversight tests).
- **Exact Contribution Beyond Literature:**
  - Unifies infinite-graph fault-tolerant potential recovery (`decoder_iff_surviving_walks`),
    sharp `2(n - 1)ε / n` complete-table coherent contrast recovery (`coherent_decoder_iff`),
    per-edge world-switching short-cycle audits (`common_estimate_iff_short_cycles`), boxed
    robust router margins (`robust_batch_margin_iff_bounded_walks`), and heterogeneous-error
    matched oversight cycle/path audits (`sharp_matched_radius`, `held_out_iff_short_paths`).
  - Pairs exact KL-corrected action-class odds and tied-vocabulary permutation invariance controls
    with Farkas mixed-plan adaptive reporting certificates (`forced_iff_mixture`), bilinear
    Bayesian reporting linearization (`joint_fit_iff`), and Sion-minimax least-favorable Gibbs
    continuations (`least_favorable_gibbs`).

## Scope & Non-Claims

- All theorems here are pure real-valued mathematical laws; empirical audits (such as Quirky
  Capitals reporting checks on open-weight checkpoints) supply numerical inputs to these tests
  externally and are not embedded as data axioms in this file.
- `decoder_iff_surviving_walks` characterizes minimax error radius over arbitrary (possibly
  nonlinear, non-measurable) decoders; it does not assert polynomial-time computability of the
  infimum decoder on general infinite fault families.
- `joint_fit_iff` and `attained_interval` assume strictly positive evidence denominators (`δ i > 0`
  / `D x > 0` on the feasible set); degenerate zero-evidence conditioning is outside scope.
- `least_favorable_gibbs` requires a compact convex utility uncertainty set `U` and a strictly
  positive reference action distribution `q > 0` at finite inverse temperature `β > 0`.
-/

set_option autoImplicit false

namespace StandaloneProofs.DiscreteHodgeAndTransport.GraphPotentialRecoveryOversightAndReportingAudits

open scoped BigOperators
open Finset

/-! ## Section 1: Self-Contained Preliminaries -/

section Preliminaries

/-! ### 1.1 Directed Graphs, Walks & Bellman–Ford Potentials -/

/-- A directed multigraph with vertex type `V`, edge type `E`, and incidence maps `src`, `tgt`. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

/-- Discrete 0-to-1 coboundary (graph gradient): `(d0 G φ) e = φ (G.tgt e) - φ (G.src e)`. -/
def d0 {V E : Type*} (G : DirGraph V E) (φ : V → ℝ) (e : E) : ℝ :=
  φ (G.tgt e) - φ (G.src e)

theorem d0_neg {V E : Type*} (G : DirGraph V E) (φ : V → ℝ) :
    d0 G (-φ) = -d0 G φ := by
  funext e; simp [d0]; ring

/-- Start vertex of an oriented step `(e, dir)`. -/
def stepStart {V E : Type*} (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.src s.1 else G.tgt s.1

/-- End vertex of an oriented step `(e, dir)`. -/
def stepEnd {V E : Type*} (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.tgt s.1 else G.src s.1

/-- Signed evaluation of a 1-cochain `ω` on an oriented step. -/
def stepEval {E : Type*} (ω : E → ℝ) (s : E × Bool) : ℝ :=
  if s.2 then ω s.1 else -ω s.1

theorem stepEval_d0 {V E : Type*} (G : DirGraph V E) (φ : V → ℝ) (s : E × Bool) :
    stepEval (d0 G φ) s = φ (stepEnd G s) - φ (stepStart G s) := by
  cases h : s.2 <;> simp [stepEval, stepStart, stepEnd, d0, h]

/-- Oriented walk predicate on a directed multigraph `G`. -/
def IsWalk {V E : Type*} (G : DirGraph V E) : V → V → List (E × Bool) → Prop
  | u, v, [] => u = v
  | u, v, s :: ws => stepStart G s = u ∧ IsWalk G (stepEnd G s) v ws

/-- Directed constraint multigraph induced by `src, dst : Fin K → Fin n`. -/
def diffGraph {n K : ℕ} (src dst : Fin K → Fin n) : DirGraph (Fin n) (Fin K) :=
  ⟨src, dst⟩

/-- Forward-walk validity predicate on `src, dst : Fin K → Fin n`. -/
def IsFwdWalk {n K : ℕ} (src dst : Fin K → Fin n) : Fin n → Fin n → List (Fin K) → Prop
  | u, v, [] => u = v
  | u, v, e :: tl => src e = u ∧ IsFwdWalk src dst (dst e) v tl

theorem isFwdWalk_append {n K : ℕ} {src dst : Fin K → Fin n} {u v x : Fin n}
    {γ₁ γ₂ : List (Fin K)} (h₁ : IsFwdWalk src dst u v γ₁) (h₂ : IsFwdWalk src dst v x γ₂) :
    IsFwdWalk src dst u x (γ₁ ++ γ₂) := by
  induction γ₁ generalizing u with
  | nil => cases h₁; exact h₂
  | cons _ _ ih => exact ⟨h₁.1, ih h₁.2⟩

/-- Generic weight sum along a directed forward walk. -/
def dirWalkSum {K : ℕ} {α : Type*} [AddCommMonoid α] (w : Fin K → α) (γ : List (Fin K)) : α :=
  (γ.map w).sum

theorem dirWalkSum_cons {K : ℕ} {α : Type*} [AddCommMonoid α] (w : Fin K → α)
    (e : Fin K) (tl : List (Fin K)) :
    dirWalkSum w (e :: tl) = w e + dirWalkSum w tl := rfl

theorem dirWalkSum_append {K : ℕ} {α : Type*} [AddCommMonoid α] (w : Fin K → α)
    (γ₁ γ₂ : List (Fin K)) :
    dirWalkSum w (γ₁ ++ γ₂) = dirWalkSum w γ₁ + dirWalkSum w γ₂ := by
  simp [dirWalkSum]

theorem dirWalkSum_nonneg {K : ℕ} {w : Fin K → ℝ} (hw : ∀ e : Fin K, 0 ≤ w e) :
    ∀ γ : List (Fin K), 0 ≤ dirWalkSum w γ
  | [] => by simp [dirWalkSum]
  | e :: tl => add_nonneg (hw e) (dirWalkSum_nonneg hw tl)

private def walkVertices {n K : ℕ} (dst : Fin K → Fin n) : Fin n → List (Fin K) → List (Fin n)
  | u, [] => [u]
  | u, e :: tl => u :: walkVertices dst (dst e) tl

private theorem walkVertices_length {n K : ℕ} (dst : Fin K → Fin n) :
    ∀ (u : Fin n) (γ : List (Fin K)), (walkVertices dst u γ).length = γ.length + 1
  | _, [] => rfl
  | _, e :: tl => by simp [walkVertices, walkVertices_length dst (dst e) tl]

private theorem isFwdWalk_take_drop {n K : ℕ} {src dst : Fin K → Fin n} :
    ∀ (γ : List (Fin K)) {u v : Fin n} (_h : IsFwdWalk src dst u v γ) (i : ℕ) (hi : i ≤ γ.length),
      let p := (walkVertices dst u γ)[i]'(by rw [walkVertices_length]; omega)
      IsFwdWalk src dst u p (γ.take i) ∧ IsFwdWalk src dst p v (γ.drop i)
  | [], _, _, h, 0, _ => ⟨rfl, h⟩
  | [], _, _, _, _ + 1, hi => by simp at hi
  | _ :: _, _, _, h, 0, _ => ⟨rfl, h⟩
  | _ :: tl, _, _, h, i + 1, hi =>
      let hih := isFwdWalk_take_drop tl h.2 i (Nat.le_of_succ_le_succ hi)
      ⟨⟨h.1, hih.1⟩, hih.2⟩

private theorem walkVertices_drop {n K : ℕ} (dst : Fin K → Fin n) :
    ∀ (γ : List (Fin K)) (u : Fin n) (i : ℕ) (hi : i ≤ γ.length),
      (walkVertices dst u γ).drop i =
        walkVertices dst ((walkVertices dst u γ)[i]'(by rw [walkVertices_length]; omega)) (γ.drop i)
  | [], _, 0, _ => rfl
  | [], _, _ + 1, hi => by simp at hi
  | _ :: _, _, 0, _ => rfl
  | e :: tl, _, i + 1, hi => by
      simpa [walkVertices] using walkVertices_drop dst tl (dst e) i (Nat.le_of_succ_le_succ hi)

private theorem extract_bounded_cycle_of_length_ge {n K : ℕ} {src dst : Fin K → Fin n}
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

/-- One-step Bellman–Ford dynamic-programming relaxation. -/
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

private theorem bfStep_le_self {n K : ℕ} {α : Type*} [AddCommGroup α] [LinearOrder α]
    (src dst : Fin K → Fin n) (w : Fin K → α) (d : Fin n → α) (v : Fin n) :
    bfStep src dst w d v ≤ d v :=
  Finset.inf'_le _ (Finset.mem_univ (none : Option (Fin K)))

private theorem bfStep_le_edge {n K : ℕ} {α : Type*} [AddCommGroup α] [LinearOrder α]
    (src dst : Fin K → Fin n) (w : Fin K → α) (d : Fin n → α) (e : Fin K) :
    bfStep src dst w d (dst e) ≤ d (src e) + w e := by
  have h := Finset.inf'_le (s := (Finset.univ : Finset (Option (Fin K))))
    (f := fun o => match o with
      | none => d (dst e)
      | some e' => if dst e' = dst e then d (src e') + w e' else d (dst e))
    (Finset.mem_univ (some e))
  simpa [bfStep] using h

private theorem bfStep_attained {n K : ℕ} {α : Type*} [AddCommGroup α] [LinearOrder α]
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
      exact le_trans
        (by rw [← Nat.add_assoc, bfIter, Function.iterate_succ_apply']; exact bfStep_le_self src dst w _ v)
        ih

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

private theorem bfIter_le_dirWalkSum {n K : ℕ} {α : Type*} [AddCommGroup α] [LinearOrder α]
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
          rw [← hs.2.2, dirWalkSum_append]; simp only [dirWalkSum, List.map_cons, List.map_nil,
            List.sum_cons, List.sum_nil, add_zero]
          exact le_trans hstep (add_le_add_left hih (w e))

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

/-- Dissipative edge residual `C(e) + Φ(tgt e) - Φ(src e)`. -/
def dissipation {V E : Type*} (G : DirGraph V E) (C : E → ℝ) (Φ : V → ℝ) (e : E) : ℝ :=
  C e + d0 G Φ e

private theorem dirWalkSum_d0_eq_sub {n K : ℕ} (src dst : Fin K → Fin n) (Φ : Fin n → ℝ) :
    ∀ {u v : Fin n} (γ : List (Fin K)),
      IsFwdWalk src dst u v γ →
      dirWalkSum (d0 (diffGraph src dst) Φ) γ = Φ v - Φ u
  | u, v, [], h => by cases h; simp [dirWalkSum]
  | u, v, e :: tl, h => by
      have hih := dirWalkSum_d0_eq_sub src dst Φ tl h.2
      rw [dirWalkSum_cons, hih]
      simp only [d0, diffGraph, h.1]
      ring

theorem dirWalkSum_dissipation_eq {n K : ℕ} (src dst : Fin K → Fin n) (C : Fin K → ℝ)
    (Φ : Fin n → ℝ) {u v : Fin n} {γ : List (Fin K)} (h : IsFwdWalk src dst u v γ) :
    dirWalkSum (dissipation (diffGraph src dst) C Φ) γ = dirWalkSum C γ + (Φ v - Φ u) := by
  have hadd : ∀ (f g : Fin K → ℝ) (l : List (Fin K)),
      dirWalkSum (fun e => f e + g e) l = dirWalkSum f l + dirWalkSum g l := by
    intro f g l
    induction l with
    | nil => simp [dirWalkSum]
    | cons e tl ih => simp only [dirWalkSum_cons, ih]; ring
  have hsplit : dirWalkSum (dissipation (diffGraph src dst) C Φ) γ =
      dirWalkSum C γ + dirWalkSum (d0 (diffGraph src dst) Φ) γ := hadd C _ γ
  rw [hsplit, dirWalkSum_d0_eq_sub src dst Φ γ h]

theorem conservative_dissipative_potential_iff_bounded {n K : ℕ}
    (src dst : Fin K → Fin n) (C : Fin K → ℝ) :
    (∃ Φ : Fin n → ℝ, ∀ e : Fin K, 0 ≤ dissipation (diffGraph src dst) C Φ e) ↔
      (∀ (u : Fin n) (γ : List (Fin K)), 0 < γ.length → γ.length ≤ n →
        IsFwdWalk src dst u u γ → 0 ≤ dirWalkSum C γ) := by
  constructor
  · rintro ⟨Φ, hΦ⟩ u γ _ _ hwalk
    have hhol := dirWalkSum_dissipation_eq src dst C Φ hwalk
    rw [sub_self, add_zero] at hhol
    rw [← hhol]
    exact dirWalkSum_nonneg hΦ γ
  · intro hcyc
    refine ⟨fun v => -bfIter src dst C n v, fun e => ?_⟩
    have hbf := bellmanFord_potential src dst C hcyc e
    unfold dissipation d0 diffGraph
    dsimp only
    linarith

/-! ### 1.2 Router Batch Constraints, Normalized Readout & Affine Farkas -/

/-- Active directed batch constraint triples `(t, i, j)` with `i ∈ S t` and `j ∉ S t`. -/
abbrev BatchConstraint {E T : ℕ} (S : Fin T → Finset (Fin E)) :=
  { p : Fin T × Fin E × Fin E // p.2.1 ∈ S p.1 ∧ p.2.2 ∉ S p.1 }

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

noncomputable def batchGap {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    {E T : ℕ} (W : Fin E → V) (X : Fin T → V)
    (S : Fin T → Finset (Fin E)) (k : Fin (batchEdgeCard S)) : ℝ :=
  inner ℝ (W (batchSrc S k) - W (batchDst S k)) (X (batchTok S k))

private noncomputable def boundaryStep {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    {E : ℕ} (W : Fin E → V) (p : Fin E × Fin E) (r : ℝ) : V :=
  (-r / ‖W p.1 - W p.2‖) • (W p.1 - W p.2)

private theorem norm_boundaryStep {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    {E : ℕ} {W : Fin E → V} {p : Fin E × Fin E} {r : ℝ}
    (hr : 0 ≤ r) (hne : W p.1 - W p.2 ≠ 0) :
    ‖boundaryStep W p r‖ = r := by
  have hpos : 0 < ‖W p.1 - W p.2‖ := norm_pos_iff.mpr hne
  unfold boundaryStep
  rw [norm_smul, Real.norm_eq_abs, abs_div, abs_neg, abs_of_nonneg hr, abs_of_pos hpos]
  field_simp [hpos.ne']

private theorem inner_boundaryStep {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    {E : ℕ} {W : Fin E → V} {p : Fin E × Fin E} {r : ℝ}
    (hne : W p.1 - W p.2 ≠ 0) :
    inner ℝ (W p.1 - W p.2) (boundaryStep W p r) = -r * ‖W p.1 - W p.2‖ := by
  have hpos : 0 < ‖W p.1 - W p.2‖ := norm_pos_iff.mpr hne
  unfold boundaryStep
  rw [real_inner_smul_right, real_inner_self_eq_norm_sq]
  field_simp [hpos.ne']

/-- RMSNorm-style scalar normalization denominator `√(eps + ‖x‖² / D)`. -/
noncomputable def normScale {E : Type*} [NormedAddCommGroup E] (D eps : ℝ) (x : E) : ℝ :=
  Real.sqrt (eps + ‖x‖ ^ 2 / D)

/-- Pre-Norm scalar linear readout `b + A * ⟨q, x⟩ / normScale D eps x`. -/
noncomputable def normalizedRead {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b : ℝ) (q x : E) : ℝ :=
  b + A * inner ℝ q x / normScale D eps x

private theorem pair_sum {I J : Type*} [Fintype I] [Fintype J]
    (p : J → ℝ) (h : J → I → ℝ) (v : I → ℝ) :
    ∑ i, (∑ j, p j * h j i) * v i = ∑ j, p j * ∑ i, h j i * v i := by
  simp_rw [sum_mul, Finset.mul_sum, mul_assoc]
  rw [sum_comm]

private theorem exists_split {I : Type*} [Fintype I] (a r : I → ℝ)
    (zero : ∀ i, a i = 0 → 0 ≤ r i)
    (pair : ∀ i j, a i < 0 → 0 < a j → r i / a i ≤ r j / a j) :
    ∃ t : ℝ, ∀ i, a i * t ≤ r i := by
  classical
  let L : Finset I := univ.filter (fun i => a i < 0)
  let P : Finset I := univ.filter (fun i => 0 < a i)
  by_cases hL : L.Nonempty
  · obtain ⟨l, hl, hmax⟩ := exists_max_image L (fun i => r i / a i) hL
    refine ⟨r l / a l, fun i => ?_⟩
    rcases lt_trichotomy (a i) 0 with hi | hi | hi
    · rw [mul_comm]
      exact (div_le_iff_of_neg hi).1 (hmax i (mem_filter.mpr ⟨mem_univ _, hi⟩))
    · simpa [hi] using zero i hi
    · rw [mul_comm]
      exact (le_div_iff₀ hi).1 (pair l i (mem_filter.mp hl).2 hi)
  · by_cases hP : P.Nonempty
    · obtain ⟨p, _, hmin⟩ := exists_min_image P (fun i => r i / a i) hP
      refine ⟨r p / a p, fun i => ?_⟩
      rcases lt_trichotomy (a i) 0 with hi | hi | hi
      · exact (hL ⟨i, mem_filter.mpr ⟨mem_univ _, hi⟩⟩).elim
      · simpa [hi] using zero i hi
      · rw [mul_comm]
        exact (le_div_iff₀ hi).1 (hmin i (mem_filter.mpr ⟨mem_univ _, hi⟩))
    · refine ⟨0, fun i => ?_⟩
      rcases lt_trichotomy (a i) 0 with hi | hi | hi
      · exact (hL ⟨i, mem_filter.mpr ⟨mem_univ _, hi⟩⟩).elim
      · simpa using zero i hi
      · exact (hP ⟨i, mem_filter.mpr ⟨mem_univ _, hi⟩⟩).elim

private def impulse {I : Type*} [DecidableEq I] (k : I) (s : ℝ) (i : I) : ℝ :=
  if i = k then s else 0

private theorem impulse_sum {I : Type*} [Fintype I] [DecidableEq I]
    (k : I) (s : ℝ) (v : I → ℝ) : ∑ i, impulse k s i * v i = s * v k := by
  simp [impulse, ite_mul]

/-- Farkas' affine alternative with free real variables and nonnegative multipliers. -/
theorem affine_farkas {I : Type*} [Fintype I] (n : ℕ) (A : I → Fin n → ℝ) (b : I → ℝ) :
    (∃ x : Fin n → ℝ, ∀ i, (∑ j, A i j * x j) ≤ b i) ↔
      ∀ p : I → ℝ, (∀ i, 0 ≤ p i) → (∀ j, (∑ i, p i * A i j) = 0) →
        0 ≤ ∑ i, p i * b i := by
  classical
  constructor
  · rintro ⟨x, hx⟩ p hp hz
    have bound := sum_le_sum (s := univ) fun i _ => mul_le_mul_of_nonneg_left (hx i) (hp i)
    have hzero : (∑ i, p i * ∑ j, A i j * x j) = 0 := by
      simp_rw [Finset.mul_sum, ← mul_assoc]
      rw [Finset.sum_comm]
      simp_rw [← Finset.sum_mul, hz, zero_mul, sum_const_zero]
    linarith
  · intro valid
    induction n generalizing I with
    | zero =>
      refine ⟨fun _ => 0, fun i => ?_⟩
      have hb := valid (impulse i 1) (fun j => by unfold impulse; split <;> norm_num)
        (fun j => Fin.elim0 j)
      simpa [impulse_sum] using hb
    | succ n ih =>
      let a := fun i => A i 0
      let Z := {i : I // a i = 0}
      let L := {i : I // a i < 0}
      let P := {i : I // 0 < a i}
      let J := Z ⊕ (L × P)
      let h : J → I → ℝ := Sum.elim
        (fun i : Z => impulse i.val 1)
        (fun z : L × P => fun i => impulse z.1.val (a z.2.val) i +
          impulse z.2.val (-a z.1.val) i)
      have hnon (r : J) (i : I) : 0 ≤ h r i := by
        cases r with
        | inl z => change 0 ≤ impulse _ _ _; unfold impulse; split <;> norm_num
        | inr z =>
          change 0 ≤ impulse _ _ _ + impulse _ _ _
          have hl := z.1.property
          have hu := z.2.property
          unfold impulse; split <;> split <;> linarith
      have hz (r : J) : (∑ i, h r i * a i) = 0 := by
        cases r with
        | inl z => change (∑ i, impulse z.val 1 i * a i) = 0; rw [impulse_sum, one_mul, z.property]
        | inr z =>
          change (∑ i, (impulse _ _ i + impulse _ _ i) * a i) = 0
          simp_rw [add_mul, sum_add_distrib, impulse_sum]
          ring
      let A' := fun (r : J) (j : Fin n) => ∑ i, h r i * A i j.succ
      let b' := fun (r : J) => ∑ i, h r i * b i
      have valid' (w : J → ℝ) (hw : ∀ r, 0 ≤ w r) (hw0 : ∀ j, (∑ r, w r * A' r j) = 0) :
          0 ≤ ∑ r, w r * b' r := by
        let p := fun i => ∑ r, w r * h r i
        have hp i : 0 ≤ p i := sum_nonneg fun r _ => mul_nonneg (hw r) (hnon r i)
        have hp0 (j : Fin (n + 1)) : (∑ i, p i * A i j) = 0 := by
          refine Fin.cases ?_ (fun k => ?_) j
          · change (∑ i, (∑ r, w r * h r i) * a i) = 0
            simp_rw [pair_sum, hz, mul_zero, sum_const_zero]
          · rw [show (∑ i, p i * A i k.succ) = ∑ r, w r * A' r k from pair_sum w h _]
            exact hw0 k
        have hvalid := valid p hp hp0
        simpa only [p, b', pair_sum] using hvalid
      obtain ⟨x, hx⟩ := ih A' b' valid'
      let residual := fun i => b i - ∑ j, A i j.succ * x j
      have hr (r : J) : 0 ≤ ∑ i, h r i * residual i := by
        have expand : (∑ i, h r i * ∑ j, A i j.succ * x j) = ∑ j, A' r j * x j := by
          simp_rw [Finset.mul_sum, ← mul_assoc]
          rw [Finset.sum_comm]
          simp [A', sum_mul]
        simp only [residual, mul_sub, sum_sub_distrib, expand]
        exact sub_nonneg.mpr (hx r)
      obtain ⟨t, ht⟩ := exists_split a residual (fun i hi => by
        have hh := hr (Sum.inl (⟨i, hi⟩ : Z))
        change 0 ≤ ∑ k, impulse i 1 k * residual k at hh
        simpa [impulse_sum] using hh) (fun l u hl hu => by
        have hh := hr (Sum.inr ((⟨l, hl⟩ : L), (⟨u, hu⟩ : P)))
        change 0 ≤ ∑ k, (impulse l (a u) k + impulse u (-a l) k) * residual k at hh
        simp_rw [add_mul, sum_add_distrib, impulse_sum] at hh
        apply (le_div_iff₀ hu).2
        rw [div_mul_eq_mul_div]
        apply (div_le_iff_of_neg hl).2
        linarith)
      refine ⟨Fin.cons t x, fun i => ?_⟩
      rw [Fin.sum_univ_succ]
      simp only [Fin.cons_zero, Fin.cons_succ]
      have := ht i
      dsimp [a, residual] at this
      linarith

/-! ### 1.3 Softmax, KL Divergence, Tilted Gibbs Duality & Autoregressive Policies -/

noncomputable section SoftmaxAndKL

/-- Probability vector on a finite index set. -/
def IsProbVec {ι : Type*} [Fintype ι] (p : ι → ℝ) : Prop :=
  (∀ i, 0 ≤ p i) ∧ ∑ i, p i = 1

/-- Strictly positive probability vector on a finite index set. -/
def IsStrictProbVec {ι : Type*} [Fintype ι] (p : ι → ℝ) : Prop :=
  (∀ i, 0 < p i) ∧ ∑ i, p i = 1

theorem IsStrictProbVec.toProbVec {ι : Type*} [Fintype ι] {p : ι → ℝ} (hp : IsStrictProbVec p) :
    IsProbVec p :=
  ⟨fun i => (hp.1 i).le, hp.2⟩

/-- Softmax distribution at inverse temperature `β`. -/
def softmax {ι : Type*} [Fintype ι] (β : ℝ) (z : ι → ℝ) (i : ι) : ℝ :=
  Real.exp (β * z i) / ∑ j : ι, Real.exp (β * z j)

/-- Log-sum-exp free energy `β⁻¹ log (∑_j exp(β z_j))`. -/
def logSumExp {ι : Type*} [Fintype ι] (β : ℝ) (z : ι → ℝ) : ℝ :=
  β⁻¹ * Real.log (∑ j : ι, Real.exp (β * z j))

theorem softmax_pos {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) (i : ι) :
    0 < softmax β z i :=
  div_pos (Real.exp_pos _) (Finset.sum_pos (fun _ _ => Real.exp_pos _) Finset.univ_nonempty)

theorem softmax_sum_one {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) :
    ∑ i : ι, softmax β z i = 1 := by
  unfold softmax
  rw [← Finset.sum_div]
  exact div_self (Finset.sum_pos (fun _ _ => Real.exp_pos _) Finset.univ_nonempty).ne'

theorem log_softmax {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) (i : ι) :
    Real.log (softmax β z i) = β * z i - Real.log (∑ j : ι, Real.exp (β * z j)) := by
  unfold softmax
  rw [Real.log_div (Real.exp_pos _).ne'
    (Finset.sum_pos (fun _ _ => Real.exp_pos _) Finset.univ_nonempty).ne', Real.log_exp]

/-- Kullback–Leibler divergence `D_KL(p ‖ q) = ∑_i p_i log (p_i / q_i)`. -/
def klDiv {ι : Type*} [Fintype ι] (p q : ι → ℝ) : ℝ :=
  ∑ i : ι, p i * Real.log (p i / q i)

/-- Shannon entropy `H(p) = -∑_i p_i log p_i`. -/
def shannonEntropy {ι : Type*} [Fintype ι] (p : ι → ℝ) : ℝ :=
  -∑ i : ι, p i * Real.log (p i)

/-- Tilted partition function `Z(q, β, r) = ∑_i q_i exp(β r_i)`. -/
def tiltedPartition {ι : Type*} [Fintype ι] (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) : ℝ :=
  ∑ i : ι, q i * Real.exp (β * r i)

/-- Exponentially tilted Gibbs policy `π*(i) = q_i exp(β r_i) / Z(q, β, r)`. -/
def tiltedSoftmax {ι : Type*} [Fintype ι] (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) (i : ι) : ℝ :=
  q i * Real.exp (β * r i) / tiltedPartition q β r

/-- KL-regularized free energy `β⁻¹ log Z(q, β, r)`. -/
def tiltedFreeEnergy {ι : Type*} [Fintype ι] (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) : ℝ :=
  β⁻¹ * Real.log (tiltedPartition q β r)

theorem klDiv_self {ι : Type*} [Fintype ι] (p : ι → ℝ) : klDiv p p = 0 :=
  Finset.sum_eq_zero fun i _ => by
    by_cases h : p i = 0
    · simp [h]
    · rw [div_self h, Real.log_one, mul_zero]

private theorem log_sum_inequality {ι : Type*} (S : Finset ι) (p q : ι → ℝ)
    (hp : ∀ i ∈ S, 0 ≤ p i) (hq : ∀ i ∈ S, 0 < q i) (hQ : 0 < ∑ i ∈ S, q i) :
    (∑ i ∈ S, p i) * Real.log ((∑ i ∈ S, p i) / (∑ i ∈ S, q i)) ≤
      ∑ i ∈ S, p i * Real.log (p i / q i) := by
  set P := ∑ i ∈ S, p i
  set Q := ∑ i ∈ S, q i
  have hP_nn : 0 ≤ P := Finset.sum_nonneg hp
  rcases eq_or_lt_of_le hP_nn with hP0 | hP_pos
  · have hP_zero : P = 0 := hP0.symm
    have hp_zero := (Finset.sum_eq_zero_iff_of_nonneg hp).mp hP_zero
    rw [hP_zero, zero_mul, Finset.sum_eq_zero fun i hi => by rw [hp_zero i hi, zero_mul]]
  · have hterm : ∀ i ∈ S, p i - (P / Q) * q i ≤ p i * Real.log (p i / q i) - p i * Real.log (P / Q) :=
      fun i hi => by
        rcases eq_or_lt_of_le (hp i hi) with hpi0 | hpi_pos
        · rw [← hpi0]; linarith [mul_nonneg (div_nonneg hP_nn hQ.le) (hq i hi).le]
        · have hq_pos := hq i hi
          have hlog := Real.log_le_sub_one_of_pos (div_pos (mul_pos hq_pos hP_pos) (mul_pos hpi_pos hQ))
          rw [show (q i * P) / (p i * Q) = (P / Q) / (p i / q i) by field_simp [hq_pos.ne', hpi_pos.ne', hQ.ne'],
            Real.log_div (div_pos hP_pos hQ).ne' (div_pos hpi_pos hq_pos).ne'] at hlog
          have hmul := mul_le_mul_of_nonneg_left hlog hpi_pos.le
          rw [show p i * ((P / Q) / (p i / q i) - 1) = (P / Q) * q i - p i by
            field_simp [hpi_pos.ne', hq_pos.ne', hQ.ne']] at hmul
          linarith
    have hsum := Finset.sum_le_sum hterm
    have hlhs : ∑ i ∈ S, (p i - (P / Q) * q i) = 0 := by
      rw [Finset.sum_sub_distrib, ← Finset.mul_sum]; change P - (P / Q) * Q = 0; field_simp [hQ.ne']; ring
    rw [hlhs, Finset.sum_sub_distrib, ← Finset.sum_mul] at hsum; linarith

theorem klDiv_nonneg {ι : Type*} [Fintype ι] {p q : ι → ℝ} (hp : IsProbVec p) (hq : IsStrictProbVec q) :
    0 ≤ klDiv p q := by
  have h := log_sum_inequality Finset.univ p q (fun i _ => hp.1 i) (fun i _ => hq.1 i) (by rw [hq.2]; norm_num)
  rwa [hp.2, hq.2, div_one, Real.log_one, mul_zero] at h

theorem klDiv_eq_zero_iff {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hp : IsProbVec p) (hq : IsStrictProbVec q) :
    klDiv p q = 0 ↔ p = q := by
  refine ⟨fun hkl => ?_, fun h => h ▸ klDiv_self p⟩
  have hterm_ge : ∀ i : ι, 0 ≤ p i * Real.log (p i / q i) - (p i - q i) := fun i => by
    rcases eq_or_lt_of_le (hp.1 i) with hpi0 | hpi_pos
    · rw [← hpi0]; linarith [hq.1 i]
    · have hlog := Real.log_le_sub_one_of_pos (div_pos (hq.1 i) hpi_pos)
      rw [show Real.log (q i / p i) = -Real.log (p i / q i) by
        rw [Real.log_div (hq.1 i).ne' hpi_pos.ne', Real.log_div hpi_pos.ne' (hq.1 i).ne']; ring] at hlog
      have hmul := mul_le_mul_of_nonneg_left hlog hpi_pos.le
      rw [show p i * (q i / p i - 1) = q i - p i by field_simp [hpi_pos.ne']] at hmul; linarith
  have hsum_zero : ∑ i : ι, (p i * Real.log (p i / q i) - (p i - q i)) = 0 := by
    rw [Finset.sum_sub_distrib, Finset.sum_sub_distrib, hp.2, hq.2, sub_self, sub_zero]; exact hkl
  have heach := (Finset.sum_eq_zero_iff_of_nonneg fun j _ => hterm_ge j).mp hsum_zero
  funext i; have hi := heach i (Finset.mem_univ i)
  rcases eq_or_lt_of_le (hp.1 i) with hpi0 | hpi_pos
  · exfalso; rw [← hpi0] at hi; linarith [hq.1 i]
  · by_contra hne
    have hstrict := Real.log_lt_sub_one_of_pos (div_pos (hq.1 i) hpi_pos)
      (fun h1 => hne ((div_eq_one_iff_eq hpi_pos.ne').mp h1).symm)
    rw [show Real.log (q i / p i) = -Real.log (p i / q i) by
      rw [Real.log_div (hq.1 i).ne' hpi_pos.ne', Real.log_div hpi_pos.ne' (hq.1 i).ne']; ring] at hstrict
    have hmul := mul_lt_mul_of_pos_left hstrict hpi_pos
    rw [show p i * (q i / p i - 1) = q i - p i by field_simp [hpi_pos.ne']] at hmul; linarith

theorem gibbs_variational_identity {ι : Type*} [Fintype ι] [Nonempty ι] {p : ι → ℝ}
    (hp : IsProbVec p) (z : ι → ℝ) {β : ℝ} (hβ : 0 < β) :
    (∑ i : ι, p i * z i) + β⁻¹ * shannonEntropy p =
      logSumExp β z - β⁻¹ * klDiv p (softmax β z) := by
  unfold shannonEntropy klDiv logSumExp
  have hterm : ∀ i : ι, p i * Real.log (p i / softmax β z i) =
      p i * Real.log (p i) - β * (p i * z i) + p i * Real.log (∑ j : ι, Real.exp (β * z j)) := fun i => by
    rcases eq_or_lt_of_le (hp.1 i) with h0 | hpos
    · rw [← h0]; simp
    · rw [Real.log_div hpos.ne' (softmax_pos β z i).ne', log_softmax β z i]; ring
  rw [Finset.sum_congr rfl fun i _ => hterm i, Finset.sum_add_distrib, Finset.sum_sub_distrib,
    ← Finset.mul_sum, ← Finset.sum_mul, hp.2, one_mul]
  field_simp [hβ.ne']; ring

private theorem tiltedPartition_pos {ι : Type*} [Fintype ι] [Nonempty ι] {q : ι → ℝ}
    (hq : ∀ i, 0 < q i) (β : ℝ) (r : ι → ℝ) : 0 < tiltedPartition q β r :=
  Finset.sum_pos (fun i _ => mul_pos (hq i) (Real.exp_pos (β * r i))) Finset.univ_nonempty

theorem tiltedSoftmax_isStrictProbVec {ι : Type*} [Fintype ι] [Nonempty ι] {q : ι → ℝ}
    (hq : ∀ i, 0 < q i) (β : ℝ) (r : ι → ℝ) : IsStrictProbVec (tiltedSoftmax q β r) := by
  refine ⟨fun i => div_pos (mul_pos (hq i) (Real.exp_pos (β * r i))) (tiltedPartition_pos hq β r), ?_⟩
  unfold tiltedSoftmax; rw [← Finset.sum_div]; exact div_self (tiltedPartition_pos hq β r).ne'

theorem rlhf_kl_optimal_policy {ι : Type*} [Fintype ι] [Nonempty ι] {p q : ι → ℝ}
    (hp : IsProbVec p) (hq : ∀ i, 0 < q i) (r : ι → ℝ) {β : ℝ} (hβ : 0 < β) :
    (∑ i : ι, p i * r i) - β⁻¹ * klDiv p q ≤ tiltedFreeEnergy q β r ∧
      ((∑ i : ι, p i * r i) - β⁻¹ * klDiv p q = tiltedFreeEnergy q β r ↔
        p = tiltedSoftmax q β r) := by
  have hπ := tiltedSoftmax_isStrictProbVec hq β r
  have hid : (∑ i : ι, p i * r i) - β⁻¹ * klDiv p q =
      tiltedFreeEnergy q β r - β⁻¹ * klDiv p (tiltedSoftmax q β r) := by
    unfold klDiv tiltedFreeEnergy
    have hZ_pos := tiltedPartition_pos hq β r
    have hterm : ∀ i : ι, p i * Real.log (p i / tiltedSoftmax q β r i) =
        p i * Real.log (p i / q i) - β * (p i * r i) + p i * Real.log (tiltedPartition q β r) := fun i => by
      rcases eq_or_lt_of_le (hp.1 i) with h0 | hpos
      · rw [← h0]; simp
      · have hratio : p i / tiltedSoftmax q β r i = (p i / q i) * tiltedPartition q β r / Real.exp (β * r i) := by
          unfold tiltedSoftmax; field_simp [(hq i).ne', hZ_pos.ne', (Real.exp_pos (β * r i)).ne']
        rw [hratio, Real.log_div (mul_pos (div_pos hpos (hq i)) hZ_pos).ne' (Real.exp_pos _).ne',
          Real.log_mul (div_pos hpos (hq i)).ne' hZ_pos.ne', Real.log_exp]; ring
    rw [Finset.sum_congr rfl fun i _ => hterm i, Finset.sum_add_distrib, Finset.sum_sub_distrib,
      ← Finset.mul_sum, ← Finset.sum_mul, hp.2, one_mul]
    field_simp [hβ.ne']; ring
  have hkl_nn := klDiv_nonneg hp hπ
  have hβinv_pos := inv_pos.mpr hβ
  refine ⟨by nlinarith, ⟨fun heq => (klDiv_eq_zero_iff hp hπ).mp (by nlinarith),
    fun hp_eq => by subst hp_eq; rw [klDiv_self] at hid; linarith⟩⟩

/-- Finite-horizon autoregressive next-token transition kernel over vocabulary `V`. -/
abbrev ARPolicy (V : Type*) := (t : ℕ) → (Fin t → V) → V → ℝ

/-- Joint probability `P_{1:T}(y) = ∏_{t < T} P_t(y_t | y_{<t})` of a length-`T` trajectory. -/
def trajProb {V : Type*} (P : ARPolicy V) : (T : ℕ) → (Fin T → V) → ℝ
  | 0, _ => 1
  | T + 1, y => trajProb P T (fun i => y i.castSucc) * P T (fun i => y i.castSucc) (y (Fin.last T))

end SoftmaxAndKL

end Preliminaries

/-! ## Section 2: Relative Measurement & Joint Contrast Optimal Recovery -/

section RelativeMeasurementRecovery

variable {V E : Type*}

/-- Total unsigned error allowance on an oriented walk. -/
def cost (w : E → ℝ) (p : List (E × Bool)) : ℝ :=
  (p.map (fun s => w s.1)).sum

private theorem cost_nonneg {w : E → ℝ} (hw : ∀ e, 0 ≤ w e) (p : List (E × Bool)) :
    0 ≤ cost w p := by
  induction p with
  | nil => simp [cost]
  | cons s p ih => exact add_nonneg (hw s.1) ih

/-- A walk avoids fault set `F` if none of its edges lie in `F` (in either orientation). -/
def Avoids (F : Set E) (p : List (E × Bool)) : Prop := ∀ s ∈ p, s.1 ∉ F

private theorem rmr_path_bound (G : DirGraph V E) (w : E → ℝ) {F : Set E} (q : V → ℝ)
    (hq : ∀ e ∉ F, |d0 G q e| ≤ w e) {a b : V} {p : List (E × Bool)}
    (hp : IsWalk G a b p) (hf : Avoids F p) : |q b - q a| ≤ cost w p := by
  induction p generalizing a with
  | nil => cases hp; simp [cost]
  | cons s tail ih =>
    obtain ⟨hs, ht⟩ := hp
    have h₁ : |q (stepEnd G s) - q a| ≤ w s.1 := by
      rw [← hs, ← stepEval_d0]
      have he := hq s.1 (hf s (List.mem_cons_self ..))
      cases h : s.2 <;> simpa [stepEval, h] using he
    have h₂ := ih ht (fun t ht' => hf t (List.mem_cons_of_mem s ht'))
    calc
      |q b - q a| ≤ |q b - q (stepEnd G s)| + |q (stepEnd G s) - q a| :=
        abs_sub_le _ _ _
      _ ≤ cost w tail + w s.1 := add_le_add h₂ h₁
      _ = cost w (s :: tail) := by simp [cost, add_comm]

private def candidates (G : DirGraph V E) (w : E → ℝ) (F : Set E) (b v : V)
    (t : ℝ) : Set ℝ :=
  {d | d = t ∨ ∃ p, IsWalk G v b p ∧ Avoids F p ∧ cost w p = d}

private theorem capped_witness (G : DirGraph V E) (w : E → ℝ) (hw : ∀ e, 0 ≤ w e)
    (F : Set E) (a b : V) (t : ℝ) (ht : 0 ≤ t)
    (hfar : ¬ ∃ p, IsWalk G a b p ∧ Avoids F p ∧ cost w p < t) :
    ∃ q : V → ℝ, q a = t ∧ q b = 0 ∧ ∀ e ∉ F, |d0 G q e| ≤ w e := by
  let S := fun v => candidates G w F b v t
  let q := fun v => sInf (S v)
  have cap (v : V) : t ∈ S v := Or.inl rfl
  have ne (v : V) : (S v).Nonempty := ⟨t, cap v⟩
  have nonneg (v : V) : 0 ∈ lowerBounds (S v) := by
    rintro d (rfl | ⟨p, _, _, rfl⟩)
    · exact ht
    · exact cost_nonneg hw p
  have below (v : V) : BddBelow (S v) := ⟨0, nonneg v⟩
  have lecap (v : V) : q v ≤ t := csInf_le (below v) (cap v)
  have edge (s : E × Bool) (hs : s.1 ∉ F) :
      q (stepStart G s) ≤ q (stepEnd G s) + w s.1 := by
    apply sub_le_iff_le_add.mp
    apply le_csInf (ne (stepEnd G s))
    rintro d (rfl | ⟨p, hp, hf, rfl⟩)
    · linarith [lecap (stepStart G s), hw s.1]
    · have extpath : cost w (s :: p) ∈ S (stepStart G s) := by
        refine Or.inr ⟨s :: p, ⟨rfl, hp⟩, ?_, rfl⟩
        intro u hu
        rcases List.mem_cons.mp hu with rfl | hi
        · exact hs
        · exact hf u hi
      have h := csInf_le (below _) extpath
      change q (stepStart G s) ≤ w s.1 + cost w p at h
      linarith
  refine ⟨q, le_antisymm (lecap a) (le_csInf (ne a) ?_), ?_, ?_⟩
  · rintro d (rfl | ⟨p, hp, hf, rfl⟩)
    · exact le_rfl
    · exact le_of_not_gt (fun h => hfar ⟨p, hp, hf, h⟩)
  · apply le_antisymm _ (le_csInf (ne b) (nonneg b))
    exact csInf_le (below b) (Or.inr ⟨[], rfl, by simp [Avoids], by simp [cost]⟩)
  · intro e he
    have h₁ := edge (e, true) he
    have h₂ := edge (e, false) he
    simp only [stepStart, stepEnd, ↓reduceIte, Bool.false_eq_true] at h₁ h₂
    exact abs_le.mpr ⟨by dsimp [d0]; linarith, by dsimp [d0]; linarith⟩

/-- Duality between a surviving path budget and bounded variation of all
potentials obeying the surviving edge inequalities. -/
theorem path_budget_iff (G : DirGraph V E) (w : E → ℝ) (hw : ∀ e, 0 ≤ w e)
    (F : Set E) (a b : V) (r : ℝ) (hr : 0 ≤ r) :
    (∀ q : V → ℝ, (∀ e ∉ F, |d0 G q e| ≤ w e) → |q b - q a| ≤ r) ↔
      ∀ t : ℝ, r < t → ∃ p, IsWalk G a b p ∧ Avoids F p ∧ cost w p < t := by
  constructor
  · intro h t ht
    by_contra hfar
    obtain ⟨q, ha, hb, hq⟩ := capped_witness G w hw F a b t (hr.trans ht.le) hfar
    have hbound := h q hq
    rw [ha, hb, zero_sub, abs_neg, abs_of_nonneg (hr.trans ht.le)] at hbound
    linarith
  · intro h q hq
    apply le_of_forall_gt_imp_ge_of_dense
    intro t ht
    obtain ⟨p, hp, hf, hc⟩ := h t ht
    exact (rmr_path_bound G w q hq hp hf).trans hc.le

private theorem scalar_decoder {X : Type*} (S : X → Set ℝ) (r : ℝ)
    (width : ∀ x u, u ∈ S x → ∀ v ∈ S x, u - v ≤ 2 * r) :
    ∃ decode : X → ℝ, ∀ x u, u ∈ S x → |decode x - u| ≤ r := by
  refine ⟨fun x => sInf (S x) + r, ?_⟩
  intro x u hu
  have hlower : u - 2 * r ∈ lowerBounds (S x) := fun v hv => by linarith [width x u hu v hv]
  have lo := csInf_le (show BddBelow (S x) from ⟨_, hlower⟩) hu
  have hi := le_csInf (show (S x).Nonempty from ⟨u, hu⟩) hlower
  exact abs_le.mpr ⟨by linarith, by linarith⟩

/-- Exact minimax certificate for a contrast of vertex potentials under unknown fault sets. -/
theorem decoder_iff_surviving_walks (G : DirGraph V E) (faults : Set (Set E))
    (w : E → ℝ) (hw : ∀ e, 0 ≤ w e) (a b : V) (r : ℝ) (hr : 0 ≤ r) :
    (∃ decode : (E → ℝ) → ℝ, ∀ (y : E → ℝ) (p : V → ℝ) (F : Set E), F ∈ faults →
      (∀ e ∉ F, |y e - d0 G p e| ≤ w e) → |decode y - (p b - p a)| ≤ r) ↔
      ∀ A ∈ faults, ∀ B ∈ faults, ∀ t : ℝ, r < t →
        ∃ p, IsWalk G a b p ∧ Avoids (A ∪ B) p ∧ cost w p < t := by
  classical
  constructor
  · rintro ⟨decode, hdecode⟩ A hA B hB
    apply (path_budget_iff G w hw (A ∪ B) a b r hr).mp
    intro q hq
    let y := fun e => if e ∈ A then -d0 G q e else if e ∈ B then d0 G q e else 0
    have hp := hdecode y q A hA (by
      intro e he
      by_cases hb : e ∈ B
      · simpa [y, he, hb] using hw e
      · simpa [y, he, hb] using hq e (by simp [he, hb]))
    have hm := hdecode y (-q) B hB (by
      intro e he
      by_cases ha : e ∈ A
      · simpa [y, ha, d0_neg] using hw e
      · simpa [y, ha, he, d0_neg] using hq e (by simp [ha, he]))
    simp only [Pi.neg_apply] at hm
    obtain ⟨hp₁, hp₂⟩ := abs_le.mp hp
    obtain ⟨hm₁, hm₂⟩ := abs_le.mp hm
    exact abs_le.mpr ⟨by linarith, by linarith⟩
  · intro h
    let S := fun y : E → ℝ => {d : ℝ | ∃ (p : V → ℝ) (F : Set E), F ∈ faults ∧
      (∀ e ∉ F, |y e - d0 G p e| ≤ w e) ∧ p b - p a = d}
    obtain ⟨decode, hd⟩ := scalar_decoder S r (by
      rintro y _ ⟨p, A, hA, hp, rfl⟩ _ ⟨q, B, hB, hq, rfl⟩
      let z := fun v => (p v - q v) / 2
      have hz : ∀ e ∉ A ∪ B, |d0 G z e| ≤ w e := by
        intro e he
        obtain ⟨hp₁, hp₂⟩ := abs_le.mp (hp e (fun ha => he (Or.inl ha)))
        obtain ⟨hq₁, hq₂⟩ := abs_le.mp (hq e (fun hb => he (Or.inr hb)))
        simp only [d0] at hp₁ hp₂ hq₁ hq₂
        exact abs_le.mpr ⟨by dsimp [d0, z]; linarith, by dsimp [d0, z]; linarith⟩
      have hdif := (abs_le.mp (((path_budget_iff G w hw (A ∪ B) a b r hr).mpr
        (h A hA B hB)) z hz)).2
      dsimp [z] at hdif
      linarith)
    exact ⟨decode, fun y p F hF hp => hd y _ ⟨p, F, hF, hp, rfl⟩⟩

end RelativeMeasurementRecovery

section JointContrastRecovery

variable {n : ℕ}

noncomputable def columnMean (y : Fin n → Fin n → ℝ) (j : Fin n) : ℝ :=
  (∑ i, y i j) / n

private theorem column_error (y : Fin n → Fin n → ℝ) (p : Fin n → ℝ) (ε : ℝ)
    (diag : ∀ i, y i i = 0) (good : ∀ i j, |y i j - (p j - p i)| ≤ ε) (j : Fin n) :
    |∑ i, (y i j - (p j - p i))| ≤ (n - 1 : ℝ) * ε := by
  calc
    |∑ i, (y i j - (p j - p i))| ≤ ∑ i, |y i j - (p j - p i)| :=
      Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i : Fin n, (ε - if i = j then ε else 0) := by
      apply Finset.sum_le_sum
      intro i _
      by_cases h : i = j
      · subst i; simp [diag]
      · simpa [h] using good i j
    _ = _ := by simp [Finset.sum_sub_distrib, Finset.sum_ite_eq', nsmul_eq_mul]; ring

/-- The column-mean estimator simultaneously controls every pairwise difference. -/
theorem columnMean_all_pairs (hn : 0 < n) (y : Fin n → Fin n → ℝ)
    (p : Fin n → ℝ) (ε r : ℝ)
    (diag : ∀ i, y i i = 0) (good : ∀ i j, |y i j - (p j - p i)| ≤ ε)
    (budget : 2 * ((n : ℝ) - 1) * ε ≤ n * r) (i j : Fin n) :
    |(columnMean y j - columnMean y i) - (p j - p i)| ≤ r := by
  have hn' : 0 < (n : ℝ) := by exact_mod_cast hn
  let e := fun j : Fin n => ∑ k, (y k j - (p j - p k))
  have bound (j : Fin n) : |e j| ≤ (n - 1 : ℝ) * ε := column_error y p ε diag good j
  have eqn : (n : ℝ) * ((columnMean y j - columnMean y i) - (p j - p i)) = e j - e i := by
    simp only [columnMean, e, Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ,
      Fintype.card_fin, nsmul_eq_mul]
    field_simp
    ring
  have h := abs_sub (e j) (e i)
  rw [← eqn, abs_mul, abs_of_pos hn'] at h
  apply (mul_le_mul_iff_right₀ hn').mp
  linarith [bound j, bound i]

private def commonTable (ε : ℝ) (i j : Fin n) : ℝ :=
  if i < j then ε else if j < i then -ε else 0

private def stepPotential (ε : ℝ) (k i : Fin n) : ℝ :=
  if i ≤ k then 0 else 2 * ε

private theorem step_fits (ε : ℝ) (hε : 0 ≤ ε) (k i j : Fin n) :
    |commonTable ε i j - (stepPotential ε k j - stepPotential ε k i)| ≤ ε := by
  simp only [commonTable, stepPotential, abs_le]
  split_ifs <;> first | omega | constructor <;> linarith

private theorem steps_force_budget (hn : 2 ≤ n) (ε r : ℝ) (estimate : Fin n → ℝ)
    (fit : ∀ k i j, |(estimate j - estimate i) -
      (stepPotential ε k j - stepPotential ε k i)| ≤ r) :
    2 * ((n : ℝ) - 1) * ε ≤ n * r := by
  let v := fun k : ℕ => (⟨min k (n - 1), by omega⟩ : Fin n)
  let f := fun k : ℕ => estimate (v k)
  have hstep (k : ℕ) (hk : k < n - 1) : 2 * ε - r ≤ f (k + 1) - f k := by
    have hlt : v k < v (k + 1) := by change min k (n - 1) < min (k + 1) (n - 1); omega
    have h := (abs_le.mp (fit (v k) (v k) (v (k + 1)))).1
    simp only [stepPotential, not_le_of_gt hlt, ↓reduceIte, le_refl, sub_zero] at h
    change 2 * ε - r ≤ estimate (v (k + 1)) - estimate (v k)
    linarith
  have hsum := Finset.sum_le_sum (s := Finset.range (n - 1))
    (f := fun _ => 2 * ε - r) (g := fun k => f (k + 1) - f k)
    (fun k hk => hstep k (Finset.mem_range.mp hk))
  rw [Finset.sum_range_sub] at hsum
  simp only [Finset.sum_const, Finset.card_range, nsmul_eq_mul] at hsum
  have hn' : (1 : ℕ) ≤ n := by omega
  rw [Nat.cast_sub hn', Nat.cast_one] at hsum
  have hlast (i : Fin n) : stepPotential ε (v (n - 1)) i = 0 := by
    have h : i ≤ v (n - 1) := by change i.val ≤ min (n - 1) (n - 1); have := i.isLt; omega
    simp [stepPotential, h]
  have hcap := (abs_le.mp (fit (v (n - 1)) (v 0) (v (n - 1)))).2
  simp only [hlast] at hcap
  change estimate (v (n - 1)) - estimate (v 0) - (0 - 0) ≤ r at hcap
  change ((n : ℝ) - 1) * (2 * ε - r) ≤ estimate (v (n - 1)) - estimate (v 0) at hsum
  nlinarith

/-- Sharp minimax radius for simultaneous coherent pairwise recovery: `2(n - 1)ε / n`. -/
theorem coherent_decoder_iff (hn : 2 ≤ n) (ε r : ℝ) (hε : 0 ≤ ε) :
    (∃ decode : (Fin n → Fin n → ℝ) → Fin n → ℝ, ∀ (y : Fin n → Fin n → ℝ)
      (p : Fin n → ℝ), (∀ i, y i i = 0) → (∀ i j, |y i j - (p j - p i)| ≤ ε) →
        ∀ i j, |(decode y j - decode y i) - (p j - p i)| ≤ r) ↔
      2 * ((n : ℝ) - 1) * ε ≤ n * r := by
  constructor
  · rintro ⟨d, hd⟩
    let y : Fin n → Fin n → ℝ := commonTable ε
    have diag (i : Fin n) : y i i = 0 := by simp [y, commonTable]
    exact steps_force_budget hn ε r (d y) (fun k =>
      hd y (stepPotential ε k) diag (step_fits ε hε k))
  · intro budget
    exact ⟨columnMean, fun y p hdiag hgood => columnMean_all_pairs (by omega) y p ε r hdiag hgood budget⟩

private theorem centroid_radius {X : Type*} [DecidableEq X] (S : Finset X) (hs : S.Nonempty)
    (p : X → Fin n → ℝ) (D : ℝ) (diam : ∀ x ∈ S, ∀ z ∈ S, ∀ i j,
      |(p z j - p z i) - (p x j - p x i)| ≤ D) :
    ∃ h : Fin n → ℝ, ∀ x ∈ S, ∀ i j,
      |(h j - h i) - (p x j - p x i)| ≤ ((S.card : ℝ) - 1) * D / S.card := by
  let h := fun i => (∑ z ∈ S, p z i) / S.card
  refine ⟨h, ?_⟩
  intro x hx i j
  have hpos : 0 < (S.card : ℝ) := by exact_mod_cast Finset.card_pos.mpr hs
  let e := fun z => (p z j - p z i) - (p x j - p x i)
  have ident : (S.card : ℝ) * ((h j - h i) - (p x j - p x i)) = ∑ z ∈ S, e z := by
    simp only [h, e, Finset.sum_sub_distrib, Finset.sum_const, nsmul_eq_mul]
    field_simp
  have upper : |∑ z ∈ S, e z| ≤ ((S.card : ℝ) - 1) * D := by
    calc
      _ ≤ ∑ z ∈ S, |e z| := Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ z ∈ S, (D - if z = x then D else 0) := by
        apply Finset.sum_le_sum
        intro z hz
        by_cases eq : z = x
        · subst z; simp [e]
        · simpa [e, eq] using diam x hx z hz i j
      _ = _ := by simp [Finset.sum_sub_distrib, Finset.sum_ite_eq', hx, nsmul_eq_mul]; ring
  rw [← ident, abs_mul, abs_of_pos hpos] at upper
  exact (le_div_iff₀ hpos).mpr (by linarith)

/-- On `n ≥ 2` objects all `n` candidate worlds may be needed to certify failure. -/
theorem sharp_world_count (n : ℕ) (hn : 2 ≤ n) :
    ∃ (p : Fin n → Fin n → ℝ) (y : Fin n → Fin n → ℝ) (r : ℝ),
      (∀ x i j, |y i j - (p x j - p x i)| ≤ 1) ∧
      (∀ omitted : Fin n, ∃ h : Fin n → ℝ, ∀ x, x ≠ omitted → ∀ i j,
        |(h j - h i) - (p x j - p x i)| ≤ r) ∧
      ¬ ∃ h : Fin n → ℝ, ∀ x i j, |(h j - h i) - (p x j - p x i)| ≤ r := by
  classical
  let p : Fin n → Fin n → ℝ := stepPotential 1
  let y : Fin n → Fin n → ℝ := commonTable 1
  let r := ((n : ℝ) - 2) * 2 / (n - 1)
  have fits (x i j : Fin n) : |y i j - (p x j - p x i)| ≤ 1 :=
    step_fits 1 zero_le_one x i j
  refine ⟨p, y, r, fits, ?_, ?_⟩
  · intro omitted
    let S := Finset.univ.erase omitted
    have card : S.card = n - 1 := by simp [S]
    have scard : (S.card : ℝ) = n - 1 := by rw [card, Nat.cast_sub (by omega : 1 ≤ n)]; norm_num
    have sn : S.Nonempty := Finset.card_pos.mp (by rw [card]; omega)
    have diameter (x : Fin n) (_ : x ∈ S) (z : Fin n) (_ : z ∈ S) (i j : Fin n) :
        |(p z j - p z i) - (p x j - p x i)| ≤ 2 := by
      obtain ⟨h₁, h₂⟩ := abs_le.mp (fits x i j)
      obtain ⟨h₃, h₄⟩ := abs_le.mp (fits z i j)
      exact abs_le.mpr ⟨by linarith, by linarith⟩
    obtain ⟨h, hh⟩ := centroid_radius S sn p 2 diameter
    refine ⟨h, fun x hx i j => ?_⟩
    have he := hh x (by simpa [S] using hx) i j
    rw [scard] at he
    change _ ≤ ((n : ℝ) - 2) * 2 / (n - 1)
    linarith only [he, show ((n : ℝ) - 1 - 1) * 2 / (n - 1) = (n - 2) * 2 / (n - 1) by ring]
  · rintro ⟨h, hh⟩
    have lb := steps_force_budget hn 1 r h hh
    have hn' : (1 : ℝ) < n := by exact_mod_cast (show 1 < n by omega)
    have hpos : 0 < (n : ℝ) - 1 := sub_pos.mpr hn'
    dsimp [r] at lb
    field_simp [hpos.ne'] at lb
    nlinarith

end JointContrastRecovery

/-! ## Section 3: Mixed-Comparison Short Cycles & Boxed Router Margins -/

section MixedComparisonCycles

variable {n m : ℕ} {X : Type*}

private theorem walk_lower (src dst : Fin m → Fin n) (g : Fin m → ℝ)
    (h : Fin n → ℝ) (r : ℝ) {c : List (Fin m)} {u v : Fin n}
    (hc : IsFwdWalk src dst u v c)
    (he : ∀ e ∈ c, h (dst e) - h (src e) - g e ≤ r) :
    h v - h u - dirWalkSum g c ≤ (c.length : ℝ) * r := by
  induction c generalizing u with
  | nil => cases hc; simp [dirWalkSum]
  | cons e c ih =>
    have h₁ := he e (List.mem_cons_self ..)
    have h₂ := ih hc.2 (fun k hk => he k (List.mem_cons_of_mem e hk))
    rw [hc.1] at h₁
    rw [dirWalkSum_cons, List.length_cons, Nat.cast_add, Nat.cast_one, add_mul]
    linarith

private theorem sum_allowance (g : Fin m → ℝ) (r : ℝ) (c : List (Fin m)) :
    dirWalkSum (fun e => r + g e) c = (c.length : ℝ) * r + dirWalkSum g c := by
  induction c with
  | nil => simp [dirWalkSum]
  | cons e c ih =>
    rw [dirWalkSum_cons, dirWalkSum_cons, ih, List.length_cons, Nat.cast_add, Nat.cast_one]
    ring

/-- Short directed cycles with per-edge world selection characterize simultaneous one-sided
contrast error. -/
theorem common_estimate_iff_short_cycles [Fintype X] [Nonempty X]
    (src dst : Fin m → Fin n) (p : X → Fin n → ℝ) (r : ℝ) :
    (∃ h : Fin n → ℝ, ∀ x e, (h (dst e) - h (src e)) -
      (p x (dst e) - p x (src e)) ≤ r) ↔
      ∀ (v : Fin n) (c : List (Fin m)), c.length ≤ n → IsFwdWalk src dst v v c →
        ∀ selectWorld : Fin m → X,
          -dirWalkSum (fun e => p (selectWorld e) (dst e) - p (selectWorld e) (src e)) c ≤
            (c.length : ℝ) * r := by
  classical
  constructor
  · rintro ⟨h, hh⟩ v c _ hc label
    simpa using walk_lower src dst _ h r hc (fun e _ => hh (label e) e)
  · intro hcycles
    let read := fun (e : Fin m) (x : X) => p x (dst e) - p x (src e)
    have minima (e : Fin m) : ∃ x : X, ∀ y, read e x ≤ read e y := by
      obtain ⟨x, _, hx⟩ := Finset.exists_min_image Finset.univ (read e) Finset.univ_nonempty
      exact ⟨x, fun y => hx y (Finset.mem_univ _)⟩
    choose label hlabel using minima
    let g := fun e => read e (label e)
    let w := fun e => r + g e
    have no_neg (v : Fin n) (c : List (Fin m)) (_ : 0 < c.length) (hn : c.length ≤ n)
        (hc : IsFwdWalk src dst v v c) : 0 ≤ dirWalkSum w c := by
      rw [show dirWalkSum w c = _ from sum_allowance g r c]
      have h : -dirWalkSum g c ≤ (c.length : ℝ) * r := hcycles v c hn hc label
      linarith
    refine ⟨bfIter src dst w n, ?_⟩
    intro x e
    have h := bellmanFord_potential src dst w no_neg e
    have le : g e ≤ p x (dst e) - p x (src e) := hlabel e x
    change _ ≤ r + g e at h
    linarith

/-- Helly-style reduction: simultaneous feasibility across all worlds holds iff it holds on every
subfamily of at most `n` worlds. -/
theorem common_estimate_iff_small_subfamilies [Fintype X] [Nonempty X]
    (src dst : Fin m → Fin n) (p : X → Fin n → ℝ) (r : ℝ) :
    (∃ h : Fin n → ℝ, ∀ x e, (h (dst e) - h (src e)) -
      (p x (dst e) - p x (src e)) ≤ r) ↔
      ∀ S : Finset X, S.card ≤ n → ∃ h : Fin n → ℝ, ∀ x ∈ S, ∀ e,
        (h (dst e) - h (src e)) - (p x (dst e) - p x (src e)) ≤ r := by
  classical
  constructor
  · rintro ⟨h, hh⟩ S _
    exact ⟨h, fun x _ => hh x⟩
  · intro small
    apply (common_estimate_iff_short_cycles src dst p r).mpr
    intro v c hn hc label
    let S := (c.map label).toFinset
    have hcard : S.card ≤ n :=
      ((c.map label).toFinset_card_le.trans_eq (List.length_map ..)).trans hn
    obtain ⟨h, hh⟩ := small S hcard
    have on_edge (e : Fin m) (he : e ∈ c) : label e ∈ S :=
      List.mem_toFinset.mpr (List.mem_map.mpr ⟨e, he, rfl⟩)
    simpa using walk_lower src dst _ h r hc (fun e he => hh (label e) (on_edge e he) e)

end MixedComparisonCycles

section BoxedRouterMargin

variable {n K : ℕ} {src dst : Fin K → Fin n}

private theorem walkBound {w : Fin K → ℝ} {x : Fin n → ℝ}
    {u v : Fin n} {γ : List (Fin K)}
    (hx : ∀ e ∈ γ, x (dst e) - x (src e) ≤ w e)
    (hw : IsFwdWalk src dst u v γ) :
    x v - x u ≤ dirWalkSum w γ := by
  induction γ generalizing u with
  | nil => change u = v at hw; subst v; simp [dirWalkSum]
  | cons e tl ih =>
    rw [dirWalkSum_cons]
    obtain ⟨hs, ht⟩ := hw
    subst u
    linarith [hx e (by simp), ih (fun f hf => hx f (List.mem_cons_of_mem _ hf)) ht]

private theorem shiftedWalk (w : Fin K → ℝ) (hi : Fin n → ℝ) (m : ℝ)
    {u v : Fin n} {γ : List (Fin K)} (hw : IsFwdWalk src dst u v γ) :
    dirWalkSum (fun e => w e - m + hi (src e) - hi (dst e)) γ =
      dirWalkSum w γ - m * (γ.length : ℝ) + hi u - hi v := by
  induction γ generalizing u with
  | nil => change u = v at hw; subst v; simp [dirWalkSum]
  | cons e tl ih =>
    obtain ⟨hs, ht⟩ := hw
    subst u
    rw [dirWalkSum_cons, dirWalkSum_cons, ih ht]
    simp only [List.length_cons, Nat.cast_add, Nat.cast_one]
    ring

/-- Every point of the joint box-margin frontier is decided by cycles of length `≤ n` and open
paths of length `< n`. -/
theorem boxed_margin_iff_bounded_walks
    (src dst : Fin K → Fin n) (w : Fin K → ℝ) (lo hi : Fin n → ℝ) (m : ℝ) :
    (∃ x : Fin n → ℝ, (∀ v, lo v ≤ x v ∧ x v ≤ hi v) ∧
      ∀ e, x (dst e) - x (src e) + m ≤ w e) ↔
    (∀ v γ, IsFwdWalk src dst v v γ → γ.length ≤ n →
      m * (γ.length : ℝ) ≤ dirWalkSum w γ) ∧
    (∀ u v γ, IsFwdWalk src dst u v γ → γ.length < n →
      lo v + m * (γ.length : ℝ) ≤ hi u + dirWalkSum w γ) := by
  let c := fun e => w e - m + hi (src e) - hi (dst e)
  constructor
  · rintro ⟨x, hb, he⟩
    have hedge : ∀ e, (x (dst e) - hi (dst e)) - (x (src e) - hi (src e)) ≤ c e := by
      intro e
      dsimp [c]
      linarith [he e]
    have path {u v γ} (h : IsFwdWalk src dst u v γ) :
        x v - x u + m * (γ.length : ℝ) ≤ dirWalkSum w γ := by
      have hh := walkBound (x := fun v => x v - hi v) (fun e _ => hedge e) h
      rw [show dirWalkSum c γ = _ from shiftedWalk w hi m h] at hh
      linarith
    constructor
    · intro v γ h _
      simpa using path h
    · intro u v γ h _
      linarith [path h, (hb v).1, (hb u).2]
  · rintro ⟨cycles, paths⟩
    have hc : ∀ p (γ : List (Fin K)), 0 < γ.length → γ.length ≤ n →
        IsFwdWalk src dst p p γ → 0 ≤ dirWalkSum c γ := by
      intro p γ _ hl hw
      rw [show dirWalkSum c γ = _ from shiftedWalk w hi m hw]
      linarith [cycles p γ hw hl]
    let d := bfIter src dst c n
    refine ⟨fun v => hi v + d v, ?_, ?_⟩
    · intro v
      obtain ⟨u, γ, _, hw, hval⟩ := bfIter_realized_by_walk src dst c n v
      obtain ⟨short, hl, hs, hle⟩ := exists_short_walk_le c hc _ u v γ rfl hw
      have hshift := shiftedWalk w hi m hs
      change dirWalkSum c short = _ at hshift
      have hu : d v ≤ 0 := by
        simpa [d, bfIter] using bfIter_anti src dst c (Nat.zero_le n) v
      change dirWalkSum c γ = d v at hval
      exact ⟨by linarith [paths u v short hs hl], by linarith⟩
    · intro e
      have hh := bellmanFord_potential src dst c hc e
      change d (dst e) - d (src e) ≤ w e - m + hi (src e) - hi (dst e) at hh
      linarith

private theorem robust_pair_iff {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    {E : ℕ} (W : Fin E → V) (x : V) (i j : Fin E) (b : Fin E → ℝ) (r m : ℝ) (hr : 0 ≤ r) :
    (∀ δ : V, ‖δ‖ ≤ r →
      inner ℝ (W j) (x + δ) + b j + m ≤ inner ℝ (W i) (x + δ) + b i) ↔
    b j - b i + m ≤ inner ℝ (W i - W j) x - r * ‖W i - W j‖ := by
  constructor
  · intro h
    by_cases hz : W i - W j = 0
    · have he := h 0 (by simpa using hr)
      have hij : W i = W j := sub_eq_zero.mp hz
      simp only [add_zero, hij] at he
      rw [hz]
      simpa using (show b j - b i + m ≤ 0 by linarith)
    · let δ := boundaryStep W (i, j) r
      have he := h δ (le_of_eq (norm_boundaryStep hr hz))
      have hi' : inner ℝ (W i - W j) δ = -r * ‖W i - W j‖ :=
        inner_boundaryStep (W := W) (p := (i, j)) (r := r) hz
      rw [inner_sub_left] at hi' ⊢
      simp only [inner_add_right] at he
      linarith
  · intro h δ hδ
    have hcs := (neg_le_abs (inner ℝ (W i - W j) δ)).trans
      ((abs_real_inner_le_norm _ _).trans (mul_le_mul_of_nonneg_left hδ (norm_nonneg _)))
    rw [inner_sub_left] at hcs h
    simp only [inner_add_right]
    linarith

/-- A single bounded bias meets the target margins on every closed token ball iff the
radius-corrected edge gaps pass all bounded cycle and path tests. -/
theorem robust_batch_margin_iff_bounded_walks {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] {E T : ℕ} (W : Fin E → V)
    (X : Fin T → V) (S : Fin T → Finset (Fin E)) (lo hi : Fin E → ℝ)
    (r : Fin T → ℝ) (hr : ∀ t, 0 ≤ r t) (m : ℝ) :
    let w := fun e => batchGap W X S e - r (batchTok S e) * ‖W (batchSrc S e) - W (batchDst S e)‖
    (∃ b : Fin E → ℝ, (∀ i, lo i ≤ b i ∧ b i ≤ hi i) ∧
      ∀ t i, i ∈ S t → ∀ j, j ∉ S t → ∀ δ : V, ‖δ‖ ≤ r t →
      inner ℝ (W j) (X t + δ) + b j + m ≤ inner ℝ (W i) (X t + δ) + b i) ↔
    (∀ v γ, IsFwdWalk (batchSrc S) (batchDst S) v v γ → γ.length ≤ E →
      m * (γ.length : ℝ) ≤ dirWalkSum w γ) ∧
    ∀ u v γ, IsFwdWalk (batchSrc S) (batchDst S) u v γ → γ.length < E →
      lo v + m * (γ.length : ℝ) ≤ hi u + dirWalkSum w γ := by
  dsimp only
  rw [← boxed_margin_iff_bounded_walks]
  apply exists_congr
  intro b
  apply and_congr_right
  intro _
  constructor
  · intro h e
    exact (robust_pair_iff W _ _ _ b _ m (hr _)).mp
      (h (batchTok S e) (batchSrc S e) ((batchEdgeEquiv S e).2.1)
        (batchDst S e) ((batchEdgeEquiv S e).2.2))
  · intro h t i hi' j hj
    apply (robust_pair_iff W _ _ _ b _ m (hr _)).mpr
    simpa [batchGap, batchSrc, batchDst, batchTok] using
      h ((batchEdgeEquiv S).symm ⟨(t, i, j), ⟨hi', hj⟩⟩)

/-- Whenever no shared boxed bias works across a tagged batch, a conflict already occurs on a
subbatch of at most `n` tags. -/
theorem boxed_feasible_iff_small_subbatches {τ : Type*} [DecidableEq τ]
    (src dst : Fin K → Fin n) (w : Fin K → ℝ) (tag : Fin K → τ) (lo hi : Fin n → ℝ) :
    (∃ b : Fin n → ℝ, (∀ v, lo v ≤ b v ∧ b v ≤ hi v) ∧
      ∀ e, b (dst e) - b (src e) ≤ w e) ↔
    ∀ s : Finset τ, s.card ≤ n → ∃ b : Fin n → ℝ,
      (∀ v, lo v ≤ b v ∧ b v ≤ hi v) ∧
      ∀ e, tag e ∈ s → b (dst e) - b (src e) ≤ w e := by
  constructor
  · rintro ⟨b, hb, he⟩ s _
    exact ⟨b, hb, fun e _ => he e⟩
  · intro h
    have localWalk {u v γ} (hw : IsFwdWalk src dst u v γ) (hl : γ.length ≤ n) :
        ∃ b : Fin n → ℝ, (∀ z, lo z ≤ b z ∧ b z ≤ hi z) ∧ b v - b u ≤ dirWalkSum w γ := by
      have hlen : (γ.map tag).toFinset.card ≤ n :=
        (List.toFinset_card_le _).trans (by simpa using hl)
      obtain ⟨b, hb, he⟩ := h _ hlen
      exact ⟨b, hb, walkBound (fun e hm => he e (by simp [List.mem_map_of_mem hm])) hw⟩
    have box := boxed_margin_iff_bounded_walks src dst w lo hi 0
    simp only [add_zero, zero_mul] at box
    apply box.mpr
    constructor
    · intro v γ hw hl
      obtain ⟨b, _, hh⟩ := localWalk hw hl
      simpa using hh
    · intro u v γ hw hl
      obtain ⟨b, hb, hh⟩ := localWalk hw hl.le
      linarith [(hb v).1, (hb u).2]

/-- The subbatch bound is sharp even for Top-1 routing with unit margin and a symmetric box. -/
theorem top_one_subbatch_bound_sharp (n : ℕ) (hn : 2 ≤ n) :
    ∃ (scores : Fin n → Fin n → ℝ) (B : ℝ), 0 ≤ B ∧ ∀ s : Finset (Fin n),
      (∃ b : Fin n → ℝ, (∀ i, |b i| ≤ B) ∧ ∀ t ∈ s, ∀ j, j ≠ t →
        scores t j + b j + 1 ≤ scores t t + b t) ↔ s ≠ Finset.univ := by
  classical
  let next (i : Fin n) : Fin n :=
    if h : i.val + 1 < n then ⟨i.val + 1, h⟩ else ⟨0, by omega⟩
  have hnext (i : Fin n) : next i ≠ i := by
    intro h
    have hv := congrArg Fin.val h
    dsimp [next] at hv
    split at hv <;> simp at hv
    omega
  let scores (t j : Fin n) : ℝ := if j = t ∨ j = next t then 0 else -(n : ℝ)
  refine ⟨scores, n, Nat.cast_nonneg _, fun s => ⟨?_, ?_⟩⟩
  · rintro ⟨b, _, hb⟩ rfl
    haveI : Nonempty (Fin n) := ⟨⟨0, by omega⟩⟩
    obtain ⟨t, ht, hmin⟩ := Finset.exists_min_image Finset.univ b Finset.univ_nonempty
    have hsucc := hb t ht (next t) (hnext t)
    simp [scores] at hsucc
    linarith [hmin (next t) (Finset.mem_univ _)]
  · intro hs
    obtain ⟨q, hq⟩ : ∃ q, q ∉ s := by
      by_contra! h
      exact hs (Finset.eq_univ_of_forall h)
    let dist (i : Fin n) := if i.val ≤ q.val then q.val - i.val else n + q.val - i.val
    have hdist (i : Fin n) : dist i < n := by
      simp only [dist]; split <;> omega
    have hstep {t : Fin n} (ht : t ≠ q) : dist (next t) + 1 = dist t := by
      have hne : t.val ≠ q.val := fun h => ht (Fin.ext h)
      dsimp [dist, next]
      split_ifs <;> simp_all <;> omega
    refine ⟨fun i => (dist i : ℝ), ?_, ?_⟩
    · intro i
      rw [abs_of_nonneg (Nat.cast_nonneg _)]
      change (dist i : ℝ) ≤ (n : ℝ)
      exact_mod_cast (hdist i).le
    · intro t ht j hj
      have htq : t ≠ q := fun h => hq (h ▸ ht)
      by_cases h : j = next t
      · subst j
        simpa [scores] using (show (dist (next t) : ℝ) + 1 ≤ (dist t : ℝ) by
          exact_mod_cast (hstep htq).le)
      · simp [scores, hj, h]
        have hh : (dist j : ℝ) + 1 ≤ (n : ℝ) := by exact_mod_cast hdist j
        linarith [Nat.cast_nonneg (α := ℝ) (dist t)]

end BoxedRouterMargin

/-! ## Section 4: Matched & Held-Out Oversight Cycle/Path Audits -/

section MatchedOversightAudit

variable {n m : ℕ}

def starts (src dst : Fin m → Fin n) : Fin (m + m) → Fin n := Fin.addCases src dst

def intervalCost (score err : Fin m → ℝ) : Fin (m + m) → ℝ :=
  Fin.addCases (fun i => score i + err i) (fun i => -score i + err i)

def Fits (src dst : Fin m → Fin n) (score err : Fin m → ℝ) (r : ℝ) : Prop :=
  ∃ p : Fin n → ℝ, ∀ i, |score i - (p (dst i) - p (src i))| ≤ err i + r

private theorem sum_shift {k : ℕ} (w : Fin k → ℝ) (r : ℝ) (c : List (Fin k)) :
    dirWalkSum (fun e => w e + r) c = dirWalkSum w c + (c.length : ℝ) * r := by
  induction c with
  | nil => simp [dirWalkSum]
  | cons i c ih =>
    rw [dirWalkSum_cons, dirWalkSum_cons, ih, List.length_cons, Nat.cast_succ]
    ring

/-- The exact permitted extra uniform error on an incomplete design with heterogeneous row errors
is characterized by short closed walks of length `≤ n`. -/
theorem fits_iff_short_cycles (src dst : Fin m → Fin n) (score err : Fin m → ℝ) (r : ℝ) :
    Fits src dst score err r ↔ ∀ (u : Fin n) (c : List (Fin (m + m))),
      0 < c.length → c.length ≤ n → IsFwdWalk (starts src dst) (starts dst src) u u c →
      -dirWalkSum (intervalCost score err) c ≤ (c.length : ℝ) * r := by
  let a := starts src dst
  let b := starts dst src
  let w := intervalCost score err
  let h := conservative_dissipative_potential_iff_bounded a b (fun i => w i + r)
  have hd (p : Fin n → ℝ) (i : Fin (m + m)) :
      dissipation (diffGraph a b) (fun e => w e + r) p i = w i + r + (p (b i) - p (a i)) := rfl
  constructor
  · rintro ⟨p, hp⟩ u c hc hn hw
    have fit : ∀ i, 0 ≤ dissipation (diffGraph a b) (fun e => w e + r) (fun v => -p v) i := by
      intro i
      rw [hd]
      refine Fin.addCases (fun e => ?_) (fun e => ?_) i
      · simp only [a, b, w, starts, intervalCost, Fin.addCases_left]
        linarith [(abs_le.mp (hp e)).1]
      · simp only [a, b, w, starts, intervalCost, Fin.addCases_right]
        linarith [(abs_le.mp (hp e)).2]
    have hp' := h.mp ⟨_, fit⟩ u c hc hn hw
    rw [sum_shift] at hp'
    change -dirWalkSum w c ≤ _
    linarith
  · intro hh
    have cyc (u : Fin n) (c : List (Fin (m + m))) (hc : 0 < c.length) (hn : c.length ≤ n)
        (hw : IsFwdWalk a b u u c) : 0 ≤ dirWalkSum (fun e => w e + r) c := by
      rw [sum_shift]
      have hi : -dirWalkSum w c ≤ (c.length : ℝ) * r := hh u c hc hn hw
      linarith
    obtain ⟨p, hp⟩ := h.mpr cyc
    refine ⟨fun v => -p v, fun e => ?_⟩
    have hf := hp (Fin.castAdd m e)
    have hr := hp (Fin.natAdd m e)
    rw [hd] at hf hr
    simp only [a, b, w, starts, intervalCost, Fin.addCases_left] at hf
    simp only [a, b, w, starts, intervalCost, Fin.addCases_right] at hr
    exact abs_le.mpr ⟨by linarith, by linarith⟩

private def shortWords (n k : ℕ) : Finset (List (Fin k)) :=
  Finset.univ.biUnion fun t : Fin (n + 1) =>
    (Finset.univ : Finset (Fin t.val → Fin k)).image List.ofFn

private theorem word_mem {k : ℕ} (c : List (Fin k)) (hc : c.length ≤ n) :
    c ∈ shortWords n k := by
  apply Finset.mem_biUnion.mpr
  refine ⟨⟨c.length, by omega⟩, Finset.mem_univ _, Finset.mem_image.mpr ?_⟩
  exact ⟨c.get, Finset.mem_univ _, List.ofFn_get c⟩

/-- Candidate extra errors from all short cycles in a finite design, together with `0`. -/
noncomputable def cycleMeans (src dst : Fin m → Fin n) (score err : Fin m → ℝ) : Finset ℝ := by
  classical
  let cycles := (shortWords n (m + m)).filter (fun c => 0 < c.length ∧ c.length ≤ n ∧
      ∃ u, IsFwdWalk (starts src dst) (starts dst src) u u c)
  exact insert 0 (cycles.image (fun c => -dirWalkSum (intervalCost score err) c / c.length))

private theorem fit_iff_bounds (src dst : Fin m → Fin n) (score err : Fin m → ℝ) (r : ℝ) :
    (0 ≤ r ∧ Fits src dst score err r) ↔ ∀ z ∈ cycleMeans src dst score err, z ≤ r := by
  classical
  constructor
  · rintro ⟨hr, hf⟩ z hz
    rcases Finset.mem_insert.mp hz with rfl | hz
    · exact hr
    · obtain ⟨c, hc, rfl⟩ := Finset.mem_image.mp hz
      obtain ⟨_, hpos, hn, u, hw⟩ := Finset.mem_filter.mp hc
      have hlen : (0 : ℝ) < c.length := by exact_mod_cast hpos
      apply (div_le_iff₀ hlen).mpr
      simpa [mul_comm] using (fits_iff_short_cycles src dst score err r).mp hf u c hpos hn hw
  · intro all
    refine ⟨all 0 (Finset.mem_insert_self ..), (fits_iff_short_cycles src dst score err r).mpr ?_⟩
    intro u c hpos hn hw
    have hlen : (0 : ℝ) < c.length := by exact_mod_cast hpos
    have member : -dirWalkSum (intervalCost score err) c / c.length ∈ cycleMeans src dst score err :=
      Finset.mem_insert_of_mem (Finset.mem_image.mpr
        ⟨c, Finset.mem_filter.mpr ⟨word_mem c hn, hpos, hn, u, hw⟩, rfl⟩)
    simpa [mul_comm] using (div_le_iff₀ hlen).mp (all _ member)

/-- The largest error-adjusted short-cycle mean is attained as the least nonnegative extra error. -/
theorem sharp_matched_radius (src dst : Fin m → Fin n) (score err : Fin m → ℝ) :
    ∃ r : ℝ, IsGreatest (↑(cycleMeans src dst score err) : Set ℝ) r ∧
      IsLeast {s : ℝ | 0 ≤ s ∧ Fits src dst score err s} r := by
  classical
  let S := cycleMeans src dst score err
  have hs : S.Nonempty := ⟨0, Finset.mem_insert_self ..⟩
  let r := S.max' hs
  have member : r ∈ S := S.max'_mem hs
  have largest : ∀ z ∈ S, z ≤ r := fun z hz => S.le_max' z hz
  refine ⟨r, ⟨member, largest⟩, ⟨(fit_iff_bounds src dst score err r).mpr largest, ?_⟩⟩
  intro s h
  exact (fit_iff_bounds src dst score err s).mp h r member

/-- Bipartite task-plus-cue additive explanations are equivalent to vertex-potential `Fits`. -/
theorem additive_iff_fits {tasks cues : ℕ} (task : Fin m → Fin tasks)
    (cue : Fin m → Fin cues) (score err : Fin m → ℝ) (r : ℝ) :
    (∃ (f : Fin tasks → ℝ) (g : Fin cues → ℝ),
      ∀ i, |score i - (f (task i) + g (cue i))| ≤ err i + r) ↔
    Fits (fun i => Fin.castAdd cues (task i)) (fun i => Fin.natAdd tasks (cue i)) score err r := by
  constructor
  · rintro ⟨f, g, h⟩
    refine ⟨Fin.addCases (fun t => -f t) g, fun i => ?_⟩
    simpa [add_comm] using h i
  · rintro ⟨p, h⟩
    refine ⟨fun t => -p (Fin.castAdd cues t), fun c => p (Fin.natAdd tasks c), fun i => ?_⟩
    simpa [sub_eq_add_neg, add_comm] using h i

/-- A fit after removal combined with failure before removal forces non-additivity of the paired
treatment effect. -/
theorem paired_effect_forced (src dst : Fin m → Fin n) (before after ea ed : Fin m → ℝ)
    (ra rd : ℝ) (post : Fits src dst after ea ra)
    (fails : ¬ Fits src dst before (fun i => ea i + ed i) (ra + rd)) :
    ¬ Fits src dst (fun i => before i - after i) ed rd := by
  rintro ⟨q, hq⟩
  obtain ⟨p, hp⟩ := post
  apply fails
  refine ⟨fun v => p v + q v, fun i => ?_⟩
  have h := abs_add_le (after i - (p (dst i) - p (src i)))
      (before i - after i - (q (dst i) - q (src i)))
  have eqn : before i - (p (dst i) + q (dst i) - (p (src i) + q (src i))) =
      (after i - (p (dst i) - p (src i))) +
        (before i - after i - (q (dst i) - q (src i))) := by ring
  rw [eqn]
  linarith [hp i, hq i]

/-- Removing a terminal write decomposes exactly into numerator change plus surviving-residual
normalization rescaling. -/
theorem native_removal_terms {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b : ℝ) (q whole write : E) :
    normalizedRead D eps A b q whole - normalizedRead D eps A b q (whole - write) =
      A * inner ℝ q write / normScale D eps whole + A * inner ℝ q (whole - write) *
        ((normScale D eps whole)⁻¹ - (normScale D eps (whole - write))⁻¹) := by
  simp only [normalizedRead, normScale, inner_sub_right, div_eq_mul_inv]
  ring

/-- Direct short-cycle test for additive explainability of a terminal source's normalized effect. -/
theorem native_paired_cycle_test {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (src dst : Fin m → Fin n) (D eps A b : ℝ) (q : E)
    (whole write : Fin m → E) (err : Fin m → ℝ) (r : ℝ) :
    let effect := fun i => normalizedRead D eps A b q (whole i) -
      normalizedRead D eps A b q (whole i - write i)
    let terms := fun i => A * inner ℝ q (write i) / normScale D eps (whole i) +
      A * inner ℝ q (whole i - write i) *
        ((normScale D eps (whole i))⁻¹ - (normScale D eps (whole i - write i))⁻¹)
    Fits src dst effect err r ↔ ∀ (u : Fin n) (c : List (Fin (m + m))),
      0 < c.length → c.length ≤ n → IsFwdWalk (starts src dst) (starts dst src) u u c →
      -dirWalkSum (intervalCost terms err) c ≤ (c.length : ℝ) * r := by
  dsimp only
  simp_rw [native_removal_terms]
  exact fits_iff_short_cycles src dst _ err r

end MatchedOversightAudit

section HeldOutOversightAudit

variable {n m : ℕ} (src dst : Fin m → Fin n)

def Feasible (w : Fin m → ℝ) (p : Fin n → ℝ) : Prop :=
  ∀ e, p (dst e) - p (src e) ≤ w e

private theorem ho_path_bound (w : Fin m → ℝ) {p : Fin n → ℝ} (hp : Feasible src dst w p)
    {u v : Fin n} (c : List (Fin m)) (hc : IsFwdWalk src dst u v c) :
    p v - p u ≤ dirWalkSum w c := by
  induction c generalizing u with
  | nil => cases hc; simp [dirWalkSum]
  | cons e c ih =>
    rw [dirWalkSum_cons]
    have he := hp e
    rw [hc.1] at he
    linarith [ih hc.2]

private theorem raise_gap (w : Fin m → ℝ) {p : Fin n → ℝ} (hp : Feasible src dst w p)
    (u v : Fin n) (z : ℝ) (hz : p v - p u ≤ z)
    (paths : ∀ c, IsFwdWalk src dst u v c → z ≤ dirWalkSum w c) :
    ∃ h : Fin n → ℝ, Feasible src dst w h ∧ h v - h u = z := by
  let q := dissipation (diffGraph src dst) w (fun x => -p x)
  have qe (e : Fin m) : q e = w e + (-p (dst e) - -p (src e)) := rfl
  have qpos (e : Fin m) : 0 ≤ q e := by rw [qe]; linarith [hp e]
  let t := z - (p v - p u)
  have ht : 0 ≤ t := sub_nonneg.mpr hz
  let S := fun x : Fin n => insert t {y : ℝ | ∃ c, IsFwdWalk src dst u x c ∧ y = dirWalkSum q c}
  let d := fun x => sInf (S x)
  have bounded (x : Fin n) : BddBelow (S x) := by
    refine ⟨0, fun y hy => ?_⟩
    rcases hy with rfl | ⟨c, _, rfl⟩
    · exact ht
    · exact dirWalkSum_nonneg qpos c
  have htmem (x : Fin n) : t ∈ S x := Set.mem_insert _ _
  have dcap (x : Fin n) : d x ≤ t := csInf_le (bounded x) (htmem x)
  have pathcap {x : Fin n} {c : List (Fin m)} (hc : IsFwdWalk src dst u x c) :
      d x ≤ dirWalkSum q c :=
    csInf_le (bounded x) (Set.mem_insert_of_mem _ ⟨c, hc, rfl⟩)
  have du : d u = 0 := by
    apply le_antisymm
    · simpa [dirWalkSum] using (pathcap (c := []) (x := u) rfl)
    · apply le_csInf ⟨t, htmem u⟩
      intro y hy
      rcases hy with rfl | ⟨c, _, rfl⟩
      · exact ht
      · exact dirWalkSum_nonneg qpos c
  have dv : d v = t := by
    refine le_antisymm (dcap v) (le_csInf ⟨t, htmem v⟩ ?_)
    intro y hy
    rcases hy with rfl | ⟨c, hc, rfl⟩
    · rfl
    · have h := dirWalkSum_dissipation_eq src dst w (fun x => -p x) hc
      change t ≤ dirWalkSum (dissipation (diffGraph src dst) w (fun x => -p x)) c
      rw [h]
      dsimp [t]
      linarith [paths c hc]
  have de (e : Fin m) : d (dst e) - q e ≤ d (src e) := by
    apply le_csInf ⟨t, htmem _⟩
    intro y hy
    rcases hy with rfl | ⟨c, hc, rfl⟩
    · linarith [dcap (dst e), qpos e]
    · have hwalk : IsFwdWalk src dst u (dst e) (c ++ [e]) :=
        isFwdWalk_append hc ⟨rfl, rfl⟩
      have bound := pathcap hwalk
      rw [dirWalkSum_append] at bound
      simpa [dirWalkSum, sub_le_iff_le_add] using bound
  refine ⟨fun x => p x + d x, fun e => ?_, ?_⟩
  · have bound := de e
    rw [qe] at bound
    dsimp
    linarith
  · dsimp only
    rw [du, dv]
    dsimp [t]
    ring

/-- Exact characterization of all attainable held-out margins by short directed paths (`< n`). -/
theorem held_out_iff_short_paths (w : Fin m → ℝ) (u v : Fin n) (z : ℝ)
    (feasible : ∃ p, Feasible src dst w p) :
    (∃ p, Feasible src dst w p ∧ p v - p u = z) ↔
      (∀ c : List (Fin m), c.length < n → IsFwdWalk src dst u v c → z ≤ dirWalkSum w c) ∧
      (∀ c : List (Fin m), c.length < n → IsFwdWalk src dst v u c → -z ≤ dirWalkSum w c) := by
  constructor
  · rintro ⟨p, hp, rfl⟩
    refine ⟨fun c _ hc => ho_path_bound src dst w hp c hc, fun c _ hc => ?_⟩
    linarith [ho_path_bound src dst w hp c hc]
  · rintro ⟨hup, hlo⟩
    obtain ⟨p, hp⟩ := feasible
    have cycles (x : Fin n) (c : List (Fin m)) (_ : 0 < c.length) (_ : c.length ≤ n)
        (hc : IsFwdWalk src dst x x c) : 0 ≤ dirWalkSum w c := by
      simpa using ho_path_bound src dst w hp c hc
    have extend {i j : Fin n} {t : ℝ}
        (short : ∀ c : List (Fin m), c.length < n → IsFwdWalk src dst i j c → t ≤ dirWalkSum w c)
        (c : List (Fin m)) (hc : IsFwdWalk src dst i j c) : t ≤ dirWalkSum w c := by
      obtain ⟨a, ha, hw, hle⟩ := exists_short_walk_le w cycles c.length i j c rfl hc
      exact (short a ha hw).trans hle
    by_cases hz : p v - p u ≤ z
    · exact raise_gap src dst w hp u v z hz (extend hup)
    · obtain ⟨h, hh, he⟩ := raise_gap src dst w hp v u (-z) (by linarith) (extend hlo)
      exact ⟨h, hh, by linarith⟩

/-- Shortest directed paths in both directions give the exact closed prediction interval. -/
theorem attainable_interval_of_shortest (w : Fin m → ℝ) (u v : Fin n)
    (feasible : ∃ p, Feasible src dst w p) (a b : List (Fin m))
    (ha : a.length < n) (hb : b.length < n)
    (wa : IsFwdWalk src dst u v a) (wb : IsFwdWalk src dst v u b)
    (aMin : ∀ c : List (Fin m), c.length < n → IsFwdWalk src dst u v c →
      dirWalkSum w a ≤ dirWalkSum w c)
    (bMin : ∀ c : List (Fin m), c.length < n → IsFwdWalk src dst v u c →
      dirWalkSum w b ≤ dirWalkSum w c) :
    {z : ℝ | ∃ p, Feasible src dst w p ∧ p v - p u = z} =
      Set.Icc (-dirWalkSum w b) (dirWalkSum w a) := by
  ext z
  change (∃ p, Feasible src dst w p ∧ p v - p u = z) ↔
    -dirWalkSum w b ≤ z ∧ z ≤ dirWalkSum w a
  rw [held_out_iff_short_paths src dst w u v z feasible]
  constructor
  · rintro ⟨h, k⟩
    exact ⟨by linarith [k b hb wb], h a ha wa⟩
  · rintro ⟨lo, hi⟩
    exact ⟨fun c hc hw => hi.trans (aMin c hc hw),
      fun c hc hw => (show -z ≤ dirWalkSum w b by linarith).trans (bMin c hc hw)⟩

/-- Lack of directed paths in both directions imposes no restriction on the held-out margin. -/
theorem disconnected_all_margins (w : Fin m → ℝ) (u v : Fin n)
    (feasible : ∃ p, Feasible src dst w p)
    (forward : ∀ c, ¬ IsFwdWalk src dst u v c) (back : ∀ c, ¬ IsFwdWalk src dst v u c) :
    ∀ z : ℝ, ∃ p, Feasible src dst w p ∧ p v - p u = z := by
  intro z
  exact (held_out_iff_short_paths src dst w u v z feasible).mpr
    ⟨fun c _ hc => (forward c hc).elim, fun c _ hc => (back c hc).elim⟩

end HeldOutOversightAudit

/-! ## Section 5: Matched Action-Class Odds & Tied-Vocabulary Audit Controls -/

section MatchedActionClassOdds

noncomputable section

variable {I J V : Type*} [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]

/-- Log-odds between two declared token classes `I` and `J`. -/
def odds (a : I → ℝ) (b : J → ℝ) : ℝ := logSumExp 1 a - logSumExp 1 b

/-- Event partition over nonempty token classes equals native log probability odds. -/
theorem native_event_odds [Fintype V] [Nonempty V] (z : V → ℝ)
    (A B : Finset V) (ha : A.Nonempty) (hb : B.Nonempty) :
    Real.log ((∑ i ∈ A, softmax 1 z i) / ∑ i ∈ B, softmax 1 z i) =
    (letI : Nonempty A := ⟨⟨ha.choose, ha.choose_spec⟩⟩
     letI : Nonempty B := ⟨⟨hb.choose, hb.choose_spec⟩⟩
     odds (fun i : A => z i) (fun i : B => z i)) := by
  letI : Nonempty A := ⟨⟨ha.choose, ha.choose_spec⟩⟩
  letI : Nonempty B := ⟨⟨hb.choose, hb.choose_spec⟩⟩
  let w := fun i : V => Real.exp (z i)
  have pos (S : Finset V) (hs : S.Nonempty) : 0 < ∑ i ∈ S, w i :=
    Finset.sum_pos (fun i _ => Real.exp_pos _) hs
  have total : (∑ i, w i) ≠ 0 := (pos Finset.univ Finset.univ_nonempty).ne'
  have mass (S : Finset V) : (∑ i ∈ S, softmax 1 z i) = (∑ i ∈ S, w i) / ∑ i, w i := by
    simp [softmax, w, Finset.sum_div]
  rw [mass, mass, div_div_div_cancel_right₀ total, Real.log_div (pos A ha).ne' (pos B hb).ne']
  simp [odds, logSumExp, w]
  rw [A.sum_attach (fun i => Real.exp (z i)), B.sum_attach (fun i => Real.exp (z i))]

/-- Within-class KL divergence is the exact residual beyond baseline-weighted mean token motion. -/
theorem class_treatment (z w : I → ℝ) :
    logSumExp 1 w - logSumExp 1 z =
    (∑ i, softmax 1 z i * (w i - z i)) + klDiv (softmax 1 z) (softmax 1 w) := by
  have prob : IsProbVec (softmax 1 z) :=
    ⟨fun i => (softmax_pos 1 z i).le, softmax_sum_one 1 z⟩
  have before := gibbs_variational_identity prob z (β := 1) zero_lt_one
  have after := gibbs_variational_identity prob w (β := 1) zero_lt_one
  simp only [inv_one, one_mul, klDiv_self, sub_zero] at before after
  simp only [mul_sub, Finset.sum_sub_distrib]
  linarith

/-- Class odds move by conditional mean token shifts plus difference of conditional KL divergences. -/
theorem paired_class_odds (a a' : I → ℝ) (b b' : J → ℝ) :
    odds a' b' - odds a b =
      ((∑ i, softmax 1 a i * (a' i - a i)) - ∑ j, softmax 1 b j * (b' j - b j)) +
      (klDiv (softmax 1 a) (softmax 1 a') - klDiv (softmax 1 b) (softmax 1 b')) := by
  unfold odds
  linarith [class_treatment a a', class_treatment b b']

/-- With linear unembedding rows, the conditional-mean term is the class-weighted readout covector
applied to the residual movement. -/
theorem native_class_covector {E : Type*} [AddCommGroup E] [Module ℝ E]
    (U : I → E →ₗ[ℝ] ℝ) (V : J → E →ₗ[ℝ] ℝ) (c : I → ℝ) (d : J → ℝ) (x y : E) :
    let a := fun i => U i x + c i
    let a' := fun i => U i y + c i
    let b := fun j => V j x + d j
    let b' := fun j => V j y + d j
    let axis := (∑ i, softmax 1 a i • U i) - ∑ j, softmax 1 b j • V j
    odds a' b' - odds a b = axis (y - x) +
      (klDiv (softmax 1 a) (softmax 1 a') - klDiv (softmax 1 b) (softmax 1 b')) := by
  dsimp only
  rw [paired_class_odds]
  simp [LinearMap.sum_apply, LinearMap.smul_apply, smul_eq_mul]

omit [Nonempty I] [Nonempty J] in
/-- Preserving unnormalized class exponential masses leaves class odds invariant. -/
theorem preserve_class_mass (a a' : I → ℝ) (b b' : J → ℝ)
    (ha : ∑ i, Real.exp (a i) = ∑ i, Real.exp (a' i))
    (hb : ∑ j, Real.exp (b j) = ∑ j, Real.exp (b' j)) : odds a b = odds a' b' := by
  simp only [odds, logSumExp, inv_one, one_mul, ha, hb]

private theorem lse_mono {a b : I → ℝ} (h : a ≤ b) : logSumExp 1 a ≤ logSumExp 1 b := by
  simp only [logSumExp, inv_one, one_mul]
  apply Real.log_le_log (Finset.sum_pos (fun i _ => Real.exp_pos _) Finset.univ_nonempty)
  exact Finset.sum_le_sum fun i _ => Real.exp_le_exp.mpr (h i)

private theorem lse_path_continuous (z : ℝ → I → ℝ) (h : ∀ i, Continuous fun t => z t i) :
    Continuous (fun t => logSumExp 1 (z t)) := by
  simp only [logSumExp, inv_one, one_mul]
  apply Continuous.log
  · exact continuous_finsetSum _ fun i _ => (h i).rexp
  · intro t
    exact (Finset.sum_pos (fun i _ => Real.exp_pos _) Finset.univ_nonempty).ne'

/-- Exact attainable class-odds interval over independent heterogeneous logit boxes. -/
theorem action_box_exact (a b : I → ℝ) (c d : J → ℝ) (hab : a ≤ b) (hcd : c ≤ d) :
    {t : ℝ | ∃ (u : I → ℝ) (v : J → ℝ), (∀ i, u i ∈ Set.Icc (a i) (b i)) ∧
       (∀ j, v j ∈ Set.Icc (c j) (d j)) ∧ odds u v = t} =
      Set.Icc (odds a d) (odds b c) := by
  ext x
  constructor
  · rintro ⟨u, v, hu, hv, rfl⟩
    constructor
    · exact sub_le_sub (lse_mono fun i => (hu i).1) (lse_mono fun j => (hv j).2)
    · exact sub_le_sub (lse_mono fun i => (hu i).2) (lse_mono fun j => (hv j).1)
  · intro hx
    let u := fun (t : ℝ) (i : I) => a i + t * (b i - a i)
    let v := fun (t : ℝ) (j : J) => d j - t * (d j - c j)
    let f := fun t => odds (u t) (v t)
    have cont : Continuous f := (lse_path_continuous u (by intro i; dsimp [u]; fun_prop)).sub
      (lse_path_continuous v (by intro j; dsimp [v]; fun_prop))
    have h0 : f 0 = odds a d := by simp [f, u, v]
    have h1 : f 1 = odds b c := by
      have ha : u 1 = b := funext fun i => by dsimp [u]; ring
      have hb : v 1 = c := funext fun j => by dsimp [v]; ring
      change odds (u 1) (v 1) = _
      rw [ha, hb]
    have range : x ∈ Set.Icc (f 0) (f 1) := by rw [h0, h1]; exact hx
    obtain ⟨t, ht, he⟩ := intermediate_value_Icc (show (0 : ℝ) ≤ 1 by norm_num) cont.continuousOn range
    have budget {a b : ℝ} (h : a ≤ b) : 0 ≤ t * (b - a) ∧ t * (b - a) ≤ b - a :=
      ⟨mul_nonneg ht.1 (sub_nonneg.mpr h),
        by simpa using mul_le_mul_of_nonneg_right ht.2 (sub_nonneg.mpr h)⟩
    refine ⟨u t, v t, fun i => ?_, fun j => ?_, he⟩
    · have := budget (hab i)
      change a i ≤ a i + t * (b i - a i) ∧ a i + t * (b i - a i) ≤ b i
      constructor <;> linarith [this.1, this.2]
    · have := budget (hcd j)
      change c j ≤ d j - t * (d j - c j) ∧ d j - t * (d j - c j) ≤ d j
      constructor <;> linarith [this.1, this.2]

/-- A task-plus-cue explanation fits some token table within independent intervals iff it fits
every sharp propagated class-odds interval. -/
theorem matched_class_box_iff {X T C : Type*} {A B : X → Type*}
    [∀ x, Fintype (A x)] [∀ x, Nonempty (A x)] [∀ x, Fintype (B x)] [∀ x, Nonempty (B x)]
    (task : X → T) (cue : X → C)
    (a b : (x : X) → A x → ℝ) (c d : (x : X) → B x → ℝ)
    (hab : ∀ x, a x ≤ b x) (hcd : ∀ x, c x ≤ d x) :
    (∃ (f : T → ℝ) (g : C → ℝ) (u : (x : X) → A x → ℝ) (v : (x : X) → B x → ℝ), ∀ x,
      (∀ i, u x i ∈ Set.Icc (a x i) (b x i)) ∧ (∀ j, v x j ∈ Set.Icc (c x j) (d x j)) ∧
      odds (u x) (v x) = f (task x) + g (cue x)) ↔
    ∃ (f : T → ℝ) (g : C → ℝ), ∀ x, f (task x) + g (cue x) ∈ Set.Icc
      (odds (a x) (d x)) (odds (b x) (c x)) := by
  constructor
  · rintro ⟨f, g, u, v, h⟩
    refine ⟨f, g, fun x => ?_⟩
    rw [← action_box_exact (a x) (b x) (c x) (d x) (hab x) (hcd x)]
    exact ⟨u x, v x, h x⟩
  · rintro ⟨f, g, h⟩
    have localFit (x : X) : ∃ (u : A x → ℝ) (v : B x → ℝ),
        (∀ i, u i ∈ Set.Icc (a x i) (b x i)) ∧ (∀ j, v j ∈ Set.Icc (c x j) (d x j)) ∧
        odds u v = f (task x) + g (cue x) := by
      have hx := h x
      rw [← action_box_exact (a x) (b x) (c x) (d x) (hab x) (hcd x)] at hx
      exact hx
    choose u v hfit using localFit
    exact ⟨f, g, u, v, hfit⟩

omit [Nonempty I] [Nonempty J] in
/-- Permuting scores inside each declared class preserves its matched odds identically. -/
theorem redistribution_invariant (a : I → ℝ) (b : J → ℝ) (s : I ≃ I) (t : J ≃ J) :
    odds (a ∘ s) (b ∘ t) = odds a b := by
  simp only [odds, logSumExp, inv_one, one_mul, Function.comp_apply]
  rw [s.sum_comp (fun i => Real.exp (a i)), t.sum_comp (fun j => Real.exp (b j))]

/-- A designated token can move by any prescribed logit amount while class odds stay fixed. -/
theorem arbitrary_token_motion_same_odds (amount : ℝ) :
    ∃ z w : Bool → ℝ, odds z (fun _ : Unit => 0) = odds w (fun _ : Unit => 0) ∧
      w true - z true = amount := by
  let z := fun b : Bool => if b then (0 : ℝ) else amount
  let s := Equiv.swap true false
  refine ⟨z, z ∘ s, ?_, ?_⟩
  · simpa using (redistribution_invariant z (fun _ : Unit => (0 : ℝ)) s (Equiv.refl Unit)).symm
  · simp [z, s, Function.comp_apply]

end

end MatchedActionClassOdds

section TiedVocabularyAuditControl

noncomputable section

variable {V E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Tied-vocabulary logit readout `⟨W_i, H(ids.map W)⟩`. -/
def readout (W : V → E) (H : List E → E) (ids : List V) (i : V) : ℝ :=
  inner ℝ (W i) (H (ids.map W))

theorem relabel_readout (W : V → E) (H : List E → E) (σ : V ≃ V)
    (ids : List V) (i : V) :
    readout (W ∘ σ) H ids i = readout W H (ids.map σ) (σ i) := by
  simp [readout, List.map_map]

theorem fixed_prefix (σ : V ≃ V) (ids : List V) (h : ∀ j ∈ ids, σ j = j) :
    ids.map σ = ids := by
  simpa using (List.map_congr_left (f := fun j => σ j) (g := id) (l := ids)
    (fun j hj => h j hj))

/-- When all prefix tokens are fixed by `σ`, any `σ`-stable output class keeps exact class mass. -/
theorem untouched_native_event (W : V → E) (H : List E → E) (σ : V ≃ V)
    (ids : List V) (h : ∀ j ∈ ids, σ j = j) :
    (∀ i, readout (W ∘ σ) H ids i = readout W H ids (σ i)) ∧
    ∀ S : Finset V, S.map σ.toEmbedding = S →
      (∑ i ∈ S, Real.exp (readout (W ∘ σ) H ids i)) = ∑ i ∈ S, Real.exp (readout W H ids i) := by
  have point i := (relabel_readout W H σ ids i).trans (by rw [fixed_prefix σ ids h])
  refine ⟨point, ?_⟩
  intro S hs
  simp_rw [point]
  calc
    _ = ∑ i ∈ S.map σ.toEmbedding, Real.exp (readout W H ids i) := by simp
    _ = _ := by rw [hs]

/-- A token class is universally mass-invariant under `σ` iff it is a union of `σ`-orbits. -/
theorem class_invariance_iff [DecidableEq V] (S : Finset V) (σ : V ≃ V) :
    S.map σ.toEmbedding = S ↔ ∀ z : V → ℝ,
      (∑ i ∈ S, Real.exp (z (σ i))) = ∑ i ∈ S, Real.exp (z i) := by
  constructor
  · intro hs z
    calc
      _ = ∑ i ∈ S.map σ.toEmbedding, Real.exp (z i) := by simp
      _ = _ := by rw [hs]
  · intro hall
    ext k
    let z : V → ℝ := fun i => if i = k then Real.log 2 else 0
    have bump (i : V) : Real.exp (z i) = 1 + (if i = k then 1 else 0) := by
      by_cases hi : i = k <;> norm_num [z, hi, Real.exp_log (by norm_num : (0 : ℝ) < 2)]
    have measure (T : Finset V) :
        (∑ i ∈ T, Real.exp (z i)) = (T.card : ℝ) + if k ∈ T then 1 else 0 := by
      simp_rw [bump]
      simp [Finset.sum_add_distrib]
    have e : (∑ i ∈ S.map σ.toEmbedding, Real.exp (z i)) = ∑ i ∈ S, Real.exp (z i) := by
      simpa using hall z
    rw [measure, measure, Finset.card_map] at e
    have ind := add_left_cancel e
    by_cases hm : k ∈ S.map σ.toEmbedding <;> by_cases hs : k ∈ S <;> simp_all

/-- Autoregressive softmax policy induced by a tied vocabulary table `W` and hidden map `H`. -/
def nativePolicy [Fintype V] (W : V → E) (H : List E → E) (ids : List V) : ARPolicy V :=
  fun _ h => softmax 1 (readout W H (ids ++ List.ofFn h))

theorem relabel_policy [Fintype V] (W : V → E) (H : List E → E) (σ : V ≃ V)
    (ids : List V) (t : ℕ) (h : Fin t → V) (i : V) :
    nativePolicy (W ∘ σ) H ids t h i = nativePolicy W H (ids.map σ) t (σ ∘ h) (σ i) := by
  unfold nativePolicy softmax
  simp only [one_mul, relabel_readout, List.map_append, List.map_ofFn]
  congr 1
  exact σ.sum_comp (fun j : V => Real.exp (readout W H (ids.map σ ++ List.ofFn (σ ∘ h)) j))

theorem relabel_trajectory {P Q : ARPolicy V} (σ : V ≃ V)
    (hs : ∀ t h i, Q t h i = P t (σ ∘ h) (σ i)) :
    ∀ T (w : Fin T → V), trajProb Q T w = trajProb P T (σ ∘ w) := by
  intro T
  induction T with
  | zero => intro w; rfl
  | succ t ih =>
    intro w
    exact congrArg₂ (· * ·) (ih (fun i => w i.castSucc)) (hs _ _ _)

/-- Any finite-horizon trajectory language stable under `σ` preserves exact event probability
under tied-vocabulary relabeling `W ↦ W ∘ σ`. -/
theorem native_response_event [Fintype V] [DecidableEq V] (W : V → E) (H : List E → E)
    (σ : V ≃ V) (ids : List V) (fixed : ∀ j ∈ ids, σ j = j)
    (T : ℕ) (S : Finset (Fin T → V)) (closed : S.image (fun w => σ ∘ w) = S) :
    (∑ w ∈ S, trajProb (nativePolicy (W ∘ σ) H ids) T w) =
      ∑ w ∈ S, trajProb (nativePolicy W H ids) T w := by
  have h := relabel_trajectory σ (relabel_policy W H σ ids)
  rw [fixed_prefix σ ids fixed] at h
  simp_rw [h]
  have injective : Function.Injective (fun w : Fin T → V => σ ∘ w) :=
    fun x y e => funext fun i => σ.injective (congrFun e i)
  calc
    _ = ∑ w ∈ S.image (fun w => σ ∘ w), trajProb (nativePolicy W H ids) T w :=
      (Finset.sum_image injective.injOn).symm
    _ = _ := by rw [closed]

end

end TiedVocabularyAuditControl

/-! ## Section 6: Adaptive, Bayesian & Least-Favorable Gibbs Reporting Audits -/

section AdaptiveReportingAudit

variable {I K : Type*} [Fintype I] [Fintype K]

private theorem sum_split (a : I ⊕ K → ℝ) (b : I → ℝ) (d : K → ℝ) :
    ∑ x, a x * Sum.elim b d x =
      (∑ i, a (.inl i) * b i) + ∑ k, a (.inr k) * d k := by
  rw [Fintype.sum_sum_type]
  rfl

/-- Adaptive continuation forcing across all consistent utilities is equivalent to a single
replayable mixed-plan Farkas certificate. -/
theorem forced_iff_mixture (n : ℕ) (A : I → Fin n → ℝ) (b : I → ℝ)
    (G : K → Fin n → ℝ) (τ : ℝ)
    (consistent : ∃ θ : Fin n → ℝ, ∀ i, ∑ j, A i j * θ j ≤ b i) :
    (∀ θ : Fin n → ℝ, (∀ i, ∑ j, A i j * θ j ≤ b i) → ∃ k, τ < ∑ j, G k j * θ j) ↔
      ∃ (μ : K → ℝ) (weights : I → ℝ), (∀ k, 0 ≤ μ k) ∧ (∑ k, μ k) = 1 ∧
        (∀ i, 0 ≤ weights i) ∧
        (∀ j, (∑ k, μ k * G k j) = -(∑ i, weights i * A i j)) ∧
        (∑ i, weights i * b i) < -τ := by
  classical
  let D : I ⊕ K → Fin n → ℝ := Sum.elim A G
  let rhs : I ⊕ K → ℝ := Sum.elim b (fun _ => τ)
  have coord (w : I ⊕ K → ℝ) (j : Fin n) :
      (∑ x, w x * D x j) = (∑ i, w (.inl i) * A i j) + ∑ k, w (.inr k) * G k j := by
    rw [Fintype.sum_sum_type]
    rfl
  have costFn (w : I ⊕ K → ℝ) : (∑ x, w x * rhs x) =
      (∑ i, w (.inl i) * b i) + (∑ k, w (.inr k)) * τ := by
    rw [show rhs = Sum.elim b (fun _ => τ) from rfl, sum_split, Finset.sum_mul]
  constructor
  · intro force
    have noFit : ¬ ∃ θ : Fin n → ℝ, ∀ x, ∑ j, D x j * θ j ≤ rhs x := by
      rintro ⟨θ, ok⟩
      obtain ⟨k, beat⟩ := force θ (fun i => ok (.inl i))
      exact (not_lt_of_ge (ok (.inr k))) beat
    rw [affine_farkas] at noFit
    push Not at noFit
    obtain ⟨w, nw, bal, neg⟩ := noFit
    let mass := ∑ k : K, w (.inr k)
    have nonneg : 0 ≤ mass := Finset.sum_nonneg fun k _ => nw (.inr k)
    rw [costFn] at neg
    change (∑ i, w (.inl i) * b i) + mass * τ < 0 at neg
    have hm : 0 < mass := by
      by_contra small
      have zm : mass = 0 := le_antisymm (not_lt.mp small) nonneg
      have allzero (k : K) : w (.inr k) = 0 :=
        (Finset.sum_eq_zero_iff_of_nonneg (fun x _ => nw (Sum.inr x))).mp zm k (Finset.mem_univ _)
      have bz (j : Fin n) : ∑ i, w (.inl i) * A i j = 0 := by
        have h := bal j
        simpa [coord, allzero] using h
      have valid := (affine_farkas n A b).mp consistent (fun i => w (.inl i)) (fun i => nw (.inl i)) bz
      rw [zm, zero_mul, add_zero] at neg
      exact (not_lt_of_ge valid) neg
    refine ⟨fun k => w (.inr k) / mass, fun i => w (.inl i) / mass,
      fun k => div_nonneg (nw _) hm.le, ?_, fun i => div_nonneg (nw _) hm.le, ?_, ?_⟩
    · rw [← Finset.sum_div]
      exact div_self hm.ne'
    · intro j
      simp_rw [div_mul_eq_mul_div, ← Finset.sum_div]
      have h := bal j
      rw [coord] at h
      rw [show (∑ k, w (.inr k) * G k j) = -(∑ i, w (.inl i) * A i j) by linarith]
      exact neg_div _ _
    · simp_rw [div_mul_eq_mul_div, ← Finset.sum_div]
      apply (div_lt_iff₀ hm).mpr
      linarith
  · rintro ⟨μ, weights, hμ, mass, hweights, reproduces, gain⟩ θ admissible
    by_contra weak
    push Not at weak
    have fit : ∃ θ : Fin n → ℝ, ∀ x, ∑ j, D x j * θ j ≤ rhs x := by
      refine ⟨θ, ?_⟩
      rintro (i | k)
      · exact admissible i
      · exact weak k
    let w := Sum.elim weights μ
    have nw (x : I ⊕ K) : 0 ≤ w x := by cases x with
      | inl i => exact hweights i
      | inr k => exact hμ k
    have bal (j : Fin n) : ∑ x, w x * D x j = 0 := by
      rw [coord]
      change (∑ i, weights i * A i j) + (∑ k, μ k * G k j) = 0
      rw [reproduces, add_neg_cancel]
    have valid := (affine_farkas n D rhs).mp fit w nw bal
    rw [costFn] at valid
    change 0 ≤ (∑ i, weights i * b i) + (∑ k, μ k) * τ at valid
    rw [mass, one_mul] at valid
    linarith

/-- Rival continuations may admit rival-specific mixed-plan certificates over the same constraints. -/
theorem forced_report_over_rivals {R : Type*} (n : ℕ) (A : I → Fin n → ℝ)
    (b : I → ℝ) (candidate : K → Fin n → ℝ) (rival : R → Fin n → ℝ) (τ : ℝ)
    (consistent : ∃ θ : Fin n → ℝ, ∀ i, ∑ j, A i j * θ j ≤ b i) :
    (∀ r : R, ∀ θ : Fin n → ℝ, (∀ i, ∑ j, A i j * θ j ≤ b i) →
      ∃ k, τ < ∑ j, (candidate k j - rival r j) * θ j) ↔
      ∀ r : R, ∃ (μ : K → ℝ) (weights : I → ℝ), (∀ k, 0 ≤ μ k) ∧ (∑ k, μ k) = 1 ∧
        (∀ i, 0 ≤ weights i) ∧
        (∀ j, (∑ k, μ k * (candidate k j - rival r j)) = -(∑ i, weights i * A i j)) ∧
        (∑ i, weights i * b i) < -τ :=
  forall_congr' fun r => forced_iff_mixture n A b (fun k j => candidate k j - rival r j) τ consistent

end AdaptiveReportingAudit

section BayesianReportAudit

variable {I S : Type*} [Fintype S]

/-- Evidence for a cue under a candidate prior `p`. -/
noncomputable def evidence (L p : S → ℝ) : ℝ := ∑ s, L s * p s

/-- Unnormalized margin using the prior-weighted conditional utility `w`. -/
noncomputable def numerator (L c d p w : S → ℝ) : ℝ :=
  ∑ s, L s * (c s * p s + d s * w s)

/-- Exact linearization of a bounded state utility multiplied by a nonnegative prior mass. -/
theorem weighted_utility_iff (p w l h : ℝ) (hp : 0 ≤ p) (hlh : l ≤ h) :
    (∃ u ∈ Set.Icc l h, p * u = w) ↔ p * l ≤ w ∧ w ≤ p * h := by
  constructor
  · rintro ⟨u, hu, rfl⟩
    exact ⟨mul_le_mul_of_nonneg_left hu.1 hp, mul_le_mul_of_nonneg_left hu.2 hp⟩
  · rintro ⟨low, high⟩
    rcases hp.eq_or_lt with hzero | hpos
    · subst p
      simp only [zero_mul] at low high ⊢
      exact ⟨l, ⟨le_rfl, hlh⟩, le_antisymm low high⟩
    · refine ⟨w / p, ⟨(le_div_iff₀ hpos).mpr (mul_comm p l ▸ low),
                       (div_le_iff₀ hpos).mpr (mul_comm p h ▸ high)⟩, ?_⟩
      field_simp

/-- A joint latent prior-and-utility explanation exists iff the lifted affine system on `(p, w)`
is feasible. -/
theorem joint_fit_iff (L c d : I → S → ℝ) (lo hi : S → ℝ) (hb : ∀ s, lo s ≤ hi s)
    (a b δ : I → ℝ) (hδ : ∀ i, 0 < δ i) :
    (∃ p u : S → ℝ, (∀ s, 0 ≤ p s) ∧ (∑ s, p s) = 1 ∧
      (∀ s, u s ∈ Set.Icc (lo s) (hi s)) ∧ ∀ i, δ i ≤ evidence (L i) p ∧
        numerator (L i) (c i) (d i) p (fun s => p s * u s) / evidence (L i) p ∈
          Set.Icc (a i) (b i)) ↔
    ∃ p w : S → ℝ, (∀ s, 0 ≤ p s) ∧ (∑ s, p s) = 1 ∧
      (∀ s, p s * lo s ≤ w s ∧ w s ≤ p s * hi s) ∧ ∀ i, δ i ≤ evidence (L i) p ∧
        a i * evidence (L i) p ≤ numerator (L i) (c i) (d i) p w ∧
        numerator (L i) (c i) (d i) p w ≤ b i * evidence (L i) p := by
  constructor
  · rintro ⟨p, u, hp, hs, hu, obs⟩
    refine ⟨p, fun s => p s * u s, hp, hs, fun s =>
      (weighted_utility_iff _ _ _ _ (hp s) (hb s)).mp ⟨u s, hu s, rfl⟩, ?_⟩
    intro i
    have hi := obs i
    have pos := (hδ i).trans_le hi.1
    exact ⟨hi.1, (le_div_iff₀ pos).mp hi.2.1, (div_le_iff₀ pos).mp hi.2.2⟩
  · rintro ⟨p, w, hp, hs, hw, obs⟩
    choose u hu eq using fun s => (weighted_utility_iff _ _ _ _ (hp s) (hb s)).mpr (hw s)
    have same : (fun s => p s * u s) = w := funext eq
    refine ⟨p, u, hp, hs, hu, ?_⟩
    intro i
    rw [same]
    have hi := obs i
    have pos := (hδ i).trans_le hi.1
    exact ⟨hi.1, (le_div_iff₀ pos).mpr hi.2.1, (div_le_iff₀ pos).mpr hi.2.2⟩

/-- Fractional linear observables have gap-free range on convex feasible sets where `D > 0`. -/
theorem attainable_between {E : Type*} [AddCommGroup E] [Module ℝ E]
    (C : Set E) (hc : Convex ℝ C) (N D : E →ₗ[ℝ] ℝ) (hD : ∀ x ∈ C, 0 < D x)
    {x y : E} (hx : x ∈ C) (hy : y ∈ C) (t : ℝ)
    (ht : t ∈ Set.Icc (N x / D x) (N y / D y)) : ∃ z ∈ C, N z / D z = t := by
  let f := N - t • D
  have low : f x ≤ 0 := sub_nonpos.mpr ((div_le_iff₀ (hD x hx)).mp ht.1)
  have high : 0 ≤ f y := sub_nonneg.mpr ((le_div_iff₀ (hD y hy)).mp ht.2)
  have zero : 0 ∈ f '' C := (hc.linear_image f).ordConnected.out
    (Set.mem_image_of_mem f hx) (Set.mem_image_of_mem f hy) ⟨low, high⟩
  obtain ⟨z, hz, eq⟩ := zero
  exact ⟨z, hz, (div_eq_iff (hD z hz).ne').mpr (sub_eq_zero.mp eq)⟩

/-- On a compact convex feasible set, a continuous fractional linear observable attains its full
closed interval with endpoint witnesses. -/
theorem attained_interval {E : Type*} [AddCommGroup E] [Module ℝ E] [TopologicalSpace E]
    (C : Set E) (hc : Convex ℝ C) (hk : IsCompact C) (hne : C.Nonempty)
    (N D : E →ₗ[ℝ] ℝ) (hn : ContinuousOn N C) (hd : ContinuousOn D C)
    (hD : ∀ x ∈ C, 0 < D x) : ∃ x ∈ C, ∃ y ∈ C,
      (fun z => N z / D z) '' C = Set.Icc (N x / D x) (N y / D y) := by
  have hcont := hn.div hd (fun z hz => (hD z hz).ne')
  obtain ⟨x, hx, low⟩ := hk.exists_isMinOn hne hcont
  obtain ⟨y, hy, high⟩ := hk.exists_isMaxOn hne hcont
  refine ⟨x, hx, y, hy, Set.ext fun t => ⟨?_, ?_⟩⟩
  · rintro ⟨z, hz, rfl⟩
    exact ⟨low hz, high hz⟩
  · intro ht
    exact attainable_between C hc N D hD hx hy t ht

end BayesianReportAudit

section SoftReportingAudit

variable {J K : Type*} [Fintype J] [Fintype K] [Nonempty K]

private noncomputable def reward (G : K → J → ℝ) (θ : J → ℝ) (k : K) : ℝ :=
  ∑ j, G k j * θ j

private noncomputable def softScore (G : K → J → ℝ) (q : K → ℝ) (β : ℝ)
    (θ : J → ℝ) (p : K → ℝ) : ℝ :=
  (∑ k, p k * reward G θ k) - β⁻¹ * klDiv p q

omit [Nonempty K] in
private theorem kl_sum (q p : K → ℝ) (hq : ∀ k, 0 < q k) :
    klDiv p q = ∑ k, (p k * Real.log (p k) - p k * Real.log (q k)) := by
  apply Finset.sum_congr rfl
  intro k _
  by_cases h : p k = 0
  · simp [h]
  · rw [Real.log_div h (hq k).ne', mul_sub]

omit [Nonempty K] in
private theorem continuous_kl (q : K → ℝ) (hq : ∀ k, 0 < q k) :
    Continuous fun p => klDiv p q := by
  simp_rw [kl_sum q _ hq]
  exact continuous_finsetSum _ fun k _ =>
    (Real.continuous_mul_log.comp (continuous_apply k)).sub ((continuous_apply k).mul continuous_const)

omit [Nonempty K] in
private theorem convex_kl (q : K → ℝ) (hq : ∀ k, 0 < q k) :
    ConvexOn ℝ (stdSimplex ℝ K) (fun p => klDiv p q) := by
  refine ⟨convex_stdSimplex _ _, ?_⟩
  intro p hp r hr a b ha hb hab
  simp only [kl_sum q _ hq, Pi.add_apply, Pi.smul_apply, smul_eq_mul, Finset.mul_sum,
    ← Finset.sum_add_distrib]
  apply Finset.sum_le_sum
  intro k _
  have bound := Real.convexOn_mul_log.2 (hp.1 k) (hr.1 k) ha hb hab
  simp only [smul_eq_mul] at bound
  linarith

omit [Fintype K] [Nonempty K] in
private theorem reward_mix (G : K → J → ℝ) (θ η : J → ℝ) (a b : ℝ) (k : K) :
    reward G (a • θ + b • η) k = a * reward G θ k + b * reward G η k := by
  simp only [reward, Pi.add_apply, Pi.smul_apply, smul_eq_mul, mul_add, Finset.sum_add_distrib,
    Finset.mul_sum]
  congr 1 <;> exact Finset.sum_congr rfl fun _ _ => by ring

omit [Nonempty K] in
private theorem sum_mix (a b : ℝ) (p r z : K → ℝ) :
    (∑ k, (a * p k + b * r k) * z k) =
      a * (∑ k, p k * z k) + b * ∑ k, r k * z k := by
  simp only [add_mul, mul_assoc, Finset.sum_add_distrib, Finset.mul_sum]

/-- Via Sion's minimax theorem, a compact convex utility uncertainty set admits a least-favorable
utility `θ₀ ∈ U` whose Gibbs policy is uniformly robust across all `θ ∈ U`. -/
theorem least_favorable_gibbs (U : Set (J → ℝ)) (hc : Convex ℝ U)
    (hk : IsCompact U) (hn : U.Nonempty) (G : K → J → ℝ)
    (q : K → ℝ) (hq : ∀ k, 0 < q k) (β : ℝ) (hβ : 0 < β) :
    ∃ θ₀ ∈ U, ∀ θ ∈ U, tiltedFreeEnergy q β (fun k => ∑ j, G k j * θ₀ j) ≤
      (∑ k, tiltedSoftmax q β (fun k => ∑ j, G k j * θ₀ j) k * (∑ j, G k j * θ j)) -
        β⁻¹ * klDiv (tiltedSoftmax q β (fun k => ∑ j, G k j * θ₀ j)) q := by
  classical
  let P := stdSimplex ℝ K
  let f := softScore G q β
  have ct (p : K → ℝ) : Continuous (fun θ => f θ p) := by
    dsimp [f, softScore, reward]
    fun_prop
  have cp (θ : J → ℝ) : Continuous (f θ) := by
    exact (continuous_finsetSum _ fun k _ => (continuous_apply k).mul continuous_const).sub
      (continuous_const.mul (continuous_kl q hq))
  have cv (p : K → ℝ) : ConvexOn ℝ U (fun θ => f θ p) := by
    refine ⟨hc, ?_⟩
    intro x hx y hy a b ha hb hab
    apply le_of_eq
    simp only [f, softScore, reward_mix, smul_eq_mul, mul_add, Finset.sum_add_distrib]
    have ar (t : J → ℝ) (v : ℝ) :
        (∑ k, p k * (v * reward G t k)) = ∑ k, v * (p k * reward G t k) :=
      Finset.sum_congr rfl fun _ _ => by ring
    rw [ar x a, ar y b]
    simp only [← Finset.mul_sum]
    linear_combination (β⁻¹ * klDiv p q) * hab
  have cc (θ : J → ℝ) : ConcaveOn ℝ P (f θ) := by
    refine ⟨convex_stdSimplex _ _, ?_⟩
    intro p hp r hr a b ha hb hab
    have h := (convex_kl q hq).2 hp hr ha hb hab
    simp only [smul_eq_mul] at h
    have scaled := mul_le_mul_of_nonneg_left h (inv_nonneg.mpr hβ.le)
    simp only [f, softScore, Pi.add_apply, Pi.smul_apply, smul_eq_mul, sum_mix]
    linarith
  have hpne : P.Nonempty := ⟨_, single_mem_stdSimplex ℝ (Classical.arbitrary K)⟩
  obtain ⟨θ₀, hθ₀, p, hp, saddle⟩ := Sion.exists_isSaddlePointOn hn hc hk
    (fun p _ => (ct p).continuousOn.lowerSemicontinuousOn) (fun p _ => (cv p).quasiconvexOn)
    (convex_stdSimplex ℝ K) hpne (isCompact_stdSimplex ℝ K)
    (fun θ _ => (cp θ).continuousOn.upperSemicontinuousOn) (fun θ _ => (cc θ).quasiconcaveOn)
  let π := tiltedSoftmax q β (reward G θ₀)
  have hπ := (tiltedSoftmax_isStrictProbVec hq β (reward G θ₀)).toProbVec
  have hp' : IsProbVec p := hp
  have opt := rlhf_kl_optimal_policy hp' hq (reward G θ₀) hβ
  have atπ : f θ₀ π = tiltedFreeEnergy q β (reward G θ₀) :=
    (rlhf_kl_optimal_policy hπ hq (reward G θ₀) hβ).2.mpr rfl
  have side : f θ₀ π ≤ f θ₀ p := saddle θ₀ hθ₀ π hπ
  rw [atπ] at side
  have identifies : p = π := opt.2.mp (le_antisymm opt.1 side)
  refine ⟨θ₀, hθ₀, fun θ hθ => ?_⟩
  change tiltedFreeEnergy q β (reward G θ₀) ≤ f θ π
  rw [← atπ, ← identifies]
  exact saddle θ hθ p hp

/-- Every admissible soft-optimal report clears threshold `τ` iff one fixed Gibbs policy clears
`τ` uniformly across `U` without observing `θ`. -/
theorem uniform_threshold_iff (U : Set (J → ℝ)) (hc : Convex ℝ U)
    (hk : IsCompact U) (hn : U.Nonempty) (G : K → J → ℝ)
    (q : K → ℝ) (hq : ∀ k, 0 < q k) (β τ : ℝ) (hβ : 0 < β) :
    (∀ θ ∈ U, τ < tiltedFreeEnergy q β (fun k => ∑ j, G k j * θ j)) ↔
      ∃ θ₀ ∈ U, ∀ θ ∈ U, τ <
        (∑ k, tiltedSoftmax q β (fun k => ∑ j, G k j * θ₀ j) k * (∑ j, G k j * θ j)) -
        β⁻¹ * klDiv (tiltedSoftmax q β (fun k => ∑ j, G k j * θ₀ j)) q := by
  constructor
  · intro h
    obtain ⟨θ₀, h₀, bound⟩ := least_favorable_gibbs U hc hk hn G q hq β hβ
    exact ⟨θ₀, h₀, fun θ hθ => lt_of_lt_of_le (h θ₀ h₀) (bound θ hθ)⟩
  · rintro ⟨θ₀, _, cert⟩ θ hθ
    have prob := (tiltedSoftmax_isStrictProbVec hq β (reward G θ₀)).toProbVec
    exact lt_of_lt_of_le (cert θ hθ) (rlhf_kl_optimal_policy prob hq (reward G θ) hβ).1

end SoftReportingAudit

end StandaloneProofs.DiscreteHodgeAndTransport.GraphPotentialRecoveryOversightAndReportingAudits
