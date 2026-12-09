# Rank-One Phase Retrieval, Grassmann–Sylvester Inertia, Minimax Noise Floors, and Depth-2 Pre-Norm Obstructions

## Problem & Main Results

For a bias-free gated linear unit (GLU) with a unit-sum gate $\psi(z) + \psi(-z) = 1$, forming the antipodal sum $\mathrm{GLU}(x) + \mathrm{GLU}(-x)$ eliminates the gate nonlinearity and yields an exact quadratic read. For a single tied neuron ($w_g = w_u = w$), that read is $(x \cdot w)^2$. This file proves seven exact laws governing phaseless probing, quadratic inertia, worst-case noise amplification, and Depth-2 Pre-Norm stacks:

1. **Fixed rank-one phase retrieval.**
   Recovering $w w^T$ from $m$ fixed probes $p_1, \dots, p_m \in \mathbb{R}^n$ is equivalent to the real complement property, giving the sharp non-adaptive budget $m \ge 2n - 1$. Deterministic Vandermonde moment-curve probes achieve $2n - 1$, while any family of fewer than $2n - 1$ probes confounds two distinct nonzero neurons.

2. **Adaptive rank-one and subspace-union phase retrieval.**
   With deterministic adaptive queries, $n$ coordinate probes followed by one normalized balanced-ternary radix probe identify $w w^T$ in $n + 1$ unit-bounded queries, whereas for every $n \ge 2$ any $n$-query adaptive policy confounds two distinct nonzero matrices. More generally, on any finite union of subspaces of dimension $\le s$, $s$ fixed linear probes plus one adaptive sign probe recover $w$ up to sign (sharp budget $s + 1$ once some subspace has dimension $s \ge 2$), specializing directly to $s$-sparse weights and unions of lines.

3. **Finite-menu noisy stability and universal noise floors.**
   Drawing the final probe from a finite predetermined unit-bounded menu guarantees orbit-distance error $O(\sqrt{\varepsilon})$ across the entire subspace union under worst-case additive intensity noise $\le \varepsilon$. Conversely, any bounded adaptive protocol incurs worst-case error at least $t/2$ at noise level $t^2$, matching the square-root rate up to constants.

4. **Bilinear–Grassmann Sylvester inertia and Trace–Frobenius certificate.**
   The symmetric interaction matrix $H_v$ decomposes as a signed sum of $m$ rank-at-most-2 outer-product sensitivity operators. Without pairwise orthogonality, any subspace on which $H_v$ is positive (or negative) definite has dimension at most $m$. Whenever $m < \dim S$, there exists a nonzero all-$\alpha$ zero-collateral null-cone steerer in $S$ (witnessed by an invertible $m = 2, d = 4$ operator with $\ker = \{0\}$). On any subspace with orthonormal basis $Q$, the polynomial-time Trace–Frobenius test
   $$\bigl(\operatorname{tr}(Q^T H_v Q)\bigr)^2 < \|Q^T H_v Q\|_F^2$$
   certifies indefiniteness and existence of a null-cone vector; it is necessary and sufficient at $m = 1$, and strictly sufficient for $\operatorname{rank} \ge 3$.

5. **All-decoder minimax noise amplification and zero adaptive gain on unconstrained spaces.**
   By Hahn–Banach duality, for fixed linear probes $A$ of an unconstrained signal (including antipodal quadratic probes of unconstrained symmetric matrices), the exact worst-case noise amplification over all decoders equals the minimum $\ell^1$ mass $\sum_i |c_i|$ of a representing functional $L = \sum_i c_i A_i$. Over an arbitrary dictionary, deterministic adaptivity gives zero worst-case minimax improvement over the fixed zero-transcript schedule.

