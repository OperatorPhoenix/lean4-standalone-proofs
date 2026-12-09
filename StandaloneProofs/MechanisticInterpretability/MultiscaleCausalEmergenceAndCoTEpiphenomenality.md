# Multiscale Causal Emergence 2.0, Approximate Lumpability, CoT Epiphenomenality, and 4-Grain Stability

## Problem & Main Results

This file unifies finite-channel contraction, multiscale Causal Emergence 2.0, approximate stochastic lumpability, chain-of-thought (CoT) faithfulness, end-to-end 4-grain autoregressive stability, and compositional scaling thresholds:

1. **Birkhoff–Dobrushin–Hodge contraction and Hoel Causal Emergence 2.0.**
   For any finite row-stochastic channel, Birkhoff–Hopf–Seneta contraction bounds total variation by $\tanh(\Omega/4)$, and for temperature-$\beta$ row-softmax channels the Dobrushin ergodicity coefficient obeys $\tau \le \tanh(\beta\Omega(L)/4)$ in terms of the shift-invariant 4-cycle Hodge oscillation $\Omega(L)$. Hoel's size-free causal primitives (`determinism`, `degeneracy`, `causalPrimitives`) obey exact multiscale telescoping conservation across scales, bounding emergent complexity `emergentComplexity` and separating genuine lumpable emergence (including a 3-scale hierarchy $\mathrm{Fin}\,8 \to \mathrm{Fin}\,4 \to \mathrm{Bool}$) from a 4-state non-lumpable emergence mirage (`non_lumpable_emergence_mirage`).

2. **Approximate lumpability, infinite-horizon rollout caps, and pure QIF $g$-vulnerability.**
   Define the fiber `lumpabilityDefect` $\delta$ of a partition $\pi : S \to Q$ (vanishing if and only if $\pi$ is strongly lumpable). Hoel's uniform fiber average (`hoelFiberAvg`) is bounded in TV by $(1 - 1/|F|)\delta$ (tight $1/2$ on binary fibers vs. unique minimax optimality on $\mathrm{Fin}\,m$), yields uniform infinite-horizon macro rollout caps $\delta/(1 - \tau)$ and $\delta/(1 - \tanh(\beta\Omega(L)/4))$, and controls CE 2.0 section-mirage drift. Alongside this, self-contained Quantitative Information Flow (QIF) $g$-vulnerability satisfies Blackwell data processing (`blackwell_qif_data_processing`) and deterministic garbling equivalence.

3. **Chain-of-thought causal emergence and the epiphenomenality dichotomy.**
   Along the 3-scale CoT path $(\text{Baseline} \to \text{Prompt-Only Erased} \to \text{Full (Prompt, CoT)})$, the incremental causal primitive equals normalized conditional mutual information:
   $$\Delta CP_{\mathrm{CoT}} = \frac{\mathbb{E}_P[I(C; A \mid P)]}{\log |A|}.$$
   By an elementary dimension-free Pinsker inequality (`tvDist_sq_le_klDiv`), CoT is epiphenomenal (`IsEpiphenomenalCoT`) if and only if $\Delta CP_{\mathrm{CoT}} = 0$ (equivalently, erasure is globally lumpable). Faithful pairs force a quantitative lower bound on $\Delta CP_{\mathrm{CoT}}$, while Dobrushin–Hodge attention contraction caps $\Delta CP_{\mathrm{CoT}}$ from above (forcing $\Delta CP_{\mathrm{CoT}} = 0$ when Hodge oscillation vanishes).

4. **End-to-end 4-grain micro-to-macro stability.**
   Chaining four grains—(i) depth-$L$ residual weight/activation drift, (ii) readout logit perturbations, (iii) calculus-free sharp Softmax-to-TV Lipschitz bounds $\operatorname{TV}(\sigma(\beta z), \sigma(\beta z')) \le \tanh(\beta\,\mathrm{osc}(z - z')/4) \le \frac{1}{2}\beta\|z - z'\|_\infty$ (attained on $\mathrm{Fin}\,2$), and (iv) exact telescoping $T$-token autoregressive trajectory TV coupling—yields `master_micro_to_macro_4grain_stability`, bounding multi-step token trajectories and QIF leakage drift directly from raw layerwise weight edits, with zero macro drift under subspace-firewalled edits.

