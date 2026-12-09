import Mathlib

/-!
# Finite-State Memory, Hankel Rank, Stochastic Realization, and Softmax Delayed-Query Widths

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
of finite-state memory complexity, exact linear Hankel rank, stochastic finite-horizon realization,
and delayed-query softmax approximation widths:

1. **Part I — Softmax, Row-Softmax & Switched Linear Hankel Foundations:**
   - Inverse-temperature `softmax`, `rowSoftmax`, shift equivalence (`rowSoftmax_eq_iff`).
   - Switched linear `wordMap`, continuation `rowSpace`, exact finrank realizability
     (`realizes_iff_hankel_finrank`), and invertible Hankel minor width lower bound
     (`width_ge_of_invertible_block`).

2. **Part II — Uniform-Attention Hankel Rank & Shifted Hilbert Nonsingularity:**
   - Single-needle uniform-logit attention output `needleOutput β k = 1 / (k + 1)`
     (`needleOutput_eq`).
   - Shifted Hilbert matrix nonsingularity (`hilbert_det_ne_zero`), prefix width lower bound
     (`width_ge_of_needle_prefix`), impossibility of fixed-width exact realization
     (`no_fixed_width_needle_realization`), exact `2r`-sample partial realization
     (`realizes_two_windows`, `width_r_matches_two_r_outputs`), exact least width
     `⌈L / 2⌉` (`least_width`), and infinite-dimensional continuation row space
     (`infinite_hankel_row_space`).

3. **Part III — Finite-State Uniform Attention Floors & Saturating Needle Budget:**
   - Deterministic finite-horizon additive error floor (`finite_horizon_floor`), all-word
     `1/2` floor (`deterministic_half_floor`), trivial one-state attainment (`constant_half`),
     and horizon-state trade-off (`horizon_requires_states`).
   - Exact single-needle finite-state minimax error `1 / (2(m+1))` (`needle_floor`,
     `saturating_needle`, `needle_budget_iff`).
   - Equal-logit uniform attention equivalence (`uniformRead_eq_mean`) and row-stochastic
     all-word `1/2` floor (`stochastic_half_floor`).

4. **Part IV — Exact Finite-Horizon Deterministic Mean State Budget:**
   - Exact state count `budget H = H(H+1)/2 + φ(H) - 1` for `H ≥ 2` (`exact_budget_iff`),
     sharp precision plateau strictly below `1 / (2 H (H - 1))` (`precision_plateau_iff`),
     boundary horizons `H = 0, 1` (`zero_horizon_iff`, `one_horizon_exact`), and exact
     first state-count drop at `1 / (2 H (H - 1))` (`first_budget_drop`).

5. **Part V — Approximate Finite-Horizon State Complexity & Phase Transitions:**
   - Quadratic state lower bound below error `1/4` (`quadratic_lower`, `subquarter_scaling`),
     linear `2H + 1` majority-balance upper bound at error `1/4` (`quarter_upper`),
     quadratic `(H+1)²` exact upper bound (`exact_upper`), and linear lower bound below
     error `1/2` (`subhalf_scaling`).

6. **Part VI — Stochastic Mean State Budget & Gaussian-Quadrature Phase Realization:**
   - Rank lower bound `H + 1 ≤ K` for exact-expectation stochastic machines
     (`states_ge_horizon_add_one`), `[0, 1]`-bounded `2H`-state reservoir (`bounded_reservoir`),
     Gaussian quadrature on `[0, 1]` via orthogonal-polynomial interior roots
     (`interior_roots_of_orthogonal`, `gaussian_moments`), and `(2m + 1)`-state phase
     realization (`phase_fit`, `even_horizon_attained`, `odd_horizon_upper`,
     `even_least_states`, `one_least_states`).

7. **Part VII — Delayed-Query Softmax Widths & Arbitrary-Width Frame Realization:**
   - Fixed-encoder and subspace characterizations of `rowAchievable` (`fixed_encoder_iff`,
     `rowAchievable_iff_subspace`), free-logit reduction to simplex vertices
     (`freeRows_iff_vertices`), projection-energy identity (`vertex_projection_energy`),
     trace lower bound (`freeRows_trace_floor`), sharp endpoints (`freeRows_codimension_one`,
     `freeRows_one_number`, `freeRows_equal_groups`), and two-key head individual error
     `1 / (2√2)` (`two_key_individual_isLeast`).
   - Plane-rotation Parseval-frame realization of arbitrary prescribed projection diagonals
     (`prescribed_projection_diagonal`), exact arbitrary-width criterion for scaled
     orthonormal queries (`orthogonal_width_iff`), exact all-width hull-vertex criterion and
     rational subset-threshold minimum (`all_vertex_width_iff`, `all_vertex_subset_isLeast`),
     and exact free-logit optimality at every width (`free_logits_isLeast`).

8. **Part VIII — Sharp Two-Coordinate Affine Approximation for Delayed Softmax Queries:**
   - Exact minimax uniform error `affineRadius n = √((1 - e(1 - e)) / 2)` (`e = 1 / (n - 1)`)
     via Helly's theorem and continuous sup-slope encoding (`continuous_affineCode`,
     `affineCode_error`, `affine_decoder_floor`, `affine_isLeast`, `free_affine_isLeast`),
     strictly beating the continuous one-scalar optimum (`affineRadius_lt_one_scalar`) and
     every two-linear-measurement encoder for `n ≥ 4` (`affineRadius_lt_two_linear`).

## Prior Art & Attribution

- **Leopold Kronecker** (1881), *"Zur Theorie der Elimination einer Variabeln aus zwei
  algebraischen Gleichungen,"* Monatsberichte der Königlich Preussischen Akademie der
  Wissenschaften zu Berlin, pp. 535–600 — Hankel rank characterization of rational and
  finite-linear-recurrence sequences.
- **Michel Fliess** (1974), *"Matrices de Hankel,"* Journal de Mathématiques Pures et
  Appliquées 53:197–222 — Hankel-matrix realization rank of formal power series and
  weighted/switched linear automata (`realizes_iff_hankel_finrank`,
  `width_ge_of_invertible_block`).
- **Yichuan Wang** (2025), *"Tight Streaming Lower Bounds for Deterministic Approximate
  Counting,"* Proceedings of the 2025 Annual ACM-SIAM Symposium on Discrete Algorithms
  (SODA 2025), Section 4 — rectangle/potential method adapted to scalar binary proportions
  in `quadratic_lower` and `subquarter_scaling`.
- **Classical analytic & geometric ingredients**: Gaussian quadrature and orthogonal-polynomial
  interior zeros on `[0, 1]` (Gauss 1814, `interior_roots_of_orthogonal`, `gaussian_moments`),
  Helly's theorem on finite convex intersections (Helly 1923, used via Mathlib in
  `affine_isLeast`), and prescribed-diagonal real Parseval frames / orthogonal projections
  (Schur 1923, Horn 1954, `prescribed_projection_diagonal`).
- **Exact sharpenings & constructions formalized in this file**:
  - Shifted Hilbert nonsingularity (`hilbert_det_ne_zero`) giving exact linear-width lower
    bounds and tight `⌈L / 2⌉` minimal width for single-needle uniform attention
    (`no_fixed_width_needle_realization`, `width_r_matches_two_r_outputs`, `least_width`).
  - Exact deterministic clock-free binary-mean state count `H(H+1)/2 + φ(H) - 1`
    (`exact_budget_iff`), sharp precision plateau (`precision_plateau_iff`, `first_budget_drop`),
    quadratic/linear phase transitions at `1/4` and `1/2` (`subquarter_scaling`,
    `subhalf_scaling`), and sharp `1/2` deterministic/stochastic floors.
  - Exact stochastic finite-horizon minimum `2m + 1` at every even horizon `2m` via Gaussian
    quadrature (`even_least_states`) alongside a `[0, 1]`-bounded `2H`-state reservoir
    (`bounded_reservoir`).
  - Exact all-width delayed-query softmax minimax errors (`orthogonal_width_iff`,
    `all_vertex_subset_isLeast`, `free_logits_isLeast`) and exact two-coordinate continuous
    affine minimax radius `affineRadius n` strictly beating all width-2 linear encoders for
    `n ≥ 4` (`affine_isLeast`, `free_affine_isLeast`, `affineRadius_lt_two_linear`).

## Scope & Non-Claims

- `exact_budget_iff`, `precision_plateau_iff`, `first_budget_drop`, `quadratic_lower`,
  `subquarter_scaling`, and `subhalf_scaling` analyze **deterministic, time-homogeneous
  (clock-free)** finite-state automata over binary streams queried at arbitrary stopping
  horizons `≤ H`; randomized streaming algorithms or machines equipped with an external
  step counter have different state complexities.
- `states_ge_horizon_add_one`, `even_least_states`, and `phase_fit` govern **exact
  expected output** of finite-state time-homogeneous row-stochastic machines with
  unrestricted real readouts (the tight `(2m + 1)`-state phase machine uses flagged
  readouts strictly greater than `1`, while `bounded_reservoir` uses `2H` states for
  `[0, 1]`-bounded readouts); single-trajectory concentration bounds are not claimed.
- `width_ge_of_needle_prefix`, `no_fixed_width_needle_realization`, `least_width`, and
  `infinite_hankel_row_space` apply to **exact** real time-invariant linear realizations of
  the single-needle uniform-logit attention slice `1 / (k + 1)`; approximate fixed-horizon
  linear realizations are outside the exact Hankel rank criterion.
- `rowAchievable_iff_subspace`, `all_vertex_subset_isLeast`, `free_logits_isLeast`, and
  `free_affine_isLeast` measure worst-case uniform error over the Euclidean unit ball
  `‖v‖₂ ≤ 1` of scalar token values for value-linear encoders (and continuous two-coordinate
  affine decoders in Part VIII); unrestricted nonlinear continuous encoders of dimension
  `m ≥ 2` or average-case value distributions are not claimed.
-/

set_option autoImplicit false

namespace StandaloneProofs.AutomataAndObservability.AttentionFiniteStateMemoryAndSoftmaxRankWidths

open scoped BigOperators InnerProductSpace Topology Polynomial Matrix Interval
open Finset Filter Set Matrix Polynomial

noncomputable section

/-! ## Part I — Shared Softmax, Row-Softmax & Switched Linear Hankel Foundations -/

section SharedFoundations

/-- Inverse-temperature-`β` softmax distribution on a finite index set `ι`. -/
def softmax {ι : Type*} [Fintype ι] (β : ℝ) (z : ι → ℝ) (i : ι) : ℝ :=
  Real.exp (β * z i) / ∑ j : ι, Real.exp (β * z j)

