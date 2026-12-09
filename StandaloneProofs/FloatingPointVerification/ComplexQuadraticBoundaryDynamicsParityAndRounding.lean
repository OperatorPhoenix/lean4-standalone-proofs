import Mathlib

/-!
# Complex Quadratic Boundary Dynamics: Real-Root Unateness, Parity Depth Walls, Certified Noise Balls & `Q16.16` Rounding Soundness

A self-contained Lean 4 formalization uniting **exact Boolean parity walls**, **discrete
complex-quadratic boundary dynamics** ($z_0 = 0$, $z_{k+1} = z_k^2 + c$), **certified continuous
perturbation stability balls**, and **fixed-point (`Q16.16`) / finite-precision rounding soundness**
with explicit boundary counterexamples:

1. **Part I — Universal Real-Root Unateness, $H \le 2$ `Quadro` XOR/XNOR Impossibility & Sharp
   $H = 3$ Algebraic Transition:**
   - **Real-Root Unateness Lemma (`realRootPoly_normSq_mono_im_sq`,
     `realRootPoly_normSq_strictMono_im_sq`):** For every complex polynomial
     $P(c) = a \prod_j (c - r_j)$ with all real roots $r_j \in \mathbb{R}$, $\|P(x + iy)\|^2$ is
     monotone (and strictly monotone when $a \ne 0$ and the root list is non-empty) in $y^2$ at
     every fixed $x \in \mathbb{R}$.
   - **Universal $H \le 2$ `Quadro` Impossibility (`quadro_H1_H2_monotone_readout_no_xor`,
     `quadro_H1_H2_monotone_readout_no_xnor`, `quadro_H1_H2_xor_impossible`,
     `quadro_H1_H2_xnor_impossible`, `quadro_psi2_xor_impossible`, `quadro_psi2_xnor_impossible`):**
     Because $P_1(c) = c$ (root $0$) and $P_2(c) = c(c+1)$ (roots $0, -1$) are both real-rooted,
     any monotone or antitone readout of $(\|z_1\|^2, \|z_2\|^2)$ on the axis-aligned `Quadro`
     aperture $c_\Theta(x_1, x_2) = (c_x + s x_1) + i(c_y + s x_2)$ is unate in $x_2$ for **all**
     $(c_x, c_y, s) \in \mathbb{R}^3$ and **all** bailouts $R_1, R_2 \in \mathbb{R}$, hence can
     **never** compute XOR or XNOR (including the sequential escape counter $\psi_2$).
   - **Sharp Algebraic Transition at $H = 3$ (`quadIter_three_not_real_rooted`,
     `quadIter_three_breaks_im_sq_monotonicity`, `quadro_H3_xor_separation_witness`):**
     $P_3(c) = c(c^3 + 2c^2 + c + 1)$ acquires non-real roots (cubic factor discriminant
     $-23 < 0$), breaks $y^2$-monotonicity, and strictly separates XOR at the explicit rational
     aperture $(c_x, c_y, s) = (-1/8, 7/16, 1/8)$ with squared-norm threshold $R^2 = 11/128$.

2. **Part II — Mandelbrot Escape-Radius Invariant, Degree-$2^H$ Growth & Minsky–Papert
   $H \ge \lceil \log_2 n \rceil$ Parity Depth Wall:**
   - **Bounded-Orbit & Escape-Radius Criteria (`complex_quad_bounded_of_norm_le_quarter`,
     `complex_quad_escape_of_norm_gt_max`, `complex_quad_escape_tendsto_atTop`,
     `complex_quad_escape_of_c_norm_gt_two`):** $\|c\| \le 1/4$ implies $\forall k, \|z_k\| \le 1/2$,
     whereas $\|z_k\| > \max(\|c\|, 2)$ (or $\|c\| > 2$) implies geometric divergence
     $\|z_{k+m}\| \ge (\|z_k\| - 1)^m \|z_k\| \to \infty$.
   - **Exact Walsh–Fourier Orthogonality & Minsky–Papert Parity Wall (`walshChar_orthogonality`,
     `low_degree_orthogonal_to_parity`, `minsky_papert_parity_degree_wall`):** Every multivariate
     real polynomial of total degree $< n$ is orthogonal to $n$-bit parity on $\{-1, +1\}^n$ and
     $\{0, 1\}^n$, so threshold realization of $n$-bit parity requires total degree $\ge n$.
   - **Iterated Squaring Degree Bound & Parity Depth Wall (`quadNormSqPoly_totalDegree_le`,
     `complex_quad_single_threshold_parity_depth_wall`, `complex_quad_parity_H_ge_clog2`,
     `complex_quad_parity3_requires_H_ge_2`):** For any $n$-input affine embedding
     $c(\mathbf{x}) = c_0 + \sum_{j=1}^n w_j x_j \in \mathbb{C}$, $\|P_H(c(\mathbf{x}))\|^2$ is a
     real polynomial of total degree $\le 2^H$, forcing $2^H \ge n$ (i.e.,
     $H \ge \lceil \log_2 n \rceil$; in particular $H \ge 2$ for $3$-bit parity) for any single
     escape-level polynomial threshold test.

3. **Part III — Exact Certified Continuous Noise-Ball Radius & Derivative Sensitivity:**
   - **Inductive Perturbation Envelope (`quadIter_sub_norm_le_perturbRadius`,
     `hasDerivAt_quadIter`, `quadIterDeriv_norm_le_linearized`):** If $\|z_k(c_0)\| \le M_k$ and
     $\|c - c_0\| \le \delta$, then $\|z_{k+1}(c) - z_{k+1}(c_0)\| \le (2 M_k + \Delta_k)\Delta_k +
     \delta$ with $\Delta_0 = 0$; simultaneously, the exact complex derivative satisfies
     $P'_{k+1}(c) = 2 P_k(c) P'_k(c) + 1$.
   - **Certified Stability Ball vs. Zero-Margin Discontinuity
     (`escapeTime_const_on_closedBall_of_clearance`, `escapeTime_const_on_openBall_of_clearance`,
     `zero_margin_boundary_discontinuity`, `zero_margin_H2_boundary_discontinuity`):** Whenever
     every step $1 \le k \le H$ maintains clearance $\Delta_k(\delta) < |\|z_k(c_0)\| - R|$ (or
     $\le$ on the open ball $B(c_0, \delta)$), the discrete escape time $\psi_H(c)$ and boundedness
     predicate are provably constant on the entire ball; at zero margin, every open neighborhood
     contains points of both classes.

4. **Part IV — Exact Fixed-Point (`Q16.16` `Int.ediv`) & Finite-Precision Rounding Soundness vs.
   Exact $\mathbb{Q}[i]/\mathbb{C}$ + Explicit Flip Witness:**
   - **General $\varepsilon$-Rounded Trajectory Soundness
     (`finite_precision_complex_quad_error_bound`,
     `finite_precision_complex_quad_sound_of_clearance`):** Unifies parameter perturbation $\delta$
     and per-step rounding error $\varepsilon$ under the same inductive envelope
     $\Delta_k(\delta + \varepsilon)$, certifying bit-exact escape agreement whenever orbit
     clearance exceeds the accumulated envelope.
   - **Exact `Q16.16` (`Int.ediv · 65536` / EVM `SAR`) Error Bounds & Soundness
     (`q16_mul_trunc_error_bounds`, `q16_mul_trunc_error_le`, `q16_complex_quad_step_error_le`,
     `q16_iter_error_le`, `q16_escape_decision_sound_of_clearance`):** Proves one-sided
     truncation error $\in [0, 65535/65536^2]$ per multiply, per-step Euclidean complex error
     $\le \sqrt{2} \cdot 65535/65536^2$, and multi-step decision soundness under explicit
     squared-norm clearance.
   - **Explicit `Q16.16` Rounding-Flip Witness (`q16_rounding_flips_exact_escape_decision`):**
     At the exact `Q16.16` point $c = (65536, 1)$ ($1 + 2^{-16} i$, zero input quantization error)
     with bailout $R = 2$ and horizon $H = 2$, exact $\mathbb{Q}[i]/\mathbb{C}$ iteration strictly
     escapes at step $2$ ($\|z_2\|^2 = 4 + 5 \cdot 2^{-32} + 2^{-64} > 4$), whereas both unfused
     and fused `Q16.16` `Int.ediv` truncation classify the point as bounded through step $2$.

## Prior Art & Attribution

- **Provenance Badge:** `New Result / Generalization` (Part I universal real-rooted unateness and
  $H \le 2$ `Quadro` impossibility + sharp $H = 3$ separation) + `Mechanization of Known Theorem`
  (Part II Mandelbrot escape radius & Minsky–Papert Walsh–Fourier parity wall) +
  `Exact Sharpening / Boundary Counterexample` (Parts III–IV certified perturbation/rounding balls
  and exact `Q16.16` rounding-flip witness) + `Conditional Reduction / Cross-Domain Bridge`
  (iterated complex squaring degree-$2^H$ reduction to Minsky–Papert parity depth
  $H \ge \lceil \log_2 n \rceil$).
- **Verified Literature Citations:**
  - **Marvin Minsky & Seymour Papert**, *Perceptrons: An Introduction to Computational Geometry*,
    MIT Press, 1969 (linear-threshold XOR impossibility and polynomial threshold-degree lower
    bound for $n$-bit parity).
  - **Benoit B. Mandelbrot**, "Fractal aspects of the iteration of $z \mapsto \lambda z(1 - z)$
    for complex $\lambda$ and $z$," *Annals of the New York Academy of Sciences* 357(1):249–259,
    1980; **Adrien Douady & John H. Hubbard**, *Étude dynamique des polynômes complexes I–II*,
    Publications Mathématiques d'Orsay, 1984–1985 (complex quadratic escape-radius criterion
    $R = 2$, boundedness inside the disk $\|c\| \le 1/4$, and escape-time lemniscates).
  - **Noam Nisan & Mario Szegedy**, "On the degree of Boolean functions as real polynomials,"
    *Computational Complexity* 4(4):301–313, 1994; **Ryan O'Donnell**, *Analysis of Boolean
    Functions*, Cambridge University Press, 2014 (Walsh–Fourier orthogonality and polynomial
    threshold degree on Boolean cubes).
  - **Nicholas J. Higham**, *Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM, 2002
    (forward rounding-error envelopes and perturbation sensitivity of iterated arithmetic).
  - **Dağlı, Dağlı & Dağlı**, `arXiv:2612.10752` (2026) and `arXiv:2609.33066` (2026) (the
    axis-aligned `Quadro` complex-quadratic boundary neuron, exact dyadic $\mathbb{Q}[i]$
    escape-time verification at $H = 7, R = 2$, and the `Q16.16` `Int.ediv`-based fixed-point
    escape kernel).

## Scope & Non-Claims

- **Sharpening of Remark 1 (`arXiv:2612.10752`):** Remark 1 notes that $z_2 = c^2 + c$ introduces
  bivariate cross-terms and quadratic curvature; `quadro_H1_H2_xor_impossible` and
  `quadro_H1_H2_xnor_impossible` establish that under the axis-aligned `Quadro` aperture
  $c_\Theta(x_1, x_2) = (c_x + s x_1) + i(c_y + s x_2)$, real-rootedness of $P_1(c) = c$ and
  $P_2(c) = c(c+1)$ still forces any monotone or antitone readout of $(\|z_1\|^2, \|z_2\|^2)$ to be
  unate in $x_2$, so XOR/XNOR separation on `Quadro` begins strictly at $H = 3$ (proven sharp by
  `quadro_H3_xor_separation_witness`). This does **not** contradict non-axis-aligned complex
  embeddings (e.g., $c(x_1, x_2) = x_1 + x_2$, where $\|z_1\|^2 = (x_1 + x_2)^2$ already separates
  XOR at $H = 1$).
- **Single-Threshold vs. Sequential Conjunction in Part II:** `complex_quad_parity_H_ge_clog2`
  applies to a single escape-level polynomial threshold test $\|P_H(c(\mathbf{x}))\|^2 \le R$ (or
  strict/reversed variants). A sequential conjunction $\bigwedge_{k=1}^H (\|P_k\|^2 \le R_k)$ is an
  intersection of $H$ polynomial threshold functions rather than a single polynomial threshold
  function; Part II does not claim a degree wall for arbitrary multi-step intersections beyond
  the $H \le 2$ `Quadro` case proved in Part I.
- **Fixed-Point Arithmetic Model in Part IV:** `q16Step` and `q16NormSq` model mathematical
  unbounded-integer `Q16.16` arithmetic using `Int.ediv · 65536` (matching floor-division / EVM
  `SAR` semantics) without wrapping overflow; bit-width overflow safety (e.g., `int64` or `int256`
  bounds) and full EVM bytecode equivalence are outside this module's scope.
- **No Empirical Claims:** All theorems are purely mathematical and kernel-verified; no empirical
  noise benchmarks, training procedures, or hardware runtime measurements are claimed here.
-/

set_option autoImplicit false

namespace StandaloneProofs.FloatingPointVerification.ComplexQuadraticBoundaryDynamicsParityAndRounding

open scoped BigOperators
open Finset

/-! ## Section 1: Complex Quadratic Dynamics, Escape Time & `Quadro` Aperture -/

section CoreDynamics

/-- Iterated complex quadratic map `z₀ = 0`, `z_{k+1} = z_k² + c`. -/
def quadIter (c : ℂ) : ℕ → ℂ
  | 0 => 0
  | k + 1 => (quadIter c k) ^ 2 + c

@[simp] theorem quadIter_zero (c : ℂ) : quadIter c 0 = 0 := rfl

@[simp] theorem quadIter_succ (c : ℂ) (k : ℕ) :
    quadIter c (k + 1) = (quadIter c k) ^ 2 + c := rfl

theorem quadIter_one (c : ℂ) : quadIter c 1 = c := by
  simp [quadIter]

theorem quadIter_two (c : ℂ) : quadIter c 2 = c * (c + 1) := by
  simp [quadIter]
  ring

theorem quadIter_three (c : ℂ) :
    quadIter c 3 = c * (c ^ 3 + 2 * c ^ 2 + c + 1) := by
  simp [quadIter]
  ring

/-- The orbit of `c` stays within radius `R` for every step `1 ≤ k ≤ H`. -/
def boundedThrough (H : ℕ) (R : ℝ) (c : ℂ) : Prop :=
  ∀ k : ℕ, 1 ≤ k → k ≤ H → ‖quadIter c k‖ ≤ R

/-- The orbit of `c` strictly exceeds radius `R` at some step `1 ≤ k ≤ H`. -/
def escapedBy (H : ℕ) (R : ℝ) (c : ℂ) : Prop :=
  ∃ k : ℕ, 1 ≤ k ∧ k ≤ H ∧ R < ‖quadIter c k‖

theorem boundedThrough_iff_not_escapedBy (H : ℕ) (R : ℝ) (c : ℂ) :
    boundedThrough H R c ↔ ¬ escapedBy H R c := by
  constructor
  · rintro hb ⟨k, hk1, hkH, hgt⟩
    exact not_lt_of_ge (hb k hk1 hkH) hgt
  · intro hne k hk1 hkH
    by_contra hlt
    exact hne ⟨k, hk1, hkH, lt_of_not_ge hlt⟩

/-- Discrete escape-time counter `ψ_H(c) ∈ {1, ..., H + 1}`: returns the first `k ∈ [1, H]` with
`‖z_k(c)‖ > R`, or `H + 1` if the orbit stays bounded through step `H`. -/
noncomputable def escapeTime (H : ℕ) (R : ℝ) (c : ℂ) : ℕ :=
  Nat.find (⟨H + 1, Or.inr rfl⟩ :
    ∃ k : ℕ, (1 ≤ k ∧ k ≤ H ∧ R < ‖quadIter c k‖) ∨ k = H + 1)

theorem escapeTime_spec (H : ℕ) (R : ℝ) (c : ℂ) :
    (1 ≤ escapeTime H R c ∧ escapeTime H R c ≤ H ∧ R < ‖quadIter c (escapeTime H R c)‖) ∨
      escapeTime H R c = H + 1 :=
  Nat.find_spec (⟨H + 1, Or.inr rfl⟩ :
    ∃ k : ℕ, (1 ≤ k ∧ k ≤ H ∧ R < ‖quadIter c k‖) ∨ k = H + 1)

theorem escapeTime_le_succ (H : ℕ) (R : ℝ) (c : ℂ) : escapeTime H R c ≤ H + 1 :=
  Nat.find_min' _ (Or.inr rfl)

theorem escapeTime_pos (H : ℕ) (R : ℝ) (c : ℂ) : 1 ≤ escapeTime H R c := by
  rcases escapeTime_spec H R c with ⟨h1, _, _⟩ | hEq
  · exact h1
  · omega

theorem escapeTime_eq_succ_iff_boundedThrough (H : ℕ) (R : ℝ) (c : ℂ) :
    escapeTime H R c = H + 1 ↔ boundedThrough H R c := by
  constructor
  · intro hEq k hk1 hkH
    by_contra hlt
    have hle : escapeTime H R c ≤ k :=
      Nat.find_min' _ (Or.inl ⟨hk1, hkH, lt_of_not_ge hlt⟩)
    omega
  · intro hb
    rcases escapeTime_spec H R c with ⟨h1, hH, hgt⟩ | hEq
    · exact False.elim (not_lt_of_ge (hb _ h1 hH) hgt)
    · exact hEq

