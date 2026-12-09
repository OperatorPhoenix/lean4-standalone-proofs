# Kruskal's Three-Way Tensor Uniqueness Theorem, Permutation Lemma, and Gated-MLP Identifiability

## Problem & Main Results

A 3-way tensor $T = \sum_{r=1}^R a_r \otimes b_r \otimes c_r \in V_A \otimes_K V_B \otimes_K V_C$ over a field $K$ admits trivial symmetries: permuting the $R$ rank-1 terms and rescaling $(a_r, b_r, c_r) \mapsto (\alpha_r a_r, \beta_r b_r, \gamma_r c_r)$ with $\alpha_r \beta_r \gamma_r = 1$. Writing $k_A, k_B, k_C$ for the Kruskal ranks (the largest $k$ such that every $k$-subset is linearly independent), Kruskal's (1977) theorem characterizes when no other $R$-term decomposition exists. This unit formalizes Kruskal's theorem over an arbitrary field $K$ together with its sharpness, Harshman–Jennrich equivalence, Khatri–Rao lifting, and SwiGLU single-readout identifiability:

1. **Kruskal's Permutation Lemma and arbitrary-field uniqueness theorem.**
   - If the Kruskal ranks satisfy
     $$k_A + k_B + k_C \ge 2R + 2$$
     over **any** field $K$ (including finite fields; no `[Infinite K]` hypothesis is used), then any two $R$-term decompositions of $T$ agree up to a unique permutation $\sigma \in S_R$ and unique nonzero scalars $(\alpha_r, \beta_r, \gamma_r)$ with $\alpha_r \beta_r \gamma_r = 1$.
   - The uniqueness statement bridges directly to the tensor-product space $(V_A \otimes_K V_B) \otimes_K V_C$ (`cpEq_iff_sum_tmul_eq`, `kruskal_uniqueness_tmul`).
   - The decomposition length $R$ is automatically the exact tensor rank of $T$ (`kruskal_isLeast_tensorRank`): no decomposition of length $R' < R$ can represent $T$.

2. **Exact Harshman–Jennrich equivalence and universal sharpness at $2R + 1$.**
   - When $A$ and $B$ are linearly independent and every $c_r \neq 0$, CP uniqueness holds **if and only if** the columns of $C$ are pairwise linearly independent ($k_C \ge 2$).
   - Kruskal's threshold $2R + 2$ cannot be relaxed to $2R + 1$ over any field $K$ or any $R \ge 2$: there exist families with $(k_A, k_B, k_C) = (R, R, 1)$ admitting genuinely non-equivalent $R$-term decompositions.

3. **Coordinate 3-tensors, Vandermonde families, and Sidiropoulos–Bro Khatri–Rao bounds.**
   - Vandermonde columns attain maximal Kruskal rank, supplying explicit overcomplete families in every Euclidean dimension.
   - The Khatri–Rao product satisfies
     $$k_{A \odot B} \ge \min(k_A + k_B - 1, R),$$
     so whenever $k_A + k_B \ge R + 1$, $A \odot B$ admits a left inverse, yielding unique atom recovery for overcomplete lifted Jennrich decompositions.

4. **Real Waring rank and single-readout identifiability of tied SwiGLU blocks.**
   - For real cubic and quintic power sums $\sum_j \lambda_j \langle w_j, x \rangle^3$ and $\sum_j \lambda_j \langle w_j, x \rangle^5$ with nonvanishing $\lambda_j$, Kruskal's condition ($3 k_w \ge 2m + 2$ for cubic; the Khatri–Rao rank condition on $w \odot w$ for quintic) uniquely identifies both the vectors $w_j$ and weights $\lambda_j$ up to permutation and fixes exact real Waring rank.
   - Extracting the cubic Taylor tensor from a single scalar readout of a bias-free tied SwiGLU (or Pre-Norm SwiGLU) block uniquely identifies all neuron directions $w_j$ and scalar readout weights $\langle v, d_j \rangle$ up to neuron permutation.
   - Exact equivalence characterizations (`tied_swiglu_readout_eq_iff`, `tied_prenorm_swiglu_readout_eq_iff`) confirm two tied blocks have identical readouts if and only if their neuron parameters match up to permutation.

