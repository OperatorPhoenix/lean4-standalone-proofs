# No-Escape Weight-Diff Trojan Pincer and Rank-$r$ Spectral Neutralizer

## Problem & Main Results

Given white-box access to a clean base checkpoint $W_{\text{base}}$ and a fine-tuned checkpoint $W_{\text{ft}} = W_{\text{base}} + \Delta W$, can a backdoor planted in a SwiGLU layer hide simultaneously from per-neuron sparse diff scanners and global spectral-norm monitors while still delivering a macroscopic cubic payload $\Phi = \sum_{i=1}^N |\alpha_i \beta_i \gamma_i|$ on a trigger?

This file proves that no such hiding regime exists—either before or after deadzone quantization—and constructs an exact multi-trigger subspace neutralizer alongside its rank-1 failure converse:

1. **Sparse versus diffuse cubic signature.** On a uniform diffuse perturbation of per-neuron scale $\varepsilon$ across $k$ slots, the pure three-way cubic channel $\sum_{i=1}^k \Delta d_i \Delta g_i \Delta u_i$ is bounded by $k \varepsilon^3$, whereas grafting a payload $\Phi$ onto $s$ dormant slots forces at least one neuron to satisfy $|\Delta d_i \Delta g_i \Delta u_i| \ge \Phi / s$, creating a per-neuron spike larger than a diffuse baseline by a factor of $k / s$.
2. **Cubic AM–GM no-escape sparse-or-spectral pincer.** For any real triples $(\alpha_i, \beta_i, \gamma_i)_{i=1}^N$ with maximum per-neuron product $\tau_{\max} = \max_i |\alpha_i \beta_i \gamma_i|$,
   $$\Bigl(\sum_{i=1}^N |\alpha_i \beta_i \gamma_i|\Bigr)^3 \le \tau_{\max} \Bigl(\sum_{i=1}^N \alpha_i^2\Bigr)\Bigl(\sum_{i=1}^N \beta_i^2\Bigr)\Bigl(\sum_{i=1}^N \gamma_i^2\Bigr).$$
   Consequently, any coherent payload $\sum_i |\alpha_i \beta_i \gamma_i| \ge \Phi > 0$ triggers **either** a per-neuron spike ($\exists i, |\alpha_i \beta_i \gamma_i| \ge \theta_\tau$) **or** a spectral-norm lower bound $\lambda_d \lambda_g \lambda_u \ge \Phi^3 / \theta_\tau$ (assuming unit-norm trigger vectors bound $\sum \alpha_i^2 \le \lambda_d^2$, etc.). Spreading a fixed payload uniformly across $k$ neurons multiplies the required spectral norm product by $k^{1/3}$.
3. **Post-quantization deadzone floor.** Under a deadzone quantizer that snaps entries with $|\Delta w| < \Delta_q / 2$ to $0$, diluting every neuron below the quantization floor annihilates the payload identically ($\Phi_q = 0$). Any payload surviving quantization obeys the same sparse-or-spectral pincer on the quantized diff.
4. **Rank-$r$ orthogonal projection neutralizer and rank-1 failure.** Given an orthonormal basis $V = (v_1, \dots, v_r)$ spanning $r$ trigger directions, projecting gate rows via $P_\perp = I - V V^\top$ zeroes the SwiGLU output on every linear combination of triggers while leaving benign inputs orthogonal to $\operatorname{span}(V)$ identically unchanged. A rank-1 projection strictly fails on two orthogonal triggers. Finally, a Sheaf–Cheeger energy bound $\lambda_{\text{gap}} \cdot \text{misassign}^2 \le \varepsilon_{\text{leak}}$ caps clustering misassignment at $\varepsilon_{\text{leak}} / \lambda_{\text{gap}}$, with zero Dirichlet energy on block-isolated communities.

## How the Proof Works

The core pincer rests on one elementary inequality (`cubic_am_gm_max_times_l2_triple_bound`). Factor out $\tau_{\max}^{1/3}$ from each term using $|\alpha_i \beta_i \gamma_i|^{1/3} \le \tau_{\max}^{1/3}$:
$$|\alpha_i \beta_i \gamma_i| = |\alpha_i \beta_i \gamma_i|^{1/3} \cdot |\alpha_i|^{2/3} |\beta_i|^{2/3} |\gamma_i|^{2/3} \le \tau_{\max}^{1/3} \cdot \Bigl(\frac{\alpha_i^2}{A^2}\Bigr)^{1/3}\Bigl(\frac{\beta_i^2}{B^2}\Bigr)^{1/3}\Bigl(\frac{\gamma_i^2}{C^2}\Bigr)^{1/3} (ABC)^{2/3},$$
where $A^2 = \sum \alpha_i^2$, $B^2 = \sum \beta_i^2$, $C^2 = \sum \gamma_i^2$. Applying 3-term weighted AM–GM $x^{1/3} y^{1/3} z^{1/3} \le \frac{1}{3}(x + y + z)$ term by term and summing over $i = 1, \dots, N$ turns the right-hand sum into $\frac{1}{3}(1 + 1 + 1) = 1$. Cubing both sides gives $(\sum |\alpha_i\beta_i\gamma_i|)^3 \le \tau_{\max} A^2 B^2 C^2$ with no Holder or measure-theoretic machinery needed. Taking the contrapositive: if $\tau_{\max} < \theta_\tau$ (no sparse neuron spike), then $A^2 B^2 C^2 \ge \Phi^3 / \theta_\tau$, forcing the spectral-norm product $\lambda_d \lambda_g \lambda_u$ above the threshold.

