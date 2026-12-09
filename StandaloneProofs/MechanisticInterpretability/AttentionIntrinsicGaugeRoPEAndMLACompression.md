# Attention Intrinsic Gauge, RoPE Commutant Collapse, MLA Absorption, and BOS Sink vs. RoPE Lag

## Problem & Main Results

Dot-product softmax attention $A_{ij} = \exp(L_{ij}) / \sum_k \exp(L_{ik})$ with $L = Q K^\top$ carries continuous gauge redundancies, positional-encoding constraints, and compression bottlenecks. This unit proves the exact algebraic invariants and obstructions governing four coupled mechanisms:

1. **Intrinsic log-attention interaction and 5-way rank-1 collapse.**
   - Two logit matrices $L, L'$ induce the same attention matrix $A$ if and only if they agree up to a query-dependent row shift, equivalently $L P_K = L' P_K$.
   - The doubly-centered log-attention matrix $C(A) = P_Q (\log A) P_K$ satisfies $C(A) = P_Q L P_K$, is invariant under row shifts, column (key-sink) biases, and $\mathrm{GL}(d_k)$ gauge maps $(Q, K) \mapsto (Q G, K G^{-\top})$, and equals the average of all $2 \times 2$ four-corner interactions $\Delta(L)_{i_1 i_2 j_1 j_2} = L_{i_1 j_1} - L_{i_1 j_2} - L_{i_2 j_1} + L_{i_2 j_2}$.
   - Five conditions are equivalent (`TFAE`): (i) $A$ has identical rows (rank-1 collapse), (ii) $L$ is additive $L_{ij} = r_i + c_j$, (iii) every $2 \times 2$ four-corner interaction of $\log A$ vanishes, (iv) every $2 \times 2$ square 1-cochain of $\log A$ is Hodge-exact, and (v) $C(A) = 0$. Any additive approximation to a $2 \times 2$ block incurs squared $L^2$ error at least $\Delta(L)^2 / 4$.
   - Appending a zero-value attention sink ($v_0 = 0$) with logit $b_0$ scales all real-token attention weights and the output vector radially by $(1 - A_{\mathrm{sink}}) \in (0, 1)$, preserving pairwise log-attention ratios and the sign of every homogeneous linear readout.

2. **RoPE commutant collapse and multi-axis $\mathrm{ComRoPE}$.**
   - On $m$ rotary $2$-planes with $\sin \theta_a \neq 0$ and pairwise distinct $\cos \theta_a$, the commutant of $R(\theta) = \bigoplus_a \mathrm{rot}_2(\theta_a)$ inside $\mathbb{R}^{2m \times 2m}$ collapses from $4m^2$ to $2m$ real dimensions: every off-diagonal $2 \times 2$ block vanishes and every diagonal block is conformal. Its invertible elements form a group isomorphic to $(\mathbb{C}^\times)^m$.
   - Position matrices $R : \mathbb{Z} \to \mathbb{R}^{d \times d}$ yield relative-offset inner products $\langle R(p)q, R(k)k' \rangle = \langle q, R(k-p)k' \rangle$ if and only if $R$ is an orthogonal homomorphism. A two-axis rotary map $R(p_1, p_2) = R_1(p_1) R_2(p_2)$ is relative-offset invariant if and only if $R_1(p_1)$ and $R_2(p_2)$ commute for all $p_1, p_2 \in \mathbb{Z}$.

3. **Lag-Fourier routing and context-scaling distortion (YaRN vs. PI).**
   - The RoPE logit at lag $\Delta p = p_q - p_k$ expands exactly as $\sum_r \bigl(A_r \cos(\Delta p\,\omega_r) + B_r \sin(\Delta p\,\omega_r)\bigr)$ with $A_r = q_r \cdot k_r$ and $B_r = q_{r,0} k_{r,1} - q_{r,1} k_{r,0}$, where $A_r^2 + B_r^2 = \|q_r\|_2^2 \|k_r\|_2^2$ is $\mathrm{SO}(2)$ gauge invariant.
   - Warping frequencies $\omega \mapsto \tilde\omega$ perturbs the logit at lag $\Delta p$ by at most
     $$\bigl\lvert K_{\tilde\omega}(\Delta p) - K_\omega(\Delta p) \bigr\rvert \le \sum_{r=1}^m \|q_r\|_2 \|k_r\|_2 \min\!\bigl(2,\, \lvert\Delta p\rvert \cdot \lvert\tilde\omega_r - \omega_r\rvert\bigr).$$
   - Preserving $\tilde\omega_r = \omega_r$ on active high-frequency planes (YaRN) produces zero lag distortion; uniform scaling (PI) destroys lag-$1$ induction planes.

