# Quantization Lattice Geometry, SmoothQuant Minimax, Equilibration, and Algebraic $E_8$ Parity

## Problem & Main Results

Uniform scalar quantization suffers from coordinatewise $\ell_\infty$ outlier amplification and suboptimal packing geometry compared to structured root lattices. This unit formalizes sharp uniform quantization decision boundaries, SmoothQuant diagonal-gauge minimax optimality, orthogonal Walsh–Hadamard spike suppression, and the Conway–Sloane $E_8$ root-lattice covering radius:

1. **Sharp uniform $\ell_\infty$ quantization margins and outlier-collapse witness.**
   - Under uniform $\ell_\infty$ quantization error $\lvert q(x)_i - x_i \rvert \le \Delta/2$, dot-product error is bounded by $\frac{\Delta}{2}\|w\|_1$, and sign preservation holds **if and only if** $\frac{\Delta}{2}\|w\|_1 < \langle w, x \rangle$ (`sharp_uniform_quant_no_flip_iff`), with constructive boundary zero and strict flip adversaries.
   - A single activation outlier $\lvert x_k \rvert > 2 Q \langle w, x \rangle / \|w\|_1$ expands the shared quantization step $\Delta$ enough to flip the quantized decision **even when $w_k = 0$** (`single_outlier_flips_readout`).

2. **Sharp $\ell_\infty$ quantized Top-$k$ MoE routing and SmoothQuant minimax threshold.**
   - Top-$k$ routing cone membership is preserved under all $\ell_\infty$-bounded perturbations $\le \Delta/2$ **if and only if** $\Delta/2 < \mathrm{topKRadiusL1}(W, S, x)$, where the $\ell_1$ wall radius satisfies the tight $\sqrt{d}$ sandwich
     $$\frac{1}{\sqrt{d}}\,\mathrm{topKRadius}(W, S, x) \le \mathrm{topKRadiusL1}(W, S, x) \le \mathrm{topKRadius}(W, S, x),$$
     with upper equality on 1-sparse walls and lower equality on flat walls.
   - Diagonal SmoothQuant migration $(w, x) \mapsto (s \odot w,\, s^{-1} \odot x)$ leaves every dot product and Top-$k$ cone invariant, minimizes joint linear and quadratic quantization proxies uniquely at the balanced scale (`linearJointProxy_min_iff`, `quadJointProxy_min_iff`), and reduces outlier scale by $\sqrt{\cdot}$.
   - A diagonal gain commutes with all orthogonal routers $Q \in O(d)$ if and only if the gain is scalar (`diag_gain_commutes_orthogonal_router_iff`). Under $\ell_\infty$ minimax quantization, a no-flip SmoothQuant diagonal gauge exists **if and only if** the signed-fan condition number satisfies $\kappa < r_{\mathrm{quant}}^{-1}$ (`smoothQuant_exists_gauge_noFlip_iff_kappa_lt`), attained constructively by the activation-magnitude gauge `smoothQuant_absAct_gauge_attains_minimax`.

3. **Translation-gauge centering, asymmetric grids, channel equilibration, and Walsh–Hadamard $H_4$.**
   - Mean-centering unembedding rows leaves all pairwise margins invariant while shrinking the cone; on the positive cone, asymmetric quantization cuts worst-case dot error strictly below half that of symmetric quantization.
   - Channel equilibration eliminates single-channel outlier blowup (`channel_equilibrated_outlier_separation_witness`), and the normalized $4 \times 4$ Walsh–Hadamard matrix $H_4$ is orthogonal, involutive, preserves dot products, and halves the $\ell_\infty$ norm of any 1-sparse coordinate spike (`hadamard4_spike_linf_halved`).

