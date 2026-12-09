import Mathlib

/-!
# Simultaneous Bilinear Two-Ball Quartic Warranties & Shared Tied-Weight Rank-One Edit Geometry

A self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
of exact simultaneous weight-ball × input-ball inner-product certification and shared tied-weight
Frobenius / rank-one edit geometry in arbitrary real inner-product spaces:

## Contents

1. **Section 1 — Self-Contained Orthogonal-Slice & Euclidean-Ball Geometry Helpers:**
   - Orthogonal slice radius `sliceRadius`, upper norm `sliceUpper`, slice admissibility `sliceAdmitted`,
     Pythagorean chart identities (`orthogonal_sq`, `sub_chart`, `chart`), source-ball admission
     (`source_admitted`, `slice_bounds`, `upper_admitted`), and orthogonal transverse lifting
     (`lift_slice`).
2. **Section 2 — Simultaneous Weight-Ball × Input-Ball Bilinear Quartic Warranty:**
   - Row-ball minimizer (`row_ball_minimizer`) and worst-case row-ball threshold equivalence
     (`row_ball_threshold_iff`).
   - Exact reduction of simultaneous two-ball inner-product certification
     `∀ x ∈ B(x₀, r), ∀ h ∈ B(0, s), c ≤ ⟨a + h, x⟩` to a 1D slice lower envelope
     (`two_ball_threshold_iff_slice`), radical-free signed quartic polynomial test
     (`two_ball_threshold_iff_quartic`), and raw Gram-coordinate rational polynomial test
     (`two_ball_threshold_iff_gram`).
   - Exact attained minimum for concentric unit-centered balls (`common_unit_minimum`) and exact
     equal-radius positivity transition `2 r² < 1` (`common_unit_positive_iff`).
3. **Section 3 — Exact Two-Ball Positivity Cone & Symmetric Rational Gram Criterion:**
   - Tangent supporting-plane characterization of when an input ball lies inside the open
     positivity cone of a row ball (`tangent_cone_iff`).
   - Symmetric three-inequality rational Gram criterion `0 < P ∧ 0 < L ∧ 4 r² s² G < L²` for
     strict simultaneous two-ball positivity (`strict_sign_iff_gram`).
4. **Section 4 — Tied-Weight Frobenius Comparison Radius, Nearest Tie Uniqueness & Rank-One Separation:**
   - Shared linear read bank `read M x`, exact positive-comparison Frobenius radius
     `2 ρ < ‖M(q + d)‖ - ‖M(q - d)‖` (`strict_comparison_radius`), exact attained minimum
     Frobenius cost to tie two inputs (`nearest_tie`), rank-`≤ 2` span realization
     (`two_direction_tie`), raw Gram-entry quartic equivalence (`raw_gram_iff`), uniqueness of the
     minimal-energy boundary tie (`nearest_tie_unique`), and strict rank-one positivity at the
     unrestricted boundary whenever `M(q - d)` and `M(q + d)` are linearly independent
     (`rank_one_positive_at_boundary`).
5. **Section 5 — Secular Equation & Exact Frobenius Distance to a Prescribed Tied Score:**
   - Existence and uniqueness of the secular Lagrange multiplier between its poles
     (`unique_multiplier`) and exact attained least squared Frobenius displacement to achieve any
     prescribed tied inner product `⟨W q, W d⟩ = c` (`target_distance`).
6. **Section 6 — Shared Rank-One Weight-Edit Quartic Gram Criterion & Planar Sharpness:**
   - Exact 1D budget-allocation quartic Gram criterion characterizing all shared rank-one edits
     (`rank_one_quartic_gram`) and operator-level row factorizations (`operator_rank_one_score`).
   - Planar diagonal rank-one threshold equivalence (`planeScore`, `planeBoundary`,
     `rank_one_threshold_iff`) and explicit witness showing the rank-one tie radius `1/2` strictly
     exceeds the unrestricted Frobenius tie radius `2/5` (`planted_rank_one_radius`).
7. **Section 7 — Unique Interior Budget Allocation under Nonzero Cross-Gram Coupling:**
   - Scalar lower boundary `floorAt`, strict midpoint convexity and endpoint exclusion proving that
     any nonzero cross-Gram coupling `k > 0` forces a unique strictly interior budget allocation
     `z ∈ (0, l)` using both input axes (`unique_interior_allocation`), and strict monotonic
     lowering of the global floor as cross-Gram magnitude increases (`strict_cross_gram_floor`).

## Prior Art & Attribution

- **Provenance Badge:** `Exact Sharpening / Boundary Counterexample` + `Mechanization of Known Theorem`.
- **Verified Literature Citations:**
  - **Gilbert W. Stewart & Ji-guang Sun**, *Matrix Perturbation Theory*, Academic Press, 1990
    (Frobenius-norm and rank-one matrix perturbation geometry).
  - **Jorge Moré & Danny C. Sorensen**, "Computing a Trust Region Step," *SIAM Journal on
    Scientific and Statistical Computing* 4(3):553–572, 1983 (secular equation and trust-region
    uniqueness between spectral poles).
  - **Walter Gander, Gene H. Golub & Urs von Matt**, "A Constrained Eigenvalue Problem," *Linear
    Algebra and its Applications* 114/115:815–839, 1989 (quadratic eigenvalue/secular-equation
    characterization of constrained Frobenius problems).
- **Exact Contribution Beyond Literature:**
  - Reduces simultaneous two-ball bilinear certification `∀ x ∈ B(x₀, r), ∀ w ∈ B(a, s), c ≤ ⟨w, x⟩`
    in arbitrary real inner-product spaces (`dim ≥ 2`) to an exact radical-free quartic polynomial
    criterion (`two_ball_threshold_iff_quartic`, `two_ball_threshold_iff_gram`) and a symmetric
    three-inequality rational Gram criterion for strict positivity (`strict_sign_iff_gram`).
  - Proves exact Frobenius comparison radii, uniqueness of the minimal-energy boundary tie, and
    strict separation between rank-one and unrestricted Frobenius edit radii for tied linear read
    banks (`strict_comparison_radius`, `nearest_tie_unique`, `rank_one_positive_at_boundary`,
    `planted_rank_one_radius`).
  - Establishes the exact 1D quartic Gram criterion for all shared rank-one weight edits
    (`rank_one_quartic_gram`, `operator_rank_one_score`) and proves that nonzero cross-Gram
    coupling forces a unique strictly interior axis-budget allocation (`unique_interior_allocation`,
    `strict_cross_gram_floor`).

## Scope & Non-Claims

- Simultaneous two-ball theorems (`two_ball_threshold_iff_slice`, `two_ball_threshold_iff_quartic`,
  `two_ball_threshold_iff_gram`, `tangent_cone_iff`, `strict_sign_iff_gram`, `common_unit_minimum`,
  `common_unit_positive_iff`) require a unit vector `u` orthogonal to the center axis (`dim V ≥ 2`),
  matching the geometric existence of a transverse direction on each slice.
- Tied-weight theorems certify exact quadratic inner products `⟨W q, W d⟩` of a single shared
  linear map `W : E → ℝ^m` (e.g., tied Q/K attention or shared readout projections) under
  Frobenius or rank-one perturbations; they do not automatically bound nonlinear post-attention
  layers without composition.
- `target_distance` assumes nonzero sum and difference image axes (`‖q + d‖ > 0`, `‖q - d‖ > 0`,
  `‖M(q + d)‖ > 0`, `‖M(q - d)‖ > 0`), guaranteeing the secular multiplier lies strictly inside
  its pole interval `(-1/A, 1/B)`.
-/

set_option autoImplicit false

namespace StandaloneProofs.ModelEditingAndSafety.BilinearTwoBallWarrantyAndTiedRankOneEdits

noncomputable section
open scoped BigOperators

/-! ## Section 1: Self-Contained Orthogonal-Slice & Euclidean-Ball Geometry Helpers -/

section SliceGeometry

private def sliceRadius (r mu t : ℝ) : ℝ := Real.sqrt (r ^ 2 - (t - mu) ^ 2)
private def sliceLower (beta q : ℝ) : ℝ := max 0 (beta - q)
private def sliceUpper (beta q : ℝ) : ℝ := beta + q
private def sliceAdmitted (r mu beta t s : ℝ) : Prop :=
  0 ≤ s ∧ (t - mu) ^ 2 + (s - beta) ^ 2 ≤ r ^ 2

private lemma sliceRadius_sq (r mu t : ℝ) (h : (t - mu) ^ 2 ≤ r ^ 2) :
    (sliceRadius r mu t) ^ 2 = r ^ 2 - (t - mu) ^ 2 :=
  Real.sq_sqrt (sub_nonneg.mpr h)

private lemma sliceRadius_nonneg (r mu t : ℝ) : 0 ≤ sliceRadius r mu t := Real.sqrt_nonneg _

private lemma slice_bounds (r mu beta t s : ℝ) (h : sliceAdmitted r mu beta t s) :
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

private lemma upper_admitted (r mu beta t : ℝ) (hb : 0 ≤ beta)
    (ht : (t - mu) ^ 2 ≤ r ^ 2) :
    sliceAdmitted r mu beta t (sliceUpper beta (sliceRadius r mu t)) := by
  have hq := sliceRadius_nonneg r mu t
  have hq2 := sliceRadius_sq r mu t ht
  constructor
  · exact add_nonneg hb hq
  · dsimp [sliceUpper]; nlinarith

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

private lemma orthogonal_sq (e w : V) (t : ℝ) (he : ‖e‖ = 1)
    (hw : inner ℝ e w = 0) : ‖t • e + w‖ ^ 2 = t ^ 2 + ‖w‖ ^ 2 := by
  rw [norm_add_sq_real, real_inner_smul_left, hw, norm_smul, Real.norm_eq_abs, he]
  rw [mul_one, sq_abs]
  ring

private lemma sub_chart (e v w : V) (t mu : ℝ) :
    (t • e + w) - (mu • e + v) = (t - mu) • e + (w - v) := by
  rw [sub_smul]
  abel

private lemma chart (e x : V) (he : ‖e‖ = 1) :
    inner ℝ e (x - (inner ℝ e x) • e) = 0 ∧
      (inner ℝ e x) • e + (x - (inner ℝ e x) • e) = x := by
  constructor
  · rw [inner_sub_right, real_inner_smul_right, real_inner_self_eq_norm_sq, he]
    ring
  · abel

private lemma source_admitted (e v w : V) (t mu r : ℝ) (he : ‖e‖ = 1)
    (hv : inner ℝ e v = 0) (hw : inner ℝ e w = 0)
    (h : ‖(t - mu) • e + (w - v)‖ ^ 2 ≤ r ^ 2) :
    sliceAdmitted r mu ‖v‖ t ‖w‖ := by
  have hvw : inner ℝ e (w - v) = 0 := by rw [inner_sub_right, hw, hv, sub_self]
  rw [orthogonal_sq e (w - v) (t - mu) he hvw] at h
  have h1 : ‖w‖ - ‖v‖ ≤ ‖w - v‖ := norm_sub_norm_le w v
  have h2 : ‖v‖ - ‖w‖ ≤ ‖w - v‖ := by
    simpa only [norm_sub_rev v w] using norm_sub_norm_le v w
  have hsq : (‖w‖ - ‖v‖) ^ 2 ≤ ‖w - v‖ ^ 2 := by nlinarith
  exact ⟨norm_nonneg w, by linarith⟩

private lemma lift_slice (e v u : V) (t mu r s : ℝ) (he : ‖e‖ = 1)
    (hv : inner ℝ e v = 0) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0)
    (h : sliceAdmitted r mu ‖v‖ t s) :
    ∃ w : V, inner ℝ e w = 0 ∧ ‖w‖ = s ∧
      ‖(t - mu) • e + (w - v)‖ ^ 2 ≤ r ^ 2 := by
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
      dsimp [k]
      field_simp
    refine ⟨k • v, ho, hn, ?_⟩
    have hsub : inner ℝ e (k • v - v) = 0 := by rw [inner_sub_right, ho, hv, sub_self]
    rw [orthogonal_sq e (k • v - v) (t - mu) he hsub, hdif]
    exact hd

end SliceGeometry

/-! ## Section 2: Simultaneous Weight-Ball × Input-Ball Bilinear Quartic Warranty -/

section BilinearBallWarranty

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

/-- A row on the closed ball attains the negative support function at every input. -/
theorem row_ball_minimizer (a x : V) (s : ℝ) (hs : 0 ≤ s) :
    ∃ h : V, ‖h‖ ≤ s ∧ inner ℝ (a + h) x = inner ℝ a x - s * ‖x‖ := by
  by_cases hz : x = 0
  · exact ⟨0, by simpa using hs, by simp [hz]⟩
  have hn := (norm_pos_iff.mpr hz).ne'
  let p := -(s / ‖x‖) • x
  have hp : ‖p‖ = s := by
    simp only [p, norm_smul, Real.norm_eq_abs, abs_neg,
      abs_of_nonneg (div_nonneg hs (norm_nonneg x)), div_mul_cancel₀ _ hn]
  have hi : inner ℝ p x = -s * ‖x‖ := by
    rw [show p = _ from rfl, real_inner_smul_left, real_inner_self_eq_norm_sq]
    field_simp [hn]
  exact ⟨p, hp.le, by rw [inner_add_left, hi]; ring⟩

/-- Worst-case inner product over an uncertain row ball for a fixed input `x`. -/
theorem row_ball_threshold_iff (a x : V) (s c : ℝ) (hs : 0 ≤ s) :
    (∀ h : V, ‖h‖ ≤ s → c ≤ inner ℝ (a + h) x) ↔ c ≤ inner ℝ a x - s * ‖x‖ := by
  constructor
  · intro h
    obtain ⟨p, hp, hi⟩ := row_ball_minimizer a x s hs
    simpa only [hi] using h p hp
  · intro h p hp
    have hi := (neg_le_abs (inner ℝ p x)).trans ((abs_real_inner_le_norm p x).trans
      (mul_le_mul_of_nonneg_right hp (norm_nonneg _)))
    rw [inner_add_left]
    linarith

/-- All inner products across the product of an input ball and a weight ball clear `c` iff the 1D
lower slice envelope clears `c` on every admitted projection `t`. -/
theorem two_ball_threshold_iff_slice (e v u : V) (he : ‖e‖ = 1) (hv : inner ℝ e v = 0)
    (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) (A μ r s c : ℝ) (hr : 0 ≤ r) (hs : 0 ≤ s) :
    (∀ x h : V, ‖x - (μ • e + v)‖ ≤ r → ‖h‖ ≤ s → c ≤ inner ℝ (A • e + h) x) ↔
      ∀ t : ℝ, (t - μ) ^ 2 ≤ r ^ 2 →
        c ≤ A * t - s * Real.sqrt (t ^ 2 + (‖v‖ + Real.sqrt (r ^ 2 - (t - μ) ^ 2)) ^ 2) := by
  have hrow (t : ℝ) (w : V) (hw : inner ℝ e w = 0) :
      inner ℝ (A • e) (t • e + w) = A * t := by
    rw [real_inner_smul_left, inner_add_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq, he, hw]
    ring
  have hnorm (t : ℝ) (w : V) (hw : inner ℝ e w = 0) :
      ‖t • e + w‖ = Real.sqrt (t ^ 2 + ‖w‖ ^ 2) := by
    rw [← orthogonal_sq e w t he hw, Real.sqrt_sq (norm_nonneg _)]
  constructor
  · intro h t ht
    let z := sliceUpper ‖v‖ (sliceRadius r μ t)
    obtain ⟨w, hw, hn, hball⟩ := lift_slice e v u t μ r z he hv hu heu
      (upper_admitted r μ ‖v‖ t (norm_nonneg _) ht)
    have hb : ‖t • e + w - (μ • e + v)‖ ≤ r := by
      rw [sub_chart]
      nlinarith [norm_nonneg ((t - μ) • e + (w - v))]
    have hworst := (row_ball_threshold_iff (A • e) (t • e + w) s c hs).mp (fun a ha => h _ a hb ha)
    rwa [hrow t w hw, hnorm t w hw, hn] at hworst
  · intro h x a hx ha
    let t := inner ℝ e x
    let w := x - t • e
    obtain ⟨hw, hrep⟩ := chart e x he
    change inner ℝ e w = 0 at hw
    change t • e + w = x at hrep
    have hb : ‖(t - μ) • e + (w - v)‖ ^ 2 ≤ r ^ 2 := by
      rw [← sub_chart, hrep]
      exact pow_le_pow_left₀ (norm_nonneg _) hx 2
    obtain ⟨ht, _, hupper⟩ := slice_bounds _ _ _ _ _ (source_admitted e v w t μ r he hv hw hb)
    have hh := h t ht
    have hle := Real.sqrt_le_sqrt (add_le_add (le_refl (t ^ 2))
      (pow_le_pow_left₀ (norm_nonneg w) hupper 2))
    apply (row_ball_threshold_iff (A • e) x s c hs).mpr _ a ha
    rw [← hrep, hrow t w hw, hnorm t w hw]
    exact hh.trans (sub_le_sub_left (mul_le_mul_of_nonneg_left hle hs) _)

