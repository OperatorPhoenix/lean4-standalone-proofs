# Multi-Stage `binary32` Fiber Composition, `BF16` Zero-Ghost Serialization, and Chart-Nerve Stability

## Problem & Main Results

Certifying an entire multi-stage neural pipeline under IEEE-754 arithmetic requires controlling three distinct failure modes: summation cancellation inside individual stages, error amplification across composed nonlinear blocks, and topological nerve fracture when hardware rounding flips decision-region cells. This unit formalizes four integrated theorems:

1. **Hahn–Jordan zero-cancellation splitting, nonnegative trees, and join polymorphisms.**
   - Splitting any signed fan $f$ into its positive and negative branches $f = f^+ - f^-$ gives $\kappa(f^+) = \kappa(f^-) = 1$ and flip radius $1$ on each branch (`posBranch_kappa_eq_one`, `negBranch_kappa_eq_one`).
   - Any binary summation tree with nonnegative leaves stays strictly positive under arbitrary Higham rounding order (`nonneg_tree_order_independent_float_pos`), and comparing two nonnegative rounded trees certifies the sign of $f^+ - f^-$ (`jordan_two_tree_rounded_diff_pos`).
   - Coupling `binary32` quantization error with Higham tree-rounding envelopes certifies strict multi-class `argmax` winners across closed input balls (`b32_quantized_tree_cover_strictWinner`).
   - For finite-domain constraint presheaves closed under coordinatewise binary `max`, a unique pointwise-greatest global section exists (`join_polymorphism_exists_greatest_global_section`, `join_polymorphism_greatest_global_section_unique`), whereas `1-in-3-SAT` fails `max`-closure (`oneInThreeRel_not_max_polymorphism`).

2. **Multi-stage local ball-tube composition and Pre-RMSNorm saturation.**
   - Under purely local ball-bounded Lipschitz constants $L_k$ and stage discrepancies $\eta_k$, both ideal and perturbed multi-stage evaluations stay inside forwarded ball tubes, with exact suffix-product drift bound
     $$\bigl\| \widehat{y}_L - y_L \bigr\| \le \sum_{k=0}^{L-1} \eta_k \prod_{j=k+1}^{L-1} L_j$$
     (`stageChainEval_local_tube_drift_bound`), attained with zero slack on a 2-stage suffix amplification witness (`multistage_suffix_amplification_sharp_witness`).
   - Composing Pre-RMSNorm saturation with Khatri–Rao SwiGLU pruning bounds gives a uniform residual-norm-independent stage bound (`rmsnorm_swiglu_khatriRao_uniform_saturation_bound`), lifting to end-to-end multi-stage `binary32` ball-cover winner certification (`multistage_b32_pipeline_cover_strictWinner`).

3. **Hardware $q(0) = 0$ zero-ghost serialization vs. `BF16` rotated-subspace leakage.**
   - Any zero-preserving quantizer ($q(0) = 0$, covering `BF16`, `FP16`, `binary32`, `FP8`) preserves exact zero cross-slot interference when grafting disjoint-slot SwiGLU edits (`zero_preserving_quantizer_prune_and_graft_zero_ghost`) and guarantees zero retroactive forgetting across multi-episode disjoint-slot consolidation (`continual_disjoint_slot_consolidation_zero_forgetting`).
   - By contrast, dense rotated orthogonal subspace edits suffer nonzero $O(u_{\mathrm{bf16}})$ rounding leakage ($u = 1/256$) even when exact real orthogonality holds (`rotated_subspace_edit_quantization_leakage_witness`).

4. **Ideal ($\mathbb{R}$) vs. native (`binary32`) multi-chart nerve stability and fracture wall.**
   - Whenever per-chart real margins strictly dominate the native `binary32` error envelopes ($m_i > 2\varepsilon_i$), every chart preserves its strict winner, decision cell inclusion, exact simplicial Čech nerve, arbitrary-degree Betti numbers, and dispatch map (`native_margin_dominance_nerve_eq`, `native_margin_dominance_betti_isomorphism`, `native_margin_dominance_dispatch_eq`).
   - Conversely, violating margin dominance causes unconditional native `binary32` nerve fracture via parenthesization sign flip (`native_binary32_parenthesization_nerve_fracture`) or FMA-toggle argmax flip (`native_binary32_fma_toggle_nerve_fracture`).

## How the Proof Works

The multi-stage tube theorem inducts simultaneously on forwarded ball containment and cumulative drift: because stage $k$ is evaluated strictly inside the already-certified ball around $y_k$, only local Lipschitzness on that ball—never global Lipschitzness—is invoked, and applying stage $k$ multiplies previous drift by $L_k$ while adding $\eta_k$, yielding the exact suffix product $\sum_k \eta_k \prod_{j>k} L_j$.

For hardware serialization, disjoint-slot SwiGLU grafting keeps unused slot weights identically $0$, so any $q(0) = 0$ quantizer leaves zero entries untouched and preserves exact additive block separation. For multi-chart nerve stability, strict margin dominance $m_i > 2\varepsilon_i$ forces the native `binary32` classifier to agree pointwise with the ideal real classifier on every chart ball, so all finite intersections of chart cells are identical as sets, inducing literal equality of nonempty Čech nerve simplices and isomorphic simplicial homology in every degree.

