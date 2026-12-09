# Data-Free SwiGLU Pruning Warranties, Coupled Hadamard-Gram Bounds, and Huber-Capped Multi-Block Tubes

## Problem & Main Results

Bounding the worst-case output change of a pruned SwiGLU MLP $F_P(x) = \sum_{j \in P} \mathrm{silu}(\langle w_j, x \rangle)\,\langle u_j, x \rangle\,d_j$ uniformly over a Euclidean ball $\|x\|_2 \le R$ without data requires tight analytic envelopes on $\mathrm{silu}(z) = z / (1 + e^{-z})$ and spectral inequalities that capture signed cancellation across neurons without forming $d_{\mathrm{in}}^2$ or $d_{\mathrm{in}}^3$ matrices. This unit formalizes six layers of bounds:

1. **Calculus-free global `SiLU` bounds and ball pruning warranties.**
   - For all $z \in \mathbb{R}$, $\lvert \mathrm{silu}(z) \rvert \le \lvert z \rvert$, $\mathrm{silu}(z) - \mathrm{silu}(-z) = z$, $\mathrm{silu}$ is globally $2$-Lipschitz, and on $z \le 0$ it satisfies the sharp floor $-e^{-1} \le \mathrm{silu}(z) \le 0$.
   - Collinear gate/output neurons merge with zero error; pruning any subset $P$ on $\|x\|_2 \le R$ satisfies explicit $\ell_2$ error bounds and certifies `argmax` preservation whenever the margin exceeds twice the pruning budget.

2. **Khatri–Rao Hadamard-Gram and three-spectral-norm pruning bounds.**
   - Using $(A \odot B)^\top (A \odot B) = (A^\top A) \circ (B^\top B)$ and SVD-free transpose operator-norm duality, the pruned output obeys $\|F_P(x)\|_2^2 \le \lambda_d \lambda_{\mathrm{kr}} R^4$ (via the $p \times p$ Hadamard Gram matrix $(W_g W_g^\top) \circ (W_u W_u^\top)$) and the closed-form three-spectral bound $\|F_P(x)\|_2^2 \le \lambda_d \lambda_g \lambda_u R^4$.

3. **Coupled $W_d$-Hadamard-Gram bounds and differential Jacobian Lipschitzness.**
   - Splitting $\mathrm{silu}(z) = \frac{1}{2}z + (\mathrm{silu}(z) - \frac{1}{2}z)$ with $\lvert \mathrm{silu}(z) - \frac{1}{2}z \rvert \le \frac{1}{2}\lvert z \rvert$ pulls signed cancellation of $W_d$ directly inside the $m \times m$ positive semidefinite matrix $W_d\bigl((W_g W_g^\top) \circ (W_u W_u^\top)\bigr) W_d^\top$.
   - On $\|x\|_2, \|x'\|_2 \le R$, the full SwiGLU map satisfies $\|F(x') - F(x)\|_2 \le 3 R \sqrt{\lambda_d \lambda_{\mathrm{kr}}}\,\|x' - x\|_2$.

4. **Sharp global quartic `SiLU` remainder and 3-way coupled cubic Gram bound.**
   - For every $z \in \mathbb{R}$, the Maclaurin remainder satisfies the global two-regime envelope
     $$-\min\!\left(\frac{z^2}{4},\, \frac{z^4}{48}\right) \le \mathrm{silu}(z) - \frac{z}{2} - \frac{z^2}{4} \le 0,$$
     paired with the 3-way coupled PSD Gram bound $W_d (G_g \circ G_g \circ G_u) W_d^\top$ for the leading cubic term.

5. **First-order Jacobian-folded $O(\rho^2)$ pruning and $O(n^3)$ Schur majorization.**
   - Because $\mathrm{silu}'$ is globally $1$-Lipschitz, $\mathrm{silu}$ has quadratic first-order Taylor remainder $\le \frac{1}{2}(z' - z)^2$. Folding $b_{\mathrm{fold}} = F_P(x_0)$ and $J_{\mathrm{fold}} = DF_P(x_0)$ into adjacent linear maps cancels both $0$-th and $1$-st order pruning error, shrinking residual drift on $B(x_0, \rho)$ from $O(R^2)$ to $O(\rho^2)$.
   - Schur Hadamard-diagonal majorization replaces $p \times p$ neuron-space Gram matrices with an $O(n^3)$ input-space bound.