/-- Exact radical-free quartic polynomial test for simultaneous two-ball inner-product certification,
with explicit sign guards `0 ≤ H` and `0 ≤ Q`. -/
theorem two_ball_threshold_iff_quartic (e v u : V) (he : ‖e‖ = 1) (hv : inner ℝ e v = 0)
    (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) (A μ r s c : ℝ) (hr : 0 ≤ r) (hs : 0 ≤ s) :
    (∀ x h : V, ‖x - (μ • e + v)‖ ≤ r → ‖h‖ ≤ s → c ≤ inner ℝ (A • e + h) x) ↔
      ∀ t : ℝ, (t - μ) ^ 2 ≤ r ^ 2 →
        let D := r ^ 2 - (t - μ) ^ 2
        let H := A * t - c
        let Q := H ^ 2 - s ^ 2 * (t ^ 2 + ‖v‖ ^ 2 + D)
        0 ≤ H ∧ 0 ≤ Q ∧ 4 * s ^ 4 * ‖v‖ ^ 2 * D ≤ Q ^ 2 := by
  rw [two_ball_threshold_iff_slice e v u he hv hu heu A μ r s c hr hs]
  apply forall_congr'
  intro t
  apply forall_congr'
  intro ht
  let D := r ^ 2 - (t - μ) ^ 2
  let H := A * t - c
  let Q := H ^ 2 - s ^ 2 * (t ^ 2 + ‖v‖ ^ 2 + D)
  let R := Real.sqrt (t ^ 2 + (‖v‖ + Real.sqrt D) ^ 2)
  let J := 2 * s ^ 2 * ‖v‖ * Real.sqrt D
  have hd : 0 ≤ D := sub_nonneg.mpr ht
  have hD := Real.sq_sqrt hd
  have hR : R ^ 2 = t ^ 2 + (‖v‖ + Real.sqrt D) ^ 2 := Real.sq_sqrt (by positivity)
  have hsq : (s * R) ^ 2 = H ^ 2 - Q + J := by
    dsimp only [Q, J]
    rw [mul_pow, hR, add_sq, hD]
    ring
  have hJ : J ^ 2 = 4 * s ^ 4 * ‖v‖ ^ 2 * D := by
    dsimp only [J]
    simp only [mul_pow, hD]
    ring
  have hJ0 : 0 ≤ J := by dsimp [J]; positivity
  have hsr : 0 ≤ s * R := mul_nonneg hs (Real.sqrt_nonneg _)
  change c ≤ A * t - s * R ↔ 0 ≤ H ∧ 0 ≤ Q ∧ 4 * s ^ 4 * ‖v‖ ^ 2 * D ≤ Q ^ 2
  constructor
  · intro h
    have hh : s * R ≤ H := by dsimp [H]; linarith
    have hq : J ≤ Q := by linarith [pow_le_pow_left₀ hsr hh 2]
    exact ⟨hsr.trans hh, hJ0.trans hq, hJ ▸ pow_le_pow_left₀ hJ0 hq 2⟩
  · rintro ⟨hh, hq, hquad⟩
    rw [← hJ] at hquad
    have hjq : J ≤ Q := (sq_le_sq₀ hJ0 hq).mp hquad
    have hle : s * R ≤ H := (sq_le_sq₀ hsr hh).mp (by linarith)
    dsimp only [H] at hle
    linarith

private theorem intervalDistance (lo hi s : ℝ) (hlh : lo ≤ hi) :
    ∃ k : ℝ, lo ≤ k ∧ k ≤ hi ∧
      |k - s| = max 0 (max (lo - s) (s - hi)) ∧
      ∀ z : ℝ, lo ≤ z → z ≤ hi → |k - s| ≤ |z - s| := by
  rcases le_total s lo with h | h
  · refine ⟨lo, le_refl _, hlh, ?_, ?_⟩
    · rw [abs_of_nonneg (sub_nonneg.mpr h), max_eq_left (by linarith : s - hi ≤ lo - s),
        max_eq_right (by linarith)]
    · intro z hz _
      rw [abs_of_nonneg (sub_nonneg.mpr h), abs_of_nonneg (by linarith)]
      linarith
  rcases le_total hi s with h' | h'
  · refine ⟨hi, hlh, le_refl _, ?_, ?_⟩
    · rw [abs_of_nonpos (sub_nonpos.mpr h'), max_eq_right (by linarith : lo - s ≤ s - hi),
        max_eq_right (by linarith)]
      ring
    · intro z _ hz
      rw [abs_of_nonpos (sub_nonpos.mpr h'), abs_of_nonpos (by linarith)]
      linarith
  · exact ⟨s, h, h', by simp [h, h'], by simp⟩

/-- Exact attained minimum of `⟨e + h, x⟩` when both balls are centered on the same unit vector `e`. -/
theorem common_unit_minimum (e u : V) (he : ‖e‖ = 1) (hu : ‖u‖ = 1)
    (heu : inner ℝ e u = 0) (r s : ℝ) (hr : 0 ≤ r) (hs : 0 ≤ s) :
    let d := max 0 (max (|1 - r| - s) (s - (1 + r)))
    IsLeast {y : ℝ | ∃ x h : V, ‖x - e‖ ≤ r ∧ ‖h‖ ≤ s ∧ y = inner ℝ (e + h) x}
      ((1 - r ^ 2 - s ^ 2 + d ^ 2) / 2) := by
  dsimp only
  have hlohi : |1 - r| ≤ 1 + r := abs_le.mpr ⟨by linarith, by linarith⟩
  obtain ⟨k, hlow, hhigh, hd, hmin⟩ := intervalDistance _ _ s hlohi
  rw [← hd, sq_abs]
  have hk : 0 ≤ k := (abs_nonneg _).trans hlow
  let t := (k ^ 2 + 1 - r ^ 2) / 2
  have hlow2 := pow_le_pow_left₀ (abs_nonneg (1 - r)) hlow 2
  rw [sq_abs] at hlow2
  have hhigh2 := pow_le_pow_left₀ hk hhigh 2
  have ht : |t - 1| ≤ r := abs_le.mpr ⟨by dsimp [t]; nlinarith, by dsimp [t]; nlinarith⟩
  have ht2 := pow_le_pow_left₀ (abs_nonneg _) ht 2
  rw [sq_abs] at ht2
  let b := Real.sqrt (r ^ 2 - (t - 1) ^ 2)
  have hb : b ^ 2 = r ^ 2 - (t - 1) ^ 2 := Real.sq_sqrt (sub_nonneg.mpr ht2)
  have hn : ‖b • u‖ = b := by
    rw [norm_smul, Real.norm_eq_abs, hu, mul_one, abs_of_nonneg (Real.sqrt_nonneg _)]
  have ho : inner ℝ e (b • u) = 0 := by rw [real_inner_smul_right, heu, mul_zero]
  let x := t • e + b • u
  have hx : ‖x - e‖ ≤ r := by
    have hrep : x - e = (t - 1) • e + b • u := by dsimp [x]; rw [sub_smul, one_smul]; abel
    rw [hrep, ← sq_le_sq₀ (norm_nonneg _) hr, orthogonal_sq _ _ _ he ho, hn]
    linarith
  have hxk : ‖x‖ = k := by
    have hnorm : ‖x‖ ^ 2 = t ^ 2 + b ^ 2 := by
      dsimp only [x]
      rw [orthogonal_sq _ _ _ he ho, hn]
    nlinarith only [hnorm, hb, show 2 * t = k ^ 2 + 1 - r ^ 2 by dsimp [t]; ring,
      hk, norm_nonneg x, sq_nonneg (‖x‖ - k)]
  have hinner : inner ℝ e x = t := by
    dsimp only [x]
    rw [inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq, he, ho]
    ring
  constructor
  · obtain ⟨a, ha, hi⟩ := row_ball_minimizer e x s hs
    exact ⟨x, a, hx, ha, by rw [hi, hinner, hxk]; dsimp [t]; ring⟩
  · rintro y ⟨x', a, hx', ha, rfl⟩
    have hall := two_ball_threshold_iff_slice e (0 : V) u he (by simp) hu heu 1 1 r s
      ((1 - r ^ 2 - s ^ 2 + (k - s) ^ 2) / 2) hr hs
    simp only [one_smul, add_zero, norm_zero, zero_add, one_mul] at hall
    apply hall.mpr _ x' a hx' ha
    intro z hz
    rw [Real.sq_sqrt (sub_nonneg.mpr hz)]
    let q := Real.sqrt (z ^ 2 + (r ^ 2 - (z - 1) ^ 2))
    have hq : 0 ≤ q := Real.sqrt_nonneg _
    have hq2 : q ^ 2 = z ^ 2 + (r ^ 2 - (z - 1) ^ 2) := Real.sq_sqrt (by linarith [sq_nonneg z])
    have hzabs := (sq_le_sq₀ (abs_nonneg (z - 1)) hr).mp (by rwa [sq_abs])
    obtain ⟨hza, hzb⟩ := abs_le.mp hzabs
    have hqa : |1 - r| ≤ q := (sq_le_sq₀ (abs_nonneg _) hq).mp (by rw [sq_abs]; nlinarith)
    have hqb : q ≤ 1 + r := (sq_le_sq₀ hq (by linarith : 0 ≤ 1 + r)).mp (by nlinarith)
    have hcmp := pow_le_pow_left₀ (abs_nonneg _) (hmin q hqa hqb) 2
    simp only [sq_abs] at hcmp
    change _ ≤ z - s * q
    nlinarith only [hq2, hcmp]

/-- Equal-radius positivity transition for concentric unit-centered balls: strictly positive iff
`2 r² < 1`. -/
theorem common_unit_positive_iff (e u : V) (he : ‖e‖ = 1) (hu : ‖u‖ = 1)
    (heu : inner ℝ e u = 0) (r : ℝ) (hr : 0 ≤ r) :
    (∀ x h : V, ‖x - e‖ ≤ r → ‖h‖ ≤ r → 0 < inner ℝ (e + h) x) ↔ 2 * r ^ 2 < 1 := by
  have h := common_unit_minimum e u he hu heu r r hr hr
  let d := max 0 (max (|1 - r| - r) (r - (1 + r)))
  change IsLeast _ ((1 - r ^ 2 - r ^ 2 + d ^ 2) / 2) at h
  obtain ⟨x, a, hx, ha, hv⟩ := h.1
  constructor
  · intro hp
    have hpos := hv ▸ hp x a hx ha
    by_contra! hn
    have hh : 1 ≤ 2 * r := by nlinarith [sq_nonneg (r - 1 / 2), mul_nonneg hr (by linarith : 0 ≤ r)]
    have hle : |1 - r| ≤ r := abs_le.mpr ⟨by linarith, by linarith⟩
    have hd : d = 0 := max_eq_left (max_le (sub_nonpos.mpr hle) (by linarith))
    rw [hd] at hpos
    nlinarith
  · intro hp x' a' hx' ha'
    have hle := h.2 (show inner ℝ (e + a') x' ∈ _ from ⟨x', a', hx', ha', rfl⟩)
    nlinarith [sq_nonneg d]

/-- Raw Gram-coordinate polynomial criterion for simultaneous two-ball certification: rational Gram
inputs yield a purely rational univariate quartic sign problem. -/
theorem two_ball_threshold_iff_gram (a x₀ u : V) (ha : a ≠ 0)
    (hu : ‖u‖ = 1) (hau : inner ℝ a u = 0) (r s c : ℝ) (hr : 0 ≤ r) (hs : 0 ≤ s) :
    let B := ‖a‖ ^ 2
    let P := inner ℝ a x₀
    let G := B * ‖x₀‖ ^ 2 - P ^ 2
    (∀ x h : V, ‖x - x₀‖ ≤ r → ‖h‖ ≤ s → c ≤ inner ℝ (a + h) x) ↔
      ∀ z : ℝ, (z - P) ^ 2 ≤ B * r ^ 2 →
        let D := B * r ^ 2 - (z - P) ^ 2
        let H := z - c
        let Q := B * H ^ 2 - s ^ 2 * (z ^ 2 + G + D)
        0 ≤ H ∧ 0 ≤ Q ∧ 4 * s ^ 4 * G * D ≤ Q ^ 2 := by
  let A := ‖a‖
  have hA : 0 < A := norm_pos_iff.mpr ha
  let e := A⁻¹ • a
  have he : ‖e‖ = 1 := by
    dsimp only [e]
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hA)]
    exact inv_mul_cancel₀ hA.ne'
  have hae : A • e = a := by
    dsimp only [e]
    rw [smul_smul, mul_inv_cancel₀ hA.ne', one_smul]
  have heu : inner ℝ e u = 0 := by dsimp [e]; rw [real_inner_smul_left, hau, mul_zero]
  let μ := inner ℝ e x₀
  let v := x₀ - μ • e
  obtain ⟨hv, hx⟩ := chart e x₀ he
  change inner ℝ e v = 0 at hv
  change μ • e + v = x₀ at hx
  have hP : inner ℝ a x₀ = A * μ := by nth_rw 1 [← hae]; rw [real_inner_smul_left]
  have hn := orthogonal_sq e v μ he hv
  rw [hx] at hn
  have hG : A ^ 2 * ‖x₀‖ ^ 2 - (inner ℝ a x₀) ^ 2 = A ^ 2 * ‖v‖ ^ 2 := by rw [hP, hn]; ring
  dsimp only
  change (∀ x h : V, ‖x - x₀‖ ≤ r → ‖h‖ ≤ s → c ≤ inner ℝ (a + h) x) ↔ _
  have localTest := two_ball_threshold_iff_quartic e v u he hv hu heu A μ r s c hr hs
  rw [hx, hae] at localTest
  rw [localTest]
  change _ ↔ ∀ z : ℝ, (z - inner ℝ a x₀) ^ 2 ≤ A ^ 2 * r ^ 2 → _
  rw [hG, hP]
  let gram (z : ℝ) : Prop :=
    (z - A * μ) ^ 2 ≤ A ^ 2 * r ^ 2 →
    let D := A ^ 2 * r ^ 2 - (z - A * μ) ^ 2
    let Q := A ^ 2 * (z - c) ^ 2 - s ^ 2 * (z ^ 2 + A ^ 2 * ‖v‖ ^ 2 + D)
    0 ≤ z - c ∧ 0 ≤ Q ∧ 4 * s ^ 4 * (A ^ 2 * ‖v‖ ^ 2) * D ≤ Q ^ 2
  let slice (t : ℝ) : Prop :=
    (t - μ) ^ 2 ≤ r ^ 2 →
    let D := r ^ 2 - (t - μ) ^ 2
    let Q := (A * t - c) ^ 2 - s ^ 2 * (t ^ 2 + ‖v‖ ^ 2 + D)
    0 ≤ A * t - c ∧ 0 ≤ Q ∧ 4 * s ^ 4 * ‖v‖ ^ 2 * D ≤ Q ^ 2
  change (∀ t, slice t) ↔ ∀ z, gram z
  have equate (t : ℝ) : gram (A * t) ↔ slice t := by
    let D := r ^ 2 - (t - μ) ^ 2
    let Q := (A * t - c) ^ 2 - s ^ 2 * (t ^ 2 + ‖v‖ ^ 2 + D)
    have hsq : (A * t - A * μ) ^ 2 = A ^ 2 * (t - μ) ^ 2 := by ring
    have hdiff : A ^ 2 * r ^ 2 - A ^ 2 * (t - μ) ^ 2 = A ^ 2 * D := by dsimp [D]; ring
    have hq : A ^ 2 * (A * t - c) ^ 2 - s ^ 2 * ((A * t) ^ 2 + A ^ 2 * ‖v‖ ^ 2 + A ^ 2 * D) = A ^ 2 * Q := by
      dsimp [Q]; ring
    have hprod : 4 * s ^ 4 * (A ^ 2 * ‖v‖ ^ 2) * (A ^ 2 * D) = (A ^ 2) ^ 2 * (4 * s ^ 4 * ‖v‖ ^ 2 * D) := by ring
    dsimp only [gram, slice]
    rw [hsq, hdiff, hq, hprod, mul_pow (A ^ 2) Q, mul_le_mul_iff_right₀ (by positivity : 0 < A ^ 2),
      mul_le_mul_iff_right₀ (by positivity : 0 < (A ^ 2) ^ 2)]
    change (_ → _ ∧ 0 ≤ A ^ 2 * Q ∧ _) ↔ (_ → _ ∧ 0 ≤ Q ∧ _)
    rw [mul_nonneg_iff_of_pos_left (by positivity : 0 < A ^ 2)]
  constructor
  · intro h z
    have hrep : A * (z / A) = z := by field_simp
    exact hrep ▸ (equate (z / A)).mpr (h _)
  · intro h t
    exact (equate t).mp (h _)

end BilinearBallWarranty

/-! ## Section 3: Exact Two-Ball Positivity Cone & Symmetric Rational Gram Criterion -/

section BilinearBallSign

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

private theorem chart_positive_iff (e v : V) (he : ‖e‖ = 1) (hv : inner ℝ e v = 0)
    (A t s k : ℝ) (hA : 0 < A) (hs : 0 ≤ s) (hk : 0 < k) (hk2 : k ^ 2 = A ^ 2 - s ^ 2) :
    (∀ w : V, ‖w - A • e‖ ≤ s → 0 < inner ℝ w (t • e + v)) ↔ s * ‖v‖ < k * t := by
  let x := t • e + v
  have hin : inner ℝ (A • e) x = A * t := by
    dsimp only [x]
    rw [real_inner_smul_left, inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq,
      he, hv]
    ring
  have hnorm : ‖x‖ ^ 2 = t ^ 2 + ‖v‖ ^ 2 := orthogonal_sq _ _ _ he hv
  have hsq : (A * t) ^ 2 - (s * ‖x‖) ^ 2 = (k * t) ^ 2 - (s * ‖v‖) ^ 2 := by
    simp only [mul_pow, hnorm, hk2]
    ring
  have hroc : (∀ w : V, ‖w - A • e‖ ≤ s → 0 < inner ℝ w x) ↔ s * ‖x‖ < A * t := by
    constructor
    · intro h
      obtain ⟨p, hp, hi⟩ := row_ball_minimizer (A • e) x s hs
      have hh := h (A • e + p) (by simpa using hp)
      rw [hi, hin] at hh
      linarith
    · intro h w hw
      have hb := (row_ball_threshold_iff (A • e) x s (A * t - s * ‖x‖) hs).mpr
        (by rw [hin]) (w - A • e) hw
      rw [add_sub_cancel] at hb
      linarith
  rw [hroc]
  constructor
  · intro h
    have ht := (mul_pos_iff_of_pos_left hA).mp ((mul_nonneg hs (norm_nonneg _)).trans_lt h)
    apply (sq_lt_sq₀ (mul_nonneg hs (norm_nonneg _)) (mul_nonneg hk.le ht.le)).mp
    linarith [(sq_lt_sq₀ (mul_nonneg hs (norm_nonneg _)) (mul_nonneg hA.le ht.le)).mpr h]
  · intro h
    have ht := (mul_pos_iff_of_pos_left hk).mp ((mul_nonneg hs (norm_nonneg _)).trans_lt h)
    apply (sq_lt_sq₀ (mul_nonneg hs (norm_nonneg _)) (mul_nonneg hA.le ht.le)).mp
    linarith [(sq_lt_sq₀ (mul_nonneg hs (norm_nonneg _)) (mul_nonneg hk.le ht.le)).mpr h]

private theorem transverseDirection (e v u : V) (hv : inner ℝ e v = 0)
    (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) :
    ∃ d : V, ‖d‖ = 1 ∧ inner ℝ e d = 0 ∧ ‖v‖ • d = v := by
  by_cases hz : v = 0
  · exact ⟨u, hu, heu, by simp [hz]⟩
  have hn := norm_pos_iff.mpr hz
  refine ⟨‖v‖⁻¹ • v, ?_, ?_, ?_⟩
  · rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hn), inv_mul_cancel₀ hn.ne']
  · rw [real_inner_smul_right, hv, mul_zero]
  · rw [smul_smul, mul_inv_cancel₀ hn.ne', one_smul]

/-- The input ball lies inside the open positivity cone of the row ball iff `s < A` and the
tangent supporting hyperplane clears the input radius `r`. -/
theorem tangent_cone_iff (e v u : V) (he : ‖e‖ = 1) (hv : inner ℝ e v = 0)
    (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) (A μ r s : ℝ)
    (hA : 0 < A) (hr : 0 ≤ r) (hs : 0 ≤ s) :
    (∀ x w : V, ‖x - (μ • e + v)‖ ≤ r → ‖w - A • e‖ ≤ s → 0 < inner ℝ w x) ↔
      s < A ∧ A * r < Real.sqrt (A ^ 2 - s ^ 2) * μ - s * ‖v‖ := by
  by_cases hsa : s < A
  swap
  · simp only [hsa, false_and, iff_false]
    intro h
    have hw : ‖(0 : V) - A • e‖ ≤ s := by
      simpa [norm_smul, he, Real.norm_eq_abs, abs_of_pos hA] using le_of_not_gt hsa
    simpa using h (μ • e + v) 0 (by simpa using hr) hw
  let k := Real.sqrt (A ^ 2 - s ^ 2)
  have hsub : 0 < A ^ 2 - s ^ 2 := sub_pos.mpr ((sq_lt_sq₀ hs hA.le).mpr hsa)
  have hk : 0 < k := Real.sqrt_pos.mpr hsub
  have hk2 : k ^ 2 = A ^ 2 - s ^ 2 := Real.sq_sqrt hsub.le
  constructor
  · intro h
    obtain ⟨d, hd, hed, hdv⟩ := transverseDirection e v u hv hu heu
    let t := μ - r * k / A
    let b := ‖v‖ + r * s / A
    have hb0 : 0 ≤ b := by dsimp [b]; positivity
    have hbn : ‖b • d‖ = b := by rw [norm_smul, hd, mul_one, Real.norm_eq_abs, abs_of_nonneg hb0]
    have hbo : inner ℝ e (b • d) = 0 := by rw [real_inner_smul_right, hed, mul_zero]
    have hdelta : b • d - v = (r * s / A) • d := by
      dsimp only [b]
      rw [add_smul, hdv]
      abel
    have hdn : ‖(r * s / A) • d‖ = r * s / A := by
      rw [norm_smul, hd, mul_one, Real.norm_eq_abs, abs_of_nonneg (by positivity)]
    have hdo : inner ℝ e ((r * s / A) • d) = 0 := by rw [real_inner_smul_right, hed, mul_zero]
    have hball : ‖t • e + b • d - (μ • e + v)‖ ≤ r := by
      rw [← sq_le_sq₀ (norm_nonneg _) hr, sub_chart, hdelta, orthogonal_sq _ _ _ he hdo, hdn]
      dsimp only [t]
      field_simp
      nlinarith only [show r ^ 2 * k ^ 2 = r ^ 2 * (A ^ 2 - s ^ 2) by rw [hk2]]
    have htan := (chart_positive_iff e (b • d) he hbo A t s k hA hs hk hk2).mp
      (fun w hw => h _ w hball hw)
    rw [hbn] at htan
    refine ⟨hsa, ?_⟩
    change A * r < k * μ - s * ‖v‖
    dsimp only [b, t] at htan
    field_simp at htan
    apply (mul_lt_mul_iff_right₀ hA).mp
    nlinarith only [htan, show r * k ^ 2 = r * (A ^ 2 - s ^ 2) by rw [hk2]]
  · rintro ⟨_, hgap⟩ x w hx hw
    let t := inner ℝ e x
    let p := x - t • e
    obtain ⟨hp, hrep⟩ := chart e x he
    change inner ℝ e p = 0 at hp
    change t • e + p = x at hrep
    have hdelta : inner ℝ e (p - v) = 0 := by rw [inner_sub_right, hp, hv, sub_self]
    have hball := pow_le_pow_left₀ (norm_nonneg _) hx 2
    rw [← hrep, sub_chart, orthogonal_sq _ _ _ he hdelta] at hball
    have hnorm := norm_sub_norm_le p v
    have hbound : k * (μ - t) + s * ‖p - v‖ ≤ A * r := by
      have hsquare : (k * (μ - t) + s * ‖p - v‖) ^ 2 ≤ (A * r) ^ 2 := by
        have hball' := mul_le_mul_of_nonneg_left hball (sq_nonneg A)
        nlinarith only [hball', sq_nonneg (s * (μ - t) - k * ‖p - v‖),
          show k ^ 2 * (μ - t) ^ 2 = (A ^ 2 - s ^ 2) * (μ - t) ^ 2 by rw [hk2],
          show k ^ 2 * ‖p - v‖ ^ 2 = (A ^ 2 - s ^ 2) * ‖p - v‖ ^ 2 by rw [hk2]]
      exact (le_abs_self _).trans ((sq_le_sq₀ (abs_nonneg _) (mul_nonneg hA.le hr)).mp
        (by rwa [sq_abs]))
    rw [← hrep]
    apply (chart_positive_iff e p he hp A t s k hA hs hk hk2).mpr _ w hw
    change A * r < k * μ - s * ‖v‖ at hgap
    linarith [mul_le_mul_of_nonneg_left hnorm hs]

private theorem scalar_gram (A μ b r s : ℝ) (hA : 0 < A) (hb : 0 ≤ b)
    (hr : 0 ≤ r) (hs : 0 ≤ s) :
    let L := (A * μ) ^ 2 - A ^ 2 * r ^ 2 - (μ ^ 2 + b ^ 2) * s ^ 2
    (s < A ∧ A * r < Real.sqrt (A ^ 2 - s ^ 2) * μ - s * b) ↔
      0 < A * μ ∧ 0 < L ∧ 4 * r ^ 2 * s ^ 2 * (A ^ 2 * b ^ 2) < L ^ 2 := by
  dsimp only
  let L := (A * μ) ^ 2 - A ^ 2 * r ^ 2 - (μ ^ 2 + b ^ 2) * s ^ 2
  let j := 2 * A * r * s * b
  have hj : 0 ≤ j := by dsimp [j]; positivity
  have hj2 : j ^ 2 = 4 * r ^ 2 * s ^ 2 * (A ^ 2 * b ^ 2) := by dsimp [j]; ring
  have hsum : 0 ≤ A * r + s * b := by positivity
  have hid (hsa : s < A) :
      (Real.sqrt (A ^ 2 - s ^ 2) * μ) ^ 2 - (A * r + s * b) ^ 2 = L - j := by
    rw [mul_pow, Real.sq_sqrt (sub_nonneg.mpr (pow_le_pow_left₀ hs hsa.le 2))]
    dsimp [L, j]
    ring
  change _ ↔ 0 < A * μ ∧ 0 < L ∧ _ < L ^ 2
  rw [← hj2]
  constructor
  · rintro ⟨hsa, hg⟩
    have hh : A * r + s * b < Real.sqrt (A ^ 2 - s ^ 2) * μ := by linarith
    have hpos := hsum.trans_lt hh
    have hmu := (mul_pos_iff_of_pos_left
      (Real.sqrt_pos.mpr (sub_pos.mpr ((sq_lt_sq₀ hs hA.le).mpr hsa)))).mp hpos
    have hsq := (sq_lt_sq₀ hsum hpos.le).mpr hh
    have hjl : j < L := by linarith [hid hsa]
    exact ⟨mul_pos hA hmu, hj.trans_lt hjl, (sq_lt_sq₀ hj (hj.trans hjl.le)).mpr hjl⟩
  · rintro ⟨hμ, hL, hquad⟩
    have hmu := (mul_pos_iff_of_pos_left hA).mp hμ
    have hsa : s < A := by
      by_contra! hn
      have hsq := mul_le_mul_of_nonneg_right (pow_le_pow_left₀ hA.le hn 2) (sq_nonneg μ)
      dsimp [L] at hL
      nlinarith [sq_nonneg (A * r), sq_nonneg (b * s)]
    have hjl := (sq_lt_sq₀ hj hL.le).mp hquad
    have hh := (sq_lt_sq₀ hsum (mul_nonneg (Real.sqrt_nonneg _) hmu.le)).mp
      (show (A * r + s * b) ^ 2 < (Real.sqrt (A ^ 2 - s ^ 2) * μ) ^ 2 by linarith [hid hsa])
    exact ⟨hsa, by linarith⟩

/-- Symmetric three-inequality rational Gram criterion for strict simultaneous positivity of an
inner product across two Euclidean balls `B(x₀, r) × B(a, s)`. -/
theorem strict_sign_iff_gram (a x₀ u : V) (ha : a ≠ 0) (hu : ‖u‖ = 1)
    (hau : inner ℝ a u = 0) (r s : ℝ) (hr : 0 ≤ r) (hs : 0 ≤ s) :
    let B := ‖a‖ ^ 2
    let R := ‖x₀‖ ^ 2
    let P := inner ℝ a x₀
    let G := B * R - P ^ 2
    let L := P ^ 2 - B * r ^ 2 - R * s ^ 2
    (∀ x w : V, ‖x - x₀‖ ≤ r → ‖w - a‖ ≤ s → 0 < inner ℝ w x) ↔
      0 < P ∧ 0 < L ∧ 4 * r ^ 2 * s ^ 2 * G < L ^ 2 := by
  let A := ‖a‖
  have hA : 0 < A := norm_pos_iff.mpr ha
  let e := A⁻¹ • a
  have he : ‖e‖ = 1 := by
    dsimp only [e]
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hA)]
    exact inv_mul_cancel₀ hA.ne'
  have hae : A • e = a := by
    dsimp only [e]
    rw [smul_smul, mul_inv_cancel₀ hA.ne', one_smul]
  have heu : inner ℝ e u = 0 := by dsimp [e]; rw [real_inner_smul_left, hau, mul_zero]
  let μ := inner ℝ e x₀
  let v := x₀ - μ • e
  obtain ⟨hv, hx⟩ := chart e x₀ he
  change inner ℝ e v = 0 at hv
  change μ • e + v = x₀ at hx
  have hP : inner ℝ a x₀ = A * μ := by nth_rw 1 [← hae]; rw [real_inner_smul_left]
  have hn := orthogonal_sq e v μ he hv
  rw [hx] at hn
  have hG : A ^ 2 * ‖x₀‖ ^ 2 - (inner ℝ a x₀) ^ 2 = A ^ 2 * ‖v‖ ^ 2 := by rw [hP, hn]; ring
  have ht := tangent_cone_iff e v u he hv hu heu A μ r s hA hr hs
  rw [hx, hae] at ht
  dsimp only
  rw [ht]
  change _ ↔ 0 < inner ℝ a x₀ ∧ 0 < (inner ℝ a x₀) ^ 2 - A ^ 2 * r ^ 2 - ‖x₀‖ ^ 2 * s ^ 2 ∧ _
  rw [hG, hP, hn]
  exact scalar_gram A μ ‖v‖ r s hA (norm_nonneg _) hr hs

end BilinearBallSign

/-! ## Section 4: Tied-Weight Frobenius Comparison Radius, Nearest Tie Uniqueness & Rank-One Separation -/

section TiedWeightRadius

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] {m : ℕ}

