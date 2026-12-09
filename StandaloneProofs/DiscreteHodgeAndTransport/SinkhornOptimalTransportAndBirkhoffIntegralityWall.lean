import Mathlib

/-!
# Sinkhorn Optimal Transport, Squared-Hodge Contraction & Birkhoff Integrality Wall

A self-contained Lean 4 formalization combining finite optimal transport, entropic Sinkhorn–Knopp
scaling geometry, and the polyhedral separation between 2D bipartite matching and 3D assignment:

1. **Kantorovich–Rubinstein `W₁ = d_TV` Duality & Entropic OT Hodge Invariance:**
   - Finite Kantorovich–Rubinstein weak duality (`kantorovich_rubinstein_weak_duality`) and
     constructive maximal-coupling attainment `W₁ = d_TV` under the discrete `0–1` metric
     (`discrete_transport_ge_tvDist`, `discrete_wasserstein_attained_eq_tvDist`).
   - Entropic Optimal Transport exact Gibbs variational surplus identity
     (`entropicOT_gibbs_surplus_identity`), unique global optimality (`entropicOT_gibbs_unique_min`),
     row/column cost-shift gauge invariance (`entropicOT_shift_gauge_invariant`), and exact
     4-corner Hodge / double-centering invariance (`gibbsPlan_fourCorner_eq`,
     `gibbsPlan_hodgeOscillation_eq`, `gibbsPlan_intrinsicInteraction_eq`).
2. **Sinkhorn Pythagorean KL Descent & Birkhoff–Bushell–Hodge Hilbert Contraction:**
   - Exact row and column Pythagorean KL projection descent (`sinkhorn_rowNormalize_pythagorean_kl`,
     `sinkhorn_colNormalize_pythagorean_kl`, `sinkhorn_rowNormalize_kl_le`,
     `sinkhorn_full_cycle_pythagorean_kl`).
   - Full nonlinear Birkhoff–Bushell Hilbert projective contraction
     `hilbertDist (K *ᵥ v) (K *ᵥ w) ≤ Real.tanh (hodgeOscillation C / (4 * ε)) * hilbertDist v w`
     (`sinkhorn_kernel_hilbert_contraction`) and the scaling-invariant Sinkhorn–Dobrushin bound
     (`sinkformer_dobrushin_le_tanh_hodge`).
3. **Squared-Hodge Sinkhorn Convergence, Runtime TV Certificates & One-Cycle Criterion:**
   - Diagonal-inversion Hilbert isometries (`sinkhornRowStep_hilbertDist_eq`,
     `sinkhornColStep_hilbertDist_eq`), squared-Hodge cycle contraction `κ^(2t)`
     (`sinkhornCycle_squared_hodge_contraction`), online a-posteriori marginal Hilbert identities
     and TV certificates (`sinkhorn_aposteriori_marginal_tv_bound`,
     `sinkhorn_aposteriori_row_marginal_tv_bound`), primal coupling TV geometric rate
     (`sinkhorn_primal_coupling_tv_geometric_rate`), and the exact one-cycle convergence criterion
     `Ω(C) = 0 ↔` one-cycle exact coupling (`sinkhorn_one_cycle_exact_iff_hodgeOscillation_zero`).
4. **Birkhoff–von Neumann 2D Integrality vs. 3D Assignment Fractional Vertex & `8 < 9` Gap:**
   - Complete arbitrary-`n` proof of Birkhoff–von Neumann extreme-point integrality in 2D
     (`birkhoff_extreme_point_zero_one`, `zero_one_doublyStochastic_eq_permMatrix`).
   - Explicit `3 × 3 × 3` triply-stochastic `{0, 1/2, 1}` fractional extreme vertex
     (`cruseHalfVertex`, `cruseHalfVertex_unique_on_support`,
     `threeDim_birkhoff_fractional_extreme_point`) and strict `8 < 9` LP relaxation integrality
     gap (`cruseHalfVertex_integrality_gap_eight_lt_nine`).

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Leonid V. Kantorovich and Gennady Sh. Rubinstein (1958)**, *"On a space of totally additive
    functions"*, *Vestnik Leningrad University* 13(7), pp. 52–59 — Kantorovich–Rubinstein duality
    (`W₁ = d_TV` on the discrete `0–1` metric).
  - **Richard Sinkhorn (1964)**, *"A relationship between arbitrary positive matrices and doubly
    stochastic matrices"*, *Annals of Mathematical Statistics* 35(2), pp. 876–879 — iterative
    matrix scaling.
  - **Joel Franklin and Jens Lorenz (1989)**, *"On the scaling of multidimensional matrices"*,
    *Linear Algebra and its Applications* 114–115, pp. 717–735 — geometric convergence of
    Sinkhorn's algorithm via Birkhoff's Hilbert projective metric contraction (`κ²` per full
    row-column cycle).
  - **Marco Cuturi (NeurIPS 2013)**, *"Sinkhorn Distances: Lightspeed Computation of Optimal
    Transport"* — entropic regularization of discrete optimal transport and Gibbs kernel solution.
  - **Gabriel Peyré and Marco Cuturi (2019)**, *Computational Optimal Transport*, Foundations and
    Trends in Machine Learning 11(5–6) — unifying treatment of entropic OT, KL projections, and
    Sinkhorn convergence.
  - **Garrett Birkhoff (1946)**, *"Tres observaciones sobre el álgebra lineal"*, *Universidad
    Nacional de Tucumán Revista, Serie A* 5, pp. 147–151; and **John von Neumann (1953)**,
    *"A certain zero-sum two-person game equivalent to the optimal assignment problem"*, *Annals of
    Mathematics Studies* 28, pp. 5–12 — extreme points of the `n × n` doubly stochastic polytope
    are precisely the permutation matrices.
  - **József Csima (1970)**, *"Multidimensional stochastic matrices and patterns"*, *Journal of
    Algebra* 14(2), pp. 194–202; **Richard M. Karp (1972)**, *"Reducibility Among Combinatorial
    Problems"*, Plenum Press, pp. 85–103; and **Allan B. Cruse (1975)** — non-integrality and
    `{0, 1/2}` fractional extreme vertices of the 3-index planar assignment polytope.

## Scope & Non-Claims

- The Kantorovich, entropic OT, and Sinkhorn theorems apply to finite discrete state spaces
  `(I, J)` with strictly positive target marginals `p, q > 0` and finite real cost matrices `C`
  (`K = exp(-C / ε) > 0`). They do not treat continuous-measure optimal transport, zero-entry
  sparse kernels where Sinkhorn scaling may fail to converge to a strictly positive limit, or
  floating-point underflow in log-domain Sinkhorn implementations.
- The Birkhoff–von Neumann vs. 3D assignment theorems establish the exact polyhedral separation
  between 2D doubly stochastic matrices (all extreme points integral `{0, 1}`) and 3D planar
  triply stochastic tensors (fractional `{0, 1/2}` extreme points and strict LP relaxation gap at
  `n = 3`). They do not formalize computational NP-hardness reductions (`3DM`) or polynomial-time
  matching algorithms.
-/

set_option autoImplicit false

namespace StandaloneProofs.DiscreteHodgeAndTransport.SinkhornOptimalTransportAndBirkhoffIntegralityWall

open scoped BigOperators
open Finset

/-! ## Section 1: Inlined Probability, KL Divergence, 4-Corner Hodge & Birkhoff–Hopf Primitives -/

section InlinedPrimitives

noncomputable section

/-- Probability vector predicate: nonnegative entries summing to `1`. -/
def IsProbVec {ι : Type*} [Fintype ι] (p : ι → ℝ) : Prop :=
  (∀ i, 0 ≤ p i) ∧ ∑ i : ι, p i = 1

/-- Strictly positive probability vector predicate. -/
def IsStrictProbVec {ι : Type*} [Fintype ι] (p : ι → ℝ) : Prop :=
  (∀ i, 0 < p i) ∧ ∑ i : ι, p i = 1

/-- Kullback–Leibler divergence `D_KL(p ‖ q) = ∑_i p_i log (p_i / q_i)` (with `0 log 0 = 0`). -/
def klDiv {ι : Type*} [Fintype ι] (p q : ι → ℝ) : ℝ :=
  ∑ i : ι, p i * Real.log (p i / q i)

theorem klDiv_self {ι : Type*} [Fintype ι] (p : ι → ℝ) : klDiv p p = 0 :=
  Finset.sum_eq_zero fun i _ => by
    by_cases h : p i = 0
    · simp [h]
    · rw [div_self h, Real.log_one, mul_zero]

theorem log_sum_inequality {ι : Type*} (S : Finset ι) (p q : ι → ℝ)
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

theorem klDiv_eq_zero_iff {ι : Type*} [Fintype ι] {p q : ι → ℝ} (hp : IsProbVec p) (hq : IsStrictProbVec q) :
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

/-- Total variation distance `d_TV(p, q) = (1/2) ∑_j |p_j - q_j|`. -/
def tvDist {K : Type*} [Fintype K] (p q : K → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ j : K, |p j - q j|

theorem tvDist_nonneg {K : Type*} [Fintype K] (p q : K → ℝ) : 0 ≤ tvDist p q :=
  mul_nonneg (by norm_num) (Finset.sum_nonneg fun _ _ => abs_nonneg _)

theorem tvDist_self {K : Type*} [Fintype K] (p : K → ℝ) : tvDist p p = 0 := by simp [tvDist]

theorem tvDist_eq_zero_iff {K : Type*} [Fintype K] (p q : K → ℝ) : tvDist p q = 0 ↔ p = q := by
  unfold tvDist
  constructor
  · intro h
    have hsum : ∑ j : K, |p j - q j| = 0 := by linarith
    have hall := (Finset.sum_eq_zero_iff_of_nonneg fun j _ => abs_nonneg (p j - q j)).mp hsum
    funext j; exact sub_eq_zero.mp (abs_eq_zero.mp (hall j (Finset.mem_univ j)))
  · rintro rfl; simp

theorem tvDist_eq_sum_posPart {K : Type*} [Fintype K] (p q : K → ℝ)
    (heq : ∑ j : K, p j = ∑ j : K, q j) :
    tvDist p q = ∑ j : K, max (p j - q j) 0 ∧ tvDist p q = ∑ j : K, max (q j - p j) 0 := by
  have hdiff_zero : ∑ j : K, (p j - q j) = 0 := by rw [Finset.sum_sub_distrib, heq, sub_self]
  have hpos_id : ∀ x : ℝ, x + |x| = 2 * max x 0 := fun x => by
    rcases le_total 0 x with hx | hx
    · rw [abs_of_nonneg hx, max_eq_left hx]; ring
    · rw [abs_of_nonpos hx, max_eq_right hx]; ring
  have hneg_id : ∀ x : ℝ, |x| - x = 2 * max (-x) 0 := fun x => by
    rcases le_total 0 x with hx | hx
    · rw [abs_of_nonneg hx, max_eq_right (neg_nonpos.mpr hx)]; ring
    · rw [abs_of_nonpos hx, max_eq_left (neg_nonneg.mpr hx)]; ring
  have h1 : 2 * ∑ j : K, max (p j - q j) 0 = ∑ j : K, |p j - q j| := by
    rw [Finset.mul_sum, show (∑ j : K, 2 * max (p j - q j) 0) = ∑ j : K, ((p j - q j) + |p j - q j|) from
      Finset.sum_congr rfl fun j _ => (hpos_id (p j - q j)).symm, Finset.sum_add_distrib, hdiff_zero, zero_add]
  have h2 : 2 * ∑ j : K, max (q j - p j) 0 = ∑ j : K, |p j - q j| := by
    rw [Finset.mul_sum, show (∑ j : K, 2 * max (q j - p j) 0) = ∑ j : K, (|p j - q j| - (p j - q j)) from
      Finset.sum_congr rfl fun j _ => by rw [show q j - p j = -(p j - q j) by ring, ← hneg_id (p j - q j)],
      Finset.sum_sub_distrib, hdiff_zero, sub_zero]
  unfold tvDist; exact ⟨by linarith, by linarith⟩

theorem tanh_mono {x y : ℝ} (hxy : x ≤ y) : Real.tanh x ≤ Real.tanh y := by
  rw [Real.tanh_eq_sinh_div_cosh, Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq,
    Real.sinh_eq, Real.cosh_eq]
  rw [div_le_div_iff₀ (by positivity) (by positivity)]
  have hprod : Real.exp x * Real.exp (-y) ≤ Real.exp y * Real.exp (-x) :=
    mul_le_mul (Real.exp_le_exp.mpr hxy) (Real.exp_le_exp.mpr (by linarith)) (Real.exp_pos _).le (Real.exp_pos _).le
  linarith

theorem tanh_lt_one (x : ℝ) : Real.tanh x < 1 := by
  rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq, div_lt_one (by positivity)]
  linarith [Real.exp_pos (-x)]

private lemma birkhoff_tv_ratio_bound {K : Type*} [Fintype K] (p q : K → ℝ) {m M : ℝ} (hmM : m < M)
    (hp : ∑ j : K, p j = 1) (hq : ∑ j : K, q j = 1)
    (hlo : ∀ j : K, m * q j ≤ p j) (hhi : ∀ j : K, p j ≤ M * q j) :
    tvDist p q ≤ (M - 1) * (1 - m) / (M - m) := by
  classical
  have hm1 : m ≤ 1 := by
    have hs : ∑ j : K, m * q j ≤ ∑ j : K, p j := Finset.sum_le_sum fun j _ => hlo j
    rwa [← Finset.mul_sum, hq, hp, mul_one] at hs
  have h1M : 1 ≤ M := by
    have hs : ∑ j : K, p j ≤ ∑ j : K, M * q j := Finset.sum_le_sum fun j _ => hhi j
    rwa [← Finset.mul_sum, hq, hp, mul_one] at hs
  let S : Finset K := Finset.univ.filter (fun j => q j ≤ p j)
  let a : ℝ := ∑ j ∈ S, q j
  have hcompl : ∑ j ∈ Sᶜ, q j = 1 - a := by have hadd := Finset.sum_add_sum_compl S q; rw [hq] at hadd; dsimp [a]; linarith
  have htv_S : tvDist p q ≤ (M - 1) * a := by
    rw [(tvDist_eq_sum_posPart p q (hp.trans hq.symm)).1]
    have hsplit : ∑ j : K, max (p j - q j) 0 = ∑ j ∈ S, (p j - q j) := by
      rw [← Finset.sum_add_sum_compl S,
        Finset.sum_congr rfl (fun j hj => max_eq_left (sub_nonneg.mpr (Finset.mem_filter.mp hj).2)),
        Finset.sum_eq_zero (fun j hj => max_eq_right (sub_nonpos.mpr (lt_of_not_ge fun h =>
          (Finset.mem_compl.mp hj) (Finset.mem_filter.mpr ⟨Finset.mem_univ j, h⟩)).le)), add_zero]
    rw [hsplit]; dsimp [a]; rw [Finset.mul_sum]
    exact Finset.sum_le_sum fun j _ => by linarith [hhi j]
  have htv_Sc : tvDist p q ≤ (1 - m) * (1 - a) := by
    rw [(tvDist_eq_sum_posPart p q (hp.trans hq.symm)).2]
    have hsplit : ∑ j : K, max (q j - p j) 0 = ∑ j ∈ Sᶜ, (q j - p j) := by
      rw [← Finset.sum_add_sum_compl S,
        Finset.sum_eq_zero (fun j hj => max_eq_right (sub_nonpos.mpr (Finset.mem_filter.mp hj).2)),
        Finset.sum_congr rfl (fun j hj => max_eq_left (sub_nonneg.mpr (lt_of_not_ge fun h =>
          (Finset.mem_compl.mp hj) (Finset.mem_filter.mpr ⟨Finset.mem_univ j, h⟩)).le)), zero_add]
    rw [hsplit, ← hcompl, Finset.mul_sum]
    exact Finset.sum_le_sum fun j _ => by linarith [hlo j]
  have hcomb : (M - m) * tvDist p q ≤ (M - 1) * (1 - m) := by
    have h1 := mul_le_mul_of_nonneg_left htv_S (sub_nonneg.mpr hm1)
    have h2 := mul_le_mul_of_nonneg_left htv_Sc (sub_nonneg.mpr h1M)
    linarith
  exact (le_div_iff₀ (sub_pos.mpr hmM)).mpr (by linarith)

private lemma birkhoff_amgm_ratio {m M : ℝ} (hm : 0 < m) (hmM : m < M) :
    (M - 1) * (1 - m) / (M - m) ≤ (Real.sqrt (M / m) - 1) / (Real.sqrt (M / m) + 1) := by
  have hM : 0 < M := lt_trans hm hmM
  have hsm : 0 < Real.sqrt m := Real.sqrt_pos.mpr hm
  have hsM : 0 < Real.sqrt M := Real.sqrt_pos.mpr hM
  have hrhs_eq : (Real.sqrt (M / m) - 1) / (Real.sqrt (M / m) + 1) =
      (Real.sqrt M - Real.sqrt m) ^ 2 / (M - m) := by
    rw [Real.sqrt_div hM.le m]
    have hsum_pos : 0 < Real.sqrt M + Real.sqrt m := add_pos hsM hsm
    have hdiff_sq : (Real.sqrt M - Real.sqrt m) * (Real.sqrt M + Real.sqrt m) = M - m := by
      have : (Real.sqrt M) ^ 2 - (Real.sqrt m) ^ 2 = M - m := by rw [Real.sq_sqrt hM.le, Real.sq_sqrt hm.le]
      linarith
    have h1 : (Real.sqrt M / Real.sqrt m - 1) / (Real.sqrt M / Real.sqrt m + 1) =
        (Real.sqrt M - Real.sqrt m) / (Real.sqrt M + Real.sqrt m) := by field_simp [hsm.ne', hsum_pos.ne']
    rw [h1, div_eq_div_iff hsum_pos.ne' (sub_pos.mpr hmM).ne']; nlinarith
  rw [hrhs_eq]; apply div_le_div_of_nonneg_right _ (sub_pos.mpr hmM).le
  have hsqM : Real.sqrt M ^ 2 = M := Real.sq_sqrt hM.le
  have hsqm : Real.sqrt m ^ 2 = m := Real.sq_sqrt hm.le
  nlinarith [sq_nonneg (Real.sqrt M * Real.sqrt m - 1)]

