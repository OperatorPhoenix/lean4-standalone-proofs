# Berlekamp–Graver Eventown, Disjunctive Monotone Cap Covers, and Minsky–Papert Walls

## Problem & Main Results

How many monotone cap-constrained branches (even with arbitrary hidden auxiliary integer channels) are needed to cover all even-parity binary supports or fixed-Hamming-weight supports, and what degree is forced when a real polynomial threshold gate represents $n$-bit parity without any weight cap? This file unites linear-algebraic extremal combinatorics over $\mathbb{F}_2$ with Boolean Walsh–Fourier analysis and univariate root counting:

1. **Berlekamp–Graver Eventown theorem over $\mathbb{F}_2$.** Every family $F$ of subsets of $\mathrm{Fin}\,n$ whose pairwise intersections (including self-intersections $|a \cap a| = |a|$) all have even cardinality spans a self-orthogonal subspace under the standard dot product on $(\mathrm{Fin}\,n \to \mathbb{Z}/2\mathbb{Z})$, forcing $|F| \le 2^{\lfloor n/2 \rfloor}$ (`eventown_card_le`). Excluding $\emptyset$ tightens the bound to $|F| + 1 \le 2^{\lfloor n/2 \rfloor}$ (`nonzero_eventown_capacity`), attained by paired coordinates on $2m$ bits (`paired_even_family_attains`).

2. **Disjunctive monotone cap-system cover lower bounds.** Every branch defined by monotone upper-bound constraints $r_{\mathrm{dst}} \le \mathrm{cap}(r_{\mathrm{src}})$ has feasible set closed under coordinatewise minimum (`feasible_inf_sup`), so its binary visible projection is closed under set intersection (`projected_inter`). Consequently, any branch accepting only even-parity supports on $m + 1$ visible bits forms an Eventown family, forcing any disjunctive cover of all even-parity supports to use at least $2^{\lfloor m/2 \rfloor}$ branches (`parity_projected_cover_lower_bound`, sharpened for nonzero supports to $2^m - 1 \le d(2^{\lfloor (m+1)/2 \rfloor} - 1)$ in `parity_nonzero_cover_bound`)—regardless of arbitrary hidden auxiliary integer ranks. For exact Hamming weight $t$, intersection closure admits at most one accepted support per branch, forcing $\binom{n}{t} \le d$ (`fixedWeight_projected_cover_lower_bound`), attained by singleton boxes (`fixedWeight_singleton_boxes_attain`).

3. **Walsh–Fourier orthogonality and the Minsky–Papert unbounded-weight parity wall.** Characters $\chi_S(x) = \prod_{i \in S} (-1)^{x_i}$ on $\{0, 1\}^n$ are orthonormal and satisfy Parseval (`walshChar_orthogonality`, `walshChar_parseval`). Every multilinear polynomial $P$ of degree $< n$ ($c_{\text{univ}} = 0$) is orthogonal to $\mathrm{PARITY}_n = \chi_{\text{univ}}$ (`low_degree_orthogonal_to_parity`), cannot strictly sign-represent $\mathrm{PARITY}_n$ with any real weights (`minsky_papert_parity_unbounded_weight_degree_wall`), collapses identically to $0$ under weak sign agreement (`minsky_papert_parity_weak_sign_wall`), and obeys the exact $L^2$ decomposition
   $$\sum_{x \in \{0,1\}^n} (\chi_{\text{univ}}(x) - P(x))^2 = 2^n + 2^n \sum_S c_S^2 \ge 2^n$$
   (`low_degree_parity_exact_l2_identity`, `low_degree_parity_l2_floor`).

4. **Univariate polynomial sign-alternation degree lower bound.** Combining root multiplicity factorization (`finset_roots_card_le_natDegree`) with the Intermediate Value Theorem proves that any nonzero real polynomial strictly alternating sign across $k$ consecutive intervals has degree $\ge k$ (`polynomial_sign_alternations_degree_lower_bound`), supplying the symmetrization core for symmetric threshold gates.

## How the Proof Works

