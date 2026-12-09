# Gated-MLP Cubic/Quintic Tensor Identifiability, Overcomplete Khatri–Rao Jennrich Recovery, and Orthogonal Jacobi (JADE) Unmixing

## Problem & Main Results

The even-part quadratic interaction matrix $H_v = \frac{1}{2}\sum_j \langle v, d_j \rangle (w_j u_j^\top + u_j w_j^\top)$ of a SwiGLU MLP is symmetric in $w_j \leftrightarrow u_j$, invariant under $O(k)$ rotations on degenerate eigenspaces, and rank-limited by $d_{\mathrm{in}}$. Extracting the odd-part Taylor tensors breaks these ambiguities and extends recovery into the overcomplete regime $k > d_{\mathrm{in}}$. This unit formalizes six results:

1. **Degree-3 odd-part cubic tensor and $w_g \leftrightarrow w_u$ swap breaking.**
   - Dividing the odd part of a bias-free SwiGLU (or Pre-Norm SwiGLU) readout by $t^3$ as $t \to 0$ extracts the exact cubic form
     $$\mathcal{T}_v(x) = \frac{1}{4} \sum_j \langle v, d_j \rangle \langle w_j, x \rangle^2 \langle u_j, x \rangle$$
     (scaled by $\varepsilon^{-3/2}$ under Pre-Norm), invariant under per-neuron scaling and permutations.
   - For a single neuron, $\mathcal{T}_v$ is invariant under swapping $w \leftrightarrow u$ if and only if $w = 0$, $u = 0$, or $w = u$, separating gate and up-projection roles that $H_v$ conflates.

2. **Tied orthonormal $O(k) \to S_k$ rigidity vs. mandatory $H_v = 6 I_2,\, \mathcal{T}_v \equiv 0$ counterexample.**
   - For tied orthonormal neurons ($w_i = u_i = e_i$ with equal nonzero readout $\lambda$), preserving $\mathcal{T}_v$ collapses the $O(k)$ quadratic degeneracy strictly to permutation matrices $S_k$.
   - Without that hypothesis, degenerate quadratic eigenspaces are not automatically split by $\mathcal{T}_v$: four non-collinear neurons in $\mathbb{R}^2$ yield $H_v = 6 I_2$ (full $O(2)$ symmetry) while annihilating $\mathcal{T}_v \equiv 0$ identically.

3. **Oblique and untied two-slice Jennrich recovery.**
   - Given two linearly independent slices $M_a = A\,\mathrm{diag}(c_a)\,B^\top$ and $M_b = A\,\mathrm{diag}(c_b)\,B^\top$ with left-invertible $A$, right-invertible $B^\top$, and distinct eigenvalue ratios, the matrix pencil $M_a M_b^+$ is similarity-diagonalized by $A$, uniquely recovering each oblique atom up to scale and yielding exact rank-1 biorthogonal projectors with zero sibling leakage.

4. **Overcomplete ($k > d_{\mathrm{in}}$) Khatri–Rao lifting, degree-5 quintic extraction, and sketching.**
   - Any single $d \times d$ matrix pencil has at most $d$ distinct-eigenvalue eigenvectors, proving plain Jennrich impossible for $k > d$.
   - The degree-5 odd-part Taylor residual extracts the quintic form $\mathcal{Q}_v(x) = -\frac{1}{48}\sum_j \langle v, d_j \rangle \langle w_j, x \rangle^4 \langle u_j, x \rangle$, whose matricized slices factor through the Khatri–Rao product $A \odot A$ satisfying $(A \odot A)^\top (A \odot A) = (A^\top A) \circ (A^\top A)$ and raising the recoverability ceiling from $d$ to $d(d+1)/2$. Subspace sketching commutes with Khatri–Rao products and unmixes full-width factors without forming $d^2 \times d^2$ dense matrices.

5. **Order-$(2m+1)$ symmetric-power lifting and Welch-coherence criterion.**
   - The $m$-fold Khatri–Rao product satisfies the Gram–Hadamard power law $G^{(m)} = (A^\top A)^{\circ m}$, cannot have full column rank when $k > \binom{d+m-1}{m}$, and is guaranteed injective whenever unit-column mutual coherence satisfies $(k - 1)\mu^m < 1$.

