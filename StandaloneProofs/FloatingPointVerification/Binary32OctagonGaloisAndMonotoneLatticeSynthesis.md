# IEEE-754 `binary32` Octagon Galois Closure, Monotone Policy-Lattice Synthesis, and Policy Score Grid

## Problem & Main Results

Classical floating-point octagon domains round relational bounds outward in hardware arithmetic, introducing false feasibility whenever the rounding quantum jumps across powers of two. This unit unifies three exact discrete-lattice verification engines:

1. **Relational IEEE-754 `binary32` octagon Galois closure (`SymmetricRankGrid`).**
   - Extending the signed-rank embedding `b32Val : ℤ → ℝ` into `b32SymmetricRankGrid` equips the grid with dual floor and ceiling Galois adjunctions (`SymmetricRankGrid.le_floorRank_iff`, `SymmetricRankGrid.ceilRank_le_iff`):
     $$G.\mathrm{val}(r) \le x \iff r \le G.\mathrm{floorRank}(x), \qquad x \le G.\mathrm{val}(r) \iff G.\mathrm{ceilRank}(x) \le r.$$
   - These adjunctions yield sound two-variable octagonal tightening for all sign patterns $\pm x_i \pm x_j \le c$ (`tightenLeft_sound`, `replayOctagon_sound`).
   - Whenever an octagonal replay trace collapses any coordinate interval to empty, the system is certified infeasible over genuine finite `Binary32.FiniteWord`s (`b32_octagon_finiteWord_infeasible_of_replay_empty`).
   - On $[1, 1 + 2^{-23}]^2$, the octagonal strip
     $$2 + \tfrac{1}{4}\mathrm{ulp} \le x_0 + x_1 \le 2 + \tfrac{3}{4}\mathrm{ulp}$$
     is strictly feasible over $\mathbb{R}$, has zero `binary32` solutions (refuted in one Galois tightening step), and is falsely certified feasible by outward-rounded `binary32` octagons.

2. **Monotone policy-lattice fixed-point synthesis.**
   - Replacing a finite set of unary monotone upper-bound constraints $r_{\mathrm{dst}} \le \mathrm{cap}(r_{\mathrm{src}})$ by a Pareto-dominating edge cover preserves exact feasibility (`pareto_cover_sound`).
   - Downward monotone propagation (`stepAll`, `replayTrace`) strictly lowers box potential at every active step (`boxPotential_lt_of_strict_step`).
   - Termination yields either the unique pointwise-greatest feasible integer vector (`greatest_solution_of_fixed_point`, `greatest_of_replay`) or a replay certificate violating the lower box bound (`infeasible_of_replay_below_lo`).

3. **Integer-grid `argmax` recovery under bounded rounding cutoff.**
   - Given a tie-breaking selector `firstMax` and a probability head whose maximum-score collision cutoff lies strictly below $2^g$ (`HeadAtMaximum`), placing every score on a $2^g$-tick grid recovers both the exact ordered maximizer (`firstMax_from_probabilities`) and the full maximizing tie class (`top_comparisons`, `policyScoreGrid_score_grid`, `policyScoreGrid_decision`) from output probabilities alone.
   - Adding a large bias $\ge 2^{g+24}$ ticks forces every rounded output onto the $2^g$-tick grid automatically (`Binary32.biased_sum_grid`), so any two distinct scores remain separated by at least $2^g$ ticks after rounding (`Binary32.rounded_gap_ge`).

## How the Proof Works

In a `SymmetricRankGrid`, the value map satisfies $\mathrm{val}(-z) = -\mathrm{val}(z)$, so every octagonal inequality $s_1 x_i + s_2 x_j \le c$ ($s_1, s_2 \in \{\pm 1\}$) rearranges to an exact bound on $x_i$ in terms of the current extremal endpoint of $x_j$. Applying `SymmetricRankGrid.le_floorRank_iff` for upper bounds and `SymmetricRankGrid.ceilRank_le_iff` for lower bounds tightens the rank interval $[lo_i, hi_i]$ without outward rounding loss.

For `policyScoreGrid_decision`, if two scores $a < b$ lie on the $2^g$-tick grid, their rounded difference satisfies
$$2^g \le \mathrm{roundMag}(\lvert b - a \rvert)$$
(`Binary32.rounded_gap_ge`). Because the head only collides scores separated by at most $\mathrm{cutoff} < 2^g$, no strictly suboptimal score can collide with the maximum probability, preserving both the exact winning index and the entire tie set.

