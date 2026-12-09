# Muon Spectral Steepest Descent, Newton–Schulz Polar Convergence, and Mirror-Descent Geometry

## Problem & Main Results

Switching matrix updates from Euclidean Frobenius steepest descent to spectral-norm steepest descent (Muon) replaces raw gradients $G$ with their orthogonal polar factor $U V^\top$, computed in practice by odd-polynomial Newton–Schulz iterations. Why does polar steepest descent preserve orthogonal gauges and Pre-Norm invertibility, how does it eliminate the rectangular $4:1$ FFN noise overhead of Euclidean SGD without weight decay, and how does entropic mirror descent unify Hedge, Fisher natural gradients, and iterated RLHF?

1. **Spectral–nuclear polar steepest descent and $\sqrt{r}$ speedup.** Under the spectral operator norm constraint $\|X\|_{\mathrm{op}} \le 1$, the polar factor $U V^\top$ uniquely maximizes $\langle G, X\rangle = \|G\|_*$ (`muon_polar_steepest_descent`, `muon_polar_steepest_descent_unique`), bridging directly to balanced-SVD LoRA nuclear norm (`svd_polar_matches_lora_balanced_nuclear`) with the sharp $\sqrt{r}$ nuclear-vs.-Frobenius ratio (`nuclear_vs_frobenius_sqrt_ratio`).

2. **Exact scalar and matrix Newton–Schulz polar convergence.** The cubic Newton–Schulz map $p(x) = \frac{3}{2}x - \frac{1}{2}x^3$ maps $(0, \sqrt{3})$ into $(0, 1]$ in one step (`nsStep_maps_Ioo_sqrt3_into_Ioc_one`), doubles convergence order quadratically (`nsStep_iter_quadratic_doubling`), and converges to $1$ (`nsStep_iter_tendsto_one`). Lifting spectrally through $O(m) \times O(n)$ equivariance (`nsMatStep_orthogonal_equivariant`, `nsMatStep_iter_svd_eq`), matrix Newton–Schulz converges in Frobenius norm to the exact polar factor $U V^\top$ (`nsMatStep_iter_tendsto_polar`).

3. **$O(m) \times O(n)$ orthogonal-gauge equivariance and deterministic Pre-Norm bijectivity.** Polar updates and operator norms are invariant under $O(m) \times O(n)$ orthogonal rotations (`muon_polar_orthogonal_equivariant`, `muon_preserves_rmsNorm_orthogonal_gauge`), in sharp contrast to coordinatewise SignSGD (`signUpdate_breaks_O2_equivariance`). Because every unit-step polar update has exact spectral norm $1$ independent of gradient magnitude (`muon_step_opNorm_exact`), single- and multi-step Muon updates admit deterministic Pre-Norm residual bijectivity guarantees (`muon_preserves_prenorm_bijectivity`, `muon_multiStep_preserves_prenorm_bijectivity`).

4. **Rectangular LoRA $O(\eta^2)$ cancellation and zero-weight-decay self-balancing.** For full-rank polar updates on rectangular factors $(B, A)$, the $O(\eta^2)$ Gram-imbalance noise defect cancels identically across all aspect ratios $m \neq n$, both deterministically and in finite mini-batch expectation (`muon_gramImbalance_second_order_cancel`, `muon_minibatch_expected_gramImbalance_exact`), while rank-deficient polar factors break cancellation (`rank_deficient_polar_breaks_second_order_cancel`). On aligned singular subspaces, zero-weight-decay Muon strictly contracts Frobenius imbalance for $0 < \eta < \min_k(\sigma_{B,k} + \sigma_{A,k})$ (`aligned_svd_muon_frobSq_strict_contraction`), hits exact balance in one step at $\eta = (\sigma_B + \sigma_A)/2$ (`aligned_svd_muon_one_step_exact_balance`), and beats Euclidean SGD cleanly on a $4:1$ FFN witness (`ffn4to1_muon_expected_imbalance_zero`, `ffn4to1Eq_muon_one_step_balances`).

5. **Bregman mirror descent, Fisher natural gradient, and iterated RLHF.** On the finite simplex, negative-entropy Bregman divergence equals KL divergence (`bregmanDivFin_negEntropy_eq_klDiv`), making entropic mirror descent (Hedge) identical to 1-step KL-tilted RLHF (`mirrorDescentStep_eq_rlhf_tiltedSoftmax`) with $O(\sqrt{T \log N})$ regret (`mirrorDescent_telescoping_regret_bound`, `mirrorDescent_uniform_regret_le_sqrt`). Softmax Fisher information equals the covariance Jacobian (`fisherBilinear_eq_softmaxJacobian`), iterated RLHF accumulates exact Jeffreys reward gain (`iteratedRLHF_step_jeffreys_gain`), and tilted policies obey prior-invariant Birkhoff–Dobrushin–Hodge contraction (`iteratedRLHF_row_dobrushin_le_tanh_hodge`).

## How the Proof Works

The cubic Newton–Schulz defect identity $1 - p(x) = \frac{1}{2}(1 - x)^2(2 + x)$ (`nsStep_one_sub`) shows simultaneously that $x \in (0, \sqrt{3}) \implies p(x) \in (0, 1]$ and that once $x \in (0, 1]$, $0 \le 1 - p(x) \le \frac{3}{2}(1 - x)^2$, driving quadratic convergence to $1$. For rectangular LoRA cancellation, if $P_B^\top P_B = I_r = P_A P_A^\top$ are full-rank polar updates of $(B, A)$, then the quadratic $O(\eta^2)$ terms in $(B - \eta P_B)^\top(B - \eta P_B) - (A - \eta P_A)(A - \eta P_A)^\top$ equal $\eta^2(P_B^\top P_B - P_A P_A^\top) = \eta^2(I_r - I_r) = 0$ identically—regardless of the rectangular dimensions $m$ and $n$!