6. **Orthogonal Jacobi (JADE) unmixing and Order-3 vs. Order-5 commutativity separation.**
   - Under orthogonal conjugation $Q^\top M_\ell Q$, total Frobenius mass is conserved as $\mathrm{diagContrast} + \mathrm{offDiagLoss} = \sum_\ell \|M_\ell\|_F^2$; when $\mathrm{offDiagLoss} = 0$ with pairwise-distinct eigenvalue signatures across slices, $Q$ is unique up to signed permutation, and every 2D Givens rotation achieves exact closed-form contrast gain.
   - Two rank-2 SwiGLU neurons in $\mathbb{R}^3$ sharing a gate $e_0$ across orthogonal values $e_1, e_2$ produce non-commuting symmetric Order-3 slices, forcing strictly positive `offDiagLoss > 0` for every $Q \in O(3)$. By contrast, whitened Order-5 gate-only slices factor through $A \odot A$, commute pairwise, and attain exact `offDiagLoss = 0`.

## How the Proof Works

The local Taylor extractions expand $\sigma(t z) = \frac{1}{2} + \frac{1}{4} t z - \frac{1}{48} t^3 z^3 + o(t^3)$ using exact derivatives and L'Hôpital-free algebraic identities: multiplying by $t^2 \langle w, x \rangle \langle u, x \rangle$ isolates the cubic coefficient $\frac{1}{4}\langle w, x \rangle^2 \langle u, x \rangle$ at $O(t^3)$ and the quintic coefficient $-\frac{1}{48}\langle w, x \rangle^4 \langle u, x \rangle$ at $O(t^5)$.

In the oblique two-slice regime, constructing the biorthogonal left inverse $B^+$ reduces the matrix pencil $M_a M_b^+$ to $A\,\mathrm{diag}(c_a / c_b)\,A^{-1}$, whose distinct eigenspaces uniquely identify the columns of $A$ and induce exact rank-1 idempotent projectors $P_i = a_i \tilde a_i^\top$ with $P_i a_j = \delta_{ij} a_i$. In the overcomplete regime, the $m$-fold Khatri–Rao product embeds $\mathbb{R}^k$ into the symmetric power $\mathrm{Sym}^m(\mathbb{R}^d)$ of dimension $\binom{d+m-1}{m}$, so rank-nullity immediately forbids injectivity for $k > \binom{d+m-1}{m}$, while Gershgorin diagonal dominance on $(A^\top A)^{\circ m}$ certifies injectivity whenever $(k-1)\mu^m < 1$.

**Mandatory worked counterexamples and overcomplete witnesses.**
- *Degenerate $H_v = 6 I_2$ with $\mathcal{T}_v \equiv 0$:* take $(w_1, u_1) = ((2,1),(2,-1))$, $(w_2, u_2) = ((1,2),(-1,2))$ and their antipodal twins $(-w_1, -u_1)$, $(-w_2, -u_2)$ in $\mathbb{R}^2$ with $\langle v, d_i \rangle = 1$. Since $H_v$ is quadratic in $(w, u)$, the twins double it from $3 I_2$ to $6 I_2$; since $\mathcal{T}_v$ is cubic in $(w, u)$, each twin cancels its partner identically, giving $\mathcal{T}_v(x) = 0$ for all $x \in \mathbb{R}^2$.
- *Oblique untied 2D witness:* explicit non-orthogonal atoms with $\cos\theta = 3/5$ and $A \neq B$ achieve zero sibling leakage under the biorthogonal Jennrich projectors (`witJennrich_zero_sibling_leakage`).
- *Overcomplete $d = 3, k = 6$ separation:* six explicit integer atoms in $\mathbb{R}^3$ have an exact left inverse for $A \odot A$ (`witOvercompleteLA * khatriRao witOvercompleteA witOvercompleteA = 1`), separating all $6$ atoms where every $3 \times 3$ single pencil is provably impossible.
- *Shared-gate Order-3 non-commutativity:* sharing gate $e_0$ across values $e_1, e_2$ yields non-commuting symmetric slices $S_{01} S_{02} \neq S_{02} S_{01}$, blocking exact orthogonal diagonalization in Order 3 while Order-5 gate-only slices commute after whitening.

## Prior Art & Exact Scope

- **Khatri–Rao, Jennrich, and overcomplete tensor recovery:** C. G. Khatri & C. R. Rao (*Sankhyā* 30(2), 1968); R. A. Harshman (1970, crediting R. Jennrich); L. De Lathauwer (*SIMAX* 28(3), 2006); A. Anandkumar et al. (*JMLR* 15, 2014).
- **Simultaneous orthogonal diagonalization (JADE):** J.-F. Cardoso & A. Souloumiac (*IEE Proc.-F* 140(6), 1993); A. Bunse-Gerstner, R. Byers & V. Mehrmann (*SIMAX* 14(4), 1993); V. Kuleshov, A. T. Chaganty & P. Liang (*AISTATS* 2015).
- **Gated and bilinear MLPs:** N. Shazeer (2020); M. T. Pearce, T. Dooms, A. Rigg, J. M. Oramas & L. Sharkey (ICLR 2025).
- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Exact scope:** Taylor extractions are local $t \to 0$ limits, not global large-norm identities. Single-neuron swap breaking can be cancelled in multi-neuron sums. Plain Jennrich requires $k \le \min(d_{\mathrm{in}}, d_{\mathrm{out}})$; degree-5 lifting requires $k \le d(d+1)/2$; order-$(2m+1)$ lifting requires $k \le \binom{d+m-1}{m}$. `joint_diag_unique_signed_perm` assumes pairwise-distinct multi-slice signatures and exact `offDiagLoss = 0`; Order-5 rescue assumes a whitening transform $W$ mapping $A \odot A$ into $O(r)$.

