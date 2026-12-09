import Mathlib

/-!
# Discrete Linear Dynamics, Schur–Jury Stability, Bernstein Enclosures, and Exact Piecewise-Polynomial Knot Tests

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
of discrete-time linear and affine recurrence dynamics, Banach-algebra spectral stability, degree-2
Schur–Jury stability criteria, non-normal transient amplification, exact ordered-field Bernstein
polynomial enclosures, separable convexification loss, quadratic capacity cones, and exact
piecewise-affine and piecewise-quadratic knot extrema tests:

1. **Part I — Ordered Transition Products, Variation of Constants, Fixed Points, Lag Lifts & Floquet Monodromy:**
   - Ordered noncommutative transition products `stepProd` and `transition` (`Φ(n, m) = A_{n-1} ⋯ A_m`)
     satisfying the cocycle law (`transition_mul`), autonomous power law (`transition_const`),
     multi-stage telescoping perturbation identity (`transition_sub`), and matrix covector pullback
     (`read_pullback`).
   - Exact finite-horizon variation of constants (`variation_of_constants`,
     `variation_of_constants_const`), fixed-point error evolution (`fixedPoint_error`), resolvent
     existence and uniqueness (`fixedPoint_of_inverse`, `fixedPoint_unique`), companion-state lifting
     of lag-`(W + 1)` recurrences (`lag_lift`), `k`-periodic Floquet monodromy one-lap reduction
     (`periodic_one_lap`), and exact fiber-block elimination with memory (`block_elimination`).

2. **Part II — Spectral Stability, Non-Normal Transient Growth, Degree-2 Schur–Jury Criteria & Forced Memory Bounds:**
   - Complex Banach-algebra discrete-time asymptotic stability: `‖a^n‖ → 0` iff the spectral radius
     satisfies `ρ(a) < 1` (`tendsto_norm_pow_iff_spectralRadius_lt_one`), proved via Gelfand's
     spectral radius formula.
   - Explicit `2 × 2` nilpotent non-normal transient witness (`nonnormal_transient`,
     `nonnormal_transient_schur_stable`): `A = !![0, 2; 0, 0]` satisfies the Schur–Jury criterion
     (`tr = 0`, `det = 0`, all eigenvalues equal `0`, and `A^n = 0` for `n ≥ 2`), yet doubles the
     unit vector `(0, 1)` to `(2, 0)` on step 1.
   - Exact degree-2 Schur–Jury stability criteria for real quadratics `λ² - h₀ λ - h₁`
     (`schur_two_iff`), companion determinants (`companion_two_det`, `schur_companion_two_iff`), and
     arbitrary real `2 × 2` matrices (`schur_matrix_two_iff`: all complex eigenvalues lie in the open
     unit disk iff `1 - tr A + det A > 0`, `1 + tr A + det A > 0`, and `1 - det A > 0`).
   - Geometric forced-recurrence bounds for contractive fiber blocks (`fiber_norm_le_sum`,
     `fiber_norm_le`, `memory_read_le`).

3. **Part III — Ordered-Field Bernstein Enclosures, Separable Convexification Loss, Finite Sign Covers & Capacity Cones:**
   - Exact Bernstein polynomial nonnegativity (`bernstein_eval_nonneg`), partition of unity
     (`bernstein_eval_sum`), convex-hull enclosure (`bernstein_hull`, `bernstein_hull_Icc`), and
     weighted rational ratio bounds (`ratio_lower_bound`, `ratio_upper_bound`) valid over every
     linearly ordered field `K` (including `ℚ`, dyadic subfields, and `ℝ`).
   - Separable projection relaxations (`joint_subset_projections`, `joint_subset_coordinates`,
     `bound_of_separable`, `max_le_of_separable`, `convexHull_subset_prod_hulls`,
     `convexHull_subset_pi_hulls`) paired with an explicit rational witness of strict convexification
     loss (`hull_strict_witness`).
   - Finite exact sign-cover reduction over preconnected root-free cells (`SameSign`,
     `root_free_sign`, `cell_sign`, `finite_cover`).
   - Radical-free ordered-field quadratic capacity-cone equivalence
     `(δ - J)² ≤ 4 K_c F ↔ ∀ ρ > 0, |δ - J| ≤ ρ F + K_c / ρ` (`cone_square_completion`,
     `cone_iff_forall_rho`, `cone_abs_le`) and anchored interval closure (`anchored_abs_le`,
     `anchored_mem_Icc`).

4. **Part IV — Exact Piecewise-Affine & Piecewise-Quadratic Knot Tests and Signed-Hinge Enclosures:**
   - Endpoint extremality for affine pieces (`affine_endpoint_le`, `affine_le_endpoint`) and exact
     endpoint-or-stationary-point minimum attainment for quadratic pieces (`quadratic_piece_min`)
     over any linearly ordered field `K`.
   - Unordered knot-bracket construction (`exists_knot_bracket`), exact piecewise-affine minimum and
     maximum reduction to `{l, u} ∪ (T ∩ [l, u])` (`knot_min`, `knot_max`, `knot_min_attained`,
     `knot_test`, `knot_test_upper`), and piecewise-quadratic minimum reduction to knots plus
     interior stationary points (`knot_min_quadratic`).
   - Signed-hinge (`max(k_i + P_i x, 0)`) affine-between-roots certification (`hinge_affine_on`,
     `hingeSum_affineBetweenKnots`), arbitrary multi-hinge knot tests (`hingeSum_knot_test`,
     `hingeSum_knot_test_upper`), and the canonical one-hinge test on `[l, u]` with `l ≤ 0 ≤ u`
     (`one_hinge_test`).

## Prior Art & Attribution

- **Discrete-Time Spectral Stability & Schur–Jury Criteria**
  (`Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`):
  - Israel Gelfand (1941), *"Normierte Ringe"*, *Matematicheskii Sbornik* 9(51):3–24 — spectral
    radius formula `ρ(a) = lim ‖a^n‖^(1/n)` underlying `tendsto_norm_pow_iff_spectralRadius_lt_one`.
  - Issai Schur (1917), *"Über Potenzreihen, die im Innern des Einheitskreises beschränkt sind"*,
    *Journal für die reine und angewandte Mathematik* 147:205–232, and Eliahu I. Jury (1964),
    *Theory and Application of the z-Transform Method*, Wiley — exact algebraic necessary and
    sufficient conditions for all roots of a real polynomial or real `2 × 2` matrix to lie in the
    open unit disk (`schur_two_iff`, `schur_matrix_two_iff`, `schur_companion_two_iff`).
  - Gaston Floquet (1883), *"Sur les équations différentielles linéaires à coefficients périodiques"*,
    *Annales Scientifiques de l'ÉNS* 12:47–88 — discrete periodic monodromy reduction
    (`periodic_one_lap`).
  - Lloyd N. Trefethen and Mark Embree (2005), *Spectra and Pseudospectra: The Behavior of
    Nonnormal Matrices and Operators*, Princeton University Press — non-normal transient growth
    despite zero spectral radius (`nonnormal_transient`, `nonnormal_transient_schur_stable`).
- **Ordered-Field Bernstein Enclosures & Exact Rational Bounds**
  (`Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge`):
  - Sergei N. Bernstein (1912), *"Démonstration du théorème de Weierstrass fondée sur le calcul des
    probabilités"*, *Communications of the Kharkov Mathematical Society* 13:1–2 — Bernstein basis
    polynomials, nonnegativity, and partition of unity (`bernstein_eval_nonneg`,
    `bernstein_eval_sum`).
  - Rida T. Farouki (2012), *"The Bernstein polynomial basis: A centennial retrospective"*,
    *Computer Aided Geometric Design* 29(6):379–419 — convex-hull enclosure property of Bernstein
    coefficients (`bernstein_hull`, `bernstein_hull_Icc`) and rational Bézier/Bernstein ratio bounds
    (`ratio_lower_bound`, `ratio_upper_bound`).
- **Piecewise-Polynomial Knot Tests, Signed Hinges, Capacity Cones & Separable Loss**
  (`Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`):
  - Exact radical-free ordered-field formulation of piecewise-affine and piecewise-quadratic knot
    minimization (`quadratic_piece_min`, `knot_min_attained`, `knot_test`, `knot_min_quadratic`),
    joint multi-hinge ReLU evaluation on a shared parameter (`hingeSum_knot_test`, `one_hinge_test`),
    the radical-free quadratic-vs-linear capacity cone equivalence (`cone_iff_forall_rho`,
    `anchored_mem_Icc`), finite preconnected sign-cover reduction (`finite_cover`), and the strict
    rational convexification-loss witness (`hull_strict_witness`).

## Scope & Non-Claims

- **Discrete-Time Linear & Affine Dynamics Scope:** Part I holds over arbitrary rings and modules
  (with noncommuting transition operators); Part II's `tendsto_norm_pow_iff_spectralRadius_lt_one`
  requires a complete complex normed algebra with `‖1‖ = 1` (complex Banach algebra), and
  `schur_two_iff` / `schur_matrix_two_iff` govern real degree-2 polynomials and real `2 × 2`
  matrices only (higher-degree Jury tables `d ≥ 3` are not claimed here).
- **Nonlinear Systems Boundary:** Linearized stability criteria (`ρ(A) < 1`, Schur–Jury) certify
  exact linear/affine recurrences and local Jacobians; they do not by themselves establish global
  asymptotic stability of nonlinear maps without an additional contraction or Lyapunov argument.
- **Bernstein & Sign-Cover Scope:** `bernstein_hull` and `bernstein_hull_Icc` assume the polynomial
  is already expressed in the degree-`n` Bernstein basis over a linearly ordered field `K`; basis
  conversion complexity and subdivision tightness rates are outside this module. Likewise,
  `finite_cover` is the logical soundness kernel for a finite exact sign cover; root isolation and
  cell coverage are explicit hypotheses rather than an extracted numerical root isolator.
- **One-Parameter Piecewise-Polynomial Scope:** Part IV characterizes exact global extrema on a
  one-dimensional closed interval `[l, u]` over any linearly ordered field `K` (including `ℚ` with
  no square roots); multivariable piecewise-quadratic optimization is outside scope.
-/

set_option autoImplicit false

namespace StandaloneProofs.AutomataAndObservability.DiscreteLinearDynamicsSchurJuryAndBernsteinEnclosures

open Filter Finset Polynomial Topology
open scoped ENNReal NNReal

/-!
## Part I — Ordered Transition Products, Variation of Constants, Fixed Points, Lag Lifts & Floquet Monodromy
-/

section Transitions

variable {R : Type*}