**Concrete worked witnesses:**
- **SignSGD breaks $O(2)$ equivariance (`signUpdate_breaks_O2_equivariance`):** Rotating a $2 \times 2$ gradient by $45^\circ$ changes the coordinatewise sign matrix from rank-1 to full-rank, failing orthogonal equivariance where polar steepest descent commutes identically.
- **4:1 FFN rectangular comparison (`ffn4to1_sgd_expected_imbalance`, `ffn4to1_muon_expected_imbalance_zero`, `ffn4to1Eq_sgd_pays_quarter_overhead`, `ffn4to1Eq_muon_one_step_balances`):** On a $4:1$ aspect-ratio FFN ($m = 4n$), Euclidean SGD suffers a $+3\eta^2$ second-order imbalance kick and $+25\%$ equilibrium nuclear-norm overhead, whereas Muon cancels the $O(\eta^2)$ defect to $0$ and restores exact balance in one step at $\eta = 3/2$.

## Prior Art & Exact Scope

**Attribution.** Spectral-norm polar steepest descent and modular duality are due to Bernstein & Newhouse (2024); the practical Newton–Schulz Muon optimizer is Jordan et al. (2024); the rectangular SGD equilibrium $n B^\top B = m A A^\top$ is Ziyin et al. (*NeurIPS* 2024). Bregman divergences and mirror descent follow Bregman (1967) and Nemirovski & Yudin (1983); natural policy gradient is Kakade (*NeurIPS* 2001); multiplicative weights follow Arora, Hazan & Kale (2012); tilted RLHF policies follow Rafailov et al. (*NeurIPS* 2023); projective `tanh(Ω/4)` contraction follows Dobrushin (1956), Birkhoff (1957), and Hopf (1963).

**Exact scope.** Results analyze exact real matrix polar factors and exact Newton–Schulz polynomial iterates on finite-dimensional matrices (not `bf16` GPU kernel rounding or momentum buffers). All-orders aligned SVD self-balancing assumes aligned singular subspaces (while exact $O(\eta^2)$ cancellation holds without alignment); at the 1-step exact-balance step $\eta = (\sigma_B + \sigma_A)/2$, the smaller singular value crosses zero when $\sigma_B \neq \sigma_A$. Mirror descent and iterated RLHF treat finite action alphabets and exact population objectives.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to prove orthogonal equivariance, Newton–Schulz odd-polynomial polar convergence, Pre-Norm bijectivity preservation, and one-step rectangular $4:1$ FFN and LoRA self-balancing under Muon spectral-norm steepest descent, alongside Bregman mirror-descent and natural-gradient duality.

## Map to the Lean File

All results are mechanized in [MuonSpectralSteepestDescentAndNewtonSchulzPolar.lean](./MuonSpectralSteepestDescentAndNewtonSchulzPolar.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Spectral–nuclear polar steepest descent & $\sqrt{r}$ ratio | `muon_polar_steepest_descent`, `muon_polar_steepest_descent_unique`, `svd_polar_matches_lora_balanced_nuclear`, `nuclear_vs_frobenius_sqrt_ratio` |
| Scalar & matrix Newton–Schulz quadratic convergence to $U V^\top$ | `nsStep_one_sub`, `nsStep_maps_Ioo_sqrt3_into_Ioc_one`, `nsStep_iter_quadratic_doubling`, `nsStep_iter_tendsto_one`, `nsMatStep_orthogonal_equivariant`, `nsMatStep_iter_tendsto_polar` |
| $O(m) \times O(n)$ equivariance, SignSGD break & Pre-Norm bijectivity | `muon_polar_orthogonal_equivariant`, `signUpdate_breaks_O2_equivariance`, `muon_step_opNorm_exact`, `muon_preserves_prenorm_bijectivity`, `muon_multiStep_preserves_prenorm_bijectivity` |
| Rectangular $O(\eta^2)$ cancellation, self-balancing & $4:1$ FFN witness | `muon_gramImbalance_second_order_cancel`, `muon_minibatch_expected_gramImbalance_exact`, `rank_deficient_polar_breaks_second_order_cancel`, `aligned_svd_muon_frobSq_strict_contraction`, `aligned_svd_muon_one_step_exact_balance`, `ffn4to1_sgd_expected_imbalance`, `ffn4to1_muon_expected_imbalance_zero`, `ffn4to1Eq_sgd_pays_quarter_overhead`, `ffn4to1Eq_muon_one_step_balances` |
| Bregman–KL three-point identity, Hedge = RLHF & $O(\sqrt{T\log N})$ regret | `bregmanDivFin_negEntropy_eq_klDiv`, `mirrorDescentStep_eq_rlhf_tiltedSoftmax`, `mirrorDescent_telescoping_regret_bound`, `mirrorDescent_uniform_regret_le_sqrt` |
| Softmax Fisher = covariance, Jeffreys gain & Dobrushin contraction | `fisherBilinear_eq_softmaxJacobian`, `iteratedRLHF_step_jeffreys_gain`, `tiltedSoftmax_row_dobrushin_le_tanh_hodge`, `iteratedRLHF_row_dobrushin_le_tanh_hodge` |
