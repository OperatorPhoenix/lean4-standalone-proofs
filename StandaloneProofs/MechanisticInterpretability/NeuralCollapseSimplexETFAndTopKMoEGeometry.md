# Neural Collapse Simplex ETF Optimality, Conservation-Indexed InfoNCE, and Top-$k$ MoE Router Geometry

## Problem & Main Results

This file unifies the Euclidean polyhedral geometry of Top-$k$ Mixture-of-Experts (MoE) routers, tropical softmax limits, and the static optimality of Neural Collapse ($NC1$–$NC4$) and InfoNCE across real inner-product spaces:

1. **Top-$k$ router polytopes, zero-slack Euclidean balls, and router-mask gauge group.**
   For router rows $W : \iota \to V$ and active subset $S \subset \iota$, the strict Top-$k$ routing cone $\mathrm{TopKCone}(W, S) = \{x : \forall i \in S, \forall j \notin S,\, \langle W_i - W_j, x \rangle > 0\}$ coincides with the strict normal cone of the hypersimplex vertex $\mathbf{1}_S$. Its exact wall distance $r_S(x) = \min_{i \in S, j \notin S} \frac{\langle W_i - W_j, x \rangle}{\|W_i - W_j\|}$ satisfies zero-slack open- and closed-ball `iff` theorems: the open ball $B(x, r)$ stays inside $\mathrm{TopKCone}(W, S)$ if and only if $r \le r_S(x)$, with constructive boundary and strict-flip witnesses. The semidirect-product gauge group $(\mathbb{R}_{>0} \times O(V)) \ltimes V$ (`RouterGauge`) preserves both strict Top-$k$ cones and exact wall-distance radii.

2. **Batch load-bias polyhedra, regime-switched MoE bridges, and tropical softmax convergence.**
   The feasible set of additive batch load-balancing biases is convex and shift-invariant; Farkas's lemma certifies emptiness from any nonnegative dual circulation (including directed cycles and two-token inversions). On the open ball $B(x, r)$, tie-breaker-independent gate freedom holds if and only if $r \le r_S(x)$, whereas on the closed ball at $r = r_S(x)$ it depends on boundary tie-breaking. Shared-expert jumps are invariant if and only if expert counts match, bounding regime-switched MoE input bridges. Temperature-scaled softmax obeys exact LogSumExp and hypersimplex tropical sandwiches, converges uniformly on closed balls inside $\mathrm{TopKCone}(W, S)$ as $\beta \to \infty$, and scales doubly-centered log-attention and $2 \times 2$ four-corner interactions linearly in $\beta$.

3. **Neural Collapse ($NC1$–$NC4$) Simplex ETF uniqueness and conservation-indexed InfoNCE continuum.**
   For $K \ge 2$ unit vectors $v_1, \dots, v_K \in E$, define the conservation index $\eta = \|\frac{1}{K}\sum_{i=1}^K v_i\|^2 \in [0, 1]$. Every unit family satisfies the conservation-indexed InfoNCE lower bound and certified worst-class radius ceiling
   $$\operatorname{worstClassRadius}(v, \alpha) \le \alpha\sqrt{1 - \eta}\sqrt{\frac{K}{2(K - 1)}},$$
   with equality in both if and only if the family is equiangular at $\langle v_i, v_j \rangle = \frac{K\eta - 1}{K - 1}$ for all $i \neq j$. Three regimes sit on this single strictly monotone continuum, each realized explicitly by `conservedSimplexETF`:
   - $\eta = 0$: centered Simplex ETF ($\langle v_i, v_j \rangle = -\frac{1}{K-1}$), the unique global maximizer of certified Euclidean margin radius (every non-ETF unit classifier admits a strictly smaller adversarial flip witness) and equivalent under $NC3$ to nearest-class-center classification ($NC4$);
   - $\eta = 1/K$: nonnegative-orthant orthonormal minimizer ($\langle v_i, v_j \rangle = 0$);
   - $\eta = 1$: complete collapse.

   Pre-RMSNorm common-mode sink removal amplifies prototype margins by removing the conserved mean component.

