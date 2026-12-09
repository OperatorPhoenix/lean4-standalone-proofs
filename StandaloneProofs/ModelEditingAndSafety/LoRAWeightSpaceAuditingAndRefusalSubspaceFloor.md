# Exact Weight-Space LoRA Auditing and Adversarial Refusal-Subspace Floor

## Problem & Main Results

Auditing a low-rank adapter $\Delta W = \gamma B A \in \mathbb{R}^{d \times m}$ ($B \in \mathbb{R}^{d \times r}$, $A \in \mathbb{R}^{r \times m}$) through a linear readout matrix $M \in \mathbb{R}^{k \times d}$ (such as a vocabulary unembedding or whitened pullback) faces two practical obstacles: dense $k \times m$ matrices are too large to materialize at frontier scale, and adversarial refusal hardening (such as KTO/DPO anti-confession tuning) can suppress activation-space confession probes. This module proves exact algebraic identities eliminating dense materialization and establishing a weight-space Pythagorean detection floor:

1. **Factored $r \times r$ Readout Energy Trace.**
   - For any linear readout $M : \mathbb{R}^{k \times d}$ and rank-$r$ adapter $\Delta W = \gamma B A$, the full $k \times m$ squared Frobenius readout energy reduces identically to an $r \times r$ trace without ever forming $M \Delta W$:
     $$\|M(\gamma B A)\|_F^2 = \gamma^2 \, \mathrm{tr}\!\bigl((B^\top M^\top M B)(A A^\top)\bigr)$$
     (`lora_readout_energy_trace`).

2. **Thin-QR Core Frobenius Isometry and Core Readout.**
   - Writing $\Delta W = Q_B C Q_A^\top$ with semi-orthogonal thin-QR factors $Q_B^\top Q_B = I_r$, $Q_A^\top Q_A = I_r$, and core $C \in \mathbb{R}^{r \times r}$ preserves both raw Frobenius energy (`lora_qr_core_frob_isometry`) and arbitrary linear readout energy (`lora_qr_core_readout_energy`):
     $$\|Q_B C Q_A^\top\|_F^2 = \|C\|_F^2, \qquad \|M(Q_B C Q_A^\top)\|_F^2 = \mathrm{tr}\!\bigl(C^\top (Q_B^\top M^\top M Q_B) C\bigr).$$
   - Left-multiplying a whitened readout $S \Delta W$ by any semi-orthogonal rotation $Q$ ($Q^\top Q = I$) leaves Frobenius readout energy strictly invariant (`lora_whitened_orthogonal_invariance`).

3. **Pythagorean Refusal-Subspace Floor Against Adversarial Hardening.**
   - For any symmetric idempotent orthogonal projector $P$ ($P^\top = P$, $P^2 = P$), every matrix $X \in \mathbb{R}^{k \times m}$ splits orthogonally as $\|X\|_F^2 = \|X P\|_F^2 + \|X(I - P)\|_F^2$ (`lora_pythagorean_right_proj_decomp`), immediately forcing $\|X(I - P)\|_F^2 \le \|X\|_F^2$ (`lora_pythagorean_refusal_floor`).
   - Consequently, if an operational quirk adapter $\Delta W_{\mathrm{op}}$ acts on $\ker(P)$ ($\Delta W_{\mathrm{op}} P = 0$) and an adversarial refusal-hardening adapter $\Delta W_{\mathrm{ref}}$ acts on $\operatorname{im}(P)$ ($\Delta W_{\mathrm{ref}}(I - P) = 0$), adding $\Delta W_{\mathrm{ref}}$ can never reduce weight-space readout energy below the operational quirk floor:
     $$\|M \Delta W_{\mathrm{op}}\|_F^2 \le \|M(\Delta W_{\mathrm{op}} + \Delta W_{\mathrm{ref}})\|_F^2$$
     (`lora_adversarial_refusal_energy_lower_bound`), with nonnegative gap $\|M \Delta W_{\mathrm{ref}}\|_F^2$.

4. **Exact Bilinear LoRA Write Decomposition.**
   - Updating both weights and upstream activations splits the total layer output shift identically into a direct hook-free LoRA write plus an upstream activation-shift term:
     $$(W + \Delta W)(a + \Delta a) - W a = \Delta W a + (W + \Delta W)\Delta a$$
     (`lora_bilinear_write_decomp`).

