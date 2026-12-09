import Mathlib

/-!
# Gated DeltaNet Exact Observability, Attainable Action-Support Balls, and Joint Memory Realization

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
of native Gated DeltaNet recurrent-state observability, minimal distinguishing future horizons,
paired asymmetric-future decompositions, attainable bounded-gain output balls, finite-state
controller continuations, and Gram-matrix joint-memory consistency:

1. **Part I — Generalized Householder & Gated DeltaNet Foundations:**
   - Generalized Householder operator `deltaHouseholder`, gated transition `gatedDeltaOp`,
     linear maps `deltaHouseholderLM` / `gatedDeltaLM`, associative-memory update
     `deltaMemUpdate`, key recall identity (`deltaMemUpdate_recall_key`), and switched
     linear word composition (`wordMap`, `wordMap_apply`, `wordMap_append`).

2. **Part II — Shortest Distinguishing Futures & Multi-Gate Contrasts:**
   - Native memory evaluation `native`, paired memory readout gap `gap`, rank-one query
     transfer `link`, and ordered key-overlap product `route`.
   - Exact recursion (`gap_cons`), route isolation and recovery (`exists_route_of_gap`,
     `exists_gap_of_route`, `gap_eq_route_at_first`), admissibility equivalence
     (`detectable_by_iff_route_by`), and exact arbitrary-order gate contrasts
     (`contrast_eq_route`, `contrast_blind`).

3. **Part III — Complete Observability Horizon & Key-Graph Search:**
   - Switched-linear query-roster observability horizon
     `w.length ≤ dim(E) - dim(span Q)` (`exists_short_word_for_query_roster`).
   - Exact backward query-transport identity (`gap_eq_backward`), native complete horizon
     (`native_complete_horizon`), and exact key-graph layer characterization of shortest
     distinguishing futures (`reached_iff_route`, `reached_iff_native`).

4. **Part IV — Sharp Shortest-Future Lower Bounds at Every Query Rank:**
   - Explicit half-strength, half-decay rank-one Gated DeltaNet construction attaining the exact
     `dim(E) - dim(span Q) = n` first distinguishing depth for every `(n, s)`
     (`sharp_at_every_query_rank`).

5. **Part V — Paired Asymmetric Futures & Memory-vs-Source Separation:**
   - Exact decomposition of two distinct trajectories' scalar readout difference into the
     reference-path initial-memory gap plus local future-write, query, and readout defects
     (`write_difference`, `observed_eq_memory_add_sources`, `corrected_first_route`,
     `memory_interval`, `exceeds_sources_implies_route`).

6. **Part VI — Bounded-Gain Contraction & Finite Suffix Decision Certificates:**
   - Non-unit key contraction (`nonunit_key_norm_sq`, `nonunit_key_contraction`), invariant
     memory gain balls (`Gain`, `BoundedWrite`, `gain_preserved`, `run_gain`), exponential
     forgetting (`run_forgets`), finite suffix sufficiency for strict binary actions
     (`exists_action_iff_short_action`), and an explicit tie-boundary counterexample
     (`contraction_at_tie`).

7. **Part VII — Exact Attainable Output Ball & Common Decision Characterization:**
   - Rank-one attainment of the full gain ball (`gain_image`), exact backward query-transport
     difference (`vector_response`), exact attainable output ball (`attainable_output_ball`),
     common downstream decision `iff` (`common_decision_iff`), strict threshold endpoint
     characterization (`strict_action_endpoints`), and ball-constant short-witness bound
     (`exists_short_for_ball_constant`).

8. **Part VIII — Joint Memory Consistency & Gram-Matrix Feasibility:**
   - Finite-dimensional Douglas factorization (`bounded_factor`), simultaneous bounded-gain
     interpolation `iff` (`joint_gain_iff`), exact Gram-matrix positive-semidefiniteness
     criterion (`joint_gram_iff`, `native_joint_gram`), and noise-robust incompatibility
     certificates (`noisy_witness_excludes`).

9. **Part IX — Finite-State Controller Continuation Tests & Scalar Head Order Preservation:**
   - Homogeneous lifting of affine finite-state controllers (`simulate`, `observed_difference`,
     `retained_prefix_witness`, `exists_short_controller_witness`) instantiated to native
     history-dependent Gated DeltaNet writes (`delta_affine`, `native_step`).
   - Strict monotonicity of RMS-normalized SiLU-gated scalar DeltaNet head readouts
     (`headRead_strictMono`, `opposed_rows_iff`, `zero_gate`).

## Prior Art & Attribution

- **Songlin Yang, Jan Kautz & Ali Hatamizadeh** (ICLR 2025), *"Gated Delta Networks:
  Improving Mamba2 with Delta Rule"* — native Gated DeltaNet state recurrence
  `S' = S (α (I - β k kᵀ)) + β v kᵀ` formalized in `gatedDeltaOp` and `deltaMemUpdate`.
- **Rudolf E. Kálmán** (1960), *"On the General Theory of Control Systems,"* Proc. 1st IFAC
  World Congress, pp. 481–492 — finite-dimensional linear observability and minimal
  distinguishing horizons generalized here to switched linear / fixed-alphabet DeltaNet
  query rosters (`exists_short_word_for_query_roster`, `native_complete_horizon`).
- **Ronald G. Douglas** (1966), *"On Majorization, Factorization, and Range Inclusion of
  Operators on Hilbert Space,"* Proc. Amer. Math. Soc. 17(2):413–415 — operator
  factorization criterion adapted to finite-dimensional joint memory consistency
  (`bounded_factor`, `joint_gram_iff`).
- **Exact constructions & characterizations formalized in this file:**
  - Exact ordered key-overlap route characterization, non-cancellation at first detection,
    and arbitrary-order gate contrasts (`exists_route_of_gap`, `exists_gap_of_route`,
    `gap_eq_route_at_first`, `detectable_by_iff_route_by`, `contrast_eq_route`).
  - Sharp matching lower bound attaining `dim(E) - rank(Q)` at every width and positive
    query rank (`sharp_at_every_query_rank`), plus exact attainable output balls, common
    decision criteria, Gram-matrix joint consistency, and finite-controller continuation
    horizons (`attainable_output_ball`, `common_decision_iff`, `native_joint_gram`,
    `exists_short_controller_witness`).

## Scope & Non-Claims

- All theorems analyze **exact real-valued linear/affine** Gated DeltaNet memory recurrences
  `S' q = S (α (q - β ⟨k, q⟩ k)) + β ⟨k, q⟩ v` over real inner-product key spaces and real
  normed/inner-product value spaces; finite-precision floating-point rounding is outside scope.
- `native_complete_horizon`, `reached_iff_native`, and `attainable_output_ball` fix the
  letter-to-write map `W : A → Write E F` across both trajectories (or evaluate source
  discrepancies explicitly in `observed_eq_memory_add_sources`); full multi-layer Transformer
  attention feedback into future keys is handled only when abstracted as a finite-state
  controller (`deltaController`).
- `attainable_output_ball` and `native_joint_gram` characterize consistency with **some**
  initial linear operator `S` of operator norm `≤ B`; reachability of that matrix `S` from
  a specific earlier token prefix is a separate property of the upstream context.
-/

set_option autoImplicit false

namespace StandaloneProofs.AutomataAndObservability.DeltaNetObservabilityActionSupportAndJointMemory

open scoped BigOperators Matrix
open Matrix

/-! ## Part I: Generalized Householder, Gated DeltaNet & Switched Word Foundations -/

section CoreFoundations