6. **Globally Huber-capped `SiLU` tubes, Pre-RMSNorm damping, and normalized-read bridge.**
   - Combining $\lvert \mathrm{silu}'(z) \rvert \le 2$ with $1$-Lipschitzness of $\mathrm{silu}'$ yields the global Huber-capped first-order remainder
     $$\bigl\lvert \mathrm{silu}(z_0 + \delta) - \mathrm{silu}(z_0) - \mathrm{silu}'(z_0)\delta \bigr\rvert \le \min\!\left(\frac{1}{2}\delta^2,\, 4\lvert\delta\rvert\right).$$
   - Iterating a Huber-capped multi-layer recurrence $r \mapsto A r + \min(\frac{1}{2} H r^2, C r)$ eliminates super-exponential $r_0^{2^L}$ blowup and proves global $O(r_0)$ linear scaling $r_L \le (A + C)^L r_0$, telescoping cleanly across arbitrary depth $L$ and composing with Pre-RMSNorm $2/\|h\|_2$ inverse-norm damping and exact normalized-readout ball certification.

## How the Proof Works

The calculus-free bounds on $\mathrm{silu}$ rely on the elementary inequalities $1 + u \le e^u$ and $e^{-z} e^z = 1$. For the negative floor, $-z \le e^{-z - 1}$ implies $(-z) e \le e^{-z} < 1 + e^{-z}$, immediately giving $-e^{-1} \le z / (1 + e^{-z}) \le 0$. For the quartic envelope, parity reduces the proof to $u \ge 0$, where $\mathrm{silu}(u) - \frac{u}{2} - \frac{u^2}{4} = -\frac{u}{2}\bigl(\frac{u}{2} - \tanh(u/2)\bigr)$ and the elementary polynomial inequality $0 \le x - \tanh(x) \le \min(x, x^3/3)$ at $x = u/2$ yields $-\min(u^2/4, u^4/48)$ globally without power-series radius restrictions.

To avoid materializing $d_{\mathrm{in}}^2 \times d_{\mathrm{in}}^2$ tensors, `transpose_op_norm_sq_le_of_gram_le` proves via Cauchy–Schwarz that if $M^\top M \preceq \lambda I$ (or $M M^\top \preceq \lambda I$), then $\|M v\|_2^2 \le \lambda \|v\|_2^2$ directly without invoking SVD. Applying this to $W_d$ composed with the Khatri–Rao product keeps all Gram matrices of size $m \times m$ or $p \times p$. For multi-layer tubes, capping the quadratic remainder $\frac{1}{2} H r^2$ by $C r$ ensures $A r + \min(\frac{1}{2} H r^2, C r) \le (A + C) r$ for every $r \ge 0$, so simple induction replaces double-exponential $r_0^{2^L}$ growth with $(A + C)^L r_0$.

**Worked bound comparisons.**
- *Huber cap vs. uncapped quadratic recurrence:* under an uncapped quadratic stage $r_{k+1} = A r_k + \frac{1}{2} H r_k^2$, once $\frac{1}{2} H r_k > 1$ the radius squares at every layer, blowing up like $(c r_0)^{2^L}$. Because $\lvert \mathrm{silu}' \rvert \le 2$ holds everywhere on $\mathbb{R}$, the linear cap $4\lvert \delta \rvert$ dominates $\frac{1}{2}\delta^2$ whenever $\lvert \delta \rvert > 8$, locking every stage inside $r_L \le (A + C)^L r_0$ for all $L \in \mathbb{N}$ and all $r_0 \ge 0$.
- *Quartic vs. quadratic SiLU envelope:* the two-regime global lower bound $-\min(z^2/4, z^4/48)$ switches at $\lvert z \rvert = 2\sqrt{3}$, matching the exact fourth-order Maclaurin expansion near the origin while remaining bounded by $z^2/4$ at arbitrarily large activations.

## Prior Art & Exact Scope