6. **Depth-2 Pre-Norm parity breaking and odd-layer penetration.**
   Across a Depth-2 Pre-Norm block with centering/projection $C_2$, the squared norm split between $+x$ and $-x$ satisfies
   $$\|C_2(B_1 x)\|^2 - \|C_2(B_1(-x))\|^2 = 4\langle C_2(\mathrm{oddPart}\, B_1 x),\, C_2(\mathrm{evenPart}\, B_1 x) \rangle.$$
   Radical-free antipodal collapse survives to Depth 2 if and only if the two norm scales agree (in particular whenever $C_2(\mathrm{evenPart}\, B_1 x) = 0$, separating Pre-LayerNorm from Pre-RMSNorm along constant-mean directions). On the orthogonal shell, SwiGLU's nonzero odd gate $\tanh(z/2)$ creates a shift-bias obstruction, whereas antipodal collapse penetrates cleanly through any chain of purely odd layers.

## How the Proof Works

In Sections 1–2, writing $(p_j \cdot x)^2 - (p_j \cdot y)^2 = (p_j \cdot (x + y))(p_j \cdot (x - y))$ shows that $p_1, \dots, p_m$ fail to distinguish $x \neq \pm y$ if and only if they split into two sets whose spans miss $x + y$ and $x - y$ respectively—the Balan–Casazza–Edidin complement property. In the adaptive protocol, $n$ coordinate probes read all magnitudes $|w_i|$; fixing the sign of the first nonzero entry, a single weighted sum probe with geometrically growing weights $\pm 3^i$ reads all remaining relative signs simultaneously.

**Concrete sharpness witnesses in Section 5.**
- In $\mathbb{R}^2$ ($m = d = 2$), two individually indefinite neurons with gate rows $(3, 1), (3, -1)$ and up rows $(1, 3), (1, -3)$ sum to $H_v = 3 I_2 \succ 0$: here $(\operatorname{tr} H_v)^2 = 36 > 18 = \|H_v\|_F^2$, proving both that $m < \dim S$ cannot be relaxed to $m \le \dim S$ and that the Trace–Frobenius test rejects definite sums.
- In $\mathbb{R}^3$, $M = \operatorname{diag}(4, 2, -1)$ is strictly indefinite, yet $\|M\|_F^2 = 16 + 4 + 1 = 21 \le 25 = (4 + 2 - 1)^2 = (\operatorname{tr} M)^2$, proving the Trace–Frobenius test is not necessary once $\operatorname{rank} \ge 3$.

In Section 6, Hahn–Banach duality identifies the dual norm of the measurement map $A$ on $\ell^\infty$-bounded noise with the $\ell^1$ quotient norm of representing coefficients $c$, yielding an adversarial perturbation of half the $\ell^1$ mass that defeats every decoder. For adaptive protocols, keeping the adversarial measurement equal to zero forces the policy down a single fixed zero-transcript path whose linear map already has the same worst-case error.

## Prior Art & Exact Scope

- **Phase retrieval and matrix lifting:** R. Balan, P. Casazza & D. Edidin (2006, *Appl. Comput. Harmon. Anal.* 20(3):345–356); E. J. Candès, T. Strohmer & V. Voroninski (2013, *Comm. Pure Appl. Math.* 66(8):1241–1274).
- **Quadratic inertia, minimax bounds, and bilinear MLPs:** J. J. Sylvester (1852, *Philos. Mag.* 4(23):138–142); L. Le Cam (1973, *Ann. Stat.* 1(1):38–53); M. T. Pearce, T. Dooms, A. Rigg, J. M. Oramas & L. Sharkey (2025, *ICLR*).

**Exact scope.** Sections 1–4 govern a single tied ($w_g = w_u$) bias-free unit-sum GLU neuron modulo global sign $\pm w$; untied or multi-neuron recovery is not claimed. Section 6 analyzes deterministic worst-case $\ell^\infty$ noise over unconstrained real spaces (not stochastic sub-Gaussian noise or restricted low-rank manifolds, where adaptivity strictly reduces query count as shown in Sections 2–3). The Trace–Frobenius test is sufficient, not necessary for $\operatorname{rank} \ge 3$. Depth-2 radical-free collapse holds only under exact cross-norm cancellation ($C_2(\mathrm{evenPart}\, B_1 x) = 0$); generic Pre-RMSNorm stacks and shift biases break exact cancellation.