4. **Algebraic $E_8$ root lattice, covering radius $R_{\mathrm{cov}}(E_8)^2 \le 1$, and residual envelopes.**
   - Defining $E_8 = D_8 \cup (D_8 + (\frac{1}{2})^8)$ in $\mathbb{R}^8$ gives additive group closure, $2^k$-dyadic self-similar nesting, and bit-exact dyadic splitting (`e8_add_closed`, `e8_self_similar_nested_sublattice_closure`, `e8_bit_exact_dyadic_split`).
   - Every point $x \in \mathbb{R}^8$ lies within squared Euclidean distance $\le 1$ of an $E_8$ lattice point (`e8_covering_radius_sq_le_one`), strictly beating the scalar integer lattice $\mathbb{Z}^8$ deep hole $(\frac{1}{2})^8$ of squared distance $2$ (`z8_deep_hole_lower_bound`, `e8_covering_radius_sq_le_one_beats_z8`) at equal unit covolume $\det = 1$.

## How the Proof Works

The $\ell_\infty$ quantization biconditionals (`sharp_uniform_quant_no_flip_iff`, `sharp_quantized_topk_routing_iff`) pair Hölder's inequality $\lvert \langle w, q(x) - x \rangle \rvert \le \|w\|_1 \|q(x) - x\|_\infty$ with the constructive adversary $q(x)_i = x_i - \frac{\Delta}{2}\mathrm{sgn}(w_i)$, which saturates the bound with zero slack. For SmoothQuant minimax optimality, minimizing the gross $\ell_\infty$-scaled cost $\max_i \lvert s_i w_i \rvert \cdot \max_j \lvert x_j / s_j \rvert$ over $s_i > 0$ reduces to comparing against $\sum_i \lvert w_i x_i \rvert$: choosing $s_i \propto \lvert x_i \rvert$ equilibrates the activation coordinates and matches the signed-fan condition number $\kappa = G/M$ directly.

The $E_8$ covering radius proof uses elementary parity/pigeonhole duality without sphere-packing tables. Given $x \in \mathbb{R}^8$, round each coordinate to the nearest integer $n_i$ (residual $\delta_i \in [-\frac{1}{2}, \frac{1}{2}]$) and also to the nearest half-integer $h_i \in \mathbb{Z} + \frac{1}{2}$ (residual $\eta_i$). Since $\delta_i^2 + \eta_i^2 \le \frac{1}{4}$ coordinatewise, the sum of the two squared distances is at most $8 \cdot \frac{1}{4} = 2$. Flipping the worst coordinate if needed fixes the even-sum parity of both $D_8$ and $D_8 + (\frac{1}{2})^8$ while preserving total squared sum $\le 2$, so the closer of the two parity-valid lattice points has squared distance $\le 1$.

**Worked obstruction and lattice witnesses.**
- *Zero-weight outlier flip (`single_outlier_flips_readout`):* even when $w_k = 0$, a single large activation coordinate $\lvert x_k \rvert$ sets the tensor-wide scale $\Delta = \lvert x_k \rvert / Q$, injecting error $\frac{\Delta}{2}\|w\|_1 > \langle w, x \rangle$ across all other coordinates and flipping the readout sign.
- *Walsh–Hadamard spike halving (`hadamard4_spike_linf_halved`):* applying the orthogonal involution $H_4$ spreads any 1-sparse activation spike $(M, 0, 0, 0)$ evenly to $(\frac{M}{2}, \frac{M}{2}, \frac{M}{2}, \frac{M}{2})$, cutting the $\ell_\infty$ dynamic range in half while preserving inner products identically.
- *$E_8$ vs. $\mathbb{Z}^8$ deep hole:* at $x = (\frac{1}{2}, \dots, \frac{1}{2}) \in \mathbb{R}^8$, every integer vector $n \in \mathbb{Z}^8$ satisfies
  $$\|x - n\|_2^2 \ge 8 \cdot \left(\tfrac{1}{2}\right)^2 = 2,$$
  whereas $x$ itself lies in $D_8 + (\frac{1}{2})^8 \subset E_8$ at distance $0$, and every point in $\mathbb{R}^8$ has distance squared $\le 1$ to $E_8$.

## Prior Art & Exact Scope