/-- Euclidean output space `ℝ^m` for a shared `m`-row linear read bank. -/
abbrev Output (m : ℕ) := EuclideanSpace ℝ (Fin m)

/-- Apply the shared bank of `m` linear read rows `M` to an input vector `x`. -/
def read (M : Fin m → E) (x : E) : Output m :=
  WithLp.toLp 2 (fun i => inner ℝ (M i) x)

private theorem read_add (M : Fin m → E) (x y : E) : read M (x + y) = read M x + read M y := by
  ext i
  exact inner_add_right _ _ _

private theorem read_sub (M : Fin m → E) (x y : E) : read M (x - y) = read M x - read M y := by
  ext i
  exact inner_sub_right _ _ _

private theorem polar (M : Fin m → E) (q d : E) :
    ‖read M (q + d)‖ ^ 2 - ‖read M (q - d)‖ ^ 2 = 4 * inner ℝ (read M q) (read M d) := by
  rw [read_add, read_sub, norm_add_sq_real, norm_sub_sq_real]
  ring

private theorem axes (q d : E) (hq : ‖q‖ = 1) (hd : ‖d‖ = 1) :
    inner ℝ (q + d) (q - d) = 0 ∧ ‖q + d‖ ^ 2 + ‖q - d‖ ^ 2 = 4 := by
  constructor
  · rw [inner_add_left, inner_sub_right, inner_sub_right, real_inner_self_eq_norm_sq,
      real_inner_self_eq_norm_sq, real_inner_comm d q, hq, hd]
    ring
  · rw [norm_add_sq_real, norm_sub_sq_real, hq, hd]
    ring

private def normal (a b : E) (u v : Output m) (i : Fin m) := (u i) • a + (v i) • b

private theorem normal_energy (a b : E) (hab : inner ℝ a b = 0) (u v : Output m) :
    (∑ i, ‖normal a b u v i‖ ^ 2) = ‖u‖ ^ 2 * ‖a‖ ^ 2 + ‖v‖ ^ 2 * ‖b‖ ^ 2 := by
  rw [EuclideanSpace.real_norm_sq_eq u, EuclideanSpace.real_norm_sq_eq v,
    Finset.sum_mul, Finset.sum_mul, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro i _
  simp [normal, norm_add_sq_real, real_inner_smul_left, real_inner_smul_right, hab,
    norm_smul, Real.norm_eq_abs, mul_pow]

private theorem paired (D : Fin m → E) (a b : E) (u v : Output m) :
    inner ℝ u (read D a) + inner ℝ v (read D b) =
      ∑ i, inner ℝ (normal a b u v i) (D i) := by
  rw [PiLp.inner_apply, PiLp.inner_apply, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro i _
  simp only [normal, inner_add_left, real_inner_smul_left, real_inner_comm a (D i),
    real_inner_comm b (D i), Real.inner_apply, read]

private theorem unitSupport (y : Output m) :
    ∃ u : Output m, ‖u‖ ≤ 1 ∧ inner ℝ u y = ‖y‖ := by
  by_cases hz : y = 0
  · exact ⟨0, by simp, by simp [hz]⟩
  have h := norm_pos_iff.mpr hz
  refine ⟨‖y‖⁻¹ • y, ?_, ?_⟩
  · rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr h), inv_mul_cancel₀ h.ne']
  · rw [real_inner_smul_left, real_inner_self_eq_norm_sq]
    field_simp

private theorem two_read_bound (D : Fin m → E) (a b : E) (hab : inner ℝ a b = 0)
    (hsum : ‖a‖ ^ 2 + ‖b‖ ^ 2 = 4) (ρ : ℝ) (hρ : 0 ≤ ρ) (hD : ∑ i, ‖D i‖ ^ 2 ≤ ρ ^ 2) :
    ‖read D a‖ + ‖read D b‖ ≤ 2 * ρ := by
  obtain ⟨u, hu, hpu⟩ := unitSupport (read D a)
  obtain ⟨v, hv, hpv⟩ := unitSupport (read D b)
  let N := normal a b u v
  have hN : ∑ i, ‖N i‖ ^ 2 ≤ 4 := by
    rw [show (∑ i, ‖N i‖ ^ 2) = _ from normal_energy a b hab u v, ← hsum]
    have h1 := mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (norm_nonneg u) hu 2) (sq_nonneg ‖a‖)
    have h2 := mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (norm_nonneg v) hv 2) (sq_nonneg ‖b‖)
    linarith
  let d' : PiLp 2 (fun _ : Fin m => E) := WithLp.toLp 2 D
  let n' : PiLp 2 (fun _ : Fin m => E) := WithLp.toLp 2 N
  have hd' : ‖d'‖ ≤ ρ := (sq_le_sq₀ (norm_nonneg _) hρ).mp (by
    rw [PiLp.norm_sq_eq_of_L2]; exact hD)
  have hn' : ‖n'‖ ≤ 2 := (sq_le_sq₀ (norm_nonneg _) (by norm_num)).mp (by
    rw [PiLp.norm_sq_eq_of_L2]; norm_num; exact hN)
  rw [← hpu, ← hpv, paired]
  change inner ℝ n' d' ≤ 2 * ρ
  exact (real_inner_le_norm _ _).trans (mul_le_mul hn' hd' (norm_nonneg _) (by norm_num))