/-- Row-wise softmax `A_{ij} = exp(L_{ij}) / ∑_k exp(L_{ik})`. -/
def rowSoftmax {Q K : Type*} [Fintype K] (L : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  Real.exp (L i j) / ∑ k : K, Real.exp (L i k)

theorem rowSoftmax_denom_pos {Q K : Type*} [Fintype K] [Nonempty K] (L : Q → K → ℝ) (i : Q) :
    0 < ∑ k : K, Real.exp (L i k) :=
  Finset.sum_pos (fun k _ => Real.exp_pos (L i k)) Finset.univ_nonempty

theorem rowSoftmax_pos {Q K : Type*} [Fintype K] [Nonempty K] (L : Q → K → ℝ) (i : Q) (j : K) :
    0 < rowSoftmax L i j :=
  div_pos (Real.exp_pos (L i j)) (rowSoftmax_denom_pos L i)

theorem rowSoftmax_sum_one {Q K : Type*} [Fintype K] [Nonempty K] (L : Q → K → ℝ) (i : Q) :
    ∑ j : K, rowSoftmax L i j = 1 := by
  unfold rowSoftmax
  rw [← Finset.sum_div]
  exact div_self (rowSoftmax_denom_pos L i).ne'

theorem log_rowSoftmax {Q K : Type*} [Fintype K] [Nonempty K] (L : Q → K → ℝ) (i : Q) (j : K) :
    Real.log (rowSoftmax L i j) = L i j - Real.log (∑ k : K, Real.exp (L i k)) := by
  unfold rowSoftmax
  rw [Real.log_div (Real.exp_pos _).ne' (rowSoftmax_denom_pos L i).ne', Real.log_exp]

theorem rowSoftmax_eq_iff {Q K : Type*} [Fintype K] [Nonempty K] (L L' : Q → K → ℝ) :
    rowSoftmax L = rowSoftmax L' ↔ ∃ r : Q → ℝ, ∀ i j, L' i j = L i j + r i := by
  constructor
  · intro heq
    refine ⟨fun i => Real.log (∑ k : K, Real.exp (L' i k)) - Real.log (∑ k : K, Real.exp (L i k)), ?_⟩
    intro i j
    have hij : rowSoftmax L i j = rowSoftmax L' i j := congrFun (congrFun heq i) j
    have hlog : Real.log (rowSoftmax L i j) = Real.log (rowSoftmax L' i j) := congrArg Real.log hij
    rw [log_rowSoftmax, log_rowSoftmax] at hlog
    linarith
  · rintro ⟨r, hr⟩
    funext i j
    unfold rowSoftmax
    simp_rw [hr, Real.exp_add, ← Finset.sum_mul]
    rw [mul_div_mul_right _ _ (Real.exp_pos (r i)).ne']

section SwitchedHankel

variable {K α E : Type} [Field K] [AddCommGroup E] [Module K E]

/-- Transition along a word in reading order. -/
def wordMap (T : α → E →ₗ[K] E) : List α → E →ₗ[K] E
  | [] => LinearMap.id
  | a :: w => (wordMap T w).comp (T a)

theorem wordMap_apply (T : α → E →ₗ[K] E) (w : List α) (x : E) :
    wordMap T w x = w.foldl (fun z a => T a z) x := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih => exact ih (T a x)

theorem wordMap_append (T : α → E →ₗ[K] E) (u v : List α) (x : E) :
    wordMap T (u ++ v) x = wordMap T v (wordMap T u x) := by
  simp only [wordMap_apply, List.foldl_append]

/-- Continuation response after reading a prefix. -/
def hankelRow (f : List α → K) (u : List α) (v : List α) : K := f (u ++ v)

/-- The full predictive Hankel row space spanned by all reachable prefixes. -/
def rowSpace (f : List α → K) : Submodule K (List α → K) :=
  Submodule.span K (Set.range (hankelRow f))

private def rowState (f : List α → K) (u : List α) : rowSpace f :=
  ⟨hankelRow f u, Submodule.subset_span ⟨u, rfl⟩⟩

private def wordShift (a : α) : (List α → K) →ₗ[K] (List α → K) :=
  LinearMap.pi fun v => LinearMap.proj (a :: v)

private theorem wordShift_row (f : List α → K) (a : α) (u : List α) :
    wordShift a (hankelRow f u) = hankelRow f (u ++ [a]) := by
  ext v
  change f (u ++ a :: v) = f ((u ++ [a]) ++ v)
  simp

private theorem wordShift_preserves (f : List α → K) (a : α) :
    rowSpace f ≤ (rowSpace f).comap (wordShift a) := by
  apply Submodule.span_le.mpr
  rintro _ ⟨u, rfl⟩
  change wordShift a (hankelRow f u) ∈ rowSpace f
  rw [wordShift_row]
  exact (rowState f _).property

private def rowStep (f : List α → K) (a : α) : rowSpace f →ₗ[K] rowSpace f :=
  (wordShift a).restrict (wordShift_preserves f a)

private theorem rowStep_state (f : List α → K) (a : α) (u : List α) :
    rowStep f a (rowState f u) = rowState f (u ++ [a]) :=
  Subtype.ext (wordShift_row f a u)

/-- A linear realization maps every reached state to the continuation row of its past word. -/
theorem rowSpace_le_observationRange (x : E) (T : α → E →ₗ[K] E) (o : E →ₗ[K] K)
    (f : List α → K) (h : ∀ w, o (wordMap T w x) = f w) :
    rowSpace f ≤ LinearMap.range (LinearMap.pi fun v => o.comp (wordMap T v)) := by
  apply Submodule.span_le.mpr
  rintro _ ⟨u, rfl⟩
  refine ⟨wordMap T u x, ?_⟩
  funext v
  exact (congrArg o (wordMap_append T u v x).symm).trans (h (u ++ v))

/-- Over any field and alphabet, a width-`n` switched linear realization exists exactly
when the continuation row space is finite-dimensional with dimension at most `n`. -/
theorem realizes_iff_hankel_finrank (f : List α → K) (n : ℕ) :
    (∃ (x : Fin n → K) (T : α → (Fin n → K) →ₗ[K] (Fin n → K))
        (o : (Fin n → K) →ₗ[K] K),
        ∀ w : List α, o (w.foldl (fun z a => T a z) x) = f w) ↔
      Module.Finite K (rowSpace f) ∧ Module.finrank K (rowSpace f) ≤ n := by
  constructor
  · rintro ⟨x, T, o, h⟩
    let obs := LinearMap.pi fun v => o.comp (wordMap T v)
    have hle : rowSpace f ≤ LinearMap.range obs :=
      rowSpace_le_observationRange x T o f (by simpa only [wordMap_apply] using h)
    letI := Submodule.finiteDimensional_of_le hle
    exact ⟨inferInstance, (Submodule.finrank_mono hle).trans
      (by simpa using LinearMap.finrank_range_le obs)⟩
  · rintro ⟨hfinite, hdim⟩
    letI := hfinite
    have hdim' : Module.finrank K (rowSpace f) ≤ Module.finrank K (Fin n → K) := by
      simpa using hdim
    obtain ⟨enc, hinj⟩ := finrank_le_iff_exists_linearMap.mp hdim'
    let dec := enc.leftInverse
    have retract (z : rowSpace f) : dec (enc z) = z :=
      LinearMap.leftInverse_apply_of_inj (LinearMap.ker_eq_bot.mpr hinj) z
    let T := fun a => (enc.comp (rowStep f a)).comp dec
    let o : (Fin n → K) →ₗ[K] K := ((LinearMap.proj []).comp (rowSpace f).subtype).comp dec
    have hword (w u : List α) :
        wordMap T w (enc (rowState f u)) = enc (rowState f (u ++ w)) := by
      induction w generalizing u with
      | nil => simp [wordMap]
      | cons a w ih =>
        change wordMap T w (enc (rowStep f a (dec (enc (rowState f u))))) = _
        rw [retract, rowStep_state, ih]
        simp
    refine ⟨enc (rowState f []), T, o, fun w => ?_⟩
    rw [← wordMap_apply, hword, List.nil_append]
    change (dec (enc (rowState f w))).val [] = f w
    rw [retract]
    simp [rowState, hankelRow]

/-- Coordinate space of a width-`r` linear machine. -/
abbrev LinearState (K : Type) (r : ℕ) := Fin r → K

/-- Exact output from the initial state after processing the whole word. -/
def hankelResponse {r : ℕ} (x : LinearState K r) (T : α → LinearState K r →ₗ[K] LinearState K r)
    (o : LinearState K r →ₗ[K] K) (w : List α) : K :=
  o (wordMap T w x)

/-- Finite Hankel block with rows indexed by suffixes and columns indexed by prefixes. -/
def hankelBlock {r : ℕ} (f : List α → K) (p s : Fin r → List α) : Matrix (Fin r) (Fin r) K :=
  Matrix.of fun i j => f (p j ++ s i)

private def hankelObserve {n r : ℕ} (T : α → LinearState K n →ₗ[K] LinearState K n)
    (o : LinearState K n →ₗ[K] K) (s : Fin r → List α) : LinearState K n →ₗ[K] LinearState K r :=
  LinearMap.pi fun i => o.comp (wordMap T (s i))

private theorem hankelObserve_column {n r : ℕ} (x : LinearState K n)
    (T : α → LinearState K n →ₗ[K] LinearState K n) (o : LinearState K n →ₗ[K] K)
    (p s : Fin r → List α) (j : Fin r) :
    hankelObserve T o s (wordMap T (p j) x) = (hankelBlock (hankelResponse x T o) p s).col j := by
  funext i
  exact congrArg o (wordMap_append T (p j) (s i) x).symm

/-- An invertible finite response minor certifies a minimum hidden dimension for
every linear realization of its entries, including machines with redundant states. -/
theorem width_ge_of_invertible_block {n r : ℕ} (x : LinearState K n)
    (T : α → LinearState K n →ₗ[K] LinearState K n) (o : LinearState K n →ₗ[K] K)
    (p s : Fin r → List α) (hd : (hankelBlock (hankelResponse x T o) p s).det ≠ 0) : r ≤ n := by
  have hstates : LinearIndependent K (fun i => wordMap T (p i) x) := by
    apply LinearIndependent.of_comp (hankelObserve T o s)
    simpa only [Function.comp_def, hankelObserve_column] using
      Matrix.linearIndependent_cols_of_det_ne_zero hd
  simpa [LinearState] using hstates.fintype_card_le_finrank

end SwitchedHankel
end SharedFoundations

/-! ## Part II — Uniform-Attention Hankel Rank & Shifted Hilbert Nonsingularity -/

section UniformAttentionHankel

/-- A real scalar attention head with equal logits and a single nonzero value. -/
def needleOutput (β : ℝ) (k : ℕ) : ℝ :=
  ∑ j : Fin (k + 1), softmax β (fun _ => 0) j * (if j = 0 then 1 else 0)

theorem needleOutput_eq (β : ℝ) (k : ℕ) : needleOutput β k = 1 / ((k : ℝ) + 1) := by
  simp [needleOutput, softmax, mul_ite]

/-- A shifted Hilbert matrix, in suffix-by-prefix order. -/
def hilbert (r : ℕ) (a : ℝ) : Matrix (Fin r) (Fin r) ℝ :=
  Matrix.of fun i j => 1 / ((i.val : ℝ) + (a + (j.val : ℝ)))

private def clearedTerm {r : ℕ} (a : ℝ) (c : Fin r → ℝ) (j : Fin r) : ℝ[X] :=
  Polynomial.C (c j) * ∏ k ∈ Finset.univ.erase j, (Polynomial.X + Polynomial.C (a + (k.val : ℝ)))

private theorem clearedTerm_eval {r : ℕ} (a : ℝ) (c : Fin r → ℝ) (j : Fin r) (t : ℝ) :
    (clearedTerm a c j).eval t = c j * ∏ k ∈ Finset.univ.erase j, (t + (a + (k.val : ℝ))) := by
  simp [clearedTerm, Polynomial.eval_prod]

private theorem clearedTerm_natDegree {r : ℕ} (a : ℝ) (c : Fin (r + 1) → ℝ) (j : Fin (r + 1)) :
    (clearedTerm a c j).natDegree ≤ r := by
  apply (Polynomial.natDegree_C_mul_le ..).trans
  apply (Polynomial.natDegree_prod_le ..).trans
  calc
    _ ≤ ∑ _k ∈ Finset.univ.erase j, 1 :=
      Finset.sum_le_sum fun k _ => (Polynomial.natDegree_add_le ..).trans (by simp)
    _ = r := by simp

/-- Multiplying a vanishing linear combination of reciprocal columns by their common
denominator gives a polynomial of degree less than the number of sample points.
Evaluation at the opposite poles then isolates each coefficient. -/
theorem hilbert_det_ne_zero (r : ℕ) (a : ℝ) (ha : 0 < a) : (hilbert r a).det ≠ 0 := by
  cases r with
  | zero => simp
  | succ r =>
    apply isUnit_iff_ne_zero.mp
    apply (Matrix.isUnit_iff_isUnit_det _).mp
    apply Matrix.linearIndependent_cols_iff_isUnit.mp
    apply Matrix.mulVec_injective_iff.mp
    change Function.Injective (hilbert (r + 1) a).mulVecLin
    apply LinearMap.ker_eq_bot.mp
    rw [Matrix.ker_mulVecLin_eq_bot_iff]
    intro c hzero
    let P := ∑ j, clearedTerm a c j
    have hdeg : P.natDegree ≤ r :=
      Polynomial.natDegree_sum_le_of_forall_le _ _ (fun j _ => clearedTerm_natDegree a c j)
    have hev (i : Fin (r + 1)) : P.eval (i.val : ℝ) = 0 := by
      let d (j : Fin (r + 1)) := (i.val : ℝ) + (a + (j.val : ℝ))
      have hd (j : Fin (r + 1)) : d j ≠ 0 := by dsimp [d]; positivity
      have hsum : ∑ j, (1 / d j) * c j = 0 := congrFun hzero i
      change (∑ j, clearedTerm a c j).eval (i.val : ℝ) = 0
      rw [Polynomial.eval_finsetSum]
      calc
        _ = ∑ j, ((1 / d j) * c j) * ∏ k, d k := by
          apply Finset.sum_congr rfl
          intro j _
          rw [clearedTerm_eval, ← Finset.mul_prod_erase Finset.univ d (Finset.mem_univ j)]
          change c j * (∏ k ∈ Finset.univ.erase j, d k) = (1 / d j * c j) * (d j * _)
          field_simp [hd j]
        _ = 0 := by rw [← Finset.sum_mul, hsum, zero_mul]
    have hp : P = 0 := Polynomial.eq_zero_of_natDegree_lt_card_of_eval_eq_zero P
      (f := fun i : Fin (r + 1) => (i.val : ℝ))
      (fun _ _ h => Fin.ext (Nat.cast_injective h)) hev (by simpa using hdeg)
    funext j
    let pole := -(a + (j.val : ℝ))
    have hpol : P.eval pole = 0 := by rw [hp, Polynomial.eval_zero]
    change (∑ k, clearedTerm a c k).eval pole = 0 at hpol
    rw [Polynomial.eval_finsetSum, Finset.sum_eq_single j] at hpol
    · rw [clearedTerm_eval] at hpol
      apply (mul_eq_zero.mp hpol).resolve_right
      apply Finset.prod_ne_zero_iff.mpr
      intro k hk he
      have hne := (Finset.mem_erase.mp hk).1
      apply hne
      apply Fin.ext
      apply Nat.cast_injective (R := ℝ)
      dsimp [pole] at he
      linarith
    · intro k _ hkj
      rw [clearedTerm_eval]
      have hj : j ∈ Finset.univ.erase k := Finset.mem_erase.mpr ⟨Ne.symm hkj, Finset.mem_univ _⟩
      rw [Finset.prod_eq_zero hj (by dsimp [pole]; ring), mul_zero]
    · simp

private theorem unary_word_power {n : ℕ} (A : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ))
    (x : Fin n → ℝ) (k : ℕ) : wordMap (fun _ : Unit => A) (List.replicate k ()) x = (A ^ k) x := by
  induction k generalizing x with
  | zero => rfl
  | succ k ih =>
    rw [List.replicate_succ, pow_succ, Module.End.mul_apply]
    exact ih (A x)

/-- Matching the uniform head through `2r - 2` zero-value tokens already requires
at least `r` state coordinates for any exact time-invariant linear update and linear readout. -/
theorem width_ge_of_needle_prefix {n r : ℕ} (x : Fin n → ℝ)
    (A : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ) (β : ℝ)
    (h : ∀ k ≤ 2 * r - 2, o ((A ^ k) x) = needleOutput β k) : r ≤ n := by
  let p (i : Fin r) := List.replicate i.val ()
  apply width_ge_of_invertible_block x (fun _ : Unit => A) o p p
  have he : hankelBlock (hankelResponse x (fun _ : Unit => A) o) p p = hilbert r 1 := by
    ext i j
    change o (wordMap (fun _ : Unit => A) (List.replicate j.val () ++ List.replicate i.val ()) x) =
      1 / ((i.val : ℝ) + (1 + (j.val : ℝ)))
    rw [← List.replicate_add, unary_word_power, h _ (by have := i.isLt; have := j.isLt; omega),
      needleOutput_eq]
    push_cast
    ring
  rw [he]
  exact hilbert_det_ne_zero r 1 zero_lt_one

/-- With arbitrary context length, every fixed linear width misses some exact output. -/
theorem no_fixed_width_needle_realization {n : ℕ} (x : Fin n → ℝ)
    (A : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ) (β : ℝ) :
    ∃ k ≤ 2 * n, o ((A ^ k) x) ≠ needleOutput β k := by
  by_contra! hall
  have hbad := width_ge_of_needle_prefix (r := n + 1) x A o β (by simpa [Nat.mul_add] using hall)
  omega

private def window {n : ℕ} (f : ℕ → ℝ) (k : ℕ) (i : Fin n) : ℝ := f (k + i.val)

/-- Finite partial realization. Independent windows of length `r` determine a linear
shift fitting the first `2r` samples. This argument applies to any scalar sequence with
an invertible leading Hankel block. -/
theorem realizes_two_windows (r : ℕ) (hr : 0 < r) (f : ℕ → ℝ)
    (hi : LinearIndependent ℝ (fun j : Fin r => window (n := r) f j.val)) :
    ∃ (x : Fin r → ℝ) (A : (Fin r → ℝ) →ₗ[ℝ] (Fin r → ℝ)) (o : (Fin r → ℝ) →ₗ[ℝ] ℝ),
      ∀ k < 2 * r, o ((A ^ k) x) = f k := by
  let b := basisOfLinearIndependentOfCardEqFinrank' _ hi (by simp)
  have hb (i : Fin r) : b i = window f i.val := by
    exact congrFun (coe_basisOfLinearIndependentOfCardEqFinrank' _ hi (by simp)) i
  let A : (Fin r → ℝ) →ₗ[ℝ] (Fin r → ℝ) := b.constr ℝ (fun i => window f (i.val + 1))
  have hA (i : Fin r) : A (window f i.val) = window f (i.val + 1) := by
    rw [← hb]
    exact b.constr_basis ..
  have hstate (k : ℕ) (hk : k ≤ r) : (A ^ k) (window f 0) = window f k := by
    induction k with
    | zero => rfl
    | succ k ih =>
      rw [pow_succ', Module.End.mul_apply, ih (by omega)]
      exact hA ⟨k, by omega⟩
  have hshift (i j : Fin r) (hij : i.val + 1 = j.val) (v : Fin r → ℝ) : A v i = v j := by
    suffices (LinearMap.proj i).comp A = LinearMap.proj j from LinearMap.congr_fun this v
    apply b.ext
    intro t
    change A (b t) i = b t j
    rw [hb, hA]
    simp only [window]
    congr 1
    omega
  have hread (k : ℕ) (i : Fin r) (hk : i.val + k < r) (v : Fin r → ℝ) :
      (A ^ k) v i = v ⟨i.val + k, hk⟩ := by
    induction k generalizing i with
    | zero => rfl
    | succ k ih =>
      rw [pow_succ', Module.End.mul_apply, hshift i ⟨i.val + 1, by omega⟩ rfl,
        ih _ (by dsimp; omega)]
      congr 1
      apply Fin.ext
      dsimp
      omega
  let first : Fin r := ⟨0, hr⟩
  refine ⟨window f 0, A, LinearMap.proj first, fun k hk => ?_⟩
  change (A ^ k) (window f 0) first = f k
  by_cases hkr : k ≤ r
  · simp [hstate k hkr, window, first]
  · obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le (show r ≤ k by omega)
    rw [add_comm r d, pow_add, Module.End.mul_apply, hstate r le_rfl, hread d first
      (by dsimp [first]; omega)]
    simp [window, first, Nat.add_comm]

/-- A width-`r` linear machine matches the first `2r` outputs. Combined with the lower
bound this gives the exact minimum at either endpoint `2r - 1` or `2r` samples. -/
theorem width_r_matches_two_r_outputs (r : ℕ) (hr : 0 < r) (β : ℝ) :
    ∃ (x : Fin r → ℝ) (A : (Fin r → ℝ) →ₗ[ℝ] (Fin r → ℝ)) (o : (Fin r → ℝ) →ₗ[ℝ] ℝ),
      ∀ k < 2 * r, o ((A ^ k) x) = needleOutput β k := by
  apply realizes_two_windows r hr
  have hcol := Matrix.linearIndependent_cols_of_det_ne_zero (hilbert_det_ne_zero r 1 zero_lt_one)
  have heq : (fun j : Fin r => window (n := r) (needleOutput β) j.val) = (hilbert r 1).col := by
    funext j i
    change needleOutput β (j.val + i.val) = 1 / ((i.val : ℝ) + (1 + (j.val : ℝ)))
    rw [needleOutput_eq]
    push_cast
    ring
  rw [heq]
  exact hcol

/-- Widths of exact linear realizations through the first `L` context lengths. -/
def LinearNeedleFits (L n : ℕ) (β : ℝ) : Prop :=
  ∃ (x : Fin n → ℝ) (A : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ),
    ∀ k < L, o ((A ^ k) x) = needleOutput β k

/-- The least width on every nonempty initial segment is the ceiling of half the
number of observed context lengths. -/
theorem least_width (L : ℕ) (hL : 0 < L) (β : ℝ) :
    IsLeast {n | LinearNeedleFits L n β} ((L + 1) / 2) := by
  let r := (L + 1) / 2
  have hr : 0 < r := by dsimp [r]; omega
  constructor
  · obtain ⟨x, A, o, h⟩ := width_r_matches_two_r_outputs r hr β
    exact ⟨x, A, o, fun k hk => h k (by dsimp [r]; omega)⟩
  · rintro n ⟨x, A, o, h⟩
    apply width_ge_of_needle_prefix x A o β
    intro k hk
    exact h k (by omega)

/-- The span of the head's exact continuation rows on unary words has infinite dimension. -/
theorem infinite_hankel_row_space (β : ℝ) :
    ¬Module.Finite ℝ (rowSpace (fun w : List Unit => needleOutput β w.length)) := by
  let f := fun w : List Unit => needleOutput β w.length
  intro hf
  let n := Module.finrank ℝ (rowSpace f)
  obtain ⟨x, T, o, h⟩ := (realizes_iff_hankel_finrank f n).mpr ⟨hf, le_rfl⟩
  let A := T ()
  have hc : T = fun _ => A := by funext a; cases a; rfl
  obtain ⟨k, _, hmiss⟩ := no_fixed_width_needle_realization x A o β
  apply hmiss
  have hw := h (List.replicate k ())
  rw [← wordMap_apply, hc, unary_word_power] at hw
  simpa [f] using hw

end UniformAttentionHankel

/-! ## Part III — Finite-State Uniform Attention Floors & Saturating Needle Budget -/

section FiniteStateUniformAttention

variable {S : Type*} [Fintype S]

/-- The scalar attention output on binary values with equal logits. -/
def mean (w : List Bool) : ℝ := (w.count true : ℝ) / w.length

/-- Adversarial binary word consisting of `i` zeros followed by `t` ones. -/
def block (i t : ℕ) : List Bool := List.replicate i false ++ List.replicate t true

private theorem block_mean (i t : ℕ) : mean (block i t) = (t : ℝ) / (i + t) := by
  simp [block, mean, List.count_replicate]

private theorem block_nonempty (i t : ℕ) (ht : 0 < t) : block i t ≠ [] := by
  intro h
  have hl := congrArg List.length h
  simp [block] at hl
  omega

omit [Fintype S] in
private theorem fold_zeros (step : S → Bool → S) (s : S) (i : ℕ) :
    (List.replicate i false).foldl step s = (fun x => step x false)^[i] s := by
  induction i generalizing s with
  | zero => rfl
  | succ i ih => simpa [List.replicate_succ, Function.iterate_succ_apply] using ih (step s false)

/-- On the unary orbit a nonempty loop begins before the `|S|`-th transition. -/
private theorem cycle (f : S → S) (s : S) :
    ∃ i d : ℕ, 0 < d ∧ i + d ≤ Fintype.card S ∧ ∀ k : ℕ, f^[i + k * d] s = f^[i] s := by
  obtain ⟨a, b, hab, he⟩ := Fintype.exists_ne_map_eq_of_card_lt
    (fun i : Fin (Fintype.card S + 1) => f^[i.val] s) (by simp)
  have ordered : ∃ i j : Fin (Fintype.card S + 1), i < j ∧ f^[i.val] s = f^[j.val] s := by
    rcases lt_or_gt_of_ne hab with h | h
    · exact ⟨a, b, h, he⟩
    · exact ⟨b, a, h, he.symm⟩
  obtain ⟨i, j, hij, heq⟩ := ordered
  let d := j.val - i.val
  have hgap : i.val + d = j.val := by dsimp [d]; omega
  have hloop : f^[d] (f^[i.val] s) = f^[i.val] s := by
    rw [← Function.iterate_add_apply, Nat.add_comm, hgap, ← heq]
  refine ⟨i.val, d, by dsimp [d]; omega, by omega, fun k => ?_⟩
  induction k with
  | zero => simp
  | succ k ih =>
    rw [show i.val + (k + 1) * d = d + (i.val + k * d) by ring,
      Function.iterate_add_apply, ih, hloop]

/-- At horizon `|S| (L² + L + 2)`, `|S|` states force this explicit additive error. -/
theorem finite_horizon_floor (step : S → Bool → S) (s₀ : S) (readout : S → ℝ)
    (L : ℕ) (hL : 1 ≤ L) {δ : ℝ}
    (good : ∀ w : List Bool, w ≠ [] → w.length ≤ Fintype.card S * (L ^ 2 + L + 2) →
      |readout (w.foldl step s₀) - mean w| ≤ δ) :
    ((L : ℝ) - 1) / (2 * (L + 1)) ≤ δ := by
  let m := Fintype.card S
  letI : Nonempty S := ⟨s₀⟩
  have hm : 0 < m := Fintype.card_pos
  let f := fun x => step x false
  obtain ⟨i, d, hd, hsmall, rep⟩ := cycle f s₀
  change i + d ≤ m at hsmall
  let target := L ^ 2 * m
  let k := target / d + 1
  let N := i + k * d
  let T := L * m
  have hround : target < k * d := by
    dsimp [k]; rw [Nat.mul_comm]; exact Nat.lt_mul_div_succ _ hd
  have hupper : k * d ≤ target + d := by
    dsimp [k]; rw [Nat.add_mul, one_mul]; exact Nat.add_le_add_right (Nat.div_mul_le_self _ _) _
  have ht : 0 < T := Nat.mul_pos (by omega) hm
  have horizon : N + T ≤ m * (L ^ 2 + L + 2) := by
    dsimp [N, T]
    calc i + k * d + L * m ≤ i + (target + d) + L * m := by omega
         _ ≤ m * (L ^ 2 + L + 2) := by dsimp [target]; nlinarith
  have ihor : i + T ≤ m * (L ^ 2 + L + 2) := by dsimp [N] at horizon; omega
  have hit : (block i T).foldl step s₀ = (block N T).foldl step s₀ := by
    simp only [block, List.foldl_append, fold_zeros]
    rw [show (fun x => step x false)^[N] s₀ = (fun x => step x false)^[i] s₀ from rep k]
  have small := good _ (block_nonempty i T ht) (by simpa [block, m] using ihor)
  have large := good _ (block_nonempty N T ht) (by simpa [block, m] using horizon)
  rw [hit, block_mean] at small
  rw [block_mean] at large
  have htR : (0 : ℝ) < T := by exact_mod_cast ht
  have realL : (1 : ℝ) ≤ L := by exact_mod_cast hL
  have hl : (L : ℝ) * i ≤ T := by exact_mod_cast (Nat.mul_le_mul_left L (show i ≤ m by omega))
  have hn : (T : ℝ) * L ≤ N := by
    exact_mod_cast (show T * L ≤ N by dsimp [T, N, target] at *; nlinarith)
  have high : (L : ℝ) / (L + 1) ≤ T / ((i : ℝ) + T) :=
    (div_le_div_iff₀ (by positivity) (by positivity)).mpr (by linarith)
  have low : (T : ℝ) / ((N : ℝ) + T) ≤ 1 / (L + 1) :=
    (div_le_div_iff₀ (by positivity) (by positivity)).mpr (by linarith)
  have hsep : (L : ℝ) / (L + 1) - 1 / (L + 1) ≤ 2 * δ := by
    linarith [(abs_le.mp small).1, (abs_le.mp large).2]
  rw [← sub_div] at hsep
  calc ((L : ℝ) - 1) / (2 * (L + 1)) = ((L : ℝ) - 1) / (L + 1) / 2 := by
        rw [div_div, mul_comm (2 : ℝ)]
       _ ≤ δ := by linarith

private theorem half_of_bounds {δ : ℝ} (h : ∀ L : ℕ, 1 ≤ L → ((L : ℝ) - 1) / (2 * (L + 1)) ≤ δ) :
    1 / 2 ≤ δ := by
  by_contra! bad
  have hpos : 0 < 1 - 2 * δ := by linarith
  obtain ⟨l, hl⟩ := exists_nat_gt ((1 + 2 * δ) / (1 - 2 * δ))
  have hl' : (1 + 2 * δ) < ((l + 1 : ℕ) : ℝ) * (1 - 2 * δ) :=
    (div_lt_iff₀ hpos).mp (by push_cast; linarith)
  have hb := (div_le_iff₀ (by positivity : (0 : ℝ) < 2 * (((l + 1 : ℕ) : ℝ) + 1))).mp
    (h (l + 1) (by omega))
  linarith

theorem deterministic_half_floor (step : S → Bool → S) (s₀ : S) (r : S → ℝ) {δ : ℝ}
    (good : ∀ w : List Bool, w ≠ [] → |r (w.foldl step s₀) - mean w| ≤ δ) : 1 / 2 ≤ δ :=
  half_of_bounds fun L hL => finite_horizon_floor step s₀ r L hL (fun w hw _ => good w hw)

/-- The constant half output attains the all-word bound, even on a one-state machine. -/
theorem constant_half (w : List Bool) : |1 / 2 - mean w| ≤ (1 / 2 : ℝ) := by
  have hnon : 0 ≤ mean w := by dsimp [mean]; positivity
  have hle : mean w ≤ 1 := by
    by_cases hw : w.length = 0
    · simp [mean, hw]
    · apply (div_le_one (by exact_mod_cast Nat.pos_of_ne_zero hw)).mpr
      exact_mod_cast (List.count_le_length (a := true) (l := w))
  exact abs_le.mpr ⟨by linarith, by linarith⟩

/-- On the unary slice after the initial one, even arbitrary deterministic transitions
and real outputs have error at least the midpoint of the strongest unavoidable tail. -/
theorem needle_floor (z : S → S) (s₀ : S) (r : S → ℝ) {ε : ℝ}
    (good : ∀ k : ℕ, |r (z^[k] s₀) - 1 / ((k : ℝ) + 1)| ≤ ε) :
    1 / (2 * (Fintype.card S : ℝ)) ≤ ε := by
  obtain ⟨i, d, hd, hsmall, hrepeat⟩ := cycle z s₀
  have hread : r (z^[i] s₀) ≤ ε := by
    by_contra! h
    let v := r (z^[i] s₀) - ε
    have hv : 0 < v := by dsimp [v]; linarith
    obtain ⟨k, hk⟩ := exists_nat_gt (1 / v)
    have hk' : 1 < (k : ℝ) * v := (div_lt_iff₀ hv).mp hk
    have hbig : (k : ℝ) ≤ ((i + k * d : ℕ) : ℝ) + 1 := by
      exact_mod_cast (show k ≤ i + k * d + 1 by
        have := Nat.mul_le_mul_left k (show 1 ≤ d by omega)
        simpa using (by omega : k ≤ i + k * d + 1))
    have hlt : 1 / (((i + k * d : ℕ) : ℝ) + 1) < v := (div_lt_iff₀ (by positivity)).mpr
      (by nlinarith [mul_le_mul_of_nonneg_right hbig hv.le])
    have hh := (abs_le.mp (good (i + k * d))).2
    rw [hrepeat k] at hh
    dsimp [v] at hlt
    linarith
  have hi : (i : ℝ) + 1 ≤ (Fintype.card S : ℝ) := by
    exact_mod_cast (show i + 1 ≤ Fintype.card S by omega)
  have hrec := one_div_le_one_div_of_le (by positivity : (0 : ℝ) < (i : ℝ) + 1) hi
  have hh := (abs_le.mp (good i)).1
  calc 1 / (2 * (Fintype.card S : ℝ)) = (1 / (Fintype.card S : ℝ)) / 2 := by
        rw [div_div, mul_comm (2 : ℝ)]
       _ ≤ ε := by linarith

/-- The saturating counter uses exactly `m + 1` possible states, starting after the needle. -/
def saturate (m : ℕ) (i : Fin (m + 1)) : Fin (m + 1) :=
  ⟨min (i.val + 1) m, by omega⟩

/-- Optimal readout for the `(m + 1)`-state saturating needle counter. -/
def needleReadout (m : ℕ) (i : Fin (m + 1)) : ℝ :=
  if i.val = m then 1 / (2 * ((m : ℝ) + 1)) else 1 / ((i.val : ℝ) + 1)

theorem saturating_needle (m k : ℕ) :
    |needleReadout m ((saturate m)^[k] 0) - 1 / ((k : ℝ) + 1)| ≤ 1 / (2 * ((m : ℝ) + 1)) := by
  have hval (j : ℕ) : (((saturate m)^[j] 0).val) = min j m := by
    induction j with
    | zero => simp
    | succ j ih => rw [Function.iterate_succ_apply']; change min (_ + 1) m = _; rw [ih]; omega
  rw [needleReadout, hval]
  by_cases hk : k < m
  · rw [min_eq_left hk.le, if_neg hk.ne, sub_self, abs_zero]
    positivity
  · have hmk : m ≤ k := by omega
    rw [min_eq_right hmk, if_pos rfl]
    have hpos : (0 : ℝ) < m + 1 := by positivity
    have hlt : (m : ℝ) + 1 ≤ (k : ℝ) + 1 := by exact_mod_cast Nat.succ_le_succ hmk
    have he := one_div_le_one_div_of_le hpos hlt
    have hid : 1 / (2 * ((m : ℝ) + 1)) = (1 / ((m : ℝ) + 1)) / 2 := by
      rw [div_div, mul_comm (2 : ℝ)]
    rw [hid]
    exact abs_le.mpr ⟨by linarith, by have := (show (0 : ℝ) ≤ 1 / (k + 1) by positivity); linarith⟩

/-- Equal-logit attention applied to the actual values of every token. -/
def uniformRead (β : ℝ) (w : List Bool) : ℝ :=
  ∑ i : Fin w.length, softmax β (fun _ => 0) i * (if w[i.val] then 1 else 0)

theorem uniformRead_eq_mean (β : ℝ) (w : List Bool) : uniformRead β w = mean w := by
  have count (v : List Bool) :
      (∑ i : Fin v.length, (if v[i.val] then 1 else 0 : ℝ)) = v.count true := by
    induction v with
    | nil => simp
    | cons a v ih =>
      simp only [List.length_cons]
      rw [Fin.sum_univ_succ]
      cases a
      · simp; exact ih
      · simp; exact (congrArg (1 + ·) ih).trans (add_comm _ _)
  simp only [uniformRead, softmax, mul_zero, Real.exp_zero, Finset.sum_const, Finset.card_univ,
    Fintype.card_fin, nsmul_eq_mul, mul_one, ← Finset.mul_sum, count, mean]
  ring

private def probability {s : ℕ} (v : Fin s → ℝ) : Prop := (∀ i, 0 ≤ v i) ∧ ∑ i, v i = 1

private theorem step_prob {s : ℕ} (P : Matrix (Fin s) (Fin s) ℝ) (hP : ∀ i, probability (P i))
    (v : Fin s → ℝ) (hv : probability v) : probability (Matrix.vecMul v P) := by
  constructor
  · intro j
    change 0 ≤ ∑ i, v i * P i j
    exact Finset.sum_nonneg fun i _ => mul_nonneg (hv.1 i) ((hP i).1 j)
  · change (∑ j, ∑ i, v i * P i j) = 1
    rw [Finset.sum_comm]
    simp only [← Finset.mul_sum, (fun i => (hP i).2), mul_one, hv.2]

private theorem prob_norm {s : ℕ} {v : Fin s → ℝ} (hv : probability v) : ‖v‖ ≤ 1 := by
  apply (pi_norm_le_iff_of_nonneg zero_le_one).mpr
  intro i
  rw [Real.norm_eq_abs, abs_of_nonneg (hv.1 i), ← hv.2]
  exact Finset.single_le_sum (fun i _ => hv.1 i) (Finset.mem_univ _)

private theorem future_norm {s : ℕ} (P : Matrix (Fin s) (Fin s) ℝ) (hP : ∀ i, probability (P i))
    (r : Fin s → ℝ) : ‖Matrix.mulVec P r‖ ≤ ‖r‖ := by
  apply (pi_norm_le_iff_of_nonneg (norm_nonneg _)).mpr
  intro i
  change |∑ j, P i j * r j| ≤ ‖r‖
  calc
    _ ≤ ∑ j, |P i j * r j| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ j, P i j * ‖r‖ := by
      apply Finset.sum_le_sum
      intro j _
      rw [abs_mul, abs_of_nonneg ((hP i).1 j)]
      exact mul_le_mul_of_nonneg_left (norm_le_pi_norm r j) ((hP i).1 j)
    _ = ‖r‖ := by rw [← Finset.sum_mul, (hP i).2, one_mul]

private theorem dot_bound {s : ℕ} (u v g : Fin s → ℝ) :
    |dotProduct u g - dotProduct v g| ≤ (s : ℝ) * ‖g‖ * ‖u - v‖ := by
  rw [← sub_dotProduct]
  apply (Finset.abs_sum_le_sum_abs _ _).trans
  calc (∑ i, |(u - v) i * g i|) ≤ ∑ _ : Fin s, ‖u - v‖ * ‖g‖ := by
         apply Finset.sum_le_sum
         intro i _
         rw [abs_mul]
         exact mul_le_mul (norm_le_pi_norm (u - v) i) (norm_le_pi_norm g i)
           (abs_nonneg _) (norm_nonneg _)
       _ = _ := by simp [nsmul_eq_mul]; ring

/-- For each deterministic input word, a fixed row-stochastic kernel transports state mass,
and the output is the expectation of an arbitrary fixed real value of the final state. -/
theorem stochastic_half_floor {s : ℕ} (P : Bool → Matrix (Fin s) (Fin s) ℝ)
    (hP : ∀ b i, (∀ j, 0 ≤ P b i j) ∧ ∑ j, P b i j = 1)
    (v r : Fin s → ℝ) (hv : (∀ i, 0 ≤ v i) ∧ ∑ i, v i = 1) {δ : ℝ}
    (good : ∀ w : List Bool, w ≠ [] →
      |dotProduct (w.foldl (fun q b => Matrix.vecMul q (P b)) v) r - mean w| ≤ δ) :
    1 / 2 ≤ δ := by
  let step := fun (q : Fin s → ℝ) (b : Bool) => Matrix.vecMul q (P b)
  let pref (i : ℕ) := (List.replicate i false).foldl step v
  have pprob (w : List Bool) (v₀ : Fin s → ℝ) (hv₀ : probability v₀) :
      probability (w.foldl step v₀) := by
    induction w generalizing v₀ with
    | nil => exact hv₀
    | cons x xs ih => exact ih _ (step_prob _ (hP x) _ hv₀)
  have hbounded (i : ℕ) : pref i ∈ Metric.closedBall (0 : Fin s → ℝ) 1 := by
    rw [Metric.mem_closedBall, dist_zero_right]
    exact prob_norm (pprob _ v hv)
  obtain ⟨a, _, φ, hφ, hconv⟩ := (isCompact_closedBall (0 : Fin s → ℝ) 1).tendsto_subseq hbounded
  let future (k : ℕ) := ((P true).mulVec)^[k] r
  have rnorm (k : ℕ) : ‖future k‖ ≤ ‖r‖ := by
    induction k with
    | zero => exact le_rfl
    | succ k ih =>
      change ‖((P true).mulVec)^[k + 1] r‖ ≤ _
      rw [Function.iterate_succ_apply']
      exact (future_norm _ (hP true) _).trans ih
  have reply (q : Fin s → ℝ) (t : ℕ) :
      dotProduct ((List.replicate t true).foldl step q) r = dotProduct q (future t) := by
    induction t generalizing q with
    | zero => rfl
    | succ t ih =>
      rw [List.replicate_succ, List.foldl_cons, ih]
      change dotProduct (Matrix.vecMul q (P true)) _ = _
      rw [← Matrix.dotProduct_mulVec]
      congr 1
      exact (Function.iterate_succ_apply' _ t r).symm
  let B := (s : ℝ) * ‖r‖
  have hB : 0 ≤ B := by dsimp [B]; positivity
  apply half_of_bounds
  intro L hL
  by_contra! hbad
  let G := ((L : ℝ) - 1) / (L + 1) - 2 * δ
  have hG : 0 < G := by
    dsimp [G]
    rw [show (2 : ℝ) * ((L : ℝ) + 1) = ((L : ℝ) + 1) * 2 by ring, ← div_div] at hbad
    linarith
  let η := G / (3 * (B + 1))
  have hη : 0 < η := by dsimp [η]; positivity
  obtain ⟨K, hK⟩ := (Metric.tendsto_atTop.mp hconv) η hη
  let i := φ K
  let m := i + 1
  let T := L * m
  let J := max K (L ^ 2 * m)
  let N := φ J
  have ht : 0 < T := by dsimp [T, m]; positivity
  have hN : L ^ 2 * m ≤ N := (le_max_right _ _).trans (hφ.id_le J)
  have hdist : ‖pref i - pref N‖ < 2 * η := by
    rw [← dist_eq_norm]
    have hi := hK K le_rfl
    have hj := hK J (le_max_left _ _)
    change dist (pref i) a < η at hi
    change dist (pref N) a < η at hj
    linarith [dist_triangle_right (pref i) (pref N) a]
  have htR : (0 : ℝ) < T := by exact_mod_cast ht
  have hl : (L : ℝ) * i ≤ T := by exact_mod_cast (Nat.mul_le_mul_left L (Nat.le_succ i))
  have hn : (T : ℝ) * L ≤ N := by exact_mod_cast (show T * L ≤ N by dsimp [T]; nlinarith)
  have high : (L : ℝ) / (L + 1) ≤ T / ((i : ℝ) + T) :=
    (div_le_div_iff₀ (by positivity) (by positivity)).mpr (by linarith)
  have low : (T : ℝ) / ((N : ℝ) + T) ≤ 1 / (L + 1) :=
    (div_le_div_iff₀ (by positivity) (by positivity)).mpr (by linarith)
  have read (j : ℕ) : |dotProduct (pref j) (future T) - (T : ℝ) / ((j : ℝ) + T)| ≤ δ := by
    have g := good _ (block_nonempty j T ht)
    rw [block_mean, block, List.foldl_append] at g
    simpa only [← reply, step, pref] using g
  have close := (dot_bound (pref i) (pref N) (future T)).trans
    (mul_le_mul (mul_le_mul_of_nonneg_left (rnorm T) (Nat.cast_nonneg _)) hdist.le
      (norm_nonneg _) hB)
  have hgap : G ≤ B * (2 * η) := by
    dsimp only [G]
    rw [sub_div]
    linarith [(abs_le.mp (read i)).1, (abs_le.mp (read N)).2, (abs_le.mp close).2]
  have hηeq : η * (3 * (B + 1)) = G := (div_mul_cancel₀ _ (by positivity))
  nlinarith [mul_nonneg hB hη.le]

/-- Any smaller error on all words up to `H` forces `H < |S| (L² + L + 2)`. -/
theorem horizon_requires_states (step : S → Bool → S) (s₀ : S) (r : S → ℝ)
    (L H : ℕ) (hL : 1 ≤ L) {δ : ℝ} (hδ : δ < ((L : ℝ) - 1) / (2 * (L + 1)))
    (good : ∀ w : List Bool, w ≠ [] → w.length ≤ H → |r (w.foldl step s₀) - mean w| ≤ δ) :
    H < Fintype.card S * (L ^ 2 + L + 2) := by
  by_contra! h
  exact (not_le_of_gt hδ) (finite_horizon_floor step s₀ r L hL
    (fun w hw hlen => good w hw (hlen.trans h)))

/-- With exactly `m + 1` states the reciprocal needle has minimum possible error `1 / (2(m+1))`. -/
theorem needle_budget_iff (m : ℕ) (ε : ℝ) :
    (∃ (z : Fin (m + 1) → Fin (m + 1)) (s₀ : Fin (m + 1)) (r : Fin (m + 1) → ℝ),
      ∀ k : ℕ, |r (z^[k] s₀) - 1 / ((k : ℝ) + 1)| ≤ ε) ↔ 1 / (2 * ((m : ℝ) + 1)) ≤ ε := by
  constructor
  · rintro ⟨z, s₀, r, h⟩
    simpa using needle_floor z s₀ r h
  · intro h
    exact ⟨saturate m, 0, needleReadout m, fun k => (saturating_needle m k).trans h⟩

end FiniteStateUniformAttention

/-! ## Part IV — Exact Finite-Horizon Deterministic Mean State Budget -/

section ExactMeanStateBudget

/-- Feasibility with `K` labeled states, including an initial state. -/
def Admits (H K : ℕ) (δ : ℝ) : Prop :=
  ∃ (f : Fin K → Bool → Fin K) (s : Fin K) (r : Fin K → ℝ),
    ∀ w : List Bool, w ≠ [] → w.length ≤ H → |r (w.foldl f s) - mean w| ≤ δ

/-- The exact deterministic state count for `H ≥ 2`: `H(H+1)/2 + φ(H) - 1`. -/
def budget (H : ℕ) : ℕ := H * (H + 1) / 2 + H.totient - 1

private abbrev Interior (H : ℕ) := (i : Fin (H - 1)) × Fin (i.val + 2)
private abbrev Primitive (H : ℕ) := ↥((Finset.range H).filter (Nat.Coprime H))
private abbrev Key (H : ℕ) := Interior H ⊕ Primitive H

private def interior {H : ℕ} (n k : ℕ) (hn : 0 < n) (hnH : n < H) (hk : k ≤ n) : Interior H :=
  ⟨⟨n - 1, by omega⟩, ⟨k, by change k < n - 1 + 2; omega⟩⟩

private def dataOf {H : ℕ} : Key H → ℕ × ℕ
  | .inl p => (p.1.val + 1, p.2.val)
  | .inr k => (H, k.val)

private def valOf {H : ℕ} (x : Key H) : ℝ := ((dataOf x).2 : ℝ) / (dataOf x).1

private theorem interior_data_inj {H : ℕ} {a b : Interior H}
    (h : (a.1.val + 1, a.2.val) = (b.1.val + 1, b.2.val)) : a = b := by
  obtain ⟨i, j⟩ := a
  obtain ⟨k, l⟩ := b
  have hi : i = k := by apply Fin.ext; have := congrArg Prod.fst h; simpa using this
  subst k
  have hj : j = l := by apply Fin.ext; exact congrArg Prod.snd h
  subst l; rfl

private theorem key_card (H : ℕ) (hH : 2 ≤ H) : Fintype.card (Key H) = budget H := by
  have hp : Fintype.card (Primitive H) = H.totient := by
    rw [Nat.totient_eq_card_coprime]; exact Fintype.card_coe _
  have hi : Fintype.card (Interior H) + 1 = H * (H + 1) / 2 := by
    obtain ⟨n, rfl⟩ := Nat.exists_eq_add_of_le hH
    simp only [Fintype.card_sigma, Fintype.card_fin]
    rw [Fin.sum_univ_eq_sum_range (fun i => i + 2)]
    have gauss (z : ℕ) : ((∑ i ∈ Finset.range z, (i + 2)) + 1) * 2 = (z + 1) * (z + 2) := by
      induction z with
      | zero => simp
      | succ z ih => rw [Finset.sum_range_succ]; nlinarith
    rw [show 2 + n - 1 = n + 1 by omega]
    have eq := gauss (n + 1)
    have he : ((∑ i ∈ Finset.range (n + 1), (i + 2)) + 1) * 2 = (2 + n) * (2 + n + 1) := by
      nlinarith
    omega
  rw [Fintype.card_sum, hp, budget]
  omega

private theorem new_fraction {H n k j : ℕ} (hn : 0 < n) (hlt : n < H)
    (cop : H.Coprime k) : (k : ℝ) / H ≠ (j : ℝ) / n := by
  intro e
  have hHp : (0 : ℝ) < H := by exact_mod_cast (hn.trans hlt)
  have hnp : (0 : ℝ) < n := by exact_mod_cast hn
  have hcross : k * n = j * H := by exact_mod_cast (div_eq_div_iff hHp.ne' hnp.ne').mp e
  have hd : H ∣ k * n := hcross ▸ Nat.dvd_mul_left H j
  have := Nat.le_of_dvd hn (cop.dvd_of_dvd_mul_left hd)
  omega

private def sample (n k : ℕ) : List Bool :=
  List.replicate (n - k) false ++ List.replicate k true

private theorem sample_len {n k : ℕ} (hk : k ≤ n) : (sample n k).length = n := by
  simp [sample]; omega

private theorem sample_count (n k : ℕ) : (sample n k).count true = k := by
  simp [sample, List.count_replicate]

private theorem key_limits {H : ℕ} (hH : 2 ≤ H) (x : Key H) :
    0 < (dataOf x).1 ∧ (dataOf x).1 ≤ H ∧ (dataOf x).2 ≤ (dataOf x).1 := by
  cases x with
  | inl p => have := p.1.isLt; have := p.2.isLt; dsimp [dataOf]; omega
  | inr k =>
    have := Finset.mem_range.mp (Finset.mem_filter.mp k.property).1
    dsimp [dataOf]; omega

private theorem key_lower {H K : ℕ} (hH : 2 ≤ H) (good : Admits H K 0) :
    budget H ≤ K := by
  obtain ⟨f, s, r, good⟩ := good
  have correct (w : List Bool) (hw : 0 < w.length) (ht : w.length ≤ H) :
      r (w.foldl f s) = mean w := by
    exact sub_eq_zero.mp (by simpa using good w (List.length_pos_iff.mp hw) ht)
  let word (x : Key H) := sample (dataOf x).1 (dataOf x).2
  have len (x : Key H) : (word x).length = (dataOf x).1 := sample_len (key_limits hH x).2.2
  have ones (x : Key H) : (word x).count true = (dataOf x).2 := sample_count _ _
  let state (x : Key H) := (word x).foldl f s
  have readKey (x : Key H) : r (state x) = valOf x := by
    rw [show r (state x) = mean (word x) from correct _ ((len x).symm ▸ (key_limits hH x).1)
      ((len x).symm ▸ (key_limits hH x).2.1)]
    simp [mean, valOf, ones, len]
  have inj : Function.Injective state := by
    intro x y hit
    have he : valOf x = valOf y := (readKey x).symm.trans ((congrArg r hit).trans (readKey y))
    cases x with
    | inl p =>
      cases y with
      | inl z =>
        have suffix (b : Bool) :
            ((p.2.val : ℝ) + (if b then 1 else 0)) / (p.1.val + 2) =
            ((z.2.val : ℝ) + (if b then 1 else 0)) / (z.1.val + 2) := by
          have forKey (a : Interior H) :
              r ((word (.inl a) ++ [b]).foldl f s) =
              ((a.2.val : ℝ) + (if b then 1 else 0)) / (a.1.val + 2) := by
            have ha := a.1.isLt
            rw [correct _ (by simp) (by simp [len, dataOf]; omega)]
            cases b <;> simp [mean, len, ones, dataOf] <;> ring_nf
          rw [← forKey p, ← forKey z]
          simp only [List.foldl_append, List.foldl_cons, List.foldl_nil]
          exact congrArg (fun v => r (f v b)) hit
        have hz := suffix false
        have ho := suffix true
        simp only [Bool.false_eq_true, if_false, if_true, add_zero] at hz ho
        have hz' := (div_eq_div_iff (by positivity) (by positivity)).mp hz
        have ho' := (div_eq_div_iff (by positivity) (by positivity)).mp ho
        have hei : (p.1.val : ℝ) = z.1.val := by nlinarith
        have heiN : p.1.val = z.1.val := by exact_mod_cast hei
        rw [hei] at hz
        have hej : (p.2.val : ℝ) = z.2.val := (div_left_inj' (by positivity)).mp hz
        have hejN : p.2.val = z.2.val := by exact_mod_cast hej
        exact congrArg Sum.inl (interior_data_inj (by simp [heiN, hejN]))
      | inr z =>
        exfalso
        exact new_fraction (by omega : 0 < p.1.val + 1) (by have := p.1.isLt; omega)
          (Finset.mem_filter.mp z.property).2 he.symm
    | inr z =>
      cases y with
      | inl p =>
        exfalso
        exact new_fraction (by omega : 0 < p.1.val + 1) (by have := p.1.isLt; omega)
          (Finset.mem_filter.mp z.property).2 he
      | inr y =>
        change (z.val : ℝ) / H = (y.val : ℝ) / H at he
        have eqv := (div_left_inj' (by positivity : (H : ℝ) ≠ 0)).mp he
        exact congrArg Sum.inr (Subtype.ext (by exact_mod_cast eqv))
  simpa [key_card H hH] using Fintype.card_le_of_injective state inj

private def startKey {H : ℕ} (hH : 2 ≤ H) : Key H :=
  .inr ⟨1, Finset.mem_filter.mpr ⟨Finset.mem_range.mpr (by omega), by simp⟩⟩

private theorem terminal_exists {H : ℕ} (hH : 2 ≤ H) (k : ℕ) (hk : k ≤ H) :
    ∃ x : Key H, valOf x = (k : ℝ) / H := by
  by_cases cop : H.Coprime k
  · have hlt : k < H := by
      by_contra! h
      have he : k = H := by omega
      simp [he, Nat.Coprime] at cop
      omega
    exact ⟨.inr ⟨k, Finset.mem_filter.mpr ⟨Finset.mem_range.mpr hlt, cop⟩⟩, rfl⟩
  · let d := H.gcd k
    have hd0 : 0 < d := Nat.gcd_pos_of_pos_left _ (by omega)
    have hd2 : 1 < d := by change d ≠ 1 at cop; omega
    have hdH : d ∣ H := Nat.gcd_dvd_left _ _
    have hdk : d ∣ k := Nat.gcd_dvd_right _ _
    have npos : 0 < H / d := Nat.div_pos (Nat.le_of_dvd (by omega) hdH) hd0
    have nlt : H / d < H := Nat.div_lt_self (by omega) hd2
    let p := interior (H / d) (k / d) npos nlt (Nat.div_le_div_right hk)
    refine ⟨.inl p, ?_⟩
    have rn : p.1.val + 1 = H / d := by dsimp [p, interior]; omega
    change ((k / d : ℕ) : ℝ) / ((p.1.val + 1 : ℕ) : ℝ) = (k : ℝ) / H
    rw [rn]
    apply (div_eq_div_iff (by exact_mod_cast npos.ne') (by positivity)).mpr
    exact_mod_cast (show k / d * H = k * (H / d) by
      calc k / d * H = k / d * ((H / d) * d) := by rw [Nat.div_mul_cancel hdH]
           _ = (k / d * d) * (H / d) := by ring
           _ = k * (H / d) := by rw [Nat.div_mul_cancel hdk])

private def encode {H : ℕ} (hH : 2 ≤ H) (n k : ℕ) : Key H :=
  if h : 0 < n ∧ n < H ∧ k ≤ n then .inl (interior n k h.1 h.2.1 h.2.2)
  else if z : n = H ∧ k ≤ H then (terminal_exists hH k z.2).choose
  else startKey hH

private theorem encode_zero {H : ℕ} (hH : 2 ≤ H) : encode hH 0 0 = startKey hH := by
  simp [encode, show 0 ≠ H by omega]

private theorem pre_encode {H n k : ℕ} (hH : 2 ≤ H) (hn : 0 < n) (hlt : n < H) (hk : k ≤ n) :
    encode hH n k = .inl (interior n k hn hlt hk) := by simp [encode, hn, hlt, hk]

private theorem encode_read {H n k : ℕ} (hH : 2 ≤ H) (hn : 0 < n) (ht : n ≤ H) (hk : k ≤ n) :
    valOf (encode hH n k) = (k : ℝ) / n := by
  rcases lt_or_eq_of_le ht with ht | rfl
  · rw [pre_encode hH hn ht hk]
    change (k : ℝ) / ((n - 1 + 1 : ℕ) : ℝ) = _
    rw [show n - 1 + 1 = n by omega]
  · simpa [encode, hk] using (terminal_exists hH k hk).choose_spec

private abbrev Before (H : ℕ) := {p : ℕ × ℕ // p.1 < H ∧ p.2 ≤ p.1}

private theorem distinguish {H : ℕ} (hH : 2 ≤ H) :
    Function.Injective (fun p : Before H => encode hH p.val.1 p.val.2) := by
  intro p z e
  obtain ⟨⟨n, k⟩, hn, hk⟩ := p
  obtain ⟨⟨m, j⟩, hm, hj⟩ := z
  dsimp at hn hk hm hj e
  apply Subtype.ext; dsimp
  by_cases h₁ : n = 0
  · subst n
    have := Nat.le_zero.mp hk; subst k
    rw [encode_zero] at e
    by_cases h₂ : m = 0
    · subst m; have := Nat.le_zero.mp hj; subst j; rfl
    · rw [pre_encode hH (by omega) hm hj] at e; contradiction
  · rw [pre_encode hH (by omega) hn hk] at e
    by_cases h₂ : m = 0
    · subst m; have := Nat.le_zero.mp hj; subst j
      rw [encode_zero] at e; contradiction
    · rw [pre_encode hH (by omega) hm hj] at e
      have eqv := congrArg dataOf e
      change (n - 1 + 1, k) = (m - 1 + 1, j) at eqv
      simpa [show n - 1 + 1 = n by omega, show m - 1 + 1 = m by omega] using eqv

private theorem from_codes {H K : ℕ} (hH : 0 < H) {A : Type*} [Fintype A] (nK : Fintype.card A ≤ K)
    (enc : ℕ → ℕ → A) (out : A → ℝ)
    (inj : Function.Injective (fun p : Before H => enc p.val.1 p.val.2)) {δ : ℝ}
    (read : ∀ n k : ℕ, 0 < n → n ≤ H → k ≤ n → |out (enc n k) - (k : ℝ) / n| ≤ δ) :
    Admits H K δ := by
  classical
  obtain ⟨e⟩ := Function.Embedding.nonempty_of_card_le (β := Fin K) (by simpa using nK)
  let idx := fun (p : Before H) => e (enc p.val.1 p.val.2)
  have hi : Function.Injective idx := e.injective.comp inj
  letI : Nonempty (Before H) := ⟨⟨(0, 0), hH, by simp⟩⟩
  letI : Nonempty A := ⟨enc 0 0⟩
  let step := fun (s : Fin K) (b : Bool) =>
    let p := Function.invFun idx s
    e (enc (p.val.1 + 1) (p.val.2 + (if b then 1 else 0)))
  let s := e (enc 0 0)
  have follows (w : List Bool) (ht : w.length ≤ H) :
      w.foldl step s = e (enc w.length (w.count true)) := by
    induction w using List.reverseRecOn with
    | nil => rfl
    | append_singleton w b ih =>
      have hlen : w.length < H := by simpa using ht
      let p : Before H := ⟨(w.length, w.count true), hlen, List.count_le_length⟩
      have hs : Function.invFun idx (e (enc w.length (w.count true))) = p :=
        Function.leftInverse_invFun hi p
      simp only [List.foldl_append, List.foldl_cons, List.foldl_nil, ih hlen.le]
      dsimp only [step]
      rw [hs]
      cases b <;> simp [p]
  refine ⟨step, s, fun z => out (Function.invFun e z), ?_⟩
  intro w hw ht
  dsimp only
  rw [follows w ht, Function.leftInverse_invFun e.injective]
  exact read _ _ (List.length_pos_iff.mpr hw) ht List.count_le_length

/-- An exact finite-horizon machine exists precisely at this state budget. -/
theorem exact_budget_iff (H K : ℕ) (hH : 2 ≤ H) :
    Admits H K 0 ↔ budget H ≤ K := by
  refine ⟨key_lower hH, fun h => ?_⟩
  apply from_codes (by omega) ((key_card H hH).trans_le h) (encode hH) valOf (distinguish hH)
  intro n k hn ht hk
  simp [encode_read hH hn ht hk]

private theorem fraction_gap {H a b n m : ℕ} (hH : 2 ≤ H) (hn : 0 < n) (hm : 0 < m)
    (hnH : n ≤ H) (hmH : m ≤ H) (hlt : (a : ℝ) / n < (b : ℝ) / m) :
    1 / ((H : ℝ) * (H - 1)) ≤ (b : ℝ) / m - (a : ℝ) / n := by
  have hrn : (0 : ℝ) < n := by exact_mod_cast hn
  have hrm : (0 : ℝ) < m := by exact_mod_cast hm
  have hrH : (2 : ℝ) ≤ H := by exact_mod_cast hH
  by_cases he : n = m
  · subst m
    have hlt' : (a : ℝ) < b := (div_lt_div_iff_of_pos_right hrn).mp hlt
    have haN : a + 1 ≤ b := by exact_mod_cast hlt'
    have ha : (a : ℝ) + 1 ≤ b := by exact_mod_cast haN
    have hnr : (n : ℝ) ≤ H := by exact_mod_cast hnH
    calc 1 / ((H : ℝ) * (H - 1)) ≤ 1 / n := one_div_le_one_div_of_le hrn (by nlinarith)
         _ ≤ (b : ℝ) / n - a / n := by rw [← sub_div]; gcongr; linarith
  · have crossN : a * m + 1 ≤ b * n := by exact_mod_cast (div_lt_div_iff₀ hrn hrm).mp hlt
    have cross : (a : ℝ) * m + 1 ≤ b * n := by exact_mod_cast crossN
    have hdenN : m * n ≤ H * (H - 1) := by
      rcases lt_or_gt_of_ne he with h | h
      · exact Nat.mul_le_mul hmH (by omega)
      · rw [Nat.mul_comm m n]; exact Nat.mul_le_mul hnH (by omega)
    have hden : (m : ℝ) * n ≤ H * (H - 1) := by
      simpa [Nat.cast_sub (by omega : 1 ≤ H)] using
        (show ((m * n : ℕ) : ℝ) ≤ ((H * (H - 1) : ℕ) : ℝ) by exact_mod_cast hdenN)
    have hdiff : (b : ℝ) / m - a / n = (b * n - a * m) / (m * n) := by field_simp
    rw [hdiff]
    calc 1 / ((H : ℝ) * (H - 1)) ≤ 1 / (m * n) := one_div_le_one_div_of_le (by positivity) hden
         _ ≤ _ := by gcongr; linarith

/-- Every state still determines its exact fraction strictly below half the
minimum separation of the allowed output fractions. -/
theorem precision_plateau_iff (H K : ℕ) (hH : 2 ≤ H) {δ : ℝ} (hd : 0 ≤ δ)
    (hgap : 2 * δ < 1 / ((H : ℝ) * (H - 1))) : Admits H K δ ↔ budget H ≤ K := by
  classical
  refine ⟨?_, ?_⟩
  · rintro ⟨f, s, r, good⟩
    let valid (t : Fin K) (w : List Bool) := w ≠ [] ∧ w.length ≤ H ∧ w.foldl f s = t
    have same {t : Fin K} {w v : List Bool} (hw : valid t w) (hv : valid t v) :
        mean w = mean v := by
      obtain ⟨wn, wt, wq⟩ := hw
      obtain ⟨vn, vt, vq⟩ := hv
      have cw := abs_le.mp (good w wn wt)
      have cv := abs_le.mp (good v vn vt)
      rw [wq] at cw
      rw [vq] at cv
      rcases lt_trichotomy (mean w) (mean v) with h | h | h
      · have hh := fraction_gap hH (List.length_pos_iff.mpr wn) (List.length_pos_iff.mpr vn) wt vt h
        change 1 / ((H : ℝ) * (H - 1)) ≤ mean v - mean w at hh
        linarith
      · exact h
      · have hh := fraction_gap hH (List.length_pos_iff.mpr vn) (List.length_pos_iff.mpr wn) vt wt h
        change 1 / ((H : ℝ) * (H - 1)) ≤ mean w - mean v at hh
        linarith
    apply (exact_budget_iff H K hH).mp
    refine ⟨f, s, fun t => if h : ∃ w, valid t w then mean h.choose else 0, ?_⟩
    intro w wn wt
    have hw : valid (w.foldl f s) w := ⟨wn, wt, rfl⟩
    have ex : ∃ v, valid (w.foldl f s) v := ⟨w, hw⟩
    dsimp only
    rw [dif_pos ex, same ex.choose_spec hw]
    simp
  · intro h
    obtain ⟨f, s, r, good⟩ := (exact_budget_iff H K hH).mpr h
    exact ⟨f, s, r, fun w hw ht => (good w hw ht).trans hd⟩

/-- A start state is mandatory even when no nonempty word can be queried. -/
theorem zero_horizon_iff (K : ℕ) (δ : ℝ) : Admits 0 K δ ↔ 0 < K := by
  constructor
  · rintro ⟨_, s, _⟩; exact (Nat.zero_le s.val).trans_lt s.isLt
  · intro h
    refine ⟨fun s _ => s, ⟨0, h⟩, fun _ => 0, ?_⟩
    intro w hw ht
    have := List.length_pos_iff.mpr hw
    omega

/-- The two one-symbol outputs require two states, and these suffice. -/
theorem one_horizon_exact (K : ℕ) : Admits 1 K 0 ↔ 2 ≤ K := by
  constructor
  · rintro ⟨f, s, r, good⟩
    have hf := good [false] (by simp) (by simp)
    have ht := good [true] (by simp) (by simp)
    simp [mean] at hf ht
    by_contra! h
    have hs : f s false = f s true := by
      apply Fin.ext; have := (f s false).isLt; have := (f s true).isLt; omega
    rw [hs] at hf; linarith
  · intro h
    let z : Fin K := ⟨0, by omega⟩
    let o : Fin K := ⟨1, by omega⟩
    refine ⟨fun _ b => if b then o else z, z, fun i => i.val, ?_⟩
    intro w hw ht
    rcases w with _ | ⟨b, w⟩
    · contradiction
    rcases w with _ | ⟨c, w⟩
    · cases b <;> norm_num [mean, z, o]
    · simp at ht

private theorem last_bit_two : Admits 2 2 (1 / 4) := by
  refine ⟨fun _ b => if b then 1 else 0, 0, fun x => if x = 0 then 1 / 4 else 3 / 4, ?_⟩
  intro w hw ht
  rcases w with _ | ⟨b, w⟩
  · contradiction
  rcases w with _ | ⟨c, w⟩
  · cases b <;> norm_num [mean]
  rcases w with _ | ⟨d, w⟩
  · cases b <;> cases c <;> norm_num [mean]
  · simp at ht

private theorem merge_boundary {H : ℕ} (hH : 3 ≤ H) :
    Admits H (budget H - 1) (1 / (2 * (H : ℝ) * (H - 1))) := by
  classical
  have h₂ : 2 ≤ H := by omega
  let bad : Key H := .inr ⟨H - 1, Finset.mem_filter.mpr ⟨Finset.mem_range.mpr (by omega),
    (Nat.coprime_self_sub_right (by omega : 1 ≤ H)).mpr (by simp)⟩⟩
  let tgt : Key H := .inl (interior (H - 1) (H - 2) (by omega) (by omega) (by omega))
  have diff : tgt ≠ bad := by intro h; contradiction
  let keep := fun x : Key H => x ≠ bad
  let shrink (x : Key H) : {x // keep x} := if h : x = bad then ⟨tgt, diff⟩ else ⟨x, h⟩
  have keeps (x : Key H) (hx : x ≠ bad) : (shrink x).val = x := by simp [shrink, hx]
  have avoids (p : Before H) : encode h₂ p.val.1 p.val.2 ≠ bad := by
    obtain ⟨⟨n, k⟩, hn, hk⟩ := p
    dsimp at hn hk ⊢
    by_cases hz : n = 0
    · subst n
      have := Nat.le_zero.mp hk; subst k
      rw [encode_zero]
      intro e
      have eqv := congrArg (fun x : Key H => (dataOf x).2) e
      change 1 = H - 1 at eqv
      omega
    · rw [pre_encode h₂ (by omega) hn hk]
      exact Sum.inl_ne_inr
  have inj : Function.Injective (fun p : Before H => shrink (encode h₂ p.val.1 p.val.2)) := by
    intro p z he
    apply distinguish h₂
    have eqv := congrArg Subtype.val he
    change (shrink _).val = (shrink _).val at eqv
    rwa [keeps _ (avoids p), keeps _ (avoids z)] at eqv
  have htNat : H - 1 - 1 + 1 = H - 1 := by omega
  have hbr : valOf bad = ((H : ℝ) - 1) / H := by
    simp [bad, valOf, dataOf, Nat.cast_sub (by omega : 1 ≤ H)]
  have htr : valOf tgt = ((H : ℝ) - 2) / (H - 1) := by
    change ((H - 2 : ℕ) : ℝ) / ((H - 1 - 1 + 1 : ℕ) : ℝ) = _
    rw [htNat, Nat.cast_sub h₂, Nat.cast_sub (by omega : 1 ≤ H)]
    norm_num
  have hHr : (3 : ℝ) ≤ H := by exact_mod_cast hH
  have hdist : valOf bad - valOf tgt = 2 * (1 / (2 * (H : ℝ) * (H - 1))) := by
    rw [hbr, htr]
    field_simp
    ring
  have hsub : 0 < (H : ℝ) - 1 := by linarith
  have htol : 0 ≤ 1 / (2 * (H : ℝ) * (H - 1)) := by positivity
  let out (x : {x // keep x}) := if x.val = tgt then (valOf bad + valOf tgt) / 2 else valOf x.val
  have approx (x : Key H) : |out (shrink x) - valOf x| ≤ 1 / (2 * (H : ℝ) * (H - 1)) := by
    by_cases hb : x = bad
    · subst x; simp only [out, shrink, dif_pos rfl, if_pos rfl]
      exact abs_le.mpr ⟨by linarith, by linarith⟩
    · by_cases ht : x = tgt
      · subst x; simp only [out, shrink, dif_neg hb, if_pos rfl]
        exact abs_le.mpr ⟨by linarith, by linarith⟩
      · simpa [out, shrink, hb, ht] using htol
  have hcard : Fintype.card {x // keep x} ≤ budget H - 1 := by
    change Fintype.card {x : Key H // ¬x = bad} ≤ _
    rw [Fintype.card_subtype_compl, Fintype.card_subtype_eq, key_card H h₂]
  apply from_codes (by omega) hcard (fun n k => shrink (encode h₂ n k)) out inj
  intro n k hn ht hk
  rw [← encode_read h₂ hn ht hk]
  exact approx _

/-- At half the minimum fraction gap one state can already be saved. This
makes the precision threshold for preserving the exact budget sharp. -/
theorem first_budget_drop (H : ℕ) (hH : 2 ≤ H) :
    Admits H (budget H - 1) (1 / (2 * (H : ℝ) * (H - 1))) := by
  rcases eq_or_lt_of_le hH with he | hl
  · subst H
    have h : budget 2 - 1 = 2 := by decide
    rw [h]
    convert last_bit_two using 1; norm_num
  · exact merge_boundary hl

end ExactMeanStateBudget

/-! ## Part V — Approximate Finite-Horizon State Complexity & Phase Transitions -/

section FiniteMeanStateComplexity

variable {S : Type*} (step : S → Bool → S) (q : S)

private structure Witness (a b t h : ℕ) where
  longest : List Bool
  fewZeros : List Bool
  fewOnes : List Bool
  size : longest.length = h
  bound : h ≤ t
  zeroTime : fewZeros.length ≤ t
  oneTime : fewOnes.length ≤ t
  zeros : fewZeros.count false ≤ a
  ones : fewOnes.count true ≤ b
  zeroState : fewZeros.foldl step q = longest.foldl step q
  oneState : fewOnes.foldl step q = longest.foldl step q

private def height (a b t : ℕ) : ℕ := by
  classical
  exact Nat.findGreatest (fun h => Nonempty (Witness step q a b t h)) t

private def chosen (a b t : ℕ) : Witness step q a b t (height step q a b t) := by
  classical
  apply Classical.choice
  exact Nat.findGreatest_spec (P := fun h => Nonempty (Witness step q a b t h)) (Nat.zero_le t)
    ⟨⟨[], [], [], rfl, Nat.zero_le _, Nat.zero_le _, Nat.zero_le _,
      Nat.zero_le _, Nat.zero_le _, rfl, rfl⟩⟩

private theorem witness_le {a b t h : ℕ} (v : Witness step q a b t h) :
    h ≤ height step q a b t := by
  classical
  exact Nat.le_findGreatest v.bound ⟨v⟩

private theorem height_mono (a b t : ℕ) :
    height step q a b t ≤ height step q a b (t + 1) := by
  let v := chosen step q a b t
  exact witness_le step q {v with
    bound := v.bound.trans (by omega)
    zeroTime := v.zeroTime.trans (by omega)
    oneTime := v.oneTime.trans (by omega)}

private def activeState (a b t : ℕ) : S := (chosen step q a b t).longest.foldl step q

private theorem grow_zero {a b c d t : ℕ} (h : a < c)
    (hs : activeState step q a b t = activeState step q c d t) :
    height step q c d t < height step q c d (t + 1) := by
  let u := chosen step q a b t
  let v := chosen step q c d t
  change u.longest.foldl step q = v.longest.foldl step q at hs
  apply witness_le step q
  refine ⟨v.longest ++ [false], u.fewZeros ++ [false], v.fewOnes ++ [false],
    by simp [v.size], Nat.succ_le_succ v.bound, by simpa using u.zeroTime,
    by simpa using v.oneTime, ?_, ?_, ?_, ?_⟩
  · simpa using (show u.fewZeros.count false + 1 ≤ c by have := u.zeros; omega)
  · simpa using v.ones
  · simp [List.foldl_append, u.zeroState, hs]
  · simp [List.foldl_append, v.oneState]

private theorem grow_one {a b c d t : ℕ} (h : b < d)
    (hs : activeState step q a b t = activeState step q c d t) :
    height step q c d t < height step q c d (t + 1) := by
  let u := chosen step q a b t
  let v := chosen step q c d t
  change u.longest.foldl step q = v.longest.foldl step q at hs
  apply witness_le step q
  refine ⟨v.longest ++ [true], v.fewZeros ++ [true], u.fewOnes ++ [true],
    by simp [v.size], Nat.succ_le_succ v.bound, by simpa using v.zeroTime,
    by simpa using u.oneTime, ?_, ?_, ?_, ?_⟩
  · simpa using v.zeros
  · simpa using (show u.fewOnes.count true + 1 ≤ d by have := u.ones; omega)
  · simp [List.foldl_append, v.zeroState]
  · simp [List.foldl_append, u.oneState, hs]

private theorem growth [Fintype S] (m t : ℕ) :
    t * m ^ 2 ≤ (∑ p : Fin m × Fin m, height step q p.1 p.2 t) + t * Fintype.card S := by
  classical
  induction t with
  | zero => simp
  | succ t ih =>
    let stalled (p : Fin m × Fin m) := height step q p.1 p.2 t = height step q p.1 p.2 (t + 1)
    let cells := Finset.univ.filter stalled
    have hc : cells.card ≤ Fintype.card S := by
      change cells.card ≤ (Finset.univ : Finset S).card
      apply Finset.card_le_card_of_injOn (fun p : Fin m × Fin m => activeState step q p.1 p.2 t)
        (by simp [Set.MapsTo])
      intro p hp z hz he
      have hP : stalled p := (Finset.mem_filter.mp hp).2
      have hZ : stalled z := (Finset.mem_filter.mp hz).2
      dsimp [stalled] at hP hZ
      apply Prod.ext <;> apply Fin.ext
      · rcases lt_trichotomy p.1.val z.1.val with h | h | h
        · have := grow_zero step q h he; omega
        · exact h
        · have := grow_zero step q h he.symm; omega
      · rcases lt_trichotomy p.2.val z.2.val with h | h | h
        · have := grow_one step q h he; omega
        · exact h
        · have := grow_one step q h he.symm; omega
    have per (p : Fin m × Fin m) : height step q p.1 p.2 t + 1 ≤
        height step q p.1 p.2 (t + 1) + (if stalled p then 1 else 0) := by
      have := height_mono step q p.1 p.2 t
      split_ifs with h <;> dsimp [stalled] at h <;> omega
    have tot := Finset.sum_le_sum (s := (Finset.univ : Finset (Fin m × Fin m))) (fun p _ => per p)
    simp only [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ,
      Fintype.card_prod, Fintype.card_fin, smul_eq_mul, mul_one] at tot
    have hits : (∑ p : Fin m × Fin m, if stalled p then 1 else 0) = cells.card :=
      (Finset.card_filter stalled Finset.univ).symm
    rw [hits] at tot
    rw [Nat.succ_mul, Nat.succ_mul]
    rw [pow_two] at ih ⊢
    omega

private theorem count_partition (w : List Bool) : w.count false + w.count true = w.length := by
  induction w with
  | nil => simp
  | cons b w ih => cases b <;> simp <;> omega

private def freq (c : Bool) (w : List Bool) : ℝ := (w.count c : ℝ) / w.length

private theorem freq_complement (w : List Bool) (hw : w ≠ []) :
    freq false w = 1 - mean w := by
  have hr : (0 : ℝ) < w.length := by exact_mod_cast List.length_pos_iff.mpr hw
  have hp : (w.count false : ℝ) + w.count true = w.length := by exact_mod_cast count_partition w
  dsimp [freq, mean]
  field_simp
  linarith

private theorem common_gap {H : ℕ} {δ : ℝ} (r : S → ℝ)
    (good : ∀ w : List Bool, w ≠ [] → w.length ≤ H → |r (w.foldl step q) - mean w| ≤ δ)
    {u v : List Bool} (hu : u ≠ []) (hv : v ≠ []) (hut : u.length ≤ H)
    (hvt : v.length ≤ H) (hs : u.foldl step q = v.foldl step q) (c : Bool) :
    freq c u - freq c v ≤ 2 * δ := by
  have h₁ := abs_le.mp (good u hu hut)
  have h₂ := abs_le.mp (good v hv hvt)
  rw [hs] at h₁
  cases c with
  | false => rw [freq_complement _ hu, freq_complement _ hv]; linarith
  | true => change mean u - mean v ≤ _; linarith

private theorem short_witness {P H : ℕ} (hPH : P ≤ H) (r : S → ℝ) {δ : ℝ}
    (good : ∀ w : List Bool, w ≠ [] → w.length ≤ H → |r (w.foldl step q) - mean w| ≤ δ)
    {m L a b h : ℕ} (hL : 3 ≤ L)
    (hδ : δ < ((L : ℝ) - 2) / (4 * (L + 1))) (ha : a < m) (hb : b < m)
    (v : Witness step q a b P h) :
    ∃ u : List Bool, u.length ≤ L * m ∧ u.foldl step q = v.longest.foldl step q := by
  by_cases hz : v.fewZeros.length ≤ L * m
  · exact ⟨_, hz, v.zeroState⟩
  by_cases ho : v.fewOnes.length ≤ L * m
  · exact ⟨_, ho, v.oneState⟩
  exfalso
  have hz₀ : v.fewZeros ≠ [] := by intro he; simp [he] at hz
  have ho₀ : v.fewOnes ≠ [] := by intro he; simp [he] at ho
  have low (c : Bool) (w : List Bool) (hl : L * m < w.length) (hc : w.count c ≤ m) :
      freq c w ≤ 1 / (L : ℝ) := by
    have hr : (0 : ℝ) < w.length := by exact_mod_cast (show 0 < w.length by omega)
    have hLr : (0 : ℝ) < L := by exact_mod_cast (show 0 < L by omega)
    apply (div_le_div_iff₀ hr hLr).mpr
    rw [one_mul, mul_comm]
    exact_mod_cast (Nat.mul_le_mul_left L hc).trans hl.le
  have z := low false v.fewZeros (by omega) (by have := v.zeros; omega)
  have o := low true v.fewOnes (by omega) (by have := v.ones; omega)
  rw [freq_complement _ hz₀] at z
  have g := common_gap step q r good hz₀ ho₀ (v.zeroTime.trans hPH) (v.oneTime.trans hPH)
    (v.zeroState.trans v.oneState.symm) true
  change mean v.fewZeros - mean v.fewOnes ≤ _ at g
  change mean v.fewOnes ≤ _ at o
  have l : (3 : ℝ) ≤ L := by exact_mod_cast hL
  have he : ((L : ℝ) - 2) / (4 * (L + 1)) ≤ ((L : ℝ) - 2) / (2 * L) := by
    apply (div_le_div_iff₀ (by positivity) (by positivity)).mpr
    nlinarith
  have he' : ((L : ℝ) - 2) / (2 * L) = (1 - 2 * (1 / (L : ℝ))) / 2 := by field_simp
  rw [he'] at he
  linarith

private theorem majority (w : List Bool) : ∃ c : Bool, w.length ≤ 2 * w.count c := by
  have hp := count_partition w
  by_cases h : w.length ≤ 2 * w.count true
  · exact ⟨true, h⟩
  · exact ⟨false, by omega⟩

private theorem height_bound (r : S → ℝ) {m L : ℕ} (hm : 0 < m) (hL : 3 ≤ L)
    {δ : ℝ} (hδ : δ < ((L : ℝ) - 2) / (4 * (L + 1)))
    (good : ∀ w : List Bool, w ≠ [] → w.length ≤ (2 * L ^ 3 + L ^ 2) * m →
      |r (w.foldl step q) - mean w| ≤ δ) (i j : Fin m) :
    height step q i j (2 * (L ^ 3 * m)) ≤ L ^ 3 * m := by
  let P := 2 * (L ^ 3 * m)
  let T := L ^ 2 * m
  let v := chosen step q i j P
  have hp : P + T = (2 * L ^ 3 + L ^ 2) * m := by dsimp [P, T]; ring
  obtain ⟨u, hu, hs⟩ := short_witness step q (show P ≤ (2 * L ^ 3 + L ^ 2) * m by omega)
    r good hL hδ i.isLt j.isLt v
  by_contra! hh
  have big : L ^ 3 * m ≤ v.longest.length := by
    change L ^ 3 * m < height step q i j P at hh; rw [v.size]; omega
  obtain ⟨c, hc⟩ := majority v.longest
  let extend := fun w : List Bool => w ++ List.replicate T (!c)
  have era (w : List Bool) : (extend w).count c = w.count c := by
    cases c <;> simp [extend, List.count_replicate]
  have time (w : List Bool) : (extend w).length = w.length + T := by simp [extend]
  have ht : 0 < T := by dsimp [T]; positivity
  have ne (w : List Bool) : extend w ≠ [] := by
    apply List.length_pos_iff.mp; rw [time]; omega
  have l3 : L * m ≤ P := by
    dsimp [P]
    have : 0 < L ^ 2 := by positivity
    nlinarith [Nat.mul_le_mul_right (L * m) this]
  have g := common_gap step q r good (ne v.longest) (ne u)
    (by rw [time, ← hp]; have := v.size; have := v.bound; omega)
    (by rw [time, ← hp]; omega)
    (by simp [extend, List.foldl_append, hs]) c
  simp only [freq, era, time, Nat.cast_add] at g
  have lr : (3 : ℝ) ≤ L := by exact_mod_cast hL
  have tr : (0 : ℝ) < T := by exact_mod_cast ht
  have isShort : (u.length : ℝ) * L ≤ T := by
    exact_mod_cast (show u.length * L ≤ T by dsimp [T]; nlinarith [Nat.mul_le_mul_right L hu])
  have isLong : (T : ℝ) * L ≤ v.longest.length := by
    exact_mod_cast (show T * L ≤ v.longest.length by dsimp [T]; nlinarith)
  have maj : (v.longest.length : ℝ) ≤ 2 * v.longest.count c := by exact_mod_cast hc
  have numer : (u.count c : ℝ) ≤ u.length := by
    exact_mod_cast List.count_le_length (a := c) (l := u)
  have low : (u.count c : ℝ) / (u.length + T) ≤ 1 / ((L : ℝ) + 1) := by
    apply (div_le_div_iff₀ (by positivity) (by positivity)).mpr
    nlinarith [mul_le_mul_of_nonneg_right numer (by positivity : 0 ≤ (L : ℝ) + 1)]
  have high : (L : ℝ) / (2 * (L + 1)) ≤ (v.longest.count c : ℝ) / (v.longest.length + T) := by
    apply (div_le_div_iff₀ (by positivity) (by positivity)).mpr
    nlinarith [mul_le_mul_of_nonneg_right maj (by positivity : 0 ≤ (L : ℝ) + 1)]
  have sep : ((L : ℝ) - 2) / (4 * (L + 1)) = ((L : ℝ) / (2 * (L + 1)) - 1 / (L + 1)) / 2 := by
    field_simp
    ring
  rw [sep] at hδ
  linarith

/-- Below error one quarter, the required number of states grows quadratically
in the stopping horizon. The integer `L` fixes the slack to the endpoint. -/
theorem quadratic_lower [Fintype S] (r : S → ℝ) (m L : ℕ) (hm : 0 < m) (hL : 3 ≤ L)
    {δ : ℝ} (hδ : δ < ((L : ℝ) - 2) / (4 * (L + 1)))
    (good : ∀ w : List Bool, w ≠ [] → w.length ≤ (2 * L ^ 3 + L ^ 2) * m →
      |r (w.foldl step q) - mean w| ≤ δ) : m ^ 2 ≤ 2 * Fintype.card S := by
  let M := L ^ 3 * m
  have hM : 0 < M := by dsimp [M]; positivity
  have hb := Finset.sum_le_sum (s := (Finset.univ : Finset (Fin m × Fin m)))
    (fun p _ => height_bound step q r hm hL hδ good p.1 p.2)
  have hg := growth step q m (2 * M)
  change (∑ p : Fin m × Fin m, height step q p.1 p.2 (2 * M)) ≤ _ at hb
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_prod, Fintype.card_fin,
    smul_eq_mul, ← sq] at hb
  change _ ≤ m ^ 2 * M at hb
  have ht : M * m ^ 2 ≤ M * (2 * Fintype.card S) := by nlinarith
  exact Nat.le_of_mul_le_mul_left ht hM

private def balanceStep (H : ℕ) (x : Fin (2 * H + 1)) (bit : Bool) : Fin (2 * H + 1) :=
  if bit then saturate (2 * H) x else ⟨x.val - 1, by have := x.isLt; omega⟩

private def center (H : ℕ) : Fin (2 * H + 1) := ⟨H, by omega⟩

private theorem balance_spec (H : ℕ) (w : List Bool) (hw : w.length ≤ H) :
    (w.foldl (balanceStep H) (center H)).val + w.count false = H + w.count true := by
  induction w using List.reverseRecOn with
  | nil => simp [center]
  | append_singleton w b ih =>
    have hlen : w.length < H := by simpa using hw
    have h := ih hlen.le
    have hz := List.count_le_length (a := false) (l := w)
    have ho := List.count_le_length (a := true) (l := w)
    cases b <;> simp [List.foldl_append, balanceStep, saturate] <;> omega

/-- A signed, saturating majority counter uses `2H + 1` states and attains
one quarter additive error at every nonempty stopping word through `H`. -/
theorem quarter_upper (H : ℕ) :
    ∃ (f : Fin (2 * H + 1) → Bool → Fin (2 * H + 1)) (s : Fin (2 * H + 1))
      (r : Fin (2 * H + 1) → ℝ),
      ∀ w : List Bool, w ≠ [] → w.length ≤ H → |r (w.foldl f s) - mean w| ≤ 1 / 4 := by
  refine ⟨balanceStep H, center H, fun x => if x.val < H then 1 / 4 else 3 / 4, ?_⟩
  intro w hw hlen
  have h := balance_spec H w hlen
  have hp := count_partition w
  have hpos : (0 : ℝ) < w.length := by exact_mod_cast List.length_pos_iff.mpr hw
  have lower : 0 ≤ mean w := by dsimp [mean]; positivity
  have upper : mean w ≤ 1 :=
    (div_le_one hpos).mpr (by exact_mod_cast List.count_le_length (a := true) (l := w))
  dsimp only
  split_ifs with hsgn
  · have hh : mean w ≤ 1 / 2 := (div_le_div_iff₀ hpos (by norm_num)).mpr
      (by rw [one_mul]; exact_mod_cast (show w.count true * 2 ≤ w.length by omega))
    exact abs_le.mpr ⟨by linarith, by linarith⟩
  · have hh : 1 / 2 ≤ mean w := (div_le_div_iff₀ (by norm_num) hpos).mpr
      (by rw [one_mul]; exact_mod_cast (show w.length ≤ w.count true * 2 by omega))
    exact abs_le.mpr ⟨by linarith, by linarith⟩

private def pairStep (H : ℕ) (s : Fin (H + 1) × Fin (H + 1)) (c : Bool) :
    Fin (H + 1) × Fin (H + 1) :=
  if c then (s.1, saturate H s.2) else (saturate H s.1, s.2)

private theorem pair_spec (H : ℕ) (w : List Bool) (hw : w.length ≤ H) :
    (w.foldl (pairStep H) (0, 0)).1.val = w.count false ∧
    (w.foldl (pairStep H) (0, 0)).2.val = w.count true := by
  induction w using List.reverseRecOn with
  | nil => simp
  | append_singleton w b ih =>
    have ht : w.length < H := by simpa using hw
    obtain ⟨hz, ho⟩ := ih ht.le
    have h₀ := List.count_le_length (a := false) (l := w)
    have h₁ := List.count_le_length (a := true) (l := w)
    cases b <;> simp [List.foldl_append, pairStep, saturate, hz, ho] <;> omega

/-- Recording the two exact counts through `H` uses at most `(H + 1)²` states. -/
theorem exact_upper (H : ℕ) :
    ∃ (f : (Fin (H + 1) × Fin (H + 1)) → Bool → (Fin (H + 1) × Fin (H + 1)))
      (s : Fin (H + 1) × Fin (H + 1)) (r : (Fin (H + 1) × Fin (H + 1)) → ℝ),
      ∀ w : List Bool, w.length ≤ H → r (w.foldl f s) = mean w := by
  refine ⟨pairStep H, (0, 0), fun x => (x.2.val : ℝ) / (x.1.val + x.2.val), ?_⟩
  intro w hw
  obtain ⟨hz, ho⟩ := pair_spec H w hw
  simp only [hz, ho, mean, ← Nat.cast_add, count_partition]

/-- Every fixed tolerance below one quarter has a single integer coefficient `B`
for which accuracy through `B * m` forces at least `m² / 2` states for all `m ≥ 1`. -/
theorem subquarter_scaling {δ : ℝ} (hd : δ < 1 / 4) :
    ∃ B : ℕ, 0 < B ∧ ∀ {S : Type*} [Fintype S] (step : S → Bool → S) (q : S) (r : S → ℝ)
      (m : ℕ), 0 < m → (∀ w : List Bool, w ≠ [] → w.length ≤ B * m →
      |r (w.foldl step q) - mean w| ≤ δ) → m ^ 2 ≤ 2 * Fintype.card S := by
  have hp : 0 < 1 - 4 * δ := by linarith
  obtain ⟨l, hl⟩ := exists_nat_gt ((2 + 4 * δ) / (1 - 4 * δ))
  let L := l + 3
  have hL : 3 ≤ L := by dsimp [L]; omega
  have hreal : (l : ℝ) ≤ L := by exact_mod_cast (show l ≤ L by dsimp [L]; omega)
  have hc := (div_lt_iff₀ hp).mp hl
  have hδ : δ < ((L : ℝ) - 2) / (4 * (L + 1)) := by
    apply (lt_div_iff₀ (by positivity)).mpr
    nlinarith [mul_le_mul_of_nonneg_right hreal hp.le]
  refine ⟨2 * L ^ 3 + L ^ 2, by positivity, ?_⟩
  intro S _ f s r m hm good
  exact quadratic_lower f s r m L hm hL hδ good

/-- Below one half, some linear multiple of the number of states always
exceeds the stopping horizon. Combined with `quarter_upper` it gives
matching linear growth on the closed-open interval `[1/4, 1/2)`. -/
theorem subhalf_scaling {δ : ℝ} (hd : δ < 1 / 2) :
    ∃ B : ℕ, 0 < B ∧ ∀ {S : Type*} [Fintype S] (step : S → Bool → S) (q : S) (r : S → ℝ)
      (H : ℕ), (∀ w : List Bool, w ≠ [] → w.length ≤ H →
      |r (w.foldl step q) - mean w| ≤ δ) → H < B * Fintype.card S := by
  have hp : 0 < 1 - 2 * δ := by linarith
  obtain ⟨l, hl⟩ := exists_nat_gt ((1 + 2 * δ) / (1 - 2 * δ))
  let L := l + 1
  have hL : 1 ≤ L := by dsimp [L]; omega
  have lr : (l : ℝ) ≤ L := by exact_mod_cast (show l ≤ L by dsimp [L]; omega)
  have hc := (div_lt_iff₀ hp).mp hl
  have hδ : δ < ((L : ℝ) - 1) / (2 * (L + 1)) := by
    apply (lt_div_iff₀ (by positivity)).mpr
    nlinarith [mul_le_mul_of_nonneg_right lr hp.le]
  refine ⟨L ^ 2 + L + 2, by positivity, ?_⟩
  intro S _ f s r H good
  rw [Nat.mul_comm]
  exact horizon_requires_states f s r L H hL hδ good

end FiniteMeanStateComplexity

/-! ## Part VI — Stochastic Mean State Budget & Gaussian-Quadrature Phase Realization -/

section StochasticMeanStateBudget

/-- Finite-state time-homogeneous row-stochastic binary automaton with real state readout. -/
structure Machine (A : Type) [Fintype A] where
  P : Bool → Matrix A A ℝ
  init : A → ℝ
  read : A → ℝ
  nonneg : ∀ b i j, 0 ≤ P b i j
  total : ∀ b i, ∑ j, P b i j = 1
  initNonneg : ∀ i, 0 ≤ init i
  initTotal : ∑ i, init i = 1

variable {A : Type} [Fintype A] (M : Machine A)

/-- State probability distribution after reading word `w`. -/
def dist (w : List Bool) : A → ℝ := w.foldl (fun q b => vecMul q (M.P b)) M.init

/-- Exact expectation of the empirical binary mean through horizon `H`. -/
def StochasticFits (H : ℕ) : Prop :=
  ∀ w : List Bool, w ≠ [] → w.length ≤ H → dotProduct (dist M w) M.read = mean w

/-- Existence of a `K`-state stochastic machine realizing the binary mean through horizon `H`. -/
def Reaches (H K : ℕ) : Prop := ∃ M : Machine (Fin K), StochasticFits M H

/-- Existence of a `K`-state stochastic machine with `[0, 1]`-bounded readout through horizon `H`. -/
def BoundedReaches (H K : ℕ) : Prop :=
  ∃ M : Machine (Fin K), (∀ i, 0 ≤ M.read i ∧ M.read i ≤ 1) ∧ StochasticFits M H

private theorem total_dist (w : List Bool) : ∑ i, dist M w i = 1 := by
  induction w using List.reverseRecOn with
  | nil => exact M.initTotal
  | append_singleton w b ih =>
    change ∑ i, (w ++ [b]).foldl (fun q c => vecMul q (M.P c)) M.init i = 1
    simp only [List.foldl_append, List.foldl_cons, List.foldl_nil, vecMul, dotProduct]
    rw [Finset.sum_comm]
    simp only [← Finset.mul_sum, M.total, mul_one]
    exact ih

private def stochObserve (w : List Bool) : (A → ℝ) →ₗ[ℝ] ℝ :=
  ((dotProductBilin ℝ ℝ).flip M.read).comp (wordMap (fun b => (M.P b).vecMulLinear) w)

private theorem stochObs (u w : List Bool) :
    stochObserve M w (dist M u) = dotProduct (dist M (u ++ w)) M.read := by
  change dotProduct (wordMap (fun b => (M.P b).vecMulLinear) w (dist M u)) M.read = _
  simp [dist, wordMap_apply, List.foldl_append]

private theorem hilbert_null {n : ℕ} {a : ℝ} (ha : 0 < a) (c : Fin n → ℝ)
    (h : ∀ j : Fin n, ∑ i, c i / ((i.val : ℝ) + a + j.val) = 0) : ∀ i, c i = 0 := by
  have eqv : (hilbert n a).mulVec c = 0 := by
    funext j
    simpa [mulVec, dotProduct, hilbert, div_eq_mul_inv, mul_comm, add_comm, add_left_comm,
      add_assoc] using h j
  have hinj := Matrix.mulVec_injective_iff.mpr (Matrix.linearIndependent_cols_of_det_ne_zero
    (hilbert_det_ne_zero n a ha))
  have cz : c = 0 := hinj (eqv.trans (Matrix.mulVec_zero _).symm)
  simp [cz]

private theorem cauchy_const_null {m : ℕ} (u : ℕ) (c : Fin (m + 1) → ℝ)
    (hs : ∑ i, c i = 0) (hh : ∀ j : Fin m, ∑ i, c i / ((i.val : ℝ) + u + 1 + j.val) = 0) :
    ∀ i, c i = 0 := by
  let C (i : Fin (m + 1)) := c i * ((i.val : ℝ) + u + 1 + m)
  have hc : ∀ i, C i = 0 := by
    apply hilbert_null (a := (u : ℝ) + 1) (by positivity)
    intro j
    by_cases h : j.val = m
    · rw [← hs]
      apply Finset.sum_congr rfl
      intro i _
      dsimp [C]
      rw [h]
      field_simp
      ring
    · let z : Fin m := ⟨j.val, by have := j.isLt; omega⟩
      calc ∑ i, C i / ((i.val : ℝ) + (u + 1) + j.val) =
          ∑ i, (c i + ((m : ℝ) - z.val) * (c i / ((i.val : ℝ) + u + 1 + z.val))) := by
            apply Finset.sum_congr rfl
            intro i _
            dsimp [C, z]
            field_simp
            ring
          _ = 0 := by rw [Finset.sum_add_distrib, ← Finset.mul_sum, hs, hh z]; ring
  intro i
  exact (mul_eq_zero.mp (hc i)).resolve_right (by positivity)

private def zeros (n : ℕ) : List Bool := List.replicate n false
private def single (n : ℕ) : List Bool := true :: zeros n
@[simp] private theorem zeros_len (n : ℕ) : (zeros n).length = n := by simp [zeros]
@[simp] private theorem single_len (n : ℕ) : (single n).length = n + 1 := by simp [single]
@[simp] private theorem zeros_count (n : ℕ) : (zeros n).count true = 0 := by
  simp [zeros, List.count_replicate]
@[simp] private theorem single_count (n : ℕ) : (single n).count true = 1 := by simp [single]

private theorem normalized_lower (m u : ℕ) (hu : u ≤ 1) (good : StochasticFits M (2 * m + u)) :
    2 * m + u + 1 ≤ Fintype.card A := by
  classical
  let X (i : Fin (m + 1)) := dist M (zeros (i.val + u))
  let Y (i : Fin (m + u)) := dist M (single i.val) - dist M (zeros (i.val + 1))
  let V : Fin (m + 1) ⊕ Fin (m + u) → (A → ℝ) := Sum.elim X Y
  have answer (v w : List Bool) (lo : 0 < v.length + w.length)
      (hi : v.length + w.length ≤ 2 * m + u) :
      stochObserve M w (dist M v) = ((v.count true : ℝ) + w.count true) / (v.length + w.length) := by
    rw [stochObs, good _ (List.length_pos_iff.mp (by simpa using lo)) (by simpa using hi)]
    simp [mean]
  have independent : LinearIndependent ℝ V := by
    rw [Fintype.linearIndependent_iff]
    intro c hc i
    have test (L : (A → ℝ) →ₗ[ℝ] ℝ) :
        (∑ k, c (.inl k) * L (X k)) + ∑ k, c (.inr k) * L (Y k) = 0 := by
      have := congrArg L hc
      simpa [Fintype.sum_sum_type, V] using this
    have hsum : ∑ k : Fin (m + 1), c (.inl k) = 0 := by
      let L : (A → ℝ) →ₗ[ℝ] ℝ := ∑ i : A, LinearMap.proj i
      have lm (v : A → ℝ) : L v = ∑ i, v i := by simp [L, LinearMap.sum_apply]
      have lx (k) : L (X k) = 1 := (lm _).trans (total_dist M _)
      have ly (k) : L (Y k) = 0 := by simp [Y, lm, total_dist]
      simpa [lx, ly] using test L
    have corr (j : Fin m) : ∑ k : Fin (m + 1), c (.inl k) / ((k.val : ℝ) + u + 1 + j.val) = 0 := by
      let L := stochObserve M (single j.val) - stochObserve M (zeros (j.val + 1))
      have lx (k : Fin (m + 1)) : L (X k) = 1 / ((k.val : ℝ) + u + 1 + j.val) := by
        have hk := k.isLt; have hj := j.isLt
        simp only [L, X, LinearMap.sub_apply]
        rw [answer _ _ (by simp) (by simp; omega), answer _ _ (by simp) (by simp; omega)]
        simp
        ring_nf
      have ly (k : Fin (m + u)) : L (Y k) = 0 := by
        have hk := k.isLt; have hj := j.isLt
        simp only [L, Y, LinearMap.sub_apply, map_sub]
        repeat rw [answer _ _ (by simp) (by simp; omega)]
        simp
        ring
      simpa [lx, ly, div_eq_mul_inv] using test L
    have c₀ := cauchy_const_null u (fun k => c (.inl k)) hsum corr
    have c₁ : ∀ k : Fin (m + u), c (.inr k) = 0 := by
      apply hilbert_null (a := (1 : ℝ) + ((1 - u : ℕ) : ℝ)) (by positivity)
      intro j
      let L := stochObserve M (zeros (j.val + (1 - u)))
      have ly (k : Fin (m + u)) : L (Y k) = 1 / ((k.val : ℝ) + (1 + ((1 - u : ℕ) : ℝ)) + j.val) := by
        have hk := k.isLt; have hj := j.isLt
        simp only [L, Y, map_sub]
        rw [answer _ _ (by simp) (by simp; omega), answer _ _ (by simp) (by simp; omega)]
        simp
        ring_nf
      simpa [c₀, ly, div_eq_mul_inv] using test L
    cases i with
    | inl i => exact c₀ i
    | inr i => exact c₁ i
  have dim := independent.fintype_card_le_finrank
  change Fintype.card (Fin (m + 1) ⊕ Fin (m + u)) ≤ Module.finrank ℝ (A → ℝ) at dim
  simp at dim
  omega

/-- Stochastic normalization supplies one of the independent observations, forcing `H + 1 ≤ K`. -/
theorem states_ge_horizon_add_one (H K : ℕ) (good : Reaches H K) : H + 1 ≤ K := by
  obtain ⟨M, hm⟩ := good
  have he : 2 * (H / 2) + H % 2 = H := by omega
  have h := normalized_lower M (H / 2) (H % 2) (by omega) (by rwa [he])
  simpa [he] using h

private def rename {B : Type} [Fintype B] (e : B ≃ A) : Machine B where
  P b i j := M.P b (e i) (e j)
  init i := M.init (e i)
  read i := M.read (e i)
  nonneg b i j := M.nonneg b (e i) (e j)
  total b i := (e.sum_comp _).trans (M.total b (e i))
  initNonneg i := M.initNonneg (e i)
  initTotal := (e.sum_comp _).trans M.initTotal

private theorem rename_fit {B : Type} [Fintype B] (e : B ≃ A) {H : ℕ} (good : StochasticFits M H) :
    StochasticFits (rename M e) H := by
  have renamed (w : List Bool) : dist (rename M e) w = (dist M w) ∘ e := by
    induction w using List.reverseRecOn with
    | nil => rfl
    | append_singleton w b ih =>
      have hstep {D : Type} [Fintype D] (N : Machine D) :
          dist N (w ++ [b]) = vecMul (dist N w) (N.P b) := by simp [dist, List.foldl_append]
      rw [hstep, hstep, ih]
      funext j
      exact e.sum_comp (fun i => dist M w i * M.P b i (e j))
  intro w hn ht
  rw [renamed]
  change dotProduct ((dist M w) ∘ e) (M.read ∘ e) = _
  simpa using good w hn ht

private def atom {C : Type} [DecidableEq C] (s : C) : C → ℝ := Pi.single s 1

private def mix {C : Type} [DecidableEq C] (s t : C) (p : ℝ) : C → ℝ :=
  (1 - p) • atom s + p • atom t

private theorem mix_total {C : Type} [Fintype C] [DecidableEq C] (s t : C) (p : ℝ) :
    ∑ i, mix s t p i = 1 := by
  simp [mix, atom, Pi.single_apply, Finset.sum_add_distrib]

private theorem mix_nonnegative {C : Type} [DecidableEq C] (s t : C) {p : ℝ} (hp : 0 ≤ p)
    (hq : p ≤ 1) (j : C) : 0 ≤ mix s t p j := by
  simp only [mix, Pi.add_apply, Pi.smul_apply, smul_eq_mul, atom, Pi.single_apply]
  split_ifs <;> nlinarith

private theorem mix_twice {C : Type} [DecidableEq C] (s t : C) (p x y : ℝ) :
    (1 - p) • mix s t x + p • mix s t y = mix s t ((1 - p) * x + p * y) := by
  ext j
  simp only [mix, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
  ring

private def bit (b : Bool) : ℝ := if b then 1 else 0

private def chance (n : ℕ) (old b : Bool) : ℝ := ((n : ℝ) * bit old + bit b) / (n + 1)

private theorem chance_range (n : ℕ) (old b : Bool) :
    0 ≤ chance n old b ∧ chance n old b ≤ 1 := by
  constructor
  · cases old <;> cases b <;> simp [chance, bit] <;> positivity
  · apply (div_le_one (by positivity)).mpr
    cases old <;> cases b <;> simp [bit]; positivity

private def tag {H : ℕ} (hH : 0 < H) (n : ℕ) (b : Bool) : Fin H × Bool :=
  (⟨n % H, Nat.mod_lt _ hH⟩, b)

private def reservoir {H : ℕ} (hH : 0 < H) : Machine (Fin H × Bool) where
  P b s := mix (tag hH (s.1.val + 1) false) (tag hH (s.1.val + 1) true) (chance s.1.val s.2 b)
  init := atom (tag hH 0 false)
  read s := bit s.2
  nonneg b s := mix_nonnegative _ _ (chance_range _ _ _).1 (chance_range _ _ _).2
  total b s := mix_total _ _ _
  initNonneg i := by simp [atom, Pi.single_apply]; split_ifs <;> norm_num
  initTotal := by simp [atom, Pi.single_apply]

private theorem reservoir_dist {H : ℕ} (hH : 0 < H) (w : List Bool) (ht : w.length ≤ H) :
    dist (reservoir hH) w = mix (tag hH w.length false) (tag hH w.length true) (mean w) := by
  induction w using List.reverseRecOn with
  | nil => simp [dist, reservoir, mix, mean]
  | append_singleton w b ih =>
    have hn : w.length < H := by simpa using ht
    have st : dist (reservoir hH) (w ++ [b]) =
        vecMul (dist (reservoir hH) w) ((reservoir hH).P b) := by simp [dist, List.foldl_append]
    rw [st, ih hn.le]
    simp only [mix, atom, add_vecMul, smul_vecMul, Matrix.single_one_vecMul]
    change (1 - mean w) • mix _ _ (chance (w.length % H) false b) +
        mean w • mix _ _ (chance (w.length % H) true b) = _
    simp only [Nat.mod_eq_of_lt hn, List.length_append, List.length_singleton]
    have tagtime (c : Bool) : (tag hH w.length c).1.val = w.length := Nat.mod_eq_of_lt hn
    simp only [tagtime]
    rw [mix_twice]
    change mix _ _ _ = mix _ _ _
    congr 1
    cases b <;> simp [mean, chance, bit]
    all_goals by_cases hz : w.length = 0
    all_goals try { have : w = [] := List.length_eq_zero_iff.mp hz; simp [this] }
    all_goals field_simp <;> ring

/-- An internal time counter and a single sampled bit give a zero-one readout
with exact expectation at all stopping lengths up to `H`. -/
theorem bounded_reservoir (H : ℕ) (hH : 0 < H) : BoundedReaches H (2 * H) := by
  classical
  let e : Fin (2 * H) ≃ Fin H × Bool := (Fintype.equivFinOfCardEq (by simp [Nat.mul_comm])).symm
  refine ⟨rename (reservoir hH) e, ?_, rename_fit _ e ?_⟩
  · intro i
    change 0 ≤ bit (e i).2 ∧ bit (e i).2 ≤ 1
    cases (e i).2 <;> simp [bit]
  · intro w _ ht
    rw [reservoir_dist hH w ht]
    simp [mix, atom, add_dotProduct, smul_dotProduct, reservoir, bit, tag]

/-- Uniform-measure integral functional `p ↦ ∫_0^1 p(t) dt` on real polynomials. -/
def moment : ℝ[X] →ₗ[ℝ] ℝ where
  toFun p := ∫ t : ℝ in (0 : ℝ)..1, p.eval t
  map_add' p q := by
    simp only [eval_add]
    exact intervalIntegral.integral_add (p.continuous.intervalIntegrable _ _)
      (q.continuous.intervalIntegrable _ _)
  map_smul' a p := by simp [Polynomial.eval_smul, intervalIntegral.integral_const_mul]

private theorem mono_moment (k : ℕ) : moment (X ^ k) = 1 / ((k : ℝ) + 1) := by
  simp [moment, integral_pow]

private theorem moment_pos {p : ℝ[X]} (hp : p ≠ 0)
    (hn : ∀ x ∈ Ioo (0 : ℝ) 1, 0 ≤ p.eval x) : 0 < moment p := by
  have hex : ∃ x ∈ Ioo (0 : ℝ) 1, p.eval x ≠ 0 := by
    by_contra! h
    exact hp (p.eq_zero_of_infinite_isRoot ((Set.Ioo_infinite (by norm_num : (0 : ℝ) < 1)).mono h))
  obtain ⟨c, hc, hcn⟩ := hex
  have hclos (x : ℝ) (hx : x ∈ Icc (0 : ℝ) 1) : 0 ≤ p.eval x := by
    apply le_on_closure hn continuousOn_const p.continuous.continuousOn
    rwa [closure_Ioo (by norm_num : (0 : ℝ) ≠ 1)]
  have h := intervalIntegral.integral_lt_integral_of_continuousOn_of_le_of_exists_lt
    (by norm_num : (0 : ℝ) < 1) continuousOn_const p.continuous.continuousOn
    (fun x hx => hclos x ⟨hx.1.le, hx.2⟩) ⟨c, ⟨hc.1.le, hc.2.le⟩, lt_of_le_of_ne (hn c hc) hcn.symm⟩
  simpa [moment] using h

/-- An orthogonal polynomial of degree `n` has `n` distinct zeros strictly inside `(0, 1)`.
The polynomial weight `W` may vanish at finitely many interior points. -/
theorem interior_roots_of_orthogonal (n : ℕ) (W P : ℝ[X]) (hW : W ≠ 0) (hP : P ≠ 0)
    (hnW : ∀ x ∈ Ioo (0 : ℝ) 1, 0 ≤ W.eval x) (hdeg : P.natDegree = n)
    (horth : ∀ b : ℝ[X], b.natDegree < n → moment (W * P * b) = 0) :
    ∃ q : Fin n → ℝ, Function.Injective q ∧ ∀ i, q i ∈ Ioo (0 : ℝ) 1 ∧ P.eval (q i) = 0 := by
  classical
  induction n generalizing W P with
  | zero => exact ⟨Fin.elim0, Function.injective_of_subsingleton _, fun i => i.elim0⟩
  | succ n ih =>
    have hzero : moment (W * P) = 0 := by simpa using horth 1 (by simp)
    have hneg : ∃ x ∈ Ioo (0 : ℝ) 1, P.eval x < 0 := by
      by_contra! h
      have hpos := moment_pos (mul_ne_zero hW hP)
        (fun x hx => by rw [eval_mul]; exact mul_nonneg (hnW x hx) (h x hx))
      linarith
    have hpos : ∃ x ∈ Ioo (0 : ℝ) 1, 0 < P.eval x := by
      by_contra! h
      have hp := moment_pos (neg_ne_zero.mpr (mul_ne_zero hW hP))
        (fun x hx => by
          simpa using neg_nonneg.mpr (mul_nonpos_of_nonneg_of_nonpos (hnW x hx) (h x hx)))
      rw [map_neg, hzero, neg_zero] at hp
      exact lt_irrefl _ hp
    obtain ⟨a, ha, ha'⟩ := hneg
    obtain ⟨b, hb, hb'⟩ := hpos
    obtain ⟨r, hr, hroot⟩ := isPreconnected_Ioo.intermediate_value ha hb P.continuous.continuousOn
      (show (0 : ℝ) ∈ Icc (P.eval a) (P.eval b) from ⟨ha'.le, hb'.le⟩)
    obtain ⟨Q, hQ⟩ := dvd_iff_isRoot.mpr hroot
    let L : ℝ[X] := X - C r
    have hL : L ≠ 0 := X_sub_C_ne_zero r
    have hQ0 : Q ≠ 0 := by intro hz; simp [hz] at hQ; exact hP hQ
    have hdQ : Q.natDegree = n := by
      rw [hQ, natDegree_mul hL hQ0, natDegree_X_sub_C] at hdeg
      omega
    have Qorth (b : ℝ[X]) (hb : b.natDegree < n) : moment ((W * L ^ 2) * Q * b) = 0 := by
      have hd : (L * b).natDegree < n + 1 := by
        have := natDegree_mul_le (p := L) (q := b)
        change (X - C r).natDegree + b.natDegree ≥ _ at this
        rw [natDegree_X_sub_C] at this
        omega
      have he : (W * L ^ 2) * Q * b = W * P * (L * b) := by rw [hQ]; dsimp [L]; ring
      rw [he, horth _ hd]
    obtain ⟨q, hqi, hqr⟩ := ih (W * L ^ 2) Q (mul_ne_zero hW (pow_ne_zero _ hL)) hQ0
      (fun x hx => by simp only [eval_mul, eval_pow]; exact mul_nonneg (hnW x hx) (sq_nonneg _))
      hdQ Qorth
    have distinct : r ∉ Set.range q := by
      rintro ⟨i, hi⟩
      have hqr0 : Q.eval r = 0 := hi ▸ (hqr i).2
      obtain ⟨V, hV⟩ := dvd_iff_isRoot.mpr hqr0
      have hv : V ≠ 0 := by intro hz; simp [hz] at hV; exact hQ0 hV
      have hd : V.natDegree < n + 1 := by
        rw [hV, natDegree_mul hL hv, natDegree_X_sub_C] at hdQ
        omega
      have hstrict := moment_pos (p := W * L ^ 2 * V ^ 2)
        (mul_ne_zero (mul_ne_zero hW (pow_ne_zero _ hL)) (pow_ne_zero _ hv))
        (fun x hx => by simp only [eval_mul, eval_pow]; positivity [hnW x hx])
      have he : W * L ^ 2 * V ^ 2 = W * P * V := by rw [hQ, hV]; dsimp [L]; ring
      rw [he, horth _ hd] at hstrict
      exact lt_irrefl _ hstrict
    refine ⟨Fin.cons r q, Fin.cons_injective_iff.mpr ⟨distinct, hqi⟩, ?_⟩
    intro i
    refine Fin.cases ⟨hr, hroot⟩ (fun j => ?_) i
    simp only [Fin.cons_succ]
    exact ⟨(hqr j).1, by rw [hQ, eval_mul, (hqr j).2, mul_zero]⟩

/-- Gaussian quadrature for uniform measure on `[0, 1]` through degree `2m - 1`.
The orthogonal polynomial roots belong to the open interval `(0, 1)`. -/
theorem gaussian_moments (m : ℕ) (hm : 0 < m) :
    ∃ w q : Fin m → ℝ, (∀ i, 0 ≤ w i ∧ 0 < q i ∧ q i < 1) ∧
      ∀ k < 2 * m, ∑ i, w i * q i ^ k = 1 / ((k : ℝ) + 1) := by
  classical
  let H := hilbert m 1
  let y (i : Fin m) := 1 / ((m : ℝ) + i.val + 1)
  let u := H⁻¹ *ᵥ y
  let U := ofFn m u
  let P := (X : ℝ[X]) ^ m - U
  have hU : U.natDegree < m := ofFn_natDegree_lt hm u
  have hdeg : P.natDegree = m := by
    apply le_antisymm
    · exact (natDegree_sub_le ..).trans (by simp [hU.le])
    · apply le_natDegree_of_ne_zero
      simp [P, coeff_eq_zero_of_natDegree_lt hU]
  have hP : P ≠ 0 := by intro e; simp [e] at hdeg; omega
  have solve : H *ᵥ u = y := by
    dsimp only [u]
    rw [mulVec_mulVec,
      mul_nonsing_inv _ (isUnit_iff_ne_zero.mpr (hilbert_det_ne_zero _ 1 zero_lt_one)), one_mulVec]
  have orth (k : ℕ) (hk : k < m) : moment (P * X ^ k) = 0 := by
    let i : Fin m := ⟨k, hk⟩
    have evalU : moment (U * X ^ k) = (H *ᵥ u) i := by
      simp only [U, ofFn_eq_sum_monomial, Finset.sum_mul, map_sum, ← C_mul_X_pow_eq_monomial,
        smul_mul_assoc, ← pow_add, ← smul_eq_C_mul, map_smul, smul_eq_mul, mono_moment]
      apply Finset.sum_congr rfl
      intro j _
      change u j * (1 / (((j.val + k : ℕ) : ℝ) + 1)) = 1 / ((k : ℝ) + (1 + (j.val : ℝ))) * u j
      push_cast; ring
    rw [show P * X ^ k = X ^ (m + k) - U * X ^ k by dsimp [P]; rw [pow_add]; ring,
      map_sub, evalU, solve, mono_moment]
    simp [y, i]
  have zero (b : ℝ[X]) (hb : b.natDegree < m) : moment (P * b) = 0 := by
    let L := moment.comp (LinearMap.mulLeft ℝ P)
    change L b = 0
    rw [b.as_sum_range_C_mul_X_pow]
    simp only [← smul_eq_C_mul, map_sum, map_smul, smul_eq_mul]
    apply Finset.sum_eq_zero
    intro k hk
    have h : L (X ^ k) = 0 := orth k (by have := Finset.mem_range.mp hk; omega)
    rw [h, mul_zero]
  obtain ⟨q, hi, hq⟩ := interior_roots_of_orthogonal m 1 P one_ne_zero hP (by simp)
    hdeg (fun b hb => by simpa using zero b hb)
  let w (i : Fin m) := moment (Lagrange.basis univ q i)
  have quad (p : ℝ[X]) (hp : p.natDegree < 2 * m) : moment p = ∑ i, w i * p.eval (q i) := by
    let b := p % P
    let a := p / P
    have sp : P * a + b = p := EuclideanDomain.div_add_mod p P
    have hb : b.natDegree < m := hdeg ▸ natDegree_mod_lt p (by omega : P.natDegree ≠ 0)
    have ha : a.natDegree < m := by
      by_cases he : a = 0
      · simpa [he] using hm
      have hl : P * a = p - b := by rw [← sp]; ring
      have h := natDegree_sub_le p b
      rw [← hl, natDegree_mul hP he, hdeg] at h
      omega
    have interp := Lagrange.eq_interpolate (f := b) (s := univ) hi.injOn
      (by simpa using (degree_le_natDegree (p := b)).trans_lt (by exact_mod_cast hb))
    have fb : moment b = ∑ i, w i * b.eval (q i) := by
      conv_lhs => rw [interp]
      simp only [Lagrange.interpolate_apply, ← smul_eq_C_mul, map_sum, map_smul, smul_eq_mul, w]
      exact Finset.sum_congr rfl fun _ _ => mul_comm ..
    rw [← sp, map_add, zero _ ha, zero_add, fb]
    exact Finset.sum_congr rfl fun i _ => by simp [(hq i).2]
  have pos (i : Fin m) : 0 ≤ w i := by
    let L := Lagrange.basis univ q i
    have hL : L.natDegree = m - 1 := by
      simpa [L] using Lagrange.natDegree_basis hi.injOn (mem_univ i)
    have hr : 0 ≤ moment (L ^ 2) := by
      apply intervalIntegral.integral_nonneg (by norm_num : (0 : ℝ) ≤ 1)
      intro x _; simpa using sq_nonneg (L.eval x)
    rw [quad (L ^ 2) (by rw [natDegree_pow, hL]; omega)] at hr
    have les (j : Fin m) : L.eval (q j) = if j = i then 1 else 0 := by
      by_cases e : j = i
      · subst j; simp [L, Lagrange.eval_basis_self hi.injOn]
      · simp [L, e, Lagrange.eval_basis_of_ne (Ne.symm e) (mem_univ _)]
    simpa [eval_pow, les, apply_ite, Finset.sum_ite_eq'] using hr
  exact ⟨w, q, fun i => ⟨pos i, (hq i).1⟩, fun k hk => by
    simpa [mono_moment] using (quad (X ^ k) (by simpa using hk)).symm⟩

private abbrev Phase (m : ℕ) := Fin m ⊕ (Fin m ⊕ Unit)
private abbrev src {m : ℕ} (i : Fin m) : Phase m := .inl i
private abbrev flag {m : ℕ} (i : Fin m) : Phase m := .inr (.inl i)
private abbrev sink (m : ℕ) : Phase m := .inr (.inr ())

private def phaseRow {m : ℕ} (q : Fin m → ℝ) (b : Bool) : Phase m → Phase m → ℝ
  | .inl i => mix (if b then flag i else sink m) (src i) (q i)
  | .inr (.inl i) => mix (sink m) (flag i) (q i)
  | .inr (.inr _) => atom (sink m)

private def phaseRead {m : ℕ} (q : Fin m → ℝ) : Phase m → ℝ
  | .inr (.inl i) => 1 / (1 - q i)
  | _ => 0

private def phaseMachine {m : ℕ} (w q : Fin m → ℝ) (h : ∀ i, 0 ≤ w i ∧ 0 < q i ∧ q i < 1)
    (hw : ∑ i, w i = 1) : Machine (Phase m) where
  P := phaseRow q
  init := Sum.elim w (fun _ => 0)
  read := phaseRead q
  nonneg b s j := by
    rcases s with i | i | s
    · exact mix_nonnegative _ _ (h i).2.1.le (h i).2.2.le j
    · exact mix_nonnegative _ _ (h i).2.1.le (h i).2.2.le j
    · simp [phaseRow, atom, Pi.single_apply]; split_ifs <;> norm_num
  total b s := by
    rcases s with i | i | s
    · exact mix_total _ _ _
    · exact mix_total _ _ _
    · simp [phaseRow, atom, Pi.single_apply]
  initNonneg s := by rcases s with i | s; exact (h i).1; exact le_rfl
  initTotal := by simpa [Fintype.sum_sum_type] using hw

private theorem phase_src {m : ℕ} (q : Fin m → ℝ) (b : Bool) (v : Phase m → ℝ) (i : Fin m) :
    vecMul v (phaseRow q b) (src i) = v (src i) * q i := by
  cases b <;> simp [vecMul, dotProduct, Fintype.sum_sum_type, phaseRow, mix, atom, Pi.single_apply,
    mul_ite]

private theorem phase_flag {m : ℕ} (q : Fin m → ℝ) (b : Bool) (v : Phase m → ℝ) (i : Fin m) :
    vecMul v (phaseRow q b) (flag i) = v (flag i) * q i + v (src i) * (1 - q i) * bit b := by
  cases b <;> simp [vecMul, dotProduct, Fintype.sum_sum_type, phaseRow, mix, atom, Pi.single_apply,
    mul_ite, eq_comm, bit, add_comm]

/-- The positive phase realization has its flagged readout strictly above one. -/
theorem phase_fit {m : ℕ} (hm : 0 < m) (w q : Fin m → ℝ)
    (h : ∀ i, 0 ≤ w i ∧ 0 < q i ∧ q i < 1)
    (mom : ∀ k < 2 * m, ∑ i, w i * q i ^ k = 1 / ((k : ℝ) + 1)) :
    ∃ M : Machine (Fin m ⊕ (Fin m ⊕ Unit)), StochasticFits M (2 * m) ∧
      ∀ i : Fin m, 1 < M.read (.inr (.inl i)) := by
  have hw : ∑ i, w i = 1 := by simpa using mom 0 (by omega)
  let M := phaseMachine w q h hw
  refine ⟨M, ?_, ?_⟩
  · have law (v : List Bool) (i : Fin m) :
        dist M v (src i) = w i * q i ^ v.length ∧ dist M v (flag i) * q i =
          w i * (1 - q i) * (v.count true : ℝ) * q i ^ v.length := by
      induction v using List.reverseRecOn with
      | nil => simp [dist, M, phaseMachine]
      | append_singleton v b ih =>
        have st : dist M (v ++ [b]) = vecMul (dist M v) (phaseRow q b) := by
          simp [M, phaseMachine, dist, List.foldl_append]
        rw [st, phase_src, phase_flag, ih.1]
        simp only [List.length_append, List.length_singleton, pow_succ, List.count_append,
          Nat.cast_add]
        constructor
        · ring
        · cases b <;> simp [bit, ih.2] <;> ring
    intro v hv ht
    have hn : 0 < v.length := List.length_pos_iff.mpr hv
    let k := v.length - 1
    have hvk : v.length = k + 1 := by dsimp [k]; omega
    have hpart (i : Fin m) : dist M v (flag i) * (1 / (1 - q i)) =
        (v.count true : ℝ) * (w i * q i ^ k) := by
      have hq := (h i).2
      have eq := (law v i).2
      rw [hvk, pow_succ] at eq
      have hq0 : 1 - q i ≠ 0 := by linarith
      field_simp
      apply (mul_right_cancel₀ hq.1.ne' (b := q i))
      nlinarith
    change (∑ s, dist M v s * phaseRead q s) = mean v
    simp only [Fintype.sum_sum_type, phaseRead, mul_zero, Finset.sum_const_zero, add_zero, zero_add]
    change (∑ i, dist M v (flag i) * (1 / (1 - q i))) = _
    simp_rw [hpart]
    rw [← Finset.mul_sum, mom k (by omega)]
    simp [mean, hvk, div_eq_mul_inv]
  · intro i
    change 1 < 1 / (1 - q i)
    exact one_lt_one_div (by linarith [(h i).2.2]) (by linarith [(h i).2.1])

/-- Arbitrary real readouts attain the `H + 1` lower bound at every even
horizon `H = 2m`. The marked states in the positive realization have readout `> 1`. -/
theorem even_horizon_attained (m : ℕ) (hm : 0 < m) : Reaches (2 * m) (2 * m + 1) := by
  obtain ⟨w, q, h, mom⟩ := gaussian_moments m hm
  obtain ⟨M, hfit, _⟩ := phase_fit hm w q h mom
  let e : Fin (2 * m + 1) ≃ Phase m := (Fintype.equivFinOfCardEq (by simp [Phase]; omega)).symm
  exact ⟨rename M e, rename_fit M e hfit⟩

/-- Odd horizons admit an upper bound one state above the rank lower bound. -/
theorem odd_horizon_upper (m : ℕ) : Reaches (2 * m + 1) (2 * m + 3) := by
  have h := even_horizon_attained (m + 1) (by omega)
  rw [show 2 * (m + 1) + 1 = 2 * m + 3 by ring] at h
  obtain ⟨M, hm⟩ := h
  exact ⟨M, fun w hn ht => hm w hn (by omega)⟩

/-- The lower bound and the positive realization determine the exact minimum
for every nonempty even horizon, with arbitrary real readouts. -/
theorem even_least_states (m : ℕ) (hm : 0 < m) :
    IsLeast {K : ℕ | Reaches (2 * m) K} (2 * m + 1) :=
  ⟨even_horizon_attained m hm, fun K h => states_ge_horizon_add_one _ K h⟩

/-- At horizon one the bounded reservoir also meets the lower bound. -/
theorem one_least_states : IsLeast {K : ℕ | Reaches 1 K} 2 := by
  obtain ⟨M, _, fit⟩ := bounded_reservoir 1 (by omega)
  exact ⟨⟨M, fit⟩, fun K h => states_ge_horizon_add_one 1 K h⟩

end StochasticMeanStateBudget

/-! ## Part VII — Delayed-Query Softmax Widths & Arbitrary-Width Frame Realization -/

section SoftmaxQueryAndAllWidths

section QueryWidth

variable {Q E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]

/-- Thresholds attainable when the decoder receives a stored code and a subsequent query. -/
def rowAchievable (rows : Q → E) (m : ℕ) : Set ℝ :=
  {ε | ∃ (S : E →ₗ[ℝ] (Fin m → ℝ)) (D : (Fin m → ℝ) → Q → ℝ),
    ∀ v, ‖v‖ ≤ 1 → ∀ q, |D (S v) q - inner ℝ (rows q) v| ≤ ε}

/-- For each query the discarded component of its row gives exactly the unavoidable error. -/
theorem fixed_encoder_iff (rows : Q → E) {m : ℕ} (S : E →ₗ[ℝ] (Fin m → ℝ)) (ε : ℝ) :
    (∃ D : (Fin m → ℝ) → Q → ℝ, ∀ v, ‖v‖ ≤ 1 → ∀ q, |D (S v) q - inner ℝ (rows q) v| ≤ ε) ↔
    ∀ q, ‖(LinearMap.ker S).starProjection (rows q)‖ ≤ ε := by
  let K := LinearMap.ker S
  constructor
  · rintro ⟨D, h⟩ q
    let a := rows q
    let p := K.starProjection a
    have he : 0 ≤ ε := (abs_nonneg _).trans (h 0 (by simp) q)
    by_cases hz : p = 0
    · change ‖p‖ ≤ ε
      simpa [hz] using he
    have hp : p ∈ K := (K.orthogonalProjectionOnto a).property
    have hpa : inner ℝ a p = ‖p‖ ^ 2 := by
      have hx := K.starProjection_inner_eq_zero a p hp
      rw [inner_sub_left] at hx
      change inner ℝ a p - inner ℝ p p = 0 at hx
      rwa [real_inner_self_eq_norm_sq, sub_eq_zero] at hx
    let v := ‖p‖⁻¹ • p
    have hv : ‖v‖ = 1 := by simp [v, norm_smul, hz]
    have hSv : S v = 0 := K.smul_mem _ hp
    have hav : inner ℝ a v = ‖p‖ := by
      rw [show v = ‖p‖⁻¹ • p from rfl, real_inner_smul_right, hpa]
      field_simp [norm_ne_zero_iff.mpr hz]
    have h₁ := h v hv.le q
    have h₂ := h (-v) (by simpa using hv.le) q
    change |D (S v) q - inner ℝ a v| ≤ ε at h₁
    change |D (S (-v)) q - inner ℝ a (-v)| ≤ ε at h₂
    rw [hSv, hav, abs_le] at h₁
    rw [map_neg, hSv, neg_zero, inner_neg_right, hav, abs_le] at h₂
    change ‖p‖ ≤ ε
    linarith [h₁.1, h₂.2]
  · intro h
    let D (z : Fin m → ℝ) (q : Q) :=
      inner ℝ (rows q - K.starProjection (rows q)) (Function.invFun S z)
    refine ⟨D, ?_⟩
    intro v hv q
    have hk : Function.invFun S (S v) - v ∈ K := by
      change S (_ - v) = 0
      rw [map_sub, Function.apply_invFun_apply (f := S) (a := v), sub_self]
    have hd : D (S v) q = inner ℝ (rows q - K.starProjection (rows q)) v := by
      have hx := K.starProjection_inner_eq_zero (rows q) _ hk
      rwa [inner_sub_right, sub_eq_zero] at hx
    rw [hd, inner_sub_left, sub_sub_cancel_left, abs_neg]
    exact (abs_real_inner_le_norm _ _).trans ((mul_le_mul_of_nonneg_left hv (norm_nonneg _)).trans
      (by simpa only [mul_one] using h q))

/-- Optimizing over all width-`m` summaries is exactly approximating the entire row family by
a single subspace of dimension at most `m`. The query type may be infinite. -/
theorem rowAchievable_iff_subspace (rows : Q → E) (m : ℕ) (ε : ℝ) :
    ε ∈ rowAchievable rows m ↔ ∃ W : Submodule ℝ E, Module.finrank ℝ W ≤ m ∧
      ∀ q, ‖rows q - W.starProjection (rows q)‖ ≤ ε := by
  constructor
  · rintro ⟨S, D, h⟩
    let K := LinearMap.ker S
    have hr := S.finrank_range_add_finrank_ker
    have hc := K.finrank_add_finrank_orthogonal
    have hd := S.range.finrank_le
    rw [Module.finrank_fin_fun] at hd
    refine ⟨Kᗮ, by dsimp [K] at *; omega, ?_⟩
    intro q
    have he : rows q - Kᗮ.starProjection (rows q) = K.starProjection (rows q) := by
      rw [sub_eq_iff_eq_add]
      exact (K.starProjection_add_starProjection_orthogonal _).symm
    rw [he]
    exact (fixed_encoder_iff rows S ε).mp ⟨D, h⟩ q
  · rintro ⟨W, hw, h⟩
    obtain ⟨A, hi⟩ : ∃ A : W →ₗ[ℝ] (Fin m → ℝ), Function.Injective A :=
      finrank_le_iff_exists_linearMap.mp (by simpa using hw)
    let S := A.comp W.orthogonalProjectionOnto.toLinearMap
    have hk : LinearMap.ker S = Wᗮ := by
      rw [show LinearMap.ker S = LinearMap.ker W.orthogonalProjectionOnto.toLinearMap from
        LinearMap.ker_comp_of_ker_eq_bot _ (LinearMap.ker_eq_bot.mpr hi)]
      exact W.ker_orthogonalProjectionOnto
    obtain ⟨D, hD⟩ := (fixed_encoder_iff rows S ε).mpr (by
      intro q
      rw [hk]
      have he : Wᗮ.starProjection (rows q) = rows q - W.starProjection (rows q) := by
        apply eq_sub_of_add_eq'
        exact W.starProjection_add_starProjection_orthogonal _
      simpa only [he] using h q)
    exact ⟨S, D, hD⟩

/-- Public standard coordinate keys let a vector query set its logits independently. -/
def freeRows (n : ℕ) (q : Fin n → ℝ) : EuclideanSpace ℝ (Fin n) :=
  WithLp.toLp 2 (fun i => rowSoftmax (fun (u : Fin n → ℝ) j => u j) q i)

/-- Coordinate queries are the limiting free-logit rows. -/
def vertex {n : ℕ} (i : Fin n) : EuclideanSpace ℝ (Fin n) := EuclideanSpace.single i 1

private theorem vertex_apply {n : ℕ} (i j : Fin n) :
    vertex i j = if j = i then 1 else 0 := by simp [vertex, PiLp.single_apply, eq_comm]

private theorem vertex_inner {n : ℕ} (v : EuclideanSpace ℝ (Fin n)) (i : Fin n) :
    inner ℝ (vertex i) v = v i := by simp [vertex, EuclideanSpace.inner_single_left]

theorem freeRows_inner {n : ℕ} (q : Fin n → ℝ) (v : EuclideanSpace ℝ (Fin n)) :
    inner ℝ (freeRows n q) v = ∑ i, rowSoftmax (fun (u : Fin n → ℝ) j => u j) q i * v i := by
  simp [PiLp.inner_apply, freeRows, mul_comm]

private theorem vertex_limiting_bound {n : ℕ} (i : Fin n)
    (K : Submodule ℝ (EuclideanSpace ℝ (Fin n))) {ε : ℝ}
    (h : ∀ q, ‖K.starProjection (freeRows n q)‖ ≤ ε) : ‖K.starProjection (vertex i)‖ ≤ ε := by
  let ones : EuclideanSpace ℝ (Fin n) := WithLp.toLp 2 (fun _ => 1)
  let curve (t : ℝ) := (1 / (1 + n * t)) • (vertex i + t • ones)
  have ha (t : ℝ) (ht : 0 < t) : ∃ q, freeRows n q = curve t := by
    let q (j : Fin n) := Real.log ((if j = i then 1 else 0) + t)
    have hcoord (j : Fin n) : Real.exp (q j) = (if j = i then 1 else 0) + t :=
      Real.exp_log (by split_ifs <;> positivity)
    refine ⟨q, ?_⟩
    ext j
    change Real.exp (q j) / (∑ a, Real.exp (q a)) =
      (1 / (1 + n * t)) * (vertex i j + t * 1)
    simp only [hcoord, Finset.sum_add_distrib, Finset.sum_ite_eq', Finset.mem_univ, if_true,
      Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, vertex_apply, mul_one]
    ring
  have hc : ContinuousAt curve 0 := by
    dsimp [curve]
    fun_prop (disch := norm_num)
  have hlim := (K.starProjection.continuous.continuousAt.comp hc).norm.tendsto
  change Filter.Tendsto (fun t => ‖K.starProjection (curve t)‖) _ _ at hlim
  have hz : curve 0 = vertex i := by simp [curve]
  have hh : ‖K.starProjection (curve 0)‖ ≤ ε := by
    apply le_of_tendsto (hlim.mono_left (nhdsWithin_le_nhds (s := Set.Ioi 0)))
    filter_upwards [self_mem_nhdsWithin] with t ht
    obtain ⟨q, he⟩ := ha t ht
    simpa only [← he] using h q
  rwa [hz] at hh

/-- Every softmax row is a convex combination of coordinate queries. Conversely, individual
coordinate queries can be approached by finite logits. They yield the same error thresholds. -/
theorem freeRows_iff_vertices {n m : ℕ} (hn : 0 < n) (ε : ℝ) :
    ε ∈ rowAchievable (freeRows n) m ↔ ε ∈ rowAchievable (@vertex n) m := by
  letI : Nonempty (Fin n) := ⟨⟨0, hn⟩⟩
  constructor
  · rintro ⟨S, D, h⟩
    have hp := (fixed_encoder_iff _ S ε).mp ⟨D, h⟩
    obtain ⟨D', hD'⟩ := (fixed_encoder_iff vertex S ε).mpr (fun i => vertex_limiting_bound i _ hp)
    exact ⟨S, D', hD'⟩
  · rintro ⟨S, D, h⟩
    let w (q : Fin n → ℝ) (i : Fin n) := rowSoftmax (fun (u : Fin n → ℝ) j => u j) q i
    have hw (q : Fin n → ℝ) (i : Fin n) : 0 ≤ w q i := by dsimp [w, rowSoftmax]; positivity
    have hsum (q : Fin n → ℝ) : ∑ i, w q i = 1 := by
      dsimp [w, rowSoftmax]
      rw [← Finset.sum_div, div_self (by positivity)]
    refine ⟨S, fun z q => ∑ i, w q i * D z i, ?_⟩
    intro v hv q
    rw [freeRows_inner]
    change |(∑ i, w q i * D (S v) i) - ∑ i, w q i * v i| ≤ ε
    rw [← Finset.sum_sub_distrib]
    calc
      _ ≤ ∑ i, |w q i * D (S v) i - w q i * v i| := Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ i, w q i * ε := Finset.sum_le_sum (fun i _ => by
        rw [← mul_sub, abs_mul, abs_of_nonneg (hw q i)]
        exact mul_le_mul_of_nonneg_left (by simpa only [vertex_inner] using h v hv i) (hw q i))
      _ = ε := by rw [← Finset.sum_mul, hsum, one_mul]

/-- Projection energy summed over all coordinate directions is the dimension of the subspace. -/
theorem vertex_projection_energy {n : ℕ} (K : Submodule ℝ (EuclideanSpace ℝ (Fin n))) :
    ∑ i, ‖K.starProjection (vertex i)‖ ^ 2 = Module.finrank ℝ K := by
  let b := stdOrthonormalBasis ℝ K
  calc
    _ = ∑ i : Fin n, ∑ j : Fin (Module.finrank ℝ K), ((b j : EuclideanSpace ℝ (Fin n)) i) ^ 2 := by
      apply Finset.sum_congr rfl
      intro i _
      change ‖K.orthogonalProjectionOnto (vertex i)‖ ^ 2 = _
      rw [← b.sum_sq_inner_left]
      simp only [Submodule.inner_orthogonalProjectionOnto_eq_of_mem_right, vertex_inner]
    _ = ∑ j : Fin (Module.finrank ℝ K), ‖(b j : EuclideanSpace ℝ (Fin n))‖ ^ 2 := by
      rw [Finset.sum_comm]
      apply Finset.sum_congr rfl
      intro j _
      exact (EuclideanSpace.real_norm_sq_eq _).symm
    _ = _ := by
      change (∑ j : Fin (Module.finrank ℝ K), ‖b j‖ ^ 2) = _
      simp [b.orthonormal.norm_eq_one]

/-- For unrestricted queries against standard coordinate keys, every width-`m` encoder pays the
coordinate-width lower bound, even allowing arbitrary nonlinear decoders and unbounded logits. -/
theorem freeRows_trace_floor {n m : ℕ} (hn : 0 < n) {ε : ℝ} (h : ε ∈ rowAchievable (freeRows n) m) :
    Real.sqrt (1 - (m : ℝ) / n) ≤ ε := by
  obtain ⟨S, D, hD⟩ := (freeRows_iff_vertices hn ε).mp h
  let K := LinearMap.ker S
  have hp := (fixed_encoder_iff vertex S ε).mp ⟨D, hD⟩
  have he := (norm_nonneg _).trans (hp ⟨0, hn⟩)
  have htr : (Module.finrank ℝ K : ℝ) ≤ n * ε ^ 2 := by
    rw [← vertex_projection_energy]
    calc
      _ ≤ ∑ _ : Fin n, ε ^ 2 := Finset.sum_le_sum (fun i _ => pow_le_pow_left₀ (norm_nonneg _) (hp i) 2)
      _ = _ := by simp
  have hr := S.finrank_range_add_finrank_ker
  have hdim := S.range.finrank_le
  simp only [Module.finrank_fin_fun, finrank_euclideanSpace_fin] at hr hdim
  have hnk : n ≤ m + Module.finrank ℝ K := by dsimp [K]; omega
  have hh : (n : ℝ) ≤ m + (Module.finrank ℝ K : ℝ) := by exact_mod_cast hnk
  apply (Real.sqrt_le_iff).mpr
  refine ⟨he, ?_⟩
  have hn' : 0 < (n : ℝ) := by exact_mod_cast hn
  field_simp [hn'.ne']
  nlinarith

private def flatUnit (n : ℕ) : EuclideanSpace ℝ (Fin n) :=
  WithLp.toLp 2 (fun _ => (Real.sqrt n)⁻¹)

private theorem flatUnit_norm {n : ℕ} (hn : 0 < n) : ‖flatUnit n‖ = 1 := by
  have hp : (0 : ℝ) < n := by exact_mod_cast hn
  have he := EuclideanSpace.real_norm_sq_eq (flatUnit n)
  simp only [flatUnit, WithLp.ofLp_toLp, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
    nsmul_eq_mul, inv_pow, Real.sq_sqrt hp.le, mul_inv_cancel₀ hp.ne'] at he
  change ‖flatUnit n‖ ^ 2 = 1 at he
  nlinarith [norm_nonneg (flatUnit n)]

private theorem flat_projection_norm {n : ℕ} (hn : 0 < n) (i : Fin n) :
    ‖(ℝ ∙ flatUnit n).starProjection (vertex i)‖ = 1 / Real.sqrt n := by
  rw [Submodule.starProjection_unit_singleton ℝ (flatUnit_norm hn), norm_smul, flatUnit_norm hn,
    mul_one, real_inner_comm, vertex_inner]
  simp [flatUnit, one_div, Real.sqrt_nonneg]

/-- With one hidden direction, subtracting the common value component attains the lower bound
for the entire continuum of free-logit queries. -/
theorem freeRows_codimension_one {n : ℕ} (hn : 0 < n) :
    IsLeast (rowAchievable (freeRows n) (n - 1)) (1 / Real.sqrt n) := by
  let L := ℝ ∙ flatUnit n
  have hp : (0 : ℝ) < n := by exact_mod_cast hn
  have hL : Module.finrank ℝ L = 1 := finrank_span_singleton (by
    intro hz
    have hu := flatUnit_norm hn
    rw [hz, norm_zero] at hu
    norm_num at hu)
  constructor
  · apply (freeRows_iff_vertices hn _).mpr
    apply (rowAchievable_iff_subspace _ _ _).mpr
    have hd := L.finrank_add_finrank_orthogonal
    rw [finrank_euclideanSpace_fin, hL] at hd
    refine ⟨Lᗮ, by omega, ?_⟩
    intro i
    have he : vertex i - Lᗮ.starProjection (vertex i) = L.starProjection (vertex i) :=
      sub_eq_of_eq_add (L.starProjection_add_starProjection_orthogonal _).symm
    rw [he]
    exact (flat_projection_norm hn i).le
  · intro ε hε
    have hl := freeRows_trace_floor hn hε
    have hv : Real.sqrt (1 - ((n - 1 : ℕ) : ℝ) / n) = 1 / Real.sqrt n := by
      rw [Nat.cast_sub (by omega : 1 ≤ n), Nat.cast_one, one_div, ← Real.sqrt_inv]
      congr 1
      field_simp
      ring
    rwa [hv] at hl

/-- One stored number for all independently settable logits is optimally the common component.
Each vertex loses squared length `1 - 1 / n` after projection onto that line. -/
theorem freeRows_one_number {n : ℕ} (hn : 0 < n) :
    IsLeast (rowAchievable (freeRows n) 1) (Real.sqrt (1 - 1 / n)) := by
  let L := ℝ ∙ flatUnit n
  have hp : (0 : ℝ) < n := by exact_mod_cast hn
  have hn1 : 1 ≤ (n : ℝ) := by exact_mod_cast hn
  have hsq := Real.sq_sqrt hp.le
  constructor
  · apply (freeRows_iff_vertices hn _).mpr
    apply (rowAchievable_iff_subspace _ _ _).mpr
    have hL : Module.finrank ℝ L ≤ 1 := by
      simpa using (finrank_span_le_card ({flatUnit n} : Set (EuclideanSpace ℝ (Fin n))))
    refine ⟨L, hL, ?_⟩
    intro i
    have he := L.norm_sq_eq_add_norm_sq_starProjection (vertex i)
    have hflat : ‖L.starProjection (vertex i)‖ = 1 / Real.sqrt n := flat_projection_norm hn i
    have hvis : ‖vertex i‖ = 1 := by simp [vertex]
    rw [hvis, hflat] at he
    have hres : vertex i - L.starProjection (vertex i) = Lᗮ.starProjection (vertex i) :=
      sub_eq_of_eq_add' (L.starProjection_add_starProjection_orthogonal _).symm
    rw [hres]
    apply le_of_sq_le_sq _ (Real.sqrt_nonneg _)
    rw [Real.sq_sqrt (sub_nonneg.mpr ((div_le_one hp).mpr hn1))]
    rw [div_pow, hsq, one_pow] at he
    linarith
  · intro ε hε
    simpa using freeRows_trace_floor hn hε

/-- Normalized scalar attention weights, with query labels indexing rows. -/
def softmaxWeights {n : ℕ} (q k : Fin n → ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  Matrix.of fun i j => rowSoftmax (fun a b => q a * k b) i j

/-- Two fixed keys `0, log 3` queried at `-1, 1`. -/
def twoKeyResponse : EuclideanSpace ℝ (Fin 2) →ₗ[ℝ] EuclideanSpace ℝ (Fin 2) :=
  Matrix.toEuclideanLin (softmaxWeights (fun i => if i = 0 then -1 else 1)
    (fun j => if j = 0 then 0 else Real.log 3))

/-- All uniform Euclidean errors attainable on the closed unit ball with a width-`m` linear summary. -/
def achievable {F : Type*} [NormedAddCommGroup F] [InnerProductSpace ℝ F] [FiniteDimensional ℝ F]
    (T : E →ₗ[ℝ] F) (m : ℕ) : Set ℝ :=
  {ε | ∃ (S : E →ₗ[ℝ] (Fin m → ℝ)) (D : (Fin m → ℝ) → F),
    ∀ v, ‖v‖ ≤ 1 → ‖D (S v) - T v‖ ≤ ε}

private theorem twoKey_apply (v : EuclideanSpace ℝ (Fin 2)) :
    twoKeyResponse v 0 = (3 * v 0 + v 1) / 4 ∧
    twoKeyResponse v 1 = (v 0 + 3 * v 1) / 4 := by
  have hlog : Real.exp (Real.log 3) = 3 := Real.exp_log (by norm_num)
  constructor <;>
    simp [twoKeyResponse, Matrix.toEuclideanLin, Matrix.toLpLin_apply, softmaxWeights,
      rowSoftmax, Fin.sum_univ_two, Real.exp_neg, hlog] <;> ring

omit [FiniteDimensional ℝ E] in
private theorem antipodal_bound {F Z : Type*} [NormedAddCommGroup F] [InnerProductSpace ℝ F]
    (T : E →ₗ[ℝ] F) (S : E → Z) (D : Z → F)
    {v : E} (hf : S v = S (-v)) {ε : ℝ} (hp : ‖D (S v) - T v‖ ≤ ε)
    (hn : ‖D (S (-v)) - T (-v)‖ ≤ ε) : ‖T v‖ ≤ ε := by
  have h : 2 * ‖T v‖ ≤ ‖D (S v) - T v‖ + ‖D (S (-v)) - T (-v)‖ := by
    calc
      2 * ‖T v‖ = ‖T v - T (-v)‖ := by
        rw [map_neg, sub_neg_eq_add, ← two_smul ℝ, norm_smul]
        norm_num
      _ ≤ ‖T v - D (S v)‖ + ‖D (S v) - T (-v)‖ := norm_sub_le_norm_sub_add_norm_sub _ _ _
      _ = _ := by rw [norm_sub_rev (T v), ← hf]
  linarith

/-- With one stored scalar, the exact least Euclidean error for `twoKeyResponse` is `1/2`. -/
theorem two_key_one_scalar_isLeast : IsLeast (achievable twoKeyResponse 1) (1 / 2) := by
  constructor
  · let a : EuclideanSpace ℝ (Fin 2) →ₗ[ℝ] ℝ :=
      (EuclideanSpace.proj 0).toLinearMap + (EuclideanSpace.proj 1).toLinearMap
    refine ⟨LinearMap.pi (fun _ => a),
      fun z => WithLp.toLp 2 (fun _ : Fin 2 => z 0 / 2), ?_⟩
    intro v hv
    have hv2 : v 0 ^ 2 + v 1 ^ 2 ≤ 1 := by
      have hh := pow_le_pow_left₀ (norm_nonneg v) hv 2
      simpa only [one_pow, EuclideanSpace.real_norm_sq_eq, Fin.sum_univ_two] using hh
    obtain ⟨h0, h1⟩ := twoKey_apply v
    apply le_of_sq_le_sq _ (by norm_num)
    rw [EuclideanSpace.real_norm_sq_eq, Fin.sum_univ_two]
    change ((v 0 + v 1) / 2 - twoKeyResponse v 0) ^ 2 +
      ((v 0 + v 1) / 2 - twoKeyResponse v 1) ^ 2 ≤ _
    rw [h0, h1]
    nlinarith [sq_nonneg (v 0 + v 1)]
  · rintro ε ⟨S, D, h⟩
    have hker : LinearMap.ker S ≠ ⊥ := LinearMap.ker_ne_bot_of_finrank_lt (by simp)
    obtain ⟨z, hz, hnz⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hker
    let v : EuclideanSpace ℝ (Fin 2) := ‖z‖⁻¹ • z
    have hv : ‖v‖ = 1 := by simp [v, norm_smul, hnz]
    have hk : S v = 0 := by
      change S (‖z‖⁻¹ • z) = 0
      rw [map_smul, show S z = 0 from hz, smul_zero]
    have hbound := antipodal_bound twoKeyResponse S D (by rw [map_neg, hk, neg_zero])
      (h v hv.le) (h (-v) (by simpa using hv.le))
    refine le_trans ?_ hbound
    apply le_of_sq_le_sq _ (norm_nonneg _)
    obtain ⟨h0, h1⟩ := twoKey_apply v
    have hv2 := EuclideanSpace.real_norm_sq_eq v
    rw [hv, Fin.sum_univ_two] at hv2
    rw [EuclideanSpace.real_norm_sq_eq, Fin.sum_univ_two, h0, h1]
    nlinarith [sq_nonneg (v 0 + v 1)]

/-- The fixed two-key head has sharp individual error `1 / (2√2)` for one stored scalar. -/
theorem two_key_individual_isLeast :
    IsLeast {ε : ℝ | ∃ (S : EuclideanSpace ℝ (Fin 2) →ₗ[ℝ] (Fin 1 → ℝ))
      (D : (Fin 1 → ℝ) → Fin 2 → ℝ), ∀ v, ‖v‖ ≤ 1 → ∀ i,
      |D (S v) i - twoKeyResponse v i| ≤ ε} (1 / (2 * Real.sqrt 2)) := by
  have hs := Real.sqrt_pos.mpr (by norm_num : (0 : ℝ) < 2)
  have hh := Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)
  constructor
  · let a : EuclideanSpace ℝ (Fin 2) →ₗ[ℝ] ℝ :=
      (EuclideanSpace.proj 0).toLinearMap + (EuclideanSpace.proj 1).toLinearMap
    refine ⟨LinearMap.pi (fun _ => a), fun z _ => z 0 / 2, ?_⟩
    intro v hv i
    have hv2 : v 0 ^ 2 + v 1 ^ 2 ≤ 1 := by
      have hb := pow_le_pow_left₀ (norm_nonneg v) hv 2
      simpa only [one_pow, EuclideanSpace.real_norm_sq_eq, Fin.sum_univ_two] using hb
    have hlog : Real.exp (Real.log 3) = 3 := Real.exp_log (by norm_num)
    apply le_of_sq_le_sq _ (by positivity)
    rw [sq_abs, div_pow, mul_pow, hh]
    change ((v 0 + v 1) / 2 - twoKeyResponse v i) ^ 2 ≤ _
    fin_cases i <;>
      simp [twoKeyResponse, Matrix.toEuclideanLin, Matrix.toLpLin_apply, softmaxWeights,
        rowSoftmax, Fin.sum_univ_two, Real.exp_neg, hlog] <;> nlinarith [sq_nonneg (v 0 + v 1)]
  · rintro ε ⟨S, D, h⟩
    have he := (abs_nonneg _).trans (h 0 (by simp) 0)
    have hu : Real.sqrt 2 * ε ∈ achievable twoKeyResponse 1 := by
      refine ⟨S, fun z => WithLp.toLp 2 (D z), ?_⟩
      intro v hv
      apply le_of_sq_le_sq _ (mul_nonneg hs.le he)
      rw [EuclideanSpace.real_norm_sq_eq, Fin.sum_univ_two, mul_pow, hh]
      have h0 := pow_le_pow_left₀ (abs_nonneg _) (h v hv 0) 2
      have h1 := pow_le_pow_left₀ (abs_nonneg _) (h v hv 1) 2
      rw [sq_abs] at h0 h1
      change (D (S v) 0 - twoKeyResponse v 0) ^ 2 + (D (S v) 1 - twoKeyResponse v 1) ^ 2 ≤ _
      linarith
    have hl := two_key_one_scalar_isLeast.2 hu
    apply (div_le_iff₀ (by positivity : 0 < 2 * Real.sqrt 2)).mpr
    linarith

/-- When the number of possible values is a multiple of the storage width, disjoint equal-sized
group means are minimax optimal for the entire family of independent-logit softmax queries. -/
theorem freeRows_equal_groups (m k : ℕ) (hm : 0 < m) (hk : 0 < k) :
    IsLeast (rowAchievable (freeRows (m * k)) m) (Real.sqrt (1 - 1 / k)) := by
  let e : Fin m × Fin k ≃ Fin (m * k) := finProdFinEquiv
  let row (g : Fin m) : EuclideanSpace ℝ (Fin (m * k)) := WithLp.toLp 2
    (fun i => if (e.symm i).1 = g then (k : ℝ)⁻¹ else 0)
  have hk' : (0 : ℝ) < k := by exact_mod_cast hk
  have hm' : (0 : ℝ) < m := by exact_mod_cast hm
  have hr (g : Fin m) : ‖row g‖ ^ 2 = (k : ℝ)⁻¹ := by
    rw [EuclideanSpace.real_norm_sq_eq, ← e.sum_comp]
    simp only [row, Equiv.symm_apply_apply, Fintype.sum_prod_type]
    simp
    field_simp
  constructor
  · apply (freeRows_iff_vertices (Nat.mul_pos hm hk) _).mpr
    refine ⟨LinearMap.pi (fun g => innerₛₗ ℝ (row g)), fun z i => z (e.symm i).1, ?_⟩
    intro v hv i
    let g := (e.symm i).1
    change |inner ℝ (row g) v - inner ℝ (vertex i) v| ≤ _
    rw [← inner_sub_left]
    have ha : ‖row g - vertex i‖ ^ 2 = 1 - 1 / k := by
      rw [norm_sub_sq_real, hr, real_inner_comm, vertex_inner]
      have hi : row g i = (k : ℝ)⁻¹ := by simp [row, g]
      simp [hi, vertex, one_div]
      ring
    have hb : ‖row g - vertex i‖ = Real.sqrt (1 - 1 / k) := by
      rw [← ha, Real.sqrt_sq (norm_nonneg _)]
    exact (abs_real_inner_le_norm _ _).trans ((mul_le_mul_of_nonneg_left hv (norm_nonneg _)).trans
      (by simpa only [mul_one] using hb.le))
  · intro ε hε
    have hl := freeRows_trace_floor (Nat.mul_pos hm hk) hε
    have hh : (m : ℝ) / ((m * k : ℕ) : ℝ) = 1 / k := by push_cast; field_simp
    rwa [hh] at hl

end QueryWidth

section AllWidths

private abbrev Euc (m : ℕ) := EuclideanSpace ℝ (Fin m)

private def Parseval {G : Type*} [Fintype G] {m : ℕ} (f : G → Euc m) : Prop :=
  ∀ z, ∑ i, (inner ℝ (f i) z) ^ 2 = ‖z‖ ^ 2

private theorem pair_sum {G : Type*} [Fintype G] {i j : G} (hij : i ≠ j)
    (f g : G → ℝ) (hp : f i + f j = g i + g j)
    (ho : ∀ k, k ≠ i → k ≠ j → f k = g k) : ∑ k, f k = ∑ k, g k := by
  classical
  let A : Finset G := {i, j}
  rw [← Finset.sum_add_sum_compl A f, ← Finset.sum_add_sum_compl A g]
  congr 1
  · simpa [A, hij] using hp
  · apply Finset.sum_congr rfl
    intro k hk
    have h : k ≠ i ∧ k ≠ j := by simpa [A] using hk
    exact ho k h.1 h.2

private theorem zero_one_sum {G : Type*} [DecidableEq G] (A : Finset G) (d : G → ℝ)
    (h : ∀ i ∈ A, d i = 0 ∨ d i = 1) :
    ∑ i ∈ A, d i = ((A.filter fun i => d i = 1).card : ℝ) := by
  classical
  calc
    ∑ i ∈ A, d i = ∑ i ∈ A, (if d i = 1 then (1 : ℝ) else 0) := by
      apply Finset.sum_congr rfl
      intro i hi
      rcases h i hi with e | e <;> simp [e]
    _ = _ := by simp [Finset.sum_boole]

private theorem endpoint_frame {G : Type*} [Fintype G] {m : ℕ} (d : G → ℝ)
    (h : ∀ i, d i = 0 ∨ d i = 1) (hs : ∑ i, d i = m) :
    ∃ f : G → Euc m, Parseval f ∧ ∀ i, ‖f i‖ ^ 2 = d i := by
  classical
  let B := Finset.univ.filter fun i => d i = 1
  have hb : B.card = m := by
    exact_mod_cast (zero_one_sum Finset.univ d (fun i _ => h i)).symm.trans hs
  let b := B.equivFinOfCardEq hb
  let f (i : G) : Euc m := if hi : i ∈ B then EuclideanSpace.single (b ⟨i, hi⟩) 1 else 0
  refine ⟨f, fun z => ?_, fun i => ?_⟩
  · calc
      _ = ∑ j ∈ B, (inner ℝ (f j) z) ^ 2 :=
        (Finset.sum_subset (Finset.subset_univ B) (fun i _ hi => by simp [f, hi])).symm
      _ = ∑ j : ↥B, (inner ℝ (f j.val) z) ^ 2 := (Finset.sum_coe_sort B _).symm
      _ = ∑ j : ↥B, (z (b j)) ^ 2 := by
        apply Finset.sum_congr rfl
        intro j _
        simp [f, j.property, EuclideanSpace.inner_single_left]
      _ = ∑ j, (z j) ^ 2 := b.sum_comp (fun j => (z j) ^ 2)
      _ = _ := (EuclideanSpace.real_norm_sq_eq z).symm
  · by_cases hi : i ∈ B
    · have hd : d i = 1 := (Finset.mem_filter.mp hi).2
      simp [f, hi, hd, EuclideanSpace.single]
    · have hd : d i = 0 := (h i).resolve_right (fun e => hi (by simp [B, e]))
      simp [f, hi, hd]

private theorem fractional_partner {G : Type*} [Fintype G] {m : ℕ} (d : G → ℝ)
    (h0 : ∀ i, 0 ≤ d i) (h1 : ∀ i, d i ≤ 1) (hs : ∑ i, d i = m)
    (i : G) (hi : 0 < d i ∧ d i < 1) : ∃ j, j ≠ i ∧ 0 < d j ∧ d j < 1 := by
  classical
  by_contra! h
  let B := Finset.univ.erase i
  have he (j) (hj : j ∈ B) : d j = 0 ∨ d j = 1 := by
    have hji := (Finset.mem_erase.mp hj).1
    by_cases hp : 0 < d j
    · exact Or.inr (le_antisymm (h1 j) (h j hji hp))
    · exact Or.inl (le_antisymm (not_lt.mp hp) (h0 j))
  let k := (B.filter fun j => d j = 1).card
  have heq : (k : ℝ) + d i = m := by
    rw [show (k : ℝ) = ∑ j ∈ B, d j from (zero_one_sum B d he).symm]
    exact (Finset.sum_erase_add _ _ (Finset.mem_univ i)).trans hs
  have lo : (k : ℝ) < m := by linarith [hi.1]
  have up : (m : ℝ) < k + 1 := by linarith [hi.2]
  have hkm : k < m := by exact_mod_cast lo
  have hmk : m < k + 1 := by exact_mod_cast up
  omega

private theorem rotate_sq (a b c s : ℝ) (h : c ^ 2 + s ^ 2 = 1) :
    (c * a + s * b) ^ 2 + (-s * a + c * b) ^ 2 = a ^ 2 + b ^ 2 := by
  calc
    _ = (c ^ 2 + s ^ 2) * (a ^ 2 + b ^ 2) := by ring
    _ = _ := by rw [h, one_mul]

private theorem rotate_norm {m : ℕ} (u v : Euc m) (c s : ℝ) (h : c ^ 2 + s ^ 2 = 1) :
    ‖c • u + s • v‖ ^ 2 + ‖(-s) • u + c • v‖ ^ 2 = ‖u‖ ^ 2 + ‖v‖ ^ 2 := by
  simp only [EuclideanSpace.real_norm_sq_eq, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro k _
  exact rotate_sq (u k) (v k) c s h

private theorem restore_pair {G : Type*} [Fintype G] {m : ℕ} (f : G → Euc m) (hf : Parseval f)
    {i j : G} (hij : i ≠ j) (a b : ℝ)
    (hlo : ‖f i‖ ^ 2 ≤ a) (hhi : a ≤ ‖f j‖ ^ 2) (ht : a + b = ‖f i‖ ^ 2 + ‖f j‖ ^ 2) :
    ∃ g : G → Euc m, Parseval g ∧ ‖g i‖ ^ 2 = a ∧ ‖g j‖ ^ 2 = b ∧
      ∀ k, k ≠ i → k ≠ j → g k = f k := by
  classical
  let F (t : ℝ) := ‖Real.cos t • f i + Real.sin t • f j‖ ^ 2
  have hcont : Continuous F := by dsimp [F]; fun_prop
  have hmem : a ∈ Icc (F 0) (F (Real.pi / 2)) := by simpa [F] using And.intro hlo hhi
  obtain ⟨t, _, ha⟩ := intermediate_value_Icc (by positivity : 0 ≤ Real.pi / 2) hcont.continuousOn hmem
  let c := Real.cos t
  let s := Real.sin t
  have hcs : c ^ 2 + s ^ 2 = 1 := Real.cos_sq_add_sin_sq t
  let u := c • f i + s • f j
  let v := (-s) • f i + c • f j
  have hua : ‖u‖ ^ 2 = a := ha
  have hvb : ‖v‖ ^ 2 = b := by linarith [rotate_norm (f i) (f j) c s hcs]
  let g (k : G) := if k = i then u else if k = j then v else f k
  have gi : g i = u := by simp [g]
  have gj : g j = v := by simp [g, hij.symm]
  have go (k) (hki : k ≠ i) (hkj : k ≠ j) : g k = f k := by simp [g, hki, hkj]
  refine ⟨g, ?_, gi ▸ hua, gj ▸ hvb, go⟩
  intro z
  rw [← hf z]
  apply pair_sum hij
  · simp only [gi, gj, u, v, inner_add_left, real_inner_smul_left]
    exact rotate_sq _ _ c s hcs
  · intro k hki hkj
    rw [go k hki hkj]

private def frac {G : Type*} [Fintype G] (d : G → ℝ) : Finset G :=
  Finset.univ.filter (fun i => 0 < d i ∧ d i < 1)

private theorem frame_exists {G : Type*} [Fintype G] {m : ℕ} (d : G → ℝ)
    (h0 : ∀ i, 0 ≤ d i) (h1 : ∀ i, d i ≤ 1) (hs : ∑ i, d i = m) :
    ∃ f : G → Euc m, Parseval f ∧ ∀ i, ‖f i‖ ^ 2 = d i := by
  classical
  by_cases hb : ∀ i, d i = 0 ∨ d i = 1
  · exact endpoint_frame d hb hs
  push Not at hb
  obtain ⟨i, hi0, hi1⟩ := hb
  have hi : 0 < d i ∧ d i < 1 := ⟨lt_of_le_of_ne (h0 i) hi0.symm, lt_of_le_of_ne (h1 i) hi1⟩
  obtain ⟨j, hji, hj0, hj1⟩ := fractional_partner d h0 h1 hs i hi
  obtain ⟨l, r, hl0, hr1, hli, hir, hlr, hend⟩ :
      ∃ l r : ℝ, 0 ≤ l ∧ r ≤ 1 ∧ l ≤ d i ∧ d i ≤ r ∧ l + r = d i + d j ∧ (l = 0 ∨ r = 1) := by
    by_cases ht : d i + d j ≤ 1
    · exact ⟨0, d i + d j, le_rfl, ht, h0 i, by linarith, by ring, Or.inl rfl⟩
    · exact ⟨d i + d j - 1, 1, by linarith, le_rfl, by linarith, h1 i, by ring, Or.inr rfl⟩
  let d' (k : G) := if k = i then l else if k = j then r else d k
  have di : d' i = l := by simp [d']
  have dj : d' j = r := by simp [d', hji]
  have doff (k) (hki : k ≠ i) (hkj : k ≠ j) : d' k = d k := by simp [d', hki, hkj]
  have hbound (k) : 0 ≤ d' k ∧ d' k ≤ 1 := by
    by_cases hki : k = i
    · subst k; rw [di]; exact ⟨hl0, hli.trans (h1 i)⟩
    by_cases hkj : k = j
    · subst k; rw [dj]; exact ⟨(h0 i).trans hir, hr1⟩
    rw [doff k hki hkj]
    exact ⟨h0 k, h1 k⟩
  have hsum : ∑ k, d' k = m := (pair_sum hji.symm d' d (by rw [di, dj, hlr]) doff).trans hs
  have less : (frac d').card < (frac d).card := by
    apply Finset.card_lt_card
    apply Finset.ssubset_iff_subset_ne.mpr
    constructor
    · intro k hk
      simp only [frac, Finset.mem_filter, Finset.mem_univ, true_and] at hk ⊢
      by_cases ki : k = i
      · simpa [ki] using hi
      by_cases kj : k = j
      · simpa [kj] using And.intro hj0 hj1
      rwa [doff k ki kj] at hk
    · intro heq
      rcases hend with hl | hr
      · have hh : i ∈ frac d' := heq ▸ (by simpa [frac] using hi : i ∈ frac d)
        simp [frac, di, hl] at hh
      · have hh : j ∈ frac d' := heq ▸ (by simpa [frac] using And.intro hj0 hj1 : j ∈ frac d)
        simp [frac, dj, hr] at hh
  obtain ⟨f, hf, hd⟩ := frame_exists d' (fun k => (hbound k).1) (fun k => (hbound k).2) hsum
  obtain ⟨g, hg, gi, gj, go⟩ := restore_pair f hf hji.symm (d i) (d j)
    (by rw [hd, di]; exact hli) (by rw [hd, dj]; exact hir) (by rw [hd, hd, di, dj, hlr])
  refine ⟨g, hg, fun k => ?_⟩
  by_cases ki : k = i
  · simpa [ki] using gi
  by_cases kj : k = j
  · simpa [kj] using gj
  rw [go k ki kj, hd, doff k ki kj]
termination_by (frac d).card

/-- Every finite diagonal in the unit cube with integer sum is attained by a real
orthogonal projection of exactly that rank. This includes rank zero and full rank. -/
theorem prescribed_projection_diagonal {G : Type*} [Fintype G] [DecidableEq G] (m : ℕ) (d : G → ℝ)
    (h0 : ∀ i, 0 ≤ d i) (h1 : ∀ i, d i ≤ 1) (hs : ∑ i, d i = m) :
    ∃ W : Submodule ℝ (EuclideanSpace ℝ G), Module.finrank ℝ W = m ∧
      ∀ i, ‖W.starProjection (EuclideanSpace.single i 1)‖ ^ 2 = d i := by
  obtain ⟨f, hf, hd⟩ := frame_exists d h0 h1 hs
  let A : Euc m →ₗ[ℝ] EuclideanSpace ℝ G :=
    (WithLp.linearEquiv 2 ℝ _).symm.toLinearMap.comp (LinearMap.pi fun i => innerₛₗ ℝ (f i))
  have ha (z : Euc m) (i : G) : A z i = inner ℝ (f i) z := rfl
  have hn (z : Euc m) : ‖A z‖ = ‖z‖ := by
    have hx : ‖A z‖ ^ 2 = ‖z‖ ^ 2 := by rw [EuclideanSpace.real_norm_sq_eq]; simpa only [ha] using hf z
    nlinarith [norm_nonneg (A z), norm_nonneg z]
  let L : Euc m →ₗᵢ[ℝ] EuclideanSpace ℝ G := ⟨A, hn⟩
  refine ⟨LinearMap.range A, ?_, fun i => ?_⟩
  · rw [LinearMap.finrank_range_of_inj L.injective]
    simp [Euc]
  have hp : (LinearMap.range A).starProjection (EuclideanSpace.single i 1) = A (f i) := by
    apply Submodule.eq_starProjection_of_mem_of_inner_eq_zero (K := LinearMap.range A) (v := A (f i))
      (show A (f i) ∈ LinearMap.range A from ⟨f i, rfl⟩)
    rintro _ ⟨z, rfl⟩
    rw [inner_sub_left, EuclideanSpace.inner_single_left]
    change _ - inner ℝ (L (f i)) (L z) = 0
    simp [L.inner_map_map, ha]
  rw [hp, hn, hd]

private theorem complete_diagonal {G : Type*} [Fintype G] (m : ℕ) (a : G → ℝ)
    (h0 : ∀ i, 0 ≤ a i) (h1 : ∀ i, a i ≤ 1) (hb : ∑ i, a i ≤ (m : ℝ)) :
    ∃ d : G ⊕ Fin m → ℝ, (∀ i, 0 ≤ d i) ∧ (∀ i, d i ≤ 1) ∧
      (∑ i, d i = m) ∧ ∀ g, d (.inl g) = a g := by
  let A := ∑ i, a i
  have hA : 0 ≤ A := Finset.sum_nonneg (fun i _ => h0 i)
  let t := ((m : ℝ) - A) / m
  have ht0 : 0 ≤ t := div_nonneg (sub_nonneg.mpr hb) (Nat.cast_nonneg _)
  have ht1 : t ≤ 1 := by
    by_cases hm : m = 0
    · simp [t, hm]
    · exact (div_le_iff₀ (by exact_mod_cast Nat.pos_of_ne_zero hm : 0 < (m : ℝ))).mpr (by linarith)
  refine ⟨Sum.elim a (fun _ => t), fun i => ?_, fun i => ?_, ?_, fun _ => rfl⟩
  · cases i with | inl x => exact h0 x | inr _ => exact ht0
  · cases i with | inl x => exact h1 x | inr _ => exact ht1
  · simp only [Fintype.sum_sum_type, Sum.elim_inl, Sum.elim_inr, Finset.sum_const,
      Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    change A + m * (((m : ℝ) - A) / m) = m
    by_cases hm : m = 0
    · subst m
      have hz : A = 0 := le_antisymm (by simpa using hb) hA
      simp [hz]
    · field_simp
      ring

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]

/-- Bessel's inequality summed across a reconstruction subspace. -/
theorem projection_budget {G : Type*} [Fintype G] (u : G → E) (hu : Orthonormal ℝ u)
    (W : Submodule ℝ E) : ∑ g, ‖W.starProjection (u g)‖ ^ 2 ≤ Module.finrank ℝ W := by
  let b := stdOrthonormalBasis ℝ W
  calc
    _ = ∑ g, ∑ j : Fin (Module.finrank ℝ W), inner ℝ (u g) (b j : E) ^ 2 := by
      apply Finset.sum_congr rfl
      intro g _
      change ‖W.orthogonalProjectionOnto (u g)‖ ^ 2 = _
      rw [← b.sum_sq_inner_left]
      simp only [Submodule.inner_orthogonalProjectionOnto_eq_of_mem_right]
    _ = ∑ j : Fin (Module.finrank ℝ W), ∑ g, inner ℝ (u g) (b j : E) ^ 2 := Finset.sum_comm
    _ ≤ ∑ j : Fin (Module.finrank ℝ W), ‖b j‖ ^ 2 := Finset.sum_le_sum (fun j _ => by
      change _ ≤ ‖(b j : E)‖ ^ 2
      simpa only [Real.norm_eq_abs, sq_abs] using
        (hu.sum_inner_products_le (b j : E) (s := Finset.univ)))
    _ = _ := by simp [b.orthonormal.norm_eq_one]

/-- Exact absolute error budget for positively scaled orthonormal queries, using
any width of value-linear memory and any query-dependent decoder. -/
theorem orthogonal_width_iff {G : Type*} [Fintype G] [Nonempty G]
    (u : G → E) (hu : Orthonormal ℝ u) (s : G → ℝ) (hs : ∀ g, 0 < s g) (m : ℕ) (ε : ℝ) :
    ε ∈ rowAchievable (fun g => s g • u g) m ↔
      0 ≤ ε ∧ ∑ g, max 0 (1 - (ε / s g) ^ 2) ≤ (m : ℝ) := by
  classical
  constructor
  · intro h
    obtain ⟨W, hd, hW⟩ := (rowAchievable_iff_subspace _ _ _).mp h
    have hres (g) : s g * ‖Wᗮ.starProjection (u g)‖ ≤ ε := by
      have hb := hW g
      rw [map_smul, ← smul_sub, norm_smul, Real.norm_eq_abs, abs_of_pos (hs g)] at hb
      rwa [sub_eq_of_eq_add' (W.starProjection_add_starProjection_orthogonal _).symm] at hb
    let j : G := Classical.choice inferInstance
    have he := (mul_nonneg (hs j).le (norm_nonneg _)).trans (hres j)
    refine ⟨he, ?_⟩
    have hpoint (g) : max 0 (1 - (ε / s g) ^ 2) ≤ ‖W.starProjection (u g)‖ ^ 2 := by
      apply max_le (sq_nonneg _)
      have hh : ‖Wᗮ.starProjection (u g)‖ ≤ ε / s g :=
        (le_div_iff₀ (hs g)).mpr (by simpa [mul_comm] using hres g)
      have hp := W.norm_sq_eq_add_norm_sq_starProjection (u g)
      rw [hu.norm_eq_one] at hp
      have hsq := pow_le_pow_left₀ (norm_nonneg _) hh 2
      linarith
    exact (Finset.sum_le_sum (fun g _ => hpoint g)).trans
      ((projection_budget u hu W).trans (by exact_mod_cast hd))
  · rintro ⟨he, hb⟩
    let a (g : G) := max 0 (1 - (ε / s g) ^ 2)
    obtain ⟨d, hd0, hd1, hdm, hda⟩ := complete_diagonal m a (fun g => le_max_left _ _)
      (fun g => max_le zero_le_one (by linarith [sq_nonneg (ε / s g)])) hb
    obtain ⟨W, hd, hdiag⟩ := prescribed_projection_diagonal m d hd0 hd1 hdm
    let e (g : G) : EuclideanSpace ℝ (G ⊕ Fin m) := EuclideanSpace.single (.inl g) 1
    have hg (g : G) : ‖e g - W.starProjection (e g)‖ ^ 2 ≤ (ε / s g) ^ 2 := by
      have hh := W.norm_sq_eq_add_norm_sq_starProjection (e g)
      have heq : e g - W.starProjection (e g) = Wᗮ.starProjection (e g) :=
        sub_eq_of_eq_add' (W.starProjection_add_starProjection_orthogonal _).symm
      rw [heq]
      have hen : ‖e g‖ = 1 := by simp [e, EuclideanSpace.single]
      have hde : ‖W.starProjection (e g)‖ ^ 2 = a g := (hdiag (.inl g)).trans (hda g)
      rw [hen, hde] at hh
      linarith [le_max_right 0 (1 - (ε / s g) ^ 2)]
    obtain ⟨S, D, hD⟩ : ε ∈ rowAchievable (fun g => s g • e g) m := by
      apply (rowAchievable_iff_subspace _ _ _).mpr
      refine ⟨W, hd.le, fun g => ?_⟩
      rw [map_smul, ← smul_sub, norm_smul, Real.norm_eq_abs, abs_of_pos (hs g)]
      apply le_of_sq_le_sq _ he
      rw [mul_pow]
      calc
        _ ≤ (s g) ^ 2 * (ε / s g) ^ 2 := mul_le_mul_of_nonneg_left (hg g) (sq_nonneg _)
        _ = _ := by field_simp [(hs g).ne']
    let T : E →ₗ[ℝ] EuclideanSpace ℝ (G ⊕ Fin m) :=
      (WithLp.linearEquiv 2 ℝ _).symm.toLinearMap.comp
        (LinearMap.pi (Sum.elim (fun g => innerₛₗ ℝ (u g)) (fun _ => 0)))
    have hTin (x : E) (g : G) : T x (.inl g) = inner ℝ (u g) x := rfl
    have hTout (x : E) (i : Fin m) : T x (.inr i) = 0 := rfl
    refine ⟨S.comp T, D, fun x hx g => ?_⟩
    have hn : ‖T x‖ ≤ ‖x‖ := by
      apply le_of_sq_le_sq _ (norm_nonneg _)
      rw [EuclideanSpace.real_norm_sq_eq, Fintype.sum_sum_type]
      simpa only [hTin, hTout, zero_pow (by decide : (2 : ℕ) ≠ 0), Finset.sum_const_zero,
        add_zero, Real.norm_eq_abs, sq_abs] using hu.sum_inner_products_le x (s := Finset.univ)
    have hresp : inner ℝ (s g • e g) (T x) = inner ℝ (s g • u g) x := by
      simp [real_inner_smul_left, e, EuclideanSpace.inner_single_left, hTin]
    simpa only [LinearMap.comp_apply, ← hresp] using hD (T x) (hn.trans hx) g

/-- The normalized attention row for a public scalar key vector and a subsequent real query. -/
def scalarRow {n : ℕ} (k : Fin n → ℝ) (t : ℝ) : EuclideanSpace ℝ (Fin n) :=
  WithLp.toLp 2 (fun i => rowSoftmax (fun (q : ℝ) j => q * k j) t i)

/-- A unique maximum is approached as positive queries grow without bound. -/
theorem scalarRow_tendsto_max {n : ℕ} (k : Fin n → ℝ) (b : Fin n)
    (hb : ∀ i, i ≠ b → k i < k b) : Tendsto (scalarRow k) atTop (𝓝 (vertex b)) := by
  letI : Nonempty (Fin n) := ⟨b⟩
  let g (i : Fin n) (t : ℝ) := Real.exp (t * (k i - k b))
  let u (i : Fin n) : ℝ := if i = b then 1 else 0
  have hgi (i : Fin n) : Tendsto (g i) atTop (𝓝 (u i)) := by
    by_cases hi : i = b
    · subst i
      simp [g, u]
    · have hx : Tendsto (fun t : ℝ => t * (k i - k b)) atTop atBot :=
        tendsto_id.atTop_mul_const_of_neg (sub_neg.mpr (hb i hi))
      simpa only [g, u, if_neg hi, Function.comp_def] using Real.tendsto_exp_atBot.comp hx
  have hden : Tendsto (fun t => ∑ i, g i t) atTop (𝓝 1) := by
    simpa [u] using tendsto_finsetSum Finset.univ (fun i _ => hgi i)
  have hshift : rowSoftmax (fun (t : ℝ) i => t * k i) =
      rowSoftmax (fun (t : ℝ) i => t * (k i - k b)) :=
    (rowSoftmax_eq_iff _ _).mpr ⟨fun t => -(t * k b), fun _ _ => by ring⟩
  apply (PiLp.continuous_toLp 2 _).continuousAt.tendsto.comp
    (g := WithLp.toLp 2) (f := fun t i => rowSoftmax (fun (q : ℝ) j => q * k j) t i)
  apply tendsto_pi_nhds.mpr
  intro i
  rw [hshift]
  change Tendsto (fun t => g i t / (∑ j, g j t)) atTop (𝓝 (vertex b i))
  rw [vertex_apply]
  simpa only [u, div_one, Pi.div_def] using (hgi i).div hden one_ne_zero

/-- Sum of coordinate directions indexed by a set of positions. -/
def modeSumDirection {n : ℕ} (V : Finset (Fin n)) : EuclideanSpace ℝ (Fin n) :=
  ∑ j ∈ V, vertex j

private theorem mode_coord {n : ℕ} (A : Finset (Fin n)) (i : Fin n) :
    modeSumDirection A i = if i ∈ A then 1 else 0 := by simp [modeSumDirection, vertex]

private theorem mode_inner {n : ℕ} (A : Finset (Fin n)) (v : EuclideanSpace ℝ (Fin n)) :
    inner ℝ (modeSumDirection A) v = ∑ i ∈ A, v i := by
  simp [modeSumDirection, vertex, sum_inner, EuclideanSpace.inner_single_left]

/-- The row of a dot-product attention head for an arbitrary later vector query. -/
def vectorRow {n : ℕ} (k : Fin n → E) (q : E) : EuclideanSpace ℝ (Fin n) :=
  WithLp.toLp 2 (fun i => rowSoftmax (fun x j => inner ℝ x (k j)) q i)

/-- Convex hull of the public key locations. -/
abbrev keyHull {n : ℕ} (k : Fin n → E) := convexHull ℝ (range k)

/-- All value positions carrying the same public key location. -/
def keyFiber {n : ℕ} [DecidableEq E] (k : Fin n → E) (x : E) : Finset (Fin n) :=
  Finset.univ.filter (fun i => k i = x)

/-- The distinct public key locations, each of which may carry several independent values. -/
def sites {n : ℕ} [DecidableEq E] (k : Fin n → E) : Finset E := Finset.univ.image k

/-- The response row that averages the independent values at one key location. -/
def meanRow {n : ℕ} [DecidableEq E] (k : Fin n → E) (x : ↥(sites k)) :
    EuclideanSpace ℝ (Fin n) := ((keyFiber k x).card : ℝ)⁻¹ • modeSumDirection (keyFiber k x)

omit [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E] in
private theorem fiber_pos {n : ℕ} [DecidableEq E] (k : Fin n → E) (x : ↥(sites k)) :
    0 < (keyFiber k x).card := by
  obtain ⟨i, _, hi⟩ := Finset.mem_image.mp x.property
  exact Finset.card_pos.mpr ⟨i, by simpa [keyFiber] using hi⟩

/-- A vector strictly separates a hull vertex from every different key location, even if several
positions carry the vertex key. -/
theorem vertex_exposing_query {n : ℕ} (k : Fin n → E) (x : E)
    (hx : x ∈ (keyHull k).extremePoints ℝ) :
    ∃ q : E, ∀ i, k i ≠ x → inner ℝ q (k i) < inner ℝ q x := by
  let other := range k \ {x}
  have hother : other ⊆ keyHull k \ {x} := fun y hy => ⟨subset_convexHull ℝ _ hy.1, hy.2⟩
  have hn : x ∉ convexHull ℝ other := fun he =>
    ((convex_convexHull ℝ (range k)).mem_extremePoints_iff_mem_sdiff_convexHull_sdiff.mp hx).2
      (convexHull_mono hother he)
  have hclosed := ((finite_range k).subset (sdiff_subset : other ⊆ range k)).isClosed_convexHull ℝ
  obtain ⟨L, _, hlo, hhi⟩ := geometric_hahn_banach_closed_point (convex_convexHull ℝ other) hclosed hn
  letI := FiniteDimensional.complete ℝ E
  refine ⟨(InnerProductSpace.toDual ℝ E).symm L, fun i hi => ?_⟩
  simp only [InnerProductSpace.toDual_symm_apply]
  exact (hlo (k i) (subset_convexHull ℝ _ ⟨mem_range_self i, hi⟩)).trans hhi

omit [FiniteDimensional ℝ E] in
private theorem vertex_ray {n : ℕ} (k : Fin n → E) (q : E) (t : ℝ) :
    vectorRow k (t • q) = scalarRow (fun i => inner ℝ q (k i)) t := by
  ext i
  simp [vectorRow, scalarRow, rowSoftmax, real_inner_smul_left]

/-- A query ray exposing a repeated vertex converges to the uniform average on the entire fiber. -/
theorem vertex_fiber_limit {n : ℕ} [DecidableEq E] (k : Fin n → E) (x : E)
    (hx : x ∈ (keyHull k).extremePoints ℝ) :
    ((keyFiber k x).card : ℝ)⁻¹ • modeSumDirection (keyFiber k x) ∈ closure (range (vectorRow k)) := by
  obtain ⟨j, hj⟩ := extremePoints_convexHull_subset hx
  letI : Nonempty (Fin n) := ⟨j⟩
  obtain ⟨q, hq⟩ := vertex_exposing_query k x hx
  let z (i : Fin n) := inner ℝ q (k i)
  let zmax := inner ℝ q x
  let A := keyFiber k x
  have hp : 0 < A.card := Finset.card_pos.mpr ⟨j, by simpa [A, keyFiber] using hj⟩
  have hc : (A.card : ℝ) ≠ 0 := by exact_mod_cast hp.ne'
  let g (i : Fin n) (t : ℝ) := Real.exp (t * (z i - zmax))
  let u (i : Fin n) : ℝ := if k i = x then 1 else 0
  have hgi (i : Fin n) : Tendsto (g i) atTop (𝓝 (u i)) := by
    by_cases hi : k i = x
    · simp [g, u, z, zmax, hi]
    · have hh : Tendsto (fun t : ℝ => t * (z i - zmax)) atTop atBot :=
        tendsto_id.atTop_mul_const_of_neg (sub_neg.mpr (hq i hi))
      simpa only [g, u, if_neg hi, Function.comp_def] using Real.tendsto_exp_atBot.comp hh
  have hsum : ∑ i, u i = (A.card : ℝ) := by simp [u, A, keyFiber]
  have hd := tendsto_finsetSum Finset.univ (fun i _ => hgi i)
  rw [hsum] at hd
  have hshift : rowSoftmax (fun (t : ℝ) i => t * z i) =
      rowSoftmax (fun (t : ℝ) i => t * (z i - zmax)) :=
    (rowSoftmax_eq_iff _ _).mpr ⟨fun t => -(t * zmax), fun _ _ => by ring⟩
  have hlim : Tendsto (scalarRow z) atTop (𝓝 ((A.card : ℝ)⁻¹ • modeSumDirection A)) := by
    apply (PiLp.continuous_toLp 2 _).continuousAt.tendsto.comp
      (g := WithLp.toLp 2) (f := fun t i => rowSoftmax (fun (q : ℝ) j => q * z j) t i)
    apply tendsto_pi_nhds.mpr
    intro i
    rw [hshift]
    change Tendsto (fun t => g i t / (∑ j, g j t)) atTop (𝓝 ((A.card : ℝ)⁻¹ * modeSumDirection A i))
    rw [mode_coord]
    have hh := (hgi i).div hd hc
    simpa only [Pi.div_def, div_eq_inv_mul, Pi.mul_def, Pi.inv_def, u, A, keyFiber,
      Finset.mem_filter, Finset.mem_univ, true_and] using hh
  exact mem_closure_of_tendsto hlim (Eventually.of_forall (fun t => ⟨t • q, vertex_ray k q t⟩))

omit [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E] in
/-- Each group mean is an orthogonal unit row scaled by the inverse square root
of its multiplicity. -/
theorem mean_rows_orthonormal_form {n : ℕ} [DecidableEq E] (k : Fin n → E) :
    ∃ (s : ↥(sites k) → ℝ) (u : ↥(sites k) → EuclideanSpace ℝ (Fin n)),
      (∀ x, 0 < s x) ∧ Orthonormal ℝ u ∧ (fun x => s x • u x) = meanRow k ∧
      ∀ ε x, (ε / s x) ^ 2 = ((keyFiber k x).card : ℝ) * ε ^ 2 := by
  let c (x : ↥(sites k)) : ℝ := (keyFiber k x).card
  let s (x : ↥(sites k)) := (Real.sqrt (c x))⁻¹
  let u (x : ↥(sites k)) := s x • modeSumDirection (keyFiber k x)
  have hc (x : ↥(sites k)) : 0 < c x := by dsimp [c]; exact_mod_cast fiber_pos k x
  have hs (x) : 0 < s x := inv_pos.mpr (Real.sqrt_pos.mpr (hc x))
  have hss (x) : s x * s x = (c x)⁻¹ := by
    rw [← sq]
    simp [s, inv_pow, Real.sq_sqrt (hc x).le]
  have hu : Orthonormal ℝ u := by
    classical
    apply orthonormal_iff_ite.mpr
    intro x y
    simp only [u, real_inner_smul_left, real_inner_smul_right, mode_inner]
    by_cases hxy : x = y
    · subst y
      simp only [if_true, mode_coord, Finset.sum_ite_mem, Finset.inter_self, Finset.sum_const,
        nsmul_eq_mul, mul_one]
      change s x * (s x * c x) = 1
      rw [← mul_assoc, hss, inv_mul_cancel₀ (hc x).ne']
    · rw [if_neg hxy]
      have hzero : ∑ i ∈ keyFiber k x, modeSumDirection (keyFiber k y) i = 0 :=
        Finset.sum_eq_zero (fun i hi => by
          rw [mode_coord, if_neg]
          intro hj
          exact hxy (Subtype.ext ((Finset.mem_filter.mp hi).2.symm.trans
            (Finset.mem_filter.mp hj).2)))
      rw [hzero, mul_zero, mul_zero]
  have hrows : (fun x => s x • u x) = meanRow k := by
    funext x
    simp only [u, smul_smul, hss, c, meanRow]
  exact ⟨s, u, hs, hu, hrows, fun ε x => by simp [s, mul_pow, c, mul_comm]⟩

omit [FiniteDimensional ℝ E] in
private theorem actual_row_mixture {n : ℕ} [DecidableEq E] (k : Fin n → E) (q : E)
    (label : Fin n → ↥(sites k)) (hlabel : ∀ i, (label i).val = k i) :
    vectorRow k q = ∑ i, vectorRow k q i • meanRow k (label i) := by
  ext j
  let p := vectorRow k q
  have hc : ((keyFiber k (label j)).card : ℝ) ≠ 0 := by exact_mod_cast (fiber_pos k (label j)).ne'
  have hterm (i : Fin n) : (p i • meanRow k (label i)) j =
      if k i = k j then ((keyFiber k (label j)).card : ℝ)⁻¹ * p j else 0 := by
    by_cases hi : k i = k j
    · have hx : label i = label j := Subtype.ext (by simpa only [hlabel] using hi)
      have hp : p i = p j := by change Real.exp (inner ℝ q (k i)) / _ = _; rw [hi]; rfl
      simp [meanRow, mode_coord, hx, hlabel, keyFiber, hi, hp, mul_comm]
    · simp [meanRow, mode_coord, hlabel, keyFiber, hi, Ne.symm hi]
  change p j = (∑ i, p i • meanRow k (label i)) j
  simp only [WithLp.ofLp_sum, Finset.sum_apply, hterm]
  rw [Finset.sum_ite, Finset.sum_const_zero, add_zero, Finset.sum_const, nsmul_eq_mul]
  change p j = ((keyFiber k (k j)).card : ℝ) * (((keyFiber k (label j)).card : ℝ)⁻¹ * p j)
  rw [← hlabel j, ← mul_assoc, mul_inv_cancel₀ hc, one_mul]

/-- At every width, retrieving all softmax queries is equivalent to retrieving the
group means when all distinct public keys are vertices. -/
theorem all_vertex_iff_mean_rows {n : ℕ} [DecidableEq E] (hn : 0 < n) (k : Fin n → E)
    (hex : ∀ i, k i ∈ (keyHull k).extremePoints ℝ) (m : ℕ) (ε : ℝ) :
    ε ∈ rowAchievable (vectorRow k) m ↔ ε ∈ rowAchievable (meanRow k) m := by
  letI : Nonempty (Fin n) := ⟨⟨0, hn⟩⟩
  constructor
  · intro h
    obtain ⟨W, hd, hW⟩ := (rowAchievable_iff_subspace _ _ _).mp h
    have hc : IsClosed {v : EuclideanSpace ℝ (Fin n) | ‖v - W.starProjection v‖ ≤ ε} :=
      isClosed_le (continuous_id.sub W.starProjection.continuous).norm continuous_const
    have ht := closure_minimal (by rintro _ ⟨q, rfl⟩; exact hW q :
      range (vectorRow k) ⊆ {v | ‖v - W.starProjection v‖ ≤ ε}) hc
    apply (rowAchievable_iff_subspace _ _ _).mpr
    refine ⟨W, hd, fun x => ?_⟩
    obtain ⟨i, _, hi⟩ := Finset.mem_image.mp x.property
    exact ht (vertex_fiber_limit k x (hi ▸ hex i))
  · rintro ⟨S, D, hD⟩
    let label (i : Fin n) : ↥(sites k) := ⟨k i, Finset.mem_image.mpr ⟨i, Finset.mem_univ _, rfl⟩⟩
    refine ⟨S, fun z q => ∑ i, (vectorRow k q) i * D z (label i), ?_⟩
    intro v hv q
    let p := vectorRow k q
    have hp (i : Fin n) : 0 ≤ p i := (rowSoftmax_pos (fun z j => inner ℝ z (k j)) q i).le
    have hs : ∑ i, p i = 1 := rowSoftmax_sum_one (fun z j => inner ℝ z (k j)) q
    have hmix : inner ℝ p v = ∑ i, p i * inner ℝ (meanRow k (label i)) v := by
      conv_lhs => lhs; rw [show p = _ from actual_row_mixture k q label (fun _ => rfl)]
      simp only [sum_inner, real_inner_smul_left, p]
    change |(∑ i, p i * D (S v) (label i)) - inner ℝ p v| ≤ ε
    rw [hmix, ← Finset.sum_sub_distrib]
    calc
      _ ≤ ∑ i, |p i * D (S v) (label i) - p i * inner ℝ (meanRow k (label i)) v| :=
        Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ i, p i * ε := Finset.sum_le_sum (fun i _ => by
        rw [← mul_sub, abs_mul, abs_of_nonneg (hp i)]
        exact mul_le_mul_of_nonneg_left (hD v hv (label i)) (hp i))
      _ = _ := by rw [← Finset.sum_mul, hs, one_mul]

/-- Exact all-width criterion for public key multisets consisting of hull vertices.
The independent per-token values vary over the Euclidean unit ball. -/
theorem all_vertex_width_iff {n : ℕ} [DecidableEq E] (hn : 0 < n) (k : Fin n → E)
    (hex : ∀ i, k i ∈ (keyHull k).extremePoints ℝ) (m : ℕ) (ε : ℝ) :
    ε ∈ rowAchievable (vectorRow k) m ↔ 0 ≤ ε ∧
      ∑ x ∈ sites k, max 0 (1 - ((keyFiber k x).card : ℝ) * ε ^ 2) ≤ (m : ℝ) := by
  letI : Nonempty ↥(sites k) := ⟨⟨k ⟨0, hn⟩, Finset.mem_image.mpr ⟨_, Finset.mem_univ _, rfl⟩⟩⟩
  obtain ⟨s, u, hs, hu, hrows, heq⟩ := mean_rows_orthonormal_form k
  rw [all_vertex_iff_mean_rows hn k hex, ← hrows, orthogonal_width_iff _ hu s hs]
  simp only [heq]
  rw [Finset.sum_coe_sort (sites k) (fun x => max 0 (1 - ((keyFiber k x).card : ℝ) * ε ^ 2))]

/-- A rational lower certificate for each subset of vertices: its excess size
over the storage width divided by its total multiplicity. -/
def subsetThresholdAt {X : Type*} (m : ℕ) (V : Finset X) (c : X → ℝ) : ℝ :=
  V.powerset.sup' ⟨∅, Finset.mem_powerset.mpr (Finset.empty_subset _)⟩
    (fun J => ((J.card - m : ℕ) : ℝ) / ∑ x ∈ J, c x)

private theorem threshold_iff {X : Type*} (m : ℕ) (V : Finset X) (c : X → ℝ)
    (hc : ∀ x ∈ V, 0 < c x) (t : ℝ) (ht : 0 ≤ t) :
    (∑ x ∈ V, max 0 (1 - c x * t)) ≤ (m : ℝ) ↔ subsetThresholdAt m V c ≤ t := by
  classical
  let f (x : X) := 1 - c x * t
  have hs (J : Finset X) : ∑ x ∈ J, f x = (J.card : ℝ) - (∑ x ∈ J, c x) * t := by
    simp [f, Finset.sum_sub_distrib, Finset.sum_mul]
  have bound (J : Finset X) (hJ : J ⊆ V) :
      (∑ x ∈ J, f x) ≤ (m : ℝ) ↔ ((J.card - m : ℕ) : ℝ) / (∑ x ∈ J, c x) ≤ t := by
    rcases J.eq_empty_or_nonempty with rfl | hne
    · simp [ht]
    have hpos := Finset.sum_pos (fun x hx => hc x (hJ hx)) hne
    rw [div_le_iff₀ hpos, hs]
    by_cases hj : m ≤ J.card
    · rw [Nat.cast_sub hj]
      constructor <;> intro h <;> linarith
    · rw [Nat.sub_eq_zero_of_le (le_of_not_ge hj), Nat.cast_zero]
      have hj' : (J.card : ℝ) ≤ m := by exact_mod_cast (le_of_not_ge hj)
      have hp := mul_nonneg hpos.le ht
      constructor <;> intro h <;> nlinarith
  rw [subsetThresholdAt, Finset.sup'_le_iff]
  constructor
  · intro h J hJ
    have hsub := Finset.mem_powerset.mp hJ
    apply (bound J hsub).mp
    exact (Finset.sum_le_sum (fun x (_ : x ∈ J) => le_max_right 0 (f x))).trans
      ((Finset.sum_le_sum_of_subset_of_nonneg hsub (fun x _ _ => le_max_left 0 (f x))).trans h)
  · intro h
    let P := V.filter fun x => 0 ≤ f x
    have hh := (bound P (Finset.filter_subset _ _)).mpr
      (h P (Finset.mem_powerset.mpr (Finset.filter_subset _ _)))
    calc
      _ = ∑ x ∈ P, f x := by
        rw [Finset.sum_filter]
        apply Finset.sum_congr rfl
        intro x _
        change max 0 (f x) = _
        by_cases hx : 0 ≤ f x
        · simp [hx]
        · simp [hx, max_eq_left (le_of_not_ge hx)]
      _ ≤ _ := hh

/-- The exact optimal squared error is a finite maximum of rational numbers
that depend only on the multiplicities of the key locations. -/
theorem all_vertex_subset_isLeast {n : ℕ} [DecidableEq E] (hn : 0 < n) (k : Fin n → E)
    (hex : ∀ i, k i ∈ (keyHull k).extremePoints ℝ) (m : ℕ) :
    IsLeast (rowAchievable (vectorRow k) m)
      (Real.sqrt (subsetThresholdAt m (sites k) (fun x => ((keyFiber k x).card : ℝ)))) := by
  let c (x : E) : ℝ := (keyFiber k x).card
  let R := subsetThresholdAt m (sites k) c
  have hc (x) (hx : x ∈ sites k) : 0 < c x := by
    obtain ⟨i, _, hi⟩ := Finset.mem_image.mp hx
    have hmem : i ∈ keyFiber k x := by simpa [keyFiber] using hi
    dsimp [c]
    exact_mod_cast Finset.card_pos.mpr ⟨i, hmem⟩
  have hnonneg : 0 ≤ R := by
    have hm : (∅ : Finset E) ∈ (sites k).powerset := Finset.mem_powerset.mpr (Finset.empty_subset _)
    have hh := Finset.le_sup' (s := (sites k).powerset)
      (fun J => ((J.card - m : ℕ) : ℝ) / ∑ x ∈ J, c x) hm
    simpa [R, subsetThresholdAt] using hh
  constructor
  · apply (all_vertex_width_iff hn k hex m _).mpr
    refine ⟨Real.sqrt_nonneg _, ?_⟩
    change (∑ x ∈ sites k, max 0 (1 - c x * (Real.sqrt R) ^ 2)) ≤ (m : ℝ)
    rw [Real.sq_sqrt hnonneg]
    exact (threshold_iff m (sites k) c hc R hnonneg).mpr le_rfl
  · intro ε hε
    obtain ⟨he, hb⟩ := (all_vertex_width_iff hn k hex m ε).mp hε
    exact Real.sqrt_le_iff.mpr ⟨he, (threshold_iff m (sites k) c hc (ε ^ 2) (sq_nonneg ε)).mp hb⟩

/-- With all logits freely queryable, the trace lower bound is attained in every
dimension and at every width, even when width and token count are coprime. -/
theorem free_logits_isLeast {n : ℕ} (hn : 0 < n) (m : ℕ) :
    IsLeast (rowAchievable (freeRows n) m) (Real.sqrt (1 - (m : ℝ) / n)) := by
  letI : Nonempty (Fin n) := ⟨⟨0, hn⟩⟩
  refine ⟨(freeRows_iff_vertices hn _).mpr ?_, fun _ h => freeRows_trace_floor hn h⟩
  have hu : Orthonormal ℝ (@vertex n) := EuclideanSpace.orthonormal_single
  have hr := orthogonal_width_iff (@vertex n) hu (fun _ => 1) (fun _ => zero_lt_one) m
    (Real.sqrt (1 - (m : ℝ) / n))
  simp only [one_smul, div_one, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
    nsmul_eq_mul] at hr
  apply hr.mpr
  refine ⟨Real.sqrt_nonneg _, ?_⟩
  have hn' : 0 < (n : ℝ) := by exact_mod_cast hn
  by_cases hmn : m ≤ n
  · have hq : (m : ℝ) / n ≤ 1 := (div_le_one hn').mpr (by exact_mod_cast hmn)
    rw [Real.sq_sqrt (by linarith), sub_sub_cancel, max_eq_right (by positivity)]
    field_simp
    exact le_rfl
  · have hh : (n : ℝ) ≤ m := by exact_mod_cast le_of_not_ge hmn
    have hq := (one_le_div hn').mpr hh
    simpa [Real.sqrt_eq_zero_of_nonpos (by linarith : 1 - (m : ℝ) / n ≤ 0)] using hh

end AllWidths
end SoftmaxQueryAndAllWidths

/-! ## Part VIII — Sharp Two-Coordinate Affine Approximation for Delayed Softmax Queries -/

section SoftmaxAffineMemory

private abbrev AffV (n : ℕ) := EuclideanSpace ℝ (Fin n)

private def loc {n : ℕ} (i : Fin n) : ℝ := i.val
private def edge (n : ℕ) : ℝ := 1 / ((n : ℝ) - 1)

/-- Sharp uniform error for a decoder that reconstructs token `i` as `a + i * b`. -/
def affineRadius (n : ℕ) : ℝ := Real.sqrt ((1 - edge n * (1 - edge n)) / 2)

/-- The affine reconstruction evaluated at a single token index. -/
def line {n : ℕ} (c : ℝ × ℝ) (i : Fin n) : ℝ := c.1 + loc i * c.2

private def contrast {n : ℕ} (i j k : Fin n) (w : ℝ) : AffV n :=
  w • vertex i - vertex j + (1 - w) • vertex k

private theorem contrast_inner {n : ℕ} (i j k : Fin n) (w : ℝ) (v : AffV n) :
    inner ℝ (contrast i j k w) v = w * v i - v j + (1 - w) * v k := by
  simp [contrast, inner_add_left, inner_sub_left, real_inner_smul_left, vertex,
    EuclideanSpace.inner_single_left]

private theorem contrast_norm {n : ℕ} {i j k : Fin n} (hij : i ≠ j) (hik : i ≠ k)
    (hjk : j ≠ k) (w : ℝ) : ‖contrast i j k w‖ ^ 2 = w ^ 2 + 1 + (1 - w) ^ 2 := by
  rw [← real_inner_self_eq_norm_sq, contrast_inner]
  simp [contrast, vertex, hij, Ne.symm hij, hik, Ne.symm hik, hjk, Ne.symm hjk]
  ring

private theorem grid_edge {n : ℕ} (hn : 3 ≤ n) :
    0 < edge n ∧ edge n ≤ 1 / 2 := by
  have h : (3 : ℝ) ≤ n := by exact_mod_cast hn
  have hd : 0 < (n : ℝ) - 1 := by linarith
  exact ⟨one_div_pos.mpr hd, (div_le_iff₀ hd).mpr (by linarith)⟩

private theorem radius_sq {n : ℕ} (hn : 3 ≤ n) :
    (affineRadius n) ^ 2 = (1 - edge n * (1 - edge n)) / 2 := by
  have he := grid_edge hn
  exact Real.sq_sqrt (by nlinarith [sq_nonneg (edge n)])

private theorem loc_gap {n : ℕ} {i j : Fin n} (h : i < j) : 1 ≤ loc j - loc i := by
  have hh : i.val + 1 ≤ j.val := h
  dsimp [loc]
  have hh' : (i.val : ℝ) + 1 ≤ j.val := by exact_mod_cast hh
  linarith

private theorem chord_bounds {n : ℕ} (hn : 3 ≤ n) {i j k : Fin n}
    (hij : i < j) (hjk : j < k) :
    let w := (loc k - loc j) / (loc k - loc i)
    edge n ≤ w ∧ w ≤ 1 - edge n := by
  have ha := loc_gap hij
  have hb := loc_gap hjk
  have hd : 0 < loc k - loc i := by linarith
  have hn' : (3 : ℝ) ≤ n := by exact_mod_cast hn
  have hki : loc k - loc i ≤ (n : ℝ) - 1 := by
    have h1 : k.val + 1 ≤ n := k.isLt
    have h1' : (k.val : ℝ) + 1 ≤ n := by exact_mod_cast h1
    dsimp [loc]; linarith [Nat.cast_nonneg (α := ℝ) i.val]
  have hsmall : edge n ≤ 1 / (loc k - loc i) := one_div_le_one_div_of_le hd hki
  have hl : edge n ≤ (loc k - loc j) / (loc k - loc i) :=
    hsmall.trans (div_le_div_of_nonneg_right hb hd.le)
  have hr : edge n ≤ (loc j - loc i) / (loc k - loc i) :=
    hsmall.trans (div_le_div_of_nonneg_right ha hd.le)
  refine ⟨hl, ?_⟩
  have hsplit : (loc k - loc j) / (loc k - loc i) + (loc j - loc i) / (loc k - loc i) = 1 := by
    field_simp; ring
  linarith

private theorem triple_fits {n : ℕ} (hn : 3 ≤ n) (v : AffV n) (hv : ‖v‖ ≤ 1)
    {i j k : Fin n} (hij : i < j) (hjk : j < k) :
    ∃ c : ℝ × ℝ, |line c i - v i| ≤ affineRadius n ∧ |line c j - v j| ≤ affineRadius n ∧
      |line c k - v k| ≤ affineRadius n := by
  let w := (loc k - loc j) / (loc k - loc i)
  have hw := chord_bounds hn hij hjk
  change edge n ≤ w ∧ w ≤ 1 - edge n at hw
  let z := contrast i j k w
  have hz : ‖z‖ ≤ 2 * affineRadius n := by
    apply le_of_sq_le_sq _ (mul_nonneg (by norm_num) (Real.sqrt_nonneg _))
    change ‖contrast i j k w‖ ^ 2 ≤ (2 * affineRadius n) ^ 2
    rw [mul_pow, radius_sq hn, contrast_norm hij.ne (hij.trans hjk).ne hjk.ne]
    nlinarith [mul_nonneg (sub_nonneg.mpr hw.1) (sub_nonneg.mpr hw.2)]
  let B := (v k - v i) / (loc k - loc i)
  let A := v i - loc i * B
  let R := w * v i - v j + (1 - w) * v k
  have hR : |R| ≤ 2 * affineRadius n := by
    change |w * v i - v j + (1 - w) * v k| ≤ _
    rw [← contrast_inner]
    exact (abs_real_inner_le_norm z v).trans
      ((mul_le_mul_of_nonneg_left hv (norm_nonneg _)).trans (by simpa using hz))
  obtain ⟨hlo, hhi⟩ := abs_le.mp hR
  have hgap : loc k - loc i ≠ 0 := by linarith [loc_gap hij, loc_gap hjk]
  have heq : A + loc k * B = v k := by dsimp [A, B]; field_simp; ring
  have heq' : A + loc j * B = R + v j := by dsimp [A, B, R, w]; field_simp; ring
  refine ⟨(A - R / 2, B), ?_, ?_, ?_⟩ <;> dsimp [line] <;> apply abs_le.mpr <;>
    constructor <;> dsimp [A] at * <;> linarith

private def evaluation {n : ℕ} (i : Fin n) : (ℝ × ℝ) →ₗ[ℝ] ℝ :=
  LinearMap.fst ℝ ℝ ℝ + loc i • LinearMap.snd ℝ ℝ ℝ

private theorem feasible {n : ℕ} (hn : 3 ≤ n) (v : AffV n) (hv : ‖v‖ ≤ 1) :
    ∃ c : ℝ × ℝ, ∀ i, |line c i - v i| ≤ affineRadius n := by
  let F (i : Fin n) := (evaluation i) ⁻¹' Icc (v i - affineRadius n) (v i + affineRadius n)
  have hm (c : ℝ × ℝ) (i : Fin n) : c ∈ F i ↔ |line c i - v i| ≤ affineRadius n := by
    change (v i - affineRadius n ≤ line c i ∧ line c i ≤ v i + affineRadius n) ↔ _
    rw [abs_le]
    constructor <;> rintro ⟨h, h'⟩ <;> constructor <;> linarith
  have hcard : Module.finrank ℝ (ℝ × ℝ) + 1 = 3 := by simp [Module.finrank_prod]
  have h : (⋂ i ∈ (Finset.univ : Finset (Fin n)), F i).Nonempty := by
    apply Convex.helly_theorem (𝕜 := ℝ) (by simpa only [hcard, Finset.card_univ, Fintype.card_fin] using hn)
      (fun i _ => (convex_Icc _ _).linear_preimage (evaluation i))
    intro J _ hJ
    rw [hcard] at hJ
    let f := J.orderIsoOfFin hJ
    obtain ⟨c, h0, h1, h2⟩ := triple_fits hn v hv (i := (f 0).val) (j := (f 1).val) (k := (f 2).val)
      (f.strictMono (by decide : (0 : Fin 3) < 1)) (f.strictMono (by decide : (1 : Fin 3) < 2))
    refine ⟨c, mem_iInter₂.mpr (fun i hi => ?_)⟩
    obtain ⟨t, ht⟩ := f.surjective (⟨i, hi⟩ : ↥J)
    have he : (f t).val = i := congrArg Subtype.val ht
    rw [← he, hm]
    fin_cases t <;> assumption
  obtain ⟨c, hc⟩ := h
  exact ⟨c, fun i => (hm c i).mp (mem_iInter₂.mp hc i (Finset.mem_univ i))⟩

private abbrev Pair (n : ℕ) := {p : Fin n × Fin n // p.1 < p.2}

private theorem pairNonempty {n : ℕ} (hn : 3 ≤ n) : Nonempty (Pair n) :=
  ⟨⟨(⟨0, by omega⟩, ⟨1, by omega⟩), by change (0 : ℕ) < 1; decide⟩⟩

private def lowSlope {n : ℕ} (v : AffV n) (p : Pair n) : ℝ :=
  (v p.val.2 - v p.val.1 - 2 * affineRadius n) / (loc p.val.2 - loc p.val.1)

private def highSlope {n : ℕ} (v : AffV n) (p : Pair n) : ℝ :=
  (v p.val.2 - v p.val.1 + 2 * affineRadius n) / (loc p.val.2 - loc p.val.1)

private def slope {n : ℕ} (hn : 3 ≤ n) (v : AffV n) : ℝ :=
  Finset.univ.sup' (@Finset.univ_nonempty _ _ (pairNonempty hn)) (lowSlope v)

private def intercept {n : ℕ} (hn : 3 ≤ n) (v : AffV n) : ℝ :=
  Finset.univ.sup' ⟨⟨0, by omega⟩, Finset.mem_univ _⟩
    (fun i => v i - loc i * slope hn v - affineRadius n)

/-- Continuous coordinates encoding a best-guaranteed affine reconstruction. -/
def affineCode {n : ℕ} (hn : 3 ≤ n) (v : AffV n) : ℝ × ℝ := (intercept hn v, slope hn v)

private theorem continuous_slope {n : ℕ} (hn : 3 ≤ n) : Continuous (slope hn) := by
  apply Continuous.finset_sup'_apply
  intro i _
  unfold lowSlope
  fun_prop

theorem continuous_affineCode {n : ℕ} (hn : 3 ≤ n) : Continuous (affineCode hn) := by
  apply Continuous.prodMk _ (continuous_slope hn)
  apply Continuous.finset_sup'_apply
  intro i _
  have hs := continuous_slope hn
  fun_prop

private theorem slope_bounds {n : ℕ} (hn : 3 ≤ n) (v : AffV n) (hv : ‖v‖ ≤ 1) (p : Pair n) :
    lowSlope v p ≤ slope hn v ∧ slope hn v ≤ highSlope v p := by
  obtain ⟨c, hc⟩ := feasible hn v hv
  have hpair (u : Pair n) : lowSlope v u ≤ c.2 ∧ c.2 ≤ highSlope v u := by
    have hgap : 0 < loc u.val.2 - loc u.val.1 := by linarith [loc_gap u.property]
    obtain ⟨ha, hb⟩ := abs_le.mp (hc u.val.1)
    obtain ⟨hd, he⟩ := abs_le.mp (hc u.val.2)
    dsimp [line] at ha hb hd he
    constructor
    · apply (div_le_iff₀ hgap).mpr
      linarith
    · apply (le_div_iff₀ hgap).mpr
      linarith
  exact ⟨Finset.le_sup' _ (Finset.mem_univ p),
    (Finset.sup'_le _ _ (fun u _ => (hpair u).1)).trans (hpair p).2⟩

/-- The two stored coordinates meet the uniform error at every token. -/
theorem affineCode_error {n : ℕ} (hn : 3 ≤ n) (v : AffV n) (hv : ‖v‖ ≤ 1) (i : Fin n) :
    |line (affineCode hn v) i - v i| ≤ affineRadius n := by
  let s := slope hn v
  have hcross (j : Fin n) : v j - loc j * s - affineRadius n ≤ v i - loc i * s + affineRadius n := by
    rcases lt_trichotomy j i with h | h | h
    · have hh := (slope_bounds hn v hv (⟨(j, i), h⟩ : Pair n)).2
      have hd : 0 < loc i - loc j := by linarith [loc_gap h]
      have hle := (le_div_iff₀ hd).mp hh
      dsimp [s, highSlope] at *
      linarith
    · subst j
      have hr : 0 ≤ affineRadius n := Real.sqrt_nonneg _
      linarith
    · have hh := (slope_bounds hn v hv (⟨(i, j), h⟩ : Pair n)).1
      have hd : 0 < loc j - loc i := by linarith [loc_gap h]
      have hle := (div_le_iff₀ hd).mp hh
      dsimp [s, lowSlope] at *
      linarith
  have hlo : v i - loc i * s - affineRadius n ≤ intercept hn v :=
    Finset.le_sup' (fun j => v j - loc j * s - affineRadius n) (Finset.mem_univ i)
  have hup : intercept hn v ≤ v i - loc i * s + affineRadius n :=
    Finset.sup'_le _ _ (fun j _ => hcross j)
  change |intercept hn v + loc i * s - v i| ≤ _
  apply abs_le.mpr
  constructor <;> linarith

/-- Even unrestricted encoders cannot improve this error if their output is
decoded as an affine function of the token index. -/
theorem affine_decoder_floor {n : ℕ} (hn : 3 ≤ n) (S : AffV n → ℝ × ℝ) {ε : ℝ}
    (hS : ∀ v, ‖v‖ ≤ 1 → ∀ i, |line (S v) i - v i| ≤ ε) : affineRadius n ≤ ε := by
  let i : Fin n := ⟨0, by omega⟩
  let j : Fin n := ⟨n - 2, by omega⟩
  let k : Fin n := ⟨n - 1, by omega⟩
  have hij : i ≠ j := by intro h; have := congrArg Fin.val h; dsimp [i, j] at this; omega
  have hik : i ≠ k := by intro h; have := congrArg Fin.val h; dsimp [i, k] at this; omega
  have hjk : j ≠ k := by intro h; have := congrArg Fin.val h; dsimp [j, k] at this; omega
  have hn' : (3 : ℝ) ≤ n := by exact_mod_cast hn
  let w := edge n
  have hw := grid_edge hn
  change 0 < w ∧ w ≤ 1 / 2 at hw
  let z := contrast i j k w
  have hzsq : ‖z‖ ^ 2 = w ^ 2 + 1 + (1 - w) ^ 2 := contrast_norm hij hik hjk w
  have hz : 0 < ‖z‖ := by nlinarith [norm_nonneg z, sq_nonneg w, sq_nonneg (1 - w)]
  let v := ‖z‖⁻¹ • z
  have hv : ‖v‖ = 1 := by simp [v, norm_smul, hz.ne']
  have hiv : inner ℝ z v = ‖z‖ := by
    rw [real_inner_smul_right, real_inner_self_eq_norm_sq]; field_simp
  have hni : loc i = 0 := by simp [i, loc]
  have hnj : loc j = (n : ℝ) - 2 := by simp [j, loc, Nat.cast_sub (by omega : 2 ≤ n)]
  have hnk : loc k = (n : ℝ) - 1 := by simp [k, loc, Nat.cast_sub (by omega : 1 ≤ n)]
  have ha : w * line (S v) i - line (S v) j + (1 - w) * line (S v) k = 0 := by
    simp only [line, hni, hnj, hnk, w, edge]
    have hh : (n : ℝ) - 1 ≠ 0 := by linarith
    field_simp; ring
  let R (l : Fin n) := v l - line (S v) l
  have hR (l : Fin n) : |R l| ≤ ε := by simpa only [R, abs_sub_comm (v l)] using hS v hv.le l
  have heq : ‖z‖ = w * R i - R j + (1 - w) * R k := by
    rw [← hiv, contrast_inner]
    dsimp [R]
    linarith
  have hbound : ‖z‖ ≤ 2 * ε := by
    rw [heq]
    have hi := mul_le_mul_of_nonneg_left (abs_le.mp (hR i)).2 hw.1.le
    have hj := (abs_le.mp (hR j)).1
    have hk := mul_le_mul_of_nonneg_left (abs_le.mp (hR k)).2 (by linarith [hw.2] : 0 ≤ 1 - w)
    linarith
  have hh := radius_sq hn
  change affineRadius n ^ 2 = (1 - w * (1 - w)) / 2 at hh
  have hr : 0 ≤ affineRadius n := Real.sqrt_nonneg _
  have he : ‖z‖ = 2 * affineRadius n := by
    apply (sq_eq_sq₀ (norm_nonneg z) (mul_nonneg (by norm_num) hr)).mp
    nlinarith only [hzsq, hh]
  linarith

/-- Exact minimax error for the affine decoder class. A globally continuous
encoder attains the same bound as an arbitrary encoder. -/
theorem affine_isLeast {n : ℕ} (hn : 3 ≤ n) :
    IsLeast {ε : ℝ | ∃ S : AffV n → ℝ × ℝ, Continuous S ∧
      ∀ v, ‖v‖ ≤ 1 → ∀ i, |line (S v) i - v i| ≤ ε} (affineRadius n) :=
  ⟨⟨affineCode hn, continuous_affineCode hn, affineCode_error hn⟩,
    fun _ ⟨S, _, hS⟩ => affine_decoder_floor hn S hS⟩

/-- Every coordinate vertex lies in the closure of the free-logit softmax rows. -/
theorem free_vertex_in_closure {n : ℕ} (i : Fin n) : vertex i ∈ closure (range (freeRows n)) := by
  let k (j : Fin n) : ℝ := if j = i then 1 else 0
  have hlim := scalarRow_tendsto_max k i (by intro j hj; simp [k, hj])
  apply mem_closure_of_tendsto hlim
  refine Eventually.of_forall (fun t => ⟨fun j => t * k j, ?_⟩)
  rfl

private def reconstructed {n : ℕ} (c : ℝ × ℝ) : AffV n := WithLp.toLp 2 (line c)

/-- Query-time decoding applies the true softmax row to the fitted line. -/
def affineAnswer {n : ℕ} (c : ℝ × ℝ) (q : Fin n → ℝ) : ℝ :=
  inner ℝ (freeRows n q) (reconstructed c)

private theorem affineAnswer_iff {n : ℕ} [Nonempty (Fin n)] (S : AffV n → ℝ × ℝ) (ε : ℝ) :
    (∀ v, ‖v‖ ≤ 1 → ∀ q, |affineAnswer (S v) q - inner ℝ (freeRows n q) v| ≤ ε) ↔
    (∀ v, ‖v‖ ≤ 1 → ∀ i, |line (S v) i - v i| ≤ ε) := by
  constructor
  · intro h v hv i
    have ht : IsClosed {p : AffV n | |inner ℝ p (reconstructed (S v) - v)| ≤ ε} :=
      isClosed_le (continuous_id.inner continuous_const).abs continuous_const
    have hsub : range (freeRows n) ⊆ {p : AffV n | |inner ℝ p (reconstructed (S v) - v)| ≤ ε} := by
      rintro _ ⟨q, rfl⟩
      simpa only [mem_setOf_eq, inner_sub_right, affineAnswer] using h v hv q
    have hh := closure_minimal hsub ht (free_vertex_in_closure i)
    change |inner ℝ (vertex i) (reconstructed (S v) - v)| ≤ ε at hh
    simpa [vertex, EuclideanSpace.inner_single_left, reconstructed] using hh
  · intro h v hv q
    let p (i : Fin n) := freeRows n q i
    have hp (i) : 0 ≤ p i := (rowSoftmax_pos (fun (x : Fin n → ℝ) j => x j) q i).le
    have hs : ∑ i, p i = 1 := rowSoftmax_sum_one (fun (x : Fin n → ℝ) j => x j) q
    have heq : affineAnswer (S v) q - inner ℝ (freeRows n q) v =
        ∑ i, p i * (line (S v) i - v i) := by
      simp only [affineAnswer, freeRows_inner, mul_sub, Finset.sum_sub_distrib]
      rfl
    rw [heq]
    calc
      _ ≤ ∑ i, |p i * (line (S v) i - v i)| := Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ i, p i * ε := Finset.sum_le_sum (fun i _ => by
        rw [abs_mul, abs_of_nonneg (hp i)]
        exact mul_le_mul_of_nonneg_left (h v hv i) (hp i))
      _ = _ := by rw [← Finset.sum_mul, hs, one_mul]

/-- Exact minimax error for query-time softmax decoding of a continuous two-coordinate affine fit. -/
theorem free_affine_isLeast {n : ℕ} (hn : 3 ≤ n) :
    IsLeast {ε : ℝ | ∃ S : AffV n → ℝ × ℝ, Continuous S ∧ ∀ v, ‖v‖ ≤ 1 → ∀ q,
      |affineAnswer (S v) q - inner ℝ (freeRows n q) v| ≤ ε} (affineRadius n) := by
  letI : Nonempty (Fin n) := ⟨⟨0, by omega⟩⟩
  simpa only [affineAnswer_iff] using affine_isLeast hn

/-- Strict improvement over the exact continuous one-scalar optimum `1 / √2`. -/
theorem affineRadius_lt_one_scalar {n : ℕ} (hn : 3 ≤ n) : affineRadius n < 1 / Real.sqrt 2 := by
  have he := grid_edge hn
  have hsq : (1 / Real.sqrt 2) ^ 2 = (1 : ℝ) / 2 := by
    rw [div_pow, Real.sq_sqrt (by norm_num)]; norm_num
  have hp := mul_pos he.1 (by linarith [he.2] : 0 < 1 - edge n)
  nlinarith [radius_sq hn, Real.sqrt_nonneg ((1 - edge n * (1 - edge n)) / 2),
    show 0 ≤ 1 / Real.sqrt 2 by positivity]

/-- For `n ≥ 4` the exhibited nonlinear two-real encoder also beats every
two-linear-measurement encoder, even with unrestricted query-time decoding. -/
theorem affineRadius_lt_two_linear {n : ℕ} (hn : 4 ≤ n) {ε : ℝ}
    (h : ε ∈ rowAchievable (freeRows n) 2) :
    affineRadius n < ε := by
  have hd := (free_logits_isLeast (by omega : 0 < n) 2).2 h
  have hn' : (4 : ℝ) ≤ n := by exact_mod_cast hn
  have hfrac : (2 : ℝ) / n ≤ 1 / 2 := (div_le_iff₀ (by linarith)).mpr (by linarith)
  have hsq : (1 / Real.sqrt 2) ^ 2 = (1 : ℝ) / 2 := by
    rw [div_pow, Real.sq_sqrt (by norm_num)]; norm_num
  apply (affineRadius_lt_one_scalar (by omega : 3 ≤ n)).trans_le
  apply le_trans _ hd
  simp only [Nat.cast_ofNat]
  apply Real.le_sqrt_of_sq_le
  linarith

end SoftmaxAffineMemory

end
end StandaloneProofs.AutomataAndObservability.AttentionFiniteStateMemoryAndSoftmaxRankWidths