## Research Context

Motivated by the failure of second-order symmetric bilinear matrices to distinguish $W_g$ from $W_u$ ($W_g \leftrightarrow W_u$ swap symmetry) or separate degenerate eigenspaces in real SwiGLU MLPs, and by the shared-gate Order-3 joint-diagonalization plateau on production checkpoints. On `Mistral-7B-Instruct-v0.3` Layer 31 (`fp64`), 3-point Richardson extraction matched the exact cubic tensor $T_v$ to $4.19 \times 10^{-12}\text{--}8.99 \times 10^{-12}$ while breaking swap symmetry by $1.18\text{--}1.98$ relative $L^2$ difference (vs. $4.80 \times 10^{-17}$ invariance for the quadratic operator). On `Qwen2.5-1.5B` ($8{,}960$-neuron layers L0/L14/L27), upgrading from Order-3 to Order-5 gate-only Khatri–Rao Jacobi unmixing lifted top-64 diagonal share from $0.648\text{--}0.765$ to $0.989\text{--}0.9994$ ($0.745\text{--}0.939$ on full unpruned layers), and on `Llama-3.1-8B-Instruct − Llama-3.1-8B` Layer 31 lifted $\Delta W_{\text{down}}$ diagonal share from $0.211$ (SVD) to $0.900$.

## Map to the Lean File

All declarations live in [GatedMLPCubicTensorAndOvercompleteJennrichRecovery.lean](./GatedMLPCubicTensorAndOvercompleteJennrichRecovery.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Cubic Taylor extraction, Pre-Norm scaling & single-neuron swap break | `swigluCubicForm`, `swiglu_quad_div_sq_tendsto_bilinear`, `swiglu_odd_div_cube_tendsto_cubicForm`, `prenorm_swiglu_odd_div_cube_tendsto_cubicForm`, `swigluCubicForm_swap_eq_iff`, `bilinearOp_swap_invariant_cubicForm_breaks` |
| Tied $O(k) \to S_k$ rigidity vs. mandatory $H_v = 6 I_2,\, \mathcal{T}_v \equiv 0$ witness | `orthogonal_matrix_cubic_eq_signed_perm`, `cubicForm_orthogonal_breaks_Ok_to_perm`, `cubicForm_breaks_2d_rotation_witness`, `degenerate_six_id_zero_cubic_counterexample` |
| Oblique/untied Jennrich pencil diagonalization & biorthogonal projectors | `jennrich_pencil_similarity_diagonalization`, `jennrich_oblique_eigenvec_unique_atom`, `jennrichAtomProj_idempotent`, `jennrichAtomProj_zero_sibling_leakage`, `witJennrich_zero_sibling_leakage` |
| Overcomplete Khatri–Rao lifting, degree-5 quintic & $d=3, k=6$ witness | `khatriRao_gram_eq_hadamard`, `overcomplete_single_pencil_impossible`, `khatriRao_jennrich_overcomplete_unique_atom`, `swiglu_odd_sub_cubic_div_pow5_tendsto_quinticForm`, `overcomplete_3d_6atom_separation`, `sketched_unmixes_full_width_factor` |
| Order-$(2m+1)$ symmetric-power ceiling & Welch coherence criterion | `symPowerDim`, `order_2m_plus_1_strictly_beats_sym2`, `mfoldKhatriRao_gram_eq_hadamard_pow`, `order_2m_plus_1_overcomplete_rank_ceiling_impossible`, `welch_coherence_mfold_gram_injective` |
| JADE Frobenius conservation, Givens gain & Order-3 vs. Order-5 split | `multiSlice_diag_plus_offdiag_conservation`, `joint_diag_unique_signed_perm`, `orthogonal_perturbation_offdiag_bound`, `givens2_diag_contrast_gain`, `shared_gate_order3_impossible_orthogonal_unmix`, `order5_whitened_khatriRao_slices_commute`, `order5_whitened_khatriRao_zero_offdiag` |