private theorem gap_bound (M W : Fin m → E) (q d : E) (hq : ‖q‖ = 1) (hd : ‖d‖ = 1)
    (ρ : ℝ) (hρ : 0 ≤ ρ) (hw : ∑ i, ‖W i - M i‖ ^ 2 ≤ ρ ^ 2) :
    ‖read M (q + d)‖ - ‖read M (q - d)‖ - 2 * ρ ≤ ‖read W (q + d)‖ - ‖read W (q - d)‖ := by
  let D := fun i => W i - M i
  obtain ⟨hab, hsum⟩ := axes q d hq hd
  have hbudget := two_read_bound D _ _ hab hsum ρ hρ hw
  have hdiff (x : E) : read D x = read W x - read M x := by ext i; exact inner_sub_left _ _ _
  rw [hdiff, hdiff] at hbudget
  have ha := norm_sub_norm_le (read M (q + d)) (read W (q + d))
  rw [norm_sub_rev] at ha
  have hb := norm_sub_norm_le (read W (q - d)) (read M (q - d))
  linarith

private theorem unitRadial (y ref : Output m) (href : ‖ref‖ = 1) :
    ∃ u : Output m, ‖u‖ = 1 ∧ ‖y‖ • u = y := by
  by_cases hz : y = 0
  · exact ⟨ref, href, by simp [hz]⟩
  have h := norm_pos_iff.mpr hz
  exact ⟨‖y‖⁻¹ • y, by rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr h),
    inv_mul_cancel₀ h.ne'], by rw [smul_smul, mul_inv_cancel₀ h.ne', one_smul]⟩

private theorem tie_witness (M : Fin m → E) (q d : E) (hq : ‖q‖ = 1) (hd : ‖d‖ = 1)
    (hg : 0 < ‖read M (q + d)‖ - ‖read M (q - d)‖) :
    ∃ W : Fin m → E, (∃ α β : Fin m → ℝ, ∀ i, W i - M i = α i • q + β i • d) ∧
      ∑ i, ‖W i - M i‖ ^ 2 = ((‖read M (q + d)‖ - ‖read M (q - d)‖) / 2) ^ 2 ∧
      inner ℝ (read W q) (read W d) = 0 := by
  let a := q + d
  let b := q - d
  obtain ⟨hab, hsum⟩ := axes q d hq hd
  change inner ℝ a b = 0 at hab
  change ‖a‖ ^ 2 + ‖b‖ ^ 2 = 4 at hsum
  change 0 < ‖read M a‖ - ‖read M b‖ at hg
  have hp : 0 < ‖read M a‖ := by linarith [norm_nonneg (read M b)]
  let u := ‖read M a‖⁻¹ • read M a
  have hu : ‖u‖ = 1 := by
    dsimp only [u]; rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hp), inv_mul_cancel₀ hp.ne']
  have hpu : ‖read M a‖ • u = read M a := by
    dsimp only [u]; rw [smul_smul, mul_inv_cancel₀ hp.ne', one_smul]
  obtain ⟨v, hv, hpv⟩ := unitRadial (read M b) u hu
  let t := (‖read M a‖ - ‖read M b‖) / 4
  let N := normal a b u (-v)
  let W := fun i => M i - t • N i
  have hen := normal_energy a b hab u (-v)
  rw [hu, norm_neg, hv] at hen
  have hen' : ∑ i, ‖N i‖ ^ 2 = 4 := by simpa only [one_pow, one_mul, hsum] using hen
  refine ⟨W, ?_, ?_, ?_⟩
  · refine ⟨fun i => -t * (u i - v i), fun i => -t * (u i + v i), ?_⟩
    intro i
    change M i - t • (u i • (q + d) + (-v i) • (q - d)) - M i = _
    module
  · have hsingle (i : Fin m) : ‖W i - M i‖ ^ 2 = t ^ 2 * ‖N i‖ ^ 2 := by
      have hh : W i - M i = -(t • N i) := by dsimp only [W]; abel
      rw [hh, norm_neg, norm_smul, Real.norm_eq_abs, mul_pow, sq_abs]
    simp only [hsingle, ← Finset.mul_sum, hen']
    change t ^ 2 * 4 = ((‖read M a‖ - ‖read M b‖) / 2) ^ 2
    dsimp only [t]
    ring
  · have hna (i : Fin m) : inner ℝ (N i) a = u i * ‖a‖ ^ 2 := by
      have hba : inner ℝ b a = 0 := (real_inner_comm _ _).trans hab
      simp [N, normal, inner_add_left, real_inner_smul_left, hba]
    have hnb (i : Fin m) : inner ℝ (N i) b = -(v i * ‖b‖ ^ 2) := by
      simp [N, normal, inner_add_left, real_inner_smul_left, hab]
    have hpW : read W a = (‖read M a‖ - t * ‖a‖ ^ 2) • u := by
      ext i
      change inner ℝ (M i - t • N i) a = (‖read M a‖ - t * ‖a‖ ^ 2) * u i
      have hi := congrArg (fun y : Output m => y i) hpu
      change ‖read M a‖ * u i = inner ℝ (M i) a at hi
      rw [inner_sub_left, real_inner_smul_left, hna, ← hi]
      ring
    have hnW : read W b = (‖read M b‖ + t * ‖b‖ ^ 2) • v := by
      ext i
      change inner ℝ (M i - t • N i) b = (‖read M b‖ + t * ‖b‖ ^ 2) * v i
      have hi := congrArg (fun y : Output m => y i) hpv
      change ‖read M b‖ * v i = inner ℝ (M i) b at hi
      rw [inner_sub_left, real_inner_smul_left, hnb, ← hi]
      ring
    have hc : ‖read M a‖ - t * ‖a‖ ^ 2 = ‖read M b‖ + t * ‖b‖ ^ 2 := by
      nlinarith only [show t * (‖a‖ ^ 2 + ‖b‖ ^ 2) = t * 4 by rw [hsum],
        show 4 * t = ‖read M a‖ - ‖read M b‖ by dsimp [t]; ring]
    have hw := polar W q d
    change ‖read W a‖ ^ 2 - ‖read W b‖ ^ 2 = _ at hw
    rw [hpW, hnW, hc, norm_smul _ u, hu, norm_smul _ v, hv] at hw
    linarith

/-- Exact positive-comparison radius for a shared Frobenius-bounded edit to a tied weight bank. -/
theorem strict_comparison_radius (M : Fin m → E) (q d : E) (hq : ‖q‖ = 1) (hd : ‖d‖ = 1)
    (ρ : ℝ) (hρ : 0 ≤ ρ) :
    (∀ W : Fin m → E, (∑ i, ‖W i - M i‖ ^ 2) ≤ ρ ^ 2 → 0 < inner ℝ (read W q) (read W d)) ↔
      2 * ρ < ‖read M (q + d)‖ - ‖read M (q - d)‖ := by
  constructor
  · intro h
    have hzero := h M (by simp [sq_nonneg])
    have hg : 0 < ‖read M (q + d)‖ - ‖read M (q - d)‖ := by
      have ht := polar M q d
      by_contra! hf
      linarith [pow_le_pow_left₀ (norm_nonneg _) (by linarith : ‖read M (q + d)‖ ≤ ‖read M (q - d)‖) 2]
    obtain ⟨W, _, hW, htie⟩ := tie_witness M q d hq hd hg
    by_contra! hb
    have hw := h W (hW.le.trans (pow_le_pow_left₀ (by linarith) (by linarith) 2))
    linarith
  · intro h W hw
    have hb := gap_bound M W q d hq hd ρ hρ hw
    have hsq := (sq_lt_sq₀ (norm_nonneg (read W (q - d))) (norm_nonneg (read W (q + d)))).mpr
      (show ‖read W (q - d)‖ < ‖read W (q + d)‖ by linarith)
    linarith [polar W q d]

/-- Exact minimum squared Frobenius energy to drive `⟨W q, W d⟩` to zero. -/
theorem nearest_tie (M : Fin m → E) (q d : E) (hq : ‖q‖ = 1) (hd : ‖d‖ = 1)
    (hpos : 0 < inner ℝ (read M q) (read M d)) :
    IsLeast {s : ℝ | ∃ W : Fin m → E, (∑ i, ‖W i - M i‖ ^ 2) = s ∧ inner ℝ (read W q) (read W d) = 0}
      (((‖read M (q + d)‖ - ‖read M (q - d)‖) / 2) ^ 2) := by
  have hg : 0 < ‖read M (q + d)‖ - ‖read M (q - d)‖ := by
    have ht := polar M q d
    by_contra! hf
    linarith [pow_le_pow_left₀ (norm_nonneg _) (by linarith : ‖read M (q + d)‖ ≤ ‖read M (q - d)‖) 2]
  obtain ⟨Z, _, hZ, hz⟩ := tie_witness M q d hq hd hg
  refine ⟨⟨Z, hZ, hz⟩, ?_⟩
  rintro s ⟨W, hW, htie⟩
  have hs : 0 ≤ s := hW ▸ Finset.sum_nonneg (fun i _ => sq_nonneg _)
  have hs2 := Real.sq_sqrt hs
  have hf : ¬ (2 * Real.sqrt s < ‖read M (q + d)‖ - ‖read M (q - d)‖) := by
    intro h
    have hh := (strict_comparison_radius M q d hq hd _ (Real.sqrt_nonneg _)).mpr h W (by linarith)
    linarith
  exact hs2 ▸ pow_le_pow_left₀ (by linarith) (by linarith) 2

/-- The least-energy tie is attained by an edit whose row changes all lie in `span{q, d}`. -/
theorem two_direction_tie (M : Fin m → E) (q d : E) (hq : ‖q‖ = 1) (hd : ‖d‖ = 1)
    (hpos : 0 < inner ℝ (read M q) (read M d)) :
    ∃ (W : Fin m → E) (α β : Fin m → ℝ), (∀ i, W i - M i = α i • q + β i • d) ∧
      (∑ i, ‖W i - M i‖ ^ 2) = ((‖read M (q + d)‖ - ‖read M (q - d)‖) / 2) ^ 2 ∧
      inner ℝ (read W q) (read W d) = 0 := by
  have hg := ((sq_lt_sq₀ (norm_nonneg (read M (q - d))) (norm_nonneg (read M (q + d)))).mp
    (show ‖read M (q - d)‖ ^ 2 < ‖read M (q + d)‖ ^ 2 by linarith [polar M q d]))
  obtain ⟨W, ⟨α, β, hr⟩, he, hz⟩ := tie_witness M q d hq hd (sub_pos.mpr hg)
  exact ⟨W, α, β, hr, he, hz⟩

private theorem gap_polynomial (u v S p ρ : ℝ) (hu : 0 ≤ u) (hv : 0 ≤ v)
    (hρ : 0 ≤ ρ) (hd : u ^ 2 - v ^ 2 = 4 * p) (hs : u ^ 2 + v ^ 2 = 2 * S) :
    2 * ρ < u - v ↔ 0 < p ∧ 2 * ρ ^ 2 < S ∧ ρ ^ 2 * (S - ρ ^ 2) < p ^ 2 := by
  let f := (u - v) ^ 2 - (2 * ρ) ^ 2
  let g := (u + v) ^ 2 - (2 * ρ) ^ 2
  have hfg : f ≤ g := by dsimp [f, g]; nlinarith [mul_nonneg hu hv]
  have hsum : f + g = 4 * (S - 2 * ρ ^ 2) := by dsimp [f, g]; nlinarith
  have hprod : f * g = 16 * (p ^ 2 - ρ ^ 2 * (S - ρ ^ 2)) := by
    calc f * g = (u ^ 2 - v ^ 2) ^ 2 - 8 * ρ ^ 2 * (u ^ 2 + v ^ 2) + 16 * ρ ^ 4 := by dsimp [f, g]; ring
         _ = _ := by rw [hd, hs]; ring
  constructor
  · intro h
    have huv : v < u := by linarith
    have hp : 0 < p := by linarith [(sq_lt_sq₀ hv hu).mpr huv]
    have hf : 0 < f := sub_pos.mpr ((sq_lt_sq₀ (by linarith) (by linarith)).mpr h)
    have hp' := mul_pos hf (hf.trans_le hfg)
    exact ⟨hp, by linarith, by linarith⟩
  · rintro ⟨hp, hS, hp'⟩
    have huv := (sq_lt_sq₀ hv hu).mp (show v ^ 2 < u ^ 2 by linarith)
    have prod : 0 < f * g := by linarith
    have hf : 0 < f := by
      rcases mul_pos_iff.mp prod with h | h
      · exact h.1
      · linarith [h.1, h.2]
    exact (sq_lt_sq₀ (by linarith) (by linarith)).mp (sub_pos.mp hf)

private theorem scalar_read (M : Fin m → E) (z : ℝ) (x : E) :
    read M (z • x) = z • read M x := by ext i; exact real_inner_smul_right _ _ _

private theorem unit_gram (M : Fin m → E) (q d : E) (hq : ‖q‖ = 1) (hd : ‖d‖ = 1)
    (ρ : ℝ) (hρ : 0 ≤ ρ) :
    (∀ W : Fin m → E, (∑ i, ‖W i - M i‖ ^ 2) ≤ ρ ^ 2 → 0 < inner ℝ (read W q) (read W d)) ↔
      let p := inner ℝ (read M q) (read M d)
      let S := ‖read M q‖ ^ 2 + ‖read M d‖ ^ 2
      0 < p ∧ 2 * ρ ^ 2 < S ∧ ρ ^ 2 * (S - ρ ^ 2) < p ^ 2 := by
  rw [strict_comparison_radius M q d hq hd ρ hρ]
  apply gap_polynomial _ _ _ _ _ (norm_nonneg _) (norm_nonneg _) hρ (polar M q d)
  rw [read_add, read_sub, norm_add_sq_real, norm_sub_sq_real]
  ring

/-- Three-inequality polynomial Gram criterion for strict comparison under Frobenius-bounded tied
weight edits, for arbitrary unnormalized inputs `q, d`. -/
theorem raw_gram_iff (M : Fin m → E) (q d : E) (ρ : ℝ) (hρ : 0 ≤ ρ) :
    let P := inner ℝ (read M q) (read M d)
    let K := ‖q‖ ^ 2 * ‖d‖ ^ 2
    let T := ‖read M q‖ ^ 2 * ‖d‖ ^ 2 + ‖read M d‖ ^ 2 * ‖q‖ ^ 2
    (∀ W : Fin m → E, (∑ i, ‖W i - M i‖ ^ 2) ≤ ρ ^ 2 → 0 < inner ℝ (read W q) (read W d)) ↔
      0 < P ∧ 2 * ρ ^ 2 * K < T ∧ ρ ^ 2 * (T - ρ ^ 2 * K) < P ^ 2 := by
  have hz (W : Fin m → E) : read W 0 = 0 := by ext i; change inner ℝ _ (0 : E) = 0; simp
  by_cases hq : q = 0
  · subst q
    simp only [hz, inner_zero_left, lt_self_iff_false, false_and, iff_false]
    intro h
    exact h M (by simp [sq_nonneg])
  by_cases hd : d = 0
  · subst d
    simp only [hz, inner_zero_right, lt_self_iff_false, false_and, iff_false]
    intro h
    exact h M (by simp [sq_nonneg])
  let a := ‖q‖
  let b := ‖d‖
  have ha : 0 < a := norm_pos_iff.mpr hq
  have hb : 0 < b := norm_pos_iff.mpr hd
  let u := a⁻¹ • q
  let v := b⁻¹ • d
  have hu : ‖u‖ = 1 := by
    dsimp only [u]; rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr ha)]; exact inv_mul_cancel₀ ha.ne'
  have hv : ‖v‖ = 1 := by
    dsimp only [v]; rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hb)]; exact inv_mul_cancel₀ hb.ne'
  have hq' : a • u = q := by dsimp only [u]; rw [smul_smul, mul_inv_cancel₀ ha.ne', one_smul]
  have hd' : b • v = d := by dsimp only [v]; rw [smul_smul, mul_inv_cancel₀ hb.ne', one_smul]
  have hreadq (W : Fin m → E) : read W q = a • read W u := hq' ▸ scalar_read W a u
  have hreadd (W : Fin m → E) : read W d = b • read W v := hd' ▸ scalar_read W b v
  have hin (W : Fin m → E) : inner ℝ (read W q) (read W d) = (a * b) * inner ℝ (read W u) (read W v) := by
    rw [hreadq, hreadd, real_inner_smul_left, real_inner_smul_right]
    ring
  let K := a ^ 2 * b ^ 2
  let S := ‖read M u‖ ^ 2 + ‖read M v‖ ^ 2
  have hK : 0 < K := by dsimp [K]; positivity
  have hT : ‖read M q‖ ^ 2 * b ^ 2 + ‖read M d‖ ^ 2 * a ^ 2 = S * K := by
    rw [hreadq, hreadd, norm_smul a, norm_smul b, Real.norm_eq_abs, Real.norm_eq_abs,
      abs_of_pos ha, abs_of_pos hb]
    dsimp [S, K]
    ring
  dsimp only
  change _ ↔ 0 < inner ℝ (read M q) (read M d) ∧ 2 * ρ ^ 2 * K < _ ∧ ρ ^ 2 * (_ - ρ ^ 2 * K) < _
  simp only [hin, mul_pos_iff_of_pos_left (mul_pos ha hb)]
  change _ ↔ _ ∧ 2 * ρ ^ 2 * K < ‖read M q‖ ^ 2 * b ^ 2 + ‖read M d‖ ^ 2 * a ^ 2 ∧ _
  rw [hT, mul_lt_mul_iff_left₀ hK]
  have h1 : ρ ^ 2 * (S * K - ρ ^ 2 * K) = (ρ ^ 2 * (S - ρ ^ 2)) * K := by ring
  have h2 : ((a * b) * inner ℝ (read M u) (read M v)) ^ 2 = (inner ℝ (read M u) (read M v)) ^ 2 * K := by
    dsimp [K]; ring
  rw [h1, h2, mul_lt_mul_iff_left₀ hK]
  exact unit_gram M u v hu hv ρ hρ