**Worked leakage, amplification, and nerve-fracture witnesses.**
- *Sharp 2-stage suffix amplification (`multistage_suffix_amplification_sharp_witness`):* a linear 2-stage chain attains $\eta_0 L_1 + \eta_1$ with zero slack, confirming the suffix-product envelope cannot be tightened generically.
- *`BF16` rotated-subspace rounding leakage:* rotating a unit edit into a dense basis and quantizing at `BF16` precision ($u = 1/256$) breaks exact real orthogonality, leaving strictly nonzero cross-projection drift (`rotated_subspace_edit_quantization_leakage_witness`).
- *Native `binary32` nerve fracture:* feeding the 5-leaf parenthesization sign-flip tuple or the FMA-toggle `argmax`-flip tuple into a multi-chart cover flips the native `binary32` cell assignment relative to exact $\mathbb{R}$, fracturing the Čech nerve despite identical mathematical inputs (`native_binary32_parenthesization_nerve_fracture`, `native_binary32_fma_toggle_nerve_fracture`).

## Prior Art & Exact Scope

- **Floating-point error propagation and hardware semantics:** IEEE Std 754-2019; N. J. Higham (*Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM, 2002, Ch. 3–4).
- **Neural architecture, quantization, and constraint polymorphisms:** N. Shazeer (2020); B. Zhang & R. Sennrich (NeurIPS 2019); C. G. Khatri & C. R. Rao (*Sankhyā* 30(2), 1968); G. Xiao et al. (ICML 2023); T. J. Schaefer (*STOC* 1978); P. Jeavons, D. Cohen & M. Gyssens (*J. ACM* 44(4):527–548, 1997).
- **Provenance:** `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge` + `Mechanization of Known Theorem`.
- **Exact scope:** Multi-stage tube, cover stability, and chart-nerve dominance theorems are conditional on caller-supplied local Lipschitz constants $L_k$, stage discrepancies $\eta_k$, and per-chart margin/error envelopes. `Binary32.project` models finite `binary32` RNE words (excluding `NaN`, `±Inf`, non-RNE modes, and flags). Disjoint-slot `q(0) = 0` zero-ghost serialization eliminates cross-slot interference inside the grafted layer under disjoint slot allocation; it does not certify upstream invariance on arbitrary out-of-cone inputs.

## Research Context

Motivated by verifying that disjoint rank-$r$ slot edits survive disk serialization into `bfloat16` without leaking rounding ghosts onto protected circuits, and by composing multi-stage `binary32` pipelines without nerve fracture. On `Llama-3.1-8B` Layer 31, transplanting $64$ ($0.45\%$) extracted `Instruct` protocol neurons into vacated `Base` slots achieved $1.66 \times 10^{-14}$ `fp64` ghost error and $5.47 \times 10^{-12}$ `bf16`-serialized ghost error ($+93.63$ protocol gain, recovering $92.8\%$ of full `Instruct`), whereas rotated orthogonal subspace edits suffer nonzero $O(u_{\mathrm{bf16}})$ quantization leakage as formally witnessed here.

## Map to the Lean File

All declarations live in [MultiStageBinary32CompositionAndBF16ZeroGhost.lean](./MultiStageBinary32CompositionAndBF16ZeroGhost.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Hahn–Jordan zero-cancellation split, nonnegative trees & binary32 ball cover | `fanMargin_eq_posBranch_sub_negBranch`, `posBranch_kappa_eq_one`, `nonneg_tree_order_independent_float_pos`, `jordan_two_tree_rounded_diff_pos`, `b32_quantized_tree_dot_error_envelope`, `b32_quantized_tree_cover_strictWinner` |
| Join-polymorphism unique greatest global section & 1-in-3-SAT barrier | `globalSections_closed_under_coordMax`, `join_polymorphism_exists_greatest_global_section`, `join_polymorphism_greatest_global_section_unique`, `oneInThreeRel_not_max_polymorphism` |
| Multi-stage local ball-tube drift, Pre-RMSNorm saturation & suffix witness | `stageChainEval_ideal_mem_tube`, `stageChainEval_pert_mem_tube`, `stageChainEval_local_tube_drift_bound`, `rmsnorm_swiglu_khatriRao_uniform_saturation_bound`, `multistage_b32_pipeline_cover_strictWinner`, `multistage_suffix_amplification_sharp_witness` |
| Hardware $q(0) = 0$ zero-ghost graft, BF16 leakage & continual consolidation | `zero_preserving_quantizer_prune_and_graft_zero_ghost`, `rotated_subspace_edit_quantization_leakage_witness`, `continual_disjoint_slot_consolidation_zero_forgetting` |
| Ideal vs. native binary32 Čech nerve / Betti stability & fracture witnesses | `native_margin_dominance_strictWinner`, `native_margin_dominance_nerve_eq`, `native_margin_dominance_betti_isomorphism`, `native_margin_dominance_dispatch_eq`, `native_binary32_parenthesization_nerve_fracture`, `native_binary32_fma_toggle_nerve_fracture` |
