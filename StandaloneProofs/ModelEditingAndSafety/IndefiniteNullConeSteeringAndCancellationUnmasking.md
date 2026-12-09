# Indefinite Null-Cone Steering, Bilinear Control, and Compositional Curl Unmasking

## Problem & Main Results

Additive activation steering $x \mapsto x + \alpha s$ passes through Pre-RMSNorm layers and quadratic gated-MLP (`SwiGLU`/`GeGLU`/`ReGLU`) interactions, while multi-layer residual networks can cancel opposing layer contributions on clean inputs. How does steering saturate under RMSNorm, when can steering remain zero-collateral through second order at all amplitudes $\alpha$, and what numerical fragility hides behind opposing-layer cancellation?

1. **Pre-RMSNorm radial saturation and quadratic leakage.** Under $\nu(z) = z / \sqrt{\varepsilon + \|z\|^2 / D}$, additive steering aligns monotonically with $\hat{s}$ (`rmsNorm_steered_projection_strictMono`), converges to the ray limit $\sqrt{D}\hat{s}$ with exact $O(1/\alpha^2)$ saturation error (`rmsNorm_steered_saturation_exact_and_inv_sq_bounds`), and stays inside a certified Lipschitz safe corridor $(\alpha_{\text{flip}}, \alpha_{\max})$. Orthogonalizing $s$ against a linear readout eliminates linear collateral, yet leaves exact quadratic bilinear shift $2\alpha \langle x, H s\rangle + \alpha^2 \langle s, H s\rangle$ strictly nonzero (`zero_linear_nonzero_quadratic_bilinear_witness`).

2. **Indefinite null-cone signature dichotomy and Sylvester obstruction.** All-$\alpha$ zero-collateral second-order steering outside $\ker H$ exists if and only if $H$ is indefinite on the linear+cross-protected subspace $W_{\text{prot}}^\perp \cap (H x)^\perp$. When indefinite, intersecting a target direction with the null cone via the closed-form quadratic discriminant $\Delta = b^2 - a c \ge 0$ repairs collateral with target-gain efficiency $\ge \|w_{\text{safe}}\| / \sqrt{1 + r}$ (`indefinite_null_cone_exact_solution`, `indefinite_null_cone_target_gain_bound`). Across multiple contrasts, any definite positive linear combination blocks all nonzero simultaneous null-cone steering; firewalled $W_d$ LoRA adapters leave bilinear null cones invariant.

3. **Truncated top-$r$ spectral control and rollout separation.** Projecting out the top-$r$ eigenspace of $H$ bounds residual second-order collateral by $2|\alpha|\sigma\|P_{>r} x\|\|P_{>r} s\| + \alpha^2 \sigma \|P_{>r} s\|^2$, while multi-step rollouts cleanly separate transient exponential snap-back from persistent $(1-\rho)^{-1}$-amplified lock-in (`transient_vs_persistent_sharp_separation`).

4. **Compositional 2-face curl, hidden cancellation unmasking, and paired co-scaling rescue.** The quadratic 2-face Hodge curl equals $2\langle u, H v\rangle$, vanishes under $H$-conjugacy, and can remain arbitrarily large on an unfolded contractive residual corridor ($\beta_0 = 1$). When two layers carry opposing contributions $c_1, c_2$ with cancellation ratio $\kappa_{\text{curl}} = (|c_1|+|c_2|)/|c_1+c_2|$, independent layer perturbations unmask sensitivity $(\kappa_{\text{curl}} \pm 1)/2$, and Higham summation rounding preserves sign if and only if $\gamma \kappa_{\text{curl}} < 1$ (`float_rounding_curl_flip_sharp_iff`). Paired co-scaling $(1+\varepsilon)c_1 + (1+\varepsilon)c_2$ cancels the amplification from $|\varepsilon|(C/\delta_0)$ down to $|\varepsilon|$ (`paired_coscaling_rescue`).

## How the Proof Works