In `eventown_card_le`, mapping each subset $a \in F$ to its indicator vector $v_a \in (\mathrm{Fin}\,n \to \mathbb{Z}/2\mathbb{Z})$ gives $v_a \cdot v_b = |a \cap b| \bmod 2 = 0$, so the $\mathbb{F}_2$-span $W = \operatorname{span}_{\mathbb{F}_2}\{v_a : a \in F\}$ satisfies $W \le W^\perp$. Since the dot product is nondegenerate on $\mathbb{F}_2^n$, $\dim W + \dim W^\perp = n$, forcing $2 \dim W \le n$ and hence $|F| \le |W| = 2^{\dim W} \le 2^{\lfloor n/2 \rfloor}$. For disjunctive monotone cap covers, if a single branch accepts two even-parity visible supports $a, b$, coordinatewise infimum of their witnessing auxiliary vectors witnesses $a \cap b$ in the same branch, so $a \cap b$ must also have even parity—making every branch an Eventown family.

For Minsky–Papert, strict sign agreement $\chi_{\text{univ}}(x) P(x) > 0$ on all $2^n$ inputs would force $\sum_x \chi_{\text{univ}}(x) P(x) > 0$, directly contradicting `low_degree_orthogonal_to_parity` ($\sum_x \chi_{\text{univ}}(x) P(x) = 0$) with no bound on coefficient magnitudes.

**Concrete sharpness witnesses:**
- **Paired-bit Eventown family (`paired_even_family_attains`):** On $2m$ bits partitioned into $m$ disjoint pairs $\{2i, 2i+1\}$, taking all $2^m$ unions of whole pairs makes every intersection a union of pairs (hence even), attaining the exact $2^{\lfloor 2m/2 \rfloor} = 2^m$ Eventown ceiling.
- **Fixed-weight singleton boxes (`fixedWeight_singleton_boxes_attain`):** Assigning one coordinate-box monotone branch to each $t$-element subset of $\mathrm{Fin}\,n$ attains the exact $\binom{n}{t}$ cover lower bound.

## Prior Art & Exact Scope

**Attribution.** The Eventown bound $|F| \le 2^{\lfloor n/2 \rfloor}$ via self-orthogonal $\mathbb{F}_2$-subspaces is due to Berlekamp (*Canad. Math. Bull.* 1969) and Graver (*Linear Algebra Appl.* 1975), with linear-algebraic extremal treatments in Babai & Frankl (1992). The unbounded-weight threshold-degree lower bound for $\mathrm{PARITY}_n$ and univariate sign-alternation symmetrization originate in Minsky & Papert (*Perceptrons*, 1969), with Boolean Fourier analysis in Nisan & Szegedy (*Comput. Complexity* 1994) and O'Donnell (*Analysis of Boolean Functions*, 2014).

**Exact scope.** Pure theoretical result (no empirical model run). `eventown_card_le` requires even self-intersections (classical Eventown, not Oddtown). Disjunctive cap-cover bounds apply to branches closed under coordinatewise minimum (`x ⊓ y`) projecting to $\{0, 1\}$ on visible coordinates, not arbitrary integer-linear disjunctive programs. `minsky_papert_parity_unbounded_weight_degree_wall` governs single degree-$< n$ polynomial threshold gates on $\{0, 1\}^n$, not multi-layer circuits or autoregressive chain-of-thought architectures.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to establish exact algebraic lower bounds on Boolean parity and fixed-weight functions via the Berlekamp–Graver Eventown theorem ($|F| \le 2^{\lfloor n/2 \rfloor}$), disjunctive monotone cap covers, and the unbounded-weight Minsky–Papert Walsh–Fourier threshold-degree wall.

## Map to the Lean File

All results are mechanized in [EventownDisjunctiveCapCoversAndBooleanFourierWalls.lean](./EventownDisjunctiveCapCoversAndBooleanFourierWalls.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Monotone cap inf-closure & Berlekamp–Graver Eventown ceiling | `feasible_inf_sup`, `eventown_card_le`, `nonzero_eventown_capacity`, `paired_even_family_attains` |
| Projected intersection closure & disjunctive parity / weight covers | `projected_inter`, `parity_projected_cover_lower_bound`, `parity_nonzero_cover_bound`, `fixedWeight_projected_cover_lower_bound`, `fixedWeight_singleton_boxes_attain` |
| Boolean Walsh–Fourier orthogonality & Parseval identity | `card_boolCube`, `walshChar_orthogonality`, `walshChar_parseval` |
| Minsky–Papert unbounded-weight parity wall & exact $L^2$ floor | `low_degree_orthogonal_to_parity`, `minsky_papert_parity_unbounded_weight_degree_wall`, `minsky_papert_parity_weak_sign_wall`, `low_degree_parity_exact_l2_identity`, `low_degree_parity_l2_floor` |
| Univariate polynomial root bound & sign-alternation degree wall | `finset_roots_card_le_natDegree`, `polynomial_sign_alternations_degree_lower_bound` |