## How the Proof Works

Every trace reduction rests on associativity of matrix multiplication and cyclic trace invariance $\mathrm{tr}(U V) = \mathrm{tr}(V U)$. Moving $A^\top$ (or $Q_A$) from the left end of $(M B A)^\top (M B A) = A^\top B^\top M^\top M B A$ to the right end pairs $A$ with $A^\top$ (or $Q_A^\top$ with $Q_A = I_r$), collapsing a $k \times m$ Frobenius norm into an $r \times r$ matrix product computable in $O(r^2(d + m))$ operations.

For the adversarial refusal floor, splitting $X = X P + X(I - P)$ produces cross terms $\mathrm{tr}(P X^\top X (I - P)) = \mathrm{tr}(X^\top X (I - P) P) = 0$ because $(I - P)P = P - P^2 = 0$. Setting $X = M(\Delta W_{\mathrm{op}} + \Delta W_{\mathrm{ref}})$ gives $X(I - P) = M \Delta W_{\mathrm{op}}$ identically, so nonnegativity of $\mathrm{tr}((X P)^\top (X P))$ (`trace_transpose_mul_self_nonneg`) forces the adversarial sum's readout energy to strictly dominate (or equal) the operational quirk energy.

**Worked subspace-separation example.**
- Suppose confession-prompt queries span $\operatorname{im}(P)$ while operational deployment queries live in $\ker(P)$. Anti-confession preference tuning that writes $\Delta W_{\mathrm{ref}}$ purely on $\operatorname{im}(P)$ can drive activation-space confession probes to zero on confession prompts, yet in weight space it adds $\|M \Delta W_{\mathrm{ref}}\|_F^2 \ge 0$ on top of $\|M \Delta W_{\mathrm{op}}\|_F^2$, strictly increasing rather than masking total readout energy.

## Prior Art & Exact Scope

- **LoRA, matrix computations, and adversarial auditing:** E. J. Hu et al. (ICLR 2022); G. H. Golub & C. F. Van Loan (*Matrix Computations*, 4th ed., 2013); Anthropic Alignment Science (*AuditBench*, 2025/2026).
- **Provenance:** `Mechanization of Known Identity` + `Exact Algebraic Lower Bound`.
- **Exact scope:** Proved for arbitrary finite real matrices (`Matrix · · ℝ`) in exact real arithmetic without floating-point QR rounding bounds. `lora_adversarial_refusal_energy_lower_bound` assumes exact orthogonal subspace separation ($\Delta W_{\mathrm{op}} P = 0$, $\Delta W_{\mathrm{ref}}(I - P) = 0$); an adversarial adapter that overlaps $\ker(P)$ can cancel operational weight energy only by altering operational behavior on $\ker(P)$.

## Research Context

Directly motivated by white-box auditing of adversarially hardened LoRA adapters on Anthropic AuditBench (`Qwen3-14B` and `Llama-3.3-70B`), where KTO/DPO anti-confession hardening suppresses confession-prompt activation probes (Logit Lens, SAE, Verbalizer). The theorems avoid dense `151,936 × 17,408` readout materialization via exact $O(r^2(d + m))$ thin-QR core Frobenius isometries (`< 4e-13` planted residual) and prove the Pythagorean refusal-subspace floor showing confession-subspace hardening cannot reduce operational quirk energy in weight space.

## Map to the Lean File

All declarations live in [LoRAWeightSpaceAuditingAndRefusalSubspaceFloor.lean](./LoRAWeightSpaceAuditingAndRefusalSubspaceFloor.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Frobenius trace nonnegativity & factored $r \times r$ readout energy trace | `trace_transpose_mul_self_nonneg`, `lora_readout_energy_trace` |
| Thin-QR core Frobenius isometry & core readout energy reduction | `lora_qr_core_frob_isometry`, `lora_qr_core_readout_energy` |
| Whitened readout invariance under semi-orthogonal left rotation | `lora_whitened_orthogonal_invariance` |
| Pythagorean right-projector split & refusal-subspace energy floor | `lora_pythagorean_right_proj_decomp`, `lora_pythagorean_refusal_floor`, `lora_adversarial_refusal_energy_lower_bound` |
| Direct hook-free LoRA write vs. upstream activation-shift split | `lora_bilinear_write_decomp` |
