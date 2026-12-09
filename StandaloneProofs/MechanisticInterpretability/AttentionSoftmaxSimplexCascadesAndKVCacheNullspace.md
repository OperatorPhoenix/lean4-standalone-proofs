# Softmax Simplex Geometry, GQA Merge Ghosts, Long-Context Cascades, and KV-Cache Nullspace Firewalls

## Problem & Main Results

This unit brings together six exact analytic and linear-algebraic theorems governing softmax sensitivity on the probability simplex, multi-layer attention contraction, grouped-query adapter merging, long-context retrieval dilution, multi-head redundancy cliffs, and autoregressive KV-cache isolation:

1. **Softmax covariance Jacobian, Popoviciu ceiling, and sharp $1/2$-Lipschitz law.**
   - The softmax Jacobian $J_p = \mathrm{Diag}(p) - p p^\top$ satisfies $u^\top J_p v = \mathrm{Cov}_p(u, v)$, is symmetric positive semidefinite with $v^\top J_p v = \mathrm{Var}_p(v)$, and has exact kernel $\ker J_p = \mathrm{span}\{\mathbf{1}\}$ on the interior of the simplex.
   - Popoviciu's inequality $\mathrm{Var}_p(v) \le \frac{1}{4}\mathrm{osc}(v)^2$ and Cauchy–Schwarz give $\lVert J_p v \rVert_1 \le \frac{1}{2}\mathrm{osc}(v)$. Integrating along $t \mapsto z + t(z' - z)$ yields the global sharp bounds
     $$\lVert \mathrm{softmax}(z') - \mathrm{softmax}(z) \rVert_1 \le \tfrac{1}{2}\mathrm{osc}(z' - z) \le \lVert z' - z \rVert_\infty.$$
   - Neither constant ($1/2$ for oscillation, $1$ for $\ell_\infty$) can be strictly improved: on $\mathrm{Fin}\,2$, $\lVert \mathrm{softmax}(t, 0) - \mathrm{softmax}(0, 0) \rVert_1 = \tanh(t/2)$.

2. **Dobrushin ergodicity and iterated softmax rank collapse.**
   - The Dobrushin coefficient $\tau(A) = \max_{i,i'} d_{\mathrm{TV}}(A_i, A_{i'}) = 1 - \min_{i,i'} \sum_j \min(A_{ij}, A_{i'j})$ satisfies $\tau(A) < 1$ for every finite-logit row-softmax matrix, vanishes if and only if all rows agree, and is submultiplicative: $\tau(AB) \le \tau(A)\tau(B)$.
   - In any real normed space, $\mathrm{diam}(A V) \le \tau(A)\,\mathrm{diam}(V)$; iterating pure row-softmax attention contracts token diameter exponentially as $\tau(A)^L \to 0$ and contracts linear readout logit spread identically.

3. **GQA merge ghosts and sequence-length-independent softmax warranty.**
   - Two pairwise-orthogonal QK adapters with zero standalone logit shifts still produce a nonzero bilinear cross-term when merged linearly; conversely, assigning output-value edits to disjoint query-head subsets separates $W_O W_V$ additively with zero ghost terms.
   - Under uniform entrywise logit perturbation $\lvert z'_s - z_s \rvert \le \varepsilon$ and $\lVert v_s \rVert \le M_v$, the softmax output shifts by at most $(e^{2\varepsilon} - 1) M_v$, independent of context length $T$.

4. **Long-context needle dilution, $\beta(N) = c \log N$ phase transition, sink margin split, and Fano bound.**
   - With needle-over-distractor gap $\Delta$, worst-case needle mass is $b(N, \beta, \Delta) = \bigl(1 + (N - 1)e^{-\beta\Delta}\bigr)^{-1}$ (attained at uniform distractors), requiring $\beta\Delta \ge \log(N - 1) + \log\frac{b}{1-b}$ and tending to $0$ at any fixed $\beta$.
   - Under $\beta(N) = c \log N$, needle mass undergoes an exact 3-way trichotomy as $N \to \infty$: $0$ for $c\Delta < 1$, $1/2$ for $c\Delta = 1$, and $1$ for $c\Delta > 1$.
   - Appending a zero-value attention sink leaves linear readout sign, class share, condition number $\kappa$, and relative flip radius $r^* = 1/\kappa$ identically invariant while contracting absolute margin strictly by $(1 - A_{\mathrm{sink}})$, opening an explicit additive flip window.
   - Exact Shannon maximum entropy and Fano concentration bound $H(p) \le H_2(p_{i_0}) + (1 - p_{i_0})\log(N - 1)$ convert needle concentration directly into attention entropy collapse.

