# Sharp Shannon Entropy Continuity Moduli, Speculative Decoding Maximal Coupling, and Blackwell–QIF Quotients

## Problem & Main Results

Certifying quantitative information-theoretic stability of autoregressive language models, Causal Emergence 2.0 coarse-grainings, and speculative decoding requires sharp total-variation (TV) continuity bounds without loose Hölder penalties. This unit unifies four exact finite-alphabet theorems:

1. **Blackwell–QIF data processing, autoregressive TV telescoping, and lumpable quotients.**
   - Posterior $g$-vulnerability obeys the stochastic Blackwell–QIF data-processing inequality (`blackwell_qif_data_processing`) and sharp channel TV stability with exact attainment (`postGVuln_tv_stability`, `postGVuln_tv_stability_tight`).
   - Multi-token autoregressive rollout drift telescopes cleanly across horizon $T$ (`autoregressive_qif_telescoping_drift_bound`, `autoregressive_qif_uniform_step_drift_bound`), while dynamically lumpable quotients achieve zero information loss compared to strict vulnerability drops on non-lumpable paraphrase quotients (`lumpable_quotient_optimal_qif_and_zero_loss`, `paraphrase_quotient_strict_gVuln_drop`).

2. **Sharp Fannes–Audenaert–Zhang–Ho–Yeung entropy continuity and Causal Emergence 2.0 moduli.**
   - For any two normalized distributions $p, q$ on a finite alphabet of size $n \ge 2$, Shannon entropy obeys the sharp $q$-ary continuity law
     $$\lvert H(p) - H(q) \rvert \le d_{\mathrm{TV}}(p, q)\log(n - 1) + h_2\bigl(d_{\mathrm{TV}}(p, q)\bigr)$$
     (`abs_shannonEnt_sub_le_qaryEntropy`), attaining exact zero-slack equality at every TV distance $\varepsilon \in [0, 1]$ (`qaryEntropy_bound_is_optimal`, `entropy_tv_modulus_isGreatest`) and strictly beating the $O(\sqrt{n\delta})$ Hölder rate (`qaryEntropy_min_lt_holder_rate`).
   - This sharpens Causal Emergence 2.0 determinism, degeneracy, and causal-primitives continuity to exact greatest moduli (`determinism_tv_modulus_isGreatest`, `degeneracy_tv_modulus_isGreatest`, `causalPrimitives_tv_modulus_isGreatest`), sharp section-mirage bounds (`ce2_section_mirage_hoel_bound_sharp`), and a sharp within-prompt Dobrushin ceiling on Chain-of-Thought causal emergence (`cotDeltaCP_le_scratchpad_dobrushin_ceiling_sharp`), paired with explicit boundary counterexamples past $1 - 1/n$ and without normalization (`determinism_qary_bound_fails_past_threshold`, `shannonEnt_sub_le_qaryEntropy_needs_normalisation`).

3. **Exact speculative decoding maximal coupling, lenient Pareto frontier, and RLHF free-energy bridge.**
   - Rejection-sampling speculative decoding preserves the target distribution with zero bias (`speculative_decoding_exact_zero_bias`), acceptance probability $1 - d_{\mathrm{TV}}(p, q)$ (`acceptProb_eq_one_sub_tvDist`), and maximal-coupling optimality (`speculative_maximal_coupling_optimality`).
   - Acceptance rates admit explicit Pinsker KL, Birkhoff–Hopf $1 - \tanh(\Omega/4)$, and quantized-draft floors (with exact `Fin 2` attainment `speculative_quantized_floor_sharp`), an exact wall-clock speedup criterion (`speculative_wallclock_speedup_iff`), a universal acceptance-vs-TV Pareto frontier attained by $\lambda$-lenient decoding with QIF leakage bounds (`genSpecOutput_pareto_lower_bound`, `lenient_speculative_pareto_attained`, `lenient_speculative_qif_drift_le`), and an exact KL-regularized RLHF tilted-policy acceptance bridge (`rlhf_tilted_acceptProb_ge_birkhoff_tanh`, `rlhf_tilted_sharpPrior_acceptProb_eq`, `rlhf_tilted_uniformPrior_strictly_above_birkhoff_floor`).

4. **Stochastic coupling-reset rollouts and $\varepsilon$-lumpable coarse-pattern tradeoffs.**
   - Maximal-coupling trajectory divergence satisfies the sub-linear multiplicative envelope $1 - (1 - p)^T$ (`coupling_reset_recurrence_le`, `coupling_reset_strict_lt_linear`), strictly beating both exponential unroll and linear union bounds (`coupled_reset_beats_exponential_unroll`) and combining with post-divergence contraction and $\varepsilon$-lumpability (`post_divergence_contraction_uniform_cap`, `eps_crystallization_pattern_and_qif_tradeoff`).

## How the Proof Works

The elementary proof of `abs_shannonEnt_sub_le_qaryEntropy` constructs the maximal coupling $(X, Y)$ of $(p, q)$ satisfying $\Pr[X \neq Y] = d_{\mathrm{TV}}(p, q)$, decomposes $H(X) - H(Y) \le H(X \mid Y)$ by chain rule, and applies Fano's inequality to the conditional entropy given $Y$. Since the indicator $\mathbf{1}_{X \neq Y}$ has entropy $h_2(d_{\mathrm{TV}})$ and conditioned on $X \neq Y$ at most $n - 1$ symbols remain, $H(X \mid Y) \le h_2(d_{\mathrm{TV}}) + d_{\mathrm{TV}}\log(n - 1)$ immediately follows; placing mass $(1 - \varepsilon)$ on one symbol and splitting $\varepsilon$ uniformly across the remaining $n - 1$ symbols hits equality identically.