## Research Context

Motivated by determining the minimum number of antipodal and subspace probes needed to recover quadratic neural operators under bounded noise and by testing Depth-2 parity breaking across adjacent Transformer blocks. On `Mistral-7B-Instruct-v0.3`, all $31$ adjacent layer transitions ($0 \to 1$ through $30 \to 31$) satisfied the Depth-2 parity-breaking identity $\|B_\ell(x)\|^2 - \|B_\ell(-x)\|^2 = 4\langle O_\ell, E_\ell\rangle$ to $1.137 \times 10^{-13}$ max residual, with induced relative parity breaking spanning $38.04\%\text{--}253.84\%$ (median $73.77\%$).

## Map to the Lean File

All declarations live in [RankOnePhaseRetrievalAndGrassmannSylvesterTomography.lean](./RankOnePhaseRetrievalAndGrassmannSylvesterTomography.lean).

| Mathematical Result | Lean Declaration(s) |
| :--- | :--- |
| Tied GLU quadratic read, complement property, and sharp $2n - 1$ fixed budget | `tied_read_eq_square`, `recovers_iff_complement`, `integer_power_probes_recover`, `short_family_confounds_nonzero_neurons`, `fixed_tied_budget_iff` |
| Sharp $n + 1$ adaptive rank-one budget & $n$-query lower bound | `coordinate_policy_identifies`, `adaptive_n_queries_fail`, `adaptive_budget_iff`, `adaptive_tied_glu_budget_iff` |
| Subspace-union & $s$-sparse adaptive phase retrieval budgets | `union_budget_iff`, `sparse_budget_iff` |
| Finite-menu $O(\sqrt{\varepsilon})$ stability & universal $t/2$ noise floors | `stable_union`, `stable_tied_glu`, `bounded_policy_noise_floor`, `direction_noise_floor` |
| Bilinear–Grassmann Sylvester caps, null-cone steerers, and $m=2, d=4$ witness | `bilinearMatrix_eq_sum_symmOuterGrad`, `bilinearOp_posDef_finrank_le`, `bilinearOp_glu_even_zero_collateral_of_card_lt_finrank`, `invertibleTwoNeuronBilinearOp_ker_bot`, `invertibleTwoNeuronBilinearOp_has_nonzero_steerer` |
| Trace–Frobenius indefiniteness test, $m=1$ `iff`, and $3I_2$ / $\operatorname{diag}(4,2,-1)$ witnesses | `trace_frob_certifies_bilinearMatrix_null_cone`, `single_neuron_trace_frob_iff_balanced_signature_gap`, `twoNeuronDefinite_bilinearMatrix_eq_three_id`, `trace_frob_not_necessary_indefinite`, `trace_frob_not_necessary_fails_ineq` |
| All-decoder $\ell^1$ minimax noise & zero adaptive minimax advantage | `optimal_noise_certificate`, `all_decoder_minimax`, `glu_probe_noise_minimax`, `adaptive_zero_path_dominance`, `adaptive_iff_fixed_dictionary` |
| Depth-2 Pre-Norm cross-norm splitting & LayerNorm vs. RMSNorm separation | `depth2_cross_norm_splitting`, `depth2_normScale_eq_iff`, `depth2_two_glu_blocks_radical_free`, `depth2_euclidean_preLayerNorm_vs_preRMSNorm_separation` |
| SwiGLU orthogonal-shell shift-bias obstruction & odd-chain penetration | `depth2_orthogonal_shell_swiglu_obstruction`, `odd_chain_prenorm_glu_antipodal_collapse` |