theorem escapeTime_eq_of_stepwise_iff {H : ℕ} {R : ℝ} {c₁ c₂ : ℂ}
    (h : ∀ k : ℕ, 1 ≤ k → k ≤ H → (‖quadIter c₁ k‖ ≤ R ↔ ‖quadIter c₂ k‖ ≤ R)) :
    escapeTime H R c₁ = escapeTime H R c₂ := by
  have hgt : ∀ k : ℕ, 1 ≤ k → k ≤ H → (R < ‖quadIter c₁ k‖ ↔ R < ‖quadIter c₂ k‖) := by
    intro k hk1 hkH
    rw [← not_le, ← not_le, h k hk1 hkH]
  unfold escapeTime
  congr 1
  funext k
  apply propext
  constructor
  · rintro (⟨hk1, hkH, hlt⟩ | rfl)
    · exact Or.inl ⟨hk1, hkH, (hgt k hk1 hkH).1 hlt⟩
    · exact Or.inr rfl
  · rintro (⟨hk1, hkH, hlt⟩ | rfl)
    · exact Or.inl ⟨hk1, hkH, (hgt k hk1 hkH).2 hlt⟩
    · exact Or.inr rfl

theorem escapeTime_antitone_in_norms {H : ℕ} {R : ℝ} {c₁ c₂ : ℂ}
    (h : ∀ k : ℕ, 1 ≤ k → k ≤ H → ‖quadIter c₁ k‖ ≤ ‖quadIter c₂ k‖) :
    escapeTime H R c₂ ≤ escapeTime H R c₁ := by
  rcases escapeTime_spec H R c₁ with ⟨h1, hH, hgt⟩ | hEq
  · exact Nat.find_min' _ (Or.inl ⟨h1, hH, lt_of_lt_of_le hgt (h _ h1 hH)⟩)
  · rw [hEq]
    exact escapeTime_le_succ H R c₂

/-- Bipolar encoding `false ↦ -1`, `true ↦ +1`. -/
def boolSign (b : Bool) : ℝ :=
  if b then 1 else -1

@[simp] theorem boolSign_false : boolSign false = -1 := rfl
@[simp] theorem boolSign_true : boolSign true = 1 := rfl

theorem boolSign_sq (b : Bool) : boolSign b ^ 2 = 1 := by
  cases b <;> norm_num

/-- Axis-aligned `Quadro` 2D complex aperture `c_Θ(u₁, u₂) = (c_x + s u₁) + i(c_y + s u₂)`. -/
def quadroPoint (cx cy s u₁ u₂ : ℝ) : ℂ :=
  ⟨cx + s * u₁, cy + s * u₂⟩

/-- `Quadro` aperture evaluated at a Boolean corner `(b₁, b₂) ∈ {false, true}²`. -/
def quadroCorner (cx cy s : ℝ) (b₁ b₂ : Bool) : ℂ :=
  quadroPoint cx cy s (boolSign b₁) (boolSign b₂)

end CoreDynamics

/-! ## Section 2 (Part I): Universal Real-Root Unateness, `H ≤ 2` `Quadro` Impossibility & Sharp `H = 3` Transition -/

section RealRootUnatenessAndH3Transition

/-- A complex polynomial factored over real roots `a * ∏_{r ∈ roots} (c - r)`. -/
def realRootPoly (a : ℂ) (roots : List ℝ) (c : ℂ) : ℂ :=
  a * (roots.map (fun r : ℝ => c - (r : ℂ))).prod

theorem complex_sub_real_norm_sq (x y r : ℝ) :
    ‖(⟨x, y⟩ : ℂ) - (r : ℂ)‖ ^ 2 = (x - r) ^ 2 + y ^ 2 := by
  rw [Complex.sq_norm, Complex.normSq_apply]
  simp [sq]

/-- Exact product formula for `‖P(x + i y)‖²` when all roots of `P` are real. -/
theorem realRootPoly_normSq_eq (a : ℂ) (roots : List ℝ) (x y : ℝ) :
    ‖realRootPoly a roots ⟨x, y⟩‖ ^ 2 =
      ‖a‖ ^ 2 * (roots.map (fun r : ℝ => (x - r) ^ 2 + y ^ 2)).prod := by
  unfold realRootPoly
  rw [norm_mul, mul_pow]
  congr 1
  induction roots with
  | nil => simp
  | cons r rs ih =>
    simp only [List.map_cons, List.prod_cons, norm_mul, mul_pow]
    rw [complex_sub_real_norm_sq, ih]

private theorem list_prod_le_of_nonneg_le :
    ∀ {l₁ l₂ : List ℝ},
      l₁.length = l₂.length →
      (∀ i (h₁ : i < l₁.length) (h₂ : i < l₂.length), 0 ≤ l₁[i] ∧ l₁[i] ≤ l₂[i]) →
      0 ≤ l₁.prod ∧ l₁.prod ≤ l₂.prod
  | [], [], _, _ => by simp
  | a :: as, b :: bs, hlen, hle => by
    have h0 := hle 0 (by simp) (by simp)
    have htail :
        0 ≤ as.prod ∧ as.prod ≤ bs.prod :=
      list_prod_le_of_nonneg_le (Nat.succ.inj hlen) (fun i hi₁ hi₂ =>
        hle (i + 1) (Nat.succ_lt_succ hi₁) (Nat.succ_lt_succ hi₂))
    refine ⟨mul_nonneg h0.1 htail.1, ?_⟩
    exact mul_le_mul h0.2 htail.2 htail.1 (le_trans h0.1 h0.2)