5. **Cascaded multi-head horizons and the redundancy-cliff paradox.**
   - An $n$-stage distractor-filtering cascade with stage factors $\rho_i \in (0, 1)$ multiplies distractor capacity $T_{\mathrm{crit}} - 1$ by $\prod_i \rho_i^{-1}$, while $K$ parallel additive-logit heads raise the capacity factor exponentially from $e^{\beta\Delta}$ to $e^{K\beta\Delta}$.
   - Backup heads and cascades strictly widen the silent pre-failure corridor $T_{\mathrm{fail}}^{(L)} - T_{\mathrm{cap}}^{(1)}$ while steepening the transition cliff: parallel margin slope scales as $-K/2$, binary Product-of-Experts probability slope scales as $-K/4$, and $L$-stage logistic gain cascades sharpen slope exponentially as $g^L$. Lower-layer monitoring obeys the strict 3-horizon order $T_{\mathrm{cap}}^{(1)} < T_{\mathrm{cap}}^{(L)} < T_{\mathrm{fail}}^{(L)}$.

6. **Autoregressive KV-cache nullspace firewalls and joint vocab-slot transplants.**
   - Any residual-stream edit $\delta h = W_{d,\mathrm{sub}} a$ with $W_K W_{d,\mathrm{sub}} = 0$ and $W_V W_{d,\mathrm{sub}} = 0$ leaves every future Key and Value cache coordinate identically unchanged.
   - Across $H_{\mathrm{hor}}$ downstream GQA/MLA layers with KV dimension $d_{\mathrm{kv}}$, the simultaneous KV-nullspace $N_{\mathrm{kv}} = \bigcap_m (\ker K_m \cap \ker V_m)$ has dimension at least $d - 2 H_{\mathrm{hor}} d_{\mathrm{kv}}$.
   - Transplanting $r_s$ SwiGLU neurons into vacated terminal-layer slots (alone or jointly with protocol unembedding rows $S_{\mathrm{proto}}$) certifies strict turn-termination flips ($v_{\mathrm{eot}} > v_{\mathrm{alt}}$) whenever $\mathrm{deficit} + B_{\mathrm{tail}} < \mathrm{gain}$, while preserving untouched vocabulary margins explicitly.

## How the Proof Works

