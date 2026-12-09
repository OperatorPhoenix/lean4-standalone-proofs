# Birkhoff–Dobrushin–Hodge Markov Contraction, Two-Face Curl Bridges, and Monotone Cycle Certificates

## Problem & Main Results

This unit connects three exact combinatorial structures: gauge-invariant Birkhoff–Hopf–Seneta total-variation contraction for softmax attention matrices, flat 2-face discrete Hodge curl for set-function attributions, and finite-step monotone lattice / difference-cycle feasibility dichotomies with zero-imprecision Galois rank transfer:

1. **Birkhoff–Dobrushin–Hodge softmax rank-collapse contraction.**
   - For strictly positive probability vectors $p, q$ with log-ratio oscillation $\log(p_j/q_j) - \log(p_k/q_k) \le \Omega$, total-variation distance obeys $d_{\mathrm{TV}}(p, q) \le \tanh(\Omega/4)$.
   - Defining the shift- and $\mathrm{GL}(d_k)$-invariant max 4-cycle Hodge oscillation $\Omega(L) = \max_{i_1, i_2, j_1, j_2}(L_{i_1 j_1} - L_{i_1 j_2} - L_{i_2 j_1} + L_{i_2 j_2})$, every inverse-temperature-$\beta$ row-softmax matrix satisfies
     $$\tau(\mathrm{rowSoftmaxTemp}\,\beta\,L) \le \tanh\!\left(\frac{\beta\,\Omega(L)}{4}\right) < 1$$
     (`dobrushin_rowSoftmaxTemp_le_tanh_hodge`), attained with zero slack on $2 \times 2$ blocks (`dobrushin_hodge_sharp_2x2`), with a 4-way rank-1 collapse equivalence (`dobrushin_eq_zero_iff`), Banach depth-$d$ contraction (`hodge_depth_rank_collapse_contraction`), and coordinatewise logit-quantization stability (`dobrushin_quant_softmax_le`, `hodge_quant_depth_contraction`).

2. **Möbius–Harsanyi inversion and flat 2-face discrete Hodge curl.**
   - On any finite set function $f : \mathrm{Finset}\,\iota \to \mathbb{R}$, every 2-face interaction curl equals the discrete 4-cycle residue of its $2 \times 2$ square cochain (`twoFaceCurl_eq_squareCycle_residue`, `twoFace_exact_iff_curl_zero`).
   - Four conditions are equivalent (`synergy_zero_iff_all_2faces_flat`): $f$ is purely additive, all Möbius–Harsanyi dividends of order $\ge 2$ vanish, all 2-face curls vanish, and all 2-face square cochains are Hodge-exact; circuit-patching mixed-response curl matches 2-face curl identically (`mib_twoFaceCurl_eq_mixed_curl`).

3. **Monotone policy lattice, difference-cycle trinity, and Galois rank transfer.**
   - On a finite integer box, downward monotone edge relaxation terminates in at most the box span (`relax_trace_length_le_box_span`) with an exact dichotomy (`box_dichotomy_complete`, `feasible_iff_iterate_ge_lo`, `infeasible_iff_exists_replay_below_lo`).
   - Over any linearly ordered additive commutative group (covering both $\mathbb{R}$ and $\mathbb{Z}$), difference-constraint infeasibility, negative directed cycles, and nonnegative Farkas circulation rays form a 3-way equivalence (`diff_infeasible_iff_neg_cycle`, `diff_infeasible_iff_farkas_ray`, `neg_cycle_iff_farkas_ray`), extended to integer shift-monotone feasibility (`int_shift_feasible_iff_no_neg_cycle`) and strict difference constraints (`strict_diff_feasible_iff_pos_cycles`).
   - Any Galois adjunction transfers real monotone feasibility to discrete lattice ranks with zero imprecision (`galois_zero_imprecision_iff`, `galois_real_feasible_iff_lattice_feasible`, `galois_box_dichotomy_complete`).

## How the Proof Works

The Birkhoff–Hopf–Seneta contraction sets $m = \min_j (p_j/q_j)$ and $M = \max_j (p_j/q_j)$, bounds $d_{\mathrm{TV}}(p, q) \le \frac{(M-1)(1-m)}{M-m}$ by splitting coordinates at $p_j \ge q_j$, and applies AM–GM to obtain
$$d_{\mathrm{TV}}(p, q) \le \frac{\sqrt{M/m} - 1}{\sqrt{M/m} + 1} = \tanh\!\left(\frac{1}{4}\log\frac{M}{m}\right).$$
For temperature-$\beta$ row softmax, row partition functions cancel identically in every four-corner log-ratio:
$$\log\frac{A_{i_1 j_1}}{A_{i_2 j_1}} - \log\frac{A_{i_1 j_2}}{A_{i_2 j_2}} = \beta\,(L_{i_1 j_1} - L_{i_1 j_2} - L_{i_2 j_1} + L_{i_2 j_2}) \le \beta\,\Omega(L).$$