- **Khatri–Rao product and gated MLPs:** C. G. Khatri & C. R. Rao (*Sankhyā* 30(2), 1968); N. Shazeer (arXiv:2002.05202, 2020).
- **Pre-RMSNorm residual blocks:** B. Zhang & R. Sennrich (NeurIPS 2019); R. Xiong et al. (ICML 2020).
- **Provenance:** `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Exact scope:** All pruning bounds hold universally over closed Euclidean balls $\|x\|_2 \le R$ (data-free) given caller-supplied spectral upper bounds ($\lambda_d, \lambda_{\mathrm{kr}}, \lambda_c, \lambda_{\mathrm{cubic}}, \lambda_g, \lambda_u$). While Huber capping eliminates $r^{2^L}$ blowup, worst-case linear depth amplification $(A + C)^L r_0$ can still be large across deep networks at wide radii. The normalized-read certificate requires $\dim E \ge 2$ and caller-supplied local Jacobian/Hessian bounds on the upstream ball $B(h_0, r_0)$.

## Research Context

Directly driven by the extreme conservatism of naive scalar triangle-sum and uncoupled Lipschitz pruning bounds on real `Qwen2.5-1.5B` layers ($8{,}960$ neurons per block, $35{,}840$ neurons across L24..L27). Replacing scalar triangle sums ($885.84 / 634.19 / 527.18$ on $10\%$ tail pruning of L00 / L14 / L27) with coupled Khatri–Rao Hadamard-Gram and sharp $-z^4/48$ quartic 3-way Gram warranties tightened bounds $185\times\text{--}449\times$ down to $1.974 / 2.936 / 2.848$, reaching a $4.01\times$ certificate-to-empirical ratio on L27 (against $0.7095$ adversarial drift). Adding globally Huber-capped ($\min(\frac{1}{2}\delta^2, 4|\delta|)$) directional pullback across 4 blocks (L24..L27) achieved $1.02\times\text{--}1.40\times$ ratios up to $r_0 = 10^{-3}$ ($0.3698$ certified vs. $0.2649$ empirical, certifying strict top-1 winner margin $+2.209 > 0$).

## Map to the Lean File

All declarations live in [SwiGLUPruningWarrantyAndMultiBlockDirectionalTubes.lean](./SwiGLUPruningWarrantyAndMultiBlockDirectionalTubes.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Global SiLU floor $-e^{-1}$, antipodal law, $2$-Lipschitz & ball pruning | `siluReal_abs_le_abs`, `siluReal_antipodal_sub`, `siluReal_global_two_lipschitz`, `siluReal_neg_global_floor_neg_inv_e`, `swiglu_collinear_exact_merge`, `swiglu_pruned_subset_ball_bound`, `swiglu_pruning_argmax_ball_warranty` |
| Khatri–Rao Hadamard-Gram identity, SVD-free duality & spectral bounds | `khatriRao_gram_eq_hadamard`, `transpose_op_norm_sq_le_of_gram_le`, `swiglu_khatriRao_hadamard_l2_ball_bound`, `swiglu_three_spectral_pruning_sq_bound` |
| Coupled $W_d$-Hadamard-Gram even/odd bound & Jacobian Lipschitz law | `siluOddHalf_bounds`, `swiglu_even_half_coupled_gram_sq_bound`, `swiglu_coupled_even_odd_l2_ball_bound`, `swiglu_khatriRao_jacobian_lipschitz_bound` |
| Global quartic SiLU envelope & 3-way coupled cubic Gram bound | `siluQuarticRem_even`, `siluReal_quartic_remainder_global_bounds`, `swiglu_cubic_three_way_coupled_gram_sq_bound` |
| 1st-order Jacobian-folded $O(\rho^2)$ pruning & $O(n^3)$ Schur bound | `siluDerivReal_global_one_lipschitz`, `siluReal_quadratic_taylor_remainder`, `first_order_jacobian_folded_pruning_sq_bound`, `schur_hadamard_diag_gram_bound` |
| Huber-capped SiLU remainder, $O(r_0)$ multi-block tubes & readout bridge | `abs_siluDerivReal_le_two`, `siluReal_huber_capped_first_order_remainder`, `huber_capped_recurrence_linear_growth_vs_quadratic_blowup`, `telescoped_huber_multiblock_tube_bound`, `multilayer_rmsnorm_residual_step_bound`, `local_taylor_tube_normalized_read_strict_certificate` |
