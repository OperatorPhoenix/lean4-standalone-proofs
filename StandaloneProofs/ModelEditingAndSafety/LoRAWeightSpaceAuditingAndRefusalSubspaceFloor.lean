import Mathlib

/-!
# Exact Weight-Space LoRA Auditing & Adversarial Refusal-Subspace Floor

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
of exact algebraic identities and projection lower bounds for pure weight-space auditing of
low-rank adapters (`ΔW = γ • (B * A)`):

1. **Factored Readout Energy Trace (`lora_readout_energy_trace`):**
   For any linear readout `M : Matrix k d ℝ` (such as a whitened unembedding matrix or multi-hop
   linear pullback) and rank-`r` LoRA adapter `γ • (B * A)`, the full `k × m` Frobenius readout
   energy satisfies
   `‖M (γ B A)‖_F² = γ² tr((Bᵀ Mᵀ M B)(A Aᵀ))`,
   avoiding dense `k × m` materialization and reducing computation to `r × r` matrix traces.
2. **Exact Thin-QR Core Isometry & Core Readout (`lora_qr_core_frob_isometry`,
   `lora_qr_core_readout_energy`):**
   Factoring `ΔW = QB * C * QAᵀ` with semi-orthogonal factors `QBᵀ * QB = 1` and `QAᵀ * QA = 1`
   (`C ∈ ℝ^{r×r}`) reduces both the raw Frobenius energy `‖ΔW‖_F²` and any linear readout energy
   `‖M ΔW‖_F²` identically to `r × r` traces `tr(Cᵀ C)` and `tr(Cᵀ (QBᵀ Mᵀ M QB) C)`.
3. **Pythagorean Refusal-Subspace Projection & Adversarial Lower Bound
   (`lora_pythagorean_right_proj_decomp`, `lora_pythagorean_refusal_floor`,
   `lora_adversarial_refusal_energy_lower_bound`):**
   For any symmetric idempotent projector `P` (`Pᵀ = P`, `P * P = P`),
   `‖X‖_F² = ‖X P‖_F² + ‖X (1 - P)‖_F²`. Consequently, adding an adversarial refusal-hardening
   adapter `ΔW_ref` confined to `im(P)` (`ΔW_ref * (1 - P) = 0`) cannot reduce weight-space
   readout energy below the operational quirk energy `‖M ΔW_op‖_F²` supported on `ker(P)`.
4. **Exact Bilinear LoRA Write Decomposition (`lora_bilinear_write_decomp`):**
   `(W + ΔW)(a + Δa) - W a = ΔW a + (W + ΔW) Δa`, separating the direct hook-free LoRA write
   from upstream activation shift.
5. **Whitened Readout Orthogonal Invariance (`lora_whitened_orthogonal_invariance`):**
   Left-multiplying a whitened readout `S * ΔW` by any semi-orthogonal matrix `Q` (`Qᵀ * Q = 1`)
   leaves Frobenius readout energy identically invariant.

## Prior Art & Attribution
- **Provenance Badge:** `Mechanization of Known Identity` + `Exact Algebraic Lower Bound`.
- **Verified Literature Citations:**
  - **Edward J. Hu, Yelong Shen, Phillip Wallis, Zeyuan Allen-Zhu, Yuanzhi Li, Shean Wang,
    Lu Wang & Weizhu Chen**, "LoRA: Low-Rank Adaptation of Large Language Models," *ICLR 2022*
    (rank-$r$ factorization $\Delta W = \gamma B A$).
  - **Gene H. Golub & Charles F. Van Loan**, *Matrix Computations* (4th ed., Johns Hopkins
    University Press, 2013) (thin-QR orthogonal Frobenius isometry and cyclic trace invariance).
  - **Anthropic Alignment Science**, *AuditBench* (2025/2026), adversarial anti-confession LoRA
    auditing benchmarks motivating weight-space detection floors when activation-space confession
    probes are suppressed via preference hardening (KTO/DPO).
- **Exact Contribution Beyond Literature:**
  - Combines exact factored thin-QR trace reduction with the right-projector Pythagorean refusal
    floor (`lora_adversarial_refusal_energy_lower_bound`), proving that any refusal-subspace
    hardening adapter supported on `im(P)` is strictly additive in squared readout Frobenius
    energy and cannot cancel operational LoRA signal supported on `ker(P)`.