4. **Shared-base + delta-slot MoE upcycling and softmax router margin warranty.**
   When specialist SwiGLU experts agree with a shared base trunk outside a sparse delta-slot set $S_{\mathrm{exp}}$, any affine/simplex router ($\sum_e \alpha_e = 1$) factors with zero error into shared base plus delta-slot residuals. For general dense fine-tunes, the approximation error is bounded uniformly over the router simplex, and entrywise logit perturbations $|z'_s - z_s| \le \varepsilon_r$ yield a sequence-length-independent total-variation and Top-$k$ router margin warranty.

## How the Proof Works

The wall-distance ball `iff` follows from Cauchy–Schwarz on each pairwise separating hyperplane $H_{i,j} = \{y : \langle W_i - W_j, y \rangle = 0\}$: stepping from $x$ along the unit normal $-(W_i - W_j)/\|W_i - W_j\|$ by distance $r_S(x)$ hits $H_{i,j}$ on the nose, and stepping by $r_S(x) + \varepsilon$ flips the pair $(i, j)$, proving zero slack.

The conservation-indexed continuum rests on the algebraic identity
$$\sum_{i \neq j} \langle v_i, v_j \rangle = K^2 \eta - K,$$
so the average off-diagonal inner product is fixed at $\bar{c}(\eta) = \frac{K\eta - 1}{K - 1}$. By convexity of $\exp(\beta t)$ (Jensen's inequality), InfoNCE is minimized if and only if all $K(K-1)$ off-diagonal inner products equal $\bar{c}(\eta)$. Simultaneously, the maximum off-diagonal inner product is at least $\bar{c}(\eta)$, capping the minimum pairwise distance and worst-class radius at $\alpha\sqrt{(1 - \bar{c}(\eta))/2} = \alpha\sqrt{1 - \eta}\sqrt{K/(2(K-1))}$.

**Worked example ($K = 4$).** At $\eta = 0$ (regular tetrahedron in $\mathbb{R}^3$), every off-diagonal inner product is $-\frac{1}{3}$ and the worst-class radius is
$$\alpha\sqrt{\frac{4}{6}} = \alpha\sqrt{\frac{2}{3}} \approx 0.8165\,\alpha.$$
Constraining prototypes to the nonnegative orthant forces $\eta \ge \frac{1}{4}$; at $\eta = \frac{1}{4}$ (standard orthonormal basis $e_1, \dots, e_4$), off-diagonal inner products rise to $0$ and the radius drops by $\sqrt{3/4}$ to $\alpha/\sqrt{2} \approx 0.7071\,\alpha$.

## Prior Art & Exact Scope

- **Neural Collapse, InfoNCE uniformity, and Welch bounds:** V. Papyan, X. Y. Han & D. L. Donoho (2020, *PNAS* 117(40):24652–24663); T. Wang & P. Isola (2020, *ICML*); L. R. Welch (1974, *IEEE Trans. Inf. Theory* 20(3):397–399).
- **Polyhedral regions, tropical geometry, Farkas duality, and SwiGLU:** G. Farkas (1902, *J. Reine Angew. Math.* 124:1–27); G. Montúfar, R. Pascanu, K. Cho & Y. Bengio (2014, *NeurIPS*); L. Zhang, G. Naitzat & L.-H. Lim (2018, *ICML*); N. Shazeer (2020, arXiv:2002.05202).

**Exact scope.** Parts VI–VII prove static geometric optimality of unconstrained unit-norm class prototypes and classifier rows in arbitrary real inner-product spaces; they do not formalize SGD or gradient-flow convergence to $NC1$ or a Simplex ETF. Tie-breaker-independent gate freedom holds on open balls; at closed-ball boundary radius $r = r_S(x)$ it depends on the tie-breaker (witnessed by `admitPrefer0_noGateOn_closedBall_at_radius` vs. `admitPrefer1_not_noGateOn_closedBall_at_radius`). Shared-base MoE exactness requires exact trunk agreement outside $S_{\mathrm{exp}}$; dense fine-tunes obey the approximate simplex bound instead.

## Research Context

Motivated by exact white-box reads of Mixture-of-Experts (MoE) routing geometry (`Qwen3.6-35B-A3B`, $256$ experts, Top-8 routing, proving top-320 mask coordinates gauge-variant and dissecting blocks 20–31 upcycling) and by compressing multi-adapter SwiGLU specialists into MoE layers. On `Llama-3.1-8B` Layer 31, the Shared-Base + Delta-Slot MoE theorem compressed $E = 8$ $14{,}336$-neuron specialists from $114{,}688$ down to $14{,}784$ rows ($7.758\times$ compression) with $4.27 \times 10^{-14}$ exact Top-2 output equivalence and certified router-margin stability ($0.0210 \le 0.0908$), alongside exact Simplex-ETF optimality for Neural Collapse and InfoNCE.

## Map to the Lean File

All declarations live in [NeuralCollapseSimplexETFAndTopKMoEGeometry.lean](./NeuralCollapseSimplexETFAndTopKMoEGeometry.lean).

| Mathematical Result | Lean Declaration(s) |
| :--- | :--- |
| Hypersimplex normal-fan & zero-slack Top-$k$ ball `iff`s | `mem_topKCone_iff_hypersimplex_normal`, `topk_ball_iff`, `topk_metric_ball_iff`, `topk_closed_ball_iff`, `topk_metric_closedBall_iff` |
| Router-mask gauge group $(\mathbb{R}_{>0} \times O(V)) \ltimes V$ | `RouterGauge.mem_topKCone_iff`, `RouterGauge.topKRadius_eq` |
| Batch load-bias Farkas circulation & cycle infeasibility | `farkas_rect`, `batchBiasPolyhedron_empty_of_farkas_circulation`, `batchBiasPolyhedron_empty_of_cycle_via_farkas` |
| Regime-switched MoE gate-freedom `iff`, shared-expert jumps, boundary split | `topk_selector_noGateOn_ball_iff`, `topk_shared_expert_jump_invariant_iff_card_eq`, `moe_regime_switched_input_bridge_jump_budget`, `admitPrefer0_noGateOn_closedBall_at_radius`, `admitPrefer1_not_noGateOn_closedBall_at_radius` |
| Tropical LogSumExp/hypersimplex sandwiches & uniform-ball softmax limit | `logSumExp_sandwich`, `hypersimplexLSE_sandwich`, `certified_uniform_ball_top1_l1`, `certified_uniform_ball_topk_tail`, `intrinsicInteraction_temp_eq_smul_logits`, `fourCorner_log_rowSoftmaxTemp_eq` |
| $NC1$–$NC4$ Simplex ETF optimality, Welch bridge, and adversarial flip witness | `simplex_etf_matches_welchSq`, `canonicalSimplexETF_isSimplexETF`, `nc3_implies_nc4_strict`, `nc_worstClassRadius_eq_iff_simplexETF`, `nc1_nc2_nc3_collapsed_classified`, `nc_non_simplexETF_adversarial_flip` |
| Conservation-indexed InfoNCE lower bound & nonnegative-orthant minimizer | `infonce_conservation_lower_bound`, `infonce_conservation_eq_iff`, `infonce_nonneg_orthant_min_iff_orthonormal` |
| Conservation-indexed radius ceiling, sink-removal gain, and continuum witness | `worstClassRadius_conservation_ceiling_eq_iff`, `conserved_mean_sink_removal_prototype_gain`, `conservedSimplexETF_attains_infonce_floor`, `conservedSimplexETF_attains_radius_ceiling`, `conservedSimplexETF_orthonormal_at_inv_card` |
| Shared-base delta-slot MoE exactness, dense bound, and router warranty | `dormant_slot_moe_upcycling_shared_base_exact`, `general_diff_moe_shared_base_approximation_bound`, `attention_simplex_logit_perturbation_tv_bound`, `topk_softmax_router_perturbation_margin_warranty` |
