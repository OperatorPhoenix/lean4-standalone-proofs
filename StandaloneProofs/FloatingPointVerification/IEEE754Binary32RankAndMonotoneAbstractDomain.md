# IEEE-754 `binary32` Signed-Rank Embedding, Multi-Format Tick Rounding, and Zero-Imprecision Monotone Abstract Domain

## Problem & Main Results

Standard outward-rounded floating-point abstract domains relax discrete IEEE-754 arithmetic onto real intervals, missing rounding-induced infeasibilities and ties-to-even parity flips. This unit builds a bit-exact integer-tick model of binary floating-point formats and replaces outward rounding with a zero-imprecision signed-rank Galois adjunction on `binary32`:

1. **Bit-exact multi-format tick rounding and exact `add?`–`project` bridge.**
   - `FloatFormat` parameterizes binary IEEE-754 round-to-nearest ties-to-even (RNE) formats (`binary32`, `bfloat16`, `fp8_e4m3`, `fp4_e2m1`) in integer units of the least subnormal tick ($2^{-149}$ for `binary32`).
   - Adding a large operand of magnitude $\ge 2^{g + m + 1}$ forces the rounded sum onto the $2^g$-tick grid (`biased_sum_grid`, `add_grid`), and any distinct pair of on-grid scores stays separated by at least $2^g$ ticks after rounding (`rounded_gap_ge`).
   - Integer-tick addition `Binary32.add?` agrees identically with real nearest-even projection `Binary32.project` / `Binary32.finiteProjection` across the entire finite range $(2^{24} - 1) \cdot 2^{253}$.

2. **Signed-rank order embedding and zero-imprecision Galois adjunction.**
   - Every finite `binary32` word maps order-isomorphically into $\mathbb{Z}$ via the strictly increasing signed-rank embedding `b32Val : ℤ → ℝ` (`b32Val_strictMono`), paired with the exact floor-rank adjoint `b32FloorRank : ℝ → ℤ`:
     $$\mathrm{b32Val}(z) \le y \iff z \le \mathrm{b32FloorRank}(y).$$
   - Because `b32_galoisConnection` is an exact adjunction, every unary monotone real constraint $x_{\mathrm{dst}} \le f_k(x_{\mathrm{src}})$ — and every RNE-rounded transfer $x_{\mathrm{dst}} \le \mathrm{project}(f_k(x_{\mathrm{src}}))$ — transfers to integer ranks with zero imprecision (`binary32_galois_zero_imprecision_iff`, `binary32_rne_galois_zero_imprecision_iff`).
   - Finite-step downward iteration yields a complete box dichotomy (`binary32_monotone_box_dichotomy_complete`, `binary32_rne_box_dichotomy_complete`): either the system has a unique pointwise-greatest `Binary32.FiniteWord` solution, or a finite replay trace certifies infeasibility.

3. **Concrete separation witnesses: real-feasible / `binary32`-infeasible and RNE parity flip.**
   - On $[1, 1 + 2^{-23}]^2$, two monotone inequalities with positive real cycle slack $+\frac{1}{2}\mathrm{ulp}$ have zero `binary32` solutions, refuted in 3 Galois steps (`binary32_rounding_infeasible_real_feasible_witness`).
   - Two adjacent normal `binary32` words (`0x3f800001`, odd significand, vs. `0x3f800002`, even significand) subjected to identical relative shifts flip feasibility solely through IEEE-754 ties-to-even parity (`rne_parity_flip_odd_base_feasible` vs. `rne_parity_flip_even_base_infeasible`).
   - Native `Binary32.FiniteWord` Mixture-of-Experts batch-bias feasibility satisfies an exact global and box dichotomy (`b32_finiteWord_batchBias_dichotomy_complete`).

4. **Unary expressibility wall, sublattice characterization, and `n`-ary chaotic clearing.**
   - A finite nonempty relation $S \subseteq \mathbb{Z}^n$ is representable by unary monotone rank caps if and only if $S$ is closed under coordinatewise meet and join (`finite_cap_representation_iff`).
   - Three-variable additive coupling cannot be expressed by any unary edge list (`no_unary_edge_list_expresses_b32_sum`), whereas schedule-independent chaotic worklist replay (`chaoticReplay`) gives a complete dichotomy for arbitrary `n`-ary monotone real and RNE operators (`binary32_nary_chaotic_cover_dichotomy_complete`, `binary32_nary_rne_chaotic_cover_dichotomy_complete`).

## How the Proof Works

Every finite `binary32` word has sign bit and unsigned magnitude index $< \texttt{0x7f800000}$. Extending `b32PosVal` strictly monotonically past the finite cap makes `b32Val : ℤ → ℝ` unbounded in both directions, so `b32FloorRank` exists at every real number $y \in \mathbb{R}$ and satisfies the exact Galois adjunction
$$\mathrm{b32Val}(z) \le y \iff z \le \mathrm{b32FloorRank}(y).$$
Replacing each real edge $x_{\mathrm{dst}} \le f(x_{\mathrm{src}})$ by the rank cap $z_{\mathrm{dst}} \le \mathrm{b32FloorRank}(f(\mathrm{b32Val}(z_{\mathrm{src}})))$ loses zero solutions. Because the integer box $[lo, hi]$ is finite, each strict tightening drops the box potential by at least $1$, terminating in either Tarski's unique greatest fixed point or an explicit replay witness violating $lo$.