For speculative decoding, drafting $x \sim q$ and accepting with probability $\min(1, p(x)/q(x))$ accepts mass $\sum_x \min(p(x), q(x)) = 1 - d_{\mathrm{TV}}(p, q)$ and resamples the residual $(p - q)_+ / d_{\mathrm{TV}}$, reproducing $p$ identically.

**Worked sharpness and boundary witnesses.**
- *RLHF skewed vs. uniform prior sharpness:* for an exponentially tilted RLHF policy $p_\beta \propto q_0 e^{\beta r}$, a skewed prior hits the Birkhoff `tanh` acceptance floor with zero slack (`rlhf_tilted_sharpPrior_acceptProb_eq`), whereas a uniform prior lies strictly above it (`rlhf_tilted_uniformPrior_strictly_above_birkhoff_floor`).
- *Normalization and threshold necessity:* dropping probability normalization breaks the $q$-ary entropy inequality (`shannonEnt_sub_le_qaryEntropy_needs_normalisation`), and pushing TV past $1 - 1/n$ breaks the unclipped bound (`determinism_qary_bound_fails_past_threshold`).

## Prior Art & Exact Scope

- **Entropy continuity and Causal Emergence:** J. G. Kemeny & J. L. Snell (1960); M. Fannes (1973); K. M. R. Audenaert (2007); Z. Zhang (*IEEE Trans. IT* 53(9), 2007); S.-W. Ho & R. W. Yeung (*IEEE Trans. IT* 56(12), 2010); I. Sason (2013); E. P. Hoel, L. Albantakis & G. Tononi (PNAS 2013); E. Hoel (arXiv:2503.13395, 2025).
- **Blackwell–QIF, coupling, and speculative decoding:** D. Blackwell (1953); G. Birkhoff (1957); E. Hopf (1963); E. Seneta (1981); M. S. Pinsker (1964); A. Abate, F. Redig & I. Tkachev (2014); M. S. Alvim et al. (*The Science of QIF*, Springer, 2020); Y. Leviathan, M. Kalman & Y. Matias (ICML 2023); C. Chen et al. (2023); Z. Sun et al. (NeurIPS 2023); R. Rafailov et al. (NeurIPS 2023).
- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Exact scope:** Applies to finite discrete alphabets, natural-log classical Shannon entropy, and constant-latency-ratio speculative decoding models (no quantum von Neumann entropy, continuous optimal transport, or KV-cache hardware contention).

## Research Context

Motivated by sharpening Shannon entropy continuity bounds (Fannes–Audenaert / Zhang $q$-ary moduli) needed to certify Causal Emergence 2.0 and Chain-of-Thought stability on real checkpoints (verified with $0/180$ QIF/TV violations on `Mistral-7B` quantized rollouts), and by establishing exact maximal-coupling wall-clock speedup criteria and acceptance–TV Pareto frontiers for speculative decoding with quantized or RLHF-shifted draft models.

## Map to the Lean File

All declarations live in [SharpEntropyContinuityAndSpeculativeDecodingCoupling.lean](./SharpEntropyContinuityAndSpeculativeDecodingCoupling.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Blackwell–QIF data processing, TV stability & lumpable quotients | `blackwell_qif_data_processing`, `postGVuln_tv_stability`, `postGVuln_tv_stability_tight`, `autoregressive_qif_telescoping_drift_bound`, `lumpable_quotient_optimal_qif_and_zero_loss`, `paraphrase_quotient_strict_gVuln_drop` |
| Sharp $q$-ary Shannon entropy continuity, optimality & counterexamples | `abs_shannonEnt_sub_le_qaryEntropy`, `qaryEntropy_bound_is_optimal`, `entropy_tv_modulus_isGreatest`, `qaryEntropy_min_lt_holder_rate`, `shannonEnt_sub_le_qaryEntropy_needs_normalisation` |
| Exact Causal Emergence 2.0 moduli & CoT Dobrushin ceiling | `determinism_tv_modulus_isGreatest`, `causalPrimitives_tv_modulus_isGreatest`, `ce2_section_mirage_hoel_bound_sharp`, `determinism_qary_bound_fails_past_threshold`, `cotDeltaCP_le_scratchpad_dobrushin_ceiling_sharp` |
| Speculative decoding zero-bias, speedup, Pareto frontier & RLHF bridge | `speculative_decoding_exact_zero_bias`, `acceptProb_eq_one_sub_tvDist`, `speculative_maximal_coupling_optimality`, `speculative_quantized_floor_sharp`, `speculative_wallclock_speedup_iff`, `genSpecOutput_pareto_lower_bound`, `lenient_speculative_pareto_attained`, `rlhf_tilted_acceptProb_ge_birkhoff_tanh`, `rlhf_tilted_sharpPrior_acceptProb_eq` |
| Sub-linear coupling-reset rollouts & $\varepsilon$-lumpable tradeoff | `coupling_reset_recurrence_le`, `coupling_reset_strict_lt_linear`, `coupled_reset_beats_exponential_unroll`, `post_divergence_contraction_uniform_cap`, `eps_crystallization_pattern_and_qif_tradeoff` |