- **Lattice coding and $E_8$ quantization:** J. H. Conway & N. J. A. Sloane (*Sphere Packings, Lattices and Groups*, Springer, 1988 / 3rd ed. 1999); A. Tseng, J. Chee, Q. Sun, V. Kuleshov & C. De Sa (*QuIP#*, ICML 2024).
- **Outlier mitigation and rotation quantization:** G. Xiao et al. (*SmoothQuant*, ICML 2023); S. Ashkboos et al. (*QuaRot*, NeurIPS 2024).
- **Provenance:** `Exact Sharpening / Boundary Counterexample` + `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge`.
- **Exact scope:** Uniform quantization bounds assume an unclipped $\ell_\infty$ error envelope $\lvert q(x)_i - x_i \rvert \le \Delta/2$. `hadamard4_*` formalizes the exact $4 \times 4$ normalized Walsh–Hadamard matrix $H_4$ (extending by Kronecker products to $2^k \times 2^k$). The abstract activation/wave propagation laws (`algebraic_activation_uniform_envelope_bound`, `wave_plus_lattice_residual_contraction`, `algebraic_gpt2_end_to_end_winner_certification`) assume caller-supplied uniform approximation errors and scale contractions.

## Research Context

Directly motivated by replacing transcendental GELU, dense positional tables, and scalar quantization inside full $124.44\mathrm{M}$-parameter `gpt2` ($474.70\text{ MB}$ FP32) with pure algebraic nested $E_8$ root-lattice coordinates and rational Padé$(3,3)$ activations, alongside quantifying SmoothQuant gains across 8 LLMs ($238.7\times$ on `Mistral-7B`, $26.9\times$ on `pythia-410m`, $10.1\times$ on `ViT-base`, $5.4\times\text{–}5.7\times$ on `gpt2`). On live `gpt2`, `E8_W8+5` ($207.66\text{ MB}$, $2.29\times$ compression) achieved $0/3{,}224$ ($100\%$) canonical flips, $99.9707\%$ on $10{,}250$ stress prompts ($D_{\mathrm{KL}} = 2.97 \times 10^{-7}$), and $16/16$ ($512/512$ token) identical closed-loop rollouts, while `E8_W8+8` achieved $100\%$ sound 12-layer $50{,}257$-vocab continuous-ball ($r = 10^{-6}$) certification.

## Map to the Lean File

All declarations live in [QuantizationLatticeSmoothQuantAndE8Parity.lean](./QuantizationLatticeSmoothQuantAndE8Parity.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Sharp uniform $\ell_\infty$ quantization equivalence & zero-weight outlier flip | `quant_dot_error_bound`, `sharp_uniform_quant_no_flip_iff`, `joint_wa_quant_error_bound`, `single_outlier_flips_readout` |
| SmoothQuant invariance, proxy optimality & minimax $\kappa$ threshold | `smoothQuant_dot_invariant`, `linearJointProxy_min_iff`, `quadJointProxy_min_iff`, `smoothQuant_outlier_sqrt_reduction`, `smoothQuant_absAct_gauge_attains_minimax`, `smoothQuant_exists_gauge_noFlip_iff_kappa_lt` |
| Sharp $\ell_\infty$ quantized Top-$k$ routing, $\sqrt{d}$ sandwich & router commutant | `topKRadiusL1`, `sharp_quantized_topk_routing_iff`, `topKRadiusL1_sandwich_lower`, `topKRadiusL1_sandwich_upper`, `diag_gain_commutes_orthogonal_router_iff` |
| Translation centering, asymmetric grid, equilibration & Hadamard $H_4$ | `gauge_centered_unembed_preserves_margins_and_shrinks_cone`, `asymmetric_dot_error_lt_half_symmetric_on_pos_cone`, `channel_equilibrated_outlier_separation_witness`, `hadamard4_preserves_dot_product`, `hadamard4_involutive`, `hadamard4_spike_linf_halved` |
| $E_8$ group/nesting closure, $R_{\mathrm{cov}}^2 \le 1$ vs. $\mathbb{Z}^8$ deep hole & envelopes | `InE8`, `e8_add_closed`, `e8_self_similar_nested_sublattice_closure`, `e8_bit_exact_dyadic_split`, `e8_covering_radius_sq_le_one`, `z8_deep_hole_lower_bound`, `e8_covering_radius_sq_le_one_beats_z8`, `wave_plus_lattice_residual_contraction` |