The $1/2$-Lipschitz softmax law avoids matrix-norm looseness by fixing the signs $s_i = \mathrm{sgn}(\mathrm{softmax}(z')_i - \mathrm{softmax}(z)_i)$, defining the scalar path $g(t) = \sum_i s_i\,\mathrm{softmax}(z + t(z' - z))_i$, and applying the mean-value theorem on $[0, 1]$. At the intermediate point $c \in (0, 1)$, $\lVert \mathrm{softmax}(z') - \mathrm{softmax}(z) \rVert_1 = g'(c) \le \lVert J_{p(c)}(z' - z) \rVert_1 \le \sqrt{\mathrm{Var}_{p(c)}(z' - z)} \le \frac{1}{2}\mathrm{osc}(z' - z)$.

The $O(1)$-in-$T$ perturbation bound is purely algebraic: $\lvert z'_s - z_s \rvert \le \varepsilon$ gives $e^{-\varepsilon} Z \le Z' \le e^\varepsilon Z$ for the partition sums, sandwiching every perturbed weight inside $[e^{-2\varepsilon}\alpha_s, e^{2\varepsilon}\alpha_s]$. Since $1 - e^{-2\varepsilon} \le e^{2\varepsilon} - 1$, summing $\lvert \alpha'_s - \alpha_s \rvert \lVert v_s \rVert$ factors out $\sum_s \alpha_s = 1$ with no $T$-dependence.

The multi-horizon KV-nullspace dimension bound inducts over layers using rank-nullity ($\dim \ker K_m \ge d - d_{\mathrm{kv}}$, $\dim \ker V_m \ge d - d_{\mathrm{kv}}$) and the subspace intersection identity $\dim(A \cap B) \ge \dim A + \dim B - d$.

**Worked obstruction and non-vacuity witnesses.**
- *GQA QK linear-merge ghost:* $dq_1 = (1, 0), dk_1 = (0, 1)$ and $dq_2 = (0, 1), dk_2 = (1, 0)$ satisfy $dq_1 \cdot dk_1 = dq_2 \cdot dk_2 = dq_1 \cdot dq_2 = dk_1 \cdot dk_2 = 0$, yet $(dq_1 + dq_2) \cdot (dk_1 + dk_2) = 2 \neq 0$.
- *Unprojected vs. firewalled KV edit:* with unembedding direction $W_U = (1, 0)$ and value projection $W_V = (1, 1)$, the raw edit $\delta h_{\mathrm{raw}} = (1, 0)$ writes $+1$ to $W_U$ but pollutes $W_V \cdot \delta h_{\mathrm{raw}} = 1 \neq 0$; the nullspace-projected edit $\delta h_{\mathrm{fw}} = (1, -1)$ achieves the same readout shift $W_U \cdot \delta h_{\mathrm{fw}} = 1$ with $W_V \cdot \delta h_{\mathrm{fw}} = 0$.
- *Early-warning cascade witness:* at $\beta = 2, \Delta = 1$ with two stages $\rho_1 = \rho_2 = 1/2$, there is an integer context length $T \ge 2$ where the single-head budget has already fallen below $3/4$ while the cascaded budget remains strictly above both $3/4$ and $1/2$.

## Prior Art & Exact Scope

- **Probability, information theory, and Markov contraction:** T. Popoviciu, *Mathematica (Cluj)* 9:129–145, 1935; R. M. Fano, MIT 6.574 notes, 1952; R. L. Dobrushin, *Theory Probab. Appl.* 1(1,4), 1956; G. Birkhoff (1957), E. Hopf (1963), and E. Seneta (1981).
- **Attention Lipschitz geometry, GQA, MLA, sinks, and circuits:** N. Shazeer (arXiv:2002.05202, 2020); H. Kim, G. Papamakarios & A. Mnih (ICML 2021); N. Elhage et al. (2021); M. Geva et al. (EMNLP 2021); C. Olsson et al. (2022); J. Ainslie et al. (EMNLP 2023); G. Xiao et al. (ICLR 2024); DeepSeek-AI (arXiv:2405.04434, 2024).
- **Provenance:** `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample` + `Mechanization of Known Theorem`.
- **Exact scope:** The softmax Lipschitz and $O(1)$-in-$T$ warranties bound output drift from pre-softmax logit perturbations; dot-product attention is not globally Lipschitz in unbounded raw inputs. Iterated rank collapse applies to pure row-stochastic attention chains $A_0 \cdots A_{L-1} V$, not full Transformers with skip connections and MLPs. Parts IV–V model scalar worst-case needle-vs-distractor margins and uniform scalar filtering stages rather than multi-token semantic interference. KV-nullspace non-pollution certifies linear maps $K_m, V_m$ acting directly on $h + \delta h$; earlier-layer edits must be composed with intervening nonlinearities separately.

## Research Context

Motivated by three real LLM phenomena: long-context attention dilution and multi-layer retrieval rescue, sequence-length-independent Softmax simplex perturbation certification, and zero-drift KV-cache editing in Grouped-Query Attention (GQA). On `Mistral-7B`, competing-key vault prompts reproduced the Redundancy Cliff Paradox (L12H6 locked out at $0.0531$ while upper L18 restored `▁Paris` at $0.8638$). On `Llama-3.1-8B` (L30 $\to$ L31) and `Qwen2.5-1.5B` (L25 $\to$ L26, L27), projecting grafted slots into the multi-horizon GQA KV-cache nullspace collapsed downstream KV drift from $0.4837 \to 1.76 \times 10^{-15}$ ($50.0\%$ exact DoF retained) and $17.3723 \to 5.69 \times 10^{-14}$ ($33.33\%$ exact 2-layer DoF retained), while joint 3-row unembedding + 64-slot `bf16` grafting flipped raw `Llama-3.1-8B` Base onto the end-of-turn token ($-0.018 \to +1.084$, $2.71 \times 10^{-12}$ ghost).

## Map to the Lean File

All declarations live in [AttentionSoftmaxSimplexCascadesAndKVCacheNullspace.lean](./AttentionSoftmaxSimplexCascadesAndKVCacheNullspace.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Softmax Jacobian covariance, PSD, $\ker J_p = \mathrm{span}\{\mathbf{1}\}$ & Popoviciu ceiling | `softmaxJacobian_bilinear_eq_cov`, `softmaxJacobian_quad_eq_var`, `softmaxJacobian_psd`, `softmaxJacobian_ker_iff`, `popoviciu_var_le_osc`, `popoviciu_var_attained` |
| Sharp $1/2$-oscillation & $1$-$\ell_\infty$ softmax Lipschitz laws + sharpness witnesses | `softmaxJacobian_l1_le_half_osc`, `hasDerivAt_softmaxVec_path`, `softmax_l1_le_half_osc`, `softmax_l1_le_linf`, `softmax_fin2_l1_eq_tanh_half`, `softmax_half_osc_sharp`, `softmax_linf_sharp` |
| Dobrushin TV–overlap duality, submultiplicativity & iterated rank collapse | `tvDist_eq_one_sub_overlap`, `dobrushin_eq_one_sub_inf_overlap`, `rowSoftmax_dobrushin_lt_one`, `prob_diff_norm_le_tvDist_mul_diam`, `dobrushin_mul_le`, `dobrushin_chain_diam_contraction`, `rowSoftmax_iterated_rank_collapse`, `dobrushin_readout_logit_spread_le` |
| GQA QK merge ghost, $O(1)$-in-$T$ softmax warranty & disjoint-head OV graft | `gqa_linear_merge_qk_routing_ghost_witness`, `attention_simplex_logit_perturbation_tv_bound`, `gqa_disjoint_kv_group_graft_zero_ghost` |
| Needle dilution, $\beta = c\log N$ trichotomy, sink margin split & Fano bound | `needle_mass_ge`, `needle_mass_ge_iff_log_margin`, `needle_log_scaling_phase_trichotomy`, `dobrushin_rowSoftmaxTemp_le_tanh_hodge`, `sink_preserves_flipRadius`, `sink_abs_margin_strict_contraction`, `sink_additive_flip_window`, `fano_entropy_le`, `needle_softmax_fano_le` |
| Cascaded horizons, corridor widening, cliff steepening & 3-horizon order | `cascadedHorizon_multiplicative_expansion`, `parallelAdditiveLogit_horizon_exponential_expansion`, `backup_heads_strictly_widen_silent_corridor`, `parallel_margin_saturation_slope_exact`, `poe_cliff_saturation_slope_and_plunge`, `cascaded_depth_exponential_cliff_slope`, `early_warning_lower_layer_monitoring_order`, `redundancy_cliff_paradox_capstone`, `cascaded_resilience_nonvacuous_witness` |
| KV-cache nullspace firewall, $d - 2 H_{\mathrm{hor}} d_{\mathrm{kv}}$ law & joint slot transplant | `kv_nullspace_edit_preserves_future_kv_cache_exact`, `unprojected_edit_kv_cache_future_attention_drift_witness`, `multi_horizon_kv_nullspace_dimension_lower_bound`, `terminal_layer_slot_transplant_kv_free_turn_flip`, `joint_vocab_and_slot_transplant_protected_margin_exact`, `joint_vocab_and_slot_raw_base_eot_flip` |
