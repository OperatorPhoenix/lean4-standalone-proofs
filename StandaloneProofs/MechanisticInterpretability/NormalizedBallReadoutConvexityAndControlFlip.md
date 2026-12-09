# Normalized-Ball Readout Convexity, Sharp Fixed-Fan Control Flip, Dunkl–Williams RMSNorm Damping, and Residual Invertibility

## Problem & Main Results

Certifying that a Pre-Norm classifier or residual block preserves its prediction over a Euclidean ball $B(x_0, r)$ requires sharp geometry for the normalization map $\nu(x) = x / \sigma(x)$ ($\sigma(x) = \sqrt{\varepsilon + \|x\|^2/D}$), tight cancellation thresholds for sums, and Lipschitz contraction laws for residual maps $B(x) = x + f(x)$. This unit unifies five theorems:

1. **Zero-relaxation-gap normalized Euclidean-ball decision theorem and radical-free quartic criterion.**
   - In any real inner-product space with $\dim E \ge 2$, universal certification of a biased normalized linear readout $b + A\langle e, x \rangle/\sigma(x) \ge c$ over a closed Euclidean ball $B(x_0, r)$ reduces with zero relaxation gap to an exact 1D slice envelope (`NormalizedReadBall.threshold_iff`) and a radical-free 1D quartic test with explicit sign-sheet guards (`NormalizedQuarticRule.complete_weak`, `source_weak`).
   - Exact inverse fibers and quadratic-image characterizations describe how affine and quadratic source sets map under $\nu$.

2. **Pre-Norm convexity dichotomy and dominance over isotropic funnel screens.**
   - Unnormalized linear greedy cells are convex, whereas the strict Pre-Norm positive region $\{x \mid b + A\langle e, x \rangle/\sigma(x) > 0\}$ is convex **if and only if** $b \le 0$ or $b \ge A\sqrt{D}$; for every $0 < b < A\sqrt{D}$, an orthogonal midpoint flips sign.
   - The exact biased Pre-Norm ball envelope universally dominates isotropic funnel Lipschitz screens and strictly certifies an explicit 1-parameter radial family where funnel screens return negative (inconclusive).

3. **Sharp fixed-fan control flip law ($\kappa = 2\,\mathrm{CS} - 1$) and normalized equal-bias dichotomy.**
   - For a finite sum $M = \sum_i f_i > 0$ with gross mass $G = \sum_i \lvert f_i \rvert$ and class share $\mathrm{CS} = P/M$, the condition number satisfies $\kappa = G/M = 2\,\mathrm{CS} - 1$. Sign preservation under all coordinatewise relative perturbations $\lvert \delta_i \rvert \le \varepsilon \lvert f_i \rvert$ holds **if and only if** $\varepsilon < r^* = 1/\kappa$, with a unique boundary zero adversary on the support.
   - For normalized readouts, the projected flip radius $r^* = 1/\kappa$ is sharp **if and only if** the two class biases agree ($c_t = c_j$).

4. **$\varepsilon$-regularized Dunkl–Williams law, ball-wise Lipschitz dimension dichotomy, and SwiGLU non-vacuity.**
   - For all $x, y$ in a real inner-product space, RMSNorm satisfies the sharpened inequality
     $$\|\nu(x) - \nu(y)\| \le \frac{2\|x - y\|}{\sigma(x) + \sigma(y)},$$
     with equality for $\varepsilon > 0$ if and only if $\|x\| = \|y\|$.
   - The global Lipschitz constant is $1/\sqrt{\varepsilon}$ (sharp yet never attained). On a ball $B(x_0, r)$, a dimension dichotomy emerges: for $\dim E \ge 2$, the exact local Lipschitz constant is $1/\sigma_{\min}$, whereas in 1D on $(0, \infty)$ it drops strictly to the radial constant $\varepsilon/\sigma_{\min}^3$.
   - Under geometric norm growth, Dunkl–Williams yields depth-uniform damping. A unit SwiGLU neuron is $3$-Lipschitz and bounded by $1$ on the unit sphere yet neither globally Lipschitz nor globally bounded on $\mathbb{R}^d$, proving why sphere-restricted hypotheses are non-vacuous where global-Lipschitz theorems fail.

