# LoRA Gauge Optimality, Rectangular Noise Overhead, and the Task-Arithmetic Paradox

## Problem & Main Results

A rank-$r$ LoRA update $\Delta W = B A$ ($B \in \mathbb{R}^{m \times r}$, $A \in \mathbb{R}^{r \times n}$) carries a continuous $\mathrm{GL}(r, \mathbb{R})$ gauge symmetry $(B, A) \mapsto (B G, G^{-1} A)$ that leaves $\Delta W$ unchanged while varying the parameter-norm cost $\|B\|_F^2 + \|A\|_F^2$ across $(0, \infty)$. Two questions arise for low-rank adaptation and adapter merging: what determines the minimum-norm gauge (and how much does rectangular SGD noise inflate it), and when do merged or negated adapters compose linearly inside gated MLP (`SwiGLU`) blocks?

1. **Balanced-Gram gauge optimality and variational nuclear norm.** A factorization $(B, A)$ minimizes $\|B\|_F^2 + \|A\|_F^2$ along its $\mathrm{GL}(r)$ orbit if and only if its Gram matrices balance: $B^\top B = A A^\top$. This global minimum equals $2\|\Delta W\|_*$, is unique up to $O(r)$ on full-column-rank factors, and sits inside an unbounded $\mathrm{GL}(r)$ orbit on which $\|B\|_F / \|A\|_F$ achieves every positive real ratio.
2. **Rectangular SGD aspect-ratio overhead.** At the rectangular isotropic-noise equilibrium $n B^\top B = m A A^\top$, rescaling by $\kappa^{1/4}$ ($\kappa = m/n$) restores balance and exposes an exact Frobenius excess
   $$\|B\|_F^2 + \|A\|_F^2 - 2\|\Delta W\|_* = \frac{(\sqrt{m} - \sqrt{n})^2}{\sqrt{mn}}\|\Delta W\|_*,$$
   which vanishes if and only if $m = n$ and equals exactly $+25\%$ on every $4:1$ Transformer FFN ($m = 4n$). Weight decay $\lambda > 0$ strictly pulls the stationary ratio toward $1$, interpolating between $1$ (zero noise) and $m/n$ (zero decay).
3. **Zero-leakage, rank-$r$ obstruction cap, and merged-circuit firewalls.** For an input set $X$, $B A X = 0 \iff A X = 0$ whenever $B$ has full column rank, and any rank-$r$ update shifts kernel/cokernel dimensions by at most $r$. Inside a bias-free unit-sum GLU block, a $W_d$-side LoRA adapter shifts the even symmetric bilinear matrix $M(x)$ linearly, leaves it untouched when orthogonal to the readout direction, and preserves eigenvectors when its perturbation stays below half the spectral gap.
4. **SwiGLU task-arithmetic negation paradox and cross-adapter jailbreak.** Negating a SwiGLU task vector ($\lambda = -1$) does not invert its quadratic gate-up interaction—it doubles the bilinear cross term $+2 w_d(\Delta w_g x)(\Delta w_u x)$ and can keep the exact nonlinear response strictly positive. Even two adapters that are Frobenius-orthogonal on all three matrices $(W_g, W_u, W_d)$ can flip a positive safety margin to $\le 0$ when summed. Isolating tasks on disjoint neuron slots and scaling only $W_d$ restores exact linearity for all $\lambda \in \mathbb{R}^E$; combining slot isolation with upstream residual projection annihilates drift on protected circuits.

## How the Proof Works

The gauge minimum reduces to a single trace identity:
$$\|B\|_F^2 + \|A\|_F^2 - 2\operatorname{tr}(S) = \|B - U S^{1/2}\|_F^2 + \|A - S^{1/2} V^\top\|_F^2$$
for any thin SVD $\Delta W = U S V^\top$, while local $\mathrm{GL}(r)$ variations via elementary shears $I + t E_{ij}$ and diagonal rescalings force every off-diagonal and diagonal entry of $B^\top B - A A^\top$ to vanish at any stationary point. Substituting $B^\top B = \kappa A A^\top$ into the balanced rescaling $(B \kappa^{-1/4}, \kappa^{1/4} A)$ turns the excess into $\frac{1}{2}(\sqrt{\kappa} + \kappa^{-1/2} - 2) = \frac{(\sqrt{\kappa}-1)^2}{2\sqrt{\kappa}}$ times the balanced cost, yielding $\frac{1}{4}$ at $\kappa = 4$.

For nonlinear merging, expanding $(W_d + \Delta W_d)(\mathrm{silu}((W_g + \Delta W_g) x) \odot (W_u + \Delta W_u) x)$ isolates the second-order gate-up product that scales as $\lambda^2$ instead of $\lambda$. Two explicit counterexamples pin down the exact failure modes:

- **Task negation fails to invert (`swiglu_task_arithmetic_negation_paradox`):** Take a single SwiGLU neuron with $f(\lambda) = \mathrm{silu}(2\lambda)\cdot \lambda$. Then $f(0) = 0$ and $f(1) = \frac{2}{1 + e^{-2}} > 0$, yet negating the task vector gives $f(-1) = \mathrm{silu}(-2)\cdot(-1) = \frac{2}{1 + e^2} > 0$, because both factors turn negative simultaneously.
- **Frobenius-orthogonal jailbreak (`frobenius_orthogonal_adapters_jailbreak_witness`):** On two neurons, set safety adapter $(w_g^s, w_u^s, w_d^s) = ((1,1), (2,2), (1,0))$ and capability adapter $(w_g^c, w_u^c, w_d^c) = ((-2,2), (-1,1), (0,0))$. All three pairwise inner products vanish, the capability adapter alone outputs $0$, and the safety adapter alone outputs $\frac{2}{1+e^{-1}} > 0$. Summing them sends neuron 0's gate from $+1$ to $-1$ and its up-projection from $2$ to $1$, flipping the combined output to $\mathrm{silu}(-1) = -\frac{1}{1+e} < 0$.

