# Pre-Norm GLU Even-Bilinear Parity Collapse, Balanced-Gauge Optimality, $(k+, k-)$ Signature, and LayerNorm-vs-RMSNorm Quotient Split

## Problem & Main Results

Bias-free Pre-Norm Gated Linear Unit blocks (`SwiGLU`, `GeGLU`, `ReGLU`) take the form $B(x) = x + W_d\bigl((W_g \tilde x) \odot \psi(W_g \tilde x) \odot (W_u \tilde x)\bigr)$, where $\tilde x = \Gamma(C x)/\sqrt{\varepsilon + \|Cx\|^2/D}$ is RMSNorm ($C = I$) or LayerNorm ($C = P_{\mathbf{1}^\perp}$). This unit establishes the exact parity algebra, balanced-gauge optimality, spectral signature boundaries, normalized router convexity, and LayerNorm-vs-RMSNorm dynamical quotient splits of these blocks:

1. **Unit-sum gates and Pre-Norm antipodal quadratic collapse.**
   - A gate $\psi : \mathbb{R} \to \mathbb{R}$ satisfies $\psi(z) + \psi(-z) = 1$ if and only if $z \mapsto \psi(z) - 1/2$ is odd; this family includes logistic sigmoid (`SwiGLU`), Gaussian CDF (`GeGLU`), and symmetric step (`ReGLU`).
   - For any bias-free Pre-Norm GLU residual block with a unit-sum gate, antipodal summation cancels the skip connection $x$, the gate nonlinearity $\psi$, and the normalization square root simultaneously:
     $$\langle v, B(x) + B(-x) \rangle = \frac{\langle \Gamma(Cx), H_v \Gamma(Cx) \rangle}{\varepsilon + \|Cx\|^2/D}, \qquad H_v = \frac{1}{2}\sum_j \langle v, d_j \rangle (w_j u_j^\top + u_j w_j^\top).$$
   - Adding any nonzero pre-norm shift bias $\beta \neq 0$ breaks exact oddness of $\tilde x$ and leaves an explicit nonzero odd-gate residual.

2. **Per-neuron gauge optimality and non-bilinearity obstruction.**
   - Rescaling each neuron by $(w_j, u_j, d_j) \mapsto (w_j, \lambda_j u_j, \lambda_j^{-1} d_j)$ ($\lambda_j \neq 0$) leaves the MLP, its bilinear even part, and $H_v$ identically invariant.
   - By AM–GM, the Frobenius edit cost $\|u_j\|^2 + \|d_j\|^2$ along each neuron's gauge orbit is minimized uniquely at the balanced gauge $\|u_j\| = \|d_j\|$, and the minimum cost is itself gauge invariant.
   - A single neuron's odd part vanishes identically if and only if $w = 0$, $u = 0$, or $d = 0$; under linear independence of output directions $d_j$, the same holds for a whole layer, proving SwiGLU, GeGLU, and ReGLU are strictly non-bilinear whenever active.

3. **Spectral signature vs. mandatory $3I_2 \succ 0$ positive-definite counterexample.**
   - Every single non-collinear neuron ($\lvert\langle w, u \rangle\rvert < \|w\|\|u\|$) with $\langle v, d \rangle \neq 0$ induces an exact $(1+, 1-)$ hyperbolic signature on $\mathrm{span}\{w, u\}$.
   - Any $k$ non-collinear neurons whose $2$-planes $\mathrm{span}\{w_j, u_j\}$ are pairwise orthogonal induce exact signature $(k+, k-)$.
   - Dropping pairwise orthogonality destroys indefiniteness: two non-collinear $(1+, 1-)$ neurons in $\mathbb{R}^2$ can sum to $H_v = 3 I_2 \succ 0$, strictly positive definite with an empty nonzero null cone.

4. **Normalized Top-$k$ router convexity and LayerNorm-vs-RMSNorm quotient/invertibility split.**
   - A biased normalized pairwise router boundary $\{x \mid b + A\langle e, x \rangle/\sigma(x) > 0\}$ is convex if and only if $b \le 0$ or $b \ge A\sqrt{D}$; any $0 < b < A\sqrt{D}$ shatters convexity along an orthogonal midpoint.
   - Dynamically, on $\mathbb{R}^d$ ($d \ge 2$), LayerNorm's future-equivalence state quotient has dimension $d - 1$ (constant shifts $\alpha \mathbf{1}$ are permanently invisible), whereas RMSNorm is full $d$-dimensional rigid.
   - Across all biases, Pre-Norm readouts partition into 5 zones, splitting the non-saturated regime into a 3-zone geometry-vs-dynamics trichotomy: convex yet full-space rigid ($b < 0$), unbiased convex and 1D-collapsed ($b = 0$), and nonconvex and full-space rigid ($0 < b < A\sqrt{D}$).
   - For Pre-LayerNorm residual blocks, injectivity, surjectivity, and bijectivity reduce cleanly to their restriction on the centered subspace $\mathbf{1}^\perp$; global bijectivity follows whenever the block is $M_\perp$-Lipschitz with $M_\perp < \sqrt{\varepsilon}$ on the centered image ball, and mean-channel perturbations remain bijective for Pre-LayerNorm while failing injectivity for Pre-RMSNorm.

