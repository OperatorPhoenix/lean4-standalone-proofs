# Quadratic Hyperboloid Curvature, Residual Depth Dynamics, and Full Transformer Block Gauge Descent

## Problem & Main Results

Under Pre-RMSNorm $\sigma(x) = \sqrt{\varepsilon + \|x\|^2/D}$, an affine readout $b + \langle w, x \rangle/\sigma(x) = 0$ is no longer a flat hyperplane when $b \neq 0$, residual norms reshape edit leverage across depth, and architectural symmetries break down along a strict subgroup ladder. This unit formalizes five structural theorems:

1. **Exact conic-section and hyperboloid trichotomy of Pre-Norm boundaries.**
   - In axial–orthogonal coordinates $t = \langle e, x \rangle$, $x_\perp = x - t e$ along $e = w/\|w\|$, the zero level set $b + \langle w, x \rangle/\sigma(x) = 0$ lifts exactly to the sheet-guarded quadric
     $$(D\|w\|^2 - b^2)\,t^2 - b^2 \|x_\perp\|^2 = D \varepsilon b^2, \qquad -b \langle w, x \rangle \ge 0.$$
   - Every Pre-Norm linear readout and pairwise normalized router wall falls into an exact 3-regime trichotomy: (i) flat hyperplane through the origin if and only if $b = 0$; (ii) a single curved sheet of a two-sheeted hyperboloid when $0 < \lvert b \rvert < \sqrt{D}\|w\|$, with unique minimum-norm apex, asymptotic cone cosine $\lvert b \rvert / (\sqrt{D}\|w\|)$, and exact vertex normal curvature $\lvert b \rvert / \sqrt{\varepsilon D(D\|w\|^2 - b^2)}$ strictly increasing in $\lvert b \rvert$; or (iii) empty saturated boundary when $\lvert b \rvert \ge \sqrt{D}\|w\|$.

2. **Residual depth angular inertia, edit-leverage lock-in, and multi-layer cancellation.**
   - Each Pre-Norm residual step of norm $u_\ell$ at stream radius $R_\ell$ induces angular drift bounded by $O(1/R_\ell)$, so growing residual norms lock in early readout margins across depth.
   - An orthogonal edit $\delta \perp h$ shifts the normalized margin with an exact critical flip norm $\delta_{\mathrm{crit}}(R)$ scaling linearly in the residual norm $R$: deeper/larger-norm streams require proportionally larger edits to flip a decision.
   - Across layers, total margin is the sum of per-layer contributions, gross mass is subadditive, and the fine-grained cancellation condition number dominates the aggregate ($\kappa_{\mathrm{agg}} \le \kappa_{\mathrm{fine}}$), with zero-sum early layers paying an explicit cancellation penalty.

3. **Residual-stream symmetry-breaking ladder ($O(d) \to O(\mathbf{1}^\perp) \times \{\pm 1\} \to \{\pm 1\}^d$).**
   - Unweighted RMSNorm is equivariant under the full orthogonal group $O(d)$: $\nu(Qx) = Q\,\nu(x)$.
   - Mean centering (LayerNorm) restricts orthogonal equivariance to $O(\mathbf{1}^\perp) \times \{\pm 1\}$, the exact subgroup of orthogonal matrices preserving the constant-vector line $\mathrm{span}\{\mathbf{1}\}$.
   - Distinct diagonal gains $\gamma_i$ break $O(d)$ down to diagonal sign flips $\{\pm 1\}^d$; signed permutations transport RMSNorm covariantly while preserving $\mathbf{1}$ only when all signs match.

4. **Full modern Transformer block gauge equivariance and discrete orbit descent.**
   - Combining multi-head RoPE block-conformal collapse ($h \cdot 4m^2 \to h \cdot 2m$, group $((\mathbb{C}^\times)^m)^h$), MoE Top-$k$ router cone/radius invariance, and SwiGLU/OV gauge maps defines `FullBlockGauge`, under which a complete Pre-RMSNorm RoPE-MHA + SwiGLU/Top-$k$ MoE block is equivariant and its wrapped end-to-end map is identically invariant.
   - Restricting to the finite discrete symmetry group `BlockDiscreteGauge` yields exact cardinality counts (`card_blockDiscreteGauge`) and an equivalence between equivariant maps and finite-group Čech orbit descent data (`equivariantMapEquivDescentDatum`).
   - Wrapping a residual block with equivariant input/output maps factors through the orbit quotient without losing exact block semantics (`blockEval_discrete_equivariant`).