4. **MLA absorption, decoupled-RoPE necessity, GQA wreath symmetry, and $H^1$ cap.**
   - In Multi-Head Latent Attention (MLA), both key up-projection $W_{UK}$ and value up-projection $W_{UV}$ absorb into $W_Q$ and $W_O$ with zero residual: $\langle W_Q q, W_{UK} c \rangle = \langle (W_{UK}^\top W_Q) q, c \rangle$ and $W_O \sum_t A_t W_{UV} c_t = (W_O W_{UV}) \sum_t A_t c_t$.
   - Pushing coupled RoPE uniformly past $W_{UK}$ forces $W_{UK}$ into the $2m$-DoF block-conformal commutant, forbidding cross-frequency mixing; decoupling $[\mathrm{NoPE} \mathbin{\|} \mathrm{RoPE}]$ restores exact absorption.
   - Shared-latent $\mathrm{GL}(d_c)$ transformations leave MLA logits, Hodge oscillation, and multi-head outputs invariant, and minimize Frobenius factor cost $\|W_{UKV}\|_F^2 + \|W_{DKV}\|_F^2$ if and only if $W_{UKV}^\top W_{UKV} = W_{DKV} W_{DKV}^\top$. Grouped-Query Attention (GQA) with $g$ KV groups of size $r$ is invariant under $(\mathrm{GL}(d_k))^g \times (\mathrm{GL}(d_v))^g$ and the wreath product $S_g \ltimes (S_r)^g$ of order $g!(r!)^g$. Regardless of head count, any shared-$d_c$ MLA layer has total OV rank $\le d_c$ and cannot reduce cellular-sheaf cohomology $\dim H^1(F)$ by more than $d_c$.

5. **BOS sink vs. RoPE lag dichotomy and pure-RoPE sink impossibility.**
   - Self-matching under RoPE pays the exact half-angle lag penalty $\langle R(p_q) q, R(p_k) q \rangle = \|q\|^2 - \delta$ where $\delta = 2 \sum_a \|q_a\|_2^2 \sin^2(\tau \omega_a / 2) \ge 0$.
   - Conditional needle mass and binary Product-of-Experts retrieval among context tokens are identically invariant to a BOS sink logit $b_0$, whereas any $\delta > 0$ strictly degrades both. Unconditional needle mass faces the hard sink ceiling $(1 + s)^{-1}$, and the joint cascaded horizon factors cleanly into sink and RoPE-lag taxes.
   - Adding a single $\omega = 0$ sink anchor yields an exact $(1 + r_c)$-dimensional compressed score alongside decoupled RoPE; by contrast, pure coupled RoPE with $\cos(\omega_a) < 1$ on every plane cannot represent any nonzero position-independent sink score.

## How the Proof Works

The RoPE commutant collapse and pure-RoPE sink impossibility both flow from the $2 \times 2$ Cayley–Hamilton identity $\mathrm{rot}_2(\theta)^2 = (2\cos\theta)\,\mathrm{rot}_2(\theta) - I_2$. If $M\,\mathrm{rot}_2(\phi) = \mathrm{rot}_2(\theta)\,M$, applying the identity twice yields $2(\cos\theta - \cos\phi)\,\mathrm{rot}_2(\theta)\,M = 0$, killing every off-diagonal block when $\cos\theta_a \neq \cos\theta_b$ and forcing diagonal blocks to commute with $\mathrm{rot}_2(\theta_a)$ ($\sin\theta_a \neq 0$), which identifies them with $\mathbb{C}$.

