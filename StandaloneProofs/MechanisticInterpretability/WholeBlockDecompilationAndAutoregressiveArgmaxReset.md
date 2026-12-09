# Whole-Block Decompilation, Multi-Chart Micro-Atlases, and Autoregressive Argmax Reset

## Problem & Main Results

This file proves exact algebraic, geometric, and simplicial-nerve certificates for distilling high-dimensional transformer blocks into low-width subcircuit micro-nets, gluing local charts across paths, and certifying multi-step autoregressive rollouts:

1. **Exact $(r + 1)$-width standard `RMSNorm` distillation and SwiGLU subcircuit covers.**
   For an $r$-dimensional orthonormal subspace basis $q_0, \dots, q_{r-1}$ in ambient width $D$, the Pythagorean decomposition $\|x\|^2 = \sum_{j < r} \langle q_j, x \rangle^2 + \|x - \Pi_q x\|^2$ lets us replace the $D$-dimensional input by the $(r + 1)$-vector $z = (\langle q_0, x \rangle, \dots, \langle q_{r-1}, x \rangle, \|x - \Pi_q x\|)$. With rescaled gain $\sqrt{D/(r+1)}$ and stabilization $\varepsilon' = \frac{D}{r+1}\varepsilon$, standard $(r + 1)$-width `RMSNorm` reproduces the ambient $D$-wide `RMSNorm` denominator and every in-subspace linear readout identically:
   $$\sqrt{\frac{\|z\|^2}{r + 1} + \varepsilon'} = \sqrt{\frac{D}{r + 1}}\sqrt{\frac{\|x\|^2}{D} + \varepsilon}.$$
   Omitting the single complement scalar $\|x - \Pi_q x\|$ causes a strict positive scale distortion whenever $x \notin \operatorname{span}(q)$. Combining this with SwiGLU subspace truncation yields three-term certified decision-region covers preserving the full simplicial nerve Betti spectrum (`subcircuit_micronet_three_term_betti_eq`).

2. **Whole-block GQA + SwiGLU decompilation.**
   For grouped-query attention (GQA), convex simplex weights give an exact head-pruning error bound (`gqa_attention_simplex_head_pruning_bound`), $(r + 1)$-width `RMSNorm` preserves query-key dot-product scores identically (with or without relative/RoPE bias), and softmax shift-invariance preserves pairwise logit margins, certifying both decision covers and identical simplicial Betti numbers across decompiled whole-block micro-nets.

3. **Directional affine tubes, low-rank Jacobian folding, glued tropical covers, and full-vocab pullback.**
   Propagating perturbations along directional affine tubes $\|\delta_{k+1}\| \le \alpha_k \|\delta_k\| + \beta_k + \rho_k \|v_k\|$ strictly beats worst-case scalar-Lipschitz tubes (`directional_vs_scalar_tube_separation_witness`). On any closed ball $\overline{B}(c_0, r_0)$ around an in-subspace anchor, the orthogonal complement stays bounded by $r_0$; low-rank Jacobian folding and subspace-split directional curvature bound multi-stage discrepancies. Segment-grid ball covers with adjacent nerve overlap glue local tropical ReLU lattice trees (`glued_tropical_reluLatticeTree_uniform_approx`), and full-depth final-`RMSNorm` pullback certifies strict argmax winners via a two-tier Cauchy vocabulary frontier.

4. **Multi-chart micro-atlases, speculative guards, isometric transplants, and autoregressive argmax reset.**
   An online speculative micro-atlas guard (`speculativeAtlasDispatch`) dispatches to the fast micro-net inside certified balls and provably falls back to the host network whenever $\|x - \Pi_q x\|$ exceeds every ball radius (`complement_norm_exceeds_implies_outside_ball`). Dual-target `Binary32` micro-net and `BF16` host active-cone flips are certified, cross-checkpoint isometric subspace transplants commute identically with $(r + 1)$-width `RMSNorm`, and discrete argmax quotient reset zeroes representation drift between consecutive autoregressive tokens (`discrete_argmax_quotient_reset_zero_perturbation`), yielding inductive multi-step sequence certification and protected-trajectory invariance under causal KV-cache propagation.

## How the Proof Works

The core of Part I is the identity $\sum_{j=0}^{r-1} \langle q_j, x \rangle^2 + \|x - \sum_{j=0}^{r-1} \langle q_j, x \rangle q_j\|^2 = \|x\|^2$, which makes the $(r + 1)$-coordinate squared Euclidean norm identically equal to $\|x\|^2$. Dividing by $r + 1$ instead of $D$ rescales the RMS denominator by $\sqrt{D/(r+1)}$, which cancels the gain rescaling in every linear readout.

**Concrete complement-channel distortion witness (`rmsnorm_missing_complement_scale_distortion`).** Take ambient width $D = 4$, a 1-dimensional subspace $q_0 = e_0$ ($r = 1$), $\varepsilon = 0$, and $x = (1, 1, 0, 0)$. Then $\|x\|^2 = 2$ and $\Pi_q x = (1, 0, 0, 0)$ with complement $\|x - \Pi_q x\| = 1$. Appending the complement channel gives $z = (1, 1)$ with $\|z\|^2 = 2 = \|x\|^2$, reproducing the ambient RMS scale $\sqrt{2/4} = 1/\sqrt{2}$ identically after $\sqrt{4/2} = \sqrt{2}$ gain rescaling. Dropping the complement channel replaces $\|x\|^2 = 2$ by $\|\Pi_q x\|^2 = 1$, distorting every normalized coordinate by a factor of $\sqrt{2}$.

In Part IV, because each autoregressive step feeds back the discrete winning token $y_t = \arg\max s(x_t)$ (rather than the continuous pre-argmax residual vector), certifying that micro-net and host agree on the strict winner $y_t$ resets the state discrepancy to zero at step $t + 1$ (`discrete_argmax_quotient_reset_zero_perturbation`), preventing exponential error accumulation across token horizons.

## Prior Art & Exact Scope

- **Normalization, attention, and gated blocks:** B. Zhang & R. Sennrich (2019, *NeurIPS*, RMSNorm); J. Ainslie et al. (2023, *EMNLP*, GQA); N. Shazeer (2020, SwiGLU).
- **Verification tubes, tropical compilation, and nerve Betti numbers:** H. Zhang et al. (2018, *NeurIPS*, CROWN); S. Gowal et al. (2018, IBP); G. Singh et al. (2019, *POPL*, DeepPoly); L. Zhang, G. Naitzat & L.-H. Lim (2018, *ICML*); P. Alexandroff (1928) & J. Leray (1945); B. Eckmann (1944); L.-H. Lim (2020, *SIAM Rev.*).
- **Distillation, speculative decoding, and editing:** C. Buciluǎ, R. Caruana & A. Niculescu-Mizil (2006, *KDD*); G. Hinton, O. Vinyals & J. Dean (2015); Y. Leviathan, M. Kalman & Y. Matias (2023, *ICML*); K. Meng et al. (2022, *NeurIPS*, ROME; 2023, *ICLR*, MEMIT).

**Exact scope.** Numerical quantization budgets ($\varepsilon_{\mathrm{b32}}, \varepsilon_{\mathrm{bf16}}, \Delta_{\mathrm{head}}, \eta_k$) are parameterized as explicit real upper bounds rather than bit-level IEEE-754 hardware rounding semantics. Exact $(r + 1)$-width `RMSNorm` reduction requires retaining the scalar complement norm $\|x - \Pi_q x\|$. The speculative guard certifies token agreement inside the covered ball union and deterministic fallback outside it without bounding micro-net accuracy during fallback. Autoregressive argmax reset applies to exact greedy argmax decoding, not stochastic sampling or beam search.

## Research Context

Directly motivated by compiling full-depth, closed-loop autoregressive Transformer trajectories into certified low-rank directional `binary32` micro-automata with zero silent divergence. On full **30-block `SmolLM2-135M`** ($49{,}152$ vocab, $\|M_{30}\| = 286.13$ vs. $10^{186.1}$ naive scalar product) and **24-block `Qwen2.5-0.5B`** ($151{,}936$ vocab, $\|M_{24}\| = 345.15$ vs. $10^{166.8}$ scalar), directional matrix-product composition ($M_{k+1} = J_k M_k$), rank-32 SVD Jacobian folding ($9.0\times$ / $14.0\times$ compression), two-tier Cauchy vocab screening ($99.994\%\text{--}100\%$ pruned), and the Discrete Argmax Quotient Reset Law certified $S = 3$ closed-loop BPE tokens (`" the capital of"` clearances $+1.003, +0.148, +1.774$; `" Paris. It"` clearances $+0.988, +0.718, +0.101$) at $r_0 = 10^{-8}$ with runtime out-of-chart host fallback.

## Map to the Lean File

All declarations live in [WholeBlockDecompilationAndAutoregressiveArgmaxReset.lean](./WholeBlockDecompilationAndAutoregressiveArgmaxReset.lean).

| Mathematical Result | Lean Declaration(s) |
| :--- | :--- |
| Pythagorean subspace-complement split & exact $(r+1)$-width `RMSNorm` distillation | `pythagorean_subspace_complement_norm_exact`, `standard_rmsnorm_width_reduction_scale_eq`, `standard_rmsnorm_width_reduction_readout_exact`, `rmsnorm_missing_complement_scale_distortion` |
| Distilled SwiGLU three-term cover & identical simplicial Betti spectrum | `swiglu_subspace_truncation_sq_bound`, `subcircuit_micronet_three_term_isCertifiedCover`, `subcircuit_micronet_three_term_betti_eq` |
| GQA simplex head-pruning, $(r+1)$-width QK scores, and whole-block Betti constancy | `gqa_attention_simplex_head_pruning_bound`, `gqa_compressed_rmsnorm_qk_score_exact`, `gqa_compressed_rmsnorm_qk_biased_score_exact`, `whole_block_decompiled_micronet_isCertifiedCover`, `whole_block_decompiled_micronet_betti_eq` |
| Directional affine tubes, scalar-tube separation, and low-rank Jacobian folding | `directional_affine_tube_pert_decomposition`, `directional_vs_scalar_tube_separation_witness`, `low_rank_jacobian_folded_stage_discrepancy_bound`, `subspace_split_directional_curvature_bound` |
| Segment-grid covers, glued tropical ReLU trees, and two-tier vocab pullback | `segment_grid_ball_cover_and_adjacent_nerve_overlap`, `glued_tropical_reluLatticeTree_uniform_approx`, `full_vocab_quotient_pullback_strictWinner`, `two_tier_cauchy_vocab_frontier_strictWinner` |
| Speculative micro-atlas guard, dual-precision flips, and isometric transplants | `complement_norm_exceeds_implies_outside_ball`, `speculative_atlas_guard_exact`, `dual_target_b32_micro_active_flip`, `dual_target_bf16_host_active_flip`, `cross_checkpoint_isometric_transplant_commutes` |
| Discrete argmax quotient reset & multi-step causal KV-horizon rollout | `discrete_argmax_quotient_reset_zero_perturbation`, `causal_kv_weighted_step_propagation_bound`, `inductive_multistep_autoregressive_rollout_exact_sequence`, `multistep_causal_trajectory_flip_and_protected_invariance` |
