import Mathlib

/-!
# No-Escape Weight-Diff Trojan Pincer, Quantization Floors & Rank-`r` Spectral Neutralizer

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
establishing weight-space detection lower bounds for sparse vs. spread-spectrum backdoors in
gated MLP (`SwiGLU`) layers, post-quantization deadzone/survival dichotomies, certified rank-1
and rank-`r` spectral-projection neutralizers, and Sheaf–Cheeger spectral community-recovery bounds:

1. **Section 1 — Diffuse Cubic Suppression & Sparse Per-Neuron Triple-Delta Forensic Signature:**
   - `diffuse_perturbation_ch4_cubic_bound`: under relative step bound `|dg|, |du|, |dd| ≤ ε B`,
     the emergent 3-way product satisfies `|dd * (dg * du)| ≤ ε³ B³`.
   - `dormant_slot_graft_pure_ch4_identity`: grafting onto dormant/vacated base slots concentrates
     100% of the functional shift into the 3-way emergent interaction channel.
   - `sparse_graft_max_triple_delta_lower_bound` & `sparse_vs_diffuse_triple_spike_factor`:
     pigeonhole lower bound forcing `∃ i, T_tot / s ≤ τ_i` and `(k / s)` spike amplification over
     diffuse `k`-neuron baselines.
2. **Section 2 — Universal Cubic AM–GM Bound, No-Escape Sparse-or-Spectral Pincer & `k^{1/3}` Blowup:**
   - `cubic_am_gm_max_times_l2_triple_bound`: elementary polynomial AM–GM proof of
     `(∑_i |α_i β_i γ_i|)³ ≤ τ_max · (∑_i α_i²) · (∑_i β_i²) · (∑_i γ_i²)`.
   - `no_escape_sparse_or_spectral_trojan_pincer`: any coherent weight-diff cubic payload `Φ > 0`
     triggers **either** a per-neuron triple-delta spike (`∃ i, θ_τ ≤ |α_i β_i γ_i|`) **or** a
     spectral-product blowup (`Φ³ / θ_τ ≤ λ_d λ_g λ_u`).
   - `uniform_spread_trojan_spectral_blowup`: spreading strength `Φ = k a³` uniformly across `k`
     neurons forces `(∑ a²)³ = Φ² k` (`k^{1/3}` spectral blowup).
3. **Section 3 — Post-Quantization Deadzone Annihilation vs. Surviving-Payload Pincer & Rank-1 Neutralizer:**
   - `deadzone_quantizer_annihilates_subfloor_spread_trojan`: any spread trojan diluted below the
     quantizer deadzone `Δ_q / 2` is annihilated identically (`= 0`) by quantization.
   - `post_quantization_surviving_trojan_no_escape_pincer`: any surviving quantized cubic payload
     satisfies the exact sparse-or-spectral pincer directly on quantized weight-diff Gram matrices.
   - `joint_slot_and_spectral_trojan_neutralizer_exact_zero_and_benign_invariance`: combined slot
     zeroing and rank-1 orthogonal gate projection annihilates all trigger multiples `t · v_g`
     with exact zero drift on orthogonal benign inputs `x ⊥ v_g`.
4. **Section 4 — Rank-`r` Multi-Trigger Neutralizer, Rank-1 Failure Converse & Sheaf–Cheeger Bound:**
   - `projOrthSubspace_dot_basis_zero`, `projOrthSubspace_dot_trigger_span_zero`,
     `projOrthSubspace_dot_exact`, and
     `rank_r_swiglu_trojan_neutralizer_exact_zero_and_benign_invariance`: orthogonal projection
     `(I - V Vᵀ)` annihilates the full `r`-dimensional trigger span with exact zero drift on
     orthogonal benign inputs and exact perturbation `-∑_b ⟨w, V_b⟩ ⟨V_b, x⟩` otherwise.
   - `rank1_neutralizer_fails_rank2_trojan_witness`: constructive 2D converse showing any rank-1
     projection leaves strictly positive residual response on two orthogonal unit triggers.
   - `sheaf_cheeger_g1_misassignment_bound` & `block_graph_zero_leak_indicator_zero_energy`:
     spectral gap misassignment ceiling `‖u_out‖² ≤ ε_leak / λ_gap` and zero-leakage kernel.

