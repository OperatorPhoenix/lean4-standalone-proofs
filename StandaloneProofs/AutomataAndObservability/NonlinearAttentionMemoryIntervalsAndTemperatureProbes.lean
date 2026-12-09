import Mathlib

/-!
# Nonlinear Attention Memory, Continuous Interval Universality, Temperature Probes, and Multichannel Frontiers

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
extending finite-state and linear attention memory bounds into continuous/nonlinear encodings,
sharp odd-horizon stochastic budgets, delayed-query softmax obstructions and sparse recovery,
inverse-temperature probe complexity, and multichannel / near-unit relative Hankel frontiers:

1. **Part I — Continuous, Compact, Cantor & Lipschitz Interval Memory:**
   - Exact integer threshold for common-suffix mean separation (`common_suffix_increment`),
     finite geometric metric packing (`finite_geometric_packing`), compact equicontinuous
     `1/2` error floor (`compact_half_floor`), and continuous compact-square exact binary-mean
     realization (`continuous_square_realization`).
   - Fixed continuous Cantor-set and unit-interval self-maps realizing every bounded binary-word
     response table via real seed encoding (`universal_cantor`, `universal_interval`).
   - Quantitative Lipschitz seed packing (`labeled_query_packing`, `depth_lipschitz_cost`) and
     impossibility of any fixed Lipschitz interval machine approximating all binary tables below
     error `1/2` (`misses_binary_table`).

2. **Part II — Sharp Odd-Horizon Stochastic Mean State Budget:**
   - Endpoint-prescribed Gauss–Radau interior quadrature nodes (`endpoint_nodes`) and coupled
     insertion modes (`insertion_modes`).
   - Strictly positive `(2m + 2)`-state stochastic realization at every odd horizon `2m + 1`
     (`odd_positive_attained`, `odd_horizon_attained`), completing the exact minimum `H + 1`
     state count for EVERY positive horizon `H` (`least_states`), together with signed-readout
     forcing (`outward_zero_entry`, `strict_rows_force_signed`).

3. **Part III — Delayed-Query Softmax Rank, Nonlinear Obstructions, Sparse Memory & Hull Widths:**
   - Exponential Chebyshev system / Rolle elimination (`exponential_coefficients_zero`),
     faithfulness and nonvanishing determinants for integer and arbitrary distinct real queries
     (`integer_queries_faithful`, `distinct_queries_faithful`, `distinct_queries_det_ne_zero`,
     `least_width_all_queries`, `distinct_queries_sketch_width`).
   - Nonlinear continuous-encoder antipodal obstruction (`scalar_encoder_error`,
     `softmax_scalar_encoder_error`), locally Lipschitz decoder Hausdorff-dimension width floor
     (`locally_lipschitz_decoder_width`), and unrestricted finite-codeword grid lower bound
     (`finite_memory_code_count`).
   - Token-count-independent continuous `2k`-moment soft-thresholding memory on the Euclidean
     unit ball (`moments_injective_on_sparse`, `continuous_sparse_recovery`,
     `continuous_sparse_softmax`) strictly beating every width-`2k` linear encoder for `n > 2(k+1)`
     (`sparse_strict_linear_gap`).
   - Sharp one-number linear and continuous errors for scalar-key and vector-key softmax heads
     governed solely by convex-hull extreme vertices and equal vertex multiplicities
     (`exposed_modes_isLeast`, `scalar_keys_one_number`, `continuous_two_vertex_floor`,
     `scalar_keys_continuous_one_number`, `key_hull_one_number`, `vertex_fiber_limit`,
     `equal_vertex_multiplicity`).

4. **Part IV — Inverse-Temperature Readout Equivalence, Probe Complexity & Arithmetic Progressions:**
   - Pairwise logit-sum spectrum and fiber-imbalance equivalence (`readout_eq_iff_sum`,
     `grid_iff_all`, `all_iff_fibers`) and arbitrary distinct temperature-probe sufficiency
     (`all_of_arbitrary_probes`).
   - Minimum comparison count equal to the incidence-matrix rank (`incidence_zero_iff`,
     `least_comparisons`), exact `gcd(m, n)` periodicity on arithmetic-progression logits
     (`all_iff_common_period`), and exact probe complexity `m + n - gcd(m, n)`
     (`rank_arithmetic`, `least_arithmetic_comparisons`).

5. **Part V — Multichannel Hankel Frontiers & Near-Unit Relative Memory:**
   - Kronecker-lifted inverse-row determinant certificates (`det_ne_of_channel_block_rows`),
     scaled/normalized multi-channel Hankel sample width lower bounds (`width_of_scaled_sample`,
     `width_of_normalized_sample`), rectangular and geometric multi-channel obstructions
     (`rectangular_channel_obstruction`, `width_at_zero`, `geometric_channel_width`), and
     matching `Θ(d · relativeScale b H)` lower and upper frontiers (`channel_joint_lower`,
     `parallel_geometric_realization`, `channel_joint_upper`, `channel_joint_upper_weak`).
   - Left-rectangle geometric quadrature and tight universal-constant characterization of
     stationary linear width as relative tolerance approaches `1` (`near_unit_strict_positive_rule`,
     `near_unit_positive_rule`, `slack_dyadic_lower`, `slack_dyadic_positive_upper`,
     `slack_dyadic_width`, `near_unit_all_horizons`).

## Prior Art & Attribution

- **Georg Cantor** (1883) & **Heinrich Tietze** (1915) — Cantor-set homeomorphism and continuous
  Tietze extension underlying `universal_cantor`, `universal_interval`, and
  `continuous_sparse_recovery`.
- **Yichuan Wang** (SODA 2025), *"Tight Streaming Lower Bounds for Deterministic Approximate
  Counting"* — streaming/attention state-complexity framing extended here to compact-metric,
  Lipschitz-interval, and odd-horizon stochastic binary-mean machines.
- **Leopold Kronecker** (1881), **Michel Fliess** (1974), **Augustin-Louis Cauchy** (1841), and
  **Rudolf Radau** (1880) — Hankel realization rank, Cauchy inverse row certificates, and
  Gauss–Radau quadrature extended to multichannel Kronecker Hankel blocks and near-unit
  relative tolerances.
- **Gaspard de Prony** (1795) & **Peter Gustav Lejeune Dirichlet** — uniqueness of finite real
  exponential sums (Chebyshev system via Rolle's theorem in `exponential_coefficients_zero`,
  Vandermonde recovery in `moments_injective_on_sparse` and `grid_iff_all`).
- **Classical topological & convex-geometric foundations**: Borsuk–Ulam / connected-sphere IVT
  antipodal coincidence (`scalar_encoder_error`), Hausdorff-dimension monotonicity under locally
  Lipschitz maps (`locally_lipschitz_decoder_width`), and Krein–Milman / Hahn–Banach separation
  for finite polytopes (`query_max_vertex`, `vertex_exposing_query`).
- **Exact sharpenings & constructions formalized in this file:**
  - Exact `H + 1` stochastic state minimum at every positive horizon (including strictly positive
    `2m + 2`-state odd-horizon realizations in `odd_positive_attained` and `least_states`).
  - Token-count-independent continuous `2k`-coordinate sparse softmax memory strictly beating
    linear encoders (`continuous_sparse_softmax`, `sparse_strict_linear_gap`), plus sharp
    convex-hull vertex and equal-multiplicity one-number widths (`key_hull_one_number`,
    `equal_vertex_multiplicity`).
  - Exact incidence-rank probe complexity for inverse-temperature readout equivalence and exact
    `m + n - gcd(m, n)` formula on arithmetic-progression logits (`least_comparisons`,
    `all_iff_common_period`, `least_arithmetic_comparisons`).
  - Matching multichannel Hankel lower/upper bounds (`channel_joint_lower`, `channel_joint_upper`)
    and tight near-unit relative-error scaling (`near_unit_all_horizons`).

## Scope & Non-Claims

- `universal_cantor` and `universal_interval` rely on **unrestricted real-number precision** in
  the initial seed `x ∈ [0, 1]`; as `depth_lipschitz_cost` and `misses_binary_table` prove,
  imposing any finite Lipschitz constant breaks universality and forces doubly exponential
  packing sensitivity.
- `least_states` and `odd_positive_attained` concern **exact expected output** of time-homogeneous
  finite-state row-stochastic machines with unrestricted real readouts; `strict_rows_force_signed`
  proves that strictly positive transitions must use readouts outside `[0, 1]`.
- `continuous_sparse_softmax` attains error `1 / √(k + 1)` uniformly on the **Euclidean unit ball**
  `‖v‖₂ ≤ 1` using a continuous nonlinear encoder and Tietze-extended decoder; it does not claim
  low computational complexity or linear decodability.
- `channel_joint_lower`, `channel_joint_upper`, and `near_unit_all_horizons` govern **stationary
  real linear recurrences** approximating the reciprocal kernel `k ↦ 1 / (k + 1)` on finite
  horizons `0 ≤ k ≤ H`; nonlinear or time-varying mechanisms are outside their lower bounds.
-/

set_option autoImplicit false

namespace StandaloneProofs.AutomataAndObservability.NonlinearAttentionMemoryIntervalsAndTemperatureProbes

open scoped BigOperators Matrix Interval Kronecker InnerProductSpace Topology

noncomputable section

/-! ## Part I — Shared Softmax & Kernel Foundations -/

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


theorem softmax_denom_pos {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) :
    0 < ∑ j : ι, Real.exp (β * z j) :=
  Finset.sum_pos (fun _ _ => Real.exp_pos _) Finset.univ_nonempty

theorem softmax_shift_invariant {ι : Type*} [Fintype ι] (β : ℝ) (z : ι → ℝ) (c : ℝ) :
    softmax β (fun i => z i + c) = softmax β z := by
  funext i
  unfold softmax
  have hexp (j : ι) : Real.exp (β * (z j + c)) = Real.exp (β * z j) * Real.exp (β * c) := by
    rw [mul_add, Real.exp_add]
  simp_rw [hexp, ← Finset.sum_mul]
  exact mul_div_mul_right _ _ (Real.exp_ne_zero _)

/-- Faithfulness (injectivity of `mulVec`) for a finite real kernel matrix. -/
def KernelFaithful {I J : Type*} [Fintype I] (φ : J → I → ℝ) : Prop :=
  Function.Injective (fun v : I → ℝ => fun j : J => ∑ i : I, φ j i * v i)

private theorem powers_faithful {n : ℕ} (node scale : Fin n → ℝ) (hn : Function.Injective node)
    (hs : ∀ i, scale i ≠ 0) : KernelFaithful (fun j i : Fin n => scale i * node i ^ j.val) := by
  intro a b h
  have hz : (fun i => scale i * (a i - b i)) = (0 : Fin n → ℝ) :=
    Matrix.eq_zero_of_forall_pow_sum_mul_pow_eq_zero hn fun j => by
      have hj : (∑ i, (scale i * node i ^ j.val) * a i) = ∑ i, (scale i * node i ^ j.val) * b i := congrFun h j
      have he : (∑ i, scale i * (a i - b i) * node i ^ j.val) =
          (∑ i, (scale i * node i ^ j.val) * a i) - ∑ i, (scale i * node i ^ j.val) * b i := by
        rw [← Finset.sum_sub_distrib]; exact Finset.sum_congr rfl fun _ _ => by ring
      rw [he, hj, sub_self]
  exact funext fun i => sub_eq_zero.mp ((mul_eq_zero.mp (congrFun hz i)).resolve_left (hs i))

private theorem row_scale_faithful {I J : Type*} [Fintype I] (phi : J → I → ℝ)
    (s : J → ℝ) (hs : ∀ j, s j ≠ 0) (hf : KernelFaithful phi) :
    KernelFaithful (fun j i => s j * phi j i) := by
  intro a b h
  apply hf
  funext j
  apply mul_left_cancel₀ (hs j)
  have hj := congrFun h j
  simpa [Finset.mul_sum, mul_assoc] using hj

end SharedFoundations

/-! ## Part II — Continuous, Compact, Cantor & Lipschitz Interval Memory -/

section CompactMeanMemory
open Filter Set

/-- The difference between two future means increases through the exact integer
threshold k(k+1) ≤ ab. Equality gives two adjacent maximizing suffix lengths. -/
theorem common_suffix_increment (a b k : ℕ) (ha : 0<a) (hb : a<b) :
    ((k:ℝ)/((a:ℝ)+k) - k/((b:ℝ)+k) ≤ ((k:ℝ)+1)/(a+k+1) - ((k:ℝ)+1)/(b+k+1)) ↔
    k*(k+1) ≤ a*b := by
  have ha' : (0:ℝ)<a := by exact_mod_cast ha
  have hba : (a:ℝ)<b := by exact_mod_cast hb
  have hb' : (0:ℝ)<b := ha'.trans hba
  have pos : 0 < ((a:ℝ)+k)*((b:ℝ)+k)*((a:ℝ)+k+1)*((b:ℝ)+k+1) := by positivity
  have form :
      ((((k:ℝ)+1)/(a+k+1)-((k:ℝ)+1)/(b+k+1))-(k/((a:ℝ)+k)-k/((b:ℝ)+k))) *
        (((a:ℝ)+k)*((b:ℝ)+k)*((a:ℝ)+k+1)*((b:ℝ)+k+1)) =
        ((b:ℝ)-a)*((a:ℝ)*b-k*(k+1)) := by
    field_simp
    ring
  rw [← sub_nonneg, ← mul_nonneg_iff_of_pos_right pos, form, mul_nonneg_iff_of_pos_left (sub_pos.mpr hba),sub_nonneg]
  exact_mod_cast Iff.rfl

private theorem peak_gap (A u v : ℕ) (hu : 0<u) (hA : 0<A) (h : A*u ≤ v) :
    ((A:ℝ)-1)/(A+1) ≤ ((u*v:ℕ):ℝ)/((u^2:ℕ)+(u*v:ℕ)) - ((u*v:ℕ):ℝ)/((v^2:ℕ)+(u*v:ℕ)) := by
  have huv : 0<v := (Nat.mul_pos hA hu).trans_le h
  have u0 : (0:ℝ)<u := by exact_mod_cast hu
  have v0 : (0:ℝ)<v := by exact_mod_cast huv
  have hh : (A:ℝ)*u ≤ v := by exact_mod_cast h
  push_cast
  have h1 : (u:ℝ)*v/(u^2+u*v) = v/(u+v) := by field_simp
  have h2 : (u:ℝ)*v/(v^2+u*v) = u/(u+v) := by field_simp; ring
  rw [h1,h2, ← sub_div]
  apply (div_le_div_iff₀ (by positivity) (by positivity)).mpr
  linarith only [hh]

private theorem readout_separation {S : Type*} (A u v : ℕ) (hu : 0<u) (hA : 0<A) (h : A*u ≤ v)
    (s : ℕ → S) (f : ℕ → S → ℝ) (e : ℝ)
    (first : |f (u*v) (s (u^2))-((u*v:ℕ):ℝ)/((u^2:ℕ)+(u*v:ℕ))| ≤ e)
    (last : |f (u*v) (s (v^2))-((u*v:ℕ):ℝ)/((v^2:ℕ)+(u*v:ℕ))| ≤ e) :
    ((A:ℝ)-1)/(A+1)-2*e ≤ |f (u*v) (s (u^2))-f (u*v) (s (v^2))| := by
  linarith only [peak_gap A u v hu hA h,(abs_le.mp first).1,(abs_le.mp last).2,
    le_abs_self (f (u*v) (s (u^2))-f (u*v) (s (v^2)))]

/-- Distinct lengths at geometric-square scales force separated metric states by a
finite horizon, if all common-suffix readouts share a Lipschitz constant. -/
theorem finite_geometric_packing {S : Type*} [MetricSpace S] (A d H : ℕ)
    (ha : 2 ≤ A) (hh : 2*A^(2*d) ≤ H) (s : ℕ → S) (f : ℕ → S → ℝ) (K e : ℝ)
    (lip : ∀ k x y, |f k x-f k y| ≤ K*dist x y)
    (fit : ∀ n k : ℕ, 0<n → n+k ≤ H → |f k (s n)-(k:ℝ)/(n+k)| ≤ e) :
    ∀ i j : Fin (d+1), i ≠ j → ((A:ℝ)-1)/(A+1)-2*e ≤ K*dist (s (A^(2*i.val))) (s (A^(2*j.val))) := by
  have ia : 1 ≤ A := by omega
  have a0 : 0<A := by omega
  have sq (j : ℕ) : A^(2*j)=(A^j)^2 := by rw [Nat.mul_comm,pow_mul]
  have ordered (i j : Fin (d+1)) (hij : i<j) :
      ((A:ℝ)-1)/(A+1)-2*e ≤ K*dist (s (A^(2*i.val))) (s (A^(2*j.val))) := by
    let u := A^i.val
    let v := A^j.val
    have hu : 0<u := Nat.pow_pos a0
    have hv : 0<v := Nat.pow_pos a0
    have uv : u ≤ v := Nat.pow_le_pow_right ia hij.le
    have hau : A*u ≤ v := by
      change A*A^i.val ≤ A^j.val
      rw [←pow_succ']
      exact Nat.pow_le_pow_right ia hij
    have vd : v ≤ A^d := Nat.pow_le_pow_right ia (by omega)
    have uv2 : u*v ≤ v^2 := by simpa [pow_two] using Nat.mul_le_mul_right v uv
    have max2 : 2*v^2 ≤ H := (Nat.mul_le_mul_left 2 (Nat.pow_le_pow_left vd 2)).trans (by simpa [sq] using hh)
    have s1 : u^2+u*v ≤ H := by have := Nat.pow_le_pow_left uv 2; omega
    have s2 : v^2+u*v ≤ H := by omega
    have sep := readout_separation A u v hu a0 hau s f e (fit (u^2) (u*v) (by positivity) s1)
      (fit (v^2) (u*v) (by positivity) s2)
    simpa [sq,u,v] using sep.trans (lip (u*v) (s (u^2)) (s (v^2)))
  intro i j h
  rcases lt_or_gt_of_ne h with h|h
  · exact ordered i j h
  · rw [dist_comm]; exact ordered j i h

/-- Compactness with uniform equicontinuity of the suffix readouts rules out every
uniform error below one half, even on words consisting of zeros followed by ones. -/
theorem compact_half_floor {S : Type*} [MetricSpace S] [CompactSpace S]
    (s : ℕ → S) (f : ℕ → S → ℝ) (e : ℝ)
    (equ : ∀ ε : ℝ, 0<ε → ∃ η : ℝ, 0<η ∧ ∀ i x y, dist x y < η → |f i x-f i y| < ε)
    (fit : ∀ n k : ℕ, 0<n → |f k (s n)-(k:ℝ)/(n+k)| ≤ e) : (1/2:ℝ) ≤ e := by
  by_contra! he
  have ht : 0<1-2*e := by linarith
  obtain ⟨A,ha⟩ := exists_nat_gt (max (1:ℝ) ((1+2*e)/(1-2*e)))
  have a1 : (1:ℝ)<A := (le_max_left ..).trans_lt ha
  have ia : 1 ≤ A := by exact_mod_cast a1.le
  have a0 : 0<A := by omega
  have hg : 0 < ((A:ℝ)-1)/(A+1)-2*e := by
    have := (div_lt_iff₀ ht).mp ((le_max_right ..).trans_lt ha)
    apply sub_pos.mpr
    apply (lt_div_iff₀ (by positivity)).mpr
    linarith
  obtain ⟨η,hη,close⟩ := equ _ hg
  let x (i : ℕ) := s ((A^i)^2)
  obtain ⟨a,_,φ,hφ,hconv⟩ := isCompact_univ.tendsto_subseq (x:=x) (fun _ => Set.mem_univ _)
  obtain ⟨k,hk⟩ := Metric.tendsto_atTop.mp hconv (η/2) (by positivity)
  have hd : dist (x (φ k)) (x (φ (k+1))) < η := by
    have h0 := hk k le_rfl
    have h1 := hk (k+1) (by omega)
    change dist (x (φ k)) a < η/2 at h0
    change dist (x (φ (k+1))) a < η/2 at h1
    linarith [dist_triangle_right (x (φ k)) (x (φ (k+1))) a]
  let u := A^(φ k)
  let v := A^(φ (k+1))
  have hu : 0<u := Nat.pow_pos a0
  have hv : 0<v := Nat.pow_pos a0
  have hh : A*u ≤ v := by
    dsimp [u,v]; rw [←pow_succ']; exact Nat.pow_le_pow_right ia (hφ (Nat.lt_succ_self k))
  exact (not_lt_of_ge (readout_separation A u v hu a0 hh s f e (fit _ _ (by positivity))
    (fit _ _ (by positivity)))) (close (u*v) _ _ hd)

private abbrev CmmUnitCoord := Set.Icc (0:ℝ) 1
private abbrev CmmSquare := CmmUnitCoord × CmmUnitCoord

private def cmmStart : CmmSquare := (⟨0,by norm_num⟩,⟨1,by norm_num⟩)
private def cmmBit (b : Bool) : ℝ := if b then 1 else 0
private noncomputable def cmmUpdate (b : Bool) (s : CmmSquare) : CmmSquare :=
  (⟨(1-(s.2:ℝ))*(s.1:ℝ)+(s.2:ℝ)*cmmBit b,by
    have hb : 0 ≤ cmmBit b ∧ cmmBit b ≤ 1 := by cases b <;> norm_num [cmmBit]
    constructor
    · exact add_nonneg (mul_nonneg (sub_nonneg.mpr s.2.property.2) s.1.property.1) (mul_nonneg s.2.property.1 hb.1)
    · have h0 := mul_le_mul_of_nonneg_left s.1.property.2 (sub_nonneg.mpr s.2.property.2)
      have h1 := mul_le_mul_of_nonneg_left hb.2 s.2.property.1
      linarith⟩,
   ⟨(s.2:ℝ)/(1+s.2),by
     have h : 0 < 1+(s.2:ℝ) := by linarith [s.2.property.1]
     exact ⟨div_nonneg s.2.property.1 h.le,(div_le_iff₀ h).mpr (by linarith)⟩⟩)

private theorem cmmContUpdate (b : Bool) : Continuous (cmmUpdate b) := by
  have den (s : CmmSquare) : 1+(s.2:ℝ) ≠ 0 := ne_of_gt (by linarith [s.2.property.1])
  unfold cmmUpdate
  fun_prop (disch := first | exact den _ | exact den | positivity)

private noncomputable def cmmRun (w : List Bool) := w.foldl (fun s b => cmmUpdate b s) cmmStart

private theorem cmmInvariants (w : List Bool) :
    ((cmmRun w).1:ℝ)*w.length=w.count true ∧ ((cmmRun w).2:ℝ)*((w.length:ℝ)+1)=1 := by
  induction w using List.reverseRecOn with
  | nil => norm_num [cmmRun,cmmStart]
  | append_singleton w b ih =>
    obtain ⟨hm,ht⟩ := ih
    let m : ℝ := (cmmRun w).1
    let t : ℝ := (cmmRun w).2
    have tp : 0 < 1+t := by dsimp [t]; linarith [(cmmRun w).2.property.1]
    have f : cmmRun (w++[b])=cmmUpdate b (cmmRun w) := by simp [cmmRun,List.foldl_append]
    rw [f]
    simp only [List.length_append,List.length_singleton,Nat.cast_add,Nat.cast_one,List.count_append]
    change m*(w.length:ℝ)=(w.count true:ℝ) at hm
    change t*((w.length:ℝ)+1)=1 at ht
    constructor
    · change ((1-t)*m+t*cmmBit b)*((w.length:ℝ)+1) = (w.count true:ℝ)+([b].count true:ℝ)
      have hmt := congrArg (fun z : ℝ => m*z) ht
      cases b <;> simp [cmmBit] <;> nlinarith only [hm,ht,hmt]
    · change t/(1+t)*((w.length:ℝ)+1+1)=1
      rw [div_mul_eq_mul_div,div_eq_iff tp.ne']
      linarith only [ht]

/-- Continuous symbol updates on a compact square can compute every binary mean.
The reciprocal coordinate is persistent and supplies the next averaging weight. -/
theorem continuous_square_realization :
    ∃ (initial : Set.Icc (0:ℝ) 1 × Set.Icc (0:ℝ) 1)
      (step : Bool → (Set.Icc (0:ℝ) 1 × Set.Icc (0:ℝ) 1) → (Set.Icc (0:ℝ) 1 × Set.Icc (0:ℝ) 1)),
      (∀ b, Continuous (step b)) ∧ ∀ w : List Bool,
      ((w.foldl (fun s b => step b s) initial).1:ℝ) = (w.count true:ℝ)/(w.length:ℝ) := by
  refine ⟨cmmStart,cmmUpdate,cmmContUpdate,fun w => ?_⟩
  by_cases hw : w=[]
  · subst w; norm_num [cmmStart]
  · have hpos : 0 < w.length := List.length_pos_iff.mpr hw
    exact (eq_div_iff (show (w.length:ℝ) ≠ 0 by exact_mod_cast hpos.ne')).mpr (cmmInvariants w).1


end CompactMeanMemory

section UniversalIntervalMemory
open Set Topology

private abbrev UimI := Set.Icc (0:ℝ) 1
private abbrev UimBits := ℕ → Bool
private abbrev UimAddress := List Bool × ℕ

private def uimPack (table : List Bool → ℕ → Bool) (n : ℕ) : Bool :=
  match (Encodable.decode n : Option UimAddress) with
  | none => false
  | some (w,j) => table w j

@[simp] private theorem uimPack_get (g : List Bool → ℕ → Bool) (w : List Bool) (j : ℕ) :
    uimPack g (Encodable.encode (w,j))=g w j := by simp [uimPack]

private def uimShift (b : Bool) : C(UimBits,UimBits) where
  toFun x := uimPack (fun w j => x (Encodable.encode (b::w,j)))
  continuous_toFun := by
    apply continuous_pi
    intro n
    cases h : (Encodable.decode n : Option UimAddress) with
    | none => simpa [uimPack,h] using (continuous_const : Continuous (fun _ : UimBits => false))
    | some p => simpa [uimPack,h] using continuous_apply (Encodable.encode (b::p.1,p.2))

private def uimDigit (b : Bool) : Fin 2 := if b then 1 else 0
private def uimReadBits : C(UimBits,UimI) where
  toFun x := ⟨Real.ofDigits (fun j => uimDigit (x (Encodable.encode (([] : List Bool),j)))),
    Real.ofDigits_nonneg _,Real.ofDigits_le_one _⟩
  continuous_toFun := by
    apply Continuous.subtype_mk
    apply Real.continuous_ofDigits.comp
    exact continuous_pi fun j => (continuous_of_discreteTopology : Continuous uimDigit).comp
      (continuous_apply (Encodable.encode (([] : List Bool),j)))

private def uimOutputBits (x : UimI) (j : ℕ) : Bool :=
  if (x:ℝ)=1 then true else decide ((Real.digits (x:ℝ) 2 j).val=1)

private theorem uimOutput_exact (x : UimI) : Real.ofDigits (fun j => uimDigit (uimOutputBits x j))=(x:ℝ) := by
  by_cases h : (x:ℝ)=1
  · simpa [uimOutputBits,h,uimDigit] using Real.ofDigits_const_last_eq_one' (b:=2) (by decide)
  · have hx : (x:ℝ) ∈ Ico 0 1 := ⟨x.property.1,lt_of_le_of_ne x.property.2 h⟩
    have hd (j : ℕ) : uimDigit (uimOutputBits x j) = Real.digits (x:ℝ) 2 j := by
      simp only [uimOutputBits,h,if_false]
      generalize Real.digits (x:ℝ) 2 j = v
      fin_cases v <;> decide
    simp only [hd]
    exact Real.ofDigits_digits (by decide) hx

private def uimSeed (g : List Bool → UimI) := uimPack (fun w => uimOutputBits (g w))

private theorem uimShift_seed (g : List Bool → UimI) (b : Bool) :
    uimShift b (uimSeed g) = uimSeed (fun w => g (b::w)) := by
  funext n
  change uimPack _ n=uimPack _ n
  cases h : (Encodable.decode n : Option UimAddress) with
  | none => simp [uimPack,h]
  | some pair => simp [uimPack,h,uimSeed]

private theorem uimRead_seed (g : List Bool → UimI) : uimReadBits (uimSeed g) = g [] := by
  apply Subtype.ext
  change Real.ofDigits (fun j => uimDigit (uimPack _ (Encodable.encode (([] : List Bool),j)))) = _
  simpa only [uimPack_get] using uimOutput_exact (g [])

private theorem uimRun_seed (w : List Bool) (g : List Bool → UimI) :
    uimReadBits (w.foldl (fun s b => uimShift b s) (uimSeed g)) = g w := by
  induction w generalizing g with
  | nil => exact uimRead_seed g
  | cons b w ih => simpa only [List.foldl_cons,uimShift_seed] using ih (fun v => g (b::v))

private theorem uimLift_words {S T : Type*} (embed : S → T) (A : Bool → S → S) (B : Bool → T → T)
    (step : ∀ b x, embed (A b x)=B b (embed x)) (w : List Bool) (s : S) :
    embed (w.foldl (fun x b => A b x) s) = w.foldl (fun x b => B b x) (embed s) := by
  induction w generalizing s with
  | nil => rfl
  | cons b w ih => simpa only [List.foldl_cons,step] using ih (A b s)

/-- The symbol transitions and readout are fixed independently of the response
table. The initial point of the classical ternary Cantor set encodes that table. -/
theorem universal_cantor :
    ∃ (T : Bool → C(cantorSet,cantorSet)) (r : C(cantorSet,Set.Icc (0:ℝ) 1)),
    ∀ g : List Bool → Set.Icc (0:ℝ) 1, ∃ x : cantorSet, ∀ w : List Bool,
    r (w.foldl (fun s b => T b s) x) = g w := by
  let H := cantorSetHomeomorphNatToBool
  let home : C(cantorSet,UimBits) := ⟨H,H.continuous⟩
  let inv : C(UimBits,cantorSet) := ⟨H.symm,H.symm.continuous⟩
  let T (b : Bool) := inv.comp ((uimShift b).comp home)
  refine ⟨T,uimReadBits.comp home,fun g => ⟨H.symm (uimSeed g),fun w => ?_⟩⟩
  have transport := uimLift_words H.symm (fun b => uimShift b) (fun b => T b)
    (fun b x => by simp [T,home,inv]) w (uimSeed g)
  rw [←transport]
  simpa [home] using uimRun_seed w g

private def uimInclusion : cantorSet → UimI := Set.inclusion cantorSet_subset_unitInterval
private theorem uimClosed_inclusion : IsClosedEmbedding uimInclusion :=
  .inclusion cantorSet_subset_unitInterval (isClosed_cantorSet.preimage continuous_subtype_val)

private theorem uimExtend (g : C(cantorSet,UimI)) : ∃ G : C(UimI,UimI), ∀ x, G (uimInclusion x) = g x := by
  let g' : C(cantorSet,ℝ) := ⟨fun x => g x,continuous_subtype_val.comp g.continuous⟩
  obtain ⟨G,hG⟩ := g'.exists_extension' uimClosed_inclusion
  let clip : C(ℝ,UimI) := ⟨fun t => ⟨max 0 (min 1 t),le_max_left ..,max_le (by norm_num) (min_le_left ..)⟩,
    by fun_prop⟩
  refine ⟨clip.comp G,fun x => ?_⟩
  apply Subtype.ext
  have hg : G (uimInclusion x) = (g x:ℝ) := congrFun hG x
  change max 0 (min 1 (G (uimInclusion x))) = _
  rw [hg,min_eq_right (g x).property.2,max_eq_right (g x).property.1]

/-- One fixed pair of continuous interval self-maps and one fixed continuous
interval readout realize every bounded binary-word response as the uimSeed varies. -/
theorem universal_interval :
    ∃ (T : Bool → C(Set.Icc (0:ℝ) 1,Set.Icc (0:ℝ) 1)) (r : C(Set.Icc (0:ℝ) 1,Set.Icc (0:ℝ) 1)),
    ∀ g : List Bool → Set.Icc (0:ℝ) 1, ∃ x : Set.Icc (0:ℝ) 1, ∀ w : List Bool,
    r (w.foldl (fun s b => T b s) x) = g w := by
  obtain ⟨A,R,universality⟩ := universal_cantor
  let embed : C(cantorSet,UimI) := ⟨uimInclusion,uimClosed_inclusion.continuous⟩
  choose B hB using fun b => uimExtend (embed.comp (A b))
  obtain ⟨G,hG⟩ := uimExtend R
  refine ⟨B,G,fun g => ?_⟩
  obtain ⟨s,hs⟩ := universality g
  refine ⟨uimInclusion s,fun w => ?_⟩
  rw [←uimLift_words uimInclusion (fun b => A b) (fun b => B b) (fun b x => (hB b x).symm) w s,hG,hs]


end UniversalIntervalMemory

section LipschitzIntervalMemory

private abbrev LimI := Set.Icc (0 : ℝ) 1

/-- Independent binary answers require a separated seed for every labeling. -/
theorem labeled_query_packing {ι : Type*} [Fintype ι] (F : ι → LimI → ℝ) (K : NNReal)
    (e : ℝ) (he : e < 1/2) (hlip : ∀ i, LipschitzWith K (F i))
    (hall : ∀ t : ι → Bool, ∃ x, ∀ i, |F i x - (if t i then 1 else 0)| ≤ e) :
    ((2 : ℝ)^(Fintype.card ι)-1)*(1-2*e) ≤ K := by
  classical
  choose seed hseed using hall
  have sep {t u : ι → Bool} (htu : t ≠ u) :
      1-2*e ≤ (K:ℝ) * dist (seed t) (seed u) := by
    obtain ⟨i,hi⟩ := Function.ne_iff.mp htu
    have ht := abs_le.mp (hseed t i)
    have hu := abs_le.mp (hseed u i)
    have hdiff := abs_le.mp (show |F i (seed t)-F i (seed u)| ≤ _ from
      (hlip i).dist_le_mul _ _)
    cases h₁ : t i <;> cases h₂ : u i <;> simp [h₁,h₂] at hi ht hu <;> linarith
  have inj : Function.Injective seed := by
    intro t u h
    by_contra hne
    have d := sep hne
    rw [h,dist_self,mul_zero] at d
    linarith
  let seeds := Finset.univ.image seed
  let N := 2^(Fintype.card ι)
  have hc : seeds.card = N := by simp [seeds, Finset.card_image_of_injective _ inj,N]
  let ordered := seeds.orderEmbOfFin hc
  have gap {i j : Fin N} (hij : i < j) :
      1-2*e ≤ (K:ℝ) * ((ordered j : ℝ)-(ordered i : ℝ)) := by
    have from_table (a : Fin N) : ∃ t, seed t = ordered a := by
      obtain ⟨t,_,ht⟩ := Finset.mem_image.mp (seeds.orderEmbOfFin_mem hc a)
      exact ⟨t,ht⟩
    obtain ⟨t,ht⟩ := from_table i
    obtain ⟨u,hu⟩ := from_table j
    have neq : t ≠ u := by
      intro eq
      exact (ordered.strictMono hij).ne (ht.symm.trans (eq ▸ hu))
    have bound := sep neq
    rw [ht,hu] at bound
    simpa [Subtype.dist_eq, Real.dist_eq, abs_of_nonpos (sub_nonpos.mpr
      (show (ordered i : ℝ) ≤ (ordered j : ℝ) from ordered.monotone hij.le)),
      neg_sub] using bound
  have partial_sum (i : ℕ) (hi : i < N) :
      (i:ℝ)*(1-2*e) ≤ (K:ℝ) * (ordered ⟨i,hi⟩ : ℝ) := by
    induction i with
    | zero => simpa using mul_nonneg K.property (ordered ⟨0,hi⟩).property.1
    | succ i ih =>
      have prev := ih (by omega)
      have next := @gap ⟨i,by omega⟩ ⟨i+1,hi⟩ (by exact Nat.lt_succ_self i)
      push_cast
      linarith
  have hN : 0 < N := pow_pos (by decide) _
  have top := partial_sum (N-1) (by omega)
  have last := (ordered ⟨N-1,by omega⟩).property.2
  have room := mul_le_mul_of_nonneg_left last K.property
  rw [Nat.cast_sub (by omega : 1 ≤ N), Nat.cast_one] at top
  simpa [N] using top.trans (by simpa using room)

/-- The depth-h roster contains all 2^h binary words. -/
theorem depth_lipschitz_cost (h : ℕ) (T : Bool → LimI → LimI) (r : LimI → ℝ)
    (L D : NNReal) (e : ℝ) (he : e < 1/2) (hT : ∀ b, LipschitzWith L (T b))
    (hr : LipschitzWith D r) (hall : ∀ t : (Fin h → Bool) → Bool, ∃ x, ∀ w,
      |r ((List.ofFn w).foldl (fun s b => T b s) x) - (if t w then 1 else 0)| ≤ e) :
    ((2:ℝ)^(2^h:ℕ)-1)*(1-2*e) ≤ (D:ℝ)*(L:ℝ)^h := by
  have run (w : List Bool) :
      LipschitzWith (L^w.length) (fun x => w.foldl (fun s b => T b s) x) := by
    induction w with
    | nil =>
      change LipschitzWith (L^0) (@id LimI)
      rw [pow_zero]
      exact LipschitzWith.id
    | cons b w ih => simpa [pow_succ,Function.comp_def] using ih.comp (hT b)
  have hw (w : Fin h → Bool) : LipschitzWith (D*L^h)
      (fun x => r ((List.ofFn w).foldl (fun s b => T b s) x)) := by
    simpa [Function.comp_def] using hr.comp (run (List.ofFn w))
  simpa using labeled_query_packing _ _ e he hw hall

private theorem limLargeDepth (p q : ℕ) : ∃ h : ℕ, q+p*h < 2^h := by
  let k := 2*(p+q+1)
  refine ⟨k+k,?_⟩
  have hk := k.lt_two_pow_self
  have sq := Nat.mul_le_mul (Nat.succ_le_of_lt hk) (Nat.succ_le_of_lt hk)
  rw [pow_add]
  apply lt_of_lt_of_le _ sq
  dsimp [k]
  nlinarith

/-- Every fixed Lipschitz interval machine misses a binary table on some depth
at every prescribed uniform error strictly below one half. -/
theorem misses_binary_table (T : Bool → LimI → LimI) (r : LimI → ℝ) (L D : NNReal)
    (e : ℝ) (he : e < 1/2) (hT : ∀ b, LipschitzWith L (T b)) (hr : LipschitzWith D r) :
    ∃ h : ℕ, ∃ t : (Fin h → Bool) → Bool, ∀ x, ∃ w,
      e < |r ((List.ofFn w).foldl (fun s b => T b s) x) - (if t w then 1 else 0)| := by
  classical
  obtain ⟨p,hp⟩ := pow_unbounded_of_one_lt (L:ℝ) (by norm_num : (1:ℝ) < 2)
  let gap := 1-2*e
  have hg : 0 < gap := by dsimp [gap]; linarith
  obtain ⟨q,hq⟩ := pow_unbounded_of_one_lt ((D:ℝ)/gap+1) (by norm_num : (1:ℝ) < 2)
  obtain ⟨h,hh⟩ := limLargeDepth p q
  by_contra! hall
  have lower := depth_lipschitz_cost h T r L D e he hT hr (hall h)
  have upper : (D:ℝ)*(L:ℝ)^h ≤ ((2:ℝ)^q-1)*gap*((2:ℝ)^p)^h := by
    have hD : (D:ℝ) ≤ ((2:ℝ)^q-1)*gap := (div_le_iff₀ hg).mp (by linarith)
    exact mul_le_mul hD (pow_le_pow_left₀ L.property hp.le _) (pow_nonneg L.property _)
      (le_trans D.property hD)
  have mult : 1 ≤ ((2:ℝ)^p)^h := one_le_pow₀ (one_le_pow₀ (by norm_num) ) 
  have combine : (2:ℝ)^q * ((2:ℝ)^p)^h < 2^(2^h:ℕ) := by
    rw [←pow_mul,←pow_add]
    exact pow_lt_pow_right₀ (by norm_num) hh
  have smaller := mul_lt_mul_of_pos_right combine hg
  have absorb := mul_le_mul_of_nonneg_right mult hg.le
  change ((2:ℝ)^(2^h:ℕ)-1)*gap ≤ _ at lower
  linarith only [lower, upper, smaller, absorb]


end LipschitzIntervalMemory

/-! ## Part III — Hankel, Quadrature, Cauchy Certificates & Relative Frontiers (Foundations) -/

section QuadratureFoundations
open Polynomial Matrix Finset Set MeasureTheory

section HankelAndHilbertPreliminaries

/-- Word transition map for a switched linear system `T : α → V →ₗ[K] V`. -/
def wordMap {K α : Type} [Field K] {V : Type*} [AddCommGroup V] [Module K V]
    (T : α → V →ₗ[K] V) : List α → (V →ₗ[K] V)
  | [] => LinearMap.id
  | a :: w => (wordMap T w).comp (T a)

private theorem wordMap_append {K α : Type} [Field K] {V : Type*} [AddCommGroup V] [Module K V]
    (T : α → V →ₗ[K] V) (u v : List α) (x : V) :
    wordMap T (u ++ v) x = wordMap T v (wordMap T u x) := by
  induction u generalizing x with
  | nil => rfl
  | cons a u ih => exact ih (T a x)

/-- Exact scalar output of a width-`r` linear machine after reading word `w`. -/
def hankelResponse {K α : Type} [Field K] {r : ℕ}
    (x : Fin r → K) (T : α → (Fin r → K) →ₗ[K] (Fin r → K)) (o : (Fin r → K) →ₗ[K] K)
    (w : List α) : K :=
  o (wordMap T w x)

/-- Square Hankel block indexed by suffixes `s` (rows) and prefixes `p` (columns). -/
def hankelBlock {K α : Type} [Field K] {r : ℕ}
    (f : List α → K) (p s : Fin r → List α) : Matrix (Fin r) (Fin r) K :=
  Matrix.of fun i j => f (p j ++ s i)

private def hankelObserve {K α : Type} [Field K] {r n : ℕ}
    (T : α → (Fin n → K) →ₗ[K] (Fin n → K)) (o : (Fin n → K) →ₗ[K] K)
    (s : Fin r → List α) : (Fin n → K) →ₗ[K] (Fin r → K) :=
  LinearMap.pi fun i => o.comp (wordMap T (s i))

private theorem hankelObserve_col {K α : Type} [Field K] {r n : ℕ}
    (x : Fin n → K) (T : α → (Fin n → K) →ₗ[K] (Fin n → K)) (o : (Fin n → K) →ₗ[K] K)
    (p s : Fin r → List α) (j : Fin r) :
    hankelObserve T o s (wordMap T (p j) x) = (hankelBlock (hankelResponse x T o) p s).col j := by
  funext i
  exact congrArg o (wordMap_append T (p j) (s i) x).symm

/-- An invertible `r × r` Hankel minor certifies hidden state dimension `r ≤ n`. -/
theorem width_ge_of_invertible_block {K α : Type} [Field K] {r n : ℕ}
    (x : Fin n → K) (T : α → (Fin n → K) →ₗ[K] (Fin n → K)) (o : (Fin n → K) →ₗ[K] K)
    (p s : Fin r → List α) (hd : (hankelBlock (hankelResponse x T o) p s).det ≠ 0) :
    r ≤ n := by
  have hstates : LinearIndependent K (fun i => wordMap T (p i) x) := by
    apply LinearIndependent.of_comp (hankelObserve T o s)
    simpa only [Function.comp_def, hankelObserve_col] using
      Matrix.linearIndependent_cols_of_det_ne_zero hd
  simpa using hstates.fintype_card_le_finrank

private theorem wordMap_apply {K α : Type} [Field K] {V : Type*} [AddCommGroup V] [Module K V]
    (T : α → V →ₗ[K] V) (w : List α) (x : V) :
    wordMap T w x = w.foldl (fun z a => T a z) x := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih => exact ih (T a x)
/-- Uniform-logit single-needle attention output `1 / (k + 1)`. -/
def needleOutput (β : ℝ) (k : ℕ) : ℝ :=
  ∑ j : Fin (k + 1), softmax β (fun _ => 0) j * (if j = 0 then 1 else 0)

theorem needleOutput_eq (β : ℝ) (k : ℕ) : needleOutput β k = 1 / ((k : ℝ) + 1) := by
  simp [needleOutput, softmax, mul_ite]

/-- Shifted `r × r` Hilbert matrix `H_{i,j} = 1 / (i + a + j)`. -/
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

private theorem width_ge_of_needle_prefix {n r : ℕ} (x : Fin n → ℝ)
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

private def seqWindow {n : ℕ} (f : ℕ → ℝ) (k : ℕ) (i : Fin n) := f (k + i.val)

private theorem realizes_two_windows (r : ℕ) (hr : 0 < r) (f : ℕ → ℝ)
    (hi : LinearIndependent ℝ (fun j : Fin r => seqWindow (n := r) f j.val)) :
    ∃ (x : Fin r → ℝ) (A : (Fin r → ℝ) →ₗ[ℝ] (Fin r → ℝ)) (o : (Fin r → ℝ) →ₗ[ℝ] ℝ),
      ∀ k < 2 * r, o ((A ^ k) x) = f k := by
  let b := basisOfLinearIndependentOfCardEqFinrank' _ hi (by simp)
  have hb (i : Fin r) : b i = seqWindow f i.val :=
    congrFun (coe_basisOfLinearIndependentOfCardEqFinrank' _ hi (by simp)) i
  let A : (Fin r → ℝ) →ₗ[ℝ] (Fin r → ℝ) := b.constr ℝ (fun i => seqWindow f (i.val + 1))
  have hA (i : Fin r) : A (seqWindow f i.val) = seqWindow f (i.val + 1) := by
    rw [← hb]; exact b.constr_basis ..
  have hstate (k : ℕ) (hk : k ≤ r) : (A ^ k) (seqWindow f 0) = seqWindow f k := by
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
    simp only [seqWindow]
    congr 1
    omega
  have hread (k : ℕ) (i : Fin r) (hk : i.val + k < r) (v : Fin r → ℝ) :
      (A ^ k) v i = v ⟨i.val + k, hk⟩ := by
    induction k generalizing i with
    | zero => rfl
    | succ k ih =>
      rw [pow_succ', Module.End.mul_apply, hshift i ⟨i.val + 1, by omega⟩ rfl,
        ih _ (by dsimp; omega)]
      congr 1; apply Fin.ext; dsimp; omega
  let first : Fin r := ⟨0, hr⟩
  refine ⟨seqWindow f 0, A, LinearMap.proj first, fun k hk => ?_⟩
  change (A ^ k) (seqWindow f 0) first = f k
  by_cases hkr : k ≤ r
  · simp [hstate k hkr, seqWindow, first]
  · obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le (show r ≤ k by omega)
    rw [add_comm r d, pow_add, Module.End.mul_apply, hstate r le_rfl, hread d first
      (by dsimp [first]; omega)]
    simp [seqWindow, first, Nat.add_comm]

theorem width_r_matches_two_r_outputs (r : ℕ) (hr : 0 < r) (β : ℝ) :
    ∃ (x : Fin r → ℝ) (A : (Fin r → ℝ) →ₗ[ℝ] (Fin r → ℝ)) (o : (Fin r → ℝ) →ₗ[ℝ] ℝ),
      ∀ k < 2 * r, o ((A ^ k) x) = needleOutput β k := by
  apply realizes_two_windows r hr
  have hcol := Matrix.linearIndependent_cols_of_det_ne_zero (hilbert_det_ne_zero r 1 zero_lt_one)
  have heq : (fun j : Fin r => seqWindow (n := r) (needleOutput β) j.val) = (hilbert r 1).col := by
    funext j i
    change needleOutput β (j.val + i.val) = 1 / ((i.val : ℝ) + (1 + (j.val : ℝ)))
    rw [needleOutput_eq]; push_cast; ring
  rw [heq]; exact hcol

def FitsExactPrefix (L n : ℕ) (β : ℝ) : Prop :=
  ∃ (x : Fin n → ℝ) (A : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ),
    ∀ k < L, o ((A ^ k) x) = needleOutput β k

theorem least_width (L : ℕ) (hL : 0 < L) (β : ℝ) :
    IsLeast {n | FitsExactPrefix L n β} ((L + 1) / 2) := by
  let r := (L + 1) / 2
  have hr : 0 < r := by dsimp [r]; omega
  constructor
  · obtain ⟨x, A, o, h⟩ := width_r_matches_two_r_outputs r hr β
    exact ⟨x, A, o, fun k hk => h k (by dsimp [r]; omega)⟩
  · rintro n ⟨x, A, o, h⟩
    apply width_ge_of_needle_prefix x A o β
    intro k hk
    exact h k (by omega)

private theorem det_ne_zero_of_null {r : ℕ} (A : Matrix (Fin r) (Fin r) ℝ)
    (h : ∀ x, A *ᵥ x = 0 → x = 0) : A.det ≠ 0 := by
  apply isUnit_iff_ne_zero.mp
  apply (Matrix.isUnit_iff_isUnit_det _).mp
  apply Matrix.linearIndependent_cols_iff_isUnit.mp
  apply Matrix.mulVec_injective_iff.mp
  change Function.Injective A.mulVecLin
  exact LinearMap.ker_eq_bot.mp (Matrix.ker_mulVecLin_eq_bot_iff.mpr h)

private theorem abs_mulVec_le {r : ℕ} (M : Matrix (Fin r) (Fin r) ℝ) (x : Fin r → ℝ)
    (i : Fin r) : |(M *ᵥ x) i| ≤ ∑ j, |M i j| * |x j| := by
  simpa [Matrix.mulVec, dotProduct, abs_mul] using
    Finset.abs_sum_le_sum_abs (fun j => M i j * x j) Finset.univ

theorem det_ne_zero_of_inverse_budget {r : ℕ} (H R A : Matrix (Fin r) (Fin r) ℝ)
    (hR : R * H = 1) (δ : ℝ) (_hδ : 0 ≤ δ) (he : ∀ i j, |H i j - A i j| ≤ δ)
    (hsmall : δ * (∑ i, ∑ j, |R i j|) < 1) : A.det ≠ 0 := by
  apply det_ne_zero_of_null A
  intro x hx
  let L := ∑ j, |x j|
  have hy (i : Fin r) : |(H *ᵥ x) i| ≤ δ * L := by
    have hEq : (H - A) *ᵥ x = H *ᵥ x := by simp [Matrix.sub_mulVec, hx]
    rw [← hEq]
    refine (abs_mulVec_le _ _ i).trans ?_
    rw [show δ * L = ∑ j, δ * |x j| from Finset.mul_sum ..]
    exact Finset.sum_le_sum fun j _ => mul_le_mul_of_nonneg_right (he i j) (abs_nonneg _)
  have hxEq : R *ᵥ (H *ᵥ x) = x := by rw [Matrix.mulVec_mulVec, hR, Matrix.one_mulVec]
  have hL : L ≤ (∑ i, ∑ j, |R i j|) * (δ * L) := by
    rw [Finset.sum_mul]
    apply Finset.sum_le_sum
    intro i _
    rw [← congrFun hxEq i, Finset.sum_mul]
    exact (abs_mulVec_le _ _ i).trans (Finset.sum_le_sum fun j _ =>
      mul_le_mul_of_nonneg_left (hy j) (abs_nonneg _))
  have hzero : L ≤ 0 := by
    by_contra! hpos
    linarith [mul_lt_mul_of_pos_right hsmall hpos,
      show (∑ i, ∑ j, |R i j|) * (δ * L) = δ * (∑ i, ∑ j, |R i j|) * L by ring]
  funext i
  apply abs_nonpos_iff.mp
  exact (Finset.single_le_sum (fun j _ => abs_nonneg (x j)) (Finset.mem_univ i)).trans hzero

theorem signed_rank_one_singular {r : ℕ} (H R : Matrix (Fin r) (Fin r) ℝ)
    (s : Fin r → ℝ) (hR : H * R = 1)
    (hsg : ∀ i j, s i * R i j * s j = |R i j|) (hpos : 0 < ∑ i, ∑ j, |R i j|) :
    (H - ((∑ i, ∑ j, |R i j|)⁻¹) • Matrix.vecMulVec s s).det = 0 := by
  let S := ∑ i, ∑ j, |R i j|
  let u := R *ᵥ s
  have hsu : dotProduct s u = S := by
    unfold S u dotProduct Matrix.mulVec
    simp only [dotProduct, Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by
      simpa only [mul_assoc] using hsg i j
  have hu : u ≠ 0 := by
    intro h; rw [h, dotProduct_zero] at hsu; exact hpos.ne hsu
  have hHu : H *ᵥ u = s := by
    dsimp [u]; rw [Matrix.mulVec_mulVec, hR, Matrix.one_mulVec]
  have hout : (Matrix.vecMulVec s s) *ᵥ u = S • s := by
    ext i
    change (∑ j, (s i * s j) * u j) = S * s i
    rw [← hsu, mul_comm (dotProduct _ _) _, dotProduct, Finset.mul_sum]
    exact Finset.sum_congr rfl fun j _ => mul_assoc ..
  have hnull : (H - S⁻¹ • Matrix.vecMulVec s s) *ᵥ u = 0 := by
    rw [Matrix.sub_mulVec, Matrix.smul_mulVec, hout, smul_smul, inv_mul_cancel₀ hpos.ne',
      one_smul, hHu, sub_self]
  by_contra hdet
  have hinj := Matrix.mulVec_injective_iff.mpr (Matrix.linearIndependent_cols_of_det_ne_zero hdet)
  exact hu (hinj (hnull.trans (Matrix.mulVec_zero _).symm))

theorem width_ge_of_approximate_needle {n r : ℕ} (x : Fin n → ℝ)
    (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ) (β δ : ℝ)
    (hδ : 0 ≤ δ) (hbudget : δ * (∑ i, ∑ j, |(hilbert r 1)⁻¹ i j|) < 1)
    (hfit : ∀ k ≤ 2 * r - 2, |needleOutput β k - o ((T ^ k) x)| ≤ δ) : r ≤ n := by
  let p (i : Fin r) := List.replicate i.val ()
  apply width_ge_of_invertible_block x (fun _ : Unit => T) o p p
  apply det_ne_zero_of_inverse_budget (hilbert r 1) (hilbert r 1)⁻¹ _
    (Matrix.nonsing_inv_mul _ (isUnit_iff_ne_zero.mpr (hilbert_det_ne_zero _ _ zero_lt_one)))
    δ hδ _ hbudget
  intro i j
  have h := hfit (j.val + i.val) (by have := i.isLt; have := j.isLt; omega)
  rw [needleOutput_eq] at h
  change |1 / ((i.val : ℝ) + (1 + (j.val : ℝ))) -
    o (wordMap (fun _ : Unit => T) (List.replicate j.val () ++ List.replicate i.val ()) x)| ≤ δ
  rw [← List.replicate_add, unary_word_power]
  simpa only [Nat.cast_add, add_comm, add_left_comm, add_assoc] using h

theorem alternating_hilbert_singular {r : ℕ} (R : Matrix (Fin r) (Fin r) ℝ)
    (hR : hilbert r 1 * R = 1)
    (hs : ∀ i j, (-1 : ℝ) ^ i.val * R i j * (-1) ^ j.val = |R i j|)
    (hp : 0 < ∑ i, ∑ j, |R i j|) :
    (Matrix.of fun i j : Fin r => hilbert r 1 i j -
      (-1 : ℝ) ^ (i.val + j.val) / (∑ i, ∑ j, |R i j|)).det = 0 := by
  have h := signed_rank_one_singular _ _ (fun i : Fin r => (-1 : ℝ) ^ i.val) hR hs hp
  convert h using 2
  ext i j
  simp [Matrix.vecMulVec, pow_add, div_eq_mul_inv, mul_comm]

end HankelAndHilbertPreliminaries

section RectangularCauchyNodeGrid

variable {L : ℕ}

/-- Sparse geometric-scale integer Cauchy node `4^s * (q + t)`. -/
def node (q : ℕ) (i : Fin L × Fin q) : ℕ := 4 ^ i.1.val * (q + i.2.val)

theorem node_pos (q : ℕ) (hq : 0 < q) (i : Fin L × Fin q) : 0 < node q i := by
  unfold node; positivity

theorem node_le (q : ℕ) (_hq : 0 < q) (i : Fin L × Fin q) : node q i ≤ 4 ^ L * (2 * q) :=
  Nat.mul_le_mul (Nat.pow_le_pow_right (by decide) i.1.isLt.le) (by have := i.2.isLt; omega)

private theorem scale_lt (q : ℕ) (_hq : 0 < q) {i j : Fin L × Fin q} (h : i.1 < j.1) :
    node q i < node q j := by
  have hp : 4 ^ (i.1.val + 1) ≤ 4 ^ j.1.val := Nat.pow_le_pow_right (by decide) h
  have hi := i.2.isLt
  calc node q i < 4 ^ i.1.val * (4 * q) := Nat.mul_lt_mul_of_pos_left (by omega) (by positivity)
       _ = 4 ^ (i.1.val + 1) * q := by rw [pow_succ]; ring
       _ ≤ node q j := Nat.mul_le_mul hp (by omega)

theorem node_injective (q : ℕ) (hq : 0 < q) : Function.Injective (node (L := L) q) := by
  rintro ⟨b, t⟩ ⟨c, u⟩ eq
  rcases lt_trichotomy b c with h | rfl | h
  · exact False.elim ((scale_lt q hq (i := (b, t)) (j := (c, u)) h).ne eq)
  · simp only [node, Nat.mul_right_inj (show (4 : ℕ) ^ b.val ≠ 0 by positivity),
      Nat.add_right_inj] at eq
    exact Prod.ext rfl (Fin.ext eq)
  · exact False.elim ((scale_lt q hq (i := (c, u)) (j := (b, t)) h).ne eq.symm)

private def profile (g : ℕ → ℝ) (t j : ℕ) : ℝ :=
  if j < t then g (t - 1 - j) else if t < j then g (j - 1 - t) else 1

private theorem profile_nonneg {g : ℕ → ℝ} (hg : ∀ k, 0 ≤ g k) (t j : ℕ) :
    0 ≤ profile g t j := by unfold profile; split_ifs <;> first | exact hg _ | norm_num

private theorem profile_prod {g : ℕ → ℝ} (hg : ∀ k, 0 ≤ g k) {q : ℕ} (t : Fin q) (M : ℝ)
    (hm : ∀ k ≤ q, (∏ j ∈ Finset.range k, g j) ≤ M) :
    (∏ j : Fin q, profile g t.val j.val) ≤ M ^ 2 := by
  let k := q - (t.val + 1)
  have eq : t.val + 1 + k = q := by dsimp [k]; omega
  have left : (∏ j ∈ Finset.range t.val, profile g t.val j) = ∏ j ∈ Finset.range t.val, g j := by
    rw [← Finset.prod_range_reflect g t.val]
    exact Finset.prod_congr rfl (fun j hj => by simp [profile, Finset.mem_range.mp hj])
  have right : (∏ j ∈ Finset.range k, profile g t.val (t.val + 1 + j)) = ∏ j ∈ Finset.range k, g j := by
    apply Finset.prod_congr rfl
    intro j _
    simp [profile, show ¬ t.val + 1 + j < t.val by omega, show t.val < t.val + 1 + j by omega]
  rw [Fin.prod_univ_eq_prod_range (profile g t.val), ← congrArg Finset.range eq,
    Finset.prod_range_add, Finset.prod_range_succ,
    left, right, show profile g t.val t.val = 1 by simp [profile], mul_one, pow_two]
  exact mul_le_mul (hm _ t.isLt.le) (hm k (by omega))
    (Finset.prod_nonneg (fun i _ => hg i))
    (le_trans (Finset.prod_nonneg (fun i _ => hg i)) (hm t.val t.isLt.le))

private def near (q k : ℕ) : ℝ := (4 * q + k + 1 : ℝ) / (k + 1)

private theorem near_product (q k : ℕ) :
    (∏ j ∈ Finset.range k, near q j) = ((4 * q + k).choose k : ℝ) := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [Finset.prod_range_succ, ih, near, ← mul_div_assoc]
    apply (div_eq_iff (by positivity)).mpr
    have h := Nat.add_one_mul_choose_eq (4 * q + k) k
    exact_mod_cast (by simpa [Nat.mul_comm] using h :
      (4 * q + k).choose k * (4 * q + k + 1) = (4 * q + k + 1).choose (k + 1) * (k + 1))

private theorem near_side (q k : ℕ) (hk : k ≤ q) :
    (∏ j ∈ Finset.range k, near q j) ≤ (2 : ℝ) ^ (5 * q) := by
  rw [near_product]
  exact_mod_cast (Nat.choose_le_two_pow (4 * q + k) k).trans (Nat.pow_le_pow_right (by decide) (by omega))

private def potential (k : ℕ) : ℝ := 1 - 2 / (4 : ℝ) ^ (k + 1)
private def far (k : ℕ) : ℝ := (potential (k + 1) / potential k) ^ 3

private theorem pow_four (k : ℕ) : 4 ≤ (4 : ℝ) ^ (k + 1) := by
  simpa using (pow_le_pow_right₀ (a := (4 : ℝ)) (by norm_num) (show 1 ≤ k + 1 by omega))

private theorem potential_pos (k : ℕ) : 0 < potential k := by
  have h := pow_four k
  unfold potential
  have := (div_lt_one (by positivity : (0 : ℝ) < 4 ^ (k + 1))).mpr (by linarith : (2 : ℝ) < 4 ^ (k + 1))
  linarith

private theorem far_side (k : ℕ) : (∏ j ∈ Finset.range k, far j) ≤ 8 := by
  have telescopes (l : ℕ) : (∏ j ∈ Finset.range l, far j) = (potential l / potential 0) ^ 3 := by
    induction l with
    | zero => simp [(potential_pos 0).ne']
    | succ l ih =>
      rw [Finset.prod_range_succ, ih, far, ← mul_pow]
      field_simp [(potential_pos l).ne', (potential_pos 0).ne']
  rw [telescopes]
  have hp : potential k ≤ 1 := sub_le_self _ (by positivity)
  have hzero : potential 0 = 1 / 2 := by norm_num [potential]
  rw [hzero]
  calc (potential k / (1 / 2)) ^ 3 ≤ (2 : ℝ) ^ 3 :=
        pow_le_pow_left₀ (by have := potential_pos k; positivity) (by linarith) 3
       _ = 8 := by norm_num

private def nodeRatio (q : ℕ) (i j : Fin L × Fin q) : ℝ :=
  ((node q i : ℝ) + (node q j : ℝ)) / |(node q i : ℝ) - (node q j : ℝ)|

private theorem nodeRatio_comm (q : ℕ) (i j : Fin L × Fin q) : nodeRatio q i j = nodeRatio q j i := by
  unfold nodeRatio; rw [add_comm, abs_sub_comm]

private theorem same_scale_ratio (q : ℕ) (b : Fin L) (t u : Fin q) (h : t < u) :
    nodeRatio q (b, t) (b, u) ≤ near q (u.val - 1 - t.val) := by
  let k := u.val - 1 - t.val
  have hu : (u.val : ℝ) = t.val + ((k : ℝ) + 1) := by
    exact_mod_cast (show u.val = t.val + (k + 1) by dsimp [k]; have := h; omega)
  have ht : (t.val : ℝ) ≤ q := by exact_mod_cast t.isLt.le
  have hA : 0 < (4 : ℝ) ^ b.val := by positivity
  have hk : 0 < (k : ℝ) + 1 := by positivity
  change ((node q (b, t) : ℝ) + (node q (b, u) : ℝ)) / |(node q (b, t) : ℝ) - (node q (b, u) : ℝ)| ≤ near q k
  simp only [node, Nat.cast_mul, Nat.cast_pow, Nat.cast_ofNat, Nat.cast_add, near]
  rw [hu, show (4 : ℝ) ^ b.val * (q + t.val) - 4 ^ b.val * (q + (t.val + (k + 1))) =
    -(4 ^ b.val * (k + 1)) by ring, abs_neg, abs_of_pos (mul_pos hA hk)]
  apply (div_le_div_iff₀ (mul_pos hA hk) hk).mpr
  have hh : 2 * ((q : ℝ) + t.val) ≤ 4 * q := by linarith
  have hmul := mul_le_mul_of_nonneg_left hh (mul_nonneg hA.le hk.le)
  linarith only [hmul]

private theorem far_scalar (k : ℕ) : let x := (4 : ℝ) ^ (k + 1); (x + 2) / (x - 2) ≤ far k := by
  let x := (4 : ℝ) ^ (k + 1)
  have hx : 4 ≤ x := pow_four k
  have hden : 0 < x - 2 := by linarith
  let z := (3 : ℝ) / (2 * (x - 2))
  have hz : 0 < z := by dsimp [z]; positivity
  have hpot : potential (k + 1) / potential k = 1 + z := by
    change (1 - 2 / ((4 : ℝ) ^ ((k + 1) + 1))) / (1 - 2 / x) = 1 + 3 / (2 * (x - 2))
    rw [pow_succ]
    change (1 - 2 / (x * 4)) / (1 - 2 / x) = _
    field_simp; ring
  change (x + 2) / (x - 2) ≤ (potential (k + 1) / potential k) ^ 3
  rw [hpot]
  have three : (x + 2) / (x - 2) ≤ 1 + 3 * z := by dsimp [z]; field_simp; linarith
  exact three.trans (by nlinarith [sq_nonneg z, pow_nonneg hz.le 3])

private theorem cross_scale_ratio (q : ℕ) (hq : 0 < q) (b c : Fin L) (t u : Fin q) (h : b < c) :
    nodeRatio q (b, t) (c, u) ≤ far (c.val - 1 - b.val) := by
  let k := c.val - 1 - b.val
  let x := (4 : ℝ) ^ (k + 1)
  let small : ℝ := node q (b, t)
  let big : ℝ := node q (c, u)
  have hgap : b.val + (k + 1) = c.val := by dsimp [k]; have := h; omega
  have hx : 4 ≤ x := pow_four k
  have hbig : small < big := by
    dsimp [small, big]; exact_mod_cast scale_lt q hq (i := (b, t)) (j := (c, u)) h
  have htwo : x * small ≤ 2 * big := by
    change (4 : ℝ) ^ (k + 1) * (node q (b, t) : ℝ) ≤ 2 * (node q (c, u) : ℝ)
    simp only [node, Nat.cast_mul, Nat.cast_pow, Nat.cast_ofNat, Nat.cast_add]
    rw [show (4 : ℝ) ^ c.val = 4 ^ b.val * 4 ^ (k + 1) by rw [← hgap, pow_add] ]
    have ht : (t.val : ℝ) ≤ q := by exact_mod_cast t.isLt.le
    have hu : (0 : ℝ) ≤ u.val := by positivity
    have hmul := mul_le_mul_of_nonneg_left (by linarith : (q : ℝ) + t.val ≤ 2 * (q + u.val))
      (show 0 ≤ (4 : ℝ) ^ b.val * 4 ^ (k + 1) by positivity)
    linarith only [hmul]
  apply le_trans _ (far_scalar k)
  change (small + big) / |small - big| ≤ (x + 2) / (x - 2)
  rw [abs_of_neg (sub_neg.mpr hbig)]
  apply (div_le_div_iff₀ (by linarith) (by linarith)).mpr
  linarith only [htwo]

/-- Uniform product control over any number of geometric scales carrying `q` offsets each. -/
theorem node_ratio_product_le (q : ℕ) (hq : 0 < q) (i : Fin L × Fin q) :
    (∏ j ∈ Finset.univ.erase i, (((node q i : ℝ) + (node q j : ℝ)) /
      |(node q i : ℝ) - (node q j : ℝ)|)) ≤ (2 : ℝ) ^ (18 * q) := by
  classical
  rcases i with ⟨b, t⟩
  let within (j : Fin L × Fin q) := if j.1 = b then profile (near q) t.val j.2.val else 1
  let apart (j : Fin L × Fin q) := profile far b.val j.1.val
  have hn (k : ℕ) : 0 ≤ near q k := by unfold near; positivity
  have hf (k : ℕ) : 0 ≤ far k := by
    unfold far; have := potential_pos k; have := potential_pos (k + 1); positivity
  have hA (j : Fin L × Fin q) : 0 ≤ apart j := profile_nonneg hf _ _
  have diag : within (b, t) * apart (b, t) = 1 := by simp [within, apart, profile]
  have entry (j : Fin L × Fin q) (hne : j ≠ (b, t)) : nodeRatio q (b, t) j ≤ within j * apart j := by
    rcases j with ⟨c, u⟩
    rcases lt_trichotomy b c with h | rfl | h
    · simpa [within, apart, profile, h.ne', h, not_lt_of_ge h.le] using cross_scale_ratio q hq b c t u h
    · have htu : t ≠ u := by intro e; exact hne (by rw [e])
      rcases lt_or_gt_of_ne htu with h | h
      · simpa [within, apart, profile, h, not_lt_of_ge h.le] using same_scale_ratio q b t u h
      · rw [nodeRatio_comm]
        simpa [within, apart, profile, h, not_lt_of_ge h.le] using same_scale_ratio q b u t h
    · rw [nodeRatio_comm]
      simpa [within, apart, profile, h.ne, h, not_lt_of_ge h.le] using cross_scale_ratio q hq c b u t h
  have fullW : (∏ j : Fin L × Fin q, within j) ≤ ((2 : ℝ) ^ (5 * q)) ^ 2 := by
    rw [Fintype.prod_prod_type]
    have row (c : Fin L) : (∏ u : Fin q, within (c, u)) =
        if c = b then ∏ u : Fin q, profile (near q) t.val u.val else 1 := by
      by_cases h : c = b <;> simp [within, h]
    simp_rw [row]
    simpa using profile_prod hn t ((2 : ℝ) ^ (5 * q)) (fun k h => near_side q k h)
  have fullA : (∏ j : Fin L × Fin q, apart j) ≤ ((8 : ℝ) ^ 2) ^ q := by
    rw [Fintype.prod_prod_type]
    simp only [apart, Fin.prod_const, Finset.prod_pow]
    exact pow_le_pow_left₀ (Finset.prod_nonneg fun i _ => profile_nonneg hf _ _)
      (profile_prod hf b 8 (fun k _ => far_side k)) q
  change (∏ j ∈ Finset.univ.erase (b, t), nodeRatio q (b, t) j) ≤ _
  calc
    _ ≤ ∏ j ∈ Finset.univ.erase (b, t), within j * apart j := by
      apply Finset.prod_le_prod
      · intro j _; unfold nodeRatio; positivity
      · intro j hj; exact entry j (Finset.mem_erase.mp hj).1
    _ = ∏ j : Fin L × Fin q, within j * apart j := by
      have h := Finset.prod_erase_mul (s := Finset.univ)
        (fun j => within j * apart j) (Finset.mem_univ (b, t))
      simpa only [diag, mul_one] using h
    _ = (∏ j : Fin L × Fin q, within j) * (∏ j : Fin L × Fin q, apart j) := Finset.prod_mul_distrib
    _ ≤ ((2 : ℝ) ^ (5 * q)) ^ 2 * ((8 : ℝ) ^ 2) ^ q :=
      mul_le_mul fullW fullA (Finset.prod_nonneg fun j _ => hA j) (by positivity)
    _ ≤ (2 : ℝ) ^ (18 * q) := by
      rw [show (8 : ℝ) = 2 ^ 3 by norm_num, ← pow_mul, ← pow_mul, ← pow_mul, ← pow_add]
      exact pow_le_pow_right₀ (by norm_num) (by omega)

end RectangularCauchyNodeGrid

section SharpHilbertRadius

/-- Any square Cauchy minor on increasing nodes with positive denominators is positive. -/
theorem ordered_cauchy_det_pos {n : ℕ} (x y : Fin n → ℝ) (hx : StrictMono x)
    (hy : StrictMono y) (hp : ∀ i j, 0 < x i + y j) :
    0 < (Matrix.of fun i j => 1 / (x i + y j)).det := by
  induction n with
  | zero => simp
  | succ n ih =>
    let u (i : Fin n) := x i.castSucc
    let v (i : Fin n) := y i.castSucc
    let X := x (Fin.last n)
    let Y := y (Fin.last n)
    let A : Matrix (Fin n) (Fin n) ℝ := Matrix.of fun i j => 1 / (u i + v j)
    let B : Matrix (Fin n) (Fin 1) ℝ := Matrix.of fun i _ => 1 / (u i + Y)
    let C : Matrix (Fin 1) (Fin n) ℝ := Matrix.of fun _ j => 1 / (X + v j)
    let D : Matrix (Fin 1) (Fin 1) ℝ := Matrix.of fun _ _ => 1 / (X + Y)
    have hXY : 0 < X + Y := hp _ _
    let D' : Matrix (Fin 1) (Fin 1) ℝ := Matrix.of fun _ _ => X + Y
    letI : Invertible D :=
      ⟨D', by ext i j; fin_cases i; fin_cases j; simp [D', D, Matrix.mul_apply, hXY.ne'],
        by ext i j; fin_cases i; fin_cases j; simp [D', D, Matrix.mul_apply, hXY.ne']⟩
    have hd : 0 < D.det := by rw [Matrix.det_unique]; exact one_div_pos.mpr hXY
    have hA : 0 < A.det := ih u v (fun _ _ h => hx h) (fun _ _ h => hy h) (fun _ _ => hp _ _)
    let rowFactor (i : Fin n) := (X - u i) / (u i + Y)
    let colFactor (j : Fin n) := (Y - v j) / (X + v j)
    have hr (i : Fin n) : 0 < rowFactor i := div_pos (sub_pos.mpr (hx i.castSucc_lt_last)) (hp _ _)
    have hc (j : Fin n) : 0 < colFactor j := div_pos (sub_pos.mpr (hy j.castSucc_lt_last)) (hp _ _)
    have hs : A - B * ⅟D * C = diagonal rowFactor * A * diagonal colFactor := by
      ext i j
      change (A - B * D' * C) i j = _
      rw [Matrix.mul_diagonal, Matrix.diagonal_mul]
      simp only [Matrix.sub_apply, Matrix.mul_apply,
        Fin.sum_univ_one, Matrix.of_apply, A, B, C, D', rowFactor, colFactor]
      have h1 : u i + v j ≠ 0 := (hp _ _).ne'
      have h2 : u i + Y ≠ 0 := (hp _ _).ne'
      have h3 : X + v j ≠ 0 := (hp _ _).ne'
      field_simp; ring
    let M : Matrix (Fin (n + 1)) (Fin (n + 1)) ℝ := Matrix.of fun i j => 1 / (x i + y j)
    have hblock : M.submatrix finSumFinEquiv finSumFinEquiv = Matrix.fromBlocks A B C D := by
      ext i j
      rcases i with i | i <;> rcases j with j | j
      · rfl
      · fin_cases j; rfl
      · fin_cases i; rfl
      · fin_cases i; fin_cases j; rfl
    change 0 < M.det
    rw [← Matrix.det_submatrix_equiv_self finSumFinEquiv M, hblock, Matrix.det_fromBlocks₂₂, hs,
      Matrix.det_mul, Matrix.det_mul, Matrix.det_diagonal, Matrix.det_diagonal]
    exact mul_pos hd (mul_pos (mul_pos (Finset.prod_pos (fun _ _ => hr _)) hA)
      (Finset.prod_pos (fun _ _ => hc _)))

/-- Every signed inverse entry of `hilbert r 1` is strictly positive (checkerboard sign pattern). -/
theorem hilbert_inverse_checkerboard (r : ℕ) (i j : Fin r) :
    0 < (-1 : ℝ) ^ i.val * (hilbert r 1)⁻¹ i j * (-1 : ℝ) ^ j.val := by
  cases r with
  | zero => exact Fin.elim0 i
  | succ n =>
    have hH : 0 < (hilbert (n + 1) 1).det := by
      apply ordered_cauchy_det_pos (fun i : Fin (n + 1) => (i.val : ℝ)) (fun j => 1 + (j.val : ℝ))
      · intro i j hij; exact Nat.cast_lt.mpr (Fin.mk_lt_mk.mp hij)
      · intro i j hij; exact add_lt_add_right (Nat.cast_lt.mpr (Fin.mk_lt_mk.mp hij)) _
      · intro i j; positivity
    have hminor : 0 < ((hilbert (n + 1) 1).submatrix j.succAbove i.succAbove).det := by
      apply ordered_cauchy_det_pos (fun p : Fin n => ((j.succAbove p).val : ℝ))
        (fun p => 1 + ((i.succAbove p).val : ℝ))
      · intro a b hab; exact Nat.cast_lt.mpr (Fin.mk_lt_mk.mp (j.strictMono_succAbove hab))
      · intro a b hab; exact add_lt_add_right (Nat.cast_lt.mpr (Fin.mk_lt_mk.mp (i.strictMono_succAbove hab))) _
      · intro a b; positivity
    rw [Matrix.inv_def, Matrix.smul_apply, smul_eq_mul, Ring.inverse_eq_inv,
      Matrix.adjugate_fin_succ_eq_det_submatrix, pow_add]
    have oddSign (k : ℕ) : (-1 : ℝ) ^ k * (-1) ^ k = 1 := by rw [← mul_pow]; norm_num
    calc
      0 < (hilbert (n + 1) 1).det⁻¹ * ((hilbert (n + 1) 1).submatrix j.succAbove i.succAbove).det :=
        mul_pos (inv_pos.mpr hH) hminor
      _ = _ := by
        symm
        calc
          _ = ((-1 : ℝ) ^ i.val * (-1) ^ i.val) * ((-1 : ℝ) ^ j.val * (-1) ^ j.val) *
              ((hilbert (n + 1) 1).det⁻¹ *
                ((hilbert (n + 1) 1).submatrix j.succAbove i.succAbove).det) := by ring
          _ = _ := by rw [oddSign, oddSign, one_mul, one_mul]

/-- The positive denominator of the sharp max-error radius on a width-`m` comparison. -/
def inverseMass (m : ℕ) : ℝ := ∑ i, ∑ j, |(hilbert (m + 1) 1)⁻¹ i j|

private def altSign {r : ℕ} (i : Fin r) : ℝ := (-1) ^ i.val

private theorem signed_abs {r : ℕ} (i j : Fin r) :
    altSign i * (hilbert r 1)⁻¹ i j * altSign j = |(hilbert r 1)⁻¹ i j| := by
  unfold altSign
  rw [← abs_of_pos (hilbert_inverse_checkerboard r i j)]
  simp [abs_mul]

theorem inverseMass_pos (m : ℕ) : 0 < inverseMass m := by
  apply Finset.sum_pos _ Finset.univ_nonempty
  intro i _
  apply Finset.sum_pos _ Finset.univ_nonempty
  intro j _
  exact (signed_abs i j) ▸ hilbert_inverse_checkerboard (m + 1) i j

/-- The critical alternating perturbation is singular for every nonempty Hilbert block. -/
theorem boundary_hilbert_singular (m : ℕ) :
    (Matrix.of fun i j : Fin (m + 1) => hilbert (m + 1) 1 i j -
      (-1 : ℝ) ^ (i.val + j.val) / inverseMass m).det = 0 :=
  alternating_hilbert_singular _ (Matrix.mul_nonsing_inv _
    (isUnit_iff_ne_zero.mpr (hilbert_det_ne_zero _ 1 zero_lt_one))) signed_abs (inverseMass_pos m)

/-- A linear companion shift realizes a scalar sequence through its last verified recurrence. -/
theorem realizes_window_recurrence (m : ℕ) (hm : 0 < m) (g : ℕ → ℝ) (c : Fin m → ℝ)
    (hrec : ∀ k ≤ m, g (k + m) = ∑ j, c j * g (k + j.val)) :
    ∃ (x : Fin m → ℝ) (T : (Fin m → ℝ) →ₗ[ℝ] (Fin m → ℝ)) (o : (Fin m → ℝ) →ₗ[ℝ] ℝ),
      ∀ k ≤ 2 * m, o ((T ^ k) x) = g k := by
  let state (k : ℕ) (i : Fin m) := g (k + i.val)
  let T : (Fin m → ℝ) →ₗ[ℝ] (Fin m → ℝ) := LinearMap.pi fun i =>
    if h : i.val + 1 < m then LinearMap.proj ⟨i.val + 1, h⟩
    else ∑ j, c j • LinearMap.proj j
  have shift (i : Fin m) (h : i.val + 1 < m) (z : Fin m → ℝ) : T z i = z ⟨i.val + 1, h⟩ := by
    simp [T, LinearMap.pi_apply, h]
  have step (k : ℕ) (hk : k ≤ m) : T (state k) = state (k + 1) := by
    funext i
    by_cases hi : i.val + 1 < m
    · rw [shift i hi]
      change g (k + (i.val + 1)) = g (k + 1 + i.val)
      congr 1; omega
    · have hil : i.val + 1 = m := by have := i.isLt; omega
      simp only [T, LinearMap.pi_apply, dif_neg hi, LinearMap.sum_apply, LinearMap.smul_apply,
        LinearMap.proj_apply, smul_eq_mul, state]
      rw [show k + 1 + i.val = k + m by omega, hrec k hk]
  have states (k : ℕ) (hk : k ≤ m + 1) : (T ^ k) (state 0) = state k := by
    induction k with
    | zero => rfl
    | succ k ih => rw [pow_succ', Module.End.mul_apply, ih (by omega), step k (by omega)]
  have read (k : ℕ) (i : Fin m) (hk : i.val + k < m) (z : Fin m → ℝ) :
      (T ^ k) z i = z ⟨i.val + k, hk⟩ := by
    induction k generalizing i with
    | zero => rfl
    | succ k ih =>
      rw [pow_succ', Module.End.mul_apply, shift i (by omega), ih _ (by dsimp; omega)]
      congr 1; apply Fin.ext; dsimp; omega
  let first : Fin m := ⟨0, hm⟩
  refine ⟨state 0, T, LinearMap.proj first, fun k hk => ?_⟩
  change (T ^ k) (state 0) first = g k
  by_cases hk' : k ≤ m + 1
  · rw [states k hk']; simp [state, first]
  · obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le (show m + 1 ≤ k by omega)
    rw [add_comm (m + 1) d, pow_add, Module.End.mul_apply, states (m + 1) le_rfl,
      read d first (by dsimp [first]; omega)]
    simp [state, first, Nat.add_comm]

/-- The critical alternating perturbation of the first `2m + 1` outputs is realized by `m` states. -/
theorem endpoint_finite_linear_width (m : ℕ) (β : ℝ) :
    ∃ (x : Fin m → ℝ) (T : (Fin m → ℝ) →ₗ[ℝ] (Fin m → ℝ)) (o : (Fin m → ℝ) →ₗ[ℝ] ℝ),
      ∀ k ≤ 2 * m, o ((T ^ k) x) = needleOutput β k - (-1 : ℝ) ^ k / inverseMass m := by
  by_cases hm : 0 < m
  · let H := hilbert (m + 1) 1
    let R := H⁻¹
    let s : Fin (m + 1) → ℝ := altSign
    let u := R *ᵥ s
    let S := inverseMass m
    let g (k : ℕ) := needleOutput β k - (-1 : ℝ) ^ k / S
    have hsu : dotProduct s u = S := by
      unfold S inverseMass u dotProduct Matrix.mulVec
      simp only [dotProduct, Finset.mul_sum]
      exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by
        simpa only [mul_assoc] using signed_abs i j
    have hHu : H *ᵥ u = s := by
      dsimp only [u, R]
      rw [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv _ (isUnit_iff_ne_zero.mpr
        (hilbert_det_ne_zero _ 1 zero_lt_one)), Matrix.one_mulVec]
    have hlast : u (Fin.last m) ≠ 0 := by
      have hs (i : Fin (m + 1)) : 0 < s i * u i := by
        change 0 < s i * ∑ j, R i j * s j
        rw [Finset.mul_sum]
        apply Finset.sum_pos _ Finset.univ_nonempty
        intro j _
        simpa only [s, altSign, R, H, mul_assoc] using hilbert_inverse_checkerboard (m + 1) i j
      exact (mul_ne_zero_iff.mp (hs (Fin.last m)).ne').2
    have hsum (i : Fin (m + 1)) : (∑ j : Fin (m + 1), g (i.val + j.val) * u j) = 0 := by
      have hentry (j : Fin (m + 1)) : g (i.val + j.val) = H i j - s i / S * s j := by
        simp only [g, needleOutput_eq, Nat.cast_add, H, hilbert, Matrix.of_apply, s, altSign, pow_add]
        ring
      simp only [hentry, sub_mul, Finset.sum_sub_distrib, mul_assoc]
      rw [← Finset.mul_sum]
      change (H *ᵥ u) i - s i / S * dotProduct s u = 0
      rw [hHu, hsu, div_mul_cancel₀ _ (inverseMass_pos m).ne', sub_self]
    let c (j : Fin m) := -(u j.castSucc) / u (Fin.last m)
    apply realizes_window_recurrence m hm g c
    intro k hk
    have h := hsum ⟨k, by omega⟩
    rw [Fin.sum_univ_castSucc] at h
    change (∑ j : Fin m, g (k + j.val) * u j.castSucc) + g (k + m) * u (Fin.last m) = 0 at h
    have eqSum : (∑ j : Fin m, c j * g (k + j.val)) =
        -(∑ j : Fin m, g (k + j.val) * u j.castSucc) / u (Fin.last m) := by
      rw [← Finset.sum_neg_distrib, Finset.sum_div]
      apply Finset.sum_congr rfl
      intro j _; dsimp [c]; ring
    rw [eqSum]
    apply (eq_div_iff hlast).mpr
    linarith
  · have hm0 : m = 0 := by omega
    subst m
    refine ⟨0, 0, 0, fun k hk => ?_⟩
    have hk0 : k = 0 := by omega
    subst k
    have h : hilbert 1 1 = 1 := by ext i j; fin_cases i; fin_cases j; norm_num [hilbert]
    simp [inverseMass, h, needleOutput_eq]

/-- Every width-`m` realization attains error at least `(inverseMass m)⁻¹` within the first `2m + 1`
outputs. Combined with `endpoint_finite_linear_width`, this gives the exact minimax error. -/
theorem some_error_ge_radius (m : ℕ) (x : Fin m → ℝ)
    (T : (Fin m → ℝ) →ₗ[ℝ] (Fin m → ℝ)) (o : (Fin m → ℝ) →ₗ[ℝ] ℝ) (β : ℝ) :
    ∃ k ≤ 2 * m, (inverseMass m)⁻¹ ≤ |needleOutput β k - o ((T ^ k) x)| := by
  let error (k : ℕ) := |needleOutput β k - o ((T ^ k) x)|
  let w := Finset.range (2 * m + 1)
  obtain ⟨k, hk, hmax⟩ := w.exists_max_image error ⟨0, Finset.mem_range.mpr (by omega)⟩
  have hk' : k ≤ 2 * m := by have := Finset.mem_range.mp hk; omega
  refine ⟨k, hk', ?_⟩
  by_contra! h
  have hbudget : error k * inverseMass m < 1 := by
    simpa only [inv_mul_cancel₀ (inverseMass_pos m).ne'] using
      mul_lt_mul_of_pos_right h (inverseMass_pos m)
  have hw := width_ge_of_approximate_needle (r := m + 1) x T o β (error k)
    (abs_nonneg _) hbudget (fun t ht => hmax t (Finset.mem_range.mpr (by omega)))
  omega

end SharpHilbertRadius

/-! ## Section 3: Christoffel / Gauss–Radau Quadrature & Root-Exponential Modes -/

section StableRadauQuadrature

/-- Uniform moment functional `p ↦ ∫₀¹ p(t) dt` on `ℝ[X]`. -/
def moment : ℝ[X] →ₗ[ℝ] ℝ where
  toFun p := ∫ t : ℝ in 0..1, p.eval t
  map_add' p q := by
    simp only [eval_add]
    exact intervalIntegral.integral_add (p.continuous.intervalIntegrable _ _)
      (q.continuous.intervalIntegrable _ _)
  map_smul' a p := by simp [Polynomial.eval_smul, intervalIntegral.integral_const_mul]

private theorem moment_pow (k : ℕ) : moment (X ^ k) = 1 / ((k : ℝ) + 1) := by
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

/-- An orthogonal polynomial of degree `n` has `n` distinct zeros strictly inside `(0, 1)`. -/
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
        (fun x hx => by simpa using neg_nonneg.mpr (mul_nonpos_of_nonneg_of_nonpos (hnW x hx) (h x hx)))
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
      rw [hQ, natDegree_mul hL hQ0, natDegree_X_sub_C] at hdeg; omega
    have Qorth (b : ℝ[X]) (hb : b.natDegree < n) : moment ((W * L ^ 2) * Q * b) = 0 := by
      have hd : (L * b).natDegree < n + 1 := by
        have := natDegree_mul_le (p := L) (q := b)
        change (X - C r).natDegree + b.natDegree ≥ _ at this
        rw [natDegree_X_sub_C] at this; omega
      have he : (W * L ^ 2) * Q * b = W * P * (L * b) := by rw [hQ]; dsimp [L]; ring
      rw [he, horth _ hd]
    obtain ⟨q, hqi, hqr⟩ := ih (W * L ^ 2) Q (mul_ne_zero hW (pow_ne_zero _ hL)) hQ0
      (fun x hx => by simp only [eval_mul, eval_pow]; exact mul_nonneg (hnW x hx) (sq_nonneg _)) hdQ Qorth
    have distinct : r ∉ Set.range q := by
      rintro ⟨i, hi⟩
      have hqr0 : Q.eval r = 0 := hi ▸ (hqr i).2
      obtain ⟨V, hV⟩ := dvd_iff_isRoot.mpr hqr0
      have hv : V ≠ 0 := by intro hz; simp [hz] at hV; exact hQ0 hV
      have hd : V.natDegree < n + 1 := by
        rw [hV, natDegree_mul hL hv, natDegree_X_sub_C] at hdQ; omega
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

private theorem agree_of_powers {n : ℕ} (F G : ℝ[X] →ₗ[ℝ] ℝ)
    (h : ∀ k ≤ n, F (X ^ k) = G (X ^ k)) (p : ℝ[X]) (hp : p.natDegree ≤ n) : F p = G p := by
  have he := p.as_sum_range_C_mul_X_pow
  conv_lhs => rw [he]
  conv_rhs => rw [he]
  simp only [← smul_eq_C_mul, map_sum, map_smul, smul_eq_mul]
  apply Finset.sum_congr rfl
  intro j hj
  rw [h j (by have := Finset.mem_range.mp hj; omega)]

private theorem basis_eval {m : ℕ} (q : Fin m → ℝ) (hd : Function.Injective q)
    (i j : Fin m) : (Lagrange.basis univ q i).eval (q j) = if i = j then 1 else 0 := by
  by_cases h : i = j
  · subst j; simp [Lagrange.eval_basis_self hd.injOn]
  · simp [h, Lagrange.eval_basis_of_ne h (mem_univ _)]

/-- A degree-`2m` exterior-node quadrature has strictly positive internal coefficients. -/
theorem positive_weights_of_radau_moments {m : ℕ} (q : Fin m → ℝ)
    (hq : ∀ i, 0 < q i ∧ q i < 1) (hd : Function.Injective q) (w : Fin m → ℝ) (d : ℝ)
    (h : ∀ k ≤ 2 * m, 1 / ((k : ℝ) + 1) = d * (-1) ^ k + ∑ i, w i * q i ^ k) : ∀ i, 0 < w i := by
  classical
  let Q : ℝ[X] →ₗ[ℝ] ℝ := d • leval (-1) + ∑ i, w i • leval (q i)
  have exactQ (p : ℝ[X]) (hp : p.natDegree ≤ 2 * m) : moment p = Q p := by
    apply agree_of_powers _ _ _ p hp
    intro k hk
    simpa [Q, moment_pow, leval, LinearMap.sum_apply] using h k hk
  intro i
  let L := Lagrange.basis univ q i
  let W : ℝ[X] := X + C 1
  have hw : W ≠ 0 := by simpa only [W] using X_add_C_ne_zero (1 : ℝ)
  have hL := Lagrange.basis_ne_zero hd.injOn (mem_univ i)
  have hpos := moment_pos (p := W * L ^ 2) (mul_ne_zero hw (pow_ne_zero _ hL))
    (fun x hx => by simp only [W, eval_mul, eval_pow, eval_add, eval_X, eval_C]; positivity [hx.1])
  have hdeg : (W * L ^ 2).natDegree ≤ 2 * m := by
    have h1 := natDegree_mul_le (p := W) (q := L ^ 2)
    rw [show W.natDegree = 1 from natDegree_X_add_C _, natDegree_pow,
      show L.natDegree = m - 1 by simpa [L] using Lagrange.natDegree_basis hd.injOn (mem_univ i)] at h1
    have := i.isLt; omega
  rw [exactQ _ hdeg] at hpos
  simp [Q, W, L, leval, LinearMap.sum_apply, basis_eval q hd, Finset.sum_ite_eq] at hpos
  exact (mul_pos_iff_of_pos_right (by linarith [(hq i).1] : 0 < q i + 1)).mp hpos

private theorem quadrature_of_reproducer (m : ℕ) (hm : 0 < m) (K : ℝ[X]) (hK : K ≠ 0)
    (hdeg : K.natDegree = m) (hs : K.eval (-1) ≠ 0)
    (hrep : ∀ p : ℝ[X], p.natDegree ≤ m → moment (K * p) = p.eval (-1)) :
    ∃ w q : Fin m → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ Function.Injective q ∧
      ∀ k ≤ 2 * m, ∑ i, w i * q i ^ k = 1 / ((k : ℝ) + 1) - (-1 : ℝ) ^ k / K.eval (-1) := by
  classical
  let W : ℝ[X] := X + C 1
  have hw : W ≠ 0 := X_add_C_ne_zero _
  have horth (p : ℝ[X]) (hp : p.natDegree < m) : moment (W * K * p) = 0 := by
    rw [mul_comm W K, mul_assoc, hrep]
    · simp [W]
    · have := natDegree_mul_le (p := W) (q := p)
      rw [show W.natDegree = 1 from natDegree_X_add_C _] at this; omega
  obtain ⟨q, hd, hq⟩ := interior_roots_of_orthogonal m W K hw hK
    (fun x hx => by simp only [W, eval_add, eval_X, eval_C]; linarith [hx.1]) hdeg horth
  let F : ℝ[X] →ₗ[ℝ] ℝ := moment - (K.eval (-1))⁻¹ • leval (-1)
  let w (i : Fin m) := F (Lagrange.basis univ q i)
  have quadr (p : ℝ[X]) (hp : p.natDegree ≤ 2 * m) : F p = ∑ i, w i * p.eval (q i) := by
    let b := p % K
    let a := p / K
    have split : K * a + b = p := EuclideanDomain.div_add_mod p K
    have hb : b.natDegree < m := hdeg ▸ natDegree_mod_lt p (by omega : K.natDegree ≠ 0)
    have ha : a.natDegree ≤ m := by
      by_cases haz : a = 0
      · simp [haz]
      have hl : K * a = p - b := by rw [← split]; ring
      have h := natDegree_sub_le p b
      rw [← hl, natDegree_mul hK haz, hdeg] at h; omega
    have vanish : F (K * a) = 0 := by
      change moment (K * a) - (K.eval (-1))⁻¹ * (K * a).eval (-1) = 0
      rw [hrep _ ha, eval_mul]; field_simp; ring
    have interp := Lagrange.eq_interpolate (f := b) (s := univ) hd.injOn
      (by simpa using (degree_le_natDegree (p := b)).trans_lt (by exact_mod_cast hb))
    have fb : F b = ∑ i, w i * b.eval (q i) := by
      conv_lhs => rw [interp]
      simp only [Lagrange.interpolate_apply, ← smul_eq_C_mul, map_sum, map_smul, smul_eq_mul, w]
      exact Finset.sum_congr rfl fun _ _ => mul_comm ..
    rw [← split, map_add, vanish, zero_add, fb]
    apply Finset.sum_congr rfl
    intro i _; simp [(hq i).2]
  have fit (k : ℕ) (hk : k ≤ 2 * m) :
      ∑ i, w i * q i ^ k = 1 / ((k : ℝ) + 1) - (-1 : ℝ) ^ k / K.eval (-1) := by
    have h := quadr (X ^ k) (by simpa using hk)
    simpa [F, leval, moment_pow, div_eq_mul_inv, mul_comm] using h.symm
  have weight := positive_weights_of_radau_moments q (fun i => (hq i).1) hd w (K.eval (-1))⁻¹
    (fun k hk => by rw [fit k hk]; ring)
  exact ⟨w, q, fun i => ⟨weight i, (hq i).1⟩, hd, fit⟩

/-- The minimax error among arbitrary width-`m` stationary linear machines is attained with `m`
distinct decay rates strictly inside `(0, 1)` and strictly positive output weights. -/
theorem positive_stable_endpoint (m : ℕ) (β : ℝ) :
    ∃ w q : Fin m → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ Function.Injective q ∧
      ∀ k ≤ 2 * m, ∑ i, w i * q i ^ k = needleOutput β k - (-1 : ℝ) ^ k / inverseMass m := by
  classical
  by_cases hm : 0 < m
  · let H := hilbert (m + 1) 1
    let R := H⁻¹
    let s (i : Fin (m + 1)) := (-1 : ℝ) ^ i.val
    let u := R *ᵥ s
    let K := ofFn (m + 1) u
    have hHu : H *ᵥ u = s := by
      dsimp only [u, R]
      rw [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv _
        (isUnit_iff_ne_zero.mpr (hilbert_det_ne_zero _ 1 zero_lt_one)), Matrix.one_mulVec]
    have hsg (i j : Fin (m + 1)) : s i * R i j * s j = |R i j| := by
      change (-1 : ℝ) ^ i.val * (hilbert (m + 1) 1)⁻¹ i j * (-1 : ℝ) ^ j.val = _
      rw [← abs_of_pos (hilbert_inverse_checkerboard _ i j)]
      simp [abs_mul, R, H]
    have hsu (i : Fin (m + 1)) : s i * u i = ∑ j, |R i j| := by
      change s i * (∑ j, R i j * s j) = _
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun j _ => by simpa only [mul_assoc] using hsg i j
    have hu : u (Fin.last m) ≠ 0 := by
      have hpos : 0 < s (Fin.last m) * u (Fin.last m) := by
        rw [hsu]
        apply Finset.sum_pos _ Finset.univ_nonempty
        intro j _
        rw [← hsg]
        exact hilbert_inverse_checkerboard _ _ _
      exact (mul_ne_zero_iff.mp hpos.ne').2
    have hcoeff : K.coeff m ≠ 0 := by
      rw [show K.coeff m = u (Fin.last m) from ofFn_coeff_eq_val_of_lt u (Nat.lt_succ_self m)]
      exact hu
    have hK : K ≠ 0 := by intro h; simp [h] at hcoeff
    have hdeg : K.natDegree = m :=
      le_antisymm (Nat.le_of_lt_succ (ofFn_natDegree_lt (by omega) u)) (le_natDegree_of_ne_zero hcoeff)
    have heval : K.eval (-1) = inverseMass m := by
      simp only [K, ofFn_eq_sum_monomial, eval_finsetSum, eval_monomial]
      change (∑ i, u i * s i) = ∑ i, ∑ j, |R i j|
      exact Finset.sum_congr rfl fun i _ => (mul_comm ..).trans (hsu i)
    have hrep (p : ℝ[X]) (hp : p.natDegree ≤ m) : moment (K * p) = p.eval (-1) := by
      change (moment.comp (LinearMap.mulLeft ℝ K)) p = (leval (-1)) p
      apply agree_of_powers _ _ _ p hp
      intro k hk
      let i : Fin (m + 1) := ⟨k, by omega⟩
      change moment (K * X ^ k) = (X ^ k).eval (-1)
      simp only [K, ofFn_eq_sum_monomial, Finset.sum_mul, map_sum,
        ← C_mul_X_pow_eq_monomial, smul_mul_assoc, ← pow_add, ← smul_eq_C_mul, map_smul, smul_eq_mul,
        moment_pow, eval_pow, eval_X]
      calc
        _ = (H *ᵥ u) i := by
          apply Finset.sum_congr rfl
          intro j _
          change u j * (1 / (((j.val + k : ℕ) : ℝ) + 1)) = 1 / ((k : ℝ) + (1 + (j.val : ℝ))) * u j
          push_cast; ring
        _ = _ := congrFun hHu i
    obtain ⟨w, q, hpos, hd, hfit⟩ := quadrature_of_reproducer m hm K hK hdeg
      (heval ▸ (inverseMass_pos m).ne') hrep
    exact ⟨w, q, hpos, hd, fun k hk => by simpa only [heval, needleOutput_eq] using hfit k hk⟩
  · have hm0 : m = 0 := by omega
    subst m
    refine ⟨Fin.elim0, Fin.elim0, fun i => i.elim0, Function.injective_of_subsingleton _, fun k hk => ?_⟩
    have hk0 : k = 0 := by omega
    subst k
    have h : hilbert 1 1 = 1 := by ext i j; fin_cases i; fin_cases j; norm_num [hilbert]
    simp [inverseMass, h, needleOutput_eq]

/-- The full exterior-node Gauss–Radau formula integrates every polynomial through degree `2m`
exactly. -/
theorem positive_exterior_rule (m : ℕ) :
    ∃ w q : Fin m → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ Function.Injective q ∧
      ∀ p : ℝ[X], p.natDegree ≤ 2 * m →
        moment p = (inverseMass m)⁻¹ * p.eval (-1) + ∑ i, w i * p.eval (q i) := by
  obtain ⟨w, q, hpos, hinj, hfit⟩ := positive_stable_endpoint m 0
  refine ⟨w, q, hpos, hinj, fun p hp => ?_⟩
  let F : ℝ[X] →ₗ[ℝ] ℝ := (inverseMass m)⁻¹ • leval (-1) + ∑ i, w i • leval (q i)
  suffices h : moment p = F p by simpa [F, leval, LinearMap.sum_apply] using h
  apply agree_of_powers _ _ _ p hp
  intro k hk
  simp only [F, LinearMap.add_apply, LinearMap.smul_apply, LinearMap.sum_apply, smul_eq_mul,
    leval, LinearMap.coe_mk, AddHom.coe_mk, eval_pow, eval_X, moment_pow]
  rw [hfit k hk, needleOutput_eq]; ring

private def leftThirdMap : ℝ[X] := C (1 / 3) - C (1 / 3) * X
private def rightThirdMap : ℝ[X] := C (1 / 3) + C (2 / 3) * X

private theorem moment_split_thirds (k : ℕ) : moment (X ^ k) =
    (1 / 3) * moment (leftThirdMap ^ k) + (2 / 3) * moment (rightThirdMap ^ k) := by
  have left := intervalIntegral.smul_integral_comp_sub_mul
    (a := (0 : ℝ)) (b := 1) (fun x : ℝ => x ^ k) (1 / 3) (1 / 3)
  have right := intervalIntegral.smul_integral_comp_add_mul
    (a := (0 : ℝ)) (b := 1) (fun x : ℝ => x ^ k) (2 / 3) (1 / 3)
  simp only [smul_eq_mul] at left right
  norm_num only [mul_zero, mul_one, sub_zero, sub_self, add_zero, add_div'] at left right
  simp only [moment, leftThirdMap, rightThirdMap, LinearMap.coe_mk, AddHom.coe_mk, eval_pow, eval_X,
    eval_sub, eval_add, eval_C, eval_mul]
  rw [left, right]; norm_num; ring

/-- Affine contraction preserves an absolute bound shared by every monomial moment error. -/
theorem affine_moment_error (F : ℝ[X] →ₗ[ℝ] ℝ) (ε a b : ℝ)
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hab : a + b = 1)
    (h : ∀ j : ℕ, |F (X ^ j)| ≤ ε) (k : ℕ) : |F ((C a + C b * X) ^ k)| ≤ ε := by
  let T := C a + C b * X
  have allP (n : ℕ) (j : ℕ) : |F (X ^ j * T ^ n)| ≤ ε := by
    induction n generalizing j with
    | zero => simpa using h j
    | succ n ih =>
      have split : X ^ j * T ^ (n + 1) = a • (X ^ j * T ^ n) + b • (X ^ (j + 1) * T ^ n) := by
        rw [pow_succ T, pow_succ X, smul_eq_C_mul, smul_eq_C_mul]; dsimp [T]; ring
      rw [split, map_add, map_smul, map_smul, smul_eq_mul, smul_eq_mul]
      refine (abs_add_le ..).trans ?_
      rw [abs_mul, abs_mul, abs_of_nonneg ha, abs_of_nonneg hb]
      exact (add_le_add (mul_le_mul_of_nonneg_left (ih j) ha)
        (mul_le_mul_of_nonneg_left (ih (j + 1)) hb)).trans_eq (by rw [← add_mul, hab, one_mul])
  simpa [T] using allP k 0

private theorem reflected_rule (p : ℕ) :
    ∃ w q : Fin (p + 1) → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i ≤ 2 / 3) ∧ (∑ i, w i) = 1 ∧
      ∀ k : ℕ, |moment (leftThirdMap ^ k) - ∑ i, w i * q i ^ k| ≤ (2 / 3 : ℝ) ^ (2 * p + 1) := by
  obtain ⟨u, t, ht, _, hex⟩ := positive_exterior_rule p
  let d := (inverseMass p)⁻¹
  let w : Fin (p + 1) → ℝ := Fin.cons d u
  let q : Fin (p + 1) → ℝ := Fin.cons (2 / 3 : ℝ) (fun i => 1 / 3 - (1 / 3) * t i)
  have hp (i : Fin (p + 1)) : 0 < w i ∧ 0 < q i ∧ q i ≤ 2 / 3 := by
    refine Fin.cases ⟨inv_pos.mpr (inverseMass_pos p), by norm_num [q], le_rfl⟩ (fun j => ?_) i
    simp only [w, q, Fin.cons_succ]
    obtain ⟨hu, ht0, ht1⟩ := ht j
    exact ⟨hu, by linarith, by linarith⟩
  have norm : (∑ i, w i) = 1 := by
    have h := hex (1 : ℝ[X]) (by simp)
    rw [Fin.sum_univ_succ]; simpa [w, d, moment] using h.symm
  refine ⟨w, q, hp, norm, fun k => ?_⟩
  by_cases hk : k ≤ 2 * p
  · have hdeg : (leftThirdMap ^ k).natDegree ≤ 2 * p := by
      have h1 : leftThirdMap.natDegree ≤ 1 := by apply (natDegree_sub_le ..).trans; simp
      rw [natDegree_pow]; simpa using (Nat.mul_le_mul_left k h1).trans (by simpa)
    have h := hex (leftThirdMap ^ k) hdeg
    rw [Fin.sum_univ_succ, h]; norm_num [w, q, d, leftThirdMap]
  · let B := (2 / 3 : ℝ) ^ k
    have HB : B ≤ (2 / 3 : ℝ) ^ (2 * p + 1) :=
      pow_le_pow_of_le_one (by norm_num) (by norm_num) (by omega)
    have bounds (v : ℝ) (h0 : 0 ≤ v) (h1 : v ≤ 2 / 3) : 0 ≤ v ^ k ∧ v ^ k ≤ B :=
      ⟨pow_nonneg h0 _, pow_le_pow_left₀ h0 h1 _⟩
    have ma : 0 ≤ moment (leftThirdMap ^ k) ∧ moment (leftThirdMap ^ k) ≤ B := by
      have he (x : ℝ) (hx : x ∈ Icc (0 : ℝ) 1) :
          0 ≤ (leftThirdMap ^ k).eval x ∧ (leftThirdMap ^ k).eval x ≤ B := by
        simp only [leftThirdMap, eval_pow, eval_sub, eval_C, eval_mul, eval_X]
        exact bounds _ (by linarith [hx.2]) (by linarith [hx.1])
      constructor
      · apply intervalIntegral.integral_nonneg zero_le_one (fun x hx => (he x hx).1)
      · have h := intervalIntegral.integral_mono_on (μ := volume) (a := (0 : ℝ)) (b := 1) zero_le_one
          ((leftThirdMap ^ k).continuous.intervalIntegrable _ _) (continuous_const.intervalIntegrable _ _)
          (fun x hx => (he x hx).2)
        simpa [moment] using h
    have mb : 0 ≤ ∑ i, w i * q i ^ k := Finset.sum_nonneg fun i _ =>
      mul_nonneg (hp i).1.le (pow_nonneg (hp i).2.1.le _)
    have mb' : (∑ i, w i * q i ^ k) ≤ B := by
      calc _ ≤ ∑ i, w i * B := Finset.sum_le_sum fun i _ =>
            mul_le_mul_of_nonneg_left (bounds _ (hp i).2.1.le (hp i).2.2).2 (hp i).1.le
        _ = B := by rw [← Finset.sum_mul, norm, one_mul]
    exact (abs_le.mpr ⟨by linarith [ma.1], by linarith [ma.2]⟩ : |_ - _| ≤ B).trans HB

private def UniformModes (n : ℕ) (ε : ℝ) : Prop :=
  ∃ w q : Fin n → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ (∑ i, w i) = 1 ∧
    ∀ k : ℕ, |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| ≤ ε

theorem positive_modes_geometric_panels (p L : ℕ) :
    ∃ w q : Fin (L * (p + 1) + 1) → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ (∑ i, w i) = 1 ∧
      ∀ k : ℕ, |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| ≤ (2 / 3 : ℝ) ^ (2 * p + 1) + (2 / 3 : ℝ) ^ L := by
  classical
  obtain ⟨u, t, ht, hn, he⟩ := reflected_rule p
  induction L with
  | zero =>
    refine ⟨fun _ => 1, fun _ => 1 / 2, fun _ => ⟨by norm_num, by norm_num, by norm_num⟩, by simp, ?_⟩
    intro k
    simp only [one_mul, pow_zero]
    have h1 : 0 ≤ 1 / ((k : ℝ) + 1) := by positivity
    have h2 : 1 / ((k : ℝ) + 1) ≤ 1 := by apply (div_le_iff₀ (by positivity)).mpr; simp
    have h3 : 0 ≤ (1 / 2 : ℝ) ^ k := by positivity
    have h4 : (1 / 2 : ℝ) ^ k ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
    have herr : |1 / ((k : ℝ) + 1) - (1 / 2 : ℝ) ^ k| ≤ 1 := abs_le.mpr ⟨by linarith, by linarith⟩
    have hbound : 1 ≤ (2 / 3 : ℝ) ^ (2 * p + 1) + 1 := le_add_of_nonneg_left (by positivity)
    simpa using herr.trans hbound
  | succ L ih =>
    obtain ⟨w, q, hpos, hw, hfit⟩ := ih
    change UniformModes ((L + 1) * (p + 1) + 1) _
    rw [show (L + 1) * (p + 1) + 1 = (p + 1) + (L * (p + 1) + 1) by rw [Nat.succ_mul]; omega]
    unfold UniformModes
    let w' := Fin.append (fun i => (1 / 3 : ℝ) * u i) (fun j => (2 / 3 : ℝ) * w j)
    let q' := Fin.append t (fun j => (1 / 3 : ℝ) + (2 / 3) * q j)
    refine ⟨w', q', ?_, ?_, fun k => ?_⟩
    · intro i
      refine Fin.addCases (fun j => ?_) (fun j => ?_) i
      · simp only [w', q', Fin.append_left]
        exact ⟨by positivity [(ht j).1], (ht j).2.1, by linarith [(ht j).2.2]⟩
      · simp only [w', q', Fin.append_right]
        exact ⟨by positivity [(hpos j).1], by linarith [(hpos j).2.1], by linarith [(hpos j).2.2]⟩
    · simp only [w', Fin.sum_univ_add, Fin.append_left, Fin.append_right, ← Finset.mul_sum, hn, hw]
      norm_num
    · let F : ℝ[X] →ₗ[ℝ] ℝ := moment - ∑ j, w j • leval (q j)
      let E : ℝ := (2 / 3) ^ (2 * p + 1) + (2 / 3) ^ L
      have mono (j : ℕ) : |F (X ^ j)| ≤ E := by
        simpa [F, E, LinearMap.sum_apply, leval, moment_pow] using hfit j
      have affine := affine_moment_error F E (1 / 3) (2 / 3) (by norm_num) (by norm_num) (by norm_num) mono k
      have right : |moment (rightThirdMap ^ k) - ∑ j, w j * ((1 / 3 : ℝ) + (2 / 3) * q j) ^ k| ≤ E := by
        simpa [F, rightThirdMap, leval, LinearMap.sum_apply] using affine
      let leftError := moment (leftThirdMap ^ k) - ∑ i, u i * t i ^ k
      let rightError := moment (rightThirdMap ^ k) - ∑ j, w j * ((1 / 3 : ℝ) + (2 / 3) * q j) ^ k
      have eqError : 1 / ((k : ℝ) + 1) - ∑ i, w' i * q' i ^ k = (1 / 3) * leftError + (2 / 3) * rightError := by
        rw [← moment_pow, moment_split_thirds]
        simp only [w', q', Fin.sum_univ_add, Fin.append_left, Fin.append_right, mul_assoc,
          ← Finset.mul_sum, leftError, rightError]
        ring
      rw [eqError]
      refine (abs_add_le ..).trans ?_
      rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 3),
        abs_of_pos (by norm_num : (0 : ℝ) < 2 / 3)]
      refine (add_le_add (mul_le_mul_of_nonneg_left (he k) (by norm_num))
        (mul_le_mul_of_nonneg_left right (by norm_num))).trans ?_
      dsimp [E]; rw [pow_succ (2 / 3 : ℝ) L]; linarith

theorem positive_modes_root_exponential (p : ℕ) :
    ∃ w q : Fin ((2 * p + 1) * (p + 1) + 1) → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ (∑ i, w i) = 1 ∧
      ∀ k : ℕ, |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| ≤ 2 * (2 / 3 : ℝ) ^ (2 * p + 1) := by
  obtain ⟨w, q, hp, hw, he⟩ := positive_modes_geometric_panels p (2 * p + 1)
  exact ⟨w, q, hp, hw, fun k => by simpa only [two_mul] using he k⟩

end StableRadauQuadrature

/-! ## Section 4: Dyadic Panel Halving Quadrature (Absolute & Relative Upper Bounds) -/

section JointPanelQuadrature

private theorem terminal_rule (p : ℕ) :
    ∃ w q : Fin (p + 1) → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ (∑ i, w i) = 1 ∧
      ∀ k : ℕ, |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| ≤ ((2 : ℝ) ^ (2 * p))⁻¹ * (2 + 2 ^ k) := by
  classical
  obtain ⟨u, t, ht, _, hex⟩ := positive_exterior_rule p
  let d := (inverseMass p)⁻¹
  let P : ℝ[X] := (1 - X) ^ (2 * p)
  have hpdeg : P.natDegree ≤ 2 * p := by
    have h : (1 - X : ℝ[X]).natDegree ≤ 1 := (natDegree_sub_le ..).trans (by simp)
    simpa [P, natDegree_pow] using Nat.mul_le_mul_left (2 * p) h
  have hm : moment P ≤ 1 := by
    have h := intervalIntegral.integral_mono_on (μ := volume) (a := (0 : ℝ)) (b := 1) zero_le_one
      (P.continuous.intervalIntegrable _ _) (continuous_const.intervalIntegrable _ _)
      (g := fun _ => (1 : ℝ)) (fun x hx => by
        simpa [P] using pow_le_one₀ (by linarith [hx.2] : 0 ≤ 1 - x) (by linarith [hx.1] : 1 - x ≤ 1) (n := 2 * p))
    simpa [moment] using h
  have hs : 0 ≤ ∑ i, u i * P.eval (t i) := Finset.sum_nonneg fun i _ => by
    simp only [P, eval_pow, eval_sub, eval_one, eval_X]
    exact mul_nonneg (ht i).1.le (pow_nonneg (by linarith [(ht i).2.2]) _)
  have hd : d ≤ ((2 : ℝ) ^ (2 * p))⁻¹ := by
    rw [← one_div, le_div_iff₀ (by positivity)]
    rw [hex P hpdeg] at hm
    have hh : P.eval (-1) = (2 : ℝ) ^ (2 * p) := by norm_num [P]
    rw [hh] at hm; dsimp [d]; linarith
  let w : Fin (p + 1) → ℝ := Fin.cons d u
  let q : Fin (p + 1) → ℝ := Fin.cons (1 / 2 : ℝ) t
  have pos (i : Fin (p + 1)) : 0 < w i ∧ 0 < q i ∧ q i < 1 :=
    Fin.cases ⟨inv_pos.mpr (inverseMass_pos p), by norm_num [q], by norm_num [q]⟩ (fun j => ht j) i
  have unit : (∑ i, w i) = 1 := by
    have h := hex (1 : ℝ[X]) (by simp)
    rw [Fin.sum_univ_succ]; simpa [w, d, moment] using h.symm
  refine ⟨w, q, pos, unit, fun k => ?_⟩
  let B := ((2 : ℝ) ^ (2 * p))⁻¹
  have hB : 0 < B := by dsimp [B]; positivity
  by_cases hk : k ≤ 2 * p
  · have h := hex (X ^ k) (by simpa)
    rw [moment_pow] at h
    simp only [eval_pow, eval_X] at h
    rw [h, Fin.sum_univ_succ]
    simp only [w, q, Fin.cons_succ, Fin.cons_zero]
    change |d * (-1 : ℝ) ^ k + _ - (d * (1 / 2 : ℝ) ^ k + _)| ≤ B * (2 + 2 ^ k)
    rw [show d * (-1 : ℝ) ^ k + (∑ i, u i * t i ^ k) - (d * (1 / 2 : ℝ) ^ k + ∑ i, u i * t i ^ k) =
      d * ((-1 : ℝ) ^ k - (1 / 2 : ℝ) ^ k) by ring, abs_mul, abs_of_pos (inv_pos.mpr (inverseMass_pos p))]
    have hsub : |(-1 : ℝ) ^ k - (1 / 2 : ℝ) ^ k| ≤ 2 := by
      have h0 : |(1 / 2 : ℝ) ^ k| ≤ 1 := by
        rw [abs_of_nonneg (by positivity)]; exact pow_le_one₀ (by norm_num) (by norm_num)
      have h1 : |(-1 : ℝ) ^ k| = 1 := by simp
      have ha := abs_add_le ((-1 : ℝ) ^ k) (-((1 / 2 : ℝ) ^ k))
      rw [abs_neg, ← sub_eq_add_neg] at ha
      linarith only [ha, h0, h1]
    calc _ ≤ d * 2 := mul_le_mul_of_nonneg_left hsub (inv_pos.mpr (inverseMass_pos p)).le
      _ ≤ B * 2 := mul_le_mul_of_nonneg_right hd (by norm_num)
      _ ≤ _ := mul_le_mul_of_nonneg_left (by linarith [pow_pos (by norm_num : (0 : ℝ) < 2) k]) hB.le
  · have happrox0 : 0 ≤ ∑ i, w i * q i ^ k :=
      Finset.sum_nonneg fun i _ => mul_nonneg (pos i).1.le (pow_nonneg (pos i).2.1.le _)
    have happrox1 : ∑ i, w i * q i ^ k ≤ 1 := by
      rw [← unit]
      exact Finset.sum_le_sum fun i _ => mul_le_of_le_one_right (pos i).1.le (pow_le_one₀ (pos i).2.1.le (pos i).2.2.le)
    have hr : 1 / ((k : ℝ) + 1) ≤ 1 := (div_le_iff₀ (by positivity)).mpr (by simp)
    have h : 1 ≤ B * (2 : ℝ) ^ k := calc
      1 = B * 2 ^ (2 * p) := by dsimp [B]; field_simp
      _ ≤ _ := mul_le_mul_of_nonneg_left (pow_le_pow_right₀ (by norm_num) (by omega)) hB.le
    exact (abs_le.mpr ⟨by linarith [show 0 ≤ 1 / ((k : ℝ) + 1) by positivity], by linarith⟩ :
      |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| ≤ 1).trans (h.trans (by nlinarith))

private theorem affine_envelope (F : ℝ[X] →ₗ[ℝ] ℝ) (A B v : ℝ)
    (h : ∀ j : ℕ, |F (X ^ j)| ≤ A + B * v ^ j) (k : ℕ) :
    |F ((C (1 / 2 : ℝ) + C (1 / 2 : ℝ) * X) ^ k)| ≤ A + B * ((1 + v) / 2) ^ k := by
  let T : ℝ[X] := C (1 / 2) + C (1 / 2) * X
  have aux (n j : ℕ) : |F (X ^ j * T ^ n)| ≤ A + B * v ^ j * ((1 + v) / 2) ^ n := by
    induction n generalizing j with
    | zero => simpa using h j
    | succ n ih =>
      have decomp : X ^ j * T ^ (n + 1) = (1 / 2 : ℝ) • (X ^ j * T ^ n) + (1 / 2 : ℝ) • (X ^ (j + 1) * T ^ n) := by
        rw [pow_succ T, pow_succ X, smul_eq_C_mul, smul_eq_C_mul]; dsimp [T]; ring
      rw [decomp, map_add, map_smul, map_smul, smul_eq_mul, smul_eq_mul]
      refine (abs_add_le ..).trans ?_
      rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
      have h0 := ih j
      have h1 := ih (j + 1)
      rw [pow_succ v] at h1
      rw [pow_succ ((1 + v) / 2)]
      linarith only [h0, h1]
  simpa [T] using aux k 0

/-- Monomial substitution on the right half of the unit interval. -/
def rightMap : ℝ[X] := C (1 / 2) + C (1 / 2) * X

/-- Split a uniform moment into its two affine half-interval moments. -/
theorem moment_halves (k : ℕ) :
    moment (X ^ k) = (1 / 2) * (1 / 2) ^ k * moment (X ^ k) + (1 / 2) * moment (rightMap ^ k) := by
  have left := intervalIntegral.smul_integral_comp_mul_left (a := (0 : ℝ)) (b := 1)
    (fun x : ℝ => x ^ k) (1 / 2 : ℝ)
  have right := intervalIntegral.smul_integral_comp_add_mul
    (a := (0 : ℝ)) (b := 1) (fun x : ℝ => x ^ k) (1 / 2) (1 / 2)
  simp only [smul_eq_mul] at left right
  norm_num only [mul_zero, mul_one, add_zero, add_div'] at left right
  simp only [moment, rightMap, LinearMap.coe_mk, AddHom.coe_mk, eval_pow, eval_X, eval_add, eval_C, eval_mul]
  have add := intervalIntegral.integral_add_adjacent_intervals
    (μ := volume) (a := (0 : ℝ)) (b := 1 / 2) (c := 1) (f := fun x : ℝ => x ^ k)
    ((continuous_id.pow k).intervalIntegrable _ _) ((continuous_id.pow k).intervalIntegrable _ _)
  simp_rw [mul_pow, intervalIntegral.integral_const_mul] at left
  rw [← mul_assoc] at left
  simp only [one_div] at *
  linarith

private def PanelEnvelope (n : ℕ) (B v : ℝ) : Prop :=
  ∃ w q : Fin n → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ (∑ i, w i) = 1 ∧
    ∀ k : ℕ, |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| ≤ B * (3 + v ^ k)

/-- Each halving panel reduces the growth of the terminal moment-error envelope. -/
theorem panel_envelope (p L : ℕ) :
    ∃ w q : Fin ((L + 1) * (p + 1)) → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ (∑ i, w i) = 1 ∧
      ∀ k : ℕ, |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| ≤ ((2 : ℝ) ^ (2 * p))⁻¹ * (3 + (1 + ((2 : ℝ) ^ L)⁻¹) ^ k) := by
  classical
  let B := ((2 : ℝ) ^ (2 * p))⁻¹
  have hB : 0 < B := by dsimp [B]; positivity
  obtain ⟨u, t, ht, hu, he⟩ := terminal_rule p
  change PanelEnvelope ((L + 1) * (p + 1)) B (1 + ((2 : ℝ) ^ L)⁻¹)
  induction L with
  | zero =>
    rw [show (0 + 1) * (p + 1) = p + 1 by omega, pow_zero, inv_one]
    unfold PanelEnvelope
    refine ⟨u, t, ht, hu, fun k => (he k).trans ?_⟩
    norm_num only [one_add_one_eq_two]
    exact mul_le_mul_of_nonneg_left (by linarith) hB.le
  | succ L ih =>
    obtain ⟨w, q, hpos, hw, hfit⟩ := ih
    rw [show (L + 1 + 1) * (p + 1) = (p + 1) + ((L + 1) * (p + 1)) by rw [Nat.succ_mul]; omega]
    unfold PanelEnvelope
    let w' : Fin ((p + 1) + (L + 1) * (p + 1)) → ℝ :=
      Fin.append (fun i => (1 / 2 : ℝ) * u i) (fun i => (1 / 2 : ℝ) * w i)
    let q' : Fin ((p + 1) + (L + 1) * (p + 1)) → ℝ :=
      Fin.append (fun i => (1 / 2 : ℝ) * t i) (fun i => (1 / 2 : ℝ) + (1 / 2) * q i)
    refine ⟨w', q', ?_, ?_, fun k => ?_⟩
    · intro i
      refine Fin.addCases (fun j => ?_) (fun j => ?_) i
      · simp only [w', q', Fin.append_left]
        exact ⟨by linarith [(ht j).1], by linarith [(ht j).2.1], by linarith [(ht j).2.2]⟩
      · simp only [w', q', Fin.append_right]
        exact ⟨by linarith [(hpos j).1], by linarith [(hpos j).2.1], by linarith [(hpos j).2.2]⟩
    · simp only [w', Fin.sum_univ_add, Fin.append_left, Fin.append_right, ← Finset.mul_sum, hu, hw]
      norm_num
    · let v := 1 + ((2 : ℝ) ^ L)⁻¹
      let F : ℝ[X] →ₗ[ℝ] ℝ := moment - ∑ j, w j • leval (q j)
      have hmono (j : ℕ) : |F (X ^ j)| ≤ 3 * B + B * v ^ j := by
        have := hfit j
        calc _ ≤ B * (3 + v ^ j) := by simpa [F, B, v, moment_pow, leval, LinearMap.sum_apply] using this
          _ = _ := by ring
      have affine := affine_envelope F (3 * B) B v hmono k
      have right : |moment (rightMap ^ k) - ∑ i, w i * ((1 / 2 : ℝ) + (1 / 2) * q i) ^ k| ≤
          3 * B + B * ((1 + v) / 2) ^ k := by
        simpa [F, rightMap, leval, LinearMap.sum_apply] using affine
      let E := (1 / 2 : ℝ) ^ k * (1 / ((k : ℝ) + 1) - ∑ i, u i * t i ^ k)
      have left : |E| ≤ 3 * B := by
        dsimp [E]
        rw [abs_mul, abs_of_pos (pow_pos (by norm_num) _)]
        refine (mul_le_mul_of_nonneg_left (he k) (by positivity)).trans ?_
        change (1 / 2 : ℝ) ^ k * (B * (2 + 2 ^ k)) ≤ 3 * B
        have h0 := pow_le_one₀ (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num : (1 / 2 : ℝ) ≤ 1) (n := k)
        have h1 : (1 / 2 : ℝ) ^ k * 2 ^ k = 1 := by rw [← mul_pow]; norm_num
        nlinarith [mul_le_mul_of_nonneg_right h0 hB.le, congrArg (fun x : ℝ => B * x) h1]
      let G := moment (rightMap ^ k) - ∑ i, w i * ((1 / 2 : ℝ) + (1 / 2) * q i) ^ k
      have split : 1 / ((k : ℝ) + 1) - ∑ i, w' i * q' i ^ k = (1 / 2) * E + (1 / 2) * G := by
        have hm := moment_halves k
        rw [moment_pow] at hm
        rw [Fin.sum_univ_add]
        simp only [w', q', Fin.append_left, Fin.append_right, mul_pow, E, G]
        have hleft : (∑ i, (1 / 2 * u i) * ((1 / 2 : ℝ) ^ k * t i ^ k)) =
            (1 / 2) * (1 / 2 : ℝ) ^ k * (∑ i, u i * t i ^ k) := by
          rw [Finset.mul_sum]; apply Finset.sum_congr rfl; intro i _; ring
        rw [hleft]; simp_rw [mul_assoc, ← Finset.mul_sum]; linarith only [hm]
      rw [split]
      refine (abs_add_le ..).trans ?_
      rw [abs_mul (1 / 2 : ℝ) E, abs_mul (1 / 2 : ℝ) G, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
      have hv : (1 + v) / 2 = 1 + ((2 : ℝ) ^ (L + 1))⁻¹ := by dsimp [v]; rw [pow_succ]; field_simp; ring
      rw [hv] at right
      change _ ≤ B * (3 + (1 + ((2 : ℝ) ^ (L + 1))⁻¹) ^ k)
      change |G| ≤ _ at right
      have hterm : 0 ≤ B * (1 + ((2 : ℝ) ^ (L + 1))⁻¹) ^ k := by positivity
      linarith

/-- Through any horizon at most `(b + 1) * 2^L`, `(L + 1) * (2b + 5)` positive stable modes give
strictly better than `b` bits of absolute accuracy. -/
theorem joint_horizon_precision_upper (b L H : ℕ) (h : H ≤ (b + 1) * 2 ^ L) :
    ∃ w q : Fin ((L + 1) * (2 * b + 5)) → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ (∑ i, w i) = 1 ∧
      ∀ k ≤ H, |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| < ((2 : ℝ) ^ b)⁻¹ := by
  obtain ⟨w, q, hpos, hu, he⟩ := panel_envelope (2 * b + 4) L
  refine ⟨w, q, hpos, hu, fun k hk => (he k).trans_lt ?_⟩
  let t := ((2 : ℝ) ^ L)⁻¹
  have ht : 0 ≤ t := by dsimp [t]; positivity
  have hk' : (k : ℝ) ≤ (b + 1) * (2 : ℝ) ^ L := by exact_mod_cast hk.trans h
  have hkt : (k : ℝ) * t ≤ b + 1 := by
    dsimp [t]; rw [← div_eq_mul_inv]; exact (div_le_iff₀ (by positivity)).mpr hk'
  have hpow : (1 + t) ^ k ≤ (4 : ℝ) ^ (b + 1) := calc
    _ ≤ (Real.exp t) ^ k := pow_le_pow_left₀ (by positivity)
      (by simpa [add_comm] using Real.add_one_le_exp t) _
    _ = Real.exp (k * t) := (Real.exp_nat_mul ..).symm
    _ ≤ Real.exp ((b : ℝ) + 1) := Real.exp_le_exp.mpr hkt
    _ = (Real.exp 1) ^ (b + 1) := by rw [← Real.exp_nat_mul]; simp
    _ ≤ _ := pow_le_pow_left₀ (Real.exp_pos _).le (by linarith [Real.exp_one_lt_d9]) _
  have positive : 0 < (2 : ℝ) ^ b := by positivity
  have one : 1 ≤ (2 : ℝ) ^ b := one_le_pow₀ (by norm_num)
  have four : (4 : ℝ) ^ (b + 1) = 4 * ((2 : ℝ) ^ b) ^ 2 := by
    rw [pow_succ, show (4 : ℝ) = 2 ^ 2 by norm_num, ← pow_mul, Nat.mul_comm, pow_mul]; ring
  have exponent : (2 : ℝ) ^ (2 * (2 * b + 4)) = ((2 : ℝ) ^ b) ^ 4 * 256 := by
    rw [show 2 * (2 * b + 4) = b * 4 + 8 by omega, pow_add, pow_mul]; norm_num
  rw [four] at hpow
  rw [exponent, mul_comm, ← div_eq_mul_inv, ← one_div ((2 : ℝ) ^ b)]
  apply (div_lt_div_iff₀ (by positivity) positive).mpr
  change (3 + (1 + t) ^ k) * (2 : ℝ) ^ b < _
  have sq : 1 ≤ ((2 : ℝ) ^ b) ^ 2 := one_le_pow₀ one
  have cube : ((2 : ℝ) ^ b) ^ 3 ≤ ((2 : ℝ) ^ b) ^ 4 := pow_le_pow_right₀ one (by decide)
  nlinarith [mul_le_mul_of_nonneg_right hpow positive.le, mul_le_mul_of_nonneg_right sq positive.le]

private def tailFunctional : ℝ[X] →ₗ[ℝ] ℝ where
  toFun p := ∫ x : ℝ in (3 / 4)..1, p.eval x
  map_add' p q := by
    simp only [eval_add]
    exact intervalIntegral.integral_add (p.continuous.intervalIntegrable _ _)
      (q.continuous.intervalIntegrable _ _)
  map_smul' r p := by simp [smul_eq_C_mul, intervalIntegral.integral_const_mul]

private theorem tail_budget (k : ℕ) :
    (1 / 2 : ℝ) * (3 / 4) ^ k + (1 / 2) * 4 * tailFunctional (rightMap ^ k) ≤ 4 * tailFunctional (X ^ k) := by
  have lift := intervalIntegral.smul_integral_comp_add_mul
    (a := (3 / 4 : ℝ)) (b := 1) (fun x : ℝ => x ^ k) (1 / 2) (1 / 2)
  have joined := intervalIntegral.integral_add_adjacent_intervals
    (μ := volume) (a := (3 / 4 : ℝ)) (b := 7 / 8) (c := 1) (f := fun x : ℝ => x ^ k)
    ((continuous_id.pow k).intervalIntegrable _ _) ((continuous_id.pow k).intervalIntegrable _ _)
  have pay := intervalIntegral.integral_mono_on (μ := volume) (a := (3 / 4 : ℝ)) (b := 7 / 8) (by norm_num)
    (f := fun _ => (3 / 4 : ℝ) ^ k) (g := fun x => x ^ k)
    (continuous_const.intervalIntegrable _ _) ((continuous_id.pow k).intervalIntegrable _ _)
    (fun x hx => pow_le_pow_left₀ (by norm_num) hx.1 _)
  norm_num only [smul_eq_mul, intervalIntegral.integral_const,
    show (7 / 8 : ℝ) - 3 / 4 = 1 / 8 by norm_num, show (1 / 2 : ℝ) + 1 / 2 * (3 / 4) = 7 / 8 by norm_num,
    show (1 / 2 : ℝ) + 1 / 2 * 1 = 1 by norm_num] at pay lift
  simp only [tailFunctional, rightMap, LinearMap.coe_mk, AddHom.coe_mk, eval_pow, eval_X, eval_add, eval_C, eval_mul]
  linarith only [pay, lift, joined]

private theorem tail_bounds (k : ℕ) : 0 ≤ tailFunctional (X ^ k) ∧ tailFunctional (X ^ k) ≤ 1 / ((k : ℝ) + 1) := by
  change 0 ≤ ∫ x : ℝ in (3 / 4 : ℝ)..1, (X ^ k : ℝ[X]).eval x ∧ _
  simp only [eval_pow, eval_X]
  have h := intervalIntegral.integral_add_adjacent_intervals
    (μ := volume) (a := (0 : ℝ)) (b := 3 / 4) (c := 1) (f := fun x : ℝ => x ^ k)
    ((continuous_id.pow k).intervalIntegrable _ _) ((continuous_id.pow k).intervalIntegrable _ _)
  have nonneg (a b : ℝ) (h0 : 0 ≤ a) (hab : a ≤ b) : 0 ≤ ∫ x : ℝ in a..b, x ^ k :=
    intervalIntegral.integral_nonneg hab (fun x hx => pow_nonneg (h0.trans hx.1) _)
  refine ⟨nonneg _ _ (by norm_num) (by norm_num), ?_⟩
  have hh : (∫ x : ℝ in (0 : ℝ)..1, x ^ k) = 1 / ((k : ℝ) + 1) := by simp [integral_pow]
  simp only [tailFunctional, LinearMap.coe_mk, AddHom.coe_mk, eval_pow, eval_X]
  linarith only [h, hh, nonneg 0 (3 / 4) le_rfl (by norm_num)]

private theorem affine_domination (F M : ℝ[X] →ₗ[ℝ] ℝ)
    (h : ∀ j : ℕ, |F (X ^ j)| ≤ M (X ^ j)) (k : ℕ) :
    |F (rightMap ^ k)| ≤ M (rightMap ^ k) := by
  have aux (n j : ℕ) : |F (X ^ j * rightMap ^ n)| ≤ M (X ^ j * rightMap ^ n) := by
    induction n generalizing j with
    | zero => simpa using h j
    | succ n ih =>
      have hp : X ^ j * rightMap ^ (n + 1) = (1 / 2 : ℝ) • (X ^ j * rightMap ^ n) + (1 / 2 : ℝ) • (X ^ (j + 1) * rightMap ^ n) := by
        rw [pow_succ rightMap, pow_succ X, smul_eq_C_mul, smul_eq_C_mul]; dsimp [rightMap]; ring
      rw [hp, map_add, map_add, map_smul, map_smul, map_smul, map_smul]
      simp only [smul_eq_mul]
      refine (abs_add_le ..).trans ?_
      rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
      linarith only [ih j, ih (j + 1)]
  simpa using aux k 0

private def RelModes (n : ℕ) (e : ℕ → ℝ) : Prop :=
  ∃ w q : Fin n → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ (∑ i, w i) = 1 ∧
    ∀ k : ℕ, |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| ≤ e k

private def relCoeff (p : ℕ) : ℝ := 4 * (2 / 3 : ℝ) ^ p

private theorem local_rel_rule (p : ℕ) : RelModes (p + 1) (fun k => relCoeff p * (3 / 2 : ℝ) ^ k) := by
  have raw := panel_envelope p 0
  change RelModes ((0 + 1) * (p + 1)) _ at raw
  rw [show (0 + 1) * (p + 1) = p + 1 by omega] at raw
  obtain ⟨w, q, hp, hw, he⟩ := raw
  refine ⟨w, q, hp, hw, fun k => ?_⟩
  by_cases hk : k ≤ p
  · have h := he k
    norm_num only [pow_zero, inv_one, one_add_one_eq_two] at h
    refine h.trans ?_
    have hk' : (2 : ℝ) ^ k ≤ 2 ^ p := pow_le_pow_right₀ (by norm_num) hk
    have h1 : 1 ≤ (2 : ℝ) ^ p := one_le_pow₀ (by norm_num)
    have ht : (1 / 2 : ℝ) ^ p ≤ (2 / 3 : ℝ) ^ p := pow_le_pow_left₀ (by norm_num) (by norm_num) _
    have H : ((2 : ℝ) ^ (2 * p))⁻¹ * (3 + 2 ^ k) ≤ 4 * (1 / 2 : ℝ) ^ p := by
      rw [Nat.mul_comm 2 p, pow_mul, one_div, inv_pow]; field_simp; nlinarith
    exact H.trans ((mul_le_mul_of_nonneg_left ht (by norm_num)).trans
      (le_mul_of_one_le_right (by positivity) (one_le_pow₀ (by norm_num))))
  · have pos : 0 ≤ ∑ i, w i * q i ^ k := Finset.sum_nonneg fun i _ =>
      mul_nonneg (hp i).1.le (pow_nonneg (hp i).2.1.le _)
    have bound : ∑ i, w i * q i ^ k ≤ 1 := by
      rw [← hw]; exact Finset.sum_le_sum fun i _ =>
        mul_le_of_le_one_right (hp i).1.le (pow_le_one₀ (hp i).2.1.le (hp i).2.2.le)
    have hr : 1 / ((k : ℝ) + 1) ≤ 1 := (div_le_iff₀ (by positivity)).mpr (by simp)
    have e : |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| ≤ 1 := abs_le.mpr
      ⟨by linarith [show 0 ≤ 1 / ((k : ℝ) + 1) by positivity], by linarith⟩
    have hpk : (3 / 2 : ℝ) ^ p ≤ (3 / 2) ^ k := pow_le_pow_right₀ (by norm_num) (by omega)
    have unit : (2 / 3 : ℝ) ^ p * (3 / 2) ^ p = 1 := by rw [← mul_pow]; norm_num
    exact e.trans (by dsimp [relCoeff]; nlinarith [mul_le_mul_of_nonneg_left hpk (show 0 ≤ (2 / 3 : ℝ) ^ p by positivity)])

private def panelWidth (L : ℕ) : ℝ := (1 / 2) ^ L
private def panelOuter (L : ℕ) : ℝ := 1 + panelWidth L / 2

private theorem rel_majorant (p L : ℕ) : RelModes ((L + 1) * (p + 1))
    (fun k => relCoeff p * (4 * tailFunctional (X ^ k) + panelWidth L * (panelOuter L) ^ k)) := by
  classical
  obtain ⟨u, t, ht, hu, localFit⟩ := local_rel_rule p
  have cpos : 0 ≤ relCoeff p := by dsimp [relCoeff]; positivity
  induction L with
  | zero =>
    rw [show (0 + 1) * (p + 1) = p + 1 by omega]
    refine ⟨u, t, ht, hu, fun k => (localFit k).trans ?_⟩
    have hx : panelOuter 0 = (3 / 2 : ℝ) := by norm_num [panelOuter, panelWidth]
    change relCoeff p * (3 / 2 : ℝ) ^ k ≤ relCoeff p * (4 * tailFunctional (X ^ k) + panelWidth 0 * (panelOuter 0) ^ k)
    rw [hx, show panelWidth 0 = 1 by simp [panelWidth], one_mul]
    exact mul_le_mul_of_nonneg_left (by linarith [(tail_bounds k).1]) cpos
  | succ L ih =>
    obtain ⟨w, q, hpos, hw, hfit⟩ := ih
    rw [show (L + 1 + 1) * (p + 1) = (p + 1) + (L + 1) * (p + 1) by rw [Nat.succ_mul]; omega]
    let w' : Fin ((p + 1) + (L + 1) * (p + 1)) → ℝ :=
      Fin.append (fun i => (1 / 2 : ℝ) * u i) (fun i => (1 / 2 : ℝ) * w i)
    let q' : Fin ((p + 1) + (L + 1) * (p + 1)) → ℝ :=
      Fin.append (fun i => (1 / 2 : ℝ) * t i) (fun i => (1 / 2 : ℝ) + (1 / 2) * q i)
    refine ⟨w', q', ?_, ?_, fun k => ?_⟩
    · intro i
      refine Fin.addCases (fun j => ?_) (fun j => ?_) i
      · simp only [w', q', Fin.append_left]
        exact ⟨by linarith [(ht j).1], by linarith [(ht j).2.1], by linarith [(ht j).2.2]⟩
      · simp only [w', q', Fin.append_right]
        exact ⟨by linarith [(hpos j).1], by linarith [(hpos j).2.1], by linarith [(hpos j).2.2]⟩
    · simp only [w', Fin.sum_univ_add, Fin.append_left, Fin.append_right, ← Finset.mul_sum, hu, hw]
      norm_num
    · let F : ℝ[X] →ₗ[ℝ] ℝ := moment - ∑ j, w j • leval (q j)
      let M : ℝ[X] →ₗ[ℝ] ℝ := relCoeff p • ((4 : ℝ) • tailFunctional + panelWidth L • leval (panelOuter L))
      have mono (j : ℕ) : |F (X ^ j)| ≤ M (X ^ j) := by
        have hm : moment (X ^ j) = 1 / ((j : ℝ) + 1) := by simp [moment, integral_pow]
        simpa [F, M, hm, leval, LinearMap.sum_apply, mul_add] using hfit j
      have hout : (1 / 2 : ℝ) + (1 / 2) * panelOuter L = panelOuter (L + 1) := by
        simp [panelOuter, panelWidth, pow_succ]; ring
      let G := moment (rightMap ^ k) - ∑ i, w i * ((1 / 2 : ℝ) + (1 / 2) * q i) ^ k
      have right : |G| ≤ relCoeff p * (4 * tailFunctional (rightMap ^ k) + panelWidth L * (panelOuter (L + 1)) ^ k) := by
        have he := affine_domination F M mono k
        rw [← hout]
        simpa [G, F, M, leval, rightMap, LinearMap.sum_apply, mul_add] using he
      let E := (1 / 2 : ℝ) ^ k * (1 / ((k : ℝ) + 1) - ∑ i, u i * t i ^ k)
      have left : |E| ≤ relCoeff p * (3 / 4 : ℝ) ^ k := by
        dsimp [E]
        rw [abs_mul, abs_of_pos (pow_pos (by norm_num) _)]
        calc _ ≤ (1 / 2 : ℝ) ^ k * (relCoeff p * (3 / 2 : ℝ) ^ k) :=
              mul_le_mul_of_nonneg_left (localFit k) (by positivity)
          _ = _ := by rw [mul_left_comm, ← mul_pow]; norm_num
      have split : 1 / ((k : ℝ) + 1) - ∑ i, w' i * q' i ^ k = (1 / 2) * E + (1 / 2) * G := by
        have hm := moment_halves k
        have hp : moment (X ^ k) = 1 / ((k : ℝ) + 1) := by simp [moment, integral_pow]
        rw [hp] at hm
        rw [Fin.sum_univ_add]
        simp only [w', q', Fin.append_left, Fin.append_right, mul_pow, E, G]
        have hleft : (∑ i, (1 / 2 * u i) * ((1 / 2 : ℝ) ^ k * t i ^ k)) =
            (1 / 2) * (1 / 2 : ℝ) ^ k * (∑ i, u i * t i ^ k) := by
          rw [Finset.mul_sum]; apply Finset.sum_congr rfl; intro i _; ring
        rw [hleft]; simp_rw [mul_assoc, ← Finset.mul_sum]; linarith only [hm]
      rw [split]
      refine (abs_add_le ..).trans ?_
      rw [abs_mul (1 / 2 : ℝ) E, abs_mul (1 / 2 : ℝ) G, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
      rw [show panelWidth (L + 1) = panelWidth L * (1 / 2) by simp [panelWidth, pow_succ] ]
      dsimp only
      linarith only [left, right, mul_le_mul_of_nonneg_left (tail_budget k) cpos]

private theorem parameter_linear_bound (b : ℕ) : (b : ℝ) + 2 ≤ 2 * (2 : ℝ) ^ b := by
  induction b with
  | zero => norm_num
  | succ b ih => push_cast; rw [pow_succ]; linarith only [ih, show 1 ≤ (2 : ℝ) ^ b from one_le_pow₀ (by norm_num)]

/-- Simultaneous finite-horizon and relative-precision upper bound with positive normalized weights
and all decay rates strictly inside `(0, 1)`. -/
theorem joint_relative_upper (b L H : ℕ) (h : H ≤ (b + 1) * 2 ^ L) :
    ∃ w q : Fin ((L + 1) * (8 * b + 25)) → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ (∑ i, w i) = 1 ∧
      ∀ k ≤ H, ((k : ℝ) + 1) * |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| < ((2 : ℝ) ^ b)⁻¹ := by
  obtain ⟨w, q, hpos, hw, he⟩ := rel_majorant (8 * b + 24) L
  refine ⟨w, q, hpos, hw, fun k hk => ?_⟩
  have hwpos : 0 < panelWidth L := by dsimp [panelWidth]; positivity
  have hwl : panelWidth L ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
  have hab : panelWidth L = ((2 : ℝ) ^ L)⁻¹ := by simp [panelWidth, inv_pow]
  have hk' : (k : ℝ) ≤ (b + 1) * (2 : ℝ) ^ L := by exact_mod_cast hk.trans h
  have hkt : (k : ℝ) * panelWidth L ≤ b + 1 := by
    rw [hab, ← div_eq_mul_inv]; exact (div_le_iff₀ (by positivity)).mpr hk'
  have hk1 : ((k : ℝ) + 1) * panelWidth L ≤ b + 2 := by linarith
  have hexp : (panelOuter L) ^ k ≤ (4 : ℝ) ^ (b + 1) := calc
    _ ≤ (Real.exp (panelWidth L)) ^ k := pow_le_pow_left₀ (by dsimp [panelOuter]; positivity)
      (by dsimp [panelOuter]; linarith only [Real.add_one_le_exp (panelWidth L), hwpos]) _
    _ = Real.exp (k * panelWidth L) := (Real.exp_nat_mul ..).symm
    _ ≤ Real.exp ((b : ℝ) + 1) := Real.exp_le_exp.mpr hkt
    _ = (Real.exp 1) ^ (b + 1) := by rw [← Real.exp_nat_mul]; simp
    _ ≤ _ := pow_le_pow_left₀ (Real.exp_pos _).le (by linarith [Real.exp_one_lt_d9]) _
  have hbound : ((k : ℝ) + 1) * tailFunctional (X ^ k) ≤ 1 := by
    have := (le_div_iff₀ (show 0 < (k : ℝ) + 1 by positivity)).mp (tail_bounds k).2
    linarith
  have hrem := mul_le_mul hk1 hexp (show 0 ≤ (panelOuter L) ^ k by dsimp [panelOuter]; positivity)
    (show 0 ≤ (b : ℝ) + 2 by positivity)
  let R := (2 : ℝ) ^ b
  have hr : 1 ≤ R := one_le_pow₀ (by norm_num)
  have hpoly : (b : ℝ) + 2 ≤ 2 * R := parameter_linear_bound b
  have hfour : (4 : ℝ) ^ (b + 1) = 4 * R ^ 2 := by
    dsimp [R]; rw [pow_succ, show (4 : ℝ) = 2 ^ 2 by norm_num, ← pow_mul, Nat.mul_comm, pow_mul]; ring
  rw [hfour] at hrem
  have hall : ((k : ℝ) + 1) * (4 * tailFunctional (X ^ k) + panelWidth L * (panelOuter L) ^ k) ≤ 4 + 8 * R ^ 3 := by
    nlinarith only [hbound, hrem, mul_le_mul_of_nonneg_right hpoly (show 0 ≤ 4 * R ^ 2 by positivity)]
  have small : relCoeff (8 * b + 24) ≤ 4 * ((2 : ℝ) ^ (4 * b + 12))⁻¹ := by
    dsimp [relCoeff]
    rw [show 8 * b + 24 = 2 * (4 * b + 12) by omega, pow_mul, ← inv_pow]
    exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by norm_num) (by norm_num) _) (by norm_num)
  have denom : (2 : ℝ) ^ (4 * b + 12) = R ^ 4 * 4096 := by
    dsimp [R]; rw [pow_add, Nat.mul_comm 4 b, pow_mul]; norm_num
  have positive : 0 < R := by linarith
  have hC : 0 ≤ relCoeff (8 * b + 24) := by dsimp [relCoeff]; positivity
  calc
    _ ≤ ((k : ℝ) + 1) * (relCoeff (8 * b + 24) * (4 * tailFunctional (X ^ k) + panelWidth L * (panelOuter L) ^ k)) :=
      mul_le_mul_of_nonneg_left (he k) (by positivity)
    _ = relCoeff (8 * b + 24) * (((k : ℝ) + 1) * (4 * tailFunctional (X ^ k) + panelWidth L * (panelOuter L) ^ k)) := by ring
    _ ≤ relCoeff (8 * b + 24) * (4 + 8 * R ^ 3) := mul_le_mul_of_nonneg_left hall hC
    _ ≤ (4 * ((2 : ℝ) ^ (4 * b + 12))⁻¹) * (4 + 8 * R ^ 3) := mul_le_mul_of_nonneg_right small (by positivity)
    _ < _ := by
      rw [denom]
      change (4 * (R ^ 4 * 4096)⁻¹) * (4 + 8 * R ^ 3) < R⁻¹
      rw [← one_div R]; field_simp
      nlinarith only [one_le_pow₀ hr (n := 3)]

end JointPanelQuadrature

section SparseCauchyAndRowCertificates

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- Symmetric positive Cauchy matrix `C_{i,j} = 1 / (a_i + a_j)`. -/
def cauchy (a : ι → ℝ) : Matrix ι ι ℝ := Matrix.of fun i j => 1 / (a i + a j)

/-- Ratio product `∏_{l ≠ i} (a_i + a_l) / |a_i - a_l|`. -/
def ratioProduct (a : ι → ℝ) (i : ι) := ∏ l ∈ univ.erase i, (a i + a l) / |a i - a l|

private def cauchyDenom (a : ι → ℝ) (i : ι) := ∏ l, (a i + a l)
private def cauchyDiff (a : ι → ℝ) (i : ι) := ∏ l ∈ univ.erase i, (a l - a i)
private def cauchyLeftInverse (a : ι → ℝ) : Matrix ι ι ℝ :=
  Matrix.of fun j i => cauchyDenom a i * (Lagrange.basis univ a i).eval (-a j) / cauchyDiff a j

private theorem cauchyDiff_ne {a : ι → ℝ} (hinj : Function.Injective a) (j : ι) : cauchyDiff a j ≠ 0 := by
  apply Finset.prod_ne_zero_iff.mpr
  exact fun l hl => sub_ne_zero.mpr (hinj.ne (Finset.mem_erase.mp hl).1)

private theorem cauchyLeftInverse_mul {a : ι → ℝ} (ha : ∀ i, 0 < a i) (hinj : Function.Injective a) :
    cauchyLeftInverse a * cauchy a = 1 := by
  ext j k
  let P : ℝ[X] := ∏ l ∈ univ.erase k, (X + C (a l))
  have evalP (x : ℝ) : P.eval x = ∏ l ∈ univ.erase k, (x + a l) := by simp [P, eval_prod]
  have hdeg : P.degree < #(univ : Finset ι) := by
    apply degree_le_natDegree.trans_lt
    apply WithBot.coe_lt_coe.mpr
    refine (natDegree_prod_le ..).trans_lt ?_
    simpa [natDegree_X_add_C] using Finset.card_erase_lt_of_mem (mem_univ k)
  have hinterp := congrArg (Polynomial.eval (-a j)) (Lagrange.eq_interpolate hinj.injOn hdeg)
  simp only [Lagrange.interpolate_apply, eval_finsetSum, eval_mul, eval_C] at hinterp
  have hden (i : ι) : cauchyDenom a i / (a i + a k) = P.eval (a i) := by
    rw [evalP, eq_comm, eq_div_iff (add_pos (ha i) (ha k)).ne']
    exact Finset.prod_erase_mul _ _ (mem_univ k)
  have hmat : (cauchyLeftInverse a * cauchy a) j k = P.eval (-a j) / cauchyDiff a j := by
    rw [Matrix.mul_apply, hinterp, Finset.sum_div]
    apply Finset.sum_congr rfl
    intro i _
    simp only [cauchyLeftInverse, cauchy, Matrix.of_apply, ← hden]
    ring
  rw [hmat, Matrix.one_apply]
  by_cases hjk : j = k
  · subst k
    simp only [evalP]
    change (∏ l ∈ univ.erase j, (-a j + a l)) / cauchyDiff a j = 1
    simpa [cauchyDiff, sub_eq_neg_add] using div_self (cauchyDiff_ne hinj j)
  · rw [if_neg hjk, evalP]
    have hz : (∏ l ∈ univ.erase k, (-a j + a l)) = 0 := by
      apply Finset.prod_eq_zero (Finset.mem_erase.mpr ⟨hjk, mem_univ j⟩); ring
    rw [hz, zero_div]

/-- Exact absolute entry formula for the inverse of a symmetric positive Cauchy matrix. -/
theorem cauchy_inverse_abs {a : ι → ℝ} (ha : ∀ i, 0 < a i) (hinj : Function.Injective a) (j i : ι) :
    |(cauchy a)⁻¹ j i| = 4 * a j * a i / (a j + a i) * ratioProduct a j * ratioProduct a i := by
  let B (i : ι) := ∏ l ∈ univ.erase i, |a i - a l|
  let C' (i : ι) := ∏ l ∈ univ.erase i, (a i + a l)
  let U := ∏ l ∈ univ.erase i, (a j + a l)
  have hb (k : ι) : B k ≠ 0 := Finset.prod_ne_zero_iff.mpr fun l hl =>
    abs_ne_zero.mpr (sub_ne_zero.mpr (hinj.ne (Finset.mem_erase.mp hl).1.symm))
  have hd (k : ι) : cauchyDenom a k = (2 * a k) * C' k := by
    rw [cauchyDenom, ← univ.mul_prod_erase (fun l => a k + a l) (mem_univ k)]; ring
  have hU : U * (a j + a i) = cauchyDenom a j := Finset.prod_erase_mul _ _ (mem_univ i)
  have hr (k : ι) : ratioProduct a k = C' k / B k := Finset.prod_div_distrib _ _
  have habs (k : ι) : |cauchyDiff a k| = B k := by
    rw [cauchyDiff, Finset.abs_prod]
    exact Finset.prod_congr rfl fun l _ => abs_sub_comm _ _
  have hl : |(Lagrange.basis univ a i).eval (-a j)| = U / B i := by
    rw [Lagrange.basis, eval_prod, Finset.abs_prod, ← Finset.prod_div_distrib]
    apply Finset.prod_congr rfl
    intro l _
    simp only [Lagrange.basisDivisor, eval_mul, eval_C, eval_sub, eval_X, abs_mul, abs_inv]
    rw [show -a j - a l = -(a j + a l) by ring, abs_neg, abs_of_pos (add_pos (ha j) (ha l))]
    ring
  have hdpos : 0 < cauchyDenom a i := Finset.prod_pos fun l _ => add_pos (ha i) (ha l)
  rw [Matrix.inv_eq_left_inv (cauchyLeftInverse_mul ha hinj), cauchyLeftInverse, Matrix.of_apply,
    abs_div, abs_mul, abs_of_pos hdpos, hl, habs, hr, hr, hd]
  rw [hd] at hU
  have hs := (add_pos (ha j) (ha i)).ne'
  field_simp [hb, hs]
  linear_combination (2 * a i * C' i) * hU

/-- Componentwise Cauchy inverse mass bound from node ceiling `A` and ratio-product ceiling `P`. -/
theorem cauchy_inverse_mass_bound {a : ι → ℝ} (ha : ∀ i, 0 < a i) (hinj : Function.Injective a)
    (A P : ℝ) (hu : ∀ i, a i ≤ A) (hp : ∀ i, ratioProduct a i ≤ P) :
    (∑ i, ∑ j, |(cauchy a)⁻¹ i j|) ≤ (Fintype.card ι : ℝ) ^ 2 * (4 * A * P ^ 2) := by
  have hprod (i : ι) : 0 ≤ ratioProduct a i :=
    Finset.prod_nonneg fun j _ => div_nonneg (add_pos (ha i) (ha j)).le (abs_nonneg _)
  have each (i j : ι) : |(cauchy a)⁻¹ i j| ≤ 4 * A * P ^ 2 := by
    rw [cauchy_inverse_abs ha hinj]
    have hfrac : 4 * a i * a j / (a i + a j) ≤ 4 * A := by
      apply (div_le_iff₀ (add_pos (ha i) (ha j))).mpr
      have h1 := mul_le_mul_of_nonneg_right (hu i) (ha j).le
      have h2 := mul_nonneg (le_trans (ha i).le (hu i)) (ha i).le
      nlinarith
    have h4 : 0 ≤ 4 * A := by linarith [(ha i).le, hu i]
    calc
      _ ≤ (4 * A) * P * P := mul_le_mul (mul_le_mul hfrac (hp i) (hprod _) h4)
        (hp j) (hprod _) (mul_nonneg h4 ((hprod i).trans (hp i)))
      _ = _ := by ring
  calc
    _ ≤ ∑ _i : ι, ∑ _j : ι, 4 * A * P ^ 2 :=
      Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => each i j
    _ = _ := by simp only [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]; ring

/-- Integer Cauchy samples force full sample-block width whenever `δ * inverseMass < 1`. -/
theorem width_of_integer_cauchy_samples {n : ℕ} (a : ι → ℕ) (ha : ∀ i, 0 < a i)
    (hinj : Function.Injective a) (x : Fin n → ℝ)
    (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ) (β δ : ℝ) (hδ : 0 ≤ δ)
    (hsmall : δ * (∑ i, ∑ j, |(cauchy (fun i => (a i : ℝ)))⁻¹ i j|) < 1)
    (hfit : ∀ i j, |needleOutput β (a j + (a i - 1)) - o ((T ^ (a j + (a i - 1))) x)| ≤ δ) :
    Fintype.card ι ≤ n := by
  let e := (Fintype.equivFin ι).symm
  let a' (i : ι) : ℝ := a i
  let H := cauchy a'
  let R := H⁻¹
  have hR : R * H = 1 := by
    have hp (i : ι) : 0 < a' i := Nat.cast_pos.mpr (ha i)
    have hj : Function.Injective a' := by intro i j he; exact hinj (Nat.cast_inj.mp he)
    change (cauchy a')⁻¹ * cauchy a' = 1
    rw [Matrix.inv_eq_left_inv (cauchyLeftInverse_mul hp hj), cauchyLeftInverse_mul hp hj]
  let p (i : Fin (Fintype.card ι)) := List.replicate (a (e i)) ()
  let s (i : Fin (Fintype.card ι)) := List.replicate (a (e i) - 1) ()
  apply width_ge_of_invertible_block x (fun _ : Unit => T) o p s
  apply det_ne_zero_of_inverse_budget (H.submatrix e e) (R.submatrix e e) _
    (by rw [Matrix.submatrix_mul_equiv, hR, Matrix.submatrix_one_equiv]) δ hδ
  · intro i j
    change |1 / ((a (e i) : ℝ) + (a (e j) : ℝ)) -
      o (wordMap (fun _ : Unit => T) (List.replicate (a (e j)) () ++ List.replicate (a (e i) - 1) ()) x)| ≤ δ
    rw [← List.replicate_add, unary_word_power]
    have h := hfit (e i) (e j)
    rw [needleOutput_eq, Nat.cast_add, Nat.cast_sub (by have := ha (e i); omega), Nat.cast_one] at h
    simpa only [show (a (e j) : ℝ) + ((a (e i) : ℝ) - 1) + 1 = (a (e i) : ℝ) + (a (e j) : ℝ) by ring] using h
  · change δ * (∑ i, ∑ j, |R (e i) (e j)|) < 1
    have hsum (i : ι) : (∑ j, |R i (e j)|) = ∑ j, |R i j| := e.sum_comp (fun j => |R i j|)
    simp only [hsum]
    rw [e.sum_comp (fun i => ∑ j, |R i j|)]
    exact hsmall

private theorem grid_budget (q : ℕ) (hq : 0 < q) (a : Fin q × Fin q → ℕ) (ha : ∀ i, 0 < a i)
    (hinj : Function.Injective a) (hu : ∀ i, a i ≤ 4 ^ q * (2 * q))
    (hratio : ∀ i, ratioProduct (fun i => (a i : ℝ)) i ≤ (2 : ℝ) ^ (18 * q)) :
    (∑ i, ∑ j, |(cauchy (fun i => (a i : ℝ)))⁻¹ i j|) ≤ (2 : ℝ) ^ (48 * q) := by
  let z : ℝ := 2 ^ q
  have hz : 2 ≤ z := by
    have h := pow_le_pow_right₀ (by norm_num : (1 : ℝ) ≤ 2) (show 1 ≤ q by omega)
    simpa [z] using h
  have hqz : (q : ℝ) ≤ z := by dsimp [z]; exact_mod_cast (Nat.lt_two_pow_self (n := q)).le
  have h0 : 0 ≤ z := by linarith
  have hu' (i) : (a i : ℝ) ≤ (4 : ℝ) ^ q * (2 * q) := by exact_mod_cast hu i
  have h := cauchy_inverse_mass_bound (fun i => Nat.cast_pos.mpr (ha i))
    (fun _ _ he => hinj (Nat.cast_inj.mp he)) _ _ hu' hratio
  refine h.trans ?_
  simp only [Fintype.card_prod, Fintype.card_fin, Nat.cast_mul]
  rw [show (4 : ℝ) ^ q = z ^ 2 by dsimp [z]; rw [← pow_mul, mul_comm]; norm_num [pow_mul],
    show (2 : ℝ) ^ (18 * q) = z ^ 18 by dsimp [z]; rw [← pow_mul, mul_comm],
    show (2 : ℝ) ^ (48 * q) = z ^ 48 by dsimp [z]; rw [← pow_mul, mul_comm] ]
  calc
    _ = 8 * (q : ℝ) ^ 5 * z ^ 38 := by ring
    _ ≤ z ^ 3 * z ^ 5 * z ^ 38 := by
      gcongr
      · nlinarith [pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 2) hz 3]
    _ = z ^ 46 := by ring
    _ ≤ z ^ 48 := pow_le_pow_right₀ (by linarith) (by decide)

private theorem finite_error_of_grid (q n : ℕ) (hn : n < q * q)
    (a : Fin q × Fin q → ℕ) (ha : ∀ i, 0 < a i) (hinj : Function.Injective a)
    (hu : ∀ i, a i ≤ 4 ^ q * (2 * q))
    (hmass : (∑ i, ∑ j, |(cauchy (fun i => (a i : ℝ)))⁻¹ i j|) ≤ (2 : ℝ) ^ (48 * q))
    (x : Fin n → ℝ) (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ))
    (o : (Fin n → ℝ) →ₗ[ℝ] ℝ) (β : ℝ) :
    ∃ k ≤ 4 ^ q * (4 * q), ((2 : ℝ) ^ (48 * q))⁻¹ ≤ |needleOutput β k - o ((T ^ k) x)| := by
  let E (k : ℕ) := |needleOutput β k - o ((T ^ k) x)|
  let W := 4 ^ q * (4 * q)
  obtain ⟨k, hk, hmax⟩ := (Finset.range (W + 1)).exists_max_image E ⟨0, Finset.mem_range.mpr (by omega)⟩
  refine ⟨k, Nat.lt_succ_iff.mp (Finset.mem_range.mp hk), ?_⟩
  by_contra! h
  have hfit (i j) : E (a j + (a i - 1)) ≤ E k := by
    apply hmax _ (Finset.mem_range.mpr ?_)
    have hw : W = 4 ^ q * (2 * q) + 4 ^ q * (2 * q) := by dsimp [W]; ring
    have := hu i; have := hu j; omega
  have hsmall : E k * (∑ i, ∑ j, |(cauchy (fun i => (a i : ℝ)))⁻¹ i j|) < 1 := by
    have hp : 0 < (2 : ℝ) ^ (48 * q) := by positivity
    refine (mul_le_mul_of_nonneg_left hmass (abs_nonneg _)).trans_lt ?_
    exact (mul_lt_mul_of_pos_right h hp).trans_eq (inv_mul_cancel₀ hp.ne')
  have hwid := width_of_integer_cauchy_samples a ha hinj x T o β (E k) (abs_nonneg _) hsmall hfit
  simp only [Fintype.card_prod, Fintype.card_fin] at hwid
  omega

/-- Strict all-horizons absolute tolerance using a real stationary linear update. -/
def FitsAt (ε : ℝ) (n : ℕ) : Prop :=
  ∃ (x : Fin n → ℝ) (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ),
    ∀ k : ℕ, |1 / ((k : ℝ) + 1) - o ((T ^ k) x)| < ε

/-- A `b`-bit absolute error threshold for the complete scalar output sequence. -/
def Fits (b n : ℕ) : Prop := FitsAt ((2 : ℝ) ^ b)⁻¹ n

/-- Absolute inverse mass for the explicit `q × q` grid of integer scales and offsets. -/
theorem sparse_grid_inverse_budget (q : ℕ) (hq : 0 < q) :
    (∑ i, ∑ j, |(cauchy (fun i : Fin q × Fin q => (node q i : ℝ)))⁻¹ i j|) ≤ (2 : ℝ) ^ (48 * q) :=
  grid_budget q hq (node q) (node_pos q hq) (node_injective q hq) (node_le q hq)
    (node_ratio_product_le q hq)

/-- Every stationary real linear response of width `< q²` incurs error `≥ 2^{-48q}` inside
`k ≤ 4^q * (4q)`. -/
theorem finite_horizon_width_obstruction (q n : ℕ) (hq : 0 < q) (hn : n < q * q)
    (x : Fin n → ℝ) (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ))
    (o : (Fin n → ℝ) →ₗ[ℝ] ℝ) (β : ℝ) :
    ∃ k ≤ 4 ^ q * (4 * q), ((2 : ℝ) ^ (48 * q))⁻¹ ≤ |needleOutput β k - o ((T ^ k) x)| :=
  finite_error_of_grid q n hn (node q) (node_pos q hq) (node_injective q hq) (node_le q hq)
    (sparse_grid_inverse_budget q hq) x T o β

/-- Inverting the finite obstruction gives a quadratic lower bound in dyadic precision `b`. -/
theorem width_ge_of_dyadic_precision (b n : ℕ) (hfit : Fits b n) : (b / 48) ^ 2 ≤ n := by
  obtain ⟨x, T, o, h⟩ := hfit
  by_contra! hsmall
  let q := b / 48
  have hn : n < q * q := by simpa [q, pow_two] using hsmall
  have hq : 0 < q := by by_contra! hz; have := Nat.le_zero.mp hz; simp [this] at hn
  obtain ⟨k, _, he⟩ := finite_horizon_width_obstruction q n hq hn x T o 0
  rw [needleOutput_eq] at he
  have hqb : 48 * q ≤ b := by dsimp [q]; omega
  have hpow := pow_le_pow_right₀ (by norm_num : (1 : ℝ) ≤ 2) hqb
  exact (lt_irrefl _ <| (h k).trans_le ((inv_anti₀ (by positivity) hpow).trans he))

/-- Positive stable diagonal dynamics give the companion quadratic upper bound in `b`. -/
theorem dyadic_width_exists (b : ℕ) : Fits b ((2 * b + 3) * (b + 2) + 1) := by
  have heqn : (2 * (b + 1) + 1) * ((b + 1) + 1) + 1 = (2 * b + 3) * (b + 2) + 1 := by ring
  rw [← heqn]
  obtain ⟨w, q, _, _, he⟩ := positive_modes_root_exponential (b + 1)
  let n := (2 * (b + 1) + 1) * ((b + 1) + 1) + 1
  let T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ) := LinearMap.pi fun i => q i • LinearMap.proj i
  let o : (Fin n → ℝ) →ₗ[ℝ] ℝ := ∑ i, w i • LinearMap.proj i
  let x : Fin n → ℝ := fun _ => 1
  have hs (k : ℕ) (i : Fin n) : (T ^ k) x i = q i ^ k := by
    induction k with
    | zero => simp [x]
    | succ k ih =>
      rw [pow_succ' T, Module.End.mul_apply, pow_succ' (q i)]
      change q i * ((T ^ k) x i) = _; rw [ih]
  refine ⟨x, T, o, fun k => ?_⟩
  have hout : o ((T ^ k) x) = ∑ i, w i * q i ^ k := by
    simp only [o, LinearMap.sum_apply, LinearMap.smul_apply, LinearMap.proj_apply, smul_eq_mul, hs]
  rw [hout]
  refine (he k).trans_lt ?_
  have hp : (0 : ℝ) < (1 / 2 : ℝ) ^ b := by positivity
  calc
    2 * (2 / 3 : ℝ) ^ (2 * (b + 1) + 1) = (16 / 27) * (4 / 9 : ℝ) ^ b := by
      rw [pow_succ, pow_mul, pow_succ]; norm_num; ring
    _ ≤ (16 / 27) * (1 / 2 : ℝ) ^ b := mul_le_mul_of_nonneg_left
      (pow_le_pow_left₀ (by norm_num) (by norm_num) b) (by norm_num)
    _ < (1 / 2 : ℝ) ^ b := by linarith
    _ = ((2 : ℝ) ^ b)⁻¹ := by simp

private theorem exists_allHorizon_fit (b : ℕ) : ∃ n, Fits b n := ⟨_, dyadic_width_exists b⟩

/-- Minimum real stationary linear state width for strict absolute error `2⁻ᵇ` on all horizons. -/
def minimumAllHorizonWidth (b : ℕ) : ℕ := by
  classical
  exact Nat.find (exists_allHorizon_fit b)

/-- The minimum all-horizon width at `b` bits of absolute precision grows quadratically in `b`. -/
theorem minimum_width_dyadic_bounds (b : ℕ) :
    (b / 48) ^ 2 ≤ minimumAllHorizonWidth b ∧ minimumAllHorizonWidth b ≤ (2 * b + 3) * (b + 2) + 1 := by
  classical
  exact ⟨width_ge_of_dyadic_precision b _ (Nat.find_spec (exists_allHorizon_fit b)),
    Nat.find_min' (exists_allHorizon_fit b) (dyadic_width_exists b)⟩

/-- Every absolute tolerance in `(0, 1]` sits in a dyadic bracket with quadratic lower and upper bounds. -/
theorem width_bounds_at_tolerance (ε : ℝ) (hε : 0 < ε) (h1 : ε ≤ 1) :
    ∃ b : ℕ, ((2 : ℝ) ^ (b + 1))⁻¹ < ε ∧ ε ≤ ((2 : ℝ) ^ b)⁻¹ ∧
      (∀ n, FitsAt ε n → (b / 48) ^ 2 ≤ n) ∧ FitsAt ε ((2 * (b + 1) + 3) * ((b + 1) + 2) + 1) := by
  obtain ⟨b, hlo, hhi⟩ := exists_nat_pow_near_of_lt_one hε h1
    (by norm_num : (0 : ℝ) < 2⁻¹) (by norm_num : (2 : ℝ)⁻¹ < 1)
  rw [inv_pow] at hlo hhi
  refine ⟨b, hlo, hhi, fun n hn => ?_, ?_⟩
  · obtain ⟨x, T, o, h⟩ := hn
    exact width_ge_of_dyadic_precision b n ⟨x, T, o, fun k => (h k).trans_le hhi⟩
  · obtain ⟨x, T, o, h⟩ := dyadic_width_exists (b + 1)
    exact ⟨x, T, o, fun k => (h k).trans hlo⟩

private theorem inverse_cauchy_mul {a : ι → ℝ} (hp : ∀ i, 0 < a i) (hi : Function.Injective a) :
    (cauchy a)⁻¹ * cauchy a = 1 := by
  classical
  rcases isEmpty_or_nonempty ι with _ | h
  · exact Subsingleton.elim _ _
  apply Matrix.nonsing_inv_mul
  by_contra hu
  obtain ⟨i⟩ := h
  have hP : 0 < ratioProduct a i := prod_pos fun j hj => div_pos (add_pos (hp i) (hp j))
    (abs_pos.mpr (sub_ne_zero.mpr (hi.ne (mem_erase.mp hj).1.symm)))
  have pos : 0 < |(cauchy a)⁻¹ i i| := by
    rw [cauchy_inverse_abs hp hi]
    exact mul_pos (mul_pos (div_pos (mul_pos (mul_pos (by norm_num) (hp i)) (hp i))
      (add_pos (hp i) (hp i))) hP) hP
  simp [Matrix.nonsing_inv_apply_not_isUnit _ hu] at pos

private theorem diag_cancel (d : ι → ℝ) (hd : ∀ i, 0 < d i) :
    Matrix.diagonal (fun i => (d i)⁻¹) * Matrix.diagonal d = 1 := by
  rw [Matrix.diagonal_mul_diagonal]
  simp [(hd _).ne']

/-- Preconditioning the Cauchy kernel bounds each absolute inverse row sum. -/
theorem scaled_inverse_row_certificate (a d : ι → ℝ) (ha : ∀ i, 0 < a i) (hd : ∀ i, 0 < d i)
    (hi : Function.Injective a) (q P S : ℝ) (hq : 0 < q)
    (hu : ∀ i, a i ≤ 2 * q * (d i) ^ 2) (hP : ∀ i, ratioProduct a i ≤ P)
    (hS : ∀ i, ∑ j, q * d i * d j / (a i + a j) ≤ S) :
    ∃ R : Matrix ι ι ℝ,
      R * (Matrix.of fun i j => q * d i * d j / (a i + a j)) = 1 ∧ ∀ i, ∑ j, |R i j| ≤ 16 * P ^ 2 * S := by
  let l (i : ι) := q * d i
  let G := Matrix.diagonal l * cauchy a * Matrix.diagonal d
  let R := Matrix.diagonal (fun i => (d i)⁻¹) * (cauchy a)⁻¹ * Matrix.diagonal (fun i => (l i)⁻¹)
  have hl (i : ι) : 0 < l i := mul_pos hq (hd i)
  have lp := diag_cancel l hl
  have dp := diag_cancel d hd
  have inv : R * G = 1 := by
    dsimp only [R, G]
    calc
      _ = Matrix.diagonal (fun i => (d i)⁻¹) * ((cauchy a)⁻¹ *
        ((Matrix.diagonal (fun i => (l i)⁻¹) * Matrix.diagonal l) * cauchy a)) * Matrix.diagonal d := by
          simp only [Matrix.mul_assoc]
      _ = _ := by rw [lp, Matrix.one_mul, inverse_cauchy_mul ha hi, Matrix.mul_one, dp]
  have g (i j) : G i j = q * d i * d j / (a i + a j) := by
    simp only [G, Matrix.mul_diagonal, Matrix.diagonal_mul, cauchy, Matrix.of_apply, l]; ring
  have gp (i j) : 0 ≤ G i j := by
    rw [g]; exact (div_pos (mul_pos (hl i) (hd j)) (add_pos (ha i) (ha j))).le
  have rp (i) : 0 ≤ ratioProduct a i :=
    prod_nonneg fun j _ => div_nonneg (add_pos (ha i) (ha j)).le (abs_nonneg _)
  have boundR (i j) : |R i j| ≤ (16 * P ^ 2) * G i j := by
    have eq : |R i j| =
        ((4 * a i * a j / (a i + a j)) / (d i * (q * d j))) * ratioProduct a i * ratioProduct a j := by
      simp only [R, Matrix.mul_diagonal, Matrix.diagonal_mul, abs_mul, abs_inv,
        abs_of_pos (hd i), abs_of_pos (hl j), cauchy_inverse_abs ha hi, l]; ring
    have pref : (4 * a i * a j / (a i + a j)) / (d i * (q * d j)) ≤ 16 * G i j := by
      rw [g]
      apply (div_le_iff₀ (mul_pos (hd i) (hl j))).mpr
      have h := mul_le_mul (hu i) (hu j) (ha j).le (by positivity)
      field_simp [show 0 < a i + a j from add_pos (ha i) (ha j)]
      nlinarith only [h]
    rw [eq]
    calc
      _ ≤ (16 * G i j) * P * P := mul_le_mul
        (mul_le_mul pref (hP i) (rp _) (by linarith [gp i j])) (hP j) (rp _)
        (mul_nonneg (by linarith [gp i j]) ((rp _).trans (hP i)))
      _ = _ := by ring
  have Hsum (i : ι) : ∑ j, G i j ≤ S := by simpa only [g] using hS i
  have eq : G = Matrix.of fun i j => q * d i * d j / (a i + a j) := Matrix.ext g
  refine ⟨R, eq ▸ inv, fun i => (sum_le_sum (fun j _ => boundR i j)).trans ?_⟩
  rw [← Finset.mul_sum]
  exact mul_le_mul_of_nonneg_left (Hsum i) (by positivity)

private def decay (s t : ℕ) : ℝ := if t < s then (1 / 2 : ℝ) ^ (s - 1 - t + 1) else (1 / 2 : ℝ) ^ (t - s)

private theorem decay_sum {L : ℕ} (s : Fin L) : ∑ t : Fin L, decay s.val t.val ≤ 3 := by
  let g (k : ℕ) := (1 / 2 : ℝ) ^ (k + 1)
  have geo (n : ℕ) : ∑ j ∈ range n, g j ≤ 1 := by
    have he (m : ℕ) : (∑ j ∈ range m, g j) = 1 - (1 / 2 : ℝ) ^ m := by
      induction m with
      | zero => simp
      | succ m ih => rw [sum_range_succ, ih]; dsimp [g]; rw [pow_succ]; ring
    rw [he]; linarith [pow_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2) n]
  let k := L - (s.val + 1)
  have eq : s.val + 1 + k = L := by dsimp [k]; omega
  have left : (∑ j ∈ range s.val, decay s.val j) = ∑ j ∈ range s.val, g j := by
    rw [← sum_range_reflect g s.val]
    exact sum_congr rfl fun j hj => by simp [decay, g, mem_range.mp hj]
  have right : (∑ j ∈ range k, decay s.val (s.val + 1 + j)) = ∑ j ∈ range k, g j := by
    apply sum_congr rfl
    intro j _
    simp [decay, g, show ¬ s.val + 1 + j < s.val by omega, show s.val + 1 + j - s.val = j + 1 by omega]
  rw [Fin.sum_univ_eq_sum_range (decay s.val), ← congrArg Finset.range eq, sum_range_add, sum_range_succ,
    left, right, show decay s.val s.val = 1 by simp [decay] ]
  linarith [geo s.val, geo k]

/-- Dyadic scale `2^s` associated to a rectangular grid index `(s, t)`. -/
def scale {L q : ℕ} (i : Fin L × Fin q) : ℝ := 2 ^ i.1.val

theorem node_bounds {L q : ℕ} (i : Fin L × Fin q) :
    (q : ℝ) * (scale i) ^ 2 ≤ node q i ∧ (node q i : ℝ) ≤ 2 * q * (scale i) ^ 2 := by
  have hp : (4 : ℝ) ^ i.1.val = (scale i) ^ 2 := by
    dsimp [scale]; rw [← pow_mul, Nat.mul_comm]; norm_num [pow_mul]
  simp only [node, Nat.cast_mul, Nat.cast_pow, Nat.cast_ofNat, Nat.cast_add, hp]
  have hi : (i.2.val : ℝ) ≤ q := by exact_mod_cast i.2.isLt.le
  have ha : 0 ≤ (i.2.val : ℝ) := by positivity
  constructor
  · nlinarith only [mul_nonneg (sq_nonneg (scale i)) ha]
  · nlinarith only [mul_le_mul_of_nonneg_left hi (sq_nonneg (scale i))]

theorem normalized_row_sum (q L : ℕ) (hq : 0 < q) (i : Fin L × Fin q) :
    (∑ j : Fin L × Fin q, (q : ℝ) * scale i * scale j / ((node q i : ℝ) + (node q j : ℝ))) ≤ 3 * q := by
  have hqr : (0 : ℝ) < q := by exact_mod_cast hq
  let K (i j : Fin L × Fin q) := (q : ℝ) * scale i * scale j / ((node q i : ℝ) + (node q j : ℝ))
  have sc (j : Fin L × Fin q) : 0 < scale j := by dsimp [scale]; positivity
  have pt (i j : Fin L × Fin q) : 0 < (node q i : ℝ) + (node q j : ℝ) :=
    add_pos (Nat.cast_pos.mpr (node_pos q hq i)) (Nat.cast_pos.mpr (node_pos q hq j))
  have ratio (i j : Fin L × Fin q) : K i j ≤ scale i / scale j := by
    apply (div_le_div_iff₀ (pt i j) (sc j)).mpr
    have hi : 0 ≤ (node q i : ℝ) := by positivity
    nlinarith only [mul_le_mul_of_nonneg_left (node_bounds j).1 (sc i).le, mul_nonneg (sc i).le hi]
  have swap (i j : Fin L × Fin q) : K i j = K j i := by dsimp [K]; ring
  have dec (i j : Fin L × Fin q) (h : i.1.val ≤ j.1.val) :
      scale i / scale j = (1 / 2 : ℝ) ^ (j.1.val - i.1.val) := by
    have hh : j.1.val = i.1.val + (j.1.val - i.1.val) := by omega
    have he : scale j = scale i * (2 : ℝ) ^ (j.1.val - i.1.val) :=
      (congrArg (fun m : ℕ => (2 : ℝ) ^ m) hh).trans (pow_add ..)
    rw [he, one_div, inv_pow]; field_simp [(sc i).ne']
  have bounded (j : Fin L × Fin q) : K i j ≤ decay i.1.val j.1.val := by
    by_cases h : j.1.val < i.1.val
    · rw [swap, decay, if_pos h, show i.1.val - 1 - j.1.val + 1 = i.1.val - j.1.val by omega, ← dec j i h.le]
      exact ratio j i
    · rw [decay, if_neg h, ← dec i j (by omega)]
      exact ratio i j
  calc
    _ ≤ ∑ j : Fin L × Fin q, decay i.1.val j.1.val := sum_le_sum fun j _ => bounded j
    _ = (q : ℝ) * (∑ t : Fin L, decay i.1.val t.val) := by rw [Fintype.sum_prod_type]; simp [Finset.mul_sum]
    _ ≤ _ := by simpa [mul_comm] using mul_le_mul_of_nonneg_left (decay_sum i.1) hqr.le

/-- The inverse and perturbation row budgets multiply to strictly less than `1`. -/
theorem relative_precision_budget (q : ℕ) (hq : 0 < q) :
    (16 * ((2 : ℝ) ^ (18 * q)) ^ 2 * (3 * q)) * (((2 : ℝ) ^ (48 * q))⁻¹ * (3 * q)) < 1 := by
  let P := (2 : ℝ) ^ (18 * q)
  have hp : 0 < (2 : ℝ) ^ (48 * q) := by positivity
  have hc : (144 : ℝ) ≤ (2 : ℝ) ^ (8 * q) :=
    (show (144 : ℝ) ≤ (2 : ℝ) ^ 8 by norm_num).trans (pow_le_pow_right₀ (by norm_num) (by omega))
  have hqr : (q : ℝ) ≤ (2 : ℝ) ^ q := by exact_mod_cast (Nat.lt_two_pow_self (n := q)).le
  have hq2 := pow_le_pow_left₀ (by positivity : 0 ≤ (q : ℝ)) hqr 2
  have hbound : 144 * (q : ℝ) ^ 2 * P ^ 2 < (2 : ℝ) ^ (48 * q) := calc
    _ ≤ (2 : ℝ) ^ (8 * q) * ((2 : ℝ) ^ q) ^ 2 * P ^ 2 :=
      mul_le_mul_of_nonneg_right (mul_le_mul hc hq2 (sq_nonneg _) (by positivity)) (sq_nonneg _)
    _ = (2 : ℝ) ^ (46 * q) := by dsimp [P]; rw [← pow_mul, ← pow_mul, ← pow_add, ← pow_add]; congr 1; omega
    _ < _ := pow_lt_pow_right₀ (by norm_num) (by omega)
  change (16 * P ^ 2 * (3 * (q : ℝ))) * (((2 : ℝ) ^ (48 * q))⁻¹ * (3 * q)) < 1
  calc
    _ = (144 * (q : ℝ) ^ 2 * P ^ 2) / ((2 : ℝ) ^ (48 * q)) := by ring
    _ < 1 := (div_lt_one hp).mpr hbound

private def geomGap (A : ℝ) (i j : ℕ) : ℝ :=
  if j < i then A⁻¹ ^ (i - 1 - j + 1) else if i < j then A⁻¹ ^ (j - 1 - i + 1) else 0

private theorem geomGap_sum {r : ℕ} (A : ℝ) (ha : 1 < A) (i : Fin r) :
    (∑ j ∈ univ.erase i, geomGap A i.val j.val) ≤ 2 / (A - 1) := by
  let g (j : ℕ) := A⁻¹ ^ (j + 1)
  have hpos : 0 < A := by linarith
  have geo (n : ℕ) : (∑ j ∈ range n, g j) ≤ 1 / (A - 1) := by
    have he (l : ℕ) : (∑ j ∈ range l, g j) * (A - 1) = 1 - A⁻¹ ^ l := by
      induction l with
      | zero => simp
      | succ l ih =>
        rw [sum_range_succ, add_mul, ih]; dsimp [g]; rw [pow_succ]; field_simp; ring
    apply (le_div_iff₀ (by linarith)).mpr
    rw [he]; linarith [pow_nonneg (inv_nonneg.mpr hpos.le) n]
  let k := r - (i.val + 1)
  have eq : i.val + 1 + k = r := by dsimp [k]; omega
  have left : (∑ j ∈ range i.val, geomGap A i.val j) = ∑ j ∈ range i.val, g j := by
    rw [← Finset.sum_range_reflect g i.val]
    exact Finset.sum_congr rfl fun j hj => by simp [geomGap, g, Finset.mem_range.mp hj]
  have right : (∑ j ∈ range k, geomGap A i.val (i.val + 1 + j)) = ∑ j ∈ range k, g j :=
    Finset.sum_congr rfl fun j _ => by
      simp [geomGap, g, show ¬ i.val + 1 + j < i.val by omega, show i.val < i.val + 1 + j by omega]
  rw [Finset.sum_erase_eq_sub (mem_univ i), show geomGap A i.val i.val = 0 by simp [geomGap], sub_zero,
    Fin.sum_univ_eq_sum_range (geomGap A i.val), ← congrArg Finset.range eq, Finset.sum_range_add,
    Finset.sum_range_succ, left, right, show geomGap A i.val i.val = 0 by simp [geomGap], add_zero]
  exact (add_le_add (geo i.val) (geo k)).trans_eq (by ring)

private theorem kernel_le_geomGap (A : ℝ) (ha : 1 < A) {i j : ℕ} (hne : i ≠ j) :
    A ^ i * A ^ j / (A ^ (2 * i) + A ^ (2 * j)) ≤ geomGap A i j := by
  have hA : 0 < A := by linarith
  have ordered (u v : ℕ) (huv : u < v) :
      A ^ u * A ^ v / (A ^ (2 * u) + A ^ (2 * v)) ≤ A⁻¹ ^ (v - 1 - u + 1) := by
    let d := v - 1 - u + 1
    have hv : v = u + d := by dsimp [d]; omega
    have rat : A⁻¹ ^ d = A ^ u / A ^ v := by
      have hepow : A ^ v = A ^ u * A ^ d := (congrArg (fun l : ℕ => A ^ l) hv).trans (pow_add ..)
      rw [hepow, inv_pow]; field_simp
    change _ ≤ A⁻¹ ^ d
    rw [rat, show A ^ (2 * u) = (A ^ u) ^ 2 by rw [← pow_mul, Nat.mul_comm],
      show A ^ (2 * v) = (A ^ v) ^ 2 by rw [← pow_mul, Nat.mul_comm] ]
    apply (div_le_div_iff₀ (by positivity) (by positivity)).mpr
    nlinarith [mul_nonneg (pow_nonneg hA.le u) (sq_nonneg (A ^ u))]
  by_cases hij : i < j
  · simpa [geomGap, hij, not_lt.mpr hij.le] using ordered i j hij
  · have hji : j < i := by omega
    simpa [geomGap, hji, hij, mul_comm, add_comm] using ordered j i hji

/-- Off-diagonal row mass of the symmetrically scaled geometric Cauchy matrix. -/
theorem geometric_offdiagonal_mass {r : ℕ} (A : ℝ) (hA : 1 < A) (i : Fin r) :
    (∑ j ∈ univ.erase i, A ^ i.val * A ^ j.val / (A ^ (2 * i.val) + A ^ (2 * j.val))) ≤ 2 / (A - 1) :=
  (sum_le_sum (fun _ hj => kernel_le_geomGap A hA
    (Fin.val_ne_of_ne (Finset.mem_erase.mp hj).1.symm))).trans (geomGap_sum A hA i)

end SparseCauchyAndRowCertificates

/-- Carathéodory compression on nonconstant moment coordinates: at most `H + 1` original rates
preserve all moments `0 ≤ k ≤ H` with positive normalized weights. -/
theorem compress_positive_moments (H n : ℕ) (w r : Fin n → ℝ)
    (hp : ∀ i, 0 < w i) (hw : (∑ i, w i) = 1) :
    ∃ m ≤ H + 1, ∃ (f : Fin m → Fin n) (v : Fin m → ℝ), (∀ i, 0 < v i) ∧
      (∑ i, v i) = 1 ∧ ∀ k ≤ H, (∑ i, v i * r (f i) ^ k) = ∑ i, w i * r i ^ k := by
  classical
  let A (i : Fin n) (j : Fin H) : ℝ := r i ^ (j.val + 1)
  let y := ∑ i, w i • A i
  have hy : y ∈ convexHull ℝ (Set.range A) :=
    mem_convexHull_of_exists_fintype w A (fun i => (hp i).le) hw (fun i => ⟨i, rfl⟩) rfl
  obtain ⟨τ, inst, z, v, hz, hi, hv, hn, he⟩ := eq_pos_convex_span_of_mem_convexHull hy
  letI : Fintype τ := inst
  have pick (i : τ) : ∃ j, A j = z i := hz ⟨i, rfl⟩
  choose f hf using pick
  let e := (Fintype.equivFin τ).symm
  have hcard := hi.card_le_finrank_succ.trans
    (Nat.add_le_add_right (vectorSpan ℝ (Set.range z)).finrank_le 1)
  refine ⟨Fintype.card τ, by simpa using hcard, f ∘ e, v ∘ e, fun i => hv _, ?_, ?_⟩
  · exact (e.sum_comp v).trans hn
  · intro k hk
    cases k with
    | zero => simp [e.sum_comp, hw, hn]
    | succ k =>
      let j : Fin H := ⟨k, by omega⟩
      have coord := congrFun he j
      simp only [y, Finset.sum_apply, Pi.smul_apply, smul_eq_mul] at coord
      calc
        _ = ∑ i, v i * r (f i) ^ (k + 1) := e.sum_comp (fun i => v i * r (f i) ^ (k + 1))
        _ = ∑ i, v i * z i j := Finset.sum_congr rfl fun i _ =>
          congrArg (v i * ·) (congrFun (hf i) j)
        _ = _ := coord


section JointRelativeFrontierSection

/-- A width-`n` stationary real response must exceed relative tolerance `δ` by horizon
`2 * A^(2n) - 1` whenever `4(1 + δ) < (1 - δ)(A - 1)`. -/
theorem geometric_horizon_obstruction (n A : ℕ) (hA : 1 < A) (δ : ℝ) (hδ : 0 ≤ δ)
    (hgap : 4 * (1 + δ) < (1 - δ) * ((A : ℝ) - 1)) (x : Fin n → ℝ)
    (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ) :
    ∃ k ≤ 2 * A ^ (2 * n) - 1, δ / ((k : ℝ) + 1) < |1 / ((k : ℝ) + 1) - o ((T ^ k) x)| := by
  classical
  by_contra! hall
  let a (i : Fin (n + 1)) := A ^ (2 * i.val)
  let p (i : Fin (n + 1)) := List.replicate (a i) ()
  let s (i : Fin (n + 1)) := List.replicate (a i - 1) ()
  let M := hankelBlock (hankelResponse x (fun _ : Unit => T) o) p s
  let v (i : Fin (n + 1)) := (A : ℝ) ^ i.val
  let Z := Matrix.diagonal v * M * Matrix.diagonal v
  let H (i j : Fin (n + 1)) : ℝ := v i * v j / ((a i : ℝ) + a j)
  have hA' : 1 < (A : ℝ) := by exact_mod_cast hA
  have hA0 : 0 < (A : ℝ) := by linarith
  have apos (i) : 0 < a i := pow_pos (by omega) _
  have vpos (i) : 0 < v i := pow_pos hA0 _
  have ac (i) : (a i : ℝ) = (A : ℝ) ^ (2 * i.val) := by simp [a]
  have Zi (i j : Fin (n + 1)) : Z i j = (v i * v j) * M i j := by
    simp only [Z, Matrix.mul_diagonal, Matrix.diagonal_mul]; ring
  have Mij (i j) : M i j = o ((T ^ (a j + (a i - 1))) x) := by
    change o (wordMap (fun _ : Unit => T) (List.replicate (a j) () ++ List.replicate (a i - 1) ()) x) = _
    rw [← List.replicate_add, unary_word_power]
  have bounds (i j) : (1 - δ) * H i j ≤ Z i j ∧ Z i j ≤ (1 + δ) * H i j := by
    have hmax (k : Fin (n + 1)) : a k ≤ A ^ (2 * n) :=
      Nat.pow_le_pow_right (by omega) (by have := k.isLt; omega)
    have fit := hall (a j + (a i - 1)) (by have := hmax i; have := hmax j; have := apos i; omega)
    rw [Nat.cast_add, Nat.cast_sub (by have := apos i; omega), Nat.cast_one,
      show (a j : ℝ) + ((a i : ℝ) - 1) + 1 = (a i : ℝ) + (a j : ℝ) by ring, ← Mij] at fit
    obtain ⟨l, u⟩ := abs_le.mp fit
    have v0 := (mul_pos (vpos i) (vpos j)).le
    have l' := mul_le_mul_of_nonneg_left l v0
    have u' := mul_le_mul_of_nonneg_left u v0
    rw [Zi]; dsimp [H]; simp only [div_eq_mul_inv] at l' u' ⊢
    constructor <;> linarith only [l', u']
  have hδ1 : δ < 1 := by
    by_contra! h
    nlinarith [mul_nonpos_of_nonpos_of_nonneg (by linarith : 1 - δ ≤ 0) (by linarith : 0 ≤ (A : ℝ) - 1)]
  have zpos (i j) : 0 < Z i j := (mul_pos (sub_pos.mpr hδ1)
    (div_pos (mul_pos (vpos i) (vpos j)) (add_pos (Nat.cast_pos.mpr (apos i)) (Nat.cast_pos.mpr (apos j))))).trans_le (bounds i j).1
  have diagonal (i) : H i i = 1 / 2 := by
    simp only [H, v, ac, pow_mul]; field_simp; ring
  have detZ : Z.det ≠ 0 := by
    apply det_ne_zero_of_sum_row_lt_diag
    intro i
    simp only [Real.norm_eq_abs, abs_of_pos (zpos _ _)]
    calc
      _ ≤ ∑ j ∈ univ.erase i, (1 + δ) * geomGap (A : ℝ) i.val j.val := Finset.sum_le_sum fun j hj =>
        (bounds i j).2.trans (mul_le_mul_of_nonneg_left
          (by simpa only [H, v, ac] using (kernel_le_geomGap (A : ℝ) hA'
            (Fin.val_ne_of_ne (Finset.mem_erase.mp hj).1.symm)))
          (by linarith))
      _ ≤ (1 + δ) * (2 / ((A : ℝ) - 1)) := by
        rw [← Finset.mul_sum]
        exact mul_le_mul_of_nonneg_left (geomGap_sum _ hA' i) (by linarith)
      _ < (1 - δ) * (1 / 2) := by
        rw [← mul_div_assoc]; apply (div_lt_iff₀ (by linarith)).mpr; linarith
      _ ≤ _ := (diagonal i) ▸ (bounds i i).1
  have detM : M.det ≠ 0 := by intro hz; simp [Z, Matrix.det_mul, hz] at detZ
  have hbad := width_ge_of_invertible_block x (fun _ : Unit => T) o p s detM
  omega

/-- Fitting the first `H + 1` outputs to a non-strict relative tolerance `δ`. -/
def FitsRelative (δ : ℝ) (H n : ℕ) : Prop :=
  ∃ (x : Fin n → ℝ) (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ),
    ∀ k ≤ H, |1 / ((k : ℝ) + 1) - o ((T ^ k) x)| ≤ δ / ((k : ℝ) + 1)

theorem one_le_tolerance_width_zero (δ : ℝ) (hδ : 1 ≤ δ) (H : ℕ) : FitsRelative δ H 0 := by
  refine ⟨0, 0, 0, fun k _ => ?_⟩
  simp only [LinearMap.zero_apply, sub_zero, abs_of_nonneg (by positivity : 0 ≤ 1 / ((k : ℝ) + 1))]
  exact div_le_div_of_nonneg_right hδ (by positivity)

private theorem exact_fits_relative (δ : ℝ) (hd : 0 ≤ δ) (H : ℕ) :
    ∃ n, FitsRelative δ H n := by
  obtain ⟨x, T, o, h⟩ := (least_width (H + 1) (by omega) 0).1
  refine ⟨_, x, T, o, fun k hk => ?_⟩
  have he := h k (by omega)
  rw [needleOutput_eq] at he
  rw [he, sub_self, abs_zero]
  exact div_nonneg hd (by positivity)

/-- Minimum state width for relative tolerance `δ` throughout `0 ≤ k ≤ H`. -/
def minimumRelativeWidth (δ : ℝ) (hd : 0 ≤ δ) (H : ℕ) : ℕ := by
  classical
  exact Nat.find (exact_fits_relative δ hd H)

section RowBudgetDet

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

omit [DecidableEq ι] in
private theorem abs_mulVec_bound (A : Matrix ι ι ℝ) (z : ι → ℝ) (i : ι) :
    |(A *ᵥ z) i| ≤ ∑ j, |A i j| * |z j| := by
  simpa [Matrix.mulVec, dotProduct, abs_mul] using
    Finset.abs_sum_le_sum_abs (fun j => A i j * z j) univ

/-- Row sums of a left inverse and of an additive error suffice for invertibility. -/
theorem det_ne_of_row_budgets (H R A : Matrix ι ι ℝ) (hR : R * H = 1) (r e : ℝ)
    (hr : ∀ i, ∑ j, |R i j| ≤ r) (he : ∀ i, ∑ j, |H i j - A i j| ≤ e)
    (hs : r * e < 1) : A.det ≠ 0 := by
  classical
  rcases isEmpty_or_nonempty ι with _ | _
  · simp
  apply isUnit_iff_ne_zero.mp
  apply (Matrix.isUnit_iff_isUnit_det _).mp
  apply Matrix.linearIndependent_cols_iff_isUnit.mp
  apply Matrix.mulVec_injective_iff.mp
  change Function.Injective A.mulVecLin
  apply LinearMap.ker_eq_bot.mp
  apply Matrix.ker_mulVecLin_eq_bot_iff.mpr
  intro x hx
  obtain ⟨i, _, hmax⟩ := univ.exists_max_image (fun i => |x i|) univ_nonempty
  let M := |x i|
  have M0 : 0 ≤ M := abs_nonneg _
  have em : 0 ≤ e := (sum_nonneg fun j _ => abs_nonneg _).trans (he i)
  have hy (j : ι) : |(H *ᵥ x) j| ≤ e * M := by
    have eq : (H - A) *ᵥ x = H *ᵥ x := by simp [Matrix.sub_mulVec, hx]
    rw [← eq]
    refine (abs_mulVec_bound _ _ _).trans ?_
    calc
      _ ≤ ∑ k, |H j k - A j k| * M := sum_le_sum fun k _ =>
        mul_le_mul_of_nonneg_left (hmax k (mem_univ _)) (abs_nonneg _)
      _ = (∑ k, |H j k - A j k|) * M := (sum_mul ..).symm
      _ ≤ _ := mul_le_mul_of_nonneg_right (he j) M0
  have hEq : R *ᵥ (H *ᵥ x) = x := by rw [Matrix.mulVec_mulVec, hR, Matrix.one_mulVec]
  have hm : M ≤ (r * e) * M := calc
    _ = |(R *ᵥ (H *ᵥ x)) i| := by rw [hEq]
    _ ≤ _ := abs_mulVec_bound _ _ _
    _ ≤ ∑ j, |R i j| * (e * M) := sum_le_sum fun j _ => mul_le_mul_of_nonneg_left (hy j) (abs_nonneg _)
    _ = (∑ j, |R i j|) * (e * M) := (sum_mul ..).symm
    _ ≤ r * (e * M) := mul_le_mul_of_nonneg_right (hr i) (mul_nonneg em M0)
    _ = _ := (mul_assoc ..).symm
  have hz : M ≤ 0 := by
    by_contra! hp
    have h := mul_lt_mul_of_pos_right hs hp
    linarith
  funext j
  exact abs_nonpos_iff.mp ((hmax j (mem_univ _)).trans hz)

/-- A row bound for the normalized Cauchy kernel controls every relative perturbation,
independent of the number of rows. -/
theorem relative_scaled_cauchy_det (a d : ι → ℝ) (ha : ∀ i, 0 < a i) (hd : ∀ i, 0 < d i)
    (hi : Function.Injective a) (q P S δ : ℝ) (hq : 0 < q) (hδ : 0 ≤ δ)
    (hu : ∀ i, a i ≤ 2 * q * (d i) ^ 2) (hP : ∀ i, ratioProduct a i ≤ P)
    (hS : ∀ i, ∑ j, q * d i * d j / (a i + a j) ≤ S)
    (hs : (16 * P ^ 2 * S) * (δ * S) < 1) (Y : Matrix ι ι ℝ)
    (hY : ∀ i j, |(cauchy a) i j - Y i j| ≤ δ * (cauchy a) i j) : Y.det ≠ 0 := by
  let l (i : ι) := q * d i
  let G := Matrix.diagonal l * cauchy a * Matrix.diagonal d
  let Z := Matrix.diagonal l * Y * Matrix.diagonal d
  have hl (i : ι) : 0 < l i := mul_pos hq (hd i)
  have g (i j) : G i j = q * d i * d j / (a i + a j) := by
    simp only [G, Matrix.mul_diagonal, Matrix.diagonal_mul, cauchy, Matrix.of_apply, l]; ring
  have eqG : G = Matrix.of fun i j => q * d i * d j / (a i + a j) := Matrix.ext g
  obtain ⟨R, hRG, hRrow⟩ := scaled_inverse_row_certificate a d ha hd hi q P S hq hu hP hS
  rw [← eqG] at hRG
  have boundE (i j) : |G i j - Z i j| ≤ δ * G i j := by
    have eq : G i j - Z i j = l i * ((cauchy a) i j - Y i j) * d j := by
      simp only [G, Z, Matrix.mul_diagonal, Matrix.diagonal_mul]; ring
    rw [eq, abs_mul, abs_mul, abs_of_pos (hl i), abs_of_pos (hd j)]
    calc
      _ ≤ (l i * (δ * (cauchy a) i j)) * d j :=
        mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left (hY i j) (hl i).le) (hd j).le
      _ = _ := by simp only [G, Matrix.mul_diagonal, Matrix.diagonal_mul]; ring
  have Hsum (i : ι) : ∑ j, G i j ≤ S := by simpa only [g] using hS i
  have detZ := det_ne_of_row_budgets G R Z hRG (16 * P ^ 2 * S) (δ * S) hRrow
    (fun i => (sum_le_sum (fun j _ => boundE i j)).trans (by
      rw [← Finset.mul_sum]; exact mul_le_mul_of_nonneg_left (Hsum i) hδ)) hs
  intro hz
  simp [Z, Matrix.det_mul, hz] at detZ

end RowBudgetDet

/-- Relative-precision lower bound on `q` offsets across `L` scales with no cap on `L`. -/
theorem relative_rectangular_width (q L n : ℕ) (hq : 0 < q) (hn : n < q * L)
    (x : Fin n → ℝ) (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ) :
    ∃ k ≤ 4 * q * 4 ^ L, ((2 : ℝ) ^ (48 * q))⁻¹ / ((k : ℝ) + 1) < |1 / ((k : ℝ) + 1) - o ((T ^ k) x)| := by
  classical
  by_contra! hall
  let a : Fin L × Fin q → ℕ := node q
  let ar (i : Fin L × Fin q) := (a i : ℝ)
  let P := (2 : ℝ) ^ (18 * q)
  let δ := ((2 : ℝ) ^ (48 * q))⁻¹
  let Y : Matrix (Fin L × Fin q) (Fin L × Fin q) ℝ :=
    Matrix.of fun i j => o ((T ^ (a j + (a i - 1))) x)
  have ap (i) : 0 < a i := node_pos q hq i
  have apos (i) : 0 < ar i := Nat.cast_pos.mpr (ap i)
  have inj : Function.Injective ar := fun _ _ h => node_injective q hq (Nat.cast_inj.mp h)
  have dpos (i : Fin L × Fin q) : 0 < scale i := by dsimp [scale]; positivity
  have hY (i j) : |(cauchy ar) i j - Y i j| ≤ δ * (cauchy ar) i j := by
    have hi := node_le q hq i
    have hj := node_le q hq j
    change a i ≤ 4 ^ L * (2 * q) at hi
    change a j ≤ 4 ^ L * (2 * q) at hj
    have hw : 4 * q * 4 ^ L = 4 ^ L * (2 * q) + 4 ^ L * (2 * q) := by ring
    have h := hall (a j + (a i - 1)) (by omega)
    rw [Nat.cast_add, Nat.cast_sub (by have := ap i; omega), Nat.cast_one,
      show (a j : ℝ) + ((a i : ℝ) - 1) + 1 = ar i + ar j by dsimp [ar]; ring] at h
    simpa only [δ, Y, cauchy, Matrix.of_apply, div_eq_mul_inv, one_mul] using h
  have detY := relative_scaled_cauchy_det ar scale apos dpos inj q P (3 * q) δ
    (Nat.cast_pos.mpr hq) (by dsimp [δ]; positivity) (fun i => (node_bounds i).2)
    (fun i => node_ratio_product_le q hq i) (normalized_row_sum q L hq)
    (relative_precision_budget q hq) Y hY
  let e := (Fintype.equivFin (Fin L × Fin q)).symm
  let p (i : Fin (Fintype.card (Fin L × Fin q))) := List.replicate (a (e i)) ()
  let s (i : Fin (Fintype.card (Fin L × Fin q))) := List.replicate (a (e i) - 1) ()
  have eq : hankelBlock (hankelResponse x (fun _ : Unit => T) o) p s = Y.submatrix e e := by
    ext i j
    change o (wordMap (fun _ : Unit => T) (List.replicate (a (e j)) () ++
      List.replicate (a (e i) - 1) ()) x) = o ((T ^ _) x)
    rw [← List.replicate_add, unary_word_power]
  have width := width_ge_of_invertible_block x (fun _ : Unit => T) o p s
    (by rw [eq, Matrix.det_submatrix_equiv_self]; exact detY)
  exact hn.not_ge (by simpa [Nat.mul_comm] using width)

/-- Joint relative-precision scale `(q + 1) * (1 + log₄(H / (16 (q + 1))))`. -/
def relativeScale (b H : ℕ) :=
  let q := min (b / 48) (H / 16)
  (q + 1) * (1 + Nat.log 4 (H / (16 * (q + 1))))

private theorem half_log_bound (H n : ℕ) (fit : FitsRelative (1 / 2) H n) :
    1 + Nat.log 4 (H / 16) ≤ 6 * n := by
  obtain ⟨x, T, o, h⟩ := fit
  have hn : 0 < n := by
    by_contra! hz
    obtain rfl : n = 0 := by omega
    have hx : x = 0 := Subsingleton.elim _ _
    have h0 := h 0 (Nat.zero_le _)
    rw [hx, pow_zero, Module.End.one_apply, map_zero] at h0
    norm_num at h0
  obtain ⟨k, hk, he⟩ := geometric_horizon_obstruction n 16 (by decide) (1 / 2) (by norm_num)
    (by norm_num) x T o
  have hH : H < 2 * 16 ^ (2 * n) := by
    have : H < k := by by_contra! hle; exact he.not_ge (h k hle)
    omega
  have hpow : H / 16 < 4 ^ (4 * n + 1) := calc
    _ ≤ H := Nat.div_le_self _ _
    _ < 2 * 16 ^ (2 * n) := hH
    _ ≤ _ := by
      rw [show (16 : ℕ) = 4 ^ 2 by decide, ← pow_mul, show 2 * (2 * n) = 4 * n by ring, pow_succ]
      omega
  have := Nat.log_lt_of_lt_pow' (by omega : 4 * n + 1 ≠ 0) hpow
  omega

/-- Lower bound for every finite horizon `H` and positive dyadic precision `b > 0`. -/
theorem relative_joint_lower (b H n : ℕ) (hb : 0 < b) (fit : FitsRelative ((2 : ℝ) ^ b)⁻¹ H n) :
    relativeScale b H ≤ 6 * n := by
  let q := min (b / 48) (H / 16)
  let D := 1 + Nat.log 4 (H / (16 * (q + 1)))
  change (q + 1) * D ≤ 6 * n
  have hqb : q ≤ b / 48 := min_le_left _ _
  have hqH : q ≤ H / 16 := min_le_right _ _
  obtain ⟨x, T, o, h⟩ := fit
  by_cases hq : q = 0
  · have hh : ((2 : ℝ) ^ b)⁻¹ ≤ 1 / 2 := by
      have h2 : (2 : ℝ) ≤ 2 ^ b := by
        simpa using (pow_le_pow_right₀ (by norm_num : (1 : ℝ) ≤ 2) (show 1 ≤ b by omega))
      simpa only [one_div] using inv_anti₀ (by norm_num : (0 : ℝ) < 2) h2
    have lower := half_log_bound H n ⟨x, T, o, fun k hk =>
      (h k hk).trans (div_le_div_of_nonneg_right hh (by positivity))⟩
    simpa [D, hq] using lower
  have qpos : 0 < q := by omega
  let L := 1 + Nat.log 4 (H / (16 * q))
  have hH : 16 * q ≤ H := by omega
  have hd : 0 < H / (16 * q) := Nat.div_pos hH (by positivity)
  have hw : 4 * q * 4 ^ L ≤ H := calc
    _ = (16 * q) * 4 ^ (Nat.log 4 (H / (16 * q))) := by dsimp [L]; rw [pow_add]; ring
    _ ≤ (16 * q) * (H / (16 * q)) := Nat.mul_le_mul_left _ (Nat.pow_log_le_self _ hd.ne')
    _ ≤ _ := by simpa [Nat.mul_comm] using Nat.div_mul_le_self H (16 * q)
  have hwidth : q * L ≤ n := by
    by_contra! hn
    obtain ⟨k, hk, he⟩ := relative_rectangular_width q L n qpos hn x T o
    have hbits := inv_anti₀ (by positivity : 0 < (2 : ℝ) ^ (48 * q))
      (pow_le_pow_right₀ (by norm_num : (1 : ℝ) ≤ 2) (show 48 * q ≤ b by omega))
    exact he.not_ge ((h k (hk.trans hw)).trans (div_le_div_of_nonneg_right hbits (by positivity)))
  have hquot : H / (16 * (q + 1)) ≤ H / (16 * q) := Nat.div_le_div_left (by omega) (by positivity)
  have hDL : D ≤ L := Nat.add_le_add_left (Nat.log_mono_right hquot) _
  calc
    _ ≤ (2 * q) * L := Nat.mul_le_mul (by omega) hDL
    _ = 2 * (q * L) := by ring
    _ ≤ 2 * n := Nat.mul_le_mul_left _ hwidth
    _ ≤ _ := by omega

/-- Positive normalized stable modes achieving strict finite relative error `2⁻ᵇ / (k + 1)`. -/
def PositiveRelativeFit (b H n : ℕ) : Prop :=
  ∃ w r : Fin n → ℝ, (∀ i, 0 < w i ∧ 0 < r i ∧ r i < 1) ∧ (∑ i, w i) = 1 ∧
    ∀ k ≤ H, |1 / ((k : ℝ) + 1) - ∑ i, w i * r i ^ k| < ((2 : ℝ) ^ b)⁻¹ / ((k : ℝ) + 1)

private theorem positive_relative_frontier_of_panels (b H : ℕ)
    (panel : ∀ J : ℕ, H ≤ (b + 1) * 2 ^ J → PositiveRelativeFit b H ((J + 1) * (8 * b + 25))) :
    ∃ n ≤ 3000 * relativeScale b H, PositiveRelativeFit b H n := by
  let q := min (b / 48) (H / 16)
  let L := 1 + Nat.log 4 (H / (16 * (q + 1)))
  change ∃ n ≤ 3000 * ((q + 1) * L), PositiveRelativeFit b H n
  have hL : 0 < L := by dsimp [L]; omega
  by_cases short : q = H / 16
  · have hH : H ≤ (b + 1) * 2 ^ H := calc
      _ ≤ 2 ^ H := (Nat.lt_two_pow_self (n := H)).le
      _ ≤ _ := Nat.le_mul_of_pos_left _ (by omega)
    obtain ⟨w, r, hp, hw, he⟩ := panel H hH
    obtain ⟨n, hn, f, v, hv, hnorm, hk⟩ := compress_positive_moments H _ w r (fun i => (hp i).1) hw
    refine ⟨n, hn.trans ?_, v, r ∘ f, fun i => ⟨hv i, (hp _).2⟩, hnorm, fun k hkH => ?_⟩
    · have hshort : H + 1 ≤ 16 * (q + 1) := by omega
      exact hshort.trans (by nlinarith [Nat.mul_le_mul_left (q + 1) hL])
    · simpa only [Function.comp_apply, hk k hkH] using he k hkH
  have qeq : q = b / 48 := by dsimp [q] at short ⊢; omega
  have hpow : H / (16 * (q + 1)) < 4 ^ L := by
    simpa only [L, Nat.add_comm 1 (Nat.log 4 (H / (16 * (q + 1))))] using
      Nat.lt_pow_succ_log_self (by decide : 1 < 4) (H / (16 * (q + 1)))
  have hH : H ≤ (b + 1) * 2 ^ (4 + 2 * L) := calc
    _ ≤ 4 ^ L * (16 * (q + 1)) := ((Nat.div_lt_iff_lt_mul (by positivity)).mp hpow).le
    _ ≤ 4 ^ L * (16 * (b + 1)) := Nat.mul_le_mul_left _ (by omega)
    _ = _ := by rw [pow_add (2 : ℕ) 4 (2 * L), pow_mul (2 : ℕ) 2 L]; ring
  refine ⟨_, ?_, panel (4 + 2 * L) hH⟩
  have hcost := Nat.mul_le_mul (show 4 + 2 * L + 1 ≤ 7 * L by omega)
    (show 8 * b + 25 ≤ 401 * (q + 1) by omega)
  nlinarith only [hcost, Nat.zero_le ((q + 1) * L)]

/-- A normalized positive stable mixture achieves relative precision throughout the joint range,
at a universal multiple of `relativeScale b H`. -/
theorem positive_joint_relative_upper (b H : ℕ) :
    ∃ n ≤ 3000 * relativeScale b H, PositiveRelativeFit b H n := by
  apply positive_relative_frontier_of_panels b H
  intro J hJ
  obtain ⟨w, r, hp, hw, he⟩ := joint_relative_upper b J H hJ
  refine ⟨w, r, hp, hw, fun k hk => (lt_div_iff₀ (by positivity)).mpr ?_⟩
  simpa [mul_comm] using he k hk

/-- Any finite real weighted geometric mixture is realized by a diagonal stationary linear system
of the exact same width for all horizons. -/
theorem geometric_outputs_realized {n : ℕ} (w r : Fin n → ℝ) :
    ∃ (x : Fin n → ℝ) (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ),
      ∀ k : ℕ, o ((T ^ k) x) = ∑ i, w i * r i ^ k := by
  let x : Fin n → ℝ := fun _ => 1
  let T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ) := LinearMap.pi fun i => r i • LinearMap.proj i
  let o : (Fin n → ℝ) →ₗ[ℝ] ℝ := ∑ i, w i • LinearMap.proj i
  have hs (k : ℕ) (i : Fin n) : (T ^ k) x i = r i ^ k := by
    induction k with
    | zero => simp [x]
    | succ k ih =>
      rw [pow_succ' T, Module.End.mul_apply, pow_succ' (r i)]
      change r i * ((T ^ k) x i) = _; rw [ih]
  exact ⟨x, T, o, fun k => by
    simp only [o, LinearMap.sum_apply, LinearMap.smul_apply, LinearMap.proj_apply, smul_eq_mul, hs]⟩


end JointRelativeFrontierSection


end QuadratureFoundations

section RelativeHorizonQuadratureHelpers
open MeasureTheory

private noncomputable def rhqEdge (r : ℝ) (j : ℕ) := 1-r^j
private noncomputable def rhqWidth (r : ℝ) (j : ℕ) := (1-r)*r^j
private noncomputable def rhqMidpoint (x y : ℝ) := (x+y)/2
private noncomputable def rhqPrimitive (k : ℕ) (x : ℝ) := x^(k+1)/((k:ℝ)+1)

private theorem rhqCell {r : ℝ} (hr : 0<r) (h1 : r<1) (j : ℕ) :
    0 ≤ rhqEdge r j ∧ rhqEdge r j < rhqEdge r (j+1) ∧ rhqEdge r (j+1) < 1 := by
  have hp : 0<r^j := pow_pos hr _
  have hle : r^j ≤ 1 := pow_le_one₀ hr.le h1.le
  unfold rhqEdge
  rw [pow_succ]
  refine ⟨by linarith, by nlinarith [mul_pos hp (sub_pos.mpr h1)], by nlinarith [mul_pos hp hr]⟩

private theorem rhqCellWidth (r : ℝ) (j : ℕ) : rhqEdge r (j+1) - rhqEdge r j = rhqWidth r j := by
  simp [rhqEdge,rhqWidth,pow_succ]; ring

private theorem rhqRect {x y : ℝ} (hx : 0 ≤ x) (hxy : x ≤ y) (k : ℕ) :
    (y-x)*x^k ≤ rhqPrimitive k y - rhqPrimitive k x ∧
      rhqPrimitive k y - rhqPrimitive k x ≤ (y-x)*y^k := by
  have hl := intervalIntegral.integral_mono_on (μ := volume) hxy
    (f := fun _ : ℝ => x^k) (g := fun u : ℝ => u^k)
    (continuous_const.intervalIntegrable _ _) ((continuous_id.pow k).intervalIntegrable _ _)
    (fun u hu => pow_le_pow_left₀ hx hu.1 k)
  have hu := intervalIntegral.integral_mono_on (μ := volume) hxy
    (f := fun u : ℝ => u^k) (g := fun _ : ℝ => y^k)
    ((continuous_id.pow k).intervalIntegrable _ _) (continuous_const.intervalIntegrable _ _)
    (fun u hu => pow_le_pow_left₀ (hx.trans hu.1) hu.2 k)
  simpa [intervalIntegral.integral_const, integral_pow, rhqPrimitive, sub_div] using And.intro hl hu

private theorem rhqShifted (r : ℝ) (f : ℕ → ℝ) (L : ℕ) :
    r*(∑ j ∈ Finset.range L, rhqWidth r j*f (j+1)) =
      (∑ j ∈ Finset.range L, rhqWidth r j*f j) + rhqWidth r L*f L - rhqWidth r 0*f 0 := by
  induction L with
  | zero => simp
  | succ j ih =>
    rw [Finset.sum_range_succ, Finset.sum_range_succ, mul_add, ih]
    simp only [rhqWidth,pow_succ]
    ring

private theorem rhqMass (r : ℝ) (L : ℕ) : (∑ j ∈ Finset.range L, rhqWidth r j) + r^L = 1 := by
  induction L with
  | zero => simp
  | succ j ih => rw [Finset.sum_range_succ, pow_succ, rhqWidth]; linarith only [ih]

private theorem rhqRectBounds {r : ℝ} (hr : 0<r) (h1 : r<1) (L k : ℕ) :
    let a := rhqEdge r
    let f := fun j => (a j)^k
    let lo := (∑ j ∈ Finset.range L, rhqWidth r j*f j) + r^L*f L
    let hi := (∑ j ∈ Finset.range L, rhqWidth r j*f (j+1)) + r^L
    (lo ≤ 1/((k:ℝ)+1) ∧ 1/((k:ℝ)+1) ≤ hi) ∧ hi ≤ lo/r+r^L := by
  let a := rhqEdge r
  let f := fun j => (a j)^k
  let lo := (∑ j ∈ Finset.range L, rhqWidth r j*f j) + r^L*f L
  let hi := (∑ j ∈ Finset.range L, rhqWidth r j*f (j+1)) + r^L
  have hw (j : ℕ) : 0 ≤ rhqWidth r j := mul_nonneg (sub_nonneg.mpr h1.le) (pow_nonneg hr.le _)
  have fw (j : ℕ) : 0 ≤ f j := pow_nonneg (rhqCell hr h1 j).1 _
  have last : a L ≤ 1 := by dsimp [a,rhqEdge]; linarith [pow_pos hr L]
  have partial_bounds (l : ℕ) :
      (∑ j ∈ Finset.range l, rhqWidth r j*f j) ≤ rhqPrimitive k (a l) ∧
      rhqPrimitive k (a l) ≤ ∑ j ∈ Finset.range l, rhqWidth r j * f (j+1) := by
    induction l with
    | zero => simp [a,rhqEdge,rhqPrimitive]
    | succ j ih =>
      have h := rhqRect (rhqCell hr h1 j).1 (rhqCell hr h1 j).2.1.le k
      rw [rhqCellWidth] at h
      simp only [Finset.sum_range_succ]
      change rhqWidth r j * f j ≤ rhqPrimitive k (a (j+1))-rhqPrimitive k (a j) ∧
        rhqPrimitive k (a (j+1))-rhqPrimitive k (a j) ≤ rhqWidth r j * f (j+1) at h
      constructor <;> linarith only [ih.1,ih.2,h.1,h.2]
  have tail := rhqRect (rhqCell hr h1 L).1 last k
  change (1-a L)*f L ≤ rhqPrimitive k 1-rhqPrimitive k (a L) ∧
    rhqPrimitive k 1-rhqPrimitive k (a L) ≤ (1-a L)*1^k at tail
  rw [show 1-a L=r^L by simp [a,rhqEdge], one_pow, mul_one,
    show rhqPrimitive k 1=1/((k:ℝ)+1) by simp [rhqPrimitive] ] at tail
  have integ : lo ≤ 1/((k:ℝ)+1) ∧ 1/((k:ℝ)+1) ≤ hi := by
    dsimp only [lo,hi]; constructor <;> linarith only [(partial_bounds L).1,(partial_bounds L).2,tail.1,tail.2]
  have shift := rhqShifted r f L
  have endle : rhqWidth r L*f L ≤ r^L*f L := by
    apply mul_le_mul_of_nonneg_right _ (fw L)
    dsimp [rhqWidth]
    nlinarith [mul_nonneg hr.le (pow_nonneg hr.le L)]
  have start := mul_nonneg (hw 0) (fw 0)
  have distance : hi ≤ lo/r + r^L := by
    have h : r*(∑ j ∈ Finset.range L, rhqWidth r j*f (j+1)) ≤ lo := by
      dsimp only [lo]; linarith only [shift,endle,start]
    exact add_le_add ((le_div_iff₀ hr).mpr (by simpa only [mul_comm r] using h)) le_rfl
  exact ⟨integ,distance⟩

/-- The left geometric rhqRect sum retains all terminal rhqMass. It bounds the
reciprocal from below and captures at least r times its value minus the tail. -/
theorem left_geometric_moment_bracket (r : ℝ) (hr : 0<r) (h1 : r<1) (L k : ℕ) :
    let M := (∑ j ∈ Finset.range L,(1-r)*r^j*(1-r^j)^k)+r^L*(1-r^L)^k
    M ≤ 1/((k:ℝ)+1) ∧ r*(1/((k:ℝ)+1)-r^L) ≤ M := by
  let M := (∑ j ∈ Finset.range L,(1-r)*r^j*(1-r^j)^k)+r^L*(1-r^L)^k
  obtain ⟨⟨lo,hi⟩,dist⟩ := rhqRectBounds hr h1 L k
  refine ⟨lo,?_⟩
  have h : 1/((k:ℝ)+1) ≤ M/r+r^L := hi.trans dist
  change r*(1/((k:ℝ)+1)-r^L) ≤ M
  rw [mul_comm r]
  exact (le_div_iff₀ hr).mp (by linarith)

/-- The geometric panels and their terminal interval have total rhqMass one. -/
theorem geometric_masses_sum (r : ℝ) (L : ℕ) :
    (∑ j ∈ Finset.range L,(1-r)*r^j)+r^L=1 := rhqMass r L


end RelativeHorizonQuadratureHelpers

/-! ## Part IV — Sharp Odd-Horizon Stochastic Mean State Budget -/

section StochasticMeanAndOddBudget
open Polynomial Finset Set Matrix MeasureTheory

/-- The scalar attention output on binary values with equal logits. -/
def mean (w : List Bool) : ℝ := (w.count true : ℝ) / w.length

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
def stochDist (w : List Bool) : A → ℝ := w.foldl (fun q b => vecMul q (M.P b)) M.init

/-- Exact expectation of the empirical binary mean through horizon `H`. -/
def StochasticFits (H : ℕ) : Prop :=
  ∀ w : List Bool, w ≠ [] → w.length ≤ H → dotProduct (stochDist M w) M.read = mean w

/-- Existence of a `K`-state stochastic machine realizing the binary mean through horizon `H`. -/
def Reaches (H K : ℕ) : Prop := ∃ M : Machine (Fin K), StochasticFits M H

/-- Existence of a `K`-state stochastic machine with `[0, 1]`-bounded readout through horizon `H`. -/
def BoundedReaches (H K : ℕ) : Prop :=
  ∃ M : Machine (Fin K), (∀ i, 0 ≤ M.read i ∧ M.read i ≤ 1) ∧ StochasticFits M H

private theorem stoch_total_dist (w : List Bool) : ∑ i, stochDist M w i = 1 := by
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
    stochObserve M w (stochDist M u) = dotProduct (stochDist M (u ++ w)) M.read := by
  change dotProduct (wordMap (fun b => (M.P b).vecMulLinear) w (stochDist M u)) M.read = _
  simp [stochDist, wordMap_apply, List.foldl_append]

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
  let X (i : Fin (m + 1)) := stochDist M (zeros (i.val + u))
  let Y (i : Fin (m + u)) := stochDist M (single i.val) - stochDist M (zeros (i.val + 1))
  let V : Fin (m + 1) ⊕ Fin (m + u) → (A → ℝ) := Sum.elim X Y
  have answer (v w : List Bool) (lo : 0 < v.length + w.length)
      (hi : v.length + w.length ≤ 2 * m + u) :
      stochObserve M w (stochDist M v) = ((v.count true : ℝ) + w.count true) / (v.length + w.length) := by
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
      have lx (k) : L (X k) = 1 := (lm _).trans (stoch_total_dist M _)
      have ly (k) : L (Y k) = 0 := by simp [Y, lm, stoch_total_dist]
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
  have renamed (w : List Bool) : stochDist (rename M e) w = (stochDist M w) ∘ e := by
    induction w using List.reverseRecOn with
    | nil => rfl
    | append_singleton w b ih =>
      have hstep {D : Type} [Fintype D] (N : Machine D) :
          stochDist N (w ++ [b]) = vecMul (stochDist N w) (N.P b) := by simp [stochDist, List.foldl_append]
      rw [hstep, hstep, ih]
      funext j
      exact e.sum_comp (fun i => stochDist M w i * M.P b i (e j))
  intro w hn ht
  rw [renamed]
  change dotProduct ((stochDist M w) ∘ e) (M.read ∘ e) = _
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

private def stochBit (b : Bool) : ℝ := if b then 1 else 0

private def chance (n : ℕ) (old b : Bool) : ℝ := ((n : ℝ) * stochBit old + stochBit b) / (n + 1)

private theorem chance_range (n : ℕ) (old b : Bool) :
    0 ≤ chance n old b ∧ chance n old b ≤ 1 := by
  constructor
  · cases old <;> cases b <;> simp [chance, stochBit] <;> positivity
  · apply (div_le_one (by positivity)).mpr
    cases old <;> cases b <;> simp [stochBit]; positivity

private def tag {H : ℕ} (hH : 0 < H) (n : ℕ) (b : Bool) : Fin H × Bool :=
  (⟨n % H, Nat.mod_lt _ hH⟩, b)

private def reservoir {H : ℕ} (hH : 0 < H) : Machine (Fin H × Bool) where
  P b s := mix (tag hH (s.1.val + 1) false) (tag hH (s.1.val + 1) true) (chance s.1.val s.2 b)
  init := atom (tag hH 0 false)
  read s := stochBit s.2
  nonneg b s := mix_nonnegative _ _ (chance_range _ _ _).1 (chance_range _ _ _).2
  total b s := mix_total _ _ _
  initNonneg i := by simp [atom, Pi.single_apply]; split_ifs <;> norm_num
  initTotal := by simp [atom, Pi.single_apply]

private theorem reservoir_dist {H : ℕ} (hH : 0 < H) (w : List Bool) (ht : w.length ≤ H) :
    stochDist (reservoir hH) w = mix (tag hH w.length false) (tag hH w.length true) (mean w) := by
  induction w using List.reverseRecOn with
  | nil => simp [stochDist, reservoir, mix, mean]
  | append_singleton w b ih =>
    have hn : w.length < H := by simpa using ht
    have st : stochDist (reservoir hH) (w ++ [b]) =
        vecMul (stochDist (reservoir hH) w) ((reservoir hH).P b) := by simp [stochDist, List.foldl_append]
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
    cases b <;> simp [mean, chance, stochBit]
    all_goals by_cases hz : w.length = 0
    all_goals try { have : w = [] := List.length_eq_zero_iff.mp hz; simp [this] }
    all_goals (field_simp; try ring)

/-- An internal time counter and a single sampled stochBit give a zero-one readout
with exact expectation at all stopping lengths up to `H`. -/
theorem bounded_reservoir (H : ℕ) (hH : 0 < H) : BoundedReaches H (2 * H) := by
  classical
  let e : Fin (2 * H) ≃ Fin H × Bool := (Fintype.equivFinOfCardEq (by simp [Nat.mul_comm])).symm
  refine ⟨rename (reservoir hH) e, ?_, rename_fit _ e ?_⟩
  · intro i
    change 0 ≤ stochBit (e i).2 ∧ stochBit (e i).2 ≤ 1
    cases (e i).2 <;> simp [stochBit]
  · intro w _ ht
    rw [reservoir_dist hH w ht]
    simp [mix, atom, add_dotProduct, smul_dotProduct, reservoir, stochBit, tag]


private theorem stoch_mono_moment (k : ℕ) : moment (X ^ k) = 1 / ((k : ℝ) + 1) := by
  simp [moment, integral_pow]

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
        smul_mul_assoc, ← pow_add, ← smul_eq_C_mul, map_smul, smul_eq_mul, stoch_mono_moment]
      apply Finset.sum_congr rfl
      intro j _
      change u j * (1 / (((j.val + k : ℕ) : ℝ) + 1)) = 1 / ((k : ℝ) + (1 + (j.val : ℝ))) * u j
      push_cast; ring
    rw [show P * X ^ k = X ^ (m + k) - U * X ^ k by dsimp [P]; rw [pow_add]; ring,
      map_sub, evalU, solve, stoch_mono_moment]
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
    simpa [stoch_mono_moment] using (quad (X ^ k) (by simpa using hk)).symm⟩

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
    vecMul v (phaseRow q b) (flag i) = v (flag i) * q i + v (src i) * (1 - q i) * stochBit b := by
  cases b <;> simp [vecMul, dotProduct, Fintype.sum_sum_type, phaseRow, mix, atom, Pi.single_apply,
    mul_ite, eq_comm, stochBit, add_comm]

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
        stochDist M v (src i) = w i * q i ^ v.length ∧ stochDist M v (flag i) * q i =
          w i * (1 - q i) * (v.count true : ℝ) * q i ^ v.length := by
      induction v using List.reverseRecOn with
      | nil => simp [stochDist, M, phaseMachine]
      | append_singleton v b ih =>
        have st : stochDist M (v ++ [b]) = vecMul (stochDist M v) (phaseRow q b) := by
          simp [M, phaseMachine, stochDist, List.foldl_append]
        rw [st, phase_src, phase_flag, ih.1]
        simp only [List.length_append, List.length_singleton, pow_succ, List.count_append,
          Nat.cast_add]
        constructor
        · ring
        · cases b <;> simp [stochBit, ih.2] <;> ring
    intro v hv ht
    have hn : 0 < v.length := List.length_pos_iff.mpr hv
    let k := v.length - 1
    have hvk : v.length = k + 1 := by dsimp [k]; omega
    have hpart (i : Fin m) : stochDist M v (flag i) * (1 / (1 - q i)) =
        (v.count true : ℝ) * (w i * q i ^ k) := by
      have hq := (h i).2
      have eq := (law v i).2
      rw [hvk, pow_succ] at eq
      have hq0 : 1 - q i ≠ 0 := by linarith
      field_simp
      apply (mul_right_cancel₀ hq.1.ne' (b := q i))
      nlinarith
    change (∑ s, stochDist M v s * phaseRead q s) = mean v
    simp only [Fintype.sum_sum_type, phaseRead, mul_zero, Finset.sum_const_zero, add_zero, zero_add]
    change (∑ i, stochDist M v (flag i) * (1 / (1 - q i))) = _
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

section OddStochasticMeanBudget

private theorem odd_power_moment (k : ℕ) : moment (X^k) = 1/((k:ℝ)+1) := by
  simp [moment,integral_pow]

private theorem odd_positive_moment {p : ℝ[X]} (hp : p ≠ 0)
    (hn : ∀ x ∈ Ioo (0:ℝ) 1, 0 ≤ p.eval x) : 0 < moment p := by
  have hex : ∃ x ∈ Ioo (0:ℝ) 1, p.eval x ≠ 0 := by
    by_contra! h
    exact hp (p.eq_zero_of_infinite_isRoot ((Set.Ioo_infinite (by norm_num : (0:ℝ)<1)).mono h))
  obtain ⟨c,hc,hcn⟩ := hex
  have hclos (x : ℝ) (hx : x ∈ Icc (0:ℝ) 1) : 0 ≤ p.eval x := by
    apply le_on_closure hn continuousOn_const p.continuous.continuousOn
    rwa [closure_Ioo (by norm_num : (0:ℝ) ≠ 1)]
  have he := intervalIntegral.integral_lt_integral_of_continuousOn_of_le_of_exists_lt
    (by norm_num : (0:ℝ)<1) continuousOn_const p.continuous.continuousOn
    (fun x hx => hclos x ⟨hx.1.le,hx.2⟩) ⟨c,⟨hc.1.le,hc.2.le⟩,lt_of_le_of_ne (hn c hc) hcn.symm⟩
  simpa [moment] using he

private theorem odd_moment_ofFn {m : ℕ} (a : ℝ[X]) (c : Fin m → ℝ) :
    moment (a*ofFn m c) = ∑ i, c i*moment (a*X^i.val) := by
  let F := moment.comp (LinearMap.mulLeft ℝ a)
  change F (ofFn m c) = _
  simp only [ofFn_eq_sum_monomial,←C_mul_X_pow_eq_monomial,←smul_eq_C_mul,map_sum,
    map_smul,smul_eq_mul]
  rfl

/-- Interior roots for quadrature with a prescribed endpoint at 1. -/
theorem endpoint_nodes (m : ℕ) (hm : 0 < m) : ∃ (q : Fin m → ℝ) (P : ℝ[X]),
    Function.Injective q ∧ (∀ i, 0 < q i ∧ q i < 1 ∧ P.eval (q i) = 0) ∧
    P.natDegree=m ∧ ∀ b : ℝ[X], b.natDegree < m → moment ((1-X)*P*b)=0 := by
  classical
  let W : ℝ[X] := 1-X
  have hw : W ≠ 0 := by intro he; have := congrArg (Polynomial.eval 0) he; simp [W] at this
  let G : Matrix (Fin m) (Fin m) ℝ := Matrix.of (fun i j => moment ((W*X^i.val)*X^j.val))
  have pair (i : Fin m) (c : Fin m → ℝ) :
      moment ((W*X^i.val)*ofFn m c) = (G *ᵥ c) i := by
    rw [odd_moment_ofFn]
    exact Finset.sum_congr rfl fun j _ => mul_comm ..
  have invert : IsUnit G := by
    apply Matrix.linearIndependent_cols_iff_isUnit.mp
    apply Matrix.mulVec_injective_iff.mp
    change Function.Injective G.mulVecLin
    apply LinearMap.ker_eq_bot.mp
    rw [Matrix.ker_mulVecLin_eq_bot_iff]
    intro c hc
    let U := ofFn m c
    have zero (i : Fin m) : moment ((W*U)*X^i.val)=0 := by
      rw [show (W*U)*X^i.val=(W*X^i.val)*ofFn m c by dsimp [U];ring,pair,hc]; rfl
    have z : moment ((W*U)*U)=0 := by
      change moment ((W*U)*ofFn m c)=0
      rw [odd_moment_ofFn]
      simp [zero]
    have u0 : U=0 := by
      by_contra hu
      have hp := odd_positive_moment (mul_ne_zero (mul_ne_zero hw hu) hu)
        (fun x hx => by simp only [W,eval_mul,eval_sub,eval_one,eval_X]; nlinarith [mul_nonneg (sub_nonneg.mpr hx.2.le) (sq_nonneg (U.eval x))])
      linarith
    funext i
    have h := congrArg (fun p : ℝ[X] => p.coeff i.val) u0
    simpa [U,ofFn_coeff_eq_val_of_lt c i.isLt] using h
  let y (i : Fin m) := moment ((W*X^i.val)*X^m)
  let c := G⁻¹ *ᵥ y
  let U := ofFn m c
  let P := X^m-U
  have hU : U.natDegree < m := ofFn_natDegree_lt hm c
  have deg : P.natDegree=m := by
    apply le_antisymm ((natDegree_sub_le ..).trans (by simp [hU.le]))
    apply le_natDegree_of_ne_zero
    simp [coeff_eq_zero_of_natDegree_lt hU]
  have hP : P≠0 := by intro h; simp [h] at deg; omega
  have solved : G *ᵥ c=y := by
    dsimp only [c]; rw [mulVec_mulVec,mul_nonsing_inv _ ((Matrix.isUnit_iff_isUnit_det _).mp invert),one_mulVec]
  have ortho (b : ℝ[X]) (hb : b.natDegree < m) : moment (W*P*b)=0 := by
    let F := moment.comp (LinearMap.mulLeft ℝ (W*P))
    change F b=0
    rw [b.as_sum_range_C_mul_X_pow]
    simp only [←smul_eq_C_mul,map_sum,map_smul,smul_eq_mul]
    apply Finset.sum_eq_zero
    intro k hk
    let i : Fin m := ⟨k,by have := Finset.mem_range.mp hk; omega⟩
    have h : F (X^k)=0 := by
      change moment (W*P*X^k)=0
      rw [show W*P*X^k=(W*X^i.val)*X^m-(W*X^i.val)*ofFn m c by dsimp [i,P,U]; ring,map_sub,pair,solved,sub_self]
    rw [h,mul_zero]
  obtain ⟨q,hq,r⟩ := interior_roots_of_orthogonal m W P hw hP
    (fun x hx => by simp only [W,eval_sub,eval_one,eval_X]; linarith [hx.2]) deg ortho
  exact ⟨q,P,hq,fun i => ⟨(r i).1.1,(r i).1.2,(r i).2⟩,deg,ortho⟩

private theorem odd_quadrature_polys {N : ℕ} (w q : Fin N → ℝ)
    (mom : ∀ k < 2*N, ∑ i, w i*q i^k = 1/((k:ℝ)+1))
    (p : ℝ[X]) (hp : p.natDegree < 2*N) : moment p = ∑ i, w i*p.eval (q i) := by
  let F : ℝ[X] →ₗ[ℝ] ℝ := ∑ i, w i • leval (q i)
  have eqv : moment p=F p := by
    rw [p.as_sum_range_C_mul_X_pow]
    simp only [←smul_eq_C_mul,map_sum,map_smul,smul_eq_mul]
    apply Finset.sum_congr rfl
    intro k hk
    have h := mom k (by have := Finset.mem_range.mp hk; omega)
    simp [F,LinearMap.sum_apply,leval,odd_power_moment,← h]
  simpa [F,LinearMap.sum_apply,leval] using eqv

/-- Separate interpolation coordinates before and after a selected input one.
The constant source mode is outside the displayed summation over source nodes. -/
theorem insertion_modes (m : ℕ) (hm : 0 < m) :
    ∃ (s : Fin m → ℝ) (q d : Fin (m+1) → ℝ) (C : Fin m → Fin (m+1) → ℝ),
      (∀ i, 0 < s i ∧ s i < 1) ∧ (∀ j, 0 < q j ∧ q j < 1) ∧
      ∀ a b : ℕ, a+b ≤ 2*m →
        ∑ j, (d j + ∑ i, C i j*s i^a)*q j^b=1/((a:ℝ)+b+1) := by
  classical
  obtain ⟨s,P,hs,hsP,deg,orth⟩ := endpoint_nodes m hm
  obtain ⟨w,q,hq,fit⟩ := gaussian_moments (m+1) (by omega)
  let S : Fin (m+1) → ℝ := Fin.cons (1:ℝ) s
  have hS : Function.Injective S := Fin.cons_injective_iff.mpr
    ⟨fun ⟨i,hi⟩ => (hsP i).2.1.ne hi,hs⟩
  let W : ℝ[X] := 1-X
  let V := W*P
  have dW : W.natDegree=1 := by
    change (1-(X:ℝ[X])).natDegree=1
    rw [natDegree_sub_eq_right_of_natDegree_lt (by simp)]; simp
  have wne : W ≠ 0 := by intro e; simp [e] at dW
  have pne : P ≠ 0 := by intro e; simp [e] at deg; omega
  have dV : V.natDegree=m+1 := by dsimp only [V]; rw [natDegree_mul wne pne,dW,deg]; omega
  have van (i : Fin (m+1)) : V.eval (S i)=0 := by
    refine Fin.cases ?_ (fun j => ?_) i
    · simp [V,W,S]
    · simp [V,S,(hsP j).2.2]
  let basis (i : Fin (m+1)) := Lagrange.basis univ S i
  let d (j : Fin (m+1)) := w j*(basis 0).eval (q j)
  let C (i : Fin m) (j : Fin (m+1)) := w j*(basis i.succ).eval (q j)
  refine ⟨s,q,d,C,fun i => ⟨(hsP i).1,(hsP i).2.1⟩,fun j => (hq j).2,?_⟩
  intro a b hab
  let R := X^a % V
  let A := X^a / V
  have sp : V*A+R=X^a := EuclideanDomain.div_add_mod _ _
  have dr : R.natDegree < m+1 := dV ▸ natDegree_mod_lt _ (by omega : V.natDegree ≠ 0)
  have hdeg (ha : A ≠ 0) : m+1+A.natDegree ≤ a := by
    have he : V*A=X^a-R := by rw [←sp];ring
    have h := natDegree_sub_le ((X:ℝ[X])^a) R
    rw [←he,natDegree_mul (mul_ne_zero wne pne) ha,dV,natDegree_X_pow] at h
    omega
  have rle : R.natDegree ≤ a := by
    by_cases ha : A=0
    · have h : R=X^a := by simpa [ha] using sp
      simp [h]
    · have := hdeg ha; omega
  have orthR : moment (V*A*X^b)=0 := by
    by_cases ha : A=0
    · simp [ha]
    · rw [mul_assoc]
      apply orth
      have := natDegree_mul_le (p := A) (q := (X:ℝ[X])^b)
      rw [natDegree_X_pow] at this
      have := hdeg ha
      omega
  have integ : moment (R*X^b)=1/((a:ℝ)+b+1) := by
    have h := odd_power_moment (a+b)
    rw [pow_add,←sp,add_mul,map_add,orthR,zero_add] at h
    simpa using h
  have rnode (i : Fin (m+1)) : R.eval (S i)=S i^a := by
    have h := congrArg (Polynomial.eval (S i)) sp
    simpa [van] using h
  have intR := Lagrange.eq_interpolate (f := R) (s := univ) hS.injOn
    (by simpa using (degree_le_natDegree (p := R)).trans_lt (by exact_mod_cast dr))
  have evalR (j : Fin (m+1)) : w j*R.eval (q j) = d j + ∑ i,C i j*s i^a := by
    conv_lhs => rw [intR]
    simp only [Lagrange.interpolate_apply,eval_finsetSum,eval_mul,eval_C,rnode]
    rw [Fin.sum_univ_succ,mul_add,Finset.mul_sum]
    simp only [S,Fin.cons_zero,Fin.cons_succ,one_pow,one_mul,d,C,basis]
    congr 1
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [←integ,odd_quadrature_polys w q fit _ (by have := natDegree_mul_le (p := R) (q := (X:ℝ[X])^b); rw [natDegree_X_pow] at this; omega)]
  apply Finset.sum_congr rfl
  intro j _
  rw [←evalR,eval_mul,eval_pow,eval_X,mul_assoc]

private abbrev OddAx (m : ℕ) := Fin m ⊕ Fin (m+1)
private abbrev OddStates (m : ℕ) := Option (OddAx m)

private def oddComplete {I : Type} [Fintype I] (v : I → ℝ) : Option I → ℝ
  | none => 1-∑ i,v i
  | some i => v i

private theorem oddSumComplete {I : Type} [Fintype I] (v : I → ℝ) : ∑ s, oddComplete v s=1 := by
  rw [Fintype.sum_option]; dsimp [oddComplete]; ring

private theorem oddPositiveScale {T : Type} [Fintype T] (p z : T → ℝ) (hp : ∀ t, 0 < p t) :
    ∃ ε : ℝ, 0 < ε ∧ ∀ t, 0 < p t + ε*z t := by
  classical
  let L := ∑ t, |z t|/p t
  have hl : 0 ≤ L := Finset.sum_nonneg (fun t _ => by positivity [hp t])
  let ε := 1/(L+1)
  have he : 0 < ε := by dsimp [ε]; positivity
  refine ⟨ε,he,fun t => ?_⟩
  have single : |z t|/p t ≤ L := Finset.single_le_sum (f := fun t => |z t|/p t) (fun t _ => by positivity [hp t]) (mem_univ t)
  have ratio := (div_le_iff₀ (hp t)).mp single
  have strict : ε*|z t| < p t := by
    change 1/(L+1)*|z t| < p t
    rw [one_div_mul_eq_div]
    apply (div_lt_iff₀ (by positivity)).mpr
    nlinarith [hp t]
  have hz := mul_le_mul_of_nonneg_left (neg_abs_le (z t)) he.le
  linarith

private def oddOnes {I : Type} : I → ℝ := fun _ => 1

private def oddIndicator {I : Type} [DecidableEq I] (i : I) : I → ℝ := Pi.single i 1

private def oddBit (b : Bool) : ℝ := if b then 1 else 0

private def oddCoupled {m : ℕ} (β : ℝ) (d : Fin (m+1) → ℝ) (C : Fin m → Fin (m+1) → ℝ)
    (j : Fin (m+1)) : OddStates m → ℝ :=
  d j • oddOnes + ∑ i, (C i j/β) • (oddIndicator (some (.inl i)) - β • oddOnes)

private def oddDeltaCol {m : ℕ} (β : ℝ) (d : Fin (m+1) → ℝ) (C : Fin m → Fin (m+1) → ℝ)
    (b : Bool) : OddAx m → OddStates m → ℝ
  | .inl _ => 0
  | .inr j => oddBit b • oddCoupled β d C j

private def oddBaseCol {I : Type} [DecidableEq I] (decay : I → ℝ) (β : ℝ) (i : I) : Option I → ℝ :=
  ((1-decay i)*β) • oddOnes + decay i • oddIndicator (some i)

private def oddZeroRow {I : Type} [Fintype I] [DecidableEq I] (decay : I → ℝ) (β : ℝ)
    (s : Option I) := oddComplete (fun i => oddBaseCol decay β i s)

private def oddDeltaRow {m : ℕ} (β : ℝ) (d : Fin (m+1) → ℝ) (C : Fin m → Fin (m+1) → ℝ)
    (b : Bool) (s : OddStates m) : OddStates m → ℝ
  | some i => oddDeltaCol β d C b i s
  | none => -∑ i,oddDeltaCol β d C b i s

private def oddSeed {m : ℕ} (β : ℝ) : OddStates m → ℝ := oddComplete (Sum.elim (fun _ => 2*β) (fun _ => β))

private theorem oddBaseExists {m : ℕ} (decay : OddAx m → ℝ) (hn : ∀ i, 0 ≤ decay i ∧ decay i < 1) :
    ∃ β : ℝ, 0 < β ∧ (∀ s t, 0 < oddZeroRow decay β s t) ∧ ∀ s, 0 ≤ oddSeed (m := m) β s := by
  classical
  let n := Fintype.card (OddAx m)
  obtain ⟨b,hb,small⟩ := oddPositiveScale (fun i : OddAx m => 1-decay i) (fun _ => -(2*((n:ℝ)+1)))
    (fun i => sub_pos.mpr (hn i).2)
  have shrink (i : OddAx m) : decay i+2*((n:ℝ)+1)*b < 1 := by linarith [small i]
  have unit : 2*((n:ℝ)+1)*b < 1 := by
    let i : OddAx m := .inr 0
    linarith [shrink i,(hn i).1]
  refine ⟨b,hb,?_,?_⟩
  · intro s t
    cases t with
    | some j =>
      change 0 < (1-decay j)*b*1 + decay j*oddIndicator (some j) s
      have hi : 0 ≤ oddIndicator (some j) s := by simp [oddIndicator,Pi.single_apply]; split_ifs <;> norm_num
      nlinarith [mul_pos (sub_pos.mpr (hn j).2) hb,mul_nonneg (hn j).1 hi]
    | none =>
      change 0 < 1-∑ i,oddBaseCol decay b i s
      have hsum : ∑ i,(1-decay i)*b ≤ n*b := by
        calc ∑ i,(1-decay i)*b ≤ ∑ _i : OddAx m,b := Finset.sum_le_sum (fun i _ => by nlinarith [mul_nonneg (hn i).1 hb.le])
             _ = n*b := by simp [n]
      simp only [oddBaseCol,Pi.add_apply,Pi.smul_apply,smul_eq_mul,oddOnes,mul_one,Finset.sum_add_distrib]
      simp only [Fintype.sum_sum_type] at hsum
      cases s with
      | none => simp [oddIndicator]; nlinarith [mul_nonneg (Nat.cast_nonneg n) hb.le]
      | some j => simp [oddIndicator,Pi.single_apply]; nlinarith [shrink j,mul_nonneg (Nat.cast_nonneg n) hb.le]
  · intro s
    cases s with
    | none =>
      change 0 ≤ 1-∑ i : OddAx m,Sum.elim (fun _ => 2*b) (fun _ => b) i
      have h : ∑ i : OddAx m,Sum.elim (fun _ => 2*b) (fun _ => b) i ≤ ∑ _i : OddAx m,2*b := by
        apply Finset.sum_le_sum
        intro i _; cases i <;> dsimp <;> linarith
      simp only [Finset.sum_const,Finset.card_univ,nsmul_eq_mul] at h
      change _ ≤ n*(2*b) at h
      nlinarith
    | some i => cases i <;> dsimp [oddSeed,oddComplete] <;> positivity

private def oddExpected {I : Type} [Fintype I] (v : I → ℝ) : (I → ℝ) →ₗ[ℝ] ℝ :=
  dotProductBilin ℝ ℝ v

private theorem oddExpectOne {I : Type} [Fintype I] {v : I → ℝ} (hv : ∑ i,v i=1) :
    oddExpected v oddOnes=1 := by simpa [oddExpected,dotProduct,oddOnes] using hv

private theorem oddExpectInd {I : Type} [Fintype I] [DecidableEq I] (v : I → ℝ) (s : I) :
    oddExpected v (oddIndicator s)=v s := by simp [oddExpected,oddIndicator]

private theorem oddTotalDist {I : Type} [Fintype I] (M : Machine I) (w : List Bool) : ∑ i, stochDist M w i=1 := by
  induction w using List.reverseRecOn with
  | nil => exact M.initTotal
  | append_singleton w b ih =>
    change ∑ i, (w++[b]).foldl (fun q c => vecMul q (M.P c)) M.init i = 1
    simp only [List.foldl_append,List.foldl_cons,List.foldl_nil,vecMul,dotProduct]
    rw [Finset.sum_comm]
    simp only [←Finset.mul_sum,M.total,mul_one]
    exact ih

private theorem oddRealizeModes {m : ℕ} (s : Fin m → ℝ) (q d : Fin (m+1) → ℝ)
    (C : Fin m → Fin (m+1) → ℝ) (hs : ∀ i, 0 < s i ∧ s i < 1)
    (hq : ∀ j, 0 < q j ∧ q j < 1)
    (mom : ∀ a b : ℕ, a+b ≤ 2*m →
      ∑ j, (d j+∑ i,C i j*s i^a)*q j^b=1/((a:ℝ)+b+1)) :
    ∃ M : Machine (OddStates m), StochasticFits M (2*m+1) ∧ ∀ b i j, 0 < M.P b i j := by
  classical
  let decay := Sum.elim s q
  have decayBounds (i : OddAx m) : 0 ≤ decay i ∧ decay i < 1 := by
    cases i with
    | inl i => exact ⟨(hs i).1.le,(hs i).2⟩
    | inr j => exact ⟨(hq j).1.le,(hq j).2⟩
  obtain ⟨β,hβ,hbase,hseed⟩ := oddBaseExists decay decayBounds
  let Z := oddDeltaRow β d C
  obtain ⟨ε,hε,positive⟩ := oddPositiveScale
    (fun t : Bool × OddStates m × OddStates m => oddZeroRow decay β t.2.1 t.2.2)
    (fun t => Z t.1 t.2.1 t.2.2) (fun t => hbase _ _)
  let R : OddStates m → ℝ := (1/ε) • (∑ j : Fin (m+1), (oddIndicator (some (.inr j)) - β • oddOnes))
  let M : Machine (OddStates m) := {
    P := fun b i j => oddZeroRow decay β i j+ε*Z b i j
    init := oddSeed β
    read := R
    nonneg := fun b i j => (positive (b,i,j)).le
    total := by
      intro b i
      have z : ∑ j,Z b i j=0 := by rw [Fintype.sum_option]; dsimp [Z,oddDeltaRow]; ring
      rw [Finset.sum_add_distrib,←Finset.mul_sum,z,mul_zero,add_zero]
      exact oddSumComplete _
    initNonneg := hseed
    initTotal := oddSumComplete _ }
  refine ⟨M,?_,fun b i j => positive (b,i,j)⟩
  have upd (v : List Bool) (b : Bool) (i : OddAx m) :
      stochDist M (v++[b]) (some i) =
      (1-decay i)*β + decay i*stochDist M v (some i) + ε*oddExpected (stochDist M v) (oddDeltaCol β d C b i) := by
    have hv := oddTotalDist M v
    change (v++[b]).foldl (fun z c => vecMul z (M.P c)) M.init (some i) = _
    simp only [List.foldl_append,List.foldl_cons,List.foldl_nil]
    change oddExpected (stochDist M v) (oddBaseCol decay β i + ε • oddDeltaCol β d C b i) = _
    simp [oddBaseCol,map_add,map_smul,smul_eq_mul,oddExpectOne hv,oddExpectInd]
  have pre (v : List Bool) (i : Fin m) : stochDist M v (some (.inl i)) = β+β*s i^v.length := by
    induction v using List.reverseRecOn with
    | nil => simp [stochDist,M,oddSeed,oddComplete,two_mul]
    | append_singleton v b ih =>
      rw [upd,ih]
      simp [oddDeltaCol,decay,pow_succ]
      ring
  let F (v : List Bool) (j : Fin (m+1)) := (stochDist M v (some (.inr j))-β)/ε
  have post (v : List Bool) (b : Bool) (j : Fin (m+1)) :
      F (v++[b]) j= q j*F v j + oddBit b*(d j + ∑ i,C i j*s i^v.length) := by
    have hv := oddTotalDist M v
    have e : oddExpected (stochDist M v) (oddDeltaCol β d C b (.inr j)) =
        oddBit b*(d j + ∑ i,C i j*s i^v.length) := by
      simp only [oddDeltaCol,oddCoupled,map_smul,map_add,map_sum,map_sub,oddExpectOne hv,oddExpectInd,pre,
        smul_eq_mul,mul_one]
      congr 2
      apply Finset.sum_congr rfl
      intro i _
      field_simp
      ring
    dsimp only [F]
    rw [upd,e]
    change ((1-q j)*β + q j*stochDist M v (some (.inr j)) + _ - β)/ε=_
    field_simp
    ring
  have future (v : List Bool) (t : ℕ) (ht : v.length+t ≤ 2*m+1) :
      ∑ j,F v j*q j^t = (v.count true:ℝ)/(v.length+t) := by
    induction v using List.reverseRecOn generalizing t with
    | nil => simp [F,stochDist,M,oddSeed,oddComplete]
    | append_singleton v b ih =>
      have hh : v.length+t ≤ 2*m := by simp at ht; omega
      have old := ih (t+1) (by omega)
      have equal : (∑ j, F (v++[b]) j*q j^t) =
          (∑ j, F v j*q j^(t+1)) + oddBit b*(∑ j,(d j+∑ i,C i j*s i^v.length)*q j^t) := by
        rw [Finset.mul_sum,←Finset.sum_add_distrib]
        apply Finset.sum_congr rfl
        intro j _
        rw [post,pow_succ]
        ring
      rw [equal,old,mom _ _ hh]
      cases b <;> simp [oddBit] <;> ring_nf
  intro v _ ht
  have hx := future v 0 (by simpa using ht)
  change oddExpected (stochDist M v) R=mean v
  simp only [R,map_smul,map_sum,map_sub,oddExpectInd,oddExpectOne (oddTotalDist M v),smul_eq_mul,mul_one]
  rw [Finset.mul_sum]
  simpa [F,mean,div_eq_mul_inv,mul_comm] using hx

private theorem oddRenumber {I : Type} [Fintype I] {K H : ℕ} (e : Fin K ≃ I) (M : Machine I)
    (h : StochasticFits M H) (hpos : ∀ b i j, 0 < M.P b i j) :
    ∃ N : Machine (Fin K), StochasticFits N H ∧ ∀ b i j, 0 < N.P b i j := by
  let N : Machine (Fin K) := {
    P b i j := M.P b (e i) (e j)
    init i := M.init (e i)
    read i := M.read (e i)
    nonneg b i j := M.nonneg b (e i) (e j)
    total b i := (e.sum_comp _).trans (M.total b (e i))
    initNonneg i := M.initNonneg (e i)
    initTotal := (e.sum_comp _).trans M.initTotal }
  have renamed (v : List Bool) : stochDist N v = (stochDist M v) ∘ e := by
    induction v using List.reverseRecOn with
    | nil => rfl
    | append_singleton v b ih =>
      have step {D : Type} [Fintype D] (L : Machine D) :
          stochDist L (v++[b])=vecMul (stochDist L v) (L.P b) := by simp [stochDist,List.foldl_append]
      rw [step,step,ih]
      funext j
      exact e.sum_comp (fun i => stochDist M v i*M.P b i (e j))
  refine ⟨N,fun w hw ht => ?_,fun b i j => hpos b (e i) (e j)⟩
  rw [renamed]
  change dotProduct ((stochDist M w) ∘ e) (M.read ∘ e) = _
  simpa using h w hw ht

/-- At positive odd horizons above one, every transition can be strictly positive. -/
theorem odd_positive_attained (m : ℕ) (hm : 0 < m) :
    ∃ N : Machine (Fin (2*m+2)), StochasticFits N (2*m+1) ∧ ∀ b i j, 0 < N.P b i j := by
  obtain ⟨s,q,d,C,hs,hq,fit⟩ := insertion_modes m hm
  obtain ⟨M,hM,hpos⟩ := oddRealizeModes s q d C hs hq fit
  exact oddRenumber (Fintype.equivFinOfCardEq (by simp [OddStates,OddAx];omega)).symm M hM hpos

/-- A normalized finite-state machine attains the lower bound at every odd horizon. -/
theorem odd_horizon_attained (m : ℕ) : Reaches (2*m+1) (2*m+2) := by
  by_cases hm : m=0
  · subst m; simpa using one_least_states.1
  obtain ⟨M,h,_⟩ := odd_positive_attained m (Nat.pos_of_ne_zero hm)
  exact ⟨M,h⟩

/-- At every positive design horizon H the exact minimum is H+1 states. -/
theorem least_states (H : ℕ) (hp : 0 < H) : IsLeast {K : ℕ | Reaches H K} (H+1) := by
  refine ⟨?_,fun K h => states_ge_horizon_add_one H K h⟩
  rcases Nat.mod_two_eq_zero_or_one H with hi|hi
  · have hH : H=2*(H/2) := by omega
    have h := even_horizon_attained (H/2) (by omega)
    rwa [←hH] at h
  · have hH : H=2*(H/2)+1 := by omega
    have h := odd_horizon_attained (H/2)
    rw [←hH,show 2*(H/2)+2=H+1 by omega] at h
    exact h

/-- A signed change starting at a zero off-diagonal entry leaves the
stochastic simplex for every positive scale. -/
theorem outward_zero_entry (ε : ℝ) (h : 0 < ε) : ¬ 0 ≤ (0:ℝ)+ε*(-1) := by linarith


private theorem oddHasNegative {I : Type} [Fintype I] (p u r : I → ℝ) (hp : ∀ i, 0 < p i)
    (hu : ∀ i, 0 ≤ u i) (hz : ∑ i, p i*r i=0) (hpos : 0 < ∑ i,u i*r i) :
    ∃ i, r i < 0 := by
  by_contra! nonneg
  obtain ⟨j,_,hj⟩ := (Finset.sum_pos_iff_of_nonneg (s := Finset.univ)
    (f := fun i => u i*r i) (fun i _ => mul_nonneg (hu i) (nonneg i))).mp hpos
  have hr : 0 < r j := by by_contra! h; exact (not_lt_of_ge (mul_nonpos_of_nonneg_of_nonpos (hu j) h)) hj
  have he := Finset.single_le_sum (s := Finset.univ) (f := fun i => p i*r i)
    (fun i _ => mul_nonneg (hp i).le (nonneg i)) (mem_univ j)
  linarith [mul_pos (hp j) hr]

/-- Strictly positive transitions and exact expectations at the two singleton
words force outputs on both sides of the interval [0,1]. -/
theorem strict_rows_force_signed {I : Type} [Fintype I] (M : Machine I) (H : ℕ) (hH : 0 < H)
    (hp : ∀ b i j, 0 < M.P b i j) (fit : StochasticFits M H) :
    (∃ i, M.read i < 0) ∧ ∃ j, 1 < M.read j := by
  classical
  let p (b : Bool) := stochDist M [b]
  have ht (b : Bool) : ∑ i,p b i=1 := oddTotalDist M _
  have pp (b : Bool) (j : I) : 0 < p b j := by
    obtain ⟨i,_,hi⟩ := (Finset.sum_pos_iff_of_nonneg (s := Finset.univ) (f := M.init)
      (fun k _ => M.initNonneg k)).mp (M.initTotal ▸ (by norm_num : (0:ℝ)<1))
    change 0 < ∑ k,M.init k*M.P b k j
    exact Finset.sum_pos' (fun k _ => mul_nonneg (M.initNonneg k) (hp _ _ _).le)
      ⟨i,mem_univ _,mul_pos hi (hp _ _ _)⟩
  have ez : ∑ i,p false i * M.read i=0 := by simpa [p,mean,dotProduct] using fit [false] (by simp) (by change 1 ≤ H; omega)
  have eo : ∑ i,p true i * M.read i=1 := by simpa [p,mean,dotProduct] using fit [true] (by simp) (by change 1 ≤ H; omega)
  refine ⟨oddHasNegative _ _ _ (pp false) (fun i => (pp true i).le) ez (by rw [eo];norm_num),?_⟩
  obtain ⟨i,hi⟩ := oddHasNegative (p true) (p false) (fun i => 1-M.read i)
    (pp true) (fun i => (pp false i).le)
    (by simp only [mul_sub,mul_one,Finset.sum_sub_distrib,ht,eo,sub_self])
    (by simp only [mul_sub,mul_one,Finset.sum_sub_distrib,ht,ez]; norm_num)
  exact ⟨i,by linarith⟩


end OddStochasticMeanBudget

end StochasticMeanAndOddBudget

/-! ## Part V — Delayed-Query Softmax Rank, Nonlinear Obstructions, Sparse Memory & Hull Widths -/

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


end QueryWidth


section SoftmaxQueryRank

/-- Normalized scalar attention weights, with query labels indexing rows. -/
def weights {n : ℕ} (q k : Fin n → ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  Matrix.of fun i j => rowSoftmax (fun i j => q i * k j) i j

/-- The scalar response to a supplied real query with known keys and arbitrary values. -/
def answer {n : ℕ} (k v : Fin n → ℝ) (t : ℝ) : ℝ :=
  ∑ j, rowSoftmax (fun (u : ℝ) j => u * k j) t j * v j

private theorem scaled_faithful {n : ℕ} (q k : Fin n → ℝ)
    (h : KernelFaithful (fun i j => Real.exp (q i * k j))) :
    KernelFaithful (weights q k) := by
  let norm (i : Fin n) := ∑ j, Real.exp (q i * k j)
  have hn (i : Fin n) : (norm i)⁻¹ ≠ 0 := by
    letI : Nonempty (Fin n) := ⟨i⟩
    exact inv_ne_zero (Finset.sum_pos (fun j _ => Real.exp_pos _) Finset.univ_nonempty).ne'
  have he : weights q k = fun i j => (norm i)⁻¹ * Real.exp (q i * k j) := by
    funext i j
    simp [weights, rowSoftmax, norm, div_eq_inv_mul]
  rw [he]
  exact row_scale_faithful _ _ hn h

private theorem det_of_faithful {n : ℕ} {M : Matrix (Fin n) (Fin n) ℝ}
    (h : KernelFaithful M) : M.det ≠ 0 :=
  isUnit_iff_ne_zero.mp ((Matrix.isUnit_iff_isUnit_det _).mp
    (Matrix.linearIndependent_cols_iff_isUnit.mp (Matrix.mulVec_injective_iff.mp h)))

/-- Integer query coordinates give the owned exponential Vandermonde read, followed
by invertible row normalization. -/
theorem integer_queries_faithful {n : ℕ} (k : Fin n → ℝ) (hk : Function.Injective k) :
    KernelFaithful (weights (fun i : Fin n => (i.val : ℝ)) k) := by
  apply scaled_faithful
  have hv := powers_faithful (fun j => Real.exp (k j)) (fun _ => 1)
    (Real.exp_injective.comp hk) (fun _ => one_ne_zero)
  simpa only [one_mul, Real.exp_nat_mul] using hv

theorem integer_queries_det_ne_zero {n : ℕ} (k : Fin n → ℝ) (hk : Function.Injective k) :
    (weights (fun i : Fin n => (i.val : ℝ)) k).det ≠ 0 :=
  det_of_faithful (integer_queries_faithful k hk)

private theorem width_of_faithful {n m : ℕ} (q k : Fin n → ℝ)
    (hf : KernelFaithful (weights q k))
    (S : (Fin n → ℝ) →ₗ[ℝ] (Fin m → ℝ)) (D : (Fin m → ℝ) → Fin n → ℝ)
    (h : ∀ v i, D (S v) i = answer k v (q i)) : n ≤ m := by
  have hinj : Function.Injective S := by
    intro v w he
    apply hf
    funext i
    change answer k v (q i) = answer k w (q i)
    rw [← h, ← h, he]
  simpa using LinearMap.finrank_le_finrank_of_injective hinj

/-- With arbitrary delayed queries the least encoder width is exactly the number of
distinct keys for this fixed roster. The attaining encoder stores the input values. -/
theorem least_width_all_queries {n : ℕ} (k : Fin n → ℝ) (hk : Function.Injective k) :
    IsLeast {m : ℕ | ∃ (S : (Fin n → ℝ) →ₗ[ℝ] (Fin m → ℝ)) (D : (Fin m → ℝ) → ℝ → ℝ),
      ∀ v t, D (S v) t = answer k v t} n := by
  refine ⟨⟨LinearMap.id, answer k, fun _ _ => rfl⟩, ?_⟩
  rintro m ⟨S, D, h⟩
  exact width_of_faithful _ k (integer_queries_faithful k hk) S
    (fun z i => D z (i.val : ℝ)) (fun v i => h v (i.val : ℝ))

/-- Exponentials of distinct real rates form a Chebyshev system on the real line.
Divide by one exponential and use Rolle between neighboring sample points, reducing
the number of active exponents by one. -/
theorem exponential_coefficients_zero {n : ℕ} (q k c : Fin n → ℝ)
    (hq : StrictMono q) (hk : Function.Injective k)
    (hz : ∀ i, ∑ j, c j * Real.exp (k j * q i) = 0) : ∀ j, c j = 0 := by
  induction n with
  | zero => intro j; exact Fin.elim0 j
  | succ n ih =>
    let rate (j : Fin (n+1)) := k j - k 0
    let g (t : ℝ) := ∑ j, c j * Real.exp (rate j * t)
    let dg (t : ℝ) := ∑ j : Fin n, (c j.succ * rate j.succ) * Real.exp (rate j.succ * t)
    have hg (i : Fin (n+1)) : g (q i) = 0 := by
      calc
        _ = (∑ j, c j * Real.exp (k j * q i)) * Real.exp (-(k 0 * q i)) := by
          rw [Finset.sum_mul]
          apply Finset.sum_congr rfl
          intro j _
          rw [mul_assoc, ← Real.exp_add]
          congr 2
          dsimp [rate]
          ring
        _ = 0 := by rw [hz, zero_mul]
    have hd (t : ℝ) : HasDerivAt g (dg t) t := by
      have ht (j : Fin (n+1)) : HasDerivAt (fun z => c j * Real.exp (rate j * z))
          ((c j * rate j) * Real.exp (rate j * t)) t := by
        simpa only [mul_assoc, mul_left_comm, mul_comm] using
          (HasDerivAt.const_mul (c j) (hasDerivAt_const_mul (x := t) (rate j)).exp)
      have hd' := HasDerivAt.fun_sum (u := Finset.univ) (fun j _ => ht j)
      simpa only [g, dg, Fin.sum_univ_succ (f := fun j => c j * rate j * Real.exp (rate j * t)),
        rate, sub_self, mul_zero, zero_mul, zero_add] using hd'
    have hr (i : Fin n) : ∃ t ∈ Set.Ioo (q i.castSucc) (q i.succ), dg t = 0 :=
      exists_hasDerivAt_eq_zero (hq (show i.castSucc < i.succ from Fin.castSucc_lt_succ))
        (continuous_iff_continuousAt.mpr (fun t => (hd t).continuousAt)).continuousOn
        ((hg _).trans (hg _).symm) (fun t _ => hd t)
    choose t hbetween hroots using hr
    have hmono : StrictMono t := by
      intro i j hij
      have hle : i.succ ≤ j.castSucc := by change i.val + 1 ≤ j.val; exact hij
      exact (hbetween i).2.trans_le (hq.monotone hle) |>.trans (hbetween j).1
    have hdistinct : Function.Injective (fun j : Fin n => rate j.succ) := by
      intro i j he
      exact Fin.succ_injective _ (hk (sub_left_inj.mp he))
    have hrest := ih t (fun j => rate j.succ) (fun j => c j.succ * rate j.succ)
      hmono hdistinct hroots
    have hcz (j : Fin n) : c j.succ = 0 :=
      (mul_eq_zero.mp (hrest j)).resolve_right
        (sub_ne_zero.mpr (fun he => Fin.succ_ne_zero j (hk he)))
    rw [Fin.forall_fin_succ]
    refine ⟨?_, hcz⟩
    simpa [Fin.sum_univ_succ, hcz, Real.exp_ne_zero] using hz 0

/-- Any set of distinct real query locations identifies the value vector. No grid
or spacing assumption is needed on either the query or the key coordinates. -/
theorem distinct_queries_faithful {n : ℕ} (q k : Fin n → ℝ)
    (hq : Function.Injective q) (hk : Function.Injective k) :
    KernelFaithful (weights q k) := by
  classical
  apply scaled_faithful
  intro v w h
  let points := Finset.univ.image q
  have hcard : points.card = n := by simp [points, Finset.card_image_of_injective _ hq]
  let ordered := points.orderEmbOfFin hcard
  have hz (i : Fin n) : ∑ j, (v j - w j) * Real.exp (k j * ordered i) = 0 := by
    obtain ⟨t, _, ht⟩ := Finset.mem_image.mp (points.orderEmbOfFin_mem hcard i)
    have hh := congrFun h t
    change (∑ j, Real.exp (q t * k j) * v j) = ∑ j, Real.exp (q t * k j) * w j at hh
    calc
      _ = (∑ j, Real.exp (q t * k j) * v j) - ∑ j, Real.exp (q t * k j) * w j := by
        rw [← Finset.sum_sub_distrib]
        apply Finset.sum_congr rfl
        intro j _
        change (v j - w j) * Real.exp (k j * points.orderEmbOfFin hcard i) = _
        rw [← ht, mul_comm (k j) (q t)]
        ring
      _ = 0 := sub_eq_zero.mpr hh
  have hc := exponential_coefficients_zero ordered k (fun j => v j - w j)
    ordered.strictMono hk hz
  funext j
  exact sub_eq_zero.mp (hc j)

theorem distinct_queries_det_ne_zero {n : ℕ} (q k : Fin n → ℝ)
    (hq : Function.Injective q) (hk : Function.Injective k) : (weights q k).det ≠ 0 :=
  det_of_faithful (distinct_queries_faithful q k hq hk)

/-- Even an arbitrary, query-indexed decoder of a shared linear value summary requires
at least n real coordinates for the n distinct queries. -/
theorem distinct_queries_sketch_width {n m : ℕ} (q k : Fin n → ℝ)
    (hq : Function.Injective q) (hk : Function.Injective k)
    (S : (Fin n → ℝ) →ₗ[ℝ] (Fin m → ℝ)) (D : (Fin m → ℝ) → Fin n → ℝ)
    (h : ∀ v i, D (S v) i = answer k v (q i)) : n ≤ m :=
  width_of_faithful q k (distinct_queries_faithful q k hq hk) S D h


end SoftmaxQueryRank

section SoftmaxMemoryObstructions

/-- One value coordinate per public key; the Pi norm measures maximum absolute error. -/
abbrev Values (n : ℕ) := Fin n → ℝ

/-- The simultaneous softmax answers form a continuous linear equivalence of value space. -/
def responseEquiv {n : ℕ} (q k : Fin n → ℝ) (hq : Function.Injective q) (hk : Function.Injective k) :
    Values n ≃L[ℝ] Values n :=
  let A := (weights q k).mulVecLin
  let hi : Function.Injective A := distinct_queries_faithful q k hq hk
  (LinearEquiv.ofBijective A ⟨hi, LinearMap.injective_iff_surjective.mp hi⟩).toContinuousLinearEquiv

theorem responseEquiv_apply {n : ℕ} (q k : Fin n → ℝ) (hq : Function.Injective q)
    (hk : Function.Injective k) (v : Values n) (i : Fin n) :
    responseEquiv q k hq hk v i = answer k v (q i) := rfl

private theorem inverse_estimate {n : ℕ} (e : Values n ≃L[ℝ] Values n) (v : Values n) :
    ‖v‖ ≤ ‖e.symm.toContinuousLinearMap‖ * ‖e v‖ := by
  simpa using e.symm.toContinuousLinearMap.le_opNorm (e v)

private theorem scalar_antipodes {n : ℕ} (hn : 2 ≤ n) (S : Values n → ℝ)
    (hS : ContinuousOn S (Metric.sphere 0 1)) :
    ∃ v : Values n, ‖v‖ = 1 ∧ S v = S (-v) := by
  letI : Nonempty (Fin n) := ⟨⟨0, by omega⟩⟩
  let sphere := Metric.sphere (0 : Values n) 1
  have hrank : 1 < Module.rank ℝ (Values n) := by
    change 1 < Module.rank ℝ (Fin n → ℝ)
    rw [rank_fin_fun]
    exact_mod_cast (show 1 < n by omega)
  have hc := isPreconnected_sphere hrank (0 : Values n) 1
  have neg_mem {v : Values n} (hv : v ∈ sphere) : -v ∈ sphere := by
    simpa [sphere, Metric.mem_sphere, dist_zero_right] using hv
  have hneg : ContinuousOn (fun v => S (-v)) sphere :=
    hS.comp continuous_neg.continuousOn (fun _ hv => neg_mem hv)
  have hone : (1 : Values n) ∈ sphere := by simp [sphere]
  have get (a : Values n) (ha : a ∈ sphere) (hle : S a ≤ S (-a)) :
      ∃ v : Values n, ‖v‖ = 1 ∧ S v = S (-v) := by
    obtain ⟨v, hv, he⟩ := hc.intermediate_value₂ ha (neg_mem ha) hS hneg hle (by simpa using hle)
    exact ⟨v, by simpa [sphere, Metric.mem_sphere] using hv, he⟩
  rcases le_total (S 1) (S (-1)) with h | h
  · exact get 1 hone h
  · exact get (-1) (neg_mem hone) (by simpa using h)

/-- A continuous one-number summary on the unit sphere identifies two antipodes.
At least one produces sup-error at least the reciprocal inverse response norm, for any decoder. -/
theorem scalar_encoder_error {n : ℕ} (hn : 2 ≤ n) (e : Values n ≃L[ℝ] Values n)
    (S : Values n → ℝ) (hS : ContinuousOn S (Metric.sphere 0 1)) (D : ℝ → Values n) :
    ∃ v : Values n, ‖v‖ = 1 ∧ 1 ≤ ‖e.symm.toContinuousLinearMap‖ * ‖D (S v) - e v‖ := by
  obtain ⟨v, hv, he⟩ := scalar_antipodes hn S hS
  have hb : 2 * ‖e v‖ ≤ ‖D (S v) - e v‖ + ‖D (S (-v)) - e (-v)‖ := by
    calc
      2 * ‖e v‖ = ‖e v - e (-v)‖ := by
        rw [map_neg, sub_neg_eq_add, ← two_smul ℝ, norm_smul]
        norm_num
      _ ≤ ‖e v - D (S v)‖ + ‖D (S v) - e (-v)‖ := norm_sub_le_norm_sub_add_norm_sub _ _ _
      _ = _ := by rw [norm_sub_rev (e v), ← he]
  have hinv := inverse_estimate e v
  rw [hv] at hinv
  by_cases h : ‖e v‖ ≤ ‖D (S v) - e v‖
  · exact ⟨v, hv, hinv.trans (mul_le_mul_of_nonneg_left h (norm_nonneg _))⟩
  · exact ⟨-v, by simpa using hv, hinv.trans (mul_le_mul_of_nonneg_left (by linarith) (norm_nonneg _))⟩

/-- The reconstruction map from a locally Lipschitz decoder cannot cover an
invertible response space of higher dimension, even for an unrestricted encoder. -/
theorem locally_lipschitz_decoder_width {n m : ℕ} (e : Values n ≃L[ℝ] Values n)
    (S : Values n → Values m) (D : Values m → Values n)
    (hD : ∀ z, ∃ K : NNReal, ∃ s ∈ 𝓝 z, LipschitzOnWith K D s) (h : ∀ v, D (S v) = e v) :
    n ≤ m := by
  have hs : Function.Surjective D := fun z => ⟨S (e.symm z), (h _).trans (e.apply_symm_apply z)⟩
  have hd := dimH_range_le_of_locally_lipschitzOn hD
  rw [hs.range_eq, Real.dimH_univ_eq_finrank, Real.dimH_univ_eq_finrank] at hd
  simpa [Values] using hd

/-- The finite lattice of value vectors with coordinate spacing δ. -/
def grid {n L : ℕ} (δ : ℝ) (u : Fin n → Fin L) : Values n := fun i => δ * (u i).val

private theorem grid_separated {n L : ℕ} {u w : Fin n → Fin L} (h : u ≠ w) (δ : ℝ) (hδ : 0 < δ) :
    δ ≤ ‖grid δ u - grid δ w‖ := by
  obtain ⟨i, hi⟩ : ∃ i, u i ≠ w i := Function.ne_iff.mp h
  have hgap : 1 ≤ |((u i).val : ℝ) - ((w i).val : ℝ)| := by
    rcases lt_or_gt_of_ne (show (u i).val ≠ (w i).val from fun he => hi (Fin.ext he)) with ht|ht
    · have hnat : (u i).val + 1 ≤ (w i).val := ht
      have hh : ((u i).val : ℝ) + 1 ≤ ((w i).val : ℝ) := by exact_mod_cast hnat
      rw [abs_of_nonpos (by linarith)]
      linarith
    · have hnat : (w i).val + 1 ≤ (u i).val := ht
      have hh : ((w i).val : ℝ) + 1 ≤ ((u i).val : ℝ) := by exact_mod_cast hnat
      rw [abs_of_nonneg (by linarith)]
      linarith
  calc
    δ = δ * 1 := (mul_one δ).symm
    _ ≤ δ * |((u i).val : ℝ) - ((w i).val : ℝ)| := mul_le_mul_of_nonneg_left hgap hδ.le
    _ = ‖(grid δ u - grid δ w) i‖ := by simp [grid, ← mul_sub, abs_of_pos hδ]
    _ ≤ _ := norm_le_pi_norm _ i

/-- For sufficiently small output error, every point of the value grid needs its own
codeword. There is no linearity, continuity, or computational restriction on either map. -/
theorem finite_memory_code_count {n L : ℕ} {C : Type} [Fintype C]
    (e : Values n ≃L[ℝ] Values n) (S : Values n → C) (D : C → Values n)
    (δ ε : ℝ) (hδ : 0 < δ) (hm : 2 * ‖e.symm.toContinuousLinearMap‖ * ε ≤ δ)
    (h : ∀ u : Fin n → Fin L, ‖D (S (grid δ u)) - e (grid δ u)‖ < ε) : L ^ n ≤ Fintype.card C := by
  have hi : Function.Injective (fun u : Fin n → Fin L => S (grid δ u)) := by
    intro u w he
    change S (grid δ u) = S (grid δ w) at he
    by_contra hne
    have hsep := grid_separated hne δ hδ
    have hi := inverse_estimate e (grid δ u - grid δ w)
    rw [map_sub] at hi
    have hd : ‖e (grid δ u) - e (grid δ w)‖ < 2*ε := by
      calc
        _ ≤ ‖e (grid δ u) - D (S (grid δ u))‖ + ‖D (S (grid δ u)) - e (grid δ w)‖ :=
          norm_sub_le_norm_sub_add_norm_sub _ _ _
        _ < ε + ε := by
          rw [norm_sub_rev (e (grid δ u))]
          exact add_lt_add (h u) (he.symm ▸ h w)
        _ = _ := (two_mul ε).symm
    have hpos : 0 < ‖e.symm.toContinuousLinearMap‖ := by
      by_contra! hh
      have heq := le_antisymm hh (norm_nonneg _)
      rw [heq, zero_mul] at hi
      linarith
    nlinarith [mul_lt_mul_of_pos_left hd hpos]
  simpa using Fintype.card_le_of_injective _ hi

/-- Direct softmax specialization of the continuous-scalar obstruction, expressed in
the actual scalar head answers at the chosen distinct query locations. -/
theorem softmax_scalar_encoder_error {n : ℕ} (hn : 2 ≤ n) (q k : Fin n → ℝ)
    (hq : Function.Injective q) (hk : Function.Injective k)
    (S : Values n → ℝ) (hS : ContinuousOn S (Metric.sphere 0 1)) (D : ℝ → Values n) :
    ∃ v : Values n, ‖v‖ = 1 ∧
      1 ≤ ‖(responseEquiv q k hq hk).symm.toContinuousLinearMap‖ *
        ‖D (S v) - fun i => answer k v (q i)‖ :=
  scalar_encoder_error hn (responseEquiv q k hq hk) S hS D


end SoftmaxMemoryObstructions

section SoftmaxSparseMemory
open Set Topology

private abbrev SsmVec (n : ℕ) := EuclideanSpace ℝ (Fin n)

/-- Consecutive ordinary moments of a vector on the public token indices. -/
def moments {n : ℕ} (m : ℕ) (x : Fin n → ℝ) (j : Fin m) : ℝ :=
  ∑ i, x i*(i.val:ℝ)^j.val

/-- Indices of the nonzero token values. -/
def tokenSupport {n : ℕ} (x : Fin n → ℝ) := Finset.univ.filter (fun i => x i ≠ 0)

/-- Two blocks of k consecutive moments identify every real k-sparse vector. -/
theorem moments_injective_on_sparse {n k : ℕ} (x y : Fin n → ℝ)
    (hx : (tokenSupport x).card ≤ k) (hy : (tokenSupport y).card ≤ k)
    (he : moments (2*k) x = moments (2*k) y) : x = y := by
  classical
  let A := tokenSupport x ∪ tokenSupport y
  have ha : A.card ≤ 2*k := (Finset.card_union_le _ _).trans (by omega)
  let e := (A.equivFinOfCardEq rfl).symm
  let nodes (j : Fin A.card) : ℝ := (e j).val.val
  let delta (j : Fin A.card) := x (e j) - y (e j)
  have hn : Function.Injective nodes := by
    intro i j h
    apply e.injective
    apply Subtype.ext
    apply Fin.ext
    dsimp [nodes] at h
    exact_mod_cast h
  have hoff (i : Fin n) (hi : i ∉ A) : x i = 0 ∧ y i = 0 := by
    simpa [A,tokenSupport] using hi
  have hz : delta = 0 := by
    apply Matrix.eq_zero_of_forall_pow_sum_mul_pow_eq_zero hn
    intro j
    let r : Fin (2*k) := ⟨j.val,j.isLt.trans_le ha⟩
    have hh := congrFun he r
    change ∑ i, x i*(i.val:ℝ)^j.val = ∑ i, y i*(i.val:ℝ)^j.val at hh
    let D (i : Fin n) := (x i-y i)*(i.val:ℝ)^j.val
    calc
      _ = ∑ u : ↥A, D u.val := e.sum_comp (fun u => D u.val)
      _ = ∑ i ∈ A, D i := Finset.sum_coe_sort A _
      _ = ∑ i, D i := Finset.sum_subset (Finset.subset_univ _) (fun i _ hi => by simp [D,(hoff i hi).1,(hoff i hi).2])
      _ = _ := by simp only [D,sub_mul,Finset.sum_sub_distrib,hh,sub_self]
  funext i
  by_cases hi : i ∈ A
  · obtain ⟨j,hj⟩ := e.surjective ⟨i,hi⟩
    have h := congrFun hz j
    change x (e j).val - y (e j).val = 0 at h
    simpa only [hj,sub_eq_zero] using h
  · exact (hoff i hi).1.trans (hoff i hi).2.symm

/-- Uniform error guarantee from 2k real measurements. -/
def sparseError (k : ℕ) := 1 / Real.sqrt ((k : ℝ)+1)

/-- Continuous coordinate shrinkage at a fixed nonnegative threshold. -/
def soft (t x : ℝ) := max 0 (x-t) - max 0 (-x-t)

private theorem ssm_soft_error {t : ℝ} (ht : 0 ≤ t) (x : ℝ) : |soft t x-x| ≤ t := by
  unfold soft
  simp only [max_def,abs_le]
  split_ifs <;> constructor <;> linarith

private theorem ssm_soft_large {t x : ℝ} (h : soft t x ≠ 0) : t < |x| := by
  by_contra! hh
  obtain ⟨h1,h2⟩ := abs_le.mp hh
  exact h (by simp [soft,max_eq_left (by linarith : x-t≤0),max_eq_left (by linarith : -x-t≤0)])

private def ssmShrink {n : ℕ} (k : ℕ) (v : SsmVec n) (i : Fin n) := soft (sparseError k) (v i)

private theorem ssm_continuous_shrink {n : ℕ} (k : ℕ) : Continuous (@ssmShrink n k) := by
  unfold ssmShrink soft
  fun_prop

private theorem ssm_shrink_sparse {n k : ℕ} (v : SsmVec n) (hv : ‖v‖ ≤ 1) : (tokenSupport (ssmShrink k v)).card ≤ k := by
  let A := tokenSupport (ssmShrink k v)
  let t := sparseError k
  have hk : 0 < (k:ℝ)+1 := by positivity
  have ht : 0 < t := one_div_pos.mpr (Real.sqrt_pos.mpr hk)
  have hs : ((k:ℝ)+1)*t^2 = 1 := by
    dsimp [t,sparseError]
    rw [div_pow,Real.sq_sqrt hk.le,one_pow]
    field_simp
  by_contra! h
  have hcard : k+1 ≤ A.card := h
  have hne := Finset.card_pos.mp (by omega : 0 < A.card)
  have hlt : (∑ _ ∈ A, t^2) < ∑ i ∈ A, (v i)^2 := by
    apply Finset.sum_lt_sum_of_nonempty hne
    intro i hi
    have hb : t < |v i| := ssm_soft_large (Finset.mem_filter.mp hi).2
    nlinarith [sq_abs (v i),sq_nonneg (|v i|-t)]
  have hub : (∑ i ∈ A, (v i)^2) ≤ 1 := by
    apply (Finset.sum_le_univ_sum_of_nonneg (s := A) (fun i => sq_nonneg (v i))).trans
    rw [← EuclideanSpace.real_norm_sq_eq]
    nlinarith [norm_nonneg v]
  have hc : (k:ℝ)+1 ≤ A.card := by exact_mod_cast hcard
  have hm := mul_le_mul_of_nonneg_right hc (sq_nonneg t)
  simp only [Finset.sum_const,nsmul_eq_mul] at hlt
  linarith

/-- A globally continuous encoder and a globally continuous token reconstruction
achieve the stated coordinate error on the Euclidean unit ball for every n. -/
theorem continuous_sparse_recovery (n k : ℕ) :
    ∃ (S : SsmVec n → (Fin (2*k) → ℝ)) (R : (Fin (2*k) → ℝ) → (Fin n → ℝ)),
      Continuous S ∧ Continuous R ∧ ∀ v, ‖v‖ ≤ 1 → ∀ i, |R (S v) i - v i| ≤ sparseError k := by
  let X := ssmShrink k '' Metric.closedBall (0 : SsmVec n) 1
  have hX : IsCompact X := (isCompact_closedBall _ _).image (ssm_continuous_shrink k)
  letI : CompactSpace ↥X := isCompact_iff_compactSpace.mp hX
  let M := @moments n (2*k)
  have hM : Continuous M := by unfold M moments; fun_prop
  let enc (x : ↥X) := M x.val
  have henc : Continuous enc := hM.comp continuous_subtype_val
  have hsp (x : ↥X) : (tokenSupport x.val).card ≤ k := by
    obtain ⟨v,hv,heq⟩ := x.property
    rw [← heq]
    apply ssm_shrink_sparse v
    simpa using hv
  have inj : Function.Injective enc := fun x y h => Subtype.ext
    (moments_injective_on_sparse x.val y.val (hsp x) (hsp y) h)
  obtain ⟨R,hR⟩ := (⟨Subtype.val,continuous_subtype_val⟩ : C(↥X,Fin n → ℝ)).exists_extension' (henc.isClosedEmbedding inj)
  refine ⟨M ∘ ssmShrink k,R,hM.comp (ssm_continuous_shrink k),R.continuous,fun v hv i => ?_⟩
  let x : ↥X := ⟨ssmShrink k v,⟨v,by simpa using hv,rfl⟩⟩
  have he := congrFun hR x
  change R (M (ssmShrink k v)) = ssmShrink k v at he
  change |R (M (ssmShrink k v)) i - v i| ≤ _
  rw [he]
  exact ssm_soft_error (by unfold sparseError; positivity) _

/-- A globally continuous decoder in both the real memory and the actual free
logits attains error 1/√(k+1) with 2k measurements, independently of token count. -/
theorem continuous_sparse_softmax (n k : ℕ) :
    ∃ (S : SsmVec n → (Fin (2*k) → ℝ)) (D : ((Fin (2*k) → ℝ) × (Fin n → ℝ)) → ℝ),
      Continuous S ∧ Continuous D ∧ ∀ v, ‖v‖ ≤ 1 → ∀ q,
        |D (S v,q) - ∑ i, rowSoftmax (fun (x : Fin n → ℝ) j => x j) q i*v i| ≤ sparseError k := by
  obtain ⟨S,R,hS,hR,herr⟩ := continuous_sparse_recovery n k
  by_cases hn : n=0
  · subst n
    exact ⟨S,0,hS,continuous_zero,by simp [sparseError]⟩
  letI : Nonempty (Fin n) := ⟨⟨0,Nat.pos_of_ne_zero hn⟩⟩
  let p (q : Fin n → ℝ) (i : Fin n) := rowSoftmax (fun (x : Fin n → ℝ) j => x j) q i
  have hp (q i) : 0 < p q i := rowSoftmax_pos _ q i
  have hs (q) : ∑ i, p q i = 1 := rowSoftmax_sum_one _ q
  let D (z : (Fin (2*k) → ℝ) × (Fin n → ℝ)) := ∑ i, p z.2 i * R z.1 i
  have hD : Continuous D := by
    unfold D p rowSoftmax
    have hden (z : (Fin (2*k) → ℝ) × (Fin n → ℝ)) : (∑ j, Real.exp (z.2 j)) ≠ 0 :=
      (Finset.sum_pos (fun j _ => Real.exp_pos _) Finset.univ_nonempty).ne'
    fun_prop (disch := exact hden)
  refine ⟨S,D,hS,hD,fun v hv q => ?_⟩
  change |(∑ i, p q i*R (S v) i) - ∑ i, p q i*v i| ≤ _
  rw [← Finset.sum_sub_distrib]
  calc
    _ ≤ ∑ i, |p q i*R (S v) i - p q i*v i| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i, p q i*sparseError k := Finset.sum_le_sum (fun i _ => by
      rw [← mul_sub,abs_mul,abs_of_pos (hp q i)]
      exact mul_le_mul_of_nonneg_left (herr v hv i) (hp q i).le)
    _ = _ := by rw [← Finset.sum_mul,hs,one_mul]

/-- For sufficiently many tokens the uniform continuous guarantee strictly
beats the optimum of every value-linear encoder with the same memory width. -/
theorem sparse_strict_linear_gap {n k : ℕ} (hk : 0 < k) (hn : 2*(k+1) < n) {ε : ℝ}
    (h : ε ∈ rowAchievable (freeRows n) (2*k)) : sparseError k < ε := by
  have hn' : 0 < (n:ℝ) := by exact_mod_cast (by omega : 0 < n)
  have hk' : 0 < (k:ℝ) := by exact_mod_cast hk
  have hkn : 2*((k:ℝ)+1) < n := by exact_mod_cast hn
  have hden : 0 < (k:ℝ)+1 := by linarith
  have hs : (sparseError k)^2 = 1/((k:ℝ)+1) := by
    rw [sparseError,div_pow,Real.sq_sqrt hden.le,one_pow]
  have hcomp : 1/((k:ℝ)+1) < 1-2*k/n := by
    rw [lt_sub_iff_add_lt,div_add_div _ _ hden.ne' hn'.ne',div_lt_one (mul_pos hden hn')]
    nlinarith [mul_pos hk' (sub_pos.mpr hkn)]
  have hrad : 0 ≤ 1-2*(k:ℝ)/n := (by positivity : (0:ℝ) ≤ 1/(k+1)).trans hcomp.le
  have hh := Real.sq_sqrt hrad
  have hr := freeRows_trace_floor (by omega : 0<n) h
  simp only [Nat.cast_mul,Nat.cast_ofNat] at hr
  have hlt : sparseError k < Real.sqrt (1-2*(k:ℝ)/n) := by
    nlinarith [Real.sqrt_nonneg (1-2*(k:ℝ)/n),show 0 ≤ sparseError k by unfold sparseError; positivity]
  exact hlt.trans_le hr


end SoftmaxSparseMemory

section ScalarSoftmaxQueryWidth
open Filter

/-- The normalized attention row for a public scalar key vector and a subsequent real query. -/
def scalarRow {n : ℕ} (k : Fin n → ℝ) (t : ℝ) : EuclideanSpace ℝ (Fin n) :=
  WithLp.toLp 2 (fun i => rowSoftmax (fun (q : ℝ) j => q * k j) t i)

private theorem vertex_coord {n : ℕ} (i j : Fin n) :
    vertex i j = if j = i then 1 else 0 := by simp [vertex, PiLp.single_apply, eq_comm]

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
  rw [vertex_coord]
  simpa only [u, div_one, Pi.div_def] using (hgi i).div hden one_ne_zero

/-- Sum of coordinate directions indexed by the possible modes. -/
def modeSumDirection {n : ℕ} (V : Finset (Fin n)) : EuclideanSpace ℝ (Fin n) :=
  ∑ j ∈ V, vertex j

private theorem mask_coord {n : ℕ} (V : Finset (Fin n)) (i : Fin n) :
    modeSumDirection V i = if i ∈ V then 1 else 0 := by
  simp [modeSumDirection, vertex_coord]

private theorem mask_inner {n : ℕ} (V : Finset (Fin n)) (v : EuclideanSpace ℝ (Fin n)) :
    inner ℝ (modeSumDirection V) v = ∑ j ∈ V, v j := by
  simp [modeSumDirection, sum_inner, vertex, EuclideanSpace.inner_single_left]

private theorem mask_energy {n : ℕ} (V : Finset (Fin n)) : ‖modeSumDirection V‖ ^ 2 = V.card := by
  rw [← real_inner_self_eq_norm_sq, mask_inner]
  simp [mask_coord]

/-- Projecting onto the uniform direction on the designated modal coordinates gives this bound
for every probability row with a maximizer among them. -/
theorem modal_row_bound {n : ℕ} (p : EuclideanSpace ℝ (Fin n)) (V : Finset (Fin n)) (hr : 2 ≤ V.card)
    (hp : ∀ i, 0 ≤ p i) (hs : ∑ i, p i = 1) {j : Fin n} (hj : j ∈ V) (hm : ∀ i, p i ≤ p j) :
    ‖p - ((∑ i ∈ V, p i) / V.card) • modeSumDirection V‖ ^ 2 ≤ 1 - 1 / V.card := by
  let P := ∑ i ∈ V, p i
  let r : ℝ := V.card
  have hr2 : 2 ≤ r := by dsimp [r]; exact_mod_cast hr
  have hr0 : 0 < r := by linarith
  have hP : p j ≤ P := Finset.single_le_sum (fun i _ => hp i) hj
  have haj : p j ≤ 1 := hs ▸ Finset.single_le_sum (fun i _ => hp i) (Finset.mem_univ j)
  have he : ‖p‖ ^ 2 ≤ p j := by
    rw [EuclideanSpace.real_norm_sq_eq]
    calc
      _ ≤ ∑ i, p i * p j := Finset.sum_le_sum (fun i _ => by
        rw [pow_two]; exact mul_le_mul_of_nonneg_left (hm i) (hp i))
      _ = _ := by rw [← Finset.sum_mul, hs, one_mul]
  have hP2 := pow_le_pow_left₀ (hp j) hP 2
  have hlast := mul_nonneg (sub_nonneg.mpr haj) (show 0 ≤ r - 1 - p j by linarith)
  have heq : ‖p - (P / r) • modeSumDirection V‖ ^ 2 = ‖p‖^2 - P^2 / r := by
    rw [norm_sub_sq_real, real_inner_smul_right, real_inner_comm (modeSumDirection V) p, mask_inner, norm_smul,
      mul_pow, Real.norm_eq_abs, sq_abs, mask_energy]
    change ‖p‖ ^ 2 - 2 * (P / r * P) + (P / r)^2 * r = _
    field_simp
    ring
  change ‖p - (P / r) • modeSumDirection V‖ ^ 2 ≤ 1 - 1/r
  rw [heq]
  field_simp
  nlinarith [mul_le_mul_of_nonneg_right he hr0.le]

/-- If each row has a maximizer in `V` and every coordinate vertex of `V` lies in the row
closure, the exact one-number error depends only on the number of such vertices. -/
theorem exposed_modes_isLeast {Q : Type*} {n : ℕ} (p : Q → EuclideanSpace ℝ (Fin n))
    (V : Finset (Fin n)) (hr : 2 ≤ V.card) (hp : ∀ q i, 0 ≤ p q i) (hs : ∀ q, ∑ i, p q i = 1)
    (hm : ∀ q, ∃ j ∈ V, ∀ i, p q i ≤ p q j)
    (hc : ∀ j ∈ V, vertex j ∈ closure (Set.range p)) :
    IsLeast (rowAchievable p 1) (Real.sqrt (1 - 1 / V.card)) := by
  have hr2 : (2 : ℝ) ≤ V.card := by exact_mod_cast hr
  have hr0 : (0 : ℝ) < V.card := by linarith
  have htarget : 0 ≤ 1 - 1 / (V.card : ℝ) := sub_nonneg.mpr ((div_le_one hr0).mpr (by linarith))
  constructor
  · refine ⟨LinearMap.pi (fun _ => innerₛₗ ℝ (modeSumDirection V)),
      fun z q => ((∑ i ∈ V, p q i) / V.card) * z 0, ?_⟩
    intro v hv q
    obtain ⟨j, hj, hmj⟩ := hm q
    let c : ℝ := (∑ i ∈ V, p q i) / V.card
    change |c * inner ℝ (modeSumDirection V) v - inner ℝ (p q) v| ≤ _
    rw [← real_inner_smul_left, abs_sub_comm, ← inner_sub_left]
    have hb := modal_row_bound (p q) V hr (hp q) (hs q) hj hmj
    have hn : ‖p q - c • modeSumDirection V‖ ≤ Real.sqrt (1 - 1 / V.card) := by
      apply le_of_sq_le_sq _ (Real.sqrt_nonneg _)
      rwa [Real.sq_sqrt htarget]
    exact (abs_real_inner_le_norm _ _).trans ((mul_le_mul_of_nonneg_left hv (norm_nonneg _)).trans
      (by simpa only [mul_one] using hn))
  · intro ε hε
    obtain ⟨W, hd, hW⟩ := (rowAchievable_iff_subspace _ _ _).mp hε
    have hclosed : IsClosed {v : EuclideanSpace ℝ (Fin n) | ‖v - W.starProjection v‖ ≤ ε} :=
      isClosed_le (continuous_id.sub W.starProjection.continuous).norm continuous_const
    have hclosure := closure_minimal (by
      rintro _ ⟨q, rfl⟩
      exact hW q : Set.range p ⊆ {v | ‖v - W.starProjection v‖ ≤ ε}) hclosed
    have hres (i) (hi : i ∈ V) : ‖Wᗮ.starProjection (vertex i)‖ ≤ ε := by
      have hb := hclosure (hc i hi)
      have hsplit : vertex i - W.starProjection (vertex i) = Wᗮ.starProjection (vertex i) :=
        sub_eq_of_eq_add' (W.starProjection_add_starProjection_orthogonal _).symm
      change ‖vertex i - W.starProjection (vertex i)‖ ≤ ε at hb
      rwa [hsplit] at hb
    obtain ⟨i, hi⟩ := Finset.card_pos.mp (show 0 < V.card by omega)
    have he := (norm_nonneg _).trans (hres i hi)
    have htotal : (∑ j ∈ V, ‖W.starProjection (vertex j)‖^2) ≤ 1 := by
      refine (Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ V) (fun j _ _ => sq_nonneg _)).trans ?_
      rw [vertex_projection_energy]
      exact_mod_cast hd
    have hpoint (j) (hj : j ∈ V) : 1 - ε^2 ≤ ‖W.starProjection (vertex j)‖^2 := by
      have hx := W.norm_sq_eq_add_norm_sq_starProjection (vertex j)
      have hu : ‖vertex j‖ = 1 := by simp [vertex]
      rw [hu] at hx
      have hy := pow_le_pow_left₀ (norm_nonneg _) (hres j hj) 2
      linarith
    have hh := (Finset.sum_le_sum hpoint).trans htotal
    simp only [Finset.sum_const, nsmul_eq_mul] at hh
    apply Real.sqrt_le_iff.mpr ⟨he, ?_⟩
    field_simp
    linarith

/-- The actual answer produced by a normalized scalar-key row. -/
theorem scalarRow_inner {n : ℕ} (k : Fin n → ℝ) (t : ℝ) (v : EuclideanSpace ℝ (Fin n)) :
    inner ℝ (scalarRow k t) v = answer k v.ofLp t := by
  simp [scalarRow, answer, PiLp.inner_apply, mul_comm]

private theorem min_vertex_mem {n : ℕ} (k : Fin n → ℝ) (a : Fin n) (ha : ∀ i, i ≠ a → k a < k i) :
    vertex a ∈ closure (Set.range (scalarRow k)) := by
  have hneg := scalarRow_tendsto_max (fun j => -k j) a (fun j hj => neg_lt_neg (ha j hj))
  apply mem_closure_of_tendsto hneg
  exact Eventually.of_forall (fun t => ⟨-t, by ext j; simp [scalarRow, rowSoftmax]⟩)

private theorem max_vertex_mem {n : ℕ} (k : Fin n → ℝ) (b : Fin n) (hb : ∀ i, i ≠ b → k i < k b) :
    vertex b ∈ closure (Set.range (scalarRow k)) :=
  mem_closure_of_tendsto (scalarRow_tendsto_max k b hb) (Eventually.of_forall Set.mem_range_self)

/-- With unique extreme scalar keys, one real linear measurement has sharp individual-query
error `1/√2` over all real queries; interior keys may coincide. -/
theorem scalar_keys_one_number {n : ℕ} (k : Fin n → ℝ) (a b : Fin n) (hab : a ≠ b)
    (ha : ∀ i, i ≠ a → k a < k i) (hb : ∀ i, i ≠ b → k i < k b) :
    IsLeast (rowAchievable (scalarRow k) 1) (1 / Real.sqrt 2) := by
  letI : Nonempty (Fin n) := ⟨a⟩
  let V : Finset (Fin n) := {a, b}
  have hcard : V.card = 2 := by simp [V, hab]
  have hp (t : ℝ) (i : Fin n) : 0 ≤ scalarRow k t i :=
    (rowSoftmax_pos (fun (q : ℝ) j => q * k j) t i).le
  have hs (t : ℝ) : ∑ i, scalarRow k t i = 1 :=
    rowSoftmax_sum_one (fun (q : ℝ) j => q * k j) t
  have hm (t : ℝ) : ∃ j ∈ V, ∀ i, scalarRow k t i ≤ scalarRow k t j := by
    rcases le_total 0 t with ht | ht
    · refine ⟨b, by simp [V], ?_⟩
      intro i
      have hkb : k i ≤ k b := by by_cases hi : i = b; simp [hi]; exact (hb i hi).le
      exact div_le_div_of_nonneg_right (Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_left hkb ht))
        (rowSoftmax_denom_pos (fun (q : ℝ) j => q * k j) t).le
    · refine ⟨a, by simp [V], ?_⟩
      intro i
      have hka : k a ≤ k i := by by_cases hi : i = a; simp [hi]; exact (ha i hi).le
      exact div_le_div_of_nonneg_right (Real.exp_le_exp.mpr (mul_le_mul_of_nonpos_left hka ht))
        (rowSoftmax_denom_pos (fun (q : ℝ) j => q * k j) t).le
  have hc (i : Fin n) (hi : i ∈ V) : vertex i ∈ closure (Set.range (scalarRow k)) := by
    rcases Finset.mem_insert.mp hi with h | h
    · subst i
      exact min_vertex_mem k a ha
    · have hi' : i = b := Finset.mem_singleton.mp h
      subst i
      exact max_vertex_mem k b hb
  have hout := exposed_modes_isLeast (scalarRow k) V (by omega) hp hs hm hc
  rw [hcard] at hout
  have hrad : 1 - 1 / (2 : ℝ) = (2 : ℝ)⁻¹ := by norm_num
  change IsLeast _ (Real.sqrt (1 - 1 / (2 : ℝ))) at hout
  rw [hrad, Real.sqrt_inv] at hout
  simpa only [one_div] using hout

private theorem circle_antipodes {n : ℕ} (a b : Fin n) (hab : a ≠ b)
    (S : EuclideanSpace ℝ (Fin n) → ℝ) (hS : ContinuousOn S (Metric.sphere 0 1)) :
    ∃ v : EuclideanSpace ℝ (Fin n), ‖v‖ = 1 ∧ S v = S (-v) ∧ v a ^ 2 + v b ^ 2 = 1 := by
  let u : ℝ → EuclideanSpace ℝ (Fin n) := fun t => Real.cos t • vertex a + Real.sin t • vertex b
  have hu : Continuous u := (Real.continuous_cos.smul continuous_const).add
    (Real.continuous_sin.smul continuous_const)
  have hunit (t : ℝ) : ‖u t‖ = 1 := by
    have horth : inner ℝ (Real.cos t • vertex a) (Real.sin t • vertex b) = 0 := by
      rw [real_inner_smul_left, real_inner_smul_right]
      simp [vertex, EuclideanSpace.inner_single_left, hab]
    have hsq := norm_add_sq_eq_norm_sq_add_norm_sq_real horth
    simp only [← sq] at hsq
    change ‖u t‖ ^ 2 = _ at hsq
    simp [vertex, norm_smul] at hsq
    exact hsq.resolve_right (by linarith [norm_nonneg (u t)])
  have hpos : Continuous (fun t => S (u t)) :=
    hS.comp_continuous hu (fun t => by simpa [Metric.mem_sphere] using hunit t)
  have hneg : Continuous (fun t => S (-u t)) :=
    hS.comp_continuous hu.neg (fun t => by simpa [Metric.mem_sphere] using hunit t)
  have flip : u Real.pi = -u 0 := by simp [u]
  obtain ⟨t, ht⟩ : ∃ t, S (u t) = S (-u t) := by
    rcases le_total (S (u 0)) (S (-u 0)) with h | h
    · exact intermediate_value_univ₂ (b := Real.pi) hpos hneg h (by simpa [flip] using h)
    · exact intermediate_value_univ₂ (a := Real.pi) hpos hneg (by simpa [flip] using h) h
  refine ⟨u t, hunit t, ht, ?_⟩
  simp [u, vertex_coord, hab, Ne.symm hab, add_comm]

/-- Two limiting coordinate rows already force a `1/√2` floor for every scalar encoder continuous
on the unit sphere. The decoder can be discontinuous in both the code and the subsequent query. -/
theorem continuous_two_vertex_floor {Q : Type*} {n : ℕ} (p : Q → EuclideanSpace ℝ (Fin n))
    (a b : Fin n) (hab : a ≠ b) (ha : vertex a ∈ closure (Set.range p))
    (hb : vertex b ∈ closure (Set.range p))
    (S : EuclideanSpace ℝ (Fin n) → ℝ) (D : ℝ → Q → ℝ) (hS : ContinuousOn S (Metric.sphere 0 1))
    {ε : ℝ} (h : ∀ v, ‖v‖ ≤ 1 → ∀ q, |D (S v) q - inner ℝ (p q) v| ≤ ε) :
    1 / Real.sqrt 2 ≤ ε := by
  obtain ⟨v, hv, heq, habv⟩ := circle_antipodes a b hab S hS
  have he (q : Q) : |inner ℝ (p q) v| ≤ ε := by
    have hpos := abs_le.mp (h v hv.le q)
    have hneg := abs_le.mp (h (-v) (by simpa using hv.le) q)
    rw [← heq, inner_neg_right] at hneg
    apply abs_le.mpr
    constructor <;> linarith [hpos.1, hpos.2, hneg.1, hneg.2]
  have hc : IsClosed {x : EuclideanSpace ℝ (Fin n) | |inner ℝ x v| ≤ ε} :=
    isClosed_le (continuous_id.inner continuous_const).abs continuous_const
  have href := closure_minimal (by
    rintro _ ⟨q, rfl⟩
    exact he q : Set.range p ⊆ {x | |inner ℝ x v| ≤ ε}) hc
  have hcoord (i : Fin n) (hi : vertex i ∈ closure (Set.range p)) : |v i| ≤ ε := by
    have hval := href hi
    change |inner ℝ (vertex i) v| ≤ ε at hval
    simpa [vertex, EuclideanSpace.inner_single_left] using hval
  have h₁ := pow_le_pow_left₀ (abs_nonneg _) (hcoord a ha) 2
  have h₂ := pow_le_pow_left₀ (abs_nonneg _) (hcoord b hb) 2
  rw [sq_abs] at h₁ h₂
  apply le_of_sq_le_sq _ ((abs_nonneg _).trans (hcoord a ha))
  rw [div_pow, Real.sq_sqrt (by norm_num), one_pow]
  linarith

/-- Even nonlinear one-number memories continuous only on the unit sphere have exactly the same
sharp error for all real scalar-key queries. -/
theorem scalar_keys_continuous_one_number {n : ℕ} (k : Fin n → ℝ) (a b : Fin n) (hab : a ≠ b)
    (ha : ∀ i, i ≠ a → k a < k i) (hb : ∀ i, i ≠ b → k i < k b) :
    IsLeast {ε : ℝ | ∃ (S : EuclideanSpace ℝ (Fin n) → ℝ) (D : ℝ → ℝ → ℝ),
      ContinuousOn S (Metric.sphere 0 1) ∧ ∀ v, ‖v‖ ≤ 1 → ∀ q,
      |D (S v) q - inner ℝ (scalarRow k q) v| ≤ ε} (1 / Real.sqrt 2) := by
  constructor
  · obtain ⟨S, D, h⟩ := (scalar_keys_one_number k a b hab ha hb).1
    refine ⟨fun v => S v 0, fun z => D (fun _ => z),
      ((continuous_apply 0).comp S.continuous_of_finiteDimensional).continuousOn, ?_⟩
    intro v hv q
    have heq : (fun _ : Fin 1 => S v 0) = S v := by ext j; fin_cases j; rfl
    change |D (fun _ : Fin 1 => S v 0) q - _| ≤ _
    rw [heq]
    exact h v hv q
  · rintro ε ⟨S, D, hS, h⟩
    exact continuous_two_vertex_floor (scalarRow k) a b hab (min_vertex_mem k a ha)
      (max_vertex_mem k b hb) S D hS h


end ScalarSoftmaxQueryWidth

section VectorSoftmaxHullWidth
open Filter Set

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]

/-- The row of a dot-product attention head for an arbitrary later vector query. -/
def vectorRow {n : ℕ} (k : Fin n → E) (q : E) : EuclideanSpace ℝ (Fin n) :=
  WithLp.toLp 2 (fun i => rowSoftmax (fun x j => inner ℝ x (k j)) q i)

omit [FiniteDimensional ℝ E] in
/-- Evaluation of the row is the scalar answer of dot-product softmax attention. -/
theorem vectorRow_answer {n : ℕ} (k : Fin n → E) (q : E) (v : EuclideanSpace ℝ (Fin n)) :
    inner ℝ (vectorRow k q) v =
      ∑ i, rowSoftmax (fun x j => inner ℝ x (k j)) q i * v i := by
  simp [PiLp.inner_apply, vectorRow, mul_comm]

/-- Convex hull of the public key locations. -/
abbrev keyHull {n : ℕ} (k : Fin n → E) := convexHull ℝ (range k)

omit [FiniteDimensional ℝ E] in
/-- Every vector query has a maximizing key at some vertex of the finite key hull. -/
theorem query_max_vertex {n : ℕ} (k : Fin n → E) (V : Finset E)
    (hV : (V : Set E) = (keyHull k).extremePoints ℝ) (hn : V.Nonempty) (q : E) :
    ∃ x ∈ V, ∀ i, inner ℝ q (k i) ≤ inner ℝ q x := by
  have hcompact := (finite_range k).isCompact_convexHull ℝ
  have heq := closure_convexHull_extremePoints hcompact (convex_convexHull ℝ (range k))
  rw [← hV, (V.finite_toSet.isClosed_convexHull ℝ).closure_eq] at heq
  obtain ⟨x, hx, hmax⟩ := V.exists_max_image (fun y => inner ℝ q y) hn
  refine ⟨x, hx, fun i => ?_⟩
  have hi : k i ∈ convexHull ℝ (V : Set E) := heq.symm ▸ subset_convexHull ℝ _ (mem_range_self i)
  exact convexHull_min (fun j hj => hmax j hj)
    (convex_halfSpace_le (innerₛₗ ℝ q).isLinear (inner ℝ q x)) hi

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
  obtain ⟨L, r, hlo, hhi⟩ := geometric_hahn_banach_closed_point (convex_convexHull ℝ other) hclosed hn
  letI := FiniteDimensional.complete ℝ E
  refine ⟨(InnerProductSpace.toDual ℝ E).symm L, fun i hi => ?_⟩
  simp only [InnerProductSpace.toDual_symm_apply]
  exact (hlo (k i) (subset_convexHull ℝ _ ⟨mem_range_self i, hi⟩)).trans hhi

omit [FiniteDimensional ℝ E] in
private theorem vertex_ray {n : ℕ} (k : Fin n → E) (q : E) (t : ℝ) :
    vectorRow k (t • q) = scalarRow (fun i => inner ℝ q (k i)) t := by
  ext i
  simp [vectorRow, scalarRow, rowSoftmax, real_inner_smul_left]

/-- For vertices represented by single key positions, the exact linear one-number width depends
only on their count. Nonvertex key locations may be repeated arbitrarily. -/
theorem key_hull_one_number {n : ℕ} (k : Fin n → E) (V : Finset (Fin n))
    (hV : ∀ i, i ∈ V ↔ k i ∈ (keyHull k).extremePoints ℝ)
    (hu : ∀ i ∈ V, ∀ j, k j = k i → j = i) (hr : 2 ≤ V.card) :
    IsLeast (rowAchievable (vectorRow k) 1) (Real.sqrt (1 - 1 / V.card)) := by
  classical
  have hn := Finset.card_pos.mp (show 0 < V.card by omega)
  letI : Nonempty (Fin n) := ⟨hn.choose⟩
  have him : (↑(V.image k) : Set E) = (keyHull k).extremePoints ℝ := by
    ext x
    constructor
    · rintro hx
      obtain ⟨i, hi, rfl⟩ := Finset.mem_image.mp hx
      exact (hV i).mp hi
    · intro hx
      obtain ⟨i, rfl⟩ := extremePoints_convexHull_subset hx
      exact Finset.mem_image.mpr ⟨i, (hV i).mpr hx, rfl⟩
  apply exposed_modes_isLeast _ _ hr
  · intro q i
    exact (rowSoftmax_pos (fun x j => inner ℝ x (k j)) q i).le
  · intro q
    exact rowSoftmax_sum_one (fun x j => inner ℝ x (k j)) q
  · intro q
    obtain ⟨x, hx, hmax⟩ := query_max_vertex k (V.image k) him (hn.image _) q
    obtain ⟨j, hj, rfl⟩ := Finset.mem_image.mp hx
    exact ⟨j, hj, fun i => div_le_div_of_nonneg_right (Real.exp_le_exp.mpr (hmax i))
      (rowSoftmax_denom_pos (fun x j => inner ℝ x (k j)) q).le⟩
  · intro j hj
    obtain ⟨q, hq⟩ := vertex_exposing_query k (k j) ((hV j).mp hj)
    have htop := scalarRow_tendsto_max (fun i => inner ℝ q (k i)) j
      (fun i hi => hq i (fun he => hi (hu j hj i he)))
    apply mem_closure_of_tendsto htop
    exact Eventually.of_forall (fun t => ⟨t • q, vertex_ray k q t⟩)

/-- All value positions carrying the same public key location. -/
def keyFiber {n : ℕ} [DecidableEq E] (k : Fin n → E) (x : E) : Finset (Fin n) :=
  Finset.univ.filter (fun i => k i = x)

private theorem mode_coord {n : ℕ} (s : Finset (Fin n)) (i : Fin n) :
    modeSumDirection s i = if i ∈ s then 1 else 0 := by
  simp [modeSumDirection, vertex]

private theorem mode_inner {n : ℕ} (s : Finset (Fin n)) (v : EuclideanSpace ℝ (Fin n)) :
    inner ℝ (modeSumDirection s) v = ∑ i ∈ s, v i := by
  simp [modeSumDirection, sum_inner, vertex, EuclideanSpace.inner_single_left]

private theorem mode_norm_sq {n : ℕ} (s : Finset (Fin n)) : ‖modeSumDirection s‖ ^ 2 = s.card := by
  rw [← real_inner_self_eq_norm_sq, mode_inner]
  simp [mode_coord]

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
  have hshift : rowSoftmax (fun (t : ℝ) i => t * z i) = rowSoftmax (fun (t : ℝ) i => t * (z i - zmax)) :=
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
private theorem fiber_disjoint {n : ℕ} [DecidableEq E] (k : Fin n → E) (V : Finset E) :
    (V : Set E).PairwiseDisjoint (keyFiber k) := by
  intro x _ y _ hxy
  apply Finset.disjoint_left.mpr
  intro i hi hj
  exact hxy ((Finset.mem_filter.mp hi).2.symm.trans (Finset.mem_filter.mp hj).2)

private theorem fiber_projection_energy {n : ℕ} (s : Finset (Fin n)) (hs : 0 < s.card)
    (W : Submodule ℝ (EuclideanSpace ℝ (Fin n))) :
    ‖W.starProjection ((s.card : ℝ)⁻¹ • modeSumDirection s)‖^2 ≤
      (s.card : ℝ)⁻¹ * ∑ i ∈ s, ‖W.starProjection (vertex i)‖^2 := by
  have hpos : (0 : ℝ) < s.card := by exact_mod_cast hs
  rw [map_smul, norm_smul, Real.norm_eq_abs, abs_of_nonneg (by positivity), mul_pow,
    modeSumDirection, map_sum]
  have hnorm := pow_le_pow_left₀ (norm_nonneg _) (norm_sum_le s (fun i => W.starProjection (vertex i))) 2
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq s (fun _ => (1 : ℝ)) (fun i => ‖W.starProjection (vertex i)‖)
  simp only [one_mul, one_pow, Finset.sum_const, nsmul_eq_mul, mul_one] at hcs
  calc
    _ ≤ (s.card : ℝ)⁻¹ ^ 2 * ((s.card : ℝ) * ∑ i ∈ s, ‖W.starProjection (vertex i)‖ ^ 2) :=
      mul_le_mul_of_nonneg_left (hnorm.trans hcs) (sq_nonneg _)
    _ = _ := by field_simp

/-- The sharp one-number error when each of the r extreme locations is repeated c times.
Interior locations may have any multiplicity and carry independent values. -/
theorem equal_vertex_multiplicity {n : ℕ} [DecidableEq E] (k : Fin n → E) (V : Finset E)
    (hV : (V : Set E) = (keyHull k).extremePoints ℝ) (hr : 2 ≤ V.card)
    (c : ℕ) (hc : 0 < c) (hf : ∀ x ∈ V, (keyFiber k x).card = c) :
    IsLeast (rowAchievable (vectorRow k) 1) (Real.sqrt ((1 - 1 / V.card) / c)) := by
  let r : ℝ := V.card
  let d : ℝ := c
  let U := V.biUnion (keyFiber k)
  have hd : 0 < d := by dsimp [d]; exact_mod_cast hc
  have hr2 : 2 ≤ r := by dsimp [r]; exact_mod_cast hr
  have hr0 : 0 < r := by linarith
  have hU : (U.card : ℝ) = r*d := by
    have hb : U.card = V.card * c := by
      rw [show U.card = ∑ x ∈ V, (keyFiber k x).card from Finset.card_biUnion (fiber_disjoint k V)]
      calc
        _ = ∑ _x ∈ V, c := Finset.sum_congr rfl hf
        _ = _ := by simp
    change (U.card : ℝ) = (V.card : ℝ) * c
    exact_mod_cast hb
  have hnonnull := Finset.card_pos.mp (show 0 < V.card by omega)
  obtain ⟨x₀, hx₀⟩ := hnonnull
  obtain ⟨i₀, hi₀⟩ := Finset.card_pos.mp (show 0 < (keyFiber k x₀).card by rwa [hf x₀ hx₀])
  letI : Nonempty (Fin n) := ⟨i₀⟩
  have htarget : 0 ≤ (1 - 1/r)/d :=
    div_nonneg (sub_nonneg.mpr ((div_le_one hr0).mpr (by linarith))) hd.le
  constructor
  · refine ⟨LinearMap.pi (fun _ => innerₛₗ ℝ (modeSumDirection U)),
      fun z q => ((∑ i ∈ U, vectorRow k q i) / (r*d)) * z 0, ?_⟩
    intro v hv q
    let p := vectorRow k q
    let P := ∑ i ∈ U, p i
    obtain ⟨x, hx, hmax⟩ := query_max_vertex k V hV ⟨x₀,hx₀⟩ q
    obtain ⟨j, hj⟩ := Finset.card_pos.mp (show 0 < (keyFiber k x).card by rwa [hf x hx])
    have hjx := (Finset.mem_filter.mp hj).2
    have hp (i : Fin n) : 0 ≤ p i := (rowSoftmax_pos (fun z j => inner ℝ z (k j)) q i).le
    have hs : ∑ i, p i = 1 := rowSoftmax_sum_one (fun z j => inner ℝ z (k j)) q
    have hpi (i : Fin n) : p i ≤ p j := by
      apply div_le_div_of_nonneg_right (Real.exp_le_exp.mpr ?_)
        (rowSoftmax_denom_pos (fun z j => inner ℝ z (k j)) q).le
      simpa [hjx] using hmax i
    have hen : ‖p‖ ^ 2 ≤ p j := by
      rw [EuclideanSpace.real_norm_sq_eq]
      calc
        _ ≤ ∑ i, p i * p j := Finset.sum_le_sum (fun i _ => by
          rw [sq]; exact mul_le_mul_of_nonneg_left (hpi i) (hp i))
        _ = _ := by rw [← Finset.sum_mul, hs, one_mul]
    have htot : P ≤ 1 := hs ▸ Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ U) (fun i _ _ => hp i)
    have hmass : d * p j ≤ P := by
      have hclass (i : Fin n) (hi : i ∈ keyFiber k x) : p i = p j := by
        change Real.exp (inner ℝ q (k i)) / _ = Real.exp (inner ℝ q (k j)) / _
        rw [(Finset.mem_filter.mp hi).2, hjx]
      calc
        _ = ∑ _i ∈ keyFiber k x, p j := by simp [hf _ hx, d]
        _ = ∑ i ∈ keyFiber k x, p i := Finset.sum_congr rfl (fun i hi => (hclass i hi).symm)
        _ ≤ _ := Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_biUnion_of_mem (keyFiber k) hx)
          (fun i _ _ => hp i)
    have hm2 := pow_le_pow_left₀ (mul_nonneg hd.le (hp j)) hmass 2
    have hs1 := hmass.trans htot
    have hprod := mul_nonneg (sub_nonneg.mpr hs1) (show 0 ≤ r - 1 - d * p j by linarith)
    have herr : ‖p - (P/(r*d)) • modeSumDirection U‖ ^ 2 ≤ (1 - 1/r)/d := by
      rw [norm_sub_sq_real, real_inner_smul_right, real_inner_comm (modeSumDirection U) p,
        mode_inner, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs, mode_norm_sq, hU]
      change ‖p‖ ^ 2 - 2 * (P/(r*d)*P) + (P/(r*d))^2*(r*d) ≤ _
      have heq : 2 * (P/(r*d)*P) - (P/(r*d))^2*(r*d) = P^2 / (r*d) := by field_simp; ring
      rw [show ‖p‖^2 - 2 * (P/(r*d)*P) + (P/(r*d))^2*(r*d) =
        ‖p‖^2 - P^2/(r*d) by linarith]
      field_simp
      nlinarith [mul_le_mul_of_nonneg_right hen (mul_nonneg hr0.le hd.le)]
    change |(P/(r*d)) * inner ℝ (modeSumDirection U) v - inner ℝ p v| ≤ _
    rw [← real_inner_smul_left, abs_sub_comm, ← inner_sub_left]
    have hn : ‖p - (P/(r*d)) • modeSumDirection U‖ ≤ Real.sqrt ((1-1/r)/d) :=
      le_of_sq_le_sq (by rwa [Real.sq_sqrt htarget]) (Real.sqrt_nonneg _)
    exact (abs_real_inner_le_norm _ _).trans ((mul_le_mul_of_nonneg_left hv (norm_nonneg _)).trans
      (by simpa only [mul_one] using hn))
  · intro ε hε
    obtain ⟨W, hdim, hW⟩ := (rowAchievable_iff_subspace _ _ _).mp hε
    let u (x : E) := d⁻¹ • modeSumDirection (keyFiber k x)
    have hclosed : IsClosed {v : EuclideanSpace ℝ (Fin n) | ‖v - W.starProjection v‖ ≤ ε} :=
      isClosed_le (continuous_id.sub W.starProjection.continuous).norm continuous_const
    have hh := closure_minimal (by rintro _ ⟨q,rfl⟩; exact hW q :
      range (vectorRow k) ⊆ {v | ‖v - W.starProjection v‖ ≤ ε}) hclosed
    have hres (x) (hx : x ∈ V) : ‖Wᗮ.starProjection (u x)‖ ≤ ε := by
      have hxc : x ∈ (keyHull k).extremePoints ℝ := hV ▸ hx
      have hlim := vertex_fiber_limit k x hxc
      rw [hf x hx] at hlim
      have hb : ‖u x - W.starProjection (u x)‖ ≤ ε := hh hlim
      have hsplit := W.starProjection_add_starProjection_orthogonal (u x)
      rwa [sub_eq_of_eq_add' hsplit.symm] at hb
    have he := (norm_nonneg _).trans (hres x₀ hx₀)
    have hnorm (x) (hx : x ∈ V) : ‖u x‖ ^ 2 = d⁻¹ := by
      simp only [u, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hd), mul_pow,
        mode_norm_sq, hf x hx]
      change d⁻¹ ^ 2 * d = d⁻¹
      field_simp
    have hvis (x) (hx : x ∈ V) : d⁻¹ - ε^2 ≤ ‖W.starProjection (u x)‖^2 := by
      have hx₁ := W.norm_sq_eq_add_norm_sq_starProjection (u x)
      rw [hnorm x hx] at hx₁
      have hx₂ := pow_le_pow_left₀ (norm_nonneg _) (hres x hx) 2
      linarith
    have hbound : (∑ x ∈ V, ‖W.starProjection (u x)‖^2) ≤ d⁻¹ := by
      calc
        _ ≤ ∑ x ∈ V, d⁻¹ * ∑ i ∈ keyFiber k x, ‖W.starProjection (vertex i)‖^2 :=
          Finset.sum_le_sum (fun x hx => by
            have hfe := fiber_projection_energy (keyFiber k x) (by rwa [hf x hx] : 0 < _) W
            rw [hf x hx] at hfe
            exact hfe)
        _ = d⁻¹ * ∑ i ∈ U, ‖W.starProjection (vertex i)‖^2 := by
          rw [← Finset.mul_sum, Finset.sum_biUnion (fiber_disjoint k V)]
        _ ≤ d⁻¹ * ∑ i, ‖W.starProjection (vertex i)‖^2 :=
          mul_le_mul_of_nonneg_left (Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ U)
            (fun i _ _ => sq_nonneg _)) (inv_nonneg.mpr hd.le)
        _ ≤ d⁻¹ := by
          rw [vertex_projection_energy]
          simpa only [mul_one] using mul_le_mul_of_nonneg_left (show (Module.finrank ℝ W : ℝ) ≤ 1 by
            exact_mod_cast hdim) (inv_nonneg.mpr hd.le)
    have htot := (Finset.sum_le_sum hvis).trans hbound
    simp only [Finset.sum_const, nsmul_eq_mul] at htot
    change r * (d⁻¹ - ε^2) ≤ d⁻¹ at htot
    apply Real.sqrt_le_iff.mpr ⟨he, ?_⟩
    change (1 - 1/r) / d ≤ ε^2
    rw [inv_eq_one_div] at htot
    field_simp at htot ⊢
    linarith


end VectorSoftmaxHullWidth

/-! ## Part VI — Inverse-Temperature Readout Equivalence, Probe Complexity & Arithmetic Progressions -/

section TemperatureReadoutEquivalence
open Finset

variable {I J : Type*} [Fintype I] [Fintype J]

/-- Scalar value returned by an unmasked finite softmax head. -/
def readout (β : ℝ) (s v : I → ℝ) : ℝ := ∑ i, softmax β s i * v i

/-- All pairwise sums of logits, with repetitions removed. -/
def spectrum (s : I → ℝ) (t : J → ℝ) : Finset ℝ :=
  univ.image (fun p : I × J => s p.1 + t p.2)

/-- The signed value carried by one sum of logits after clearing the normalizers. -/
def imbalance (s v : I → ℝ) (t w : J → ℝ) (z : ℝ) : ℝ :=
  ∑ p ∈ univ.filter (fun p : I × J => s p.1 + t p.2 = z), (v p.1 - w p.2)

private theorem readout_ratio (β : ℝ) (s v : I → ℝ) :
    readout β s v = (∑ i, Real.exp (β * s i) * v i) / ∑ i, Real.exp (β * s i) := by
  unfold readout softmax
  rw [Finset.sum_div]
  exact sum_congr rfl fun _ _ => by ring

private theorem cross_product (β : ℝ) (s v : I → ℝ) (t w : J → ℝ) :
    (∑ p : I × J, (v p.1 - w p.2) * Real.exp (β * (s p.1 + t p.2))) =
    (∑ i, Real.exp (β * s i) * v i) * (∑ j, Real.exp (β * t j)) -
      (∑ i, Real.exp (β * s i)) * (∑ j, Real.exp (β * t j) * w j) := by
  rw [Fintype.sum_prod_type]
  simp_rw [Finset.sum_mul, Finset.mul_sum]
  rw [← sum_sub_distrib]
  apply sum_congr rfl
  intro i _
  rw [← sum_sub_distrib]
  exact sum_congr rfl fun j _ => by rw [mul_add, Real.exp_add]; ring

private theorem grouped (β : ℝ) (s v : I → ℝ) (t w : J → ℝ) :
    ∑ z ∈ spectrum s t, imbalance s v t w z * Real.exp (β * z) =
    ∑ p : I × J, (v p.1 - w p.2) * Real.exp (β * (s p.1 + t p.2)) := by
  classical
  let f (p : I × J) := s p.1 + t p.2
  rw [← sum_fiberwise_of_maps_to (s := (univ : Finset (I × J))) (t := spectrum s t)
    (g := f) (fun _ hp => mem_image_of_mem _ hp) (fun p => (v p.1 - w p.2) * Real.exp (β * f p))]
  apply sum_congr rfl
  intro z _
  unfold imbalance
  rw [sum_mul]
  exact sum_congr rfl fun p hp => by rw [show f p = z from (mem_filter.mp hp).2]

variable [Nonempty I] [Nonempty J]

/-- The denominators are positive, so a single readout comparison is a linear test of fiber masses. -/
theorem readout_eq_iff_sum (β : ℝ) (s v : I → ℝ) (t w : J → ℝ) :
    readout β s v = readout β t w ↔
      ∑ z ∈ spectrum s t, imbalance s v t w z * Real.exp (β * z) = 0 := by
  rw [grouped, cross_product, sub_eq_zero, readout_ratio, readout_ratio,
    div_eq_div_iff (softmax_denom_pos β s).ne' (softmax_denom_pos β t).ne']
  rw [mul_comm (∑ j, Real.exp (β * t j) * w j)]

private theorem eq_zero_of_grid (S : Finset ℝ) (c : ℝ → ℝ) (a h : ℝ) (hh : h ≠ 0)
    (hm : ∀ j : ℕ, j < S.card → ∑ z ∈ S, c z * Real.exp ((a + j * h) * z) = 0) :
    ∀ z ∈ S, c z = 0 := by
  classical
  let e := S.equivFin.symm
  let node (i : Fin S.card) := Real.exp (h * (e i : ℝ))
  let scale (i : Fin S.card) := Real.exp (a * (e i : ℝ))
  have hinj : Function.Injective node := by
    intro i j hij
    apply e.injective
    apply Subtype.ext
    exact mul_left_cancel₀ hh (Real.exp_injective hij)
  have hz := Matrix.eq_zero_of_forall_pow_sum_mul_pow_eq_zero (v := fun i => c (e i) * scale i)
    hinj (fun (j : Fin S.card) => by
      calc
        ∑ i, c (e i) * scale i * node i ^ j.val =
            ∑ i, c (e i) * Real.exp ((a + j.val * h) * (e i : ℝ)) := by
              apply sum_congr rfl
              intro i _
              rw [add_mul, Real.exp_add, mul_assoc (j.val : ℝ) h, Real.exp_nat_mul]
              dsimp [scale, node]
              ring
        _ = ∑ z : S, c z * Real.exp ((a + j.val * h) * z) :=
          e.sum_comp (fun z : S => c z * Real.exp ((a + j.val * h) * z))
        _ = ∑ z ∈ S, c z * Real.exp ((a + j.val * h) * z) :=
          Finset.sum_coe_sort S (fun z => c z * Real.exp ((a + j.val * h) * z))
        _ = 0 := hm j.val j.isLt)
  intro z hzS
  have hz' := congrFun hz (S.equivFin ⟨z, hzS⟩)
  have := (mul_eq_zero.mp hz').resolve_right (Real.exp_ne_zero _)
  simpa [e] using this

/-- Agreement on as many evenly spaced probes as there are distinct logit sums certifies the
whole temperature curve. The spacing can have either sign and must be nonzero. -/
theorem grid_iff_all (s v : I → ℝ) (t w : J → ℝ) (a h : ℝ) (hh : h ≠ 0) :
    (∀ j : ℕ, j < (spectrum s t).card →
      readout (a + j * h) s v = readout (a + j * h) t w) ↔
    ∀ β : ℝ, readout β s v = readout β t w := by
  refine ⟨fun H => ?_, fun H j _ => H _⟩
  have hz := eq_zero_of_grid (spectrum s t) (imbalance s v t w) a h hh
    (fun j hj => (readout_eq_iff_sum _ s v t w).mp (H j hj))
  intro β
  apply (readout_eq_iff_sum _ s v t w).mpr
  exact sum_eq_zero fun z hmem => by rw [hz z hmem, zero_mul]

/-- Complete algebraic obstruction, including repeated scores, different key sets and ties. -/
theorem all_iff_fibers (s v : I → ℝ) (t w : J → ℝ) :
    (∀ β : ℝ, readout β s v = readout β t w) ↔ ∀ z : ℝ, imbalance s v t w z = 0 := by
  constructor
  · intro hall z
    by_cases hmem : z ∈ spectrum s t
    · exact eq_zero_of_grid (spectrum s t) (imbalance s v t w) 0 1 one_ne_zero
        (fun j _ => (readout_eq_iff_sum _ s v t w).mp (hall _)) z hmem
    · unfold imbalance
      have he : univ.filter (fun p : I × J => s p.1 + t p.2 = z) = ∅ := by
        apply eq_empty_iff_forall_notMem.mpr
        intro p hp
        exact hmem (mem_image.mpr ⟨p, mem_univ _, (mem_filter.mp hp).2⟩)
      rw [he, sum_empty]
  · intro hz β
    apply (readout_eq_iff_sum _ s v t w).mpr
    simp [hz]


end TemperatureReadoutEquivalence

section TemperatureProbeComplexity
open Finset

variable {I J : Type*} [Fintype I] [Fintype J] [Nonempty I] [Nonempty J]

/-- Any distinct locations work once their number reaches the number of distinct pair sums.
Both heads can have repeated logits, unrelated values, and different numbers of keys. -/
theorem all_of_arbitrary_probes (s v : I → ℝ) (t w : J → ℝ) (P : Finset ℝ)
    (hcard : (spectrum s t).card ≤ P.card)
    (he : ∀ β ∈ P, readout β s v = readout β t w) :
    ∀ β, readout β s v = readout β t w := by
  classical
  let S := spectrum s t
  let e := S.equivFin.symm
  let k (j : Fin S.card) : ℝ := e j
  let c := imbalance s v t w
  obtain ⟨Q, hQP, hQ⟩ := Finset.exists_subset_card_eq hcard
  let q := Q.orderEmbOfFin hQ
  have hz (i : Fin S.card) : ∑ j, c (k j) * Real.exp (k j * q i) = 0 := by
    calc
      ∑ j, c (k j) * Real.exp (k j * q i) =
          ∑ j, c (k j) * Real.exp (q i * k j) := by simp_rw [mul_comm (q i)]
      _ = ∑ z : S, c z * Real.exp (q i * z) :=
        e.sum_comp (fun z : S => c z * Real.exp (q i * z))
      _ = ∑ z ∈ S, c z * Real.exp (q i * z) :=
        S.sum_coe_sort (fun z => c z * Real.exp (q i * z))
      _ = 0 := (readout_eq_iff_sum _ s v t w).mp (he _ (hQP (Q.orderEmbOfFin_mem hQ i)))
  have hc := exponential_coefficients_zero q k (fun j => c (k j))
    q.strictMono (Subtype.val_injective.comp e.injective) hz
  intro β
  apply (readout_eq_iff_sum _ s v t w).mpr
  apply sum_eq_zero
  intro z hmem
  have hc' : c z = 0 := by simpa [k, e] using hc (S.equivFin ⟨z, hmem⟩)
  exact mul_eq_zero_of_left hc' _


end TemperatureProbeComplexity

section MinimumTemperatureComparisons
open Finset

private theorem rank_le_of_ker {A B J : Type*} [Fintype A] [Fintype B] [Fintype J]
    (M : Matrix A J ℝ) (N : Matrix B J ℝ) (h : LinearMap.ker N.mulVecLin ≤ LinearMap.ker M.mulVecLin) :
    M.rank ≤ N.rank := by
  have hmono := Submodule.finrank_mono h
  have hm := M.mulVecLin.finrank_range_add_finrank_ker
  have hn := N.mulVecLin.finrank_range_add_finrank_ker
  unfold Matrix.rank
  omega

/-- A rank-sized selection of original measurement rows preserves the whole kernel. -/
private theorem row_selection {A J : Type*} [Fintype A] [Fintype J]
    (M : Matrix A J ℝ) :
    ∃ pick : Fin M.rank → A, Function.Injective pick ∧
      ∀ x, (∀ i, (M *ᵥ x) (pick i) = 0) → M *ᵥ x = 0 := by
  classical
  rw [M.rank_eq_finrank_span_row]
  obtain ⟨f, hf, hspan, hlin⟩ :=
    Submodule.exists_fun_fin_finrank_span_eq ℝ (Set.range M.row)
  choose pick hp using hf
  refine ⟨pick, fun i j hij => hlin.injective ((hp i).symm.trans ((congrArg M.row hij).trans (hp j))), ?_⟩
  intro x hx
  let ev : (J → ℝ) →ₗ[ℝ] ℝ := (dotProductBilin ℝ ℝ).flip x
  have hsub : Submodule.span ℝ (Set.range f) ≤ LinearMap.ker ev := by
    apply Submodule.span_le.mpr
    rintro _ ⟨i, rfl⟩
    rw [← hp i]
    exact hx i
  rw [hspan] at hsub
  funext i
  exact hsub (Submodule.subset_span (Set.mem_range_self i))

variable {I J : Type*} [Fintype I] [Fintype J]

/-- Each column counts how often a fixed key contributes to each pair-sum bin, with opposite
signs for the two heads. The rank depends only on the additive coincidences of the logits. -/
def incidence (s : I → ℝ) (t : J → ℝ) : Matrix (spectrum s t) (I ⊕ J) ℝ :=
  Matrix.of fun z => Sum.elim
    (fun i => ((univ.filter (fun j => s i + t j = z.val)).card : ℝ))
    (fun j => -((univ.filter (fun i => s i + t j = z.val)).card : ℝ))

private theorem weight_count {A : Type*} [Fintype A] (p : A → Prop) [DecidablePred p]
    (v : ℝ) : ((univ.filter p).card : ℝ) * v = ∑ i, if p i then v else 0 := by
  rw [← sum_filter]
  simp

theorem incidence_apply (s : I → ℝ) (t : J → ℝ) (x : I ⊕ J → ℝ) (z : spectrum s t) :
    (incidence s t *ᵥ x) z = imbalance s (fun i => x (.inl i)) t (fun j => x (.inr j)) z := by
  classical
  simp only [incidence, Matrix.mulVec, dotProduct, Fintype.sum_sum_type, Matrix.of_apply,
    Sum.elim_inl, Sum.elim_inr, neg_mul, sum_neg_distrib, ← sub_eq_add_neg, weight_count]
  unfold imbalance
  rw [sum_sub_distrib, sum_filter, sum_filter, Fintype.sum_prod_type, Fintype.sum_prod_type,
    Finset.sum_comm (s := (univ : Finset J)) (t := (univ : Finset I))]

private def probes {A : Type*} (s : I → ℝ) (t : J → ℝ) (q : A → ℝ) : Matrix A (I ⊕ J) ℝ :=
  Matrix.of fun a => Sum.elim (softmax (q a) s) (fun j => -softmax (q a) t j)

private theorem probe_apply {A : Type*} (s : I → ℝ) (t : J → ℝ) (q : A → ℝ)
    (x : I ⊕ J → ℝ) (a : A) :
    (probes s t q *ᵥ x) a = readout (q a) s (fun i => x (.inl i)) -
      readout (q a) t (fun j => x (.inr j)) := by
  simp [probes, Matrix.mulVec, dotProduct, Fintype.sum_sum_type, readout, sub_eq_add_neg]

variable [Nonempty I] [Nonempty J]

/-- The kernel consists precisely of paired value tables with identical response curves. -/
theorem incidence_zero_iff (s : I → ℝ) (t : J → ℝ) (x : I ⊕ J → ℝ) :
    incidence s t *ᵥ x = 0 ↔
      ∀ β, readout β s (fun i => x (.inl i)) = readout β t (fun j => x (.inr j)) := by
  constructor
  · intro h β
    apply (readout_eq_iff_sum ..).mpr
    apply sum_eq_zero
    intro z hz
    have hc := congrFun h ⟨z, hz⟩
    rw [incidence_apply] at hc
    exact mul_eq_zero_of_left hc _
  · intro hall
    funext z
    rw [incidence_apply]
    exact (all_iff_fibers ..).mp hall z

/-- A set of temperatures whose comparisons certify agreement for all possible values. -/
def Certifies (s : I → ℝ) (t : J → ℝ) (P : Finset ℝ) : Prop :=
  ∀ v w, (∀ β ∈ P, readout β s v = readout β t w) → ∀ β, readout β s v = readout β t w

private theorem rank_le_card_of_certifies (s : I → ℝ) (t : J → ℝ) (P : Finset ℝ)
    (hc : Certifies s t P) : (incidence s t).rank ≤ P.card := by
  let M := probes s t (fun p : P => (p : ℝ))
  have hker : LinearMap.ker M.mulVecLin ≤ LinearMap.ker (incidence s t).mulVecLin := by
    intro x hx
    apply (incidence_zero_iff s t x).mpr
    apply hc
    intro β hβ
    let p : P := ⟨β, hβ⟩
    have h := congrFun (show M *ᵥ x = 0 from hx) p
    exact sub_eq_zero.mp ((probe_apply s t (fun y : P => (y : ℝ)) x p).symm.trans h)
  exact (rank_le_of_ker (incidence s t) M hker).trans (by simpa using M.rank_le_card_height)

/-- The optimum is attained by selecting independent rows from the finite integer test grid.
Every valid roster, at arbitrary real temperatures, costs at least this rank. -/
theorem least_comparisons (s : I → ℝ) (t : J → ℝ) :
    IsLeast {r : ℕ | ∃ P : Finset ℝ, P.card = r ∧ Certifies s t P} (incidence s t).rank := by
  classical
  let N := (spectrum s t).card
  let q (j : Fin N) := (j.val : ℝ)
  let M := probes s t q
  have hker : LinearMap.ker M.mulVecLin = LinearMap.ker (incidence s t).mulVecLin := by
    ext x
    change (M *ᵥ x = 0) ↔ (incidence s t *ᵥ x = 0)
    rw [incidence_zero_iff, ← grid_iff_all _ _ _ _ 0 1 one_ne_zero]
    simp only [zero_add, mul_one]
    constructor
    · intro hx j hj
      exact sub_eq_zero.mp ((probe_apply s t q x ⟨j, hj⟩).symm.trans (congrFun hx ⟨j, hj⟩))
    · intro h
      funext j
      exact (probe_apply s t q x j).trans (sub_eq_zero.mpr (h j j.isLt))
  have hr : M.rank = (incidence s t).rank :=
    Nat.le_antisymm (rank_le_of_ker _ _ hker.ge) (rank_le_of_ker _ _ hker.le)
  obtain ⟨pick, hinj, hs⟩ := row_selection M
  let P := univ.image (fun j => q (pick j))
  have hi : Function.Injective q := by
    intro i j h
    change (i.val : ℝ) = (j.val : ℝ) at h
    apply Fin.ext
    exact_mod_cast h
  refine ⟨⟨P, ?_, ?_⟩, ?_⟩
  · change (univ.image (fun j => q (pick j))).card = _
    rw [card_image_of_injective _ (show Function.Injective (fun j => q (pick j)) from hi.comp hinj),
      card_univ, Fintype.card_fin, hr]
  · intro v w h
    let x := Sum.elim v w
    have hg : M *ᵥ x = 0 := hs x (fun j => by
      rw [probe_apply]
      exact sub_eq_zero.mpr (h _ (mem_image_of_mem _ (mem_univ j))))
    have hc : incidence s t *ᵥ x = 0 := hker.le (show x ∈ LinearMap.ker M.mulVecLin from hg)
    exact (incidence_zero_iff s t x).mp hc
  · rintro r ⟨P, rfl, hP⟩
    exact rank_le_card_of_certifies s t P hP


end MinimumTemperatureComparisons

section ArithmeticTemperaturePeriod
open Finset

def periodicValue {m : ℕ} [NeZero m] (v : Fin m → ℝ) (k : ℕ) : ℝ :=
  v ⟨k % m, Nat.mod_lt _ (NeZero.pos _)⟩

def numerator {m : ℕ} (v : Fin m → ℝ) (u : ℝ) : ℝ :=
  ∑ i, Real.exp (u * (i.val : ℝ)) * v i

def periodRead {m : ℕ} (v : Fin m → ℝ) (u : ℝ) : ℝ :=
  numerator v u / numerator (fun _ : Fin m => 1) u

private theorem head_eq_period {m : ℕ} [NeZero m] (v : Fin m → ℝ) (a h β : ℝ) :
    readout β (fun i : Fin m => a + (i.val : ℝ) * h) v = periodRead v (β * h) := by
  have hs : (fun i : Fin m => a + (i.val : ℝ) * h) = fun i => (i.val : ℝ) * h + a :=
    funext fun _ => add_comm _ _
  rw [hs]
  unfold readout
  simp_rw [softmax_shift_invariant]
  unfold softmax periodRead numerator
  simp_rw [show ∀ i : Fin m, β * ((i.val : ℝ) * h) = β * h * (i.val : ℝ) from fun i => by ring]
  simp only [mul_one, Finset.sum_div]
  exact sum_congr rfl fun i _ => by ring

private theorem tile_numerator {k m : ℕ} [NeZero m] (v : Fin m → ℝ) (u : ℝ) :
    numerator (fun i : Fin (k*m) => periodicValue v i.val) u =
      (∑ b : Fin k, Real.exp (u * ((m : ℝ) * (b.val : ℝ)))) * numerator v u := by
  unfold numerator
  rw [← Equiv.sum_comp (finProdFinEquiv : Fin k × Fin m ≃ Fin (k*m))
    (fun i => Real.exp (u * (i.val : ℝ)) * periodicValue v i.val), Fintype.sum_prod_type,
    Finset.sum_mul]
  apply sum_congr rfl
  intro b _
  rw [mul_sum]
  apply sum_congr rfl
  intro i _
  change Real.exp (u * ((i.val + m * b.val : ℕ) : ℝ)) * periodicValue v (i.val + m * b.val) = _
  have hi : periodicValue v (i.val + m * b.val) = v i := by
    unfold periodicValue
    congr 1
    apply Fin.ext
    exact (Nat.add_mul_mod_self_left _ _ _).trans (Nat.mod_eq_of_lt i.isLt)
  rw [hi, Nat.cast_add, Nat.cast_mul, mul_add, Real.exp_add]
  ring

private theorem tiled {m L : ℕ} [NeZero m] [NeZero L] (hm : m ∣ L) (v : Fin m → ℝ) (u : ℝ) :
    periodRead (fun i : Fin L => periodicValue v i.val) u = periodRead v u := by
  obtain ⟨k, hk⟩ := hm
  rw [Nat.mul_comm] at hk
  subst L
  have hk : k ≠ 0 := by intro h; exact NeZero.ne (k*m) (by rw [h, Nat.zero_mul])
  letI : NeZero k := ⟨hk⟩
  have hpos : 0 < ∑ b : Fin k, Real.exp (u * ((m : ℝ) * b.val)) :=
    sum_pos (fun _ _ => Real.exp_pos _) univ_nonempty
  unfold periodRead
  rw [tile_numerator]
  have hd := tile_numerator (k := k) (fun _ : Fin m => (1 : ℝ)) u
  simp only [periodicValue] at hd
  rw [hd, mul_div_mul_left _ _ hpos.ne']

private theorem same_grid {m : ℕ} [NeZero m] (v w : Fin m → ℝ) :
    (∀ u, periodRead v u = periodRead w u) ↔ v = w := by
  refine ⟨fun h => ?_, fun he _ => by rw [he]⟩
  let q (i : Fin m) := (i.val : ℝ)
  have hq : StrictMono q := by
    intro i j h
    change (i.val : ℝ) < (j.val : ℝ)
    exact_mod_cast (show i.val < j.val from h)
  have hz (i : Fin m) : ∑ j, (v j - w j) * Real.exp (q j * q i) = 0 := by
    have hd : numerator (fun _ : Fin m => 1) (q i) ≠ 0 := by
      simpa [numerator] using (softmax_denom_pos (q i) q).ne'
    have hnum := (div_left_inj' hd).mp (h (q i))
    calc
      _ = numerator v (q i) - numerator w (q i) := by
        unfold numerator
        rw [← sum_sub_distrib]
        exact sum_congr rfl fun j _ => by dsimp [q]; rw [mul_comm (j.val : ℝ) (i.val : ℝ)]; ring
      _ = 0 := sub_eq_zero.mpr hnum
  have hh := exponential_coefficients_zero q q (fun i => v i - w i)
    hq hq.injective hz
  exact funext fun i => sub_eq_zero.mp (hh i)

/-- A comparison of all temperatures is a finite comparison of residue classes. -/
theorem all_iff_common_period {m n : ℕ} [NeZero m] [NeZero n] (a b h : ℝ) (hh : h ≠ 0)
    (v : Fin m → ℝ) (w : Fin n → ℝ) :
    (∀ β, readout β (fun i : Fin m => a + (i.val : ℝ) * h) v =
      readout β (fun j : Fin n => b + (j.val : ℝ) * h) w) ↔
    ∀ (i : Fin m) (j : Fin n), i.val % (m.gcd n) = j.val % (m.gcd n) → v i = w j := by
  let L := m.lcm n
  letI : NeZero L := ⟨Nat.lcm_ne_zero (NeZero.ne _) (NeZero.ne _)⟩
  let V (k : Fin L) := periodicValue v k.val
  let W (k : Fin L) := periodicValue w k.val
  have he : (∀ β, readout β (fun i : Fin m => a + (i.val : ℝ) * h) v =
      readout β (fun j : Fin n => b + (j.val : ℝ) * h) w) ↔ V = W := by
    simp_rw [head_eq_period]
    rw [← same_grid V W]
    have hV (u : ℝ) : periodRead V u = periodRead v u := tiled (Nat.dvd_lcm_left _ _) _ _
    have hW (u : ℝ) : periodRead W u = periodRead w u := tiled (Nat.dvd_lcm_right _ _) _ _
    simp_rw [hV, hW]
    exact ⟨fun H u => by simpa [hh] using H (u / h), fun H β => H _⟩
  rw [he]
  constructor
  · intro hVW i j hij
    let k := Nat.chineseRemainder' (show i.val ≡ j.val [MOD m.gcd n] from hij)
    let p : Fin L := ⟨k.val, Nat.chineseRemainder'_lt_lcm hij (NeZero.ne _) (NeZero.ne _)⟩
    have hi : k.val % m = i.val := Eq.trans k.property.1 (Nat.mod_eq_of_lt i.isLt)
    have hj : k.val % n = j.val := Eq.trans k.property.2 (Nat.mod_eq_of_lt j.isLt)
    simpa [V, W, p, periodicValue, hi, hj] using congrFun hVW p
  · intro hc
    funext p
    apply hc
    exact (Nat.mod_mod_of_dvd p.val (Nat.gcd_dvd_left m n)).trans
      (Nat.mod_mod_of_dvd p.val (Nat.gcd_dvd_right m n)).symm


end ArithmeticTemperaturePeriod

section ArithmeticTemperatureCost

theorem rank_arithmetic {m n : ℕ} [NeZero m] [NeZero n] (a b h : ℝ) (hh : h ≠ 0) :
    (incidence (fun i : Fin m => a + (i.val : ℝ) * h)
      (fun j : Fin n => b + (j.val : ℝ) * h)).rank = m+n-m.gcd n := by
  classical
  let d := m.gcd n
  have hd : 0 < d := Nat.gcd_pos_of_pos_left n (NeZero.pos m)
  have hm : d ≤ m := Nat.le_of_dvd (NeZero.pos _) (Nat.gcd_dvd_left _ _)
  have hn : d ≤ n := Nat.le_of_dvd (NeZero.pos _) (Nat.gcd_dvd_right _ _)
  let left (r : Fin d) : Fin m := ⟨r.val, lt_of_lt_of_le r.isLt hm⟩
  let right (r : Fin d) : Fin n := ⟨r.val, lt_of_lt_of_le r.isLt hn⟩
  let residue (k : ℕ) : Fin d := ⟨k % d, Nat.mod_lt _ hd⟩
  let lookup : Fin m ⊕ Fin n → Fin d := Sum.elim (fun i => residue i.val) (fun j => residue j.val)
  have hleft (r : Fin d) : lookup (.inl (left r)) = r := Fin.ext (Nat.mod_eq_of_lt r.isLt)
  have hright (r : Fin d) : lookup (.inr (right r)) = r := Fin.ext (Nat.mod_eq_of_lt r.isLt)
  let tile : (Fin d → ℝ) →ₗ[ℝ] (Fin m ⊕ Fin n → ℝ) :=
    LinearMap.pi (fun p => LinearMap.proj (lookup p))
  have htile (u : Fin d → ℝ) (p : Fin m ⊕ Fin n) : tile u p = u (lookup p) := rfl
  have hinj : Function.Injective tile := by
    intro u v he
    funext r
    simpa only [htile, hleft] using congrFun he (.inl (left r))
  let C := incidence (fun i : Fin m => a + (i.val : ℝ) * h) (fun j : Fin n => b + (j.val : ℝ) * h)
  have hker (x : Fin m ⊕ Fin n → ℝ) :
      x ∈ LinearMap.ker C.mulVecLin ↔ ∀ i j, lookup (.inl i) = lookup (.inr j) → x (.inl i) = x (.inr j) := by
    change C *ᵥ x = 0 ↔ _
    rw [incidence_zero_iff, all_iff_common_period a b h hh]
    simp [lookup, residue, d, Fin.ext_iff]
  have hrange : LinearMap.ker C.mulVecLin = LinearMap.range tile := by
    ext x
    constructor
    · intro hx
      have hpair := (hker x).mp hx
      refine ⟨fun r => x (.inl (left r)), ?_⟩
      funext p
      rw [htile]
      cases p with
      | inl i =>
        let r := lookup (.inl i)
        calc
          x (.inl (left r)) = x (.inr (right r)) := hpair _ _ ((hleft r).trans (hright r).symm)
          _ = x (.inl i) := (hpair _ _ (hright r).symm).symm
      | inr j => exact hpair _ _ (hleft _)
    · rintro ⟨u, rfl⟩
      exact (hker _).mpr (fun i j he => (htile u _).trans ((congrArg u he).trans (htile u _).symm))
  have hdim : Module.finrank ℝ (LinearMap.ker C.mulVecLin) = d := by
    rw [hrange, LinearMap.finrank_range_of_inj hinj]
    simp
  have ht := C.mulVecLin.finrank_range_add_finrank_ker
  rw [hdim, Module.finrank_fintype_fun_eq_card, Fintype.card_sum, Fintype.card_fin, Fintype.card_fin] at ht
  change Module.finrank ℝ (LinearMap.range C.mulVecLin) = m+n-d
  omega

theorem least_arithmetic_comparisons {m n : ℕ} [NeZero m] [NeZero n] (a b h : ℝ) (hh : h ≠ 0) :
    IsLeast {r : ℕ | ∃ P : Finset ℝ, P.card = r ∧
      Certifies (fun i : Fin m => a + (i.val : ℝ) * h) (fun j : Fin n => b + (j.val : ℝ) * h) P}
      (m+n-m.gcd n) := by
  rw [← rank_arithmetic a b h hh]
  exact least_comparisons _ _


end ArithmeticTemperatureCost

/-! ## Part VII — Multichannel Hankel Frontiers & Near-Unit Relative Memory -/

section MultichannelHankel
open Matrix Finset

variable {ι : Type*} [Fintype ι] [DecidableEq ι] {d n : ℕ}

abbrev ChannelState (n : ℕ) := Fin n → ℝ

/-- Kronecker lifting preserves the inverse row budget, even for mixed channel errors. -/
theorem det_ne_of_channel_block_rows (H R : Matrix ι ι ℝ)
    (A : Matrix (ι × Fin d) (ι × Fin d) ℝ) (hR : R*H=1) (r e : ℝ)
    (hr : ∀ i, ∑ j, |R i j| ≤ r)
    (he : ∀ i (u : Fin d), ∑ j, ∑ v, |(if u=v then H i j else 0)-A (i,u) (j,v)| ≤ e)
    (hs : r*e<1) : A.det ≠ 0 := by
  let I : Matrix (Fin d) (Fin d) ℝ := 1
  have entry (B : Matrix ι ι ℝ) (i j : ι) (u v : Fin d) :
      (B ⊗ₖ I) (i,u) (j,v) = if u=v then B i j else 0 := by
    simp [Matrix.kroneckerMap_apply,I,Matrix.one_apply,mul_ite]
  have inv : (R ⊗ₖ I)*(H ⊗ₖ I)=1 := by
    rw [← Matrix.mul_kronecker_mul,hR]
    simp only [I,Matrix.one_mul,Matrix.one_kronecker_one]
  apply det_ne_of_row_budgets _ _ _ inv r e _ _ hs
  · rintro ⟨i,u⟩
    rw [Fintype.sum_prod_type]; simpa only [entry,apply_ite abs,abs_zero,Finset.sum_ite_eq,mem_univ,if_true] using hr i
  · rintro ⟨i,u⟩
    simpa only [Fintype.sum_prod_type,entry] using he i u

/-- Nonzero sampled determinant forces the cardinality of the time/channel
index into the single shared state. Both diagonal scalings may vary by time. -/
theorem width_of_scaled_sample {a : ι → ℕ} {l w : ι → ℝ}
    (x : Fin d → ChannelState n) (T : ChannelState n →ₗ[ℝ] ChannelState n) (o : Fin d → ChannelState n →ₗ[ℝ] ℝ)
    (Z : Matrix (ι × Fin d) (ι × Fin d) ℝ)
    (hz : ∀ i u j v, Z (i,u) (j,v) = (l i*w j)*o u ((T^(a j+(a i-1))) (x v)))
    (detZ : Z.det ≠ 0) : Fintype.card ι*d ≤ n := by
  let reach (j : ι × Fin d) := (w j.1) • (T^(a j.1)) (x j.2)
  let obs : ChannelState n →ₗ[ℝ] (ι × Fin d → ℝ) := LinearMap.pi fun p =>
    (l p.1) • ((o p.2).comp (T^(a p.1-1)))
  have obscol (j : ι × Fin d) : obs (reach j) = Z.col j := by
    funext i
    obtain ⟨s,u⟩ := i
    obtain ⟨t,v⟩ := j
    rw [Matrix.col_apply,hz,Nat.add_comm,pow_add,Module.End.mul_apply]
    simp [obs,reach,smul_eq_mul]
    ring
  have linear : LinearIndependent ℝ reach := by
    apply LinearIndependent.of_comp obs
    simpa only [Function.comp_def,obscol] using Matrix.linearIndependent_cols_of_det_ne_zero detZ
  simpa [ChannelState] using linear.fintype_card_le_finrank

/-- The sum across all input errors for one output and time. -/
def rowError (x : Fin d → ChannelState n) (T : ChannelState n →ₗ[ℝ] ChannelState n)
    (o : Fin d → ChannelState n →ₗ[ℝ] ℝ) (k : ℕ) (u : Fin d) : ℝ :=
  ∑ v, |(if u=v then 1/((k:ℝ)+1) else 0)-o u ((T^k) (x v))|

/-- A common time normalization converts the per-time induced error into
a row-sum perturbation of the sampled block. -/
theorem width_of_normalized_sample (a : ι → ℕ) (ha : ∀ i,0<a i) (l w : ι → ℝ)
    (hl : ∀ i,0≤l i) (hw : ∀ j,0≤w j) (H : ℕ) (δ : ℝ)
    (x : Fin d → ChannelState n) (T : ChannelState n →ₗ[ℝ] ChannelState n) (o : Fin d → ChannelState n →ₗ[ℝ] ℝ)
    (hwin : ∀ i j,a j+(a i-1)≤H) (fit : ∀ k ≤ H,∀ u,rowError x T o k u ≤ δ/((k:ℝ)+1))
    (cert : ∀ Z : Matrix (ι × Fin d) (ι × Fin d) ℝ,
      (∀ i (u : Fin d) j, (∑ v, |(if u=v then l i*w j/((a i:ℝ)+a j) else 0)-Z (i,u) (j,v)|)
        ≤ δ*(l i*w j/((a i:ℝ)+a j))) → Z.det ≠ 0) : Fintype.card ι*d ≤ n := by
  let Z : Matrix (ι × Fin d) (ι × Fin d) ℝ := Matrix.of fun i j =>
    (l i.1*w j.1)*o i.2 ((T^(a j.1+(a i.1-1))) (x j.2))
  apply width_of_scaled_sample x T o Z (fun _ _ _ _ => rfl) (cert Z ?_)
  intro i u j
  let k := a j+(a i-1)
  have time : (k:ℝ)+1 = (a i:ℝ)+a j := by
    simp only [k,Nat.cast_add,Nat.cast_sub (show 1 ≤ a i from ha i),Nat.cast_one]
    ring
  have c0 := mul_nonneg (hl i) (hw j)
  have entry (v : Fin d) : (if u=v then l i*w j/((a i:ℝ)+a j) else 0)-Z (i,u) (j,v) =
      (l i*w j)*((if u=v then 1/((k:ℝ)+1) else 0)-o u ((T^k) (x v))) := by
    rw [time]
    dsimp only [Z,Matrix.of_apply,k]
    split <;> ring
  calc
    _ = (l i*w j)*rowError x T o k u := by
      simp only [entry,abs_mul,abs_of_nonneg c0,rowError,Finset.mul_sum]
    _ ≤ (l i*w j)*(δ/((k:ℝ)+1)) := mul_le_mul_of_nonneg_left (fit k (hwin i j) u) c0
    _ = _ := by rw [time]; ring


end MultichannelHankel

section MultichannelMemory
open Matrix Finset

/-- Below d*q*L states a mixed response exceeds the per-time relative
induced infinity norm at an observed integer time. -/
theorem rectangular_channel_obstruction (d q L n : ℕ) (hq : 0<q) (hn : n<d*(q*L))
    (x : Fin d → ChannelState n) (T : ChannelState n →ₗ[ℝ] ChannelState n) (o : Fin d → ChannelState n →ₗ[ℝ] ℝ) :
    ∃ k ≤ 4*q*4^L, ∃ u, ((2:ℝ)^(48*q))⁻¹/((k:ℝ)+1) < rowError x T o k u := by
  by_contra! fit
  let a : Fin L × Fin q → ℕ := node q
  let ar (i : Fin L × Fin q) := (a i:ℝ)
  let G : Matrix (Fin L × Fin q) (Fin L × Fin q) ℝ :=
    Matrix.of fun i j => (q:ℝ)*scale i*scale j/(ar i+ar j)
  let P := (2:ℝ)^(18*q)
  let δ := ((2:ℝ)^(48*q))⁻¹
  have hδ : 0 ≤ δ := by dsimp [δ]; positivity
  have hpos : (0:ℝ)<q := Nat.cast_pos.mpr hq
  have ap (i) : 0<a i := node_pos q hq i
  have sp (i : Fin L × Fin q) : 0<scale i := by dsimp [scale]; positivity
  have width := width_of_normalized_sample a ap (fun i => (q:ℝ)*scale i) scale
    (fun i => (mul_pos hpos (sp i)).le) (fun i => (sp i).le) _ δ x T o (fun i j => ?_) fit ?_
  · exact hn.not_ge (by simpa [Nat.mul_comm,Nat.mul_left_comm,Nat.mul_assoc] using width)
  · have hi := node_le q hq i
    have hj := node_le q hq j
    change a i ≤ 4^L*(2*q) at hi
    change a j ≤ 4^L*(2*q) at hj
    have : 4*q*4^L=4^L*(2*q)+4^L*(2*q) := by ring
    omega
  · intro Z he
    have ht (i) : 0<ar i := Nat.cast_pos.mpr (ap i)
    have hi : Function.Injective ar := fun _ _ h => node_injective q hq (Nat.cast_inj.mp h)
    obtain ⟨R,inv,hr⟩ := scaled_inverse_row_certificate ar scale ht sp hi q P (3*q) hpos
      (fun i => (node_bounds i).2) (fun i => node_ratio_product_le q hq i) (normalized_row_sum q L hq)
    apply det_ne_of_channel_block_rows G R Z inv _ _ hr _ (relative_precision_budget q hq)
    intro i u
    calc
      _ ≤ ∑ j, δ*G i j := sum_le_sum fun j _ => he i u j
      _ = δ*(∑ j,G i j) := (Finset.mul_sum ..).symm
      _ ≤ δ*(3*q) := mul_le_mul_of_nonneg_left (normalized_row_sum q L hq i) hδ

/-- At the first sample, operator error strictly below one already requires d states. -/
theorem width_at_zero {d n : ℕ} (x : Fin d → ChannelState n) (T : ChannelState n →ₗ[ℝ] ChannelState n)
    (o : Fin d → ChannelState n →ₗ[ℝ] ℝ) (δ : ℝ) (hδ : δ<1)
    (fit : ∀ u,rowError x T o 0 u ≤ δ) : d≤n := by
  let Y : Matrix (Fin d) (Fin d) ℝ := Matrix.of fun u v => o u (x v)
  have det := det_ne_of_row_budgets (1:Matrix (Fin d) (Fin d) ℝ) 1 Y (by simp) 1 δ
    (fun i => by simp [Matrix.one_apply,apply_ite abs]) (fun i => by
      simpa [rowError,Y,Matrix.one_apply] using fit i) (by simpa using hδ)
  let obs : ChannelState n →ₗ[ℝ] (Fin d → ℝ) := LinearMap.pi o
  have hi : LinearIndependent ℝ x := by
    apply LinearIndependent.of_comp obs
    exact Matrix.linearIndependent_cols_of_det_ne_zero det
  simpa [ChannelState] using hi.fintype_card_le_finrank

private theorem diagonal_center {ι : Type*} [Fintype ι] [DecidableEq ι] {d : ℕ}
    (G : ι → ι → ℝ) (gp : ∀ i j,0≤G i j) (gd : ∀ i,G i i=1/2)
    (S δ : ℝ) (hδ : 0≤δ) (off : ∀ i, ∑ j ∈ univ.erase i,G i j ≤ S)
    (budget : 2*(S+δ*(1/2+S))<1)
    (Z : Matrix (ι × Fin d) (ι × Fin d) ℝ)
    (fit : ∀ i (u : Fin d) j, (∑ v, |(if u=v then G i j else 0)-Z (i,u) (j,v)|) ≤ δ*G i j) :
    Z.det ≠ 0 := by
  let H : Matrix ι ι ℝ := Matrix.diagonal fun _ => 1/2
  let R : Matrix ι ι ℝ := Matrix.diagonal fun _ => 2
  have inv : R*H=1 := by simp [R,H,Matrix.diagonal_mul_diagonal]
  have hr (i : ι) : (∑ j, |R i j|) ≤ 2 := by
    simp [R,Matrix.diagonal_apply,apply_ite abs]
  apply det_ne_of_channel_block_rows H R Z inv 2 _ hr _ budget
  intro i u
  have hdiff (j : ι) : (∑ v : Fin d, |(if u=v then H i j else 0)-(if u=v then G i j else 0)|) =
      (if j=i then 0 else G i j) := by
    have entry (v : Fin d) : |(if u=v then H i j else 0)-(if u=v then G i j else 0)| =
        if u=v then |H i j-G i j| else 0 := by split <;> simp_all
    simp only [entry,Finset.sum_ite_eq,mem_univ,if_true]
    by_cases h : j=i
    · subst j; simp [H,gd]
    · simp [h,H,Ne.symm h,abs_of_nonneg (gp i j)]
  have row (j : ι) : (∑ v, |(if u=v then H i j else 0)- Z (i,u) (j,v)|) ≤
      (if j=i then 0 else G i j)+δ*G i j := calc
    _ ≤ ∑ v, (|(if u=v then H i j else 0)-(if u=v then G i j else 0)|+
        |(if u=v then G i j else 0)-Z (i,u) (j,v)|) :=
      sum_le_sum fun v _ => abs_sub_le _ _ _
    _ ≤ _ := by rw [sum_add_distrib,hdiff]; exact add_le_add (le_refl _) (fit i u j)
  have offeq : (∑ j, if j=i then 0 else G i j)=∑ j ∈ univ.erase i,G i j := by
    rw [← Finset.sum_erase_add _ _ (mem_univ i)]
    simp only [if_true,add_zero]
    exact sum_congr rfl fun j hj => if_neg (mem_erase.mp hj).1
  have entire : (∑ j,G i j) ≤ 1/2+S := by
    rw [← Finset.sum_erase_add _ _ (mem_univ i),gd]
    linarith [off i]
  calc
    _ ≤ _ := sum_le_sum fun j _ => row j
    _ ≤ _ := by
      rw [sum_add_distrib,offeq,← Finset.mul_sum]
      exact add_le_add (off i) (mul_le_mul_of_nonneg_left entire hδ)

/-- A geometric time grid gives a coarse-precision obstruction with an
arbitrary number of channels and a direct dependence on the tolerance. -/
theorem geometric_channel_width (d n m A : ℕ) (hA : 1<A) (δ : ℝ) (hδ : 0≤δ)
    (hgap : 4*(1+δ)<(1-δ)*((A:ℝ)-1)) (x : Fin d → ChannelState n) (T : ChannelState n →ₗ[ℝ] ChannelState n)
    (o : Fin d → ChannelState n →ₗ[ℝ] ℝ)
    (fit : ∀ k ≤ 2*A^(2*m)-1, ∀ u,rowError x T o k u ≤ δ/((k:ℝ)+1)) : (m+1)*d ≤ n := by
  let a (i : Fin (m+1)) := A^(2*i.val)
  let v (i : Fin (m+1)) := (A:ℝ)^i.val
  have hA' : 1 < (A:ℝ) := by exact_mod_cast hA
  have hA0 : 0 < (A:ℝ) := by linarith
  have ap (i) : 0<a i := pow_pos (by omega) _
  have vp (i) : 0≤v i := pow_nonneg hA0.le _
  have hmax (i : Fin (m+1)) : a i ≤ A^(2*m) :=
    Nat.pow_le_pow_right (by omega) (by have := i.isLt; omega)
  have win (i j) : a j+(a i-1)≤2*A^(2*m)-1 := by
    have := hmax i; have := hmax j; have := ap i; omega
  have width := width_of_normalized_sample a ap v v vp vp _ δ x T o win fit ?_
  · simpa using width
  · intro Z he
    let G (i j : Fin (m+1)) := v i*v j/((a i:ℝ)+a j)
    have gp (i j) : 0≤G i j := div_nonneg (mul_nonneg (vp _) (vp _)) (by positivity)
    have ac (i) : (a i:ℝ)=(A:ℝ)^(2*i.val) := by simp [a]
    have gd (i) : G i i=1/2 := by simp only [G,v,ac,pow_mul]; field_simp; ring
    have off (i) : (∑ j ∈ univ.erase i,G i j)≤2/((A:ℝ)-1) := by
      simpa only [G,v,ac] using geometric_offdiagonal_mass (A:ℝ) hA' i
    apply diagonal_center G gp gd _ δ hδ off _ Z he
    have hpositive : 0<(A:ℝ)-1 := by linarith
    have hgood : 4*(1+δ)/((A:ℝ)-1)<1-δ := (div_lt_iff₀ hpositive).mpr hgap
    calc
      2*(2/((A:ℝ)-1)+δ*(1/2+2/((A:ℝ)-1))) = δ+4*(1+δ)/((A:ℝ)-1) := by ring
      _ < 1 := by linarith

private theorem half_channel_log (d n H : ℕ) (x : Fin d → ChannelState n) (T : ChannelState n →ₗ[ℝ] ChannelState n)
    (o : Fin d → ChannelState n →ₗ[ℝ] ℝ) (fit : ∀ k≤H,∀ u,rowError x T o k u ≤ (1/2)/((k:ℝ)+1)) :
    d*(1+Nat.log 4 (H/16)) ≤ 6*n := by
  by_cases hd : d=0
  · simp [hd]
  have hd0 : 0<d := by omega
  have dn := width_at_zero x T o (1/2) (by norm_num) (fun u => by simpa using fit 0 (Nat.zero_le _) u)
  let m := n/d
  have hm : 0 < m := Nat.div_pos dn hd0
  have hmd : m*d ≤ n := Nat.div_mul_le_self _ _
  have bad : n<(m+1)*d := (Nat.div_lt_iff_lt_mul hd0).mp (by change m < m+1; omega)
  have hH : H<2*16^(2*m)-1 := by
    by_contra! h
    exact bad.not_ge (geometric_channel_width d n m 16 (by decide) (1/2) (by norm_num) (by norm_num)
      x T o (fun k hk => fit k (hk.trans h)))
  have hpow : H/16<4^(4*m+1) := calc
    _ ≤ H := Nat.div_le_self _ _
    _ < 2*16^(2*m) := by omega
    _ ≤ _ := by
      rw [show (16:ℕ)=4^2 by decide,← pow_mul,show 2*(2*m)=4*m by ring,pow_succ]
      omega
  have lg := Nat.log_lt_of_lt_pow' (by omega : 4*m+1 ≠ 0) hpow
  calc
    _ ≤ d*(6*m) := Nat.mul_le_mul_left _ (by omega)
    _ = 6*(m*d) := by ring
    _ ≤ _ := Nat.mul_le_mul_left _ hmd

/-- Joint horizon, positive dyadic relative accuracy and channel lower bound
for every real stationary linear realization. -/
theorem channel_joint_lower (b H d n : ℕ) (hb : 0<b) (x : Fin d → ChannelState n)
    (T : ChannelState n →ₗ[ℝ] ChannelState n) (o : Fin d → ChannelState n →ₗ[ℝ] ℝ)
    (fit : ∀ k ≤ H,∀ u,rowError x T o k u ≤ ((2:ℝ)^b)⁻¹/((k:ℝ)+1)) :
    d*relativeScale b H ≤ 6*n := by
  let q := min (b/48) (H/16)
  let D := 1+Nat.log 4 (H/(16*(q+1)))
  change d*((q+1)*D) ≤ 6*n
  have hqb : q ≤ b/48 := min_le_left _ _
  have hqH : q ≤ H/16 := min_le_right _ _
  by_cases hq : q=0
  · have hh : ((2:ℝ)^b)⁻¹ ≤ 1/2 := by
      have h2 : (2:ℝ) ≤ 2^b := by simpa using (pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (show 1 ≤ b by omega))
      simpa only [one_div] using inv_anti₀ (by norm_num : (0:ℝ)<2) h2
    have low := half_channel_log d n H x T o (fun k hk u =>
      (fit k hk u).trans (div_le_div_of_nonneg_right hh (by positivity)))
    simpa [D,hq] using low
  have qpos : 0 < q := by omega
  let L := 1+Nat.log 4 (H/(16*q))
  have hH : 16*q ≤ H := by omega
  have hd : 0 < H/(16*q) := Nat.div_pos hH (by positivity)
  have window : 4*q*4^L ≤ H := calc
    _ = (16*q)*4^(Nat.log 4 (H/(16*q))) := by dsimp [L]; rw [pow_add]; ring
    _ ≤ (16*q)*(H/(16*q)) := Nat.mul_le_mul_left _ (Nat.pow_log_le_self _ hd.ne')
    _ ≤ _ := by simpa [Nat.mul_comm] using Nat.div_mul_le_self H (16*q)
  have width : d*(q*L) ≤ n := by
    by_contra! hn
    obtain ⟨k,hk,u,he⟩ := rectangular_channel_obstruction d q L n qpos hn x T o
    have bits := inv_anti₀ (by positivity : 0<(2:ℝ)^(48*q))
      (pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (show 48*q ≤ b by omega))
    exact he.not_ge ((fit k (hk.trans window) u).trans (div_le_div_of_nonneg_right bits (by positivity)))
  have hquot : H/(16*(q+1)) ≤ H/(16*q) := Nat.div_le_div_left (by omega) (by positivity)
  have hDL : D ≤ L := Nat.add_le_add_left (Nat.log_mono_right hquot) _
  calc
    _ ≤ d*((2*q)*L) := Nat.mul_le_mul_left _ (Nat.mul_le_mul (by omega) hDL)
    _ = 2*(d*(q*L)) := by ring
    _ ≤ 2*n := Nat.mul_le_mul_left _ width
    _ ≤ _ := by omega

/-- The d independent copies of the scalar positive mixture use a common
diagonal update, with one copy of each stable rate for each channel. -/
theorem parallel_geometric_realization (d m : ℕ) (w r : Fin m → ℝ) :
    ∃ (x : Fin d → ChannelState (d*m)) (o : Fin d → ChannelState (d*m) →ₗ[ℝ] ℝ),
      let T : ChannelState (d*m) →ₗ[ℝ] ChannelState (d*m) :=
        LinearMap.pi fun i => r (finProdFinEquiv.symm i).2 • LinearMap.proj i
      ∀ k u v, o u ((T^k) (x v)) = if u=v then ∑ j,w j*r j^k else 0 := by
  let e : Fin d × Fin m ≃ Fin (d*m) := finProdFinEquiv
  let x (v : Fin d) (j : Fin (d*m)) : ℝ := if (e.symm j).1=v then 1 else 0
  let o (u : Fin d) : ChannelState (d*m) →ₗ[ℝ] ℝ := ∑ j : Fin m,w j • LinearMap.proj (e (u,j))
  let T : ChannelState (d*m) →ₗ[ℝ] ChannelState (d*m) := LinearMap.pi fun i => r (e.symm i).2 • LinearMap.proj i
  have hs (k : ℕ) (i : Fin (d*m)) (v) : (T^k) (x v) i=r (e.symm i).2^k*x v i := by
    induction k with
    | zero => simp
    | succ k ih =>
      rw [pow_succ' T,Module.End.mul_apply,pow_succ' (r (e.symm i).2)]
      change r (e.symm i).2*((T^k) (x v) i)=_
      rw [ih,mul_assoc]
  refine ⟨x,o,?_⟩
  change ∀ k u v, o u ((T^k) (x v))=_
  intro k u v
  simp only [o,LinearMap.sum_apply,LinearMap.smul_apply,LinearMap.proj_apply,smul_eq_mul,hs,x,Equiv.symm_apply_apply]
  by_cases h : u=v <;> simp [h]

/-- The per-time induced error is strictly attained at width O(d times the
scalar horizon-precision scale) by parallel strictly stable modes. -/
theorem channel_joint_upper (b H d : ℕ) :
    ∃ n ≤ 3000*(d*relativeScale b H), ∃ (x : Fin d → ChannelState n) (T : ChannelState n →ₗ[ℝ] ChannelState n)
      (o : Fin d → ChannelState n →ₗ[ℝ] ℝ), ∀ k ≤ H,∀ u,
      rowError x T o k u < ((2:ℝ)^b)⁻¹/((k:ℝ)+1) := by
  obtain ⟨m,hm,w,r,_,_,fit⟩ := positive_joint_relative_upper b H
  obtain ⟨x,o,ho⟩ := parallel_geometric_realization d m w r
  let T : ChannelState (d*m) →ₗ[ℝ] ChannelState (d*m) :=
    LinearMap.pi fun i => r (finProdFinEquiv.symm i).2 • LinearMap.proj i
  refine ⟨d*m,(Nat.mul_le_mul_left d hm).trans_eq (by ring),x,T,o,?_⟩
  intro k hk u
  have entry (v : Fin d) : |(if u=v then 1/((k:ℝ)+1) else 0)-o u ((T^k) (x v))| =
    if u=v then |1/((k:ℝ)+1)-∑ j,w j*r j^k| else 0 := by
    rw [show o u ((T^k) (x v)) = _ from ho k u v]
    split <;> simp_all
  simpa only [rowError,entry,Finset.sum_ite_eq,mem_univ,if_true] using fit k hk

/-- The same upper width satisfies the non-strict operator convention. -/
theorem channel_joint_upper_weak (b H d : ℕ) :
    ∃ n ≤ 3000*(d*relativeScale b H), ∃ (x : Fin d → ChannelState n) (T : ChannelState n →ₗ[ℝ] ChannelState n)
      (o : Fin d → ChannelState n →ₗ[ℝ] ℝ), ∀ k ≤ H,∀ u,
      rowError x T o k u ≤ ((2:ℝ)^b)⁻¹/((k:ℝ)+1) := by
  obtain ⟨n,h,x,T,o,fit⟩ := channel_joint_upper b H d
  exact ⟨n,h,x,T,o,fun k hk u => (fit k hk u).le⟩


end MultichannelMemory

section NearUnitRelativeMemory
open Finset

private def nurmRate (r : ℝ) (j : ℕ) := if j=0 then 1/4 else 1-r^j
private def nurmMass (r : ℝ) (j : ℕ) := (1-r)*r^j

private theorem nurmRateBounds {r : ℝ} (h0 : 0<r) (h1 : r<1) (j : ℕ) :
    0 < nurmRate r j ∧ nurmRate r j < 1 := by
  by_cases h : j=0
  · simp [nurmRate,h]
    norm_num
  · simp only [nurmRate,if_neg h]
    constructor
    · exact sub_pos.mpr (pow_lt_one₀ h0.le h1 h)
    · linarith [pow_pos h0 j]

/-- A stable positive left-rectangle rule includes the terminal nurmMass and moves
the initial zero nurmRate to one quarter. -/
theorem near_unit_strict_positive_rule (r η : ℝ) (hr : 0<r) (h1 : r<1) (he : 0<η) (hle : 2*η ≤ r)
    (L H : ℕ) (hL : 0<L) (hbudget : ((H:ℝ)+1)*r^L ≤ 1/2) :
    ∃ w d : Fin (L+1) → ℝ, (∀ i, 0<w i ∧ 0<d i ∧ d i<1) ∧ (∑ i,w i)=1 ∧
      ∀ k ≤ H, |1/((k:ℝ)+1)-∑ i,w i*d i^k| < (1-η)/((k:ℝ)+1) := by
  let w : Fin (L+1) → ℝ := Fin.lastCases (r^L) (fun i : Fin L => nurmMass r i.val)
  let d : Fin (L+1) → ℝ := Fin.lastCases (1-r^L) (fun i : Fin L => nurmRate r i.val)
  have wm : (∑ i,w i)=1 := by
    simp only [w,Fin.sum_univ_castSucc,Fin.lastCases_castSucc,Fin.lastCases_last]
    rw [Fin.sum_univ_eq_sum_range (nurmMass r)]
    exact geometric_masses_sum r L
  refine ⟨w,d,?_,wm,fun k hk => ?_⟩
  · refine Fin.lastCases ?_ (fun i => ?_)
    · simp only [w,d,Fin.lastCases_last]
      exact ⟨pow_pos hr _,sub_pos.mpr (pow_lt_one₀ hr.le h1 hL.ne'),by linarith [pow_pos hr L]⟩
    · simp only [w,d,Fin.lastCases_castSucc]
      exact ⟨mul_pos (by linarith) (pow_pos hr _),nurmRateBounds hr h1 i.val⟩
  by_cases hk0 : k=0
  · subst k
    simp [wm]
    linarith
  let M := (∑ j ∈ range L,nurmMass r j*(1-r^j)^k)+r^L*(1-r^L)^k
  have hb := left_geometric_moment_bracket r hr h1 L k
  change M ≤ 1/((k:ℝ)+1) ∧ r*(1/((k:ℝ)+1)-r^L) ≤ M at hb
  have add (j : ℕ) : nurmMass r j*(nurmRate r j)^k =
      nurmMass r j*(1-r^j)^k + (if j=0 then (1-r)*(1/4:ℝ)^k else 0) := by
    by_cases hj : j=0 <;> simp [nurmRate,nurmMass,hj,hk0]
  have hsum : ∑ i,w i*d i^k=M+(1-r)*(1/4:ℝ)^k := by
    simp only [w,d,Fin.sum_univ_castSucc,Fin.lastCases_castSucc,Fin.lastCases_last]
    rw [Fin.sum_univ_eq_sum_range (fun j => nurmMass r j*(nurmRate r j)^k)]
    simp only [add,sum_add_distrib,sum_ite_eq',mem_range, hL,if_true,M]
    ring
  have den : 0<(k:ℝ)+1 := by positivity
  have tail : r^L ≤ (1/2)/((k:ℝ)+1) := by
    apply (le_div_iff₀ den).mpr
    have hk' : (k:ℝ)+1 ≤ (H:ℝ)+1 := by exact_mod_cast Nat.succ_le_succ hk
    simpa [mul_comm] using (mul_le_mul_of_nonneg_right hk' (pow_nonneg hr.le L)).trans hbudget
  have half : (1/2:ℝ)^k ≤ 1/2 := by
    simpa using pow_le_pow_of_le_one (by norm_num : (0:ℝ)≤1/2) (by norm_num : (1/2:ℝ)≤1) (show 1≤k by omega)
  have add_bound : (1-r)*(1/4:ℝ)^k ≤ (1/2)/((k:ℝ)+1) := by
    apply (le_div_iff₀ den).mpr
    have hc : (k:ℝ)+1 ≤ (2:ℝ)^k := by exact_mod_cast Nat.lt_two_pow_self (n:=k)
    calc
      _ ≤ ((1/4:ℝ)^k)*(2:ℝ)^k := mul_le_mul
        (mul_le_of_le_one_left (by positivity) (by linarith)) hc den.le (by positivity)
      _ = (1/2:ℝ)^k := by rw [← mul_pow]; norm_num
      _ ≤ _ := half
  have low : η*(1/((k:ℝ)+1)) ≤ M := calc
    _ ≤ (r/2)*(1/((k:ℝ)+1)) := mul_le_mul_of_nonneg_right (by linarith) (by positivity)
    _ ≤ r*(1/((k:ℝ)+1)-r^L) := by
      have ht := mul_le_mul_of_nonneg_left tail hr.le
      simp only [div_eq_mul_inv] at ht ⊢
      linarith
    _ ≤ _ := hb.2
  have apos : 0 < (1-r)*(1/4:ℝ)^k := mul_pos (by linarith) (by positivity)
  have upper : (1/2:ℝ)/((k:ℝ)+1) < (1-η)/((k:ℝ)+1) :=
    div_lt_div_of_pos_right (by linarith) den
  rw [hsum]
  apply abs_lt.mpr
  constructor
  · linarith only [hb.1,add_bound,upper]
  · have hi : (1-η)/((k:ℝ)+1) = 1/((k:ℝ)+1)-η*(1/((k:ℝ)+1)) := by ring
    rw [hi]
    linarith

/-- The weak formulation follows from the strictly positive rule. -/
theorem near_unit_positive_rule (r η : ℝ) (hr : 0<r) (h1 : r<1) (he : 0<η) (hle : 2*η ≤ r)
    (L H : ℕ) (hL : 0<L) (hbudget : ((H:ℝ)+1)*r^L ≤ 1/2) :
    ∃ w d : Fin (L+1) → ℝ, (∀ i, 0<w i ∧ 0<d i ∧ d i<1) ∧ (∑ i,w i)=1 ∧
      ∀ k ≤ H, |1/((k:ℝ)+1)-∑ i,w i*d i^k| ≤ (1-η)/((k:ℝ)+1) := by
  obtain ⟨w,d,hp,hw,h⟩ := near_unit_strict_positive_rule r η hr h1 he hle L H hL hbudget
  exact ⟨w,d,hp,hw,fun k hk => (h k hk).le⟩

def slackScale (t h : ℕ) := 1+h/(t+1)

private theorem nurmTolBounds (t : ℕ) (ht : 0<t) (δ : ℝ)
    (hlo : ((2:ℝ)^(t+1))⁻¹ < 1-δ) (hhi : 1-δ ≤ ((2:ℝ)^t)⁻¹) :
    1/2 ≤ δ ∧ δ<1 := by
  have hp : (2:ℝ) ≤ 2^t := by simpa using (pow_le_pow_right₀ (by norm_num : (1:ℝ)≤2) (show 1≤t by omega))
  have hhalf := inv_anti₀ (by norm_num : (0:ℝ)<2) hp
  have hs : 0<((2:ℝ)^(t+1))⁻¹ := by positivity
  constructor <;> linarith

private theorem nurmWidthPos {δ : ℝ} (hu : δ<1) {H n : ℕ} (hf : FitsRelative δ H n) : 0<n := by
  by_contra! hz
  obtain rfl : n=0 := by omega
  obtain ⟨x,T,o,h⟩ := hf
  have hx : x=0 := Subsingleton.elim _ _
  have he := h 0 (Nat.zero_le _)
  rw [hx,pow_zero,Module.End.one_apply,map_zero] at he
  norm_num at he
  linarith

/-- Weak error below one still forces a number of states proportional to the
horizon exponent divided by the number of slack bits. -/
theorem slack_dyadic_lower (t h n : ℕ) (ht : 0<t) (δ : ℝ)
    (hlo : ((2:ℝ)^(t+1))⁻¹ < 1-δ) (hhi : 1-δ ≤ ((2:ℝ)^t)⁻¹) (hf : FitsRelative δ (2^h) n) :
    slackScale t h ≤ 7*n := by
  have hδ := nurmTolBounds t ht δ hlo hhi
  have hn := nurmWidthPos hδ.2 hf
  obtain ⟨x,T,o,hfit⟩ := hf
  let A := 2^(t+5)
  have hA : 1<A := Nat.one_lt_pow (by omega : t+5 ≠ 0) (by decide)
  have hcast : (A:ℝ)=16*(2:ℝ)^(t+1) := by
    dsimp [A]; push_cast
    rw [show t+5=4+(t+1) by omega,pow_add]
    norm_num
  have hprod : 1 < (1-δ)*(2:ℝ)^(t+1) := (div_lt_iff₀ (by positivity)).mp (by simpa only [one_div] using hlo)
  have gap : 4*(1+δ)<(1-δ)*((A:ℝ)-1) := by rw [hcast]; nlinarith only [hprod,hδ.1,hδ.2]
  obtain ⟨k,hk,he⟩ := geometric_horizon_obstruction n A hA δ (by linarith [hδ.1]) gap x T o
  have hp : (2:ℕ)^h < 2*A^(2*n) := by
    have : (2:ℕ)^h<k := by by_contra! hle; exact he.not_ge (hfit k hle)
    omega
  have eq : 2*A^(2*n)=2^(1+(t+5)*(2*n)) := by rw [pow_add (2:ℕ) 1 _,pow_mul (2:ℕ) (t+5) (2*n)]; rfl
  rw [eq] at hp
  have hh := (pow_lt_pow_iff_right₀ (by decide : 1<(2:ℕ))).mp hp
  have hd : h/(t+1) ≤ 6*n := by
    apply Nat.div_le_of_le_mul
    have hlim := Nat.mul_le_mul_right (2*n) (show t+5≤3*(t+1) by omega)
    nlinarith only [hlim,hh]
  dsimp [slackScale]
  omega

/-- Normalized positive, strictly stable mixtures at a real relative tolerance. -/
def PositiveFit (δ : ℝ) (H n : ℕ) : Prop :=
  ∃ w r : Fin n → ℝ, (∀ i, 0<w i ∧ 0<r i ∧ r i<1) ∧ (∑ i,w i)=1 ∧
    ∀ k ≤ H, |1/((k:ℝ)+1)-∑ i,w i*r i^k| < δ/((k:ℝ)+1)

/-- The two central slack bits can use half-relative accuracy. For finer slack,
the geometrically spaced lower rectangles need only four panels per scale unit. -/
theorem slack_dyadic_positive_upper (t h : ℕ) (ht : 0<t) (δ : ℝ)
    (hlo : ((2:ℝ)^(t+1))⁻¹ < 1-δ) (hhi : 1-δ ≤ ((2:ℝ)^t)⁻¹) :
    ∃ n ≤ 66*slackScale t h, PositiveFit δ (2^h) n := by
  have hδ := nurmTolBounds t ht δ hlo hhi
  by_cases ht1 : t=1
  · subst t
    obtain ⟨w,r,hp,hw,he⟩ := joint_relative_upper 1 h (2^h)
      (by have := Nat.zero_le (2^h); omega)
    refine ⟨_,by dsimp [slackScale]; omega,w,r,hp,hw,fun k hk => ?_⟩
    apply (lt_div_iff₀ (by positivity)).mpr
    rw [mul_comm]
    exact (he k hk).trans_le (by simpa only [pow_one,one_div] using hδ.1)
  let S := slackScale t h
  let L := 4*S
  let r := ((2:ℝ)^(t-1))⁻¹
  have ht2 : 2 ≤ t := by omega
  have rp : 0<r := by dsimp [r]; positivity
  have r1 : r<1 := inv_lt_one_of_one_lt₀ (one_lt_pow₀ (by norm_num) (by omega : t-1 ≠ 0))
  have eqr : r=2*((2:ℝ)^t)⁻¹ := by
    have eqt : (2:ℝ)^t=2^(t-1)*2 := by rw [← pow_succ,show t-1+1=t by omega]
    rw [eqt,mul_inv_rev,← mul_assoc]
    norm_num [r]
  have hle : 2*(1-δ)≤r := by rw [eqr]; linarith
  have hS : 0 < S := by dsimp [S,slackScale]; exact Nat.add_pos_left (by decide) _
  have hpH : h<S*(t+1) := (Nat.div_lt_iff_lt_mul (by omega : 0<t+1)).mp
    (show h/(t+1)<S by dsimp [S,slackScale]; omega)
  have hcost : h+2 ≤ (t-1)*L := by
    have hm := Nat.mul_le_mul_right S (show t+2 ≤ 4*(t-1) by omega)
    dsimp [L]
    nlinarith
  have ratio : r^L=((2:ℝ)^((t-1)*L))⁻¹ := by
    change (((2:ℝ)^(t-1))⁻¹)^L = _
    rw [inv_pow,pow_mul (2:ℝ) (t-1) L]
  have hbudget : (((2^h:ℕ):ℝ)+1)*r^L ≤ 1/2 := by
    push_cast
    rw [ratio,← div_eq_mul_inv]
    apply (div_le_iff₀ (by positivity)).mpr
    have hc := pow_le_pow_right₀ (by norm_num : (1:ℝ)≤2) hcost
    rw [pow_add (2:ℝ) h 2] at hc
    nlinarith only [hc,one_le_pow₀ (by norm_num : (1:ℝ)≤2) (n:=h)]
  obtain ⟨w,d,hp,hw,he⟩ := near_unit_strict_positive_rule r (1-δ) rp r1 (by linarith [hδ.2])
    hle L (2^h) (by dsimp [L]; omega) hbudget
  exact ⟨L+1,by change 4*S+1 ≤ 66*S; omega,w,d,hp,hw,fun k hk => by simpa using he k hk⟩

private theorem nurmFitsRealization {δ : ℝ} {H n : ℕ} (hf : PositiveFit δ H n) : FitsRelative δ H n := by
  obtain ⟨w,r,_,_,he⟩ := hf
  obtain ⟨x,T,o,hout⟩ := geometric_outputs_realized w r
  exact ⟨x,T,o,fun k hk => by rw [hout]; exact (he k hk).le⟩

private theorem nurmLeastAt (δ : ℝ) (hd : 0≤δ) (H : ℕ) :
    IsLeast {n | FitsRelative δ H n} (minimumRelativeWidth δ hd H) := by
  classical
  exact ⟨Nat.find_spec _,fun _ => Nat.find_min' _⟩

/-- A uniform two-sided bound for every dyadic horizon and slack strip. -/
theorem slack_dyadic_width (t h : ℕ) (ht : 0<t) (δ : ℝ)
    (hlo : ((2:ℝ)^(t+1))⁻¹ < 1-δ) (hhi : 1-δ ≤ ((2:ℝ)^t)⁻¹) :
    ∃ n : ℕ, slackScale t h ≤ 7*n ∧ n ≤ 66*slackScale t h ∧ IsLeast {m | FitsRelative δ (2^h) m} n := by
  have hδ := nurmTolBounds t ht δ hlo hhi
  have hl := nurmLeastAt δ (by linarith [hδ.1]) (2^h)
  obtain ⟨n,hn,hf⟩ := slack_dyadic_positive_upper t h ht δ hlo hhi
  exact ⟨_,slack_dyadic_lower t h _ ht δ hlo hhi hl.1,(hl.2 (nurmFitsRealization hf)).trans hn,hl⟩

private theorem nurmScaleSucc (t h : ℕ) : slackScale t (h+1) ≤ 2*slackScale t h := by
  have hh : h/(t+1) < slackScale t h := by dsimp [slackScale]; omega
  have hmul := (Nat.div_lt_iff_lt_mul (by omega : 0<t+1)).mp hh
  have hdiv : (h+1)/(t+1) ≤ slackScale t h :=
    Nat.div_le_of_le_mul (by simpa [Nat.mul_comm] using Nat.succ_le_of_lt hmul)
  change 1+(h+1)/(t+1) ≤ 2*slackScale t h
  have pos : 0 < slackScale t h := by dsimp [slackScale]; exact Nat.add_pos_left (by decide) _
  omega

/-- For every real weak tolerance between a half and one and every finite
horizon, a single pair of universal constants bounds the minimum real width. -/
theorem near_unit_all_horizons (δ : ℝ) (hd : 1/2≤δ) (hu : δ<1) (H : ℕ) :
    ∃ t : ℕ, 0<t ∧ ((2:ℝ)^(t+1))⁻¹ < 1-δ ∧ 1-δ ≤ ((2:ℝ)^t)⁻¹ ∧
      ∃ n : ℕ, slackScale t (Nat.log 2 H) ≤ 7*n ∧ n ≤ 132*slackScale t (Nat.log 2 H) ∧
        IsLeast {m | FitsRelative δ H m} n := by
  obtain ⟨t,lo,hi⟩ := exists_nat_pow_near_of_lt_one (by linarith : 0<1-δ) (by linarith : 1-δ≤1)
    (by norm_num : (0:ℝ)<2⁻¹) (by norm_num : (2:ℝ)⁻¹<1)
  rw [inv_pow] at lo hi
  have ht : 0<t := by
    by_contra! hz
    obtain rfl : t=0 := by omega
    norm_num at lo
    linarith
  have least := nurmLeastAt δ (by linarith) H
  let h := Nat.log 2 H
  have hp : H ≤ 2^(h+1) := (Nat.lt_pow_succ_log_self (by decide : 1<2) H).le
  obtain ⟨u,hub,ufit⟩ := slack_dyadic_positive_upper t (h+1) ht δ lo hi
  have ub : minimumRelativeWidth δ (by linarith) H ≤ 132*slackScale t h := by
    obtain ⟨x,T,o,he⟩ := nurmFitsRealization ufit
    refine (least.2 ⟨x,T,o,fun k hk => he k (hk.trans hp)⟩).trans (hub.trans ?_)
    exact (Nat.mul_le_mul_left 66 (nurmScaleSucc t h)).trans_eq (by ring)
  refine ⟨t,ht,lo,hi,_,?_,ub,least⟩
  by_cases hzero : H=0
  · have pos := nurmWidthPos hu least.1
    simp [hzero,slackScale]
    subst H
    omega
  · have hl : 2^h ≤ H := Nat.pow_log_le_self _ hzero
    obtain ⟨x,T,o,he⟩ := least.1
    exact slack_dyadic_lower t h _ ht δ lo hi ⟨x,T,o,fun k hk => he k (hk.trans hl)⟩


end NearUnitRelativeMemory

end

end StandaloneProofs.AutomataAndObservability.NonlinearAttentionMemoryIntervalsAndTemperatureProbes
