# Decision-Region Nerve Topology, Bifurcation Walls, Pullback Algebra, and Hadamard Margin Obstructions

## Problem & Main Results

This file proves four topological, dynamical, and combinatorial laws governing classifier decision regions, residual-network flows, bifurcation corridors, and Boolean matrix walls:

1. **Decision-region nerve, bi-Lipschitz residual-stack invariance, and 3-tier realizability ladder.**
   Define substrate-agnostic decision invariants—label occurrence (`LabelOccurs`), closed-cell boundary adjacency (`BoundaryAdjacent`), intra-cell path-connectedness (`CellJoined`), and intermediate-value separation walls. Every homeomorphism preserves all four invariants identically. Every contractive residual block $x \mapsto x + f(x)$ ($\operatorname{Lip}(f) < 1$) on a complete normed space, and every finite stack `evalResStack` of such blocks, is a global homeomorphism (`resBlockHomeomorph`, `evalResStackHomeomorph`). Because both strict half-regions of every Pre-Norm linear readout are path-connected in every bias regime (even when the active hyperboloid is strictly non-convex), any disconnected binary decision region—such as the 2-island `XOR` positive region—is impossible to realize by any homeomorphism or contractive residual stack followed by a Pre-Norm readout (`xor_not_realizable_by_resStack_prenorm`). On the 4 corners of `XOR`, the 2-face Harsanyi/Hodge curl $|R| = 4$ forces $L^2 \ge 4$ and $L^\infty \ge 1$ error against every additive attribution.

2. **Certified margin-ball covers, trajectory persistence, and Morse island-birth criticality.**
   For Lipschitz score functions, a finite certified margin-ball cover (`IsCertifiedCover`) rules out missed islands inside the covered region (`zero_missed_island_of_finite_cover`), certifies path-connectedness via overlap walks, and remains topologically invariant under score perturbations below the cover stability radius $\eta^*$. Along continuous parameter trajectories, the nerve persists while drift stays below $\eta^*$; on compact domains, creating or extinguishing a label island requires a margin-zero crossing (`bifurcation_requires_margin_zero`), and an interior island birth forces simultaneous first-order Morse criticality ($M = 0$, spatial derivative $0$, $\partial_t M \ge 0$), which is impossible for linear readouts (`linear_readout_no_interior_island_birth`). Explicit safe corridors cover weight interpolation, coordinatewise $\Delta$-quantization, and contractive residual-block pullbacks.

3. **Compositional pullback decision algebra, folding necessity, and compression dichotomy.**
   Decision partitions pull back contravariantly along maps ($D \mapsto D \circ F$), preserving separation walls and Lipschitz margin covers. Disconnecting a path-connected target cell requires genuine topological folding (`folding_necessary_for_disconnection`, `open_map_folding_not_bijective`), witnessed concretely by the 2-neuron ReLU fold $|x| = \max(0, x) + \max(0, -x)$ splitting a connected half-line into two disjoint intervals. On finite deterministic transition systems, benign compression (whose kernel refines behavioral equivalence) preserves the behavioral quotient and attains optimal $CPR$/$CMD$, whereas any destructive fiber collision blocks all decoders and causal dynamics and forces an irreversible faithfulness gap $CPR \le W/2$, $CMD \ge W/2$, $CPR + CMD = W$.

4. **Boolean Sylvester–Hadamard discrepancy, Forster margin ceiling, and low-rank attention walls.**
   For the $2^n \times 2^n$ Sylvester–Hadamard matrix $H_n$ ($H_n^T H_n = 2^n I$), Lindsey's lemma bounds every combinatorial rectangle discrepancy by $\sqrt{2^n |A||B|}$, forcing at least $2^n$ monochromatic rectangles to cover $H_n$. Forster's theorem caps every halfspace margin representing $H_n$ (in any dimension!) at $\gamma^2 \le 2^{-n}$ (tight), and every rank-$d_k$ matrix product $Q K^T$ incurs Frobenius error floor
   $$\|H_n - Q K^T\|_F^2 \ge 2^n(2^n - d_k).$$

## How the Proof Works

In Part I, Banach's contraction mapping theorem proves that if $\operatorname{Lip}(f) = L < 1$, then $x \mapsto x + f(x)$ is bi-Lipschitz with constants $1 - L$ and $1 + L$ and surjective (via the unique fixed point of $x \mapsto y - f(x)$), hence a global homeomorphism. For a Pre-Norm linear readout $w \cdot (x / \sqrt{\|x\|^2/D + \varepsilon}) + b$, radial scaling and spherical great-circle interpolation connect any two points inside the strict positive (or negative) region without crossing the zero set. Since homeomorphisms preserve path-connectedness, pulling back a path-connected Pre-Norm cell can never yield the two disconnected quadrants of `XOR`.

**Concrete folding witness (`relu_fold_splits_connected_halfLine`).** The 2-neuron ReLU map $F(x) = \max(0, x) + \max(0, -x) = |x|$ is non-injective (folding $-x$ onto $+x$). Pulling back the connected interval $(1, \infty)$ under $F$ produces $(-\infty, -1) \cup (1, \infty)$, splitting a single connected cell into two disconnected islands separated by $0$.