5. **Scale–capacity–emergence dichotomy and compositional scaling thresholds.**
   Any $K$-chamber-factored channel obeys $CP \le \log K / \log |X|$, so hyperplane-arrangement chamber counts (Zaslavsky's formula) cap micro $CP$ below capacity threshold, forcing macro emergence before post-threshold micro refinement. For $T$-step compositional accuracy $(1 - \varepsilon)^T$ under power-law per-token error $\varepsilon(N) = C N^{-\alpha}$, slope amplification scales with $T$ and yields exact two-sided emergence scale thresholds (`exact_emergence_scale_iff`, `emergence_threshold_sandwich`).

## How the Proof Works

In Part I, writing $\operatorname{TV}(p, q) = \frac{1}{2}\sum_k |p_k - q_k|$ for positive distributions with entrywise log-ratio oscillation $\le \Omega$, the AM-GM inequality on $\sqrt{m/M}$ yields $\operatorname{TV}(p, q) \le \frac{\sqrt{M} - \sqrt{m}}{\sqrt{M} + \sqrt{m}} = \tanh(\Omega/4)$. Applying this to row-softmax pairs replaces $\log(p_a q_b / (p_b q_a))$ by the 4-cycle difference $\beta(L_{ia} - L_{ib} - L_{ja} + L_{jb})$, giving the shift-invariant Hodge ceiling.

In Part III, `cotDeltaCP` is the difference in rectangular `causalPrimitives` between conditioning on $(P, C)$ and conditioning on $P$ alone; algebraic cancellation of baseline terms leaves the average conditional KL divergence $\mathbb{E}_{P,C}[D_{\mathrm{KL}}(K(\cdot \mid P, C) \,\|\, \bar{K}(\cdot \mid P))]/\log |A|$. **Concrete epiphenomenality vs. faithfulness contrast:** if $K(A \mid P, C)$ is constant in $C$, every KL term is $0$ and $\Delta CP_{\mathrm{CoT}} = 0$; conversely, if two CoT traces $c_1, c_2$ for the same prompt shift the answer distribution by total variation $\delta > 0$, Pinsker's inequality `tvDist_sq_le_klDiv` forces $D_{\mathrm{KL}} \ge 2\delta^2$ and hence a strictly positive lower bound on $\Delta CP_{\mathrm{CoT}}$.

In Part IV, two autoregressive policies $P, Q$ over horizon $T$ satisfy the exact one-step coupling recursion $\operatorname{TV}(P^{(T)}, Q^{(T)}) \le \operatorname{TV}(P^{(T-1)}, Q^{(T-1)}) + \max_h \operatorname{TV}(P(\cdot \mid h), Q(\cdot \mid h))$, telescoping to $T \cdot \varepsilon_{\mathrm{step}}$. Substituting the Softmax TV bound and depth-$L$ residual product recurrence closes the 4-grain chain.

## Prior Art & Exact Scope

- **Lumpability, Birkhoff contraction, and Causal Emergence 2.0:** J. G. Kemeny & J. L. Snell (1960, *Finite Markov Chains*); G. Birkhoff (1957), E. Hopf (1963), and E. Seneta; E. P. Hoel, L. Albantakis & G. Tononi (2013, *PNAS* 110(49)); E. Hoel (2025, arXiv:2503.13395).
- **CoT faithfulness and QIF / trajectory perturbation:** M. Turpin et al. (2023, *NeurIPS*); T. Lanham et al. (2023, arXiv:2307.13702); W. Merrill & A. Sabharwal (2024, *ICLR*); D. Blackwell (1953, *Ann. Math. Stat.* 24(2):265–272); A. Abate, F. Redig & I. Tkachev (2014, *Stat. Probab. Lett.* 88:1–8); M. S. Alvim et al. (2020, *The Science of Quantitative Information Flow*, Springer).
- **Hyperplane arrangements and emergent scaling:** T. Zaslavsky (1975, *Mem. AMS* 154); J. Wei et al. (2022, *TMLR*); R. Schaeffer, B. Miranda & S. Koyejo (2023, *NeurIPS*).

**Exact scope.** All results apply to finite-state stochastic channels, finite vocabularies, finite horizons $T$, and declared coarse-graining partitions $\pi$. `IsEpiphenomenalCoT ↔ cotDeltaCP = 0` measures causal dependence of the answer distribution on the scratchpad given the prompt, not semantic correctness of the text. The 4-grain stability bound propagates caller-supplied Lipschitz and perturbation constants, and the scaling-threshold theorems analyze parametric curves $\varepsilon(N) = C N^{-\alpha}$ rather than deriving empirical scaling exponents from training dynamics.

## Research Context

Motivated by live audits of multiscale Causal Emergence (CE 2.0), Chain-of-Thought (CoT) causal faithfulness vs. post-hoc rationalization, and 4-grain perturbation stability on `Mistral-7B-Instruct-v0.3` and 27 `Pythia` checkpoints (`pythia-70m/160m/410m`, step 0 $\to$ step 143,000). On `Mistral-7B`, semantic-basin coarse-graining ($12 \to 6 \to 3$) raised causal primitives from $0.5533$ to $0.7852$ ($\mathrm{EC} = 0.8756$ bits, $\mathrm{CMD}_{\mathrm{TV}} = 0.0997$, vs. $6.9\times$ higher $0.6869$ defect on scrambled mirages), CoT faithfulness separated arithmetic reasoning ($\Delta\mathrm{CP}_{\mathrm{CoT}} = 0.9949$, $\mathrm{TV} = 0.9996$) from epiphenomenal capital recall ($\Delta\mathrm{CP}_{\mathrm{CoT}} = 0.0001$, $\mathrm{TV} = 0.0004$) by $9{,}949\times$, and $180/180$ quantized $32{,}768$-vocab token steps had $0$ violations of the 4-grain Softmax-TV and QIF stability bounds.

## Map to the Lean File

All declarations live in [MultiscaleCausalEmergenceAndCoTEpiphenomenality.lean](./MultiscaleCausalEmergenceAndCoTEpiphenomenality.lean).

| Mathematical Result | Lean Declaration(s) |
| :--- | :--- |
| Birkhoff–Hopf TV contraction & Dobrushin–Hodge softmax ceiling | `birkhoff_hopf_tv_le_tanh`, `dobrushin_rowSoftmaxTemp_le_tanh_hodge`, `causalPrimitives_le_dobrushin_ceiling` |
| Multiscale CE 2.0 telescoping, emergent complexity, and 4-state mirage | `multiscale_cp_telescoping_conservation`, `emergentComplexity_bounds`, `non_lumpable_emergence_mirage` |
| Approximate lumpability defect, `hoelFiberAvg`, and section-mirage bound | `lumpabilityDefect_eq_zero_iff_isProbLumpable`, `hoelFiberAvg_tvDist_le_defect`, `ce2_section_mirage_hoel_bound` |
| Pure QIF $g$-vulnerability & Blackwell data processing | `gVulnerability`, `blackwell_qif_data_processing`, `gVulnerability_eq_postGVuln_detGarbling` |
| Elementary Pinsker, CoT $\Delta CP = I(C;A\mid P)/\log|A|$, and epiphenomenality `iff` | `tvDist_sq_le_klDiv`, `cotDeltaCP_eq_avg_cotCondMI_div_log`, `erasure_lumpable_iff_forall_cotDeltaCP_zero`, `cotDeltaCP_lower_bound_of_faithful_pair`, `cotDeltaCP_attention_hodge_ceiling` |
| Depth-$L$ drift, sharp Softmax TV, autoregressive coupling, and 4-grain theorem | `depth_L_residual_drift_bound`, `softmax_tvDist_le_tanh_osc`, `softmax_tvDist_tanh_sharp_witness`, `autoregressive_tv_telescoping_bound`, `master_micro_to_macro_4grain_stability` |
| Chamber bottleneck, Zaslavsky aliasing, compositional slope, and scale thresholds | `causalPrimitives_le_log_ratio_of_chamber_factored`, `zaslavsky_aliasing_cp_ceiling`, `capacity_induced_macro_emergence_and_micro_refinement`, `compositional_trajectory_slope_amplification`, `exact_emergence_scale_iff`, `emergence_threshold_sandwich` |