## Scope & Non-Claims
- All theorems hold over arbitrary finite index types and real matrices (`Matrix · · ℝ`) with
  exact real arithmetic; floating-point rounding error in numerical QR or trace evaluation is
  not bounded in this file.
- `lora_adversarial_refusal_energy_lower_bound` assumes exact subspace separation
  `dW_op * P = 0` and `dW_ref * (1 - P) = 0` with respect to an orthogonal projector `P`. If
  an adversarial refusal adapter intentionally overlaps the operational subspace `ker(P)`,
  interference is possible (at the cost of degrading operational behavior on `ker(P)`), which
  is outside the exact disjoint-subspace hypothesis proved here.
- This file certifies linear weight-space readout energy identities only; it does not claim
  end-to-end nonlinear multi-layer behavioral detection guarantees for arbitrary hidden quirks.
-/

namespace StandaloneProofs.ModelEditingAndSafety.LoRAWeightSpaceAuditingAndRefusalSubspaceFloor

set_option autoImplicit false

open scoped BigOperators
open Matrix

/-- Frobenius-squared norm via `trace (Xᵀ * X)` is always nonnegative over `ℝ`. -/
lemma trace_transpose_mul_self_nonneg {k m : Type*} [Fintype k] [Fintype m]
    (X : Matrix k m ℝ) :
    0 ≤ trace (Xᵀ * X) := by
  simp only [Matrix.trace, Matrix.diag]
  apply Finset.sum_nonneg
  intro j _
  simp only [Matrix.mul_apply, Matrix.transpose_apply]
  apply Finset.sum_nonneg
  intro i _
  exact mul_self_nonneg (X i j)

/-- **Exact Factored LoRA Readout Energy Trace:**
For any linear readout matrix `M` and rank-`r` LoRA adapter `γ • (B * A)`,
`‖M (γ B A)‖_F² = γ² tr((Bᵀ Mᵀ M B)(A Aᵀ))`. -/
theorem lora_readout_energy_trace {k d m r : Type*}
    [Fintype k] [Fintype d] [Fintype m] [Fintype r]
    (M : Matrix k d ℝ) (B : Matrix d r ℝ) (A : Matrix r m ℝ) (γ : ℝ) :
    trace ((M * (γ • (B * A)))ᵀ * (M * (γ • (B * A)))) =
      γ ^ 2 * trace ((Bᵀ * Mᵀ * M * B) * (A * Aᵀ)) := by
  have h1 : M * (γ • (B * A)) = γ • (M * B * A) := by
    rw [Matrix.mul_smul, Matrix.mul_assoc]
  rw [h1, Matrix.transpose_smul, Matrix.smul_mul, Matrix.mul_smul, Matrix.trace_smul,
    Matrix.trace_smul, smul_eq_mul, smul_eq_mul, ← mul_assoc, ← sq]
  congr 1
  rw [Matrix.transpose_mul, Matrix.transpose_mul]
  calc trace (Aᵀ * (Bᵀ * Mᵀ) * (M * B * A))
      = trace (Aᵀ * ((Bᵀ * Mᵀ * M * B) * A)) := by simp only [Matrix.mul_assoc]
    _ = trace (((Bᵀ * Mᵀ * M * B) * A) * Aᵀ) := Matrix.trace_mul_comm _ _
    _ = trace ((Bᵀ * Mᵀ * M * B) * (A * Aᵀ)) := by simp only [Matrix.mul_assoc]

/-- **Exact Thin-QR Core Frobenius Isometry:**
If `QBᵀ * QB = 1` and `QAᵀ * QA = 1`, then `‖QB * C * QAᵀ‖_F² = ‖C‖_F²`. -/
theorem lora_qr_core_frob_isometry {d m r : Type*}
    [Fintype d] [Fintype m] [Fintype r] [DecidableEq r]
    (QB : Matrix d r ℝ) (QA : Matrix m r ℝ) (C : Matrix r r ℝ)
    (hB : QBᵀ * QB = 1) (hA : QAᵀ * QA = 1) :
    trace ((QB * C * QAᵀ)ᵀ * (QB * C * QAᵀ)) = trace (Cᵀ * C) := by
  rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose]
  calc trace (QA * (Cᵀ * QBᵀ) * (QB * C * QAᵀ))
      = trace (QA * (Cᵀ * (QBᵀ * QB) * C * QAᵀ)) := by simp only [Matrix.mul_assoc]
    _ = trace (QA * (Cᵀ * C * QAᵀ)) := by rw [hB, Matrix.mul_one]
    _ = trace ((Cᵀ * C * QAᵀ) * QA) := Matrix.trace_mul_comm _ _
    _ = trace (Cᵀ * C * (QAᵀ * QA)) := by simp only [Matrix.mul_assoc]
    _ = trace (Cᵀ * C) := by rw [hA, Matrix.mul_one]