private lemma sqrt_ratio_eq_tanh_log {R : ℝ} (hR : 0 < R) :
    (Real.sqrt R - 1) / (Real.sqrt R + 1) = Real.tanh (Real.log R / 4) := by
  set t := Real.log R / 4
  have het_pos : 0 < Real.exp t := Real.exp_pos t
  have hsqrt_eq : Real.sqrt R = Real.exp (2 * t) := by
    rw [show 2 * t = Real.log R / 2 by dsimp [t]; ring]
    have hsq : Real.exp (Real.log R / 2) ^ 2 = R := by
      rw [← Real.exp_nat_mul, show (2 : ℕ) * (Real.log R / 2) = Real.log R by push_cast; ring, Real.exp_log hR]
    exact (Real.sqrt_eq_iff_eq_sq hR.le (Real.exp_pos _).le).mpr hsq.symm
  rw [hsqrt_eq, Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq,
    show Real.exp (2 * t) = Real.exp t * Real.exp t by rw [← Real.exp_add]; congr 1; ring, Real.exp_neg t]
  field_simp [het_pos.ne']

theorem birkhoff_hopf_tv_le_tanh {K : Type*} [Fintype K] [Nonempty K] (p q : K → ℝ) {Ω : ℝ}
    (hp0 : ∀ j : K, 0 < p j) (hq0 : ∀ j : K, 0 < q j)
    (hp : ∑ j : K, p j = 1) (hq : ∑ j : K, q j = 1)
    (hosc : ∀ j k : K, Real.log (p j / q j) - Real.log (p k / q k) ≤ Ω) :
    tvDist p q ≤ Real.tanh (Ω / 4) := by
  obtain ⟨j_min, _, hj_min⟩ := Finset.exists_min_image Finset.univ (fun j => p j / q j) Finset.univ_nonempty
  obtain ⟨j_max, _, hj_max⟩ := Finset.exists_max_image Finset.univ (fun j => p j / q j) Finset.univ_nonempty
  set m := p j_min / q j_min; set M := p j_max / q j_max
  have hm : 0 < m := div_pos (hp0 j_min) (hq0 j_min)
  have hM : 0 < M := div_pos (hp0 j_max) (hq0 j_max)
  have hlo : ∀ j : K, m * q j ≤ p j := fun j => (le_div_iff₀ (hq0 j)).mp (hj_min j (Finset.mem_univ j))
  have hhi : ∀ j : K, p j ≤ M * q j := fun j => (div_le_iff₀ (hq0 j)).mp (hj_max j (Finset.mem_univ j))
  have hmM_le : m ≤ M := hj_min j_max (Finset.mem_univ j_max)
  have hlogR : Real.log (M / m) ≤ Ω := by rw [Real.log_div hM.ne' hm.ne']; exact hosc j_max j_min
  rcases eq_or_lt_of_le hmM_le with heq | hmM
  · have hΩ0 : 0 ≤ Ω := by linarith [hosc j_min j_min]
    have hm1 : m = 1 := by
      have hs1 : ∑ j : K, m * q j ≤ ∑ j : K, p j := Finset.sum_le_sum fun j _ => hlo j
      have hs2 : ∑ j : K, p j ≤ ∑ j : K, M * q j := Finset.sum_le_sum fun j _ => hhi j
      rw [← Finset.mul_sum, hq, hp, mul_one] at hs1 hs2; linarith
    have hpq : p = q := funext fun j => by
      have h1 := hlo j; have h2 := hhi j; rw [← heq] at h2; rw [hm1, one_mul] at h1 h2; linarith
    rw [hpq, tvDist_self, show (0 : ℝ) = Real.tanh 0 by simp [Real.tanh_eq_sinh_div_cosh]]
    exact tanh_mono (by linarith)
  · have h1 := birkhoff_tv_ratio_bound p q hmM hp hq hlo hhi
    have h2 := birkhoff_amgm_ratio hm hmM
    have h3 := sqrt_ratio_eq_tanh_log (div_pos hM hm)
    have h4 := tanh_mono (div_le_div_of_nonneg_right hlogR (by norm_num : (0 : ℝ) ≤ 4))
    linarith

/-- Row-wise softmax `A_{ij} = exp(L_{ij}) / ∑_k exp(L_{ik})`. -/
def rowSoftmax {Q K : Type*} [Fintype K] (L : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  Real.exp (L i j) / ∑ k : K, Real.exp (L i k)

/-- Row-centering operator `(M P_K)_{ij} = M_{ij} - (1/|K|) ∑_k M_{ik}`. -/
def rowCenter {Q K : Type*} [Fintype K] (M : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  M i j - (∑ k : K, M i k) / (Fintype.card K : ℝ)

/-- Column-centering operator `(P_Q M)_{ij} = M_{ij} - (1/|Q|) ∑_q M_{qj}`. -/
def colCenter {Q K : Type*} [Fintype Q] (M : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  M i j - (∑ q : Q, M q j) / (Fintype.card Q : ℝ)

/-- Double-centering operator `(P_Q M P_K)_{ij}`. -/
def doubleCenter {Q K : Type*} [Fintype Q] [Fintype K] (M : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  colCenter (rowCenter M) i j

/-- Doubly-centered log-matrix intrinsic interaction `P_Q (log A) P_K`. -/
def intrinsicInteraction {Q K : Type*} [Fintype Q] [Fintype K] (A : Q → K → ℝ) : Q → K → ℝ :=
  doubleCenter (fun i j => Real.log (A i j))

/-- Alternating 2×2 four-corner interaction (discrete 4-cycle) of a matrix `M`. -/
def fourCorner {Q K : Type*} (M : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) : ℝ :=
  M i₁ j₁ - M i₁ j₂ - M i₂ j₁ + M i₂ j₂

/-- Rank-1 row-collapse of a matrix: every pair of rows is identical. -/
def HasIdenticalRows {Q K : Type*} (A : Q → K → ℝ) : Prop :=
  ∀ i₁ i₂ : Q, ∀ j : K, A i₁ j = A i₂ j

/-- Dobrushin ergodicity coefficient `τ(A) = max_{i₁, i₂} d_TV(A_{i₁}, A_{i₂})`. -/
def dobrushinCoeff {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] (A : Q → K → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty (fun p : Q × Q => tvDist (A p.1) (A p.2))

/-- Max 4-cycle Hodge oscillation `Ω(L) = max_{i₁, i₂, j₁, j₂} fourCorner L i₁ i₂ j₁ j₂`. -/
def hodgeOscillation {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty
    (fun t : (Q × Q) × (K × K) => fourCorner L t.1.1 t.1.2 t.2.1 t.2.2)

theorem fourCorner_le_hodgeOscillation {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) :
    fourCorner L i₁ i₂ j₁ j₂ ≤ hodgeOscillation L :=
  Finset.le_sup' (fun t : (Q × Q) × (K × K) => fourCorner L t.1.1 t.1.2 t.2.1 t.2.2)
    (Finset.mem_univ ((i₁, i₂), (j₁, j₂)))

theorem hodgeOscillation_nonneg {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) : 0 ≤ hodgeOscillation L := by
  obtain ⟨i₀⟩ := ‹Nonempty Q›; obtain ⟨j₀⟩ := ‹Nonempty K›
  have h0 : fourCorner L i₀ i₀ j₀ j₀ = 0 := by unfold fourCorner; ring
  linarith [fourCorner_le_hodgeOscillation L i₀ i₀ j₀ j₀]

theorem doubleCenter_eq_avg_fourCorner {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    (M : Q → K → ℝ) (i : Q) (j : K) :
    doubleCenter M i j =
      (∑ q : Q, ∑ k : K, fourCorner M i q j k) /
        ((Fintype.card Q : ℝ) * (Fintype.card K : ℝ)) := by
  have hQ : (Fintype.card Q : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr Fintype.card_ne_zero
  have hK : (Fintype.card K : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr Fintype.card_ne_zero
  have hdc : doubleCenter M i j =
      M i j - (∑ k : K, M i k) / (Fintype.card K : ℝ) -
        (∑ q : Q, M q j) / (Fintype.card Q : ℝ) +
        (∑ q : Q, ∑ k : K, M q k) / ((Fintype.card Q : ℝ) * (Fintype.card K : ℝ)) := by
    unfold doubleCenter colCenter rowCenter
    rw [Finset.sum_sub_distrib, ← Finset.sum_div, sub_div, div_div,
      mul_comm (Fintype.card K : ℝ) (Fintype.card Q : ℝ)]; ring
  rw [hdc]
  have hsum : ∑ q : Q, ∑ k : K, fourCorner M i q j k =
      (Fintype.card Q : ℝ) * (Fintype.card K : ℝ) * M i j -
        (Fintype.card Q : ℝ) * (∑ k : K, M i k) -
        (Fintype.card K : ℝ) * (∑ q : Q, M q j) +
        (∑ q : Q, ∑ k : K, M q k) := by
    unfold fourCorner
    simp only [Finset.sum_add_distrib, Finset.sum_sub_distrib, Finset.sum_const,
      Finset.card_univ, nsmul_eq_mul, ← Finset.mul_sum]; ring
  rw [hsum]; field_simp [hQ, hK]

theorem hodgeOscillation_eq_zero_iff {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) :
    (hodgeOscillation L = 0 ↔ ∀ i₁ i₂ j₁ j₂, fourCorner L i₁ i₂ j₁ j₂ = 0) ∧
    (hodgeOscillation L = 0 ↔ HasIdenticalRows (rowSoftmax L)) := by
  have h1 : hodgeOscillation L = 0 ↔ ∀ i₁ i₂ j₁ j₂, fourCorner L i₁ i₂ j₁ j₂ = 0 := by
    constructor
    · intro h0 i₁ i₂ j₁ j₂
      have ha : fourCorner L i₁ i₂ j₁ j₂ ≤ 0 := h0 ▸ fourCorner_le_hodgeOscillation L i₁ i₂ j₁ j₂
      have hb : fourCorner L i₁ i₂ j₂ j₁ ≤ 0 := h0 ▸ fourCorner_le_hodgeOscillation L i₁ i₂ j₂ j₁
      have hswap : fourCorner L i₁ i₂ j₂ j₁ = -fourCorner L i₁ i₂ j₁ j₂ := by unfold fourCorner; ring
      linarith
    · intro hall
      refine le_antisymm ?_ (hodgeOscillation_nonneg L)
      unfold hodgeOscillation; rw [Finset.sup'_le_iff]
      intro ⟨⟨i₁, i₂⟩, ⟨j₁, j₂⟩⟩ _; rw [hall i₁ i₂ j₁ j₂]
  have h2 : (∀ i₁ i₂ j₁ j₂, fourCorner L i₁ i₂ j₁ j₂ = 0) ↔ HasIdenticalRows (rowSoftmax L) := by
    constructor
    · intro hfc i₁ i₂ j
      have hdiff : ∀ k : K, L i₁ k - L i₂ k = L i₁ j - L i₂ j := fun k => by
        have h0 := hfc i₁ i₂ j k; unfold fourCorner at h0; linarith
      unfold rowSoftmax
      have hsum : ∑ k : K, Real.exp (L i₁ k) = Real.exp (L i₁ j - L i₂ j) * ∑ k : K, Real.exp (L i₂ k) := by
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun k _ => ?_
        rw [← Real.exp_add, ← hdiff k]; congr 1; ring
      have hZ2 : 0 < ∑ k : K, Real.exp (L i₂ k) := Finset.sum_pos (fun k _ => Real.exp_pos _) Finset.univ_nonempty
      rw [hsum, show Real.exp (L i₁ j) = Real.exp (L i₁ j - L i₂ j) * Real.exp (L i₂ j) by
        rw [← Real.exp_add]; congr 1; ring]
      rw [mul_div_mul_left _ _ (Real.exp_pos _).ne']
    · intro hrows i₁ i₂ j₁ j₂
      have hlog : ∀ i j, Real.log (rowSoftmax L i j) = L i j - Real.log (∑ k : K, Real.exp (L i k)) := fun i j => by
        unfold rowSoftmax
        have hZ : 0 < ∑ k : K, Real.exp (L i k) := Finset.sum_pos (fun k _ => Real.exp_pos _) Finset.univ_nonempty
        rw [Real.log_div (Real.exp_pos _).ne' hZ.ne', Real.log_exp]
      have e1 := congrArg Real.log (hrows i₁ i₂ j₁)
      have e2 := congrArg Real.log (hrows i₁ i₂ j₂)
      rw [hlog, hlog] at e1 e2; unfold fourCorner; linarith
  exact ⟨h1, h1.trans h2⟩

theorem dobrushin_rowSoftmax_le_tanh_hodge {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) :
    dobrushinCoeff (rowSoftmax L) ≤ Real.tanh (hodgeOscillation L / 4) := by
  unfold dobrushinCoeff; rw [Finset.sup'_le_iff]; intro ⟨i₁, i₂⟩ _
  have hZ : ∀ i, 0 < ∑ k : K, Real.exp (L i k) := fun i => Finset.sum_pos (fun k _ => Real.exp_pos _) Finset.univ_nonempty
  have hp0 : ∀ j, 0 < rowSoftmax L i₁ j := fun j => div_pos (Real.exp_pos _) (hZ i₁)
  have hq0 : ∀ j, 0 < rowSoftmax L i₂ j := fun j => div_pos (Real.exp_pos _) (hZ i₂)
  have hp1 : ∑ j : K, rowSoftmax L i₁ j = 1 := by unfold rowSoftmax; rw [← Finset.sum_div, div_self (hZ i₁).ne']
  have hq1 : ∑ j : K, rowSoftmax L i₂ j = 1 := by unfold rowSoftmax; rw [← Finset.sum_div, div_self (hZ i₂).ne']
  refine birkhoff_hopf_tv_le_tanh (rowSoftmax L i₁) (rowSoftmax L i₂) hp0 hq0 hp1 hq1 fun j₁ j₂ => ?_
  have hlog : ∀ i j, Real.log (rowSoftmax L i j) = L i j - Real.log (∑ k : K, Real.exp (L i k)) := fun i j => by
    unfold rowSoftmax; rw [Real.log_div (Real.exp_pos _).ne' (hZ i).ne', Real.log_exp]
  rw [Real.log_div (hp0 j₁).ne' (hq0 j₁).ne', Real.log_div (hp0 j₂).ne' (hq0 j₂).ne', hlog, hlog, hlog, hlog]
  have hfc := fourCorner_le_hodgeOscillation L i₁ i₂ j₁ j₂; unfold fourCorner at hfc; linarith

end

end InlinedPrimitives

/-! ## Section 2: Kantorovich–Rubinstein `W₁ = d_TV` Duality & Entropic OT Hodge Invariance -/

noncomputable section

section KantorovichRubinstein

variable {I J : Type*} [Fintype I] [Fintype J]

/-- A transport coupling `π : I → J → ℝ` between nonnegative marginals `p` and `q`. -/
def IsCoupling (p : I → ℝ) (q : J → ℝ) (π : I → J → ℝ) : Prop :=
  (∀ i j, 0 ≤ π i j) ∧ (∀ i, ∑ j : J, π i j = p i) ∧ (∀ j, ∑ i : I, π i j = q j)

/-- Linear transport cost `⟨π, C⟩ = ∑_i ∑_j π_{ij} C_{ij}`. -/
def transportCost (C : I → J → ℝ) (π : I → J → ℝ) : ℝ :=
  ∑ i : I, ∑ j : J, π i j * C i j

/-- Discrete `0–1` metric `d(i, j) = 0` if `i = j` else `1`. -/
def discreteMetric [DecidableEq I] (i j : I) : ℝ :=
  if i = j then 0 else 1

/-- **Kantorovich–Rubinstein `W₁` Weak Duality:**
for any coupling `π` of `(p, q)` and any `1`-Lipschitz potential `φ`,
`∑_i (p_i - q_i) φ_i ≤ ∑_{i,j} π_{ij} d(i, j)`. -/
theorem kantorovich_rubinstein_weak_duality {p q : I → ℝ} {π : I → I → ℝ}
    (hπ : IsCoupling p q π) (d : I → I → ℝ) (φ : I → ℝ)
    (hLip : ∀ i j : I, φ i - φ j ≤ d i j) :
    ∑ i : I, (p i - q i) * φ i ≤ transportCost d π := by
  have h1 : ∑ i : I, p i * φ i = ∑ i : I, ∑ j : I, π i j * φ i :=
    Finset.sum_congr rfl fun i _ => by rw [← hπ.2.1 i, Finset.sum_mul]
  have h2 : ∑ j : I, q j * φ j = ∑ i : I, ∑ j : I, π i j * φ j := by
    rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun j _ => by rw [← hπ.2.2 j, Finset.sum_mul]
  have hrew : ∑ i : I, (p i - q i) * φ i = ∑ i : I, ∑ j : I, π i j * (φ i - φ j) := by
    rw [show (∑ i : I, (p i - q i) * φ i) = (∑ i : I, p i * φ i) - ∑ i : I, q i * φ i by
      rw [← Finset.sum_sub_distrib]; exact Finset.sum_congr rfl fun i _ => by ring,
      h1, h2, ← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun i _ => by rw [← Finset.sum_sub_distrib]; exact Finset.sum_congr rfl fun j _ => by ring
  rw [hrew]
  exact Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => mul_le_mul_of_nonneg_left (hLip i j) (hπ.1 i j)

/-- **Universal Lower Bound for Discrete Transport (`d_TV ≤ W₁`).** -/
theorem discrete_transport_ge_tvDist [DecidableEq I] {p q : I → ℝ} {π : I → I → ℝ}
    (hπ : IsCoupling p q π) (heq : ∑ i : I, p i = ∑ i : I, q i) :
    tvDist p q ≤ transportCost discreteMetric π := by
  classical
  let φ : I → ℝ := fun i => if q i ≤ p i then 1 else 0
  have hLip : ∀ i j : I, φ i - φ j ≤ discreteMetric i j := fun i j => by
    by_cases hij : i = j
    · subst hij; simp [discreteMetric]
    · simp only [discreteMetric, hij, ↓reduceIte, φ]; split_ifs <;> norm_num
  have hdual := kantorovich_rubinstein_weak_duality hπ discreteMetric φ hLip
  have hlhs : ∑ i : I, (p i - q i) * φ i = tvDist p q := by
    rw [(tvDist_eq_sum_posPart p q heq).1]
    refine Finset.sum_congr rfl fun i _ => ?_
    dsimp only [φ]; split_ifs with h
    · rw [mul_one, max_eq_left (sub_nonneg.mpr h)]
    · rw [mul_zero, max_eq_right (sub_nonpos.mpr (le_of_not_ge h))]
  linarith

/-- Explicit maximal coupling attaining exact `W₁ = d_TV` under the discrete `0–1` metric. -/
def maxCoupling [DecidableEq I] (p q : I → ℝ) (i j : I) : ℝ :=
  if tvDist p q = 0 then
    if i = j then p i else 0
  else
    (if i = j then min (p i) (q i) else 0) +
      max (p i - q i) 0 * max (q j - p j) 0 / tvDist p q

/-- **Exact Discrete Kantorovich–Rubinstein Theorem (`W₁(p, q) = d_TV(p, q)`).** -/
theorem discrete_wasserstein_attained_eq_tvDist [DecidableEq I] {p q : I → ℝ}
    (hp0 : ∀ i, 0 ≤ p i) (hq0 : ∀ i, 0 ≤ q i)
    (hp1 : ∑ i : I, p i = 1) (hq1 : ∑ i : I, q i = 1) :
    IsCoupling p q (maxCoupling p q) ∧
      transportCost discreteMetric (maxCoupling p q) = tvDist p q ∧
      ∀ π' : I → I → ℝ, IsCoupling p q π' →
        tvDist p q ≤ transportCost discreteMetric π' := by
  have heq : ∑ i : I, p i = ∑ i : I, q i := hp1.trans hq1.symm
  have hpos_part := tvDist_eq_sum_posPart p q heq
  have hlower : ∀ π' : I → I → ℝ, IsCoupling p q π' →
      tvDist p q ≤ transportCost discreteMetric π' :=
    fun _ hπ' => discrete_transport_ge_tvDist hπ' heq
  by_cases htv0 : tvDist p q = 0
  · have hpq : p = q := (tvDist_eq_zero_iff p q).mp htv0
    refine ⟨⟨fun i j => by simp only [maxCoupling, htv0, ↓reduceIte]; split_ifs <;> [exact hp0 i; exact le_rfl],
      fun i => by simp [maxCoupling, htv0], fun j => by simp [maxCoupling, hpq]⟩, ?_, hlower⟩
    rw [htv0]; unfold transportCost discreteMetric
    exact Finset.sum_eq_zero fun i _ => Finset.sum_eq_zero fun j _ => by
      simp only [maxCoupling, htv0, ↓reduceIte]; by_cases hij : i = j <;> simp [hij]
  · have htv_pos : 0 < tvDist p q := lt_of_le_of_ne (tvDist_nonneg p q) (Ne.symm htv0)
    have hmin_add : ∀ a b : ℝ, min a b + max (a - b) 0 = a := fun a b => by
      rcases le_total a b with h | h
      · rw [min_eq_left h, max_eq_right (sub_nonpos.mpr h), add_zero]
      · rw [min_eq_right h, max_eq_left (sub_nonneg.mpr h)]; ring
    refine ⟨⟨fun i j => by
        simp only [maxCoupling, htv0, ↓reduceIte]
        have h1 : 0 ≤ if i = j then min (p i) (q i) else 0 := by split_ifs <;> [exact le_min (hp0 i) (hq0 i); exact le_rfl]
        have h2 : 0 ≤ max (p i - q i) 0 * max (q j - p j) 0 / tvDist p q :=
          div_nonneg (mul_nonneg (le_max_right _ _) (le_max_right _ _)) htv_pos.le
        linarith,
      fun i => by
        simp only [maxCoupling, htv0, ↓reduceIte, Finset.sum_add_distrib, Finset.sum_ite_eq,
          Finset.mem_univ, ↓reduceIte, ← Finset.sum_div, ← Finset.mul_sum, ← hpos_part.2]
        rw [mul_div_cancel_right₀ _ htv_pos.ne']; exact hmin_add (p i) (q i),
      fun j => by
        simp only [maxCoupling, htv0, ↓reduceIte, Finset.sum_add_distrib, Finset.sum_ite_eq',
          Finset.mem_univ, ↓reduceIte, ← Finset.sum_div, ← Finset.sum_mul, ← hpos_part.1]
        rw [mul_div_cancel_left₀ _ htv_pos.ne', min_comm]; exact hmin_add (q j) (p j)⟩, ?_, hlower⟩
    unfold transportCost discreteMetric
    have hterm : ∀ i j : I, maxCoupling p q i j * (if i = j then (0 : ℝ) else 1) =
        max (p i - q i) 0 * max (q j - p j) 0 / tvDist p q := fun i j => by
      simp only [maxCoupling, htv0, ↓reduceIte]
      by_cases hij : i = j
      · subst hij; simp only [↓reduceIte, mul_zero]
        have h0 : max (p i - q i) 0 * max (q i - p i) 0 = 0 := by
          rcases le_total (p i) (q i) with h | h
          · rw [max_eq_right (sub_nonpos.mpr h), zero_mul]
          · rw [max_eq_right (sub_nonpos.mpr h), mul_zero]
        rw [h0, zero_div]
      · simp [hij]
    simp_rw [hterm]
    calc ∑ i : I, ∑ j : I, max (p i - q i) 0 * max (q j - p j) 0 / tvDist p q
        = ∑ i : I, max (p i - q i) 0 * (∑ j : I, max (q j - p j) 0) / tvDist p q :=
          Finset.sum_congr rfl fun i _ => by rw [← Finset.sum_div, ← Finset.mul_sum]
      _ = (∑ i : I, max (p i - q i) 0) * tvDist p q / tvDist p q := by
          rw [← hpos_part.2, ← Finset.sum_div, ← Finset.sum_mul]
      _ = tvDist p q := by rw [← hpos_part.1, mul_div_cancel_right₀ _ htv_pos.ne']

end KantorovichRubinstein

section EntropicOTAndHodge

variable {I J : Type*} [Fintype I] [Fintype J]

/-- Matrix KL divergence `D_KL(π ‖ K) = ∑_{i,j} π_{ij} log (π_{ij} / K_{ij})`. -/
def matKLDiv (π K : I → J → ℝ) : ℝ :=
  klDiv (Function.uncurry π) (Function.uncurry K)

theorem matKLDiv_eq_sum (π K : I → J → ℝ) :
    matKLDiv π K = ∑ i : I, ∑ j : J, π i j * Real.log (π i j / K i j) := by
  unfold matKLDiv klDiv; rw [Fintype.sum_prod_type]; rfl

/-- Entropic Optimal Transport objective `⟨π, C⟩ + ε ∑_{i,j} π_{ij} log π_{ij}`. -/
def entropicOTObj (C : I → J → ℝ) (ε : ℝ) (π : I → J → ℝ) : ℝ :=
  transportCost C π + ε * ∑ i : I, ∑ j : J, π i j * Real.log (π i j)

/-- Sinkhorn / Entropic OT Gibbs plan `π*_{ij} = u_i exp(-C_{ij} / ε) v_j`. -/
def gibbsPlan (C : I → J → ℝ) (ε : ℝ) (u : I → ℝ) (v : J → ℝ) (i : I) (j : J) : ℝ :=
  u i * Real.exp (-C i j / ε) * v j

omit [Fintype I] [Fintype J] in
theorem gibbsPlan_pos (C : I → J → ℝ) (ε : ℝ) {u : I → ℝ} {v : J → ℝ}
    (hu : ∀ i, 0 < u i) (hv : ∀ j, 0 < v j) (i : I) (j : J) :
    0 < gibbsPlan C ε u v i j :=
  mul_pos (mul_pos (hu i) (Real.exp_pos _)) (hv j)

omit [Fintype I] [Fintype J] in
theorem log_gibbsPlan (C : I → J → ℝ) (ε : ℝ) {u : I → ℝ} {v : J → ℝ}
    (hu : ∀ i, 0 < u i) (hv : ∀ j, 0 < v j) (i : I) (j : J) :
    Real.log (gibbsPlan C ε u v i j) = Real.log (u i) + Real.log (v j) - C i j / ε := by
  unfold gibbsPlan
  rw [Real.log_mul (mul_pos (hu i) (Real.exp_pos _)).ne' (hv j).ne',
    Real.log_mul (hu i).ne' (Real.exp_pos _).ne', Real.log_exp]; ring

/-- **Exact Entropic OT Gibbs Variational Surplus Identity:**
`entropicOTObj C ε π - entropicOTObj C ε π* = ε * matKLDiv π π*`. -/
theorem entropicOT_gibbs_surplus_identity (C : I → J → ℝ) {ε : ℝ} (hε : 0 < ε)
    {u : I → ℝ} {v : J → ℝ} (hu : ∀ i, 0 < u i) (hv : ∀ j, 0 < v j)
    {p : I → ℝ} {q : J → ℝ} {π : I → J → ℝ}
    (hπ : IsCoupling p q π) (hπs : IsCoupling p q (gibbsPlan C ε u v)) :
    entropicOTObj C ε π - entropicOTObj C ε (gibbsPlan C ε u v) =
      ε * matKLDiv π (gibbsPlan C ε u v) := by
  set πs := gibbsPlan C ε u v
  have hexpand : ∀ (M : I → J → ℝ), IsCoupling p q M →
      ε * matKLDiv M πs = entropicOTObj C ε M -
        (ε * ∑ i : I, p i * Real.log (u i) + ε * ∑ j : J, q j * Real.log (v j)) := fun M hM => by
    rw [matKLDiv_eq_sum, Finset.mul_sum,
      show (∑ i : I, ε * ∑ j : J, M i j * Real.log (M i j / πs i j)) =
          ∑ i : I, ∑ j : J, ε * (M i j * Real.log (M i j / πs i j)) from
        Finset.sum_congr rfl fun i _ => Finset.mul_sum _ _ _]
    have hterm : ∀ i j, ε * (M i j * Real.log (M i j / πs i j)) =
        M i j * C i j + ε * (M i j * Real.log (M i j)) -
          ε * (M i j * Real.log (u i)) - ε * (M i j * Real.log (v j)) := fun i j => by
      rcases eq_or_lt_of_le (hM.1 i j) with h0 | hpos
      · rw [← h0]; simp
      · rw [Real.log_div hpos.ne' (gibbsPlan_pos C ε hu hv i j).ne', log_gibbsPlan C ε hu hv i j]
        field_simp [hε.ne']; ring
    simp_rw [hterm]
    simp only [Finset.sum_sub_distrib, Finset.sum_add_distrib, ← Finset.mul_sum]
    have hu_sum : ∑ i : I, ∑ j : J, M i j * Real.log (u i) = ∑ i : I, p i * Real.log (u i) :=
      Finset.sum_congr rfl fun i _ => by rw [← Finset.sum_mul, hM.2.1 i]
    have hv_sum : ∑ i : I, ∑ j : J, M i j * Real.log (v j) = ∑ j : J, q j * Real.log (v j) := by
      rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun j _ => by rw [← Finset.sum_mul, hM.2.2 j]
    unfold entropicOTObj transportCost; rw [hu_sum, hv_sum]; ring
  have h1 := hexpand π hπ
  have h2 := hexpand πs hπs
  rw [show matKLDiv πs πs = 0 from klDiv_self _, mul_zero] at h2
  linarith

/-- **Unique Global Optimality of the Entropic OT Gibbs Plan.** -/
theorem entropicOT_gibbs_unique_min (C : I → J → ℝ) {ε : ℝ} (hε : 0 < ε)
    {u : I → ℝ} {v : J → ℝ} (hu : ∀ i, 0 < u i) (hv : ∀ j, 0 < v j)
    {p : I → ℝ} {q : J → ℝ} (hp1 : ∑ i : I, p i = 1)
    {π : I → J → ℝ} (hπ : IsCoupling p q π) (hπs : IsCoupling p q (gibbsPlan C ε u v)) :
    entropicOTObj C ε (gibbsPlan C ε u v) ≤ entropicOTObj C ε π ∧
      (entropicOTObj C ε π = entropicOTObj C ε (gibbsPlan C ε u v) ↔ π = gibbsPlan C ε u v) := by
  have hsurp := entropicOT_gibbs_surplus_identity C hε hu hv hπ hπs
  have hπ_prob : IsProbVec (Function.uncurry π) :=
    ⟨fun ⟨i, j⟩ => hπ.1 i j, by rw [Fintype.sum_prod_type]; simp [Function.uncurry, hπ.2.1, hp1]⟩
  have hπs_sprob : IsStrictProbVec (Function.uncurry (gibbsPlan C ε u v)) :=
    ⟨fun ⟨i, j⟩ => gibbsPlan_pos C ε hu hv i j,
     by rw [Fintype.sum_prod_type]; simp [Function.uncurry, hπs.2.1, hp1]⟩
  have hkl_nn : 0 ≤ matKLDiv π (gibbsPlan C ε u v) := klDiv_nonneg hπ_prob hπs_sprob
  refine ⟨by nlinarith, ?_⟩
  rw [← sub_eq_zero, hsurp, mul_eq_zero]
  exact ⟨fun h => funext fun i => funext fun j =>
      congrFun ((klDiv_eq_zero_iff hπ_prob hπs_sprob).mp (h.resolve_left hε.ne')) (i, j),
    fun h => Or.inr (h ▸ klDiv_self _)⟩

omit [Fintype I] [Fintype J] in
/-- **Row/Column Cost-Shift Gauge Invariance of Entropic OT.** -/
theorem entropicOT_shift_gauge_invariant (C : I → J → ℝ) {ε : ℝ} (hε : 0 < ε)
    (a : I → ℝ) (b : J → ℝ) (u : I → ℝ) (v : J → ℝ) :
    gibbsPlan (fun i j => C i j + a i + b j) ε
        (fun i => u i * Real.exp (a i / ε)) (fun j => v j * Real.exp (b j / ε)) =
      gibbsPlan C ε u v := by
  funext i j; unfold gibbsPlan
  have hexp : Real.exp (a i / ε) * Real.exp (-(C i j + a i + b j) / ε) * Real.exp (b j / ε) =
      Real.exp (-C i j / ε) := by
    rw [← Real.exp_add, ← Real.exp_add]; congr 1; field_simp [hε.ne']; ring
  calc u i * Real.exp (a i / ε) * Real.exp (-(C i j + a i + b j) / ε) * (v j * Real.exp (b j / ε))
      = u i * (Real.exp (a i / ε) * Real.exp (-(C i j + a i + b j) / ε) * Real.exp (b j / ε)) * v j := by ring
    _ = u i * Real.exp (-C i j / ε) * v j := by rw [hexp]

omit [Fintype I] [Fintype J] in
/-- **4-Corner Hodge Invariance of the Entropic OT Gibbs Plan:**
`fourCorner (log (gibbsPlan C ε u v)) = -ε⁻¹ * fourCorner C`. -/
theorem gibbsPlan_fourCorner_eq (C : I → J → ℝ) {ε : ℝ} (hε : 0 < ε)
    {u : I → ℝ} {v : J → ℝ} (hu : ∀ i, 0 < u i) (hv : ∀ j, 0 < v j)
    (i₁ i₂ : I) (j₁ j₂ : J) :
    fourCorner (fun i j => Real.log (gibbsPlan C ε u v i j)) i₁ i₂ j₁ j₂ =
      -ε⁻¹ * fourCorner C i₁ i₂ j₁ j₂ := by
  unfold fourCorner; simp only [log_gibbsPlan C ε hu hv]; field_simp [hε.ne']; ring

/-- **Global Hodge-Oscillation Invariance (`Ω(log π*) = ε⁻¹ Ω(C)`).** -/
theorem gibbsPlan_hodgeOscillation_eq [Nonempty I] [Nonempty J]
    (C : I → J → ℝ) {ε : ℝ} (hε : 0 < ε)
    {u : I → ℝ} {v : J → ℝ} (hu : ∀ i, 0 < u i) (hv : ∀ j, 0 < v j) :
    hodgeOscillation (fun i j => Real.log (gibbsPlan C ε u v i j)) =
      ε⁻¹ * hodgeOscillation C := by
  have hswap : ∀ i₁ i₂ j₁ j₂, -fourCorner C i₁ i₂ j₁ j₂ = fourCorner C i₁ i₂ j₂ j₁ := fun _ _ _ _ => by
    unfold fourCorner; ring
  apply le_antisymm
  · refine (Finset.sup'_le_iff _ _).mpr fun ⟨⟨i₁, i₂⟩, ⟨j₁, j₂⟩⟩ _ => ?_
    rw [gibbsPlan_fourCorner_eq C hε hu hv, neg_mul, ← mul_neg, hswap]
    exact mul_le_mul_of_nonneg_left (fourCorner_le_hodgeOscillation C i₁ i₂ j₂ j₁) (inv_nonneg.mpr hε.le)
  · rw [inv_mul_le_iff₀ hε]
    refine (Finset.sup'_le_iff _ _).mpr fun ⟨⟨i₁, i₂⟩, ⟨j₁, j₂⟩⟩ _ => ?_
    have hle := fourCorner_le_hodgeOscillation (fun i j => Real.log (gibbsPlan C ε u v i j)) i₁ i₂ j₂ j₁
    rw [gibbsPlan_fourCorner_eq C hε hu hv, neg_mul, ← mul_neg, hswap] at hle
    have hmul := mul_le_mul_of_nonneg_left hle hε.le
    rwa [← mul_assoc, mul_inv_cancel₀ hε.ne', one_mul] at hmul

/-- **Doubly-Centered Log-Plan Identity:**
`intrinsicInteraction (gibbsPlan C ε u v) i j = -ε⁻¹ * doubleCenter C i j`. -/
theorem gibbsPlan_intrinsicInteraction_eq [Nonempty I] [Nonempty J]
    (C : I → J → ℝ) {ε : ℝ} (hε : 0 < ε)
    {u : I → ℝ} {v : J → ℝ} (hu : ∀ i, 0 < u i) (hv : ∀ j, 0 < v j) (i : I) (j : J) :
    intrinsicInteraction (gibbsPlan C ε u v) i j = -ε⁻¹ * doubleCenter C i j := by
  unfold intrinsicInteraction
  rw [doubleCenter_eq_avg_fourCorner, doubleCenter_eq_avg_fourCorner]
  simp_rw [gibbsPlan_fourCorner_eq C hε hu hv, ← Finset.mul_sum]; ring

end EntropicOTAndHodge

/-! ## Section 3: Sinkhorn Pythagorean KL Descent & Birkhoff–Bushell–Hodge Contraction -/

section SinkhornPythagoreanKL

variable {I J : Type*} [Fintype I] [Fintype J]

/-- Row sum `r_i(π) = ∑_j π_{ij}`. -/
def rowSum (π : I → J → ℝ) (i : I) : ℝ := ∑ j : J, π i j

/-- Column sum `c_j(π) = ∑_i π_{ij}`. -/
def colSum (π : I → J → ℝ) (j : J) : ℝ := ∑ i : I, π i j

/-- Sinkhorn row-normalization projection onto target row marginal `p`. -/
def rowNormalize (π : I → J → ℝ) (p : I → ℝ) (i : I) (j : J) : ℝ := π i j * (p i / rowSum π i)

/-- Sinkhorn column-normalization projection onto target column marginal `q`. -/
def colNormalize (π : I → J → ℝ) (q : J → ℝ) (i : I) (j : J) : ℝ := π i j * (q j / colSum π j)

omit [Fintype I] in
theorem rowSum_pos_of_pos [Nonempty J] {π : I → J → ℝ} (hπ : ∀ i j, 0 < π i j) (i : I) :
    0 < rowSum π i := Finset.sum_pos (fun j _ => hπ i j) Finset.univ_nonempty

omit [Fintype J] in
theorem colSum_pos_of_pos [Nonempty I] {π : I → J → ℝ} (hπ : ∀ i j, 0 < π i j) (j : J) :
    0 < colSum π j := Finset.sum_pos (fun i _ => hπ i j) Finset.univ_nonempty

omit [Fintype I] in
theorem rowSum_rowNormalize [Nonempty J] {π : I → J → ℝ} (hπ : ∀ i j, 0 < π i j)
    (p : I → ℝ) (i : I) : rowSum (rowNormalize π p) i = p i := by
  unfold rowSum rowNormalize; rw [← Finset.sum_mul]
  exact mul_div_cancel₀ (p i) (rowSum_pos_of_pos hπ i).ne'

omit [Fintype J] in
theorem colSum_colNormalize [Nonempty I] {π : I → J → ℝ} (hπ : ∀ i j, 0 < π i j)
    (q : J → ℝ) (j : J) : colSum (colNormalize π q) j = q j := by
  unfold colSum colNormalize; rw [← Finset.sum_mul]
  exact mul_div_cancel₀ (q j) (colSum_pos_of_pos hπ j).ne'

omit [Fintype I] in
theorem rowNormalize_pos [Nonempty J] {π : I → J → ℝ} {p : I → ℝ}
    (hπ : ∀ i j, 0 < π i j) (hp : ∀ i, 0 < p i) (i : I) (j : J) :
    0 < rowNormalize π p i j := mul_pos (hπ i j) (div_pos (hp i) (rowSum_pos_of_pos hπ i))

omit [Fintype J] in
theorem colNormalize_pos [Nonempty I] {π : I → J → ℝ} {q : J → ℝ}
    (hπ : ∀ i j, 0 < π i j) (hq : ∀ j, 0 < q j) (i : I) (j : J) :
    0 < colNormalize π q i j := mul_pos (hπ i j) (div_pos (hq j) (colSum_pos_of_pos hπ j))

/-- **Sinkhorn Row-Projection Exact Pythagorean KL Identity.** -/
theorem sinkhorn_rowNormalize_pythagorean_kl [Nonempty J]
    {πs π : I → J → ℝ} {p : I → ℝ}
    (hπs0 : ∀ i j, 0 ≤ πs i j) (hπs_row : ∀ i, rowSum πs i = p i)
    (hπ : ∀ i j, 0 < π i j) (hp : ∀ i, 0 < p i) :
    matKLDiv πs (rowNormalize π p) = matKLDiv πs π - klDiv p (rowSum π) := by
  rw [matKLDiv_eq_sum, matKLDiv_eq_sum]; unfold klDiv; rw [← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  have hratio : 0 < p i / rowSum π i := div_pos (hp i) (rowSum_pos_of_pos hπ i)
  have hterm : ∀ j : J, πs i j * Real.log (πs i j / rowNormalize π p i j) =
      πs i j * Real.log (πs i j / π i j) - πs i j * Real.log (p i / rowSum π i) := fun j => by
    rcases eq_or_lt_of_le (hπs0 i j) with h0 | hpos
    · rw [← h0]; simp
    · unfold rowNormalize; rw [← div_div, Real.log_div (div_pos hpos (hπ i j)).ne' hratio.ne']; ring
  simp_rw [hterm]; rw [Finset.sum_sub_distrib, ← Finset.sum_mul, show (∑ j : J, πs i j) = p i from hπs_row i]

/-- **Sinkhorn Column-Projection Exact Pythagorean KL Identity.** -/
theorem sinkhorn_colNormalize_pythagorean_kl [Nonempty I]
    {πs π : I → J → ℝ} {q : J → ℝ}
    (hπs0 : ∀ i j, 0 ≤ πs i j) (hπs_col : ∀ j, colSum πs j = q j)
    (hπ : ∀ i j, 0 < π i j) (hq : ∀ j, 0 < q j) :
    matKLDiv πs (colNormalize π q) = matKLDiv πs π - klDiv q (colSum π) := by
  rw [matKLDiv_eq_sum, matKLDiv_eq_sum, Finset.sum_comm,
    Finset.sum_comm (f := fun i j => πs i j * Real.log (πs i j / π i j))]
  unfold klDiv; rw [← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun j _ => ?_
  have hratio : 0 < q j / colSum π j := div_pos (hq j) (colSum_pos_of_pos hπ j)
  have hterm : ∀ i : I, πs i j * Real.log (πs i j / colNormalize π q i j) =
      πs i j * Real.log (πs i j / π i j) - πs i j * Real.log (q j / colSum π j) := fun i => by
    rcases eq_or_lt_of_le (hπs0 i j) with h0 | hpos
    · rw [← h0]; simp
    · unfold colNormalize; rw [← div_div, Real.log_div (div_pos hpos (hπ i j)).ne' hratio.ne']; ring
  simp_rw [hterm]; rw [Finset.sum_sub_distrib, ← Finset.sum_mul, show (∑ i : I, πs i j) = q j from hπs_col j]

/-- **Monotone KL Descent of Sinkhorn Row Normalization.** -/
theorem sinkhorn_rowNormalize_kl_le [Nonempty J]
    {πs π : I → J → ℝ} {p : I → ℝ}
    (hπs0 : ∀ i j, 0 ≤ πs i j) (hπs_row : ∀ i, rowSum πs i = p i)
    (hπ : ∀ i j, 0 < π i j) (hp : ∀ i, 0 < p i)
    (hp1 : ∑ i : I, p i = 1) (hπ1 : ∑ i : I, rowSum π i = 1) :
    matKLDiv πs (rowNormalize π p) ≤ matKLDiv πs π ∧
      (matKLDiv πs (rowNormalize π p) = matKLDiv πs π ↔ rowSum π = p) := by
  have hp_prob : IsProbVec p := ⟨fun i => (hp i).le, hp1⟩
  have hr_sprob : IsStrictProbVec (rowSum π) := ⟨fun i => rowSum_pos_of_pos hπ i, hπ1⟩
  have hpyth := sinkhorn_rowNormalize_pythagorean_kl hπs0 hπs_row hπ hp
  have hkl_nn := klDiv_nonneg hp_prob hr_sprob
  exact ⟨by linarith, by rw [hpyth, sub_eq_self, klDiv_eq_zero_iff hp_prob hr_sprob, eq_comm]⟩

/-- **Full Sinkhorn Row-then-Column Cycle Pythagorean KL Descent.** -/
theorem sinkhorn_full_cycle_pythagorean_kl [Nonempty I] [Nonempty J]
    {πs π : I → J → ℝ} {p : I → ℝ} {q : J → ℝ}
    (hπs : IsCoupling p q πs) (hπ : ∀ i j, 0 < π i j)
    (hp : ∀ i, 0 < p i) (hq : ∀ j, 0 < q j)
    (hp1 : ∑ i : I, p i = 1) (hq1 : ∑ j : J, q j = 1) (hπ1 : ∑ i : I, rowSum π i = 1) :
    let π₁ := rowNormalize π p
    let π₂ := colNormalize π₁ q
    matKLDiv πs π₂ = matKLDiv πs π - klDiv p (rowSum π) - klDiv q (colSum π₁) ∧
      matKLDiv πs π₂ ≤ matKLDiv πs π := by
  intro π₁ π₂
  have hstep1 := sinkhorn_rowNormalize_pythagorean_kl hπs.1 hπs.2.1 hπ hp
  have hπ₁_pos := rowNormalize_pos hπ hp
  have hstep2 := sinkhorn_colNormalize_pythagorean_kl hπs.1 hπs.2.2 hπ₁_pos hq
  have hkl1_nn := klDiv_nonneg ⟨fun i => (hp i).le, hp1⟩ ⟨fun i => rowSum_pos_of_pos hπ i, hπ1⟩
  have hcol1_sum : ∑ j : J, colSum π₁ j = 1 := by
    unfold colSum; rw [Finset.sum_comm]
    change ∑ i : I, rowSum π₁ i = 1
    simp [π₁, rowSum_rowNormalize hπ p, hp1]
  have hkl2_nn := klDiv_nonneg ⟨fun j => (hq j).le, hq1⟩ ⟨fun j => colSum_pos_of_pos hπ₁_pos j, hcol1_sum⟩
  exact ⟨by linarith, by linarith⟩

end SinkhornPythagoreanKL

section BirkhoffHodgeContraction

variable {I J : Type*} [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]

/-- Hilbert projective oscillation distance `d_H(v, w) = max_j log(v_j / w_j) - min_j log(v_j / w_j)`. -/
def hilbertDist (v w : J → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty (fun j : J => Real.log (v j / w j)) -
    Finset.univ.inf' Finset.univ_nonempty (fun j : J => Real.log (v j / w j))

theorem hilbertDist_nonneg (v w : J → ℝ) : 0 ≤ hilbertDist v w := by
  obtain ⟨j₀⟩ := ‹Nonempty J›
  have h1 := Finset.inf'_le (f := fun j : J => Real.log (v j / w j)) (Finset.mem_univ j₀)
  have h2 := Finset.le_sup' (f := fun j : J => Real.log (v j / w j)) (Finset.mem_univ j₀)
  unfold hilbertDist; linarith

private lemma tanh_quarter_eq (Ω : ℝ) :
    Real.tanh (Ω / 4) = (Real.exp (Ω / 2) - 1) / (Real.exp (Ω / 2) + 1) := by
  rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq, div_div_div_cancel_right₀ two_ne_zero,
    div_eq_div_iff (by positivity) (by positivity)]
  have he2 : Real.exp (Ω / 4) * Real.exp (Ω / 4) = Real.exp (Ω / 2) := by rw [← Real.exp_add]; congr 1; ring
  have he0 : Real.exp (-(Ω / 4)) * Real.exp (Ω / 4) = 1 := by rw [← Real.exp_add, neg_add_cancel, Real.exp_zero]
  rw [← he2]
  linear_combination (Real.exp (Ω / 4) * (-2)) * he0

private lemma birkhoff_deriv_bound {a b Ω t : ℝ}
    (hb_pos : 0 < b) (hba : b < a) (ha_lt1 : a < 1) (ht : 0 < t)
    (hcross : a * (1 - b) ≤ Real.exp Ω * (b * (1 - a))) :
    (a - b) / ((1 - a + a * t) * (1 - b + b * t)) ≤ Real.tanh (Ω / 4) / t := by
  have h1a : 0 < 1 - a := sub_pos.mpr ha_lt1
  have h1b : 0 < 1 - b := sub_pos.mpr (lt_trans hba ha_lt1)
  have ha_pos : 0 < a := lt_trans hb_pos hba
  have hda : 0 < 1 - a + a * t := add_pos h1a (mul_pos ha_pos ht)
  have hdb : 0 < 1 - b + b * t := add_pos h1b (mul_pos hb_pos ht)
  set x := Real.sqrt (a * (1 - b)); set y := Real.sqrt (b * (1 - a))
  have hx : 0 < x := Real.sqrt_pos.mpr (mul_pos ha_pos h1b)
  have hy : 0 < y := Real.sqrt_pos.mpr (mul_pos hb_pos h1a)
  have hx2 : x ^ 2 = a * (1 - b) := Real.sq_sqrt (mul_pos ha_pos h1b).le
  have hy2 : y ^ 2 = b * (1 - a) := Real.sq_sqrt (mul_pos hb_pos h1a).le
  have hmul : Real.sqrt ((1 - a) * (1 - b)) * Real.sqrt (a * b) = x * y := by
    rw [← Real.sqrt_mul (mul_pos h1a h1b).le, ← Real.sqrt_mul (mul_pos ha_pos h1b).le]; congr 1; ring
  have hamgm : 2 * x * y * t ≤ (1 - a) * (1 - b) + a * b * t ^ 2 := by
    have hsq := sq_nonneg (Real.sqrt ((1 - a) * (1 - b)) - Real.sqrt (a * b) * t)
    have h1 := Real.sq_sqrt (mul_pos h1a h1b).le; have h2 := Real.sq_sqrt (mul_pos ha_pos hb_pos).le
    nlinarith [hmul, h1, h2]
  have hdenom_ge : (x + y) ^ 2 * t ≤ (1 - a + a * t) * (1 - b + b * t) := by
    nlinarith [hx2, hy2, hamgm]
  have hstep1 : (a - b) / ((1 - a + a * t) * (1 - b + b * t)) ≤ (x - y) / (x + y) / t := by
    rw [div_div, div_le_div_iff₀ (mul_pos hda hdb) (mul_pos (add_pos hx hy) ht)]
    have hxy_lt : y < x := (sq_lt_sq₀ hy.le hx.le).mp (by rw [hx2, hy2]; linarith)
    have h1 : (a - b) * ((x + y) * t) = (x - y) * ((x + y) ^ 2 * t) := by
      have : a - b = (x - y) * (x + y) := by nlinarith [hx2, hy2]
      rw [this]; ring
    rw [h1]; exact mul_le_mul_of_nonneg_left hdenom_ge (sub_nonneg.mpr hxy_lt.le)
  have hrat_le : x / y ≤ Real.exp (Ω / 2) := (sq_le_sq₀ (div_nonneg hx.le hy.le) (Real.exp_pos _).le).mp <| by
    rw [div_pow, hx2, hy2, ← Real.exp_nat_mul, show (2 : ℕ) * (Ω / 2) = Ω by push_cast; ring]
    exact (div_le_iff₀ (mul_pos hb_pos h1a)).mpr hcross
  have hstep2 : (x - y) / (x + y) ≤ Real.tanh (Ω / 4) := by
    rw [tanh_quarter_eq, div_le_div_iff₀ (add_pos hx hy) (by positivity)]
    linarith [(div_le_iff₀ hy).mp hrat_le]
  exact le_trans hstep1 (div_le_div_of_nonneg_right hstep2 ht.le)

private lemma birkhoff_scalar_ratio_contraction {a b Ω R : ℝ}
    (ha0 : 0 ≤ a) (ha1 : a ≤ 1) (hb0 : 0 ≤ b) (_hb1 : b ≤ 1)
    (hΩ : 0 ≤ Ω) (hR : 1 ≤ R)
    (hcross : a * (1 - b) ≤ Real.exp Ω * (b * (1 - a))) :
    Real.log ((1 - a + a * R) / (1 - b + b * R)) ≤ Real.tanh (Ω / 4) * Real.log R := by
  have htanh_nn : 0 ≤ Real.tanh (Ω / 4) := by
    rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
    exact div_nonneg (by linarith [Real.exp_le_exp.mpr (by linarith : -(Ω / 4) ≤ Ω / 4)]) (by positivity)
  rcases le_or_gt a b with hab | hba
  · have hden_pos : 0 < 1 - b + b * R := by nlinarith
    exact le_trans (Real.log_nonpos (div_nonneg (by nlinarith) hden_pos.le)
      ((div_le_one hden_pos).mpr (by nlinarith))) (mul_nonneg htanh_nn (Real.log_nonneg hR))
  · have hb_pos : 0 < b := lt_of_le_of_ne hb0 fun h => by rw [← h] at hcross; linarith
    have ha_lt1 : a < 1 := lt_of_le_of_ne ha1 fun h => by rw [h] at hcross; linarith
    let g : ℝ → ℝ := fun t => Real.tanh (Ω / 4) * Real.log t - Real.log (1 - a + a * t) + Real.log (1 - b + b * t)
    have hg_deriv : ∀ t ∈ Set.Ioi (0 : ℝ),
        HasDerivAt g (Real.tanh (Ω / 4) / t - (a - b) / ((1 - a + a * t) * (1 - b + b * t))) t := fun t ht => by
      have ht_pos : 0 < t := ht
      have hda : 0 < 1 - a + a * t := add_pos (sub_pos.mpr ha_lt1) (mul_pos (lt_trans hb_pos hba) ht_pos)
      have hdb : 0 < 1 - b + b * t := add_pos (sub_pos.mpr (lt_trans hba ha_lt1)) (mul_pos hb_pos ht_pos)
      have hd1 : HasDerivAt (fun s => Real.tanh (Ω / 4) * Real.log s) (Real.tanh (Ω / 4) / t) t := by
        simpa [div_eq_mul_inv] using (Real.hasDerivAt_log ht_pos.ne').const_mul (Real.tanh (Ω / 4))
      have hd2 : HasDerivAt (fun s => Real.log (1 - a + a * s)) (a / (1 - a + a * t)) t :=
        (by simpa using ((hasDerivAt_id t).const_mul a).const_add (1 - a) : HasDerivAt (fun s => 1 - a + a * s) a t).log hda.ne'
      have hd3 : HasDerivAt (fun s => Real.log (1 - b + b * s)) (b / (1 - b + b * t)) t :=
        (by simpa using ((hasDerivAt_id t).const_mul b).const_add (1 - b) : HasDerivAt (fun s => 1 - b + b * s) b t).log hdb.ne'
      have hdiff : a / (1 - a + a * t) - b / (1 - b + b * t) = (a - b) / ((1 - a + a * t) * (1 - b + b * t)) := by
        rw [div_sub_div a b hda.ne' hdb.ne']; congr 1; ring
      rw [show Real.tanh (Ω / 4) / t - (a - b) / ((1 - a + a * t) * (1 - b + b * t)) =
        Real.tanh (Ω / 4) / t - a / (1 - a + a * t) + b / (1 - b + b * t) by rw [← hdiff]; ring]
      exact (hd1.sub hd2).add hd3
    have hg_mono : MonotoneOn g (Set.Ici (1 : ℝ)) := monotoneOn_of_deriv_nonneg (convex_Ici 1)
      (fun t ht => (hg_deriv t (Set.mem_Ioi.mpr (lt_of_lt_of_le zero_lt_one ht))).continuousAt.continuousWithinAt)
      (fun t ht => (hg_deriv t (Set.mem_Ioi.mpr (lt_of_lt_of_le zero_lt_one (interior_subset ht)))).differentiableAt.differentiableWithinAt)
      (fun t ht => by
        have ht_pos : 0 < t := lt_of_lt_of_le zero_lt_one (interior_subset ht)
        rw [(hg_deriv t (Set.mem_Ioi.mpr ht_pos)).deriv]
        exact sub_nonneg.mpr (birkhoff_deriv_bound hb_pos hba ha_lt1 ht_pos hcross))
    have hle := hg_mono Set.self_mem_Ici hR hR
    have hg1 : g 1 = 0 := by simp [g]
    have hdaR : 0 < 1 - a + a * R := add_pos (sub_pos.mpr ha_lt1) (mul_pos (lt_trans hb_pos hba) (by linarith))
    have hdbR : 0 < 1 - b + b * R := add_pos (sub_pos.mpr (lt_trans hba ha_lt1)) (mul_pos hb_pos (by linarith))
    rw [hg1] at hle; rw [Real.log_div hdaR.ne' hdbR.ne']; dsimp only [g] at hle; linarith

omit [Nonempty J] in
private lemma weighted_convex_ratio_eq {p lam : J → ℝ} {m R : ℝ}
    (hp1 : ∑ j : J, p j = 1) :
    ∑ j : J, p j * (m * (1 - lam j + lam j * R)) =
      m * (1 - (∑ j : J, p j * lam j) + (∑ j : J, p j * lam j) * R) := by
  conv_rhs => rw [← hp1]
  rw [mul_add, mul_sub, Finset.mul_sum, Finset.mul_sum, Finset.sum_mul, Finset.mul_sum,
    ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun j _ => by ring

/-- **Nonlinear Birkhoff–Bushell–Hodge Hilbert Contraction for Positive Gibbs Kernels:**
applying the Sinkhorn kernel `K_{ij} = exp(-C_{ij} / ε)` contracts Hilbert projective distance by
at most `Real.tanh (hodgeOscillation C / (4 * ε)) < 1`. -/
theorem sinkhorn_kernel_hilbert_contraction (C : I → J → ℝ) {ε : ℝ} (hε : 0 < ε)
    {v w : J → ℝ} (hv : ∀ j, 0 < v j) (hw : ∀ j, 0 < w j) :
    hilbertDist
        (fun i : I => ∑ j : J, Real.exp (-C i j / ε) * v j)
        (fun i : I => ∑ j : J, Real.exp (-C i j / ε) * w j) ≤
      Real.tanh (hodgeOscillation C / (4 * ε)) * hilbertDist v w := by
  have hΩε_nn : 0 ≤ hodgeOscillation C / ε := div_nonneg (hodgeOscillation_nonneg C) hε.le
  obtain ⟨j_min, _, hj_min⟩ := Finset.exists_min_image Finset.univ (fun j : J => v j / w j) Finset.univ_nonempty
  obtain ⟨j_max, _, hj_max⟩ := Finset.exists_max_image Finset.univ (fun j : J => v j / w j) Finset.univ_nonempty
  set m := v j_min / w j_min; set M := v j_max / w j_max; set R := M / m
  have hm_pos : 0 < m := div_pos (hv j_min) (hw j_min)
  have hM_pos : 0 < M := div_pos (hv j_max) (hw j_max)
  have hR_ge : 1 ≤ R := (one_le_div hm_pos).mpr (hj_min j_max (Finset.mem_univ j_max))
  have hdist_vw : hilbertDist v w = Real.log R := by
    unfold hilbertDist
    rw [le_antisymm ((Finset.sup'_le_iff _ _).mpr fun j _ => Real.log_le_log (div_pos (hv j) (hw j)) (hj_max j (Finset.mem_univ j)))
          (Finset.le_sup' (f := fun j => Real.log (v j / w j)) (Finset.mem_univ j_max)),
        le_antisymm (Finset.inf'_le (f := fun j => Real.log (v j / w j)) (Finset.mem_univ j_min))
          ((Finset.le_inf'_iff _ _).mpr fun j _ => Real.log_le_log hm_pos (hj_min j (Finset.mem_univ j))),
        Real.log_div hM_pos.ne' hm_pos.ne']
  rw [hdist_vw]
  have hpair : ∀ i₁ i₂ : I,
      Real.log ((∑ j : J, Real.exp (-C i₁ j / ε) * v j) / (∑ j : J, Real.exp (-C i₁ j / ε) * w j)) -
        Real.log ((∑ j : J, Real.exp (-C i₂ j / ε) * v j) / (∑ j : J, Real.exp (-C i₂ j / ε) * w j)) ≤
      Real.tanh (hodgeOscillation C / (4 * ε)) * Real.log R := by
    intro i₁ i₂
    have hKw_pos : ∀ i : I, 0 < ∑ j : J, Real.exp (-C i j / ε) * w j := fun i =>
      Finset.sum_pos (fun j _ => mul_pos (Real.exp_pos _) (hw j)) Finset.univ_nonempty
    rcases eq_or_lt_of_le hR_ge with hR1 | hR_gt
    · have hMm : M = m := (div_eq_one_iff_eq hm_pos.ne').mp hR1.symm
      have hv_eq : ∀ j : J, v j = m * w j := fun j => (div_eq_iff (hw j).ne').mp <|
        le_antisymm (hMm ▸ hj_max j (Finset.mem_univ j)) (hj_min j (Finset.mem_univ j))
      have hrat : ∀ i, (∑ j : J, Real.exp (-C i j / ε) * v j) / (∑ j : J, Real.exp (-C i j / ε) * w j) = m := fun i => by
        rw [show (∑ j : J, Real.exp (-C i j / ε) * v j) = m * ∑ j : J, Real.exp (-C i j / ε) * w j by
          rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun j _ => by rw [hv_eq j]; ring,
          mul_div_cancel_right₀ _ (hKw_pos i).ne']
      rw [hrat i₁, hrat i₂, sub_self, ← hR1, Real.log_one, mul_zero]
    · let pw : I → J → ℝ := fun i j => Real.exp (-C i j / ε) * w j / ∑ k : J, Real.exp (-C i k / ε) * w k
      let lam : J → ℝ := fun j => (v j / (m * w j) - 1) / (R - 1)
      have hpw_pos : ∀ i j, 0 < pw i j := fun i j => div_pos (mul_pos (Real.exp_pos _) (hw j)) (hKw_pos i)
      have hpw1 : ∀ i, ∑ j : J, pw i j = 1 := fun i => by dsimp only [pw]; rw [← Finset.sum_div, div_self (hKw_pos i).ne']
      have hlam_b : ∀ j, 0 ≤ lam j ∧ lam j ≤ 1 := fun j => by
        have hlo : 1 ≤ v j / (m * w j) := (one_le_div (mul_pos hm_pos (hw j))).mpr ((le_div_iff₀ (hw j)).mp (hj_min j (Finset.mem_univ j)))
        have hhi : v j / (m * w j) ≤ R := (div_le_div_iff₀ (mul_pos hm_pos (hw j)) hm_pos).mpr <| by
          have := (div_le_iff₀ (hw j)).mp (hj_max j (Finset.mem_univ j)); nlinarith
        exact ⟨div_nonneg (sub_nonneg.mpr hlo) (sub_pos.mpr hR_gt).le,
          (div_le_one (sub_pos.mpr hR_gt)).mpr (sub_le_sub_right hhi 1)⟩
      set a := ∑ j : J, pw i₁ j * lam j; set b := ∑ j : J, pw i₂ j * lam j
      have hab_b : ∀ i, 0 ≤ (∑ j, pw i j * lam j) ∧ (∑ j, pw i j * lam j) ≤ 1 := fun i =>
        ⟨Finset.sum_nonneg fun j _ => mul_nonneg (hpw_pos i j).le (hlam_b j).1,
         le_trans (Finset.sum_le_sum fun j _ => mul_le_mul_of_nonneg_left (hlam_b j).2 (hpw_pos i j).le) (by simp [hpw1 i])⟩
      have h1sub : ∀ i, 1 - ∑ j, pw i j * lam j = ∑ j, pw i j * (1 - lam j) := fun i => by
        simp_rw [mul_sub, mul_one, Finset.sum_sub_distrib, hpw1 i]
      have hcross : a * (1 - b) ≤ Real.exp (hodgeOscillation C / ε) * (b * (1 - a)) := by
        rw [h1sub i₁, h1sub i₂, Finset.sum_mul, Finset.sum_mul, Finset.mul_sum]
        refine Finset.sum_le_sum fun j _ => ?_
        rw [Finset.mul_sum, Finset.mul_sum, Finset.mul_sum]
        refine Finset.sum_le_sum fun k _ => ?_
        have hexp_le : Real.exp (-C i₁ j / ε) * Real.exp (-C i₂ k / ε) ≤
            Real.exp (hodgeOscillation C / ε) * (Real.exp (-C i₂ j / ε) * Real.exp (-C i₁ k / ε)) := by
          rw [← Real.exp_add, ← Real.exp_add, ← Real.exp_add]
          apply Real.exp_le_exp.mpr
          have hfc : -C i₁ j + C i₁ k + C i₂ j - C i₂ k ≤ hodgeOscillation C := by
            have := fourCorner_le_hodgeOscillation C i₁ i₂ k j; unfold fourCorner at this; linarith
          have hdiv := div_nonpos_of_nonpos_of_nonneg (sub_nonpos.mpr hfc) hε.le
          have h1 : -C i₁ j / ε + -C i₂ k / ε - (hodgeOscillation C / ε + (-C i₂ j / ε + -C i₁ k / ε)) =
              ((-C i₁ j + C i₁ k + C i₂ j - C i₂ k) - hodgeOscillation C) / ε := by field_simp [hε.ne']; ring
          linarith
        have hct : pw i₁ j * pw i₂ k ≤ Real.exp (hodgeOscillation C / ε) * (pw i₂ j * pw i₁ k) := by
          have hsc := mul_le_mul_of_nonneg_right hexp_le
            (div_nonneg (mul_nonneg (hw j).le (hw k).le) (mul_pos (hKw_pos i₁) (hKw_pos i₂)).le)
          dsimp only [pw]; linarith [show Real.exp (-C i₁ j / ε) * Real.exp (-C i₂ k / ε) *
              (w j * w k / ((∑ r, Real.exp (-C i₁ r / ε) * w r) * (∑ r, Real.exp (-C i₂ r / ε) * w r))) =
              (Real.exp (-C i₁ j / ε) * w j / ∑ r, Real.exp (-C i₁ r / ε) * w r) *
              (Real.exp (-C i₂ k / ε) * w k / ∑ r, Real.exp (-C i₂ r / ε) * w r) by ring,
            show Real.exp (hodgeOscillation C / ε) * (Real.exp (-C i₂ j / ε) * Real.exp (-C i₁ k / ε)) *
              (w j * w k / ((∑ r, Real.exp (-C i₁ r / ε) * w r) * (∑ r, Real.exp (-C i₂ r / ε) * w r))) =
              Real.exp (hodgeOscillation C / ε) *
              ((Real.exp (-C i₂ j / ε) * w j / ∑ r, Real.exp (-C i₂ r / ε) * w r) *
               (Real.exp (-C i₁ k / ε) * w k / ∑ r, Real.exp (-C i₁ r / ε) * w r)) by ring]
        have := mul_le_mul_of_nonneg_right hct (mul_nonneg (hlam_b j).1 (sub_nonneg.mpr (hlam_b k).2))
        linarith
      have hratio : ∀ i, (∑ j : J, Real.exp (-C i j / ε) * v j) / (∑ j : J, Real.exp (-C i j / ε) * w j) =
          m * (1 - (∑ j, pw i j * lam j) + (∑ j, pw i j * lam j) * R) := fun i => by
        rw [← weighted_convex_ratio_eq (hpw1 i), Finset.sum_div]
        refine Finset.sum_congr rfl fun j _ => ?_
        have hvj : v j = m * w j * (1 - lam j + lam j * R) := by
          dsimp only [lam]; field_simp [hm_pos.ne', (hw j).ne', (sub_pos.mpr hR_gt).ne']; ring
        dsimp only [pw]; rw [hvj]; ring
      rw [hratio i₁, hratio i₂]
      have hdaR : 0 < 1 - a + a * R := by nlinarith [(hab_b i₁).1, (hab_b i₁).2]
      have hdbR : 0 < 1 - b + b * R := by nlinarith [(hab_b i₂).1, (hab_b i₂).2]
      rw [Real.log_mul hm_pos.ne' hdaR.ne', Real.log_mul hm_pos.ne' hdbR.ne',
        show Real.log m + Real.log (1 - a + a * R) - (Real.log m + Real.log (1 - b + b * R)) =
          Real.log ((1 - a + a * R) / (1 - b + b * R)) by rw [Real.log_div hdaR.ne' hdbR.ne']; ring,
        show hodgeOscillation C / (4 * ε) = hodgeOscillation C / ε / 4 by ring]
      exact birkhoff_scalar_ratio_contraction (hab_b i₁).1 (hab_b i₁).2 (hab_b i₂).1 (hab_b i₂).2 hΩε_nn hR_ge hcross
  unfold hilbertDist
  have hsup_le : Finset.univ.sup' Finset.univ_nonempty
      (fun i : I => Real.log ((∑ j : J, Real.exp (-C i j / ε) * v j) / (∑ j : J, Real.exp (-C i j / ε) * w j))) ≤
      Finset.univ.inf' Finset.univ_nonempty
        (fun i : I => Real.log ((∑ j : J, Real.exp (-C i j / ε) * v j) / (∑ j : J, Real.exp (-C i j / ε) * w j))) +
      Real.tanh (hodgeOscillation C / (4 * ε)) * Real.log R :=
    (Finset.sup'_le_iff _ _).mpr fun i₁ _ => by
      obtain ⟨i₂, _, hi₂⟩ := Finset.exists_mem_eq_inf' Finset.univ_nonempty
        (fun i : I => Real.log ((∑ j : J, Real.exp (-C i j / ε) * v j) / (∑ j : J, Real.exp (-C i j / ε) * w j)))
      rw [hi₂]; linarith [hpair i₁ i₂]
  linarith

/-- **Scaling-Invariant Sinkhorn–Dobrushin Birkhoff–Hodge Contraction:**
`dobrushinCoeff (rowNormalize (gibbsPlan C ε u v) 1) ≤ Real.tanh (hodgeOscillation C / (4 * ε)) < 1`. -/
theorem sinkformer_dobrushin_le_tanh_hodge (C : I → J → ℝ) {ε : ℝ} (hε : 0 < ε)
    {u : I → ℝ} {v : J → ℝ} (hu : ∀ i, 0 < u i) (hv : ∀ j, 0 < v j) :
    dobrushinCoeff (rowNormalize (gibbsPlan C ε u v) (fun _ => 1)) ≤
        Real.tanh (hodgeOscillation C / (4 * ε)) ∧
      Real.tanh (hodgeOscillation C / (4 * ε)) < 1 := by
  let L : I → J → ℝ := fun i j => -C i j / ε + Real.log (v j)
  have hrow_eq : rowNormalize (gibbsPlan C ε u v) (fun _ => 1) = rowSoftmax L := by
    funext i j; unfold rowNormalize rowSum gibbsPlan rowSoftmax; dsimp only [L]
    simp_rw [Real.exp_add, Real.exp_log (hv _)]
    have hZ : 0 < ∑ k : J, Real.exp (-C i k / ε) * v k :=
      Finset.sum_pos (fun k _ => mul_pos (Real.exp_pos _) (hv k)) Finset.univ_nonempty
    rw [show (∑ k : J, u i * Real.exp (-C i k / ε) * v k) = u i * ∑ k : J, Real.exp (-C i k / ε) * v k by
      rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun k _ => by ring]
    field_simp [(hu i).ne', hZ.ne']
  have hosc_L : hodgeOscillation L = ε⁻¹ * hodgeOscillation C := by
    rw [show L = fun i j => Real.log (gibbsPlan C ε (fun _ => 1) v i j) by
      funext i j; rw [log_gibbsPlan C ε (fun _ => zero_lt_one) hv, Real.log_one, zero_add]; dsimp only [L]; ring]
    exact gibbsPlan_hodgeOscillation_eq C hε (fun _ => zero_lt_one) hv
  rw [hrow_eq]
  have hdob := dobrushin_rowSoftmax_le_tanh_hodge L
  rw [hosc_L, show ε⁻¹ * hodgeOscillation C / 4 = hodgeOscillation C / (4 * ε) by ring] at hdob
  exact ⟨hdob, tanh_lt_one _⟩

end BirkhoffHodgeContraction

/-! ## Section 4: Squared-Hodge Sinkhorn Convergence, Runtime TV Certificates & One-Cycle Criterion -/

section SquaredHodgeSinkhorn

/-- One Sinkhorn row-scaling step `u_i = p_i / ∑_j exp(-C_{ij} / ε) v_j`. -/
def sinkhornRowStep {I J : Type*} [Fintype J]
    (C : I → J → ℝ) (ε : ℝ) (p : I → ℝ) (v : J → ℝ) (i : I) : ℝ :=
  p i / ∑ j : J, Real.exp (-C i j / ε) * v j

/-- One Sinkhorn column-scaling step `v_j = q_j / ∑_i exp(-C_{ij} / ε) u_i`. -/
def sinkhornColStep {I J : Type*} [Fintype I]
    (C : I → J → ℝ) (ε : ℝ) (q : J → ℝ) (u : I → ℝ) (j : J) : ℝ :=
  q j / ∑ i : I, Real.exp (-C i j / ε) * u i

/-- One full alternating Sinkhorn dual cycle. -/
def sinkhornCycle {I J : Type*} [Fintype I] [Fintype J]
    (C : I → J → ℝ) (ε : ℝ) (p : I → ℝ) (q : J → ℝ) (v : J → ℝ) : J → ℝ :=
  sinkhornColStep C ε q (sinkhornRowStep C ε p v)

theorem sinkhornRowStep_pos {I J : Type*} [Fintype J] [Nonempty J]
    (C : I → J → ℝ) (ε : ℝ) {p : I → ℝ} (hp : ∀ i, 0 < p i)
    {v : J → ℝ} (hv : ∀ j, 0 < v j) (i : I) :
    0 < sinkhornRowStep C ε p v i :=
  div_pos (hp i) (Finset.sum_pos (fun j _ => mul_pos (Real.exp_pos _) (hv j)) Finset.univ_nonempty)

theorem sinkhornColStep_pos {I J : Type*} [Fintype I] [Nonempty I]
    (C : I → J → ℝ) (ε : ℝ) {q : J → ℝ} (hq : ∀ j, 0 < q j)
    {u : I → ℝ} (hu : ∀ i, 0 < u i) (j : J) :
    0 < sinkhornColStep C ε q u j :=
  div_pos (hq j) (Finset.sum_pos (fun i _ => mul_pos (Real.exp_pos _) (hu i)) Finset.univ_nonempty)

theorem sinkhornCycle_pos {I J : Type*} [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) (ε : ℝ) {p : I → ℝ} {q : J → ℝ}
    (hp : ∀ i, 0 < p i) (hq : ∀ j, 0 < q j)
    {v : J → ℝ} (hv : ∀ j, 0 < v j) (j : J) :
    0 < sinkhornCycle C ε p q v j :=
  sinkhornColStep_pos C ε hq (sinkhornRowStep_pos C ε hp hv) j

theorem sinkhornCycle_iterate_pos {I J : Type*} [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) (ε : ℝ) {p : I → ℝ} {q : J → ℝ}
    (hp : ∀ i, 0 < p i) (hq : ∀ j, 0 < q j)
    {v : J → ℝ} (hv : ∀ j, 0 < v j) (t : ℕ) :
    ∀ j, 0 < (sinkhornCycle C ε p q)^[t] v j := by
  induction t with
  | zero => exact hv
  | succ n ih => rw [Function.iterate_succ_apply']; exact sinkhornCycle_pos C ε hp hq ih

private lemma sup'_neg_sub_inf'_neg {α : Type*} [Fintype α] [Nonempty α] (f : α → ℝ) :
    Finset.univ.sup' Finset.univ_nonempty (fun a => -f a) -
      Finset.univ.inf' Finset.univ_nonempty (fun a => -f a) =
    Finset.univ.sup' Finset.univ_nonempty f -
      Finset.univ.inf' Finset.univ_nonempty f := by
  have hsup : Finset.univ.sup' Finset.univ_nonempty (fun a => -f a) =
      -Finset.univ.inf' Finset.univ_nonempty f := by
    refine le_antisymm ?_ ?_
    · exact (Finset.sup'_le_iff _ _).mpr fun a _ => neg_le_neg (Finset.inf'_le f (Finset.mem_univ a))
    · obtain ⟨a, _, ha⟩ := Finset.exists_mem_eq_inf' Finset.univ_nonempty f
      rw [ha]; exact Finset.le_sup' (fun x => -f x) (Finset.mem_univ a)
  have hinf : Finset.univ.inf' Finset.univ_nonempty (fun a => -f a) =
      -Finset.univ.sup' Finset.univ_nonempty f := by
    refine le_antisymm ?_ ?_
    · obtain ⟨a, _, ha⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty f
      rw [ha]; exact Finset.inf'_le (fun x => -f x) (Finset.mem_univ a)
    · exact (Finset.le_inf'_iff _ _).mpr fun a _ => neg_le_neg (Finset.le_sup' f (Finset.mem_univ a))
  rw [hsup, hinf]; ring

private lemma tanh_nonneg_of_nonneg {x : ℝ} (hx : 0 ≤ x) : 0 ≤ Real.tanh x := by
  have h0 : Real.tanh 0 = 0 := by simp [Real.tanh_eq_sinh_div_cosh]
  rw [← h0]; exact tanh_mono hx

theorem hilbertDist_symm {K : Type*} [Fintype K] [Nonempty K] (v w : K → ℝ) :
    hilbertDist v w = hilbertDist w v := by
  unfold hilbertDist
  have hneg : (fun j : K => Real.log (v j / w j)) = (fun j : K => -Real.log (w j / v j)) :=
    funext fun j => by rw [← Real.log_inv, inv_div]
  rw [hneg]; exact sup'_neg_sub_inf'_neg (fun j : K => Real.log (w j / v j))

theorem hilbertDist_diag_div_eq {K : Type*} [Fintype K] [Nonempty K]
    {a x y : K → ℝ} (ha : ∀ j, 0 < a j) (hx : ∀ j, 0 < x j) (hy : ∀ j, 0 < y j) :
    hilbertDist (fun j => a j / x j) (fun j => a j / y j) = hilbertDist x y := by
  have hratio : ∀ j : K, (a j / x j) / (a j / y j) = y j / x j := fun j => by
    field_simp [(ha j).ne', (hx j).ne', (hy j).ne']
  unfold hilbertDist; simp_rw [hratio]
  have hneg : (fun j : K => Real.log (y j / x j)) = (fun j : K => -Real.log (x j / y j)) :=
    funext fun j => by rw [← Real.log_inv, inv_div]
  rw [hneg]; exact sup'_neg_sub_inf'_neg (fun j : K => Real.log (x j / y j))

theorem hodgeOscillation_transpose {I J : Type*}
    [Fintype I] [Nonempty I] [Fintype J] [Nonempty J] (C : I → J → ℝ) :
    hodgeOscillation (fun j i => C i j) = hodgeOscillation C := by
  refine le_antisymm ?_ ?_
  · unfold hodgeOscillation
    refine (Finset.sup'_le_iff _ _).mpr fun ⟨⟨j₁, j₂⟩, ⟨i₁, i₂⟩⟩ _ => ?_
    rw [show fourCorner (fun j i => C i j) j₁ j₂ i₁ i₂ = fourCorner C i₁ i₂ j₁ j₂ by unfold fourCorner; ring]
    exact fourCorner_le_hodgeOscillation C i₁ i₂ j₁ j₂
  · unfold hodgeOscillation
    refine (Finset.sup'_le_iff _ _).mpr fun ⟨⟨i₁, i₂⟩, ⟨j₁, j₂⟩⟩ _ => ?_
    rw [show fourCorner C i₁ i₂ j₁ j₂ = fourCorner (fun j i => C i j) j₁ j₂ i₁ i₂ by unfold fourCorner; ring]
    exact fourCorner_le_hodgeOscillation (fun j i => C i j) j₁ j₂ i₁ i₂

theorem tvDist_le_tanh_hilbertDist {K : Type*} [Fintype K] [Nonempty K]
    {p q : K → ℝ} (hp0 : ∀ j, 0 < p j) (hq0 : ∀ j, 0 < q j)
    (hp1 : ∑ j : K, p j = 1) (hq1 : ∑ j : K, q j = 1) :
    tvDist p q ≤ Real.tanh (hilbertDist p q / 4) := by
  refine birkhoff_hopf_tv_le_tanh p q hp0 hq0 hp1 hq1 fun j k => ?_
  have h1 := Finset.le_sup' (f := fun r : K => Real.log (p r / q r)) (Finset.mem_univ j)
  have h2 := Finset.inf'_le (f := fun r : K => Real.log (p r / q r)) (Finset.mem_univ k)
  unfold hilbertDist; linarith

theorem sinkhornRowStep_hilbertDist_eq {I J : Type*}
    [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) (ε : ℝ) {p : I → ℝ} (hp : ∀ i, 0 < p i)
    {v w : J → ℝ} (hv : ∀ j, 0 < v j) (hw : ∀ j, 0 < w j) :
    hilbertDist (sinkhornRowStep C ε p v) (sinkhornRowStep C ε p w) =
      hilbertDist (fun i : I => ∑ j : J, Real.exp (-C i j / ε) * v j)
                  (fun i : I => ∑ j : J, Real.exp (-C i j / ε) * w j) :=
  hilbertDist_diag_div_eq hp
    (fun _ => Finset.sum_pos (fun j _ => mul_pos (Real.exp_pos _) (hv j)) Finset.univ_nonempty)
    (fun _ => Finset.sum_pos (fun j _ => mul_pos (Real.exp_pos _) (hw j)) Finset.univ_nonempty)

theorem sinkhornColStep_hilbertDist_eq {I J : Type*}
    [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) (ε : ℝ) {q : J → ℝ} (hq : ∀ j, 0 < q j)
    {u₁ u₂ : I → ℝ} (hu₁ : ∀ i, 0 < u₁ i) (hu₂ : ∀ i, 0 < u₂ i) :
    hilbertDist (sinkhornColStep C ε q u₁) (sinkhornColStep C ε q u₂) =
      hilbertDist (fun j : J => ∑ i : I, Real.exp (-C i j / ε) * u₁ i)
                  (fun j : J => ∑ i : I, Real.exp (-C i j / ε) * u₂ i) :=
  hilbertDist_diag_div_eq hq
    (fun _ => Finset.sum_pos (fun i _ => mul_pos (Real.exp_pos _) (hu₁ i)) Finset.univ_nonempty)
    (fun _ => Finset.sum_pos (fun i _ => mul_pos (Real.exp_pos _) (hu₂ i)) Finset.univ_nonempty)

theorem sinkhornRowStep_hilbert_contraction {I J : Type*}
    [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) {ε : ℝ} (hε : 0 < ε) {p : I → ℝ} (hp : ∀ i, 0 < p i)
    {v w : J → ℝ} (hv : ∀ j, 0 < v j) (hw : ∀ j, 0 < w j) :
    hilbertDist (sinkhornRowStep C ε p v) (sinkhornRowStep C ε p w) ≤
      Real.tanh (hodgeOscillation C / (4 * ε)) * hilbertDist v w := by
  rw [sinkhornRowStep_hilbertDist_eq C ε hp hv hw]
  exact sinkhorn_kernel_hilbert_contraction C hε hv hw

theorem sinkhornColStep_hilbert_contraction {I J : Type*}
    [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) {ε : ℝ} (hε : 0 < ε) {q : J → ℝ} (hq : ∀ j, 0 < q j)
    {u₁ u₂ : I → ℝ} (hu₁ : ∀ i, 0 < u₁ i) (hu₂ : ∀ i, 0 < u₂ i) :
    hilbertDist (sinkhornColStep C ε q u₁) (sinkhornColStep C ε q u₂) ≤
      Real.tanh (hodgeOscillation C / (4 * ε)) * hilbertDist u₁ u₂ := by
  rw [sinkhornColStep_hilbertDist_eq C ε hq hu₁ hu₂]
  have hct := sinkhorn_kernel_hilbert_contraction (fun j i => C i j) hε hu₁ hu₂
  rwa [hodgeOscillation_transpose C] at hct

theorem sinkhornCycle_one_step_contraction {I J : Type*}
    [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) {ε : ℝ} (hε : 0 < ε) {p : I → ℝ} {q : J → ℝ}
    (hp : ∀ i, 0 < p i) (hq : ∀ j, 0 < q j)
    {v w : J → ℝ} (hv : ∀ j, 0 < v j) (hw : ∀ j, 0 < w j) :
    hilbertDist (sinkhornCycle C ε p q v) (sinkhornCycle C ε p q w) ≤
      (Real.tanh (hodgeOscillation C / (4 * ε))) ^ 2 * hilbertDist v w := by
  set κ := Real.tanh (hodgeOscillation C / (4 * ε))
  have hκ_nn : 0 ≤ κ := tanh_nonneg_of_nonneg (div_nonneg (hodgeOscillation_nonneg C) (by linarith))
  have hcol := sinkhornColStep_hilbert_contraction C hε hq
    (sinkhornRowStep_pos C ε hp hv) (sinkhornRowStep_pos C ε hp hw)
  have hrow := sinkhornRowStep_hilbert_contraction C hε hp hv hw
  calc hilbertDist (sinkhornCycle C ε p q v) (sinkhornCycle C ε p q w)
      ≤ κ * hilbertDist (sinkhornRowStep C ε p v) (sinkhornRowStep C ε p w) := hcol
    _ ≤ κ * (κ * hilbertDist v w) := mul_le_mul_of_nonneg_left hrow hκ_nn
    _ = κ ^ 2 * hilbertDist v w := by ring

/-- **Squared-Hodge Geometric Cycle Contraction:**
`t` alternating Sinkhorn cycles contract Hilbert projective distance by `tanh(Ω(C) / (4ε))^(2t)`. -/
theorem sinkhornCycle_squared_hodge_contraction {I J : Type*}
    [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) {ε : ℝ} (hε : 0 < ε) {p : I → ℝ} {q : J → ℝ}
    (hp : ∀ i, 0 < p i) (hq : ∀ j, 0 < q j)
    {v w : J → ℝ} (hv : ∀ j, 0 < v j) (hw : ∀ j, 0 < w j) (t : ℕ) :
    hilbertDist ((sinkhornCycle C ε p q)^[t] v) ((sinkhornCycle C ε p q)^[t] w) ≤
      (Real.tanh (hodgeOscillation C / (4 * ε))) ^ (2 * t) * hilbertDist v w := by
  set κ := Real.tanh (hodgeOscillation C / (4 * ε))
  have hκ_nn : 0 ≤ κ := tanh_nonneg_of_nonneg (div_nonneg (hodgeOscillation_nonneg C) (by linarith))
  induction t with
  | zero => simp
  | succ n ih =>
      rw [Function.iterate_succ_apply', Function.iterate_succ_apply']
      have hvn := sinkhornCycle_iterate_pos C ε hp hq hv n
      have hwn := sinkhornCycle_iterate_pos C ε hp hq hw n
      have hstep := sinkhornCycle_one_step_contraction C hε hp hq hvn hwn
      calc hilbertDist (sinkhornCycle C ε p q ((sinkhornCycle C ε p q)^[n] v))
                       (sinkhornCycle C ε p q ((sinkhornCycle C ε p q)^[n] w))
          ≤ κ ^ 2 * hilbertDist ((sinkhornCycle C ε p q)^[n] v) ((sinkhornCycle C ε p q)^[n] w) := hstep
        _ ≤ κ ^ 2 * (κ ^ (2 * n) * hilbertDist v w) := mul_le_mul_of_nonneg_left ih (sq_nonneg κ)
        _ = κ ^ (2 * (n + 1)) * hilbertDist v w := by rw [show 2 * (n + 1) = 2 + 2 * n by omega, pow_add]; ring

theorem rowSum_gibbsPlan_sinkhornRowStep {I J : Type*} [Fintype J] [Nonempty J]
    (C : I → J → ℝ) (ε : ℝ) (p : I → ℝ) {v : J → ℝ} (hv : ∀ j, 0 < v j) (i : I) :
    rowSum (gibbsPlan C ε (sinkhornRowStep C ε p v) v) i = p i := by
  unfold rowSum gibbsPlan sinkhornRowStep
  have hZ : 0 < ∑ j : J, Real.exp (-C i j / ε) * v j :=
    Finset.sum_pos (fun j _ => mul_pos (Real.exp_pos _) (hv j)) Finset.univ_nonempty
  have hfac : ∑ j : J, (p i / ∑ k : J, Real.exp (-C i k / ε) * v k) * Real.exp (-C i j / ε) * v j =
      (p i / ∑ k : J, Real.exp (-C i k / ε) * v k) * ∑ j : J, Real.exp (-C i j / ε) * v j := by
    rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun j _ => by ring
  rw [hfac, div_mul_cancel₀ _ hZ.ne']

theorem colSum_gibbsPlan_sinkhornColStep {I J : Type*} [Fintype I] [Nonempty I]
    (C : I → J → ℝ) (ε : ℝ) (q : J → ℝ) {u : I → ℝ} (hu : ∀ i, 0 < u i) (j : J) :
    colSum (gibbsPlan C ε u (sinkhornColStep C ε q u)) j = q j := by
  unfold colSum gibbsPlan sinkhornColStep
  have hZ : 0 < ∑ i : I, Real.exp (-C i j / ε) * u i :=
    Finset.sum_pos (fun i _ => mul_pos (Real.exp_pos _) (hu i)) Finset.univ_nonempty
  have hfac : ∑ i : I, u i * Real.exp (-C i j / ε) * (q j / ∑ k : I, Real.exp (-C k j / ε) * u k) =
      (q j / ∑ k : I, Real.exp (-C k j / ε) * u k) * ∑ i : I, Real.exp (-C i j / ε) * u i := by
    rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun i _ => by ring
  rw [hfac, div_mul_cancel₀ _ hZ.ne']

/-- **Runtime A-Posteriori Column-Marginal Hilbert Identity.** -/
theorem sinkhorn_aposteriori_marginal_hilbertDist_eq {I J : Type*}
    [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) (ε : ℝ) {p : I → ℝ} {q : J → ℝ}
    (hp : ∀ i, 0 < p i) (hq : ∀ j, 0 < q j)
    {v : J → ℝ} (hv : ∀ j, 0 < v j) :
    let u₁ := sinkhornRowStep C ε p v
    let v₁ := sinkhornColStep C ε q u₁
    hilbertDist (colSum (gibbsPlan C ε u₁ v)) q = hilbertDist v v₁ := by
  intro u₁ v₁
  have hu₁ : ∀ i, 0 < u₁ i := sinkhornRowStep_pos C ε hp hv
  have hratio : ∀ j : J, colSum (gibbsPlan C ε u₁ v) j / q j = v j / v₁ j := fun j => by
    have hZ : 0 < ∑ i : I, Real.exp (-C i j / ε) * u₁ i :=
      Finset.sum_pos (fun i _ => mul_pos (Real.exp_pos _) (hu₁ i)) Finset.univ_nonempty
    have hcol : colSum (gibbsPlan C ε u₁ v) j = v j * ∑ i : I, Real.exp (-C i j / ε) * u₁ i := by
      unfold colSum gibbsPlan; rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun i _ => by ring
    rw [hcol]; dsimp only [v₁, sinkhornColStep]; field_simp [(hq j).ne', hZ.ne']
  unfold hilbertDist; simp_rw [hratio]

/-- **Runtime A-Posteriori Column-Marginal TV Certificate.** -/
theorem sinkhorn_aposteriori_marginal_tv_bound {I J : Type*}
    [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) (ε : ℝ) {p : I → ℝ} {q : J → ℝ}
    (hp : ∀ i, 0 < p i) (hq : ∀ j, 0 < q j) (hp1 : ∑ i, p i = 1) (hq1 : ∑ j, q j = 1)
    {v : J → ℝ} (hv : ∀ j, 0 < v j) :
    let u₁ := sinkhornRowStep C ε p v
    let v₁ := sinkhornColStep C ε q u₁
    tvDist (colSum (gibbsPlan C ε u₁ v)) q ≤ Real.tanh (hilbertDist v v₁ / 4) := by
  intro u₁ v₁
  have hu₁ : ∀ i, 0 < u₁ i := sinkhornRowStep_pos C ε hp hv
  have hcol_pos : ∀ j, 0 < colSum (gibbsPlan C ε u₁ v) j := colSum_pos_of_pos (gibbsPlan_pos C ε hu₁ hv)
  have hcol_sum : ∑ j : J, colSum (gibbsPlan C ε u₁ v) j = 1 := by
    unfold colSum; rw [Finset.sum_comm]; change ∑ i : I, rowSum (gibbsPlan C ε u₁ v) i = 1
    dsimp only [u₁]; simp_rw [rowSum_gibbsPlan_sinkhornRowStep C ε p hv]; exact hp1
  rw [← sinkhorn_aposteriori_marginal_hilbertDist_eq C ε hp hq hv]
  exact tvDist_le_tanh_hilbertDist hcol_pos hq hcol_sum hq1

/-- **Runtime A-Posteriori Row-Marginal Hilbert Identity (cycle dual).** -/
theorem sinkhorn_aposteriori_row_marginal_hilbertDist_eq {I J : Type*}
    [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) (ε : ℝ) {p : I → ℝ} {q : J → ℝ}
    (hp : ∀ i, 0 < p i) (hq : ∀ j, 0 < q j)
    {v : J → ℝ} (hv : ∀ j, 0 < v j) :
    let u₁ := sinkhornRowStep C ε p v
    let v₁ := sinkhornColStep C ε q u₁
    let u₂ := sinkhornRowStep C ε p v₁
    hilbertDist (rowSum (gibbsPlan C ε u₁ v₁)) p = hilbertDist u₁ u₂ := by
  intro u₁ v₁ u₂
  have hv₁ : ∀ j, 0 < v₁ j := sinkhornColStep_pos C ε hq (sinkhornRowStep_pos C ε hp hv)
  have hratio : ∀ i : I, rowSum (gibbsPlan C ε u₁ v₁) i / p i = u₁ i / u₂ i := fun i => by
    have hZ : 0 < ∑ j : J, Real.exp (-C i j / ε) * v₁ j :=
      Finset.sum_pos (fun j _ => mul_pos (Real.exp_pos _) (hv₁ j)) Finset.univ_nonempty
    have hrow : rowSum (gibbsPlan C ε u₁ v₁) i = u₁ i * ∑ j : J, Real.exp (-C i j / ε) * v₁ j := by
      unfold rowSum gibbsPlan; rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun j _ => by ring
    rw [hrow]; dsimp only [u₂, sinkhornRowStep]; field_simp [(hp i).ne', hZ.ne']
  unfold hilbertDist; simp_rw [hratio]

/-- **Runtime A-Posteriori Row-Marginal TV Certificate (cycle dual).** -/
theorem sinkhorn_aposteriori_row_marginal_tv_bound {I J : Type*}
    [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) (ε : ℝ) {p : I → ℝ} {q : J → ℝ}
    (hp : ∀ i, 0 < p i) (hq : ∀ j, 0 < q j) (hp1 : ∑ i, p i = 1) (hq1 : ∑ j, q j = 1)
    {v : J → ℝ} (hv : ∀ j, 0 < v j) :
    let u₁ := sinkhornRowStep C ε p v
    let v₁ := sinkhornColStep C ε q u₁
    let u₂ := sinkhornRowStep C ε p v₁
    tvDist (rowSum (gibbsPlan C ε u₁ v₁)) p ≤ Real.tanh (hilbertDist u₁ u₂ / 4) := by
  intro u₁ v₁ u₂
  have hu₁ : ∀ i, 0 < u₁ i := sinkhornRowStep_pos C ε hp hv
  have hv₁ : ∀ j, 0 < v₁ j := sinkhornColStep_pos C ε hq hu₁
  have hrow_pos : ∀ i, 0 < rowSum (gibbsPlan C ε u₁ v₁) i := rowSum_pos_of_pos (gibbsPlan_pos C ε hu₁ hv₁)
  have hrow_sum : ∑ i : I, rowSum (gibbsPlan C ε u₁ v₁) i = 1 := by
    unfold rowSum; rw [Finset.sum_comm]; change ∑ j : J, colSum (gibbsPlan C ε u₁ v₁) j = 1
    dsimp only [v₁]; simp_rw [colSum_gibbsPlan_sinkhornColStep C ε q hu₁]; exact hq1
  rw [← sinkhorn_aposteriori_row_marginal_hilbertDist_eq C ε hp hq hv]
  exact tvDist_le_tanh_hilbertDist hrow_pos hp hrow_sum hp1

/-- **Exact Additive Decomposition of Gibbs-Plan Hilbert Distance.** -/
theorem gibbsPlan_hilbertDist_eq {I J : Type*}
    [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) (ε : ℝ)
    {u₁ u₂ : I → ℝ} {v₁ v₂ : J → ℝ}
    (hu₁ : ∀ i, 0 < u₁ i) (hu₂ : ∀ i, 0 < u₂ i)
    (hv₁ : ∀ j, 0 < v₁ j) (hv₂ : ∀ j, 0 < v₂ j) :
    hilbertDist (Function.uncurry (gibbsPlan C ε u₁ v₁))
                (Function.uncurry (gibbsPlan C ε u₂ v₂)) =
      hilbertDist u₁ u₂ + hilbertDist v₁ v₂ := by
  let f : I → ℝ := fun i => Real.log (u₁ i / u₂ i)
  let g : J → ℝ := fun j => Real.log (v₁ j / v₂ j)
  have hlog : ∀ ij : I × J,
      Real.log (Function.uncurry (gibbsPlan C ε u₁ v₁) ij /
                Function.uncurry (gibbsPlan C ε u₂ v₂) ij) = f ij.1 + g ij.2 := fun ⟨i, j⟩ => by
    dsimp only [Function.uncurry, gibbsPlan, f, g]
    have hdiv : (u₁ i * Real.exp (-C i j / ε) * v₁ j) /
        (u₂ i * Real.exp (-C i j / ε) * v₂ j) = (u₁ i / u₂ i) * (v₁ j / v₂ j) := by
      field_simp [(hu₂ i).ne', (hv₂ j).ne', (Real.exp_pos (-C i j / ε)).ne']
    rw [hdiv, Real.log_mul (div_pos (hu₁ i) (hu₂ i)).ne' (div_pos (hv₁ j) (hv₂ j)).ne']
  have hsup : Finset.univ.sup' Finset.univ_nonempty (fun ij : I × J => f ij.1 + g ij.2) =
      Finset.univ.sup' Finset.univ_nonempty f + Finset.univ.sup' Finset.univ_nonempty g := by
    refine le_antisymm ?_ ?_
    · exact (Finset.sup'_le_iff _ _).mpr fun ⟨i, j⟩ _ =>
        add_le_add (Finset.le_sup' f (Finset.mem_univ i)) (Finset.le_sup' g (Finset.mem_univ j))
    · obtain ⟨i_m, _, hi_m⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty f
      obtain ⟨j_m, _, hj_m⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty g
      rw [hi_m, hj_m]
      exact Finset.le_sup' (fun ij : I × J => f ij.1 + g ij.2) (Finset.mem_univ (i_m, j_m))
  have hinf : Finset.univ.inf' Finset.univ_nonempty (fun ij : I × J => f ij.1 + g ij.2) =
      Finset.univ.inf' Finset.univ_nonempty f + Finset.univ.inf' Finset.univ_nonempty g := by
    refine le_antisymm ?_ ?_
    · obtain ⟨i_m, _, hi_m⟩ := Finset.exists_mem_eq_inf' Finset.univ_nonempty f
      obtain ⟨j_m, _, hj_m⟩ := Finset.exists_mem_eq_inf' Finset.univ_nonempty g
      rw [hi_m, hj_m]
      exact Finset.inf'_le (fun ij : I × J => f ij.1 + g ij.2) (Finset.mem_univ (i_m, j_m))
    · exact (Finset.le_inf'_iff _ _).mpr fun ⟨i, j⟩ _ =>
        add_le_add (Finset.inf'_le f (Finset.mem_univ i)) (Finset.inf'_le g (Finset.mem_univ j))
  unfold hilbertDist; simp_rw [hlog]; rw [hsup, hinf]; dsimp only [f, g]; ring

theorem sinkhornRowStep_fixed_of_isCoupling {I J : Type*} [Fintype I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) (ε : ℝ) {p : I → ℝ} {q : J → ℝ}
    {u_star : I → ℝ} {v_star : J → ℝ} (hv_s : ∀ j, 0 < v_star j)
    (hπs : IsCoupling p q (gibbsPlan C ε u_star v_star)) :
    sinkhornRowStep C ε p v_star = u_star := by
  funext i; unfold sinkhornRowStep
  have hZ : 0 < ∑ j : J, Real.exp (-C i j / ε) * v_star j :=
    Finset.sum_pos (fun j _ => mul_pos (Real.exp_pos _) (hv_s j)) Finset.univ_nonempty
  have hrow : p i = u_star i * ∑ j : J, Real.exp (-C i j / ε) * v_star j := by
    rw [← hπs.2.1 i, Finset.mul_sum]; unfold gibbsPlan; exact Finset.sum_congr rfl fun j _ => by ring
  rw [hrow, mul_div_cancel_right₀ _ hZ.ne']

theorem sinkhornColStep_fixed_of_isCoupling {I J : Type*} [Fintype I] [Nonempty I] [Fintype J]
    (C : I → J → ℝ) (ε : ℝ) {p : I → ℝ} {q : J → ℝ}
    {u_star : I → ℝ} {v_star : J → ℝ} (hu_s : ∀ i, 0 < u_star i)
    (hπs : IsCoupling p q (gibbsPlan C ε u_star v_star)) :
    sinkhornColStep C ε q u_star = v_star := by
  funext j; unfold sinkhornColStep
  have hZ : 0 < ∑ i : I, Real.exp (-C i j / ε) * u_star i :=
    Finset.sum_pos (fun i _ => mul_pos (Real.exp_pos _) (hu_s i)) Finset.univ_nonempty
  have hcol : q j = v_star j * ∑ i : I, Real.exp (-C i j / ε) * u_star i := by
    rw [← hπs.2.2 j, Finset.mul_sum]; unfold gibbsPlan; exact Finset.sum_congr rfl fun i _ => by ring
  rw [hcol, mul_div_cancel_right₀ _ hZ.ne']

theorem sinkhornCycle_fixed_of_isCoupling {I J : Type*}
    [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) (ε : ℝ) {p : I → ℝ} {q : J → ℝ}
    {u_star : I → ℝ} {v_star : J → ℝ}
    (hu_s : ∀ i, 0 < u_star i) (hv_s : ∀ j, 0 < v_star j)
    (hπs : IsCoupling p q (gibbsPlan C ε u_star v_star)) :
    sinkhornCycle C ε p q v_star = v_star := by
  unfold sinkhornCycle
  rw [sinkhornRowStep_fixed_of_isCoupling C ε hv_s hπs,
      sinkhornColStep_fixed_of_isCoupling C ε hu_s hπs]

theorem sinkhornCycle_iterate_fixed_of_isCoupling {I J : Type*}
    [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) (ε : ℝ) {p : I → ℝ} {q : J → ℝ}
    {u_star : I → ℝ} {v_star : J → ℝ}
    (hu_s : ∀ i, 0 < u_star i) (hv_s : ∀ j, 0 < v_star j)
    (hπs : IsCoupling p q (gibbsPlan C ε u_star v_star)) (t : ℕ) :
    (sinkhornCycle C ε p q)^[t] v_star = v_star := by
  induction t with
  | zero => rfl
  | succ n ih => rw [Function.iterate_succ_apply', ih]; exact sinkhornCycle_fixed_of_isCoupling C ε hu_s hv_s hπs

/-- **Primal Coupling TV Geometric Convergence Rate.** -/
theorem sinkhorn_primal_coupling_tv_geometric_rate {I J : Type*}
    [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) {ε : ℝ} (hε : 0 < ε) {p : I → ℝ} {q : J → ℝ}
    (hp : ∀ i, 0 < p i) (hq : ∀ j, 0 < q j) (_hp1 : ∑ i, p i = 1) (hq1 : ∑ j, q j = 1)
    {u_star : I → ℝ} {v_star : J → ℝ} (hu_s : ∀ i, 0 < u_star i) (hv_s : ∀ j, 0 < v_star j)
    (hπs : IsCoupling p q (gibbsPlan C ε u_star v_star))
    {v₀ : J → ℝ} (hv₀ : ∀ j, 0 < v₀ j) (t : ℕ) :
    let κ := Real.tanh (hodgeOscillation C / (4 * ε))
    let v_t := (sinkhornCycle C ε p q)^[t] v₀
    let u_next := sinkhornRowStep C ε p v_t
    let v_next := sinkhornColStep C ε q u_next
    tvDist (Function.uncurry (gibbsPlan C ε u_next v_next))
           (Function.uncurry (gibbsPlan C ε u_star v_star)) ≤
      Real.tanh (κ * (1 + κ) * κ ^ (2 * t) * hilbertDist v₀ v_star / 4) := by
  intro κ v_t u_next v_next
  have hκ_nn : 0 ≤ κ := tanh_nonneg_of_nonneg (div_nonneg (hodgeOscillation_nonneg C) (by linarith))
  have hvt_pos : ∀ j, 0 < v_t j := sinkhornCycle_iterate_pos C ε hp hq hv₀ t
  have hun_pos : ∀ i, 0 < u_next i := sinkhornRowStep_pos C ε hp hvt_pos
  have hvn_pos : ∀ j, 0 < v_next j := sinkhornColStep_pos C ε hq hun_pos
  have hπn_pos : ∀ ij : I × J, 0 < Function.uncurry (gibbsPlan C ε u_next v_next) ij :=
    fun ⟨i, j⟩ => gibbsPlan_pos C ε hun_pos hvn_pos i j
  have hπs_pos : ∀ ij : I × J, 0 < Function.uncurry (gibbsPlan C ε u_star v_star) ij :=
    fun ⟨i, j⟩ => gibbsPlan_pos C ε hu_s hv_s i j
  have hπn_sum : ∑ ij : I × J, Function.uncurry (gibbsPlan C ε u_next v_next) ij = 1 := by
    rw [Fintype.sum_prod_type, Finset.sum_comm]; change ∑ j : J, colSum (gibbsPlan C ε u_next v_next) j = 1
    dsimp only [v_next]; simp_rw [colSum_gibbsPlan_sinkhornColStep C ε q hun_pos]; exact hq1
  have hπs_sum : ∑ ij : I × J, Function.uncurry (gibbsPlan C ε u_star v_star) ij = 1 := by
    rw [Fintype.sum_prod_type, Finset.sum_comm]; change ∑ j : J, ∑ i : I, gibbsPlan C ε u_star v_star i j = 1
    simp_rw [hπs.2.2]; exact hq1
  have htv_le : tvDist (Function.uncurry (gibbsPlan C ε u_next v_next))
      (Function.uncurry (gibbsPlan C ε u_star v_star)) ≤
      Real.tanh ((hilbertDist u_next u_star + hilbertDist v_next v_star) / 4) := by
    rw [← gibbsPlan_hilbertDist_eq C ε hun_pos hu_s hvn_pos hv_s]
    exact tvDist_le_tanh_hilbertDist hπn_pos hπs_pos hπn_sum hπs_sum
  have hvt_dist : hilbertDist v_t v_star ≤ κ ^ (2 * t) * hilbertDist v₀ v_star := by
    have hcyc := sinkhornCycle_squared_hodge_contraction C hε hp hq hv₀ hv_s t
    rwa [sinkhornCycle_iterate_fixed_of_isCoupling C ε hu_s hv_s hπs t] at hcyc
  have hun_dist : hilbertDist u_next u_star ≤ κ * (κ ^ (2 * t) * hilbertDist v₀ v_star) := by
    have hrow := sinkhornRowStep_hilbert_contraction C hε hp hvt_pos hv_s
    rw [sinkhornRowStep_fixed_of_isCoupling C ε hv_s hπs] at hrow
    exact le_trans hrow (mul_le_mul_of_nonneg_left hvt_dist hκ_nn)
  have hvn_dist : hilbertDist v_next v_star ≤ κ * (κ * (κ ^ (2 * t) * hilbertDist v₀ v_star)) := by
    have hcol := sinkhornColStep_hilbert_contraction C hε hq hun_pos hu_s
    rw [sinkhornColStep_fixed_of_isCoupling C ε hu_s hπs] at hcol
    exact le_trans hcol (mul_le_mul_of_nonneg_left hun_dist hκ_nn)
  have hsum_le : hilbertDist u_next u_star + hilbertDist v_next v_star ≤
      κ * (1 + κ) * κ ^ (2 * t) * hilbertDist v₀ v_star := by linarith
  exact le_trans htv_le (tanh_mono (div_le_div_of_nonneg_right hsum_le (by norm_num)))

theorem sinkhorn_one_cycle_exact_of_hodgeOscillation_zero {I J : Type*}
    [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) {ε : ℝ} (_hε : 0 < ε) (hΩ : hodgeOscillation C = 0)
    (p : I → ℝ) (q : J → ℝ) (v₀ : J → ℝ)
    (hp : ∀ i, 0 < p i) (hq : ∀ j, 0 < q j) (hp1 : ∑ i, p i = 1) (hq1 : ∑ j, q j = 1)
    (hv₀ : ∀ j, 0 < v₀ j) :
    let u₁ := sinkhornRowStep C ε p v₀
    let v₁ := sinkhornColStep C ε q u₁
    IsCoupling p q (gibbsPlan C ε u₁ v₁) := by
  intro u₁ v₁; obtain ⟨i₀⟩ := ‹Nonempty I›; obtain ⟨j₀⟩ := ‹Nonempty J›
  have hfc0 : ∀ i j, C i j = C i j₀ + C i₀ j - C i₀ j₀ := fun i j => by
    have h0 := (hodgeOscillation_eq_zero_iff C).1.mp hΩ i i₀ j j₀; unfold fourCorner at h0; linarith
  let a : I → ℝ := fun i => Real.exp (-C i j₀ / ε)
  let b : J → ℝ := fun j => Real.exp (-(C i₀ j - C i₀ j₀) / ε)
  have ha_pos : ∀ i, 0 < a i := fun _ => Real.exp_pos _
  have hb_pos : ∀ j, 0 < b j := fun _ => Real.exp_pos _
  have hK_fac : ∀ i j, Real.exp (-C i j / ε) = a i * b j := fun i j => by
    dsimp only [a, b]; rw [← Real.exp_add, hfc0 i j]; congr 1; ring
  set S_v := ∑ j : J, b j * v₀ j
  have hSv_pos : 0 < S_v := Finset.sum_pos (fun j _ => mul_pos (hb_pos j) (hv₀ j)) Finset.univ_nonempty
  have hu₁_eq : ∀ i, u₁ i = p i / (a i * S_v) := fun i => by
    dsimp only [u₁, sinkhornRowStep]
    rw [show (∑ j : J, Real.exp (-C i j / ε) * v₀ j) = a i * S_v by
      simp_rw [hK_fac, mul_assoc, ← Finset.mul_sum]; rfl]
  have hv₁_eq : ∀ j, v₁ j = q j * S_v / b j := fun j => by
    dsimp only [v₁, sinkhornColStep]
    have hsum : ∑ i : I, Real.exp (-C i j / ε) * u₁ i = b j / S_v := by
      have hterm : ∀ i : I, Real.exp (-C i j / ε) * u₁ i = p i * (b j / S_v) := fun i => by
        rw [hK_fac, hu₁_eq i]; field_simp [(ha_pos i).ne', hSv_pos.ne']
      simp_rw [hterm, ← Finset.sum_mul, hp1, one_mul]
    rw [hsum]; field_simp [(hb_pos j).ne', hSv_pos.ne']
  have hplan_eq : ∀ i j, gibbsPlan C ε u₁ v₁ i j = p i * q j := fun i j => by
    unfold gibbsPlan; rw [hK_fac, hu₁_eq i, hv₁_eq j]; field_simp [(ha_pos i).ne', (hb_pos j).ne', hSv_pos.ne']
  refine ⟨fun i j => by rw [hplan_eq]; exact mul_nonneg (hp i).le (hq j).le,
    fun i => by simp_rw [hplan_eq, ← Finset.mul_sum, hq1, mul_one],
    fun j => by simp_rw [hplan_eq, ← Finset.sum_mul, hp1, one_mul]⟩

theorem hodgeOscillation_zero_of_sinkhorn_one_cycle_exact {I J : Type*}
    [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) {ε : ℝ} (hε : 0 < ε)
    (hone : ∀ (p : I → ℝ) (q : J → ℝ) (v₀ : J → ℝ),
      (∀ i, 0 < p i) → (∀ j, 0 < q j) → ∑ i, p i = 1 → ∑ j, q j = 1 → (∀ j, 0 < v₀ j) →
      let u₁ := sinkhornRowStep C ε p v₀
      let v₁ := sinkhornColStep C ε q u₁
      IsCoupling p q (gibbsPlan C ε u₁ v₁)) :
    hodgeOscillation C = 0 := by
  classical
  let p : I → ℝ := fun _ => (Fintype.card I : ℝ)⁻¹
  let q : J → ℝ := fun _ => (Fintype.card J : ℝ)⁻¹
  have hcardI : (0 : ℝ) < (Fintype.card I : ℝ) := Nat.cast_pos.mpr Fintype.card_pos
  have hcardJ : (0 : ℝ) < (Fintype.card J : ℝ) := Nat.cast_pos.mpr Fintype.card_pos
  have hp : ∀ i, 0 < p i := fun _ => inv_pos.mpr hcardI
  have hq : ∀ j, 0 < q j := fun _ => inv_pos.mpr hcardJ
  have hp1 : ∑ i : I, p i = 1 := by simp [p, Finset.sum_const, nsmul_eq_mul]
  have hq1 : ∑ j : J, q j = 1 := by simp [q, Finset.sum_const, nsmul_eq_mul]
  let v₀ : J → ℝ := fun _ => 1
  have hv₀ : ∀ j, 0 < v₀ j := fun _ => zero_lt_one
  let u₁ := sinkhornRowStep C ε p v₀
  let v₁ := sinkhornColStep C ε q u₁
  have hu₁ : ∀ i, 0 < u₁ i := sinkhornRowStep_pos C ε hp hv₀
  have hv₁ : ∀ j, 0 < v₁ j := sinkhornColStep_pos C ε hq hu₁
  have hπ₁ : IsCoupling p q (gibbsPlan C ε u₁ v₁) := hone p q v₀ hp hq hp1 hq1 hv₀
  have hrows : HasIdenticalRows (rowSoftmax (fun i j => -C i j / ε)) := by
    intro i₁ i₂ j_star
    let w₀ : J → ℝ := fun j => if j = j_star then 2 else 1
    have hw₀ : ∀ j, 0 < w₀ j := fun j => by dsimp only [w₀]; split_ifs <;> norm_num
    let u₁' := sinkhornRowStep C ε p w₀
    let v₁' := sinkhornColStep C ε q u₁'
    have hu₁' : ∀ i, 0 < u₁' i := sinkhornRowStep_pos C ε hp hw₀
    have hv₁' : ∀ j, 0 < v₁' j := sinkhornColStep_pos C ε hq hu₁'
    have hπ₁' : IsCoupling p q (gibbsPlan C ε u₁' v₁') := hone p q w₀ hp hq hp1 hq1 hw₀
    have hle1 := (entropicOT_gibbs_unique_min C hε hu₁ hv₁ hp1 hπ₁' hπ₁).1
    have hle2 := (entropicOT_gibbs_unique_min C hε hu₁' hv₁' hp1 hπ₁ hπ₁').1
    have hplan_eq : gibbsPlan C ε u₁' v₁' = gibbsPlan C ε u₁ v₁ :=
      (entropicOT_gibbs_unique_min C hε hu₁ hv₁ hp1 hπ₁' hπ₁).2.mp (le_antisymm hle2 hle1)
    have hrat_eq : ∀ i, u₁ i / u₁' i = v₁' j_star / v₁ j_star := fun i => by
      have hentry := congrFun (congrFun hplan_eq i) j_star; unfold gibbsPlan at hentry
      have huv : u₁' i * v₁' j_star = u₁ i * v₁ j_star :=
        mul_right_cancel₀ (Real.exp_pos _).ne' (by linarith)
      rw [div_eq_div_iff (hu₁' i).ne' (hv₁ j_star).ne']; linarith
    have hstep_ratio : ∀ i, u₁ i / u₁' i =
        1 + Real.exp (-C i j_star / ε) / ∑ j : J, Real.exp (-C i j / ε) := fun i => by
      have hZ : 0 < ∑ j : J, Real.exp (-C i j / ε) := Finset.sum_pos (fun j _ => Real.exp_pos _) Finset.univ_nonempty
      have hsum_v : ∑ j : J, Real.exp (-C i j / ε) * v₀ j = ∑ j : J, Real.exp (-C i j / ε) := by simp [v₀]
      have hsum_w : ∑ j : J, Real.exp (-C i j / ε) * w₀ j =
          (∑ j : J, Real.exp (-C i j / ε)) + Real.exp (-C i j_star / ε) := by
        have hterm : ∀ j : J, Real.exp (-C i j / ε) * w₀ j =
            Real.exp (-C i j / ε) + if j = j_star then Real.exp (-C i j / ε) else 0 := fun j => by
          dsimp only [w₀]; split_ifs <;> ring
        simp_rw [hterm]; rw [Finset.sum_add_distrib, Finset.sum_ite_eq']; simp
      dsimp only [u₁, u₁', sinkhornRowStep]; rw [hsum_v, hsum_w]
      have hZw : 0 < (∑ j : J, Real.exp (-C i j / ε)) + Real.exp (-C i j_star / ε) := add_pos hZ (Real.exp_pos _)
      field_simp [(hp i).ne', hZ.ne', hZw.ne']
    have h12 : u₁ i₁ / u₁' i₁ = u₁ i₂ / u₁' i₂ := (hrat_eq i₁).trans (hrat_eq i₂).symm
    rw [hstep_ratio i₁, hstep_ratio i₂] at h12; unfold rowSoftmax; linarith
  have hosc_neg : hodgeOscillation (fun i j => -C i j / ε) = 0 :=
    (hodgeOscillation_eq_zero_iff (fun i j => -C i j / ε)).2.mpr hrows
  refine (hodgeOscillation_eq_zero_iff C).1.mpr fun i₁ i₂ j₁ j₂ => ?_
  have hfc_neg := (hodgeOscillation_eq_zero_iff (fun i j => -C i j / ε)).1.mp hosc_neg i₁ i₂ j₁ j₂
  have hfac : fourCorner (fun i j => -C i j / ε) i₁ i₂ j₁ j₂ = (-ε⁻¹) * fourCorner C i₁ i₂ j₁ j₂ := by
    unfold fourCorner; field_simp [hε.ne']; ring
  rw [hfac] at hfc_neg
  exact (mul_eq_zero.mp hfc_neg).resolve_left (neg_ne_zero.mpr (inv_ne_zero hε.ne'))

/-- **Exact One-Cycle Sinkhorn Criterion (`IsCoupling ↔ Ω(C) = 0`).** -/
theorem sinkhorn_one_cycle_exact_iff_hodgeOscillation_zero {I J : Type*}
    [Fintype I] [Nonempty I] [Fintype J] [Nonempty J]
    (C : I → J → ℝ) {ε : ℝ} (hε : 0 < ε) :
    hodgeOscillation C = 0 ↔
      ∀ (p : I → ℝ) (q : J → ℝ) (v₀ : J → ℝ),
        (∀ i, 0 < p i) → (∀ j, 0 < q j) → ∑ i, p i = 1 → ∑ j, q j = 1 → (∀ j, 0 < v₀ j) →
        let u₁ := sinkhornRowStep C ε p v₀
        let v₁ := sinkhornColStep C ε q u₁
        IsCoupling p q (gibbsPlan C ε u₁ v₁) :=
  ⟨fun hΩ p q v₀ hp hq hp1 hq1 hv₀ =>
      sinkhorn_one_cycle_exact_of_hodgeOscillation_zero C hε hΩ p q v₀ hp hq hp1 hq1 hv₀,
   fun hone => hodgeOscillation_zero_of_sinkhorn_one_cycle_exact C hε hone⟩

end SquaredHodgeSinkhorn

end

/-! ## Section 5: 2-D Birkhoff–von Neumann Integrality vs. 3-D Assignment Fractional Vertex Wall -/

section Birkhoff2DIntegrality

/-- Doubly-stochastic `n × n` real matrix: nonnegative entries with unit row and column sums. -/
def IsDoublyStochastic {n : ℕ} (P : Matrix (Fin n) (Fin n) ℝ) : Prop :=
  (∀ i j : Fin n, 0 ≤ P i j) ∧
  (∀ i : Fin n, ∑ j : Fin n, P i j = 1) ∧
  (∀ j : Fin n, ∑ i : Fin n, P i j = 1)

/-- Permutation matrix `P_σ(i, j) = δ_{j, σ(i)}`. -/
def permMatrix {n : ℕ} (σ : Equiv.Perm (Fin n)) : Matrix (Fin n) (Fin n) ℝ :=
  Matrix.of fun i j => if j = σ i then 1 else 0

theorem permMatrix_isDoublyStochastic {n : ℕ} (σ : Equiv.Perm (Fin n)) :
    IsDoublyStochastic (permMatrix σ) := by
  refine ⟨fun i j => ?_, fun i => ?_, fun j => ?_⟩
  · dsimp [permMatrix]; split_ifs <;> norm_num
  · simp [permMatrix]
  · have hbij : (∑ i : Fin n, permMatrix σ i j) =
        ∑ i : Fin n, if σ.symm j = i then (1 : ℝ) else 0 := by
      refine Finset.sum_congr rfl fun i _ => ?_
      dsimp [permMatrix]
      by_cases h : j = σ i
      · subst h; simp
      · have h2 : σ.symm j ≠ i := fun hEq => h (by rw [← hEq, σ.apply_symm_apply])
        simp [h, h2]
    rw [hbij, Finset.sum_ite_eq]; simp

theorem doublyStochastic_le_one {n : ℕ} {P : Matrix (Fin n) (Fin n) ℝ}
    (hP : IsDoublyStochastic P) (i j : Fin n) : P i j ≤ 1 := by
  rw [← hP.2.1 i]
  exact Finset.single_le_sum (fun k _ => hP.1 i k) (Finset.mem_univ j)

private noncomputable def fracSet {n : ℕ} (P : Matrix (Fin n) (Fin n) ℝ) :
    Finset (Fin n × Fin n) :=
  Finset.univ.filter (fun p => 0 < P p.1 p.2 ∧ P p.1 p.2 < 1)

private lemma not_mem_fracSet_zero_or_one {n : ℕ} {P : Matrix (Fin n) (Fin n) ℝ}
    (hP : IsDoublyStochastic P) {i j : Fin n} (hnot : (i, j) ∉ fracSet P) :
    P i j = 0 ∨ P i j = 1 := by
  have h0 : 0 ≤ P i j := hP.1 i j
  have h1 : P i j ≤ 1 := doublyStochastic_le_one hP i j
  by_cases hz : P i j = 0
  · exact Or.inl hz
  · right; by_contra hone; apply hnot
    simp only [fracSet, Finset.mem_filter, Finset.mem_univ, true_and]
    exact ⟨lt_of_le_of_ne h0 (Ne.symm hz), lt_of_le_of_ne h1 hone⟩

private lemma frac_row_has_other {n : ℕ} {P : Matrix (Fin n) (Fin n) ℝ}
    (hP : IsDoublyStochastic P) {i j : Fin n} (hij : (i, j) ∈ fracSet P) :
    ∃ j' : Fin n, j' ≠ j ∧ (i, j') ∈ fracSet P := by
  have hij_bounds : 0 < P i j ∧ P i j < 1 := (Finset.mem_filter.mp hij).2
  by_contra hnone
  have hall_er : ∀ j' ∈ Finset.univ.erase j, P i j' = 0 := by
    intro j' hj'
    have hne : j' ≠ j := Finset.ne_of_mem_erase hj'
    have hnot : (i, j') ∉ fracSet P := fun hm => hnone ⟨j', hne, hm⟩
    rcases not_mem_fracSet_zero_or_one hP hnot with hz | hone
    · exact hz
    · have hle : P i j + P i j' ≤ ∑ k : Fin n, P i k := by
        rw [← Finset.add_sum_erase _ _ (Finset.mem_univ j), ← Finset.add_sum_erase _ _ hj']
        have hrest : 0 ≤ ∑ k ∈ (Finset.univ.erase j).erase j', P i k :=
          Finset.sum_nonneg fun k _ => hP.1 i k
        linarith
      rw [hP.2.1 i, hone] at hle; linarith [hij_bounds.1]
  have hrow := hP.2.1 i
  rw [← Finset.add_sum_erase _ _ (Finset.mem_univ j), Finset.sum_eq_zero hall_er, add_zero] at hrow
  linarith [hij_bounds.2]

private lemma frac_col_has_other {n : ℕ} {P : Matrix (Fin n) (Fin n) ℝ}
    (hP : IsDoublyStochastic P) {i j : Fin n} (hij : (i, j) ∈ fracSet P) :
    ∃ i' : Fin n, i' ≠ i ∧ (i', j) ∈ fracSet P := by
  have hPt : IsDoublyStochastic P.transpose :=
    ⟨fun a b => hP.1 b a, fun a => hP.2.2 a, fun b => hP.2.1 b⟩
  have hij_t : (j, i) ∈ fracSet P.transpose := by
    simp only [fracSet, Finset.mem_filter, Finset.mem_univ, true_and, Matrix.transpose_apply] at hij ⊢; exact hij
  obtain ⟨i', hne, hm⟩ := frac_row_has_other hPt hij_t
  refine ⟨i', hne, ?_⟩
  simp only [fracSet, Finset.mem_filter, Finset.mem_univ, true_and, Matrix.transpose_apply] at hm ⊢; exact hm

/-- **Birkhoff–von Neumann Extreme-Point Integrality:**
every extreme point `P` of the doubly-stochastic polytope is `{0, 1}`-valued. -/
theorem birkhoff_extreme_point_zero_one {n : ℕ} (P : Matrix (Fin n) (Fin n) ℝ)
    (hP : IsDoublyStochastic P)
    (hext : ∀ A B : Matrix (Fin n) (Fin n) ℝ,
      IsDoublyStochastic A → IsDoublyStochastic B →
      P = (1 / 2 : ℝ) • A + (1 / 2 : ℝ) • B → P = A) :
    ∀ i j : Fin n, P i j = 0 ∨ P i j = 1 := by
  intro i₀ j₀; by_contra hnot01
  have hij₀ : (i₀, j₀) ∈ fracSet P := by by_contra hnf; exact hnot01 (not_mem_fracSet_zero_or_one hP hnf)
  set F := fracSet P
  let R : Finset (Fin n) := F.image Prod.fst
  let C : Finset (Fin n) := F.image Prod.snd
  have hj₀_C : j₀ ∈ C := Finset.mem_image.mpr ⟨(i₀, j₀), hij₀, rfl⟩
  have hR_card : 2 * R.card ≤ F.card := by
    have hpart : F = R.biUnion (fun i => F.filter (fun p => p.1 = i)) := by
      ext p; simp only [Finset.mem_biUnion, Finset.mem_filter, R, Finset.mem_image]
      exact ⟨fun hp => ⟨p.1, ⟨p, hp, rfl⟩, hp, rfl⟩, fun ⟨_, _, hp, _⟩ => hp⟩
    have hdisj : (R : Set (Fin n)).PairwiseDisjoint (fun i => F.filter (fun p => p.1 = i)) := by
      intro i₁ _ i₂ _ hne; dsimp [Function.onFun]; rw [Finset.disjoint_left]; intro p hp1 hp2
      exact hne ((Finset.mem_filter.mp hp1).2.symm.trans (Finset.mem_filter.mp hp2).2)
    have hcard_eq : F.card = ∑ i ∈ R, (F.filter (fun p => p.1 = i)).card := by
      conv_lhs => rw [hpart]; exact Finset.card_biUnion hdisj
    rw [hcard_eq]
    calc 2 * R.card = ∑ _i ∈ R, 2 := by simp [mul_comm]
      _ ≤ ∑ i ∈ R, (F.filter (fun p => p.1 = i)).card := by
          refine Finset.sum_le_sum fun i hiR => ?_
          rcases Finset.mem_image.mp hiR with ⟨⟨i', j⟩, hpF, rfl⟩
          obtain ⟨j', hne, hpF'⟩ := frac_row_has_other hP hpF
          have hpair : ({(i', j), (i', j')} : Finset (Fin n × Fin n)) ⊆ F.filter (fun p => p.1 = i') := by
            intro q hq
            rcases Finset.mem_insert.mp hq with rfl | hq2
            · exact Finset.mem_filter.mpr ⟨hpF, rfl⟩
            · rw [Finset.mem_singleton.mp hq2]; exact Finset.mem_filter.mpr ⟨hpF', rfl⟩
          have h2 : ({(i', j), (i', j')} : Finset (Fin n × Fin n)).card = 2 := by
            rw [Finset.card_pair]; intro hEq; exact hne (Prod.mk.inj hEq).2.symm
          rw [← h2]; exact Finset.card_le_card hpair
  have hC_card : 2 * C.card ≤ F.card := by
    have hpart : F = C.biUnion (fun j => F.filter (fun p => p.2 = j)) := by
      ext p; simp only [Finset.mem_biUnion, Finset.mem_filter, C, Finset.mem_image]
      exact ⟨fun hp => ⟨p.2, ⟨p, hp, rfl⟩, hp, rfl⟩, fun ⟨_, _, hp, _⟩ => hp⟩
    have hdisj : (C : Set (Fin n)).PairwiseDisjoint (fun j => F.filter (fun p => p.2 = j)) := by
      intro j₁ _ j₂ _ hne; dsimp [Function.onFun]; rw [Finset.disjoint_left]; intro p hp1 hp2
      exact hne ((Finset.mem_filter.mp hp1).2.symm.trans (Finset.mem_filter.mp hp2).2)
    have hcard_eq : F.card = ∑ j ∈ C, (F.filter (fun p => p.2 = j)).card := by
      conv_lhs => rw [hpart]; exact Finset.card_biUnion hdisj
    rw [hcard_eq]
    calc 2 * C.card = ∑ _j ∈ C, 2 := by simp [mul_comm]
      _ ≤ ∑ j ∈ C, (F.filter (fun p => p.2 = j)).card := by
          refine Finset.sum_le_sum fun j hjC => ?_
          rcases Finset.mem_image.mp hjC with ⟨⟨i, j'⟩, hpF, rfl⟩
          obtain ⟨i', hne, hpF'⟩ := frac_col_has_other hP hpF
          have hpair : ({(i, j'), (i', j')} : Finset (Fin n × Fin n)) ⊆ F.filter (fun p => p.2 = j') := by
            intro q hq
            rcases Finset.mem_insert.mp hq with rfl | hq2
            · exact Finset.mem_filter.mpr ⟨hpF, rfl⟩
            · rw [Finset.mem_singleton.mp hq2]; exact Finset.mem_filter.mpr ⟨hpF', rfl⟩
          have h2 : ({(i, j'), (i', j')} : Finset (Fin n × Fin n)).card = 2 := by
            rw [Finset.card_pair]; intro hEq; exact hne (Prod.mk.inj hEq).1.symm
          rw [← h2]; exact Finset.card_le_card hpair
  have hC_pos : 1 ≤ C.card := Finset.one_le_card.mpr ⟨j₀, hj₀_C⟩
  have hC_er : (C.erase j₀).card + 1 = C.card := Finset.card_erase_add_one hj₀_C
  have hdim_lt : R.card + (C.erase j₀).card < F.card := by omega
  let C_er := C.erase j₀
  let Φ : (↥F → ℝ) →ₗ[ℝ] (↥R → ℝ) × (↥C_er → ℝ) :=
    { toFun := fun z =>
        (fun i => ∑ p : ↥F, if p.1.1 = i.1 then z p else 0,
         fun j => ∑ p : ↥F, if p.1.2 = j.1 then z p else 0)
      map_add' := fun z₁ z₂ => by ext <;> simp [ite_add_zero, Finset.sum_add_distrib]
      map_smul' := fun r z => by ext <;> simp [Finset.mul_sum, mul_ite, mul_zero] }
  have hfin_dom : Module.finrank ℝ (↥F → ℝ) = F.card := by simp
  have hfin_cod : Module.finrank ℝ ((↥R → ℝ) × (↥C_er → ℝ)) = R.card + (C.erase j₀).card := by
    change Module.finrank ℝ ((↥R → ℝ) × (↥C_er → ℝ)) = R.card + C_er.card; simp [Module.finrank_prod]
  have hker_pos : 0 < Module.finrank ℝ (LinearMap.ker Φ) := by
    have hrn := LinearMap.finrank_range_add_finrank_ker Φ
    have hle := Submodule.finrank_le (LinearMap.range Φ)
    rw [hfin_dom] at hrn; rw [hfin_cod] at hle; omega
  obtain ⟨z_sub, hz_ne⟩ := Module.finrank_pos_iff_exists_ne_zero.mp hker_pos
  let z : ↥F → ℝ := z_sub.1
  have hz_ker : Φ z = 0 := z_sub.2
  have hz_nonzero : ∃ p : ↥F, z p ≠ 0 := by
    by_contra hall0; apply hz_ne; ext p; exact by_contra fun hp => hall0 ⟨p, hp⟩
  let Z : Matrix (Fin n) (Fin n) ℝ :=
    Matrix.of fun i j => if h : (i, j) ∈ F then z ⟨(i, j), h⟩ else 0
  have hZ_row : ∀ i : Fin n, ∑ j : Fin n, Z i j = 0 := by
    intro i
    have hsum_F : (∑ j : Fin n, Z i j) = ∑ p : ↥F, if p.1.1 = i then z p else 0 := by
      have h1 : (∑ q : Fin n × Fin n, if q.1 = i then (if h : q ∈ F then z ⟨q, h⟩ else 0) else 0) =
          ∑ j : Fin n, Z i j := by
        rw [Fintype.sum_prod_type, Finset.sum_comm]; exact Finset.sum_congr rfl fun j _ => by simp [Z]
      rw [← h1]; symm
      calc (∑ p : ↥F, if p.1.1 = i then z p else 0)
          = ∑ q ∈ F, if q.1 = i then (if h : q ∈ F then z ⟨q, h⟩ else 0) else 0 := by
              rw [← Finset.sum_coe_sort F]; exact Finset.sum_congr rfl fun ⟨q, hq⟩ _ => by simp [hq]
        _ = ∑ q : Fin n × Fin n, if q.1 = i then (if h : q ∈ F then z ⟨q, h⟩ else 0) else 0 :=
              Finset.sum_subset (Finset.subset_univ F) fun q _ hnot => by simp [hnot]
    rw [hsum_F]
    by_cases hiR : i ∈ R
    · exact congrFun (Prod.mk.inj hz_ker).1 ⟨i, hiR⟩
    · refine Finset.sum_eq_zero fun ⟨p, hp⟩ _ => ?_
      have hne : p.1 ≠ i := fun hEq => hiR (hEq ▸ Finset.mem_image.mpr ⟨p, hp, rfl⟩); simp [hne]
  have hZ_col_ne : ∀ j : Fin n, j ≠ j₀ → ∑ i : Fin n, Z i j = 0 := by
    intro j hj_ne
    have hsum_F : (∑ i : Fin n, Z i j) = ∑ p : ↥F, if p.1.2 = j then z p else 0 := by
      have h1 : (∑ q : Fin n × Fin n, if q.2 = j then (if h : q ∈ F then z ⟨q, h⟩ else 0) else 0) =
          ∑ i : Fin n, Z i j := by
        rw [Fintype.sum_prod_type]; exact Finset.sum_congr rfl fun i _ => by simp [Z]
      rw [← h1]; symm
      calc (∑ p : ↥F, if p.1.2 = j then z p else 0)
          = ∑ q ∈ F, if q.2 = j then (if h : q ∈ F then z ⟨q, h⟩ else 0) else 0 := by
              rw [← Finset.sum_coe_sort F]; exact Finset.sum_congr rfl fun ⟨q, hq⟩ _ => by simp [hq]
        _ = ∑ q : Fin n × Fin n, if q.2 = j then (if h : q ∈ F then z ⟨q, h⟩ else 0) else 0 :=
              Finset.sum_subset (Finset.subset_univ F) fun q _ hnot => by simp [hnot]
    rw [hsum_F]
    by_cases hjC : j ∈ C
    · exact congrFun (Prod.mk.inj hz_ker).2 ⟨j, Finset.mem_erase.mpr ⟨hj_ne, hjC⟩⟩
    · refine Finset.sum_eq_zero fun ⟨p, hp⟩ _ => ?_
      have hne : p.2 ≠ j := fun hEq => hjC (hEq ▸ Finset.mem_image.mpr ⟨p, hp, rfl⟩); simp [hne]
  have hZ_col : ∀ j : Fin n, ∑ i : Fin n, Z i j = 0 := by
    intro j; by_cases hj : j = j₀
    · rw [hj]
      have htot : (∑ j' : Fin n, ∑ i : Fin n, Z i j') = 0 := by
        rw [Finset.sum_comm]; exact Finset.sum_eq_zero fun i _ => hZ_row i
      rw [← Finset.add_sum_erase _ _ (Finset.mem_univ j₀)] at htot
      have her0 : (∑ j' ∈ Finset.univ.erase j₀, ∑ i : Fin n, Z i j') = 0 :=
        Finset.sum_eq_zero fun j' hj' => hZ_col_ne j' (Finset.ne_of_mem_erase hj')
      linarith
    · exact hZ_col_ne j hj
  let marginFn (p : Fin n × Fin n) : ℝ := min (P p.1 p.2) (1 - P p.1 p.2)
  have hF_nonempty : F.Nonempty := ⟨(i₀, j₀), hij₀⟩
  let δ : ℝ := (F.image marginFn).min' (hF_nonempty.image marginFn)
  have hδ_pos : 0 < δ := by
    obtain ⟨y, hy_mem, hy_eq⟩ : ∃ y ∈ F.image marginFn, y = δ := ⟨δ, Finset.min'_mem _ _, rfl⟩
    rw [← hy_eq]; rcases Finset.mem_image.mp hy_mem with ⟨p, hpF, rfl⟩
    have hb := (Finset.mem_filter.mp hpF).2; exact lt_min hb.1 (sub_pos.mpr hb.2)
  have hδ_le : ∀ p ∈ F, δ ≤ P p.1 p.2 ∧ δ ≤ 1 - P p.1 p.2 := fun p hpF => by
    have hm : δ ≤ marginFn p := Finset.min'_le _ _ (Finset.mem_image_of_mem marginFn hpF)
    exact ⟨hm.trans (min_le_left _ _), hm.trans (min_le_right _ _)⟩
  let M : ℝ := 1 + ∑ q : Fin n × Fin n, |Z q.1 q.2|
  have hM_pos : 0 < M := by have hnn : 0 ≤ ∑ q : Fin n × Fin n, |Z q.1 q.2| := Finset.sum_nonneg fun _ _ => abs_nonneg _; linarith
  let ε : ℝ := δ / M
  have hε_pos : 0 < ε := div_pos hδ_pos hM_pos
  have hεZ_le : ∀ i j : Fin n, |ε * Z i j| ≤ δ := fun i j => by
    rw [abs_mul, abs_of_pos hε_pos]
    have hZ_le_M : |Z i j| ≤ M := by
      have hsingle : |Z i j| ≤ ∑ q : Fin n × Fin n, |Z q.1 q.2| :=
        Finset.single_le_sum (f := fun q : Fin n × Fin n => |Z q.1 q.2|) (fun _ _ => abs_nonneg _) (Finset.mem_univ (i, j))
      dsimp [M]; linarith
    calc (δ / M) * |Z i j| ≤ (δ / M) * M := mul_le_mul_of_nonneg_left hZ_le_M hε_pos.le
      _ = δ := div_mul_cancel₀ δ hM_pos.ne'
  have hDS_plus : IsDoublyStochastic (P + ε • Z) := by
    refine ⟨fun i j => ?_, fun i => ?_, fun j => ?_⟩
    · simp only [Matrix.add_apply, Matrix.smul_apply, smul_eq_mul]
      by_cases hp : (i, j) ∈ F
      · linarith [(hδ_le (i, j) hp).1, neg_abs_le (ε * Z i j), hεZ_le i j]
      · simp [Z, hp, hP.1 i j]
    · simp only [Matrix.add_apply, Matrix.smul_apply, smul_eq_mul, Finset.sum_add_distrib, ← Finset.mul_sum, hP.2.1 i, hZ_row i, mul_zero, add_zero]
    · simp only [Matrix.add_apply, Matrix.smul_apply, smul_eq_mul, Finset.sum_add_distrib, ← Finset.mul_sum, hP.2.2 j, hZ_col j, mul_zero, add_zero]
  have hDS_minus : IsDoublyStochastic (P - ε • Z) := by
    refine ⟨fun i j => ?_, fun i => ?_, fun j => ?_⟩
    · simp only [Matrix.sub_apply, Matrix.smul_apply, smul_eq_mul]
      by_cases hp : (i, j) ∈ F
      · linarith [(hδ_le (i, j) hp).1, le_abs_self (ε * Z i j), hεZ_le i j]
      · simp [Z, hp, hP.1 i j]
    · simp only [Matrix.sub_apply, Matrix.smul_apply, smul_eq_mul, Finset.sum_sub_distrib, ← Finset.mul_sum, hP.2.1 i, hZ_row i, mul_zero, sub_zero]
    · simp only [Matrix.sub_apply, Matrix.smul_apply, smul_eq_mul, Finset.sum_sub_distrib, ← Finset.mul_sum, hP.2.2 j, hZ_col j, mul_zero, sub_zero]
  have hmid : P = (1 / 2 : ℝ) • (P + ε • Z) + (1 / 2 : ℝ) • (P - ε • Z) := by
    ext i j; simp only [Matrix.add_apply, Matrix.sub_apply, Matrix.smul_apply, smul_eq_mul]; ring
  have hEq := hext (P + ε • Z) (P - ε • Z) hDS_plus hDS_minus hmid
  rcases hz_nonzero with ⟨⟨⟨i₁, j₁⟩, hp₁⟩, hzp_ne⟩
  have hentry := congrFun (congrFun hEq i₁) j₁
  simp only [Matrix.add_apply, Matrix.smul_apply, smul_eq_mul, Z, Matrix.of_apply, dif_pos hp₁] at hentry
  exact (mul_eq_zero.mp (by linarith : ε * z ⟨(i₁, j₁), hp₁⟩ = 0)).elim hε_pos.ne' hzp_ne

/-- Every `{0, 1}` doubly-stochastic matrix is `permMatrix σ` for a bijection `σ : Equiv.Perm (Fin n)`. -/
theorem zero_one_doublyStochastic_eq_permMatrix {n : ℕ} (P : Matrix (Fin n) (Fin n) ℝ)
    (hP : IsDoublyStochastic P) (h01 : ∀ i j : Fin n, P i j = 0 ∨ P i j = 1) :
    ∃ σ : Equiv.Perm (Fin n), P = permMatrix σ := by
  have hrow_uniq : ∀ i : Fin n, ∃! j : Fin n, P i j = 1 := by
    intro i
    have hex : ∃ j : Fin n, P i j = 1 := by
      by_contra hno
      have hall0 : ∀ j : Fin n, P i j = 0 := fun j => (h01 i j).resolve_right fun h1 => hno ⟨j, h1⟩
      have hs := hP.2.1 i; simp [hall0] at hs
    rcases hex with ⟨j, hj1⟩
    refine ⟨j, hj1, fun j' hj'1 => ?_⟩
    by_contra hne
    have hle : P i j + P i j' ≤ ∑ k : Fin n, P i k := by
      rw [← Finset.add_sum_erase _ _ (Finset.mem_univ j),
        ← Finset.add_sum_erase _ _ (Finset.mem_erase.mpr ⟨hne, Finset.mem_univ j'⟩)]
      have hrest : 0 ≤ ∑ k ∈ (Finset.univ.erase j).erase j', P i k := Finset.sum_nonneg fun k _ => hP.1 i k
      linarith
    rw [hP.2.1 i, hj1, hj'1] at hle; linarith
  choose f hf1 hf_uniq using hrow_uniq
  have hf_inj : Function.Injective f := by
    intro i₁ i₂ hfeq; by_contra hne
    set j := f i₁; have h2 : P i₂ j = 1 := hfeq ▸ hf1 i₂
    have hle : P i₁ j + P i₂ j ≤ ∑ k : Fin n, P k j := by
      rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i₁),
        ← Finset.add_sum_erase _ _ (Finset.mem_erase.mpr ⟨Ne.symm hne, Finset.mem_univ i₂⟩)]
      have hrest : 0 ≤ ∑ k ∈ (Finset.univ.erase i₁).erase i₂, P k j := Finset.sum_nonneg fun k _ => hP.1 k j
      linarith
    rw [hP.2.2 j, hf1 i₁, h2] at hle; linarith
  let σ : Equiv.Perm (Fin n) := Equiv.ofBijective f (Finite.injective_iff_bijective.mp hf_inj)
  refine ⟨σ, ?_⟩
  ext i j; dsimp [permMatrix, σ]
  by_cases hj : j = f i
  · subst hj; simp [hf1 i]
  · rw [if_neg hj]; exact (h01 i j).resolve_right fun h1 => hj (hf_uniq i j h1)

end Birkhoff2DIntegrality

section ThreeDimFractionalVertex

/-- Triply-stochastic `n × n × n` real tensor: nonnegative entries with unit line sums in all 3 modes. -/
def IsTriplyStochastic {n : ℕ} (T : Fin n → Fin n → Fin n → ℝ) : Prop :=
  (∀ i j k : Fin n, 0 ≤ T i j k) ∧
  (∀ j k : Fin n, ∑ i : Fin n, T i j k = 1) ∧
  (∀ i k : Fin n, ∑ j : Fin n, T i j k = 1) ∧
  (∀ i j : Fin n, ∑ k : Fin n, T i j k = 1)

/-- Explicit 17-entry `{0, 1/2, 1}` triply-stochastic `3 × 3 × 3` tensor whose support has full
column rank `17`. -/
noncomputable def cruseHalfVertex : Fin 3 → Fin 3 → Fin 3 → ℝ :=
  fun i j k =>
    (![!![1, 0, 0; 0, (1 / 2 : ℝ), 1 / 2; 0, 1 / 2, 1 / 2],
       !![0, 1 / 2, 1 / 2; 1 / 2, 1 / 2, 0; 1 / 2, 0, 1 / 2],
       !![0, 1 / 2, 1 / 2; 1 / 2, 0, 1 / 2; 1 / 2, 1 / 2, 0]] i) j k

theorem cruseHalfVertex_isTriplyStochastic : IsTriplyStochastic cruseHalfVertex := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro i j k; fin_cases i <;> fin_cases j <;> fin_cases k <;> simp [cruseHalfVertex]
  · intro j k; fin_cases j <;> fin_cases k <;> (simp [cruseHalfVertex, Fin.sum_univ_three]; try norm_num)
  · intro i k; fin_cases i <;> fin_cases k <;> (simp [cruseHalfVertex, Fin.sum_univ_three]; try norm_num)
  · intro i j; fin_cases i <;> fin_cases j <;> (simp [cruseHalfVertex, Fin.sum_univ_three]; try norm_num)

/-- **Full-Rank Support Uniqueness Lemma:**
any triply-stochastic tensor `A` vanishing on the 10 zero entries of `cruseHalfVertex` equals
`cruseHalfVertex` identically. -/
theorem cruseHalfVertex_unique_on_support (A : Fin 3 → Fin 3 → Fin 3 → ℝ)
    (hA : IsTriplyStochastic A)
    (hsupp : ∀ i j k : Fin 3, cruseHalfVertex i j k = 0 → A i j k = 0) :
    A = cruseHalfVertex := by
  have z001 : A 0 0 1 = 0 := hsupp 0 0 1 (by simp [cruseHalfVertex])
  have z002 : A 0 0 2 = 0 := hsupp 0 0 2 (by simp [cruseHalfVertex])
  have z010 : A 0 1 0 = 0 := hsupp 0 1 0 (by simp [cruseHalfVertex])
  have z020 : A 0 2 0 = 0 := hsupp 0 2 0 (by simp [cruseHalfVertex])
  have z100 : A 1 0 0 = 0 := hsupp 1 0 0 (by simp [cruseHalfVertex])
  have z112 : A 1 1 2 = 0 := hsupp 1 1 2 (by simp [cruseHalfVertex])
  have z121 : A 1 2 1 = 0 := hsupp 1 2 1 (by simp [cruseHalfVertex])
  have z200 : A 2 0 0 = 0 := hsupp 2 0 0 (by simp [cruseHalfVertex])
  have z211 : A 2 1 1 = 0 := hsupp 2 1 1 (by simp [cruseHalfVertex])
  have z222 : A 2 2 2 = 0 := hsupp 2 2 2 (by simp [cruseHalfVertex])
  have s1_00 := hA.2.1 0 0; have s1_01 := hA.2.1 0 1; have s1_02 := hA.2.1 0 2
  have s1_10 := hA.2.1 1 0; have s1_11 := hA.2.1 1 1; have s1_12 := hA.2.1 1 2
  have s1_20 := hA.2.1 2 0; have s1_21 := hA.2.1 2 1; have s1_22 := hA.2.1 2 2
  have s2_01 := hA.2.2.1 0 1; have s2_02 := hA.2.2.1 0 2
  have s2_10 := hA.2.2.1 1 0; have s2_11 := hA.2.2.1 1 1; have s2_12 := hA.2.2.1 1 2
  have s2_20 := hA.2.2.1 2 0; have s2_21 := hA.2.2.1 2 1; have s2_22 := hA.2.2.1 2 2
  have s3_01 := hA.2.2.2 0 1; have s3_02 := hA.2.2.2 0 2
  have s3_10 := hA.2.2.2 1 0; have s3_11 := hA.2.2.2 1 1; have s3_12 := hA.2.2.2 1 2
  have s3_20 := hA.2.2.2 2 0; have s3_21 := hA.2.2.2 2 1; have s3_22 := hA.2.2.2 2 2
  simp only [Fin.sum_univ_three] at s1_00 s1_01 s1_02 s1_10 s1_11 s1_12 s1_20 s1_21 s1_22
  simp only [Fin.sum_univ_three] at s2_01 s2_02 s2_10 s2_11 s2_12 s2_20 s2_21 s2_22
  simp only [Fin.sum_univ_three] at s3_01 s3_02 s3_10 s3_11 s3_12 s3_20 s3_21 s3_22
  funext i j k
  fin_cases i <;> fin_cases j <;> fin_cases k <;> (simp [cruseHalfVertex]; try linarith)

/-- **3-D Birkhoff Fractional Extreme-Point Theorem:**
there exists a triply-stochastic `3 × 3 × 3` tensor that is strictly fractional yet is a strict
extreme point of `IsTriplyStochastic`. -/
theorem threeDim_birkhoff_fractional_extreme_point :
    ∃ T : Fin 3 → Fin 3 → Fin 3 → ℝ,
      IsTriplyStochastic T ∧
      (∃ i j k : Fin 3, T i j k ≠ 0 ∧ T i j k ≠ 1) ∧
      (∀ A B : Fin 3 → Fin 3 → Fin 3 → ℝ,
        IsTriplyStochastic A → IsTriplyStochastic B →
        (∀ i j k : Fin 3, T i j k = (1 / 2 : ℝ) * A i j k + (1 / 2 : ℝ) * B i j k) →
        A = T ∧ B = T) := by
  refine ⟨cruseHalfVertex, cruseHalfVertex_isTriplyStochastic,
    ⟨0, 1, 1, by simp [cruseHalfVertex], by simp [cruseHalfVertex]⟩, ?_⟩
  intro A B hA hB hmid
  have hA_supp : ∀ i j k : Fin 3, cruseHalfVertex i j k = 0 → A i j k = 0 := fun i j k hT0 => by
    linarith [hmid i j k, hA.1 i j k, hB.1 i j k]
  have hB_supp : ∀ i j k : Fin 3, cruseHalfVertex i j k = 0 → B i j k = 0 := fun i j k hT0 => by
    linarith [hmid i j k, hA.1 i j k, hB.1 i j k]
  exact ⟨cruseHalfVertex_unique_on_support A hA hA_supp,
    cruseHalfVertex_unique_on_support B hB hB_supp⟩

/-- **Strict `8 < 9` LP Integrality Gap on 3-Way Assignment.** -/
theorem cruseHalfVertex_integrality_gap_eight_lt_nine :
    (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3,
      if cruseHalfVertex i j k = 0 then (0 : ℝ) else cruseHalfVertex i j k) = 9 ∧
    ∀ X : Fin 3 → Fin 3 → Fin 3 → ℝ,
      IsTriplyStochastic X →
      (∀ i j k : Fin 3, X i j k = 0 ∨ X i j k = 1) →
      (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3,
        if cruseHalfVertex i j k = 0 then (0 : ℝ) else X i j k) ≤ 8 := by
  constructor
  · simp [Fin.sum_univ_three, cruseHalfVertex]; norm_num
  · intro X hX h01
    have htot : (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, X i j k) = 9 := by
      have h1 : ∀ i j : Fin 3, (∑ k : Fin 3, X i j k) = 1 := hX.2.2.2
      simp_rw [h1]; norm_num
    have hex_outside : ∃ p : Fin 3 × Fin 3 × Fin 3,
        cruseHalfVertex p.1 p.2.1 p.2.2 = 0 ∧ X p.1 p.2.1 p.2.2 = 1 := by
      by_contra hnone
      have hsupp : ∀ i j k : Fin 3, cruseHalfVertex i j k = 0 → X i j k = 0 := fun i j k hT0 =>
        (h01 i j k).resolve_right fun hone => hnone ⟨(i, j, k), hT0, hone⟩
      have hEq := cruseHalfVertex_unique_on_support X hX hsupp
      have hhalf : X 0 1 1 = 1 / 2 := by rw [hEq]; simp [cruseHalfVertex]
      rcases h01 0 1 1 with hz | hone <;> linarith
    rcases hex_outside with ⟨⟨i₀, j₀, k₀⟩, hT0, hX1⟩
    have hsplit :
        (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3,
          if cruseHalfVertex i j k = 0 then (0 : ℝ) else X i j k) +
        (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3,
          if cruseHalfVertex i j k = 0 then X i j k else 0) = 9 := by
      rw [← htot, ← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun k _ => ?_
      by_cases hc : cruseHalfVertex i j k = 0 <;> simp [hc]
    have hout_ge_one : 1 ≤ ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3,
        if cruseHalfVertex i j k = 0 then X i j k else 0 := by
      have h1 : (1 : ℝ) = if cruseHalfVertex i₀ j₀ k₀ = 0 then X i₀ j₀ k₀ else 0 := by rw [if_pos hT0, hX1]
      rw [h1]
      refine le_trans (Finset.single_le_sum
        (f := fun k : Fin 3 => if cruseHalfVertex i₀ j₀ k = 0 then X i₀ j₀ k else 0)
        (fun k _ => by split_ifs; exact hX.1 i₀ j₀ k; norm_num) (Finset.mem_univ k₀)) ?_
      refine le_trans (Finset.single_le_sum
        (f := fun j : Fin 3 => ∑ k : Fin 3, if cruseHalfVertex i₀ j k = 0 then X i₀ j k else 0)
        (fun j _ => Finset.sum_nonneg fun k _ => by split_ifs; exact hX.1 i₀ j k; norm_num) (Finset.mem_univ j₀)) ?_
      exact Finset.single_le_sum
        (f := fun i : Fin 3 => ∑ j : Fin 3, ∑ k : Fin 3,
          if cruseHalfVertex i j k = 0 then X i j k else 0)
        (fun i _ => Finset.sum_nonneg fun j _ => Finset.sum_nonneg fun k _ => by
          split_ifs; exact hX.1 i j k; norm_num) (Finset.mem_univ i₀)
    linarith

end ThreeDimFractionalVertex

end StandaloneProofs.DiscreteHodgeAndTransport.SinkhornOptimalTransportAndBirkhoffIntegralityWall