/-- Un-gated generalized Householder / DeltaNet transition operator `T_{1,β,k}(v) = v - β ⟨k, v⟩ k`. -/
noncomputable def deltaHouseholder {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (β : ℝ) (k v : E) : E :=
  v - (β * inner ℝ k v) • k

/-- Gated DeltaNet transition operator `T_{α,β,k}(v) = α • (v - β ⟨k, v⟩ k)`. -/
noncomputable def gatedDeltaOp {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (α β : ℝ) (k v : E) : E :=
  α • deltaHouseholder β k v

/-- `deltaHouseholder β k` as a linear endomorphism `E →ₗ[ℝ] E`. -/
noncomputable def deltaHouseholderLM {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (β : ℝ) (k : E) : E →ₗ[ℝ] E where
  toFun := deltaHouseholder β k
  map_add' u v := by
    simp only [deltaHouseholder, inner_add_right, mul_add, add_smul]
    abel
  map_smul' c v := by
    simp only [deltaHouseholder, real_inner_smul_right, RingHom.id_apply, smul_sub]
    congr 1
    rw [smul_smul]
    congr 1
    ring

/-- `gatedDeltaOp α β k` as a linear endomorphism `E →ₗ[ℝ] E`. -/
noncomputable def gatedDeltaLM {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (α β : ℝ) (k : E) : E →ₗ[ℝ] E :=
  α • deltaHouseholderLM β k

theorem deltaHouseholder_self {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (β : ℝ) {k : E} (hk : ‖k‖ = 1) :
    deltaHouseholder β k k = (1 - β) • k := by
  unfold deltaHouseholder
  rw [real_inner_self_eq_norm_sq, hk]
  simp only [one_pow, mul_one, sub_smul, one_smul]

/-- Gated DeltaNet associative-memory state update `S' = S ∘ T_{α,β,k} + β ⟨k, ·⟩ • val`. -/
noncomputable def deltaMemUpdate {E F : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    (α β : ℝ) (k : E) (val : F) (S : E →ₗ[ℝ] F) : E →ₗ[ℝ] F where
  toFun q := S (gatedDeltaOp α β k q) + (β * inner ℝ k q) • val
  map_add' q₁ q₂ := by
    have hlin : gatedDeltaOp α β k (q₁ + q₂) = gatedDeltaOp α β k q₁ + gatedDeltaOp α β k q₂ :=
      (gatedDeltaLM α β k).map_add q₁ q₂
    rw [hlin, map_add, inner_add_right, mul_add, add_smul]
    abel
  map_smul' c q := by
    have hlin : gatedDeltaOp α β k (c • q) = c • gatedDeltaOp α β k q :=
      (gatedDeltaLM α β k).map_smul c q
    rw [hlin, map_smul, real_inner_smul_right, RingHom.id_apply, smul_add, smul_smul]
    congr 2
    ring

theorem deltaMemUpdate_recall_key {E F : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    (α β : ℝ) {k : E} (hk : ‖k‖ = 1) (val : F) (S : E →ₗ[ℝ] F) :
    deltaMemUpdate α β k val S k = (α * (1 - β)) • S k + β • val := by
  change S (α • deltaHouseholder β k k) + (β * inner ℝ k k) • val =
    (α * (1 - β)) • S k + β • val
  rw [deltaHouseholder_self β hk, smul_smul, map_smul, real_inner_self_eq_norm_sq, hk]
  simp

/-- Switched linear transition along a word in reading order. -/
def wordMap {K α E : Type*} [Field K] [AddCommGroup E] [Module K E]
    (T : α → E →ₗ[K] E) : List α → E →ₗ[K] E
  | [] => LinearMap.id
  | a :: w => (wordMap T w).comp (T a)

theorem wordMap_apply {K α E : Type*} [Field K] [AddCommGroup E] [Module K E]
    (T : α → E →ₗ[K] E) (w : List α) (x : E) :
    wordMap T w x = w.foldl (fun z a => T a z) x := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih => exact ih (T a x)

theorem wordMap_append {K α E : Type*} [Field K] [AddCommGroup E] [Module K E]
    (T : α → E →ₗ[K] E) (u v : List α) (x : E) :
    wordMap T (u ++ v) x = wordMap T v (wordMap T u x) := by
  simp only [wordMap_apply, List.foldl_append]

/-- The SiLU activation `t / (1 + exp(-t))`. -/
noncomputable def silu (t : ℝ) : ℝ :=
  t / (1 + Real.exp (-t))

end CoreFoundations

/-! ## Part II: Shortest Distinguishing Futures & Multi-Gate Contrasts -/

section FutureRoutes

variable {E F : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F]

/-- One common write specified by the native Gated DeltaNet recurrence. -/
structure Write (E F : Type*) where
  decay : ℝ
  strength : ℝ
  key : E
  value : F
  /-- Alternative write strength in the comparison context. -/
  baseline : ℝ := 0

/-- The comparison corner has the same decay, key and value. -/
def Write.off (a : Write E F) : Write E F := { a with strength := a.baseline }

/-- The change in write strength between corners measured at two interior gates. -/
def Write.increment (a : Write E F) : Write E F := { a with strength := a.strength - a.baseline }

/-- Compute the actual memory in chronological order, with latest write first in the list. -/
noncomputable def native (S : E →ₗ[ℝ] F) : List (Write E F) → E →ₗ[ℝ] F
  | [] => S
  | a :: w => deltaMemUpdate a.decay a.strength a.key a.value (native S w)

/-- Difference between two actual memories on one common future. -/
noncomputable def gap (r : F →ₗ[ℝ] ℝ) (S T : E →ₗ[ℝ] F) (w : List (Write E F)) (q : E) : ℝ :=
  r (native S w q) - r (native T w q)

/-- Rank-one query transfer coefficient at one write. -/
noncomputable def link (a : Write E F) (q : E) : ℝ :=
  -(a.decay * a.strength * inner ℝ a.key q)

/-- Ordered key-overlap product, ending at the difference of the original memory reads. -/
noncomputable def route (r : F →ₗ[ℝ] ℝ) (S T : E →ₗ[ℝ] F) : List (Write E F) → E → ℝ
  | [], q => r (S q) - r (T q)
  | a :: w, q => link a q * route r S T w a.key

/-- Shared source writes cancel even for arbitrary value vectors and non-unit keys. -/
theorem gap_cons (r : F →ₗ[ℝ] ℝ) (S T : E →ₗ[ℝ] F) (a : Write E F) (w : List (Write E F)) (q : E) :
    gap r S T (a :: w) q = a.decay * gap r S T w q + link a q * gap r S T w a.key := by
  simp only [gap, native, deltaMemUpdate, LinearMap.coe_mk, AddHom.coe_mk, gatedDeltaOp,
    deltaHouseholder, map_add, map_smul, map_sub, smul_eq_mul, link]
  ring

/-- A detected readout has an ordered subword with every key transfer nonzero. -/
theorem exists_route_of_gap (r : F →ₗ[ℝ] ℝ) (S T : E →ₗ[ℝ] F) (w : List (Write E F)) (q : E)
    (h : gap r S T w q ≠ 0) :
    ∃ u, u.Sublist w ∧ route r S T u q ≠ 0 := by
  induction w generalizing q with
  | nil => exact ⟨[], .slnil, h⟩
  | cons a w ih =>
    by_cases hq : gap r S T w q = 0
    · rw [gap_cons, hq, mul_zero, zero_add] at h
      obtain ⟨u, hu, hk⟩ := ih a.key (right_ne_zero_of_mul h)
      exact ⟨a :: u, hu.cons_cons a, mul_ne_zero (left_ne_zero_of_mul h) hk⟩
    · obtain ⟨u, hu, hk⟩ := ih q hq
      exact ⟨u, hu.cons a, hk⟩

/-- A nonzero route can be isolated on an actual subword using ordinary active writes. -/
theorem exists_gap_of_route (r : F →ₗ[ℝ] ℝ) (S T : E →ₗ[ℝ] F) (w : List (Write E F)) (q : E)
    (h : route r S T w q ≠ 0) :
    ∃ u, u.Sublist w ∧ gap r S T u q ≠ 0 := by
  induction w generalizing q with
  | nil => exact ⟨[], .slnil, h⟩
  | cons a w ih =>
    change link a q * route r S T w a.key ≠ 0 at h
    obtain ⟨u, hu, hk⟩ := ih a.key (right_ne_zero_of_mul h)
    by_cases hq : gap r S T u q = 0
    · refine ⟨a :: u, hu.cons_cons a, ?_⟩
      rw [gap_cons, hq, mul_zero, zero_add]
      exact mul_ne_zero (left_ne_zero_of_mul h) hk
    · exact ⟨u, hu.cons a, hq⟩

/-- When every proper subword has matched reads, the full context gap is exactly the single ordered
product; in particular there can be no cancellation at first detection. -/
theorem gap_eq_route_at_first (r : F →ₗ[ℝ] ℝ) (S T : E →ₗ[ℝ] F) (w : List (Write E F)) (q : E)
    (short : ∀ u, u.Sublist w → u.length < w.length → gap r S T u q = 0) :
    gap r S T w q = route r S T w q := by
  induction w generalizing q with
  | nil => rfl
  | cons a w ih =>
    have hw := short w (List.Sublist.refl w |>.cons a) (by simp)
    rw [gap_cons, hw, mul_zero, zero_add, route]
    by_cases hl : link a q = 0
    · simp [hl]
    · congr 1
      apply ih a.key
      intro u hu hlen
      have hq := short u (hu.cons a) (by simp; omega)
      have hau := short (a :: u) (hu.cons_cons a) (by simpa using hlen)
      rw [gap_cons, hq, mul_zero, zero_add] at hau
      exact (mul_eq_zero.mp hau).resolve_left hl

/-- Admitted contexts paired with allowable readouts and queries (closed under deletion) detect a
memory difference within length `n` iff a nonzero ordered route exists within length `n`. -/
theorem detectable_by_iff_route_by (S T : E →ₗ[ℝ] F)
    (allow : List (Write E F) → (F →ₗ[ℝ] ℝ) → E → Prop)
    (closed : ∀ {u w r q}, u.Sublist w → allow w r q → allow u r q) (n : ℕ) :
    (∃ w r q, allow w r q ∧ w.length ≤ n ∧ gap r S T w q ≠ 0) ↔
      ∃ w r q, allow w r q ∧ w.length ≤ n ∧ route r S T w q ≠ 0 := by
  constructor
  · rintro ⟨w, ρ, q, ha, hn, h⟩
    obtain ⟨u, hu, hr⟩ := exists_route_of_gap ρ S T w q h
    exact ⟨u, ρ, q, closed hu ha, hu.length_le.trans hn, hr⟩
  · rintro ⟨w, ρ, q, ha, hn, h⟩
    obtain ⟨u, hu, hr⟩ := exists_gap_of_route ρ S T w q h
    exact ⟨u, ρ, q, closed hu ha, hu.length_le.trans hn, hr⟩

/-- Full mixed gate difference across the indicated corners. -/
noncomputable def contrast : List (Write E F) → (List (Write E F) → ℝ) → ℝ
  | [], f => f []
  | a :: w, f => contrast w (fun u => f (a :: u)) - contrast w (fun u => f (a.off :: u))

omit [NormedAddCommGroup E] [InnerProductSpace ℝ E] [NormedAddCommGroup F] [NormedSpace ℝ F] in
theorem contrast_sub (w : List (Write E F)) (f g : List (Write E F) → ℝ) :
    contrast w (fun u => f u - g u) = contrast w f - contrast w g := by
  induction w generalizing f g with
  | nil => rfl
  | cons a w ih =>
    simp only [contrast, ih]
    ring

omit [NormedAddCommGroup E] [InnerProductSpace ℝ E] [NormedAddCommGroup F] [NormedSpace ℝ F] in
theorem contrast_mul (w : List (Write E F)) (c : ℝ) (f : List (Write E F) → ℝ) :
    contrast w (fun u => c * f u) = c * contrast w f := by
  induction w generalizing f with
  | nil => rfl
  | cons a w ih =>
    simp only [contrast, ih]
    ring

/-- Exact arbitrary-order gate contrast on the native recurrence. -/
theorem contrast_eq_route (r : F →ₗ[ℝ] ℝ) (S T : E →ₗ[ℝ] F) (w : List (Write E F)) (q : E) :
    contrast w (fun u => gap r S T u q) = route r S T (w.map Write.increment) q := by
  induction w generalizing q with
  | nil => rfl
  | cons a w ih =>
    rw [contrast, ← contrast_sub]
    have he : (fun u => gap r S T (a :: u) q - gap r S T (a.off :: u) q) =
        fun u => link a.increment q * gap r S T u a.key := by
      funext u
      simp only [gap_cons, Write.off, Write.increment, link]
      ring
    rw [he, contrast_mul, ih, List.map_cons, route]
    rfl

omit [NormedAddCommGroup E] [InnerProductSpace ℝ E] [NormedAddCommGroup F] [NormedSpace ℝ F] in
theorem contrast_congr_length (w : List (Write E F)) (f g : List (Write E F) → ℝ)
    (h : ∀ u, u.length = w.length → f u = g u) : contrast w f = contrast w g := by
  induction w generalizing f g with
  | nil => exact h [] rfl
  | cons a w ih =>
    change contrast w (fun u => f (a :: u)) - contrast w (fun u => f (a.off :: u)) =
      contrast w (fun u => g (a :: u)) - contrast w (fun u => g (a.off :: u))
    exact congrArg₂ (· - ·)
      (ih _ _ (fun u hu => h (a :: u) (by simpa using hu)))
      (ih _ _ (fun u hu => h (a.off :: u) (by simpa using hu)))

omit [NormedAddCommGroup E] [InnerProductSpace ℝ E] [NormedAddCommGroup F] [NormedSpace ℝ F] in
/-- An additive confound blind to any designated gate has zero full contrast. -/
theorem contrast_blind (before after : List (Write E F)) (a : Write E F)
    (f : List (Write E F) → ℝ)
    (blind : ∀ p s, p.length = before.length → s.length = after.length →
      f (p ++ a :: s) = f (p ++ a.off :: s)) :
    contrast (before ++ a :: after) f = 0 := by
  induction before generalizing f with
  | nil =>
    change contrast after (fun u => f (a :: u)) - contrast after (fun u => f (a.off :: u)) = 0
    exact sub_eq_zero.mpr (contrast_congr_length _ _ _ (fun u hu => blind [] u rfl hu))
  | cons b before ih =>
    change contrast (before ++ a :: after) (fun u => f (b :: u)) -
      contrast (before ++ a :: after) (fun u => f (b.off :: u)) = 0
    rw [ih _ (fun p s hp hs => blind (b :: p) s (by simpa using hp) hs),
      ih _ (fun p s hp hs => blind (b.off :: p) s (by simpa using hp) hs), sub_self]

end FutureRoutes

/-! ## Part III: Complete Observability Horizon & Key-Graph Search -/

section RouteHorizon

section Switched

variable {K A E : Type} [Field K] [AddCommGroup E] [Module K E]

private def querySpace (T : A → E →ₗ[K] E) (Q : Set E) (n : ℕ) : Submodule K E :=
  Submodule.span K {v | ∃ q ∈ Q, ∃ w : List A, w.length ≤ n ∧ wordMap T w q = v}

private theorem base_le (T : A → E →ₗ[K] E) (Q : Set E) :
    Submodule.span K Q ≤ querySpace T Q 0 := by
  apply Submodule.span_le.mpr
  intro q hq
  exact Submodule.subset_span ⟨q, hq, [], le_rfl, rfl⟩

private theorem space_mono (T : A → E →ₗ[K] E) (Q : Set E) : Monotone (querySpace T Q) := by
  intro n m hnm
  apply Submodule.span_mono
  rintro _ ⟨q, hq, w, hw, rfl⟩
  exact ⟨q, hq, w, hw.trans hnm, rfl⟩

private theorem step_le (T : A → E →ₗ[K] E) (Q : Set E) (a : A) (n : ℕ) :
    querySpace T Q n ≤ (querySpace T Q (n + 1)).comap (T a) := by
  apply Submodule.span_le.mpr
  rintro _ ⟨q, hq, w, hw, rfl⟩
  apply Submodule.subset_span
  exact ⟨q, hq, w ++ [a], by simpa using hw, wordMap_append T w [a] q⟩

private theorem stable_orbit (T : A → E →ₗ[K] E) (Q : Set E) (n : ℕ)
    (stable : querySpace T Q (n + 1) ≤ querySpace T Q n) (q : E) (hq : q ∈ Q) (w : List A) :
    wordMap T w q ∈ querySpace T Q n := by
  have invariant (a : A) (x : E) (hx : x ∈ querySpace T Q n) :
      T a x ∈ querySpace T Q n := stable (step_le T Q a n hx)
  have go : ∀ x ∈ querySpace T Q n, wordMap T w x ∈ querySpace T Q n := by
    induction w with
    | nil => exact fun _ hx => hx
    | cons a w ih => exact fun x hx => ih (T a x) (invariant a x hx)
  exact go q (Submodule.subset_span ⟨q, hq, [], by simp, rfl⟩)

/-- Any detectable read has a witness of length at most the ambient dimension minus the dimension
already spanned by the actual query roster. -/
theorem exists_short_word_for_query_roster [FiniteDimensional K E]
    (T : A → E →ₗ[K] E) (Q : Set E) (r : E →ₗ[K] K)
    (h : ∃ q ∈ Q, ∃ w : List A, r (wordMap T w q) ≠ 0) :
    ∃ q ∈ Q, ∃ w : List A,
      w.length ≤ Module.finrank K E - Module.finrank K (Submodule.span K Q) ∧
        r (wordMap T w q) ≠ 0 := by
  let d := Module.finrank K E
  let b := Module.finrank K (Submodule.span K Q)
  have hb : b ≤ d := (Submodule.span K Q).finrank_le
  obtain ⟨n, hn, hs⟩ : ∃ n ≤ d - b, querySpace T Q (n + 1) ≤ querySpace T Q n := by
    by_contra! hg
    have growth : ∀ n ≤ d - b + 1, b + n ≤ Module.finrank K (querySpace T Q n) := by
      intro n
      induction n with
      | zero => exact fun _ => by simpa using Submodule.finrank_mono (base_le T Q)
      | succ n ih =>
        intro hn
        have ht : querySpace T Q n < querySpace T Q (n + 1) :=
          lt_of_le_not_ge (space_mono T Q (Nat.le_succ n)) (hg n (by omega))
        have hinc := Submodule.finrank_lt_finrank_of_lt ht
        have hprev := ih (by omega)
        omega
    have exceeds := growth (d - b + 1) le_rfl
    have cap : Module.finrank K (querySpace T Q (d - b + 1)) ≤ d := (querySpace T Q _).finrank_le
    omega
  obtain ⟨q, hq, w, hw⟩ := h
  by_contra! hz
  have hker : querySpace T Q n ≤ LinearMap.ker r := by
    apply Submodule.span_le.mpr
    rintro _ ⟨v, hv, u, hu, rfl⟩
    exact hz v hv u (hu.trans hn)
  exact hw (hker (stable_orbit T Q n hs q hq w))

end Switched

section Native

variable {A E F : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F]

/-- Backward linear transition obtained from each alphabet letter's actual memory write. -/
noncomputable def backward (W : A → Write E F) (a : A) : E →ₗ[ℝ] E :=
  gatedDeltaLM (W a).decay (W a).strength (W a).key

theorem gap_eq_backward (W : A → Write E F) (r : F →ₗ[ℝ] ℝ) (S T : E →ₗ[ℝ] F)
    (w : List A) (q : E) :
    gap r S T (w.map W) q = (r.comp (S - T)) (wordMap (backward W) w q) := by
  induction w generalizing q with
  | nil => simp [gap, native, wordMap]
  | cons a w ih =>
    have hstep : gap r S T ((W a) :: w.map W) q = gap r S T (w.map W) (backward W a q) := by
      simp only [gap, native, deltaMemUpdate, LinearMap.coe_mk, AddHom.coe_mk, map_add,
        backward, gatedDeltaLM]
      abel
    rw [List.map_cons, hstep, ih]
    rfl

/-- The dimension-minus-query-rank cutoff covers every length on a fixed alphabet. -/
theorem native_complete_horizon [FiniteDimensional ℝ E]
    (W : A → Write E F) (r : F →ₗ[ℝ] ℝ) (S T : E →ₗ[ℝ] F) (Q : Set E)
    (h : ∃ q ∈ Q, ∃ w : List A, gap r S T (w.map W) q ≠ 0) :
    ∃ q ∈ Q, ∃ w : List A,
      w.length ≤ Module.finrank ℝ E - Module.finrank ℝ (Submodule.span ℝ Q) ∧
        gap r S T (w.map W) q ≠ 0 := by
  simp only [gap_eq_backward] at h ⊢
  exact exists_short_word_for_query_roster (backward W) Q _ h

/-- A query is reached by depth zero if the original memory row distinguishes it; one more layer
may follow a nonzero key overlap from any previously reached key. -/
def reached (W : A → Write E F) (r : F →ₗ[ℝ] ℝ) (S T : E →ₗ[ℝ] F) : ℕ → Set E
  | 0 => {q | r (S q) ≠ r (T q)}
  | n + 1 => reached W r S T n ∪ {q | ∃ a, link (W a) q ≠ 0 ∧ (W a).key ∈ reached W r S T n}

/-- The graph layers encode exactly the possible nonzero ordered routes by depth. -/
theorem reached_iff_route (W : A → Write E F) (r : F →ₗ[ℝ] ℝ) (S T : E →ₗ[ℝ] F)
    (n : ℕ) (q : E) : q ∈ reached W r S T n ↔
    ∃ w : List A, w.length ≤ n ∧ route r S T (w.map W) q ≠ 0 := by
  induction n generalizing q with
  | zero =>
    simp [reached, route, sub_ne_zero]
  | succ n ih =>
    change (_ ∨ _) ↔ _
    constructor
    · rintro (old | ⟨a, ha, hk⟩)
      · obtain ⟨w, hw, hr⟩ := (ih q).mp old
        exact ⟨w, hw.trans (Nat.le_succ n), hr⟩
      · obtain ⟨w, hw, hr⟩ := (ih _).mp hk
        exact ⟨a :: w, by simpa using hw, mul_ne_zero ha hr⟩
    · rintro ⟨w, hw, hr⟩
      cases w with
      | nil => exact Or.inl ((ih q).mpr ⟨[], by simp, hr⟩)
      | cons a w =>
        change link (W a) q * route r S T (w.map W) (W a).key ≠ 0 at hr
        exact Or.inr ⟨a, left_ne_zero_of_mul hr,
          (ih _).mpr ⟨w, by simpa using hw, right_ne_zero_of_mul hr⟩⟩

/-- The graph criterion decides actual native differences, including shortest distinguishing word
length. -/
theorem reached_iff_native (W : A → Write E F) (r : F →ₗ[ℝ] ℝ) (S T : E →ₗ[ℝ] F)
    (n : ℕ) (q : E) : q ∈ reached W r S T n ↔
    ∃ w : List A, w.length ≤ n ∧ gap r S T (w.map W) q ≠ 0 := by
  rw [reached_iff_route]
  constructor
  · rintro ⟨w, hw, hr⟩
    obtain ⟨v, hv, hg⟩ := exists_gap_of_route r S T _ q hr
    obtain ⟨u, hu, rfl⟩ := List.sublist_map_iff.mp hv
    exact ⟨u, hu.length_le.trans hw, hg⟩
  · rintro ⟨w, hw, hg⟩
    obtain ⟨v, hv, hr⟩ := exists_route_of_gap r S T _ q hg
    obtain ⟨u, hu, rfl⟩ := List.sublist_map_iff.mp hv
    exact ⟨u, hu.length_le.trans hw, hr⟩

end Native

end RouteHorizon

/-! ## Part IV: Sharp Shortest-Future Lower Bounds at Every Query Rank -/

section RouteSharpness

private abbrev SharpCoord (n s : ℕ) := Fin (n + s + 1)
private abbrev SharpSpace (n s : ℕ) := EuclideanSpace ℝ (SharpCoord n s)

private def sharpLo {n : ℕ} (s : ℕ) (a : Fin n) : SharpCoord n s := ⟨a.val, by omega⟩
private def sharpHi {n : ℕ} (s : ℕ) (a : Fin n) : SharpCoord n s := ⟨a.val + 1, by omega⟩
private def sharpAtPos {n : ℕ} (s p : ℕ) (hp : p ≤ n) : SharpCoord n s := ⟨p, by omega⟩
private def sharpTailPos (n : ℕ) {s : ℕ} (j : Fin (s + 1)) : SharpCoord n s := ⟨n + j.val, by omega⟩

private noncomputable def sharpKey {n : ℕ} (s : ℕ) (a : Fin n) : SharpSpace n s :=
  EuclideanSpace.single (sharpLo s a) (1 / 2) + EuclideanSpace.single (sharpHi s a) (1 / 2)

private noncomputable def sharpStep {n : ℕ} (s : ℕ) (x : SharpSpace n s) (a : Fin n) : SharpSpace n s :=
  gatedDeltaOp (1 / 2) (1 / 2) (sharpKey s a) x

private def SharpBelow {n s : ℕ} (p : ℕ) (x : SharpSpace n s) : Prop :=
  ∀ i : SharpCoord n s, i.val < p → x i = 0

private theorem sharpStep_coord {n s : ℕ} (x : SharpSpace n s) (a : Fin n) (i : SharpCoord n s) :
    sharpStep s x a i = (1 / 2) * (x i - (1 / 2) *
      ((1 / 2) * x (sharpLo s a) + (1 / 2) * x (sharpHi s a)) *
      ((if i = sharpLo s a then 1 / 2 else 0) + (if i = sharpHi s a then 1 / 2 else 0))) := by
  simp [sharpStep, gatedDeltaOp, deltaHouseholder, sharpKey, inner_add_left,
    EuclideanSpace.inner_single_left, PiLp.single_apply, smul_eq_mul]
  simp only [mul_add, mul_ite, mul_zero]

private theorem sharpBelow_step {n s p : ℕ} (x : SharpSpace n s) (hx : SharpBelow (p + 1) x)
    (a : Fin n) : SharpBelow p (sharpStep s x a) := by
  intro i hi'
  rw [sharpStep_coord, hx i (by omega)]
  by_cases ha : (a : ℕ) ≤ i.val
  · have hl := hx (sharpLo s a) (by change a.val < p + 1; omega)
    have hh := hx (sharpHi s a) (by change a.val + 1 < p + 1; omega)
    simp [hl, hh]
  · have hl : i ≠ sharpLo s a := fun h => ha (le_of_eq (congrArg Fin.val h).symm)
    have hh : i ≠ sharpHi s a := by
      intro h
      have hv := congrArg Fin.val h
      change i.val = a.val + 1 at hv
      omega
    simp [hl, hh]

private theorem sharpBelow_word {n s : ℕ} (w : List (Fin n)) (p : ℕ) (x : SharpSpace n s)
    (hx : SharpBelow p x) : SharpBelow (p - w.length) (w.foldl (sharpStep s) x) := by
  induction w generalizing p x with
  | nil => simpa using hx
  | cons a w ih =>
    cases p with
    | zero => exact fun i hi' => by simp at hi'
    | succ p =>
      simpa using ih p (sharpStep s x a) (sharpBelow_step x hx a)

private theorem sharpWitness {n s : ℕ} (p : ℕ) (hp : p ≤ n) (x : SharpSpace n s)
    (hx : SharpBelow p x) (hn : x (sharpAtPos s p hp) ≠ 0) :
    ∃ w : List (Fin n), w.length = p ∧ (w.foldl (sharpStep s) x) 0 ≠ 0 := by
  induction p generalizing x with
  | zero => exact ⟨[], rfl, hn⟩
  | succ p ih =>
    let a : Fin n := ⟨p, by omega⟩
    have hp' : p ≤ n := by omega
    have hnear : sharpLo s a ≠ sharpHi s a := by
      intro h
      have hv := congrArg Fin.val h
      change p = p + 1 at hv
      omega
    have hz := hx (sharpLo s a) (by change p < p + 1; omega)
    have moved : sharpStep s x a (sharpAtPos s p hp') ≠ 0 := by
      change sharpStep s x a (sharpLo s a) ≠ 0
      rw [sharpStep_coord, hz]
      simp only [ite_true, if_neg hnear, add_zero, mul_zero, zero_add, zero_sub]
      change x (sharpHi s a) ≠ 0 at hn
      intro h
      apply hn
      linarith
    obtain ⟨w, hw, hh⟩ := ih hp' (sharpStep s x a) (sharpBelow_step x hx a) moved
    exact ⟨a :: w, by simp [hw], hh⟩

private noncomputable def sharpTailQuery (n : ℕ) {s : ℕ} (i : Fin (s + 1)) : SharpSpace n s :=
  EuclideanSpace.single (sharpTailPos n i) 1

private theorem sharpTail_below (n : ℕ) {s : ℕ} (i : Fin (s + 1)) :
    SharpBelow n (sharpTailQuery n i) := by
  intro j hj
  have hne : j ≠ sharpTailPos n i := by
    intro h
    have he := congrArg Fin.val h
    change j.val = n + i.val at he
    omega
  simp [sharpTailQuery, hne]

/-- Every compatible pair `(width = n + s + 1, positive query rank = s + 1)` attains `width - rank = n`
as the exact first distinguishing depth for actual rank-one Gated DeltaNet operators. -/
theorem sharp_at_every_query_rank (n s : ℕ) :
    ∃ (keys : Fin n → EuclideanSpace ℝ (Fin (n + s + 1)))
      (o : EuclideanSpace ℝ (Fin (n + s + 1)) →ₗ[ℝ] ℝ)
      (Q : Set (EuclideanSpace ℝ (Fin (n + s + 1)))),
      Module.finrank ℝ (Submodule.span ℝ Q) = s + 1 ∧
      (∀ w : List (Fin n), w.length < n → ∀ q ∈ Q,
        o (w.foldl (fun v a => gatedDeltaOp (1 / 2) (1 / 2) (keys a) v) q) = 0) ∧
      ∃ w : List (Fin n), w.length = n ∧ ∃ q ∈ Q,
        o (w.foldl (fun v a => gatedDeltaOp (1 / 2) (1 / 2) (keys a) v) q) ≠ 0 := by
  let o : SharpSpace n s →ₗ[ℝ] ℝ := PiLp.projₗ 2 (fun _ : SharpCoord n s => ℝ) 0
  refine ⟨sharpKey s, o, Set.range (sharpTailQuery n), ?_, ?_, ?_⟩
  · have hinj : Function.Injective (sharpTailPos n (s := s)) := by
      intro i j h
      apply Fin.ext
      have he := congrArg Fin.val h
      change n + i.val = n + j.val at he
      omega
    have hlin : LinearIndependent ℝ (sharpTailQuery n (s := s)) :=
      (PiLp.linearIndependent_single_one 2 ℝ (ι := SharpCoord n s)).comp (sharpTailPos n) hinj
    simpa using finrank_span_eq_card hlin
  · rintro w hw _ ⟨j, rfl⟩
    exact sharpBelow_word w n _ (sharpTail_below n j) 0 (by change 0 < n - w.length; omega)
  · let x := sharpTailQuery n (0 : Fin (s + 1))
    have hn : x (sharpAtPos s n le_rfl) ≠ 0 := by simp [x, sharpTailQuery, sharpAtPos, sharpTailPos]
    obtain ⟨w, hw, hx⟩ := sharpWitness n le_rfl x (sharpTail_below n _) hn
    exact ⟨w, hw, x, ⟨0, rfl⟩, hx⟩

end RouteSharpness

/-! ## Part V: Paired Asymmetric Futures & Memory-vs-Source Separation -/

section AsymmetricFutures

variable {E F : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F]

abbrev PairedWord (E F : Type*) := List (Write E F × Write E F)

/-- Pull a query through the linear part of one source write. -/
noncomputable def pull (a : Write E F) (q : E) : E :=
  gatedDeltaOp a.decay a.strength a.key q

/-- Single-step discrepancy evaluated on the right trajectory's previous memory. -/
noncomputable def localDefect (r : F →ₗ[ℝ] ℝ) (M : E →ₗ[ℝ] F)
    (a b : Write E F) (q : E) : ℝ :=
  r (M (pull a q)) - r (M (pull b q)) +
    a.strength * inner ℝ a.key q * r a.value - b.strength * inner ℝ b.key q * r b.value

/-- Local discrepancies along a paired future word evaluated on the actual right prefix and the
query pulled back through every later left write. -/
noncomputable def writeDefects (r : F →ₗ[ℝ] ℝ) (T : E →ₗ[ℝ] F) :
    PairedWord E F → E → List ℝ
  | [], _ => []
  | (a, b) :: w, q => localDefect r (native T (w.map Prod.snd)) a b q ::
      writeDefects r T w (pull a q)

/-- Exact reference-path contribution of changing only the future stream. -/
theorem write_difference (r : F →ₗ[ℝ] ℝ) (T : E →ₗ[ℝ] F) (w : PairedWord E F) (q : E) :
    r (native T (w.map Prod.fst) q) - r (native T (w.map Prod.snd) q) =
      (writeDefects r T w q).sum := by
  induction w generalizing q with
  | nil => simp [writeDefects]
  | cons ab w ih =>
    rcases ab with ⟨a, b⟩
    simp only [List.map_cons, native, writeDefects, List.sum_cons]
    rw [← ih (pull a q)]
    simp only [localDefect, pull, deltaMemUpdate, LinearMap.coe_mk, AddHom.coe_mk,
      map_add, map_smul, smul_eq_mul]
    ring

/-- Difference of the two actual scalar observations. -/
noncomputable def observed (r t : F →ₗ[ℝ] ℝ) (S T : E →ₗ[ℝ] F) (w : PairedWord E F) (q z : E) : ℝ :=
  r (native S (w.map Prod.fst) q) - t (native T (w.map Prod.snd) z)

/-- Terminal query, terminal readout, and local future write differences. -/
noncomputable def sourceTerms (r t : F →ₗ[ℝ] ℝ) (T : E →ₗ[ℝ] F) (w : PairedWord E F) (q z : E) : List ℝ :=
  let M := native T (w.map Prod.snd)
  (r (M q) - r (M z)) :: (r (M z) - t (M z)) :: writeDefects r T w q

/-- Native source decomposition with arbitrary differences in every future field. -/
theorem observed_eq_memory_add_sources (r t : F →ₗ[ℝ] ℝ) (S T : E →ₗ[ℝ] F)
    (w : PairedWord E F) (q z : E) :
    observed r t S T w q z = gap r S T (w.map Prod.fst) q + (sourceTerms r t T w q z).sum := by
  simp only [observed, gap, sourceTerms, List.sum_cons]
  rw [← write_difference]
  ring

/-- Correcting the observed difference recovers the exact first detectable memory route. -/
theorem corrected_first_route (r t : F →ₗ[ℝ] ℝ) (S T : E →ₗ[ℝ] F) (w : PairedWord E F) (q z : E)
    (short : ∀ u, u.Sublist (w.map Prod.fst) → u.length < w.length → gap r S T u q = 0) :
    observed r t S T w q z - (sourceTerms r t T w q z).sum =
      route r S T (w.map Prod.fst) q := by
  rw [observed_eq_memory_add_sources, add_sub_cancel_right]
  apply gap_eq_route_at_first
  intro u hu hn
  exact short u hu (by simpa using hn)

private theorem abs_list_sum (l : List ℝ) : |l.sum| ≤ (l.map abs).sum := by
  induction l with
  | nil => simp
  | cons a l ih =>
    simp only [List.sum_cons, List.map_cons]
    exact (abs_add_le _ _).trans (add_le_add_right ih _)

/-- Signed interval for the initial-memory contribution under conservative source error budgets. -/
theorem memory_interval (r t : F →ₗ[ℝ] ℝ) (S T : E →ₗ[ℝ] F) (w : PairedWord E F) (q z : E) :
    let budget := ((sourceTerms r t T w q z).map abs).sum
    observed r t S T w q z - budget ≤ gap r S T (w.map Prod.fst) q ∧
      gap r S T (w.map Prod.fst) q ≤ observed r t S T w q z + budget := by
  dsimp only
  rw [observed_eq_memory_add_sources]
  have h := abs_list_sum (sourceTerms r t T w q z)
  rcases abs_le.mp h with ⟨hlo, hhi⟩
  constructor <;> linarith

/-- If the observed scalar difference exceeds all source discrepancies in magnitude, some ordered
subword genuinely exposes the initial memories at the reference query. -/
theorem exceeds_sources_implies_route (r t : F →ₗ[ℝ] ℝ) (S T : E →ₗ[ℝ] F)
    (w : PairedWord E F) (q z : E)
    (h : ((sourceTerms r t T w q z).map abs).sum < |observed r t S T w q z|) :
    ∃ u, u.Sublist (w.map Prod.fst) ∧ route r S T u q ≠ 0 := by
  apply exists_route_of_gap
  intro hz
  rw [observed_eq_memory_add_sources, hz, zero_add] at h
  exact (not_lt_of_ge (abs_list_sum _)) h

end AsymmetricFutures

/-! ## Part VI: Bounded-Gain Contraction & Finite Suffix Decision Certificates -/

section ActionSuffix

variable {E F A : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F]

/-- Non-unit key Householder norm-squared identity. -/
theorem nonunit_key_norm_sq (β : ℝ) (k q : E) :
    ‖deltaHouseholder β k q‖ ^ 2 =
      ‖q‖ ^ 2 - β * (2 - β * ‖k‖ ^ 2) * (inner ℝ k q) ^ 2 := by
  unfold deltaHouseholder
  rw [norm_sub_sq_real, norm_smul, Real.norm_eq_abs, real_inner_smul_right,
    real_inner_comm q k, mul_pow, sq_abs]
  ring

/-- Generalized Householder contraction for arbitrary (possibly sub-unit) keys with `β ‖k‖² ≤ 2`. -/
theorem nonunit_key_contraction {β : ℝ} {k : E} (hβ : 0 ≤ β) (hk : β * ‖k‖ ^ 2 ≤ 2)
    (q : E) : ‖deltaHouseholder β k q‖ ≤ ‖q‖ := by
  apply (sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)).mp
  rw [nonunit_key_norm_sq]
  exact sub_le_self _ (mul_nonneg (mul_nonneg hβ (sub_nonneg.mpr hk)) (sq_nonneg _))

/-- Operator-norm gain bound `‖S q‖ ≤ B ‖q‖` for a memory map `S`. -/
def Gain (B : ℝ) (S : E →ₗ[ℝ] F) : Prop := ∀ q, ‖S q‖ ≤ B * ‖q‖

/-- Sufficient parameter bounds on a common write ensuring contraction factor `ρ` and gain ball `B`. -/
structure BoundedWrite (ρ B : ℝ) (a : Write E F) : Prop where
  decay : |a.decay| ≤ ρ
  strength : 0 ≤ a.strength
  key : a.strength * ‖a.key‖ ^ 2 ≤ 2
  fresh : |a.strength| * ‖a.key‖ * ‖a.value‖ ≤ (1 - ρ) * B

omit [NormedSpace ℝ F] in
theorem query_contraction {ρ B : ℝ} {a : Write E F} (h : BoundedWrite ρ B a) (q : E) :
    ‖gatedDeltaOp a.decay a.strength a.key q‖ ≤ ρ * ‖q‖ := by
  rw [gatedDeltaOp, norm_smul, Real.norm_eq_abs]
  exact mul_le_mul h.decay (nonunit_key_contraction h.strength h.key q) (norm_nonneg _)
    ((abs_nonneg _).trans h.decay)

theorem fresh_bound {ρ B : ℝ} {a : Write E F} (h : BoundedWrite ρ B a) (q : E) :
    ‖(a.strength * inner ℝ a.key q) • a.value‖ ≤ (1 - ρ) * B * ‖q‖ := by
  rw [norm_smul, Real.norm_eq_abs, abs_mul]
  calc
    _ ≤ (|a.strength| * (‖a.key‖ * ‖q‖)) * ‖a.value‖ := by
      gcongr
      exact abs_real_inner_le_norm _ _
    _ = (|a.strength| * ‖a.key‖ * ‖a.value‖) * ‖q‖ := by ring
    _ ≤ _ := mul_le_mul_of_nonneg_right h.fresh (norm_nonneg _)

theorem gain_preserved {ρ B : ℝ} (hB : 0 ≤ B) {a : Write E F} (ha : BoundedWrite ρ B a)
    {S : E →ₗ[ℝ] F} (hS : Gain B S) : Gain B (deltaMemUpdate a.decay a.strength a.key a.value S) := by
  intro q
  change ‖S (gatedDeltaOp _ _ _ q) + _‖ ≤ _
  calc
    _ ≤ ‖S (gatedDeltaOp _ _ _ q)‖ + ‖(a.strength * inner ℝ a.key q) • a.value‖ := norm_add_le _ _
    _ ≤ B * (ρ * ‖q‖) + ((1 - ρ) * B * ‖q‖) :=
      add_le_add ((hS _).trans (mul_le_mul_of_nonneg_left (query_contraction ha q) hB))
        (fresh_bound ha q)
    _ = _ := by ring

/-- Run a word of alphabet letters through fixed write table `W` starting from memory `S`. -/
noncomputable def run (W : A → Write E F) (S : E →ₗ[ℝ] F) (w : List A) : E →ₗ[ℝ] F :=
  native S (w.map W)

theorem run_append (W : A → Write E F) (S : E →ₗ[ℝ] F) (u v : List A) :
    run W S (u ++ v) = run W (run W S v) u := by
  induction u with
  | nil => rfl
  | cons a u ih =>
    exact congrArg (deltaMemUpdate (W a).decay (W a).strength (W a).key (W a).value) ih

theorem run_gain {ρ B : ℝ} (hB : 0 ≤ B) {W : A → Write E F} (hw : ∀ a, BoundedWrite ρ B (W a))
    {S : E →ₗ[ℝ] F} (hs : Gain B S) (u : List A) : Gain B (run W S u) := by
  induction u with
  | nil => exact hs
  | cons a u ih => exact gain_preserved hB (hw a) ih

/-- Every shared fresh write cancels in the paired source recurrence, giving geometric forgetting. -/
theorem run_forgets {ρ B D : ℝ} (hρ : 0 ≤ ρ) (hD : 0 ≤ D) {W : A → Write E F}
    (hw : ∀ a, BoundedWrite ρ B (W a)) {S T : E →ₗ[ℝ] F}
    (hd : ∀ q, ‖S q - T q‖ ≤ D * ‖q‖) (u : List A) (q : E) :
    ‖run W S u q - run W T u q‖ ≤ D * ρ ^ u.length * ‖q‖ := by
  induction u generalizing q with
  | nil => simpa [run, native] using hd q
  | cons a u ih =>
    let p := gatedDeltaOp (W a).decay (W a).strength (W a).key q
    change ‖(run W S u p + _) - (run W T u p + _)‖ ≤ _
    rw [add_sub_add_right_eq_sub]
    calc
      _ ≤ D * ρ ^ u.length * ‖p‖ := ih p
      _ ≤ D * ρ ^ u.length * (ρ * ‖q‖) :=
        mul_le_mul_of_nonneg_left (query_contraction (hw a) q) (mul_nonneg hD (pow_nonneg hρ _))
      _ = _ := by rw [List.length_cons, pow_succ]; ring

theorem strict_action_of_margin {s m θ ε : ℝ} (h : |s - m| ≤ ε) (hm : ε < |m - θ|) :
    θ < s ↔ θ < m := by
  obtain ⟨h₁, h₂⟩ := abs_le.mp h
  rcases le_total θ m with hθ | hθ
  · rw [abs_of_nonneg (sub_nonneg.mpr hθ)] at hm
    constructor <;> intro <;> linarith
  · rw [abs_of_nonpos (sub_nonpos.mpr hθ)] at hm
    constructor <;> intro <;> linarith

/-- A finite roster of strict length-`L` zero-memory suffix margins suffices to decide all unbounded
trajectories starting from any two memories in the invariant gain ball `B`. -/
theorem exists_action_iff_short_action {ρ B : ℝ} (hρ : 0 ≤ ρ) (hB : 0 ≤ B)
    {W : A → Write E F} (hw : ∀ a, BoundedWrite ρ B (W a)) (r : F →L[ℝ] ℝ) (q : E)
    (θ : ℝ) (L : ℕ) (margin : ∀ u : List A, u.length = L →
      ‖r‖ * (B * ρ ^ L * ‖q‖) < |r (run W 0 u q) - θ|)
    {S T : E →ₗ[ℝ] F} (hs : Gain B S) (ht : Gain B T) :
    (∃ w, ¬ ((θ < r (run W S w q)) ↔ (θ < r (run W T w q)))) ↔
      ∃ w, w.length < L ∧ ¬ ((θ < r (run W S w q)) ↔ (θ < r (run W T w q))) := by
  constructor
  · rintro ⟨w, hne⟩
    by_cases hlen : w.length < L
    · exact ⟨w, hlen, hne⟩
    have htake : (w.take L).length = L := by simp [Nat.min_eq_left (by omega : L ≤ w.length)]
    have common (M : E →ₗ[ℝ] F) (hm : Gain B M) :
        θ < r (run W M w q) ↔ θ < r (run W 0 (w.take L) q) := by
      let P := run W M (w.drop L)
      have hp : Gain B P := run_gain hB hw hm _
      have hz : ∀ x, ‖P x - (0 : E →ₗ[ℝ] F) x‖ ≤ B * ‖x‖ := by simpa [Gain] using hp
      have hb := run_forgets hρ hB hw hz (w.take L) q
      rw [htake] at hb
      have hc : run W M w = run W P (w.take L) := by
        simpa only [List.take_append_drop] using run_append W M (w.take L) (w.drop L)
      rw [hc]
      apply strict_action_of_margin _ (margin _ htake)
      rw [← map_sub, ← Real.norm_eq_abs]
      exact (r.le_opNorm _).trans (mul_le_mul_of_nonneg_left hb (norm_nonneg _))
    exact False.elim (hne ((common _ hs).trans (common _ ht).symm))
  · rintro ⟨w, _, hw'⟩
    exact ⟨w, hw'⟩

/-- Contracting zero-value writes can preserve opposite strict-threshold choices forever at a tie. -/
theorem contraction_at_tie (n : ℕ) :
    ∃ a : Write ℝ ℝ, BoundedWrite (1 / 2) 1 a ∧
      native (LinearMap.id : ℝ →ₗ[ℝ] ℝ) (List.replicate n a) 1 = (1 / 4 : ℝ) ^ n ∧
      native (-LinearMap.id : ℝ →ₗ[ℝ] ℝ) (List.replicate n a) 1 = -(1 / 4 : ℝ) ^ n := by
  let a : Write ℝ ℝ := ⟨1 / 2, 1 / 2, 1, 0, 0⟩
  refine ⟨a, ⟨by norm_num [a], by norm_num [a], by norm_num [a], by norm_num [a]⟩, ?_⟩
  have read (S : ℝ →ₗ[ℝ] ℝ) : native S (List.replicate n a) 1 = (1 / 4 : ℝ) ^ n * S 1 := by
    induction n with
    | zero => simp [native]
    | succ n ih =>
      rw [List.replicate_succ, native]
      change deltaMemUpdate (1 / 2) (1 / 2) (1 : ℝ) (0 : ℝ) _ 1 = _
      rw [deltaMemUpdate_recall_key _ _ (by norm_num) _ _, ih, pow_succ]
      simp only [smul_eq_mul]
      ring
  constructor <;> rw [read] <;> simp

end ActionSuffix

/-! ## Part VII: Exact Attainable Output Ball & Common Decision Characterization -/

section ActionSupport

variable {E F A D : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F]

/-- The image of a query vector under all memory matrices of gain at most `B` is the entire ball;
a rank-one matrix realizes each allowed displacement. -/
theorem gain_image (p : E) (v : F) {B : ℝ} (hB : 0 ≤ B) :
    (∃ S : E →ₗ[ℝ] F, Gain B S ∧ S p = v) ↔ ‖v‖ ≤ B * ‖p‖ := by
  constructor
  · rintro ⟨S, hS, rfl⟩
    exact hS p
  · intro hv
    by_cases hp : p = 0
    · subst p
      have hzero : v = 0 := norm_eq_zero.mp (le_antisymm (by simpa using hv) (norm_nonneg _))
      subst v
      exact ⟨0, fun x => by simp [mul_nonneg hB (norm_nonneg x)], by simp⟩
    have hp' : 0 < ‖p‖ := norm_pos_iff.mpr hp
    obtain ⟨f, hf, hfp⟩ := exists_dual_vector ℝ p hp'.ne'
    let b := (‖p‖)⁻¹ • v
    have hb : ‖b‖ ≤ B := by
      calc
        ‖b‖ = ‖v‖ / ‖p‖ := by
          rw [show b = (‖p‖)⁻¹ • v from rfl, norm_smul, Real.norm_of_nonneg (inv_nonneg.mpr hp'.le)]
          ring
        _ ≤ B := (div_le_iff₀ hp').mpr hv
    refine ⟨f.toLinearMap.smulRight b, ?_, ?_⟩
    · intro x
      change ‖f x • b‖ ≤ _
      rw [norm_smul, mul_comm B]
      have hx : ‖f x‖ ≤ ‖x‖ := by simpa [hf] using f.le_opNorm x
      exact mul_le_mul hx hb (norm_nonneg _) (norm_nonneg _)
    · change f p • ((‖p‖)⁻¹ • v) = v
      have hfp' : f p = ‖p‖ := by simpa using hfp
      rw [hfp', smul_smul, mul_inv_cancel₀ hp'.ne', one_smul]

/-- The linear part of a complete native suffix transports the terminal query backwards. -/
theorem vector_response (W : A → Write E F) (S T : E →ₗ[ℝ] F) (w : List A) (q : E) :
    run W S w q - run W T w q = (S - T) (wordMap (backward W) w q) := by
  induction w generalizing q with
  | nil => rfl
  | cons a w ih =>
    change (run W S w (backward W a q) + _) - (run W T w (backward W a q) + _) = _
    rw [add_sub_add_right_eq_sub]
    exact ih _

/-- Exact attainable output ball in value space under initial gain bound `B`. -/
theorem attainable_output_ball (W : A → Write E F) (w : List A) (q : E) (y : F) {B : ℝ}
    (hB : 0 ≤ B) : (∃ S, Gain B S ∧ run W S w q = y) ↔
      ‖y - run W 0 w q‖ ≤ B * ‖wordMap (backward W) w q‖ := by
  let p := wordMap (backward W) w q
  have diff (S : E →ₗ[ℝ] F) : run W S w q - run W 0 w q = S p := by
    simpa [p] using vector_response W S 0 w q
  constructor
  · rintro ⟨S, hs, rfl⟩
    rw [diff]
    exact hs p
  · intro hy
    obtain ⟨S, hs, hy'⟩ := (gain_image p (y - run W 0 w q) hB).mpr hy
    exact ⟨S, hs, sub_left_inj.mp ((diff S).trans hy')⟩

/-- Any deterministic downstream map has a common decision on the gain ball iff it is constant on
the exact attainable output ball. -/
theorem common_decision_iff (W : A → Write E F) (w : List A) (q : E) {B : ℝ} (hB : 0 ≤ B)
    (act : F → D) (d : D) :
    (∀ S, Gain B S → act (run W S w q) = d) ↔ ∀ y,
      ‖y - run W 0 w q‖ ≤ B * ‖wordMap (backward W) w q‖ → act y = d := by
  constructor
  · intro hall y hy
    obtain ⟨S, hs, rfl⟩ := (attainable_output_ball W w q y hB).mpr hy
    exact hall S hs
  · intro hall S hs
    exact hall _ ((attainable_output_ball W w q _ hB).mp ⟨S, hs, rfl⟩)

/-- Exact endpoint characterization for a strict scalar threshold decision on the gain ball. -/
theorem strict_action_endpoints (W : A → Write E ℝ) (w : List A) (q : E) {B : ℝ} (hB : 0 ≤ B)
    (θ : ℝ) :
    (∀ S T, Gain B S → Gain B T → (θ < run W S w q ↔ θ < run W T w q)) ↔
      θ < run W 0 w q - B * ‖wordMap (backward W) w q‖ ∨
      run W 0 w q + B * ‖wordMap (backward W) w q‖ ≤ θ := by
  let c := run W 0 w q
  let radius := B * ‖wordMap (backward W) w q‖
  have hr : 0 ≤ radius := mul_nonneg hB (norm_nonneg _)
  have image (y : ℝ) : (∃ S, Gain B S ∧ run W S w q = y) ↔ |y - c| ≤ radius :=
    attainable_output_ball W w q y hB
  change _ ↔ θ < c - radius ∨ c + radius ≤ θ
  constructor
  · intro h
    obtain ⟨S, hs, hlo⟩ := (image (c - radius)).mpr (abs_le.mpr ⟨by linarith, by linarith⟩)
    obtain ⟨T, ht, hhi⟩ := (image (c + radius)).mpr (abs_le.mpr ⟨by linarith, by linarith⟩)
    have endpoints := h S T hs ht
    rw [hlo, hhi] at endpoints
    by_cases hx : θ < c + radius
    · exact Or.inl (endpoints.mpr hx)
    · exact Or.inr (le_of_not_gt hx)
  · intro h S T hs ht
    obtain ⟨hs₁, hs₂⟩ := abs_le.mp ((image _).mp ⟨S, hs, rfl⟩)
    obtain ⟨ht₁, ht₂⟩ := abs_le.mp ((image _).mp ⟨T, ht, rfl⟩)
    rcases h with h | h <;> constructor <;> intro <;> linarith

/-- Exact per-suffix ball constancy at length `L` excludes all distinguishing words of length `≥ L`
for any deterministic downstream decision map. -/
theorem exists_short_for_ball_constant (W : A → Write E F) (q : E) {B : ℝ} (hB : 0 ≤ B)
    (stable : ∀ (S : E →ₗ[ℝ] F), Gain B S → ∀ w, Gain B (run W S w))
    (act : F → D) (L : ℕ)
    (cert : ∀ u : List A, u.length = L → ∃ d, ∀ y,
      ‖y - run W 0 u q‖ ≤ B * ‖wordMap (backward W) u q‖ → act y = d)
    {S T : E →ₗ[ℝ] F} (hs : Gain B S) (ht : Gain B T) (w : List A)
    (hd : act (run W S w q) ≠ act (run W T w q)) : w.length < L := by
  by_contra! hlong
  let u := w.take L
  have hu : u.length = L := by simp [u, Nat.min_eq_left hlong]
  obtain ⟨d, hc⟩ := cert u hu
  have single := (common_decision_iff W u q hB act d).mpr hc
  have join (M : E →ₗ[ℝ] F) : run W M w = run W (run W M (w.drop L)) u := by
    simpa only [u, List.take_append_drop] using run_append W M (w.take L) (w.drop L)
  apply hd
  rw [join S, join T]
  exact (single _ (stable S hs _)).trans (single _ (stable T ht _)).symm

end ActionSupport

/-! ## Part VIII: Joint Memory Consistency & Gram-Matrix Feasibility -/

section JointMemory

variable {E F H I A : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F]

/-- Finite-dimensional Douglas factorization: an interpolating memory of gain `≤ B` exists iff
`‖Y a‖ ≤ B ‖P a‖` everywhere, and may be chosen to vanish on `(range P)⊥`. -/
theorem bounded_factor [AddCommGroup H] [Module ℝ H]
    (P : H →ₗ[ℝ] E) [FiniteDimensional ℝ (LinearMap.range P)] (Y : H →ₗ[ℝ] F) {B : ℝ} (hB : 0 ≤ B) :
    (∃ S, Gain B S ∧ S.comp P = Y) ↔ ∀ a, ‖Y a‖ ≤ B * ‖P a‖ := by
  constructor
  · rintro ⟨S, hs, rfl⟩ a
    exact hs _
  · intro h
    have hk : LinearMap.ker P ≤ LinearMap.ker Y := by
      intro a ha
      have hz := h a
      rw [LinearMap.mem_ker.mp ha, norm_zero, mul_zero] at hz
      exact LinearMap.mem_ker.mpr (norm_eq_zero.mp (le_antisymm hz (norm_nonneg _)))
    let C := ((LinearMap.ker P).liftQ Y hk).comp P.quotKerEquivRange.symm.toLinearMap
    have on_image (a : H) : C (P.rangeRestrict a) = Y a := by
      change (LinearMap.ker P).liftQ Y hk (P.quotKerEquivRange.symm ⟨P a, _⟩) = Y a
      rw [P.quotKerEquivRange_symm_apply_image]
      rfl
    have bound_range (x : LinearMap.range P) : ‖C x‖ ≤ B * ‖x‖ := by
      obtain ⟨a, ha⟩ := x.property
      have hx : x = P.rangeRestrict a := Subtype.ext ha.symm
      rw [hx, on_image]
      exact h a
    let proj := (LinearMap.range P).orthogonalProjectionOnto
    refine ⟨C.comp proj.toLinearMap, ?_, ?_⟩
    · intro x
      exact (bound_range (proj x)).trans (mul_le_mul_of_nonneg_left
        ((LinearMap.range P).norm_orthogonalProjectionOnto_apply_le x) hB)
    · ext a
      change C (proj (P a)) = Y a
      have same : proj (P a) = P.rangeRestrict a :=
        (LinearMap.range P).orthogonalProjectionOnto_mem_subspace_eq_self (P.rangeRestrict a)
      rw [same, on_image]

/-- Simultaneous bounded-gain interpolation criterion for a finite family of `(query, value)` pairs. -/
theorem joint_gain_iff [Fintype I] (p : I → E) (v : I → F)
    {B : ℝ} (hB : 0 ≤ B) :
    (∃ S, Gain B S ∧ ∀ i, S (p i) = v i) ↔
      ∀ a : I → ℝ, ‖∑ i, a i • v i‖ ≤ B * ‖∑ i, a i • p i‖ := by
  classical
  let P := Fintype.linearCombination ℝ p
  let V := Fintype.linearCombination ℝ v
  constructor
  · rintro ⟨S, hs, hit⟩ a
    have eq : S (∑ i, a i • p i) = ∑ i, a i • v i := by simp [hit]
    rw [← eq]
    exact hs _
  · intro h
    obtain ⟨S, hs, he⟩ := (bounded_factor P V hB).mpr h
    refine ⟨S, hs, fun i => ?_⟩
    simpa [P, V] using LinearMap.congr_fun he (Pi.single i 1)

/-- In an inner-product value space, a single finite Gram-matrix positive-semidefiniteness condition
decides joint bounded-gain realizability. -/
theorem joint_gram_iff {G : Type} [NormedAddCommGroup G] [InnerProductSpace ℝ G]
    [Fintype I] (p : I → E) (v : I → G) {B : ℝ} (hB : 0 ≤ B) :
    (∃ S, Gain B S ∧ ∀ i, S (p i) = v i) ↔
      (B ^ 2 • Matrix.gram ℝ p - Matrix.gram ℝ v).PosSemidef := by
  let M := B ^ 2 • Matrix.gram ℝ p - Matrix.gram ℝ v
  have herm : M.IsHermitian :=
    ((Matrix.isHermitian_gram ℝ p).smul (show IsSelfAdjoint (B ^ 2) by simp [IsSelfAdjoint])).sub
      (Matrix.isHermitian_gram ℝ v)
  have quad (a : I → ℝ) : star a ⬝ᵥ (M *ᵥ a) =
      B ^ 2 * ‖∑ i, a i • p i‖ ^ 2 - ‖∑ i, a i • v i‖ ^ 2 := by
    simp only [M, Matrix.sub_mulVec, Matrix.smul_mulVec, dotProduct_sub,
      dotProduct_smul, Matrix.star_dotProduct_gram_mulVec, real_inner_self_eq_norm_sq,
      smul_eq_mul]
  change _ ↔ M.PosSemidef
  rw [joint_gain_iff p v hB, Matrix.posSemidef_iff_dotProduct_mulVec, and_iff_right herm]
  apply forall_congr'
  intro a
  rw [quad, sub_nonneg, ← mul_pow]
  exact (sq_le_sq₀ (norm_nonneg _) (mul_nonneg hB (norm_nonneg _))).symm

/-- Exact Gram-matrix criterion testing whether one bounded initial DeltaNet memory explains
multiple distinct future contexts simultaneously. -/
theorem native_joint_gram {G : Type} [NormedAddCommGroup G] [InnerProductSpace ℝ G]
    [Fintype I] (W : I → A → Write E G) (w : I → List A)
    (q : I → E) (y : I → G) {B : ℝ} (hB : 0 ≤ B) :
    (∃ S, Gain B S ∧ ∀ i, run (W i) S (w i) (q i) = y i) ↔
      (B ^ 2 • Matrix.gram ℝ (fun i => wordMap (backward (W i)) (w i) (q i)) -
        Matrix.gram ℝ (fun i => y i - run (W i) 0 (w i) (q i))).PosSemidef := by
  rw [← joint_gram_iff _ _ hB]
  apply exists_congr
  intro S
  apply and_congr_right
  intro _
  apply forall_congr'
  intro i
  have hu := vector_response (W i) S 0 (w i) (q i)
  simp only [sub_zero] at hu
  rw [← hu]
  exact sub_left_inj.symm

/-- A joint incompatibility persists under per-context bounded readout errors whenever its signed
combination exceeds the transported error budget. -/
theorem noisy_witness_excludes [Fintype I] (p : I → E) (v : I → F) (ε a : I → ℝ) {B : ℝ}
    (strict : B * ‖∑ i, a i • p i‖ + ∑ i, |a i| * ε i < ‖∑ i, a i • v i‖) :
    ¬ ∃ S, Gain B S ∧ ∀ i, ‖v i - S (p i)‖ ≤ ε i := by
  rintro ⟨S, hs, err⟩
  have split : (∑ i, a i • v i) =
      S (∑ i, a i • p i) + ∑ i, a i • (v i - S (p i)) := by
    simp only [map_sum, map_smul, smul_sub, Finset.sum_sub_distrib]
    abel
  have he : ‖∑ i, a i • (v i - S (p i))‖ ≤ ∑ i, |a i| * ε i := by
    apply (norm_sum_le _ _).trans
    refine Finset.sum_le_sum fun i _ => ?_
    rw [norm_smul, Real.norm_eq_abs]
    exact mul_le_mul_of_nonneg_left (err i) (abs_nonneg _)
  rw [split] at strict
  exact (not_lt_of_ge ((norm_add_le _ _).trans (add_le_add (hs _) he))) strict

end JointMemory

/-! ## Part IX: Finite-State Controller Continuation Tests & Scalar Head Readout -/

section FiniteController

variable {K A C E : Type} [Field K] [AddCommGroup E] [Module K E]

/-- Affine memory coupled to a finite-state controller selecting transitions and readouts. -/
structure Machine (K A C E : Type) [Field K] [AddCommGroup E] [Module K E] where
  next : C → A → C
  linear : C → A → E →ₗ[K] E
  bias : C → A → E
  read : C → E →ₗ[K] K
  offset : C → K

def step (P : Machine K A C E) (s : C × E) (a : A) : C × E :=
  (P.next s.1 a, P.linear s.1 a s.2 + P.bias s.1 a)

def output (P : Machine K A C E) (s : C × E) : K := P.read s.1 s.2 + P.offset s.1

def homogeneous (P : Machine K A C E) (c : C) (a : A) : E × K →ₗ[K] E × K where
  toFun v := (P.linear c a v.1 + v.2 • P.bias c a, v.2)
  map_add' v w := by
    ext <;> simp [add_smul]
    abel
  map_smul' t v := by ext <;> simp [smul_add, smul_smul]

def homogeneousRead (P : Machine K A C E) (c : C) : E × K →ₗ[K] K where
  toFun v := P.read c v.1 + v.2 * P.offset c
  map_add' v w := by simp [add_mul]; abel
  map_smul' t v := by simp [smul_eq_mul]; ring

/-- Scatter each linear block into the cell selected by the actual controller transition. -/
def transition [Fintype C] [DecidableEq C] (P : Machine K A C E) (a : A) :
    (C → E × K) →ₗ[K] (C → E × K) :=
  ∑ c : C, (LinearMap.single K (fun _ : C => E × K) (P.next c a)).comp
    ((homogeneous P c a).comp (LinearMap.proj c))

def readout [Fintype C] [DecidableEq C] (P : Machine K A C E) : (C → E × K) →ₗ[K] K :=
  ∑ c : C, (homogeneousRead P c).comp (LinearMap.proj c)

/-- Pack a configuration `(c, e)` into the single controller cell `c` with homogeneous coordinate `1`. -/
def pack [DecidableEq C] (s : C × E) : C → E × K := Pi.single s.1 (s.2, 1)

theorem transition_single [Fintype C] [DecidableEq C] (P : Machine K A C E)
    (c : C) (a : A) (v : E × K) :
    transition P a (Pi.single c v) = Pi.single (P.next c a) (homogeneous P c a v) := by
  classical
  simp only [transition, LinearMap.sum_apply, LinearMap.comp_apply, LinearMap.proj_apply]
  rw [Finset.sum_eq_single c]
  · simp
  · intro j _ hj
    simp [Pi.single_eq_of_ne hj]
  · simp

theorem readout_single [Fintype C] [DecidableEq C] (P : Machine K A C E) (c : C) (v : E × K) :
    readout P (Pi.single c v) = homogeneousRead P c v := by
  classical
  simp only [readout, LinearMap.sum_apply, LinearMap.comp_apply, LinearMap.proj_apply]
  rw [Finset.sum_eq_single c]
  · simp
  · intro j _ hj
    simp [Pi.single_eq_of_ne hj]
  · simp

theorem simulate [Fintype C] [DecidableEq C] (P : Machine K A C E) (w : List A) (s : C × E) :
    wordMap (transition P) w (pack (K := K) s) = pack (K := K) (w.foldl (step P) s) := by
  induction w generalizing s with
  | nil => rfl
  | cons a w ih =>
    change wordMap (transition P) w (transition P a (Pi.single s.1 (s.2, 1))) =
      pack (K := K) (w.foldl (step P) (step P s a))
    rw [transition_single]
    have he : homogeneous P s.1 a (s.2, 1) = ((step P s a).2, 1) := by simp [homogeneous, step]
    rw [he]
    exact ih (step P s a)

/-- A single tagged initial difference handles arbitrary pairs of control states. -/
theorem observed_difference [Fintype C] [DecidableEq C] (P : Machine K A C E)
    (w : List A) (s t : C × E) :
    readout P (wordMap (transition P) w (pack (K := K) s - pack (K := K) t)) =
      output P (w.foldl (step P) s) - output P (w.foldl (step P) t) := by
  rw [map_sub, map_sub, simulate, simulate]
  simp [pack, readout_single, homogeneousRead, output]

/-- A suffix detecting a linearly dependent prefix must already detect one of the retained prefix
vectors. -/
theorem retained_prefix_witness [Fintype C] [DecidableEq C] (P : Machine K A C E)
    (X : Set (C → E × K)) (z : C → E × K)
    (hz : z ∈ Submodule.span K X) (w : List A)
    (hw : readout P (wordMap (transition P) w z) ≠ 0) :
    ∃ x ∈ X, readout P (wordMap (transition P) w x) ≠ 0 := by
  by_contra! hall
  have hker : Submodule.span K X ≤ LinearMap.ker ((readout P).comp (wordMap (transition P) w)) :=
    Submodule.span_le.mpr (fun x hx => hall x hx)
  exact hw (hker hz)

/-- Complete scalar detection horizon for an affine finite-state controller. -/
theorem exists_short_controller_witness [Fintype C] [DecidableEq C] [FiniteDimensional K E]
    (P : Machine K A C E) (s t : C × E)
    (h : ∃ w : List A, output P (w.foldl (step P) s) ≠ output P (w.foldl (step P) t)) :
    ∃ w : List A, w.length ≤ Fintype.card C * (Module.finrank K E + 1) - 1 ∧
      output P (w.foldl (step P) s) ≠ output P (w.foldl (step P) t) := by
  let z := pack (K := K) s - pack (K := K) t
  obtain ⟨v, hv⟩ := h
  have ho : readout P (wordMap (transition P) v z) ≠ 0 := by
    change readout P (wordMap (transition P) v (pack (K := K) s - pack (K := K) t)) ≠ 0
    rw [observed_difference]
    exact sub_ne_zero.mpr hv
  have hz : z ≠ 0 := by
    intro hh
    simp [hh] at ho
  obtain ⟨x, hx, w, hlen, hval⟩ := exists_short_word_for_query_roster
    (transition P) ({z} : Set (C → E × K)) (readout P) ⟨z, Set.mem_singleton _, v, ho⟩
  obtain rfl : x = z := hx
  refine ⟨w, ?_, ?_⟩
  · simpa [finrank_span_singleton hz, Module.finrank_pi_fintype, Module.finrank_prod] using hlen
  · change readout P (wordMap (transition P) w (pack (K := K) s - pack (K := K) t)) ≠ 0 at hval
    rwa [observed_difference, sub_ne_zero] at hval

section DeltaNetController

variable {H V : Type} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
  [NormedAddCommGroup V] [NormedSpace ℝ V]

/-- Homogeneous linear memory part: right composition with the native query update. -/
noncomputable def memoryLinear (a : Write H V) : (H →ₗ[ℝ] V) →ₗ[ℝ] (H →ₗ[ℝ] V) where
  toFun S := S.comp (gatedDeltaLM a.decay a.strength a.key)
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

noncomputable def memoryBias (a : Write H V) : H →ₗ[ℝ] V :=
  deltaMemUpdate a.decay a.strength a.key a.value 0

theorem delta_affine (a : Write H V) (S : H →ₗ[ℝ] V) :
    memoryLinear a S + memoryBias a = deltaMemUpdate a.decay a.strength a.key a.value S := by
  ext q
  simp [memoryLinear, memoryBias, deltaMemUpdate, gatedDeltaLM, gatedDeltaOp, deltaHouseholderLM]

/-- Finite-state controller choosing every DeltaNet write and terminal scalar row and query. -/
noncomputable def deltaController (next : C → A → C) (W : C → A → Write H V)
    (rows : C → V →ₗ[ℝ] ℝ) (queries : C → H) : Machine ℝ A C (H →ₗ[ℝ] V) where
  next := next
  linear c a := memoryLinear (W c a)
  bias c a := memoryBias (W c a)
  read c := (rows c).comp (LinearMap.applyₗ (R := ℝ) (M := H) (M₂ := V) (queries c))
  offset _ := 0

theorem native_step (next : C → A → C) (W : C → A → Write H V) (rows : C → V →ₗ[ℝ] ℝ)
    (queries : C → H) (c : C) (S : H →ₗ[ℝ] V) (a : A) :
    step (deltaController next W rows queries) (c, S) a =
      (next c a, deltaMemUpdate (W c a).decay (W c a).strength (W c a).key (W c a).value S) :=
  Prod.ext rfl (delta_affine _ _)

end DeltaNetController

end FiniteController

section TokenDecision

/-- RMS-normalized, SiLU-gated scalar DeltaNet head readout. -/
noncomputable def headRead (eps gamma gate gain x : ℝ) : ℝ :=
  gain * ((x / Real.sqrt (x ^ 2 + eps)) * gamma) * silu gate

private theorem scalar_rms_strictMono {eps : ℝ} (heps : 0 < eps) :
    StrictMono (fun x : ℝ => x / Real.sqrt (x ^ 2 + eps)) := by
  have hpos (x : ℝ) : 0 < Real.sqrt (x ^ 2 + eps) := Real.sqrt_pos.mpr (by positivity)
  have hnonneg_case {x y : ℝ} (hx : 0 ≤ x) (hxy : x < y) :
      x / Real.sqrt (x ^ 2 + eps) < y / Real.sqrt (y ^ 2 + eps) := by
    have hy : 0 < y := lt_of_le_of_lt hx hxy
    rw [div_lt_div_iff₀ (hpos x) (hpos y)]
    have hsq : (x * Real.sqrt (y ^ 2 + eps)) ^ 2 < (y * Real.sqrt (x ^ 2 + eps)) ^ 2 := by
      rw [mul_pow, mul_pow, Real.sq_sqrt (by positivity), Real.sq_sqrt (by positivity)]
      have hxy2 : x ^ 2 < y ^ 2 := by nlinarith
      nlinarith
    exact (sq_lt_sq₀ (mul_nonneg hx (hpos y).le) (mul_nonneg hy.le (hpos x).le)).mp hsq
  intro x y hxy
  rcases le_or_gt 0 x with hx | hx
  · exact hnonneg_case hx hxy
  · rcases le_or_gt 0 y with hy | hy
    · have h1 : x / Real.sqrt (x ^ 2 + eps) < 0 := div_neg_of_neg_of_pos hx (hpos x)
      have h2 : 0 ≤ y / Real.sqrt (y ^ 2 + eps) := div_nonneg hy (hpos y).le
      linarith
    · have hneg := hnonneg_case (x := -y) (y := -x) (by linarith) (by linarith)
      simp only [neg_sq, neg_div] at hneg
      linarith

/-- Positive epsilon and positive effective gain preserve the complete ordering of scalar DeltaNet
head reads, including equalities and ties. -/
theorem headRead_strictMono {eps gamma gate gain : ℝ} (heps : 0 < eps)
    (hg : 0 < gain * gamma * silu gate) : StrictMono (headRead eps gamma gate gain) := by
  intro x y hxy
  have h' := scalar_rms_strictMono heps hxy
  simpa [headRead, mul_assoc, mul_left_comm, mul_comm] using mul_lt_mul_of_pos_right h' hg

/-- Opposed output rows choose the positive class iff the native scalar read is positive. -/
theorem opposed_rows_iff {eps gamma gate gain : ℝ} (heps : 0 < eps)
    (hg : 0 < gain * gamma * silu gate) (x : ℝ) :
    -(headRead eps gamma gate gain x) < headRead eps gamma gate gain x ↔ 0 < x := by
  have h := (headRead_strictMono heps hg).lt_iff_lt (a := 0) (b := x)
  rw [show headRead eps gamma gate gain 0 = 0 by simp [headRead]] at h
  rw [← h]
  constructor <;> intro h' <;> linarith

theorem zero_gate (eps gamma gain x : ℝ) : headRead eps gamma 0 gain x = 0 := by
  simp [headRead, silu]

end TokenDecision

end StandaloneProofs.AutomataAndObservability.DeltaNetObservabilityActionSupportAndJointMemory
