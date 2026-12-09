# KL–Softmax Gibbs Duality, Condorcet DPO Holonomy, and InfoNCE Alignment–Uniformity

## Problem & Main Results

Log-linear policies, Bradley–Terry preference objectives, and contrastive InfoNCE losses all minimize a relative entropy against a reference measure or a uniform simplex. This module formalizes five connected exact identities and sharp quantitative ceilings on finite alphabets and Euclidean unit spheres:

1. **Gibbs / RLHF Variational Duality & Jeffreys Gain.**
   - For any strictly positive reference distribution $p_{\mathrm{ref}}$ on a finite alphabet $\iota$, reward vector $r : \iota \to \mathbb{R}$, and inverse temperature $\beta > 0$, the KL-regularized expected reward splits identically as
     $$\mathbb{E}_p[r] - \frac{1}{\beta} D_{\mathrm{KL}}(p \,\|\, p_{\mathrm{ref}}) = \frac{1}{\beta} \log Z(\beta r) - \frac{1}{\beta} D_{\mathrm{KL}}(p \,\|\, p^*),$$
     where $p^*(i) \propto p_{\mathrm{ref}}(i) e^{\beta r(i)}$ is the unique maximizer (`rlhf_kl_variational_identity`, `rlhf_kl_optimal_policy`).
   - The net expected reward gain of $p^*$ over $p_{\mathrm{ref}}$ equals $\frac{1}{\beta} J(p^*, p_{\mathrm{ref}})$, where $J(p, q) = D_{\mathrm{KL}}(p \,\|\, q) + D_{\mathrm{KL}}(q \,\|\, p)$ is the Jeffreys divergence (`rlhf_kl_jeffreys_reward_gain`).

2. **Sharp Elementary Pinsker & Output-Drift Ceilings.**
   - Every pair of probability distributions satisfies $2 \, d_{\mathrm{TV}}(p, q)^2 \le D_{\mathrm{KL}}(p \,\|\, q)$ (`pinsker_inequality`), with sharp constant $2$ witnessed by binary perturbations around $1/2$ (`pinsker_constant_sharp`).
   - For any KL-constrained RLHF policy with $D_{\mathrm{KL}}(p \,\|\, p_{\mathrm{ref}}) \le \varepsilon$, any scalar readout bounded in $[a, b]$ shifts by at most $(b - a)\sqrt{\varepsilon/2}$ (`kl_rlhf_scalar_readout_drift_ceiling`).

3. **DPO Partition Cancellation & Condorcet Hodge Obstructions.**
   - Along any prompt–completion pair $(y_1, y_2)$, the DPO log-ratio cancels $\log Z$ identically and recovers $\beta(r(y_1) - r(y_2))$ (`dpo_partition_cancellation`, `dpo_bradley_terry_logit_eq`). A preference table is Bradley–Terry representable if and only if its log-odds 1-cochain is Hodge-flat (`dpo_hodge_flat_iff_additive_reward`).
   - When empirical preferences carry nonzero Condorcet circulation, log-odds mean-squared error splits orthogonally into a gradient term and a cycle-holonomy floor (`dpo_onsager_housekeeping_pythagorean`, `dpo_onsager_housekeeping_floor`); every scalar-reward policy incurs a uniform $(r, \beta)$-independent Pinsker excess-risk lower bound (`condorcet_uniform_pinsker_excess_risk_floor`), and zero-error training on a spanning path of an $m$-cycle forces $m$-fold $L^2$ error concentration on the held-out closing edge (`heldOut_zero_train_risk_m_times_l2_concentration`).

4. **InfoNCE Alignment–Uniformity, Simplex-ETF Optimality & Welch Floor.**
   - InfoNCE splits identically into an alignment term and a log-sum-exp uniformity term sandwiched within $\log N$ of the tropical hard-negative margin (`infoNCELoss_eq_alignment_uniformity`, `infoNCELoss_tropical_sandwich`).
   - On $S^{d-1}$ with $N \le d + 1$ classes, the global minimum is attained if and only if class prototypes are aligned and form a Simplex Equiangular Tight Frame (ETF), strictly beating feature collapse (`infonce_global_min_iff_aligned_simplexETF`, `infonce_collapse_strictly_worse_than_etf`). When $N > d + 1$, no Simplex-ETF exists and the Welch coherence bound enforces a strict lower bound on worst-pair uniformity (`oversubscribed_simplexETF_impossible`, `infonce_oversubscribed_welch_coherence_floor`).