## How the Proof Works

Antipodal collapse is an exact algebraic cancellation: because $C(-x) = -Cx$ and $\sigma(-x) = \sigma(x)$, the normalized vector is odd ($\tilde{(-x)} = -\tilde x$). Substituting into the $j$-th neuron gives $\langle w_j, \tilde x \rangle \langle u_j, \tilde x \rangle \bigl(\psi(\langle w_j, \tilde x \rangle) + \psi(-\langle w_j, \tilde x \rangle)\bigr) = \langle w_j, \tilde x \rangle \langle u_j, \tilde x \rangle$. Adding $B(x)$ and $B(-x)$ cancels $x + (-x) = 0$ and squares $\sigma(x)^{-1}$ into the rational denominator $\varepsilon + \|Cx\|^2/D$.

For the single-neuron signature, projecting $H_v$ onto $\mathrm{span}\{w, u\}$ yields eigenvalues $\frac{1}{2}\langle v, d \rangle (\langle w, u \rangle \pm \|w\|\|u\|)$, which have strictly opposite signs whenever $\lvert\langle w, u \rangle\rvert < \|w\|\|u\|$. The LayerNorm triangular decomposition splits $x = \alpha \mathbf{1} + x_\perp$: because LayerNorm depends only on $x_\perp$, the block $(x_\perp, \alpha) \mapsto (x_\perp + f_\perp(x_\perp), \alpha + f_\parallel(x_\perp))$ is triangular, reducing global bijectivity directly to $x_\perp \mapsto x_\perp + f_\perp(x_\perp)$ on $\mathbf{1}^\perp$.

**Mandatory worked counterexamples.**
- *Multi-neuron positive-definite sum ($3 I_2 \succ 0$):* take two non-collinear neurons in $\mathbb{R}^2$ with $\langle v, d_1 \rangle = \langle v, d_2 \rangle = 1$: $(w_1, u_1) = ((2, 1), (2, -1))$ and $(w_2, u_2) = ((1, 2), (-1, 2))$. Each neuron individually has exact $(1+, 1-)$ hyperbolic signature ($\lvert\langle w_i, u_i \rangle\rvert = 3 < 5 = \|w_i\|\|u_i\|$). Their symmetric operators are $\mathrm{diag}(4, -1)$ and $\mathrm{diag}(-1, 4)$, which sum to
  $$H_v = \mathrm{diag}(4, -1) + \mathrm{diag}(-1, 4) = 3 I_2 \succ 0,$$
  so $\langle x, H_v x \rangle = 3\|x\|^2 > 0$ for every nonzero $x \in \mathbb{R}^2$. Multi-neuron SwiGLU layers are therefore not deterministically indefinite without orthogonality across neuron planes.
- *Shift-bias obstruction ($\beta \neq 0$):* evaluating a shifted Pre-Norm SwiGLU neuron at $x = w$ with $\langle u, \beta \rangle \neq 0$ leaves the strictly nonzero odd residual $\langle w, \tilde w \rangle \langle u, \beta \rangle (2\sigma(\langle w, \tilde w \rangle) - 1)\,d \neq 0$.
- *LayerNorm vs. RMSNorm mean-channel split:* a block writing purely along $\mathbf{1}$ remains globally bijective under Pre-LayerNorm (`preLayerNormResBlock_meanChannel_bijective`), while the analogous Pre-RMSNorm block loses injectivity (`prenormResBlock_meanChannel_not_injective`).

## Prior Art & Exact Scope

- **Gated and bilinear MLPs:** N. Shazeer (arXiv:2002.05202, 2020); M. T. Pearce, T. Dooms, A. Rigg, J. M. Oramas & L. Sharkey (ICLR 2025); J. J. Sylvester (1852) for Law of Inertia.
- **Normalization and residual invertibility:** J. L. Ba, J. R. Kiros & G. E. Hinton (arXiv:1607.06450, 2016); B. Zhang & R. Sennrich (NeurIPS 2019); J. Behrmann et al. (ICML 2019); R. Xiong et al. (ICML 2020); H. Kim, G. Papamakarios & A. Mnih (ICML 2021).
- **Provenance:** `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`.
- **Exact scope:** Antipodal quadratic collapse requires zero additive bias in both normalization and MLP projections and a gate satisfying $\psi(z) + \psi(-z) = 1$; un-gated ReLU MLPs and nonzero shift biases do not cancel exactly. Convexity shattering requires $\dim E \ge 2$ (and $\dim E \ge 3$ for the LayerNorm version with $\mathbf{1}, e, u$ orthonormal). Global bijectivity assumes a complete space and a caller-supplied Lipschitz constant $M_\perp < \sqrt{\varepsilon}$ on the centered image ball.

