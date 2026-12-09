# Attention Circuit Composition, Induction Heads, Multi-Layer Path Algebra, and Residual Kraus Firewalls

## Problem & Main Results

Stacking attention blocks with residual skip connections and bilinear (or even-part unit-sum GLU) MLPs creates $2^L$ virtual attention paths across depth $L$ and $4^L$ pairwise cross-path quadratic interactions. This unit formalizes the exact circuit composition algebra, depth-1 vs. depth-2 induction separation, cross-sublayer routing invariants, and an $O(L)$ Kraus-channel certificate covering all $4^L$ paths without exponential enumeration:

1. **2-layer composition algebra and arbitrary-depth $2^L$-path expansion.**
   - Two residual attention layers expand with zero residual into 4 paths (direct skip, Layer-1, Layer-2, and virtual head $A_2 A_1$ with $W_{OV}^{(1)} W_{OV}^{(2)}$), invariant under independent per-head $\mathrm{GL}(d_v)$ gauge maps.
   - Across depth $L$, `stackOut` expands exactly as $\sum_{S \subseteq \{0,\dots,L-1\}} A_S X_0 \, W_{OV,S}$ over all $2^L$ active-layer subsets $S$.
   - Each virtual path satisfies the submultiplicative Birkhoff–Dobrushin–Hodge bound
     $$\tau(A_S) \le \prod_{\ell \in S} \tanh\!\left(\frac{\beta_\ell \Omega(L_\ell)}{4}\right),$$
     giving exponential decay in path length $\lvert S \rvert$ and immediate rank-1 collapse whenever any active layer is Hodge-flat ($\Omega(L_\ell) = 0$).
   - Conversely, the empty skip path ($S = \emptyset$) blocks global rank collapse: under $c/L$ residual scaling with $c < \log 2$, token diameter retains at least $(2 - e^c)\,\mathrm{diam}(X_0) > 0$ uniformly at every depth $L \ge 1$.
   - The Layer-2 QK logit matrix splits cleanly into 4 bilinear terms (direct, Q-composition, K-composition, and QK-composition), reducing to pure K-composition when the query projection annihilates the Layer-1 write subspace.

2. **Depth-1 impossibility vs. Depth-2 $O(\log T)$ separation for in-context induction.**
   - On the swapped-predecessor pair `[A, B, C, D, A]` vs. `[C, B, A, D, A]` (and padded contexts of any length $T \ge 5$), every 1-layer content-only multi-head softmax layer produces identical outputs (prefix-permutation invariance), and every 1-layer arbitrary-position single-head softmax layer with orthonormal vocabulary readout fails to simultaneously rank $B > D$ on the first context and $D > B$ on the second.
   - A constructive finite-temperature $(\beta_1, \beta_2)$ 2-layer K-composition induction head achieves exact effective margin $\Delta_{\mathrm{eff}} = \Delta_{\mathrm{tok}}(1 - 2\varepsilon_1)$, exact closed-form Layer-2 logits and full softmax row, strict `argmax` copying for $\beta_1 > \log(3(T-1))/\Delta_{\mathrm{pos}}$ and $\beta_2 > 2\log(T-1)/\Delta_{\mathrm{tok}}$, and arbitrary $\varepsilon$-copying at $O(\log(T/\varepsilon))$ sharpness.

3. **Head-conditioned cross-sublayer routing and zero-ghost slot transplant.**
   - Summing head-conditioned bilinear routing matrices across heads satisfying the Parseval frame condition $\sum_h O_h O_h^\top = c I_d$ erases per-head block localization completely; conditioning on individual heads preserves $O(d_h)$ value-basis and softmax-shift gauge invariance.
   - Replacing a disjoint subset $P$ of MLP slots with $r_s$ grafted neurons produces exact zero cross-slot ghost error and shifts the output purely by the grafted-minus-vacated difference.

4. **Attention-to-Bilinear-MLP composition, 2-position Möbius synergy, and $O(L)$ Kraus firewall.**
   - Composing a residual attention block with a symmetric quadratic readout $x^\top H x$ (or the antipodal even part of any bias-free unit-sum GLU $\psi(z) + \psi(-z) = 1$) gives an exact 3-term single-layer expansion and an exact $4^L$-term depth-$L$ expansion over $(S_1, S_2)$, invariant under per-layer $\mathrm{GL}(d_v)$ and GLU neuron rescaling.
   - The 2-position discrete Möbius synergy $\Delta_{p,q} f$ vanishes identically for both pure linear attention and positionwise MLPs, but equals $2 A_{ip} A_{iq}\,\delta_p^\top (W_{OV}^\top H W_{OV}) \delta_q$ for Attention-to-Bilinear-MLP composition.
   - Deep cross-path variation decays exponentially in total active depth $\lvert S_1 \rvert + \lvert S_2 \rvert$, whereas a positive-definite skip floor persists uniformly under $c/L$ scaling.
   - Iterating the 2-branch residual Kraus channel $\Phi_\ell(M) = M + W_\ell^\top M W_\ell$ computes the exact sum of all $2^L$ diagonal path pullbacks in $O(L)$ matrix operations (`resKraus_pullbackChain_eq_sum_diag_pathBilinear`). For any symmetric idempotent perturbation projector $P$ and positive semidefinite readout $H = B^\top B$, the single scalar $\mathrm{tr}(P\,\Phi_{\mathrm{chain}}(H))$ equals $\sum_S \|B W_S^\top P\|_F^2$: it vanishes if and only if all $4^L$ cross-path terms vanish and every perturbation $X_0 \mapsto X_0 + Z P$ produces zero readout drift. When $\mathrm{tr}(P\,\Phi_{\mathrm{chain}}(H)) \le \varepsilon$, the coherent $4^L$-path Frobenius sum and trace obey the sharp bound $2^L \varepsilon$.