## How the Proof Works

The Gibbs and RLHF identities follow directly from the finite log-sum inequality ($\sum a_i \log(a_i/b_i) \ge (\sum a_i) \log(\sum a_i / \sum b_i)$) applied to $p$ and $p^*$, giving non-negativity and strict uniqueness of $D_{\mathrm{KL}}$ without calculus. Pinsker's inequality is proved from scratch in two steps: first establishing the binary lower bound $d_{\mathrm{KL}}(p \,\|\, q) \ge 2(p - q)^2$ via the elementary derivative of $f(p) = d_{\mathrm{KL}}(p \,\|\, q) - 2(p - q)^2$, then contracting general finite distributions onto the positive-excess event $A = \{i : p_i \ge q_i\}$ via the data-processing inequality of the log-sum bound. Sharpness of the constant $2$ is witnessed by symmetric binary perturbations around $1/2$.

For non-transitive preferences, the log-odds matrix decomposes on the complete graph into an exact coboundary $d\phi$ plus a divergence-free cycle residual, yielding an Onsager–Hodge Pythagorean identity. On a Rock–Paper–Scissors 3-cycle with pairwise win probability $p \in (1/2, 1)$ (concrete witness $p = 4/5$, where $\log(p/(1-p)) = \log 4$), every scalar Bradley–Terry model suffers a uniform Pinsker excess-risk floor independent of $(r, \beta)$, while fitting two of the three edges to zero training loss forces a probability reversal on the third held-out edge with $3\times$ squared-error concentration and excess risk at least $98/225$.

For InfoNCE, applying Jensen's inequality to the convex exponential in the denominator bounds the uniformity term by the mean off-diagonal inner product $\frac{1}{N(N-1)}\sum_{i \neq j} \langle u_i, u_j \rangle$. Because $\|\sum_i u_i\|^2 \ge 0$, that mean inner product is at least $-1/(N-1)$, with equality if and only if $\sum_i u_i = 0$ and every distinct pair shares $\langle u_i, u_j \rangle = -1/(N-1)$ (a Simplex-ETF). In the oversubscribed regime $N > d + 1$, the Gram-matrix rank bound forces $\max_{i \neq j} \lvert \langle u_i, u_j \rangle \rvert \ge \sqrt{(N - d)/(d(N - 1))}$ (Welch's bound), preventing Simplex-ETF attainment.

**Worked obstruction witness (Rock–Paper–Scissors 3-cycle).**
- Consider cyclic pairwise win probabilities $p = 4/5$ on $R \succ S \succ P \succ R$ (log-odds $\log 4$ per edge). Any Bradley–Terry scalar reward $r$ suffers a uniform $(r, \beta)$-independent Pinsker excess-risk floor (`rps_uniform_pinsker_floor_exact`).
- Fitting two edges to zero training loss forces $r(R) - r(P) = 2 \log 4$, reversing the held-out edge probability from $4/5$ to $1/17$ (`rps_heldOut_predicted_prob_reversal`), concentrating $3\times$ the minimum all-pair $L^2$ error (`rps_heldOut_all_pair_l2_three_times`), and guaranteeing held-out excess risk at least $98/225$ (`rps_heldOut_excess_risk_ge_98_over_225`).

## Prior Art & Exact Scope