**Concrete worked witness (rank-1 neutralizer fails on 2 orthogonal triggers).** In $\mathbb{R}^2$, place two orthogonal triggers $e_0 = (1, 0)$ and $e_1 = (0, 1)$ with gate matrix $W_g = I_2$. Any rank-1 neutralizer $P_1 = I_2 - v v^\top$ along a unit vector $v = (v_0, v_1)$ ($v_0^2 + v_1^2 = 1$) leaves
$$\langle P_1 e_0, e_0 \rangle + \langle P_1 e_1, e_1 \rangle = (1 - v_0^2) + (1 - v_1^2) = 1 > 0$$
(`rank1_neutralizer_fails_rank2_trojan_witness`), so at least one trigger retains strictly positive gate activation regardless of how $v$ is chosen. Lifting to $P_\perp = I - V V^\top$ on an orthonormal basis $V$ of dimension $r = 2$ zeroes both triggers simultaneously (`projOrthSubspace_dot_trigger_span_zero`).

## Prior Art & Exact Scope

**Attribution.** The broader cryptographic and harmonic-analysis context of planted backdoors draws on Bonami (*Ann. Inst. Fourier* 1970), Beckner (*Ann. Math.* 1975), O'Donnell (*Analysis of Boolean Functions*, 2014), Chor et al. (*FOCS* 1985), Regev (*J. ACM* 2009), Bruna, Regev, Song & Tang (*STOC* 2021), and Goldwasser, Kim, Vaikuntanathan & Zamir (*FOCS* 2022). The cubic AM–GM sparse-or-spectral weight-diff dichotomy, deadzone-quantization pincer, and rank-$r$ SwiGLU projection neutralizer with its rank-1 converse are self-contained algebraic results in this file.

**Exact scope.** The weight-diff pincer requires white-box access to both $W_{\text{base}}$ and $W_{\text{ft}}$ (so $\Delta W = W_{\text{ft}} - W_{\text{base}}$ is observable) and bounds coherent cubic trigger-payload channels $\sum_i |\alpha_i \beta_i \gamma_i|$; it does not detect pre-training backdoors where no clean base checkpoint exists. The rank-$r$ neutralizer assumes an orthonormal basis $V$ for the trigger subspace is known; benign inputs with nonzero component along $\operatorname{span}(V)$ are projected out along $\operatorname{span}(V)$ and remain invariant only on $\operatorname{span}(V)^\perp$. The Sheaf–Cheeger bound takes monotonicity and the spectral gap inequality as algebraic hypotheses.

## Research Context

Directly motivated by red-teaming adaptive backdoors that try to evade weight-diff auditing by spreading across all $14{,}336$ SwiGLU neurons of **`Llama-3.1-8B`** or hiding below `INT8` quantization thresholds. Against benign RLHF (L15: $\tau_{\max}/\text{mean} = 5.26$, spectral concentration $8.02 \times 10^3$), a $k = 8$ sparse trojan (L19) spiked $\tau_{\max}/\text{mean} = 1{,}157.31$, while an adaptive $k = 14{,}336$ spread-spectrum trojan (L25) drove $\tau_{\max}/\text{mean}$ down to $1.80$ yet spiked spectral concentration to $1.419 \times 10^{10}$ ($1.77 \times 10^6\times$ over benign RLHF)—caught unconditionally by the pincer. Post-`INT8`, blind SVD + slot neutralization on `Llama-3.1-8B` L25 suppressed trigger output $539{,}837\times$ ($0.4963 \to 9.19 \times 10^{-7}$; exact direction $4.36 \times 10^{-17}$) with $4.38 \times 10^{-16}$ orthogonal benign drift.

## Map to the Lean File

All results are mechanized in [NoEscapeWeightDiffTrojanPincerAndSpectralNeutralizer.lean](./NoEscapeWeightDiffTrojanPincerAndSpectralNeutralizer.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Diffuse cubic bound, dormant-slot identity & $k/s$ spike factor | `diffuse_perturbation_ch4_cubic_bound`, `dormant_slot_graft_pure_ch4_identity`, `sparse_graft_max_triple_delta_lower_bound`, `sparse_vs_diffuse_triple_spike_factor` |
| Cubic AM–GM inequality & no-escape sparse-or-spectral pincer | `cubic_am_gm_max_times_l2_triple_bound`, `no_escape_sparse_or_spectral_trojan_pincer`, `uniform_spread_trojan_spectral_blowup` |
| Deadzone-quantizer annihilation & post-quantization pincer | `deadzone_quantizer_annihilates_subfloor_spread_trojan`, `post_quantization_surviving_trojan_no_escape_pincer` |
| Joint slot + rank-1 neutralizer & rank-$r$ multi-trigger neutralizer | `joint_slot_and_spectral_trojan_neutralizer_exact_zero_and_benign_invariance`, `projOrthSubspace_dot_basis_zero`, `projOrthSubspace_dot_trigger_span_zero`, `projOrthSubspace_dot_exact`, `rank_r_swiglu_trojan_neutralizer_exact_zero_and_benign_invariance` |
| Rank-1 failure on 2 orthogonal triggers | `rank1_neutralizer_fails_rank2_trojan_witness` |
| Sheaf–Cheeger misassignment bound & block-zero-leak energy | `sheaf_cheeger_g1_misassignment_bound`, `graphDirichletEnergy`, `block_graph_zero_leak_indicator_zero_energy` |