Inside a bias-free `UnitSumGate` GLU layer, the antipodal even part $x \mapsto \mathrm{GLU}(x) + \mathrm{GLU}(-x)$ collapses to a symmetric bilinear form $\langle x, H x\rangle$. Expanding $\langle x + \alpha s, H(x + \alpha s)\rangle - \langle x, H x\rangle = 2\alpha\langle x, H s\rangle + \alpha^2\langle s, H s\rangle$ shows that vanishing for all $\alpha \in \mathbb{R}$ is equivalent to $s \in (H x)^\perp$ and $\langle s, H s\rangle = 0$. Given $w_0 \in W_{\text{prot}}^\perp \cap (H x)^\perp$ and an indefinite witness $v$ on that subspace, solving $\langle w_0 + t v, H(w_0 + t v)\rangle = 0$ is a single real quadratic equation whose discriminant is nonnegative whenever $w_0$ and $v$ have opposite quadratic signs. For two-layer cancellation, decomposing layer perturbations $(\varepsilon_1, \varepsilon_2)$ into common mode $\bar\varepsilon = \frac{\varepsilon_1+\varepsilon_2}{2}$ and differential mode $\Delta\varepsilon = \frac{\varepsilon_1-\varepsilon_2}{2}$ yields the exact identity
$$\varepsilon_1 c_1 + \varepsilon_2 c_2 = \bar\varepsilon(c_1 + c_2) + \Delta\varepsilon(c_1 - c_2),$$
showing why common-mode co-scaling ($\Delta\varepsilon = 0$) incurs zero $\kappa_{\text{curl}}$ amplification while differential perturbations scale by $|c_1 - c_2| / |c_1 + c_2| = \kappa_{\text{curl}}$ when $c_1 c_2 \le 0$.

**Three sharp boundary witnesses:**

- **Zero-linear / nonzero-quadratic leakage (`zero_linear_nonzero_quadratic_bilinear_witness`):** In $\mathbb{R}^2$ with readout $e_0$, steering along $s = e_1 \perp e_0$ preserves $\langle e_0, x + \alpha e_1\rangle = \langle e_0, x\rangle$ for all $\alpha$, yet a single neuron $(w, u, d) = (e_1, e_1, e_0)$ suffers exact quadratic shift $\alpha^2 \neq 0$ at $x = 0$.

- **Multi-contrast Sylvester obstruction vs. $\mathbb{R}^3$ rescue (`simultaneous_indefinite_pair_obstruction_witness`, `simultaneous_indefinite_solution_witness`):** On $\mathbb{R}^2$, $H_1 = \operatorname{diag}(2, -1)$ and $H_2 = \operatorname{diag}(-1, 2)$ are each indefinite, yet $H_1 + H_2 = I_2 \succ 0$ forces the common null cone to collapse to $\{0\}$. On $\mathbb{R}^3$, $H_1 = \operatorname{diag}(1, -1, 0)$ and $H_2 = \operatorname{diag}(1, 0, -1)$ admit the nonzero common null-cone ray $s = (1, 1, 1)$ outside both kernels.

- **Hidden cancellation fragility vs. paired co-scaling (`clean_forward_equiv_arbitrary_fragility`, `two_layer_coscaling_rescue_witness`):** For any clean margin $\delta_0 > 0$ and arbitrary fragility threshold $M > 0$, offsetting two opposing layers by $\pm C$ preserves the clean forward map identically while pushing single-layer sensitivity past $M$; applying the same relative scale $(1+\varepsilon)$ to both layers restores relative error to $|\varepsilon|$ independent of $C$.

## Prior Art & Exact Scope

**Attribution.** Activation addition and contrastive representation steering are due to Turner et al. (2023), Zou et al. (2023), and Rimsky et al. (*ACL* 2024). Sylvester's law of inertia is from Sylvester (*Phil. Mag.* 1852); even bilinear MLP structure follows Pearce et al. (*ICLR* 2025); invertible residual homeomorphisms and neural network topology follow Behrmann et al. (*ICML* 2019) and Naitzat, Zhitnikov & Lim (*JMLR* 2020); summation conditioning is from Higham (*Accuracy and Stability of Numerical Algorithms*, 2002); paired weight/activation rescaling connects to Xiao et al. (*ICML* 2023, SmoothQuant) and Hu et al. (*ICLR* 2022, LoRA).