**Worked separation witness (outward float32 octagon vs. exact rank-grid octagon).**
- Consider $x_0, x_1 \in [1, 1 + \mathrm{ulp}]$ ($\mathrm{ulp} = 2^{-23}$) subject to $2 + \frac{1}{4}\mathrm{ulp} \le x_0 + x_1 \le 2 + \frac{3}{4}\mathrm{ulp}$.
- Over $\mathbb{R}$, $x_0 = x_1 = 1 + \frac{1}{4}\mathrm{ulp}$ is strictly interior (`witness_real_strictly_feasible`).
- Over `binary32`, the only representable values in $[1, 1 + \mathrm{ulp}]$ are $1$ and $1 + \mathrm{ulp}$, so $x_0 + x_1 \in \{2, 2 + \mathrm{ulp}, 2 + 2\mathrm{ulp}\}$ misses the strip completely (`binary32_octagon_finiteWord_infeasible_witness`).
- Outward-rounded `binary32` octagons fail to detect this because $\mathrm{ulp}(2) = 2\,\mathrm{ulp}(1)$: rounding the upper bound $2 + \frac{3}{4}\mathrm{ulp}$ upward in `binary32` jumps to $2 + 2\mathrm{ulp}$, falsely admitting $(1 + \mathrm{ulp}, 1)$ and $(1, 1)$ (`outward_float32_octagon_misses_infeasibility`).

## Prior Art & Exact Scope

- **Abstract interpretation and octagon domains:** P. Cousot & R. Cousot (*POPL 1977*); A. Miné (*ESOP 2004*; *Higher-Order and Symbolic Computation* 19(1):31–100, 2006); M. Campion, M. Dalla Preda, R. Giacobazzi & C. Urban (*POPL 2026*).
- **Lattice fixed points, chaotic relaxation, and IEEE-754:** A. Tarski (*Pacific J. Math.* 5(2), 1955); D. Chazan & W. Miranker (*Linear Algebra Appl.* 2(2), 1969); IEEE Std 754-2019.
- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Exact scope:** The octagon engine covers relational two-variable constraints $\pm x_i \pm x_j \le c$ with exact real bounds (not arbitrary multi-variable rounded expressions). Signed zeros share rank `0`; `NaN`, `±Inf`, non-RNE rounding modes, and IEEE exception flags are not modeled. The score-grid decision theorems certify exact `argmax` and tie-class recovery under the explicit `HeadAtMaximum` collision-cutoff premise $\mathrm{cutoff} < 2^g$; they do not forbid probability collisions among strictly suboptimal scores.

## Research Context

Motivated by extending zero-imprecision `binary32` Galois synthesis to two-variable octagonal constraints ($\pm x_i \pm x_j \le c$) and to parameter-facing shared-bias synthesis where chaotic monotone relaxation returns either the componentwise greatest feasible finite-word vector or a short replayable cycle-infeasibility proof. Concrete witnesses prove that outward-rounded float32 octagons miss genuine `binary32` infeasibility on $[1, 1 + \mathrm{ulp}]^2$ because $\mathrm{ulp}(2) = 2\,\mathrm{ulp}(1)$, while companion IEEE-754 ties-to-even witnesses show parity flips feasibility between adjacent words `0x3f800001` and `0x3f800002`.

## Map to the Lean File

All declarations live in [Binary32OctagonGaloisAndMonotoneLatticeSynthesis.lean](./Binary32OctagonGaloisAndMonotoneLatticeSynthesis.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Symmetric rank-grid floor/ceiling Galois adjunctions & octagon soundness | `SymmetricRankGrid`, `b32SymmetricRankGrid`, `SymmetricRankGrid.le_floorRank_iff`, `SymmetricRankGrid.ceilRank_le_iff`, `tightenLeft_sound`, `replayOctagon_sound`, `infeasible_of_replay_empty`, `b32_octagon_finiteWord_infeasible_of_replay_empty` |
| Real-feasible / binary32-infeasible octagon & outward-float32 miss witness | `witness_real_strictly_feasible`, `binary32_octagon_finiteWord_infeasible_witness`, `outward_float32_octagon_misses_infeasibility` |
| Pareto reduction, greatest lattice fixed point & replay infeasibility | `pareto_cover_sound`, `stepAll`, `replayTrace`, `greatest_solution_of_fixed_point`, `greatest_of_replay`, `infeasible_of_replay_below_lo`, `boxPotential_lt_of_strict_step` |
| $2^g$-grid score separation & exact argmax / tie-class recovery | `Binary32.biased_sum_grid`, `Binary32.rounded_gap_ge`, `firstMax`, `HeadAtMaximum`, `firstMax_from_probabilities`, `top_comparisons`, `policyScoreGrid_score_grid`, `policyScoreGrid_decision` |