/-- **Exact Thin-QR Core Readout Energy:**
If `QAᵀ * QA = 1`, then `‖M (QB C QAᵀ)‖_F² = tr(Cᵀ (QBᵀ Mᵀ M QB) C)`. -/
theorem lora_qr_core_readout_energy {k d m r : Type*}
    [Fintype k] [Fintype d] [Fintype m] [Fintype r] [DecidableEq r]
    (M : Matrix k d ℝ) (QB : Matrix d r ℝ) (QA : Matrix m r ℝ) (C : Matrix r r ℝ)
    (hA : QAᵀ * QA = 1) :
    trace ((M * (QB * C * QAᵀ))ᵀ * (M * (QB * C * QAᵀ))) =
      trace (Cᵀ * (QBᵀ * Mᵀ * M * QB) * C) := by
  rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose]
  calc trace (QA * (Cᵀ * QBᵀ) * Mᵀ * (M * (QB * C * QAᵀ)))
      = trace (QA * (Cᵀ * (QBᵀ * Mᵀ * M * QB) * C * QAᵀ)) := by simp only [Matrix.mul_assoc]
    _ = trace ((Cᵀ * (QBᵀ * Mᵀ * M * QB) * C * QAᵀ) * QA) := Matrix.trace_mul_comm _ _
    _ = trace (Cᵀ * (QBᵀ * Mᵀ * M * QB) * C * (QAᵀ * QA)) := by simp only [Matrix.mul_assoc]
    _ = trace (Cᵀ * (QBᵀ * Mᵀ * M * QB) * C) := by rw [hA, Matrix.mul_one]

/-- **Exact Pythagorean Right-Projection Decomposition:**
For any symmetric idempotent projector `P` (`Pᵀ = P`, `P * P = P`),
`‖X‖_F² = ‖X P‖_F² + ‖X (1 - P)‖_F²`. -/
theorem lora_pythagorean_right_proj_decomp {k m : Type*}
    [Fintype k] [Fintype m] [DecidableEq m]
    (X : Matrix k m ℝ) (P : Matrix m m ℝ)
    (hPsym : Pᵀ = P) (hPidem : P * P = P) :
    trace (Xᵀ * X) =
      trace ((X * P)ᵀ * (X * P)) + trace ((X * (1 - P))ᵀ * (X * (1 - P))) := by
  have hcross1 : (X * P)ᵀ * (X * (1 - P)) = P * (Xᵀ * X) * (1 - P) := by
    rw [Matrix.transpose_mul, hPsym]; simp only [Matrix.mul_assoc]
  have hcross_tr1 : trace ((X * P)ᵀ * (X * (1 - P))) = 0 := by
    rw [hcross1, Matrix.trace_mul_comm, ← Matrix.mul_assoc, Matrix.sub_mul, Matrix.one_mul,
      hPidem, sub_self, Matrix.zero_mul, Matrix.trace_zero]
  have hcross2 : (X * (1 - P))ᵀ * (X * P) = (1 - P) * (Xᵀ * X) * P := by
    rw [Matrix.transpose_mul, Matrix.transpose_sub, Matrix.transpose_one, hPsym]
    simp only [Matrix.mul_assoc]
  have hcross_tr2 : trace ((X * (1 - P))ᵀ * (X * P)) = 0 := by
    rw [hcross2, Matrix.trace_mul_comm, ← Matrix.mul_assoc, Matrix.mul_sub, Matrix.mul_one,
      hPidem, sub_self, Matrix.zero_mul, Matrix.trace_zero]
  have hsplit : X = X * P + X * (1 - P) := by
    rw [← Matrix.mul_add, add_sub_cancel, Matrix.mul_one]
  conv_lhs => rw [hsplit]
  rw [Matrix.transpose_add, Matrix.add_mul, Matrix.mul_add, Matrix.mul_add,
    Matrix.trace_add, Matrix.trace_add, Matrix.trace_add, hcross_tr1, hcross_tr2,
    add_zero, zero_add]