- **Provenance:** `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge`.
- **Attribution:** Gibbs/Bregman duality builds on Bregman (1967), Nemirovski–Yudin (1983), Kakade (NeurIPS 2001), and Arora–Hazan–Kale (2012); elementary Pinsker follows Pinsker (1964), Csiszár (1967), and Kullback (1967); DPO follows Rafailov et al. (NeurIPS 2023); discrete Hodge preference cycles follow Eckmann (1944), Schnakenberg (1976), and Jiang–Lim–Yao–Ye (2011); InfoNCE alignment–uniformity, Neural Collapse Simplex-ETF, and the oversubscribed coherence floor build on Wang–Isola (ICML 2020), Papyan–Han–Donoho (PNAS 2020), and Welch (1974).
- **Exact Scope:** All probability identities are proved for finite discrete alphabets `Fintype ι` and exact real arithmetic (`ℝ`). The InfoNCE Simplex-ETF and Welch bounds apply to unit-normalized embeddings in finite-dimensional Euclidean space `ℝ^d` without stochastic mini-batch sampling noise or optimization dynamics.

## Research Context

This is a pure theoretical and structural formalization with no empirical model run; it was developed to establish exact KL-regularized Gibbs/RLHF softmax optimality, Jeffreys reward gain, sharp Pinsker scalar-readout drift ceilings, Condorcet non-transitive preference Hodge floors (including the Rock–Paper–Scissors `≥ 98/225` held-out excess-risk floor when no scalar reward exists), and InfoNCE alignment–uniformity, Simplex-ETF, and oversubscribed Welch coherence bounds.

## Map to the Lean File

Every declaration below lives in [KLSoftmaxGibbsDualityAndInfoNCEAlignmentUniformity.lean](./KLSoftmaxGibbsDualityAndInfoNCEAlignmentUniformity.lean).

| Mathematical Result | Lean Declaration(s) |
|---|---|
| Log-sum inequality, KL non-negativity, uniqueness & entropy cap | `log_sum_inequality`, `klDiv_nonneg`, `klDiv_eq_zero_iff`, `shannonEntropy_le_log_card` |
| Gibbs & RLHF variational identities, optimal policy & Jeffreys gain | `gibbs_variational_identity`, `softmax_unique_entropy_maximizer`, `rlhf_kl_variational_identity`, `rlhf_kl_optimal_policy`, `rlhf_kl_jeffreys_reward_gain` |
| Sharp elementary Pinsker inequality & RLHF scalar-readout drift ceiling | `binary_kl_ge_two_sq`, `pinsker_inequality`, `tvDist_le_sqrt_half_klDiv`, `kl_rlhf_output_drift_ceiling`, `kl_rlhf_scalar_readout_drift_ceiling`, `pinsker_constant_sharp` |
| DPO partition cancellation & 4-cycle Hodge flatness characterization | `dpo_log_ratio_eq`, `dpo_partition_cancellation`, `dpo_bradley_terry_logit_eq`, `dpo_fourCorner_eq`, `dpo_squareCycle_eq`, `dpo_hodge_flat_iff_additive_reward` |
| Condorcet Onsager–Hodge floor, uniform Pinsker floor & held-out $m$-cycle | `dpo_onsager_housekeeping_pythagorean`, `dpo_onsager_housekeeping_floor`, `condorcet_uniform_pinsker_excess_risk_floor`, `heldOut_false_eq_train_excess_risk_zero`, `heldOut_zero_train_risk_m_times_l2_concentration` |
| Concrete Rock–Paper–Scissors witness (reversal, $3\times$ $L^2$, $\ge 98/225$) | `rps_uniform_pinsker_floor_exact`, `rps_heldOut_predicted_prob_reversal`, `rps_heldOut_all_pair_l2_three_times`, `rps_heldOut_excess_risk_ge_98_over_225` |
| InfoNCE alignment–uniformity, KL identity & tropical sandwich | `infoNCELoss_eq_alignment_uniformity`, `symInfoNCELoss_eq_alignment_uniformity`, `infoNCEAnchor_eq_klDiv_oneHot`, `infoNCELoss_tropical_sandwich` |
| Simplex-ETF global optimality, collapse gap & oversubscribed Welch floor | `infonce_global_lower_bound`, `infonce_global_min_iff_aligned_simplexETF`, `infonce_etf_attained`, `infonce_collapse_strictly_worse_than_etf`, `oversubscribed_simplexETF_impossible`, `infonce_oversubscribed_welch_coherence_floor` |