5. **Banach bi-Lipschitz residual invertibility and zero-collision quantized hidden states.**
   - On any complete normed space, $B(x) = x + f(x)$ with $\mathrm{Lip}(f) = L < 1$ is $(1-L, 1+L)$ bi-Lipschitz and globally bijective, with explicit fixed-point error bounds and exact collapse at $L = 1$.
   - Pre-Norm residual blocks are globally bijective whenever the branch is $M$-Lipschitz with $M < \sqrt{\varepsilon}$ and injective on the exterior shell $\|x\| \ge R$ whenever $M < \sqrt{\varepsilon + R^2/D}$.
   - Uniform coordinatewise $\Delta$-quantization of an $L$-layer heterogeneous residual stack suffers zero hidden-state collisions above the exact separation threshold $\Delta\sqrt{n} / \prod_\ell (1 - L_\ell)$, attained with zero slack on the boundary.

## How the Proof Works

For `NormalizedReadBall.threshold_iff`, decomposing $x = x_0 + t e + s u$ ($u \perp e$, $t^2 + s^2 \le r^2$) fixes the numerator $\langle e, x \rangle$ while allowing the transverse radius $s$ to vary monotonically over $[0, \sqrt{r^2 - t^2}]$. Depending on the sign of $\langle e, x \rangle$, the minimum of $\langle e, x \rangle / \sqrt{\varepsilon + \|x\|^2/D}$ at fixed $t$ occurs either at $s = 0$ or on the boundary $s = \sqrt{r^2 - t^2}$, eliminating the entire $(d - 1)$-dimensional transverse ball without relaxation. Guarding the sign sheet then squares out the square root into a 1D quartic inequality.

The $\varepsilon$-regularized Dunkl–Williams proof lifts $(x, \sqrt{\varepsilon D})$ into $E \times \mathbb{R}$, where $\sigma(x) = \|(x, \sqrt{\varepsilon D})\| / \sqrt{D}$ reduces the bound to the classical Kirk–Smiley inner-product identity
$$\left\|\frac{u}{\|u\|} - \frac{v}{\|v\|}\right\|^2 = \frac{\|u - v\|^2 - (\|u\| - \|v\|)^2}{\|u\|\|v\|} \le \frac{4\|u - v\|^2}{(\|u\| + \|v\|)^2}$$
via AM–GM, reading off $\|x\| = \|y\|$ directly from the AM–GM equality case. For residual blocks, contraction of $y \mapsto z - f(y)$ on a complete normed space gives global bijectivity with explicit fixed-point error bounds whenever $\mathrm{Lip}(f) = L < 1$, and composing $d$ heterogeneous layers yields exact lower expansion $\prod_\ell (1 - L_\ell)$, directly yielding the zero-collision quantization separation threshold.

**Worked separation and boundary witnesses.**
- *Nonconvex biased ball certification (`radial_ball_nonconvex_biased_envelope_certifies`):* at $D = \varepsilon = A = 1$, center projection $\mu = 2$, transverse offset $\beta = 0$, radius $r = 3/2$, and $b \in (-1/\sqrt{5}, 1/\sqrt{5})$, the exact envelope certifies strict positivity across the entire ball while the isotropic funnel screen fails ($< 0$).
- *SwiGLU non-vacuity (`swiglu_unit_sphere_hypotheses_nonvacuous`):* on $\mathbb{R}$, $\mathrm{silu}(x) \cdot x$ is bounded by $1$ and $3$-Lipschitz on $[-1, 1]$, yet grows quadratically for $x \to +\infty$ and fails every global Lipschitz bound.
- *Zero-slack quantization collision (`quantized_collision_sharp_at_threshold`):* two distinct inputs separated by exactly $\Delta\sqrt{n} / \prod_\ell (1 - L_\ell)$ collide under uniform $\Delta$-quantization, matching the certified zero-collision threshold with zero gap.

## Prior Art & Exact Scope