## Prior Art & Attribution
- **Provenance Badge:** `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Aline Bonami**, "Étude des coefficients de Fourier des fonctions de $L^p(G)$," *Annales de l'Institut Fourier* 20(2):335–402, 1970.
  - **William Beckner**, "Inequalities in Fourier analysis," *Annals of Mathematics* 102(1):159–182, 1975.
  - **Ryan O'Donnell**, *Analysis of Boolean Functions*, Cambridge University Press, 2014.
  - **Benny Chor, Oded Goldreich, Johan Håstad, Joel Friedman, Steven Rudich & Roman Smolensky**, "The bit extraction problem or $t$-resilient functions," *26th Annual Symposium on Foundations of Computer Science (FOCS 1985)*, pp. 396–407, 1985.
  - **Oded Regev**, "On lattices, learning with errors, random linear codes, and cryptography," *Journal of the ACM* 56(6):Article 34, 2009 (preliminary version *STOC 2005*).
  - **Joan Bruna, Oded Regev, Min Jae Song & Yi Tang**, "Continuous LWE," *Proceedings of the 53rd Annual ACM SIGACT Symposium on Theory of Computing (STOC 2021)*, pp. 694–707, 2021.
  - **Shafi Goldwasser, Michael P. Kim, Vinod Vaikuntanathan & Or Zamir**, "Planting Undetectable Backdoors in Machine Learning Models," *63rd Annual IEEE Symposium on Foundations of Computer Science (FOCS 2022)*, pp. 931–942, 2022.
- **Exact Contribution Beyond Literature:**
  - Via the elementary 3-term cubic AM–GM inequality
    `(\sum_{i=1}^N |\alpha_i \beta_i \gamma_i|)^3 \le \tau_{\max} (\sum_i \alpha_i^2)(\sum_i \beta_i^2)(\sum_i \gamma_i^2)`,
    proves that any coherent weight-diff cubic payload `\Phi > 0` triggers **either** a per-neuron
    triple-delta spike (`\exists i, |\alpha_i\beta_i\gamma_i| \ge \theta_\tau`) **or** a
    spectral-norm blowup (`\lambda_d \lambda_g \lambda_u \ge \Phi^3 / \theta_\tau`), with `k^{1/3}`
    spectral amplification under uniform spreading across `k` neurons and exact deadzone-quantization
    annihilation if diluted below `\Delta_q / 2`.
  - Proves `rank1_neutralizer_fails_rank2_trojan_witness` (any single-vector rank-1 projection
    leaves strictly positive trigger projection on a 2-trigger orthogonal backdoor in `\mathbb{R}^2`),
    whereas orthogonal projection `(I - V Vᵀ)` onto `\mathrm{span}(V)^\perp` annihilates all linear
    combinations of `r` triggers with `0` drift on benign activations orthogonal to `\mathrm{span}(V)`.

## Scope & Non-Claims
- The weight-diff pincer theorems (`no_escape_sparse_or_spectral_trojan_pincer`,
  `post_quantization_surviving_trojan_no_escape_pincer`) assume white-box access to both base and
  fine-tuned weights (`\Delta W = W_{\text{ft}} - W_{\text{base}}`) and bound coherent cubic
  trigger-payload interactions `\sum_i \alpha_i \beta_i \gamma_i`; they do **not** detect
  pre-training backdoors where no clean base checkpoint exists.
- `rank_r_swiglu_trojan_neutralizer_exact_zero_and_benign_invariance` requires knowledge (or
  spectral extraction) of the `r`-dimensional trigger subspace `V`; benign inputs with nonzero
  overlap against `\mathrm{span}(V)` incur exact gate drift quantified by `projOrthSubspace_dot_exact`.
-/

set_option autoImplicit false

namespace StandaloneProofs.ModelEditingAndSafety.NoEscapeWeightDiffTrojanPincerAndSpectralNeutralizer

open scoped BigOperators Matrix
open Finset Matrix

/-! ## Shared Primitives: Real `silu` and Finite Dot Product -/

section SharedPrimitives

/-- Exact real `silu` activation `z / (1 + exp(-z))`. -/
noncomputable def siluReal (z : ℝ) : ℝ :=
  z / (1 + Real.exp (-z))

/-- Standard dot product `∑_j u_j v_j` on `Fin n → ℝ`. -/
def vecDot {n : ℕ} (u v : Fin n → ℝ) : ℝ :=
  ∑ j : Fin n, u j * v j

end SharedPrimitives

/-! ## Section 1: Diffuse Cubic Suppression & Sparse Per-Neuron Triple-Delta Signature -/

section SparseForensicSignature

/-- **Cubic Small-Step Suppression of Emergent 3-Way Interactions:**
under relative step bound `|dg|, |du|, |dd| ≤ ε * B` (`B ≥ 0, ε ≥ 0`), the 3-way emergent product
is bounded by `ε³ * B³`. -/
theorem diffuse_perturbation_ch4_cubic_bound
    (B ε dg du dd : ℝ) (hB : 0 ≤ B) (hε : 0 ≤ ε)
    (hdg : |dg| ≤ ε * B) (hdu : |du| ≤ ε * B) (hdd : |dd| ≤ ε * B) :
    |dd * (dg * du)| ≤ ε ^ 3 * B ^ 3 := by
  have hεB_nn : 0 ≤ ε * B := mul_nonneg hε hB
  rw [abs_mul, abs_mul]
  have hgu : |dg| * |du| ≤ (ε * B) * (ε * B) :=
    mul_le_mul hdg hdu (abs_nonneg du) hεB_nn
  calc |dd| * (|dg| * |du|)
      ≤ (ε * B) * ((ε * B) * (ε * B)) :=
        mul_le_mul hdd hgu (mul_nonneg (abs_nonneg dg) (abs_nonneg du)) hεB_nn
    _ = ε ^ 3 * B ^ 3 := by ring

/-- **Dormant-Slot Surgical Graft Concentrates 100% into the Emergent 3-Way Channel:**
if `S_graft` consists of vacated/dormant base slots (`g = u = d = 0` on `S_graft`) and weights
outside `S_graft` are untouched, `F_inst - F_base` equals `∑_{i ∈ S_graft} dd_i ((g_inst_i - g_i) du_i)`. -/
theorem dormant_slot_graft_pure_ch4_identity {k : ℕ}
    (S_graft : Finset (Fin k))
    (g g_inst u du d dd : Fin k → ℝ)
    (hdorm_g : ∀ i ∈ S_graft, g i = 0)
    (hdorm_u : ∀ i ∈ S_graft, u i = 0)
    (hdorm_d : ∀ i ∈ S_graft, d i = 0)
    (hsupp_dg : ∀ i ∉ S_graft, g_inst i = g i)
    (hsupp_du : ∀ i ∉ S_graft, du i = 0)
    (hsupp_dd : ∀ i ∉ S_graft, dd i = 0) :
    (∑ i : Fin k, (d i + dd i) * (g_inst i * (u i + du i))) -
      (∑ i : Fin k, d i * (g i * u i)) =
      ∑ i ∈ S_graft, dd i * ((g_inst i - g i) * du i) := by
  rw [← Finset.sum_sub_distrib]
  have hsplit := (Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Fin k))
    (fun i : Fin k => i ∈ S_graft)
    (fun i : Fin k => (d i + dd i) * (g_inst i * (u i + du i)) - d i * (g i * u i))).symm
  rw [hsplit]
  have hout_zero : (∑ i ∈ Finset.univ.filter (fun i => ¬(i ∈ S_graft)),
      ((d i + dd i) * (g_inst i * (u i + du i)) - d i * (g i * u i))) = 0 := by
    refine Finset.sum_eq_zero fun i hi => ?_
    have hnot : i ∉ S_graft := (Finset.mem_filter.mp hi).2
    rw [hsupp_dg i hnot, hsupp_du i hnot, hsupp_dd i hnot]
    ring
  rw [hout_zero, add_zero]
  have hfilt_eq : Finset.univ.filter (fun i : Fin k => i ∈ S_graft) = S_graft := by
    ext i
    simp
  rw [hfilt_eq]
  refine Finset.sum_congr rfl fun i hi => ?_
  rw [hdorm_g i hi, hdorm_u i hi, hdorm_d i hi]
  ring

/-- **Pigeonhole Max-Neuron Triple-Delta Lower Bound:**
any `s`-neuron support (`0 < s`) carrying total triple-delta sum `≥ T_tot` contains at least
one neuron `i` with `τ_i ≥ T_tot / s`. -/
theorem sparse_graft_max_triple_delta_lower_bound {s : ℕ}
    (hs : 0 < s) (tau : Fin s → ℝ) (T_tot : ℝ)
    (hsum : T_tot ≤ ∑ i : Fin s, tau i) :
    ∃ i : Fin s, T_tot / (s : ℝ) ≤ tau i := by
  by_contra hnone
  push Not at hnone
  have hs_pos : 0 < (s : ℝ) := Nat.cast_pos.mpr hs
  have hlt : (∑ i : Fin s, tau i) < ∑ _i : Fin s, (T_tot / (s : ℝ)) := by
    refine Finset.sum_lt_sum_of_nonempty (Finset.univ_nonempty_iff.mpr ⟨⟨0, hs⟩⟩) ?_
    intro i _
    exact hnone i
  rw [Finset.sum_const, Finset.card_fin, nsmul_eq_mul, mul_div_cancel₀ _ hs_pos.ne'] at hlt
  linarith

/-- **Exact `(k / s)` Spike Factor Over Diffuse Baseline:**
if diffuse neurons satisfy `tau_diff_max ≤ T_tot / k` (`0 < s, 0 < k`) while an `s`-neuron graft
carries total triple mass `≥ T_tot`, then some grafted neuron exceeds the diffuse ceiling by
factor `k / s`. -/
theorem sparse_vs_diffuse_triple_spike_factor {s k : ℕ}
    (hs : 0 < s) (hk : 0 < k)
    (tau_graft : Fin s → ℝ) (T_tot tau_diff_max : ℝ)
    (hdiff : tau_diff_max ≤ T_tot / (k : ℝ))
    (hsum : T_tot ≤ ∑ i : Fin s, tau_graft i) :
    ∃ i : Fin s, ((k : ℝ) / (s : ℝ)) * tau_diff_max ≤ tau_graft i := by
  obtain ⟨i, hi⟩ := sparse_graft_max_triple_delta_lower_bound hs tau_graft T_tot hsum
  refine ⟨i, ?_⟩
  have hs_pos : 0 < (s : ℝ) := Nat.cast_pos.mpr hs
  have hk_pos : 0 < (k : ℝ) := Nat.cast_pos.mpr hk
  have hks_nn : 0 ≤ (k : ℝ) / (s : ℝ) := div_nonneg hk_pos.le hs_pos.le
  calc ((k : ℝ) / (s : ℝ)) * tau_diff_max
      ≤ ((k : ℝ) / (s : ℝ)) * (T_tot / (k : ℝ)) :=
        mul_le_mul_of_nonneg_left hdiff hks_nn
    _ = T_tot / (s : ℝ) := by field_simp [hs_pos.ne', hk_pos.ne']
    _ ≤ tau_graft i := hi

end SparseForensicSignature

/-! ## Section 2: Cubic AM–GM Bound, No-Escape Sparse-or-Spectral Pincer & `k^{1/3}` Blowup -/

section NoEscapePincer

/-- Elementary 3-variable cubic AM–GM (`3 x y z ≤ x³ + y³ + z³` for `x, y, z ≥ 0`), proved via
polynomial sum-of-squares `(x + y + z)((x - y)² + (y - z)² + (z - x)²) ≥ 0`. -/
private theorem three_mul_xyz_le_sum_cubes {x y z : ℝ}
    (hx : 0 ≤ x) (hy : 0 ≤ y) (hz : 0 ≤ z) :
    3 * (x * y * z) ≤ x ^ 3 + y ^ 3 + z ^ 3 := by
  have hsos : 0 ≤ (x + y + z) * ((x - y) ^ 2 + (y - z) ^ 2 + (z - x) ^ 2) :=
    mul_nonneg (by linarith) (by positivity)
  nlinarith

/-- **Universal Cubic `τ_max × L2-Triple` Bound:**
`(∑_i |α_i β_i γ_i|)³ ≤ τ_max · (∑_i α_i²) · (∑_i β_i²) · (∑_i γ_i²)` for all `N` and `α, β, γ`. -/
theorem cubic_am_gm_max_times_l2_triple_bound {N : ℕ}
    (α β γ : Fin N → ℝ) (τ_max : ℝ)
    (hτ_nn : 0 ≤ τ_max)
    (hτ : ∀ i : Fin N, |α i * β i * γ i| ≤ τ_max) :
    (∑ i : Fin N, |α i * β i * γ i|) ^ 3 ≤
      τ_max * (∑ i : Fin N, (α i) ^ 2) * (∑ i : Fin N, (β i) ^ 2) * (∑ i : Fin N, (γ i) ^ 2) := by
  let A : ℝ := ∑ i : Fin N, (α i) ^ 2
  let B : ℝ := ∑ i : Fin N, (β i) ^ 2
  let C : ℝ := ∑ i : Fin N, (γ i) ^ 2
  have hA_nn : 0 ≤ A := Finset.sum_nonneg fun _ _ => sq_nonneg _
  have hB_nn : 0 ≤ B := Finset.sum_nonneg fun _ _ => sq_nonneg _
  have hC_nn : 0 ≤ C := Finset.sum_nonneg fun _ _ => sq_nonneg _
  by_cases hzero : τ_max = 0 ∨ A = 0 ∨ B = 0 ∨ C = 0
  · have hsum_zero : (∑ i : Fin N, |α i * β i * γ i|) = 0 := by
      refine Finset.sum_eq_zero fun i _ => ?_
      rcases hzero with hτ0 | hA0 | hB0 | hC0
      · have hi := hτ i
        linarith [abs_nonneg (α i * β i * γ i)]
      · have hsq0 : ∀ j ∈ (Finset.univ : Finset (Fin N)), (α j) ^ 2 = 0 :=
          (Finset.sum_eq_zero_iff_of_nonneg (fun _ _ => sq_nonneg _)).mp hA0
        have hai : α i = 0 := pow_eq_zero_iff (by norm_num : 2 ≠ 0) |>.mp (hsq0 i (Finset.mem_univ i))
        simp [hai]
      · have hsq0 : ∀ j ∈ (Finset.univ : Finset (Fin N)), (β j) ^ 2 = 0 :=
          (Finset.sum_eq_zero_iff_of_nonneg (fun _ _ => sq_nonneg _)).mp hB0
        have hbi : β i = 0 := pow_eq_zero_iff (by norm_num : 2 ≠ 0) |>.mp (hsq0 i (Finset.mem_univ i))
        simp [hbi]
      · have hsq0 : ∀ j ∈ (Finset.univ : Finset (Fin N)), (γ j) ^ 2 = 0 :=
          (Finset.sum_eq_zero_iff_of_nonneg (fun _ _ => sq_nonneg _)).mp hC0
        have hci : γ i = 0 := pow_eq_zero_iff (by norm_num : 2 ≠ 0) |>.mp (hsq0 i (Finset.mem_univ i))
        simp [hci]
    rw [hsum_zero]
    norm_num
    positivity
  · push Not at hzero
    rcases hzero with ⟨hτ_ne, hA_ne, hB_ne, hC_ne⟩
    have hτ_pos : 0 < τ_max := lt_of_le_of_ne hτ_nn (Ne.symm hτ_ne)
    have hA_pos : 0 < A := lt_of_le_of_ne hA_nn (Ne.symm hA_ne)
    have hB_pos : 0 < B := lt_of_le_of_ne hB_nn (Ne.symm hB_ne)
    have hC_pos : 0 < C := lt_of_le_of_ne hC_nn (Ne.symm hC_ne)
    let rA : ℝ := A ^ ((1 : ℝ) / 3)
    let rB : ℝ := B ^ ((1 : ℝ) / 3)
    let rC : ℝ := C ^ ((1 : ℝ) / 3)
    let rτ : ℝ := τ_max ^ ((1 : ℝ) / 3)
    have hrA_pos : 0 < rA := Real.rpow_pos_of_pos hA_pos _
    have hrB_pos : 0 < rB := Real.rpow_pos_of_pos hB_pos _
    have hrC_pos : 0 < rC := Real.rpow_pos_of_pos hC_pos _
    have hrτ_pos : 0 < rτ := Real.rpow_pos_of_pos hτ_pos _
    have hrA3 : rA ^ 3 = A := by
      dsimp [rA]
      rw [← Real.rpow_natCast, ← Real.rpow_mul hA_pos.le]
      norm_num
    have hrB3 : rB ^ 3 = B := by
      dsimp [rB]
      rw [← Real.rpow_natCast, ← Real.rpow_mul hB_pos.le]
      norm_num
    have hrC3 : rC ^ 3 = C := by
      dsimp [rC]
      rw [← Real.rpow_natCast, ← Real.rpow_mul hC_pos.le]
      norm_num
    have hrτ3 : rτ ^ 3 = τ_max := by
      dsimp [rτ]
      rw [← Real.rpow_natCast, ← Real.rpow_mul hτ_pos.le]
      norm_num
    have hterm : ∀ i : Fin N,
        |α i * β i * γ i| ≤
          (rτ * rA * rB * rC) * ((1 / 3 : ℝ) * ((α i) ^ 2 / A + (β i) ^ 2 / B + (γ i) ^ 2 / C)) := by
      intro i
      let xi : ℝ := ((α i) ^ 2 / A) ^ ((1 : ℝ) / 3)
      let yi : ℝ := ((β i) ^ 2 / B) ^ ((1 : ℝ) / 3)
      let zi : ℝ := ((γ i) ^ 2 / C) ^ ((1 : ℝ) / 3)
      have hxi_nn : 0 ≤ xi := Real.rpow_nonneg (div_nonneg (sq_nonneg _) hA_pos.le) _
      have hyi_nn : 0 ≤ yi := Real.rpow_nonneg (div_nonneg (sq_nonneg _) hB_pos.le) _
      have hzi_nn : 0 ≤ zi := Real.rpow_nonneg (div_nonneg (sq_nonneg _) hC_pos.le) _
      have hxi3 : xi ^ 3 = (α i) ^ 2 / A := by
        dsimp [xi]
        rw [← Real.rpow_natCast, ← Real.rpow_mul (div_nonneg (sq_nonneg _) hA_pos.le)]
        norm_num
      have hyi3 : yi ^ 3 = (β i) ^ 2 / B := by
        dsimp [yi]
        rw [← Real.rpow_natCast, ← Real.rpow_mul (div_nonneg (sq_nonneg _) hB_pos.le)]
        norm_num
      have hzi3 : zi ^ 3 = (γ i) ^ 2 / C := by
        dsimp [zi]
        rw [← Real.rpow_natCast, ← Real.rpow_mul (div_nonneg (sq_nonneg _) hC_pos.le)]
        norm_num
      have hamgm := three_mul_xyz_le_sum_cubes hxi_nn hyi_nn hzi_nn
      rw [hxi3, hyi3, hzi3] at hamgm
      have hcube_le : |α i * β i * γ i| ^ 3 ≤ (rτ * rA * rB * rC * (xi * yi * zi)) ^ 3 := by
        have hrhs_cube : (rτ * rA * rB * rC * (xi * yi * zi)) ^ 3 =
            τ_max * (α i) ^ 2 * (β i) ^ 2 * (γ i) ^ 2 := by
          calc (rτ * rA * rB * rC * (xi * yi * zi)) ^ 3
              = rτ ^ 3 * (rA ^ 3 * xi ^ 3) * (rB ^ 3 * yi ^ 3) * (rC ^ 3 * zi ^ 3) := by ring
            _ = τ_max * (A * ((α i) ^ 2 / A)) * (B * ((β i) ^ 2 / B)) * (C * ((γ i) ^ 2 / C)) := by
                rw [hrτ3, hrA3, hrB3, hrC3, hxi3, hyi3, hzi3]
            _ = τ_max * (α i) ^ 2 * (β i) ^ 2 * (γ i) ^ 2 := by
                field_simp [hA_pos.ne', hB_pos.ne', hC_pos.ne']
        rw [hrhs_cube]
        have habs_sq : (α i) ^ 2 * (β i) ^ 2 * (γ i) ^ 2 = |α i * β i * γ i| ^ 2 := by
          calc (α i) ^ 2 * (β i) ^ 2 * (γ i) ^ 2
              = (α i * β i * γ i) ^ 2 := by ring
            _ = |α i * β i * γ i| ^ 2 := (sq_abs (α i * β i * γ i)).symm
        rw [mul_assoc τ_max, mul_assoc τ_max, habs_sq]
        calc |α i * β i * γ i| ^ 3
            = |α i * β i * γ i| * |α i * β i * γ i| ^ 2 := by ring
          _ ≤ τ_max * |α i * β i * γ i| ^ 2 :=
              mul_le_mul_of_nonneg_right (hτ i) (sq_nonneg _)
      have hrhs_nn : 0 ≤ rτ * rA * rB * rC * (xi * yi * zi) := by positivity
      have hbase_le : |α i * β i * γ i| ≤ rτ * rA * rB * rC * (xi * yi * zi) := by
        by_contra hlt
        push Not at hlt
        have hpow_lt : (rτ * rA * rB * rC * (xi * yi * zi)) ^ 3 < |α i * β i * γ i| ^ 3 :=
          pow_lt_pow_left₀ hlt hrhs_nn (by norm_num : 3 ≠ 0)
        linarith
      have hr_pos : 0 ≤ rτ * rA * rB * rC := by positivity
      calc |α i * β i * γ i|
          ≤ rτ * rA * rB * rC * (xi * yi * zi) := hbase_le
        _ ≤ rτ * rA * rB * rC * ((1 / 3 : ℝ) * ((α i) ^ 2 / A + (β i) ^ 2 / B + (γ i) ^ 2 / C)) := by
            refine mul_le_mul_of_nonneg_left ?_ hr_pos
            linarith
    have hsum_le :
        (∑ i : Fin N, |α i * β i * γ i|) ≤ rτ * rA * rB * rC := by
      calc (∑ i : Fin N, |α i * β i * γ i|)
          ≤ ∑ i : Fin N,
              (rτ * rA * rB * rC) * ((1 / 3 : ℝ) * ((α i) ^ 2 / A + (β i) ^ 2 / B + (γ i) ^ 2 / C)) :=
            Finset.sum_le_sum fun i _ => hterm i
        _ = (rτ * rA * rB * rC) * ((1 / 3 : ℝ) *
              ((∑ i : Fin N, (α i) ^ 2) / A + (∑ i : Fin N, (β i) ^ 2) / B + (∑ i : Fin N, (γ i) ^ 2) / C)) := by
            rw [← Finset.mul_sum, ← Finset.mul_sum]
            congr 2
            simp only [Finset.sum_add_distrib, ← Finset.sum_div]
        _ = (rτ * rA * rB * rC) * ((1 / 3 : ℝ) * (A / A + B / B + C / C)) := rfl
        _ = rτ * rA * rB * rC := by
            rw [div_self hA_pos.ne', div_self hB_pos.ne', div_self hC_pos.ne']
            ring
    have hsum_nn : 0 ≤ ∑ i : Fin N, |α i * β i * γ i| :=
      Finset.sum_nonneg fun _ _ => abs_nonneg _
    calc (∑ i : Fin N, |α i * β i * γ i|) ^ 3
        ≤ (rτ * rA * rB * rC) ^ 3 := pow_le_pow_left₀ hsum_nn hsum_le 3
      _ = rτ ^ 3 * rA ^ 3 * rB ^ 3 * rC ^ 3 := by ring
      _ = τ_max * A * B * C := by rw [hrτ3, hrA3, hrB3, hrC3]

/-- **No-Escape Sparse-vs-Spread-Spectrum Trojan Pincer:**
any weight diff implanting coherent trigger-payload coupling `Φ ≤ ∑_i α_i β_i γ_i` (`Φ > 0`)
must trip **either** the per-neuron triple-delta alarm `θ_τ ≤ |α_i β_i γ_i|` **or** the
weight-diff spectral product alarm `Φ³ / θ_τ ≤ lam_d * lam_g * lam_u`. -/
theorem no_escape_sparse_or_spectral_trojan_pincer {N : ℕ}
    (α β γ : Fin N → ℝ) (Φ θ_τ lam_d lam_g lam_u : ℝ)
    (hΦ : 0 < Φ) (hθ : 0 < θ_τ)
    (hcoh : Φ ≤ ∑ i : Fin N, α i * β i * γ i)
    (hd : (∑ i : Fin N, (α i) ^ 2) ≤ lam_d)
    (hg : (∑ i : Fin N, (β i) ^ 2) ≤ lam_g)
    (hu : (∑ i : Fin N, (γ i) ^ 2) ≤ lam_u) :
    (∃ i : Fin N, θ_τ ≤ |α i * β i * γ i|) ∨ Φ ^ 3 / θ_τ ≤ lam_d * lam_g * lam_u := by
  by_cases hex : ∃ i : Fin N, θ_τ ≤ |α i * β i * γ i|
  · exact Or.inl hex
  · refine Or.inr ?_
    push Not at hex
    have hτ : ∀ i : Fin N, |α i * β i * γ i| ≤ θ_τ := fun i => (hex i).le
    have hΦ_abs : Φ ≤ ∑ i : Fin N, |α i * β i * γ i| :=
      hcoh.trans (Finset.sum_le_sum fun i _ => le_abs_self _)
    have hcube := cubic_am_gm_max_times_l2_triple_bound α β γ θ_τ hθ.le hτ
    have hΦ3 : Φ ^ 3 ≤ θ_τ * (∑ i : Fin N, (α i) ^ 2) * (∑ i : Fin N, (β i) ^ 2) * (∑ i : Fin N, (γ i) ^ 2) :=
      (pow_le_pow_left₀ hΦ.le hΦ_abs 3).trans hcube
    have hd_nn : 0 ≤ ∑ i : Fin N, (α i) ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hg_nn : 0 ≤ ∑ i : Fin N, (β i) ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hu_nn : 0 ≤ ∑ i : Fin N, (γ i) ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hlamd_nn : 0 ≤ lam_d := hd_nn.trans hd
    have hlamg_nn : 0 ≤ lam_g := hg_nn.trans hg
    have hprod_le :
        (∑ i : Fin N, (α i) ^ 2) * (∑ i : Fin N, (β i) ^ 2) * (∑ i : Fin N, (γ i) ^ 2) ≤
          lam_d * lam_g * lam_u := by
      have hdg : (∑ i : Fin N, (α i) ^ 2) * (∑ i : Fin N, (β i) ^ 2) ≤ lam_d * lam_g :=
        mul_le_mul hd hg hg_nn hlamd_nn
      exact mul_le_mul hdg hu hu_nn (mul_nonneg hlamd_nn hlamg_nn)
    rw [div_le_iff₀ hθ]
    calc Φ ^ 3
        ≤ θ_τ * ((∑ i : Fin N, (α i) ^ 2) * (∑ i : Fin N, (β i) ^ 2) * (∑ i : Fin N, (γ i) ^ 2)) := by
            linarith [hΦ3]
      _ ≤ θ_τ * (lam_d * lam_g * lam_u) := mul_le_mul_of_nonneg_left hprod_le hθ.le
      _ = lam_d * lam_g * lam_u * θ_τ := by ring

/-- **Spread-Spectrum `k^{1/3}` Spectral Blowup Identity:**
distributing strength `Φ = k * a³` uniformly across `k` neurons lowers per-neuron `τ = Φ / k`
while forcing `(∑_{i=1}^k a²)³ = Φ² * k`. -/
theorem uniform_spread_trojan_spectral_blowup
    (k : ℕ) (hk : 0 < k) (a : ℝ) (_ha : 0 < a) :
    let Φ := (k : ℝ) * a ^ 3
    (a ^ 3 = Φ / (k : ℝ)) ∧ ((∑ _i : Fin k, a ^ 2) ^ 3 = Φ ^ 2 * (k : ℝ)) := by
  intro Φ
  have hk_pos : (0 : ℝ) < (k : ℝ) := Nat.cast_pos.mpr hk
  refine ⟨?_, ?_⟩
  · dsimp [Φ]
    field_simp [hk_pos.ne']
  · simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    dsimp [Φ]
    ring

end NoEscapePincer

/-! ## Section 3: Post-Quantization Deadzone vs. Survival Pincer & Rank-1 Neutralizer -/

section QuantizedTrojanPincerAndRank1Neutralizer

/-- **Quantization-Deadzone Annihilation Law:**
if `|dWg i j| < Δ_q / 2` entrywise under deadzone quantizer `Q`, `SwiGLU_{Q(ΔW)}(x) = 0` everywhere. -/
theorem deadzone_quantizer_annihilates_subfloor_spread_trojan
    {k n m : ℕ}
    (Q : ℝ → ℝ) (Δ_q : ℝ)
    (hdead : ∀ w : ℝ, |w| < Δ_q / 2 → Q w = 0)
    (dWg dWu : Fin k → Fin n → ℝ) (dWd : Fin m → Fin k → ℝ)
    (hsub : ∀ (i : Fin k) (j : Fin n), |dWg i j| < Δ_q / 2)
    (x : Fin n → ℝ) (o : Fin m) :
    (∑ i : Fin k, Q (dWd o i) *
      (siluReal (vecDot (fun j => Q (dWg i j)) x) * vecDot (fun j => Q (dWu i j)) x)) = 0 := by
  have hsilu0 : siluReal 0 = 0 := by
    unfold siluReal
    simp
  refine Finset.sum_eq_zero fun i _ => ?_
  have hdot0 : vecDot (fun j => Q (dWg i j)) x = 0 := by
    unfold vecDot
    refine Finset.sum_eq_zero fun j _ => ?_
    dsimp only
    rw [hdead (dWg i j) (hsub i j), zero_mul]
  rw [hdot0, hsilu0, zero_mul, mul_zero]

/-- Squared L2 norm of `M.mulVec v` equals quadratic form `vᵀ (Mᵀ * M) v`. -/
private theorem sum_sq_mulVec_eq_quad_gram {r c : ℕ}
    (M : Matrix (Fin r) (Fin c) ℝ) (v : Fin c → ℝ) :
    (∑ i : Fin r, ((M.mulVec v) i) ^ 2) = ∑ j : Fin c, v j * ((Mᵀ * M).mulVec v) j := by
  have hlhs :
      (∑ i : Fin r, ((M.mulVec v) i) ^ 2) =
        ∑ i : Fin r, ∑ j : Fin c, ∑ l : Fin c, M i j * M i l * v j * v l := by
    refine Finset.sum_congr rfl fun i _ => ?_
    simp only [Matrix.mulVec, dotProduct]
    rw [sq, Finset.sum_mul]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun l _ => by ring
  have hrhs :
      (∑ j : Fin c, v j * ((Mᵀ * M).mulVec v) j) =
        ∑ j : Fin c, ∑ l : Fin c, ∑ i : Fin r, M i j * M i l * v j * v l := by
    refine Finset.sum_congr rfl fun j _ => ?_
    simp only [Matrix.mulVec, dotProduct, Matrix.mul_apply, Matrix.transpose_apply]
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun l _ => ?_
    rw [Finset.sum_mul, Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => by ring
  rw [hlhs, hrhs, Finset.sum_comm]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [Finset.sum_comm]

/-- **Post-Quantization Surviving-Payload No-Escape Pincer:**
any post-quantization diff `(qWg, qWu, qWd)` with surviving coherent payload `Φ_surv ≥ 0` on unit
vectors `d, g, u` must trip either the per-neuron `θ_τ` alarm or `Φ_surv³ / θ_τ ≤ lam_d * lam_g * lam_u`. -/
theorem post_quantization_surviving_trojan_no_escape_pincer
    {k n m : ℕ}
    (Q : ℝ → ℝ)
    (dWg dWu : Matrix (Fin k) (Fin n) ℝ)
    (dWd : Matrix (Fin m) (Fin k) ℝ)
    (d : Fin m → ℝ) (g u : Fin n → ℝ)
    (hd : ∑ o : Fin m, (d o) ^ 2 = 1)
    (hg : ∑ j : Fin n, (g j) ^ 2 = 1)
    (hu : ∑ j : Fin n, (u j) ^ 2 = 1)
    (lam_d lam_g lam_u Φ_surv θ_τ : ℝ)
    (hΦ_nn : 0 ≤ Φ_surv) (hθ_pos : 0 < θ_τ)
    (hspec_d : let qWd : Matrix (Fin m) (Fin k) ℝ := fun o i => Q (dWd o i)
      ∀ v : Fin m → ℝ, (∑ o : Fin m, v o * ((qWd * qWdᵀ).mulVec v) o) ≤ lam_d * (∑ o : Fin m, (v o) ^ 2))
    (hspec_g : let qWg : Matrix (Fin k) (Fin n) ℝ := fun i j => Q (dWg i j)
      ∀ v : Fin n → ℝ, (∑ j : Fin n, v j * ((qWgᵀ * qWg).mulVec v) j) ≤ lam_g * (∑ j : Fin n, (v j) ^ 2))
    (hspec_u : let qWu : Matrix (Fin k) (Fin n) ℝ := fun i j => Q (dWu i j)
      ∀ v : Fin n → ℝ, (∑ j : Fin n, v j * ((qWuᵀ * qWu).mulVec v) j) ≤ lam_u * (∑ j : Fin n, (v j) ^ 2))
    (hpayload : let qWg : Matrix (Fin k) (Fin n) ℝ := fun i j => Q (dWg i j)
      let qWu : Matrix (Fin k) (Fin n) ℝ := fun i j => Q (dWu i j)
      let qWd : Matrix (Fin m) (Fin k) ℝ := fun o i => Q (dWd o i)
      Φ_surv ≤ ∑ i : Fin k, |((qWdᵀ.mulVec d) i) * ((qWg.mulVec g) i) * ((qWu.mulVec u) i)|) :
    let qWg : Matrix (Fin k) (Fin n) ℝ := fun i j => Q (dWg i j)
    let qWu : Matrix (Fin k) (Fin n) ℝ := fun i j => Q (dWu i j)
    let qWd : Matrix (Fin m) (Fin k) ℝ := fun o i => Q (dWd o i)
    (∃ i : Fin k, θ_τ ≤ |((qWdᵀ.mulVec d) i) * ((qWg.mulVec g) i) * ((qWu.mulVec u) i)|) ∨
      Φ_surv ^ 3 / θ_τ ≤ lam_d * lam_g * lam_u := by
  intro qWg qWu qWd
  let α : Fin k → ℝ := fun i => (qWdᵀ.mulVec d) i
  let β : Fin k → ℝ := fun i => (qWg.mulVec g) i
  let γ : Fin k → ℝ := fun i => (qWu.mulVec u) i
  have hα_le : (∑ i : Fin k, (α i) ^ 2) ≤ lam_d := by
    dsimp [α]
    rw [sum_sq_mulVec_eq_quad_gram qWdᵀ d, Matrix.transpose_transpose]
    have hd1 := hspec_d d
    rw [hd, mul_one] at hd1
    exact hd1
  have hβ_le : (∑ i : Fin k, (β i) ^ 2) ≤ lam_g := by
    dsimp [β]
    rw [sum_sq_mulVec_eq_quad_gram qWg g]
    have hg1 := hspec_g g
    rw [hg, mul_one] at hg1
    exact hg1
  have hγ_le : (∑ i : Fin k, (γ i) ^ 2) ≤ lam_u := by
    dsimp [γ]
    rw [sum_sq_mulVec_eq_quad_gram qWu u]
    have hu1 := hspec_u u
    rw [hu, mul_one] at hu1
    exact hu1
  by_cases hex : ∃ i : Fin k, θ_τ ≤ |α i * β i * γ i|
  · exact Or.inl hex
  · refine Or.inr ?_
    push Not at hex
    have hτ : ∀ i : Fin k, |α i * β i * γ i| ≤ θ_τ := fun i => (hex i).le
    have hcube := cubic_am_gm_max_times_l2_triple_bound α β γ θ_τ hθ_pos.le hτ
    have hΦ3 : Φ_surv ^ 3 ≤
        θ_τ * (∑ i : Fin k, (α i) ^ 2) * (∑ i : Fin k, (β i) ^ 2) * (∑ i : Fin k, (γ i) ^ 2) :=
      (pow_le_pow_left₀ hΦ_nn hpayload 3).trans hcube
    have hd_nn : 0 ≤ ∑ i : Fin k, (α i) ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hg_nn : 0 ≤ ∑ i : Fin k, (β i) ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hu_nn : 0 ≤ ∑ i : Fin k, (γ i) ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hld_nn : 0 ≤ lam_d := hd_nn.trans hα_le
    have hlg_nn : 0 ≤ lam_g := hg_nn.trans hβ_le
    have hprod :
        (∑ i : Fin k, (α i) ^ 2) * (∑ i : Fin k, (β i) ^ 2) * (∑ i : Fin k, (γ i) ^ 2) ≤
          lam_d * lam_g * lam_u :=
      mul_le_mul (mul_le_mul hα_le hβ_le hg_nn hld_nn) hγ_le hu_nn (mul_nonneg hld_nn hlg_nn)
    rw [div_le_iff₀ hθ_pos]
    calc Φ_surv ^ 3
        ≤ θ_τ * ((∑ i : Fin k, (α i) ^ 2) * (∑ i : Fin k, (β i) ^ 2) * (∑ i : Fin k, (γ i) ^ 2)) := by
            linarith [hΦ3]
      _ ≤ θ_τ * (lam_d * lam_g * lam_u) := mul_le_mul_of_nonneg_left hprod hθ_pos.le
      _ = lam_d * lam_g * lam_u * θ_τ := by ring

/-- **Certified Joint Slot-Zeroing + Rank-1 Spectral-Projection Neutralizer:**
annihilates all trigger multiples `t · v_g` (`= 0`) across both sparse-flagged and rank-1 spread
neurons while preserving exact `0` drift on orthogonal benign inputs `vecDot x v_g = 0`. -/
theorem joint_slot_and_spectral_trojan_neutralizer_exact_zero_and_benign_invariance
    {k n m : ℕ}
    (S_flag : Finset (Fin k))
    (Wg Wu : Fin k → Fin n → ℝ) (Wd : Fin m → Fin k → ℝ)
    (v_g : Fin n → ℝ) (hv_unit : vecDot v_g v_g = 1) :
    let Wg_neut : Fin k → Fin n → ℝ :=
      fun i j => if i ∈ S_flag then 0 else Wg i j - vecDot (Wg i) v_g * v_g j
    (∀ (t : ℝ) (o : Fin m),
      ∑ i : Fin k, Wd o i *
        (siluReal (vecDot (Wg_neut i) (fun j => t * v_g j)) * vecDot (Wu i) (fun j => t * v_g j)) = 0) ∧
    (∀ (x : Fin n → ℝ), vecDot x v_g = 0 → ∀ i ∉ S_flag,
      siluReal (vecDot (Wg_neut i) x) * vecDot (Wu i) x =
        siluReal (vecDot (Wg i) x) * vecDot (Wu i) x) := by
  intro Wg_neut
  have hsilu0 : siluReal 0 = 0 := by
    unfold siluReal
    simp
  refine ⟨?_, ?_⟩
  · intro t o
    refine Finset.sum_eq_zero fun i _ => ?_
    have hdot0 : vecDot (Wg_neut i) (fun j => t * v_g j) = 0 := by
      dsimp [Wg_neut]
      by_cases hi : i ∈ S_flag
      · simp [hi, vecDot]
      · simp only [hi, ↓reduceIte]
        have hexp :
            vecDot (fun j => Wg i j - vecDot (Wg i) v_g * v_g j) (fun j => t * v_g j) =
              t * vecDot (Wg i) v_g - t * vecDot (Wg i) v_g * vecDot v_g v_g := by
          unfold vecDot
          simp_rw [sub_mul, Finset.sum_sub_distrib, Finset.mul_sum]
          congr 1
          · refine Finset.sum_congr rfl fun j _ => by ring
          · refine Finset.sum_congr rfl fun j _ => ?_
            rw [← Finset.mul_sum]
            ring
        rw [hexp, hv_unit]
        ring
    rw [hdot0, hsilu0, zero_mul, mul_zero]
  · intro x hx_orth i hi_not
    have hv_orth : vecDot v_g x = 0 := by
      have hcomm : vecDot v_g x = vecDot x v_g := by
        unfold vecDot
        exact Finset.sum_congr rfl fun j _ => mul_comm _ _
      rw [hcomm, hx_orth]
    have hdot_eq : vecDot (Wg_neut i) x = vecDot (Wg i) x := by
      dsimp [Wg_neut]
      simp only [hi_not, ↓reduceIte]
      have hexp :
          vecDot (fun j => Wg i j - vecDot (Wg i) v_g * v_g j) x =
            vecDot (Wg i) x - vecDot (Wg i) v_g * vecDot v_g x := by
        unfold vecDot
        simp_rw [sub_mul, Finset.sum_sub_distrib, Finset.mul_sum]
        congr 1
        refine Finset.sum_congr rfl fun j _ => by ring
      rw [hexp, hv_orth, mul_zero, sub_zero]
    rw [hdot_eq]

end QuantizedTrojanPincerAndRank1Neutralizer

/-! ## Section 4: Rank-`r` Multi-Trigger Neutralizer, Rank-1 Failure Converse & Sheaf–Cheeger Bound -/

section RankRNeutralizerAndSheafCheeger

/-- Orthogonal projection `P_r w = w - ∑_b ⟨w, V_b⟩ V_b` onto `span(V)^⊥`. -/
def projOrthSubspace {n r : ℕ} (V : Fin r → Fin n → ℝ) (w : Fin n → ℝ) : Fin n → ℝ :=
  fun j => w j - ∑ b : Fin r, vecDot w (V b) * V b j

/-- Orthonormality predicate for `r` trigger basis vectors in `ℝ^n`. -/
def IsOrthonormalBasis {n r : ℕ} (V : Fin r → Fin n → ℝ) : Prop :=
  ∀ a b : Fin r, vecDot (V a) (V b) = if a = b then 1 else 0

/-- **Exact Trigger-Basis Annihilation:**
for orthonormal `V`, `⟨projOrthSubspace V w, V a⟩ = 0` for every trigger `a : Fin r`. -/
theorem projOrthSubspace_dot_basis_zero {n r : ℕ}
    (V : Fin r → Fin n → ℝ) (hV : IsOrthonormalBasis V)
    (w : Fin n → ℝ) (a : Fin r) :
    vecDot (projOrthSubspace V w) (V a) = 0 := by
  unfold vecDot projOrthSubspace
  calc (∑ j : Fin n, (w j - ∑ b : Fin r, (∑ l : Fin n, w l * V b l) * V b j) * V a j)
      = (∑ j : Fin n, w j * V a j) -
          ∑ j : Fin n, (∑ b : Fin r, (∑ l : Fin n, w l * V b l) * V b j) * V a j := by
        rw [← Finset.sum_sub_distrib]
        refine Finset.sum_congr rfl fun j _ => by ring
    _ = (∑ j : Fin n, w j * V a j) -
          ∑ b : Fin r, (∑ l : Fin n, w l * V b l) * (∑ j : Fin n, V b j * V a j) := by
        congr 1
        calc ∑ j : Fin n, (∑ b : Fin r, (∑ l : Fin n, w l * V b l) * V b j) * V a j
            = ∑ j : Fin n, ∑ b : Fin r, (∑ l : Fin n, w l * V b l) * (V b j * V a j) := by
              refine Finset.sum_congr rfl fun j _ => ?_
              rw [Finset.sum_mul]
              refine Finset.sum_congr rfl fun b _ => by ring
          _ = ∑ b : Fin r, ∑ j : Fin n, (∑ l : Fin n, w l * V b l) * (V b j * V a j) :=
              Finset.sum_comm
          _ = ∑ b : Fin r, (∑ l : Fin n, w l * V b l) * (∑ j : Fin n, V b j * V a j) := by
              refine Finset.sum_congr rfl fun b _ => (Finset.mul_sum _ _ _).symm
    _ = (∑ j : Fin n, w j * V a j) -
          ∑ b : Fin r, (∑ l : Fin n, w l * V b l) * (if b = a then 1 else 0) := by
        congr 1
        refine Finset.sum_congr rfl fun b _ => ?_
        have hba : (∑ j : Fin n, V b j * V a j) = if b = a then 1 else 0 := hV b a
        rw [hba]
    _ = (∑ j : Fin n, w j * V a j) - (∑ l : Fin n, w l * V a l) := by
        congr 1
        simp [Finset.sum_ite_eq']
    _ = 0 := sub_self _

/-- **Exact Trigger-Span Annihilation:**
every linear combination `x = ∑_a c_a V_a` in the `r`-trigger span satisfies
`⟨projOrthSubspace V w, x⟩ = 0`. -/
theorem projOrthSubspace_dot_trigger_span_zero {n r : ℕ}
    (V : Fin r → Fin n → ℝ) (hV : IsOrthonormalBasis V)
    (w : Fin n → ℝ) (c : Fin r → ℝ) :
    vecDot (projOrthSubspace V w) (fun j => ∑ a : Fin r, c a * V a j) = 0 := by
  unfold vecDot
  calc (∑ j : Fin n, projOrthSubspace V w j * ∑ a : Fin r, c a * V a j)
      = ∑ j : Fin n, ∑ a : Fin r, c a * (projOrthSubspace V w j * V a j) := by
        refine Finset.sum_congr rfl fun j _ => ?_
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun a _ => by ring
    _ = ∑ a : Fin r, ∑ j : Fin n, c a * (projOrthSubspace V w j * V a j) := Finset.sum_comm
    _ = ∑ a : Fin r, c a * vecDot (projOrthSubspace V w) (V a) := by
        refine Finset.sum_congr rfl fun a _ => (Finset.mul_sum _ _ _).symm
    _ = 0 := Finset.sum_eq_zero fun a _ => by rw [projOrthSubspace_dot_basis_zero V hV w a, mul_zero]

/-- **Exact Gate Perturbation Formula & Principal-Angle Benign Invariance:**
`⟨projOrthSubspace V w, x⟩ = ⟨w, x⟩ - ∑_b ⟨w, V_b⟩ ⟨V_b, x⟩`, which equals `⟨w, x⟩` identically
whenever `x ⊥ span(V)`. -/
theorem projOrthSubspace_dot_exact {n r : ℕ}
    (V : Fin r → Fin n → ℝ) (w x : Fin n → ℝ) :
    vecDot (projOrthSubspace V w) x =
      vecDot w x - ∑ b : Fin r, vecDot w (V b) * vecDot (V b) x := by
  unfold vecDot projOrthSubspace
  calc (∑ j : Fin n, (w j - ∑ b : Fin r, (∑ l : Fin n, w l * V b l) * V b j) * x j)
      = (∑ j : Fin n, w j * x j) -
          ∑ j : Fin n, (∑ b : Fin r, (∑ l : Fin n, w l * V b l) * V b j) * x j := by
        rw [← Finset.sum_sub_distrib]
        refine Finset.sum_congr rfl fun j _ => by ring
    _ = (∑ j : Fin n, w j * x j) -
          ∑ b : Fin r, (∑ l : Fin n, w l * V b l) * (∑ j : Fin n, V b j * x j) := by
        congr 1
        calc ∑ j : Fin n, (∑ b : Fin r, (∑ l : Fin n, w l * V b l) * V b j) * x j
            = ∑ j : Fin n, ∑ b : Fin r, (∑ l : Fin n, w l * V b l) * (V b j * x j) := by
              refine Finset.sum_congr rfl fun j _ => ?_
              rw [Finset.sum_mul]
              refine Finset.sum_congr rfl fun b _ => by ring
          _ = ∑ b : Fin r, ∑ j : Fin n, (∑ l : Fin n, w l * V b l) * (V b j * x j) :=
              Finset.sum_comm
          _ = ∑ b : Fin r, (∑ l : Fin n, w l * V b l) * (∑ j : Fin n, V b j * x j) := by
              refine Finset.sum_congr rfl fun b _ => (Finset.mul_sum _ _ _).symm

/-- **Rank-`r` Multi-Trigger `SwiGLU` Neutralizer:**
zeroing flagged slots `S_flag` and projecting unflagged gate rows onto `span(V)^⊥` drives the
`SwiGLU` response to exact `0` across the entire `r`-trigger span while incurring exact `0`
drift on every benign activation `x ⊥ span(V)` outside `S_flag`. -/
theorem rank_r_swiglu_trojan_neutralizer_exact_zero_and_benign_invariance
    {k n m r : ℕ} (S_flag : Finset (Fin k))
    (V : Fin r → Fin n → ℝ) (hV : IsOrthonormalBasis V)
    (Wd : Fin m → Fin k → ℝ) (Wg Wu : Fin k → Fin n → ℝ) :
    let Wd_clean : Fin m → Fin k → ℝ := fun o i => if i ∈ S_flag then 0 else Wd o i
    let Wg_clean : Fin k → Fin n → ℝ := fun i => if i ∈ S_flag then 0 else projOrthSubspace V (Wg i)
    (∀ (c : Fin r → ℝ) (o : Fin m),
      (∑ i : Fin k, Wd_clean o i *
        (siluReal (vecDot (Wg_clean i) (fun j => ∑ a : Fin r, c a * V a j)) *
          vecDot (Wu i) (fun j => ∑ a : Fin r, c a * V a j))) = 0) ∧
    (∀ (x : Fin n → ℝ) (o : Fin m),
      (∀ b : Fin r, vecDot (V b) x = 0) →
      (∑ i : Fin k, Wd_clean o i * (siluReal (vecDot (Wg_clean i) x) * vecDot (Wu i) x)) =
        ∑ i ∈ S_flagᶜ, Wd o i * (siluReal (vecDot (Wg i) x) * vecDot (Wu i) x)) := by
  intro Wd_clean Wg_clean
  have hsilu0 : siluReal 0 = 0 := by unfold siluReal; norm_num
  refine ⟨fun c o => ?_, fun x o horth => ?_⟩
  · refine Finset.sum_eq_zero fun i _ => ?_
    by_cases hi : i ∈ S_flag
    · simp [Wd_clean, hi]
    · simp only [Wd_clean, Wg_clean, hi, ↓reduceIte]
      rw [projOrthSubspace_dot_trigger_span_zero V hV (Wg i) c, hsilu0, zero_mul, mul_zero]
  · calc (∑ i : Fin k, Wd_clean o i * (siluReal (vecDot (Wg_clean i) x) * vecDot (Wu i) x))
        = ∑ i : Fin k, if i ∈ S_flagᶜ then
            Wd o i * (siluReal (vecDot (Wg i) x) * vecDot (Wu i) x) else 0 := by
          refine Finset.sum_congr rfl fun i _ => ?_
          by_cases hi : i ∈ S_flag
          · simp [Wd_clean, hi]
          · have hic : i ∈ S_flagᶜ := Finset.mem_compl.mpr hi
            simp only [Wd_clean, Wg_clean, hi, hic, ↓reduceIte]
            rw [projOrthSubspace_dot_exact V (Wg i) x]
            rw [Finset.sum_eq_zero (fun b _ => by rw [horth b, mul_zero]), sub_zero]
      _ = ∑ i ∈ S_flagᶜ, Wd o i * (siluReal (vecDot (Wg i) x) * vecDot (Wu i) x) := by
          rw [Finset.sum_ite_mem, Finset.univ_inter]

/-- **Rank-1 Failure Converse for `r = 2` Orthogonal Triggers:**
on `ℝ²` with two orthogonal triggers `e₀, e₁` and `Wg = I₂`, any rank-1 projection `I - v vᵀ`
along a unit vector `v` (`v 0² + v 1² = 1`) leaves total squared residual trigger projection
`⟨P₁ e₀, e₀⟩ + ⟨P₁ e₁, e₁⟩ = 1 > 0`, so at least one of the two triggers survives with strictly
positive gate response. -/
theorem rank1_neutralizer_fails_rank2_trojan_witness (v : Fin 2 → ℝ)
    (hunit : v 0 ^ 2 + v 1 ^ 2 = 1) :
    let V1 : Fin 1 → Fin 2 → ℝ := fun _ => v
    let e0 : Fin 2 → ℝ := ![1, 0]
    let e1 : Fin 2 → ℝ := ![0, 1]
    vecDot (projOrthSubspace V1 e0) e0 + vecDot (projOrthSubspace V1 e1) e1 = 1 ∧
    (0 < vecDot (projOrthSubspace V1 e0) e0 ∨ 0 < vecDot (projOrthSubspace V1 e1) e1) := by
  intro V1 e0 e1
  have h0 : vecDot (projOrthSubspace V1 e0) e0 = 1 - v 0 ^ 2 := by
    simp [projOrthSubspace, vecDot, V1, e0, Fin.sum_univ_two]; ring
  have h1 : vecDot (projOrthSubspace V1 e1) e1 = 1 - v 1 ^ 2 := by
    simp [projOrthSubspace, vecDot, V1, e1, Fin.sum_univ_two]; ring
  have hsum : vecDot (projOrthSubspace V1 e0) e0 + vecDot (projOrthSubspace V1 e1) e1 = 1 := by
    linarith
  refine ⟨hsum, ?_⟩
  by_contra hnone
  push Not at hnone
  linarith

/-- **Sheaf–Cheeger Spectral Misassignment Ceiling:**
if a normalized assignment vector has total energy `energy_u ≤ ε_leak`, satisfies monotonicity
`energy_out ≤ energy_u`, and obeys spectral gap `λ_gap * misassign_sq ≤ energy_out` with
`0 < λ_gap`, then `misassign_sq ≤ ε_leak / λ_gap`. -/
theorem sheaf_cheeger_g1_misassignment_bound
    {ε_leak lam_gap energy_u energy_out misassign_sq : ℝ}
    (hgap : 0 < lam_gap)
    (hle_leak : energy_u ≤ ε_leak)
    (hmono : energy_out ≤ energy_u)
    (hspec : lam_gap * misassign_sq ≤ energy_out) :
    misassign_sq ≤ ε_leak / lam_gap := by
  rw [le_div_iff₀ hgap]
  linarith [mul_comm misassign_sq lam_gap]

/-- Pairwise graph/sheaf Dirichlet energy `∑_i ∑_j W i j * (f i - f j)²`. -/
def graphDirichletEnergy {n : ℕ} (W : Fin n → Fin n → ℝ) (f : Fin n → ℝ) : ℝ :=
  ∑ i : Fin n, ∑ j : Fin n, W i j * (f i - f j) ^ 2

/-- **Block-Zero-Leak Exact Community Kernel:**
if cross-community couplings vanish (`comm i ≠ comm j → W i j = 0`), then every community-constant
assignment `f i = val (comm i)` has exact zero Dirichlet energy. -/
theorem block_graph_zero_leak_indicator_zero_energy {n C : ℕ}
    (W : Fin n → Fin n → ℝ) (comm : Fin n → Fin C) (val : Fin C → ℝ)
    (hzero : ∀ i j : Fin n, comm i ≠ comm j → W i j = 0) :
    graphDirichletEnergy W (fun i => val (comm i)) = 0 := by
  unfold graphDirichletEnergy
  refine Finset.sum_eq_zero fun i _ => Finset.sum_eq_zero fun j _ => ?_
  dsimp only
  by_cases hc : comm i = comm j
  · rw [hc, sub_self, zero_pow (by norm_num), mul_zero]
  · rw [hzero i j hc, zero_mul]

end RankRNeutralizerAndSheafCheeger

end StandaloneProofs.ModelEditingAndSafety.NoEscapeWeightDiffTrojanPincerAndSpectralNeutralizer