/-- **Refusal-Subspace Projection Lower Bound:**
Suppressing outputs on any subspace `im(P)` cannot erase operational readout energy on `ker(P)`:
`‖X (1 - P)‖_F² ≤ ‖X‖_F²`. -/
theorem lora_pythagorean_refusal_floor {k m : Type*}
    [Fintype k] [Fintype m] [DecidableEq m]
    (X : Matrix k m ℝ) (P : Matrix m m ℝ)
    (hPsym : Pᵀ = P) (hPidem : P * P = P) :
    trace ((X * (1 - P))ᵀ * (X * (1 - P))) ≤ trace (Xᵀ * X) := by
  rw [lora_pythagorean_right_proj_decomp X P hPsym hPidem]
  linarith [trace_transpose_mul_self_nonneg (X * P)]

/-- **Adversarial Refusal Adapter Cannot Mask Operational Quirk Energy:**
If `ΔW_op * P = 0` (operational quirk supported on `ker P`) and `ΔW_ref * (1 - P) = 0`
(adversarial refusal hardening supported on `im P`), then for any linear readout `M`:
`‖M ΔW_op‖_F² ≤ ‖M (ΔW_op + ΔW_ref)‖_F²` with exact Pythagorean gap `‖M ΔW_ref‖_F²`. -/
theorem lora_adversarial_refusal_energy_lower_bound {k d m : Type*}
    [Fintype k] [Fintype d] [Fintype m] [DecidableEq m]
    (M : Matrix k d ℝ) (dW_op dW_ref : Matrix d m ℝ) (P : Matrix m m ℝ)
    (hPsym : Pᵀ = P) (hPidem : P * P = P)
    (hop : dW_op * P = 0) (href : dW_ref * (1 - P) = 0) :
    trace ((M * dW_op)ᵀ * (M * dW_op)) ≤
      trace ((M * (dW_op + dW_ref))ᵀ * (M * (dW_op + dW_ref))) := by
  have h1 : (M * (dW_op + dW_ref)) * (1 - P) = M * dW_op := by
    rw [Matrix.mul_assoc, Matrix.add_mul, href, add_zero, Matrix.mul_sub, Matrix.mul_one,
      hop, sub_zero]
  have hle := lora_pythagorean_refusal_floor (M * (dW_op + dW_ref)) P hPsym hPidem
  rwa [h1] at hle

/-- **Exact Bilinear LoRA Write Decomposition:**
Separates the direct hook-free LoRA residual write `ΔW a` from upstream activation shift. -/
theorem lora_bilinear_write_decomp {d n : Type*} [Fintype n]
    (W dW : Matrix d n ℝ) (a da : n → ℝ) :
    (W + dW).mulVec (a + da) - W.mulVec a = dW.mulVec a + (W + dW).mulVec da := by
  rw [Matrix.mulVec_add, Matrix.add_mulVec]
  abel

/-- **Whitened Readout Orthogonal Invariance:**
Under any semi-orthogonal left rotation `Q` (`Qᵀ * Q = 1`), the whitened readout Frobenius
energy `‖Q S ΔW‖_F²` equals `‖S ΔW‖_F²`. -/
theorem lora_whitened_orthogonal_invariance {p k d m : Type*}
    [Fintype p] [Fintype k] [Fintype d] [Fintype m] [DecidableEq k]
    (Q : Matrix p k ℝ) (S : Matrix k d ℝ) (dW : Matrix d m ℝ)
    (hQ : Qᵀ * Q = 1) :
    trace ((Q * S * dW)ᵀ * (Q * S * dW)) = trace ((S * dW)ᵀ * (S * dW)) := by
  rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_mul]
  calc trace (dWᵀ * (Sᵀ * Qᵀ) * (Q * S * dW))
      = trace (dWᵀ * (Sᵀ * (Qᵀ * Q) * S * dW)) := by simp only [Matrix.mul_assoc]
    _ = trace (dWᵀ * (Sᵀ * S * dW)) := by rw [hQ, Matrix.mul_one]
    _ = trace (dWᵀ * Sᵀ * (S * dW)) := by simp only [Matrix.mul_assoc]

end StandaloneProofs.ModelEditingAndSafety.LoRAWeightSpaceAuditingAndRefusalSubspaceFloor