For the sink impossibility across arbitrary $m$ planes and arbitrary vectors $q, k$, telescoping $(I_2 - \mathrm{rot}_2(\theta)) \sum_{t=0}^{N-1} \mathrm{rot}_2(t\theta) k = k - \mathrm{rot}_2(N\theta) k$ bounds the partial sums $\lvert \sum_{t=0}^{N-1} f(t) \rvert \le C$ uniformly in $N$ whenever $\cos\omega_a < 1$ for every plane $a$. If $f(\Delta) = s$ for all $\Delta \in \mathbb{N}$, then $N \lvert s \rvert \le C$ for every $N$, forcing $s = 0$.

The balanced-Gram Frobenius optimality theorem proves sufficiency via the trace identity $\|B G\|_F^2 + \|G^{-1} A\|_F^2 = \|B\|_F^2 + \|A\|_F^2 + \|B(G - G^{-\top})\|_F^2$ when $B^\top B = A A^\top$, and proves necessity by probing diagonal scalings (matching diagonal Gram entries) and elementary shears $I + t E_{ij}$ (matching off-diagonal entries by nonnegativity of the quadratic form in $t$).

**Worked obstruction witnesses.**
- *Position Interpolation lag-1 collapse:* on a single rotary plane with $\omega_0 = \pi$, $q = (1, 0)$, and $k = (-1, 0)$, the $\Delta p = 1$ score is $+1$; uniform $2\times$ Position Interpolation ($\omega_{\mathrm{pi}} = \pi/2$) collapses this score to $0$.
- *MLA cross-frequency mixing obstruction:* the 2-plane matrix `crossPlaneMix` (with identity $(0,1)$ block and zeros elsewhere) fails to commute with $R(\omega)$ whenever $\cos\omega_0 \neq \cos\omega_1$, and admits no static absorbed matrix $M$ when $\cos\omega_0 \neq 1$.
- *Pure coupled RoPE sink failure:* at $\theta = \pi/2$ and $q = k = (1, 0)$, the scores at offsets $\Delta = 0, 1, 2$ are $(1, 0, -1)$, obeying $f(2) + f(0) = 2\cos(\pi/2)\,f(1) = 0$; any constant score $s$ across $\Delta \in \{0, 1, 2\}$ satisfies $2(1 - \cos\theta) s = 0$, forcing $s = 0$.

## Prior Art & Exact Scope

- **Attention geometry, GQA, and sinks:** H. Kim, G. Papamakarios & A. Mnih (ICML 2021); J. Ainslie et al. (EMNLP 2023); G. Xiao et al. (ICLR 2024); G. Birkhoff (1957), E. Hopf (1963), and E. Seneta (1981) for projective TV contraction.
- **RoPE, context scaling, and ComRoPE:** J. Su et al., *Neurocomputing* 568:127063, 2024 (arXiv:2104.09864, 2021); S. Chen et al. (PI, arXiv:2306.15595, 2023); B. Peng et al. (YaRN, ICLR 2024); H. Yu et al. (ComRoPE, CVPR 2025).
- **MLA and Decoupled RoPE:** DeepSeek-AI, *DeepSeek-V2* (arXiv:2405.04434, 2024).
- **Provenance:** Combines `Mechanization of Known Theorem`, `Conditional Reduction / Cross-Domain Bridge`, and `Exact Sharpening / Boundary Counterexample`.
- **Exact scope:** The commutant isomorphism and coupled-RoPE obstruction require $\sin\theta_a \neq 0$ and pairwise distinct $\cos\theta_a$; colliding frequencies admit larger off-diagonal intertwiners. Signed lag-contrast biclustering assumes block-separated lag-0 and lag-1 subcircuits. Zero-value sink radial scaling requires $v_{\mathrm{sink}} = 0$ and homogeneous linear readout; nonzero sink values add a translation term. The BOS-sink vs. RoPE-lag horizon formulas analyze idealized uniform-distractor and scalar filtering regimes over symbolic parameters, with no empirical training claims.

## Research Context