## How the Proof Works

Following Kruskal's original strategy without requiring an infinite base field, the proof works with linear slice maps $S(y)(\psi) = \sum_r y_r \psi(b_r)\, a_r$ from $V_B^*$ to $V_A$. The rank inequality `min_add_min_le_finrank_range_sliceMap` proves
$$\min(k_A, \lvert\mathrm{supp}(y)\rvert) + \min(k_B, \lvert\mathrm{supp}(y)\rvert) - \lvert\mathrm{supp}(y)\rvert \le \mathrm{rank}(S(y))$$
for every weight vector $y$. Whenever a linear functional $\chi \in V_C^*$ annihilates a maximal subset of $c'_r$, the equality $S(\chi \circ c) = S'(\chi \circ c')$ forces the support of $\chi \circ c$ to be small; checking the arithmetic inequality $k_A + k_B + k_C \ge 2R + 2$ transfers hyperplane-containment conditions from $C'$ to $C$ (`permutation_condition_of_kruskal`).

The Permutation Lemma (`permutation_lemma`) then uses pure finite-set counting over spans—without generic hyperplane sampling, hence valid over every finite field—to extract a bijection $\sigma \in S_R$ matching each $c'_r$ to a scalar multiple of $c_{\sigma(r)}$. Once $C$ and $C'$ match up to scale, `cp_coeff_eq_zero_of_krank` shows that every rank-1 slice $\chi$ isolating one index forces $a'_r \otimes b'_r = \gamma_r^{-1} a_{\sigma(r)} \otimes b_{\sigma(r)}$, locking in $\alpha_r, \beta_r$ uniquely because $k_A, k_B, k_C \ge 2$.

**Worked sharpness witnesses.**
- *Sharpness of $2R + 2$ over every field (`kruskal_bound_sharp`):* for $R \ge 2$, taking $a_i = b_i = e_i \in K^R$ and $c_i = 1 \in K$ gives $(k_A, k_B, k_C) = (R, R, 1)$ with sum $2R + 1$. The tensor is simply the $R \times R$ identity matrix $I_R$ tensored with $1$, which decomposes non-uniquely via any invertible change of basis $I_R = P P^{-1}$ mixing coordinates $0$ and $1$.
- *Failure of tied cubic identifiability at $k_w = 1$ (`tied_swiglu_cubic_krank_one_witness`):* in $\mathbb{R}$, taking $w_1 = w_2 = 1$ with readout weights $(1, 1)$ versus $(3, -1)$ yields identical cubic forms $\frac{1}{4}(1 + 1)x^3 = \frac{1}{4}(3 - 1)x^3$, proving the Kruskal-rank condition $k_w \ge 2$ cannot be dropped.
- *Diagonal non-vacuity (`diagonal_isLeast_tensorRank`):* for every field $K$ and every $R \ge 2$, the diagonal tensor $\sum_{i=1}^R e_i \otimes e_i \otimes e_i$ has $(k_A, k_B, k_C) = (R, R, R)$ with exact tensor rank $R$.

## Prior Art & Exact Scope

- **Tensor uniqueness and Khatri–Rao ranks:** J. B. Kruskal, *Linear Algebra Appl.* 18(2):95–138, 1977; R. A. Harshman (1970, crediting R. Jennrich); C. G. Khatri & C. R. Rao (*Sankhyā* 30(2), 1968); S. E. Leurgans, R. T. Ross & R. B. Abel (*SIMAX* 14(4), 1993); N. D. Sidiropoulos & R. Bro (*J. Chemometrics* 14(3), 2000); T. Jiang & N. D. Sidiropoulos (2004); A. Stegeman & N. D. Sidiropoulos (2007); J. A. Rhodes (2010); H. Derksen (2013); J. M. Landsberg (*Tensors: Geometry and Applications*, AMS, 2012).
- **Gated and bilinear MLPs:** N. Shazeer (2020); M. T. Pearce, T. Dooms, A. Rigg, J. M. Oramas & L. Sharkey (ICLR 2025).
- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Exact scope:** Establishes exact algebraic uniqueness and tensor/Waring rank only; no recovery algorithm or noise-stability bound is proved here. The core uniqueness theorem, Permutation Lemma, Harshman–Jennrich equivalence, and $2R + 1$ sharpness hold over arbitrary fields $K$ for finite-dimensional 3-way tensors (not $N$-way). The SwiGLU single-readout corollaries specialize to $\mathbb{R}$ and assume bias-free tied weights ($w = u$), logistic sigmoid gate, equal neuron count $m$, nonvanishing $\langle v, d_j \rangle$, and surjective $\Gamma \circ C$ under Pre-Norm; they identify $w_j$ and $\langle v, d_j \rangle$ up to permutation, not the full vectors $d_j$.

## Research Context

Pure theoretical / structural result (no empirical model run); developed as the general multilinear algebra backbone behind gated-MLP identifiability and derivative-free binary Fermat rigidity, mechanizing Kruskal's (1977) full 3-way CP uniqueness theorem ($k_A + k_B + k_C \ge 2R + 2$) and its Permutation Lemma in Lean 4 so tied SwiGLU atom-recovery guarantees rest on an exact, unconditional tensor-rank criterion.

## Map to the Lean File

All declarations live in [KruskalThreeWayTensorUniqueness.lean](./KruskalThreeWayTensorUniqueness.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Kruskal rank, slice-map rank floor & Khatri–Rao support vanishing | `KRankGE`, `CPEq`, `sliceMap`, `krankGE_two_iff`, `min_add_min_le_finrank_range_sliceMap`, `finrank_range_sliceMap_lt_min_witness`, `cp_coeff_eq_zero_of_krank`, `cp_coeff_eq_zero_of_krank_bound_sharp` |
| Field-independent Permutation Lemma & zero-member witness | `span_range_le_of_permCond`, `card_filter_mem_span_le_of_permCond`, `permutation_lemma`, `permutation_lemma_zero_member_witness` |
| Kruskal's uniqueness theorem, exact tensor rank & tensor-product bridge | `permutation_condition_of_kruskal`, `kruskal_uniqueness`, `kruskal_uniqueness_existsUnique`, `kruskal_isLeast_decomposition_length`, `cpEq_iff_sum_tmul_eq`, `kruskal_uniqueness_tmul`, `kruskal_isLeast_tensorRank`, `diagonal_isLeast_tensorRank` |
| Vandermonde Kruskal rank, Khatri–Rao left inverses & coordinate 3-tensors | `vandermonde_krankGE`, `kruskal_tensor_rank_exact`, `swigluCubicTensor3_rank_exact_of_krank`, `swigluCubicTensor3_identifiable`, `khatriRao_krankGE`, `exists_khatriRao_leftInverse_of_krank`, `khatriRao_jennrich_unique_atom_of_krank` |
| Real cubic/quintic Waring rank & tied SwiGLU single-readout identifiability | `tied_swiglu_cubic_identifiable`, `tied_swiglu_cubic_krank_one_witness`, `cubic_power_sum_isLeast_length`, `quintic_power_sum_identifiable`, `tied_swiglu_quintic_identifiable`, `tied_swiglu_readout_identifiable`, `tied_prenorm_swiglu_readout_identifiable` |
| Harshman–Jennrich exact equivalence & $2R + 1$ universal sharpness | `jennrich_unique_iff`, `kruskal_bound_sharp` |