**Exact scope.** Indefinite null-cone steering requires indefiniteness restricted to $W_{\text{prot}}^\perp \cap (H x)^\perp$; multi-neuron SwiGLU bilinear operators are not guaranteed indefinite without structural assumptions (two rank-2 neurons in $\mathbb{R}^2$ can sum to $3 I_2 \succ 0$). Zero-collateral guarantees govern the even quadratic part of bias-free unit-sum GLU layers and do not automatically cancel odd higher-order `silu` residuals at large $\alpha$. Cancellation unmasking and paired co-scaling are proved for explicit 2-layer combinations and Higham relative-error envelopes.

## Research Context

Directly motivated by two live failure modes discovered on `Mistral-7B-Instruct-v0.3` Layer 31 (`fp64`): (1) linearly orthogonal steering vectors $s_\perp$ ($|\langle a_{\text{coll}}, s_\perp\rangle| \le 6.94 \times 10^{-18}$) still leaked quadratic SwiGLU collateral ($-0.0580, +0.8618, +0.6690$), which the closed-form codimension-$\le 2$ indefinite null-cone solver wiped $100.0000\%$ ($1.13 \times 10^{-17}\text{--}1.17 \times 10^{-16}$ across 20-token step-adaptive rollouts and $1.11 \times 10^{-15}\text{--}3.99 \times 10^{-15}$ across $m = 1\text{..}4$ simultaneous contrasts with $\le 3.44\%$ flip overhead, plus $1.76 \times 10^{-14}$ on `ViT-base` L11); and (2) single-layer L30 damping unmasked $94.56\%$ hidden L30 $\to$ L31 curvature cancellation ($0.3582 \to 7.8281$, $21.85\times$ blowup), whereas paired L30 + L31 co-scaling held curl down to $0.0574$ ($136.29\times$ unmasking-vs-rescue gap).

## Map to the Lean File

All results are mechanized in [IndefiniteNullConeSteeringAndCancellationUnmasking.lean](./IndefiniteNullConeSteeringAndCancellationUnmasking.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Pre-RMSNorm alignment, $O(1/\alpha^2)$ saturation & safe corridor | `rmsNorm_steered_projection_strictMono`, `rmsNorm_steered_saturation_exact_and_inv_sq_bounds`, `rmsNorm_steered_tendsto_ray_limit`, `certified_safe_steering_corridor` |
| Zero-linear / nonzero-quadratic leakage witness | `zero_linear_nonzero_quadratic_bilinear_witness` |
| Indefinite null-cone repair, efficiency bound & LoRA invariance | `quadratic_line_intersection_closed_form`, `indefinite_null_cone_exact_solution`, `indefinite_null_cone_target_gain_bound`, `lora_firewalled_bilinear_null_cone_invariant` |
| Multi-contrast Sylvester obstruction ($\mathbb{R}^2$) vs. solution ($\mathbb{R}^3$) | `simultaneous_indefinite_pair_obstruction_witness`, `simultaneous_indefinite_solution_witness` |
| Truncated spectral residual & transient vs. persistent rollout | `truncated_bilinear_collateral_residual_bound`, `transient_vs_persistent_sharp_separation` |
| 2-face curl, $H$-conjugacy & curved-yet-unfolded corridor | `h_conjugacy_curl_cancellation`, `curved_yet_unfolded_residual_corridor` |
| Unmasking floors, Higham rounding iff & arbitrary fragility | `opposite_sign_layer_sensitivities_exact`, `float_rounding_curl_flip_sharp_iff`, `clean_forward_equiv_arbitrary_fragility`, `clean_forward_equiv_arbitrary_decision_flip` |
| Common/differential split & paired co-scaling rescue | `curl_perturbation_common_diff_identity`, `paired_coscaling_rescue`, `two_layer_coscaling_rescue_witness`, `controlFlip_box_vs_coscaling_separation` |