## Research Context

Directly motivated by white-box weight-space audits of Pre-RMSNorm SwiGLU vs. Pre-LayerNorm GELU transformers across **194 layers of 10 open-weight models** (`Mistral-7B-Instruct-v0.3`, `gpt2`, `gpt2-medium`, `gpt2-large`, `gpt2-xl`, `pythia-70m/160m/410m`, plus `google/vit-base-patch16-224` and `Cerebras-GPT-111M`). In empirical audits, scale-invariant `Mistral-7B` SwiGLU layers collapsed to $0.021\%$ global / $0.082\%$ per-neuron AM-GM gauge excess with exact zero antipodal shift obstruction ($\|\beta\| = 0$) and $32/32$ layers showing balanced ($n_+ / 4096 = 0.50046$) indefinite spectra, whereas all $162$ Pre-LayerNorm GELU layers exhibited $23\times\text{--}94\times$ larger AM-GM excess ($1.866\%\text{--}9.088\%$), exact $\operatorname{span}\{\mathbf{1}\}$ invariance ($10^{-14}\text{--}9 \times 10^{-14}$), and nonzero $2\|\beta\|_2$ antipodal obstructions ($2.43\text{--}8.56$).

## Map to the Lean File

All declarations live in [PreNormGLUBilinearParityAndBalancedSignature.lean](./PreNormGLUBilinearParityAndBalancedSignature.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Unit-sum gate family (SwiGLU, GeGLU, ReGLU) & parity decomposition | `UnitSumGate`, `unitSumGate_iff_odd_centered`, `unitSumGate_sigmoid`, `unitSumGate_gaussianCDF`, `unitSumGate_symStep`, `glu_even_eq_bilinear`, `swiglu_even_eq_bilinear`, `swiglu_odd_eq_tanh`, `geglu_even_eq_bilinear`, `reglu_even_eq_bilinear` |
| Per-neuron gauge invariance, AM–GM optimality & non-bilinearity | `gluMLP_gauge_invariant`, `balanced_gauge_edit_cost_min`, `mlp_balanced_gauge_edit_cost_min`, `gluWrite_odd_eq_zero_iff`, `swigluWrite_not_pure_bilinear`, `gegluWrite_not_pure_bilinear`, `regluWrite_not_pure_bilinear` |
| Bias-free Pre-Norm antipodal collapse & shift-bias obstruction | `prenorm_glu_residual_antipodal_collapse`, `preRMSNorm_swiglu_residual_antipodal_collapse`, `preLayerNorm_swiglu_residual_antipodal_collapse`, `prenorm_antipodal_tensor_recovery`, `shiftedPrenormVec_odd_iff`, `shifted_prenorm_swiglu_odd_residual_ne_zero` |
| Normalized Top-$k$ router convexity dichotomy & midpoint shattering | `normTopKRegion_eq_topKCone_of_uniform_bias`, `normTopKRegion_convex_of_nonpos_bias_gap`, `normRouter_pair_convex_iff`, `normRouter_pair_midpoint_shatters`, `normTop1_two_experts_convex_iff` |
| Single/orthogonal signature vs. mandatory $3 I_2 \succ 0$ counterexample | `bilinearOp`, `single_neuron_balanced_signature`, `orthogonal_k_neuron_balanced_signature`, `two_noncollinear_neurons_posDef_three_id_counterexample` |
| LayerNorm vs. RMSNorm quotient split & 5-zone phase diagram | `layerNorm_shift_futureEquivalent`, `layerNorm_active_quotient_equiv_orth`, `layerNorm_vs_rmsNorm_futureSeparated_dichotomy`, `euclidean_layerNorm_vs_rmsNorm_dimension_split`, `geometry_vs_dynamics_nonsaturated_trichotomy`, `layerNorm_strict_region_convex_iff` |
| Pre-LayerNorm triangular invertibility & mean-channel dichotomy | `preLayerNormResBlock_injective_iff`, `preLayerNormResBlock_bijective_iff`, `preLayerNormResBlock_global_bijective_of_perp_ball_lip`, `preLayerNormResBlock_meanChannel_bijective`, `prenormResBlock_meanChannel_not_injective`, `preLayerNormResBlock_centered_cylinder_injective` |