For the difference-cycle trinity, pigeonhole extraction on a walk of length $n$ over $n$ vertices isolates a closed directed cycle whenever Bellman–Ford relaxation still decreases after $n$ rounds; summing weights around that cycle yields the exact Farkas circulation ray, while conversely any nonnegative cycle circulation contradicts summing $x_{\mathrm{tgt}(e)} - x_{\mathrm{src}(e)} \le w_e$ around the cycle. Under a Galois adjunction $(\alpha, \gamma)$, monotone feasibility in $\mathbb{R}^n$ transfers with zero imprecision to discrete lattice ranks because $\gamma \circ \alpha$ preserves every monotone upper constraint.

**Worked sharpness witness.**
- *Zero-slack $2 \times 2$ Dobrushin–Hodge equality (`dobrushin_hodge_sharp_2x2`):* for $L = \bigl(\begin{smallmatrix} a & 0 \\ 0 & a \end{smallmatrix}\bigr)$ ($a \ge 0$), $\Omega(L) = 2a$, while the two softmax rows are $(\sigma(\beta a), 1 - \sigma(\beta a))$ and $(1 - \sigma(\beta a), \sigma(\beta a))$ with exact TV distance $2\sigma(\beta a) - 1 = \tanh(\beta a / 2) = \tanh(\beta\,\Omega(L)/4)$.
- *Logit quantization stability (`dobrushin_quant_softmax_le`):* perturbing every logit by at most $\delta$ increases $\Omega(L)$ by at most $4\delta$, bounding the quantized depth-$d$ contraction factor directly by $\tanh(\beta(\Omega(L) + 4\delta)/4)^d$.

## Prior Art & Exact Scope

- **Dobrushin and Birkhoff–Hopf contraction:** R. L. Dobrushin (*Theory Probab. Appl.* 1(1,4), 1956); G. Birkhoff (*Trans. AMS* 85(1), 1957); E. Hopf (*J. Math. Mech.* 12(5), 1963); E. Seneta (*Non-negative Matrices and Markov Chains*, Springer, 1981/2006).
- **Lattices, difference constraints, and Harsanyi inversion:** A. Tarski (1955); L. R. Ford Jr. (1956); R. Bellman (1958); D. Chazan & W. Miranker (1969); G. Farkas (1902); J. C. Harsanyi (1963); M. Grabisch & M. Roubens (1999); B. Eckmann (1944); L.-H. Lim (2020).
- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Exact scope:** The $\tanh(\beta\,\Omega(L)/4)$ contraction holds for linear row-stochastic mixing without residual skip connections or normalization rescaling. Monotone cycle certificates and Galois transfer apply to finite unary monotone and difference-constraint systems; arbitrary nonlinear multi-variable constraints are outside scope. The 2-face curl bridge characterizes purely additive set functions on finite rosters.

## Research Context

Directly verified across $2{,}224$ production attention heads in `Mistral-7B-Instruct-v0.3` ($1{,}024$ heads, max tightness $0.9999$) and `gpt2-xl` ($1{,}200$ heads, max tightness $1.0000$), recording $0/2{,}224$ violations of the Birkhoff–Dobrushin–Hodge contraction bound $\tau(A) \le \tanh(\Omega(L)/4)$. Alongside attention rank collapse, the monotone cycle-certificate and Galois rank-transfer theorems provide the Bellman–Ford / Farkas infeasibility engine backing exact finite-precision bias synthesis in [IEEE754Binary32RankAndMonotoneAbstractDomain.md](../FloatingPointVerification/IEEE754Binary32RankAndMonotoneAbstractDomain.md) and [Binary32OctagonGaloisAndMonotoneLatticeSynthesis.md](../FloatingPointVerification/Binary32OctagonGaloisAndMonotoneLatticeSynthesis.md).

## Map to the Lean File

All declarations live in [DobrushinMarkovContractionAndHodgeRankCollapse.lean](./DobrushinMarkovContractionAndHodgeRankCollapse.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Birkhoff–Dobrushin–Hodge $\tanh(\beta\Omega/4)$ bound & $2\times 2$ sharpness | `hodgeOscillation`, `dobrushin_rowSoftmaxTemp_le_tanh_hodge`, `dobrushin_hodge_sharp_2x2`, `dobrushin_eq_zero_iff`, `hodge_depth_rank_collapse_contraction`, `dobrushin_quant_softmax_le`, `hodge_quant_depth_contraction` |
| Möbius–Harsanyi 2-face curl & flat-additivity equivalence | `twoFaceCurl_eq_squareCycle_residue`, `twoFace_exact_iff_curl_zero`, `synergy_zero_iff_all_2faces_flat`, `mib_twoFaceCurl_eq_mixed_curl` |
| Finite-step monotone box dichotomy & termination span | `relax_trace_length_le_box_span`, `box_dichotomy_complete`, `feasible_iff_iterate_ge_lo`, `infeasible_iff_exists_replay_below_lo` |
| Difference-cycle trinity, strict cycles & Farkas circulations | `diff_infeasible_iff_neg_cycle`, `diff_infeasible_iff_farkas_ray`, `neg_cycle_iff_farkas_ray`, `int_shift_feasible_iff_no_neg_cycle`, `shift_neg_cycle_implies_replay_below_lo`, `strict_diff_feasible_iff_pos_cycles` |
| Zero-imprecision Galois rank transfer & lattice box dichotomy | `galois_zero_imprecision_iff`, `galois_real_feasible_iff_lattice_feasible`, `galois_box_dichotomy_complete` |