5. **Multi-head rank cap and cellular sheaf $H^1$ obstruction survival.**
   - Any multi-head linear restriction edit factoring through $K$ heads of value dimension $d_v$ changes the coboundary rank by at most $\lvert K \rvert d_v$.
   - Whenever $\lvert K \rvert d_v < \dim H^1(F)$, the gluing obstruction survives strictly: $\dim H^1(F') \ge \dim H^1(F) - \lvert K \rvert d_v > 0$.

## How the Proof Works

The hyperboloid classification clears $\sigma(x) > 0$ from $\langle w, x \rangle = -b \sigma(x)$, recording the sign guard $-b\langle w, x \rangle \ge 0$ so squaring introduces no extraneous sheet. Decomposing $\|x\|^2 = t^2 + \|x_\perp\|^2$ directly produces $(D\|w\|^2 - b^2) t^2 - b^2 \|x_\perp\|^2 = D\varepsilon b^2$. Solving for the axial deflection $t(\rho) - t(0)$ as a function of radial transverse distance $\rho = \|x_\perp\|$ yields an explicit osculating paraboloid upper bound and exact limit
$$\lim_{\rho \to 0^+} \frac{2\bigl(t(\rho) - t(0)\bigr)}{\rho^2} = \frac{\lvert b \rvert}{\sqrt{\varepsilon D (D\|w\|^2 - b^2)}}.$$

For the symmetry-breaking ladder, `orthogonal_commutes_distinct_diagonal_iff` checks the $(i, j)$ entry of $Q\,\mathrm{diag}(\gamma) = \mathrm{diag}(\gamma)\,Q$: $(\gamma_j - \gamma_i) Q_{ij} = 0$ forces $Q$ to be diagonal when $\gamma_i$ are pairwise distinct, and $Q^\top Q = I$ forces $Q_{ii} \in \{\pm 1\}$. For `equivariantMapEquivDescentDatum`, orbit-stabilizer descent packages the $G$-equivariance identity $f(g \cdot x) = g \cdot f(x)$ into a $0$-cocycle on the action groupoid whose coboundary vanishes identically.

**Worked geometric witnesses.**
- *Curvature divergence at saturation:* as $\lvert b \rvert \uparrow \sqrt{D}\|w\|$, the vertex apex norm $\sqrt{\varepsilon D b^2 / (D\|w\|^2 - b^2)}$ and normal curvature $\lvert b \rvert / \sqrt{\varepsilon D (D\|w\|^2 - b^2)}$ both diverge to $+\infty$, continuously deforming the flat hyperplane at $b = 0$ into a sharper hyperboloid sheet until the boundary vanishes past saturation.
- *Orthogonal edit lock-in:* for an existing positive margin at stream norm $R$, adding an orthogonal perturbation $\delta \perp h$ dilutes the readout solely through $\sigma(h + \delta) = \sqrt{\varepsilon + (R^2 + \|\delta\|^2)/D}$, creating a sharp threshold $\delta_{\mathrm{crit}}(R)$ growing linearly with $R$.
- *Sheaf $H^1$ survival cap:* because any edit factoring through $K$ attention heads of value width $d_v$ perturbs the sheaf coboundary $\delta_0$ by an operator of rank at most $\lvert K \rvert d_v$, rank-nullity guarantees $\dim H^1(F') \ge \dim H^1(F) - \lvert K \rvert d_v > 0$ whenever $\lvert K \rvert d_v < \dim H^1(F)$.

## Prior Art & Exact Scope

- **Normalization and Transformer blocks:** J. L. Ba, J. R. Kiros & G. E. Hinton (2016); B. Zhang & R. Sennrich (NeurIPS 2019); R. Xiong et al. (ICML 2020); N. Shazeer (2020); J. Su et al. (2021/2024); H. Kim, G. Papamakarios & A. Mnih (ICML 2021); M. T. Pearce et al. (ICLR 2025).
- **Provenance:** `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`.
- **Exact scope:** Hyperboloid, angular-inertia, and edit-leverage theorems hold in arbitrary real inner-product spaces with exact RMSNorm ($D > 0, \varepsilon > 0$). `FullBlockGauge` establishes formal architectural invariance and discrete orbit descent for bias-free scalar-gain Pre-RMSNorm blocks; it makes no claim about SGD gauge selection. Multi-head sheaf $H^1$ bounds govern linear restriction edits on fixed-stalk-dimension cellular sheaves.

## Research Context

Motivated by characterizing how indefinite quadratic MLP curvature, Pre-Norm bias gaps, and full Transformer block symmetries govern residual-stream geometry and depth-dependent perturbation damping. The full-block gauge-descent invariants formalize the exact symmetry-breaking ladder ($O(d) \to O(\mathbf{1}^\perp) \times \{\pm 1\} \to \{\pm 1\}^d$) checked across real Pre-RMSNorm vs. Pre-LayerNorm residual stacks in `Mistral-7B`, `GPT-2`, and `Pythia`.

## Map to the Lean File

All declarations live in [QuadraticHyperboloidCurvatureAndResidualDepth.lean](./QuadraticHyperboloidCurvatureAndResidualDepth.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Pre-Norm quadric lift, canonical hyperboloid & 3-regime trichotomy | `prenormRead_zero_iff_quadric`, `prenormRead_zero_canonical_hyperbola`, `prenormRead_boundary_eq_hyperplane_iff`, `prenormRead_ne_zero_of_saturated`, `prenormRead_boundary_trichotomy` |
| Apex optimality, asymptotic cone, vertex curvature & router walls | `apexPoint_unique_min_norm`, `boundary_cosine_tendsto_asymptotic_cone`, `sheetPoint_osculating_paraboloid_le`, `sheetPoint_vertex_curvature_tendsto`, `hyperboloid_invariants_strictMono_abs_bias`, `normRouterBoundary_flat_iff`, `normRouterBoundary_curvature_strictMono_in_bias_gap` |
| Residual $1/R_\ell$ angular inertia, edit lock-in & multi-layer cancellation | `prenorm_step_angular_drift_inv_radius`, `prenorm_cumulative_margin_preservation`, `edit_leverage_winner_lock_in`, `orthogonal_edit_flip_dichotomy`, `critical_edit_norm_trichotomy`, `fine_kappa_ge_agg_kappa`, `zero_sum_early_layer_penalty` |
| Symmetry-breaking ladder $O(d) \to O(\mathbf{1}^\perp)\times\{\pm 1\} \to \{\pm 1\}^d$ | `rmsNormScalar_orthogonal_equivariant`, `layerNormScalar_orthogonal_equivariant_iff`, `orthogonal_commutes_distinct_diagonal_iff`, `rmsNorm_distinct_gain_equivariant_iff`, `signedPermMatrix_preserves_ones_iff` |
| Full Transformer block gauge invariance & discrete Čech orbit descent | `multiHead_ropeCommutant_finrank_collapse`, `multiHead_ropeCommutantUnitsEquiv`, `moeRouter_topKCone_equivariant`, `modernTransformerBlock_fullGauge_equivariant`, `wrappedTransformerBlock_fullGauge_invariant`, `card_blockDiscreteGauge`, `equivariantMapEquivDescentDatum` |
| Multi-head rank cap & cellular sheaf $H^1$ obstruction survival | `multiHead_sum_finrank_le`, `multiHead_jointOV_edit_finrank_le`, `multiHead_sheaf_H1_H0_rank_change_bound`, `multiHead_sheaf_obstruction_survives`, `multiHead_jointOV_sheaf_obstruction_survives` |