## How the Proof Works

Induction impossibility uses two one-line symmetries. Swapping positions $0$ and $2$ maps `[A, B, C, D, A]` to `[C, B, A, D, A]` while fixing the query at position $4$, so any content-only multi-head attention layer outputs the exact same vector on both contexts. For single-head positional attention with orthonormal readout, the logits of $B$ (at position $1$) and $D$ (at position $3$) depend only on `(query, pos, token)`, which are identical across both contexts; hence the ordering of $\exp(\beta\,\mathrm{score}(A, 1, B))$ vs. $\exp(\beta\,\mathrm{score}(A, 3, D))$ cannot reverse. In two layers, Layer 1 routes each position $t > 0$ to $t - 1$ with leakage $\varepsilon_1 = (T - 1) / ((T - 1) + e^{\beta_1 \Delta_{\mathrm{pos}}})$; Layer 2 matches the query $A$ against the shifted state, losing at most $2\varepsilon_1$ of the token gap $\Delta_{\mathrm{tok}}$ and driving needle mass above $1/2$ once $\beta_2 \Delta_{\mathrm{eff}} > \log(T - 1)$.

The $O(L)$ Kraus firewall reduces exponential path verification to Hilbert–Schmidt positivity. Factoring $H = B^\top B$ rewrites each projected cross-path matrix as $P H_{S_1, S_2} P = F_{S_1}^\top F_{S_2}$ where $F_S = B W_S^\top P$. Summing the traces of diagonal terms gives $\mathrm{tr}(P\,\Phi_{\mathrm{chain}}(H)) = \sum_S \|F_S\|_F^2$. By Cauchy–Schwarz, $\sum_{S_1, S_2} \|F_{S_1}^\top F_{S_2}\|_F \le (\sum_S \|F_S\|_F)^2 \le 2^L \sum_S \|F_S\|_F^2 = 2^L \varepsilon$; at $\varepsilon = 0$, every $F_S$ vanishes identically, annihilating all $4^L$ coherent cross-paths at once.

**Worked tightness and order-sensitivity witnesses.**
- *Zero-slack $2^L \varepsilon$ saturation:* on $\mathbb{R}^2$ with projector $P = \mathrm{diag}(1, 0)$, identity stack $W_\ell = I_2$, and $B = c P$, the Kraus trace is $\varepsilon = 2^L c^2$, while the $4^L$-path Frobenius sum, coherent trace, and unit-row perturbation readout all equal $2^L \varepsilon = 4^L c^2$ with zero slack for every $L \in \mathbb{N}$.
- *Exact zero-drift firewall:* with $W_\ell = \mathrm{diag}(1, 2)$ and $B = \mathrm{diag}(0, 1)$, the Kraus trace is $0$ for every depth $L$, certifying exact readout invariance under $X_0 \mapsto X_0 + Z P$ for every attention pattern sequence $A$.
- *Layer-order non-commutativity:* the 2-layer stack $W_0 = \bigl(\begin{smallmatrix} 0 & 1 \\ 0 & 0 \end{smallmatrix}\bigr)$, $W_1 = \mathrm{diag}(1, 2)$ gives strictly different Kraus pullbacks on $\mathrm{diag}(0, 1)$ when reversed, proving layer ordering is load-bearing.

## Prior Art & Exact Scope

