import Mathlib

/-!
# Higham Floating-Point Cancellation-Flip Sharpness, Reduction-Tree Invariance & Bit-Exact Error-Free Summation

A self-contained Lean 4 formalization of:
1. **Sharp Higham Summation & Coupled Adversarial-Rounding Cancellation-Flip Laws:**
   - First-principles proof of Higham's Lemma 3.1 (`higham_lemma_3_1`: `(1 + u)^n - 1 ≤ γ_n(u)`)
     and order-independent binary summation tree error bounds (`roundedEval_higham_bound`).
   - Exact necessary-and-sufficient (`↔`) sign-preservation thresholds for rounding-only errors
     (`rounding_only_sharp_iff`: `γ * (2 * CS - 1) < 1`), conservative coupled box envelopes
     (`coupled_box_sharp_iff`), and the strictly sharper realized-mass hyperbolic velocity-addition
     law (`coupled_realized_sharp_iff`: `((ε + γ) / (1 + ε * γ)) * (2 * CS - 1) < 1`) with exact
     quantitative slack `2 * ε * γ * posMass` (`coupled_realized_slack_gap`).
   - Balanced `(+c, -c)` cancellation-injection format separation (`format_separation_by_cancellation_injection`,
     `bf16_vs_fp32_silent_flip`).
2. **Zero-Relaxation-Gap Reduction-Tree Interval Enclosure & Native `binary32` Hardware-Flip Witnesses:**
   - Recursive tree interval bounds `[treeLo u T, treeHi u T]` on arbitrary binary summation trees
     with constructive attainment of both endpoints (`evalDelta_mem_treeInterval`,
     `exists_validDelta_eq_treeLo`, `exists_validDelta_eq_treeHi`, `all_trees_hardware_invariant_iff`).
   - Two unconditional native IEEE-754 `Binary32.project` hardware-flip witnesses:
     parenthesization sign flip (`binary32_parenthesization_sign_flip`) and FMA-toggle argmax flip
     (`binary32_fma_toggle_argmax_flip`).