For `n`-ary monotone operators $F : \mathbb{R}^n \to \mathbb{R}^n$, any asynchronous worklist schedule (`chaoticReplay`) that covers every coordinate at least once dominates synchronous downward relaxation (`chaoticReplay_cover_le_stepSync`), guaranteeing schedule-independent convergence to the exact same dichotomy.

**Worked separation witnesses.**
- *Real-feasible, `binary32`-infeasible cycle:* on $[1, 1 + \mathrm{ulp}]^2$ ($\mathrm{ulp} = 2^{-23}$), $x_1 \le x_0 + \frac{3}{4}\mathrm{ulp}$ and $x_0 \le x_1 - \frac{1}{4}\mathrm{ulp}$ admit real solutions (cycle slack $+\frac{1}{2}\mathrm{ulp} > 0$). Under floor-rank tightening, $x_1 \le x_0 + \frac{3}{4}\mathrm{ulp}$ snaps down to $z_1 \le z_0$ while $x_0 \le x_1 - \frac{1}{4}\mathrm{ulp}$ snaps down to $z_0 \le z_1 - 1$, collapsing the box to empty in 3 steps.
- *RNE tie-to-even parity flip:* shifting odd-ranked `0x3f800001` by $+\frac{1}{2}\mathrm{ulp}$ rounds up to the next even word (`rne_half_ulp_odd_rank_rounds_up`), keeping a coupled constraint system feasible; shifting even-ranked `0x3f800002` by the identical $+\frac{1}{2}\mathrm{ulp}$ rounds down to itself (`rne_half_ulp_even_rank_rounds_down`), flipping the system to infeasible.
- *Unary 3-variable barrier:* `no_unary_edge_list_expresses_b32_sum` shows no list of binary edges $x_j \le f(x_i)$ can cut out the 3-variable additive constraint $x_2 \le x_0 + x_1$ over `binary32`.

## Prior Art & Exact Scope

- **Floating-point arithmetic and abstract interpretation:** IEEE Std 754-2019; N. J. Higham (*Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM, 2002, Ch. 2); P. Cousot & R. Cousot (*POPL 1977*); A. Miné (*ESOP 2004*; *HOSC* 19(1):31–100, 2006); M. Campion, M. Dalla Preda, R. Giacobazzi & C. Urban (*POPL 2026*).
- **Lattice fixed points and chaotic relaxation:** A. Tarski (*Pacific J. Math.* 5(2):285–309, 1955); D. Chazan & W. Miranker (*Linear Algebra Appl.* 2(2):199–222, 1969).
- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Exact scope:** `FloatFormat.roundMag` uses an unbounded integer tick grid, while `Binary32.add?` and `Binary32.finiteProjection` enforce the exact finite cap $(2^{24}-1)\cdot 2^{253}$. Signed zeros `+0.0` and `-0.0` map to real `0` and rank `0`; `NaN`, `±Inf`, non-RNE rounding modes, and IEEE exception flags are not modeled.

## Research Context

Motivated by closing the exact gap between real-number feasibility proofs and native IEEE-754 `binary32` execution in compiled neural decision programs, where binade absorption and ties-to-even rounding can render real-feasible constraints infeasible on finite floats. The signed-rank order embedding `b32Val : ℤ → ℝ` and floor-rank Galois adjunction back live exact `binary32` monotone lattice fixed-point synthesis across $6{,}561 \times 80$ channels, eliminating outward-rounding imprecision and catching real-feasible / `binary32`-infeasible cycles in 3 steps on $[1, 1 + \mathrm{ulp}]^2$.

## Map to the Lean File

All declarations live in [IEEE754Binary32RankAndMonotoneAbstractDomain.lean](./IEEE754Binary32RankAndMonotoneAbstractDomain.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Bit-exact `binary32` tick addition, grid preservation & multi-format `FloatFormat` | `Binary32.add?`, `Binary32.biased_sum_grid`, `Binary32.add_grid`, `Binary32.rounded_gap_ge`, `FloatFormat`, `FloatFormat.roundMag_preserves_grid`, `FloatFormat.binary32_add?` |
| Signed-rank embedding `b32Val` & exact floor-rank Galois adjunction | `b32Val`, `b32Val_strictMono`, `b32Val_signedRank_eq_realValue`, `b32FloorRank`, `b32_galoisConnection` |
| Zero-imprecision unary & RNE monotone box dichotomies | `binary32_galois_zero_imprecision_iff`, `binary32_finiteWord_feasible_iff_rank_feasible`, `binary32_monotone_box_dichotomy_complete`, `binary32_rne_galois_zero_imprecision_iff`, `binary32_rne_box_dichotomy_complete` |
| Real-feasible / `binary32`-infeasible & RNE parity-flip witnesses | `binary32_rounding_infeasible_real_feasible_witness`, `rne_half_ulp_odd_rank_rounds_up`, `rne_half_ulp_even_rank_rounds_down`, `rne_parity_flip_odd_base_feasible`, `rne_parity_flip_even_base_infeasible` |
| Native `binary32` MoE batch-bias feasibility dichotomy | `b32_batchBias_satisfiesAll_iff`, `b32_finiteWord_batchBias_box_feasible_iff`, `b32_finiteWord_batchBias_global_feasible_iff`, `b32_finiteWord_batchBias_dichotomy_complete` |
| Unary expressibility wall, sublattice equivalence & $n$-ary chaotic clearing | `no_unary_edge_list_expresses_b32_sum`, `finite_cap_representation_iff`, `chaoticReplay`, `chaoticReplay_cover_le_stepSync`, `binary32_nary_chaotic_cover_dichotomy_complete`, `binary32_nary_rne_chaotic_cover_dichotomy_complete` |