- **Transformer circuits, virtual heads, and induction heads:** N. Elhage et al., *A Mathematical Framework for Transformer Circuits* (2021); C. Olsson et al., *In-context Learning and Induction Heads* (arXiv:2209.11895, 2022).
- **MLP key–value and bilinear circuits:** M. Geva et al. (EMNLP 2021); N. Shazeer (arXiv:2002.05202, 2020); M. T. Pearce, T. Dooms, A. Rigg, J. M. Oramas & L. Sharkey (ICLR 2025).
- **Attention rank collapse and Dobrushin/Birkhoff contraction:** Y. Dong, J.-B. Cordonnier & A. Loukas (ICML 2021); X. Wu, A. Ajorlou, Z. Wu & A. Jadbabaie (NeurIPS 2024); R. L. Dobrushin (1956), G. Birkhoff (1957), and E. Hopf (1963).
- **Kraus channel duality:** K. Kraus, *Ann. Phys.* 64(2):311–335, 1971, and LNP 190, Springer, 1983.
- **Provenance:** `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Exact scope:** 1-layer positional impossibility targets arbitrary-position *single-head* attention and arbitrary-width *content-only* multi-head attention; multi-head positional attention whose width scales with $T$ can memorize position-specific templates for bounded $T$. The multi-layer path, Möbius synergy, and Kraus firewall theorems analyze fixed or externally supplied attention pattern sequences $A$ and bias-free unit-sum gates $\psi(z) + \psi(-z) = 1$; dynamic attention-pattern reweighting from upstream perturbations requires separate QK firewalling.

## Research Context

Motivated by live audits of two-layer induction-head copying cascades and head-conditioned Attention-to-MLP routing ($M_v = W_{\mathrm{OV}}^\top H_v W_{\mathrm{OV}}$) across production checkpoints. On `Mistral-7B-Instruct-v0.3` and `gpt2-xl`, the 2-layer K-composition cascade isolated concrete induction circuits (`Mistral-7B` L11H17 $\to$ L12H6 achieving $92.54\%$ copying probability, $+3.46$ margin; `gpt2-xl` L15H19 $\to$ L20H0 at $88.90\%$, $+2.84$ margin), while Attention-to-MLP routing across all 32 `Mistral-7B` L31 heads held to $1.741 \times 10^{-17}$ $\mathrm{GL}(128)$ gauge error with $42.92\times$ head specialization (heads H3 and H0 carrying $98.48\%$ of Frobenius energy) and $2.65\times$ enrichment on `Llama-3.1-8B` L31.

## Map to the Lean File

All declarations live in [AttentionCircuitCompositionInductionHeadsAndPathAlgebra.lean](./AttentionCircuitCompositionInductionHeadsAndPathAlgebra.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| 2-layer 4-term path expansion, $\mathrm{GL}(d_v)$ invariance & virtual-head Hodge bound | `twoLayer_path_expansion_exact`, `twoLayer_path_ov_gl_gauge_invariant`, `virtualHead_dobrushin_hodge_contraction`, `virtualHead_diam_hodge_contraction` |
| 4-term Q/K/V-composition bilinear split & pure K-composition reduction | `qk_composition_four_term_exact`, `qk_composition_head_expansion`, `qk_composition_gl_dk_gauge_invariant`, `qk_composition_pure_k_comp_of_annihilated_q` |
| Depth-$L$ $2^L$-path expansion, exponential path decay & skip anti-collapse floor | `transformer_L_layer_path_expansion`, `virtualPath_dobrushin_hodge_bound`, `virtualPath_dobrushin_exp_decay_in_length`, `skip_path_prevents_rank_collapse`, `skip_residual_scaling_uniform_anti_collapse` |
| Depth-1 induction impossibility vs. Depth-2 $O(\log T)$ separation & exact row | `one_layer_content_multihead_induction_impossible`, `one_layer_positional_attention_induction_impossible`, `one_layer_induction_impossible_general_len`, `kCompLogit_effective_margin`, `two_layer_induction_log_T_argmax_cert`, `two_layer_induction_eps_copy_cert`, `depth1_vs_depth2_induction_separation`, `two_layer_induction_exact_margins_and_full_row` |
| Parseval head-sum erasure, routing gauge invariance & zero-ghost slot transplant | `isotropic_head_sum_erases_block_routing`, `disjoint_two_head_block_erasure_witness`, `head_conditioned_routing_value_orth_and_softmax_quotient_invariant`, `transplanted_subcircuit_zero_ghost_and_margin_shift` |
| Single-layer & $4^L$ Attention-to-Bilinear-MLP expansion & Möbius synergy | `attnBilinear_three_term_expansion`, `attn_glu_even_three_term_expansion`, `attnBilinear_mobiusSynergy2_exact`, `linear_attention_mobiusSynergy2_zero`, `single_token_mlp_mobiusSynergy2_zero`, `stackBilinear_two_pow_L_expansion`, `stackBilinear_glu_even_expansion` |
| Cross-path Dobrushin–Hodge decay vs. positive-definite skip bilinear floor | `pathPair_cross_variation_exp_decay_in_total_depth`, `skip_connection_bilinear_anti_collapse_floor`, `skip_residual_scaling_uniform_bilinear_floor` |
| $O(L)$ Residual Kraus $4^L$-path firewall, $2^L\varepsilon$ tightness & order witness | `resKraus_pullbackChain_eq_sum_diag_pathBilinear`, `resKraus_pushforwardChain_eq_sum_pathOV_conj`, `resKraus_trace_zero_iff_all_four_pow_cross_paths_zero`, `resKraus_trace_zero_implies_stackBilinearReadout_invariant`, `resKraus_eps_leakage_four_pow_frob_sum_bound`, `resKraus_eps_leakage_readout_drift_bound`, `tight_four_pow_frob_sum_eq`, `firewall_witness_readout_invariant`, `noncommOV_pullbackChain_ne_reversed` |