Motivated by auditing exact QK/OV attention gauge symmetries, multi-hop Rotary Position Embedding (RoPE) lag-Fourier circuits, and context-length extension distortion (YaRN vs. uniform Position Interpolation) directly from weights without prompts. On `Qwen2.5-1.5B` (L26 $\to$ L27) and `Llama-3.1-8B` (L30 $\to$ L31), two-hop $\mathrm{SO}(2)^{d_h/2}$-invariant lag-Fourier routing held to $1.39 \times 10^{-17}$ / $2.78 \times 10^{-17}$ gauge error with $2.64\times$ / $2.67\times$ head-pair selectivity, and the zero-prompt RoPE chord-distortion bound certified $100\%$ of heads while showing YaRN / `Llama-3.1` $8\times$ ramp scaling cuts local $\Delta p = 1$ induction logit distortion by $302.14\times$ (`Qwen2.5-1.5B`) and $592.67\times$ (`Llama-3.1-8B`) over uniform interpolation.

## Map to the Lean File

All declarations live in [AttentionIntrinsicGaugeRoPEAndMLACompression.lean](./AttentionIntrinsicGaugeRoPEAndMLACompression.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Softmax shift equivalence, doubly-centered $C(A)$ & $\mathrm{GL}(d_k)$ invariance | `rowSoftmax_eq_iff`, `rowSoftmax_eq_iff_rowCenter_eq`, `intrinsicInteraction_eq_centered_logits`, `intrinsicInteraction_shift_invariant`, `intrinsicInteraction_qk_gl_gauge_invariant` |
| 4-cycle Hodge exactness, $L^2$ floor & 5-way rank-1 collapse TFAE | `log_rowSoftmax_fourCorner_eq`, `log_rowSoftmax_square_exact_iff`, `log_rowSoftmax_square_l2_lower`, `rankOne_collapse_tfae`, `dobrushin_rowSoftmaxTemp_le_tanh_hodge` |
| Zero-value attention-sink radial ray scaling & readout sign invariance | `sink_mass_in_open_unit`, `sink_real_weight_scaled`, `sink_log_ratio_invariant`, `sink_output_radial_scaling`, `sink_linear_readout_sign_iff` |
| RoPE commutant collapse to $(\mathbb{C}^\times)^m$ & multi-axis ComRoPE equivalence | `rot2_sq`, `rot2_commutant_iff`, `rot2_intertwiner_zero`, `rope_commutant_block_conformal`, `ropeCommutant_finrank`, `ropeCommutantUnitsEquiv`, `relative_offset_iff_orth_hom`, `comrope_two_axis_iff_commute` |
| Lag-Fourier expansion, chord distortion bound & YaRN vs. PI | `rope_lag_fourier_cosine_sine_expansion`, `rope_fourier_amplitudes_rot2_gauge_invariant`, `lag0_vs_lag1_fourier_induction_separation_witness`, `rope_frequency_warp_lag_logit_distortion_bound`, `yarn_high_freq_planes_exact_lag_invariance`, `pi_destroys_lag1_induction_plane_witness`, `signed_two_hop_lag_contrast_biclustering_exact` |
| MLA key/value absorption, Decoupled-RoPE obstruction & restoration | `mla_key_weight_absorption`, `mla_value_weight_absorption`, `mla_multihead_absorption_residual_zero`, `coupled_rope_commutant_obstruction_iff`, `coupled_rope_static_matrix_iff`, `coupled_rope_frequency_mixing_impossible`, `decoupled_rope_exact_absorption` |
| MLA $\mathrm{GL}(d_c)$ & balanced-Gram optimality, GQA wreath symmetry, $H^1$ cap | `mla_shared_latent_gl_invariant`, `mla_shared_latent_balanced_gram_iff`, `gqa_continuous_gauge_invariant`, `gqa_wreath_group_card`, `gqa_wreath_permutation_invariant`, `mla_total_ov_finrank_le`, `mla_sheaf_cohomology_change_le`, `mla_sheaf_H1_obstruction_survives` |
| BOS sink vs. RoPE lag penalty, horizon factorization & pure-RoPE sink impossibility | `ropeMatrix_self_dot_eq_sub_lagPenalty`, `primacy_sink_conditional_needle_eq_contextBudget`, `primacy_sink_conditional_poe_eq_postSoftmaxPoEBudget`, `sinkRopeCascadedBudget_lt_of_ge_ceiling`, `sinkRopeCascadedHorizon_factorization`, `sink_mla_rope_decoupled_compression_exact`, `rot2_three_point_recurrence`, `coupled_rope_all_offsets_const_zero`, `pure_coupled_rope_witness_no_nonzero_sink` |