## Prior Art & Exact Scope

**Attribution.** The variational nuclear-norm characterization of low-rank matrix factorizations is due to Srebro, Rennie & Jaakkola (*NeurIPS* 2004); LoRA is due to Hu et al. (*ICLR* 2022); orthogonal subspace adaptation (O-LoRA) is due to Wang et al. (*EMNLP* 2023); the rectangular isotropic-noise SGD equilibrium $n B^\top B = m A A^\top$ is Theorem 4.1 of Ziyin, Wang, Li & Wu (*NeurIPS* 2024); even bilinear decompositions of bias-free GLU layers follow Pearce et al. (*ICLR* 2025); linear erasure and task-vector merging originate in Belrose et al. (*NeurIPS* 2023, LEACE), Ilharco et al. (*ICLR* 2023), Yadav et al. (*NeurIPS* 2023, TIES), and Yu et al. (*ICML* 2024, DARE).

**Exact scope.** The rectangular excess theorems take the stationary ratio $n B^\top B = m A A^\top$ as an algebraic hypothesis rather than deriving the stochastic differential equation of SGD. The bilinear circuit firewall covers the even quadratic part of a unit-sum GLU layer; odd higher-order `silu` terms are handled directly by the slot-isolated nonlinear theorems. Disjoint-slot compilation removes cross-task interference within the edited layer; upstream representation shifts still require null-space projection (`swiglu_alphaedit_safety_firewall_exact_invariance`).

## Research Context

Directly motivated by three live production-LLM findings on `Llama-3.1-8B` and `Mistral-7B`: (1) dense SwiGLU task-arithmetic negation ($W_{\text{base}} - \Delta W_{\text{inst}}$) suffered a $0.5318$ quadratic doubling ghost on `Llama-3.1-8B` L31, whereas $E = 4$ 64-slot readout-scaled specialists achieved $1.23 \times 10^{-12}$ exact $\lambda = -1$ negation error; (2) protecting 64 protocol slots in `Llama-3.1-8B-Instruct` L31 with the SwiGLU-AlphaEdit firewall collapsed Frobenius-orthogonal cross-adapter jailbreak drift from $31.52$ down to $2.03 \times 10^{-16}$ while retaining $96.88\%$ residual and $99.55\%$ slot DoF; and (3) rank-4 firewalled $W_{\text{down}}$ LoRA merging on `Mistral-7B` L31 achieved $3.469 \times 10^{-18}$ full-GLU drift on protected contrasts while shifting the target logit by $+2.1474$.

## Map to the Lean File

All results are mechanized in [LoRAGaugeOptimalityAndTaskArithmeticParadox.lean](./LoRAGaugeOptimalityAndTaskArithmeticParadox.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Balanced-Gram iff global minimum & $O(r)$ uniqueness | `balanced_gram_surplus_identity`, `balanced_gram_global_min`, `lora_optimal_iff_balanced_gram`, `balanced_gram_unique_orthogonal_of_fullColRank` |
| Variational nuclear norm & unbounded $\mathrm{GL}(r)$ orbit | `lora_nuclear_norm_variational_bound`, `lora_nuclear_norm_attained`, `lora_orbit_unbounded`, `lora_orbit_ratio_surjective` |
| Zero-leakage reduction & rank-$r$ kernel/cokernel caps | `lora_zero_leakage_iff_A_zero_leakage`, `lora_zero_leakage_gauge_invariant`, `lora_rank_r_H1_change_le`, `lora_rank_r_H0_change_le`, `lora_rank_r_obstruction_survives` |
| Rectangular excess, $+25\%$ $4:1$ FFN overhead & decay limits | `aspectOverhead_div`, `aspectOverhead_four`, `rectangular_equilibrium_exact_nuclear_excess`, `ffn_4to1_exact_quarter_overhead`, `weight_decay_strictly_reduces_penalty`, `stationaryRatio_tendsto_aspect_as_lam_zero`, `stationaryRatio_tendsto_one_as_noise_zero` |
| Merged GLU firewalls, orthogonal composition & spectral stability | `symBilinearMatrix_loraWd_firewall`, `symBilinearMatrix_loraWu_kerA_invariant`, `sequential_lora_zero_cross_interference`, `orthogonal_adapter_bilinear_disentanglement`, `lora_spectral_gap_eigenvector_stability`, `lora_firewall_zero_eigenvector_drift` |
| Task negation paradox, slot compiler & orthogonal jailbreak | `swiglu_task_arithmetic_negation_paradox`, `multi_task_bilinear_cross_interference_exact`, `slot_compiled_task_algebra_exact_all_real_lambda`, `frobenius_orthogonal_adapters_jailbreak_witness`, `two_adapter_swiglu_cross_interference_exact`, `swiglu_alphaedit_safety_firewall_exact_invariance` |