In Part IV, Lindsey's bound follows directly from Cauchy–Schwarz and the Parseval identity $\|H_n u\|_2^2 = 2^n \|u\|_2^2$ applied to indicator vectors $1_A, 1_B$. For the low-rank attention floor, expanding $\|H_n - Q K^T\|_F^2$ in an orthonormal basis containing the $\le d_k$-dimensional column space of $Q K^T$ leaves at least $2^n - d_k$ orthogonal directions, each carrying squared norm $2^n$ from $H_n^T H_n = 2^n I$.

## Prior Art & Exact Scope

- **Nerve topology, residual homeomorphisms, and Morse bifurcation:** J. Leray (1945, *J. Math. Pures Appl.* 24, 95–167); U. Bauer, M. Kerber, F. Roll & A. Rolle (2023, *J. Eur. Math. Soc.*); J. Milnor (1963, *Morse Theory*); J. Behrmann et al. (2019, *ICML*); E. Dupont, A. Doucet & Y. W. Teh (2019, *NeurIPS*); G. Naitzat, A. Zhitnikov & L.-H. Lim (2020, *JMLR*).
- **Pre-Norm geometry, behavioral quotients, and Hadamard/Forster walls:** J. L. Ba, J. R. Kiros & G. E. Hinton (2016); B. Zhang & R. Sennrich (2019, *NeurIPS*); R. Xiong et al. (2020, *ICML*); E. F. Moore (1956); A. Geiger et al. (2021, *NeurIPS*; 2025, *JMLR*); A. Mueller et al. (2025, *ICML*, MIB); J. H. Lindsey II (1964); J. Forster (2002, *JCSS*); J. Alman & Z. Song (2023, *NeurIPS*).

**Exact scope.** Part I formalizes low-degree topological invariants (`LabelOccurs`, `BoundaryAdjacent`, `CellJoined`, path-connectedness) and contractive residual flows ($\operatorname{Lip}(f) < 1$), not higher homotopy groups $\pi_k$ ($k \ge 2$). Part II's cover persistence and safe corridors take spatial/temporal Lipschitz constants and $\eta^* > 0$ as explicit hypotheses, and Morse criticality proves first-order stationarity without assuming non-degenerate Hessians. Part III governs exact deterministic transition systems, and Part IV establishes worst-case Boolean matrix walls for $H_n$ rather than average-case bounds.

## Research Context

Directly motivated by live multi-layer nonlinear decision-region certification on `Mistral-7B-Instruct-v0.3` (Depth 0/1/2/4/8, blocks L24–L31, 15 live 7B certificates across `▁Paris` / `▁London` / `▁Berlin` and competing semantic triples). Across $6{,}730 / 6{,}730$ ($100\%$) certified box corners, stacking real 7B blocks drove monotone growth of the 2-face Hodge non-additivity floor from $0.0000$ (Depth 0) to $1.7532$ (Depth 1), $3.9806$ (Depth 2), $5.6880$ (Depth 4), and up to $11.687$ (Depth 8) while preserving the complete triangle nerve without island disconnection until `INT3` quantization triggered real certified-cell flips ($64/65$ Depth 1, $98/99$ Depth 4).

## Map to the Lean File

All declarations live in [DecisionRegionNerveTopologyAndBifurcation.lean](./DecisionRegionNerveTopologyAndBifurcation.lean).

| Mathematical Result | Lean Declaration(s) |
| :--- | :--- |
| Homeomorphism invariance of nerve & contractive residual-stack homeomorphisms | `labelOccurs_homeomorph_iff`, `boundaryAdjacent_homeomorph_iff`, `isPathConnected_decisionCell_homeomorph_iff`, `resBlockHomeomorph`, `evalResStackHomeomorph` |
| Pre-Norm path-connectedness, hyperboloid separation, and `XOR` impossibility | `prenorm_strict_pos_isPathConnected`, `prenorm_active_hyperboloid_class1_separation`, `xor_not_realizable_by_resStack_prenorm`, `xor_four_corner_hodge_curl_and_floors` |
| Zero-missed-island cover, stability radius, and trajectory nerve persistence | `zero_missed_island_of_finite_cover`, `certified_cover_topological_stability`, `certified_nerve_persistent_on_interval`, `multiclass_trajectory_persistent_on_interval` |
| Bifurcation margin-zero, Morse island-birth criticality, and safe corridors | `bifurcation_requires_margin_zero`, `morse_island_birth_criticality`, `linear_readout_no_interior_island_birth`, `linear_weight_interpolation_safe_corridor`, `linear_quantization_safe_corridor` |
| Pullback decision algebra, folding necessity, and ReLU fold witness | `pullback_functoriality_and_pushforward`, `folding_necessary_for_disconnection`, `folding_necessary_for_prenorm_disconnection`, `relu_fold_splits_connected_halfLine` |
| Benign vs. destructive compression quotient & $(CPR, CMD)$ dichotomy | `benign_compression_preserves_quotient`, `destructive_collapse_blocks_all_decoders`, `destructive_collapse_irreversible_mib_gap`, `benign_vs_destructive_compression_dichotomy` |
| Sylvester–Hadamard Lindsey discrepancy, Forster margin, and attention floor | `lindsey_hadamard_rectangle_discrepancy`, `monochromatic_rectangle_cover_lower_bound`, `forster_hadamard_margin_ceiling`, `forster_hadamard_margin_tight`, `hadamard_low_rank_attention_frobenius_floor` |
