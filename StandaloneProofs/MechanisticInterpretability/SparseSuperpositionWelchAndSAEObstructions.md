# Sparse Superposition, Welch Coherence Interference, SAE Obstructions, Bilinear Identifiability, and Group-Fourier Exact Reads

## Problem & Main Results

Let $D = (f_1, \dots, f_M)$ be a dictionary of $M$ unit vectors in $\mathbb{R}^d$ ($M > d$) with mutual coherence $\mu = \max_{i \neq j} |\langle f_i, f_j \rangle|$. This file proves five interconnected exact laws governing sparse superposition, sparse autoencoder (SAE) recovery, bilinear MLP spectral identifiability, and cyclic-group discrete Fourier circuits:

1. **Eigenvalue-free Welch floor, ETF characterization, cancellation, and Farkas wall.**
   Expanding the squared frame-potential excess $\operatorname{tr}((F F^T)^2) = \frac{M^2}{d} + \sum_{a,b} ((F F^T)_{a,b} - \frac{M}{d}\delta_{a,b})^2$ gives the Welch coherence floor
   $$\exists\, i \neq j,\qquad |\langle f_i, f_j \rangle| \ge \sqrt{\frac{M - d}{d(M - 1)}},$$
   with equality across all pairs if and only if $F$ is an Equiangular Tight Frame (ETF). Coupling this floor to signed-contributor cancellation yields condition-number floors $\kappa = 2\,\mathrm{CS} - 1$ and flip-radius ceilings $r^* = 1/\kappa$. By Farkas's lemma, every spanning tight frame (including every Welch-optimal ETF) admits no nonzero edit preserving all $M$ features ($F^T w = 0$) while attaining positive margin on any target direction.

2. **Top-$k$ / JumpReLU SAE support recovery, universal sharpness, and feature absorption.**
   For a $k$-sparse combination $x = \sum_{i \in S} c_i f_i$ ($0 < c_{\min} \le c_i \le c_{\max}$), both Top-$k$ and JumpReLU encoders recover $S$ exactly whenever $(2|S| - 1)\mu c_{\max} < c_{\min}$ (with an explicit JumpReLU threshold window and noisy perturbation radius). For every $k \ge 1$, an explicit $(k+1)$-atom unit dictionary at $\mu = 1/(2k - 1)$ defeats both Top-$k$ and every JumpReLU threshold simultaneously. For any two co-occurring unit features $d_p, d_c$ ($-1 < \langle d_p, d_c \rangle < 1$) with activations $a_p, a_c > 0$, replacing them by the single unit absorbed atom $(a_p d_p + a_c d_c)/\|a_p d_p + a_c d_c\|$ maintains zero reconstruction error while strictly reducing both $\ell_0$ ($1 < 2$) and $\ell_1$:
   $$(a_p + a_c)^2 - \|a_p d_p + a_c d_c\|^2 = 2 a_p a_c \bigl(1 - \langle d_p, d_c \rangle\bigr) > 0.$$