/-- The ordered product of stages `m, …, m + k - 1`, with the latest stage on the left:
`stepProd A m k = A (m + k - 1) * ⋯ * A m`. -/
def stepProd [Monoid R] (A : ℕ → R) (m : ℕ) : ℕ → R
  | 0 => 1
  | k + 1 => A (m + k) * stepProd A m k

/-- The discrete transition operator `Φ(n, m) = A (n - 1) * ⋯ * A m` (equal to `1` when `n ≤ m`). -/
def transition [Monoid R] (A : ℕ → R) (n m : ℕ) : R :=
  stepProd A m (n - m)

section MonoidTransitions

variable [Monoid R]

/-- Peel the earliest stage off the right of an ordered stage product. -/
theorem stepProd_succ_right (A : ℕ → R) (m k : ℕ) :
    stepProd A m (k + 1) = stepProd A (m + 1) k * A m := by
  induction k with
  | zero => simp [stepProd]
  | succ k ih =>
      rw [stepProd, ih, stepProd, mul_assoc, show m + (k + 1) = m + 1 + k by omega]

/-- An ordered stage product depends only on the `k` stages it multiplies. -/
theorem stepProd_congr {A B : ℕ → R} {m m' : ℕ} (k : ℕ) (h : ∀ j < k, A (m + j) = B (m' + j)) :
    stepProd A m k = stepProd B m' k := by
  induction k with
  | zero => rfl
  | succ k ih =>
      rw [stepProd, stepProd, h k (Nat.lt_succ_self k), ih fun j hj => h j (by omega)]

@[simp]
theorem transition_self (A : ℕ → R) (m : ℕ) : transition A m m = 1 := by
  simp [transition, stepProd]