- **Dunkl–Williams and Kirk–Smiley:** C. F. Dunkl & K. S. Williams (*Amer. Math. Monthly* 71(1):53–54, 1964); W. A. Kirk & M. F. Smiley (*Amer. Math. Monthly* 71(8):880–882, 1964).
- **Normalization, residual invertibility, and summation conditioning:** N. J. Higham (2002, Ch. 3–4); J. L. Ba et al. (2016); B. Zhang & R. Sennrich (NeurIPS 2019); J. Behrmann et al. (ICML 2019); R. Xiong et al. (ICML 2020); H. Kim et al. (ICML 2021); G. Xiao et al. (ICLR 2024).
- **Provenance:** `No Prior Art Found (with exact search queries checked)` for the zero-relaxation-gap 1D radical-free quartic `iff` over LayerNorm/RMSNorm balls (queries: `"NormalizedReadBall" OR ("LayerNorm" OR "RMSNorm" "Euclidean ball" "quartic" "exact" "if and only if")`; `exact quartic criterion LayerNorm RMSNorm linear classifier Euclidean ball robustness certification necessary and sufficient`) + `Exact Sharpening / Boundary Counterexample` + `Mechanization of Known Theorem`.
- **Exact scope:** `NormalizedReadBall.threshold_iff`, midpoint shattering, and the $1/\sigma_{\min}$ ball Lipschitz constant require $\dim E \ge 2$ (in 1D the ball Lipschitz constant drops to $\varepsilon/\sigma_{\min}^3$). `dw_normVec_dunkl_williams` requires a real inner-product space (constant $2$ fails in non-Hilbert Banach norms by Kirk–Smiley). Geometric stack damping assumes an explicit growth hypothesis $\|h_\ell\| \ge \rho_0 q^\ell$ ($q > 1$), and residual invertibility / zero-collision theorems assume caller-supplied Lipschitz constants and unclipped uniform $\Delta$-quantization.

## Research Context

Directly motivated by eliminating the relaxation gap in certifying linear classifier and vocabulary readouts after LayerNorm or RMSNorm over Euclidean input balls $B(x_0, r)$ and by diagnosing silent `bf16`/perturbation flips in untied language-model heads. In live 4-block `Qwen2.5-1.5B` (L24..L27) and 2-block `Llama-3.1-8B-Instruct` (L30..L31) certifications, the exact 1D radical-free quartic criterion certified strict top-1 winner preservation ($+2.209$ and $+13.622$ minimum margins) where isotropic funnel screens failed, while the sharp $\kappa = 2\mathrm{CS} - 1$ signed-contributor flip law explained the $100\%$ separation between untied heads (`Mistral-7B` $\kappa = 182.3$, `pythia-410m` $\kappa = 127.3$, `ViT-base` $\kappa = 63.8$) and tied heads (`gpt2-xl` $\kappa = 2.2$, `gpt2` $\kappa = 8.1$).

## Map to the Lean File

All declarations live in [NormalizedBallReadoutConvexityAndControlFlip.lean](./NormalizedBallReadoutConvexityAndControlFlip.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Exact normalized ball decision theorem, quartic test & quadric images | `NormalizedReadBall.threshold_iff`, `NormalizedReadBall.strict_threshold_iff`, `NormalizedQuarticRule.complete_weak`, `NormalizedQuarticRule.source_weak`, `normVec_eq_iff_radial_source`, `normVec_image_affine_quadratic` |
| Pre-Norm convexity dichotomy, routing & biased ball screen dominance | `closedGreedyCell_convex`, `prenorm_strict_region_convex_iff`, `prenorm_midpoint_flips_of_pos_bias`, `biased_prenorm_ball_margin_ge_iff`, `funnel_ball_margin_screen_le_envelope`, `radial_ball_nonconvex_biased_envelope_certifies` |
| Sharp $\kappa = 2\,\mathrm{CS} - 1$ control flip & equal-bias dichotomy | `kappa_eq_two_classShare_sub_one`, `sharp_no_flip_iff`, `boundary_zero_unique_on_support`, `cancellation_injection_exact`, `flipRadius_unimprovable`, `normalized_sharp_flip_law_iff_equal_bias` |
| $\varepsilon$-Dunkl–Williams, ball Lipschitz dimension split & SwiGLU non-vacuity | `dw_normVec_dunkl_williams`, `dw_normVec_eq_iff`, `dw_normVec_global_lipschitz_sharp_iff`, `normVec_ball_lipschitz_sharp_iff`, `normVec_ball_lipschitz_sharp_iff_one_dim`, `radial_ball_dw_strictly_beats_funnel`, `swiglu_unit_sphere_hypotheses_nonvacuous`, `prenorm_eps_swiglu_stack_damping` |
| Banach bi-Lipschitz residual invertibility & zero-collision quantization | `resBlock_bilipschitz`, `resBlock_bijective_of_complete`, `resBlock_sharp_collapse_at_one`, `evalResStack_heterogeneous_bijective`, `prenormResBlock_global_bijective`, `prenormResBlock_shell_injective`, `quantized_resStack_zero_collision`, `quantized_collision_sharp_at_threshold` |