3. **Sharp Bit-Exact Standard Model, Error-Free Transformations & Lange–Rump Tree Bound:**
   - Optimal Jeannerod–Rump `u / (1 + u)` relative rounding error bound across every binary format
     (`roundMag_relErr_sharp`, exact equality set `roundMag_relErr_eq_iff`, constant optimality
     `relErr_const_optimal`), Higham's second standard model (`roundMag_relErr_result`), and the
     `ufp` form (`roundMag_err_ufp`).
   - Monotonicity, idempotence, nearest-point optimality, and the min property (`rn_add_min`).
   - Error-free transformations in every binary format: representable addition error (`rep_add_err`),
     Dekker's `Fast2Sum` (`fast2sum`) with ordering-necessity counterexample (`fp4_fast2sum_needs_order`),
     Sterbenz's Lemma (`sterbenz`), and branch-free six-rounding `TwoSum` (`two_sum`).
   - Bit-exact summation trees (`flTree`) as optimal `RoundedEval (u / (1 + u))` traces
     (`flTree_roundedEval_iff`, `flTree_higham_bound`, `flTree_safe_margin`), the any-order
     Lange–Rump bound in the strictly sharper form `(n - 1) * u / (1 + u)` (`flTree_rump_bound`,
     `flTree_rump_bound_real`), and the `binary32` projection corollary with overflow counterexample
     (`binary32_project_relErr`, `binary32_project_relErr_needs_finite`).

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **IEEE Std 754-2019**, *IEEE Standard for Floating-Point Arithmetic* (revision of IEEE Std
    754-2008): `binary32`, subnormal seam, round-to-nearest ties-to-even (RNE), and fused vs.
    unfused multiply-add semantics.
  - **Nicholas J. Higham**, *Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM, 2002
    (Chapters 2–4: eqs. (2.4)–(2.5) standard models, Lemma 3.1 `γ_n = n u / (1 - n u)`, and
    order-independent summation error bounds).
  - **Claude-Pierre Jeannerod & Siegfried M. Rump**, "On relative errors of floating-point
    operations: optimal bounds and applications," *Mathematics of Computation* 87(310):803–819,
    2018 (optimal `u / (1 + u)` relative rounding error bound).
  - **Siegfried M. Rump, Takeshi Ogita & Shin'ichi Oishi**, "Accurate floating-point summation,
    part I: faithful rounding," *SIAM Journal on Scientific Computing* 31(1):189–224, 2008 (`ufp`
    error calculus).
  - **Marko Lange & Siegfried M. Rump**, "Error estimates for the summation of real numbers with
    application to floating-point summation," *BIT Numerical Mathematics* 57:927–941, 2017
    (any-order `(n - 1) u` summation estimates without `O(u^2)` terms).
  - **T. J. Dekker**, "A floating-point technique for extending the available precision,"
    *Numerische Mathematik* 18(3):224–242, 1971 (`Fast2Sum`).
  - **Ole Møller**, "Quasi double-precision in floating point addition," *BIT Numerical
    Mathematics* 5:37–50, 1965; and **Donald E. Knuth**, *The Art of Computer Programming*, Vol. 2:
    *Seminumerical Algorithms*, 3rd ed., Addison-Wesley, 1997, Section 4.2.2 (`TwoSum`).
  - **Pat H. Sterbenz**, *Floating-Point Computation*, Prentice-Hall, 1974 (Sterbenz's Lemma).
  - **Gerd Bohlender, Peter Kornerup, David W. Matula & Wolfgang V. Walter**, "Semantics for exact
    floating point operations," *Proceedings of the 10th IEEE Symposium on Computer Arithmetic
    (ARITH 1991)*, pp. 22–26, 1991; and **Sylvie Boldo & Marc Daumas**, "Representable correcting
    terms for possibly underflowing floating point operations," *ARITH 2003*, pp. 79–86, 2003.

## Scope & Non-Claims

- The cancellation-flip biconditionals (`rounding_only_sharp_iff`, `coupled_box_sharp_iff`,
  `coupled_realized_sharp_iff`) prove exact `↔` sharpness over Higham's *relative-error envelope
  class* (worst-case rounding perturbation inside `|flSum - s| ≤ γ ∑ |f_i|`), not bit-exact
  sharpness for a single deterministic hardware reduction order; deterministic IEEE-754 evaluation
  is separately addressed by `flTree` and the native `Binary32.project` witnesses
  (`binary32_parenthesization_sign_flip`, `binary32_fma_toggle_argmax_flip`).
- `bf16_vs_fp32_silent_flip` constructs a balanced `(+c, -c)` cancellation pair that preserves exact
  real sums and stays strictly positive across every value in the `fp32` envelope while breaching
  the `bf16` envelope.
- `FloatFormat.roundMag` and `rn` model binary IEEE-754 RNE arithmetic on integer tick grids with
  an unbounded exponent (`NaN`, `±Inf`, non-RNE rounding modes, and IEEE exception flags are not
  modeled); finite-range overflow for `binary32` is explicitly enforced in `binary32_project_relErr`
  and witnessed necessary by `binary32_project_relErr_needs_finite`.
- `flTree_rump_bound` proves the Lange–Rump bound for arbitrary integer-tick leaves and attains
  equality at `n = 2` (`flTree_rump_bound_attained`); sharpness for `n ≥ 3` leaves is not claimed.
-/

set_option autoImplicit false

open scoped BigOperators

namespace StandaloneProofs.FloatingPointVerification.HighamFloatCancellationAndReductionTreeInvariance

/-! ## Section 1: Self-Contained `Binary32` & `FloatFormat` Tick-Rounding Foundation -/

namespace Binary32

def exponent (w : ℕ) : ℕ := w / 2 ^ 23 % 256
def significand (w : ℕ) : ℕ := (if exponent w = 0 then 0 else 2 ^ 23) + w % 2 ^ 23
def magnitude (w : ℕ) : ℕ := significand w * 2 ^ (exponent w - 1)
def signedMagnitude (negative : Bool) (n : ℕ) : ℤ := if negative then -(n : ℤ) else n
def ticks (w : ℕ) : ℤ := signedMagnitude (decide (w / 2 ^ 31 % 2 = 1)) (magnitude w)
def finite (w : ℕ) : Prop := w < 2 ^ 32 ∧ exponent w < 255
instance (w : ℕ) : Decidable (finite w) := inferInstanceAs (Decidable (_ ∧ _))

def shift (n : ℕ) : ℕ := n.log2 - 23
def step (n : ℕ) : ℕ := 2 ^ (shift n)
def roundMag (n : ℕ) : ℕ :=
  let s := step n
  let q := n / s
  let r := n % s
  (if s < 2 * r ∨ (s = 2 * r ∧ q % 2 = 1) then q + 1 else q) * s

@[simp] theorem natAbs_signedMagnitude (negative : Bool) (n : ℕ) :
    (signedMagnitude negative n).natAbs = n := by cases negative <;> simp [signedMagnitude]

abbrev FiniteWord := Bool × Fin 0x7f800000

def wordTicks (w : FiniteWord) : ℤ := signedMagnitude w.1 (magnitude w.2.val)
noncomputable def realValue (w : FiniteWord) : ℝ := (wordTicks w : ℝ) / 2 ^ 149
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

noncomputable def nearestWord (x : ℝ) : FiniteWord := Classical.choose (nearestEven_exists x)
noncomputable def project (x : ℝ) : ℝ := realValue (nearestWord x)

theorem nearestWord_spec (x : ℝ) : Nearest x (nearestWord x) ∧
    ((∃ v, Nearest x v ∧ evenSignificand v) → evenSignificand (nearestWord x)) :=
  Classical.choose_spec (nearestEven_exists x)

theorem nearest_selector_monotone {α : Type*} (value : α → ℝ) (choose : ℝ → α)
    (hne : ∀ x w, (value (choose x) - x) ^ 2 ≤ (value w - x) ^ 2) :
    Monotone (fun x => value (choose x)) := by
  intro x y hxy
  rcases hxy.lt_or_eq with h | rfl
  · by_contra! hrev
    have h₁ := hne x (choose y)
    have h₂ := hne y (choose x)
    nlinarith [mul_pos (sub_pos.mpr h) (sub_pos.mpr hrev)]
  · exact le_rfl

theorem project_monotone : Monotone project :=
  nearest_selector_monotone realValue nearestWord (fun x => (nearestWord_spec x).1)

@[simp] theorem project_fixes_word (w : FiniteWord) : project (realValue w) = realValue w := by
  have h := (nearestWord_spec (realValue w)).1 w
  change (project (realValue w) - realValue w) ^ 2 ≤ (realValue w - realValue w) ^ 2 at h
  have hz : (project (realValue w) - realValue w) ^ 2 = 0 :=
    le_antisymm (by simpa using h) (sq_nonneg _)
  exact sub_eq_zero.mp (sq_eq_zero_iff.mp hz)

structure Adjacent (l r : FiniteWord) : Prop where
  lt : realValue l < realValue r
  outside : ∀ v, realValue v ≤ realValue l ∨ realValue r ≤ realValue v

theorem nearest_midpoint_iff {l r : FiniteWord} (adj : Adjacent l r) (w : FiniteWord) :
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

theorem project_midpoint_of_left_even {l r : FiniteWord} (adj : Adjacent l r)
    (hl : evenSignificand l) (hr : ∀ w, realValue w = realValue r → ¬ evenSignificand w) :
    project ((realValue l + realValue r) / 2) = realValue l := by
  let x := (realValue l + realValue r) / 2
  obtain ⟨hn, he⟩ := nearestWord_spec x
  have hlmin : Nearest x l := (nearest_midpoint_iff adj l).mpr (Or.inl rfl)
  rcases (nearest_midpoint_iff adj _).mp hn with h | h
  · exact h
  · exact False.elim ((hr _ h) (he ⟨l, hlmin, hl⟩))

theorem project_midpoint_of_right_even {l r : FiniteWord} (adj : Adjacent l r)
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

theorem unsigned_magnitude_strict : StrictMono (fun i : Fin 0x7f800000 => magnitude i.val) := by
  intro i j h
  change magnitude i.val < magnitude j.val
  rw [extended_eq i.isLt, extended_eq j.isLt]
  exact extended_strict h

theorem positive_value_strict : StrictMono (fun i : Fin 0x7f800000 => realValue (false, i)) := by
  intro i j h
  have hm := unsigned_magnitude_strict h
  change (magnitude i.val : ℝ) / 2 ^ 149 < (magnitude j.val : ℝ) / 2 ^ 149
  exact (div_lt_div_iff_of_pos_right (by positivity)).mpr (by exact_mod_cast hm)

theorem positive_value_nonneg (i : Fin 0x7f800000) : 0 ≤ realValue (false, i) := by
  change 0 ≤ (magnitude i.val : ℝ) / 2 ^ 149
  positivity

theorem negative_value (i : Fin 0x7f800000) : realValue (true, i) = -realValue (false, i) := by
  simp [realValue, wordTicks, signedMagnitude, neg_div]

@[simp] theorem abs_realValue (w : FiniteWord) : |realValue w| = realValue (false, w.2) := by
  obtain ⟨sign, i⟩ := w
  cases sign <;> simp [negative_value, abs_of_nonneg (positive_value_nonneg i)]

theorem magnitude_rank_eq_of_value_eq {u v : FiniteWord} (h : realValue u = realValue v) :
    u.2 = v.2 :=
  positive_value_strict.injective (by simpa only [abs_realValue] using congrArg abs h)

theorem positive_adjacent (i : ℕ) (hi : i + 1 < 0x7f800000) :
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

theorem positive_midpoint (i : ℕ) (hi : i + 1 < 0x7f800000) :
    let lo : FiniteWord := (false, ⟨i, by omega⟩)
    let up : FiniteWord := (false, ⟨i + 1, hi⟩)
    project ((realValue lo + realValue up) / 2) =
      if i % 2 = 0 then realValue lo else realValue up := by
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

def flipSign (w : FiniteWord) : FiniteWord := (!w.1, w.2)

@[simp] theorem realValue_flipSign (w : FiniteWord) : realValue (flipSign w) = -realValue w := by
  obtain ⟨sign, i⟩ := w
  cases sign <;> simp [flipSign, negative_value]

theorem Adjacent.flip {l r : FiniteWord} (adj : Adjacent l r) :
    Adjacent (flipSign r) (flipSign l) := by
  constructor
  · simpa using neg_lt_neg adj.lt
  · intro v
    rcases adj.outside (flipSign v) with h | h <;> simp only [realValue_flipSign] at h ⊢
    · exact Or.inr (by linarith)
    · exact Or.inl (by linarith)

theorem project_in_bracket {l r : FiniteWord} (adj : Adjacent l r) {x : ℝ}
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

theorem negative_midpoint (i : ℕ) (hi : i + 1 < 0x7f800000) :
    let more : FiniteWord := (true, ⟨i + 1, hi⟩)
    let less : FiniteWord := (true, ⟨i, by omega⟩)
    project ((realValue more + realValue less) / 2) =
      if i % 2 = 0 then realValue less else realValue more := by
  dsimp only
  have adj := (positive_adjacent i hi).flip
  by_cases h : i % 2 = 0
  · rw [if_pos h]
    apply project_midpoint_of_right_even adj h
    intro w he
    have hw := congrArg Fin.val (magnitude_rank_eq_of_value_eq he)
    change w.2.val % 2 ≠ 0
    change w.2.val = i + 1 at hw
    omega
  · rw [if_neg h]
    apply project_midpoint_of_left_even adj (show (i + 1) % 2 = 0 by omega)
    intro w he
    have hw := congrArg Fin.val (magnitude_rank_eq_of_value_eq he)
    change w.2.val % 2 ≠ 0
    change w.2.val = i at hw
    omega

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

theorem project_negative_cell (i : ℕ) (hi : i + 1 < 0x7f800000) (x : ℝ) :
    let lo : FiniteWord := (true, ⟨i + 1, hi⟩)
    let up : FiniteWord := (true, ⟨i, by omega⟩)
    realValue lo ≤ x → x ≤ realValue up →
    project x = if 2 * x < realValue lo + realValue up then realValue lo
      else if realValue lo + realValue up < 2 * x then realValue up
      else if i % 2 = 0 then realValue up else realValue lo := by
  intro lo up hl hu
  have h := project_in_bracket (positive_adjacent i hi).flip hl hu
  change project x = if 2 * x < realValue lo + realValue up then realValue lo
    else if realValue lo + realValue up < 2 * x then realValue up
    else project ((realValue lo + realValue up) / 2) at h
  rw [negative_midpoint i hi] at h
  exact h

def lowCode (n : ℕ) : ℕ := shift n * 2 ^ 23 + n / step n
theorem step_pos (n : ℕ) : 0 < step n := by unfold step; positivity

theorem magnitude_code {e m : ℕ} (he : e < 256) (hm : m < 2 ^ 23) :
    magnitude (e * 2 ^ 23 + m) = ((if e = 0 then 0 else 2 ^ 23) + m) * 2 ^ (e - 1) := by
  have hx : exponent (e * 2 ^ 23 + m) = e := by
    unfold exponent
    rw [Nat.add_comm, Nat.add_mul_div_right _ _ (by positivity), Nat.div_eq_of_lt hm,
      Nat.zero_add, Nat.mod_eq_of_lt he]
  have hy : (e * 2 ^ 23 + m) % 2 ^ 23 = m := by
    rw [Nat.add_comm, Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt hm]
  unfold magnitude significand
  rw [hx, hy]

theorem magnitude_small {k : ℕ} (hk : k < 2 ^ 24) : magnitude k = k := by
  by_cases hs : k < 2 ^ 23
  · simpa using magnitude_code (e := 0) (m := k) (by norm_num) hs
  · have h := magnitude_code (e := 1) (m := k - 2 ^ 23) (by norm_num) (by omega)
    rw [show 1 * 2 ^ 23 + (k - 2 ^ 23) = k by omega] at h
    rw [h]; simp only [one_ne_zero, if_false, Nat.sub_self, pow_zero, Nat.mul_one]; omega

theorem shift_eq_zero {n : ℕ} (h : n < 2 ^ 24) : shift n = 0 := by
  unfold shift
  by_cases hn : n = 0
  · subst hn; rfl
  · have := (Nat.log2_lt hn).2 h; omega

theorem div_step_lt (n : ℕ) : n / step n < 2 ^ 24 := by
  by_cases hn : n = 0
  · subst hn; simp
  have hlt : n < 2 ^ (n.log2 + 1) := Nat.lt_log2_self
  have h : n < 2 ^ 24 * step n := by
    unfold step shift
    by_cases hL : n.log2 ≤ 23
    · rw [show n.log2 - 23 = 0 by omega, pow_zero, Nat.mul_one]
      exact hlt.trans_le (Nat.pow_le_pow_right (by decide) (by omega))
    · rwa [← pow_add, show 24 + (n.log2 - 23) = n.log2 + 1 by omega]
  exact (Nat.div_lt_iff_lt_mul (step_pos n)).2 h

theorem le_div_step {n : ℕ} (h : 2 ^ 23 ≤ n) : 2 ^ 23 ≤ n / step n := by
  have hn : n ≠ 0 := by positivity
  have hL : 23 ≤ n.log2 := (Nat.le_log2 hn).2 h
  have hm : 2 ^ 23 * step n ≤ n := by
    unfold step shift
    rw [← pow_add, show 23 + (n.log2 - 23) = n.log2 by omega]
    exact Nat.log2_self_le hn
  exact (Nat.le_div_iff_mul_le (step_pos n)).2 hm

theorem lowCode_mod (n : ℕ) : lowCode n % 2 = n / step n % 2 := by unfold lowCode; omega
theorem lowCode_lt {n : ℕ} (h : shift n ≤ 253) : lowCode n < 0x7f800000 := by
  have hq := div_step_lt n; unfold lowCode; omega

theorem magnitude_lowCode {n : ℕ} (h : shift n ≤ 253) :
    magnitude (lowCode n) = n / step n * step n := by
  by_cases hn : n < 2 ^ 23
  · have h0 : shift n = 0 := shift_eq_zero (by omega)
    have hs : step n = 1 := by simp [step, h0]
    rw [lowCode, h0, hs, Nat.div_one, Nat.mul_one, Nat.zero_mul, Nat.zero_add]
    exact magnitude_small (by omega)
  · have hq1 := le_div_step (n := n) (by omega)
    have hq2 := div_step_lt n
    have hc : lowCode n = (shift n + 1) * 2 ^ 23 + (n / step n - 2 ^ 23) := by
      unfold lowCode; rw [Nat.add_mul]; omega
    rw [hc, magnitude_code (by omega) (by omega), if_neg (Nat.add_one_ne_zero _),
      Nat.add_sub_cancel, Nat.add_sub_of_le hq1]
    rfl

theorem magnitude_lowCode_succ {n : ℕ} (h : shift n ≤ 253) :
    magnitude (lowCode n + 1) = (n / step n + 1) * step n := by
  by_cases hn : n < 2 ^ 23
  · have h0 : shift n = 0 := shift_eq_zero (by omega)
    have hs : step n = 1 := by simp [step, h0]
    rw [lowCode, h0, hs, Nat.div_one, Nat.mul_one, Nat.zero_mul, Nat.zero_add]
    exact magnitude_small (by omega)
  · have hq1 := le_div_step (n := n) (by omega)
    have hq2 := div_step_lt n
    by_cases hq : n / step n + 1 < 2 ^ 24
    · have hc : lowCode n + 1 = (shift n + 1) * 2 ^ 23 + (n / step n + 1 - 2 ^ 23) := by
        unfold lowCode; rw [Nat.add_mul]; omega
      rw [hc, magnitude_code (by omega) (by omega), if_neg (Nat.add_one_ne_zero _),
        Nat.add_sub_cancel, Nat.add_sub_of_le (by omega : 2 ^ 23 ≤ n / step n + 1)]
      rfl
    · have hq' : n / step n + 1 = 2 ^ 24 := by omega
      have hc : lowCode n + 1 = (shift n + 2) * 2 ^ 23 + 0 := by
        unfold lowCode; rw [Nat.add_mul]; omega
      rw [hc, magnitude_code (by omega) (by norm_num), hq']
      simp only [show shift n + 2 ≠ 0 by omega, if_false, Nat.add_zero,
        show shift n + 2 - 1 = shift n + 1 by omega, step]
      ring

theorem roundMag_ge (n : ℕ) : n / step n * step n ≤ roundMag n := by
  unfold roundMag; dsimp only; split
  · exact Nat.mul_le_mul_right _ (Nat.le_succ _)
  · exact le_rfl

theorem roundMag_eq_or (n : ℕ) :
    roundMag n = n / step n * step n ∨ roundMag n = (n / step n + 1) * step n := by
  unfold roundMag; dsimp only; split
  · exact Or.inr rfl
  · exact Or.inl rfl

theorem roundMag_cases (n : ℕ) :
    roundMag n =
      if 2 * n < n / step n * step n + (n / step n + 1) * step n then n / step n * step n
      else if n / step n * step n + (n / step n + 1) * step n < 2 * n then (n / step n + 1) * step n
      else if lowCode n % 2 = 0 then n / step n * step n else (n / step n + 1) * step n := by
  have hs := step_pos n
  have hdm := Nat.div_add_mod' n (step n)
  have hr := Nat.mod_lt n hs
  have hl := lowCode_mod n
  have e1 : (n / step n + 1) * step n = n / step n * step n + step n := by ring
  unfold roundMag; dsimp only; split_ifs <;> omega

theorem shift_le_of_roundMag {n : ℕ} (h : roundMag n ≤ (2 ^ 24 - 1) * 2 ^ 253) : shift n ≤ 253 := by
  by_contra! hsh
  have hn0 : n ≠ 0 := by rintro rfl; simp [shift] at hsh
  have hL : 23 ≤ n.log2 := by unfold shift at hsh; omega
  have hq := le_div_step ((Nat.pow_le_pow_right (by decide) hL).trans (Nat.log2_self_le hn0))
  have hst : 2 ^ 254 ≤ step n := Nat.pow_le_pow_right (by decide) hsh
  have hlow : 2 ^ 23 * 2 ^ 254 ≤ roundMag n := (Nat.mul_le_mul hq hst).trans (roundMag_ge n)
  have hmax : (2 ^ 24 - 1) * 2 ^ 253 < 2 ^ 23 * 2 ^ 254 := by
    rw [show (2 : ℕ) ^ 23 * 2 ^ 254 = 2 ^ 24 * 2 ^ 253 by rw [← pow_add, ← pow_add]]
    exact Nat.mul_lt_mul_of_pos_right (by norm_num) (by positivity)
  exact absurd h (not_le.mpr (hmax.trans_le hlow))

def maxWord : FiniteWord := (false, ⟨0x7f7fffff, by decide⟩)

theorem realValue_false {k : ℕ} (hk : k < 0x7f800000) :
    realValue (false, ⟨k, hk⟩) = (magnitude k : ℝ) / 2 ^ 149 := by
  simp [realValue, wordTicks, signedMagnitude]

theorem realValue_true {k : ℕ} (hk : k < 0x7f800000) :
    realValue (true, ⟨k, hk⟩) = -((magnitude k : ℝ) / 2 ^ 149) := by
  rw [negative_value, realValue_false]

theorem realValue_maxWord : realValue maxWord = (((2 ^ 24 - 1) * 2 ^ 253 : ℕ) : ℝ) / 2 ^ 149 := by
  have h : magnitude 0x7f7fffff = (2 ^ 24 - 1) * 2 ^ 253 := by decide
  rw [maxWord, realValue_false, h]

theorem value_le_max (w : FiniteWord) : realValue w ≤ realValue maxWord :=
  (le_abs_self _).trans (by
    rw [abs_realValue]
    exact positive_value_strict.monotone (show w.2.val ≤ 0x7f7fffff by omega))

theorem neg_max_le_value (w : FiniteWord) : -realValue maxWord ≤ realValue w := by
  have h := neg_abs_le (realValue w)
  rw [abs_realValue] at h
  exact (neg_le_neg (positive_value_strict.monotone (show w.2.val ≤ 0x7f7fffff by omega))).trans h

theorem project_of_ge_max {x : ℝ} (h : realValue maxWord ≤ x) : project x = realValue maxWord :=
  le_antisymm (value_le_max _) (by simpa using project_monotone h)

theorem project_of_le_neg_max {x : ℝ} (h : x ≤ -realValue maxWord) :
    project x = -realValue maxWord := by
  have hneg : realValue (true, maxWord.2) = -realValue maxWord := negative_value _
  refine le_antisymm ?_ (neg_max_le_value _)
  rw [← hneg] at h ⊢
  simpa using project_monotone h

private theorem natTicks_le_iff {a b : ℕ} : (a : ℝ) / 2 ^ 149 ≤ (b : ℝ) / 2 ^ 149 ↔ a ≤ b := by
  rw [div_le_div_iff_of_pos_right (by positivity)]; exact Nat.cast_le

private theorem two_natTicks_lt_iff {n a b : ℕ} :
    2 * ((n : ℝ) / 2 ^ 149) < (a : ℝ) / 2 ^ 149 + (b : ℝ) / 2 ^ 149 ↔ 2 * n < a + b := by
  rw [← add_div, ← mul_div_assoc, div_lt_div_iff_of_pos_right (by positivity)]; norm_cast

private theorem natTicks_lt_two_iff {n a b : ℕ} :
    (a : ℝ) / 2 ^ 149 + (b : ℝ) / 2 ^ 149 < 2 * ((n : ℝ) / 2 ^ 149) ↔ a + b < 2 * n := by
  rw [← add_div, ← mul_div_assoc, div_lt_div_iff_of_pos_right (by positivity)]; norm_cast

private theorem two_negTicks_lt_iff {n a b : ℕ} :
    2 * -((n : ℝ) / 2 ^ 149) < -((a : ℝ) / 2 ^ 149) + -((b : ℝ) / 2 ^ 149) ↔ a + b < 2 * n := by
  rw [mul_neg, ← neg_add, neg_lt_neg_iff]; exact natTicks_lt_two_iff

private theorem negTicks_lt_two_iff {n a b : ℕ} :
    -((a : ℝ) / 2 ^ 149) + -((b : ℝ) / 2 ^ 149) < 2 * -((n : ℝ) / 2 ^ 149) ↔ 2 * n < a + b := by
  rw [mul_neg, ← neg_add, neg_lt_neg_iff]; exact two_natTicks_lt_iff

theorem project_nat_eq_roundMag {n : ℕ} (h : roundMag n ≤ (2 ^ 24 - 1) * 2 ^ 253) :
    project ((n : ℝ) / 2 ^ 149) = (roundMag n : ℝ) / 2 ^ 149 := by
  have hsh := shift_le_of_roundMag h
  have hs := step_pos n
  have hdm := Nat.div_add_mod' n (step n)
  have hr := Nat.mod_lt n hs
  have e1 : (n / step n + 1) * step n = n / step n * step n + step n := by ring
  by_cases hi : lowCode n + 1 < 0x7f800000
  · have cell := project_positive_cell (lowCode n) hi ((n : ℝ) / 2 ^ 149)
    simp only [realValue_false, magnitude_lowCode hsh, magnitude_lowCode_succ hsh] at cell
    rw [cell (natTicks_le_iff.2 (by omega)) (natTicks_le_iff.2 (by omega)), roundMag_cases n]
    simp only [two_natTicks_lt_iff, natTicks_lt_two_iff]
    split_ifs <;> rfl
  · have hlt := lowCode_lt hsh
    have hq2 := div_step_lt n
    have hq : n / step n = 2 ^ 24 - 1 ∧ shift n = 253 := by unfold lowCode at hi hlt; omega
    have hst : step n = 2 ^ 253 := by simp [step, hq.2]
    have hR : roundMag n = (2 ^ 24 - 1) * 2 ^ 253 := by
      rcases roundMag_eq_or n with hR | hR
      · rw [hR, hq.1, hst]
      · rw [hR, hq.1, hst] at h; norm_num at h
    have hqs : n / step n * step n = (2 ^ 24 - 1) * 2 ^ 253 := by rw [hq.1, hst]
    rw [hR, ← realValue_maxWord]
    apply project_of_ge_max
    rw [realValue_maxWord]
    exact natTicks_le_iff.2 (by omega)

theorem project_neg_nat_eq_roundMag {n : ℕ} (h : roundMag n ≤ (2 ^ 24 - 1) * 2 ^ 253) :
    project (-((n : ℝ) / 2 ^ 149)) = -((roundMag n : ℝ) / 2 ^ 149) := by
  have hsh := shift_le_of_roundMag h
  have hs := step_pos n
  have hdm := Nat.div_add_mod' n (step n)
  have hr := Nat.mod_lt n hs
  have e1 : (n / step n + 1) * step n = n / step n * step n + step n := by ring
  by_cases hi : lowCode n + 1 < 0x7f800000
  · have cell := project_negative_cell (lowCode n) hi (-((n : ℝ) / 2 ^ 149))
    simp only [realValue_true, magnitude_lowCode hsh, magnitude_lowCode_succ hsh] at cell
    rw [cell (neg_le_neg (natTicks_le_iff.2 (by omega)))
        (neg_le_neg (natTicks_le_iff.2 (by omega))), roundMag_cases n]
    simp only [two_negTicks_lt_iff, negTicks_lt_two_iff]
    split_ifs <;> first | rfl | omega
  · have hlt := lowCode_lt hsh
    have hq2 := div_step_lt n
    have hq : n / step n = 2 ^ 24 - 1 ∧ shift n = 253 := by unfold lowCode at hi hlt; omega
    have hst : step n = 2 ^ 253 := by simp [step, hq.2]
    have hR : roundMag n = (2 ^ 24 - 1) * 2 ^ 253 := by
      rcases roundMag_eq_or n with hR | hR
      · rw [hR, hq.1, hst]
      · rw [hR, hq.1, hst] at h; norm_num at h
    have hqs : n / step n * step n = (2 ^ 24 - 1) * 2 ^ 253 := by rw [hq.1, hst]
    rw [hR, ← realValue_maxWord]
    apply project_of_le_neg_max
    rw [realValue_maxWord]
    exact neg_le_neg (natTicks_le_iff.2 (by omega))

theorem project_int_eq_round (z : ℤ) (h : roundMag z.natAbs ≤ (2 ^ 24 - 1) * 2 ^ 253) :
    project ((z : ℝ) / 2 ^ 149) =
      ((signedMagnitude (decide (z < 0)) (roundMag z.natAbs) : ℤ) : ℝ) / 2 ^ 149 := by
  by_cases hz : z < 0
  · have hz' : (z : ℝ) = -((z.natAbs : ℕ) : ℝ) := by
      rw [Nat.cast_natAbs, Int.cast_abs, abs_of_neg (by exact_mod_cast hz), neg_neg]
    rw [hz', neg_div, project_neg_nat_eq_roundMag h]
    simp [signedMagnitude, hz, neg_div]
  · have hz' : (z : ℝ) = ((z.natAbs : ℕ) : ℝ) := by
      rw [Nat.cast_natAbs, Int.cast_abs, abs_of_nonneg (by exact_mod_cast not_lt.mp hz)]
    rw [hz', project_nat_eq_roundMag h]
    simp [signedMagnitude, hz]

end Binary32

/-- Binary floating-point layout parameterized by stored fraction and exponent bit widths. -/
structure FloatFormat where
  mantissaBits : ℕ
  expBits : ℕ
  hmant : 0 < mantissaBits
  hexp : 1 < expBits

namespace FloatFormat

open Binary32 (signedMagnitude)

variable (F : FloatFormat)

def exponent (w : ℕ) : ℕ := w / 2 ^ F.mantissaBits % 2 ^ F.expBits
def significand (w : ℕ) : ℕ :=
  (if F.exponent w = 0 then 0 else 2 ^ F.mantissaBits) + w % 2 ^ F.mantissaBits
def magnitude (w : ℕ) : ℕ := F.significand w * 2 ^ (F.exponent w - 1)
def signBit (w : ℕ) : ℕ := w / 2 ^ (F.mantissaBits + F.expBits) % 2
def ticks (w : ℕ) : ℤ := signedMagnitude (decide (F.signBit w = 1)) (F.magnitude w)

def shift (n : ℕ) : ℕ := n.log2 - F.mantissaBits
def step (n : ℕ) : ℕ := 2 ^ (F.shift n)
def roundMag (n : ℕ) : ℕ :=
  let s := F.step n
  let q := n / s
  let r := n % s
  (if s < 2 * r ∨ (s = 2 * r ∧ q % 2 = 1) then q + 1 else q) * s

def add? (finite : ℕ → Prop) [DecidablePred finite] (maxMag : ℕ) (a b : ℕ) : Option ℤ :=
  if finite a ∧ finite b then
    let z := F.ticks a + F.ticks b
    let r := F.roundMag z.natAbs
    if r ≤ maxMag then some (signedMagnitude (decide (z < 0)) r) else none
  else none

@[simp] theorem natAbs_ticks (w : ℕ) : (F.ticks w).natAbs = F.magnitude w := by simp [ticks]

theorem significand_lt (w : ℕ) : F.significand w < 2 ^ (F.mantissaBits + 1) := by
  have h := Nat.mod_lt w (by positivity : 0 < 2 ^ F.mantissaBits)
  have hp : 2 ^ (F.mantissaBits + 1) = 2 ^ F.mantissaBits * 2 := pow_succ 2 F.mantissaBits
  unfold significand; split <;> omega

theorem step_pos (n : ℕ) : 0 < F.step n := by unfold step; positivity

theorem step_dvd_roundMag (n : ℕ) : F.step n ∣ F.roundMag n := by
  unfold roundMag; exact dvd_mul_left _ _

theorem roundMag_exact {n : ℕ} (h : F.step n ∣ n) : F.roundMag n = n := by
  have hp := F.step_pos n
  simp [roundMag, Nat.mod_eq_zero_of_dvd h, hp.ne', Nat.div_mul_cancel h]

theorem roundMag_zero : F.roundMag 0 = 0 := F.roundMag_exact (dvd_zero _)

theorem roundMag_preserves_grid {g n : ℕ} (h : 2 ^ g ∣ n) : 2 ^ g ∣ F.roundMag n := by
  by_cases hc : g ≤ F.shift n
  · exact (pow_dvd_pow 2 hc).trans (F.step_dvd_roundMag n)
  · have hs : F.step n ∣ n := (pow_dvd_pow 2 (le_of_not_ge hc)).trans h
    rwa [F.roundMag_exact hs]

theorem step_of_binade {n E : ℕ} (hlo : 2 ^ (F.mantissaBits + E) ≤ n)
    (hhi : n < 2 ^ (F.mantissaBits + E + 1)) : F.step n = 2 ^ E := by
  have hn : n ≠ 0 := (lt_of_lt_of_le (by positivity) hlo).ne'
  have h1 := (Nat.le_log2 hn).2 hlo
  have h2 := (Nat.log2_lt hn).2 hhi
  unfold step shift; congr 1; omega

theorem roundMag_of_parts {n q r : ℕ} (hn : n = q * F.step n + r) (hr : r < F.step n) :
    F.roundMag n =
      (if F.step n < 2 * r ∨ (F.step n = 2 * r ∧ q % 2 = 1) then q + 1 else q) * F.step n := by
  have hp := F.step_pos n
  unfold roundMag; dsimp only
  generalize F.step n = s at hn hr hp ⊢
  subst hn
  have h1 : (q * s + r) / s = q := by
    rw [Nat.add_comm, Nat.add_mul_div_right r q hp, Nat.div_eq_of_lt hr, Nat.zero_add]
  have h2 : (q * s + r) % s = r := by
    rw [Nat.add_comm, Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt hr]
  rw [h1, h2]

theorem roundMag_near (n : ℕ) :
    2 * n ≤ 2 * F.roundMag n + F.step n ∧ 2 * F.roundMag n ≤ 2 * n + F.step n := by
  have hp := F.step_pos n
  have hdm := Nat.div_add_mod' n (F.step n)
  have hr := Nat.mod_lt n hp
  have e1 : (n / F.step n + 1) * F.step n = n / F.step n * F.step n + F.step n := by ring
  unfold roundMag; dsimp only; split_ifs <;> omega

theorem log2_mul_two_pow {n : ℕ} (hn : n ≠ 0) (k : ℕ) : (n * 2 ^ k).log2 = n.log2 + k := by
  have hnk : n * 2 ^ k ≠ 0 := Nat.mul_ne_zero hn (by positivity)
  apply le_antisymm
  · have hlt : n * 2 ^ k < 2 ^ (n.log2 + k + 1) :=
      calc n * 2 ^ k < 2 ^ (n.log2 + 1) * 2 ^ k :=
            Nat.mul_lt_mul_of_pos_right Nat.lt_log2_self (by positivity)
        _ = 2 ^ (n.log2 + k + 1) := by ring
    have := (Nat.log2_lt hnk).2 hlt; omega
  · apply (Nat.le_log2 hnk).2
    calc 2 ^ (n.log2 + k) = 2 ^ n.log2 * 2 ^ k := pow_add _ _ _
      _ ≤ n * 2 ^ k := Nat.mul_le_mul_right _ (Nat.log2_self_le hn)

theorem roundMag_scale (n k : ℕ) : F.roundMag (n * 2 ^ k) = F.roundMag n * 2 ^ k := by
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · simp [roundMag_zero]
  have hn0 : n ≠ 0 := hn.ne'
  have hlog := log2_mul_two_pow hn0 k
  have hk : 0 < 2 ^ k := by positivity
  by_cases hm : F.mantissaBits ≤ n.log2
  · have hs : F.step (n * 2 ^ k) = F.step n * 2 ^ k := by
      unfold step shift; rw [hlog, ← pow_add]; congr 1; omega
    have hp := F.step_pos n
    have hdm := Nat.div_add_mod' n (F.step n)
    have hr := Nat.mod_lt n hp
    have parts : n * 2 ^ k = n / F.step n * F.step (n * 2 ^ k) + n % F.step n * 2 ^ k :=
      calc n * 2 ^ k = (n / F.step n * F.step n + n % F.step n) * 2 ^ k := by rw [hdm]
        _ = _ := by rw [hs]; ring
    have hr' : n % F.step n * 2 ^ k < F.step (n * 2 ^ k) := by
      rw [hs]; exact Nat.mul_lt_mul_of_pos_right hr hk
    rw [F.roundMag_of_parts parts hr',
      F.roundMag_of_parts (n := n) (q := n / F.step n) (r := n % F.step n) hdm.symm hr, hs]
    have c1 : F.step n * 2 ^ k < 2 * (n % F.step n * 2 ^ k) ↔ F.step n < 2 * (n % F.step n) := by
      rw [← mul_assoc]; exact Nat.mul_lt_mul_right hk
    have c2 : F.step n * 2 ^ k = 2 * (n % F.step n * 2 ^ k) ↔ F.step n = 2 * (n % F.step n) := by
      rw [← mul_assoc]; exact Nat.mul_left_inj hk.ne'
    simp only [c1, c2]; split_ifs <;> ring
  · push Not at hm
    have h1 : F.roundMag n = n := F.roundMag_exact (by
      unfold step shift; rw [Nat.sub_eq_zero_of_le hm.le, pow_zero]; exact one_dvd n)
    have h2 : F.roundMag (n * 2 ^ k) = n * 2 ^ k := F.roundMag_exact (by
      unfold step shift; rw [hlog]
      exact Dvd.dvd.mul_left (pow_dvd_pow 2 (by omega)) n)
    rw [h1, h2]

def binary32 : FloatFormat := ⟨23, 8, by decide, by decide⟩
def bfloat16 : FloatFormat := ⟨7, 8, by decide, by decide⟩
def fp8_e4m3 : FloatFormat := ⟨3, 4, by decide, by decide⟩
def fp4_e2m1 : FloatFormat := ⟨1, 2, by decide, by decide⟩

def fp4E2M1Finite (w : ℕ) : Prop := w < 2 ^ 4
instance (w : ℕ) : Decidable (fp4E2M1Finite w) := inferInstanceAs (Decidable (_ < _))
def fp4E2M1MaxMag : ℕ := 3 * 2 ^ 2

end FloatFormat

/-! ## Section 2: Fixed-Fan Cancellation Condition Laws & Higham Summation Tree Bounds -/

section FixedFanAndHighamTree

variable {ι : Type*}

def fanMargin (s : Finset ι) (f : ι → ℝ) : ℝ := ∑ i ∈ s, f i
def posMass (s : Finset ι) (f : ι → ℝ) : ℝ := ∑ i ∈ s, max (f i) 0
def negMass (s : Finset ι) (f : ι → ℝ) : ℝ := ∑ i ∈ s, max (-f i) 0
def grossMass (s : Finset ι) (f : ι → ℝ) : ℝ := ∑ i ∈ s, |f i|
noncomputable def classShare (s : Finset ι) (f : ι → ℝ) : ℝ := posMass s f / fanMargin s f
noncomputable def kappa (s : Finset ι) (f : ι → ℝ) : ℝ := grossMass s f / fanMargin s f
noncomputable def flipRadius (s : Finset ι) (f : ι → ℝ) : ℝ := (kappa s f)⁻¹
def AdmissibleRel (s : Finset ι) (f : ι → ℝ) (ε : ℝ) (δ : ι → ℝ) : Prop :=
  ∀ i ∈ s, |δ i| ≤ ε * |f i|
def adversarialPert (f : ι → ℝ) (ε : ℝ) : ι → ℝ := fun i => -(ε * |f i|)

private theorem max_zero_sub_max_neg_zero (x : ℝ) : max x 0 - max (-x) 0 = x := by
  rcases le_total 0 x with hx | hx
  · rw [max_eq_left hx, max_eq_right (neg_nonpos.mpr hx), sub_zero]
  · rw [max_eq_right hx, max_eq_left (neg_nonneg.mpr hx)]; ring

private theorem max_zero_add_max_neg_zero (x : ℝ) : max x 0 + max (-x) 0 = |x| := by
  rcases le_total 0 x with hx | hx
  · rw [max_eq_left hx, max_eq_right (neg_nonpos.mpr hx), add_zero, abs_of_nonneg hx]
  · rw [max_eq_right hx, max_eq_left (neg_nonneg.mpr hx), zero_add, abs_of_nonpos hx]

theorem negMass_nonneg (s : Finset ι) (f : ι → ℝ) : 0 ≤ negMass s f :=
  Finset.sum_nonneg fun _ _ => le_max_right _ _

theorem grossMass_nonneg (s : Finset ι) (f : ι → ℝ) : 0 ≤ grossMass s f :=
  Finset.sum_nonneg fun _ _ => abs_nonneg _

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

theorem grossMass_eq_two_posMass_sub_margin (s : Finset ι) (f : ι → ℝ) :
    grossMass s f = 2 * posMass s f - fanMargin s f := by
  linarith [posMass_sub_negMass s f, posMass_add_negMass s f]

theorem fanMargin_le_grossMass (s : Finset ι) (f : ι → ℝ) :
    fanMargin s f ≤ grossMass s f := by
  linarith [posMass_sub_negMass s f, posMass_add_negMass s f, negMass_nonneg s f]

theorem grossMass_pos_of_margin_pos {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f) :
    0 < grossMass s f :=
  lt_of_lt_of_le hM (fanMargin_le_grossMass s f)

theorem kappa_eq_two_classShare_sub_one {s : Finset ι} {f : ι → ℝ} (hM : fanMargin s f ≠ 0) :
    kappa s f = 2 * classShare s f - 1 := by
  unfold kappa classShare
  rw [grossMass_eq_two_posMass_sub_margin]
  field_simp [hM]

theorem flipRadius_eq_margin_div_grossMass (s : Finset ι) (f : ι → ℝ) :
    flipRadius s f = fanMargin s f / grossMass s f := by
  unfold flipRadius kappa; rw [inv_div]

theorem perturbed_margin_lower_bound {s : Finset ι} {f δ : ι → ℝ} {ε : ℝ}
    (hadm : AdmissibleRel s f ε δ) :
    fanMargin s f - ε * grossMass s f ≤ fanMargin s (fun i => f i + δ i) := by
  unfold fanMargin grossMass
  rw [Finset.sum_add_distrib, Finset.mul_sum, sub_eq_add_neg, ← Finset.sum_neg_distrib]
  apply add_le_add_right
  exact Finset.sum_le_sum fun i hi => neg_le_of_abs_le (hadm i hi)

theorem adversarialPert_admissible (s : Finset ι) (f : ι → ℝ) {ε : ℝ} (hε : 0 ≤ ε) :
    AdmissibleRel s f ε (adversarialPert f ε) := by
  intro i _
  unfold adversarialPert
  rw [abs_neg, abs_of_nonneg (mul_nonneg hε (abs_nonneg _))]

theorem adversarialPert_margin_eq (s : Finset ι) (f : ι → ℝ) (ε : ℝ) :
    fanMargin s (fun i => f i + adversarialPert f ε i) = fanMargin s f - ε * grossMass s f := by
  unfold fanMargin adversarialPert grossMass
  rw [Finset.sum_add_distrib, Finset.mul_sum, sub_eq_add_neg, ← Finset.sum_neg_distrib]

theorem cancellation_injection_exact [DecidableEq ι]
    {s : Finset ι} {f g : ι → ℝ} {a b : ι} {c : ℝ}
    (ha : a ∉ s) (hb : b ∉ s) (hab : a ≠ b) (hc : 0 < c)
    (hM : 0 < fanMargin s f)
    (hga : g a = c) (hgb : g b = -c) (hgs : ∀ i ∈ s, g i = f i) :
    let s' := insert a (insert b s)
    fanMargin s' g = fanMargin s f ∧
    posMass s' g = posMass s f + c ∧
    grossMass s' g = grossMass s f + 2 * c ∧
    classShare s' g = classShare s f + c / fanMargin s f ∧
    kappa s' g = kappa s f + 2 * c / fanMargin s f ∧
    flipRadius s' g < flipRadius s f := by
  intro s'
  have ha_ins : a ∉ insert b s := by simp [Finset.mem_insert, hab, ha]
  have hmargin : fanMargin s' g = fanMargin s f := by
    unfold fanMargin
    change ∑ i ∈ insert a (insert b s), g i = ∑ i ∈ s, f i
    rw [Finset.sum_insert ha_ins, Finset.sum_insert hb, hga, hgb,
      Finset.sum_congr rfl fun i hi => hgs i hi]
    ring
  have hpos : posMass s' g = posMass s f + c := by
    unfold posMass
    change ∑ i ∈ insert a (insert b s), max (g i) 0 = (∑ i ∈ s, max (f i) 0) + c
    rw [Finset.sum_insert ha_ins, Finset.sum_insert hb, hga, hgb,
      Finset.sum_congr rfl fun i hi => by rw [hgs i hi],
      max_eq_left hc.le, max_eq_right (neg_nonpos.mpr hc.le)]
    ring
  have hgross : grossMass s' g = grossMass s f + 2 * c := by
    unfold grossMass
    change ∑ i ∈ insert a (insert b s), |g i| = (∑ i ∈ s, |f i|) + 2 * c
    rw [Finset.sum_insert ha_ins, Finset.sum_insert hb, hga, hgb,
      Finset.sum_congr rfl fun i hi => by rw [hgs i hi],
      abs_of_pos hc, abs_neg, abs_of_pos hc]
    ring
  have hcs : classShare s' g = classShare s f + c / fanMargin s f := by
    unfold classShare; rw [hmargin, hpos, add_div]
  have hkap : kappa s' g = kappa s f + 2 * c / fanMargin s f := by
    unfold kappa; rw [hmargin, hgross, add_div]
  have hrad : flipRadius s' g < flipRadius s f := by
    rw [flipRadius_eq_margin_div_grossMass, flipRadius_eq_margin_div_grossMass, hmargin, hgross]
    exact div_lt_div_of_pos_left hM (grossMass_pos_of_margin_pos hM) (by linarith)
  exact ⟨hmargin, hpos, hgross, hcs, hkap, hrad⟩

/-- Higham error factor `γ_n(u) = n u / (1 - n u)`. -/
noncomputable def highamGamma (n : ℕ) (u : ℝ) : ℝ :=
  (n : ℝ) * u / (1 - (n : ℝ) * u)

theorem higham_prod_bound : ∀ (n : ℕ) {u : ℝ}, 0 ≤ u → (n : ℝ) * u < 1 →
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

/-- Higham's Lemma 3.1: `(1 + u)^n - 1 ≤ γ_n(u)` whenever `0 ≤ u` and `n u < 1`. -/
theorem higham_lemma_3_1 (n : ℕ) {u : ℝ} (hu : 0 ≤ u) (hnu : (n : ℝ) * u < 1) :
    (1 + u) ^ n - 1 ≤ highamGamma n u := by
  have hd : 0 < 1 - (n : ℝ) * u := sub_pos.mpr hnu
  unfold highamGamma
  rw [le_div_iff₀ hd]
  linarith [higham_prod_bound n hu hnu]

/-- Arbitrary binary summation tree (covering every sequential, pairwise, or parallel order). -/
inductive SumTree (α : Type*)
  | leaf (val : α)
  | add (left right : SumTree α)

def SumTree.depth {α : Type*} : SumTree α → ℕ
  | .leaf _ => 0
  | .add l r => max l.depth r.depth + 1

def SumTree.exactSum : SumTree ℝ → ℝ
  | .leaf x => x
  | .add l r => l.exactSum + r.exactSum

def SumTree.absSum : SumTree ℝ → ℝ
  | .leaf x => |x|
  | .add l r => l.absSum + r.absSum

theorem SumTree.absSum_nonneg : ∀ t : SumTree ℝ, 0 ≤ t.absSum
  | .leaf x => abs_nonneg x
  | .add l r => add_nonneg l.absSum_nonneg r.absSum_nonneg

/-- Standard relative-error floating-point tree evaluation: `|fl(a+b) - (a+b)| ≤ u * |a+b|`. -/
inductive RoundedEval (u : ℝ) : SumTree ℝ → ℝ → Prop
  | leaf (x : ℝ) : RoundedEval u (.leaf x) x
  | add {l r : SumTree ℝ} {vl vr v : ℝ}
      (hl : RoundedEval u l vl) (hr : RoundedEval u r vr)
      (hfl : |v - (vl + vr)| ≤ u * |vl + vr|) :
      RoundedEval u (.add l r) v

theorem roundedEval_abs_le {u : ℝ} (hu : 0 ≤ u) :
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

theorem roundedEval_error_le_pow {u : ℝ} (hu : 0 ≤ u) :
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

/-- Order-independent Higham summation theorem on arbitrary binary trees. -/
theorem roundedEval_higham_bound {u : ℝ} (hu : 0 ≤ u) {t : SumTree ℝ} {v : ℝ}
    (hdu : (t.depth : ℝ) * u < 1) (heval : RoundedEval u t v) :
    |v - t.exactSum| ≤ highamGamma t.depth u * t.absSum :=
  le_trans (roundedEval_error_le_pow hu heval)
    (mul_le_mul_of_nonneg_right (higham_lemma_3_1 t.depth hu hdu) t.absSum_nonneg)

def HighamSumBound (s : Finset ι) (f : ι → ℝ) (γ flSum : ℝ) : Prop :=
  |flSum - fanMargin s f| ≤ γ * grossMass s f

theorem rounding_margin_lower_bound {s : Finset ι} {f : ι → ℝ} {γ flSum : ℝ}
    (hM : fanMargin s f ≠ 0) (hfl : HighamSumBound s f γ flSum) :
    fanMargin s f * (1 - γ * (2 * classShare s f - 1)) ≤ flSum := by
  unfold HighamSumBound at hfl
  rw [← kappa_eq_two_classShare_sub_one hM]
  have h1 : fanMargin s f - γ * grossMass s f ≤ flSum := by
    linarith [neg_abs_le (flSum - fanMargin s f)]
  have h2 : fanMargin s f * (1 - γ * kappa s f) = fanMargin s f - γ * grossMass s f := by
    unfold kappa; field_simp [hM]
  linarith

theorem rounding_only_safe_margin {s : Finset ι} {f : ι → ℝ} {γ flSum : ℝ}
    (hM : 0 < fanMargin s f) (hcond : γ * (2 * classShare s f - 1) < 1)
    (hfl : HighamSumBound s f γ flSum) :
    0 < flSum := by
  have hlow := rounding_margin_lower_bound hM.ne' hfl
  have hpos : 0 < fanMargin s f * (1 - γ * (2 * classShare s f - 1)) :=
    mul_pos hM (sub_pos.mpr hcond)
  linarith

theorem tree_rounding_safe_margin {s : Finset ι} {f : ι → ℝ} {u : ℝ} {t : SumTree ℝ} {v : ℝ}
    (hu : 0 ≤ u) (hdu : (t.depth : ℝ) * u < 1)
    (hexact : t.exactSum = fanMargin s f) (habs : t.absSum = grossMass s f)
    (hM : 0 < fanMargin s f) (hcond : highamGamma t.depth u * (2 * classShare s f - 1) < 1)
    (heval : RoundedEval u t v) :
    0 < v := by
  have hb : HighamSumBound s f (highamGamma t.depth u) v := by
    unfold HighamSumBound
    rw [← hexact, ← habs]
    exact roundedEval_higham_bound hu hdu heval
  exact rounding_only_safe_margin hM hcond hb

end FixedFanAndHighamTree

/-! ## Section 3: Coupled Adversarial + Higham Rounding Cancellation-Flip Laws -/

section FloatCancellationFlipLaw

theorem highamGamma_nonneg {n : ℕ} {u : ℝ} (hu : 0 ≤ u) (hnu : (n : ℝ) * u < 1) :
    0 ≤ highamGamma n u :=
  div_nonneg (mul_nonneg (Nat.cast_nonneg n) hu) (sub_pos.mpr hnu).le

theorem highamGamma_pos {n : ℕ} {u : ℝ} (hn : 0 < n) (hu : 0 < u) (hnu : (n : ℝ) * u < 1) :
    0 < highamGamma n u :=
  div_pos (mul_pos (Nat.cast_pos.mpr hn) hu) (sub_pos.mpr hnu)

theorem highamGamma_strictMono_u {n : ℕ} {u₁ u₂ : ℝ}
    (hn : 0 < n) (hu12 : u₁ < u₂) (hnu2 : (n : ℝ) * u₂ < 1) :
    highamGamma n u₁ < highamGamma n u₂ := by
  have hn_pos : (0 : ℝ) < n := Nat.cast_pos.mpr hn
  have h12 : (n : ℝ) * u₁ < (n : ℝ) * u₂ := mul_lt_mul_of_pos_left hu12 hn_pos
  have hd1 : 0 < 1 - (n : ℝ) * u₁ := by linarith
  have hd2 : 0 < 1 - (n : ℝ) * u₂ := by linarith
  unfold highamGamma
  rw [div_lt_div_iff₀ hd1 hd2]
  nlinarith

variable {ι : Type*}

theorem rounding_only_boundary_zero_attained {s : Finset ι} {f : ι → ℝ}
    (hM : 0 < fanMargin s f) :
    HighamSumBound s f (flipRadius s f) 0 := by
  unfold HighamSumBound
  have hG : 0 < grossMass s f := grossMass_pos_of_margin_pos hM
  rw [zero_sub, abs_neg, abs_of_pos hM, flipRadius_eq_margin_div_grossMass,
    div_mul_cancel₀ _ hG.ne']

theorem rounding_only_flip_of_gt {s : Finset ι} {f : ι → ℝ} {γ : ℝ}
    (hM : 0 < fanMargin s f) (hgt : 1 < γ * (2 * classShare s f - 1)) :
    ∃ flSum : ℝ, HighamSumBound s f γ flSum ∧ flSum < 0 := by
  have hG : 0 < grossMass s f := grossMass_pos_of_margin_pos hM
  have hγG : fanMargin s f < γ * grossMass s f := by
    rw [← kappa_eq_two_classShare_sub_one hM.ne'] at hgt
    unfold kappa at hgt
    have hmul : γ * (grossMass s f / fanMargin s f) = γ * grossMass s f / fanMargin s f := by ring
    rw [hmul, one_lt_div hM] at hgt
    exact hgt
  refine ⟨fanMargin s f - γ * grossMass s f, ?_, by linarith⟩
  unfold HighamSumBound
  have hγ : 0 ≤ γ := by nlinarith
  have hsub : fanMargin s f - γ * grossMass s f - fanMargin s f = -(γ * grossMass s f) := by ring
  rw [hsub, abs_neg, abs_of_nonneg (mul_nonneg hγ hG.le)]

/-- Sharp rounding-only sign-preservation biconditional. -/
theorem rounding_only_sharp_iff {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f)
    {γ : ℝ} (hγ : 0 ≤ γ) :
    (∀ flSum : ℝ, HighamSumBound s f γ flSum → 0 < flSum) ↔
      γ * (2 * classShare s f - 1) < 1 := by
  constructor
  · intro hall
    have hG : 0 < grossMass s f := grossMass_pos_of_margin_pos hM
    have hfl : HighamSumBound s f γ (fanMargin s f - γ * grossMass s f) := by
      unfold HighamSumBound
      have hsub : fanMargin s f - γ * grossMass s f - fanMargin s f = -(γ * grossMass s f) := by
        ring
      rw [hsub, abs_neg, abs_of_nonneg (mul_nonneg hγ hG.le)]
    have hpos := hall _ hfl
    rw [← kappa_eq_two_classShare_sub_one hM.ne']
    unfold kappa
    have hmul : γ * (grossMass s f / fanMargin s f) = γ * grossMass s f / fanMargin s f := by ring
    rw [hmul, div_lt_one hM]
    linarith
  · intro hcond flSum hfl
    exact rounding_only_safe_margin hM hcond hfl

def HighamBoxBound (s : Finset ι) (f : ι → ℝ) (ε γ : ℝ) (δ : ι → ℝ) (flSum : ℝ) : Prop :=
  |flSum - fanMargin s (fun i => f i + δ i)| ≤ γ * (1 + ε) * grossMass s f

theorem grossMass_perturbed_le {s : Finset ι} {f δ : ι → ℝ} {ε : ℝ}
    (hadm : AdmissibleRel s f ε δ) :
    grossMass s (fun i => f i + δ i) ≤ (1 + ε) * grossMass s f := by
  unfold grossMass
  rw [Finset.mul_sum]
  refine Finset.sum_le_sum fun i hi => ?_
  have htri : |f i + δ i| ≤ |f i| + |δ i| := abs_add_le (f i) (δ i)
  have hle : |δ i| ≤ ε * |f i| := hadm i hi
  linarith

theorem highamSumBound_implies_boxBound {s : Finset ι} {f δ : ι → ℝ} {ε γ flSum : ℝ}
    (hγ : 0 ≤ γ) (hadm : AdmissibleRel s f ε δ)
    (hfl : HighamSumBound s (fun i => f i + δ i) γ flSum) :
    HighamBoxBound s f ε γ δ flSum := by
  unfold HighamBoxBound HighamSumBound at *
  calc |flSum - fanMargin s (fun i => f i + δ i)|
      ≤ γ * grossMass s (fun i => f i + δ i) := hfl
    _ ≤ γ * ((1 + ε) * grossMass s f) :=
        mul_le_mul_of_nonneg_left (grossMass_perturbed_le hadm) hγ
    _ = γ * (1 + ε) * grossMass s f := by ring

theorem coupled_box_lower_bound {s : Finset ι} {f δ : ι → ℝ} {ε γ flSum : ℝ}
    (hM : fanMargin s f ≠ 0) (hadm : AdmissibleRel s f ε δ)
    (hfl : HighamBoxBound s f ε γ δ flSum) :
    fanMargin s f * (1 - (ε + γ * (1 + ε)) * (2 * classShare s f - 1)) ≤ flSum := by
  unfold HighamBoxBound at hfl
  rw [← kappa_eq_two_classShare_sub_one hM]
  have h1 : fanMargin s f - ε * grossMass s f ≤ fanMargin s (fun i => f i + δ i) :=
    perturbed_margin_lower_bound hadm
  have h2 : fanMargin s (fun i => f i + δ i) - γ * (1 + ε) * grossMass s f ≤ flSum := by
    linarith [neg_abs_le (flSum - fanMargin s (fun i => f i + δ i))]
  have heq : fanMargin s f * (1 - (ε + γ * (1 + ε)) * kappa s f) =
      fanMargin s f - (ε + γ * (1 + ε)) * grossMass s f := by
    unfold kappa; field_simp [hM]
  linarith

theorem coupled_box_safe_margin {s : Finset ι} {f δ : ι → ℝ} {ε γ flSum : ℝ}
    (hM : 0 < fanMargin s f) (hγ : 0 ≤ γ) (hadm : AdmissibleRel s f ε δ)
    (hfl : HighamSumBound s (fun i => f i + δ i) γ flSum)
    (hcond : (ε + γ * (1 + ε)) * (2 * classShare s f - 1) < 1) :
    0 < flSum := by
  have hbox := highamSumBound_implies_boxBound hγ hadm hfl
  have hlow := coupled_box_lower_bound hM.ne' hadm hbox
  have hpos : 0 < fanMargin s f * (1 - (ε + γ * (1 + ε)) * (2 * classShare s f - 1)) :=
    mul_pos hM (sub_pos.mpr hcond)
  linarith

theorem coupled_box_boundary_zero_attained {s : Finset ι} {f : ι → ℝ} {ε γ : ℝ}
    (hM : 0 < fanMargin s f) (hε : 0 ≤ ε) (hγ : 0 ≤ γ)
    (heq : (ε + γ * (1 + ε)) * (2 * classShare s f - 1) = 1) :
    AdmissibleRel s f ε (adversarialPert f ε) ∧
      HighamBoxBound s f ε γ (adversarialPert f ε) 0 := by
  refine ⟨adversarialPert_admissible s f hε, ?_⟩
  unfold HighamBoxBound
  rw [adversarialPert_margin_eq, zero_sub, abs_neg]
  have hG : 0 < grossMass s f := grossMass_pos_of_margin_pos hM
  have hsum : (ε + γ * (1 + ε)) * grossMass s f = fanMargin s f := by
    rw [← kappa_eq_two_classShare_sub_one hM.ne'] at heq
    unfold kappa at heq
    have h1 : (ε + γ * (1 + ε)) * grossMass s f / fanMargin s f = 1 := by
      simpa [mul_div_assoc] using heq
    exact (div_eq_one_iff_eq hM.ne').mp h1
  have hval : fanMargin s f - ε * grossMass s f = γ * (1 + ε) * grossMass s f := by linarith
  rw [hval, abs_of_nonneg (by positivity)]

theorem coupled_box_flips_above {s : Finset ι} {f : ι → ℝ} {ε γ : ℝ}
    (hM : 0 < fanMargin s f) (hε : 0 ≤ ε) (hγ : 0 ≤ γ)
    (hgt : 1 < (ε + γ * (1 + ε)) * (2 * classShare s f - 1)) :
    ∃ flSum : ℝ, AdmissibleRel s f ε (adversarialPert f ε) ∧
      HighamBoxBound s f ε γ (adversarialPert f ε) flSum ∧ flSum < 0 := by
  have hG : 0 < grossMass s f := grossMass_pos_of_margin_pos hM
  let flSum := fanMargin s f - (ε + γ * (1 + ε)) * grossMass s f
  refine ⟨flSum, adversarialPert_admissible s f hε, ?_, ?_⟩
  · unfold HighamBoxBound
    rw [adversarialPert_margin_eq]
    have hsub : flSum - (fanMargin s f - ε * grossMass s f) = -(γ * (1 + ε) * grossMass s f) := by
      dsimp [flSum]; ring
    rw [hsub, abs_neg, abs_of_nonneg (by positivity)]
  · rw [← kappa_eq_two_classShare_sub_one hM.ne'] at hgt
    unfold kappa at hgt
    have h1 : 1 < (ε + γ * (1 + ε)) * grossMass s f / fanMargin s f := by
      simpa [mul_div_assoc] using hgt
    have h2 := (one_lt_div hM).mp h1
    dsimp [flSum]
    linarith

theorem coupled_box_sharp_iff {s : Finset ι} {f : ι → ℝ} {ε γ : ℝ}
    (hM : 0 < fanMargin s f) (hε : 0 ≤ ε) (hγ : 0 ≤ γ) :
    (∀ (δ : ι → ℝ) (flSum : ℝ),
        AdmissibleRel s f ε δ → HighamBoxBound s f ε γ δ flSum → 0 < flSum) ↔
      (ε + γ * (1 + ε)) * (2 * classShare s f - 1) < 1 := by
  constructor
  · intro hall
    by_contra hnot
    push Not at hnot
    rcases eq_or_lt_of_le hnot with heq | hgt
    · obtain ⟨hadm, hbox⟩ := coupled_box_boundary_zero_attained hM hε hγ heq.symm
      exact lt_irrefl 0 (hall _ 0 hadm hbox)
    · obtain ⟨flSum, hadm, hbox, hneg⟩ := coupled_box_flips_above hM hε hγ hgt
      exact not_lt_of_gt (hall _ flSum hadm hbox) hneg
  · intro hcond δ flSum hadm hbox
    have hlow := coupled_box_lower_bound hM.ne' hadm hbox
    have hpos : 0 < fanMargin s f * (1 - (ε + γ * (1 + ε)) * (2 * classShare s f - 1)) :=
      mul_pos hM (sub_pos.mpr hcond)
    linarith

private theorem sub_mul_abs_mono {γ y₁ y₂ : ℝ} (hγ0 : 0 ≤ γ) (hγ1 : γ ≤ 1) (hy : y₁ ≤ y₂) :
    y₁ - γ * |y₁| ≤ y₂ - γ * |y₂| := by
  have h1 : |y₂| - |y₁| ≤ |y₂ - y₁| := abs_sub_abs_le_abs_sub y₂ y₁
  have h2 : |y₂ - y₁| = y₂ - y₁ := abs_of_nonneg (sub_nonneg.mpr hy)
  have h3 : γ * (|y₂| - |y₁|) ≤ 1 * (y₂ - y₁) := by
    rcases le_total 0 (|y₂| - |y₁|) with hnn | hnp
    · exact mul_le_mul hγ1 (by linarith) hnn zero_le_one
    · have hle0 : γ * (|y₂| - |y₁|) ≤ 0 := mul_nonpos_of_nonneg_of_nonpos hγ0 hnp
      linarith
  linarith

theorem realized_adversary_pointwise_eq {ε γ : ℝ} (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1) (x : ℝ) :
    (x - ε * |x|) - γ * abs (x - ε * |x|) = (1 + ε * γ) * x - (ε + γ) * |x| := by
  rcases le_total 0 x with hx | hx
  · rw [abs_of_nonneg hx]
    have hnn : 0 ≤ x - ε * x := by nlinarith
    rw [abs_of_nonneg hnn]; ring
  · rw [abs_of_nonpos hx]
    have hnp : x - ε * (-x) ≤ 0 := by nlinarith
    rw [abs_of_nonpos hnp]; ring

theorem coupled_realized_lower_bound {s : Finset ι} {f δ : ι → ℝ} {ε γ flSum : ℝ}
    (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1) (hγ0 : 0 ≤ γ) (hγ1 : γ ≤ 1)
    (hadm : AdmissibleRel s f ε δ)
    (hfl : HighamSumBound s (fun i => f i + δ i) γ flSum) :
    (1 + ε * γ) * fanMargin s f - (ε + γ) * grossMass s f ≤ flSum := by
  unfold HighamSumBound at hfl
  have h1 : fanMargin s (fun i => f i + δ i) - γ * grossMass s (fun i => f i + δ i) ≤ flSum := by
    linarith [neg_abs_le (flSum - fanMargin s (fun i => f i + δ i))]
  have h2 : (1 + ε * γ) * fanMargin s f - (ε + γ) * grossMass s f ≤
      fanMargin s (fun i => f i + δ i) - γ * grossMass s (fun i => f i + δ i) := by
    unfold fanMargin grossMass
    rw [Finset.mul_sum, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib,
      ← Finset.sum_sub_distrib]
    refine Finset.sum_le_sum fun i hi => ?_
    rw [← realized_adversary_pointwise_eq hε0 hε1 (f i)]
    exact sub_mul_abs_mono hγ0 hγ1 (by linarith [neg_le_of_abs_le (hadm i hi)])
  linarith

/-- Exact slack of the realized-mass hyperbolic bound over the conservative box bound. -/
theorem coupled_realized_slack_gap (s : Finset ι) (f : ι → ℝ) (ε γ : ℝ) :
    ((1 + ε * γ) * fanMargin s f - (ε + γ) * grossMass s f) -
      (fanMargin s f - (ε + γ * (1 + ε)) * grossMass s f) =
    2 * ε * γ * posMass s f := by
  rw [grossMass_eq_two_posMass_sub_margin]; ring

theorem realized_adversary_sum_eq {s : Finset ι} {f : ι → ℝ} {ε γ : ℝ}
    (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1) :
    fanMargin s (fun i => f i + adversarialPert f ε i) -
        γ * grossMass s (fun i => f i + adversarialPert f ε i) =
      (1 + ε * γ) * fanMargin s f - (ε + γ) * grossMass s f := by
  unfold fanMargin grossMass adversarialPert
  rw [Finset.mul_sum, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib,
    ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  dsimp only
  have hrew : f i + -(ε * |f i|) = f i - ε * |f i| := by ring
  rw [hrew, realized_adversary_pointwise_eq hε0 hε1 (f i)]

/-- Exact realized-mass hyperbolic velocity-addition sharp characterization (`↔`). -/
theorem coupled_realized_sharp_iff {s : Finset ι} {f : ι → ℝ} {ε γ : ℝ}
    (hM : 0 < fanMargin s f) (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1) (hγ0 : 0 ≤ γ) (hγ1 : γ ≤ 1) :
    (∀ (δ : ι → ℝ) (flSum : ℝ),
        AdmissibleRel s f ε δ → HighamSumBound s (fun i => f i + δ i) γ flSum → 0 < flSum) ↔
      ((ε + γ) / (1 + ε * γ)) * (2 * classShare s f - 1) < 1 := by
  have hden : 0 < 1 + ε * γ := by nlinarith
  have hiff_lin :
      ((ε + γ) / (1 + ε * γ)) * (2 * classShare s f - 1) < 1 ↔
        0 < (1 + ε * γ) * fanMargin s f - (ε + γ) * grossMass s f := by
    rw [← kappa_eq_two_classShare_sub_one hM.ne']
    unfold kappa
    rw [div_mul_div_comm, div_lt_one (mul_pos hden hM)]
    constructor <;> intro h <;> linarith
  rw [hiff_lin]
  constructor
  · intro hall
    let δ := adversarialPert f ε
    let flSum := fanMargin s (fun i => f i + δ i) - γ * grossMass s (fun i => f i + δ i)
    have hadm : AdmissibleRel s f ε δ := adversarialPert_admissible s f hε0
    have hfl : HighamSumBound s (fun i => f i + δ i) γ flSum := by
      unfold HighamSumBound
      have hsub : flSum - fanMargin s (fun i => f i + δ i) =
          -(γ * grossMass s (fun i => f i + δ i)) := by dsimp [flSum]; ring
      rw [hsub, abs_neg, abs_of_nonneg (mul_nonneg hγ0 (grossMass_nonneg _ _))]
    have hpos := hall δ flSum hadm hfl
    rwa [show flSum = (1 + ε * γ) * fanMargin s f - (ε + γ) * grossMass s f from
      realized_adversary_sum_eq hε0 hε1] at hpos
  · intro hpos δ flSum hadm hfl
    have hlow := coupled_realized_lower_bound hε0 hε1 hγ0 hγ1 hadm hfl
    linarith

theorem coupled_realized_boundary_zero_attained {s : Finset ι} {f : ι → ℝ} {ε γ : ℝ}
    (hM : 0 < fanMargin s f) (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1) (hγ0 : 0 ≤ γ)
    (heq : ((ε + γ) / (1 + ε * γ)) * (2 * classShare s f - 1) = 1) :
    AdmissibleRel s f ε (adversarialPert f ε) ∧
      HighamSumBound s (fun i => f i + adversarialPert f ε i) γ 0 := by
  have hden : 0 < 1 + ε * γ := by nlinarith
  have hzero : (1 + ε * γ) * fanMargin s f - (ε + γ) * grossMass s f = 0 := by
    rw [← kappa_eq_two_classShare_sub_one hM.ne'] at heq
    unfold kappa at heq
    have hmul : ((ε + γ) * grossMass s f) / ((1 + ε * γ) * fanMargin s f) = 1 := by
      simpa [div_mul_div_comm] using heq
    have h1 := (div_eq_one_iff_eq (mul_pos hden hM).ne').mp hmul
    linarith
  have hreal := realized_adversary_sum_eq (s := s) (f := f) (γ := γ) hε0 hε1
  have hmeq : fanMargin s (fun i => f i + adversarialPert f ε i) =
      γ * grossMass s (fun i => f i + adversarialPert f ε i) := by linarith
  refine ⟨adversarialPert_admissible s f hε0, ?_⟩
  unfold HighamSumBound
  rw [zero_sub, abs_neg, hmeq, abs_of_nonneg (mul_nonneg hγ0 (grossMass_nonneg _ _))]

theorem coupled_realized_flips_above {s : Finset ι} {f : ι → ℝ} {ε γ : ℝ}
    (hM : 0 < fanMargin s f) (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1) (hγ0 : 0 ≤ γ)
    (hgt : 1 < ((ε + γ) / (1 + ε * γ)) * (2 * classShare s f - 1)) :
    ∃ flSum : ℝ, AdmissibleRel s f ε (adversarialPert f ε) ∧
      HighamSumBound s (fun i => f i + adversarialPert f ε i) γ flSum ∧ flSum < 0 := by
  have hden : 0 < 1 + ε * γ := by nlinarith
  let δ := adversarialPert f ε
  let flSum := fanMargin s (fun i => f i + δ i) - γ * grossMass s (fun i => f i + δ i)
  refine ⟨flSum, adversarialPert_admissible s f hε0, ?_, ?_⟩
  · unfold HighamSumBound
    have hsub : flSum - fanMargin s (fun i => f i + δ i) =
        -(γ * grossMass s (fun i => f i + δ i)) := by dsimp [flSum]; ring
    rw [hsub, abs_neg, abs_of_nonneg (mul_nonneg hγ0 (grossMass_nonneg _ _))]
  · rw [show flSum = (1 + ε * γ) * fanMargin s f - (ε + γ) * grossMass s f from
      realized_adversary_sum_eq hε0 hε1]
    rw [← kappa_eq_two_classShare_sub_one hM.ne'] at hgt
    unfold kappa at hgt
    have hmul : 1 < ((ε + γ) * grossMass s f) / ((1 + ε * γ) * fanMargin s f) := by
      simpa [div_mul_div_comm] using hgt
    have h1 := (one_lt_div (mul_pos hden hM)).mp hmul
    linarith

theorem cancellation_injection_silent_rounding_flip [DecidableEq ι]
    {s : Finset ι} {f g : ι → ℝ} {a b : ι} {c γ : ℝ}
    (ha : a ∉ s) (hb : b ∉ s) (hab : a ≠ b) (hc : 0 < c)
    (hM : 0 < fanMargin s f)
    (hga : g a = c) (hgb : g b = -c) (hgs : ∀ i ∈ s, g i = f i)
    (hdose : fanMargin s f - γ * grossMass s f < 2 * γ * c) :
    let s' := insert a (insert b s)
    fanMargin s' g = fanMargin s f ∧
      1 < γ * (2 * classShare s' g - 1) ∧
      ∃ flSum : ℝ, HighamSumBound s' g γ flSum ∧ flSum < 0 := by
  intro s'
  have hinj := cancellation_injection_exact ha hb hab hc hM hga hgb hgs
  have hM' : fanMargin s' g = fanMargin s f := hinj.1
  have hG' : grossMass s' g = grossMass s f + 2 * c := hinj.2.2.1
  have hM'_pos : 0 < fanMargin s' g := by linarith
  have hgt : 1 < γ * (2 * classShare s' g - 1) := by
    rw [← kappa_eq_two_classShare_sub_one hM'_pos.ne']
    unfold kappa
    rw [hM', hG']
    have hmul : γ * ((grossMass s f + 2 * c) / fanMargin s f) =
        (γ * grossMass s f + 2 * γ * c) / fanMargin s f := by ring
    rw [hmul, one_lt_div hM]
    linarith
  exact ⟨hM', hgt, rounding_only_flip_of_gt hM'_pos hgt⟩

theorem format_separation_by_cancellation_injection [DecidableEq ι]
    {s : Finset ι} {f : ι → ℝ} {a b : ι}
    (ha : a ∉ s) (hb : b ∉ s) (hab : a ≠ b)
    (hM : 0 < fanMargin s f)
    {γ_fine γ_coarse : ℝ} (hf0 : 0 ≤ γ_fine) (hfc : γ_fine < γ_coarse)
    (hsafe : γ_fine * kappa s f < 1) :
    ∃ (c : ℝ) (g : ι → ℝ),
      0 < c ∧ g a = c ∧ g b = -c ∧ (∀ i ∈ s, g i = f i) ∧
      let s' := insert a (insert b s)
      fanMargin s' g = fanMargin s f ∧
      (∀ fl_fine : ℝ, HighamSumBound s' g γ_fine fl_fine → 0 < fl_fine) ∧
      (∃ fl_coarse : ℝ, HighamSumBound s' g γ_coarse fl_coarse ∧ fl_coarse < 0) := by
  have hγc : 0 < γ_coarse := lt_of_le_of_lt hf0 hfc
  have hex_c : ∃ c : ℝ, 0 < c ∧
      fanMargin s f - γ_coarse * grossMass s f < 2 * γ_coarse * c ∧
      γ_fine * (grossMass s f + 2 * c) < fanMargin s f := by
    rcases eq_or_lt_of_le hf0 with rfl | hf_pos
    · refine ⟨max 1 (fanMargin s f / (2 * γ_coarse) + 1), by positivity, ?_, by simpa using hM⟩
      have h1 : fanMargin s f / (2 * γ_coarse) + 1 ≤ max 1 (fanMargin s f / (2 * γ_coarse) + 1) :=
        le_max_right _ _
      have h2 : fanMargin s f < 2 * γ_coarse * max 1 (fanMargin s f / (2 * γ_coarse) + 1) := by
        have hmul : 2 * γ_coarse * (fanMargin s f / (2 * γ_coarse) + 1) =
            fanMargin s f + 2 * γ_coarse := by field_simp [hγc.ne']
        nlinarith [mul_le_mul_of_nonneg_left h1 (by positivity : (0 : ℝ) ≤ 2 * γ_coarse)]
      nlinarith [grossMass_nonneg s f]
    · have hG_lt : grossMass s f < fanMargin s f / γ_fine := by
        unfold kappa at hsafe
        have h1 : γ_fine * grossMass s f / fanMargin s f < 1 := by
          simpa [mul_div_assoc] using hsafe
        have h2 := (div_lt_one hM).mp h1
        exact (lt_div_iff₀ hf_pos).mpr (by linarith)
      let lo : ℝ := max 0 ((fanMargin s f / γ_coarse - grossMass s f) / 2)
      let hi : ℝ := (fanMargin s f / γ_fine - grossMass s f) / 2
      have hdiv_lt : fanMargin s f / γ_coarse < fanMargin s f / γ_fine :=
        div_lt_div_of_pos_left hM hf_pos hfc
      have hlo_lt_hi : lo < hi := by
        dsimp [lo, hi]
        rw [max_lt_iff]
        exact ⟨by linarith, by linarith⟩
      let c : ℝ := (lo + hi) / 2
      have hc_lo : lo < c := by dsimp [c]; linarith
      have hc_hi : c < hi := by dsimp [c]; linarith
      have hc_pos : 0 < c := lt_of_le_of_lt (le_max_left _ _) hc_lo
      have hc_coarse : (fanMargin s f / γ_coarse - grossMass s f) / 2 < c :=
        lt_of_le_of_lt (le_max_right _ _) hc_lo
      refine ⟨c, hc_pos, ?_, ?_⟩
      · have h1 : fanMargin s f / γ_coarse - grossMass s f < 2 * c := by linarith
        have := mul_lt_mul_of_pos_left h1 hγc
        rw [mul_sub, mul_div_cancel₀ _ hγc.ne'] at this
        linarith
      · have h1 : grossMass s f + 2 * c < fanMargin s f / γ_fine := by
          dsimp [hi] at hc_hi; linarith
        have := mul_lt_mul_of_pos_left h1 hf_pos
        rwa [mul_div_cancel₀ _ hf_pos.ne'] at this
  obtain ⟨c, hc, hdose_c, hsafe_f⟩ := hex_c
  let g : ι → ℝ := fun i => if i = a then c else if i = b then -c else f i
  have hga : g a = c := by simp [g]
  have hgb : g b = -c := by simp [g, Ne.symm hab]
  have hgs : ∀ i ∈ s, g i = f i := by
    intro i hi
    have hia : i ≠ a := fun h => ha (h ▸ hi)
    have hib : i ≠ b := fun h => hb (h ▸ hi)
    simp [g, hia, hib]
  have hflip := cancellation_injection_silent_rounding_flip ha hb hab hc hM hga hgb hgs hdose_c
  have hinj := cancellation_injection_exact ha hb hab hc hM hga hgb hgs
  refine ⟨c, g, hc, hga, hgb, hgs, hflip.1, ?_, hflip.2.2⟩
  intro fl_fine hfl_fine
  have hM'_pos : 0 < fanMargin (insert a (insert b s)) g := by linarith [hflip.1]
  have hcond_f : γ_fine * (2 * classShare (insert a (insert b s)) g - 1) < 1 := by
    rw [← kappa_eq_two_classShare_sub_one hM'_pos.ne']
    unfold kappa
    rw [hinj.1, hinj.2.2.1]
    have hmul : γ_fine * ((grossMass s f + 2 * c) / fanMargin s f) =
        γ_fine * (grossMass s f + 2 * c) / fanMargin s f := by ring
    rw [hmul, div_lt_one hM]
    exact hsafe_f
  exact rounding_only_safe_margin hM'_pos hcond_f hfl_fine

noncomputable def uBf16 : ℝ := (2 : ℝ) ^ (-8 : ℤ)
noncomputable def uFp32 : ℝ := (2 : ℝ) ^ (-24 : ℤ)

theorem bf16_vs_fp32_silent_flip [DecidableEq ι]
    {s : Finset ι} {f : ι → ℝ} {a b : ι}
    (ha : a ∉ s) (hb : b ∉ s) (hab : a ≠ b)
    (hM : 0 < fanMargin s f) {N : ℕ} (hN : 0 < N) (hNbf : (N : ℝ) * uBf16 < 1)
    (hsafe : highamGamma N uFp32 * kappa s f < 1) :
    ∃ (c : ℝ) (g : ι → ℝ),
      0 < c ∧ g a = c ∧ g b = -c ∧ (∀ i ∈ s, g i = f i) ∧
      let s' := insert a (insert b s)
      fanMargin s' g = fanMargin s f ∧
      (∀ fl_fp32 : ℝ, HighamSumBound s' g (highamGamma N uFp32) fl_fp32 → 0 < fl_fp32) ∧
      (∃ fl_bf16 : ℝ, HighamSumBound s' g (highamGamma N uBf16) fl_bf16 ∧ fl_bf16 < 0) := by
  have hu_lt : uFp32 < uBf16 := by unfold uFp32 uBf16; norm_num
  have hu_fp32_nn : 0 ≤ uFp32 := by unfold uFp32; norm_num
  have hNfp : (N : ℝ) * uFp32 < 1 := by
    have : (N : ℝ) * uFp32 < (N : ℝ) * uBf16 :=
      mul_lt_mul_of_pos_left hu_lt (Nat.cast_pos.mpr hN)
    linarith
  exact format_separation_by_cancellation_injection ha hb hab hM
    (highamGamma_nonneg hu_fp32_nn hNfp)
    (highamGamma_strictMono_u hN hu_lt hNbf)
    hsafe

end FloatCancellationFlipLaw

/-! ## Section 4: Zero-Gap Reduction-Tree Interval Enclosure & Native `binary32` Hardware-Flip Witnesses -/

section ReductionTreeHardwareInvariance

noncomputable section

inductive DeltaTree
  | leaf : DeltaTree
  | node (d : ℝ) (l r : DeltaTree) : DeltaTree

def weightedAbsSum (u : ℝ) : SumTree ℝ → ℝ
  | .leaf a => |a|
  | .add l r => (1 + u) * (weightedAbsSum u l + weightedAbsSum u r)

def ValidDelta (u : ℝ) : SumTree ℝ → DeltaTree → Prop
  | .leaf _, .leaf => True
  | .add l r, .node d dl dr => |d| ≤ u ∧ ValidDelta u l dl ∧ ValidDelta u r dr
  | _, _ => False

def evalDelta : SumTree ℝ → DeltaTree → ℝ
  | .leaf a, _ => a
  | .add l r, .node d dl dr => (evalDelta l dl + evalDelta r dr) * (1 + d)
  | .add l r, .leaf => l.exactSum + r.exactSum

def treeLo (u : ℝ) : SumTree ℝ → ℝ
  | .leaf a => a
  | .add l r =>
      let s := treeLo u l + treeLo u r
      s - u * |s|

def treeHi (u : ℝ) : SumTree ℝ → ℝ
  | .leaf a => a
  | .add l r =>
      let s := treeHi u l + treeHi u r
      s + u * |s|

lemma weightedAbsSum_nonneg {u : ℝ} (hu : 0 ≤ u) (T : SumTree ℝ) :
    0 ≤ weightedAbsSum u T := by
  induction T with
  | leaf a => exact abs_nonneg a
  | add l r ihl ihr => exact mul_nonneg (by linarith) (add_nonneg ihl ihr)

theorem abs_evalDelta_le_weightedAbsSum {u : ℝ} (hu : 0 ≤ u)
    (T : SumTree ℝ) (δ : DeltaTree) (hδ : ValidDelta u T δ) :
    |evalDelta T δ| ≤ weightedAbsSum u T := by
  induction T generalizing δ with
  | leaf a => cases δ <;> simp [evalDelta, weightedAbsSum]
  | add l r ihl ihr =>
      cases δ with
      | leaf => exact False.elim hδ
      | node d dl dr =>
          rcases hδ with ⟨hd, hdl, hdr⟩
          have hl := ihl dl hdl
          have hr := ihr dr hdr
          simp only [evalDelta, weightedAbsSum, abs_mul]
          have h1d : |1 + d| ≤ 1 + u := by
            have h1 : |1 + d| ≤ |1| + |d| := abs_add_le 1 d
            simp only [abs_one] at h1
            linarith
          have hsum : |evalDelta l dl + evalDelta r dr| ≤
              weightedAbsSum u l + weightedAbsSum u r :=
            (abs_add_le _ _).trans (add_le_add hl hr)
          have hpos : 0 ≤ weightedAbsSum u l + weightedAbsSum u r :=
            add_nonneg (weightedAbsSum_nonneg hu l) (weightedAbsSum_nonneg hu r)
          calc |evalDelta l dl + evalDelta r dr| * |1 + d|
              ≤ (weightedAbsSum u l + weightedAbsSum u r) * (1 + u) :=
                mul_le_mul hsum h1d (abs_nonneg _) hpos
            _ = (1 + u) * (weightedAbsSum u l + weightedAbsSum u r) := mul_comm _ _

theorem abs_evalDelta_sub_exactSum_le {u : ℝ} (hu : 0 ≤ u)
    (T : SumTree ℝ) (δ : DeltaTree) (hδ : ValidDelta u T δ) :
    |evalDelta T δ - T.exactSum| ≤ weightedAbsSum u T - T.absSum := by
  induction T generalizing δ with
  | leaf a => cases δ <;> simp [evalDelta, SumTree.exactSum, weightedAbsSum, SumTree.absSum]
  | add l r ihl ihr =>
      cases δ with
      | leaf => exact False.elim hδ
      | node d dl dr =>
          rcases hδ with ⟨hd, hdl, hdr⟩
          have hl_err := ihl dl hdl
          have hr_err := ihr dr hdr
          have hl_mag := abs_evalDelta_le_weightedAbsSum hu l dl hdl
          have hr_mag := abs_evalDelta_le_weightedAbsSum hu r dr hdr
          simp only [evalDelta, SumTree.exactSum, weightedAbsSum, SumTree.absSum]
          have hrew : (evalDelta l dl + evalDelta r dr) * (1 + d) - (l.exactSum + r.exactSum) =
              ((evalDelta l dl - l.exactSum) + (evalDelta r dr - r.exactSum)) +
              (evalDelta l dl + evalDelta r dr) * d := by ring
          rw [hrew]
          have htri1 := abs_add_le
            ((evalDelta l dl - l.exactSum) + (evalDelta r dr - r.exactSum))
            ((evalDelta l dl + evalDelta r dr) * d)
          have htri2 := abs_add_le (evalDelta l dl - l.exactSum) (evalDelta r dr - r.exactSum)
          have hmag : |evalDelta l dl + evalDelta r dr| ≤
              weightedAbsSum u l + weightedAbsSum u r :=
            (abs_add_le _ _).trans (add_le_add hl_mag hr_mag)
          have hpos : 0 ≤ weightedAbsSum u l + weightedAbsSum u r :=
            add_nonneg (weightedAbsSum_nonneg hu l) (weightedAbsSum_nonneg hu r)
          have hprod : |(evalDelta l dl + evalDelta r dr) * d| ≤
              (weightedAbsSum u l + weightedAbsSum u r) * u := by
            rw [abs_mul]
            exact mul_le_mul hmag hd (abs_nonneg _) hpos
          have hrhs : (1 + u) * (weightedAbsSum u l + weightedAbsSum u r) -
              (l.absSum + r.absSum) =
              (weightedAbsSum u l - l.absSum) + (weightedAbsSum u r - r.absSum) +
              (weightedAbsSum u l + weightedAbsSum u r) * u := by ring
          linarith

/-- Soundness of the recursive interval enclosure `[treeLo u T, treeHi u T]`. -/
theorem evalDelta_mem_treeInterval {u : ℝ} (_hu0 : 0 ≤ u) (hu1 : u < 1)
    (T : SumTree ℝ) (δ : DeltaTree) (hδ : ValidDelta u T δ) :
    treeLo u T ≤ evalDelta T δ ∧ evalDelta T δ ≤ treeHi u T := by
  induction T generalizing δ with
  | leaf a => cases δ <;> simp [evalDelta, treeLo, treeHi]
  | add l r ihl ihr =>
      cases δ with
      | leaf => exact False.elim hδ
      | node d dl dr =>
          rcases hδ with ⟨hd, hdl, hdr⟩
          rcases ihl dl hdl with ⟨hlo_l, hhi_l⟩
          rcases ihr dr hdr with ⟨hlo_r, hhi_r⟩
          have hd_bounds := abs_le.mp hd
          have h1d_pos : 0 ≤ 1 + d := by linarith
          simp only [evalDelta, treeLo, treeHi]
          constructor
          · set A := treeLo u l + treeLo u r
            have hA : A ≤ evalDelta l dl + evalDelta r dr := add_le_add hlo_l hlo_r
            have hmul : A * (1 + d) ≤ (evalDelta l dl + evalDelta r dr) * (1 + d) :=
              mul_le_mul_of_nonneg_right hA h1d_pos
            have hAd : -(u * |A|) ≤ A * d := by
              have h1 : |A * d| ≤ |A| * u := by
                rw [abs_mul]; exact mul_le_mul_of_nonneg_left hd (abs_nonneg A)
              have h2 := (abs_le.mp h1).1
              linarith [mul_comm |A| u]
            linarith [show A * (1 + d) = A + A * d by ring]
          · set B := treeHi u l + treeHi u r
            have hB : evalDelta l dl + evalDelta r dr ≤ B := add_le_add hhi_l hhi_r
            have hmul : (evalDelta l dl + evalDelta r dr) * (1 + d) ≤ B * (1 + d) :=
              mul_le_mul_of_nonneg_right hB h1d_pos
            have hBd : B * d ≤ u * |B| := by
              have h1 : |B * d| ≤ |B| * u := by
                rw [abs_mul]; exact mul_le_mul_of_nonneg_left hd (abs_nonneg B)
              have h2 := (abs_le.mp h1).2
              linarith [mul_comm |B| u]
            linarith [show B * (1 + d) = B + B * d by ring]

/-- Constructive exact attainment of `treeLo u T` (zero relaxation gap). -/
theorem exists_validDelta_eq_treeLo {u : ℝ} (hu : 0 ≤ u) (T : SumTree ℝ) :
    ∃ δ : DeltaTree, ValidDelta u T δ ∧ evalDelta T δ = treeLo u T := by
  induction T with
  | leaf a => exact ⟨.leaf, trivial, rfl⟩
  | add l r ihl ihr =>
      rcases ihl with ⟨dl, hdl, hel⟩
      rcases ihr with ⟨dr, hdr, her⟩
      by_cases hs : 0 ≤ treeLo u l + treeLo u r
      · refine ⟨.node (-u) dl dr, ⟨by rw [abs_neg, abs_of_nonneg hu], hdl, hdr⟩, ?_⟩
        simp only [evalDelta, treeLo, hel, her]
        rw [abs_of_nonneg hs]; ring
      · push Not at hs
        refine ⟨.node u dl dr, ⟨by rw [abs_of_nonneg hu], hdl, hdr⟩, ?_⟩
        simp only [evalDelta, treeLo, hel, her]
        rw [abs_of_neg hs]; ring

/-- Constructive exact attainment of `treeHi u T` (zero relaxation gap). -/
theorem exists_validDelta_eq_treeHi {u : ℝ} (hu : 0 ≤ u) (T : SumTree ℝ) :
    ∃ δ : DeltaTree, ValidDelta u T δ ∧ evalDelta T δ = treeHi u T := by
  induction T with
  | leaf a => exact ⟨.leaf, trivial, rfl⟩
  | add l r ihl ihr =>
      rcases ihl with ⟨dl, hdl, hel⟩
      rcases ihr with ⟨dr, hdr, her⟩
      by_cases hs : 0 ≤ treeHi u l + treeHi u r
      · refine ⟨.node u dl dr, ⟨by rw [abs_of_nonneg hu], hdl, hdr⟩, ?_⟩
        simp only [evalDelta, treeHi, hel, her]
        rw [abs_of_nonneg hs]; ring
      · push Not at hs
        refine ⟨.node (-u) dl dr, ⟨by rw [abs_neg, abs_of_nonneg hu], hdl, hdr⟩, ?_⟩
        simp only [evalDelta, treeHi, hel, her]
        rw [abs_of_neg hs]; ring

theorem all_delta_pos_iff_treeLo_pos {u : ℝ} (hu0 : 0 ≤ u) (hu1 : u < 1)
    (T : SumTree ℝ) :
    (∀ δ : DeltaTree, ValidDelta u T δ → 0 < evalDelta T δ) ↔ 0 < treeLo u T := by
  constructor
  · intro hall
    rcases exists_validDelta_eq_treeLo hu0 T with ⟨δ, hδ, heq⟩
    rw [← heq]; exact hall δ hδ
  · intro hpos δ hδ
    linarith [(evalDelta_mem_treeInterval hu0 hu1 T δ hδ).1]

theorem competing_trees_winner_iff {u : ℝ} (hu0 : 0 ≤ u) (hu1 : u < 1)
    (T₁ T₂ : SumTree ℝ) :
    (∀ δ₁ δ₂ : DeltaTree, ValidDelta u T₁ δ₁ → ValidDelta u T₂ δ₂ →
      evalDelta T₂ δ₂ < evalDelta T₁ δ₁) ↔
    treeHi u T₂ < treeLo u T₁ := by
  constructor
  · intro hall
    rcases exists_validDelta_eq_treeLo hu0 T₁ with ⟨δ₁, hδ₁, he₁⟩
    rcases exists_validDelta_eq_treeHi hu0 T₂ with ⟨δ₂, hδ₂, he₂⟩
    rw [← he₁, ← he₂]; exact hall δ₁ δ₂ hδ₁ hδ₂
  · intro hgap δ₁ δ₂ hδ₁ hδ₂
    have h1 := (evalDelta_mem_treeInterval hu0 hu1 T₁ δ₁ hδ₁).1
    have h2 := (evalDelta_mem_treeInterval hu0 hu1 T₂ δ₂ hδ₂).2
    linarith

theorem all_trees_hardware_invariant_iff {u : ℝ} (hu0 : 0 ≤ u) (hu1 : u < 1)
    (ℱ : List (SumTree ℝ)) :
    (∀ T ∈ ℱ, ∀ δ : DeltaTree, ValidDelta u T δ → 0 < evalDelta T δ) ↔
    (∀ T ∈ ℱ, 0 < treeLo u T) := by
  constructor
  · intro hall T hT; exact (all_delta_pos_iff_treeLo_pos hu0 hu1 T).mp (hall T hT)
  · intro hlo T hT δ hδ; exact (all_delta_pos_iff_treeLo_pos hu0 hu1 T).mpr (hlo T hT) δ hδ

theorem perLeaf_envelope_le_treeLo {u : ℝ} (hu : 0 ≤ u) (T : SumTree ℝ) :
    T.exactSum - (weightedAbsSum u T - T.absSum) ≤ treeLo u T := by
  rcases exists_validDelta_eq_treeLo hu T with ⟨δ, hδ, heq⟩
  have hlow := (abs_le.mp (abs_evalDelta_sub_exactSum_le hu T δ hδ)).1
  linarith

def earlyCancelTree : SumTree ℝ :=
  .add (.add (.leaf 100) (.leaf (-100))) (.leaf (1 / 20))

def delayedCancelTree : SumTree ℝ :=
  .add (.add (.leaf 100) (.leaf (1 / 20))) (.leaf (-100))

def rivalLeaf : SumTree ℝ := .leaf (1 / 25)

theorem early_vs_delayed_cancellation_separation :
    treeHi (1 / 1000) rivalLeaf < treeLo (1 / 1000) earlyCancelTree ∧
    treeLo (1 / 1000) delayedCancelTree < treeHi (1 / 1000) rivalLeaf ∧
    earlyCancelTree.exactSum -
      (weightedAbsSum (1 / 1000) earlyCancelTree - earlyCancelTree.absSum) <
      treeHi (1 / 1000) rivalLeaf := by
  norm_num [earlyCancelTree, delayedCancelTree, rivalLeaf, treeLo, treeHi,
    SumTree.exactSum, weightedAbsSum, SumTree.absSum]

/-- Native IEEE-754 `binary32` RNE addition via `Binary32.project`. -/
def flAdd32 (x y : ℝ) : ℝ := Binary32.project (x + y)
def flMul32 (x y : ℝ) : ℝ := Binary32.project (x * y)
def flFMA32 (a b c : ℝ) : ℝ := Binary32.project (a * b + c)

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
  have ht : Binary32.wordTicks (false, ⟨0x3f7fffff, by decide⟩) = ((2 ^ 24 - 1 : ℕ) * 2 ^ 125 : ℤ) :=
    by decide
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
  have ht : Binary32.wordTicks (false, ⟨0x4b800001, by decide⟩) =
      ((2 ^ 23 + 1 : ℕ) * 2 ^ 150 : ℤ) := by decide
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

/-- Unconditional native IEEE-754 `binary32` parenthesization sign-flip witness. -/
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

/-- Unconditional native IEEE-754 `binary32` FMA-toggle argmax-flip witness. -/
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
  have hexact : a * b + c = -((2 : ℝ) ^ (-46 : ℤ)) := by dsimp only [a, b, c]; norm_num
  have hfma : flFMA32 a b c = -((2 : ℝ) ^ (-46 : ℤ)) := by unfold flFMA32; rw [hexact, hpm46]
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

end

end ReductionTreeHardwareInvariance

/-! ## Section 5: Sharp Bit-Exact Standard Model for Every Binary Floating-Point Format -/

section BitExactStandardModel

variable (F : FloatFormat)

theorem step_eq_one_of_log2_le {n : ℕ} (h : n.log2 ≤ F.mantissaBits) : F.step n = 1 := by
  unfold FloatFormat.step FloatFormat.shift
  rw [Nat.sub_eq_zero_of_le h, pow_zero]

theorem roundMag_of_log2_le {n : ℕ} (h : n.log2 ≤ F.mantissaBits) : F.roundMag n = n :=
  F.roundMag_exact (by rw [step_eq_one_of_log2_le F h]; exact one_dvd n)

theorem pow_mul_step {n : ℕ} (h : F.mantissaBits ≤ n.log2) :
    2 ^ F.mantissaBits * F.step n = 2 ^ n.log2 := by
  unfold FloatFormat.step FloatFormat.shift
  rw [← pow_add]; congr 1; omega

theorem relErr_core {P s q r n R : ℕ} (hn : n = q * s + r) (hr : r < s) (hq : P ≤ q)
    (hR : R = (if s < 2 * r ∨ (s = 2 * r ∧ q % 2 = 1) then q + 1 else q) * s) :
    (2 * P + 1) * ((R : ℤ) - (n : ℤ)).natAbs ≤ n := by
  have hPq : P * s ≤ q * s := Nat.mul_le_mul_right s hq
  obtain ⟨e, he, he2, her⟩ : ∃ e : ℕ, ((R : ℤ) - (n : ℤ)).natAbs = e ∧ 2 * e ≤ s ∧ e ≤ r := by
    split_ifs at hR with hc
    · refine ⟨s - r, ?_, by omega, by omega⟩
      have e1 : R = q * s + s := by rw [hR]; ring
      generalize q * s = A at *
      omega
    · refine ⟨r, ?_, by omega, le_refl _⟩
      generalize q * s = A at *
      omega
  rw [he]
  have h3 : P * (2 * e) ≤ P * s := Nat.mul_le_mul_left P he2
  calc (2 * P + 1) * e = P * (2 * e) + e := by ring
    _ ≤ P * s + r := by omega
    _ ≤ q * s + r := by omega
    _ = n := hn.symm

/-- Optimal Jeannerod–Rump relative error bound: `(2^(m+1) + 1) * |RN(n) - n| ≤ n`. -/
theorem roundMag_relErr_sharp (n : ℕ) :
    (2 ^ (F.mantissaBits + 1) + 1) * ((F.roundMag n : ℤ) - n).natAbs ≤ n := by
  by_cases hm : n.log2 ≤ F.mantissaBits
  · rw [roundMag_of_log2_le F hm]; simp
  · have hm' : F.mantissaBits ≤ n.log2 := by omega
    have hn : n ≠ 0 := by rintro rfl; rw [Nat.log2_zero] at hm; exact hm (Nat.zero_le _)
    have hsp := F.step_pos n
    have hdm := Nat.div_add_mod' n (F.step n)
    have hr := Nat.mod_lt n hsp
    have hq : 2 ^ F.mantissaBits ≤ n / F.step n := by
      rw [Nat.le_div_iff_mul_le hsp, pow_mul_step F hm']
      exact Nat.log2_self_le hn
    have hR := F.roundMag_of_parts (n := n) (q := n / F.step n) (r := n % F.step n) hdm.symm hr
    rw [pow_succ, Nat.mul_comm (2 ^ F.mantissaBits) 2]
    exact relErr_core hdm.symm hr hq hR

def rn (z : ℤ) : ℤ := Binary32.signedMagnitude (decide (z < 0)) (F.roundMag z.natAbs)

theorem rn_of_nonneg {z : ℤ} (hz : 0 ≤ z) : rn F z = (F.roundMag z.natAbs : ℤ) := by
  simp [rn, Binary32.signedMagnitude, not_lt.mpr hz]

theorem rn_of_neg {z : ℤ} (hz : z < 0) : rn F z = -(F.roundMag z.natAbs : ℤ) := by
  simp [rn, Binary32.signedMagnitude, hz]

theorem natAbs_rn_sub (z : ℤ) :
    (rn F z - z).natAbs = ((F.roundMag z.natAbs : ℤ) - z.natAbs).natAbs := by
  rcases lt_or_ge z 0 with hz | hz
  · rw [rn_of_neg F hz]; omega
  · rw [rn_of_nonneg F hz]; omega

theorem rn_relErr (z : ℤ) :
    (2 ^ (F.mantissaBits + 1) + 1 : ℤ) * |rn F z - z| ≤ |z| := by
  have h := roundMag_relErr_sharp F z.natAbs
  rw [← natAbs_rn_sub F z] at h
  rw [Int.abs_eq_natAbs, Int.abs_eq_natAbs]
  exact_mod_cast h

theorem rn_relErr_real (z : ℤ) :
    |((rn F z : ℤ) : ℝ) - (z : ℝ)| ≤ 1 / ((2 : ℝ) ^ (F.mantissaBits + 1) + 1) * |(z : ℝ)| := by
  have h' : ((2 : ℝ) ^ (F.mantissaBits + 1) + 1) * |((rn F z : ℤ) : ℝ) - (z : ℝ)| ≤ |(z : ℝ)| := by
    have h := rn_relErr F z
    exact_mod_cast h
  have hpos : (0 : ℝ) < (2 : ℝ) ^ (F.mantissaBits + 1) + 1 := by positivity
  rw [div_mul_eq_mul_div, one_mul, le_div_iff₀ hpos]
  linarith [h']

theorem roundMag_of_lt {n : ℕ} (h : n < 2 ^ (F.mantissaBits + 1)) : F.roundMag n = n := by
  apply roundMag_of_log2_le
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · rw [Nat.log2_zero]; exact Nat.zero_le _
  · have := (Nat.log2_lt hn.ne').2 h; omega

theorem lt_pow_mul_step (n : ℕ) : n < 2 ^ (F.mantissaBits + 1) * F.step n := by
  by_cases h : F.mantissaBits ≤ n.log2
  · calc n < 2 ^ (n.log2 + 1) := Nat.lt_log2_self
      _ = 2 ^ (F.mantissaBits + 1) * F.step n := by
        rw [pow_succ, pow_succ, mul_comm (2 ^ F.mantissaBits) 2, mul_assoc, pow_mul_step F h,
          mul_comm]
  · have h' : n.log2 ≤ F.mantissaBits := by omega
    rw [step_eq_one_of_log2_le F h', mul_one]
    calc n < 2 ^ (n.log2 + 1) := Nat.lt_log2_self
      _ ≤ 2 ^ (F.mantissaBits + 1) := Nat.pow_le_pow_right (by norm_num) (by omega)

theorem log2_mono {x y : ℕ} (h : x ≤ y) : x.log2 ≤ y.log2 := by
  rcases Nat.eq_zero_or_pos x with rfl | hx
  · rw [Nat.log2_zero]; exact Nat.zero_le _
  · exact (Nat.le_log2 (by omega)).2 ((Nat.log2_self_le hx.ne').trans h)

theorem step_dvd_step {x y : ℕ} (h : x ≤ y) : F.step x ∣ F.step y := by
  unfold FloatFormat.step FloatFormat.shift
  exact pow_dvd_pow 2 (Nat.sub_le_sub_right (log2_mono h) _)

theorem roundMag_small_mul_pow {E : ℕ} (hE : E < 2 ^ (F.mantissaBits + 1)) (j : ℕ) :
    F.roundMag (E * 2 ^ j) = E * 2 ^ j := by
  rw [F.roundMag_scale, roundMag_of_lt F hE]

theorem roundMag_eq_self_iff (n : ℕ) : F.roundMag n = n ↔ F.step n ∣ n :=
  ⟨fun h => by have := F.step_dvd_roundMag n; rwa [h] at this, F.roundMag_exact⟩

theorem two_pow_mantissa_even : 2 ^ F.mantissaBits % 2 = 0 := by
  obtain ⟨j, hj⟩ : ∃ j, F.mantissaBits = j + 1 := ⟨F.mantissaBits - 1, by have := F.hmant; omega⟩
  rw [hj, pow_succ]; omega

theorem roundMag_tie_base :
    F.roundMag (2 ^ (F.mantissaBits + 1) + 1) = 2 ^ (F.mantissaBits + 1) := by
  have h2 : 2 ^ 1 ≤ 2 ^ (F.mantissaBits + 1) := Nat.pow_le_pow_right (by norm_num) (by omega)
  have hlo : 2 ^ (F.mantissaBits + 1) ≤ 2 ^ (F.mantissaBits + 1) + 1 := Nat.le_add_right _ _
  have hhi : 2 ^ (F.mantissaBits + 1) + 1 < 2 ^ (F.mantissaBits + 1 + 1) := by
    rw [pow_succ 2 (F.mantissaBits + 1)]; omega
  have hs : F.step (2 ^ (F.mantissaBits + 1) + 1) = 2 := by
    simpa using F.step_of_binade (E := 1) hlo hhi
  have heven := two_pow_mantissa_even F
  have hparts : 2 ^ (F.mantissaBits + 1) + 1 =
      2 ^ F.mantissaBits * F.step (2 ^ (F.mantissaBits + 1) + 1) + 1 := by
    rw [hs, pow_succ]
  have hR := F.roundMag_of_parts hparts (by rw [hs]; norm_num)
  rw [hR, hs, if_neg (by omega), pow_succ]

theorem roundMag_relErr_attained (k : ℕ) :
    (2 ^ (F.mantissaBits + 1) + 1) *
        ((F.roundMag ((2 ^ (F.mantissaBits + 1) + 1) * 2 ^ k) : ℤ) -
          (((2 ^ (F.mantissaBits + 1) + 1) * 2 ^ k : ℕ) : ℤ)).natAbs =
      (2 ^ (F.mantissaBits + 1) + 1) * 2 ^ k := by
  rw [F.roundMag_scale, roundMag_tie_base F]
  have key : ((2 ^ (F.mantissaBits + 1) * 2 ^ k : ℕ) : ℤ) -
      (((2 ^ (F.mantissaBits + 1) + 1) * 2 ^ k : ℕ) : ℤ) = -((2 ^ k : ℕ) : ℤ) := by
    push_cast; ring
  rw [key, Int.natAbs_neg, Int.natAbs_natCast]

theorem relErr_const_optimal {c : ℕ}
    (hc : ∀ n : ℕ, c * ((F.roundMag n : ℤ) - n).natAbs ≤ n) :
    c ≤ 2 ^ (F.mantissaBits + 1) + 1 := by
  have h := hc (2 ^ (F.mantissaBits + 1) + 1)
  rw [roundMag_tie_base F] at h
  have key : ∀ A : ℕ, ((A : ℤ) - ((A + 1 : ℕ) : ℤ)).natAbs = 1 := fun A => by omega
  rwa [key, mul_one] at h

theorem roundMag_le_of_dvd {n x : ℕ} (hx : F.step n ∣ x) (hle : n ≤ x) :
    F.roundMag n ≤ x := by
  have hs := F.step_pos n
  have hdm := Nat.div_add_mod' n (F.step n)
  obtain ⟨k, rfl⟩ := hx
  rw [Nat.mul_comm (F.step n) k] at hle ⊢
  unfold FloatFormat.roundMag; dsimp only
  split_ifs with hc
  · apply Nat.mul_le_mul_right
    by_contra hcon
    have h1 : k * F.step n ≤ n / F.step n * F.step n := Nat.mul_le_mul_right _ (by omega)
    omega
  · omega

theorem le_roundMag_of_dvd {n x : ℕ} (hx : F.step n ∣ x) (hle : x ≤ n) :
    x ≤ F.roundMag n := by
  have hs := F.step_pos n
  obtain ⟨k, rfl⟩ := hx
  rw [Nat.mul_comm (F.step n) k] at hle ⊢
  have hk : k ≤ n / F.step n := (Nat.le_div_iff_mul_le hs).2 hle
  have h2 : k * F.step n ≤ n / F.step n * F.step n := Nat.mul_le_mul_right _ hk
  unfold FloatFormat.roundMag; dsimp only
  split_ifs
  · rw [add_mul, one_mul]; omega
  · exact h2

theorem roundMag_mono : Monotone F.roundMag := by
  intro n n' hnn
  have hs := F.step_pos n
  rcases Nat.lt_trichotomy (F.shift n) (F.shift n') with hlt | heq | hgt
  · have hL : n.log2 < n'.log2 := by unfold FloatFormat.shift at hlt; omega
    have hn' : n' ≠ 0 := by rintro rfl; rw [Nat.log2_zero] at hL; omega
    have h1 : n ≤ 2 ^ n'.log2 :=
      (Nat.lt_log2_self.trans_le (Nat.pow_le_pow_right (by norm_num) hL)).le
    have h2 : 2 ^ n'.log2 ≤ n' := Nat.log2_self_le hn'
    have d1 : F.step n ∣ 2 ^ n'.log2 := pow_dvd_pow 2 (by unfold FloatFormat.shift; omega)
    have d2 : F.step n' ∣ 2 ^ n'.log2 := pow_dvd_pow 2 (by unfold FloatFormat.shift; omega)
    exact (roundMag_le_of_dvd F d1 h1).trans (le_roundMag_of_dvd F d2 h2)
  · have hss : F.step n' = F.step n := by unfold FloatFormat.step; rw [heq]
    have hdm := Nat.div_add_mod' n (F.step n)
    have hr := Nat.mod_lt n hs
    have hdm' := Nat.div_add_mod' n' (F.step n)
    have hr' := Nat.mod_lt n' hs
    have hq : n / F.step n ≤ n' / F.step n := Nat.div_le_div_right hnn
    rcases Nat.eq_or_lt_of_le hq with he | hl
    · have hrr : n % F.step n ≤ n' % F.step n := by rw [he] at hdm; omega
      rw [F.roundMag_of_parts (n := n) (q := n / F.step n) (r := n % F.step n) hdm.symm hr,
        F.roundMag_of_parts (n := n') (q := n / F.step n) (r := n' % F.step n)
          (by rw [hss, he]; exact hdm'.symm) (by rw [hss]; exact hr'), hss]
      apply Nat.mul_le_mul_right
      split_ifs <;> omega
    · have hx1 : n ≤ n' / F.step n * F.step n := by
        have h3 : (n / F.step n + 1) * F.step n ≤ n' / F.step n * F.step n :=
          Nat.mul_le_mul_right _ hl
        rw [add_mul, one_mul] at h3; omega
      have hx2 : n' / F.step n * F.step n ≤ n' := Nat.div_mul_le_self _ _
      exact (roundMag_le_of_dvd F (dvd_mul_left _ _) hx1).trans
        (le_roundMag_of_dvd F (by rw [hss]; exact dvd_mul_left _ _) hx2)
  · exfalso
    have hL : n'.log2 < n.log2 := by unfold FloatFormat.shift at hgt; omega
    have hn : n ≠ 0 := by rintro rfl; rw [Nat.log2_zero] at hL; omega
    have h1 : n' < 2 ^ n.log2 :=
      Nat.lt_log2_self.trans_le (Nat.pow_le_pow_right (by norm_num) hL)
    have h2 := Nat.log2_self_le hn
    omega

theorem roundMag_idem (n : ℕ) : F.roundMag (F.roundMag n) = F.roundMag n := by
  have hp := F.step_pos n
  have hdm := Nat.div_add_mod' n (F.step n)
  have hr := Nat.mod_lt n hp
  have hq : n / F.step n < 2 ^ (F.mantissaBits + 1) :=
    (Nat.div_lt_iff_lt_mul hp).2 (lt_pow_mul_step F n)
  have hR := F.roundMag_of_parts (n := n) (q := n / F.step n) (r := n % F.step n) hdm.symm hr
  obtain ⟨Q, hQ, hQle⟩ : ∃ Q, F.roundMag n = Q * F.step n ∧ Q ≤ 2 ^ (F.mantissaBits + 1) := by
    rw [hR]; split_ifs
    · exact ⟨_, rfl, hq⟩
    · exact ⟨_, rfl, hq.le⟩
  rw [hQ]
  unfold FloatFormat.step
  rcases Nat.lt_or_ge Q (2 ^ (F.mantissaBits + 1)) with hlt | hge
  · exact roundMag_small_mul_pow F hlt _
  · have hQe : Q = 2 ^ (F.mantissaBits + 1) := le_antisymm hQle hge
    have e : Q * 2 ^ F.shift n = 1 * 2 ^ (F.mantissaBits + 1 + F.shift n) := by
      rw [hQe, one_mul, ← pow_add]
    rw [e]
    exact roundMag_small_mul_pow F (Nat.one_lt_two_pow (by omega)) _

theorem rep_outside_cell {n r : ℕ} (hr : F.roundMag r = r) :
    r ≤ n / F.step n * F.step n ∨ n / F.step n * F.step n + F.step n ≤ r := by
  by_contra hcon
  rw [not_or, not_le, not_le] at hcon
  obtain ⟨h1, h2⟩ := hcon
  have hp := F.step_pos n
  by_cases hbig : 2 ^ F.mantissaBits ≤ n
  · have hn : n ≠ 0 := (lt_of_lt_of_le (by positivity) hbig).ne'
    have hL : F.mantissaBits ≤ n.log2 := (Nat.le_log2 hn).2 hbig
    obtain ⟨E, hE⟩ : ∃ E, n.log2 = F.mantissaBits + E := ⟨n.log2 - F.mantissaBits, by omega⟩
    have hlo : 2 ^ (F.mantissaBits + E) ≤ n := by rw [← hE]; exact Nat.log2_self_le hn
    have hhi : n < 2 ^ (F.mantissaBits + E + 1) := by rw [← hE]; exact Nat.lt_log2_self
    have hs := F.step_of_binade hlo hhi
    have hq1 : 2 ^ F.mantissaBits ≤ n / F.step n := by
      rw [Nat.le_div_iff_mul_le hp, hs, ← pow_add]; exact hlo
    have hq2 : n / F.step n < 2 ^ (F.mantissaBits + 1) :=
      (Nat.div_lt_iff_lt_mul hp).2 (lt_pow_mul_step F n)
    have hm1 : 2 ^ F.mantissaBits * F.step n ≤ n / F.step n * F.step n :=
      Nat.mul_le_mul_right _ hq1
    have hm2 : (n / F.step n + 1) * F.step n ≤ 2 ^ (F.mantissaBits + 1) * F.step n :=
      Nat.mul_le_mul_right _ hq2
    rw [add_mul, one_mul] at hm2
    have e1 : 2 ^ F.mantissaBits * F.step n = 2 ^ (F.mantissaBits + E) := by rw [hs, ← pow_add]
    have e2 : 2 ^ (F.mantissaBits + 1) * F.step n = 2 ^ (F.mantissaBits + E + 1) := by
      rw [hs, ← pow_add, show F.mantissaBits + 1 + E = F.mantissaBits + E + 1 by omega]
    have hsr := F.step_of_binade (n := r) (E := E) (by omega) (by omega)
    have hd : F.step r ∣ r := (roundMag_eq_self_iff F r).1 hr
    rw [hsr, ← hs] at hd
    obtain ⟨j, hj⟩ := hd
    rw [hj] at h1 h2
    have hj1 : n / F.step n < j := by
      by_contra hc
      have := Nat.mul_le_mul_left (F.step n) (not_lt.mp hc)
      rw [mul_comm (F.step n) (n / F.step n)] at this; omega
    have hj2 : j < n / F.step n + 1 := by
      by_contra hc
      have := Nat.mul_le_mul_left (F.step n) (not_lt.mp hc)
      rw [mul_add, mul_one, mul_comm (F.step n) (n / F.step n)] at this; omega
    omega
  · have hs : F.step n = 1 := by
      apply step_eq_one_of_log2_le
      rcases Nat.eq_zero_or_pos n with h0 | hpos
      · rw [h0, Nat.log2_zero]; exact Nat.zero_le _
      · have := (Nat.log2_lt hpos.ne').2 (not_le.mp hbig); omega
    rw [hs] at h1 h2
    simp only [Nat.div_one, Nat.mul_one] at h1 h2
    omega

theorem roundMag_nearest {n r : ℕ} (hr : F.roundMag r = r) :
    ((F.roundMag n : ℤ) - n).natAbs ≤ ((r : ℤ) - n).natAbs := by
  have hp := F.step_pos n
  have hdm := Nat.div_add_mod' n (F.step n)
  have hrm := Nat.mod_lt n hp
  have hR := F.roundMag_of_parts (n := n) (q := n / F.step n) (r := n % F.step n) hdm.symm hrm
  have hcell := rep_outside_cell F (n := n) hr
  rw [hR]; clear hR
  split_ifs with hc
  · rw [add_mul, one_mul]
    generalize n / F.step n * F.step n = A at *
    generalize n % F.step n = ρ at *
    generalize F.step n = s at *
    omega
  · generalize n / F.step n * F.step n = A at *
    generalize n % F.step n = ρ at *
    generalize F.step n = s at *
    omega

theorem roundMag_relErr_result (n : ℕ) :
    2 ^ (F.mantissaBits + 1) * ((F.roundMag n : ℤ) - n).natAbs ≤ F.roundMag n := by
  by_cases hm : n.log2 ≤ F.mantissaBits
  · rw [roundMag_of_log2_le F hm]; simp
  · have hm' : F.mantissaBits ≤ n.log2 := by omega
    have hn : n ≠ 0 := by rintro rfl; rw [Nat.log2_zero] at hm; exact hm (Nat.zero_le _)
    have hpow := pow_mul_step F hm'
    have hdvd : F.step n ∣ 2 ^ n.log2 := ⟨2 ^ F.mantissaBits, by rw [← hpow, mul_comm]⟩
    have hlow : 2 ^ n.log2 ≤ F.roundMag n := le_roundMag_of_dvd F hdvd (Nat.log2_self_le hn)
    have hnear := F.roundMag_near n
    have he2 : 2 * ((F.roundMag n : ℤ) - n).natAbs ≤ F.step n := by omega
    calc 2 ^ (F.mantissaBits + 1) * ((F.roundMag n : ℤ) - n).natAbs
        = 2 ^ F.mantissaBits * (2 * ((F.roundMag n : ℤ) - n).natAbs) := by ring
      _ ≤ 2 ^ F.mantissaBits * F.step n := Nat.mul_le_mul_left _ he2
      _ = 2 ^ n.log2 := hpow
      _ ≤ F.roundMag n := hlow

theorem roundMag_relErr_result_attained (k : ℕ) :
    2 ^ (F.mantissaBits + 1) *
        ((F.roundMag ((2 ^ (F.mantissaBits + 1) + 1) * 2 ^ k) : ℤ) -
          (((2 ^ (F.mantissaBits + 1) + 1) * 2 ^ k : ℕ) : ℤ)).natAbs =
      F.roundMag ((2 ^ (F.mantissaBits + 1) + 1) * 2 ^ k) := by
  rw [F.roundMag_scale, roundMag_tie_base F]
  have key : ((2 ^ (F.mantissaBits + 1) * 2 ^ k : ℕ) : ℤ) -
      (((2 ^ (F.mantissaBits + 1) + 1) * 2 ^ k : ℕ) : ℤ) = -((2 ^ k : ℕ) : ℤ) := by
    push_cast; ring
  rw [key, Int.natAbs_neg, Int.natAbs_natCast]

theorem roundMag_err_ufp (n : ℕ) :
    2 ^ (F.mantissaBits + 1) * ((F.roundMag n : ℤ) - n).natAbs ≤ 2 ^ n.log2 := by
  by_cases hm : n.log2 ≤ F.mantissaBits
  · rw [roundMag_of_log2_le F hm]; simp
  · have hpow := pow_mul_step F (by omega : F.mantissaBits ≤ n.log2)
    have hnear := F.roundMag_near n
    have he2 : 2 * ((F.roundMag n : ℤ) - n).natAbs ≤ F.step n := by omega
    calc 2 ^ (F.mantissaBits + 1) * ((F.roundMag n : ℤ) - n).natAbs
        = 2 ^ F.mantissaBits * (2 * ((F.roundMag n : ℤ) - n).natAbs) := by ring
      _ ≤ 2 ^ F.mantissaBits * F.step n := Nat.mul_le_mul_left _ he2
      _ = 2 ^ n.log2 := hpow

theorem roundMag_err_ufp_attained (k : ℕ) :
    2 ^ (F.mantissaBits + 1) *
        ((F.roundMag ((2 ^ (F.mantissaBits + 1) + 1) * 2 ^ k) : ℤ) -
          (((2 ^ (F.mantissaBits + 1) + 1) * 2 ^ k : ℕ) : ℤ)).natAbs =
      2 ^ ((2 ^ (F.mantissaBits + 1) + 1) * 2 ^ k).log2 := by
  have hne : 2 ^ (F.mantissaBits + 1) + 1 ≠ 0 := by positivity
  have hl : (2 ^ (F.mantissaBits + 1) + 1).log2 = F.mantissaBits + 1 := by
    apply le_antisymm
    · have h1 : 1 < 2 ^ (F.mantissaBits + 1) := Nat.one_lt_two_pow (by omega)
      have h2 : 2 ^ (F.mantissaBits + 1) + 1 < 2 ^ (F.mantissaBits + 1 + 1) := by
        rw [pow_succ 2 (F.mantissaBits + 1)]; omega
      have := (Nat.log2_lt hne).2 h2; omega
    · exact (Nat.le_log2 hne).2 (Nat.le_add_right _ _)
  rw [FloatFormat.log2_mul_two_pow (n := 2 ^ (F.mantissaBits + 1) + 1) hne k, hl,
    F.roundMag_scale, roundMag_tie_base F]
  have key : ((2 ^ (F.mantissaBits + 1) * 2 ^ k : ℕ) : ℤ) -
      (((2 ^ (F.mantissaBits + 1) + 1) * 2 ^ k : ℕ) : ℤ) = -((2 ^ k : ℕ) : ℤ) := by
    push_cast; ring
  rw [key, Int.natAbs_neg, Int.natAbs_natCast, ← pow_add]

theorem relErr_core_eq {P s q r n R : ℕ} (hn : n = q * s + r) (hr : r < s) (hq : P ≤ q)
    (hP : 0 < P) (hPeven : P % 2 = 0)
    (hR : R = (if s < 2 * r ∨ (s = 2 * r ∧ q % 2 = 1) then q + 1 else q) * s)
    (heq : (2 * P + 1) * ((R : ℤ) - (n : ℤ)).natAbs = n) :
    s = 2 * r ∧ n = (2 * P + 1) * r := by
  have hs : 0 < s := by omega
  have hPq : P * s ≤ q * s := Nat.mul_le_mul_right s hq
  split_ifs at hR with hc
  · exfalso
    have hR' : R = q * s + s := by rw [hR]; ring
    have he : ((R : ℤ) - (n : ℤ)).natAbs = s - r := by
      rw [hR', hn]; generalize q * s = A; omega
    rw [he] at heq
    have h1 : 2 * (s - r) ≤ s := by omega
    have h2 : P * (2 * (s - r)) ≤ P * s := Nat.mul_le_mul_left P h1
    have h3 : (2 * P + 1) * (s - r) = P * (2 * (s - r)) + (s - r) := by ring
    have h4 : P * (2 * (s - r)) = P * s := by omega
    have h5 : P * s = q * s := by omega
    have h6 : 2 * (s - r) = s := Nat.eq_of_mul_eq_mul_left hP h4
    have h7 : P = q := Nat.eq_of_mul_eq_mul_right hs h5
    omega
  · have he : ((R : ℤ) - (n : ℤ)).natAbs = r := by
      rw [hR, hn]; generalize q * s = A; omega
    rw [he] at heq
    have h1 : 2 * r ≤ s := by omega
    have h2 : P * (2 * r) ≤ P * s := Nat.mul_le_mul_left P h1
    have h3 : (2 * P + 1) * r = P * (2 * r) + r := by ring
    have h4 : P * (2 * r) = P * s := by omega
    have h6 : 2 * r = s := Nat.eq_of_mul_eq_mul_left hP h4
    exact ⟨h6.symm, heq.symm⟩

/-- Exact equality set of the Jeannerod–Rump bound: `n = 0` or `n = (2^(m+1) + 1) * 2^k`. -/
theorem roundMag_relErr_eq_iff (n : ℕ) :
    (2 ^ (F.mantissaBits + 1) + 1) * ((F.roundMag n : ℤ) - n).natAbs = n ↔
      n = 0 ∨ ∃ k : ℕ, n = (2 ^ (F.mantissaBits + 1) + 1) * 2 ^ k := by
  constructor
  · intro heq
    by_cases hm : n.log2 ≤ F.mantissaBits
    · left
      rw [roundMag_of_log2_le F hm] at heq
      simpa using heq.symm
    · right
      have hm' : F.mantissaBits ≤ n.log2 := by omega
      have hn : n ≠ 0 := by rintro rfl; rw [Nat.log2_zero] at hm; exact hm (Nat.zero_le _)
      have hsp := F.step_pos n
      have hdm := Nat.div_add_mod' n (F.step n)
      have hr := Nat.mod_lt n hsp
      have hq : 2 ^ F.mantissaBits ≤ n / F.step n := by
        rw [Nat.le_div_iff_mul_le hsp, pow_mul_step F hm']
        exact Nat.log2_self_le hn
      have hR := F.roundMag_of_parts (n := n) (q := n / F.step n) (r := n % F.step n) hdm.symm hr
      have hs2 : F.step n = 2 * 2 ^ (n.log2 - F.mantissaBits - 1) := by
        unfold FloatFormat.step FloatFormat.shift
        rw [← pow_succ']; congr 1; omega
      have heq' := heq
      rw [pow_succ, mul_comm (2 ^ F.mantissaBits) 2] at heq'
      obtain ⟨h1, h2⟩ := relErr_core_eq hdm.symm hr hq (by positivity)
        (two_pow_mantissa_even F) hR heq'
      refine ⟨n.log2 - F.mantissaBits - 1, ?_⟩
      have hr' : n % F.step n = 2 ^ (n.log2 - F.mantissaBits - 1) := by omega
      calc n = (2 * 2 ^ F.mantissaBits + 1) * (n % F.step n) := h2
        _ = (2 ^ (F.mantissaBits + 1) + 1) * 2 ^ (n.log2 - F.mantissaBits - 1) := by
          rw [hr', pow_succ, mul_comm (2 ^ F.mantissaBits) 2]
  · rintro (rfl | ⟨k, rfl⟩)
    · simp [FloatFormat.roundMag_zero]
    · exact roundMag_relErr_attained F k

def Representable (z : ℤ) : Prop := F.roundMag z.natAbs = z.natAbs
instance (z : ℤ) : Decidable (Representable F z) := inferInstanceAs (Decidable (_ = _))

@[simp] theorem natAbs_rn (z : ℤ) : (rn F z).natAbs = F.roundMag z.natAbs :=
  Binary32.natAbs_signedMagnitude _ _

theorem rep_iff (z : ℤ) : Representable F z ↔ F.step z.natAbs ∣ z.natAbs := roundMag_eq_self_iff F _
theorem rep_zero : Representable F 0 := by simp [Representable, FloatFormat.roundMag_zero]
theorem rep_neg_iff (z : ℤ) : Representable F (-z) ↔ Representable F z := by simp [Representable]

theorem rn_of_rep {z : ℤ} (hz : Representable F z) : rn F z = z := by
  rcases lt_or_ge z 0 with h | h
  · rw [rn_of_neg F h, hz]; omega
  · rw [rn_of_nonneg F h, hz]; omega

theorem rep_rn (z : ℤ) : Representable F (rn F z) := by
  unfold Representable; rw [natAbs_rn, roundMag_idem]

theorem rn_idem (z : ℤ) : rn F (rn F z) = rn F z := rn_of_rep F (rep_rn F z)

theorem rn_neg (z : ℤ) : rn F (-z) = -rn F z := by
  rcases lt_trichotomy z 0 with h | rfl | h
  · rw [rn_of_nonneg F (by omega), rn_of_neg F h, Int.natAbs_neg, neg_neg]
  · simp [rn, Binary32.signedMagnitude, FloatFormat.roundMag_zero]
  · rw [rn_of_neg F (by omega), rn_of_nonneg F h.le, Int.natAbs_neg]

theorem rn_mono : Monotone (rn F) := by
  intro x y hxy
  rcases lt_or_ge x 0 with hx | hx <;> rcases lt_or_ge y 0 with hy | hy
  · rw [rn_of_neg F hx, rn_of_neg F hy]
    have := roundMag_mono F (show y.natAbs ≤ x.natAbs by omega); omega
  · rw [rn_of_neg F hx, rn_of_nonneg F hy]; omega
  · omega
  · rw [rn_of_nonneg F hx, rn_of_nonneg F hy]
    have := roundMag_mono F (show x.natAbs ≤ y.natAbs by omega); omega

theorem rn_relErr_result (z : ℤ) :
    (2 ^ (F.mantissaBits + 1) : ℤ) * |rn F z - z| ≤ |rn F z| := by
  have h := roundMag_relErr_result F z.natAbs
  rw [← natAbs_rn_sub F z, ← natAbs_rn F z] at h
  rw [Int.abs_eq_natAbs, Int.abs_eq_natAbs]
  exact_mod_cast h

theorem rn_nearest {r : ℤ} (hr : Representable F r) (z : ℤ) : |rn F z - z| ≤ |r - z| := by
  have h := roundMag_nearest F (n := z.natAbs) hr
  have h2 : (((r.natAbs : ℕ) : ℤ) - (z.natAbs : ℤ)).natAbs ≤ (r - z).natAbs := by omega
  rw [Int.abs_eq_natAbs, Int.abs_eq_natAbs, natAbs_rn_sub]
  exact_mod_cast h.trans h2

/-- Min property: for representable `a, b`, `|rn (a + b) - (a + b)| ≤ min |a| |b|`. -/
theorem rn_add_min {a b : ℤ} (ha : Representable F a) (hb : Representable F b) :
    |rn F (a + b) - (a + b)| ≤ min |a| |b| := by
  refine le_min ?_ ?_
  · calc |rn F (a + b) - (a + b)| ≤ |b - (a + b)| := rn_nearest F hb (a + b)
      _ = |a| := by rw [show b - (a + b) = -a by ring, abs_neg]
  · calc |rn F (a + b) - (a + b)| ≤ |a - (a + b)| := rn_nearest F ha (a + b)
      _ = |b| := by rw [show a - (a + b) = -b by ring, abs_neg]

section StandardModelWitnesses

open FloatFormat

theorem fp4_relErr_planted :
    fp4_e2m1.roundMag 5 = 4 ∧
      (2 ^ (fp4_e2m1.mantissaBits + 1) + 1) * ((fp4_e2m1.roundMag 5 : ℤ) - 5).natAbs = 5 ∧
      ¬ (2 ^ (fp4_e2m1.mantissaBits + 1) + 2) * ((fp4_e2m1.roundMag 5 : ℤ) - 5).natAbs ≤ 5 := by
  decide

theorem fp4_relErr_off_family :
    fp4_e2m1.roundMag 7 = 8 ∧
      (2 ^ (fp4_e2m1.mantissaBits + 1) + 1) * ((fp4_e2m1.roundMag 7 : ℤ) - 7).natAbs ≠ 7 := by
  decide

theorem four_formats_tie :
    binary32.roundMag (2 ^ 24 + 1) = 2 ^ 24 ∧ bfloat16.roundMag (2 ^ 8 + 1) = 2 ^ 8 ∧
      fp8_e4m3.roundMag (2 ^ 4 + 1) = 2 ^ 4 ∧ fp4_e2m1.roundMag (2 ^ 2 + 1) = 2 ^ 2 := by
  decide

theorem fp4_idem_planted :
    fp4_e2m1.roundMag 7 = 8 ∧ fp4_e2m1.roundMag (fp4_e2m1.roundMag 7) = fp4_e2m1.roundMag 7 ∧
      fp4_e2m1.step (fp4_e2m1.roundMag 7) ≠ fp4_e2m1.step 7 := by
  decide

theorem fp4_nearest_planted :
    fp4_e2m1.roundMag 6 = 6 ∧
      ((fp4_e2m1.roundMag 7 : ℤ) - 7).natAbs = ((6 : ℤ) - 7).natAbs ∧
      fp4_e2m1.roundMag 7 ≠ 7 ∧
      ¬ ((fp4_e2m1.roundMag 7 : ℤ) - 7).natAbs ≤ ((7 : ℤ) - 7).natAbs := by
  decide

theorem fp4_add_min_witness :
    Representable fp4_e2m1 6 ∧ Representable fp4_e2m1 (-1) ∧
      |rn fp4_e2m1 (6 + -1) - (6 + -1)| = min |(6 : ℤ)| |(-1 : ℤ)| := by
  refine ⟨by decide, by decide, ?_⟩
  rw [show rn fp4_e2m1 (6 + -1) = 4 by decide]
  norm_num

theorem fp4_add_min_needs_rep :
    ¬ Representable fp4_e2m1 5 ∧ ¬ |rn fp4_e2m1 (0 + 5) - (0 + 5)| ≤ min |(0 : ℤ)| |(5 : ℤ)| := by
  refine ⟨by decide, ?_⟩
  rw [show rn fp4_e2m1 (0 + 5) = 4 by decide]
  norm_num

end StandardModelWitnesses

end BitExactStandardModel

/-! ## Section 6: Error-Free Transformations, Bit-Exact Trees & Lange–Rump Bound -/

section BitExactSummation

section ErrorFree

variable (F : FloatFormat)

/-- The rounding error `a + b - rn (a + b)` of two representable values is representable. -/
theorem rep_add_err {a b : ℤ} (ha : Representable F a) (hb : Representable F b) :
    Representable F (a + b - rn F (a + b)) := by
  wlog hab : b.natAbs ≤ a.natAbs generalizing a b
  · have := this hb ha (by omega)
    rwa [add_comm b a] at this
  have hgb : F.step b.natAbs ∣ b.natAbs := (rep_iff F b).1 hb
  have hga : F.step b.natAbs ∣ a.natAbs := (step_dvd_step F hab).trans ((rep_iff F a).1 ha)
  have hsum : F.step b.natAbs ∣ (a + b).natAbs :=
    Int.ofNat_dvd_left.1 (dvd_add (Int.ofNat_dvd_left.2 hga) (Int.ofNat_dvd_left.2 hgb))
  have hrnd : F.step b.natAbs ∣ (rn F (a + b)).natAbs := by
    rw [natAbs_rn]; exact F.roundMag_preserves_grid hsum
  have hge : F.step b.natAbs ∣ (a + b - rn F (a + b)).natAbs :=
    Int.ofNat_dvd_left.1 (dvd_sub (Int.ofNat_dvd_left.2 hsum) (Int.ofNat_dvd_left.2 hrnd))
  have hle : (a + b - rn F (a + b)).natAbs ≤ b.natAbs := by
    have h := rn_add_min F ha hb
    have h2 : |a + b - rn F (a + b)| ≤ |b| := by
      rw [abs_sub_comm]; exact h.trans (min_le_right _ _)
    rw [Int.abs_eq_natAbs, Int.abs_eq_natAbs] at h2
    exact_mod_cast h2
  have hlt := lt_pow_mul_step F b.natAbs
  obtain ⟨E, hE⟩ := hge
  have hE' : E < 2 ^ (F.mantissaBits + 1) := by
    by_contra hc
    have h3 : 2 ^ (F.mantissaBits + 1) * F.step b.natAbs ≤ E * F.step b.natAbs :=
      Nat.mul_le_mul_right _ (not_lt.mp hc)
    rw [mul_comm E] at h3; omega
  unfold Representable
  rw [hE, mul_comm]
  exact roundMag_small_mul_pow F hE' _

theorem dekker_same {A B : ℕ} (hA : F.roundMag A = A) (hBA : B ≤ A) :
    A ≤ F.roundMag (A + B) ∧
      F.roundMag (F.roundMag (A + B) - A) = F.roundMag (A + B) - A := by
  have h1 : A ≤ F.roundMag (A + B) := by
    have := roundMag_mono F (show A ≤ A + B by omega); rwa [hA] at this
  have h2 : F.roundMag (A + B) ≤ 2 * A := by
    have := roundMag_mono F (show A + B ≤ A * 2 ^ 1 by omega)
    rw [F.roundMag_scale, hA] at this; omega
  refine ⟨h1, ?_⟩
  have hg1 : F.step A ∣ A := (roundMag_eq_self_iff F A).1 hA
  have hg2 : F.step A ∣ F.roundMag (A + B) :=
    (step_dvd_step F (by omega)).trans (F.step_dvd_roundMag _)
  obtain ⟨E, hE⟩ : F.step A ∣ F.roundMag (A + B) - A := Nat.dvd_sub hg2 hg1
  have hlt := lt_pow_mul_step F A
  have hE' : E < 2 ^ (F.mantissaBits + 1) := by
    by_contra hc
    have h3 : 2 ^ (F.mantissaBits + 1) * F.step A ≤ E * F.step A :=
      Nat.mul_le_mul_right _ (not_lt.mp hc)
    rw [mul_comm E] at h3; omega
  rw [hE, mul_comm]
  exact roundMag_small_mul_pow F hE' _

theorem dekker_opp {A B : ℕ} (hA : F.roundMag A = A) (hB : F.roundMag B = B) (hBA : B ≤ A) :
    F.roundMag (A - B) ≤ A ∧
      F.roundMag (A - F.roundMag (A - B)) = A - F.roundMag (A - B) := by
  have h1 : F.roundMag (A - B) ≤ A := by
    have := roundMag_mono F (show A - B ≤ A by omega); rwa [hA] at this
  refine ⟨h1, ?_⟩
  by_cases hex : F.step (A - B) ∣ A - B
  · rw [F.roundMag_exact hex, show A - (A - B) = B by omega, hB]
  · have hgB : F.step B ∣ B := (roundMag_eq_self_iff F B).1 hB
    have hgA : F.step B ∣ A := (step_dvd_step F hBA).trans ((roundMag_eq_self_iff F A).1 hA)
    have hgx : F.step B ∣ A - B := Nat.dvd_sub hgA hgB
    have hlt2 : 2 * F.step B ≤ F.step (A - B) := by
      have hsh : F.shift B < F.shift (A - B) := by
        by_contra hc
        exact hex ((pow_dvd_pow 2 (not_lt.mp hc)).trans hgx)
      unfold FloatFormat.step
      rw [← pow_succ']
      exact Nat.pow_le_pow_right (by norm_num) hsh
    have hhA : F.step (A - B) ∣ A :=
      (step_dvd_step F (by omega)).trans ((roundMag_eq_self_iff F A).1 hA)
    have hhs : F.step (A - B) ∣ F.roundMag (A - B) := F.step_dvd_roundMag _
    obtain ⟨E, hE⟩ : F.step (A - B) ∣ A - F.roundMag (A - B) := Nat.dvd_sub hhA hhs
    have hnear := F.roundMag_near (A - B)
    have hBlt := lt_pow_mul_step F B
    have hm1 : 2 ^ (F.mantissaBits + 1) * F.step B ≤ 2 ^ F.mantissaBits * F.step (A - B) :=
      calc 2 ^ (F.mantissaBits + 1) * F.step B = 2 ^ F.mantissaBits * (2 * F.step B) := by ring
        _ ≤ 2 ^ F.mantissaBits * F.step (A - B) := Nat.mul_le_mul_left _ hlt2
    have h6 : F.step (A - B) ≤ 2 ^ F.mantissaBits * F.step (A - B) :=
      Nat.le_mul_of_pos_left _ (by positivity)
    have hE' : E < 2 ^ (F.mantissaBits + 1) := by
      by_contra hc
      have h3 : 2 ^ (F.mantissaBits + 1) * F.step (A - B) ≤ E * F.step (A - B) :=
        Nat.mul_le_mul_right _ (not_lt.mp hc)
      have h4 : 2 ^ (F.mantissaBits + 1) * F.step (A - B) =
          2 * (2 ^ F.mantissaBits * F.step (A - B)) := by ring
      rw [mul_comm E] at h3; omega
    rw [hE, mul_comm]
    exact roundMag_small_mul_pow F hE' _

theorem rep_rn_add_sub {a b : ℤ} (ha : Representable F a) (hb : Representable F b)
    (hab : b.natAbs ≤ a.natAbs) :
    Representable F (rn F (a + b) - a) := by
  wlog h0 : 0 ≤ a generalizing a b
  · have h := this (a := -a) (b := -b) ((rep_neg_iff F a).2 ha) ((rep_neg_iff F b).2 hb)
      (by simpa using hab) (by omega)
    rw [show -a + -b = -(a + b) by ring, rn_neg,
      show -rn F (a + b) - -a = -(rn F (a + b) - a) by ring, rep_neg_iff] at h
    exact h
  obtain ⟨A, rfl⟩ : ∃ A : ℕ, a = A := ⟨a.natAbs, by omega⟩
  have hA : F.roundMag A = A := by simpa [Representable] using ha
  rcases le_or_gt 0 b with hb0 | hb0
  · obtain ⟨B, rfl⟩ : ∃ B : ℕ, b = B := ⟨b.natAbs, by omega⟩
    have hBA : B ≤ A := by simpa using hab
    obtain ⟨h1, h3⟩ := dekker_same F hA hBA
    rw [show (A : ℤ) + B = ((A + B : ℕ) : ℤ) by push_cast; ring,
      rn_of_nonneg F (z := ((A + B : ℕ) : ℤ)) (by positivity)]
    unfold Representable
    have : (((F.roundMag ((A + B : ℕ) : ℤ).natAbs : ℕ) : ℤ) - A).natAbs =
        F.roundMag (A + B) - A := by rw [Int.natAbs_natCast]; omega
    rw [this, h3]
  · obtain ⟨B, hB⟩ : ∃ B : ℕ, b = -(B : ℤ) := ⟨b.natAbs, by omega⟩
    subst hB
    have hBA : B ≤ A := by simpa using hab
    have hB : F.roundMag B = B := by simpa [Representable] using hb
    obtain ⟨h1, h3⟩ := dekker_opp F hA hB hBA
    rw [show (A : ℤ) + -(B : ℤ) = ((A - B : ℕ) : ℤ) by push_cast [Nat.cast_sub hBA]; ring,
      rn_of_nonneg F (z := ((A - B : ℕ) : ℤ)) (by positivity)]
    unfold Representable
    have : (((F.roundMag ((A - B : ℕ) : ℤ).natAbs : ℕ) : ℤ) - A).natAbs =
        A - F.roundMag (A - B) := by rw [Int.natAbs_natCast]; omega
    rw [this, h3]

/-- Dekker's `Fast2Sum` is exact in every binary format when `|b| ≤ |a|`. -/
theorem fast2sum {a b : ℤ} (ha : Representable F a) (hb : Representable F b)
    (hab : b.natAbs ≤ a.natAbs) :
    rn F (rn F (a + b) - a) = rn F (a + b) - a ∧
      rn F (b - rn F (rn F (a + b) - a)) = a + b - rn F (a + b) := by
  have hz : rn F (rn F (a + b) - a) = rn F (a + b) - a := rn_of_rep F (rep_rn_add_sub F ha hb hab)
  refine ⟨hz, ?_⟩
  rw [hz, show b - (rn F (a + b) - a) = a + b - rn F (a + b) by ring]
  exact rn_of_rep F (rep_add_err F ha hb)

/-- Sterbenz's Lemma: for representable `B ≤ A ≤ 2 B`, `A - B` is exact. -/
theorem sterbenz {A B : ℕ} (hA : F.roundMag A = A) (hB : F.roundMag B = B) (hBA : B ≤ A)
    (hA2 : A ≤ 2 * B) : F.roundMag (A - B) = A - B := by
  have hgB : F.step B ∣ B := (roundMag_eq_self_iff F B).1 hB
  have hgA : F.step B ∣ A := (step_dvd_step F hBA).trans ((roundMag_eq_self_iff F A).1 hA)
  obtain ⟨E, hE⟩ : F.step B ∣ A - B := Nat.dvd_sub hgA hgB
  have hlt := lt_pow_mul_step F B
  have hE' : E < 2 ^ (F.mantissaBits + 1) := by
    by_contra hc
    have h3 : 2 ^ (F.mantissaBits + 1) * F.step B ≤ E * F.step B :=
      Nat.mul_le_mul_right _ (not_lt.mp hc)
    rw [mul_comm E] at h3; omega
  rw [hE, mul_comm]
  exact roundMag_small_mul_pow F hE' _

def twoSumTail (a b : ℤ) : ℤ :=
  let s := rn F (a + b)
  let a' := rn F (s - b)
  let b' := rn F (s - a')
  rn F (rn F (a - a') + rn F (b - b'))

/-- Branch-free six-rounding `TwoSum` (Møller–Knuth) is exact in every binary format. -/
theorem two_sum {a b : ℤ} (ha : Representable F a) (hb : Representable F b) :
    twoSumTail F a b = a + b - rn F (a + b) := by
  have he := rep_add_err F ha hb
  simp only [twoSumTail]
  rcases le_total a.natAbs b.natAbs with hab | hab
  · have h1 : rn F (rn F (a + b) - b) = rn F (a + b) - b := by
      have := rep_rn_add_sub F hb ha hab
      rw [add_comm b a] at this
      exact rn_of_rep F this
    rw [h1, show rn F (a + b) - (rn F (a + b) - b) = b by ring, rn_of_rep F hb, sub_self,
      show a - (rn F (a + b) - b) = a + b - rn F (a + b) by ring, rn_of_rep F he,
      rn_of_rep F (rep_zero F), add_zero, rn_of_rep F he]
  · generalize hs : rn F (a + b) = s at he ⊢
    have hrs : Representable F s := hs ▸ rep_rn F _
    have hemin : |s - (a + b)| ≤ min |a| |b| := hs ▸ rn_add_min F ha hb
    have hB : Representable F (rn F (s - b) - a) := by
      have hne : Representable F (-(a + b - s)) := (rep_neg_iff F _).2 he
      have hle : (-(a + b - s)).natAbs ≤ a.natAbs := by
        have h3 : |s - (a + b)| ≤ |a| := hemin.trans (min_le_left _ _)
        rw [Int.abs_eq_natAbs, Int.abs_eq_natAbs] at h3
        have h2 : (-(a + b - s)).natAbs = (s - (a + b)).natAbs := by omega
        rw [h2]; exact_mod_cast h3
      have h4 := rep_rn_add_sub F ha hne hle
      rwa [show a + -(a + b - s) = s - b by ring] at h4
    have hδa : rn F (a - rn F (s - b)) = a - rn F (s - b) := by
      apply rn_of_rep
      rw [show a - rn F (s - b) = -(rn F (s - b) - a) by ring]
      exact (rep_neg_iff F _).2 hB
    have hA : Representable F (s - rn F (s - b)) := by
      rcases le_or_gt b.natAbs s.natAbs with hbs | hbs
      · have h4 := rep_rn_add_sub F hrs ((rep_neg_iff F b).2 hb) (by simpa using hbs)
        rw [show s + -b = s - b by ring] at h4
        rw [show s - rn F (s - b) = -(rn F (s - b) - s) by ring]
        exact (rep_neg_iff F _).2 h4
      · have hbR : F.roundMag b.natAbs = b.natAbs := hb
        have haR : F.roundMag a.natAbs = a.natAbs := ha
        have hlt : (a + b).natAbs < b.natAbs := by
          by_contra hc
          have h5 := roundMag_mono F (not_lt.mp hc)
          rw [hbR] at h5
          have h6 : s.natAbs = F.roundMag (a + b).natAbs := by rw [← hs, natAbs_rn]
          omega
        have hexact : Representable F (a + b) := by
          have hst := sterbenz F haR hbR hab (by omega)
          have h7 : (a + b).natAbs = a.natAbs - b.natAbs := by omega
          show F.roundMag (a + b).natAbs = (a + b).natAbs
          rw [h7]; exact hst
        have hs' : s = a + b := by rw [← hs]; exact rn_of_rep F hexact
        rw [hs', show a + b - b = a by ring, rn_of_rep F ha, show a + b - a = b by ring]
        exact hb
    have hε : Representable F (s - b - rn F (s - b)) := by
      have h8 := rep_add_err F hrs ((rep_neg_iff F b).2 hb)
      rwa [show s + -b = s - b by ring] at h8
    have hδb : rn F (b - (s - rn F (s - b))) = b - (s - rn F (s - b)) := by
      apply rn_of_rep
      rw [show b - (s - rn F (s - b)) = -(s - b - rn F (s - b)) by ring]
      exact (rep_neg_iff F _).2 hε
    rw [rn_of_rep F hA, hδb, hδa,
      show a - rn F (s - b) + (b - (s - rn F (s - b))) = a + b - s by ring]
    exact rn_of_rep F he

theorem two_sum_split {a b : ℤ} (ha : Representable F a) (hb : Representable F b) :
    rn F (a + b) + twoSumTail F a b = a + b := by
  rw [two_sum F ha hb]; ring

theorem representable_ticks (w : ℕ) : Representable F (F.ticks w) := by
  show F.roundMag (F.ticks w).natAbs = (F.ticks w).natAbs
  rw [FloatFormat.natAbs_ticks]
  exact roundMag_small_mul_pow F (F.significand_lt w) _

theorem add?_eq_rn {finite : ℕ → Prop} [DecidablePred finite] {maxMag a b : ℕ} {z : ℤ}
    (hz : F.add? finite maxMag a b = some z) : z = rn F (F.ticks a + F.ticks b) := by
  unfold FloatFormat.add? at hz
  split at hz <;> simp only [reduceCtorEq] at hz
  split at hz <;> simp only [Option.some.injEq, reduceCtorEq] at hz
  subst z; rfl

theorem add?_standard_model {finite : ℕ → Prop} [DecidablePred finite] {maxMag a b : ℕ} {z : ℤ}
    (hz : F.add? finite maxMag a b = some z) :
    (2 ^ (F.mantissaBits + 1) + 1 : ℤ) * |z - (F.ticks a + F.ticks b)| ≤ |F.ticks a + F.ticks b| ∧
      |z - (F.ticks a + F.ticks b)| ≤ min |F.ticks a| |F.ticks b| ∧
      Representable F (F.ticks a + F.ticks b - z) := by
  rw [add?_eq_rn F hz]
  exact ⟨rn_relErr F _, rn_add_min F (representable_ticks F a) (representable_ticks F b),
    rep_add_err F (representable_ticks F a) (representable_ticks F b)⟩

end ErrorFree

section BitExactTreesAndRump

noncomputable def toRealTree : SumTree ℤ → SumTree ℝ
  | .leaf z => .leaf (z : ℝ)
  | .add l r => .add (toRealTree l) (toRealTree r)

def flTree (F : FloatFormat) : SumTree ℤ → ℤ
  | .leaf z => z
  | .add l r => rn F (flTree F l + flTree F r)

def intSum : SumTree ℤ → ℤ
  | .leaf z => z
  | .add l r => intSum l + intSum r

theorem depth_toRealTree : ∀ t : SumTree ℤ, (toRealTree t).depth = t.depth
  | .leaf _ => rfl
  | .add l r => by simp only [toRealTree, SumTree.depth, depth_toRealTree l, depth_toRealTree r]

theorem exactSum_toRealTree : ∀ t : SumTree ℤ, (toRealTree t).exactSum = (intSum t : ℝ)
  | .leaf _ => rfl
  | .add l r => by
    simp only [toRealTree, SumTree.exactSum, intSum, exactSum_toRealTree l,
      exactSum_toRealTree r, Int.cast_add]

theorem flTree_roundedEval (F : FloatFormat) :
    ∀ t : SumTree ℤ, RoundedEval (1 / ((2 : ℝ) ^ (F.mantissaBits + 1) + 1)) (toRealTree t)
      ((flTree F t : ℤ) : ℝ)
  | .leaf z => RoundedEval.leaf (z : ℝ)
  | .add l r => by
    refine RoundedEval.add (flTree_roundedEval F l) (flTree_roundedEval F r) ?_
    have h := rn_relErr_real F (flTree F l + flTree F r)
    push_cast at h
    simpa only [flTree] using h

theorem flTree_safe_margin {ι : Type*} {s : Finset ι} {f : ι → ℝ} (F : FloatFormat)
    (t : SumTree ℤ) (hdu : (t.depth : ℝ) * (1 / ((2 : ℝ) ^ (F.mantissaBits + 1) + 1)) < 1)
    (hexact : (toRealTree t).exactSum = fanMargin s f)
    (habs : (toRealTree t).absSum = grossMass s f) (hM : 0 < fanMargin s f)
    (hcond : highamGamma t.depth (1 / ((2 : ℝ) ^ (F.mantissaBits + 1) + 1)) *
      (2 * classShare s f - 1) < 1) :
    0 < flTree F t := by
  have h := tree_rounding_safe_margin (by positivity) (by rwa [depth_toRealTree]) hexact habs hM
    (by rwa [depth_toRealTree]) (flTree_roundedEval F t)
  exact_mod_cast h

theorem roundedEval_mono_rate {u u' : ℝ} (huu : u ≤ u') :
    ∀ {t : SumTree ℝ} {v : ℝ}, RoundedEval u t v → RoundedEval u' t v
  | _, _, .leaf x => .leaf x
  | _, _, .add hl hr hfl =>
    .add (roundedEval_mono_rate huu hl) (roundedEval_mono_rate huu hr)
      (hfl.trans (mul_le_mul_of_nonneg_right huu (abs_nonneg _)))

def tieTree (F : FloatFormat) : SumTree ℤ := .add (.leaf (2 ^ (F.mantissaBits + 1))) (.leaf 1)

theorem flTree_tieTree (F : FloatFormat) : flTree F (tieTree F) = 2 ^ (F.mantissaBits + 1) := by
  show rn F (2 ^ (F.mantissaBits + 1) + 1) = 2 ^ (F.mantissaBits + 1)
  rw [rn_of_nonneg F (z := 2 ^ (F.mantissaBits + 1) + 1) (by positivity)]
  have h : ((2 : ℤ) ^ (F.mantissaBits + 1) + 1).natAbs = 2 ^ (F.mantissaBits + 1) + 1 := by
    have := Int.natAbs_natCast (2 ^ (F.mantissaBits + 1) + 1)
    push_cast at this; exact this
  rw [h, roundMag_tie_base F]
  norm_cast

theorem toRealTree_tieTree (F : FloatFormat) :
    toRealTree (tieTree F) = .add (.leaf ((2 : ℝ) ^ (F.mantissaBits + 1))) (.leaf 1) := by
  simp [toRealTree, tieTree]

theorem tieTree_rate_le (F : FloatFormat) {u : ℝ}
    (h : RoundedEval u (toRealTree (tieTree F)) ((flTree F (tieTree F) : ℤ) : ℝ)) :
    1 / ((2 : ℝ) ^ (F.mantissaBits + 1) + 1) ≤ u := by
  rw [toRealTree_tieTree, flTree_tieTree] at h
  generalize hv : (((2 ^ (F.mantissaBits + 1) : ℤ)) : ℝ) = v at h
  cases h with
  | add hl hr hfl =>
    cases hl; cases hr
    have hpos : (0 : ℝ) < (2 : ℝ) ^ (F.mantissaBits + 1) + 1 := by positivity
    push_cast at hv; subst hv
    rw [show (2 : ℝ) ^ (F.mantissaBits + 1) - ((2 : ℝ) ^ (F.mantissaBits + 1) + 1) = -1 by ring,
      abs_neg, abs_one, abs_of_pos hpos] at hfl
    rw [div_le_iff₀ hpos]; linarith

theorem flTree_roundedEval_iff (F : FloatFormat) (u : ℝ) :
    (∀ t : SumTree ℤ, RoundedEval u (toRealTree t) ((flTree F t : ℤ) : ℝ)) ↔
      1 / ((2 : ℝ) ^ (F.mantissaBits + 1) + 1) ≤ u :=
  ⟨fun h => tieTree_rate_le F (h (tieTree F)),
    fun hu t => roundedEval_mono_rate hu (flTree_roundedEval F t)⟩

theorem flTree_higham_bound (F : FloatFormat) (t : SumTree ℤ)
    (hdu : (t.depth : ℝ) * (1 / ((2 : ℝ) ^ (F.mantissaBits + 1) + 1)) < 1) :
    |((flTree F t : ℤ) : ℝ) - (intSum t : ℝ)| ≤
      highamGamma t.depth (1 / ((2 : ℝ) ^ (F.mantissaBits + 1) + 1)) * (toRealTree t).absSum := by
  have h := roundedEval_higham_bound (by positivity) (t := toRealTree t)
    (by rwa [depth_toRealTree]) (flTree_roundedEval F t)
  rwa [depth_toRealTree, exactSum_toRealTree] at h

def leafCount : SumTree ℤ → ℕ
  | .leaf _ => 1
  | .add l r => leafCount l + leafCount r

def absSumNat : SumTree ℤ → ℕ
  | .leaf z => z.natAbs
  | .add l r => absSumNat l + absSumNat r

theorem leafCount_pos : ∀ t : SumTree ℤ, 0 < leafCount t
  | .leaf _ => Nat.one_pos
  | .add l _ => Nat.add_pos_left (leafCount_pos l) _

theorem natAbs_intSum_le : ∀ t : SumTree ℤ, (intSum t).natAbs ≤ absSumNat t
  | .leaf _ => le_rfl
  | .add l r => by
    have hl := natAbs_intSum_le l
    have hr := natAbs_intSum_le r
    simp only [intSum, absSumNat]; omega

theorem absSum_toRealTree : ∀ t : SumTree ℤ, (toRealTree t).absSum = (absSumNat t : ℝ)
  | .leaf z => by simp [toRealTree, SumTree.absSum, absSumNat]
  | .add l r => by
    simp only [toRealTree, SumTree.absSum, absSumNat, absSum_toRealTree l, absSum_toRealTree r,
      Nat.cast_add]

theorem rep_flTree_of_one_lt (F : FloatFormat) :
    ∀ t : SumTree ℤ, 1 < leafCount t → Representable F (flTree F t)
  | .leaf _, h => by simp [leafCount] at h
  | .add _ _, _ => rep_rn F _

theorem rump_half {K a b AL AR δ X Y : ℕ} (hK : 0 < K) (hKX : K * X ≤ K * AL + a * AL)
    (hKY : K * Y ≤ K * AR + b * AR) (h1 : K * δ ≤ X + Y) (hδY : 0 < a → δ ≤ Y)
    (hsmall : K * AR < AL) : K * δ ≤ b * AL + AL + (a * AR + AR) := by
  have hARK : AR ≤ K * AR := Nat.le_mul_of_pos_left AR hK
  have hbA : b * AR ≤ b * AL := Nat.mul_le_mul_left b (by omega)
  rcases Nat.eq_zero_or_pos a with ha | ha
  · subst ha
    have hX : X ≤ AL := Nat.le_of_mul_le_mul_left (by simpa using hKX) hK
    have hbK : b * AL ≤ K * (b * AL) := Nat.le_mul_of_pos_left _ hK
    have hY : Y ≤ AR + b * AL := by
      apply Nat.le_of_mul_le_mul_left _ hK; rw [mul_add]; omega
    simp only [zero_mul, zero_add]; omega
  · have hδ := hδY ha
    have e1 : K * δ ≤ K * Y := Nat.mul_le_mul_left K hδ
    omega

theorem rump_mid {K a b AL AR δ X Y : ℕ} (hK : 0 < K) (hKX : K * X ≤ K * AL + a * AL)
    (hKY : K * Y ≤ K * AR + b * AR) (h1 : K * δ ≤ X + Y) (hA1 : AL ≤ K * AR)
    (hA2 : AR ≤ K * AL) : K * δ ≤ b * AL + AL + (a * AR + AR) := by
  have hX : X ≤ AL + a * AR := by
    apply Nat.le_of_mul_le_mul_left _ hK
    have e3 : a * AL ≤ a * (K * AR) := Nat.mul_le_mul_left a hA1
    have e4 : a * (K * AR) = K * (a * AR) := by ring
    rw [mul_add]; omega
  have hY : Y ≤ AR + b * AL := by
    apply Nat.le_of_mul_le_mul_left _ hK
    have e3 : b * AR ≤ b * (K * AL) := Nat.mul_le_mul_left b hA2
    have e4 : b * (K * AL) = K * (b * AL) := by ring
    rw [mul_add]; omega
  omega

theorem rump_step {K a b AL AR δ X Y : ℕ} (hK : 0 < K) (hKX : K * X ≤ K * AL + a * AL)
    (hKY : K * Y ≤ K * AR + b * AR) (h1 : K * δ ≤ X + Y) (hδY : 0 < a → δ ≤ Y)
    (hδX : 0 < b → δ ≤ X) : K * δ ≤ b * AL + AL + (a * AR + AR) := by
  rcases lt_or_ge (K * AR) AL with hs | hs
  · exact rump_half hK hKX hKY h1 hδY hs
  rcases lt_or_ge (K * AL) AR with hs' | hs'
  · have := rump_half hK hKY hKX (by omega) hδX hs'; omega
  exact rump_mid hK hKX hKY h1 hs hs'

/-- Bit-exact any-order Lange–Rump bound with sharper factor `u / (1 + u)` and no `O(u^2)` term. -/
theorem flTree_rump_bound (F : FloatFormat) :
    ∀ t : SumTree ℤ, (2 ^ (F.mantissaBits + 1) + 1) * (flTree F t - intSum t).natAbs ≤
      (leafCount t - 1) * absSumNat t
  | .leaf z => by simp [flTree, intSum]
  | .add l r => by
    have ihl := flTree_rump_bound F l
    have ihr := flTree_rump_bound F r
    obtain ⟨a, ha⟩ : ∃ a, leafCount l = a + 1 := ⟨leafCount l - 1, by have := leafCount_pos l; omega⟩
    obtain ⟨b, hb⟩ : ∃ b, leafCount r = b + 1 := ⟨leafCount r - 1, by have := leafCount_pos r; omega⟩
    have hδY : 0 < a → (rn F (flTree F l + flTree F r) - (flTree F l + flTree F r)).natAbs ≤
        (flTree F r).natAbs := fun ha0 => by
      have h := rn_nearest F (rep_flTree_of_one_lt F l (by omega)) (flTree F l + flTree F r)
      rw [show flTree F l - (flTree F l + flTree F r) = -flTree F r by ring, abs_neg,
        Int.abs_eq_natAbs, Int.abs_eq_natAbs] at h
      exact_mod_cast h
    have hδX : 0 < b → (rn F (flTree F l + flTree F r) - (flTree F l + flTree F r)).natAbs ≤
        (flTree F l).natAbs := fun hb0 => by
      have h := rn_nearest F (rep_flTree_of_one_lt F r (by omega)) (flTree F l + flTree F r)
      rw [show flTree F r - (flTree F l + flTree F r) = -flTree F l by ring, abs_neg,
        Int.abs_eq_natAbs, Int.abs_eq_natAbs] at h
      exact_mod_cast h
    have hrel : (2 ^ (F.mantissaBits + 1) + 1) *
        (rn F (flTree F l + flTree F r) - (flTree F l + flTree F r)).natAbs ≤
          (flTree F l + flTree F r).natAbs := by
      have h := roundMag_relErr_sharp F (flTree F l + flTree F r).natAbs
      rwa [← natAbs_rn_sub] at h
    have hsl := natAbs_intSum_le l
    have hsr := natAbs_intSum_le r
    simp only [flTree, intSum, leafCount, absSumNat]
    rw [ha, hb, show a + 1 + (b + 1) - 1 = a + b + 1 by omega]
    rw [ha, Nat.add_sub_cancel] at ihl
    rw [hb, Nat.add_sub_cancel] at ihr
    generalize 2 ^ (F.mantissaBits + 1) + 1 = K at ihl ihr hrel ⊢
    generalize rn F (flTree F l + flTree F r) = w at hδY hδX hrel ⊢
    generalize flTree F l = x at ihl hδY hδX hrel ⊢
    generalize flTree F r = y at ihr hδY hδX hrel ⊢
    generalize intSum l = sl at ihl hsl ⊢
    generalize intSum r = sr at ihr hsr ⊢
    generalize absSumNat l = AL at ihl hsl ⊢
    generalize absSumNat r = AR at ihr hsr ⊢
    rcases Nat.eq_zero_or_pos K with hK | hK
    · subst hK; simp
    have hKX : K * x.natAbs ≤ K * AL + a * AL := by
      have e1 : x.natAbs ≤ sl.natAbs + (x - sl).natAbs := by omega
      have e2 : K * x.natAbs ≤ K * sl.natAbs + K * (x - sl).natAbs := by
        rw [← mul_add]; exact Nat.mul_le_mul_left K e1
      have e3 : K * sl.natAbs ≤ K * AL := Nat.mul_le_mul_left K hsl
      omega
    have hKY : K * y.natAbs ≤ K * AR + b * AR := by
      have e1 : y.natAbs ≤ sr.natAbs + (y - sr).natAbs := by omega
      have e2 : K * y.natAbs ≤ K * sr.natAbs + K * (y - sr).natAbs := by
        rw [← mul_add]; exact Nat.mul_le_mul_left K e1
      have e3 : K * sr.natAbs ≤ K * AR := Nat.mul_le_mul_left K hsr
      omega
    have h1 : K * (w - (x + y)).natAbs ≤ x.natAbs + y.natAbs := by
      have : (x + y).natAbs ≤ x.natAbs + y.natAbs := by omega
      omega
    have hδ := rump_step hK hKX hKY h1 hδY hδX
    have hE : (w - (sl + sr)).natAbs ≤
        (w - (x + y)).natAbs + (x - sl).natAbs + (y - sr).natAbs := by omega
    have hKE : K * (w - (sl + sr)).natAbs ≤
        K * (w - (x + y)).natAbs + K * (x - sl).natAbs + K * (y - sr).natAbs := by
      rw [← mul_add, ← mul_add]; exact Nat.mul_le_mul_left K hE
    have hexp : (a + b + 1) * (AL + AR) = b * AL + AL + (a * AR + AR) + a * AL + b * AR := by ring
    rw [hexp]; omega

theorem flTree_rump_bound_real (F : FloatFormat) (t : SumTree ℤ) :
    |((flTree F t : ℤ) : ℝ) - (intSum t : ℝ)| ≤
      ((leafCount t : ℝ) - 1) * (1 / ((2 : ℝ) ^ (F.mantissaBits + 1) + 1)) *
        (toRealTree t).absSum := by
  have h := flTree_rump_bound F t
  have hn := leafCount_pos t
  have hpos : (0 : ℝ) < (2 : ℝ) ^ (F.mantissaBits + 1) + 1 := by positivity
  have h' : ((2 : ℝ) ^ (F.mantissaBits + 1) + 1) * |((flTree F t : ℤ) : ℝ) - (intSum t : ℝ)| ≤
      ((leafCount t : ℝ) - 1) * (absSumNat t : ℝ) := by
    have hc : (((leafCount t - 1 : ℕ)) : ℝ) = (leafCount t : ℝ) - 1 := by
      rw [Nat.cast_sub (by omega), Nat.cast_one]
    rw [← hc]
    have : ((((2 ^ (F.mantissaBits + 1) + 1) * (flTree F t - intSum t).natAbs : ℕ)) : ℝ) ≤
        (((leafCount t - 1) * absSumNat t : ℕ) : ℝ) := by exact_mod_cast h
    push_cast at this
    rw [Nat.cast_natAbs, Int.cast_abs, Int.cast_sub] at this
    exact this
  rw [absSum_toRealTree, mul_comm ((leafCount t : ℝ) - 1), mul_assoc, div_mul_eq_mul_div,
    one_mul, le_div_iff₀ hpos]
  linarith [h']

theorem flTree_rump_bound_attained (F : FloatFormat) :
    (2 ^ (F.mantissaBits + 1) + 1) * (flTree F (tieTree F) - intSum (tieTree F)).natAbs =
      (leafCount (tieTree F) - 1) * absSumNat (tieTree F) := by
  rw [flTree_tieTree]
  simp only [tieTree, intSum, leafCount, absSumNat]
  have h1 : ((2 : ℤ) ^ (F.mantissaBits + 1) - (2 ^ (F.mantissaBits + 1) + 1)).natAbs = 1 := by
    rw [show (2 : ℤ) ^ (F.mantissaBits + 1) - (2 ^ (F.mantissaBits + 1) + 1) = -1 by ring]; rfl
  have h2 : ((2 : ℤ) ^ (F.mantissaBits + 1)).natAbs = 2 ^ (F.mantissaBits + 1) := by
    have := Int.natAbs_natCast (2 ^ (F.mantissaBits + 1))
    push_cast at this; exact this
  rw [h1, h2]; simp

theorem rn_binary32 (z : ℤ) :
    rn FloatFormat.binary32 z =
      Binary32.signedMagnitude (decide (z < 0)) (Binary32.roundMag z.natAbs) := rfl

theorem binary32_project_relErr (z : ℤ)
    (h : Binary32.roundMag z.natAbs ≤ (2 ^ 24 - 1) * 2 ^ 253) :
    |Binary32.project ((z : ℝ) / 2 ^ 149) - (z : ℝ) / 2 ^ 149| ≤
      ((2 : ℝ) ^ 24 + 1)⁻¹ * |(z : ℝ) / 2 ^ 149| := by
  rw [Binary32.project_int_eq_round z h, ← rn_binary32, ← sub_div, abs_div, abs_div,
    abs_of_pos (by positivity : (0 : ℝ) < 2 ^ 149), ← mul_div_assoc]
  apply div_le_div_of_nonneg_right _ (by positivity)
  have h1 := rn_relErr_real FloatFormat.binary32 z
  have hm : FloatFormat.binary32.mantissaBits + 1 = 24 := rfl
  rw [hm, one_div] at h1
  exact h1

theorem binary32_project_relErr_needs_finite :
    ¬ ∀ z : ℤ, |Binary32.project ((z : ℝ) / 2 ^ 149) - (z : ℝ) / 2 ^ 149| ≤
      ((2 : ℝ) ^ 24 + 1)⁻¹ * |(z : ℝ) / 2 ^ 149| := by
  intro hall
  have h := hall (2 ^ 128 * 2 ^ 149)
  have hx : ((2 ^ 128 * 2 ^ 149 : ℤ) : ℝ) / 2 ^ 149 = 2 ^ 128 := by push_cast; norm_num
  rw [hx, Binary32.project_of_ge_max (by rw [Binary32.realValue_maxWord]; norm_num),
    Binary32.realValue_maxWord] at h
  norm_num at h

end BitExactTreesAndRump

section SummationWitnesses

open FloatFormat

theorem fp4_add_err_planted :
    Representable fp4_e2m1 (6 + -1 - rn fp4_e2m1 (6 + -1)) ∧
      ¬ Representable fp4_e2m1 69 ∧ ¬ Representable fp4_e2m1 (69 + 0 - rn fp4_e2m1 (69 + 0)) := by
  decide

theorem fp4_fast2sum_witness :
    Representable fp4_e2m1 6 ∧ Representable fp4_e2m1 (-1) ∧ (-1 : ℤ).natAbs ≤ (6 : ℤ).natAbs ∧
      rn fp4_e2m1 (rn fp4_e2m1 (6 + -1) - 6) = rn fp4_e2m1 (6 + -1) - 6 ∧
      rn fp4_e2m1 (-1 - rn fp4_e2m1 (rn fp4_e2m1 (6 + -1) - 6)) =
        6 + -1 - rn fp4_e2m1 (6 + -1) := by
  decide

theorem fp4_fast2sum_needs_order :
    Representable fp4_e2m1 (-768) ∧ Representable fp4_e2m1 (-1024) ∧
      rn fp4_e2m1 (rn fp4_e2m1 (-768 + -1024) - -768) ≠ rn fp4_e2m1 (-768 + -1024) - -768 ∧
      rn fp4_e2m1 (-1024 - rn fp4_e2m1 (rn fp4_e2m1 (-768 + -1024) - -768)) ≠
        -768 + -1024 - rn fp4_e2m1 (-768 + -1024) := by
  decide

theorem fp4_tree_planted :
    flTree fp4_e2m1 (tieTree fp4_e2m1) = 4 ∧
      ¬ RoundedEval (1 / 6) (toRealTree (tieTree fp4_e2m1))
        ((flTree fp4_e2m1 (tieTree fp4_e2m1) : ℤ) : ℝ) := by
  refine ⟨by decide, fun h => ?_⟩
  have := tieTree_rate_le fp4_e2m1 h
  norm_num [fp4_e2m1] at this

theorem fp4_higham_witness :
    ((tieTree fp4_e2m1).depth : ℝ) * (1 / ((2 : ℝ) ^ (fp4_e2m1.mantissaBits + 1) + 1)) < 1 := by
  norm_num [tieTree, SumTree.depth, fp4_e2m1]

theorem fp4_add?_witness :
    fp4_e2m1.add? fp4E2M1Finite fp4E2M1MaxMag 5 1 = some 8 ∧ fp4_e2m1.ticks 5 = 6 ∧
      fp4_e2m1.ticks 1 = 1 := by
  decide

theorem fp4_two_sum_planted :
    twoSumTail fp4_e2m1 6 3 = 6 + 3 - rn fp4_e2m1 (6 + 3) ∧
      rn fp4_e2m1 (rn fp4_e2m1 (6 + 3) - 3) ≠ rn fp4_e2m1 (6 + 3) - 3 ∧
      twoSumTail fp4_e2m1 (-768) (-1024) = -768 + -1024 - rn fp4_e2m1 (-768 + -1024) ∧
      ¬ Representable fp4_e2m1 (-5) ∧
      twoSumTail fp4_e2m1 0 (-5) ≠ 0 + -5 - rn fp4_e2m1 (0 + -5) := by
  decide

theorem fp4_safe_margin_witness :
    let f : Fin 2 → ℝ := ![4, 1]
    ((tieTree fp4_e2m1).depth : ℝ) * (1 / ((2 : ℝ) ^ (fp4_e2m1.mantissaBits + 1) + 1)) < 1 ∧
      (toRealTree (tieTree fp4_e2m1)).exactSum = fanMargin Finset.univ f ∧
      (toRealTree (tieTree fp4_e2m1)).absSum = grossMass Finset.univ f ∧
      0 < fanMargin Finset.univ f ∧
      highamGamma (tieTree fp4_e2m1).depth (1 / ((2 : ℝ) ^ (fp4_e2m1.mantissaBits + 1) + 1)) *
        (2 * classShare Finset.univ f - 1) < 1 ∧
      flTree fp4_e2m1 (tieTree fp4_e2m1) = 4 := by
  intro f
  refine ⟨fp4_higham_witness, ?_, ?_, ?_, ?_, by decide⟩
  · rw [toRealTree_tieTree]
    simp [f, fanMargin, SumTree.exactSum, Fin.sum_univ_two, fp4_e2m1]
    norm_num
  · rw [toRealTree_tieTree]
    simp [f, grossMass, SumTree.absSum, Fin.sum_univ_two, fp4_e2m1]
    norm_num
  · simp [f, fanMargin, Fin.sum_univ_two]
    norm_num
  · simp [f, classShare, posMass, fanMargin, highamGamma, tieTree, SumTree.depth,
      Fin.sum_univ_two, fp4_e2m1]
    norm_num

theorem binary32_relErr_witness :
    Binary32.roundMag (2 ^ 24 + 1 : ℤ).natAbs ≤ (2 ^ 24 - 1) * 2 ^ 253 ∧
      |Binary32.project ((((2 ^ 24 + 1 : ℤ)) : ℝ) / 2 ^ 149) -
          (((2 ^ 24 + 1 : ℤ)) : ℝ) / 2 ^ 149| =
        ((2 : ℝ) ^ 24 + 1)⁻¹ * |(((2 ^ 24 + 1 : ℤ)) : ℝ) / 2 ^ 149| := by
  have hR : Binary32.roundMag (2 ^ 24 + 1 : ℤ).natAbs = 2 ^ 24 := by decide
  refine ⟨by rw [hR]; norm_num, ?_⟩
  rw [Binary32.project_int_eq_round _ (by rw [hR]; norm_num), hR]
  have hneg : decide ((2 ^ 24 + 1 : ℤ) < 0) = false := by decide
  rw [hneg]
  simp only [Binary32.signedMagnitude]
  norm_num

end SummationWitnesses

end BitExactSummation

end StandaloneProofs.FloatingPointVerification.HighamFloatCancellationAndReductionTreeInvariance