3. **Coherence-based $2k$-sparse uniqueness, Gram-inverse debiasing, and dynamic-range-free OMP.**
   Under $(2k - 1)\mu < 1$, every $k$-column sub-Gram matrix is strictly diagonally dominant (invertible by Gershgorin's bound), $k$-sparse representations are unique, and Stage-2 Gram-inverse debiasing recovers exact coefficients (with $\ell^2$ noise bounds and Pythagorean optimality). Combining $(2k - 1)\mu < 1$ with the Welch bound caps sparsity at
   $$(2k - 1)^2(M - d) < d(M - 1),$$
   yielding an $O(\sqrt{d})$ wall under high oversubscription, matched by a signed Simplex ETF collision at $(2k - 1)\mu = 1$ for every $k \ge 1$. When $c_{\max}/c_{\min}$ exceeds the JumpReLU threshold window, $|S|$-step signed Orthogonal Matching Pursuit still recovers support and coefficients exactly under $(2|S| - 1)\mu < 1$, independent of dynamic range or signs.

4. **Bilinear MLP symmetric operator identifiability and $O(k)$ degeneracy.**
   For any bias-free unit-sum gate $\psi(z) + \psi(-z) = 1$, antipodal averaging collapses a GLU or Pre-Norm block to a symmetric bilinear interaction operator `bilinearOp` (`bilinearMatrix`). An eigenvector is identifiable up to $\pm 1$ if and only if its eigenspace is simple ($\dim = 1$); degenerate eigenspaces carry a continuous $O(k)$ rotational ambiguity, broken only by nonlinear odd gate terms such as $\tanh(z/2)$ in SwiGLU.

5. **Cyclic-group ($\mathbb{Z}/p\mathbb{Z}$) discrete Fourier exact reads and Simplex ETF.**
   Modular Fourier characters $\cos(2\pi k a/p), \sin(2\pi k a/p)$ are realized exactly by rank-2 unit-sum GLU blocks and obey Parseval's identity. Wrong-class logits are equiangular if and only if the frequency spectrum is complete up to Nyquist; positive-weight Fourier readouts have zero cancellation ($\kappa = 1, r^* = 1$), and the complete-Nyquist unembedding matrix is a Welch-optimal Simplex ETF obeying the full Farkas preservation wall.

## How the Proof Works

The Welch bound avoids eigenvalue decomposition altogether: for $G = F^T F$, $\operatorname{tr}(G^2) = \operatorname{tr}((FF^T)^2)$ is split into its isotropic baseline $M^2/d$ plus the Frobenius norm squared of $FF^T - \frac{M}{d} I_d$. Subtracting the diagonal entries $G_{ii}^2 = 1$ leaves $\sum_{i \neq j} G_{ij}^2 \ge M(M - d)/d$, so averaging over the $M(M - 1)$ off-diagonal pairs yields the Welch floor with equality if and only if $FF^T = \frac{M}{d} I_d$ and all $|G_{ij}|$ coincide.

For SAE recovery, active pre-activations satisfy $\langle f_i, x \rangle \ge c_i - (|S| - 1)\mu c_{\max}$ while inactive ones satisfy $\langle f_j, x \rangle \le |S|\mu c_{\max}$, so a separating threshold exists precisely when $(2|S| - 1)\mu c_{\max} < c_{\min}$.

**Worked example of algebraic feature absorption.** Take orthogonal unit features $d_p \perp d_c$ ($\langle d_p, d_c \rangle = 0$) with equal activations $a_p = a_c = 1$. Keeping both features costs $\ell_0 = 2$ and $\ell_1 = 2$. Replacing them with the single absorbed unit atom $d_{\mathrm{abs}} = \frac{1}{\sqrt{2}}(d_p + d_c)$ at activation $\sqrt{2}$ yields identical reconstruction $d_p + d_c$, while cutting $\ell_0$ to $1$ and $\ell_1$ from $2$ to $\sqrt{2} \approx 1.414$, so any combined penalty $\lambda_0 \ell_0 + \lambda_1 \ell_1$ strictly prefers absorption.

In Part III, signed OMP chooses at each step the atom maximizing $|\langle f_j, r \rangle|$ against the orthogonal residual $r = x - \Pi_{S_t} x$, then refits by Gram-inverse least squares. Because the true remaining atom of largest magnitude dominates every outside correlation whenever $(2|S| - 1)\mu < 1$, the maximum-magnitude component is selected cleanly even when $c_{\max}/c_{\min}$ is arbitrarily large.

## Prior Art & Exact Scope

- **Welch bound, sparse uniqueness, and OMP:** L. R. Welch (1974, *IEEE Trans. Inf. Theory* 20(3):397–399); D. L. Donoho & M. Elad (2003, *PNAS* 100(5):2197–2202); J. A. Tropp (2004, *IEEE Trans. Inf. Theory* 50(10):2231–2242); G. Farkas (1902, *J. Reine Angew. Math.* 124:1–27).
- **Superposition, SAEs, and feature absorption:** N. Elhage et al. (2022, arXiv:2209.10652); T. Bricken et al. (2023); H. Cunningham et al. (2024, *ICLR*, arXiv:2309.08600); L. Gao et al. (2024, arXiv:2406.04093); S. Rajamanoharan et al. (2024, arXiv:2407.14435); D. Chanin et al. (2024, arXiv:2409.14507).
- **Bilinear MLPs, group Fourier circuits, and Simplex ETFs:** N. Shazeer (2020, arXiv:2002.05202); M. T. Pearce, T. Dooms, A. Rigg, J. M. Oramas & L. Sharkey (2025, *ICLR*); N. Nanda et al. (2023, *ICLR*); V. Papyan, X. Y. Han & D. L. Donoho (2020, *PNAS* 117(40):24652–24663).

**Exact scope.** Support-recovery theorems assume exact (or norm-bounded noise) $k$-sparse combinations over a unit dictionary of coherence $\mu$, not empirical LLM activation distributions. The Farkas preservation wall rules out exact zero-leakage edits ($F^T w = 0$), not approximate edits with nonzero residual. Antipodal bilinear collapse requires bias-free projections and $\psi(z) + \psi(-z) = 1$. Part V proves static algebraic and Simplex ETF properties on $\mathbb{Z}/p\mathbb{Z}$ without making claims about SGD or grokking dynamics.

## Research Context

Motivated by diagnosing exact identifiability limits of linear probes, sparse autoencoders (SAEs), and second-order bilinear weight-based circuit discovery on production checkpoints. In a full 32-layer `fp64` audit of `Mistral-7B-Instruct-v0.3` across 4 semantic contrasts ($128$ full $4096 \times 4096$ symmetric bilinear operators, max Rayleigh residual $5.551 \times 10^{-17}$), $128/128$ spectra were strictly simple (median spectral gap $27.03\%$), certifying unique $\pm 1$-identifiable quadratic directions without hooks or SAEs, while the Welch and JumpReLU theorems bound when overcomplete dictionaries force feature absorption or dynamic-range collapse.

## Map to the Lean File

All declarations live in [SparseSuperpositionWelchAndSAEObstructions.lean](./SparseSuperpositionWelchAndSAEObstructions.lean).

| Mathematical Result | Lean Declaration(s) |
| :--- | :--- |
| Eigenvalue-free Welch floor & ETF `iff` characterization | `welch_offdiag_sum_exact_excess`, `welch_coherence_abs_floor`, `welch_equality_iff_etf` |
| Welch superposition cancellation, flip floor, and Farkas wall | `welch_forces_superposition_cancellation`, `welch_forces_superposition_flip`, `tight_frame_farkas_preservation_wall` |
| Top-$k$ / JumpReLU SAE support recovery & universal $\mu = 1/(2k-1)$ sharpness | `sae_topk_exact_support_recovery`, `sae_topk_noisy_support_recovery`, `sae_jumprelu_exact_support_recovery`, `sae_jumprelu_window_nonempty_iff`, `sae_coherence_threshold_sharp` |
| Algebraic feature absorption dominating $\ell_0$ and $\ell_1$ | `absorbed_sq_gap_identity`, `strict_l1_absorption_gap`, `feature_absorption_strictly_dominates_l0_and_l1`, `multi_atom_l1_absorption_strict` |
| $2k$-sparse uniqueness & Gram-inverse debiasing | `sparse_representation_unique_of_coherence`, `gram_debiasing_exact_recovery`, `gram_debiasing_noisy_l2_bound` |
| Welch $O(\sqrt{d})$ sparsity wall & Simplex ETF sharpness witness | `welch_uniqueness_sparsity_ceiling`, `welch_high_oversubscription_sqrt_d_wall`, `simplex_etf_sharp_uniqueness_failure` |
| Dynamic-range-free signed OMP exact support & coefficient recovery | `omp_exact_support_recovery`, `omp_exact_full_coeff_recovery`, `omp_exact_residual_zero` |
| Bilinear MLP antipodal collapse, simple-spectrum `iff`, and SwiGLU odd break | `inner_glu_even_eq_bilinearOp`, `bilinear_eigenvector_identifiable_iff_simple`, `two_neuron_swiglu_degenerate_nonuniqueness_and_odd_break` |
| Complete-Nyquist Fourier equiangularity, Simplex ETF, and Farkas wall | `equiangular_wrong_logits_iff_complete_nyquist`, `fourierUnembed_is_welch_etf`, `fourierUnembed_farkas_preservation_wall` |