private theorem list_prod_lt_of_nonneg_lt :
    ∀ {l₁ l₂ : List ℝ},
      l₁ ≠ [] →
      l₁.length = l₂.length →
      (∀ i (h₁ : i < l₁.length) (h₂ : i < l₂.length), 0 ≤ l₁[i] ∧ l₁[i] < l₂[i]) →
      l₁.prod < l₂.prod
  | [], _, hne, _, _ => False.elim (hne rfl)
  | [a], [b], _, _, hlt => by
    simpa using (hlt 0 (by simp) (by simp)).2
  | a :: a' :: as, b :: b' :: bs, _, hlen, hlt => by
    have h0 := hlt 0 (by simp) (by simp)
    have htail_lt : (a' :: as).prod < (b' :: bs).prod :=
      list_prod_lt_of_nonneg_lt (by simp) (Nat.succ.inj hlen) (fun i hi₁ hi₂ =>
        hlt (i + 1) (Nat.succ_lt_succ hi₁) (Nat.succ_lt_succ hi₂))
    have htail_nn : 0 ≤ (a' :: as).prod :=
      (list_prod_le_of_nonneg_le (Nat.succ.inj hlen) (fun i hi₁ hi₂ =>
        let h := hlt (i + 1) (Nat.succ_lt_succ hi₁) (Nat.succ_lt_succ hi₂)
        ⟨h.1, le_of_lt h.2⟩)).1
    have hb_pos : 0 < b := lt_of_le_of_lt h0.1 h0.2
    simp only [List.prod_cons]
    calc
      a * (a' :: as).prod ≤ b * (a' :: as).prod :=
        mul_le_mul_of_nonneg_right (le_of_lt h0.2) htail_nn
      _ < b * (b' :: bs).prod :=
        mul_lt_mul_of_pos_left htail_lt hb_pos

/-- **Real-Root Unateness Lemma (non-strict):** For any complex polynomial `P` with all real roots,
`‖P(x + i y)‖²` is monotone in `y²` at every fixed real part `x`. -/
theorem realRootPoly_normSq_mono_im_sq (a : ℂ) (roots : List ℝ) {x y₁ y₂ : ℝ}
    (hy : y₁ ^ 2 ≤ y₂ ^ 2) :
    ‖realRootPoly a roots ⟨x, y₁⟩‖ ^ 2 ≤ ‖realRootPoly a roots ⟨x, y₂⟩‖ ^ 2 := by
  rw [realRootPoly_normSq_eq, realRootPoly_normSq_eq]
  apply mul_le_mul_of_nonneg_left _ (sq_nonneg _)
  exact (list_prod_le_of_nonneg_le (by simp) (by
    intro i hi₁ hi₂
    simp only [List.getElem_map]
    refine ⟨add_nonneg (sq_nonneg _) (sq_nonneg _), by linarith⟩)).2

/-- **Real-Root Unateness Lemma (strict):** If `a ≠ 0` and `roots` is non-empty, then
`‖P(x + i y)‖²` is strictly increasing in `y²` at every fixed `x`. -/
theorem realRootPoly_normSq_strictMono_im_sq {a : ℂ} (ha : a ≠ 0) {roots : List ℝ}
    (hroots : roots ≠ []) {x y₁ y₂ : ℝ} (hy : y₁ ^ 2 < y₂ ^ 2) :
    ‖realRootPoly a roots ⟨x, y₁⟩‖ ^ 2 < ‖realRootPoly a roots ⟨x, y₂⟩‖ ^ 2 := by
  rw [realRootPoly_normSq_eq, realRootPoly_normSq_eq]
  apply mul_lt_mul_of_pos_left _ (sq_pos_of_pos (norm_pos_iff.mpr ha))
  exact list_prod_lt_of_nonneg_lt (by simpa using hroots) (by simp) (by
    intro i hi₁ hi₂
    simp only [List.getElem_map]
    refine ⟨add_nonneg (sq_nonneg _) (sq_nonneg _), by linarith⟩)

theorem quadIter_one_eq_realRootPoly (c : ℂ) :
    quadIter c 1 = realRootPoly 1 [0] c := by
  simp [realRootPoly]

theorem quadIter_two_eq_realRootPoly (c : ℂ) :
    quadIter c 2 = realRootPoly 1 [0, -1] c := by
  rw [quadIter_two]
  simp [realRootPoly]

theorem quadIter_one_normSq_mono_im_sq {x y₁ y₂ : ℝ} (hy : y₁ ^ 2 ≤ y₂ ^ 2) :
    ‖quadIter ⟨x, y₁⟩ 1‖ ^ 2 ≤ ‖quadIter ⟨x, y₂⟩ 1‖ ^ 2 := by
  rw [quadIter_one_eq_realRootPoly, quadIter_one_eq_realRootPoly]
  exact realRootPoly_normSq_mono_im_sq 1 [0] hy

theorem quadIter_two_normSq_mono_im_sq {x y₁ y₂ : ℝ} (hy : y₁ ^ 2 ≤ y₂ ^ 2) :
    ‖quadIter ⟨x, y₁⟩ 2‖ ^ 2 ≤ ‖quadIter ⟨x, y₂⟩ 2‖ ^ 2 := by
  rw [quadIter_two_eq_realRootPoly, quadIter_two_eq_realRootPoly]
  exact realRootPoly_normSq_mono_im_sq 1 [0, -1] hy

theorem quadIter_one_norm_mono_im_sq {x y₁ y₂ : ℝ} (hy : y₁ ^ 2 ≤ y₂ ^ 2) :
    ‖quadIter ⟨x, y₁⟩ 1‖ ≤ ‖quadIter ⟨x, y₂⟩ 1‖ := by
  have h := quadIter_one_normSq_mono_im_sq (x := x) hy
  nlinarith [norm_nonneg (quadIter ⟨x, y₁⟩ 1), norm_nonneg (quadIter ⟨x, y₂⟩ 1)]

theorem quadIter_two_norm_mono_im_sq {x y₁ y₂ : ℝ} (hy : y₁ ^ 2 ≤ y₂ ^ 2) :
    ‖quadIter ⟨x, y₁⟩ 2‖ ≤ ‖quadIter ⟨x, y₂⟩ 2‖ := by
  have h := quadIter_two_normSq_mono_im_sq (x := x) hy
  nlinarith [norm_nonneg (quadIter ⟨x, y₁⟩ 2), norm_nonneg (quadIter ⟨x, y₂⟩ 2)]

/-- For any `(c_y, s) ∈ ℝ²`, the two imaginary slices `c_y - s` and `c_y + s` have a fixed
squared-magnitude ordering independent of `x₁`. -/
theorem quadro_im_sq_total (cy s : ℝ) :
    (cy + s * boolSign false) ^ 2 ≤ (cy + s * boolSign true) ^ 2 ∨
      (cy + s * boolSign true) ^ 2 ≤ (cy + s * boolSign false) ^ 2 := by
  exact le_total _ _

/-- **Universal `H ≤ 2` Monotone-Readout XOR Impossibility:** For ALL `(c_x, c_y, s) ∈ ℝ³` and ANY
readout `f : ℝ → ℝ → Prop` that is jointly monotone (or jointly antitone) in `(‖z₁‖², ‖z₂‖²)`,
`f` on the `Quadro` aperture can NEVER compute XOR. -/
theorem quadro_H1_H2_monotone_readout_no_xor (cx cy s : ℝ) (f : ℝ → ℝ → Prop)
    (hf : (∀ a₁ a₂ b₁ b₂, a₁ ≤ a₂ → b₁ ≤ b₂ → f a₁ b₁ → f a₂ b₂) ∨
          (∀ a₁ a₂ b₁ b₂, a₁ ≤ a₂ → b₁ ≤ b₂ → f a₂ b₂ → f a₁ b₁)) :
    ¬ (∀ b₁ b₂ : Bool,
        f (‖quadIter (quadroCorner cx cy s b₁ b₂) 1‖ ^ 2)
          (‖quadIter (quadroCorner cx cy s b₁ b₂) 2‖ ^ 2) ↔ b₁ ≠ b₂) := by
  intro hxor
  have hft : f (‖quadIter (quadroCorner cx cy s false true) 1‖ ^ 2)
               (‖quadIter (quadroCorner cx cy s false true) 2‖ ^ 2) := (hxor false true).2 (by decide)
  have htf : f (‖quadIter (quadroCorner cx cy s true false) 1‖ ^ 2)
               (‖quadIter (quadroCorner cx cy s true false) 2‖ ^ 2) := (hxor true false).2 (by decide)
  have hff : ¬ f (‖quadIter (quadroCorner cx cy s false false) 1‖ ^ 2)
                 (‖quadIter (quadroCorner cx cy s false false) 2‖ ^ 2) := by
    intro h; exact ((hxor false false).1 h) rfl
  have htt : ¬ f (‖quadIter (quadroCorner cx cy s true true) 1‖ ^ 2)
                 (‖quadIter (quadroCorner cx cy s true true) 2‖ ^ 2) := by
    intro h; exact ((hxor true true).1 h) rfl
  rcases quadro_im_sq_total cy s with hle | hge
  · rcases hf with hmono | hanti
    · exact htt (hmono _ _ _ _
        (quadIter_one_normSq_mono_im_sq hle) (quadIter_two_normSq_mono_im_sq hle) htf)
    · exact hff (hanti _ _ _ _
        (quadIter_one_normSq_mono_im_sq hle) (quadIter_two_normSq_mono_im_sq hle) hft)
  · rcases hf with hmono | hanti
    · exact hff (hmono _ _ _ _
        (quadIter_one_normSq_mono_im_sq hge) (quadIter_two_normSq_mono_im_sq hge) hft)
    · exact htt (hanti _ _ _ _
        (quadIter_one_normSq_mono_im_sq hge) (quadIter_two_normSq_mono_im_sq hge) htf)

/-- **Universal `H ≤ 2` Monotone-Readout XNOR Impossibility:** For ALL `(c_x, c_y, s) ∈ ℝ³` and ANY
jointly monotone or antitone readout `f` of `(‖z₁‖², ‖z₂‖²)`, `f` can NEVER compute XNOR. -/
theorem quadro_H1_H2_monotone_readout_no_xnor (cx cy s : ℝ) (f : ℝ → ℝ → Prop)
    (hf : (∀ a₁ a₂ b₁ b₂, a₁ ≤ a₂ → b₁ ≤ b₂ → f a₁ b₁ → f a₂ b₂) ∨
          (∀ a₁ a₂ b₁ b₂, a₁ ≤ a₂ → b₁ ≤ b₂ → f a₂ b₂ → f a₁ b₁)) :
    ¬ (∀ b₁ b₂ : Bool,
        f (‖quadIter (quadroCorner cx cy s b₁ b₂) 1‖ ^ 2)
          (‖quadIter (quadroCorner cx cy s b₁ b₂) 2‖ ^ 2) ↔ b₁ = b₂) := by
  intro hxnor
  apply quadro_H1_H2_monotone_readout_no_xor cx cy s (fun a b => ¬ f a b)
  · rcases hf with hmono | hanti
    · exact Or.inr (fun a₁ a₂ b₁ b₂ ha hb hna h => hna (hmono a₁ a₂ b₁ b₂ ha hb h))
    · exact Or.inl (fun a₁ a₂ b₁ b₂ ha hb hna h => hna (hanti a₁ a₂ b₁ b₂ ha hb h))
  · intro b₁ b₂
    rw [not_iff_not]
    simpa [not_ne_iff] using hxnor b₁ b₂

/-- **Universal `H ≤ 2` `Quadro` XOR Impossibility (step-dependent bailouts `R₁, R₂`):**
For ALL `c_x, c_y, s, R₁, R₂ ∈ ℝ`, the sequential two-step boundedness predicate
`‖z₁‖² ≤ R₁ ∧ ‖z₂‖² ≤ R₂` can never compute XOR. -/
theorem quadro_H1_H2_xor_impossible (cx cy s R₁ R₂ : ℝ) :
    ¬ (∀ b₁ b₂ : Bool,
        (‖quadIter (quadroCorner cx cy s b₁ b₂) 1‖ ^ 2 ≤ R₁ ∧
          ‖quadIter (quadroCorner cx cy s b₁ b₂) 2‖ ^ 2 ≤ R₂) ↔ b₁ ≠ b₂) := by
  apply quadro_H1_H2_monotone_readout_no_xor cx cy s (fun a b => a ≤ R₁ ∧ b ≤ R₂)
  exact Or.inr (fun _ _ _ _ ha hb ⟨h1, h2⟩ => ⟨le_trans ha h1, le_trans hb h2⟩)

/-- **Universal `H ≤ 2` `Quadro` XNOR Impossibility (step-dependent bailouts `R₁, R₂`):**
For ALL `c_x, c_y, s, R₁, R₂ ∈ ℝ`, the sequential two-step boundedness predicate
`‖z₁‖² ≤ R₁ ∧ ‖z₂‖² ≤ R₂` can never compute XNOR. -/
theorem quadro_H1_H2_xnor_impossible (cx cy s R₁ R₂ : ℝ) :
    ¬ (∀ b₁ b₂ : Bool,
        (‖quadIter (quadroCorner cx cy s b₁ b₂) 1‖ ^ 2 ≤ R₁ ∧
          ‖quadIter (quadroCorner cx cy s b₁ b₂) 2‖ ^ 2 ≤ R₂) ↔ b₁ = b₂) := by
  apply quadro_H1_H2_monotone_readout_no_xnor cx cy s (fun a b => a ≤ R₁ ∧ b ≤ R₂)
  exact Or.inr (fun _ _ _ _ ha hb ⟨h1, h2⟩ => ⟨le_trans ha h1, le_trans hb h2⟩)

/-- **Sequential Escape-Counter `ψ₂` XOR Impossibility:** For ALL `c_x, c_y, s, R ∈ ℝ` and ANY
threshold `t : ℕ`, `t ≤ escapeTime 2 R (quadroCorner c_x c_y s b₁ b₂)` can never compute XOR. -/
theorem quadro_psi2_xor_impossible (cx cy s R : ℝ) (t : ℕ) :
    ¬ (∀ b₁ b₂ : Bool, t ≤ escapeTime 2 R (quadroCorner cx cy s b₁ b₂) ↔ b₁ ≠ b₂) := by
  intro hxor
  have hft : t ≤ escapeTime 2 R (quadroCorner cx cy s false true) := (hxor false true).2 (by decide)
  have htf : t ≤ escapeTime 2 R (quadroCorner cx cy s true false) := (hxor true false).2 (by decide)
  have hff : ¬ t ≤ escapeTime 2 R (quadroCorner cx cy s false false) := by
    intro h; exact ((hxor false false).1 h) rfl
  have htt : ¬ t ≤ escapeTime 2 R (quadroCorner cx cy s true true) := by
    intro h; exact ((hxor true true).1 h) rfl
  have hstep : ∀ x y₁ y₂ : ℝ, y₁ ^ 2 ≤ y₂ ^ 2 →
      escapeTime 2 R ⟨x, y₂⟩ ≤ escapeTime 2 R ⟨x, y₁⟩ := by
    intro x y₁ y₂ hy
    apply escapeTime_antitone_in_norms
    intro k hk1 hk2
    have hk : k = 1 ∨ k = 2 := by omega
    rcases hk with rfl | rfl
    · exact quadIter_one_norm_mono_im_sq hy
    · exact quadIter_two_norm_mono_im_sq hy
  rcases quadro_im_sq_total cy s with hle | hge
  · exact hff (le_trans hft (hstep _ _ _ hle))
  · exact htt (le_trans htf (hstep _ _ _ hge))

/-- **Sequential Escape-Counter `ψ₂` XNOR Impossibility:** For ALL `c_x, c_y, s, R ∈ ℝ` and ANY
threshold `t : ℕ`, `t ≤ escapeTime 2 R (quadroCorner c_x c_y s b₁ b₂)` can never compute XNOR. -/
theorem quadro_psi2_xnor_impossible (cx cy s R : ℝ) (t : ℕ) :
    ¬ (∀ b₁ b₂ : Bool, t ≤ escapeTime 2 R (quadroCorner cx cy s b₁ b₂) ↔ b₁ = b₂) := by
  intro hxnor
  have hff : t ≤ escapeTime 2 R (quadroCorner cx cy s false false) := (hxnor false false).2 rfl
  have htt : t ≤ escapeTime 2 R (quadroCorner cx cy s true true) := (hxnor true true).2 rfl
  have hft : ¬ t ≤ escapeTime 2 R (quadroCorner cx cy s false true) := by
    intro h; exact (by decide : false ≠ true) ((hxnor false true).1 h)
  have htf : ¬ t ≤ escapeTime 2 R (quadroCorner cx cy s true false) := by
    intro h; exact (by decide : true ≠ false) ((hxnor true false).1 h)
  have hstep : ∀ x y₁ y₂ : ℝ, y₁ ^ 2 ≤ y₂ ^ 2 →
      escapeTime 2 R ⟨x, y₂⟩ ≤ escapeTime 2 R ⟨x, y₁⟩ := by
    intro x y₁ y₂ hy
    apply escapeTime_antitone_in_norms
    intro k hk1 hk2
    have hk : k = 1 ∨ k = 2 := by omega
    rcases hk with rfl | rfl
    · exact quadIter_one_norm_mono_im_sq hy
    · exact quadIter_two_norm_mono_im_sq hy
  rcases quadro_im_sq_total cy s with hle | hge
  · exact htf (le_trans htt (hstep _ _ _ hle))
  · exact hft (le_trans hff (hstep _ _ _ hge))

/-- Exact polynomial identity for the discriminant of a monic cubic in terms of elementary
symmetric polynomials of its roots. -/
theorem cubic_discriminant_identity (r₁ r₂ r₃ : ℝ) :
    ((r₁ - r₂) * (r₂ - r₃) * (r₃ - r₁)) ^ 2 =
      (r₁ + r₂ + r₃) ^ 2 * (r₁ * r₂ + r₂ * r₃ + r₃ * r₁) ^ 2
        - 4 * (r₁ * r₂ + r₂ * r₃ + r₃ * r₁) ^ 3
        - 4 * (r₁ + r₂ + r₃) ^ 3 * (r₁ * r₂ * r₃)
        - 27 * (r₁ * r₂ * r₃) ^ 2
        + 18 * (r₁ + r₂ + r₃) * (r₁ * r₂ + r₂ * r₃ + r₃ * r₁) * (r₁ * r₂ * r₃) := by
  ring

/-- **Algebraic Transition at `H = 3`:** The cubic factor `c³ + 2c² + c + 1` of `P₃(c)` has
discriminant `-23 < 0` and therefore does NOT split into three real linear factors. -/
theorem quadIter_three_not_real_rooted :
    ¬ ∃ r₁ r₂ r₃ : ℝ, ∀ c : ℂ,
        c ^ 3 + 2 * c ^ 2 + c + 1 = (c - (r₁ : ℂ)) * (c - (r₂ : ℂ)) * (c - (r₃ : ℂ)) := by
  rintro ⟨r₁, r₂, r₃, hfac⟩
  have hreal : ∀ x : ℝ, x ^ 3 + 2 * x ^ 2 + x + 1 = (x - r₁) * (x - r₂) * (x - r₃) := by
    intro x
    have hc := congrArg Complex.re (hfac (x : ℂ))
    simpa [pow_three, pow_two] using hc
  have h0 := hreal 0
  have h1 := hreal 1
  have hm1 := hreal (-1)
  have h2 := hreal 2
  have he3 : r₁ * r₂ * r₃ = -1 := by linarith
  have he1 : r₁ + r₂ + r₃ = -2 := by nlinarith
  have he2 : r₁ * r₂ + r₂ * r₃ + r₃ * r₁ = 1 := by nlinarith
  have hdisc := cubic_discriminant_identity r₁ r₂ r₃
  rw [he1, he2, he3] at hdisc
  nlinarith [sq_nonneg ((r₁ - r₂) * (r₂ - r₃) * (r₃ - r₁))]

private theorem quadIter_three_normSq_formula (x y : ℝ) :
    ‖quadIter ⟨x, y⟩ 3‖ ^ 2 =
      (((x ^ 2 - y ^ 2 + x) ^ 2 - (2 * x * y + y) ^ 2 + x) ^ 2 +
        (2 * (x ^ 2 - y ^ 2 + x) * (2 * x * y + y) + y) ^ 2) := by
  rw [Complex.sq_norm, Complex.normSq_apply]
  simp [quadIter, pow_two]
  ring

/-- **`H = 3` Breaks `y²`-Monotonicity:** At `x = -1/4`, increasing `y` from `5/16` to `9/16`
strictly *decreases* `‖z₃(x + i y)‖²`, directly violating real-root unateness. -/
theorem quadIter_three_breaks_im_sq_monotonicity :
    ((5 : ℝ) / 16) ^ 2 < ((9 : ℝ) / 16) ^ 2 ∧
      ‖quadIter ⟨-(1 : ℝ) / 4, (9 : ℝ) / 16⟩ 3‖ ^ 2 <
        ‖quadIter ⟨-(1 : ℝ) / 4, (5 : ℝ) / 16⟩ 3‖ ^ 2 := by
  rw [quadIter_three_normSq_formula, quadIter_three_normSq_formula]
  norm_num

/-- **Sharp `H = 3` Constructive XOR Separation Witness:** At the rational `Quadro` aperture
`(c_x, c_y, s) = (-1/8, 7/16, 1/8)` and squared-norm threshold `R² = 11/128`, `‖z₃‖²` strictly
separates XOR across all four Boolean corners. -/
theorem quadro_H3_xor_separation_witness :
    ‖quadIter (quadroCorner (-(1 : ℝ) / 8) ((7 : ℝ) / 16) ((1 : ℝ) / 8) false true) 3‖ ^ 2 <
        (11 : ℝ) / 128 ∧
      ‖quadIter (quadroCorner (-(1 : ℝ) / 8) ((7 : ℝ) / 16) ((1 : ℝ) / 8) true false) 3‖ ^ 2 <
        (11 : ℝ) / 128 ∧
      (11 : ℝ) / 128 <
        ‖quadIter (quadroCorner (-(1 : ℝ) / 8) ((7 : ℝ) / 16) ((1 : ℝ) / 8) false false) 3‖ ^ 2 ∧
      (11 : ℝ) / 128 <
        ‖quadIter (quadroCorner (-(1 : ℝ) / 8) ((7 : ℝ) / 16) ((1 : ℝ) / 8) true true) 3‖ ^ 2 := by
  simp only [quadroCorner, quadroPoint, boolSign_false, boolSign_true]
  repeat rw [quadIter_three_normSq_formula]
  norm_num

/-- Existential norm-threshold form of the sharp `H = 3` `Quadro` XOR witness. -/
theorem quadro_H3_xor_realizable :
    ∃ cx cy s R : ℝ, 0 < s ∧ 0 < R ∧
      ∀ b₁ b₂ : Bool, ‖quadIter (quadroCorner cx cy s b₁ b₂) 3‖ ≤ R ↔ b₁ ≠ b₂ := by
  refine ⟨-(1 : ℝ) / 8, (7 : ℝ) / 16, (1 : ℝ) / 8, Real.sqrt ((11 : ℝ) / 128),
    by norm_num, Real.sqrt_pos.mpr (by norm_num), ?_⟩
  have ⟨hft, htf, hff, htt⟩ := quadro_H3_xor_separation_witness
  have hsq : (Real.sqrt ((11 : ℝ) / 128)) ^ 2 = (11 : ℝ) / 128 :=
    Real.sq_sqrt (by norm_num)
  have hsqrt_nn : 0 ≤ Real.sqrt ((11 : ℝ) / 128) := Real.sqrt_nonneg _
  intro b₁ b₂
  cases b₁ <;> cases b₂
  · constructor
    · intro hle
      have : ‖quadIter (quadroCorner (-(1 : ℝ) / 8) (7 / 16) (1 / 8) false false) 3‖ ^ 2 ≤
          (11 : ℝ) / 128 := by
        rw [← hsq]
        exact pow_le_pow_left₀ (norm_nonneg _) hle 2
      linarith
    · intro hne; exact False.elim (hne rfl)
  · constructor
    · intro _; decide
    · intro _
      nlinarith [norm_nonneg (quadIter (quadroCorner (-(1 : ℝ) / 8) (7 / 16) (1 / 8) false true) 3)]
  · constructor
    · intro _; decide
    · intro _
      nlinarith [norm_nonneg (quadIter (quadroCorner (-(1 : ℝ) / 8) (7 / 16) (1 / 8) true false) 3)]
  · constructor
    · intro hle
      have : ‖quadIter (quadroCorner (-(1 : ℝ) / 8) (7 / 16) (1 / 8) true true) 3‖ ^ 2 ≤
          (11 : ℝ) / 128 := by
        rw [← hsq]
        exact pow_le_pow_left₀ (norm_nonneg _) hle 2
      linarith
    · intro hne; exact False.elim (hne rfl)

end RealRootUnatenessAndH3Transition

/-! ## Section 3 (Part II): Mandelbrot Escape Radius, Degree `2^H` & Minsky–Papert Parity Depth Wall -/

section EscapeRadiusAndParityDepthWall

/-- **Bounded-Orbit Criterion:** Every parameter `c` with `‖c‖ ≤ 1/4` remains bounded with
`‖z_k(c)‖ ≤ 1/2` for all `k : ℕ`. -/
theorem complex_quad_bounded_of_norm_le_quarter {c : ℂ} (hc : ‖c‖ ≤ (1 : ℝ) / 4) :
    ∀ k : ℕ, ‖quadIter c k‖ ≤ (1 : ℝ) / 2 := by
  intro k
  induction k with
  | zero => simp
  | succ k ih =>
    calc
      ‖quadIter c (k + 1)‖ = ‖(quadIter c k) ^ 2 + c‖ := rfl
      _ ≤ ‖(quadIter c k) ^ 2‖ + ‖c‖ := norm_add_le _ _
      _ = ‖quadIter c k‖ ^ 2 + ‖c‖ := by rw [norm_pow]
      _ ≤ ((1 : ℝ) / 2) ^ 2 + (1 : ℝ) / 4 := by
        have hsq : ‖quadIter c k‖ ^ 2 ≤ ((1 : ℝ) / 2) ^ 2 :=
          pow_le_pow_left₀ (norm_nonneg _) ih 2
        linarith
      _ = (1 : ℝ) / 2 := by norm_num

theorem complex_quad_norm_step_ge (z c : ℂ) :
    ‖z‖ ^ 2 - ‖c‖ ≤ ‖z ^ 2 + c‖ := by
  have h := norm_add_le (z ^ 2 + c) (-c)
  rw [add_neg_cancel_right, norm_pow, norm_neg] at h
  linarith

/-- **Mandelbrot Escape-Radius Geometric Lower Bound:** If `‖z_k(c)‖ > max ‖c‖ 2`, then the orbit
grows geometrically with ratio `λ = ‖z_k(c)‖ - 1 > 1`. -/
theorem complex_quad_escape_of_norm_gt_max {c : ℂ} {k : ℕ}
    (hgt : max ‖c‖ 2 < ‖quadIter c k‖) :
    1 < ‖quadIter c k‖ - 1 ∧
      ∀ m : ℕ, (‖quadIter c k‖ - 1) ^ m * ‖quadIter c k‖ ≤ ‖quadIter c (k + m)‖ := by
  have hc_lt : ‖c‖ < ‖quadIter c k‖ := lt_of_le_of_lt (le_max_left _ _) hgt
  have h2_lt : (2 : ℝ) < ‖quadIter c k‖ := lt_of_le_of_lt (le_max_right _ _) hgt
  have hlam : 1 < ‖quadIter c k‖ - 1 := by linarith
  refine ⟨hlam, ?_⟩
  intro m
  induction m with
  | zero => simp
  | succ m ih =>
    have hpow_ge : (1 : ℝ) ≤ (‖quadIter c k‖ - 1) ^ m := one_le_pow₀ (le_of_lt hlam)
    have hzk_le : ‖quadIter c k‖ ≤ ‖quadIter c (k + m)‖ := by
      have hpos : 0 ≤ ‖quadIter c k‖ := norm_nonneg _
      calc
        ‖quadIter c k‖ = 1 * ‖quadIter c k‖ := (one_mul _).symm
        _ ≤ (‖quadIter c k‖ - 1) ^ m * ‖quadIter c k‖ :=
          mul_le_mul_of_nonneg_right hpow_ge hpos
        _ ≤ ‖quadIter c (k + m)‖ := ih
    have hc_le : ‖c‖ ≤ ‖quadIter c (k + m)‖ := le_trans (le_of_lt hc_lt) hzk_le
    have hstep := complex_quad_norm_step_ge (quadIter c (k + m)) c
    have hge1 : ‖quadIter c k‖ - 1 ≤ ‖quadIter c (k + m)‖ - 1 := by linarith
    have hnn_z : 0 ≤ ‖quadIter c (k + m)‖ := norm_nonneg _
    have hnn_lam : 0 ≤ ‖quadIter c k‖ - 1 := by linarith
    rw [show k + (m + 1) = (k + m) + 1 by omega, quadIter_succ]
    calc
      (‖quadIter c k‖ - 1) ^ (m + 1) * ‖quadIter c k‖
          = (‖quadIter c k‖ - 1) * ((‖quadIter c k‖ - 1) ^ m * ‖quadIter c k‖) := by
            rw [pow_succ']; ring
      _ ≤ (‖quadIter c k‖ - 1) * ‖quadIter c (k + m)‖ :=
            mul_le_mul_of_nonneg_left ih hnn_lam
      _ ≤ (‖quadIter c (k + m)‖ - 1) * ‖quadIter c (k + m)‖ :=
            mul_le_mul_of_nonneg_right hge1 hnn_z
      _ = ‖quadIter c (k + m)‖ ^ 2 - ‖quadIter c (k + m)‖ := by ring
      _ ≤ ‖quadIter c (k + m)‖ ^ 2 - ‖c‖ := by linarith
      _ ≤ ‖quadIter c (k + m) ^ 2 + c‖ := hstep

/-- Unbounded divergence (`Tendsto ... atTop atTop`) once `‖z_k(c)‖ > max ‖c‖ 2`. -/
theorem complex_quad_escape_tendsto_atTop {c : ℂ} {k : ℕ}
    (hgt : max ‖c‖ 2 < ‖quadIter c k‖) :
    Filter.Tendsto (fun m => ‖quadIter c (k + m)‖) Filter.atTop Filter.atTop := by
  have ⟨hlam, hbound⟩ := complex_quad_escape_of_norm_gt_max hgt
  have hpos : 0 < ‖quadIter c k‖ := lt_trans (by norm_num) (lt_of_le_of_lt (le_max_right _ _) hgt)
  have hpow : Filter.Tendsto (fun m : ℕ => (‖quadIter c k‖ - 1) ^ m) Filter.atTop Filter.atTop :=
    tendsto_pow_atTop_atTop_of_one_lt hlam
  have hmul : Filter.Tendsto (fun m : ℕ => (‖quadIter c k‖ - 1) ^ m * ‖quadIter c k‖)
      Filter.atTop Filter.atTop :=
    Filter.Tendsto.atTop_mul_const hpos hpow
  exact Filter.tendsto_atTop_mono hbound hmul

/-- **Classical `R = 2` Mandelbrot Exterior Criterion:** If `‖c‖ > 2`, then `‖z₂(c)‖ > max ‖c‖ 2`
and the orbit diverges to `+∞`. -/
theorem complex_quad_escape_of_c_norm_gt_two {c : ℂ} (hc : 2 < ‖c‖) :
    max ‖c‖ 2 < ‖quadIter c 2‖ ∧
      Filter.Tendsto (fun m => ‖quadIter c (2 + m)‖) Filter.atTop Filter.atTop := by
  have hstep : ‖c‖ ^ 2 - ‖c‖ ≤ ‖quadIter c 2‖ := by
    have h := complex_quad_norm_step_ge c c
    simpa [quadIter] using h
  have hmax : max ‖c‖ 2 = ‖c‖ := max_eq_left (le_of_lt hc)
  have hgt : max ‖c‖ 2 < ‖quadIter c 2‖ := by
    rw [hmax]
    nlinarith
  exact ⟨hgt, complex_quad_escape_tendsto_atTop hgt⟩

/-- Walsh–Fourier character `χ_S(x) = ∏_{i ∈ S} boolSign (x i)` on `{false, true}^n`. -/
def walshChar {n : ℕ} (S : Finset (Fin n)) (x : Fin n → Bool) : ℝ :=
  ∏ i ∈ S, boolSign (x i)

/-- Full `n`-bit parity sign `χ_{univ}(x) = ∏_i boolSign (x i)`. -/
def paritySign {n : ℕ} (x : Fin n → Bool) : ℝ :=
  walshChar Finset.univ x

theorem walshChar_mul {n : ℕ} (S T : Finset (Fin n)) (x : Fin n → Bool) :
    walshChar S x * walshChar T x = walshChar (symmDiff S T) x := by
  unfold walshChar
  have h1 : ∏ i ∈ S, boolSign (x i) =
      (∏ i ∈ S \ T, boolSign (x i)) * (∏ i ∈ S ∩ T, boolSign (x i)) := by
    rw [← Finset.prod_union (Finset.disjoint_left.mpr (by intro i hi1 hi2; simp_all)),
      Finset.sdiff_union_inter]
  have h2 : ∏ i ∈ T, boolSign (x i) =
      (∏ i ∈ T \ S, boolSign (x i)) * (∏ i ∈ T ∩ S, boolSign (x i)) := by
    rw [← Finset.prod_union (Finset.disjoint_left.mpr (by intro i hi1 hi2; simp_all)),
      Finset.sdiff_union_inter]
  rw [h1, h2, Finset.inter_comm T S]
  have hsq : (∏ i ∈ S ∩ T, boolSign (x i)) * (∏ i ∈ S ∩ T, boolSign (x i)) = 1 := by
    rw [← Finset.prod_mul_distrib]
    apply Finset.prod_eq_one
    intro i _
    simpa [sq] using boolSign_sq (x i)
  have hdisj : Disjoint (S \ T) (T \ S) :=
    Finset.disjoint_left.mpr (by intro i hi1 hi2; simp_all)
  calc
    (∏ i ∈ S \ T, boolSign (x i)) * (∏ i ∈ S ∩ T, boolSign (x i)) *
        ((∏ i ∈ T \ S, boolSign (x i)) * (∏ i ∈ S ∩ T, boolSign (x i)))
        = (∏ i ∈ S \ T, boolSign (x i)) * (∏ i ∈ T \ S, boolSign (x i)) *
          ((∏ i ∈ S ∩ T, boolSign (x i)) * (∏ i ∈ S ∩ T, boolSign (x i))) := by ring
    _ = (∏ i ∈ S \ T, boolSign (x i)) * (∏ i ∈ T \ S, boolSign (x i)) := by rw [hsq, mul_one]
    _ = ∏ i ∈ (S \ T) ∪ (T \ S), boolSign (x i) := (Finset.prod_union hdisj).symm
    _ = ∏ i ∈ symmDiff S T, boolSign (x i) := by rw [Finset.symmDiff_def]

/-- Non-empty Walsh characters have zero mean over `{false, true}^n`. -/
theorem sum_walshChar_eq_zero {n : ℕ} {S : Finset (Fin n)} (hS : S.Nonempty) :
    ∑ x : Fin n → Bool, walshChar S x = 0 := by
  classical
  rcases hS with ⟨j, hj⟩
  let flip : (Fin n → Bool) ≃ (Fin n → Bool) :=
    { toFun := fun x => Function.update x j (!x j)
      invFun := fun x => Function.update x j (!x j)
      left_inv := fun x => by
        funext i
        by_cases hi : i = j
        · subst hi; simp
        · simp [Function.update, hi]
      right_inv := fun x => by
        funext i
        by_cases hi : i = j
        · subst hi; simp
        · simp [Function.update, hi] }
  have hflip : ∀ x : Fin n → Bool, walshChar S (flip x) = -walshChar S x := by
    intro x
    unfold walshChar
    rw [← Finset.mul_prod_erase S _ hj, ← Finset.mul_prod_erase S _ hj]
    have hrest :
        ∏ i ∈ S.erase j, boolSign (flip x i) = ∏ i ∈ S.erase j, boolSign (x i) := by
      apply Finset.prod_congr rfl
      intro i hi
      have hne : i ≠ j := Finset.ne_of_mem_erase hi
      simp [flip, Function.update, hne]
    have hself : boolSign (flip x j) = -boolSign (x j) := by
      change boolSign (Function.update x j (!x j) j) = -boolSign (x j)
      rw [Function.update_self]
      cases x j <;> simp [boolSign]
    rw [hrest, hself, neg_mul]
  have hsum : ∑ x : Fin n → Bool, walshChar S (flip x) = ∑ x : Fin n → Bool, walshChar S x :=
    Equiv.sum_comp flip (fun x => walshChar S x)
  have hneg : ∑ x : Fin n → Bool, walshChar S (flip x) = -(∑ x : Fin n → Bool, walshChar S x) := by
    simp [hflip, Finset.sum_neg_distrib]
  linarith

/-- **Exact Walsh–Fourier Orthogonality** on `{false, true}^n`. -/
theorem walshChar_orthogonality {n : ℕ} (S T : Finset (Fin n)) :
    ∑ x : Fin n → Bool, walshChar S x * walshChar T x =
      if S = T then (2 : ℝ) ^ n else 0 := by
  simp_rw [walshChar_mul]
  by_cases hST : S = T
  · subst hST
    simp [walshChar, Fintype.card_pi, Fintype.card_bool]
  · rw [if_neg hST]
    have hne : (symmDiff S T).Nonempty := by
      rw [Finset.nonempty_iff_ne_empty]
      intro hemp
      exact hST (symmDiff_eq_bot.mp hemp)
    exact sum_walshChar_eq_zero hne

/-- Evaluate a multivariate polynomial on bipolar Boolean inputs `{-1, +1}^n`. -/
noncomputable def evalBoolPM {n : ℕ} (p : MvPolynomial (Fin n) ℝ) (x : Fin n → Bool) : ℝ :=
  MvPolynomial.eval (fun i => boolSign (x i)) p

/-- Evaluate a multivariate polynomial on binary Boolean inputs `{0, 1}^n`. -/
noncomputable def evalBool01 {n : ℕ} (p : MvPolynomial (Fin n) ℝ) (x : Fin n → Bool) : ℝ :=
  MvPolynomial.eval (fun i => if x i then (1 : ℝ) else 0) p

private theorem monomial_evalBoolPM_eq_walsh {n : ℕ} (d : Fin n →₀ ℕ) (x : Fin n → Bool) :
    (∏ i ∈ d.support, (boolSign (x i)) ^ (d i)) =
      walshChar (d.support.filter (fun i => Odd (d i))) x := by
  unfold walshChar
  have hsplit := (Finset.prod_filter_mul_prod_filter_not d.support (fun i => Odd (d i))
    (fun i => (boolSign (x i)) ^ (d i))).symm
  rw [hsplit]
  have hodd :
      ∏ i ∈ d.support.filter (fun i => Odd (d i)), (boolSign (x i)) ^ (d i) =
        ∏ i ∈ d.support.filter (fun i => Odd (d i)), boolSign (x i) := by
    apply Finset.prod_congr rfl
    intro i hi
    rcases (Finset.mem_filter.mp hi).2 with ⟨k, hk⟩
    rw [hk, pow_add, pow_mul, boolSign_sq, one_pow, one_mul, pow_one]
  have heven :
      ∏ i ∈ d.support.filter (fun i => ¬ Odd (d i)), (boolSign (x i)) ^ (d i) = 1 := by
    apply Finset.prod_eq_one
    intro i hi
    have hev : Even (d i) := Nat.not_odd_iff_even.mp (Finset.mem_filter.mp hi).2
    rcases hev with ⟨k, hk⟩
    rw [hk, ← two_mul, pow_mul, boolSign_sq, one_pow]
  rw [hodd, heven, mul_one]

/-- **Low-Degree Orthogonality to Parity (`{-1, +1}^n`):** Every real multivariate polynomial of
total degree `< n` has zero inner product with `n`-bit parity over `{-1, +1}^n`. -/
theorem low_degree_orthogonal_to_parity {n : ℕ} (p : MvPolynomial (Fin n) ℝ)
    (hdeg : p.totalDegree < n) :
    ∑ x : Fin n → Bool, evalBoolPM p x * paritySign x = 0 := by
  classical
  have hexp : ∀ x : Fin n → Bool,
      evalBoolPM p x = ∑ d ∈ p.support, MvPolynomial.coeff d p *
        ∏ i ∈ d.support, (boolSign (x i)) ^ (d i) := by
    intro x
    unfold evalBoolPM
    rw [MvPolynomial.eval_eq']
    apply Finset.sum_congr rfl
    intro d _
    congr 1
    exact (Finset.prod_subset (Finset.subset_univ d.support) (fun i _ hi => by
      simp [Finsupp.notMem_support_iff.mp hi])).symm
  simp_rw [hexp, Finset.sum_mul]
  rw [Finset.sum_comm]
  apply Finset.sum_eq_zero
  intro d hd
  have hd_le : d.sum (fun _ e => e) ≤ p.totalDegree := MvPolynomial.le_totalDegree hd
  have hcard : d.support.card ≤ d.sum (fun _ e => e) := by
    calc
      d.support.card = ∑ _i ∈ d.support, (1 : ℕ) := by simp
      _ ≤ ∑ i ∈ d.support, d i := by
        apply Finset.sum_le_sum
        intro i hi
        exact Nat.pos_of_ne_zero (Finsupp.mem_support_iff.mp hi)
      _ = d.sum (fun _ e => e) := rfl
  let S := d.support.filter (fun i => Odd (d i))
  have hS_ne : S ≠ Finset.univ := by
    intro hEq
    have hsc : S.card ≤ d.support.card := Finset.card_filter_le _ _
    have huniv : S.card = n := by rw [hEq, Finset.card_univ, Fintype.card_fin]
    omega
  calc
    ∑ x : Fin n → Bool, MvPolynomial.coeff d p * (∏ i ∈ d.support, boolSign (x i) ^ d i) *
        paritySign x
        = MvPolynomial.coeff d p *
          ∑ x : Fin n → Bool, walshChar S x * walshChar Finset.univ x := by
            rw [Finset.mul_sum]
            apply Finset.sum_congr rfl
            intro x _
            rw [monomial_evalBoolPM_eq_walsh, paritySign, mul_assoc]
    _ = MvPolynomial.coeff d p * 0 := by
          rw [walshChar_orthogonality, if_neg hS_ne]
    _ = 0 := mul_zero _

/-- **Low-Degree Orthogonality to Parity (`{0, 1}^n`):** Every real multivariate polynomial of
total degree `< n` has zero inner product with `n`-bit parity over `{0, 1}^n`. -/
theorem low_degree_orthogonal_to_parity_01 {n : ℕ} (p : MvPolynomial (Fin n) ℝ)
    (hdeg : p.totalDegree < n) :
    ∑ x : Fin n → Bool, evalBool01 p x * paritySign x = 0 := by
  classical
  have hexp : ∀ x : Fin n → Bool,
      evalBool01 p x = ∑ d ∈ p.support, MvPolynomial.coeff d p *
        ∏ i ∈ d.support, (if x i then (1 : ℝ) else 0) ^ (d i) := by
    intro x
    unfold evalBool01
    rw [MvPolynomial.eval_eq']
    apply Finset.sum_congr rfl
    intro d _
    congr 1
    exact (Finset.prod_subset (Finset.subset_univ d.support) (fun i _ hi => by
      simp [Finsupp.notMem_support_iff.mp hi])).symm
  simp_rw [hexp, Finset.sum_mul]
  rw [Finset.sum_comm]
  apply Finset.sum_eq_zero
  intro d hd
  have hd_le : d.sum (fun _ e => e) ≤ p.totalDegree := MvPolynomial.le_totalDegree hd
  have hcard : d.support.card ≤ d.sum (fun _ e => e) := by
    calc
      d.support.card = ∑ _i ∈ d.support, (1 : ℕ) := by simp
      _ ≤ ∑ i ∈ d.support, d i := by
        apply Finset.sum_le_sum
        intro i hi
        exact Nat.pos_of_ne_zero (Finsupp.mem_support_iff.mp hi)
      _ = d.sum (fun _ e => e) := rfl
  have hmon : ∀ x : Fin n → Bool,
      ∏ i ∈ d.support, (if x i then (1 : ℝ) else 0) ^ (d i) =
        ((1 : ℝ) / 2) ^ d.support.card * ∑ T ∈ d.support.powerset, walshChar T x := by
    intro x
    have hpt :
        ∏ i ∈ d.support, (if x i then (1 : ℝ) else 0) ^ (d i) =
          ∏ i ∈ d.support, ((1 : ℝ) / 2) * (1 + boolSign (x i)) := by
      apply Finset.prod_congr rfl
      intro i hi
      have hne : d i ≠ 0 := Finsupp.mem_support_iff.mp hi
      cases x i
      · simp [boolSign, zero_pow hne]
      · simp [boolSign]; norm_num
    rw [hpt, Finset.prod_mul_distrib, Finset.prod_const, Finset.prod_one_add]
    rfl
  calc
    ∑ x : Fin n → Bool, MvPolynomial.coeff d p *
        (∏ i ∈ d.support, (if x i then (1 : ℝ) else 0) ^ d i) * paritySign x
        = MvPolynomial.coeff d p * ((1 : ℝ) / 2) ^ d.support.card *
          ∑ x : Fin n → Bool, (∑ T ∈ d.support.powerset, walshChar T x) * paritySign x := by
            rw [Finset.mul_sum]
            apply Finset.sum_congr rfl
            intro x _
            rw [hmon x]
            ring
    _ = MvPolynomial.coeff d p * ((1 : ℝ) / 2) ^ d.support.card *
          ∑ T ∈ d.support.powerset, ∑ x : Fin n → Bool, walshChar T x * paritySign x := by
            congr 1
            simp_rw [Finset.sum_mul]
            rw [Finset.sum_comm]
    _ = MvPolynomial.coeff d p * ((1 : ℝ) / 2) ^ d.support.card * 0 := by
            congr 1
            apply Finset.sum_eq_zero
            intro T hT
            have hT_sub : T ⊆ d.support := Finset.mem_powerset.mp hT
            have hT_ne : T ≠ Finset.univ := by
              intro hEq
              have htc : T.card ≤ d.support.card := Finset.card_le_card hT_sub
              have huniv : T.card = n := by rw [hEq, Finset.card_univ, Fintype.card_fin]
              omega
            simp_rw [paritySign]
            rw [walshChar_orthogonality, if_neg hT_ne]
    _ = 0 := mul_zero _

private theorem exists_paritySign_eq_one (n : ℕ) :
    ∃ x : Fin n → Bool, paritySign x = 1 := by
  refine ⟨fun _ => true, ?_⟩
  simp [paritySign, walshChar]

private theorem exists_paritySign_eq_neg_one {n : ℕ} (hn : 1 ≤ n) :
    ∃ x : Fin n → Bool, paritySign x = -1 := by
  classical
  let i0 : Fin n := ⟨0, hn⟩
  refine ⟨fun i => if i = i0 then false else true, ?_⟩
  unfold paritySign walshChar
  rw [← Finset.mul_prod_erase Finset.univ _ (Finset.mem_univ i0)]
  have hrest :
      ∏ i ∈ Finset.univ.erase i0, boolSign (if i = i0 then false else true) = 1 := by
    apply Finset.prod_eq_one
    intro i hi
    have hne : i ≠ i0 := Finset.ne_of_mem_erase hi
    simp [hne]
  rw [hrest, mul_one]
  simp

private theorem paritySign_eq_one_or_neg_one {n : ℕ} (x : Fin n → Bool) :
    paritySign x = 1 ∨ paritySign x = -1 := by
  unfold paritySign walshChar
  induction (Finset.univ : Finset (Fin n)) using Finset.induction_on with
  | empty => exact Or.inl (by simp)
  | @insert a s ha ih =>
    rw [Finset.prod_insert ha]
    rcases ih with h | h
    · rw [h]; cases x a <;> simp [boolSign]
    · rw [h]; cases x a <;> simp [boolSign]

/-- **Minsky–Papert Parity Degree Wall (Threshold Form):** Any real multivariate polynomial `p`
that separates `n`-bit parity (`n ≥ 1`) at threshold `τ` (either orientation: `≤ τ` vs `> τ`)
on `{-1, +1}^n` must satisfy `n ≤ p.totalDegree`. -/
theorem minsky_papert_parity_degree_wall {n : ℕ} (hn : 1 ≤ n)
    (p : MvPolynomial (Fin n) ℝ) (τ : ℝ)
    (hsep :
      (∀ x : Fin n → Bool,
        (paritySign x = 1 → evalBoolPM p x ≤ τ) ∧
        (paritySign x = -1 → τ < evalBoolPM p x)) ∨
      (∀ x : Fin n → Bool,
        (paritySign x = -1 → evalBoolPM p x ≤ τ) ∧
        (paritySign x = 1 → τ < evalBoolPM p x))) :
    n ≤ p.totalDegree := by
  by_contra hlt
  have hdeg : p.totalDegree < n := lt_of_not_ge hlt
  let q : MvPolynomial (Fin n) ℝ := p - MvPolynomial.C τ
  have hq_deg : q.totalDegree < n := by
    have hsub : q.totalDegree ≤ max p.totalDegree (MvPolynomial.C τ : MvPolynomial (Fin n) ℝ).totalDegree :=
      MvPolynomial.totalDegree_sub _ _
    rw [MvPolynomial.totalDegree_C] at hsub
    exact lt_of_le_of_lt hsub (max_lt hdeg hn)
  have hzero : ∑ x : Fin n → Bool, (evalBoolPM p x - τ) * paritySign x = 0 := by
    have hq0 := low_degree_orthogonal_to_parity q hq_deg
    simpa [q, evalBoolPM] using hq0
  rcases hsep with h1 | h2
  · have hle : ∀ x : Fin n → Bool, (evalBoolPM p x - τ) * paritySign x ≤ 0 := by
      intro x
      rcases paritySign_eq_one_or_neg_one x with hx | hx
      · rw [hx, mul_one]; linarith [(h1 x).1 hx]
      · rw [hx]; linarith [(h1 x).2 hx]
    rcases exists_paritySign_eq_neg_one hn with ⟨x0, hx0⟩
    have hstrict : (evalBoolPM p x0 - τ) * paritySign x0 < 0 := by
      rw [hx0]; linarith [(h1 x0).2 hx0]
    have hneg : ∑ x : Fin n → Bool, (evalBoolPM p x - τ) * paritySign x < 0 := by
      simpa using Finset.sum_lt_sum (fun x _ => hle x) ⟨x0, Finset.mem_univ x0, hstrict⟩
    linarith
  · have hge : ∀ x : Fin n → Bool, 0 ≤ (evalBoolPM p x - τ) * paritySign x := by
      intro x
      rcases paritySign_eq_one_or_neg_one x with hx | hx
      · rw [hx, mul_one]; linarith [(h2 x).2 hx]
      · rw [hx]; linarith [(h2 x).1 hx]
    rcases exists_paritySign_eq_one n with ⟨x0, hx0⟩
    have hstrict : 0 < (evalBoolPM p x0 - τ) * paritySign x0 := by
      rw [hx0, mul_one]; linarith [(h2 x0).2 hx0]
    have hpos : 0 < ∑ x : Fin n → Bool, (evalBoolPM p x - τ) * paritySign x := by
      simpa using Finset.sum_lt_sum (fun x _ => hge x) ⟨x0, Finset.mem_univ x0, hstrict⟩
    linarith

/-- Symbolic real/imaginary parts of the `k`-th complex quadratic iterate for polynomial inputs
`(reC, imC) : MvPolynomial (Fin n) ℝ`. -/
noncomputable def quadPolyPair {n : ℕ} (reC imC : MvPolynomial (Fin n) ℝ) :
    ℕ → MvPolynomial (Fin n) ℝ × MvPolynomial (Fin n) ℝ
  | 0 => (0, 0)
  | k + 1 =>
    let (zr, zi) := quadPolyPair reC imC k
    (zr ^ 2 - zi ^ 2 + reC, 2 * zr * zi + imC)

/-- Symbolic squared-norm polynomial `‖z_k(c(x))‖²` as an element of `MvPolynomial (Fin n) ℝ`. -/
noncomputable def quadNormSqPoly {n : ℕ} (reC imC : MvPolynomial (Fin n) ℝ) (k : ℕ) :
    MvPolynomial (Fin n) ℝ :=
  (quadPolyPair reC imC k).1 ^ 2 + (quadPolyPair reC imC k).2 ^ 2

theorem eval_quadPolyPair_eq_quadIter {n : ℕ} (reC imC : MvPolynomial (Fin n) ℝ)
    (v : Fin n → ℝ) (k : ℕ) :
    MvPolynomial.eval v (quadPolyPair reC imC k).1 =
        (quadIter ⟨MvPolynomial.eval v reC, MvPolynomial.eval v imC⟩ k).re ∧
      MvPolynomial.eval v (quadPolyPair reC imC k).2 =
        (quadIter ⟨MvPolynomial.eval v reC, MvPolynomial.eval v imC⟩ k).im := by
  induction k with
  | zero => simp [quadPolyPair]
  | succ k ih =>
    rcases ih with ⟨ihr, ihi⟩
    simp only [quadPolyPair, quadIter_succ]
    constructor
    · rw [map_add, map_sub, map_pow, map_pow, ihr, ihi]
      simp [Complex.add_re, sq, Complex.mul_re]
    · simp only [map_add, map_mul, map_ofNat, ihr, ihi, Complex.add_im, sq, Complex.mul_im]
      ring

theorem eval_quadNormSqPoly_eq_norm_sq {n : ℕ} (reC imC : MvPolynomial (Fin n) ℝ)
    (v : Fin n → ℝ) (k : ℕ) :
    MvPolynomial.eval v (quadNormSqPoly reC imC k) =
      ‖quadIter ⟨MvPolynomial.eval v reC, MvPolynomial.eval v imC⟩ k‖ ^ 2 := by
  unfold quadNormSqPoly
  have ⟨hr, hi⟩ := eval_quadPolyPair_eq_quadIter reC imC v k
  rw [Complex.sq_norm, Complex.normSq_apply, map_add, map_pow, map_pow, hr, hi, sq, sq]

/-- Exact total-degree growth bound: for affine complex inputs (`deg ≤ 1`), the real and imaginary
parts of `P_k` have total degree `≤ 2^(k-1)` for `k ≥ 1`, and `‖P_k‖²` has total degree `≤ 2^k`. -/
theorem quadPolyPair_totalDegree_le {n : ℕ} {reC imC : MvPolynomial (Fin n) ℝ}
    (hre : reC.totalDegree ≤ 1) (him : imC.totalDegree ≤ 1) :
    ∀ k : ℕ, 1 ≤ k →
      (quadPolyPair reC imC k).1.totalDegree ≤ 2 ^ (k - 1) ∧
        (quadPolyPair reC imC k).2.totalDegree ≤ 2 ^ (k - 1) := by
  intro k hk
  induction k with
  | zero => omega
  | succ k ih =>
    cases k with
    | zero =>
      simp only [quadPolyPair, pow_two, mul_zero, sub_self, zero_add, Nat.sub_self, pow_zero]
      exact ⟨hre, him⟩
    | succ m =>
      have ⟨ihr, ihi⟩ := ih (Nat.succ_pos m)
      simp only [quadPolyPair, Nat.add_sub_cancel] at ih ⊢
      have hpow_ge1 : 1 ≤ 2 ^ (m + 1) := Nat.one_le_pow _ _ (by decide)
      have hpow_eq : 2 * 2 ^ m = 2 ^ (m + 1) := by rw [pow_succ']
      have hsq_r : ((quadPolyPair reC imC (m + 1)).1 ^ 2).totalDegree ≤ 2 ^ (m + 1) := by
        calc
          ((quadPolyPair reC imC (m + 1)).1 ^ 2).totalDegree
              ≤ 2 * (quadPolyPair reC imC (m + 1)).1.totalDegree := MvPolynomial.totalDegree_pow _ _
          _ ≤ 2 * 2 ^ m := Nat.mul_le_mul_left 2 ihr
          _ = 2 ^ (m + 1) := hpow_eq
      have hsq_i : ((quadPolyPair reC imC (m + 1)).2 ^ 2).totalDegree ≤ 2 ^ (m + 1) := by
        calc
          ((quadPolyPair reC imC (m + 1)).2 ^ 2).totalDegree
              ≤ 2 * (quadPolyPair reC imC (m + 1)).2.totalDegree := MvPolynomial.totalDegree_pow _ _
          _ ≤ 2 * 2 ^ m := Nat.mul_le_mul_left 2 ihi
          _ = 2 ^ (m + 1) := hpow_eq
      have hcross : (2 * (quadPolyPair reC imC (m + 1)).1 *
          (quadPolyPair reC imC (m + 1)).2).totalDegree ≤ 2 ^ (m + 1) := by
        have h2 : ((2 : MvPolynomial (Fin n) ℝ) * (quadPolyPair reC imC (m + 1)).1).totalDegree ≤
            2 ^ m := by
          calc
            ((2 : MvPolynomial (Fin n) ℝ) * (quadPolyPair reC imC (m + 1)).1).totalDegree
                ≤ (2 : MvPolynomial (Fin n) ℝ).totalDegree +
                  (quadPolyPair reC imC (m + 1)).1.totalDegree := MvPolynomial.totalDegree_mul _ _
            _ ≤ 0 + 2 ^ m := by
                  have h2c : (2 : MvPolynomial (Fin n) ℝ).totalDegree = 0 := by
                    rw [← map_ofNat MvPolynomial.C 2, MvPolynomial.totalDegree_C]
                  rw [h2c]
                  exact Nat.add_le_add_left ihr 0
            _ = 2 ^ m := Nat.zero_add _
        calc
          (2 * (quadPolyPair reC imC (m + 1)).1 * (quadPolyPair reC imC (m + 1)).2).totalDegree
              ≤ (2 * (quadPolyPair reC imC (m + 1)).1).totalDegree +
                (quadPolyPair reC imC (m + 1)).2.totalDegree := MvPolynomial.totalDegree_mul _ _
          _ ≤ 2 ^ m + 2 ^ m := Nat.add_le_add h2 ihi
          _ = 2 ^ (m + 1) := by rw [← two_mul, hpow_eq]
      constructor
      · exact (MvPolynomial.totalDegree_add _ _).trans
          (max_le ((MvPolynomial.totalDegree_sub _ _).trans (max_le hsq_r hsq_i))
            (le_trans hre hpow_ge1))
      · exact (MvPolynomial.totalDegree_add _ _).trans
          (max_le hcross (le_trans him hpow_ge1))

/-- **Degree-`2^H` Bound for `‖P_H(c(x))‖²`:** Under any affine complex input embedding, the
squared norm after `H` squaring steps has total degree at most `2 ^ H`. -/
theorem quadNormSqPoly_totalDegree_le {n : ℕ} {reC imC : MvPolynomial (Fin n) ℝ}
    (hre : reC.totalDegree ≤ 1) (him : imC.totalDegree ≤ 1) (H : ℕ) :
    (quadNormSqPoly reC imC H).totalDegree ≤ 2 ^ H := by
  cases H with
  | zero =>
    simp [quadNormSqPoly, quadPolyPair]
  | succ k =>
    have ⟨hr, hi⟩ := quadPolyPair_totalDegree_le hre him (k + 1) (Nat.succ_pos k)
    simp only [Nat.add_sub_cancel] at hr hi
    have hpow_eq : 2 * 2 ^ k = 2 ^ (k + 1) := by rw [pow_succ']
    unfold quadNormSqPoly
    apply (MvPolynomial.totalDegree_add _ _).trans
    apply max_le
    · exact (MvPolynomial.totalDegree_pow _ _).trans
        ((Nat.mul_le_mul_left 2 hr).trans (le_of_eq hpow_eq))
    · exact (MvPolynomial.totalDegree_pow _ _).trans
        ((Nat.mul_le_mul_left 2 hi).trans (le_of_eq hpow_eq))

/-- Affine complex embedding `c(x) = (a₀ + ∑ a_j u_j) + i (b₀ + ∑ b_j u_j)` on `{-1, +1}^n`. -/
def affineComplexEmbed {n : ℕ} (a₀ b₀ : ℝ) (a b : Fin n → ℝ) (x : Fin n → Bool) : ℂ :=
  ⟨a₀ + ∑ j : Fin n, a j * boolSign (x j), b₀ + ∑ j : Fin n, b j * boolSign (x j)⟩

private noncomputable def affinePoly {n : ℕ} (c₀ : ℝ) (w : Fin n → ℝ) : MvPolynomial (Fin n) ℝ :=
  MvPolynomial.C c₀ + ∑ j : Fin n, MvPolynomial.C (w j) * MvPolynomial.X j

private theorem eval_affinePoly {n : ℕ} (c₀ : ℝ) (w : Fin n → ℝ) (x : Fin n → Bool) :
    evalBoolPM (affinePoly c₀ w) x = c₀ + ∑ j : Fin n, w j * boolSign (x j) := by
  simp [evalBoolPM, affinePoly]

private theorem totalDegree_affinePoly_le_one {n : ℕ} (c₀ : ℝ) (w : Fin n → ℝ) :
    (affinePoly c₀ w).totalDegree ≤ 1 := by
  unfold affinePoly
  apply (MvPolynomial.totalDegree_add _ _).trans
  rw [MvPolynomial.totalDegree_C]
  apply max_le (Nat.zero_le 1)
  apply (MvPolynomial.totalDegree_finsetSum _ _).trans
  apply Finset.sup_le
  intro j _
  calc
    (MvPolynomial.C (w j) * MvPolynomial.X j).totalDegree
        ≤ (MvPolynomial.C (w j)).totalDegree + (MvPolynomial.X j).totalDegree :=
          MvPolynomial.totalDegree_mul _ _
    _ ≤ 0 + 1 := by simp [MvPolynomial.totalDegree_C, MvPolynomial.totalDegree_X]
    _ = 1 := Nat.zero_add 1

/-- **Complex-Quadratic Parity Depth Wall (`2^H ≥ n`):** Any single escape-level squared-norm
threshold test `‖P_H(c(x))‖² ≤ R` (either orientation) on an `n`-input affine complex embedding
computing `n`-bit parity (`n ≥ 1`) requires `n ≤ 2 ^ H`. -/
theorem complex_quad_single_threshold_parity_depth_wall {n H : ℕ} (hn : 1 ≤ n)
    (a₀ b₀ : ℝ) (a b : Fin n → ℝ) (R : ℝ)
    (hsep :
      (∀ x : Fin n → Bool,
        (paritySign x = 1 → ‖quadIter (affineComplexEmbed a₀ b₀ a b x) H‖ ^ 2 ≤ R) ∧
        (paritySign x = -1 → R < ‖quadIter (affineComplexEmbed a₀ b₀ a b x) H‖ ^ 2)) ∨
      (∀ x : Fin n → Bool,
        (paritySign x = -1 → ‖quadIter (affineComplexEmbed a₀ b₀ a b x) H‖ ^ 2 ≤ R) ∧
        (paritySign x = 1 → R < ‖quadIter (affineComplexEmbed a₀ b₀ a b x) H‖ ^ 2))) :
    n ≤ 2 ^ H := by
  let reC := affinePoly a₀ a
  let imC := affinePoly b₀ b
  let Q := quadNormSqPoly reC imC H
  have hQ_eval : ∀ x : Fin n → Bool,
      evalBoolPM Q x = ‖quadIter (affineComplexEmbed a₀ b₀ a b x) H‖ ^ 2 := by
    intro x
    unfold evalBoolPM Q
    rw [eval_quadNormSqPoly_eq_norm_sq]
    have hre : MvPolynomial.eval (fun i => boolSign (x i)) reC =
        (affineComplexEmbed a₀ b₀ a b x).re := by
      simpa [evalBoolPM, affineComplexEmbed] using eval_affinePoly a₀ a x
    have him : MvPolynomial.eval (fun i => boolSign (x i)) imC =
        (affineComplexEmbed a₀ b₀ a b x).im := by
      simpa [evalBoolPM, affineComplexEmbed] using eval_affinePoly b₀ b x
    rw [hre, him]
  have hQ_sep :
      (∀ x : Fin n → Bool,
        (paritySign x = 1 → evalBoolPM Q x ≤ R) ∧
        (paritySign x = -1 → R < evalBoolPM Q x)) ∨
      (∀ x : Fin n → Bool,
        (paritySign x = -1 → evalBoolPM Q x ≤ R) ∧
        (paritySign x = 1 → R < evalBoolPM Q x)) := by
    simpa [hQ_eval] using hsep
  have hdeg_ge : n ≤ Q.totalDegree :=
    minsky_papert_parity_degree_wall hn Q R hQ_sep
  have hdeg_le : Q.totalDegree ≤ 2 ^ H :=
    quadNormSqPoly_totalDegree_le (totalDegree_affinePoly_le_one a₀ a)
      (totalDegree_affinePoly_le_one b₀ b) H
  exact le_trans hdeg_ge hdeg_le

/-- **Logarithmic Depth Wall (`H ≥ ⌈log₂ n⌉`):** Equivalent ceiling-logarithm statement of the
complex-quadratic single-threshold parity depth wall. -/
theorem complex_quad_parity_H_ge_clog2 {n H : ℕ} (hn : 1 ≤ n)
    (a₀ b₀ : ℝ) (a b : Fin n → ℝ) (R : ℝ)
    (hsep :
      (∀ x : Fin n → Bool,
        (paritySign x = 1 → ‖quadIter (affineComplexEmbed a₀ b₀ a b x) H‖ ^ 2 ≤ R) ∧
        (paritySign x = -1 → R < ‖quadIter (affineComplexEmbed a₀ b₀ a b x) H‖ ^ 2)) ∨
      (∀ x : Fin n → Bool,
        (paritySign x = -1 → ‖quadIter (affineComplexEmbed a₀ b₀ a b x) H‖ ^ 2 ≤ R) ∧
        (paritySign x = 1 → R < ‖quadIter (affineComplexEmbed a₀ b₀ a b x) H‖ ^ 2))) :
    Nat.clog 2 n ≤ H :=
  (Nat.clog_le_iff_le_pow (by decide)).2
    (complex_quad_single_threshold_parity_depth_wall hn a₀ b₀ a b R hsep)

/-- Concrete corollary: `3`-bit parity under any affine complex embedding requires `H ≥ 2`. -/
theorem complex_quad_parity3_requires_H_ge_2 {H : ℕ}
    (a₀ b₀ : ℝ) (a b : Fin 3 → ℝ) (R : ℝ)
    (hsep :
      (∀ x : Fin 3 → Bool,
        (paritySign x = 1 → ‖quadIter (affineComplexEmbed a₀ b₀ a b x) H‖ ^ 2 ≤ R) ∧
        (paritySign x = -1 → R < ‖quadIter (affineComplexEmbed a₀ b₀ a b x) H‖ ^ 2)) ∨
      (∀ x : Fin 3 → Bool,
        (paritySign x = -1 → ‖quadIter (affineComplexEmbed a₀ b₀ a b x) H‖ ^ 2 ≤ R) ∧
        (paritySign x = 1 → R < ‖quadIter (affineComplexEmbed a₀ b₀ a b x) H‖ ^ 2))) :
    2 ≤ H := by
  have h := complex_quad_parity_H_ge_clog2 (n := 3) (by decide) a₀ b₀ a b R hsep
  have hclog : Nat.clog 2 3 = 2 := by decide
  omega

end EscapeRadiusAndParityDepthWall

/-! ## Section 4 (Part III): Certified Continuous Noise-Ball Radius & Derivative Sensitivity -/

section PerturbationAndStabilityBall

/-- Exact inductive perturbation envelope `Δ₀ = 0`, `Δ_{k+1} = (2 M_k + Δ_k) Δ_k + δ`. -/
def perturbRadius (M : ℕ → ℝ) (δ : ℝ) : ℕ → ℝ
  | 0 => 0
  | k + 1 => (2 * M k + perturbRadius M δ k) * perturbRadius M δ k + δ

@[simp] theorem perturbRadius_zero (M : ℕ → ℝ) (δ : ℝ) : perturbRadius M δ 0 = 0 := rfl

@[simp] theorem perturbRadius_succ (M : ℕ → ℝ) (δ : ℝ) (k : ℕ) :
    perturbRadius M δ (k + 1) = (2 * M k + perturbRadius M δ k) * perturbRadius M δ k + δ := rfl

theorem perturbRadius_nonneg {M : ℕ → ℝ} (hM : ∀ k, 0 ≤ M k) {δ : ℝ} (hδ : 0 ≤ δ) :
    ∀ k : ℕ, 0 ≤ perturbRadius M δ k := by
  intro k
  induction k with
  | zero => simp
  | succ k ih =>
    simp only [perturbRadius_succ]
    have h1 : 0 ≤ 2 * M k + perturbRadius M δ k := by linarith [hM k]
    nlinarith

theorem perturbRadius_mono_delta {M : ℕ → ℝ} (hM : ∀ k, 0 ≤ M k) {δ₁ δ₂ : ℝ}
    (hδ₁ : 0 ≤ δ₁) (hle : δ₁ ≤ δ₂) :
    ∀ k : ℕ, perturbRadius M δ₁ k ≤ perturbRadius M δ₂ k := by
  intro k
  induction k with
  | zero => simp
  | succ k ih =>
    simp only [perturbRadius_succ]
    have hnn₁ := perturbRadius_nonneg hM hδ₁ k
    have hnn₂ := perturbRadius_nonneg hM (le_trans hδ₁ hle) k
    have hMk := hM k
    nlinarith

theorem perturbRadius_strictMono_delta {M : ℕ → ℝ} (hM : ∀ k, 0 ≤ M k) {δ₁ δ₂ : ℝ}
    (hδ₁ : 0 ≤ δ₁) (hlt : δ₁ < δ₂) :
    ∀ k : ℕ, 1 ≤ k → perturbRadius M δ₁ k < perturbRadius M δ₂ k := by
  intro k hk
  cases k with
  | zero => omega
  | succ m =>
    simp only [perturbRadius_succ]
    have hle := perturbRadius_mono_delta hM hδ₁ (le_of_lt hlt) m
    have hnn₁ := perturbRadius_nonneg hM hδ₁ m
    have hnn₂ := perturbRadius_nonneg hM (le_trans hδ₁ (le_of_lt hlt)) m
    have hMm := hM m
    nlinarith

/-- **Exact Inductive Perturbation Bound:** If `‖z_k(c₀)‖ ≤ M_k` for all `k` and `‖c - c₀‖ ≤ δ`,
then `‖z_k(c) - z_k(c₀)‖ ≤ perturbRadius M δ k` for every `k : ℕ`. -/
theorem quadIter_sub_norm_le_perturbRadius {c₀ c : ℂ} {M : ℕ → ℝ} {δ : ℝ}
    (hM : ∀ k, ‖quadIter c₀ k‖ ≤ M k) (hc : ‖c - c₀‖ ≤ δ) :
    ∀ k : ℕ, ‖quadIter c k - quadIter c₀ k‖ ≤ perturbRadius M δ k := by
  intro k
  induction k with
  | zero => simp
  | succ k ih =>
    have hdecomp :
        quadIter c (k + 1) - quadIter c₀ (k + 1) =
          (quadIter c k - quadIter c₀ k) *
            (2 * quadIter c₀ k + (quadIter c k - quadIter c₀ k)) + (c - c₀) := by
      simp only [quadIter_succ]
      ring
    have hsum :
        ‖2 * quadIter c₀ k + (quadIter c k - quadIter c₀ k)‖ ≤
          2 * M k + perturbRadius M δ k := by
      calc
        ‖2 * quadIter c₀ k + (quadIter c k - quadIter c₀ k)‖
            ≤ ‖2 * quadIter c₀ k‖ + ‖quadIter c k - quadIter c₀ k‖ := norm_add_le _ _
        _ = 2 * ‖quadIter c₀ k‖ + ‖quadIter c k - quadIter c₀ k‖ := by
              rw [norm_mul, Complex.norm_ofNat]
        _ ≤ 2 * M k + perturbRadius M δ k := by linarith [hM k]
    have hnn_d : 0 ≤ ‖quadIter c k - quadIter c₀ k‖ := norm_nonneg _
    have hnn_s : 0 ≤ 2 * M k + perturbRadius M δ k := by
      have hMk : 0 ≤ M k := le_trans (norm_nonneg _) (hM k)
      linarith [norm_nonneg (quadIter c k - quadIter c₀ k)]
    rw [hdecomp, perturbRadius_succ]
    calc
      ‖(quadIter c k - quadIter c₀ k) *
          (2 * quadIter c₀ k + (quadIter c k - quadIter c₀ k)) + (c - c₀)‖
          ≤ ‖(quadIter c k - quadIter c₀ k) *
              (2 * quadIter c₀ k + (quadIter c k - quadIter c₀ k))‖ + ‖c - c₀‖ :=
            norm_add_le _ _
      _ = ‖quadIter c k - quadIter c₀ k‖ *
            ‖2 * quadIter c₀ k + (quadIter c k - quadIter c₀ k)‖ + ‖c - c₀‖ := by
            rw [norm_mul]
      _ ≤ perturbRadius M δ k * (2 * M k + perturbRadius M δ k) + δ := by
            have hmul := mul_le_mul ih hsum (norm_nonneg _) (le_trans hnn_d ih)
            linarith
      _ = (2 * M k + perturbRadius M δ k) * perturbRadius M δ k + δ := by ring

/-- Exact complex derivative `P'_k(c)` of `c ↦ quadIter c k`. -/
def quadIterDeriv (c : ℂ) : ℕ → ℂ
  | 0 => 0
  | k + 1 => 2 * quadIter c k * quadIterDeriv c k + 1

/-- **Exact Derivative Sensitivity Recurrence:** `HasDerivAt (fun c => quadIter c k) P'_k(c) c`. -/
theorem hasDerivAt_quadIter (c : ℂ) :
    ∀ k : ℕ, HasDerivAt (fun w => quadIter w k) (quadIterDeriv c k) c := by
  intro k
  induction k with
  | zero =>
    simpa [quadIter, quadIterDeriv] using (hasDerivAt_const c (0 : ℂ))
  | succ k ih =>
    have hsq : HasDerivAt (fun w => (quadIter w k) ^ 2)
        (2 * quadIter c k * quadIterDeriv c k) c := by
      have h := ih.fun_pow 2
      simpa [Nat.add_sub_cancel, pow_one, mul_assoc] using h
    have hadd := hsq.fun_add (hasDerivAt_id c)
    simpa [quadIter_succ, quadIterDeriv, id_eq] using hadd

/-- Linearized derivative upper-bound recurrence `L₀ = 0`, `L_{k+1} = 2 M_k L_k + 1`. -/
def linearizedSensitivity (M : ℕ → ℝ) : ℕ → ℝ
  | 0 => 0
  | k + 1 => 2 * M k * linearizedSensitivity M k + 1

theorem quadIterDeriv_norm_le_linearized {c : ℂ} {M : ℕ → ℝ}
    (hM : ∀ k, ‖quadIter c k‖ ≤ M k) :
    ∀ k : ℕ, ‖quadIterDeriv c k‖ ≤ linearizedSensitivity M k := by
  intro k
  induction k with
  | zero => simp [quadIterDeriv, linearizedSensitivity]
  | succ k ih =>
    simp only [quadIterDeriv, linearizedSensitivity]
    have hMk : 0 ≤ M k := le_trans (norm_nonneg _) (hM k)
    calc
      ‖2 * quadIter c k * quadIterDeriv c k + 1‖
          ≤ ‖2 * quadIter c k * quadIterDeriv c k‖ + ‖(1 : ℂ)‖ := norm_add_le _ _
      _ = 2 * ‖quadIter c k‖ * ‖quadIterDeriv c k‖ + 1 := by
            rw [norm_mul, norm_mul, Complex.norm_ofNat, norm_one]
      _ ≤ 2 * M k * linearizedSensitivity M k + 1 := by
            have h1 : 2 * ‖quadIter c k‖ ≤ 2 * M k := by linarith [hM k]
            have hmul := mul_le_mul h1 ih (norm_nonneg _) (by linarith)
            linarith

/-- **Certified Closed-Ball Stability Theorem:** If every step `1 ≤ k ≤ H` maintains strict
clearance `Δ_k(δ) < |‖z_k(c₀)‖ - R|`, then `escapeTime H R` and `boundedThrough H R` are provably
constant on the entire closed Euclidean ball `‖c - c₀‖ ≤ δ`. -/
theorem escapeTime_const_on_closedBall_of_clearance {c₀ : ℂ} {H : ℕ} {R δ : ℝ}
    (hclear : ∀ k : ℕ, 1 ≤ k → k ≤ H →
      perturbRadius (fun j => ‖quadIter c₀ j‖) δ k < |‖quadIter c₀ k‖ - R|)
    {c : ℂ} (hc : ‖c - c₀‖ ≤ δ) :
    escapeTime H R c = escapeTime H R c₀ ∧
      (boundedThrough H R c ↔ boundedThrough H R c₀) := by
  have hstep : ∀ k : ℕ, 1 ≤ k → k ≤ H → (‖quadIter c k‖ ≤ R ↔ ‖quadIter c₀ k‖ ≤ R) := by
    intro k hk1 hkH
    have hdiff := quadIter_sub_norm_le_perturbRadius (M := fun j => ‖quadIter c₀ j‖)
      (fun _ => le_rfl) hc k
    have hcl := hclear k hk1 hkH
    have habs : |‖quadIter c k‖ - ‖quadIter c₀ k‖| ≤ ‖quadIter c k - quadIter c₀ k‖ :=
      abs_norm_sub_norm_le _ _
    have hlt : |‖quadIter c k‖ - ‖quadIter c₀ k‖| < |‖quadIter c₀ k‖ - R| :=
      lt_of_le_of_lt (le_trans habs hdiff) hcl
    rcases le_or_gt ‖quadIter c₀ k‖ R with hle | hgt
    · rw [abs_of_nonpos (sub_nonpos.mpr hle)] at hlt
      have h1 : ‖quadIter c k‖ - ‖quadIter c₀ k‖ < -(‖quadIter c₀ k‖ - R) :=
        (abs_lt.mp hlt).2
      constructor
      · intro _; exact hle
      · intro _; linarith
    · rw [abs_of_pos (sub_pos.mpr hgt)] at hlt
      have h1 : -(‖quadIter c₀ k‖ - R) < ‖quadIter c k‖ - ‖quadIter c₀ k‖ :=
        (abs_lt.mp hlt).1
      constructor
      · intro hcle; linarith
      · intro hc0le; linarith
  have hesc := escapeTime_eq_of_stepwise_iff hstep
  refine ⟨hesc, ?_⟩
  rw [← escapeTime_eq_succ_iff_boundedThrough, ← escapeTime_eq_succ_iff_boundedThrough, hesc]

/-- **Certified Open-Ball Stability Theorem:** Under non-strict clearance
`Δ_k(δ) ≤ |‖z_k(c₀)‖ - R|` for `1 ≤ k ≤ H`, `escapeTime H R` and `boundedThrough H R` are provably
constant on the entire open Euclidean ball `‖c - c₀‖ < δ`. -/
theorem escapeTime_const_on_openBall_of_clearance {c₀ : ℂ} {H : ℕ} {R δ : ℝ}
    (hclear : ∀ k : ℕ, 1 ≤ k → k ≤ H →
      perturbRadius (fun j => ‖quadIter c₀ j‖) δ k ≤ |‖quadIter c₀ k‖ - R|)
    {c : ℂ} (hc : ‖c - c₀‖ < δ) :
    escapeTime H R c = escapeTime H R c₀ ∧
      (boundedThrough H R c ↔ boundedThrough H R c₀) := by
  apply escapeTime_const_on_closedBall_of_clearance (δ := ‖c - c₀‖) _ le_rfl
  intro k hk1 hkH
  have hlt := perturbRadius_strictMono_delta (M := fun j => ‖quadIter c₀ j‖)
    (fun _ => norm_nonneg _) (norm_nonneg _) hc k hk1
  exact lt_of_lt_of_le hlt (hclear k hk1 hkH)

/-- **Zero-Margin Discontinuity Witness (`H = 1`):** At `c₀ = R > 0` (zero clearance at step 1),
every open ball `B(c₀, ε)` contains both a bounded point and an escaping point. -/
theorem zero_margin_boundary_discontinuity {R : ℝ} (hR : 0 < R) :
    ∀ ε : ℝ, 0 < ε →
      ∃ c_in c_out : ℂ,
        ‖c_in - (R : ℂ)‖ < ε ∧ ‖c_out - (R : ℂ)‖ < ε ∧
          boundedThrough 1 R c_in ∧ ¬ boundedThrough 1 R c_out := by
  intro ε hε
  let η := min (ε / 2) (R / 2)
  have hη_pos : 0 < η := lt_min (by linarith) (by linarith)
  have hη_lt_ε : η < ε := lt_of_le_of_lt (min_le_left _ _) (by linarith)
  have hη_lt_R : η < R := lt_of_le_of_lt (min_le_right _ _) (by linarith)
  refine ⟨((R - η : ℝ) : ℂ), ((R + η : ℝ) : ℂ), ?_, ?_, ?_, ?_⟩
  · have hsub : ((R - η : ℝ) : ℂ) - (R : ℂ) = ((-η : ℝ) : ℂ) := by push_cast; ring
    rw [hsub, Complex.norm_real, Real.norm_eq_abs, abs_neg, abs_of_pos hη_pos]
    exact hη_lt_ε
  · have hsub : ((R + η : ℝ) : ℂ) - (R : ℂ) = ((η : ℝ) : ℂ) := by push_cast; ring
    rw [hsub, Complex.norm_real, Real.norm_eq_abs, abs_of_pos hη_pos]
    exact hη_lt_ε
  · intro k hk1 hk2
    have hk : k = 1 := by omega
    subst hk
    rw [quadIter_one, Complex.norm_real, Real.norm_eq_abs, abs_of_pos (by linarith)]
    linarith
  · intro hb
    have h1 := hb 1 le_rfl le_rfl
    rw [quadIter_one, Complex.norm_real, Real.norm_eq_abs, abs_of_pos (by linarith)] at h1
    linarith

/-- **Zero-Margin Discontinuity Witness (`H = 2`, `R = 2`, `c₀ = 1`):** At `c₀ = 1` where
`z₁ = 1` (strictly inside) and `z₂ = 2 = R` (zero clearance), every open ball `B(1, ε)` contains
both a step-2-bounded point and a step-2-escaping point. -/
theorem zero_margin_H2_boundary_discontinuity :
    ∀ ε : ℝ, 0 < ε →
      ∃ c_in c_out : ℂ,
        ‖c_in - (1 : ℂ)‖ < ε ∧ ‖c_out - (1 : ℂ)‖ < ε ∧
          boundedThrough 2 2 c_in ∧ ¬ boundedThrough 2 2 c_out := by
  intro ε hε
  let η := min (ε / 2) ((1 : ℝ) / 2)
  have hη_pos : 0 < η := lt_min (by linarith) (by norm_num)
  have hη_lt_ε : η < ε := lt_of_le_of_lt (min_le_left _ _) (by linarith)
  have hη_le_half : η ≤ (1 : ℝ) / 2 := min_le_right _ _
  refine ⟨((1 - η : ℝ) : ℂ), ((1 + η : ℝ) : ℂ), ?_, ?_, ?_, ?_⟩
  · have hsub : ((1 - η : ℝ) : ℂ) - (1 : ℂ) = ((-η : ℝ) : ℂ) := by push_cast; ring
    rw [hsub, Complex.norm_real, Real.norm_eq_abs, abs_neg, abs_of_pos hη_pos]
    exact hη_lt_ε
  · have hsub : ((1 + η : ℝ) : ℂ) - (1 : ℂ) = ((η : ℝ) : ℂ) := by push_cast; ring
    rw [hsub, Complex.norm_real, Real.norm_eq_abs, abs_of_pos hη_pos]
    exact hη_lt_ε
  · intro k hk1 hk2
    have hk : k = 1 ∨ k = 2 := by omega
    rcases hk with rfl | rfl
    · rw [quadIter_one, Complex.norm_real, Real.norm_eq_abs, abs_of_pos (by linarith)]
      linarith
    · rw [quadIter_two]
      have hcast : (((1 - η : ℝ) : ℂ) * (((1 - η : ℝ) : ℂ) + 1)) =
          (((1 - η) * (2 - η) : ℝ) : ℂ) := by push_cast; ring
      rw [hcast, Complex.norm_real, Real.norm_eq_abs, abs_of_pos (by nlinarith)]
      nlinarith
  · intro hb
    have h2 := hb 2 (by decide) le_rfl
    rw [quadIter_two] at h2
    have hcast : (((1 + η : ℝ) : ℂ) * (((1 + η : ℝ) : ℂ) + 1)) =
        (((1 + η) * (2 + η) : ℝ) : ℂ) := by push_cast; ring
    rw [hcast, Complex.norm_real, Real.norm_eq_abs, abs_of_pos (by nlinarith)] at h2
    nlinarith

end PerturbationAndStabilityBall

/-! ## Section 5 (Part IV): Finite-Precision & Exact `Q16.16` Rounding Soundness + Explicit Flip Witness -/

section FinitePrecisionAndQ16Rounding

/-- **Unified Finite-Precision Trajectory Envelope:** Any rounded iteration `zhat` starting at
`zhat 0 = 0` with input error `‖c_hat - c‖ ≤ δ` and per-step complex rounding error
`‖zhat (k + 1) - ((zhat k)² + c_hat)‖ ≤ ε` tracks the exact orbit within
`perturbRadius M (δ + ε) k`. -/
theorem finite_precision_complex_quad_error_bound {c c_hat : ℂ} {zhat : ℕ → ℂ} {M : ℕ → ℝ}
    {δ ε : ℝ} (hz0 : zhat 0 = 0) (hM : ∀ k, ‖quadIter c k‖ ≤ M k)
    (hc : ‖c_hat - c‖ ≤ δ)
    (hstep : ∀ k, ‖zhat (k + 1) - ((zhat k) ^ 2 + c_hat)‖ ≤ ε) :
    ∀ k : ℕ, ‖zhat k - quadIter c k‖ ≤ perturbRadius M (δ + ε) k := by
  intro k
  induction k with
  | zero => simp [hz0]
  | succ k ih =>
    have hdecomp :
        zhat (k + 1) - quadIter c (k + 1) =
          (zhat (k + 1) - ((zhat k) ^ 2 + c_hat)) +
          (zhat k - quadIter c k) * (2 * quadIter c k + (zhat k - quadIter c k)) +
          (c_hat - c) := by
      simp only [quadIter_succ]
      ring
    have hsum :
        ‖2 * quadIter c k + (zhat k - quadIter c k)‖ ≤
          2 * M k + perturbRadius M (δ + ε) k := by
      calc
        ‖2 * quadIter c k + (zhat k - quadIter c k)‖
            ≤ ‖2 * quadIter c k‖ + ‖zhat k - quadIter c k‖ := norm_add_le _ _
        _ = 2 * ‖quadIter c k‖ + ‖zhat k - quadIter c k‖ := by
              rw [norm_mul, Complex.norm_ofNat]
        _ ≤ 2 * M k + perturbRadius M (δ + ε) k := by linarith [hM k]
    have hnn_d : 0 ≤ ‖zhat k - quadIter c k‖ := norm_nonneg _
    have htri := norm_add_le
      (zhat (k + 1) - ((zhat k) ^ 2 + c_hat))
      ((zhat k - quadIter c k) * (2 * quadIter c k + (zhat k - quadIter c k)))
    rw [hdecomp, perturbRadius_succ]
    calc
      ‖(zhat (k + 1) - ((zhat k) ^ 2 + c_hat)) +
          (zhat k - quadIter c k) * (2 * quadIter c k + (zhat k - quadIter c k)) +
          (c_hat - c)‖
          ≤ ‖(zhat (k + 1) - ((zhat k) ^ 2 + c_hat)) +
              (zhat k - quadIter c k) * (2 * quadIter c k + (zhat k - quadIter c k))‖ +
            ‖c_hat - c‖ := norm_add_le _ _
      _ ≤ ‖zhat (k + 1) - ((zhat k) ^ 2 + c_hat)‖ +
            ‖(zhat k - quadIter c k) * (2 * quadIter c k + (zhat k - quadIter c k))‖ +
            ‖c_hat - c‖ := by linarith
      _ = ‖zhat (k + 1) - ((zhat k) ^ 2 + c_hat)‖ +
            ‖zhat k - quadIter c k‖ * ‖2 * quadIter c k + (zhat k - quadIter c k)‖ +
            ‖c_hat - c‖ := by rw [norm_mul]
      _ ≤ ε + perturbRadius M (δ + ε) k * (2 * M k + perturbRadius M (δ + ε) k) + δ := by
            have hmul := mul_le_mul ih hsum (norm_nonneg _) (le_trans hnn_d ih)
            linarith [hstep k]
      _ = (2 * M k + perturbRadius M (δ + ε) k) * perturbRadius M (δ + ε) k + (δ + ε) := by ring

/-- **Finite-Precision Escape-Decision Soundness:** Whenever every step `1 ≤ k ≤ H` has orbit
clearance strictly exceeding `perturbRadius M (δ + ε) k`, the finite-precision boundedness test
`∀ k ∈ [1, H], ‖zhat k‖ ≤ R` agrees bit-for-bit with exact `boundedThrough H R c`. -/
theorem finite_precision_complex_quad_sound_of_clearance {c c_hat : ℂ} {zhat : ℕ → ℂ} {M : ℕ → ℝ}
    {H : ℕ} {R δ ε : ℝ} (hz0 : zhat 0 = 0) (hM : ∀ k, ‖quadIter c k‖ ≤ M k)
    (hc : ‖c_hat - c‖ ≤ δ)
    (hstep : ∀ k, ‖zhat (k + 1) - ((zhat k) ^ 2 + c_hat)‖ ≤ ε)
    (hclear : ∀ k : ℕ, 1 ≤ k → k ≤ H →
      perturbRadius M (δ + ε) k < |‖quadIter c k‖ - R|) :
    (∀ k : ℕ, 1 ≤ k → k ≤ H → ‖zhat k‖ ≤ R) ↔ boundedThrough H R c := by
  have herr := finite_precision_complex_quad_error_bound hz0 hM hc hstep
  have hiff : ∀ k : ℕ, 1 ≤ k → k ≤ H → (‖zhat k‖ ≤ R ↔ ‖quadIter c k‖ ≤ R) := by
    intro k hk1 hkH
    have habs : |‖zhat k‖ - ‖quadIter c k‖| ≤ ‖zhat k - quadIter c k‖ :=
      abs_norm_sub_norm_le _ _
    have hlt : |‖zhat k‖ - ‖quadIter c k‖| < |‖quadIter c k‖ - R| :=
      lt_of_le_of_lt (le_trans habs (herr k)) (hclear k hk1 hkH)
    rcases le_or_gt ‖quadIter c k‖ R with hle | hgt
    · rw [abs_of_nonpos (sub_nonpos.mpr hle)] at hlt
      have h1 := (abs_lt.mp hlt).2
      exact ⟨fun _ => hle, fun _ => by linarith⟩
    · rw [abs_of_pos (sub_pos.mpr hgt)] at hlt
      have h1 := (abs_lt.mp hlt).1
      exact ⟨fun hzle => by linarith, fun hzcle => by linarith⟩
  constructor
  · intro hb k hk1 hkH
    exact (hiff k hk1 hkH).1 (hb k hk1 hkH)
  · intro hb k hk1 hkH
    exact (hiff k hk1 hkH).2 (hb k hk1 hkH)

/-! ### Exact `Q16.16` Fixed-Point (`Int.ediv · 65536` / EVM `SAR`) Model -/

/-- `Q16.16` fixed-point scale `2¹⁶ = 65536`. -/
def q16Scale : ℤ := 65536

/-- Real interpretation of a `Q16.16` integer `x ↦ x / 65536`. -/
noncomputable def q16ToReal (x : ℤ) : ℝ := (x : ℝ) / 65536

/-- Complex interpretation of a `Q16.16` pair `(x, y) ↦ (x / 65536) + i (y / 65536)`. -/
noncomputable def q16ComplexToC (z : ℤ × ℤ) : ℂ := ⟨q16ToReal z.1, q16ToReal z.2⟩

/-- `Q16.16` fixed-point multiplication using floor division `Int.ediv · 65536` (EVM `SAR` 16). -/
def q16Mul (a b : ℤ) : ℤ := Int.ediv (a * b) 65536

/-- Unfused `Q16.16` complex quadratic step `(mul zx zx - mul zy zy + cx, mul (2*zx) zy + cy)`. -/
def q16Step (c z : ℤ × ℤ) : ℤ × ℤ :=
  (q16Mul z.1 z.1 - q16Mul z.2 z.2 + c.1, q16Mul (2 * z.1) z.2 + c.2)

/-- Iterated unfused `Q16.16` complex quadratic map starting at `(0, 0)`. -/
def q16Iter (c : ℤ × ℤ) : ℕ → ℤ × ℤ
  | 0 => (0, 0)
  | k + 1 => q16Step c (q16Iter c k)

/-- Fused `Q16.16` complex quadratic step `((zx² - zy²) / 65536 + cx, (2 zx zy) / 65536 + cy)`. -/
def q16StepFused (c z : ℤ × ℤ) : ℤ × ℤ :=
  (Int.ediv (z.1 * z.1 - z.2 * z.2) 65536 + c.1, Int.ediv (2 * z.1 * z.2) 65536 + c.2)

/-- Iterated fused `Q16.16` complex quadratic map starting at `(0, 0)`. -/
def q16IterFused (c : ℤ × ℤ) : ℕ → ℤ × ℤ
  | 0 => (0, 0)
  | k + 1 => q16StepFused c (q16IterFused c k)

/-- `Q16.16` squared-norm evaluator `q16Mul zx zx + q16Mul zy zy`. -/
def q16NormSq (z : ℤ × ℤ) : ℤ :=
  q16Mul z.1 z.1 + q16Mul z.2 z.2

/-- Standard `R = 2` (`R² = 4`) bailout limit in `Q16.16`: `4 * 65536 = 262144`. -/
def q16EscapeLimit : ℤ := 262144

/-- `Q16.16` boundedness predicate through horizon `H` against squared-norm limit `limit`. -/
def q16BoundedThrough (H : ℕ) (limit : ℤ) (c : ℤ × ℤ) : Prop :=
  ∀ k : ℕ, 1 ≤ k → k ≤ H → q16NormSq (q16Iter c k) ≤ limit

/-- Exact one-sided truncation error bounds for `Int.ediv n 65536`. -/
theorem int_ediv_65536_error_bounds (n : ℤ) :
    0 ≤ (n : ℝ) / (65536 : ℝ) ^ 2 - q16ToReal (Int.ediv n 65536) ∧
      (n : ℝ) / (65536 : ℝ) ^ 2 - q16ToReal (Int.ediv n 65536) ≤ (65535 : ℝ) / (65536 : ℝ) ^ 2 := by
  have hmod_nn : 0 ≤ Int.emod n 65536 := Int.emod_nonneg n (by decide)
  have hmod_lt : Int.emod n 65536 < 65536 := Int.emod_lt_of_pos n (by decide)
  have hmod_le : Int.emod n 65536 ≤ 65535 := by omega
  have heq : 65536 * Int.ediv n 65536 + Int.emod n 65536 = n := by
    change 65536 * (n / 65536) + n % 65536 = n
    omega
  have hreal : (n : ℝ) = 65536 * (Int.ediv n 65536 : ℝ) + (Int.emod n 65536 : ℝ) := by
    exact_mod_cast heq.symm
  have hdiff :
      (n : ℝ) / (65536 : ℝ) ^ 2 - q16ToReal (Int.ediv n 65536) =
        (Int.emod n 65536 : ℝ) / (65536 : ℝ) ^ 2 := by
    unfold q16ToReal
    rw [hreal]
    ring
  rw [hdiff]
  have hmod_nn_r : (0 : ℝ) ≤ (Int.emod n 65536 : ℝ) := by exact_mod_cast hmod_nn
  have hmod_le_r : (Int.emod n 65536 : ℝ) ≤ 65535 := by exact_mod_cast hmod_le
  constructor
  · positivity
  · exact div_le_div_of_nonneg_right hmod_le_r (by positivity)

/-- **Exact One-Sided `Q16.16` Multiplication Truncation Error:**
`q16Mul a b` always rounds down by an amount in `[0, 65535 / 65536²]`. -/
theorem q16_mul_trunc_error_bounds (a b : ℤ) :
    0 ≤ q16ToReal a * q16ToReal b - q16ToReal (q16Mul a b) ∧
      q16ToReal a * q16ToReal b - q16ToReal (q16Mul a b) ≤ (65535 : ℝ) / (65536 : ℝ) ^ 2 := by
  have h := int_ediv_65536_error_bounds (a * b)
  have hmul : q16ToReal a * q16ToReal b = ((a * b : ℤ) : ℝ) / (65536 : ℝ) ^ 2 := by
    unfold q16ToReal
    push_cast
    ring
  simpa [q16Mul, hmul] using h

/-- Absolute-value `Q16.16` multiplication truncation error bound. -/
theorem q16_mul_trunc_error_le (a b : ℤ) :
    |q16ToReal (q16Mul a b) - q16ToReal a * q16ToReal b| ≤ (65535 : ℝ) / (65536 : ℝ) ^ 2 := by
  have ⟨h0, h1⟩ := q16_mul_trunc_error_bounds a b
  rw [abs_sub_comm, abs_of_nonneg h0]
  exact h1

/-- Exact one-sided `Q16.16` squared-norm truncation error bounds. -/
theorem q16_normSq_trunc_error_bounds (z : ℤ × ℤ) :
    0 ≤ ‖q16ComplexToC z‖ ^ 2 - q16ToReal (q16NormSq z) ∧
      ‖q16ComplexToC z‖ ^ 2 - q16ToReal (q16NormSq z) ≤ 2 * (65535 : ℝ) / (65536 : ℝ) ^ 2 := by
  have hx := q16_mul_trunc_error_bounds z.1 z.1
  have hy := q16_mul_trunc_error_bounds z.2 z.2
  have hnorm : ‖q16ComplexToC z‖ ^ 2 =
      q16ToReal z.1 * q16ToReal z.1 + q16ToReal z.2 * q16ToReal z.2 := by
    rw [Complex.sq_norm, Complex.normSq_apply]
    rfl
  have hq : q16ToReal (q16NormSq z) =
      q16ToReal (q16Mul z.1 z.1) + q16ToReal (q16Mul z.2 z.2) := by
    unfold q16ToReal q16NormSq
    push_cast
    ring
  rw [hnorm, hq]
  constructor <;> linarith

/-- **Exact Per-Step `Q16.16` Complex-Quadratic Truncation Error Bound:**
Because both `q16Mul z.1 z.1` and `q16Mul z.2 z.2` round downward into `[0, 65535/65536²]`, their
difference has real-part error `≤ 65535/65536²` (tighter by a factor of 2 than naive triangle
addition), yielding total Euclidean complex error `≤ √2 · 65535 / 65536²`. -/
theorem q16_complex_quad_step_error_le (c z : ℤ × ℤ) :
    ‖q16ComplexToC (q16Step c z) - ((q16ComplexToC z) ^ 2 + q16ComplexToC c)‖ ≤
      Real.sqrt 2 * ((65535 : ℝ) / (65536 : ℝ) ^ 2) := by
  let u : ℝ := (65535 : ℝ) / (65536 : ℝ) ^ 2
  have hu_nn : 0 ≤ u := by positivity
  have hxx := q16_mul_trunc_error_bounds z.1 z.1
  have hyy := q16_mul_trunc_error_bounds z.2 z.2
  have hxy := q16_mul_trunc_error_bounds (2 * z.1) z.2
  have hre_eq :
      (q16ComplexToC (q16Step c z) - ((q16ComplexToC z) ^ 2 + q16ComplexToC c)).re =
        (q16ToReal (q16Mul z.1 z.1) - q16ToReal z.1 * q16ToReal z.1) -
        (q16ToReal (q16Mul z.2 z.2) - q16ToReal z.2 * q16ToReal z.2) := by
    simp only [q16ComplexToC, q16Step, Complex.sub_re, Complex.add_re, sq, Complex.mul_re]
    unfold q16ToReal
    push_cast
    ring
  have him_eq :
      (q16ComplexToC (q16Step c z) - ((q16ComplexToC z) ^ 2 + q16ComplexToC c)).im =
        q16ToReal (q16Mul (2 * z.1) z.2) - q16ToReal (2 * z.1) * q16ToReal z.2 := by
    simp only [q16ComplexToC, q16Step, Complex.sub_im, Complex.add_im, sq, Complex.mul_im]
    unfold q16ToReal
    push_cast
    ring
  have hre_abs : |(q16ComplexToC (q16Step c z) - ((q16ComplexToC z) ^ 2 + q16ComplexToC c)).re| ≤ u := by
    rw [hre_eq, abs_le]
    dsimp only [u]
    constructor <;> linarith
  have him_abs : |(q16ComplexToC (q16Step c z) - ((q16ComplexToC z) ^ 2 + q16ComplexToC c)).im| ≤ u := by
    rw [him_eq, abs_le]
    dsimp only [u]
    constructor <;> linarith
  have hsq_le :
      ‖q16ComplexToC (q16Step c z) - ((q16ComplexToC z) ^ 2 + q16ComplexToC c)‖ ^ 2 ≤
        (Real.sqrt 2 * u) ^ 2 := by
    rw [Complex.sq_norm, Complex.normSq_apply]
    have hre_sq : (q16ComplexToC (q16Step c z) - ((q16ComplexToC z) ^ 2 + q16ComplexToC c)).re ^ 2 ≤ u ^ 2 := by
      rw [← sq_abs]
      exact pow_le_pow_left₀ (abs_nonneg _) hre_abs 2
    have him_sq : (q16ComplexToC (q16Step c z) - ((q16ComplexToC z) ^ 2 + q16ComplexToC c)).im ^ 2 ≤ u ^ 2 := by
      rw [← sq_abs]
      exact pow_le_pow_left₀ (abs_nonneg _) him_abs 2
    have hsqrt2 : (Real.sqrt 2 * u) ^ 2 = 2 * u ^ 2 := by
      rw [mul_pow, Real.sq_sqrt (by norm_num)]
    rw [hsqrt2]
    nlinarith
  have hrhs_nn : 0 ≤ Real.sqrt 2 * u := by positivity
  have hfin : ‖q16ComplexToC (q16Step c z) - ((q16ComplexToC z) ^ 2 + q16ComplexToC c)‖ ≤
      Real.sqrt 2 * u := by
    nlinarith [norm_nonneg (q16ComplexToC (q16Step c z) - ((q16ComplexToC z) ^ 2 + q16ComplexToC c))]
  exact hfin

/-- Exact `Q16.16` per-step rounding constant `ε_Q16 = √2 · 65535 / 65536²`. -/
noncomputable def q16StepEps : ℝ := Real.sqrt 2 * ((65535 : ℝ) / (65536 : ℝ) ^ 2)

/-- Multi-step `Q16.16` trajectory error envelope relative to exact `ℂ` iteration. -/
theorem q16_iter_error_le {c : ℤ × ℤ} {M : ℕ → ℝ}
    (hM : ∀ k, ‖quadIter (q16ComplexToC c) k‖ ≤ M k) :
    ∀ k : ℕ, ‖q16ComplexToC (q16Iter c k) - quadIter (q16ComplexToC c) k‖ ≤
      perturbRadius M q16StepEps k := by
  have h := finite_precision_complex_quad_error_bound
    (c := q16ComplexToC c) (c_hat := q16ComplexToC c)
    (zhat := fun k => q16ComplexToC (q16Iter c k))
    (M := M) (δ := 0) (ε := q16StepEps)
    (by apply Complex.ext <;> simp [q16Iter, q16ComplexToC, q16ToReal])
    hM (by simp)
    (fun k => q16_complex_quad_step_error_le c (q16Iter c k))
  simpa using h

/-- **End-to-End `Q16.16` Escape-Decision Soundness:** Accounts for BOTH accumulated trajectory
truncation error `Δ_k` AND `q16NormSq` readout truncation `2 · 65535 / 65536²`. Whenever every
bounded step clears `(‖z_k‖ + Δ_k)² ≤ limit/65536` and every escaped step clears
`limit/65536 + 2·65535/65536² < (‖z_k‖ - Δ_k)²` (with `Δ_k ≤ ‖z_k‖`), the integer `Q16.16` escape
predicate agrees identically with exact `ℂ` boundedness at radius `√(limit / 65536)`. -/
theorem q16_escape_decision_sound_of_clearance {c : ℤ × ℤ} {M : ℕ → ℝ} {H : ℕ} {limit : ℤ}
    (hlim : 0 ≤ limit)
    (hM : ∀ k, ‖quadIter (q16ComplexToC c) k‖ ≤ M k)
    (hclear : ∀ k : ℕ, 1 ≤ k → k ≤ H →
      (‖quadIter (q16ComplexToC c) k‖ ≤ Real.sqrt (q16ToReal limit) →
        (‖quadIter (q16ComplexToC c) k‖ + perturbRadius M q16StepEps k) ^ 2 ≤ q16ToReal limit) ∧
      (Real.sqrt (q16ToReal limit) < ‖quadIter (q16ComplexToC c) k‖ →
        perturbRadius M q16StepEps k ≤ ‖quadIter (q16ComplexToC c) k‖ ∧
        q16ToReal limit + 2 * (65535 : ℝ) / (65536 : ℝ) ^ 2 <
          (‖quadIter (q16ComplexToC c) k‖ - perturbRadius M q16StepEps k) ^ 2)) :
    q16BoundedThrough H limit c ↔
      boundedThrough H (Real.sqrt (q16ToReal limit)) (q16ComplexToC c) := by
  have herr := q16_iter_error_le hM
  have hlim_r : 0 ≤ q16ToReal limit := by
    unfold q16ToReal
    have : (0 : ℝ) ≤ (limit : ℝ) := by exact_mod_cast hlim
    positivity
  have hiff : ∀ k : ℕ, 1 ≤ k → k ≤ H →
      (q16NormSq (q16Iter c k) ≤ limit ↔
        ‖quadIter (q16ComplexToC c) k‖ ≤ Real.sqrt (q16ToReal limit)) := by
    intro k hk1 hkH
    have ⟨hbd, hesc⟩ := hclear k hk1 hkH
    have hns := q16_normSq_trunc_error_bounds (q16Iter c k)
    have hdiff := herr k
    have habs : |‖q16ComplexToC (q16Iter c k)‖ - ‖quadIter (q16ComplexToC c) k‖| ≤
        ‖q16ComplexToC (q16Iter c k) - quadIter (q16ComplexToC c) k‖ :=
      abs_norm_sub_norm_le _ _
    have hq_le_iff : q16NormSq (q16Iter c k) ≤ limit ↔
        q16ToReal (q16NormSq (q16Iter c k)) ≤ q16ToReal limit := by
      unfold q16ToReal
      constructor
      · intro h
        exact div_le_div_of_nonneg_right (by exact_mod_cast h) (by norm_num)
      · intro h
        have h' : (q16NormSq (q16Iter c k) : ℝ) ≤ (limit : ℝ) := by linarith
        exact_mod_cast h'
    rw [hq_le_iff]
    rcases le_or_gt ‖quadIter (q16ComplexToC c) k‖ (Real.sqrt (q16ToReal limit)) with hle | hgt
    · constructor
      · intro _; exact hle
      · intro _
        have hup : ‖q16ComplexToC (q16Iter c k)‖ ≤
            ‖quadIter (q16ComplexToC c) k‖ + perturbRadius M q16StepEps k := by
          have h1 := (abs_le.mp (le_trans habs hdiff)).2
          linarith
        have hsq : ‖q16ComplexToC (q16Iter c k)‖ ^ 2 ≤
            (‖quadIter (q16ComplexToC c) k‖ + perturbRadius M q16StepEps k) ^ 2 :=
          pow_le_pow_left₀ (norm_nonneg _) hup 2
        linarith [hns.1, hbd hle]
    · constructor
      · intro hqle
        have ⟨hsub_nn, hgt_sq⟩ := hesc hgt
        have hlo : ‖quadIter (q16ComplexToC c) k‖ - perturbRadius M q16StepEps k ≤
            ‖q16ComplexToC (q16Iter c k)‖ := by
          have h1 := (abs_le.mp (le_trans habs hdiff)).1
          linarith
        have hsq : (‖quadIter (q16ComplexToC c) k‖ - perturbRadius M q16StepEps k) ^ 2 ≤
            ‖q16ComplexToC (q16Iter c k)‖ ^ 2 :=
          pow_le_pow_left₀ (by linarith) hlo 2
        linarith [hns.2]
      · intro hle; linarith
  constructor
  · intro hb k hk1 hkH
    exact (hiff k hk1 hkH).1 (hb k hk1 hkH)
  · intro hb k hk1 hkH
    exact (hiff k hk1 hkH).2 (hb k hk1 hkH)

/-- **Explicit `Q16.16` Rounding-Flip Counterexample Witness:**
At the exact `Q16.16` lattice point `c = (65536, 1)` (representing `1 + 2⁻¹⁶ i`, zero input
quantization error) with bailout `R = 2` (`q16EscapeLimit = 262144`) and horizon `H = 2`:
1. Exact `ℚ[i]/ℂ` iteration **strictly escapes at step 2** (`‖z₂‖² = 4 + 5·2⁻³² + 2⁻⁶⁴ > 4`).
2. Unfused `Q16.16` (`Int.ediv · 65536`) **falsely classifies the point as bounded through step 2**.
3. Fused `Q16.16` (`q16StepFused`) **also** stays strictly inside radius `2` through step 2
   (even under the exact real norm!). -/
theorem q16_rounding_flips_exact_escape_decision :
    ∃ c : ℤ × ℤ,
      ¬ boundedThrough 2 2 (q16ComplexToC c) ∧
        escapeTime 2 2 (q16ComplexToC c) = 2 ∧
        q16BoundedThrough 2 q16EscapeLimit c ∧
        (∀ k : ℕ, 1 ≤ k → k ≤ 2 → ‖q16ComplexToC (q16IterFused c k)‖ ≤ 2) := by
  refine ⟨(65536, 1), ?_, ?_, ?_, ?_⟩
  · intro hb
    have h2 := hb 2 (by decide) le_rfl
    have hsq : ‖quadIter (q16ComplexToC (65536, 1)) 2‖ ^ 2 ≤ 4 := by
      nlinarith [norm_nonneg (quadIter (q16ComplexToC (65536, 1)) 2)]
    rw [Complex.sq_norm, Complex.normSq_apply] at hsq
    simp only [quadIter, pow_two, q16ComplexToC, q16ToReal, Complex.add_re, Complex.add_im,
      Complex.mul_re, Complex.mul_im] at hsq
    norm_num at hsq
  · have h1 : ‖quadIter (q16ComplexToC (65536, 1)) 1‖ ≤ 2 := by
      have hsq : ‖quadIter (q16ComplexToC (65536, 1)) 1‖ ^ 2 ≤ 4 := by
        rw [Complex.sq_norm, Complex.normSq_apply]
        simp only [quadIter_one, q16ComplexToC, q16ToReal]
        norm_num
      nlinarith [norm_nonneg (quadIter (q16ComplexToC (65536, 1)) 1)]
    have h2 : 2 < ‖quadIter (q16ComplexToC (65536, 1)) 2‖ := by
      have hsq : 4 < ‖quadIter (q16ComplexToC (65536, 1)) 2‖ ^ 2 := by
        rw [Complex.sq_norm, Complex.normSq_apply]
        simp only [quadIter, pow_two, q16ComplexToC, q16ToReal, Complex.add_re, Complex.add_im,
          Complex.mul_re, Complex.mul_im]
        norm_num
      nlinarith [norm_nonneg (quadIter (q16ComplexToC (65536, 1)) 2)]
    have hle : escapeTime 2 2 (q16ComplexToC (65536, 1)) ≤ 2 :=
      Nat.find_min' _ (Or.inl ⟨by decide, le_rfl, h2⟩)
    have hge : 2 ≤ escapeTime 2 2 (q16ComplexToC (65536, 1)) := by
      rcases escapeTime_spec 2 2 (q16ComplexToC (65536, 1)) with ⟨hk1, hk2, hgt⟩ | hEq
      · by_contra hlt
        have heq1 : escapeTime 2 2 (q16ComplexToC (65536, 1)) = 1 := by omega
        rw [heq1] at hgt
        linarith
      · omega
    omega
  · intro k hk1 hk2
    have hk : k = 1 ∨ k = 2 := by omega
    rcases hk with rfl | rfl
    · decide
    · decide
  · intro k hk1 hk2
    have hk : k = 1 ∨ k = 2 := by omega
    rcases hk with rfl | rfl
    · have hsq : ‖q16ComplexToC (q16IterFused (65536, 1) 1)‖ ^ 2 ≤ 4 := by
        have hval : q16IterFused (65536, 1) 1 = (65536, 1) := by decide
        rw [hval, Complex.sq_norm, Complex.normSq_apply]
        simp only [q16ComplexToC, q16ToReal]
        norm_num
      nlinarith [norm_nonneg (q16ComplexToC (q16IterFused (65536, 1) 1))]
    · have hsq : ‖q16ComplexToC (q16IterFused (65536, 1) 2)‖ ^ 2 ≤ 4 := by
        have hval : q16IterFused (65536, 1) 2 = (131071, 3) := by decide
        rw [hval, Complex.sq_norm, Complex.normSq_apply]
        simp only [q16ComplexToC, q16ToReal]
        norm_num
      nlinarith [norm_nonneg (q16ComplexToC (q16IterFused (65536, 1) 2))]

end FinitePrecisionAndQ16Rounding

end StandaloneProofs.FloatingPointVerification.ComplexQuadraticBoundaryDynamicsParityAndRounding