/-- Peel the latest stage off the left of a transition product. -/
theorem transition_succ_left (A : ℕ → R) {m n : ℕ} (h : m ≤ n) :
    transition A (n + 1) m = A n * transition A n m := by
  unfold transition
  rw [Nat.succ_sub h, stepProd, Nat.add_sub_cancel' h]

/-- Peel the earliest stage off the right of a transition product. -/
theorem transition_succ_right (A : ℕ → R) {m n : ℕ} (h : m < n) :
    transition A n m = transition A n (m + 1) * A m := by
  unfold transition
  rw [show n - m = n - (m + 1) + 1 by omega, stepProd_succ_right]

/-- The discrete cocycle law: `Φ(n, k) * Φ(k, m) = Φ(n, m)` for `m ≤ k ≤ n`. -/
theorem transition_mul (A : ℕ → R) {m k n : ℕ} (h₁ : m ≤ k) (h₂ : k ≤ n) :
    transition A n k * transition A k m = transition A n m := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le h₂
  induction d with
  | zero => simp
  | succ d ih =>
      rw [← add_assoc, transition_succ_left A (by omega), transition_succ_left A (by omega),
        mul_assoc, ih (by omega)]

/-- The transition product of a constant operator sequence is a power. -/
theorem transition_const (A : R) (n m : ℕ) : transition (fun _ => A) n m = A ^ (n - m) := by
  unfold transition
  induction n - m with
  | zero => simp [stepProd]
  | succ k ih => rw [stepProd, ih, pow_succ']

end MonoidTransitions

/-- **Multi-stage one-sided product telescope.** In any (not necessarily commutative) ring, the
difference between two ordered transition products decomposes as a sum over stages of the new
suffix, the stage increment, and the old prefix. -/
theorem transition_sub [Ring R] (A B : ℕ → R) (n : ℕ) :
    transition B n 0 - transition A n 0 =
      ∑ k ∈ range n, transition B n (k + 1) * (B k - A k) * transition A k 0 := by
  induction n with
  | zero => simp
  | succ n ih =>
      rw [Finset.sum_range_succ, transition_self, one_mul,
        transition_succ_left B (Nat.zero_le n), transition_succ_left A (Nat.zero_le n)]
      have hterm : ∀ k ∈ range n, transition B (n + 1) (k + 1) * (B k - A k) * transition A k 0 =
          B n * (transition B n (k + 1) * (B k - A k) * transition A k 0) := by
        intro k hk
        rw [transition_succ_left B (by simp at hk; omega)]
        simp only [mul_assoc]
      rw [Finset.sum_congr rfl hterm, ← Finset.mul_sum, ← ih]
      noncomm_ring

/-- **Covector pullback through a matrix transition:** `c Φ(n, m) = (c Φ(n, m + 1)) A_m`. -/
theorem read_pullback {d : Type*} [Fintype d] [DecidableEq d] [CommRing R]
    (A : ℕ → Matrix d d R) (c : d → R) {m n : ℕ} (h : m < n) :
    Matrix.vecMul c (transition A n m) =
      Matrix.vecMul (Matrix.vecMul c (transition A n (m + 1))) (A m) := by
  rw [transition_succ_right A h, Matrix.vecMul_vecMul]

end Transitions

section AffineRecurrences

variable {R M : Type*} [Ring R] [AddCommGroup M] [Module R M]

/-- **Discrete variation of constants.** Only the prefix up to horizon `n` is required; no
continuation past `n` is assumed. -/
theorem variation_of_constants (A : ℕ → R) (b z : ℕ → M) (n : ℕ)
    (hz : ∀ j < n, z (j + 1) = A j • z j + b j) :
    z n = transition A n 0 • z 0 + ∑ j ∈ range n, transition A n (j + 1) • b j := by
  induction n with
  | zero => simp
  | succ n ih =>
      have prev := ih (fun j hj => hz j (by omega))
      have hterm : ∀ j ∈ range n, transition A (n + 1) (j + 1) • b j =
          A n • (transition A n (j + 1) • b j) := by
        intro j hj
        rw [transition_succ_left A (by simp at hj; omega), mul_smul]
      rw [hz n (by omega), prev, Finset.sum_range_succ, transition_self, one_smul,
        transition_succ_left A (Nat.zero_le n), mul_smul, Finset.sum_congr rfl hterm,
        ← Finset.smul_sum, smul_add]
      abel

/-- **Autonomous variation of constants:** `z_n = A^n z_0 + ∑_{j < n} A^{n - 1 - j} b_j`. -/
theorem variation_of_constants_const (A : R) (b z : ℕ → M)
    (hz : ∀ n, z (n + 1) = A • z n + b n) (n : ℕ) :
    z n = A ^ n • z 0 + ∑ j ∈ range n, A ^ (n - (j + 1)) • b j := by
  have h := variation_of_constants (fun _ => A) b z n (fun j _ => hz j)
  simp only [transition_const, Nat.sub_zero] at h
  exact h

/-- **Fixed-point error evolution:** around a fixed point `z* = A z* + b`, the displacement
evolves strictly by powers of `A`. -/
theorem fixedPoint_error (A : R) (b : M) (z : ℕ → M) (hz : ∀ n, z (n + 1) = A • z n + b)
    {zs : M} (hzs : zs = A • zs + b) (n : ℕ) : z n - zs = A ^ n • (z 0 - zs) := by
  induction n with
  | zero => simp
  | succ n ih =>
      calc z (n + 1) - zs = (A • z n + b) - (A • zs + b) := by rw [hz n, ← hzs]
        _ = A • (z n - zs) := by rw [smul_sub]; abel
        _ = A ^ (n + 1) • (z 0 - zs) := by rw [ih, ← mul_smul, pow_succ']

/-- **Resolvent fixed-point existence:** if `(1 - A) * u = 1`, then `u • b` is a fixed point of
`z ↦ A • z + b`. -/
theorem fixedPoint_of_inverse (A u : R) (b : M) (hu : (1 - A) * u = 1) :
    u • b = A • (u • b) + b := by
  have h : (1 - A) • (u • b) = b := by rw [← mul_smul, hu, one_smul]
  rw [sub_smul, one_smul] at h
  calc u • b = A • (u • b) + (u • b - A • (u • b)) := by abel
    _ = A • (u • b) + b := by rw [h]

/-- **Resolvent fixed-point uniqueness:** if `u * (1 - A) = 1`, then `u • b` is the unique fixed
point of `z ↦ A • z + b`. -/
theorem fixedPoint_unique (A u : R) (b zs : M) (hu : u * (1 - A) = 1)
    (hzs : zs = A • zs + b) : zs = u • b := by
  have h : (1 - A) • zs = b := by
    rw [sub_smul, one_smul]
    nth_rewrite 1 [hzs]
    abel
  rw [← h, ← mul_smul, hu, one_smul]

section LagLift

variable {W : ℕ}

/-- The stacked state of a lag-`(W + 1)` sequence, newest entry first: slot `r` holds
`e (n + W - r)`. -/
def stackState (e : ℕ → M) (W n : ℕ) : Fin (W + 1) → M :=
  fun r => e (n + W - r)

/-- The block companion step: row `0` applies the lag linear combination, and all lower rows shift
down by one index. -/
def companionStep (H : Fin (W + 1) → R) (X : Fin (W + 1) → M) : Fin (W + 1) → M :=
  fun r => if h : r.val = 0 then ∑ r', H r' • X r' else X ⟨r.val - 1, by omega⟩

/-- **Lag-to-companion lift:** a lag-`(W + 1)` linear recurrence
`e_{n + W + 1} = ∑_{r ≤ W} H_{n, r} • e_{n + W - r}` is an exact first-order recurrence on the
stacked state under `companionStep`. -/
theorem lag_lift (H : ℕ → Fin (W + 1) → R) (e : ℕ → M)
    (he : ∀ n, e (n + W + 1) = ∑ r : Fin (W + 1), H n r • e (n + W - r)) (n : ℕ) :
    stackState e W (n + 1) = companionStep (H n) (stackState e W n) := by
  funext r
  simp only [stackState, companionStep]
  split_ifs with h
  · rw [h, Nat.sub_zero, show n + 1 + W = n + W + 1 by omega, he n]
  · congr 1
    have := r.isLt
    omega

end LagLift

/-- A `k`-periodic sequence is invariant under shifting by any integer multiple of `k`. -/
theorem periodic_shift {X : Type*} (f : ℕ → X) {k : ℕ} (hf : ∀ n, f (n + k) = f n) (i n : ℕ) :
    f (i * k + n) = f n := by
  induction i with
  | zero => simp
  | succ i ih => rw [show (i + 1) * k + n = i * k + n + k by ring, hf, ih]

/-- **Discrete Floquet one-lap map:** when the coefficients `(A, b)` are `k`-periodic, advancing
one full period from `i * k` to `(i + 1) * k` is an autonomous affine map with monodromy
`Φ(k, 0)` and offset `∑_{j < k} Φ(k, j + 1) • b_j`. -/
theorem periodic_one_lap (A : ℕ → R) (b z : ℕ → M) (k : ℕ) (hA : ∀ n, A (n + k) = A n)
    (hb : ∀ n, b (n + k) = b n) (hz : ∀ n, z (n + 1) = A n • z n + b n) (i : ℕ) :
    z ((i + 1) * k) =
      transition A k 0 • z (i * k) + ∑ j ∈ range k, transition A k (j + 1) • b j := by
  have hA' : (fun n => A (i * k + n)) = A := funext (periodic_shift A hA i)
  have h := variation_of_constants (fun n => A (i * k + n)) (fun n => b (i * k + n))
    (fun n => z (i * k + n)) k (fun n _ => by simp only [← add_assoc]; exact hz (i * k + n))
  rw [hA'] at h
  simp only [periodic_shift b hb i, add_zero] at h
  rw [show (i + 1) * k = i * k + k by ring]
  exact h

/-- **Exact block elimination with memory:** eliminating an autonomous linear fiber block
`r_{n+1} = B • r_n + g_n` from a coupled scalar recurrence `a_{n+1} = α a_n + b_d + β(r_n)`
with an additive readout `β` yields the exact memory expansion
`β(B^n • r_0) + ∑_{j < n} β(B^{n - 1 - j} • g_j)`. -/
theorem block_elimination {S : Type*} [Ring S] (α bd : S) (β : M →+ S) (B : R)
    (a : ℕ → S) (r g : ℕ → M) (ha : ∀ n, a (n + 1) = α * a n + bd + β (r n))
    (hr : ∀ n, r (n + 1) = B • r n + g n) (n : ℕ) :
    a (n + 1) = α * a n + bd + β (B ^ n • r 0) + ∑ j ∈ range n, β (B ^ (n - (j + 1)) • g j) := by
  rw [ha n, variation_of_constants_const B g r hr n, map_add, map_sum]
  abel

end AffineRecurrences

/-!
## Part II — Spectral Stability, Non-Normal Transient Growth, Degree-2 Schur–Jury Criteria & Forced Memory Bounds
-/

section SpectralStability

variable {A : Type*} [NormedRing A] [NormedAlgebra ℂ A] [CompleteSpace A] [NormOneClass A]

/-- **Banach-algebra spectral stability:** in any complex Banach algebra with `‖1‖ = 1`, the
powers `a^n` converge to `0` in norm if and only if the spectral radius satisfies `ρ(a) < 1`. -/
theorem tendsto_norm_pow_iff_spectralRadius_lt_one (a : A) :
    Tendsto (fun n : ℕ => ‖a ^ n‖) atTop (𝓝 0) ↔ spectralRadius ℂ a < 1 := by
  constructor
  · intro h
    obtain ⟨N, hN, hN1⟩ := ((h.eventually (eventually_lt_nhds zero_lt_one)).and
      (eventually_ge_atTop 1)).exists
    have h1 : spectralRadius ℂ a ^ N ≤ spectralRadius ℂ (a ^ N) :=
      spectrum.spectralRadius_pow_le a N (by omega)
    have h2 : spectralRadius ℂ (a ^ N) ≤ ‖a ^ N‖₊ := spectrum.spectralRadius_le_nnnorm (a ^ N)
    have h3 : (‖a ^ N‖₊ : ℝ≥0∞) < 1 := by
      rw [ENNReal.coe_lt_one_iff, ← NNReal.coe_lt_coe, coe_nnnorm, NNReal.coe_one]
      exact hN
    have h4 : spectralRadius ℂ a ^ N < 1 := (h1.trans h2).trans_lt h3
    by_contra hge
    rw [not_lt] at hge
    exact absurd h4 (not_lt.2 (one_le_pow₀ hge))
  · intro h
    obtain ⟨r, hρr, hr1⟩ := ENNReal.lt_iff_exists_nnreal_btwn.1 h
    have hg := spectrum.pow_nnnorm_pow_one_div_tendsto_nhds_spectralRadius a
    have hev : ∀ᶠ n : ℕ in atTop, ‖a ^ n‖ ≤ (r : ℝ) ^ n := by
      filter_upwards [hg.eventually (eventually_lt_nhds hρr), eventually_ge_atTop 1] with n hn hn1
      have hpos : (0 : ℝ) < n := by exact_mod_cast hn1
      rw [one_div, ENNReal.rpow_inv_lt_iff hpos, ENNReal.rpow_natCast, ← ENNReal.coe_pow,
        ENNReal.coe_lt_coe] at hn
      have := NNReal.coe_lt_coe.2 hn
      rw [coe_nnnorm, NNReal.coe_pow] at this
      exact this.le
    have hr : (r : ℝ) < 1 := by exact_mod_cast ENNReal.coe_lt_one_iff.1 hr1
    exact tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds
      (tendsto_pow_atTop_nhds_zero_of_lt_one r.coe_nonneg hr)
      (Eventually.of_forall fun n => norm_nonneg _) hev

end SpectralStability

/-- **Non-normal transient growth witness (Trefethen–Embree):** the nilpotent matrix
`!![0, 2; 0, 0]` squares to zero (so every orbit vanishes from step 2 onward), yet doubles the
unit vector `(0, 1)` to `(2, 0)` on step 1. -/
theorem nonnormal_transient :
    (!![0, 2; 0, 0] : Matrix (Fin 2) (Fin 2) ℚ) ^ 2 = 0 ∧
      Matrix.mulVec (!![0, 2; 0, 0] : Matrix (Fin 2) (Fin 2) ℚ) ![0, 1] = ![2, 0] := by
  constructor
  · ext i j
    fin_cases i <;> fin_cases j <;> simp [pow_two, Matrix.mul_apply, Fin.sum_univ_two]
  · ext i
    fin_cases i <;> simp [Matrix.mulVec, dotProduct, Fin.sum_univ_two]

/-- Every power `n ≥ 2` of the nilpotent transient witness `!![0, 2; 0, 0]` vanishes identically. -/
theorem nonnormal_transient_pow_eq_zero {n : ℕ} (hn : 2 ≤ n) :
    (!![0, 2; 0, 0] : Matrix (Fin 2) (Fin 2) ℚ) ^ n = 0 := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hn
  rw [pow_add, nonnormal_transient.1, zero_mul]

section SchurJury

/-- **Degree-2 Schur–Jury stability test:** for real coefficients `h₀, h₁`, every complex root of
`λ² - h₀ λ - h₁ = 0` lies in the open unit disk `‖z‖ < 1` if and only if
`1 - h₀ - h₁ > 0`, `1 + h₀ - h₁ > 0`, and `1 + h₁ > 0`. -/
theorem schur_two_iff (h₀ h₁ : ℝ) :
    (∀ z : ℂ, z ^ 2 - h₀ * z - h₁ = 0 → ‖z‖ < 1) ↔
      (0 < 1 - h₀ - h₁ ∧ 0 < 1 + h₀ - h₁ ∧ 0 < 1 + h₁) := by
  constructor
  · intro H
    rcases le_or_gt 0 (h₀ ^ 2 + 4 * h₁) with hD | hD
    · set s := Real.sqrt (h₀ ^ 2 + 4 * h₁)
      have hs : s ^ 2 = h₀ ^ 2 + 4 * h₁ := Real.sq_sqrt hD
      have root : ∀ r : ℝ, r ^ 2 - h₀ * r - h₁ = 0 → |r| < 1 := by
        intro r hr
        have h := H r (by exact_mod_cast congrArg (fun t : ℝ => (t : ℂ)) hr)
        rwa [Complex.norm_real, Real.norm_eq_abs] at h
      have hr₁ := root ((h₀ + s) / 2) (by linear_combination hs / 4)
      have hr₂ := root ((h₀ - s) / 2) (by linear_combination hs / 4)
      obtain ⟨a₁, b₁⟩ := abs_lt.1 hr₁
      obtain ⟨a₂, b₂⟩ := abs_lt.1 hr₂
      refine ⟨?_, ?_, ?_⟩
      · have e : 1 - h₀ - h₁ = (1 - (h₀ + s) / 2) * (1 - (h₀ - s) / 2) := by
          linear_combination hs / 4
        rw [e]
        exact mul_pos (by linarith) (by linarith)
      · have e : 1 + h₀ - h₁ = (1 + (h₀ + s) / 2) * (1 + (h₀ - s) / 2) := by
          linear_combination hs / 4
        rw [e]
        exact mul_pos (by linarith) (by linarith)
      · have e : 1 + h₁ = 1 - (h₀ + s) / 2 * ((h₀ - s) / 2) := by
          linear_combination (-1 / 4 : ℝ) * hs
        have hm : |(h₀ + s) / 2 * ((h₀ - s) / 2)| < 1 := by
          rw [abs_mul]
          exact mul_lt_one_of_nonneg_of_lt_one_left (abs_nonneg _) hr₁ hr₂.le
        rw [e]
        linarith [(abs_lt.1 hm).2]
    · set s := Real.sqrt (-(h₀ ^ 2 + 4 * h₁))
      have hs : s ^ 2 = -(h₀ ^ 2 + 4 * h₁) := Real.sq_sqrt (by linarith)
      have hz := H ⟨h₀ / 2, s / 2⟩ (by
        apply Complex.ext
        · simp only [pow_two, Complex.sub_re, Complex.mul_re, Complex.ofReal_re,
            Complex.ofReal_im, Complex.zero_re]
          linear_combination (-1 / 4 : ℝ) * hs
        · simp only [pow_two, Complex.sub_im, Complex.mul_im, Complex.ofReal_re,
            Complex.ofReal_im, Complex.zero_im]
          ring)
      have hn : ‖(⟨h₀ / 2, s / 2⟩ : ℂ)‖ ^ 2 = -h₁ := by
        rw [Complex.sq_norm, Complex.normSq_apply]
        linear_combination hs / 4
      have hnorm : ‖(⟨h₀ / 2, s / 2⟩ : ℂ)‖ ^ 2 < 1 := by
        have h0 := norm_nonneg (⟨h₀ / 2, s / 2⟩ : ℂ)
        nlinarith
      refine ⟨?_, ?_, ?_⟩
      · nlinarith [sq_nonneg (1 - h₀ / 2)]
      · nlinarith [sq_nonneg (1 + h₀ / 2)]
      · linarith
  · rintro ⟨c₁, c₂, c₃⟩ z hz
    have hre : z.re ^ 2 - z.im ^ 2 - h₀ * z.re - h₁ = 0 := by
      have h := congrArg Complex.re hz
      simp only [pow_two, Complex.sub_re, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
        Complex.zero_re] at h
      linear_combination h
    have him : z.im * (2 * z.re - h₀) = 0 := by
      have h := congrArg Complex.im hz
      simp only [pow_two, Complex.sub_im, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im,
        Complex.zero_im] at h
      linear_combination h
    have hn : ‖z‖ ^ 2 = z.re ^ 2 + z.im ^ 2 := by
      rw [Complex.sq_norm, Complex.normSq_apply]
      ring
    suffices hsq : z.re ^ 2 + z.im ^ 2 < 1 by
      by_contra hge
      rw [not_lt] at hge
      nlinarith [norm_nonneg z]
    rcases mul_eq_zero.1 him with hy | hx
    · rw [hy] at hre ⊢
      have hlt : z.re < 1 := by
        by_contra h
        rw [not_lt] at h
        nlinarith [mul_nonneg (sub_nonneg.2 h) (show 0 ≤ z.re + 1 - h₀ by linarith)]
      have hgt : -1 < z.re := by
        by_contra h
        rw [not_lt] at h
        nlinarith [mul_nonneg (show 0 ≤ -(z.re + 1) by linarith)
          (show 0 ≤ -(z.re - 1 - h₀) by linarith)]
      nlinarith
    · have hx' : h₀ = 2 * z.re := by linarith
      rw [hx'] at hre
      linarith

/-- The `2 × 2` companion matrix `!![h₀, h₁; 1, 0]` has characteristic polynomial
`z² - h₀ z - h₁`. -/
theorem companion_two_det {R : Type*} [CommRing R] (h₀ h₁ z : R) :
    (z • (1 : Matrix (Fin 2) (Fin 2) R) - !![h₀, h₁; 1, 0]).det = z ^ 2 - h₀ * z - h₁ := by
  rw [Matrix.det_fin_two]
  simp
  ring

/-- **Real `2 × 2` matrix Schur–Jury test:** every complex eigenvalue of a real `2 × 2` matrix
`A` lies in the open unit disk if and only if `1 - tr A + det A > 0`, `1 + tr A + det A > 0`, and
`1 - det A > 0`. -/
theorem schur_matrix_two_iff (A : Matrix (Fin 2) (Fin 2) ℝ) :
    (∀ z : ℂ, (z • (1 : Matrix (Fin 2) (Fin 2) ℂ) - A.map (fun t : ℝ => (t : ℂ))).det = 0 →
        ‖z‖ < 1) ↔
      (0 < 1 - A.trace + A.det ∧ 0 < 1 + A.trace + A.det ∧ 0 < 1 - A.det) := by
  have key : ∀ z : ℂ, (z • (1 : Matrix (Fin 2) (Fin 2) ℂ) - A.map (fun t : ℝ => (t : ℂ))).det =
      z ^ 2 - ((A.trace : ℝ) : ℂ) * z - ((-A.det : ℝ) : ℂ) := by
    intro z
    rw [Matrix.det_fin_two, Matrix.trace_fin_two, Matrix.det_fin_two]
    simp
    ring
  simp_rw [key]
  rw [schur_two_iff]
  constructor <;> rintro ⟨h₁, h₂, h₃⟩ <;> exact ⟨by linarith, by linarith, by linarith⟩

/-- **Companion-matrix Schur–Jury criterion:** the real `2 × 2` companion matrix
`!![h₀, h₁; 1, 0]` is Schur-stable iff `1 - h₀ - h₁ > 0`, `1 + h₀ - h₁ > 0`, and `1 + h₁ > 0`. -/
theorem schur_companion_two_iff (h₀ h₁ : ℝ) :
    (∀ z : ℂ, (z • (1 : Matrix (Fin 2) (Fin 2) ℂ) -
        (!![h₀, h₁; 1, 0] : Matrix (Fin 2) (Fin 2) ℝ).map (fun t : ℝ => (t : ℂ))).det = 0 →
        ‖z‖ < 1) ↔
      (0 < 1 - h₀ - h₁ ∧ 0 < 1 + h₀ - h₁ ∧ 0 < 1 + h₁) := by
  rw [schur_matrix_two_iff]
  have htr : (!![h₀, h₁; 1, 0] : Matrix (Fin 2) (Fin 2) ℝ).trace = h₀ := by
    simp [Matrix.trace_fin_two]
  have hdet : (!![h₀, h₁; 1, 0] : Matrix (Fin 2) (Fin 2) ℝ).det = -h₁ := by
    simp [Matrix.det_fin_two]
  rw [htr, hdet]
  constructor <;> rintro ⟨a, b, c⟩ <;> exact ⟨by linarith, by linarith, by linarith⟩

/-- The real non-normal transient matrix `!![0, 2; 0, 0]` is strictly Schur-stable (all complex
eigenvalues satisfy `‖z‖ < 1`), contrasting directly with its single-step gain of `2`. -/
theorem nonnormal_transient_schur_stable :
    ∀ z : ℂ, (z • (1 : Matrix (Fin 2) (Fin 2) ℂ) -
        (!![0, 2; 0, 0] : Matrix (Fin 2) (Fin 2) ℝ).map (fun t : ℝ => (t : ℂ))).det = 0 →
      ‖z‖ < 1 := by
  rw [schur_matrix_two_iff]
  norm_num [Matrix.trace_fin_two, Matrix.det_fin_two]

end SchurJury

section ForcedMemory

variable {𝕜 E : Type*} [NontriviallyNormedField 𝕜] [SeminormedAddCommGroup E] [NormedSpace 𝕜 E]

/-- **Forced fiber-block geometric sum bound:** with `‖B‖ ≤ b` and forcing bounded by `G`,
`‖r_n‖ ≤ b^n ‖r_0‖ + G ∑_{i < n} b^i`. -/
theorem fiber_norm_le_sum (B : E →L[𝕜] E) (r g : ℕ → E) {b G : ℝ} (hb : 0 ≤ b) (hB : ‖B‖ ≤ b)
    (hg : ∀ n, ‖g n‖ ≤ G) (hr : ∀ n, r (n + 1) = B (r n) + g n) (n : ℕ) :
    ‖r n‖ ≤ b ^ n * ‖r 0‖ + G * ∑ i ∈ range n, b ^ i := by
  induction n with
  | zero => simp
  | succ n ih =>
      have hBr : ‖B (r n)‖ ≤ b * ‖r n‖ :=
        (B.le_opNorm (r n)).trans (mul_le_mul_of_nonneg_right hB (norm_nonneg _))
      have hsum : ∑ i ∈ range (n + 1), b ^ i = b * ∑ i ∈ range n, b ^ i + 1 := by
        rw [Finset.sum_range_succ', Finset.mul_sum, pow_zero]
        exact congrArg (· + 1) (Finset.sum_congr rfl fun i _ => pow_succ' b i)
      calc ‖r (n + 1)‖ ≤ ‖B (r n)‖ + ‖g n‖ := by rw [hr n]; exact norm_add_le _ _
        _ ≤ b * (b ^ n * ‖r 0‖ + G * ∑ i ∈ range n, b ^ i) + G :=
            add_le_add (hBr.trans (mul_le_mul_of_nonneg_left ih hb)) (hg n)
        _ = b ^ (n + 1) * ‖r 0‖ + G * ∑ i ∈ range (n + 1), b ^ i := by rw [hsum]; ring

/-- **Closed-form contractive fiber bound:** for `0 ≤ b < 1`,
`‖r_n‖ ≤ b^n ‖r_0‖ + G (1 - b^n) / (1 - b)`. -/
theorem fiber_norm_le (B : E →L[𝕜] E) (r g : ℕ → E) {b G : ℝ} (hb : 0 ≤ b) (hb1 : b < 1)
    (hB : ‖B‖ ≤ b) (hg : ∀ n, ‖g n‖ ≤ G) (hr : ∀ n, r (n + 1) = B (r n) + g n) (n : ℕ) :
    ‖r n‖ ≤ b ^ n * ‖r 0‖ + G * ((1 - b ^ n) / (1 - b)) := by
  have h := fiber_norm_le_sum B r g hb hB hg hr n
  rwa [geom_sum_eq hb1.ne, ← neg_div_neg_eq, neg_sub, neg_sub] at h

/-- **Continuous readout memory bound:** any continuous linear readout `β` of a contractive
forced fiber block obeys `‖β (r_n)‖ ≤ ‖β‖ * (b^n ‖r_0‖ + G (1 - b^n) / (1 - b))`. -/
theorem memory_read_le (β : E →L[𝕜] 𝕜) (B : E →L[𝕜] E) (r g : ℕ → E) {b G : ℝ} (hb : 0 ≤ b)
    (hb1 : b < 1) (hB : ‖B‖ ≤ b) (hg : ∀ n, ‖g n‖ ≤ G) (hr : ∀ n, r (n + 1) = B (r n) + g n)
    (n : ℕ) : ‖β (r n)‖ ≤ ‖β‖ * (b ^ n * ‖r 0‖ + G * ((1 - b ^ n) / (1 - b))) :=
  (β.le_opNorm (r n)).trans
    (mul_le_mul_of_nonneg_left (fiber_norm_le B r g hb hb1 hB hg hr n) (norm_nonneg _))

end ForcedMemory

/-!
## Part III — Ordered-Field Bernstein Enclosures, Separable Convexification Loss, Finite Sign Covers & Capacity Cones
-/

section BernsteinEnclosures

variable {K : Type*} [Field K] [LinearOrder K] [IsStrictOrderedRing K]

/-- Every Bernstein basis polynomial `B_{n, k}(x)` is nonnegative on `[0, 1]` over any linearly
ordered field `K` (`ℚ`, dyadics, `ℝ`). -/
theorem bernstein_eval_nonneg (n k : ℕ) {x : K} (h0 : 0 ≤ x) (h1 : x ≤ 1) :
    0 ≤ (bernsteinPolynomial K n k).eval x := by
  have h1' : 0 ≤ 1 - x := sub_nonneg.mpr h1
  simp only [bernsteinPolynomial, eval_mul, eval_natCast, eval_pow, eval_X, eval_sub, eval_one]
  positivity

omit [LinearOrder K] [IsStrictOrderedRing K] in
/-- The degree-`n` Bernstein basis forms a partition of unity at every point of `K`. -/
theorem bernstein_eval_sum (n : ℕ) (x : K) :
    ∑ k ∈ range (n + 1), (bernsteinPolynomial K n k).eval x = 1 := by
  rw [← eval_finsetSum, bernsteinPolynomial.sum, eval_one]

/-- **Ordered-field Bernstein convex-hull property:** if every Bernstein coefficient `b k` lies in
`[m, M]`, then `∑_{k ≤ n} b_k B_{n, k}(x) ∈ [m, M]` for every `x ∈ [0, 1]`. -/
theorem bernstein_hull (n : ℕ) (b : ℕ → K) {m M : K}
    (hb : ∀ k ∈ range (n + 1), m ≤ b k ∧ b k ≤ M) {x : K} (h0 : 0 ≤ x) (h1 : x ≤ 1) :
    m ≤ ∑ k ∈ range (n + 1), b k * (bernsteinPolynomial K n k).eval x ∧
      ∑ k ∈ range (n + 1), b k * (bernsteinPolynomial K n k).eval x ≤ M := by
  have hw : ∀ k ∈ range (n + 1), 0 ≤ (bernsteinPolynomial K n k).eval x :=
    fun k _ => bernstein_eval_nonneg n k h0 h1
  constructor
  · calc m = ∑ k ∈ range (n + 1), m * (bernsteinPolynomial K n k).eval x := by
          rw [← Finset.mul_sum, bernstein_eval_sum, mul_one]
      _ ≤ ∑ k ∈ range (n + 1), b k * (bernsteinPolynomial K n k).eval x :=
          Finset.sum_le_sum fun k hk => mul_le_mul_of_nonneg_right (hb k hk).1 (hw k hk)
  · calc ∑ k ∈ range (n + 1), b k * (bernsteinPolynomial K n k).eval x
          ≤ ∑ k ∈ range (n + 1), M * (bernsteinPolynomial K n k).eval x :=
          Finset.sum_le_sum fun k hk => mul_le_mul_of_nonneg_right (hb k hk).2 (hw k hk)
      _ = M := by rw [← Finset.mul_sum, bernstein_eval_sum, mul_one]

/-- **Bernstein convex-hull property on an arbitrary closed interval `[a, b]`:** after the exact
affine rescaling `t = (x - a) / (b - a)` with `a < b`, the Bernstein expansion lies between the
minimum and maximum of its coefficients over any linearly ordered field `K`. -/
theorem bernstein_hull_Icc (n : ℕ) (c : ℕ → K) {a b m M x : K} (hab : a < b)
    (hc : ∀ k ∈ range (n + 1), m ≤ c k ∧ c k ≤ M) (hax : a ≤ x) (hxb : x ≤ b) :
    m ≤ ∑ k ∈ range (n + 1), c k * (bernsteinPolynomial K n k).eval ((x - a) / (b - a)) ∧
      ∑ k ∈ range (n + 1), c k * (bernsteinPolynomial K n k).eval ((x - a) / (b - a)) ≤ M := by
  have hba : 0 < b - a := sub_pos.mpr hab
  have h0 : 0 ≤ (x - a) / (b - a) := div_nonneg (sub_nonneg.mpr hax) hba.le
  have h1 : (x - a) / (b - a) ≤ 1 := (div_le_one hba).mpr (sub_le_sub_right hxb a)
  exact bernstein_hull n c hc h0 h1

/-- **Weighted Bernstein-ratio lower bound:** if every denominator coefficient `d k` is positive,
every basis evaluation `B k` is nonnegative, and `∑ d k * B k > 0`, then the rational function
`(∑ n_k B_k) / (∑ d_k B_k)` lies above any common lower bound `m ≤ n_k / d_k`. -/
theorem ratio_lower_bound {ι : Type*} (s : Finset ι) (n d B : ι → K) (m : K)
    (hd : ∀ k ∈ s, 0 < d k) (hB : ∀ k ∈ s, 0 ≤ B k) (hm : ∀ k ∈ s, m ≤ n k / d k)
    (hpos : 0 < ∑ k ∈ s, d k * B k) :
    m ≤ (∑ k ∈ s, n k * B k) / ∑ k ∈ s, d k * B k := by
  rw [le_div_iff₀ hpos, Finset.mul_sum]
  refine Finset.sum_le_sum fun k hk => ?_
  have h1 : m * d k ≤ n k := (le_div_iff₀ (hd k hk)).1 (hm k hk)
  calc m * (d k * B k) = (m * d k) * B k := by ring
    _ ≤ n k * B k := mul_le_mul_of_nonneg_right h1 (hB k hk)

/-- **Weighted Bernstein-ratio upper bound:** symmetric upper enclosure for rational functions in
a nonnegative basis with positive denominator coefficients. -/
theorem ratio_upper_bound {ι : Type*} (s : Finset ι) (n d B : ι → K) (M : K)
    (hd : ∀ k ∈ s, 0 < d k) (hB : ∀ k ∈ s, 0 ≤ B k) (hM : ∀ k ∈ s, n k / d k ≤ M)
    (hpos : 0 < ∑ k ∈ s, d k * B k) :
    (∑ k ∈ s, n k * B k) / ∑ k ∈ s, d k * B k ≤ M := by
  rw [div_le_iff₀ hpos, Finset.mul_sum]
  refine Finset.sum_le_sum fun k hk => ?_
  have h1 : n k ≤ M * d k := (div_le_iff₀ (hd k hk)).1 (hM k hk)
  calc n k * B k ≤ (M * d k) * B k := mul_le_mul_of_nonneg_right h1 (hB k hk)
    _ = M * (d k * B k) := by ring

end BernsteinEnclosures

section SeparableRelaxation

open Set

variable {α β : Type*}

/-- A joint set in a product lies inside the Cartesian product of its projections. -/
theorem joint_subset_projections (S : Set (α × β)) :
    S ⊆ (Prod.fst '' S) ×ˢ (Prod.snd '' S) :=
  Set.subset_prod

/-- A joint set in a dependent product lies inside the product of its coordinate projections. -/
theorem joint_subset_coordinates {ι : Type*} {X : ι → Type*} (S : Set (∀ i, X i)) :
    S ⊆ (univ : Set ι).pi fun i => (fun x => x i) '' S :=
  fun x hx _ _ => ⟨x, hx, rfl⟩

/-- Any upper bound valid on a separable relaxation `P ⊇ S` remains valid on the joint set `S`. -/
theorem bound_of_separable {γ : Type*} [Preorder γ] {S P : Set α} (hSP : S ⊆ P) (f : α → γ)
    {c : γ} (h : ∀ p ∈ P, f p ≤ c) : ∀ p ∈ S, f p ≤ c :=
  fun p hp => h p (hSP hp)

/-- The maximum of `f` over a separable relaxation `P ⊇ S` dominates its joint maximum on `S`;
the gap `b - a` is the relaxation / convexification loss. -/
theorem max_le_of_separable {γ : Type*} [Preorder γ] {S P : Set α} (hSP : S ⊆ P) (f : α → γ)
    {a b : γ} (ha : IsGreatest (f '' S) a) (hb : IsGreatest (f '' P) b) : a ≤ b := by
  obtain ⟨p, hp, rfl⟩ := ha.1
  exact hb.2 ⟨p, hSP hp, rfl⟩

section HullInclusion

variable {𝕜 : Type*} [Field 𝕜] [LinearOrder 𝕜] [IsStrictOrderedRing 𝕜]

/-- The joint convex hull lies inside the product of the two coordinate convex hulls. -/
theorem convexHull_subset_prod_hulls {E F : Type*} [AddCommGroup E] [Module 𝕜 E]
    [AddCommGroup F] [Module 𝕜 F] (S : Set (E × F)) :
    convexHull 𝕜 S ⊆ convexHull 𝕜 (Prod.fst '' S) ×ˢ convexHull 𝕜 (Prod.snd '' S) := by
  rw [← convexHull_prod]
  exact convexHull_mono Set.subset_prod

omit [IsStrictOrderedRing 𝕜] in
/-- The joint convex hull lies inside the Cartesian product of the per-coordinate convex hulls. -/
theorem convexHull_subset_pi_hulls {ι : Type*} {X : ι → Type*} [∀ i, AddCommGroup (X i)]
    [∀ i, Module 𝕜 (X i)] (S : Set (∀ i, X i)) :
    convexHull 𝕜 S ⊆ (univ : Set ι).pi fun i => convexHull 𝕜 ((fun x => x i) '' S) :=
  convexHull_min (fun x hx _ _ => subset_convexHull 𝕜 _ ⟨x, hx, rfl⟩)
    (convex_pi fun _ _ => convex_convexHull 𝕜 _)

end HullInclusion

/-- **Strict convexification loss witness over `ℚ`:** for `S = {(0, 0), (1, 1)}`, the point
`(1, 0)` belongs to the product of coordinate convex hulls but not to `convexHull ℚ S`, and the
linear objective `x - y` is `≤ 0` everywhere on `convexHull ℚ S` while attaining `1` at `(1, 0)`. -/
theorem hull_strict_witness :
    ((1 : ℚ), (0 : ℚ)) ∈ convexHull ℚ (Prod.fst '' ({(0, 0), (1, 1)} : Set (ℚ × ℚ))) ×ˢ
        convexHull ℚ (Prod.snd '' ({(0, 0), (1, 1)} : Set (ℚ × ℚ))) ∧
      ((1 : ℚ), (0 : ℚ)) ∉ convexHull ℚ ({(0, 0), (1, 1)} : Set (ℚ × ℚ)) ∧
      (∀ p ∈ convexHull ℚ ({(0, 0), (1, 1)} : Set (ℚ × ℚ)), p.1 - p.2 ≤ 0) ∧
      ((1 : ℚ) - 0 = 1) := by
  have hconv : Convex ℚ {p : ℚ × ℚ | p.1 = p.2} := by
    intro p hp q hq a b _ _ _
    simp only [mem_setOf_eq, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd] at hp hq ⊢
    rw [hp, hq]
  have hdiag : convexHull ℚ ({(0, 0), (1, 1)} : Set (ℚ × ℚ)) ⊆ {p : ℚ × ℚ | p.1 = p.2} :=
    convexHull_min (by rintro p (rfl | rfl) <;> simp) hconv
  refine ⟨⟨subset_convexHull ℚ _ ⟨(1, 1), by simp, rfl⟩,
      subset_convexHull ℚ _ ⟨(0, 0), by simp, rfl⟩⟩, fun h => ?_, fun p hp => ?_, by norm_num⟩
  · have := hdiag h
    simp at this
  · have : p.1 = p.2 := hdiag hp
    rw [this, sub_self]

end SeparableRelaxation

section FiniteSignCover

/-- Exact trichotomous sign agreement on `ℝ` (`< 0`, `= 0`, `> 0`). -/
def SameSign (a b : ℝ) : Prop :=
  (0 ≤ a ↔ 0 ≤ b) ∧ (0 < a ↔ 0 < b)

/-- A continuous function without roots on a preconnected set has constant sign there. -/
theorem root_free_sign {s : Set ℝ} {f : ℝ → ℝ}
    (hs : IsPreconnected s) (hf : ContinuousOn f s)
    (hn : ∀ x ∈ s, f x ≠ 0) {x y : ℝ} (hx : x ∈ s) (hy : y ∈ s) :
    SameSign (f x) (f y) := by
  rcases hs.mapsTo_Ioi_or_Iio hf hn with hp | hm
  · have hxp : 0 < f x := hp hx
    have hyp : 0 < f y := hp hy
    exact ⟨iff_of_true hxp.le hyp.le, iff_of_true hxp hyp⟩
  · have hxn : f x < 0 := hm hx
    have hyn : f y < 0 := hm hy
    exact ⟨iff_of_false (not_le_of_gt hxn) (not_le_of_gt hyn),
      iff_of_false (not_lt_of_ge hxn.le) (not_lt_of_ge hyn.le)⟩

/-- On a preconnected cell where a continuous function is either identically zero or root-free,
any two points have the same sign. -/
theorem cell_sign {s : Set ℝ} {f : ℝ → ℝ}
    (hs : IsPreconnected s) (hf : ContinuousOn f s)
    (hz : (∀ x ∈ s, f x = 0) ∨ (∀ x ∈ s, f x ≠ 0))
    {x y : ℝ} (hx : x ∈ s) (hy : y ∈ s) : SameSign (f x) (f y) := by
  rcases hz with hz | hn
  · rw [hz x hx, hz y hy]; exact ⟨Iff.rfl, Iff.rfl⟩
  · exact root_free_sign hs hf hn hx hy

/-- **Finite exact sign-cover reduction:** a sign-determined predicate `p` holds throughout a
domain covered by finitely many preconnected cells (each either zero or root-free for every
indicator `f i`) if and only if `p` holds at one sample point per cell. -/
theorem finite_cover {C I : Type*} [Fintype C] [Fintype I]
    (domain : Set ℝ) (cell : C → Set ℝ) (sample : C → ℝ)
    (f : I → ℝ → ℝ) (p : ℝ → Prop)
    (hcover : ∀ x ∈ domain, ∃ c, x ∈ cell c)
    (hsub : ∀ c, cell c ⊆ domain) (hmem : ∀ c, sample c ∈ cell c)
    (hconn : ∀ c, IsPreconnected (cell c))
    (hcont : ∀ c i, ContinuousOn (f i) (cell c))
    (hzero : ∀ c i, (∀ x ∈ cell c, f i x = 0) ∨ (∀ x ∈ cell c, f i x ≠ 0))
    (hdec : ∀ x y, (∀ i, SameSign (f i x) (f i y)) → (p x ↔ p y)) :
    (∀ x ∈ domain, p x) ↔ ∀ c, p (sample c) := by
  constructor
  · intro h c; exact h (sample c) (hsub c (hmem c))
  · intro h x hx
    obtain ⟨c, hc⟩ := hcover x hx
    apply (hdec x (sample c) (fun i =>
      cell_sign (hconn c) (hcont c i) (hzero c i) hc (hmem c))).mpr
    exact h c

end FiniteSignCover

section CapacityCone

open Set

variable {K : Type*} [Field K]

/-- **Square completion for the quadratic capacity cone:**
`(ρ F + K_c / ρ)² - 4 K_c F = (ρ F - K_c / ρ)²`. -/
theorem cone_square_completion (ρ F Kc : K) (hρ : ρ ≠ 0) :
    (ρ * F + Kc / ρ) ^ 2 - 4 * Kc * F = (ρ * F - Kc / ρ) ^ 2 := by
  field_simp
  ring

variable [LinearOrder K] [IsStrictOrderedRing K]

/-- **Radical-free capacity-cone equivalence over any linearly ordered field:** with `F ≥ 0` and
`K_c > 0`, the quadratic cone `(δ - J)² ≤ 4 K_c F` holds iff the linear family
`|δ - J| ≤ ρ F + K_c / ρ` holds for every `ρ > 0`. The converse witness `ρ = 2 K_c / |δ - J|`
requires no square roots, so the equivalence holds verbatim over `ℚ`. -/
theorem cone_iff_forall_rho {δ J F Kc : K} (hF : 0 ≤ F) (hK : 0 < Kc) :
    (δ - J) ^ 2 ≤ 4 * Kc * F ↔ ∀ ρ : K, 0 < ρ → |δ - J| ≤ ρ * F + Kc / ρ := by
  constructor
  · intro hc ρ hρ
    have hsq := cone_square_completion ρ F Kc hρ.ne'
    have hle : (δ - J) ^ 2 ≤ (ρ * F + Kc / ρ) ^ 2 := by
      nlinarith [sq_nonneg (ρ * F - Kc / ρ)]
    exact abs_le_of_sq_le_sq hle (by positivity)
  · intro H
    by_contra hlt
    rw [not_le] at hlt
    have hKF : 0 ≤ 4 * Kc * F := by positivity
    have hne : δ - J ≠ 0 := by
      intro h
      rw [h] at hlt
      linarith [show (0 : K) ^ 2 = 0 by ring]
    have hd : 0 < |δ - J| := abs_pos.mpr hne
    have hd2 : |δ - J| ^ 2 = (δ - J) ^ 2 := sq_abs _
    have h := H (2 * Kc / |δ - J|) (by positivity)
    have e1 : 2 * Kc / |δ - J| * F + Kc / (2 * Kc / |δ - J|) =
        (4 * Kc * F + |δ - J| ^ 2) / (2 * |δ - J|) := by
      field_simp
      ring
    rw [e1, le_div_iff₀ (by positivity)] at h
    nlinarith

/-- Forward linear certificate from the quadratic capacity cone. -/
theorem cone_abs_le {δ J F Kc ρ : K} (hF : 0 ≤ F) (hK : 0 < Kc) (hρ : 0 < ρ)
    (hc : (δ - J) ^ 2 ≤ 4 * Kc * F) : |δ - J| ≤ ρ * F + Kc / ρ :=
  (cone_iff_forall_rho hF hK).1 hc ρ hρ

/-- **Anchored deviation closure:** if `(v - v₀ - J)² ≤ 4 K_c F`, `|J| ≤ D`, and
`4 K_c F ≤ (D - |J|)²`, then `|v - v₀| ≤ D` (with no sign assumptions on `K_c` or `F`). -/
theorem anchored_abs_le {v v₀ J F Kc D : K} (hc : (v - v₀ - J) ^ 2 ≤ 4 * Kc * F)
    (hJ : |J| ≤ D) (hD : 4 * Kc * F ≤ (D - |J|) ^ 2) : |v - v₀| ≤ D := by
  have h1 : |v - v₀ - J| ≤ D - |J| := abs_le_of_sq_le_sq (hc.trans hD) (sub_nonneg.mpr hJ)
  calc |v - v₀| = |(v - v₀ - J) + J| := by rw [sub_add_cancel]
    _ ≤ |v - v₀ - J| + |J| := abs_add_le _ _
    _ ≤ D := by linarith

/-- **Anchored interval closure:** when the budget `D` fits inside the anchor's margins to
`[L, U]`, both the anchor `v₀` and the certified value `v` lie in `[L, U]`. -/
theorem anchored_mem_Icc {v v₀ J F Kc D L U : K} (hc : (v - v₀ - J) ^ 2 ≤ 4 * Kc * F)
    (hJ : |J| ≤ D) (hD : 4 * Kc * F ≤ (D - |J|) ^ 2) (hL : D ≤ v₀ - L) (hU : D ≤ U - v₀) :
    v₀ ∈ Icc L U ∧ v ∈ Icc L U := by
  have h := abs_le.1 (anchored_abs_le hc hJ hD)
  have hD0 : 0 ≤ D := (abs_nonneg J).trans hJ
  exact ⟨⟨by linarith, by linarith⟩, ⟨by linarith, by linarith⟩⟩

end CapacityCone

/-!
## Part IV — Exact Piecewise-Affine & Piecewise-Quadratic Knot Tests and Signed-Hinge Enclosures
-/

section PiecewisePolynomialKnots

variable {K : Type*} [Field K] [LinearOrder K] [IsStrictOrderedRing K]

section Pieces

/-- An affine function on `[p, q]` is bounded below by its smaller endpoint value. -/
theorem affine_endpoint_le {a b p q x : K} (hpx : p ≤ x) (hxq : x ≤ q) :
    min (a * p + b) (a * q + b) ≤ a * x + b := by
  rcases le_total 0 a with ha | ha
  · exact (min_le_left _ _).trans (by nlinarith)
  · exact (min_le_right _ _).trans (by nlinarith)

/-- An affine function on `[p, q]` is bounded above by its larger endpoint value. -/
theorem affine_le_endpoint {a b p q x : K} (hpx : p ≤ x) (hxq : x ≤ q) :
    a * x + b ≤ max (a * p + b) (a * q + b) := by
  rcases le_total 0 a with ha | ha
  · exact (by nlinarith : a * x + b ≤ a * q + b).trans (le_max_right _ _)
  · exact (by nlinarith : a * x + b ≤ a * p + b).trans (le_max_left _ _)

/-- **Exact quadratic-piece minimum attainment over any linearly ordered field:** for any
`x ∈ [p, q]`, some `y` that is either `p`, `q`, or an interior stationary point `2 a y + b = 0`
satisfies `a y² + b y + c ≤ a x² + b x + c`. -/
theorem quadratic_piece_min {a b c p q x : K} (hpx : p ≤ x) (hxq : x ≤ q) :
    ∃ y, (y = p ∨ y = q ∨ (p < y ∧ y < q ∧ 2 * a * y + b = 0)) ∧
      a * y ^ 2 + b * y + c ≤ a * x ^ 2 + b * x + c := by
  rcases le_or_gt a 0 with ha | ha
  · have key : (q - p) * (a * x ^ 2 + b * x + c) =
        (q - x) * (a * p ^ 2 + b * p + c) + (x - p) * (a * q ^ 2 + b * q + c) -
          a * (q - p) * (x - p) * (q - x) := by ring
    have hxp := sub_nonneg.2 hpx
    have hqx := sub_nonneg.2 hxq
    have hcurv : 0 ≤ -a * (q - p) * (x - p) * (q - x) := by
      have := mul_nonneg (mul_nonneg (mul_nonneg (neg_nonneg.2 ha) (add_nonneg hxp hqx)) hxp) hqx
      nlinarith
    rcases eq_or_lt_of_le (hpx.trans hxq) with hpq | hpq
    · refine ⟨p, Or.inl rfl, ?_⟩
      have : x = p := le_antisymm (hxq.trans hpq.symm.le) hpx
      rw [this]
    · have hqp : 0 < q - p := sub_pos.2 hpq
      rcases le_total (a * p ^ 2 + b * p + c) (a * q ^ 2 + b * q + c) with h | h
      · refine ⟨p, Or.inl rfl, le_of_mul_le_mul_left ?_ hqp⟩
        nlinarith
      · refine ⟨q, Or.inr (Or.inl rfl), le_of_mul_le_mul_left ?_ hqp⟩
        nlinarith
  · set v := -b / (2 * a) with hv_def
    have hb : b = -2 * a * v := by rw [hv_def]; field_simp
    by_cases h1 : v ≤ p
    · refine ⟨p, Or.inl rfl, ?_⟩
      have e : a * x ^ 2 + b * x + c - (a * p ^ 2 + b * p + c) = (x - p) * (a * (x + p) + b) := by
        ring
      have : 0 ≤ a * (x + p) + b := by rw [hb]; nlinarith
      nlinarith [mul_nonneg (sub_nonneg.2 hpx) this]
    · by_cases h2 : q ≤ v
      · refine ⟨q, Or.inr (Or.inl rfl), ?_⟩
        have e : a * x ^ 2 + b * x + c - (a * q ^ 2 + b * q + c) =
            (x - q) * (a * (x + q) + b) := by ring
        have : a * (x + q) + b ≤ 0 := by rw [hb]; nlinarith
        nlinarith [mul_nonneg_of_nonpos_of_nonpos (sub_nonpos.2 hxq) this]
      · rw [not_le] at h1 h2
        refine ⟨v, Or.inr (Or.inr ⟨h1, h2, by rw [hb]; ring⟩), ?_⟩
        have e : a * x ^ 2 + b * x + c - (a * v ^ 2 + b * v + c) = a * (x - v) ^ 2 := by
          rw [hb]; ring
        nlinarith [mul_nonneg ha.le (sq_nonneg (x - v))]

end Pieces

section KnotTests

/-- Candidate test points for a knot test on `[l, u]`: the interval endpoints `l, u` together with
all knots of `T` falling in `[l, u]`. -/
def knotCandidates (T : Finset K) (l u : K) : Finset K :=
  insert l (insert u (T.filter fun t => l ≤ t ∧ t ≤ u))

/-- `φ` is affine on every subinterval `[p, q] ⊆ [l, u]` with no knot of `T` in `(p, q)`. -/
def AffineBetweenKnots (T : Finset K) (l u : K) (φ : K → K) : Prop :=
  ∀ p q, l ≤ p → p ≤ q → q ≤ u → (∀ t ∈ T, ¬ (p < t ∧ t < q)) →
    ∃ a b : K, ∀ x, p ≤ x → x ≤ q → φ x = a * x + b

/-- `φ` is quadratic on every subinterval `[p, q] ⊆ [l, u]` with no knot of `T` in `(p, q)`. -/
def QuadraticBetweenKnots (T : Finset K) (l u : K) (φ : K → K) : Prop :=
  ∀ p q, l ≤ p → p ≤ q → q ≤ u → (∀ t ∈ T, ¬ (p < t ∧ t < q)) →
    ∃ a b c : K, ∀ x, p ≤ x → x ≤ q → φ x = a * x ^ 2 + b * x + c

omit [Field K] [IsStrictOrderedRing K] in
/-- Every candidate point lies inside `[l, u]` whenever `l ≤ u`. -/
theorem mem_knotCandidates_bounds {T : Finset K} {l u y : K} (hlu : l ≤ u)
    (hy : y ∈ knotCandidates T l u) : l ≤ y ∧ y ≤ u := by
  simp only [knotCandidates, mem_insert, mem_filter] at hy
  rcases hy with rfl | rfl | ⟨_, h⟩
  · exact ⟨le_rfl, hlu⟩
  · exact ⟨hlu, le_rfl⟩
  · exact h

omit [Field K] [IsStrictOrderedRing K] in
/-- Every `x ∈ [l, u]` is bracketed by two knot candidates `[p, q]` with no knot of `T` strictly
between `p` and `q`. -/
theorem exists_knot_bracket (T : Finset K) {l u x : K} (hlx : l ≤ x) (hxu : x ≤ u) :
    ∃ p ∈ knotCandidates T l u, ∃ q ∈ knotCandidates T l u,
      l ≤ p ∧ p ≤ x ∧ x ≤ q ∧ q ≤ u ∧ ∀ t ∈ T, ¬ (p < t ∧ t < q) := by
  set P := insert l (T.filter fun t => l ≤ t ∧ t ≤ x) with hP
  set Q := insert u (T.filter fun t => x ≤ t ∧ t ≤ u) with hQ
  have hPne : P.Nonempty := ⟨l, mem_insert_self _ _⟩
  have hQne : Q.Nonempty := ⟨u, mem_insert_self _ _⟩
  set p := P.max' hPne
  set q := Q.min' hQne
  have hlp : l ≤ p := P.le_max' l (mem_insert_self _ _)
  have hpx : p ≤ x := P.max'_le hPne x fun y hy => by
    simp only [hP, mem_insert, mem_filter] at hy
    rcases hy with rfl | ⟨_, _, h⟩
    · exact hlx
    · exact h
  have hqu : q ≤ u := Q.min'_le u (mem_insert_self _ _)
  have hxq : x ≤ q := Q.le_min' hQne x fun y hy => by
    simp only [hQ, mem_insert, mem_filter] at hy
    rcases hy with rfl | ⟨_, h, _⟩
    · exact hxu
    · exact h
  have hpc : p ∈ knotCandidates T l u := by
    have hmem := P.max'_mem hPne
    simp only [hP, mem_insert, mem_filter] at hmem
    simp only [knotCandidates, mem_insert, mem_filter]
    rcases hmem with h | ⟨hT, h1, h2⟩
    · exact Or.inl h
    · exact Or.inr (Or.inr ⟨hT, h1, h2.trans hxu⟩)
  have hqc : q ∈ knotCandidates T l u := by
    have hmem := Q.min'_mem hQne
    simp only [hQ, mem_insert, mem_filter] at hmem
    simp only [knotCandidates, mem_insert, mem_filter]
    rcases hmem with h | ⟨hT, h1, h2⟩
    · exact Or.inr (Or.inl h)
    · exact Or.inr (Or.inr ⟨hT, hlx.trans h1, h2⟩)
  refine ⟨p, hpc, q, hqc, hlp, hpx, hxq, hqu, fun t ht ⟨hpt, htq⟩ => ?_⟩
  rcases le_total t x with htx | hxt
  · have : t ≤ p := P.le_max' t (mem_insert_of_mem (mem_filter.2 ⟨ht, hlp.trans hpt.le, htx⟩))
    exact absurd hpt (not_lt.2 this)
  · have : q ≤ t := Q.min'_le t (mem_insert_of_mem (mem_filter.2 ⟨ht, hxt, htq.le.trans hqu⟩))
    exact absurd htq (not_lt.2 this)

variable {T : Finset K} {l u : K} {φ : K → K}

/-- **Piecewise-affine knot minimum:** every value of `φ` on `[l, u]` is bounded below by its
value at some candidate point in `knotCandidates T l u`. -/
theorem knot_min (hφ : AffineBetweenKnots T l u φ) {x : K} (hlx : l ≤ x) (hxu : x ≤ u) :
    ∃ y ∈ knotCandidates T l u, φ y ≤ φ x := by
  obtain ⟨p, hp, q, hq, hlp, hpx, hxq, hqu, hfree⟩ := exists_knot_bracket T hlx hxu
  obtain ⟨a, b, hab⟩ := hφ p q hlp (hpx.trans hxq) hqu hfree
  have h := affine_endpoint_le (a := a) (b := b) hpx hxq
  rw [← hab p le_rfl (hpx.trans hxq), ← hab q (hpx.trans hxq) le_rfl, ← hab x hpx hxq] at h
  rcases min_choice (φ p) (φ q) with hm | hm
  · exact ⟨p, hp, hm ▸ h⟩
  · exact ⟨q, hq, hm ▸ h⟩

/-- **Piecewise-affine knot maximum:** every value of `φ` on `[l, u]` is bounded above by its
value at some candidate point in `knotCandidates T l u`. -/
theorem knot_max (hφ : AffineBetweenKnots T l u φ) {x : K} (hlx : l ≤ x) (hxu : x ≤ u) :
    ∃ y ∈ knotCandidates T l u, φ x ≤ φ y := by
  obtain ⟨p, hp, q, hq, hlp, hpx, hxq, hqu, hfree⟩ := exists_knot_bracket T hlx hxu
  obtain ⟨a, b, hab⟩ := hφ p q hlp (hpx.trans hxq) hqu hfree
  have h := affine_le_endpoint (a := a) (b := b) hpx hxq
  rw [← hab p le_rfl (hpx.trans hxq), ← hab q (hpx.trans hxq) le_rfl, ← hab x hpx hxq] at h
  rcases max_choice (φ p) (φ q) with hm | hm
  · exact ⟨p, hp, hm ▸ h⟩
  · exact ⟨q, hq, hm ▸ h⟩

/-- **Exact global minimum attainment:** a piecewise-affine function on `[l, u]` attains its
global minimum at a point of `knotCandidates T l u`. -/
theorem knot_min_attained (hφ : AffineBetweenKnots T l u φ) :
    ∃ y ∈ knotCandidates T l u, ∀ x, l ≤ x → x ≤ u → φ y ≤ φ x := by
  obtain ⟨y, hy, hmin⟩ := (knotCandidates T l u).exists_min_image φ ⟨l, mem_insert_self _ _⟩
  refine ⟨y, hy, fun x hlx hxu => ?_⟩
  obtain ⟨z, hz, hzx⟩ := knot_min hφ hlx hxu
  exact (hmin z hz).trans hzx

/-- **Exact lower knot test:** `c ≤ φ x` holds for all `x ∈ [l, u]` iff it holds on the finite
set `knotCandidates T l u`. -/
theorem knot_test (hφ : AffineBetweenKnots T l u φ) (hlu : l ≤ u) (c : K) :
    (∀ x, l ≤ x → x ≤ u → c ≤ φ x) ↔ ∀ y ∈ knotCandidates T l u, c ≤ φ y := by
  constructor
  · intro h y hy
    obtain ⟨h1, h2⟩ := mem_knotCandidates_bounds hlu hy
    exact h y h1 h2
  · intro h x hlx hxu
    obtain ⟨y, hy, hyx⟩ := knot_min hφ hlx hxu
    exact (h y hy).trans hyx

/-- **Exact upper knot test:** `φ x ≤ c` holds for all `x ∈ [l, u]` iff it holds on the finite
set `knotCandidates T l u`. -/
theorem knot_test_upper (hφ : AffineBetweenKnots T l u φ) (hlu : l ≤ u) (c : K) :
    (∀ x, l ≤ x → x ≤ u → φ x ≤ c) ↔ ∀ y ∈ knotCandidates T l u, φ y ≤ c := by
  constructor
  · intro h y hy
    obtain ⟨h1, h2⟩ := mem_knotCandidates_bounds hlu hy
    exact h y h1 h2
  · intro h x hlx hxu
    obtain ⟨y, hy, hxy⟩ := knot_max hφ hlx hxu
    exact hxy.trans (h y hy)

/-- **Exact piecewise-quadratic knot minimum:** every value `φ x` on `[l, u]` is bounded below
by `φ y` at either a knot candidate in `knotCandidates T l u` or an interior stationary point
`2 a y + b = 0` of a quadratic piece of `φ`. -/
theorem knot_min_quadratic (hφ : QuadraticBetweenKnots T l u φ) {x : K} (hlx : l ≤ x)
    (hxu : x ≤ u) :
    ∃ y, l ≤ y ∧ y ≤ u ∧ φ y ≤ φ x ∧
      (y ∈ knotCandidates T l u ∨
        ∃ a b c p q : K, p < y ∧ y < q ∧ (∀ z, p ≤ z → z ≤ q → φ z = a * z ^ 2 + b * z + c) ∧
          2 * a * y + b = 0) := by
  obtain ⟨p, hp, q, hq, hlp, hpx, hxq, hqu, hfree⟩ := exists_knot_bracket T hlx hxu
  obtain ⟨a, b, c, habc⟩ := hφ p q hlp (hpx.trans hxq) hqu hfree
  obtain ⟨y, hy, hyx⟩ := quadratic_piece_min (a := a) (b := b) (c := c) hpx hxq
  rcases hy with rfl | rfl | ⟨hpy, hyq, hst⟩
  · refine ⟨y, hlp, (hpx.trans hxq).trans hqu, ?_, Or.inl hp⟩
    rwa [habc y le_rfl (hpx.trans hxq), habc x hpx hxq]
  · refine ⟨y, hlp.trans (hpx.trans hxq), hqu, ?_, Or.inl hq⟩
    rwa [habc y (hpx.trans hxq) le_rfl, habc x hpx hxq]
  · refine ⟨y, hlp.trans hpy.le, hyq.le.trans hqu, ?_,
      Or.inr ⟨a, b, c, p, q, hpy, hyq, habc, hst⟩⟩
    rwa [habc y hpy.le hyq.le, habc x hpx hxq]

end KnotTests

section SignedHinges

/-- A signed hinge `max (k + P x) 0` is affine on every interval `[p, q]` not containing its
root `-k / P` in `(p, q)`. -/
theorem hinge_affine_on {k P p q : K} (hpq : p ≤ q)
    (hfree : ¬ (P ≠ 0 ∧ p < -k / P ∧ -k / P < q)) :
    ∃ α β : K, ∀ x, p ≤ x → x ≤ q → max (k + P * x) 0 = α * x + β := by
  by_cases h1 : 0 ≤ k + P * p ∧ 0 ≤ k + P * q
  · refine ⟨P, k, fun x hpx hxq => ?_⟩
    have := affine_endpoint_le (a := P) (b := k) hpx hxq
    have hge : 0 ≤ k + P * x := by
      have hm : 0 ≤ min (P * p + k) (P * q + k) := le_min (by linarith [h1.1]) (by linarith [h1.2])
      linarith
    rw [max_eq_left hge]
    ring
  by_cases h2 : k + P * p ≤ 0 ∧ k + P * q ≤ 0
  · refine ⟨0, 0, fun x hpx hxq => ?_⟩
    have := affine_le_endpoint (a := P) (b := k) hpx hxq
    have hle : k + P * x ≤ 0 := by
      have hm : max (P * p + k) (P * q + k) ≤ 0 := max_le (by linarith [h2.1]) (by linarith [h2.2])
      linarith
    rw [max_eq_right hle]
    ring
  exfalso
  apply hfree
  rw [not_and_or, not_le, not_le] at h1 h2
  rcases h1 with h1 | h1 <;> rcases h2 with h2 | h2
  · exact absurd h1 (not_lt.2 h2.le)
  · have hP : 0 < P := by nlinarith
    refine ⟨hP.ne', ?_, ?_⟩
    · rw [lt_div_iff₀ hP]; linarith
    · rw [div_lt_iff₀ hP]; linarith
  · have hP : P < 0 := by nlinarith
    refine ⟨hP.ne, ?_, ?_⟩
    · rw [lt_div_iff_of_neg hP]; linarith
    · rw [div_lt_iff_of_neg hP]; linarith
  · exact absurd h1 (not_lt.2 h2.le)

variable {ι : Type*}

/-- A finite weighted sum of signed ReLU hinges plus an affine part on one shared parameter. -/
def hingeSum (s : Finset ι) (c k P : ι → K) (a b x : K) : K :=
  a * x + b + ∑ i ∈ s, c i * max (k i + P i * x) 0

/-- The finite set of hinge roots `-k_i / P_i` for the nonconstant hinges (`P_i ≠ 0`). -/
def hingeKnots [DecidableEq K] (s : Finset ι) (k P : ι → K) : Finset K :=
  (s.filter fun i => P i ≠ 0).image fun i => -k i / P i

/-- Any weighted sum of signed hinges is affine between its hinge roots. -/
theorem hingeSum_affineBetweenKnots [DecidableEq K] (s : Finset ι) (c k P : ι → K) (a b l u : K) :
    AffineBetweenKnots (hingeKnots s k P) l u (hingeSum s c k P a b) := by
  intro p q _ hpq _ hfree
  have h : ∀ i ∈ s, ∃ αβ : K × K, ∀ x, p ≤ x → x ≤ q →
      max (k i + P i * x) 0 = αβ.1 * x + αβ.2 := by
    intro i hi
    obtain ⟨α, β, hαβ⟩ := hinge_affine_on (k := k i) (P := P i) hpq (by
      rintro ⟨hP, h1, h2⟩
      exact hfree (-k i / P i) (mem_image.2 ⟨i, mem_filter.2 ⟨hi, hP⟩, rfl⟩) ⟨h1, h2⟩)
    exact ⟨(α, β), hαβ⟩
  choose! f hf using h
  refine ⟨a + ∑ i ∈ s, c i * (f i).1, b + ∑ i ∈ s, c i * (f i).2, fun x hpx hxq => ?_⟩
  unfold hingeSum
  rw [Finset.sum_congr rfl fun i hi => by rw [hf i hi x hpx hxq]]
  have hsplit : ∑ i ∈ s, c i * ((f i).1 * x + (f i).2) =
      (∑ i ∈ s, c i * (f i).1) * x + ∑ i ∈ s, c i * (f i).2 := by
    rw [Finset.sum_mul, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [hsplit]
  ring

/-- **Exact multi-hinge lower knot test:** a lower bound `m ≤ hingeSum s c k P a b x` holds on
`[l, u]` iff it holds at `l`, `u`, and every hinge root inside `[l, u]`. -/
theorem hingeSum_knot_test [DecidableEq K] (s : Finset ι) (c k P : ι → K) {a b l u : K}
    (hlu : l ≤ u) (m : K) :
    (∀ x, l ≤ x → x ≤ u → m ≤ hingeSum s c k P a b x) ↔
      ∀ y ∈ knotCandidates (hingeKnots s k P) l u, m ≤ hingeSum s c k P a b y :=
  knot_test (hingeSum_affineBetweenKnots s c k P a b l u) hlu m

/-- **Exact multi-hinge upper knot test:** an upper bound `hingeSum s c k P a b x ≤ m` holds on
`[l, u]` iff it holds at `l`, `u`, and every hinge root inside `[l, u]`. -/
theorem hingeSum_knot_test_upper [DecidableEq K] (s : Finset ι) (c k P : ι → K) {a b l u : K}
    (hlu : l ≤ u) (m : K) :
    (∀ x, l ≤ x → x ≤ u → hingeSum s c k P a b x ≤ m) ↔
      ∀ y ∈ knotCandidates (hingeKnots s k P) l u, hingeSum s c k P a b y ≤ m :=
  knot_test_upper (hingeSum_affineBetweenKnots s c k P a b l u) hlu m

/-- **Exact one-hinge test:** with `l ≤ 0 ≤ u`, `q max(x, 0) - p x - β ≥ 0` holds everywhere on
`[l, u]` iff it holds at the three points `l`, `0`, and `u`. -/
theorem one_hinge_test {q p β l u : K} (hl : l ≤ 0) (hu : 0 ≤ u) :
    (∀ x, l ≤ x → x ≤ u → 0 ≤ q * max x 0 - p * x - β) ↔
      (0 ≤ q * max l 0 - p * l - β ∧ 0 ≤ q * max 0 0 - p * 0 - β ∧
        0 ≤ q * max u 0 - p * u - β) := by
  have hφ : AffineBetweenKnots {0} l u fun x => q * max x 0 - p * x - β := by
    intro p' q' _ _ _ hfree
    have h0 := hfree 0 (mem_singleton_self 0)
    rw [not_and_or, not_lt, not_lt] at h0
    rcases h0 with h0 | h0
    · exact ⟨q - p, -β, fun x hpx _ => by dsimp only; rw [max_eq_left (h0.trans hpx)]; ring⟩
    · exact ⟨-p, -β, fun x _ hxq => by dsimp only; rw [max_eq_right (hxq.trans h0)]; ring⟩
  rw [knot_test hφ (hl.trans hu) 0]
  simp only [knotCandidates, filter_singleton, hl, hu, and_self, if_true, mem_insert,
    mem_singleton, forall_eq_or_imp, forall_eq]
  constructor
  · rintro ⟨h1, h2, h3⟩; exact ⟨h1, h3, h2⟩
  · rintro ⟨h1, h2, h3⟩; exact ⟨h1, h3, h2⟩

end SignedHinges

end PiecewisePolynomialKnots

end StandaloneProofs.AutomataAndObservability.DiscreteLinearDynamicsSchurJuryAndBernsteinEnclosures