private theorem radial_inner {F : Type*} [NormedAddCommGroup F] [InnerProductSpace ℝ F]
    (y u : F) (hu : ‖u‖ = 1) (hr : ‖y‖ • u = y) : inner ℝ u y = ‖y‖ := by
  calc inner ℝ u y = inner ℝ u (‖y‖ • u) := congrArg _ hr.symm
       _ = _ := by rw [real_inner_smul_right, real_inner_self_eq_norm_sq, hu]; ring

private theorem unique_support (y u v : Output m) (hy : 0 < ‖y‖) (hu : ‖u‖ = 1)
    (hv : ‖v‖ = 1) (hvy : ‖y‖ • v = y) (huy : inner ℝ u y = ‖y‖) : u = v := by
  have hi : inner ℝ u (‖y‖ • v) = ‖y‖ := by rw [hvy]; exact huy
  rw [real_inner_smul_right] at hi
  have huv : inner ℝ u v = 1 := by
    apply (mul_left_cancel₀ hy.ne')
    simpa using hi
  have hz := norm_sub_sq_real u v
  rw [hu, hv, huv] at hz
  exact sub_eq_zero.mp (norm_eq_zero.mp (by nlinarith))

private theorem tight_rows (M W : Fin m → E) (a b : E) (hab : inner ℝ a b = 0)
    (haxes : ‖a‖ ^ 2 + ‖b‖ ^ 2 = 4) (R : ℝ) (hR : 0 < R)
    (hgap : ‖read M a‖ - ‖read M b‖ = 2 * R) (hmb : 0 < ‖read M b‖)
    (u v : Output m) (hu : ‖u‖ = 1) (hv : ‖v‖ = 1)
    (hpu : ‖read M a‖ • u = read M a) (hpv : ‖read M b‖ • v = read M b)
    (hw : ∑ i, ‖W i - M i‖ ^ 2 ≤ R ^ 2) (htie : ‖read W a‖ = ‖read W b‖) :
    ∀ i, M i - W i = (R / 2) • normal a b u (-v) i := by
  obtain ⟨z, hz, hzW⟩ := unitRadial (read W b) u hu
  let D := fun i => M i - W i
  let d' : PiLp 2 (fun _ : Fin m => E) := WithLp.toLp 2 D
  let n' : PiLp 2 (fun _ : Fin m => E) := WithLp.toLp 2 (normal a b u (-z))
  have hed : ‖d'‖ ^ 2 ≤ R ^ 2 := by
    rw [PiLp.norm_sq_eq_of_L2]
    simpa only [d', D, norm_sub_rev] using hw
  have hd' := (sq_le_sq₀ (norm_nonneg d') hR.le).mp hed
  have hn2 : ‖n'‖ ^ 2 = 4 := by
    rw [PiLp.norm_sq_eq_of_L2]
    change (∑ i, ‖normal a b u (-z) i‖ ^ 2) = 4
    rw [normal_energy a b hab, hu, norm_neg, hz, one_pow, one_mul, one_mul, haxes]
  have hn' : ‖n'‖ = 2 := by nlinarith [norm_nonneg n']
  have hdiff (x : E) : read D x = read M x - read W x := by ext i; exact inner_sub_left _ _ _
  have hdot : inner ℝ n' d' = ‖read M a‖ - inner ℝ u (read W a) -
      inner ℝ z (read M b) + ‖read W b‖ := by
    change (∑ i, inner ℝ (normal a b u (-z) i) (D i)) = _
    rw [← paired, hdiff, hdiff, inner_neg_left, inner_sub_right, inner_sub_right,
      radial_inner _ u hu hpu, radial_inner _ z hz hzW]
    ring
  have hzle := real_inner_le_norm z (read M b)
  have hule := real_inner_le_norm u (read W a)
  rw [hu, one_mul, htie] at hule
  rw [hz, one_mul] at hzle
  have hle := (real_inner_le_norm n' d').trans (mul_le_mul_of_nonneg_left hd' (norm_nonneg _))
  rw [hn'] at hle
  have equality : inner ℝ n' d' = 2 * R := by linarith
  have hzv := unique_support (read M b) z v hmb hz hv hpv (by linarith)
  have heq : d' = (R / 2) • n' := by
    apply sub_eq_zero.mp
    apply norm_eq_zero.mp
    have hs := norm_sub_sq_real d' ((R / 2) • n')
    rw [real_inner_smul_right, real_inner_comm n' d', equality, norm_smul, hn',
      Real.norm_eq_abs, abs_of_pos (by positivity)] at hs
    nlinarith [sq_nonneg ‖d' - (R / 2) • n'‖]
  intro i
  have hi := congrArg (fun y : PiLp 2 (fun _ : Fin m => E) => y i) heq
  change M i - W i = (R / 2) • normal a b u (-z) i at hi
  rwa [hzv] at hi

private theorem standard_directions (p n : Output m) (hp : 0 < ‖p‖) :
    ∃ u v : Output m, ‖u‖ = 1 ∧ ‖v‖ = 1 ∧ ‖p‖ • u = p ∧ ‖n‖ • v = n := by
  let u := ‖p‖⁻¹ • p
  have hu : ‖u‖ = 1 := by
    dsimp [u]; rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hp), inv_mul_cancel₀ hp.ne']
  obtain ⟨v, hv, hvn⟩ := unitRadial n u hu
  exact ⟨u, v, hu, hv, by dsimp [u]; rw [smul_smul, mul_inv_cancel₀ hp.ne', one_smul], hvn⟩

/-- Whenever `read M (q - d) ≠ 0`, the least-Frobenius-energy boundary edit achieving a tie is unique. -/
theorem nearest_tie_unique (M : Fin m → E) (q d : E) (hq : ‖q‖ = 1) (hd : ‖d‖ = 1)
    (hpos : 0 < inner ℝ (read M q) (read M d)) (hn : read M (q - d) ≠ 0) :
    let R := (‖read M (q + d)‖ - ‖read M (q - d)‖) / 2
    ∀ W Z : Fin m → E, (∑ i, ‖W i - M i‖ ^ 2) ≤ R ^ 2 → (∑ i, ‖Z i - M i‖ ^ 2) ≤ R ^ 2 →
      inner ℝ (read W q) (read W d) = 0 → inner ℝ (read Z q) (read Z d) = 0 → W = Z := by
  let a := q + d
  let b := q - d
  let R := (‖read M a‖ - ‖read M b‖) / 2
  obtain ⟨hab, haxes⟩ := axes q d hq hd
  have hgap : ‖read M b‖ < ‖read M a‖ := (sq_lt_sq₀ (norm_nonneg _) (norm_nonneg _)).mp
    (by dsimp [a, b]; linarith [polar M q d])
  have hR : 0 < R := by dsimp [R]; linarith
  obtain ⟨u, v, hu, hv, hpu, hpv⟩ := standard_directions (read M a) (read M b) ((norm_nonneg _).trans_lt hgap)
  have form (W : Fin m → E) (hw : ∑ i, ‖W i - M i‖ ^ 2 ≤ R ^ 2)
      (ht : inner ℝ (read W q) (read W d) = 0) :=
    tight_rows M W a b hab haxes R hR (by dsimp [R]; ring) (norm_pos_iff.mpr hn) u v hu hv hpu hpv hw
      ((sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp (by dsimp [a, b]; linarith [polar W q d]))
  dsimp only
  intro W Z hw hz tw tz
  funext i
  exact sub_right_inj.mp ((form W hw tw i).trans (form Z hz tz i).symm)

private theorem collinear_coefficients (a b h : E) (u v : Output m) (γ : Fin m → ℝ)
    (hab : inner ℝ a b = 0) (ha : 0 < ‖a‖) (hb : 0 < ‖b‖) (hu : ‖u‖ = 1)
    (t : ℝ) (ht : 0 < t) (hform : ∀ i, -(γ i • h) = t • normal a b u (-v) i) :
    ∃ c : ℝ, v = c • u := by
  let g : Output m := WithLp.toLp 2 γ
  let c := -(inner ℝ h a) / (t * ‖a‖ ^ 2)
  let e := inner ℝ h b / (t * ‖b‖ ^ 2)
  have hba : inner ℝ b a = 0 := (real_inner_comm _ _).trans hab
  have hcu : u = c • g := by
    ext i
    have hi := congrArg (fun x : E => inner ℝ x a) (hform i)
    simp only [inner_neg_left, real_inner_smul_left, normal, inner_add_left,
      real_inner_self_eq_norm_sq, hba, mul_zero, add_zero] at hi
    change u i = (-(inner ℝ h a) / (t * ‖a‖ ^ 2)) * γ i
    field_simp
    nlinarith only [hi]
  have hev : v = e • g := by
    ext i
    have hi := congrArg (fun x : E => inner ℝ x b) (hform i)
    simp only [inner_neg_left, real_inner_smul_left, normal, inner_add_left,
      real_inner_self_eq_norm_sq, hab, mul_zero, zero_add, PiLp.neg_apply] at hi
    change v i = (inner ℝ h b / (t * ‖b‖ ^ 2)) * γ i
    field_simp
    nlinarith only [hi]
  have hc : c ≠ 0 := by
    intro h
    rw [h, zero_smul] at hcu
    simp [hcu] at hu
  exact ⟨e / c, by rw [hev, hcu, smul_smul, div_mul_cancel₀ _ hc]⟩

/-- When `M(q + d)` and `M(q - d)` are linearly independent, every rank-one edit at the exact
unrestricted Frobenius tie radius still yields a strictly positive score. -/
theorem rank_one_positive_at_boundary (M : Fin m → E) (q d : E) (hq : ‖q‖ = 1) (hd : ‖d‖ = 1)
    (hpos : 0 < inner ℝ (read M q) (read M d))
    (hind : ¬ ∃ c : ℝ, read M (q - d) = c • read M (q + d)) :
    let R := (‖read M (q + d)‖ - ‖read M (q - d)‖) / 2
    ∀ (h : E) (γ : Fin m → ℝ), (∑ i, ‖γ i • h‖ ^ 2) ≤ R ^ 2 →
      let W := fun i => M i + γ i • h
      0 < inner ℝ (read W q) (read W d) := by
  let a := q + d
  let b := q - d
  let R := (‖read M a‖ - ‖read M b‖) / 2
  have hgap : ‖read M b‖ < ‖read M a‖ := (sq_lt_sq₀ (norm_nonneg _) (norm_nonneg _)).mp
    (by dsimp [a, b]; linarith [polar M q d])
  have hR : 0 < R := by dsimp [R]; linarith
  have hma := (norm_nonneg _).trans_lt hgap
  have hmb : 0 < ‖read M b‖ := norm_pos_iff.mpr (fun h => hind ⟨0, by simpa [b] using h⟩)
  obtain ⟨u, v, hu, hv, hpu, hpv⟩ := standard_directions (read M a) (read M b) hma
  obtain ⟨hab, haxes⟩ := axes q d hq hd
  dsimp only
  intro h γ he
  let W := fun i => M i + γ i • h
  change 0 < inner ℝ (read W q) (read W d)
  have hW : ∑ i, ‖W i - M i‖ ^ 2 ≤ R ^ 2 := by simpa [W] using he
  have hl := gap_bound M W q d hq hd R hR.le hW
  have hwgap : ‖read W b‖ ≤ ‖read W a‖ := by
    change ‖read M a‖ - ‖read M b‖ - 2 * R ≤ ‖read W a‖ - ‖read W b‖ at hl
    dsimp only [R] at hl
    linarith
  by_contra! hn
  have heq : ‖read W a‖ = ‖read W b‖ := by
    apply le_antisymm _ hwgap
    apply (sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)).mp
    dsimp [a, b]
    linarith [polar W q d]
  have hf := tight_rows M W a b hab haxes R hR (by dsimp [R]; ring) hmb u v hu hv hpu hpv hW heq
  have hnonzero (x : E) (hx : 0 < ‖read M x‖) : 0 < ‖x‖ := by
    apply norm_pos_iff.mpr
    rintro rfl
    have hh : read M (0 : E) = 0 := by ext i; change inner ℝ _ (0 : E) = 0; simp
    simp [hh] at hx
  obtain ⟨c, hc⟩ := collinear_coefficients a b h u v γ hab (hnonzero a hma)
    (hnonzero b hmb) hu (R / 2) (by positivity) (fun i => by simpa [W] using hf i)
  apply hind
  refine ⟨(‖read M b‖ * c) / ‖read M a‖, ?_⟩
  calc read M (q - d) = ‖read M b‖ • v := hpv.symm
       _ = (‖read M b‖ * c) • u := by rw [hc, smul_smul]
       _ = ((‖read M b‖ * c) / ‖read M a‖) • read M a := by
         conv_rhs => arg 2; rw [← hpu]
         rw [smul_smul, div_mul_cancel₀ _ hma.ne']

end TiedWeightRadius

/-! ## Section 5: Secular Equation & Exact Frobenius Distance to a Prescribed Tied Score -/

section TiedWeightTarget

/-- For positive axis weights and nominal radii, the secular equation for a prescribed tied score
has a unique root strictly between its two poles `-1 / A` and `1 / B`. -/
theorem unique_multiplier (A B U V c : ℝ) (hA : 0 < A) (hB : 0 < B)
    (hU : 0 < U) (hV : 0 < V) :
    ∃! t : ℝ, 0 < 1 + t * A ∧ 0 < 1 - t * B ∧ (U / (1 + t * A)) ^ 2 - (V / (1 - t * B)) ^ 2 = 4 * c := by
  let lo := -(1 / A)
  let hi := 1 / B
  let p := fun t : ℝ => U ^ 2 * (1 - t * B) ^ 2 - V ^ 2 * (1 + t * A) ^ 2 - 4 * c * (1 + t * A) ^ 2 * (1 - t * B) ^ 2
  have hlo : 1 + lo * A = 0 := by dsimp [lo]; field_simp; ring
  have hhi : 1 - hi * B = 0 := by dsimp [hi]; field_simp; ring
  have hlo0 : lo < 0 := neg_lt_zero.mpr (one_div_pos.mpr hA)
  have hhi0 : 0 < hi := one_div_pos.mpr hB
  have hpl : 0 < p lo := by
    dsimp only [p]; rw [hlo]; simp only [ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true,
      zero_pow, mul_zero, sub_zero, zero_mul]
    exact mul_pos (sq_pos_of_pos hU) (sq_pos_of_pos (by nlinarith [mul_neg_of_neg_of_pos hlo0 hB]))
  have hph : p hi < 0 := by
    dsimp only [p]; rw [hhi]; simp only [ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true,
      zero_pow, mul_zero, zero_sub, sub_zero, neg_lt_zero]
    exact mul_pos (sq_pos_of_pos hV) (sq_pos_of_pos (by positivity))
  have continuous : Continuous p := by dsimp only [p]; fun_prop
  obtain ⟨t, ht, hp⟩ := intermediate_value_Icc' (hlo0.le.trans hhi0.le)
    continuous.continuousOn (show 0 ∈ Set.Icc (p hi) (p lo) from ⟨hph.le, hpl.le⟩)
  have hlt : lo < t := lt_of_le_of_ne ht.1 (by rintro rfl; linarith)
  have hth : t < hi := lt_of_le_of_ne ht.2 (by rintro rfl; linarith)
  have hta : 0 < 1 + t * A := by linarith [mul_lt_mul_of_pos_right hlt hA]
  have htb : 0 < 1 - t * B := by linarith [mul_lt_mul_of_pos_right hth hB]
  have htroot : (U / (1 + t * A)) ^ 2 - (V / (1 - t * B)) ^ 2 = 4 * c := by
    dsimp only [p] at hp
    field_simp [hta.ne', htb.ne']
    linarith only [hp]
  refine ⟨t, ⟨hta, htb, htroot⟩, ?_⟩
  rintro s ⟨hsa, hsb, hs⟩
  have decrease (x y : ℝ) (hxy : x < y) (xa : 0 < 1 + x * A) (xb : 0 < 1 - x * B)
      (ya : 0 < 1 + y * A) (yb : 0 < 1 - y * B) :
      (U / (1 + y * A)) ^ 2 - (V / (1 - y * B)) ^ 2 < (U / (1 + x * A)) ^ 2 - (V / (1 - x * B)) ^ 2 := by
    have hu := div_lt_div_of_pos_left hU xa
      (show 1 + x * A < 1 + y * A by linarith [mul_lt_mul_of_pos_right hxy hA])
    have hv := div_lt_div_of_pos_left hV yb
      (show 1 - y * B < 1 - x * B by linarith [mul_lt_mul_of_pos_right hxy hB])
    exact sub_lt_sub ((sq_lt_sq₀ (div_pos hU ya).le (div_pos hU xa).le).mpr hu)
      ((sq_lt_sq₀ (div_pos hV xb).le (div_pos hV yb).le).mpr hv)
  rcases lt_trichotomy s t with h | h | h
  · linarith [decrease s t h hsa hsb hta htb]
  · exact h
  · linarith [decrease t s h hta htb hsa hsb]

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] {m : ℕ}

private theorem square_read (M : Fin m → E) (a : E) :
    ‖read M a‖ ^ 2 = ∑ i, (inner ℝ (M i) a) ^ 2 := EuclideanSpace.real_norm_sq_eq _

private theorem score_axes (M : Fin m → E) (q d : E) :
    ‖read M (q + d)‖ ^ 2 - ‖read M (q - d)‖ ^ 2 = 4 * inner ℝ (read M q) (read M d) := by
  have hp : read M (q + d) = read M q + read M d := by ext i; exact inner_add_right _ _ _
  have hn : read M (q - d) = read M q - read M d := by ext i; exact inner_sub_right _ _ _
  rw [hp, hn, norm_add_sq_real, norm_sub_sq_real]
  ring

private theorem regular_quadratic (h a b : E) (t : ℝ)
    (hp : 0 < 1 + t * ‖a‖ ^ 2) (hn : 0 < 1 - t * ‖b‖ ^ 2) :
    0 ≤ ‖h‖ ^ 2 + t * ((inner ℝ h a) ^ 2 - (inner ℝ h b) ^ 2) := by
  have cs (z : E) : (inner ℝ h z) ^ 2 ≤ ‖h‖ ^ 2 * ‖z‖ ^ 2 := by
    simpa [mul_pow] using
      (sq_le_sq₀ (abs_nonneg (inner ℝ h z)) (mul_nonneg (norm_nonneg h) (norm_nonneg z))).mpr
        (abs_real_inner_le_norm h z)
  rcases le_total 0 t with hpos | hneg
  · nlinarith only [mul_le_mul_of_nonneg_left (cs b) hpos,
      mul_nonneg hpos (sq_nonneg (inner ℝ h a)), mul_nonneg hn.le (sq_nonneg ‖h‖)]
  · nlinarith only [mul_le_mul_of_nonpos_left (cs a) hneg,
      mul_nonpos_of_nonpos_of_nonneg hneg (sq_nonneg (inner ℝ h b)),
      mul_nonneg hp.le (sq_nonneg ‖h‖)]

private theorem least_from_stationarity (M W Z : Fin m → E) (a b : E) (t : ℝ)
    (hp : 0 < 1 + t * ‖a‖ ^ 2) (hn : 0 < 1 - t * ‖b‖ ^ 2)
    (hs : ∀ i, W i - M i = -t • ((inner ℝ (W i) a) • a - (inner ℝ (W i) b) • b))
    (hlevel : ‖read Z a‖ ^ 2 - ‖read Z b‖ ^ 2 = ‖read W a‖ ^ 2 - ‖read W b‖ ^ 2) :
    ∑ i, ‖W i - M i‖ ^ 2 ≤ ∑ i, ‖Z i - M i‖ ^ 2 := by
  let H := fun i => Z i - W i
  have surplus (i : Fin m) :
      0 ≤ ‖Z i - M i‖ ^ 2 - ‖W i - M i‖ ^ 2 +
        t * ((inner ℝ (Z i) a) ^ 2 - (inner ℝ (Z i) b) ^ 2 - (inner ℝ (W i) a) ^ 2 + (inner ℝ (W i) b) ^ 2) := by
    have hrow : Z i - M i = (W i - M i) + H i := by dsimp [H]; abel
    have hz (x : E) : inner ℝ (Z i) x = inner ℝ (W i) x + inner ℝ (H i) x := by
      dsimp [H]; rw [inner_sub_left]; ring
    have dot : inner ℝ (W i - M i) (H i) = -t *
        ((inner ℝ (W i) a) * (inner ℝ (H i) a) - (inner ℝ (W i) b) * (inner ℝ (H i) b)) := by
      rw [hs i, real_inner_smul_left, inner_sub_left, real_inner_smul_left, real_inner_smul_left,
        real_inner_comm (H i) a, real_inner_comm (H i) b]
    rw [hrow, norm_add_sq_real, dot, hz a, hz b]
    linarith only [regular_quadratic (H i) a b t hp hn]
  have hsum := Finset.sum_nonneg (s := Finset.univ) (fun i _ => surplus i)
  simp only [Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum] at hsum
  simp only [square_read] at hlevel
  linarith only [hsum, congrArg (fun z : ℝ => t * z) hlevel]

/-- Exact minimum squared Frobenius displacement to achieve a prescribed tied inner product `c`. -/
theorem target_distance (M : Fin m → E) (q d : E) (hq : ‖q‖ = 1) (hd : ‖d‖ = 1) (c : ℝ) :
    let a := q + d
    let b := q - d
    let A := ‖a‖ ^ 2
    let B := ‖b‖ ^ 2
    let U := ‖read M a‖
    let V := ‖read M b‖
    0 < A → 0 < B → 0 < U → 0 < V →
    ∃ t : ℝ, 0 < 1 + t * A ∧ 0 < 1 - t * B ∧ (U / (1 + t * A)) ^ 2 - (V / (1 - t * B)) ^ 2 = 4 * c ∧
      IsLeast {s : ℝ | ∃ W : Fin m → E, (∑ i, ‖W i - M i‖ ^ 2) = s ∧ inner ℝ (read W q) (read W d) = c}
        ((U / (1 + t * A) - U) ^ 2 / A + (V / (1 - t * B) - V) ^ 2 / B) := by
  intro a b A B U V hA hB hU hV
  obtain ⟨t, ⟨hp, hn, hr⟩, _⟩ := unique_multiplier A B U V c hA hB hU hV
  refine ⟨t, hp, hn, hr, ?_⟩
  let p := 1 + t * A
  let n := 1 - t * B
  have hab : inner ℝ a b = 0 := by
    dsimp only [a, b]
    rw [inner_add_left, inner_sub_right, inner_sub_right, real_inner_self_eq_norm_sq,
      real_inner_self_eq_norm_sq, real_inner_comm d q, hq, hd]
    ring
  have hba := (real_inner_comm a b).trans hab
  let u := fun i => inner ℝ (M i) a / p
  let v := fun i => inner ℝ (M i) b / n
  let W := fun i => M i + (-t) • (u i • a - v i • b)
  have hp' : p ≠ 0 := hp.ne'
  have hn' : n ≠ 0 := hn.ne'
  have waz (i : Fin m) : inner ℝ (W i) a = u i := by
    dsimp only [W]
    rw [inner_add_left, real_inner_smul_left, inner_sub_left, real_inner_smul_left,
      real_inner_smul_left, real_inner_self_eq_norm_sq, hba, mul_zero, sub_zero]
    change inner ℝ (M i) a + -t * (inner ℝ (M i) a / p * A) = inner ℝ (M i) a / p
    field_simp [hp']
    dsimp only [p]; ring
  have wbz (i : Fin m) : inner ℝ (W i) b = v i := by
    dsimp only [W]
    rw [inner_add_left, real_inner_smul_left, inner_sub_left, real_inner_smul_left,
      real_inner_smul_left, real_inner_self_eq_norm_sq, hab, mul_zero, zero_sub]
    change inner ℝ (M i) b + -t * (-(inner ℝ (M i) b / n * B)) = inner ℝ (M i) b / n
    field_simp [hn']
    dsimp only [n]; ring
  have hu : (∑ i, (u i) ^ 2) = (U / p) ^ 2 := by
    simp only [u, U, div_pow, square_read, Finset.sum_div]
  have hv : (∑ i, (v i) ^ 2) = (V / n) ^ 2 := by
    simp only [v, V, div_pow, square_read, Finset.sum_div]
  have htie : inner ℝ (read W q) (read W d) = c := by
    have pol := score_axes W q d
    change ‖read W a‖ ^ 2 - ‖read W b‖ ^ 2 = _ at pol
    simp only [square_read, waz, wbz, hu, hv] at pol
    linarith only [pol, hr]
  have hs (i : Fin m) : W i - M i = -t • (u i • a - v i • b) := by dsimp only [W]; abel
  have he (i : Fin m) : ‖W i - M i‖ ^ 2 = t ^ 2 * ((u i) ^ 2 * A + (v i) ^ 2 * B) := by
    rw [hs, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs, norm_sub_sq_real, real_inner_smul_left,
      real_inner_smul_right, hab, mul_zero, mul_zero, mul_zero, sub_zero, norm_smul, norm_smul,
      mul_pow, mul_pow, Real.norm_eq_abs, Real.norm_eq_abs, sq_abs, sq_abs]
    dsimp only [A, B]; ring
  have cost : (∑ i, ‖W i - M i‖ ^ 2) = (U / p - U) ^ 2 / A + (V / n - V) ^ 2 / B := by
    simp only [he, ← Finset.mul_sum, Finset.sum_add_distrib, ← Finset.sum_mul, hu, hv]
    field_simp [hp', hn', hA.ne', hB.ne']
    dsimp only [p, n]; ring
  refine ⟨⟨W, cost, htie⟩, ?_⟩
  rintro s ⟨Z, rfl, hz⟩
  rw [← cost]
  apply least_from_stationarity M W Z a b t hp hn
  · simpa only [waz, wbz] using hs
  · change ‖read Z (q + d)‖ ^ 2 - ‖read Z (q - d)‖ ^ 2 = ‖read W (q + d)‖ ^ 2 - ‖read W (q - d)‖ ^ 2
    rw [score_axes, score_axes, hz, htie]

end TiedWeightTarget

/-! ## Section 6: Shared Rank-One Weight-Edit Quartic Gram Criterion & Planar Sharpness -/

section TiedRankOneGram

variable {E F : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [NormedAddCommGroup F] [InnerProductSpace ℝ F]

private def liftPair (a b : E) (s t : ℝ) : E :=
  (s / ‖a‖ ^ 2) • a + (t / ‖b‖ ^ 2) • b

private theorem lifted (a b : E) (hab : inner ℝ a b = 0) (ha : a ≠ 0) (hb : b ≠ 0)
    (s t : ℝ) :
    inner ℝ (liftPair a b s t) a = s ∧ inner ℝ (liftPair a b s t) b = t ∧
    ‖liftPair a b s t‖ ^ 2 = s ^ 2 / ‖a‖ ^ 2 + t ^ 2 / ‖b‖ ^ 2 := by
  have A := (norm_ne_zero_iff.mpr ha)
  have B := (norm_ne_zero_iff.mpr hb)
  have hba : inner ℝ b a = 0 := (real_inner_comm a b).trans hab
  simp only [liftPair, inner_add_left, real_inner_smul_left, real_inner_self_eq_norm_sq,
    hba, hab, mul_zero, zero_add, add_zero, norm_add_sq_real, real_inner_smul_right,
    norm_smul, Real.norm_eq_abs, mul_pow, sq_abs]
  constructor
  · field_simp
  constructor <;> field_simp

private theorem input_budget (a b h : E) (hab : inner ℝ a b = 0) (ha : a ≠ 0) (hb : b ≠ 0) :
    (inner ℝ h a) ^ 2 / ‖a‖ ^ 2 + (inner ℝ h b) ^ 2 / ‖b‖ ^ 2 ≤ ‖h‖ ^ 2 := by
  let s := inner ℝ h a
  let t := inner ℝ h b
  let v := liftPair a b s t
  have V : ‖v‖ ^ 2 = s ^ 2 / ‖a‖ ^ 2 + t ^ 2 / ‖b‖ ^ 2 := (lifted a b hab ha hb s t).2.2
  have I : inner ℝ h v = s ^ 2 / ‖a‖ ^ 2 + t ^ 2 / ‖b‖ ^ 2 := by
    dsimp only [v, liftPair]
    rw [inner_add_right, real_inner_smul_right, real_inner_smul_right]
    change _ * s + _ * t = _
    ring
  have D := sq_nonneg ‖h - v‖
  rw [norm_sub_sq_real, I, V] at D
  change s ^ 2 / ‖a‖ ^ 2 + t ^ 2 / ‖b‖ ^ 2 ≤ ‖h‖ ^ 2
  linarith

private theorem norm_sq_pair (p n : F) (s t : ℝ) :
    ‖s • p - t • n‖ ^ 2 = s ^ 2 * ‖p‖ ^ 2 + t ^ 2 * ‖n‖ ^ 2 - 2 * s * t * inner ℝ p n := by
  simp only [norm_sub_sq_real, real_inner_smul_left, real_inner_smul_right, norm_smul,
    Real.norm_eq_abs, mul_pow, sq_abs]
  ring

private theorem inner_minimizer (w : F) (unit : ∃ u : F, ‖u‖ = 1) :
    ∃ u : F, ‖u‖ = 1 ∧ inner ℝ w u = -‖w‖ := by
  obtain ⟨u, hu⟩ := unit
  by_cases zero : w = 0
  · exact ⟨u, hu, by simp [zero]⟩
  have hw := norm_pos_iff.mpr zero
  refine ⟨-(‖w‖⁻¹ • w), ?_, ?_⟩
  · rw [norm_neg, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hw), inv_mul_cancel₀ hw.ne']
  · rw [inner_neg_right, real_inner_smul_right, real_inner_self_eq_norm_sq]
    field_simp

private theorem expanded_rank1 (p n u : F) (s t : ℝ) (hu : ‖u‖ = 1) :
    ‖p + s • u‖ ^ 2 - ‖n + t • u‖ ^ 2 =
      ‖p‖ ^ 2 - ‖n‖ ^ 2 + s ^ 2 - t ^ 2 + 2 * inner ℝ (s • p - t • n) u := by
  simp only [norm_add_sq_real, inner_sub_left, real_inner_smul_left, real_inner_smul_right,
    norm_smul, Real.norm_eq_abs, mul_pow, sq_abs, hu]
  ring

private theorem support_iff (p n : F) (s t c : ℝ) (unit : ∃ u : F, ‖u‖ = 1) :
    (∀ u : F, ‖u‖ = 1 → c ≤ ‖p + s • u‖ ^ 2 - ‖n + t • u‖ ^ 2) ↔
      2 * ‖s • p - t • n‖ ≤ ‖p‖ ^ 2 - ‖n‖ ^ 2 + s ^ 2 - t ^ 2 - c := by
  constructor
  · intro h
    obtain ⟨u, hu, hw⟩ := inner_minimizer (s • p - t • n) unit
    have h' := h u hu
    rw [expanded_rank1 p n u s t hu, hw] at h'
    linarith
  · intro h u hu
    have C := real_inner_le_norm (-(s • p - t • n)) u
    rw [inner_neg_left, norm_neg, hu, mul_one] at C
    rw [expanded_rank1 p n u s t hu]
    linarith

private theorem signed_quartic (l base cross : ℝ) (hb : 0 ≤ base) (hc : 0 ≤ cross) :
    2 * Real.sqrt (base + cross) ≤ l ↔
    0 ≤ l ∧ 0 ≤ l ^ 2 - 4 * base ∧ (4 * cross) ^ 2 ≤ (l ^ 2 - 4 * base) ^ 2 := by
  have hrad : 0 ≤ base + cross := add_nonneg hb hc
  have hs := Real.sq_sqrt hrad
  have hnon : 0 ≤ 2 * Real.sqrt (base + cross) := by positivity
  have N : 0 ≤ 4 * cross := by positivity
  constructor
  · intro h
    have hl := hnon.trans h
    have h2 := (sq_le_sq₀ hnon hl).mpr h
    have R : 4 * cross ≤ l ^ 2 - 4 * base := by nlinarith only [h2, hs]
    exact ⟨hl, N.trans R, (sq_le_sq₀ N (N.trans R)).mpr R⟩
  · rintro ⟨hl, hr, h⟩
    have R := (sq_le_sq₀ N hr).mp h
    apply (sq_le_sq₀ hnon hl).mp
    nlinarith only [R, hs]

private def worst (p n : F) (x y : ℝ) : ℝ :=
  Real.sqrt (x ^ 2 * ‖p‖ ^ 2 + y ^ 2 * ‖n‖ ^ 2 + 2 * x * y * |inner ℝ p n|)

private theorem worst_sq (p n : F) (x y : ℝ) (hx : 0 ≤ x) (hy : 0 ≤ y) :
    (worst p n x y) ^ 2 = x ^ 2 * ‖p‖ ^ 2 + y ^ 2 * ‖n‖ ^ 2 + 2 * x * y * |inner ℝ p n| := by
  apply Real.sq_sqrt
  positivity

private theorem worst_attained (p n : F) (x y : ℝ) (hx : 0 ≤ x) (hy : 0 ≤ y) :
    ∃ t : ℝ, t ^ 2 = y ^ 2 ∧ ‖x • p - t • n‖ = worst p n x y := by
  have W := worst_sq p n x y hx hy
  have N : 0 ≤ worst p n x y := Real.sqrt_nonneg _
  by_cases hg : 0 ≤ inner ℝ p n
  · refine ⟨-y, by ring, ?_⟩
    apply (sq_eq_sq₀ (norm_nonneg _) N).mp
    rw [norm_sq_pair, W, abs_of_nonneg hg]
    ring
  · refine ⟨y, rfl, ?_⟩
    apply (sq_eq_sq₀ (norm_nonneg _) N).mp
    rw [norm_sq_pair, W, abs_of_nonpos (le_of_not_ge hg)]
    ring

private theorem worst_bound (p n : F) (s t y : ℝ) (ht : |t| ≤ y) :
    ‖s • p - t • n‖ ≤ worst p n |s| y := by
  have hy := (abs_nonneg t).trans ht
  have T := (sq_le_sq₀ (abs_nonneg t) hy).mpr ht
  rw [sq_abs] at T
  have sy := mul_le_mul_of_nonneg_left ht (abs_nonneg s)
  have cross := (neg_le_abs (s * t * inner ℝ p n)).trans
    (show |s * t * inner ℝ p n| ≤ |s| * y * |inner ℝ p n| by
      simpa only [abs_mul] using mul_le_mul_of_nonneg_right sy (abs_nonneg (inner ℝ p n)))
  have nonneg : 0 ≤ worst p n |s| y := Real.sqrt_nonneg _
  apply (sq_le_sq₀ (norm_nonneg _) nonneg).mp
  rw [norm_sq_pair, worst_sq p n |s| y (abs_nonneg s) hy, sq_abs]
  linarith only [mul_le_mul_of_nonneg_right T (sq_nonneg ‖n‖), cross]

private def criterion (A B U V G r c z : ℝ) : Prop :=
  let l := U - V - B * r ^ 2 + (A + B) * z - c
  let rem := l ^ 2 - 4 * (A * U * z + B * V * (r ^ 2 - z))
  0 ≤ l ∧ 0 ≤ rem ∧ 64 * A * B * G ^ 2 * z * (r ^ 2 - z) ≤ rem ^ 2

private theorem criterion_iff (p n : F) (A B r c z x y : ℝ) (hx : 0 ≤ x) (hy : 0 ≤ y)
    (X : x ^ 2 = A * z) (Y : y ^ 2 = B * (r ^ 2 - z)) :
    criterion A B (‖p‖ ^ 2) (‖n‖ ^ 2) (inner ℝ p n) r c z ↔
      2 * worst p n x y ≤ ‖p‖ ^ 2 - ‖n‖ ^ 2 + x ^ 2 - y ^ 2 - c := by
  let l := ‖p‖ ^ 2 - ‖n‖ ^ 2 + x ^ 2 - y ^ 2 - c
  let base := x ^ 2 * ‖p‖ ^ 2 + y ^ 2 * ‖n‖ ^ 2
  let cross := 2 * x * y * |inner ℝ p n|
  have S := signed_quartic l base cross (by dsimp [base]; positivity) (by dsimp [cross]; positivity)
  change _ ↔ 2 * Real.sqrt (base + cross) ≤ l
  rw [S]
  have L : l = ‖p‖ ^ 2 - ‖n‖ ^ 2 - B * r ^ 2 + (A + B) * z - c := by dsimp [l]; rw [X, Y]; ring
  have Q : base = A * ‖p‖ ^ 2 * z + B * ‖n‖ ^ 2 * (r ^ 2 - z) := by dsimp [base]; rw [X, Y]; ring
  have C : (4 * cross) ^ 2 = 64 * A * B * (inner ℝ p n) ^ 2 * z * (r ^ 2 - z) := by
    dsimp only [cross]
    simp only [mul_pow, sq_abs, X, Y]
    ring
  rw [L, Q, C]
  rfl

/-- Exact 1D budget-allocation quartic Gram criterion characterizing all shared rank-one edits
with norm at most `r` across orthogonal axes `a ⊥ b`. -/
theorem rank_one_quartic_gram (a b : E) (p n : F) (hab : inner ℝ a b = 0)
    (ha : a ≠ 0) (hb : b ≠ 0) (unit : ∃ u : F, ‖u‖ = 1) (r c : ℝ) (hr : 0 ≤ r) :
    let A := ‖a‖ ^ 2
    let B := ‖b‖ ^ 2
    let U := ‖p‖ ^ 2
    let V := ‖n‖ ^ 2
    let G := inner ℝ p n
    let L := fun z : ℝ => U - V - B * r ^ 2 + (A + B) * z - c
    let R := fun z : ℝ => (L z) ^ 2 - 4 * (A * U * z + B * V * (r ^ 2 - z))
    (∀ (h : E) (u : F), ‖h‖ ≤ r → ‖u‖ = 1 →
      c ≤ ‖p + (inner ℝ h a) • u‖ ^ 2 - ‖n + (inner ℝ h b) • u‖ ^ 2) ↔
    ∀ z ∈ Set.Icc (0 : ℝ) (r ^ 2), 0 ≤ L z ∧ 0 ≤ R z ∧ 64 * A * B * G ^ 2 * z * (r ^ 2 - z) ≤ (R z) ^ 2 := by
  change (∀ (h : E) (u : F), ‖h‖ ≤ r → ‖u‖ = 1 → _) ↔ ∀ z ∈ Set.Icc (0 : ℝ) (r ^ 2),
    criterion (‖a‖ ^ 2) (‖b‖ ^ 2) (‖p‖ ^ 2) (‖n‖ ^ 2) (inner ℝ p n) r c z
  let A := ‖a‖ ^ 2
  let B := ‖b‖ ^ 2
  have hA : 0 < A := sq_pos_of_pos (norm_pos_iff.mpr ha)
  have hB : 0 < B := sq_pos_of_pos (norm_pos_iff.mpr hb)
  constructor
  · intro safe z hz
    let x := Real.sqrt (A * z)
    let y := Real.sqrt (B * (r ^ 2 - z))
    have hx : 0 ≤ x := Real.sqrt_nonneg _
    have hy : 0 ≤ y := Real.sqrt_nonneg _
    have X : x ^ 2 = A * z := Real.sq_sqrt (mul_nonneg hA.le hz.1)
    have Y : y ^ 2 = B * (r ^ 2 - z) := Real.sq_sqrt (mul_nonneg hB.le (sub_nonneg.mpr hz.2))
    obtain ⟨t, T, N⟩ := worst_attained p n x y hx hy
    let h := liftPair a b x t
    obtain ⟨hs, ht, hv⟩ := lifted a b hab ha hb x t
    have fit : ‖h‖ ≤ r := by
      apply (sq_le_sq₀ (norm_nonneg _) hr).mp
      change ‖liftPair a b x t‖ ^ 2 ≤ _
      rw [hv]
      change x ^ 2 / A + t ^ 2 / B ≤ _
      rw [T, X, Y]
      field_simp
      linarith
    have allu (u : F) (hu : ‖u‖ = 1) := safe h u fit hu
    have H := (support_iff p n x t c unit).mp (by
      intro u hu
      simpa only [h, hs, ht] using allu u hu)
    rw [N, T] at H
    exact (criterion_iff p n A B r c z x y hx hy X Y).mpr H
  · intro good h u hh hu
    let s := inner ℝ h a
    let t := inner ℝ h b
    let z := s ^ 2 / A
    have hz : 0 ≤ z := div_nonneg (sq_nonneg _) hA.le
    have hbudget : z + t ^ 2 / B ≤ r ^ 2 :=
      (input_budget a b h hab ha hb).trans ((sq_le_sq₀ (norm_nonneg _) hr).mpr hh)
    have up : z ≤ r ^ 2 := by linarith [div_nonneg (sq_nonneg t) hB.le]
    let y := Real.sqrt (B * (r ^ 2 - z))
    have hy : 0 ≤ y := Real.sqrt_nonneg _
    have Y : y ^ 2 = B * (r ^ 2 - z) := Real.sq_sqrt (mul_nonneg hB.le (sub_nonneg.mpr up))
    have X : |s| ^ 2 = A * z := by dsimp [z]; rw [sq_abs]; field_simp
    have T : t ^ 2 ≤ y ^ 2 := by
      rw [Y, mul_comm]
      apply (div_le_iff₀ hB).mp
      linarith
    have small : |t| ≤ y := (sq_le_sq₀ (abs_nonneg _) hy).mp (by simpa only [sq_abs] using T)
    have H := (criterion_iff p n A B r c z |s| y (abs_nonneg s) hy X Y).mp (good z ⟨hz, up⟩)
    rw [sq_abs] at H
    apply (support_iff p n s t c unit).mpr _ u hu
    linarith [worst_bound p n s t y small]

private theorem edits_score {m : ℕ} (M : Fin m → E) (q d h : E) (v : Output m) :
    4 * inner ℝ (read (fun i => M i + v i • h) q) (read (fun i => M i + v i • h) d) =
      ‖read M (q + d) + (inner ℝ h (q + d)) • v‖ ^ 2 -
      ‖read M (q - d) + (inner ℝ h (q - d)) • v‖ ^ 2 := by
  let W := fun i => M i + v i • h
  have edited (y : E) : read W y = read M y + (inner ℝ h y) • v := by
    ext i
    change inner ℝ (M i + v i • h) y = inner ℝ (M i) y + inner ℝ h y * v i
    rw [inner_add_left, real_inner_smul_left, mul_comm (v i)]
  have add : read W (q + d) = read W q + read W d := by ext i; exact inner_add_right _ _ _
  have sub : read W (q - d) = read W q - read W d := by ext i; exact inner_sub_right _ _ _
  rw [← edited, ← edited, add, sub, norm_add_sq_real, norm_sub_sq_real]
  change 4 * inner ℝ (read W q) (read W d) = _
  ring

private theorem edit_energy {m : ℕ} (h : E) (v : Output m) :
    ∑ i, ‖v i • h‖ ^ 2 = ‖v‖ ^ 2 * ‖h‖ ^ 2 := by
  rw [EuclideanSpace.real_norm_sq_eq, Finset.sum_mul]
  simp only [norm_smul, Real.norm_eq_abs, mul_pow, sq_abs]

private theorem output_direction {m : ℕ} (v : Output (m + 1)) :
    ∃ u : Output (m + 1), ‖u‖ = 1 ∧ ‖v‖ • u = v := by
  by_cases hz : v = 0
  · exact ⟨EuclideanSpace.single 0 (1 : ℝ), by simp, by simp [hz]⟩
  have hp := norm_pos_iff.mpr hz
  refine ⟨‖v‖⁻¹ • v, ?_, ?_⟩
  · rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hp), inv_mul_cancel₀ hp.ne']
  · rw [smul_smul, mul_inv_cancel₀ hp.ne', one_smul]

/-- Operator-level rank-one weight-edit criterion: all row factorizations `M_i + g_i h` of
Frobenius norm `≤ r` satisfy `c ≤ ⟨W q, W d⟩` iff three explicit polynomials are nonnegative
on `[0, r²]`. -/
theorem operator_rank_one_score {m : ℕ} (M : Fin (m + 1) → E) (q d : E)
    (hq : ‖q‖ = 1) (hd : ‖d‖ = 1) (ha : q + d ≠ 0) (hb : q - d ≠ 0) (r c : ℝ) (hr : 0 ≤ r) :
    let a := q + d
    let b := q - d
    let A := ‖a‖ ^ 2
    let B := ‖b‖ ^ 2
    let U := ‖read M a‖ ^ 2
    let V := ‖read M b‖ ^ 2
    let G := inner ℝ (read M a) (read M b)
    let L := fun z : ℝ => U - V - B * r ^ 2 + (A + B) * z - 4 * c
    let R := fun z : ℝ => (L z) ^ 2 - 4 * (A * U * z + B * V * (r ^ 2 - z))
    (∀ (h : E) (g : Fin (m + 1) → ℝ), (∑ i, ‖g i • h‖ ^ 2) ≤ r ^ 2 →
      let W := fun i => M i + g i • h
      c ≤ inner ℝ (read W q) (read W d)) ↔
    ∀ z ∈ Set.Icc (0 : ℝ) (r ^ 2), 0 ≤ L z ∧ 0 ≤ R z ∧ 64 * A * B * G ^ 2 * z * (r ^ 2 - z) ≤ (R z) ^ 2 := by
  dsimp only
  have orth : inner ℝ (q + d) (q - d) = 0 := by
    rw [inner_add_left, inner_sub_right, inner_sub_right, real_inner_self_eq_norm_sq,
      real_inner_self_eq_norm_sq, real_inner_comm d q, hq, hd]
    ring
  have unit : ∃ u : Output (m + 1), ‖u‖ = 1 := ⟨EuclideanSpace.single 0 (1 : ℝ), by simp⟩
  have gram := rank_one_quartic_gram (q + d) (q - d) (read M (q + d)) (read M (q - d))
    orth ha hb unit r (4 * c) hr
  dsimp only at gram
  rw [← gram]
  constructor
  · intro raw h u hh hu
    have energy := edit_energy h u
    rw [hu, one_pow, one_mul] at energy
    have safe := raw h (fun i => u i) (energy.le.trans ((sq_le_sq₀ (norm_nonneg _) hr).mpr hh))
    have four := edits_score M q d h u
    dsimp only at safe
    linarith only [safe, four]
  · intro normalized h g energy
    let v : Output (m + 1) := WithLp.toLp 2 g
    obtain ⟨u, hu, radial⟩ := output_direction v
    have fit : ‖‖v‖ • h‖ ≤ r := by
      apply (sq_le_sq₀ (norm_nonneg _) hr).mp
      rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (norm_nonneg _), mul_pow, ← edit_energy]
      exact energy
    have same (x : E) : (inner ℝ (‖v‖ • h) x) • u = (inner ℝ h x) • v := by
      rw [real_inner_smul_left, mul_comm, ← smul_smul, radial]
    have safe := normalized (‖v‖ • h) u fit hu
    rw [same, same, ← edits_score] at safe
    change c ≤ inner ℝ (read (fun i => M i + v i • h) q) (read (fun i => M i + v i • h) d)
    linarith only [safe]

end TiedRankOneGram

section TiedRankOnePlane

/-- Signed column energies of a diagonal 2×2 map after a normalized rank-one outer-product edit. -/
def planeScore (a b x y u v h k : ℝ) : ℝ :=
  a * ((x + u * h) ^ 2 + (v * h) ^ 2) - b * ((u * k) ^ 2 + (y + v * k) ^ 2)

/-- Lower boundary as a function of the squared edit budget `z` allocated to the first axis. -/
def planeBoundary (a b x y r z : ℝ) : ℝ :=
  a * x ^ 2 - b * y ^ 2 - b * r ^ 2 + (a + b) * z - 2 * Real.sqrt (a ^ 2 * x ^ 2 * z + b ^ 2 * y ^ 2 * (r ^ 2 - z))

private theorem plane_expanded (a b x y u v h k : ℝ) (hu : u ^ 2 + v ^ 2 = 1) :
    planeScore a b x y u v h k =
      a * x ^ 2 - b * y ^ 2 + a * h ^ 2 - b * k ^ 2 + 2 * (u * (a * x * h) + v * (-b * y * k)) := by
  dsimp [planeScore]
  linear_combination (a * h ^ 2 - b * k ^ 2) * hu

private theorem plane_support_bound (u v p n : ℝ) (hu : u ^ 2 + v ^ 2 = 1) :
    -Real.sqrt (p ^ 2 + n ^ 2) ≤ u * p + v * n := by
  have hid : (u * p + v * n) ^ 2 + (v * p - u * n) ^ 2 = p ^ 2 + n ^ 2 := by
    linear_combination (p ^ 2 + n ^ 2) * hu
  have h := Real.sq_sqrt (show 0 ≤ p ^ 2 + n ^ 2 by positivity)
  have hb : |u * p + v * n| ≤ Real.sqrt (p ^ 2 + n ^ 2) := by
    apply (sq_le_sq₀ (abs_nonneg _) (Real.sqrt_nonneg _)).mp
    rw [sq_abs, h]
    linarith [sq_nonneg (v * p - u * n)]
  linarith [neg_abs_le (u * p + v * n)]

private theorem plane_supports (p n : ℝ) :
    ∃ u v : ℝ, u ^ 2 + v ^ 2 = 1 ∧ u * p + v * n = -Real.sqrt (p ^ 2 + n ^ 2) := by
  let R := Real.sqrt (p ^ 2 + n ^ 2)
  have hR : R ^ 2 = p ^ 2 + n ^ 2 := Real.sq_sqrt (by positivity)
  by_cases hz : R = 0
  · have hp : p = 0 := by nlinarith [sq_nonneg n]
    have hn : n = 0 := by nlinarith [sq_nonneg p]
    exact ⟨1, 0, by norm_num, by simp [hp, hn]⟩
  refine ⟨-p / R, -n / R, ?_, ?_⟩
  · field_simp [hz]
    linarith only [hR]
  · change _ = -R
    field_simp [hz]
    linarith only [hR]

private theorem supported_planeScore (a b x y h k : ℝ) :
    ∃ u v : ℝ, u ^ 2 + v ^ 2 = 1 ∧ planeScore a b x y u v h k =
      a * x ^ 2 - b * y ^ 2 + a * h ^ 2 - b * k ^ 2 - 2 * Real.sqrt (a ^ 2 * x ^ 2 * h ^ 2 + b ^ 2 * y ^ 2 * k ^ 2) := by
  obtain ⟨u, v, hu, hs⟩ := plane_supports (a * x * h) (-b * y * k)
  refine ⟨u, v, hu, ?_⟩
  rw [plane_expanded _ _ _ _ _ _ _ _ hu, hs]
  ring_nf

private theorem at_least_planeBoundary (a b x y r u v h k : ℝ) (hb : 0 ≤ b)
    (hu : u ^ 2 + v ^ 2 = 1) (hk : h ^ 2 + k ^ 2 ≤ r ^ 2) :
    planeBoundary a b x y r (h ^ 2) ≤ planeScore a b x y u v h k := by
  have hcs := plane_support_bound u v (a * x * h) (-b * y * k) hu
  have hrad : (a * x * h) ^ 2 + (-b * y * k) ^ 2 ≤ a ^ 2 * x ^ 2 * h ^ 2 + b ^ 2 * y ^ 2 * (r ^ 2 - h ^ 2) := by
    nlinarith only [mul_le_mul_of_nonneg_left hk (show 0 ≤ b ^ 2 * y ^ 2 by positivity)]
  have hs := Real.sqrt_le_sqrt hrad
  rw [plane_expanded _ _ _ _ _ _ _ _ hu]
  dsimp only [planeBoundary]
  linarith only [hcs, hs, mul_le_mul_of_nonneg_left hk hb]

/-- Every rank-one perturbation clears threshold `L` iff `planeBoundary` clears `L` on `[0, r²]`. -/
theorem rank_one_threshold_iff (a b x y r L : ℝ) (hb : 0 ≤ b) :
    (∀ u v h k : ℝ, u ^ 2 + v ^ 2 = 1 → h ^ 2 + k ^ 2 ≤ r ^ 2 → L ≤ planeScore a b x y u v h k) ↔
      ∀ z ∈ Set.Icc (0 : ℝ) (r ^ 2), L ≤ planeBoundary a b x y r z := by
  constructor
  · intro all z hz
    let h := Real.sqrt z
    let k := Real.sqrt (r ^ 2 - z)
    have hh : h ^ 2 = z := Real.sq_sqrt hz.1
    have hk : k ^ 2 = r ^ 2 - z := Real.sq_sqrt (sub_nonneg.mpr hz.2)
    obtain ⟨u, v, hu, hs⟩ := supported_planeScore a b x y h k
    have hl := all u v h k hu (by rw [hh, hk]; linarith)
    rw [hs, hh, hk] at hl
    dsimp only [planeBoundary]
    linarith only [hl]
  · intro all u v h k hu hk
    exact (all (h ^ 2) ⟨sq_nonneg _, by linarith [sq_nonneg k]⟩).trans
      (at_least_planeBoundary a b x y r u v h k hb hu hk)

/-- Explicit separation witness: on the diagonal map `(a, b, x, y) = (9, 16, 2, 1)` whose
unrestricted Frobenius first-tie radius is `2/5`, the exact rank-one first-tie radius is `1/2`. -/
theorem planted_rank_one_radius (r : ℝ) (hr : 0 ≤ r) :
    (∀ u v h k : ℝ, u ^ 2 + v ^ 2 = 1 → h ^ 2 + k ^ 2 ≤ r ^ 2 → 0 < planeScore 9 16 2 1 u v h k) ↔ r < 1 / 2 := by
  constructor
  · intro hall
    by_contra! hb
    have h := hall 0 1 0 (1 / 2) (by norm_num) (by nlinarith [mul_self_le_mul_self (by norm_num : (0 : ℝ) ≤ 1 / 2) hb])
    norm_num [planeScore] at h
  · intro hlt u v h k hu hk
    have hR : r ^ 2 < (1 / 2 : ℝ) ^ 2 := (sq_lt_sq₀ hr (by norm_num)).mpr hlt
    have hbound := at_least_planeBoundary 9 16 2 1 r u v h k (by norm_num) hu hk
    have hrad : 0 ≤ 9 ^ 2 * 2 ^ 2 * h ^ 2 + 16 ^ 2 * 1 ^ 2 * (r ^ 2 - h ^ 2) := by nlinarith [sq_nonneg h, sq_nonneg r]
    have hs : Real.sqrt (9 ^ 2 * 2 ^ 2 * h ^ 2 + 16 ^ 2 * 1 ^ 2 * (r ^ 2 - h ^ 2)) ≤ 8 + (17 / 4) * h ^ 2 := by
      apply (sq_le_sq₀ (Real.sqrt_nonneg _) (by positivity)).mp
      rw [Real.sq_sqrt hrad]
      nlinarith only [hR, sq_nonneg (h ^ 2)]
    dsimp only [planeBoundary] at hbound
    norm_num at hR hs hbound
    calc
      0 < 4 - 16 * r ^ 2 := by linarith only [hR]
      _ ≤ 20 - 16 * r ^ 2 + 25 * h ^ 2 - 2 * Real.sqrt (324 * h ^ 2 + 256 * (r ^ 2 - h ^ 2)) := by
        linarith only [hs, sq_nonneg h]
      _ ≤ planeScore 9 16 2 1 u v h k := by linarith only [hbound]

end TiedRankOnePlane

/-! ## Section 7: Unique Interior Budget Allocation under Nonzero Cross-Gram Coupling -/

section TiedRankOneAllocation

private def arc (l x : ℝ) := Real.sqrt (x * (l - x))
private def rad (l p q k x : ℝ) := p * x + q * (l - x) + k * arc l x

/-- Scalar lower boundary after removing the constant part of the rank-one score. -/
def floorAt (l p q d k x : ℝ) := d * x - 2 * Real.sqrt (rad l p q k x)

private theorem arc_sq (l x : ℝ) (hx : x ∈ Set.Icc (0 : ℝ) l) :
    (arc l x) ^ 2 = x * (l - x) := Real.sq_sqrt (mul_nonneg hx.1 (sub_nonneg.mpr hx.2))

private theorem rad_nonneg (l p q k x : ℝ) (hp : 0 ≤ p) (hq : 0 ≤ q) (hk : 0 ≤ k)
    (hx : x ∈ Set.Icc (0 : ℝ) l) : 0 ≤ rad l p q k x :=
  add_nonneg (add_nonneg (mul_nonneg hp hx.1) (mul_nonneg hq (sub_nonneg.mpr hx.2)))
    (mul_nonneg hk (Real.sqrt_nonneg _))

private theorem strict_mid (l p q d k x y : ℝ) (hp : 0 ≤ p) (hq : 0 ≤ q) (hk : 0 < k)
    (hx : x ∈ Set.Icc (0 : ℝ) l) (hy : y ∈ Set.Icc (0 : ℝ) l) (ne : x ≠ y) :
    2 * floorAt l p q d k ((x + y) / 2) < floorAt l p q d k x + floorAt l p q d k y := by
  let m := (x + y) / 2
  have hm : m ∈ Set.Icc (0 : ℝ) l := ⟨by dsimp [m]; linarith [hx.1, hy.1],
    by dsimp [m]; linarith [hx.2, hy.2]⟩
  have M := arc_sq l m hm
  have X := arc_sq l x hx
  have Y := arc_sq l y hy
  have semi : arc l x + arc l y < 2 * arc l m := by
    apply (sq_lt_sq₀ (show 0 ≤ arc l x + arc l y from add_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))
      (show 0 ≤ 2 * arc l m by exact mul_nonneg (by norm_num) (Real.sqrt_nonneg _))).mp
    dsimp only [m] at M ⊢
    nlinarith only [M, X, Y, sq_pos_of_ne_zero (sub_ne_zero.mpr ne), sq_nonneg (arc l x - arc l y)]
  have radGap : rad l p q k x + rad l p q k y < 2 * rad l p q k m := by
    have prod := mul_lt_mul_of_pos_left semi hk
    dsimp only [rad, m] at *
    linarith
  have Sx := Real.sq_sqrt (rad_nonneg l p q k x hp hq hk.le hx)
  have Sy := Real.sq_sqrt (rad_nonneg l p q k y hp hq hk.le hy)
  have Sm := Real.sq_sqrt (rad_nonneg l p q k m hp hq hk.le hm)
  have support : Real.sqrt (rad l p q k x) + Real.sqrt (rad l p q k y) <
      2 * Real.sqrt (rad l p q k m) := by
    apply (sq_lt_sq₀ (add_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))
      (by positivity)).mp
    nlinarith only [Sx, Sy, Sm, radGap, sq_nonneg (Real.sqrt (rad l p q k x) - Real.sqrt (rad l p q k y))]
  dsimp only [floorAt]
  dsimp only [m] at support
  linarith

private theorem left_improves (l p q d k : ℝ) (hl : 0 < l) (hp : 0 ≤ p) (hq : 0 ≤ q) (hk : 0 < k) :
    ∃ x ∈ Set.Ioo (0 : ℝ) l, floorAt l p q d k x < floorAt l p q d k 0 := by
  by_contra! contrary
  let n := Real.sqrt (q * l)
  let C := max 0 (4 * d * n - 4 * (p - q) + d ^ 2 * l)
  let den := 16 * k ^ 2 + C ^ 2
  let x := l * (8 * k ^ 2) / den
  have hden : 0 < den := by dsimp only [den]; positivity
  have hx : 0 < x := div_pos (by positivity) hden
  have xl : x < l := by
    apply (div_lt_iff₀ hden).mpr
    have H : 8 * k ^ 2 < den := by dsimp only [den]; nlinarith [sq_pos_of_pos hk, sq_nonneg C]
    exact mul_lt_mul_of_pos_left H hl
  have hxl : x ∈ Set.Icc (0 : ℝ) l := ⟨hx.le, xl.le⟩
  have bad := contrary x ⟨hx, xl⟩
  have Z : floorAt l p q d k 0 = -2 * n := by simp [floorAt, rad, arc, n]
  rw [Z] at bad
  have S := Real.sq_sqrt (rad_nonneg l p q k x hp hq hk.le hxl)
  have N : n ^ 2 = q * l := Real.sq_sqrt (mul_nonneg hq hl.le)
  have non : 0 ≤ 2 * Real.sqrt (rad l p q k x) := by positivity
  have B : 2 * Real.sqrt (rad l p q k x) ≤ d * x + 2 * n := by dsimp only [floorAt] at bad; linarith
  have b2 := (sq_le_sq₀ non (non.trans B)).mpr B
  have first : 4 * k * arc l x ≤ x * (4 * d * n - 4 * (p - q) + d ^ 2 * x) := by
    change (Real.sqrt (rad l p q k x)) ^ 2 = p * x + q * (l - x) + k * arc l x at S
    nlinarith only [b2, S, N]
  have cap : 4 * d * n - 4 * (p - q) + d ^ 2 * x ≤ C := by
    apply le_trans _ (le_max_right _ _)
    linarith only [mul_le_mul_of_nonneg_left xl.le (sq_nonneg d)]
  have bound := first.trans (mul_le_mul_of_nonneg_left cap hx.le)
  have nonneg : 0 ≤ 4 * k * arc l x := mul_nonneg (by positivity) (Real.sqrt_nonneg _)
  have b3 := (sq_le_sq₀ nonneg (nonneg.trans bound)).mpr bound
  rw [mul_pow, mul_pow, arc_sq l x hxl] at b3
  have cancel : 16 * k ^ 2 * (l - x) ≤ x * C ^ 2 := by
    apply (mul_le_mul_iff_of_pos_right hx).mp
    nlinarith only [b3]
  have exactX : x * den = l * (8 * k ^ 2) := div_mul_cancel₀ _ hden.ne'
  dsimp only [den] at exactX
  nlinarith only [cancel, exactX, mul_pos hl (sq_pos_of_pos hk)]

private theorem reflection (l p q d k x : ℝ) :
    floorAt l p q d k (l - x) = d * l + floorAt l q p (-d) k x := by
  have a : arc l (l - x) = arc l x := by simp [arc, mul_comm]
  have r : rad l p q k (l - x) = rad l q p k x := by simp only [rad, a, sub_sub_cancel]; ring
  simp only [floorAt, r]
  ring

private theorem attained (l p q d k : ℝ) (hl : 0 ≤ l) :
    ∃ z ∈ Set.Icc (0 : ℝ) l, ∀ t ∈ Set.Icc (0 : ℝ) l, floorAt l p q d k z ≤ floorAt l p q d k t := by
  have cont : ContinuousOn (floorAt l p q d k) (Set.Icc 0 l) := by
    unfold floorAt rad arc
    fun_prop
  obtain ⟨z, hz, hmin⟩ := isCompact_Icc.exists_isMinOn (Set.nonempty_Icc.mpr hl) cont
  exact ⟨z, hz, isMinOn_iff.mp hmin⟩

/-- Positive cross-Gram coupling `k > 0` forces a unique strictly interior minimizing budget
allocation `z ∈ (0, l)`, using nonzero energy along both input axes. -/
theorem unique_interior_allocation (l p q d k : ℝ) (hl : 0 < l) (hp : 0 ≤ p) (hq : 0 ≤ q) (hk : 0 < k) :
    ∃ z ∈ Set.Ioo (0 : ℝ) l, ∀ t ∈ Set.Icc (0 : ℝ) l, t ≠ z →
      floorAt l p q d k z < floorAt l p q d k t := by
  obtain ⟨z, hz, hmin⟩ := attained l p q d k hl.le
  have notLeft : z ≠ 0 := by
    rintro rfl
    obtain ⟨x, hx, better⟩ := left_improves l p q d k hl hp hq hk
    exact better.not_ge (hmin x ⟨hx.1.le, hx.2.le⟩)
  have notRight : z ≠ l := by
    rintro rfl
    obtain ⟨x, hx, better⟩ := left_improves z q p (-d) k hl hq hp hk
    have compare := hmin (z - x) ⟨by linarith [hx.2], by linarith [hx.1]⟩
    have left := reflection z p q d k 0
    rw [sub_zero] at left
    rw [left, reflection] at compare
    linarith
  refine ⟨z, ⟨lt_of_le_of_ne hz.1 notLeft.symm, lt_of_le_of_ne hz.2 notRight⟩, ?_⟩
  intro t ht ne
  have strict := strict_mid l p q d k t z hp hq hk ht hz ne
  have base := hmin ((t + z) / 2) ⟨by linarith [ht.1, hz.1], by linarith [ht.2, hz.2]⟩
  linarith

/-- Strictly increasing the cross-Gram coupling magnitude strictly lowers the global worst-case
rank-one score floor. -/
theorem strict_cross_gram_floor (l p q d k₁ k₂ : ℝ) (hl : 0 < l) (hp : 0 ≤ p) (hq : 0 ≤ q)
    (hk : 0 ≤ k₁) (hmore : k₁ < k₂) : ∃ z ∈ Set.Ioo (0 : ℝ) l, ∀ t ∈ Set.Icc (0 : ℝ) l,
      floorAt l p q d k₂ z < floorAt l p q d k₁ t := by
  obtain ⟨z, hz, unique⟩ := unique_interior_allocation l p q d k₂ hl hp hq (hk.trans_lt hmore)
  refine ⟨z, hz, ?_⟩
  intro t ht
  have hArc : 0 ≤ arc l t := Real.sqrt_nonneg _
  have relation : rad l p q k₁ t ≤ rad l p q k₂ t := by
    unfold rad
    linarith only [mul_le_mul_of_nonneg_right hmore.le hArc]
  by_cases ne : t = z
  · subst t
    have pos : 0 < arc l z := Real.sqrt_pos.mpr (mul_pos hz.1 (sub_pos.mpr hz.2))
    have gt : rad l p q k₁ z < rad l p q k₂ z := by
      unfold rad
      linarith only [mul_lt_mul_of_pos_right hmore pos]
    have strict := Real.sqrt_lt_sqrt (rad_nonneg l p q k₁ z hp hq hk ht) gt
    unfold floorAt
    linarith
  · have U := unique t ht ne
    have le := Real.sqrt_le_sqrt relation
    unfold floorAt at U ⊢
    linarith

end TiedRankOneAllocation

end
end StandaloneProofs.ModelEditingAndSafety.BilinearTwoBallWarrantyAndTiedRankOneEdits
